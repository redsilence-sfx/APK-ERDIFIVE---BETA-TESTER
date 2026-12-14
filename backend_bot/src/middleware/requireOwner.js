import { AppError } from '../utils/errors.js';

export function requireOwner(req, _res, next) {
  if (req.user?.role !== 'owner') {
    return next(new AppError(403, 'ERR_FORBIDDEN_OWNER_ONLY', 'Akses khusus Owner.'));
  }
  return next();
}
