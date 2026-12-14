import bcrypt from 'bcryptjs';
import { env } from '../config/env.js';
import { supabase } from '../config/supabase.js';

async function seedOwner() {
  if (!env.ownerDefaultPassword) {
    throw new Error('OWNER_DEFAULT_PASSWORD must be set in backend_bot/.env');
  }

  const username = env.ownerDefaultUsername;
  const { data: existing, error: findErr } = await supabase
    .from('users')
    .select('id, username, role, account_status')
    .eq('username', username)
    .maybeSingle();

  if (findErr) throw findErr;

  if (existing) {
    console.log(JSON.stringify({ seeded: false, reason: 'already_exists', user: existing }));
    return;
  }

  const passwordHash = await bcrypt.hash(env.ownerDefaultPassword, 10);
  const { data: created, error: insertErr } = await supabase
    .from('users')
    .insert({
      username,
      password_hash: passwordHash,
      role: 'owner',
      package_type: 'lifetime',
      account_status: 'active',
      expired_at: null,
      created_by_tg_id: env.ownerTelegramId,
    })
    .select('id, username, role, package_type, account_status')
    .single();

  if (insertErr) throw insertErr;

  console.log(JSON.stringify({ seeded: true, user: created }));
}

seedOwner().catch((err) => {
  console.error('Seed owner failed:', err.message);
  process.exit(1);
});
