-- ============================================================================
-- MODUL SQL BAB 1: AUTH, DEVICE LOCK, AUTO-EXPIRY & BLACKLIST PERMANEN
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Tabel Pengguna (Owner & Buyer)
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  username VARCHAR(50) UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role VARCHAR(10) NOT NULL DEFAULT 'buyer'
    CHECK (role IN ('owner', 'buyer')),
  package_type VARCHAR(15)
    CHECK (package_type IN ('1minggu', '1bulan', 'lifetime')),
  account_status VARCHAR(20) NOT NULL DEFAULT 'active'
    CHECK (account_status IN ('active', 'expired', 'blacklisted')),
  bound_device_id VARCHAR(128),
  bound_device_name VARCHAR(120),
  token_version INTEGER NOT NULL DEFAULT 1,
  expired_at TIMESTAMPTZ,
  first_login_at TIMESTAMPTZ,
  last_login_at TIMESTAMPTZ,
  blacklisted_at TIMESTAMPTZ,
  blacklist_reason TEXT,
  created_by_tg_id BIGINT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Tabel Daftar Perangkat Ter-Blacklist Permanen
CREATE TABLE IF NOT EXISTS public.blacklisted_devices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  device_id VARCHAR(128) NOT NULL,
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  reason TEXT NOT NULL DEFAULT 'FORCED_LOGIN_AFTER_EXPIRY',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  blacklisted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  unblacklisted_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_users_username ON public.users(username);
CREATE INDEX IF NOT EXISTS idx_users_expiry_watch
  ON public.users(role, account_status, expired_at)
  WHERE role = 'buyer' AND account_status = 'active';
CREATE UNIQUE INDEX IF NOT EXISTS idx_blacklisted_devices_active
  ON public.blacklisted_devices(device_id)
  WHERE is_active = TRUE;

-- Trigger helper untuk kolom updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_users_updated_at ON public.users;
CREATE TRIGGER trg_users_updated_at
  BEFORE UPDATE ON public.users
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();
