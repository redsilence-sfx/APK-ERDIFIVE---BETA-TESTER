import path from 'node:path';
import { fileURLToPath } from 'node:url';
import cors from 'cors';
import express from 'express';
import { env } from './config/env.js';
import { globalErrorHandler } from './middleware/globalErrorHandler.js';
import { authRouter } from './modules/auth/auth.routes.js';
import { restoreConnectedSenders } from './modules/baileys/baileysManager.js';
import { senderRouter } from './modules/baileys/sender.routes.js';
import { dashboardRouter } from './modules/dashboard/dashboard.routes.js';
import { errorRouter } from './modules/errors/error.routes.js';
import { reportSystemError } from './modules/errors/errorReporter.service.js';
import { messageRouter } from './modules/messages/message.routes.js';
import { ownerRouter } from './modules/owner/owner.routes.js';
import { createAdminBot } from './modules/telegram/adminBot.js';
import { startExpiryWatcher } from './jobs/expiryWatcher.js';

export function createApp() {
  const app = express();
  app.use(cors());
  app.use(express.json({ limit: '1mb' }));

  app.get('/api/health', (_req, res) => {
    res.json({
      ok: true,
      service: 'erdifive-backend',
      timestamp: new Date().toISOString(),
    });
  });

  app.use('/api/auth', authRouter);
  app.use('/api/senders', senderRouter);
  app.use('/api/messages', messageRouter);
  app.use('/api/owner', ownerRouter);
  app.use('/api/errors', errorRouter);
  app.use('/api', dashboardRouter);

  app.use(globalErrorHandler);
  return app;
}

async function bootstrap() {
  const app = createApp();
  const server = app.listen(env.port, '0.0.0.0', () => {
    console.log(`[erdifive] API listening on http://0.0.0.0:${env.port}`);
  });

  const bot = createAdminBot();
  bot
    .launch()
    .then(() => console.log('[erdifive] Telegram Admin Bot active'))
    .catch((err) => {
      console.error('[erdifive] Telegram Bot launch error:', err.message);
      reportSystemError({
        source: 'telegram_bot',
        errorCode: 'TELEGRAM_LAUNCH_FAILED',
        technicalMessage: err.message || String(err),
      }).catch(() => {});
    });

  const stopWatcher = startExpiryWatcher(60_000);

  restoreConnectedSenders().catch((err) => {
    console.error('[erdifive] Auto-restore senders error:', err.message);
  });

  const shutdown = () => {
    stopWatcher();
    try {
      bot.stop('SIGINT');
    } catch {
      // ignore if bot was not polling
    }
    server.close(() => process.exit(0));
  };

  process.once('SIGINT', shutdown);
  process.once('SIGTERM', shutdown);
  process.on('unhandledRejection', (reason) => {
    console.error('[erdifive] unhandledRejection:', reason);
    reportSystemError({
      source: 'backend_api',
      errorCode: 'UNHANDLED_REJECTION',
      technicalMessage: String(reason),
    }).catch(() => {});
  });
}

const isMain =
  process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isMain) {
  bootstrap();
}
