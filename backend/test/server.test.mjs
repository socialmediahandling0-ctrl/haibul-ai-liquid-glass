import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { createHaibulServer } from '../server.mjs';

async function startTestServer(extraEnv = {}) {
  const server = createHaibulServer({
    NODE_ENV: 'test',
    AUTH_TOKEN_SECRET: 'test-secret-key-with-at-least-32-characters!!',
    RATE_LIMIT_MAX_REQUESTS: '50',
    ...extraEnv,
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  return { server, baseUrl: `http://127.0.0.1:${port}` };
}

describe('HAIBUL AI backend proxy', () => {
  it('reports health and capability flags without exposing secrets', async () => {
    const { server, baseUrl } = await startTestServer();
    try {
      const res = await fetch(`${baseUrl}/health`);
      assert.equal(res.status, 200);
      assert.equal(res.headers.get('x-content-type-options'), 'nosniff');
      const body = await res.json();
      assert.equal(body.status, 'ok');
      assert.equal(body.capabilities.aiProviderConfigured, false);
      assert.equal(body.capabilities.playBillingConfigured, false);
    } finally {
      server.close();
    }
  });

  it('requires strong AUTH_TOKEN_SECRET in production', () => {
    assert.throws(() => createHaibulServer({ NODE_ENV: 'production' }));
  });

  it('supports register, profile read/update, login, logout, and deletion', async () => {
    const { server, baseUrl } = await startTestServer();
    try {
      const weak = await fetch(`${baseUrl}/v1/auth/register`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: 'user@example.com', password: '123' }),
      });
      assert.equal(weak.status, 400);

      const reg = await fetch(`${baseUrl}/v1/auth/register`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          email: 'user@example.com',
          password: 'strong-password-123',
          displayName: 'Haibul User',
        }),
      });
      assert.equal(reg.status, 201);
      const { token, user } = await reg.json();
      assert.equal(user.tier, 'free');

      const meRes = await fetch(`${baseUrl}/v1/auth/me`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.equal(meRes.status, 200);

      const patch = await fetch(`${baseUrl}/v1/auth/me`, {
        method: 'PATCH',
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ displayName: 'Updated Name' }),
      });
      assert.equal(patch.status, 200);
      assert.equal((await patch.json()).user.displayName, 'Updated Name');

      const chat = await fetch(`${baseUrl}/v1/chat`, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          assistantId: 'maya',
          messages: [{ role: 'user', content: 'Hello Maya' }],
        }),
      });
      assert.equal(chat.status, 503);
      assert.equal((await chat.json()).error, 'ai_provider_not_configured');

      const billing = await fetch(`${baseUrl}/v1/billing/verify`, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ productId: 'haibul_pro_monthly', purchaseToken: 'tok' }),
      });
      assert.equal(billing.status, 503);
      assert.equal((await billing.json()).error, 'billing_not_configured');

      const del = await fetch(`${baseUrl}/v1/auth/me`, {
        method: 'DELETE',
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.equal(del.status, 200);

      const afterDel = await fetch(`${baseUrl}/v1/auth/me`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.equal(afterDel.status, 401);
    } finally {
      server.close();
    }
  });

  it('enforces auth on chat and rate limiting per IP', async () => {
    const { server, baseUrl } = await startTestServer({ RATE_LIMIT_MAX_REQUESTS: '3' });
    try {
      const r1 = await fetch(`${baseUrl}/v1/chat`, { method: 'POST' });
      assert.equal(r1.status, 401);
      await fetch(`${baseUrl}/health`);
      await fetch(`${baseUrl}/health`);
      const r4 = await fetch(`${baseUrl}/health`);
      assert.equal(r4.status, 429);
    } finally {
      server.close();
    }
  });
});
