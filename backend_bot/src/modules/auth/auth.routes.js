import { Router } from 'express';
import { requireActiveAuth } from '../../middleware/requireActiveAuth.js';
import { formatUserProfile, login, logout } from './auth.service.js';

export const authRouter = Router();

authRouter.post('/login', async (req, res, next) => {
  try {
    const deviceId = req.headers['x-device-id'] || req.body?.device_id;
    const deviceName = req.headers['x-device-name'] || req.body?.device_name;
    const result = await login({
      username: req.body?.username,
      password: req.body?.password,
      deviceId,
      deviceName,
    });
    res.json({ ok: true, ...result });
  } catch (err) {
    next(err);
  }
});

authRouter.get('/me', requireActiveAuth, (req, res) => {
  res.json({ ok: true, user: formatUserProfile(req.user) });
});

authRouter.post('/logout', requireActiveAuth, async (req, res, next) => {
  try {
    const result = await logout(req.user);
    res.json({ ok: true, ...result });
  } catch (err) {
    next(err);
  }
});
