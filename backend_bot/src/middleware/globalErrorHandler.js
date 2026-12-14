import { AppError } from '../utils/errors.js';
import { reportSystemError } from '../modules/errors/errorReporter.service.js';

export function globalErrorHandler(err, req, res, _next) {
  if (err instanceof AppError) {
    return res.status(err.status).json({
      ok: false,
      code: err.code,
      message: err.message,
    });
  }

  const code = err?.code || 'ERR_INTERNAL_SERVER';
  const message = err?.message || 'Terjadi kesalahan internal server.';
  console.error('[Express Error]', req.method, req.originalUrl, err);

  reportSystemError({
    source: 'backend_api',
    errorCode: String(code),
    technicalMessage: `${req.method} ${req.originalUrl} -> ${message}`,
    reportedByUserId: req.user?.id || null,
  }).catch(() => {});

  return res.status(500).json({
    ok: false,
    code: 'ERR_INTERNAL_SERVER',
    message: 'Terjadi kesalahan pada server. Tim telah diberitahu.',
  });
}
