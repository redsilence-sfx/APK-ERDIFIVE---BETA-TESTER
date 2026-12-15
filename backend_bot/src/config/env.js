import path from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
dotenv.config({ path: path.resolve(__dirname, '../../.env') });

const REQUIRED = [
  'SUPABASE_URL',
  'SUPABASE_SERVICE_ROLE_KEY',
  'JWT_SECRET',
  'TELEGRAM_BOT_TOKEN',
  'OWNER_TELEGRAM_ID',
];

for (const key of REQUIRED) {
  if (!process.env[key]) {
    throw new Error(`Missing required environment variable: ${key}`);
  }
}

export const env = {
  port: Number(process.env.SERVER_PORT || process.env.PORT || 3000),
  nodeEnv: process.env.NODE_ENV || 'development',
  supabaseUrl: process.env.SUPABASE_URL,
  supabaseAnonKey: process.env.SUPABASE_ANON_KEY || '',
  supabaseServiceRoleKey: process.env.SUPABASE_SERVICE_ROLE_KEY,
  databaseUrl: process.env.DATABASE_URL || '',
  jwtSecret: process.env.JWT_SECRET,
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '30d',
  telegramBotToken: process.env.TELEGRAM_BOT_TOKEN,
  ownerTelegramId: Number(process.env.OWNER_TELEGRAM_ID),
  ownerDefaultUsername: (process.env.OWNER_DEFAULT_USERNAME || 'owner').replace(/^@/, '').trim().toLowerCase(),
  ownerDefaultPassword: process.env.OWNER_DEFAULT_PASSWORD || '',
};
