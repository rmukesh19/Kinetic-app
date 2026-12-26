/**
 * Lightweight in-memory sliding-window rate limiter to protect auth endpoints
 * from brute-force and credential-stuffing attacks.
 */
function createRateLimiter({ windowMs = 60_000, max = 20, message = 'Too many requests. Please wait a moment and try again.' } = {}) {
  const hits = new Map();

  // Periodic cleanup to keep memory bounded
  const interval = setInterval(() => {
    const now = Date.now();
    for (const [key, timestamps] of hits.entries()) {
      const valid = timestamps.filter((t) => now - t < windowMs);
      if (valid.length === 0) {
        hits.delete(key);
      } else {
        hits.set(key, valid);
      }
    }
  }, Math.max(windowMs, 30_000));
  if (typeof interval.unref === 'function') interval.unref();

  return function rateLimiter(req, res, next) {
    const ip = req.ip || req.socket?.remoteAddress || 'unknown';
    const key = `${ip}:${req.path}`;
    const now = Date.now();
    const valid = (hits.get(key) || []).filter((t) => now - t < windowMs);
    if (valid.length >= max) {
      res.setHeader('Retry-After', Math.ceil(windowMs / 1000));
      return res.status(429).json({ error: message });
    }
    valid.push(now);
    hits.set(key, valid);
    return next();
  };
}

module.exports = { createRateLimiter };
