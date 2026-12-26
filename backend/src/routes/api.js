const express = require('express');
const db = require('../services/database');
const { getFirebase } = require('../config/firebase');
const {
  requireAuth,
  signLocalToken,
  signRefreshToken,
  revokeToken,
} = require('../middleware/auth');
const { createRateLimiter } = require('../middleware/rateLimiter');

const router = express.Router();
const authRateLimiter = createRateLimiter({
  windowMs: 60_000,
  max: 15,
  message: 'Too many authentication attempts. Please wait a minute.',
});

router.get('/health', (_req, res) => {
  const { isFirebaseReady } = getFirebase();
  res.json({
    ok: true,
    service: 'kinetic-physio-api',
    database: isFirebaseReady ? 'firebase-firestore' : 'local-json-fallback',
    timestamp: new Date().toISOString(),
  });
});

router.post('/api/auth/register', authRateLimiter, async (req, res, next) => {
  try {
    const { fullName, age, email, phone, password } = req.body || {};
    if (!fullName || !password || (!email && !phone)) {
      return res.status(400).json({
        error: 'Full name, password, and either email or phone number are required.',
      });
    }
    if (age !== undefined && age !== null && age !== '') {
      const n = Number(age);
      if (Number.isNaN(n) || n < 1 || n > 120) {
        return res.status(400).json({ error: 'Please enter a valid age (1–120).' });
      }
    }
    if (String(password).length < 8) {
      return res.status(400).json({ error: 'Password must be at least 8 characters.' });
    }
    const result = await db.createUserAccount({ fullName, age, email, phone, password });
    const token = result.token || signLocalToken(result.profile.id, result.profile.email);
    const refreshToken = signRefreshToken(result.profile.id);
    res.status(201).json({ token, refreshToken, user: result.profile });
  } catch (error) {
    next(error);
  }
});

router.post('/api/auth/login', authRateLimiter, async (req, res, next) => {
  try {
    const identifier = req.body?.identifier || req.body?.email || req.body?.phone;
    const password = req.body?.password;
    if (!identifier || !password) {
      return res.status(400).json({ error: 'Email/phone and password are required.' });
    }
    const user = await db.findUserByIdentifier(identifier);
    if (!user) {
      return res.status(401).json({ error: 'No account found for that email or phone.' });
    }
    if (user.lockedUntil && Date.now() < user.lockedUntil) {
      return res.status(423).json({
        error: 'Account temporarily locked after repeated failed attempts. Try again shortly.',
      });
    }
    const valid = db.verifyPassword(password, user.passwordHash);
    if (!valid) {
      db.recordLoginResult(user.id, false);
      return res.status(401).json({ error: 'Incorrect password.' });
    }
    db.recordLoginResult(user.id, true);
    const token = signLocalToken(user.id, user.profile.email, 'password');
    const refreshToken = signRefreshToken(user.id);
    res.json({ token, refreshToken, user: user.profile });
  } catch (error) {
    next(error);
  }
});

router.post('/api/auth/google', authRateLimiter, async (req, res, next) => {
  try {
    const { email, fullName, idToken } = req.body || {};
    const result = await db.loginOrCreateGoogleUser({
      email,
      fullName,
      googleIdToken: idToken,
    });
    const token = signLocalToken(result.userId, result.profile.email, 'google');
    const refreshToken = signRefreshToken(result.userId);
    res.json({
      token,
      refreshToken,
      isNewUser: result.isNewUser,
      user: result.profile,
    });
  } catch (error) {
    next(error);
  }
});

router.post('/api/auth/logout', (req, res) => {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : null;
  if (token) revokeToken(token);
  res.json({ ok: true });
});

router.post('/api/auth/reset-password', authRateLimiter, async (req, res, next) => {
  try {
    const { email } = req.body || {};
    if (!email || !String(email).includes('@')) {
      return res.status(400).json({ error: 'Please provide a valid email address.' });
    }
    res.json({
      ok: true,
      message: 'If an account matches that email, a reset link has been sent.',
    });
  } catch (error) {
    next(error);
  }
});

// Protected routes
router.get('/api/me', requireAuth, async (req, res, next) => {
  try {
    const profile = await db.getProfile(req.user.uid);
    res.json({ user: profile });
  } catch (error) {
    next(error);
  }
});

router.patch('/api/me/onboarding', requireAuth, async (req, res, next) => {
  try {
    const { goal, bodyArea, startingDiscomfort } = req.body || {};
    const patch = { onboardingCompleted: true };
    if (goal) patch.goal = String(goal);
    if (bodyArea) patch.bodyArea = String(bodyArea);
    if (typeof startingDiscomfort === 'number') {
      patch.startingDiscomfort = Math.max(0, Math.min(10, startingDiscomfort));
    }
    const user = await db.updateProfile(req.user.uid, patch);
    res.json({ user });
  } catch (error) {
    next(error);
  }
});

router.patch('/api/me/profile', requireAuth, async (req, res, next) => {
  try {
    const { fullName, age, email, phone, bodyArea, emergencyContact, twoFactorEnabled } =
      req.body || {};
    const patch = {};
    if (fullName !== undefined) patch.fullName = String(fullName).trim();
    if (age !== undefined && age !== null && age !== '') patch.age = Number(age);
    if (email !== undefined) patch.email = String(email).trim().toLowerCase();
    if (phone !== undefined) patch.phone = String(phone).trim();
    if (bodyArea !== undefined) patch.bodyArea = String(bodyArea).trim();
    if (emergencyContact !== undefined) {
      patch.emergencyContact = String(emergencyContact).trim();
    }
    if (typeof twoFactorEnabled === 'boolean') {
      patch.twoFactorEnabled = twoFactorEnabled;
    }
    const user = await db.updateProfile(req.user.uid, patch);
    res.json({ user });
  } catch (error) {
    next(error);
  }
});

router.get('/api/plan', requireAuth, async (req, res, next) => {
  try {
    const plan = await db.getPlan(req.user.uid);
    res.json({ plan });
  } catch (error) {
    next(error);
  }
});

router.post('/api/plan/exercises/:exerciseId/complete', requireAuth, async (req, res, next) => {
  try {
    const completed = req.body?.completed !== false;
    const plan = await db.completeExercise(req.user.uid, req.params.exerciseId, completed);
    res.json({ plan });
  } catch (error) {
    next(error);
  }
});

router.post('/api/plan/session/reset', requireAuth, async (req, res, next) => {
  try {
    const plan = await db.resetSession(req.user.uid);
    res.json({ plan });
  } catch (error) {
    next(error);
  }
});

router.get('/api/progress', requireAuth, async (req, res, next) => {
  try {
    const range = req.query.range === 'month' ? 'month' : 'week';
    const [plan, checkIns] = await Promise.all([
      db.getPlan(req.user.uid),
      db.listCheckIns(req.user.uid),
    ]);
    const latestDiscomfort = checkIns.length > 0 ? checkIns[0].discomfort : 0;
    const trendPoints =
      range === 'month'
        ? [
            { label: '24 Aug', score: 8 },
            { label: '31 Aug', score: 7 },
            { label: '7 Sep', score: 6 },
            { label: '14 Sep', score: latestDiscomfort },
          ]
        : [...checkIns]
            .slice(0, 4)
            .reverse()
            .map((ci) => ({ label: ci.shortDateLabel, score: ci.discomfort }));

    res.json({
      range,
      completedSessions: range === 'month' ? 9 : plan.completedSessionsThisWeek,
      totalSessions: range === 'month' ? 12 : plan.totalSessionsThisWeek,
      latestDiscomfort,
      entryCount: checkIns.length,
      trendPoints,
    });
  } catch (error) {
    next(error);
  }
});

router.get('/api/check-ins', requireAuth, async (req, res, next) => {
  try {
    const checkIns = await db.listCheckIns(req.user.uid);
    res.json({ checkIns });
  } catch (error) {
    next(error);
  }
});

router.post('/api/check-ins', requireAuth, async (req, res, next) => {
  try {
    const { discomfort, movement, note } = req.body || {};
    if (typeof discomfort !== 'number' || discomfort < 0 || discomfort > 10) {
      return res.status(400).json({ error: 'Discomfort must be a number between 0 and 10.' });
    }
    const checkIn = await db.addCheckIn(req.user.uid, { discomfort, movement, note });
    res.status(201).json({ checkIn });
  } catch (error) {
    next(error);
  }
});

router.get('/api/care-team', requireAuth, async (req, res, next) => {
  try {
    const [therapist, visits] = await Promise.all([
      db.getTherapist(),
      db.listVisits(req.user.uid),
    ]);
    const upcomingVisit = visits.find((v) => v.status === 'upcoming') || null;
    res.json({ therapist, upcomingVisit });
  } catch (error) {
    next(error);
  }
});

router.get('/api/visits', requireAuth, async (req, res, next) => {
  try {
    const visits = await db.listVisits(req.user.uid);
    res.json({ visits });
  } catch (error) {
    next(error);
  }
});

router.post('/api/visits', requireAuth, async (req, res, next) => {
  try {
    const { dateLabel, fullDateLabel, isoDate, timeLabel } = req.body || {};
    if (!dateLabel || !timeLabel) {
      return res.status(400).json({ error: 'Date and time are required.' });
    }
    const visit = await db.createVisit(req.user.uid, {
      dateLabel,
      fullDateLabel: fullDateLabel || dateLabel,
      isoDate: isoDate || new Date().toISOString().slice(0, 10),
      timeLabel,
    });
    res.status(201).json({ visit });
  } catch (error) {
    next(error);
  }
});

router.patch('/api/visits/:visitId', requireAuth, async (req, res, next) => {
  try {
    const visit = await db.updateVisit(req.user.uid, req.params.visitId, req.body || {});
    if (!visit) {
      return res.status(404).json({ error: 'Visit not found.' });
    }
    res.json({ visit });
  } catch (error) {
    next(error);
  }
});

router.delete('/api/visits/:visitId', requireAuth, async (req, res, next) => {
  try {
    const visit = await db.cancelVisit(req.user.uid, req.params.visitId);
    if (!visit) {
      return res.status(404).json({ error: 'Visit not found.' });
    }
    res.json({ visit });
  } catch (error) {
    next(error);
  }
});

router.get('/api/messages', requireAuth, async (req, res, next) => {
  try {
    const messages = await db.listMessages(req.user.uid);
    res.json({ messages });
  } catch (error) {
    next(error);
  }
});

router.post('/api/messages', requireAuth, async (req, res, next) => {
  try {
    const { text } = req.body || {};
    if (!text || !String(text).trim()) {
      return res.status(400).json({ error: 'Message text cannot be empty.' });
    }
    const profile = await db.getProfile(req.user.uid);
    const message = await db.sendMessage(req.user.uid, {
      text: String(text),
      senderName: profile?.fullName || 'Maya Patel',
    });
    res.status(201).json({ message });
  } catch (error) {
    next(error);
  }
});

router.get('/api/reminders', requireAuth, async (req, res, next) => {
  try {
    const reminders = await db.getReminders(req.user.uid);
    res.json({ reminders });
  } catch (error) {
    next(error);
  }
});

router.put('/api/reminders', requireAuth, async (req, res, next) => {
  try {
    const reminders = await db.updateReminders(req.user.uid, req.body || {});
    res.json({ reminders });
  } catch (error) {
    next(error);
  }
});

module.exports = router;
