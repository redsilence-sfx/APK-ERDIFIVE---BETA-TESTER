# BAB 2.2 — Arsitektur Koneksi Stabil `github:rennshit/baileys` (Anti-Disconnect)

Masalah terbesar bot WhatsApp adalah sender sering terputus sehingga pembeli terpaksa pairing ulang terus-menerus. Aturan teknis di bawah ini **WAJIB** diterapkan pada `src/modules/baileys/`.

## 1. Instalasi & Konfigurasi Fork `rennshit/baileys`
- `package.json`:
  ```json
  {
    "type": "module",
    "dependencies": {
      "@whiskeysockets/baileys": "github:rennshit/baileys#main"
    }
  }
  ```
- Gunakan fingerprint browser bawaan fork: `browser: Browsers.renn("Chrome")` (fallback aman jika metode tidak diekspor: `['Ubuntu', 'Chrome', '20.0.04']`).
- Matikan sinkronisasi berat agar koneksi ringan:
  - `syncFullHistory: false`
  - `markOnlineOnConnect: false`
  - `connectTimeoutMs: 60000`
  - `defaultQueryTimeoutMs: 60000`
  - `keepAliveIntervalMs: 25000`

## 2. Aturan Pairing Code & QR (Anti Putus Saat Pairing)
- Normalisasi nomor telepon ke digit E.164 tanpa `+`, spasi, atau strip (contoh: `0812xxx` -> `62812xxx`).
- Panggil `sock.requestPairingCode(cleanNumber)` **TEPAT SATU KALI** ketika `connection.update` memancarkan `qr` (atau socket siap) dengan boolean guard `pairingRequested = true` dan jeda kecil `1500ms`. Jangan pernah memanggil `requestPairingCode` berulang di dalam loop event.
- Kembalikan Pairing Code (format `XXXX-XXXX`) dan data QR (opsional) ke Flutter agar user bisa memilih cara termudah.

## 3. Anti-Disconnect & Smart Reconnect
1. **Single-Instance Socket Lock (`sessionRegistry.js`):**
   - Simpan socket aktif pada `Map<sessionId, SocketWrapper>`.
   - Sebelum membuat koneksi baru untuk `sessionId` yang sama, tutup socket lama dengan bersih (`sock.ev.removeAllListeners()`, `sock.end()`) untuk mencegah error `440 Conflict / Stream Replaced`.
2. **Persistensi Auth State:**
   - Simpan sesi di `backend_bot/sessions/<session_id>/` menggunakan `useMultiFileAuthState` dengan antrean tulis `creds.update` yang aman agar file JSON tidak korup saat restart.
   - Saat server backend dinyalakan ulang (`index.js` startup), otomatis panggil `restoreConnectedSenders()` untuk seluruh sender di database berstatus `connected` / `reconnecting` (yang pemiliknya tidak expired/blacklisted).
3. **Klasifikasi Disconnect & Exponential Backoff:**
   - **Temporary Disconnect** (`restartRequired` `515`, `connectionLost` `408`, `connectionClosed` `428`, `timedOut`, error jaringan):
     - Jangan hapus folder `sessions/<session_id>`.
     - Ubah status DB ke `reconnecting`.
     - Sambung ulang otomatis dengan jeda bertahap: `3 detik -> 6 detik -> 15 detik -> 30 detik` (maksimal 6 percobaan; reset counter jadi 0 begitu `connection === 'open'`).
   - **Permanent Logout** (`DisconnectReason.loggedOut` `401` atau perangkat dicabut dari WhatsApp HP):
     - Hentikan loop reconnect agar tidak membebani CPU.
     - Hapus folder sesi yang sudah hangus, ubah status DB ke `disconnected`, catat `last_disconnect_reason`, dan kirim notifikasi error ke Bot Telegram Owner.
4. **Pengiriman Pesan Ringan (`messageWorker.js`):**
   - Validasi ketat di backend: `repeat_count` wajib bilangan bulat `1 <= repeat_count <= 4`, `delay_value >= 1`, `delay_unit` hanya `'seconds'` atau `'minutes'`.
   - Gunakan pengiriman teks biasa dengan opsi `{ noSelfSync: true }` (dukungan fork `rennshit/baileys`) untuk mengurangi beban sinkronisasi multi-device pada Sender Global & Owner.
   - Pastikan pengirim hanya memakai sender yang berhak diaksesnya:
     - `buyer`: hanya `scope = 'global'` ATAU (`scope = 'personal'` milik `req.user.id`). **DILARANG** memakai `scope = 'owner_only'`.
     - `owner`: boleh memakai `owner_only`, `global`, dan `personal`.
