import { Router } from 'express';
import { requireActiveAuth } from '../../middleware/requireActiveAuth.js';
import { reportSystemError } from './errorReporter.service.js';

export const errorRouter = Router();

errorRouter.post('/report', requireActiveAuth, async (req, res, next) => {
  try {
    const { error_code, technical_message } = req.body || {};
    if (!technical_message) {
      return res.status(400).json({
        ok: false,
        code: 'ERR_VALIDATION',
        message: 'technical_message wajib diisi.',
      });
    }

    const result = await reportSystemError({
      source: 'flutter_app',
      errorCode: error_code || 'FLUTTER_RUNTIME_ERROR',
      technicalMessage: technical_message,
      reportedByUserId: req.user.id,
    });

    return res.json({ ok: true, ...result });
  } catch (err) {
    return next(err);
  }
});
