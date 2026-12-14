import assert from 'node:assert/strict';
import { env } from '../config/env.js';
import { createApp } from '../index.js';

async function run() {
  const app = createApp();
  const server = await new Promise((resolve) => {
    const s = app.listen(0, () => resolve(s));
  });
  const port = server.address().port;
  const base = `http://127.0.0.1:${port}`;

  try {
    const health = await fetch(`${base}/api/health`).then((r) => r.json());
    assert.equal(health.ok, true);

    const loginRes = await fetch(`${base}/api/auth/login`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-Device-Id': 'smoke-test-device-01',
        'X-Device-Name': 'SmokeTest',
      },
      body: JSON.stringify({
        username: env.ownerDefaultUsername,
        password: env.ownerDefaultPassword,
      }),
    });
    const login = await loginRes.json();
    assert.equal(loginRes.status, 200, JSON.stringify(login));
    assert.equal(login.user.role, 'owner');
    const authHeaders = {
      Authorization: `Bearer ${login.token}`,
      'X-Device-Id': 'smoke-test-device-01',
      'Content-Type': 'application/json',
    };

    const meRes = await fetch(`${base}/api/auth/me`, { headers: authHeaders });
    assert.equal(meRes.status, 200);

    const overviewRes = await fetch(`${base}/api/owner/overview`, { headers: authHeaders });
    assert.equal(overviewRes.status, 200);

    const statsRes = await fetch(`${base}/api/owner/stats?range=7d`, { headers: authHeaders });
    assert.equal(statsRes.status, 200);

    const presetsRes = await fetch(`${base}/api/messages/presets`, { headers: authHeaders });
    const presets = await presetsRes.json();
    assert.equal(presetsRes.status, 200);
    assert.ok(presets.presets.length >= 3);

    const badSendRes = await fetch(`${base}/api/messages/send`, {
      method: 'POST',
      headers: authHeaders,
      body: JSON.stringify({
        sender_id: '00000000-0000-0000-0000-000000000000',
        target_number: '6281234567890',
        greeting_text: 'Halo',
        repeat_count: 5,
        delay_value: 2,
        delay_unit: 'seconds',
      }),
    });
    const badSend = await badSendRes.json();
    assert.equal(badSendRes.status, 400);
    assert.equal(badSend.code, 'ERR_VALIDATION');

    const logoutRes = await fetch(`${base}/api/auth/logout`, {
      method: 'POST',
      headers: authHeaders,
    });
    assert.equal(logoutRes.status, 200);

    const revokedRes = await fetch(`${base}/api/auth/me`, { headers: authHeaders });
    const revoked = await revokedRes.json();
    assert.equal(revokedRes.status, 401);
    assert.equal(revoked.code, 'ERR_SESSION_REVOKED');

    console.log(JSON.stringify({ smoke_test: 'PASS', checks: 8 }));
  } finally {
    server.close();
    process.exit(0);
  }
}

run().catch((err) => {
  console.error('Smoke test failed:', err);
  process.exit(1);
});
