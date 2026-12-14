-- ============================================================================
-- MODUL SQL BAB 2: BAILEYS SENDERS, MESSAGE JOBS, ANNOUNCEMENTS & ERROR LOGS
-- ============================================================================

-- 3. Tabel WhatsApp Sender (Personal Buyer, Global untuk semua buyer, Owner Only)
CREATE TABLE IF NOT EXISTS public.wa_senders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
  scope VARCHAR(20) NOT NULL DEFAULT 'personal'
    CHECK (scope IN ('personal', 'global', 'owner_only')),
  session_id VARCHAR(80) UNIQUE NOT NULL,
  label VARCHAR(80),
  phone_number VARCHAR(25) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'disconnected'
    CHECK (status IN ('pairing', 'connected', 'reconnecting', 'disconnected')),
  last_pairing_code VARCHAR(20),
  last_connected_at TIMESTAMPTZ,
  last_disconnect_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Tabel Riwayat & Antrean Pengiriman Pesan Salam (sekaligus data Monitor Owner)
CREATE TABLE IF NOT EXISTS public.message_jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  sender_id UUID REFERENCES public.wa_senders(id) ON DELETE SET NULL,
  sender_scope VARCHAR(20) NOT NULL
    CHECK (sender_scope IN ('personal', 'global', 'owner_only')),
  target_number VARCHAR(25) NOT NULL,
  greeting_preset VARCHAR(40),
  greeting_text TEXT NOT NULL,
  repeat_count SMALLINT NOT NULL CHECK (repeat_count BETWEEN 1 AND 4),
  delay_value INTEGER NOT NULL CHECK (delay_value >= 1),
  delay_unit VARCHAR(10) NOT NULL CHECK (delay_unit IN ('seconds', 'minutes')),
  sent_count SMALLINT NOT NULL DEFAULT 0,
  status VARCHAR(20) NOT NULL DEFAULT 'queued'
    CHECK (status IN ('queued', 'sending', 'completed', 'partial', 'failed')),
  error_detail TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

-- 5. Tabel Pop-up Information (dibuat Owner -> tampil Realtime di semua Buyer)
CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  title VARCHAR(120) NOT NULL,
  body TEXT NOT NULL,
  severity VARCHAR(20) NOT NULL DEFAULT 'info'
    CHECK (severity IN ('info', 'warning', 'error')),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Tabel Log Error Sistem (Auto-Error Detector -> dikirim ke Bot Telegram)
CREATE TABLE IF NOT EXISTS public.error_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source VARCHAR(30) NOT NULL
    CHECK (source IN ('backend_api', 'baileys', 'telegram_bot', 'flutter_app')),
  error_code VARCHAR(60),
  technical_message TEXT NOT NULL,
  user_announcement_draft TEXT NOT NULL,
  reported_by_user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  sent_to_telegram BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index untuk performa query Dashboard Buyer & Owner
CREATE INDEX IF NOT EXISTS idx_senders_scope ON public.wa_senders(scope, status);
CREATE INDEX IF NOT EXISTS idx_senders_owner ON public.wa_senders(owner_user_id);
CREATE INDEX IF NOT EXISTS idx_jobs_user_created ON public.message_jobs(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_created ON public.message_jobs(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_announcements_active ON public.announcements(is_active, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_error_logs_created ON public.error_logs(created_at DESC);

DROP TRIGGER IF EXISTS trg_wa_senders_updated_at ON public.wa_senders;
CREATE TRIGGER trg_wa_senders_updated_at
  BEFORE UPDATE ON public.wa_senders
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_announcements_updated_at ON public.announcements;
CREATE TRIGGER trg_announcements_updated_at
  BEFORE UPDATE ON public.announcements
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- Aktifkan Supabase Realtime untuk Force Logout instan, Status Sender, & Pop-up Info
DO $$
DECLARE
  tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY['users', 'wa_senders', 'announcements']
  LOOP
    IF NOT EXISTS (
      SELECT 1 FROM pg_publication_tables
      WHERE pubname = 'supabase_realtime'
        AND schemaname = 'public'
        AND tablename = tbl
    ) THEN
      EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', tbl);
    END IF;
  END LOOP;
END $$;
