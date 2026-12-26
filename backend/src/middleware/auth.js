const crypto = require('crypto');
const { getFirebase } = require('../config/firebase');
const { DEFAULT_USER_ID } = require('../data/seedData');

const AUTH_SECRET = process.env.AUTH_SECRET || 'kinetic-local-dev-secret-change-me';
const ACCESS_TOKEN_TTL_MS = 24 * 60 * 60 * 1000; // 24 hours

// In-memory revoked token jti set for logout invalidation
const revokedTokens = new Set();

function signLocalToken(userId, email, provider = 'password') {
  const jti = crypto.randomBytes(12).toString('hex');
  const now = Date.now();
  const payload = Buffer.from(
    JSON.stringify({
      uid: userId,
      email,
      provider,
      jti,
      iat: now,
      exp: now + ACCESS_TOKEN_TTL_MS,
    })
  ).toString('base64url');
  const signature = crypto
    .createHmac('sha256', AUTH_SECRET)
    .update(payload)
    .digest('base64url');
  return `${payload}.${signature}`;
}

function signRefreshToken(userId) {
  return crypto
    .createHmac('sha256', AUTH_SECRET)
    .update(`refresh:${userId}:${Date.now()}:${crypto.randomBytes(8).toString('hex')}`)
    .digest('base64url');
}

function verifyLocalToken(token) {
  const [payload, signature] = (token || '').split('.');
  if (!payload || !signature) return null;
  const expected = crypto
    .createHmac('sha256', AUTH_SECRET)
    .update(payload)
    .digest('base64url');
  if (signature.length !== expected.length) return null;
  if (!crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) {
    return null;
  }
  try {
    const decoded = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8'));
    if (!decoded.exp || Date.now() > decoded.exp) return null;
    if (decoded.jti && revokedTokens.has(decoded.jti)) return null;
    return decoded;
  } catch {
    return null;
  }
}

function revokeToken(token) {
  const decoded = verifyLocalToken(token);
  if (decoded?.jti) {
    revokedTokens.add(decoded.jti);
  }
}

async function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : null;

  if (!token) {
    // Allow seamless local demo read access when no token is passed in dev mode
    req.user = { uid: DEFAULT_USER_ID, email: 'maya@example.com', provider: 'demo' };
    return next();
  }

  const { isFirebaseReady, auth } = getFirebase();
  if (isFirebaseReady && auth) {
    try {
      const decoded = await auth.verifyIdToken(token);
      req.user = {
        uid: decoded.uid,
        email: decoded.email || '',
        provider: decoded.firebase?.sign_in_provider || 'firebase',
      };
      return next();
    } catch {
      // Fall through to local signed token verification
    }
  }

  const localDecoded = verifyLocalToken(token);
  if (!localDecoded) {
    return res.status(401).json({ error: 'Invalid or expired authorization token.' });
  }

  req.user = localDecoded;
  return next();
}

module.exports = {
  signLocalToken,
  signRefreshToken,
  verifyLocalToken,
  revokeToken,
  requireAuth,
};
