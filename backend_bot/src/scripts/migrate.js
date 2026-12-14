import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';
import pg from 'pg';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
dotenv.config({ path: path.resolve(__dirname, '../../.env') });

const { Client } = pg;

const REQUIRED_TABLES = [
  'users',
  'blacklisted_devices',
  'wa_senders',
  'message_jobs',
  'announcements',
  'error_logs',
];

const REQUIRED_TRIGGERS = [
  'trg_users_updated_at',
  'trg_wa_senders_updated_at',
  'trg_announcements_updated_at',
];

const REQUIRED_REALTIME = ['users', 'wa_senders', 'announcements'];

async function run() {
  if (!process.env.DATABASE_URL) {
    throw new Error('DATABASE_URL is required in backend_bot/.env');
  }

  const sqlPath = path.resolve(__dirname, '../../../database/00_RUN_ALL_IN_SUPABASE.sql');
  const sql = fs.readFileSync(sqlPath, 'utf8');

  const client = new Client({
    connectionString: process.env.DATABASE_URL,
    ssl: { rejectUnauthorized: false },
  });

  await client.connect();
  try {
    await client.query(sql);
    await client.query(`
      GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
      GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO service_role;
      GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO service_role;
      GRANT SELECT (id, username, role, account_status, token_version, expired_at, bound_device_id)
        ON public.users TO anon, authenticated;
      GRANT SELECT ON public.wa_senders, public.announcements TO anon, authenticated;
    `);

    const tablesRes = await client.query(
      `SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename = ANY($1) ORDER BY tablename`,
      [REQUIRED_TABLES]
    );
    const indexesRes = await client.query(
      `SELECT indexname FROM pg_indexes WHERE schemaname = 'public' AND indexname LIKE 'idx_%' ORDER BY indexname`
    );
    const triggersRes = await client.query(
      `SELECT trigger_name FROM information_schema.triggers WHERE trigger_schema = 'public' AND trigger_name = ANY($1) ORDER BY trigger_name`,
      [REQUIRED_TRIGGERS]
    );
    const realtimeRes = await client.query(
      `SELECT tablename FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = ANY($1) ORDER BY tablename`,
      [REQUIRED_REALTIME]
    );

    const foundTables = tablesRes.rows.map((r) => r.tablename);
    const foundTriggers = triggersRes.rows.map((r) => r.trigger_name);
    const foundRealtime = realtimeRes.rows.map((r) => r.tablename);
    const foundIndexes = indexesRes.rows.map((r) => r.indexname);

    console.log(JSON.stringify({
      ok:
        foundTables.length === REQUIRED_TABLES.length &&
        foundTriggers.length === REQUIRED_TRIGGERS.length &&
        foundRealtime.length === REQUIRED_REALTIME.length,
      tables: foundTables,
      indexes: foundIndexes,
      triggers: foundTriggers,
      realtime: foundRealtime,
    }, null, 2));

    if (
      foundTables.length !== REQUIRED_TABLES.length ||
      foundTriggers.length !== REQUIRED_TRIGGERS.length ||
      foundRealtime.length !== REQUIRED_REALTIME.length
    ) {
      process.exitCode = 1;
    }
  } finally {
    await client.end();
  }
}

run().catch((err) => {
  console.error('Migration failed:', err.message);
  process.exit(1);
});
