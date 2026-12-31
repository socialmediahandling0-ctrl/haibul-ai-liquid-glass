import http from 'node:http';
import crypto from 'node:crypto';
import { pathToFileURL } from 'node:url';

const ASSISTANT_PROMPTS = Object.freeze({
  maya: 'You are MAYA AI, a calm personal intelligence assistant focused on planning, writing, creative thinking, and daily organization.',
  jarvis: 'You are JARVIS AI, a concise, responsive voice assistant optimized for spoken commands, briefings, and structured workflows.',
  ultron: 'You are ULTRON AI, a rigorous analytical and technical assistant focused on reasoning, software engineering, debugging, and architecture trade-offs.',
  haibul: 'You are HAIBUL AI, the flagship unified personal assistant helping users route tasks, reason clearly, and stay organized across their workspace.',
});

const TIER_QUOTAS = (env) => ({
  free: Number(env.QUOTA_FREE_DAILY || 20),
  pro: Number(env.QUOTA_PRO_DAILY || 250),
  premium: Number(env.QUOTA_PREMIUM_DAILY || 1000),
});

const MAX_BODY_BYTES = 128 * 1024;
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function b64url(buf) {
  return Buffer.from(buf).toString('base64url');
}

function hashPassword(password) {
  const salt = crypto.randomBytes(16);
  const derived = crypto.scryptSync(password, salt, 64);
  return `${salt.toString('hex')}:${derived.toString('hex')}`;
}

function verifyPassword(password, stored) {
  const [saltHex, hashHex] = String(stored).split(':');
  if (!saltHex || !hashHex) return false;
  const derived = crypto.scryptSync(password, Buffer.from(saltHex, 'hex'), 64);
  const expected = Buffer.from(hashHex, 'hex');
  if (derived.length !== expected.length) return false;
  return crypto.timingSafeEqual(derived, expected);
}

function signToken(payload, secret, ttlSeconds) {
  const now = Math.floor(Date.now() / 1000);
  const body = b64url(JSON.stringify({ ...payload, iat: now, exp: now + ttlSeconds }));
  const sig = crypto.createHmac('sha256', secret).update(body).digest('base64url');
  return `${body}.${sig}`;
}

function verifyToken(token, secret, revokedSet) {
  if (!token || typeof token !== 'string') return null;
  const parts = token.split('.');
  if (parts.length !== 2) return null;
  const [body, sig] = parts;
  if (revokedSet.has(sig)) return null;
  const expected = crypto.createHmac('sha256', secret).update(body).digest('base64url');
  const a = Buffer.from(sig);
  const b = Buffer.from(expected);
  if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) return null;
  try {
    const parsed = JSON.parse(Buffer.from(body, 'base64url').toString('utf8'));
    if (!parsed.exp || parsed.exp < Math.floor(Date.now() / 1000)) return null;
    return { payload: parsed, sig };
  } catch {
    return null;
  }
}

function applySecurityHeaders(res, origin, allowedOrigins) {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'no-referrer');
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
  if (origin && allowedOrigins.has(origin)) {
    res.setHeader('Access-Control-Allow-Origin', origin);
    res.setHeader('Access-Control-Allow-Headers', 'Authorization, Content-Type, X-Play-Integrity-Token');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PATCH, DELETE, OPTIONS');
    res.setHeader('Vary', 'Origin');
  }
}

function sendJson(res, status, data) {
  const body = JSON.stringify(data);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body),
  });
  res.end(body);
}

async function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    let size = 0;
    const chunks = [];
    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > MAX_BODY_BYTES) {
        reject(Object.assign(new Error('Request body too large'), { status: 413 }));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => {
      if (chunks.length === 0) return resolve({});
      try {
        resolve(JSON.parse(Buffer.concat(chunks).toString('utf8')));
      } catch {
        reject(Object.assign(new Error('Invalid JSON payload'), { status: 400 }));
      }
    });
    req.on('error', reject);
  });
}

function sanitizeUser(user, quotas) {
  const tier = user.tier || 'free';
  return {
    id: user.id,
    email: user.email,
    displayName: user.displayName,
    tier,
    dailyUsage: user.dailyUsage,
    dailyLimit: quotas[tier] ?? quotas.free,
    createdAt: user.createdAt,
  };
}

export function createHaibulServer(env = process.env) {
  const isProd = env.NODE_ENV === 'production';
  const configuredSecret = env.AUTH_TOKEN_SECRET || '';
  if (isProd && configuredSecret.length < 32) {
    throw new Error('AUTH_TOKEN_SECRET must be set to at least 32 characters in production.');
  }
  const tokenSecret = configuredSecret || crypto.randomBytes(32).toString('base64url');
  const tokenTtl = Number(env.TOKEN_TTL_SECONDS || 604800);
  const allowedOrigins = new Set(
    String(env.CORS_ALLOWED_ORIGINS || '')
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean),
  );
  const rateWindowMs = Number(env.RATE_LIMIT_WINDOW_MS || 60000);
  const rateMax = Number(env.RATE_LIMIT_MAX_REQUESTS || 30);
  const quotas = TIER_QUOTAS(env);

  // In-memory store for reference proxy; swap with PostgreSQL/Firestore in production deployment.
  const usersByEmail = new Map();
  const usersById = new Map();
  const revokedTokens = new Set();
  const rateBuckets = new Map();

  function checkRateLimit(key) {
    const now = Date.now();
    const bucket = rateBuckets.get(key) || { count: 0, resetAt: now + rateWindowMs };
    if (now > bucket.resetAt) {
      bucket.count = 0;
      bucket.resetAt = now + rateWindowMs;
    }
    bucket.count += 1;
    rateBuckets.set(key, bucket);
    return bucket.count <= rateMax;
  }

  function resetDailyUsageIfNeeded(user) {
    const today = new Date().toISOString().slice(0, 10);
    if (user.usageDate !== today) {
      user.usageDate = today;
      user.dailyUsage = 0;
    }
  }

  function authenticate(req) {
    const auth = req.headers.authorization || '';
    if (!auth.startsWith('Bearer ')) return null;
    const result = verifyToken(auth.slice(7).trim(), tokenSecret, revokedTokens);
    if (!result) return null;
    const user = usersById.get(result.payload.sub);
    if (!user) return null;
    resetDailyUsageIfNeeded(user);
    return { user, sig: result.sig };
  }

  const capabilities = {
    aiProviderConfigured: Boolean(env.AI_PROVIDER_BASE_URL && env.AI_PROVIDER_API_KEY),
    googleSignInConfigured: Boolean(env.GOOGLE_OAUTH_CLIENT_ID),
    playBillingConfigured: Boolean(
      env.GOOGLE_PLAY_PACKAGE_NAME && env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON,
    ),
    playIntegrityConfigured: Boolean(
      env.GOOGLE_PLAY_PACKAGE_NAME && env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON,
    ),
  };

  return http.createServer(async (req, res) => {
    const origin = req.headers.origin;
    applySecurityHeaders(res, origin, allowedOrigins);

    if (req.method === 'OPTIONS') {
      res.writeHead(204);
      res.end();
      return;
    }

    const url = new URL(req.url || '/', `http://${req.headers.host || 'localhost'}`);
    const route = url.pathname;
    const ip = req.headers['x-forwarded-for']?.toString().split(',')[0].trim() ||
      req.socket.remoteAddress ||
      'unknown';

    if (!checkRateLimit(ip)) {
      return sendJson(res, 429, { error: 'rate_limit_exceeded', message: 'Too many requests. Please slow down.' });
    }

    try {
      // Health monitoring (zero secrets returned)
      if (req.method === 'GET' && route === '/health') {
        return sendJson(res, 200, {
          status: 'ok',
          service: 'haibul-ai-backend',
          timestamp: new Date().toISOString(),
          capabilities,
        });
      }

      // Register with email & password
      if (req.method === 'POST' && route === '/v1/auth/register') {
        const body = await readJsonBody(req);
        const email = String(body.email || '').trim().toLowerCase();
        const password = String(body.password || '');
        const displayName = String(body.displayName || '').trim().slice(0, 60);

        if (!EMAIL_RE.test(email)) {
          return sendJson(res, 400, { error: 'invalid_email', message: 'Please enter a valid email address.' });
        }
        if (password.length < 8) {
          return sendJson(res, 400, { error: 'weak_password', message: 'Password must be at least 8 characters.' });
        }
        if (usersByEmail.has(email)) {
          return sendJson(res, 409, { error: 'email_exists', message: 'An account with this email already exists.' });
        }

        const user = {
          id: crypto.randomUUID(),
          email,
          displayName: displayName || email.split('@')[0],
          passwordHash: hashPassword(password),
          tier: 'free',
          dailyUsage: 0,
          usageDate: new Date().toISOString().slice(0, 10),
          createdAt: new Date().toISOString(),
        };
        usersByEmail.set(email, user);
        usersById.set(user.id, user);

        const token = signToken({ sub: user.id }, tokenSecret, tokenTtl);
        return sendJson(res, 201, { token, user: sanitizeUser(user, quotas) });
      }

      // Email/password sign-in
      if (req.method === 'POST' && route === '/v1/auth/login') {
        const body = await readJsonBody(req);
        const email = String(body.email || '').trim().toLowerCase();
        const password = String(body.password || '');
        const user = usersByEmail.get(email);
        if (!user || !verifyPassword(password, user.passwordHash)) {
          return sendJson(res, 401, { error: 'invalid_credentials', message: 'Incorrect email or password.' });
        }
        resetDailyUsageIfNeeded(user);
        const token = signToken({ sub: user.id }, tokenSecret, tokenTtl);
        return sendJson(res, 200, { token, user: sanitizeUser(user, quotas) });
      }

      // Google Sign-In ID token verification (never fakes login)
      if (req.method === 'POST' && route === '/v1/auth/google') {
        if (!capabilities.googleSignInConfigured) {
          return sendJson(res, 503, {
            error: 'google_signin_not_configured',
            message: 'Configure GOOGLE_OAUTH_CLIENT_ID on the server to enable Google Sign-In.',
          });
        }
        const body = await readJsonBody(req);
        if (!body.idToken) {
          return sendJson(res, 400, { error: 'missing_id_token', message: 'Google idToken is required.' });
        }
        return sendJson(res, 501, {
          error: 'verifier_integration_required',
          message: 'Attach google-auth-library ID token verification with your GOOGLE_OAUTH_CLIENT_ID.',
        });
      }

      // Password reset request (never leaks whether email exists)
      if (req.method === 'POST' && route === '/v1/auth/password-reset') {
        if (!env.SMTP_HOST) {
          return sendJson(res, 503, {
            error: 'email_provider_not_configured',
            message: 'Configure SMTP/email delivery credentials on the server to send password reset emails.',
          });
        }
        await readJsonBody(req);
        return sendJson(res, 202, {
          message: 'If an account matches that email, a reset link will be sent.',
        });
      }

      // Authenticated routes
      if (route === '/v1/auth/logout' && req.method === 'POST') {
        const session = authenticate(req);
        if (session) revokedTokens.add(session.sig);
        return sendJson(res, 200, { ok: true });
      }

      if (route === '/v1/auth/me') {
        const session = authenticate(req);
        if (!session) return sendJson(res, 401, { error: 'unauthorized', message: 'Sign in required.' });

        if (req.method === 'GET') {
          return sendJson(res, 200, { user: sanitizeUser(session.user, quotas) });
        }
        if (req.method === 'PATCH') {
          const body = await readJsonBody(req);
          const nextName = String(body.displayName || '').trim().slice(0, 60);
          if (!nextName) {
            return sendJson(res, 400, { error: 'invalid_name', message: 'Display name cannot be empty.' });
          }
          session.user.displayName = nextName;
          return sendJson(res, 200, { user: sanitizeUser(session.user, quotas) });
        }
        if (req.method === 'DELETE') {
          revokedTokens.add(session.sig);
          usersByEmail.delete(session.user.email);
          usersById.delete(session.user.id);
          return sendJson(res, 200, { deleted: true });
        }
      }

      // Subscription status (server-authoritative only)
      if (req.method === 'GET' && route === '/v1/billing/status') {
        const session = authenticate(req);
        if (!session) return sendJson(res, 401, { error: 'unauthorized', message: 'Sign in required.' });
        return sendJson(res, 200, {
          tier: session.user.tier,
          dailyUsage: session.user.dailyUsage,
          dailyLimit: quotas[session.user.tier] ?? quotas.free,
          playBillingConfigured: capabilities.playBillingConfigured,
        });
      }

      // Google Play Billing purchase verification (never trusts client boolean)
      if (req.method === 'POST' && route === '/v1/billing/verify') {
        const session = authenticate(req);
        if (!session) return sendJson(res, 401, { error: 'unauthorized', message: 'Sign in required.' });
        if (!capabilities.playBillingConfigured) {
          return sendJson(res, 503, {
            error: 'billing_not_configured',
            message: 'Configure GOOGLE_PLAY_PACKAGE_NAME and GOOGLE_PLAY_SERVICE_ACCOUNT_JSON to verify Play Billing tokens.',
          });
        }
        const body = await readJsonBody(req);
        if (!body.purchaseToken || !body.productId) {
          return sendJson(res, 400, { error: 'missing_purchase_data', message: 'purchaseToken and productId are required.' });
        }
        return sendJson(res, 501, {
          error: 'play_developer_api_hook_required',
          message: 'Wire server-side Android Publisher API subscriptionsv2 lookup using your Play service account.',
        });
      }

      // Play Integrity verification hook
      if (req.method === 'POST' && route === '/v1/integrity/verify') {
        if (!capabilities.playIntegrityConfigured) {
          return sendJson(res, 503, {
            error: 'integrity_not_configured',
            message: 'Configure Google Play Integrity credentials on the server.',
          });
        }
        await readJsonBody(req);
        return sendJson(res, 501, {
          error: 'integrity_api_hook_required',
          message: 'Wire Google Play Integrity decodeIntegrityToken API call on your server.',
        });
      }

      // AI Chat Proxy (SSE streaming capable; never fabricates AI replies)
      if (req.method === 'POST' && route === '/v1/chat') {
        const session = authenticate(req);
        if (!session) return sendJson(res, 401, { error: 'unauthorized', message: 'Sign in required.' });

        const body = await readJsonBody(req);
        const assistantId = String(body.assistantId || 'haibul').toLowerCase();
        if (!(assistantId in ASSISTANT_PROMPTS)) {
          return sendJson(res, 400, { error: 'invalid_assistant', message: 'Unknown assistant ID.' });
        }
        const messages = Array.isArray(body.messages) ? body.messages : [];
        const cleanMessages = messages
          .filter((m) => m && (m.role === 'user' || m.role === 'assistant') && typeof m.content === 'string')
          .slice(-20)
          .map((m) => ({ role: m.role, content: m.content.trim().slice(0, 4000) }))
          .filter((m) => m.content.length > 0);
        if (cleanMessages.length === 0) {
          return sendJson(res, 400, { error: 'empty_message', message: 'At least one user message is required.' });
        }

        const limit = quotas[session.user.tier] ?? quotas.free;
        if (session.user.dailyUsage >= limit) {
          return sendJson(res, 429, {
            error: 'quota_exceeded',
            message: `Daily usage limit (${limit}) reached for ${session.user.tier.toUpperCase()} tier.`,
          });
        }

        if (!capabilities.aiProviderConfigured) {
          return sendJson(res, 503, {
            error: 'ai_provider_not_configured',
            message: 'Set AI_PROVIDER_BASE_URL and AI_PROVIDER_API_KEY on the backend server.',
          });
        }

        const modelOverride = env[`AI_MODEL_${assistantId.toUpperCase()}`];
        const model = modelOverride || env.AI_PROVIDER_DEFAULT_MODEL || '';
        const upstreamUrl = `${env.AI_PROVIDER_BASE_URL.replace(/\/$/, '')}/chat/completions`;
        const stream = body.stream !== false;

        const upstreamRes = await fetch(upstreamUrl, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            Authorization: `Bearer ${env.AI_PROVIDER_API_KEY}`,
          },
          body: JSON.stringify({
            ...(model ? { model } : {}),
            stream,
            messages: [
              { role: 'system', content: ASSISTANT_PROMPTS[assistantId] },
              ...cleanMessages,
            ],
          }),
        });

        if (!upstreamRes.ok) {
          return sendJson(res, 502, {
            error: 'upstream_provider_error',
            status: upstreamRes.status,
            message: 'Upstream AI provider rejected the request.',
          });
        }

        session.user.dailyUsage += 1;

        if (stream && upstreamRes.body) {
          res.writeHead(200, {
            'Content-Type': 'text/event-stream; charset=utf-8',
            Connection: 'keep-alive',
            'Cache-Control': 'no-cache, no-store',
          });
          for await (const chunk of upstreamRes.body) {
            res.write(chunk);
          }
          res.end();
          return;
        }

        const json = await upstreamRes.json();
        return sendJson(res, 200, json);
      }

      return sendJson(res, 404, { error: 'not_found', message: 'Endpoint not found.' });
    } catch (err) {
      const status = Number(err?.status) || 500;
      const message = status >= 500 ? 'Internal server error.' : err.message;
      return sendJson(res, status, { error: 'request_failed', message });
    }
  });
}

const isMain = process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href;
if (isMain) {
  const port = Number(process.env.PORT || 8787);
  const host = process.env.HOST || '0.0.0.0';
  const server = createHaibulServer(process.env);
  server.listen(port, host, () => {
    console.log(`HAIBUL AI backend listening on http://${host}:${port}`);
  });
}
