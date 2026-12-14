import { Router } from 'express';
import { requireActiveAuth } from '../../middleware/requireActiveAuth.js';
import { requireOwner } from '../../middleware/requireOwner.js';
import {
  blacklistBuyer,
  createAnnouncement,
  getOwnerOverview,
  getOwnerStats,
  listAnnouncements,
  listBuyerActivities,
  listBuyers,
  unblacklistBuyer,
  updateAnnouncement,
} from './owner.service.js';

export const ownerRouter = Router();
ownerRouter.use(requireActiveAuth, requireOwner);

ownerRouter.get('/overview', async (_req, res, next) => {
  try {
    const overview = await getOwnerOverview();
    res.json({ ok: true, ...overview });
  } catch (err) {
    next(err);
  }
});

ownerRouter.get('/stats', async (req, res, next) => {
  try {
    const stats = await getOwnerStats(req.query.range);
    res.json({ ok: true, ...stats });
  } catch (err) {
    next(err);
  }
});

ownerRouter.get('/users', async (req, res, next) => {
  try {
    const users = await listBuyers({
      status: req.query.status,
      q: req.query.q,
    });
    res.json({ ok: true, users });
  } catch (err) {
    next(err);
  }
});

ownerRouter.post('/users/:id/blacklist', async (req, res, next) => {
  try {
    const user = await blacklistBuyer(req.params.id, req.body?.reason);
    res.json({ ok: true, user });
  } catch (err) {
    next(err);
  }
});

ownerRouter.post('/users/:id/unblacklist', async (req, res, next) => {
  try {
    const user = await unblacklistBuyer(req.params.id, {
      packageType: req.body?.package_type || '1minggu',
      resetDevice: Boolean(req.body?.reset_device),
    });
    res.json({ ok: true, user });
  } catch (err) {
    next(err);
  }
});

ownerRouter.get('/activities', async (req, res, next) => {
  try {
    const activities = await listBuyerActivities(req.query.limit);
    res.json({ ok: true, activities });
  } catch (err) {
    next(err);
  }
});

ownerRouter.get('/announcements', async (_req, res, next) => {
  try {
    const announcements = await listAnnouncements();
    res.json({ ok: true, announcements });
  } catch (err) {
    next(err);
  }
});

ownerRouter.post('/announcements', async (req, res, next) => {
  try {
    const announcement = await createAnnouncement(req.user.id, req.body || {});
    res.json({ ok: true, announcement });
  } catch (err) {
    next(err);
  }
});

ownerRouter.patch('/announcements/:id', async (req, res, next) => {
  try {
    const announcement = await updateAnnouncement(req.params.id, req.body || {});
    res.json({ ok: true, announcement });
  } catch (err) {
    next(err);
  }
});
