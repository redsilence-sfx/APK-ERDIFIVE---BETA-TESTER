# BAB 1.4 — Kontrak API Auth & Kode Error

## Endpoint Auth
| Method | Path | Auth | Keterangan |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Publik | Cek status backend |
| `POST` | `/api/auth/login` | Publik + `X-Device-Id` | Login Owner/Buyer + Device Lock + Auto-Blacklist check |
| `GET` | `/api/auth/me` | `requireActiveAuth` | Profil, role, `expired_at`, `remaining_seconds` |
| `POST` | `/api/auth/logout` | `requireActiveAuth` | Naikkan `token_version` (tetap pertahankan `bound_device_id`) |

## Kode Error Standar
- `400 ERR_VALIDATION`
- `401 ERR_INVALID_CREDENTIALS`
- `401 ERR_ACCOUNT_EXPIRED`
- `401 ERR_SESSION_REVOKED`
- `403 ERR_DEVICE_MISMATCH`
- `403 ERR_ACCOUNT_BLACKLISTED`
- `403 ERR_DEVICE_BLACKLISTED`
- `403 ERR_FORBIDDEN_OWNER_ONLY`
