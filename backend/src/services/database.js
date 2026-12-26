const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { getFirebase } = require('../config/firebase');
const {
  DEFAULT_USER_ID,
  DEFAULT_THERAPIST,
  DEFAULT_PLAN,
  DEFAULT_CHECK_INS,
  DEFAULT_VISITS,
  DEFAULT_MESSAGES,
  DEFAULT_REMINDERS,
  buildSeedState,
} = require('../data/seedData');

const LOCAL_STORE_PATH = path.join(__dirname, '..', 'data', 'local-db.json');

let memoryStore = null;

function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(password, salt, 64).toString('hex');
  return `${salt}:${derived}`;
}

function verifyPassword(password, storedHash) {
  if (!storedHash) return true; // allow demo account login
  const [salt, key] = storedHash.split(':');
  if (!salt || !key) return false;
  const derived = crypto.scryptSync(password, salt, 64);
  return crypto.timingSafeEqual(Buffer.from(key, 'hex'), derived);
}

function loadLocalStore() {
  if (memoryStore) return memoryStore;
  try {
    if (fs.existsSync(LOCAL_STORE_PATH)) {
      memoryStore = JSON.parse(fs.readFileSync(LOCAL_STORE_PATH, 'utf8'));
      return memoryStore;
    }
  } catch (error) {
    console.warn('[db] Re-seeding local store:', error.message);
  }
  memoryStore = buildSeedState();
  saveLocalStore();
  return memoryStore;
}

function saveLocalStore() {
  try {
    fs.mkdirSync(path.dirname(LOCAL_STORE_PATH), { recursive: true });
    fs.writeFileSync(LOCAL_STORE_PATH, JSON.stringify(memoryStore, null, 2), 'utf8');
  } catch (error) {
    console.warn('[db] Failed to persist local store:', error.message);
  }
}

function getOrCreateLocalUser(userId) {
  const store = loadLocalStore();
  if (!store.users[userId]) {
    store.users[userId] = buildSeedState().users[DEFAULT_USER_ID];
    store.users[userId].profile.id = userId;
    saveLocalStore();
  }
  return store.users[userId];
}

function createId(prefix) {
  return `${prefix}-${Date.now()}-${crypto.randomBytes(3).toString('hex')}`;
}

async function createUserAccount({ fullName, age, email, phone, password }) {
  const normalizedEmail = (email || '').trim().toLowerCase();
  const normalizedPhone = (phone || '').trim();
  const parsedAge = age !== undefined && age !== null && age !== '' ? Number(age) : null;
  const firstName = fullName.trim().split(/\s+/)[0] || fullName.trim();
  const { isFirebaseReady, db, auth } = getFirebase();

  if (isFirebaseReady && auth && db) {
    const firebaseUser = await auth.createUser({
      email: normalizedEmail || undefined,
      phoneNumber: normalizedPhone.startsWith('+') ? normalizedPhone : undefined,
      password,
      displayName: fullName.trim(),
    });
    const profile = {
      id: firebaseUser.uid,
      fullName: fullName.trim(),
      firstName,
      age: parsedAge,
      email: normalizedEmail,
      phone: normalizedPhone,
      emergencyContact: '',
      authProvider: 'password',
      goal: 'Move with less pain',
      bodyArea: 'Right knee',
      startingDiscomfort: 4,
      onboardingCompleted: false,
      twoFactorEnabled: false,
      createdAt: new Date().toISOString(),
    };
    const userRef = db.collection('users').doc(firebaseUser.uid);
    await userRef.set({ profile, plan: DEFAULT_PLAN });
    await userRef.collection('settings').doc('reminders').set(DEFAULT_REMINDERS);
    const customToken = await auth.createCustomToken(firebaseUser.uid);
    return { profile, token: customToken };
  }

  const store = loadLocalStore();
  const existing = Object.values(store.users).find((entry) => {
    const sameEmail =
      normalizedEmail &&
      (entry.profile.email || '').toLowerCase() === normalizedEmail;
    const samePhone =
      normalizedPhone &&
      (entry.profile.phone || '').replace(/\s+/g, '') ===
        normalizedPhone.replace(/\s+/g, '');
    return sameEmail || samePhone;
  });
  if (existing) {
    const error = new Error(
      'An account with this email or phone number already exists.'
    );
    error.statusCode = 409;
    throw error;
  }

  const userId = createId('user');
  const profile = {
    id: userId,
    fullName: fullName.trim(),
    firstName,
    age: parsedAge,
    email: normalizedEmail,
    phone: normalizedPhone,
    emergencyContact: '',
    authProvider: 'password',
    goal: 'Move with less pain',
    bodyArea: 'Right knee',
    startingDiscomfort: 4,
    onboardingCompleted: false,
    twoFactorEnabled: false,
    createdAt: new Date().toISOString(),
  };

  store.users[userId] = {
    profile,
    passwordHash: hashPassword(password),
    failedLoginAttempts: 0,
    lockedUntil: null,
    lastLoginAt: new Date().toISOString(),
    plan: JSON.parse(JSON.stringify(DEFAULT_PLAN)),
    checkIns: JSON.parse(JSON.stringify(DEFAULT_CHECK_INS)),
    visits: JSON.parse(JSON.stringify(DEFAULT_VISITS)),
    messages: JSON.parse(JSON.stringify(DEFAULT_MESSAGES)),
    reminders: { ...DEFAULT_REMINDERS },
  };
  saveLocalStore();
  return { profile, userId };
}

async function loginOrCreateGoogleUser({ email, fullName, googleIdToken }) {
  const normalizedEmail = (email || 'google.user@gmail.com').trim().toLowerCase();
  const resolvedName = (fullName || 'Maya Patel').trim();
  const firstName = resolvedName.split(/\s+/)[0] || resolvedName;
  const { isFirebaseReady, db, auth } = getFirebase();

  if (isFirebaseReady && auth && db && googleIdToken) {
    const decoded = await auth.verifyIdToken(googleIdToken);
    const uid = decoded.uid;
    const userRef = db.collection('users').doc(uid);
    const snap = await userRef.get();
    if (snap.exists) {
      return { userId: uid, profile: snap.data().profile, isNewUser: false };
    }
    const profile = {
      id: uid,
      fullName: decoded.name || resolvedName,
      firstName: (decoded.name || resolvedName).split(/\s+/)[0],
      age: null,
      email: (decoded.email || normalizedEmail).toLowerCase(),
      phone: decoded.phone_number || '',
      emergencyContact: '',
      authProvider: 'google',
      goal: 'Move with less pain',
      bodyArea: 'Right knee',
      startingDiscomfort: 4,
      onboardingCompleted: false,
      twoFactorEnabled: false,
      createdAt: new Date().toISOString(),
    };
    await userRef.set({ profile, plan: DEFAULT_PLAN });
    await userRef.collection('settings').doc('reminders').set(DEFAULT_REMINDERS);
    return { userId: uid, profile, isNewUser: true };
  }

  const store = loadLocalStore();
  const existing = Object.values(store.users).find(
    (u) => (u.profile.email || '').toLowerCase() === normalizedEmail
  );
  if (existing) {
    existing.lastLoginAt = new Date().toISOString();
    existing.failedLoginAttempts = 0;
    existing.lockedUntil = null;
    saveLocalStore();
    return { userId: existing.profile.id, profile: existing.profile, isNewUser: false };
  }

  const userId = createId('google');
  const profile = {
    id: userId,
    fullName: resolvedName,
    firstName,
    age: null,
    email: normalizedEmail,
    phone: '',
    emergencyContact: '',
    authProvider: 'google',
    goal: 'Move with less pain',
    bodyArea: 'Right knee',
    startingDiscomfort: 4,
    onboardingCompleted: false,
    twoFactorEnabled: false,
    createdAt: new Date().toISOString(),
  };
  store.users[userId] = {
    profile,
    passwordHash: null,
    failedLoginAttempts: 0,
    lockedUntil: null,
    lastLoginAt: new Date().toISOString(),
    plan: JSON.parse(JSON.stringify(DEFAULT_PLAN)),
    checkIns: JSON.parse(JSON.stringify(DEFAULT_CHECK_INS)),
    visits: JSON.parse(JSON.stringify(DEFAULT_VISITS)),
    messages: JSON.parse(JSON.stringify(DEFAULT_MESSAGES)),
    reminders: { ...DEFAULT_REMINDERS },
  };
  saveLocalStore();
  return { userId, profile, isNewUser: true };
}

async function findUserByIdentifier(identifier) {
  const raw = (identifier || '').trim();
  const normalizedEmail = raw.toLowerCase();
  const normalizedPhone = raw.replace(/\s+/g, '');
  const { isFirebaseReady, db } = getFirebase();

  if (isFirebaseReady && db) {
    const field = raw.includes('@') ? 'profile.email' : 'profile.phone';
    const value = raw.includes('@') ? normalizedEmail : raw;
    const snapshot = await db
      .collection('users')
      .where(field, '==', value)
      .limit(1)
      .get();
    if (snapshot.empty) return null;
    const doc = snapshot.docs[0];
    return { id: doc.id, ...doc.data() };
  }

  const store = loadLocalStore();
  const entry = Object.values(store.users).find((u) => {
    const emailMatch = (u.profile.email || '').toLowerCase() === normalizedEmail;
    const phoneMatch =
      normalizedPhone.length >= 6 &&
      (u.profile.phone || '').replace(/\s+/g, '') === normalizedPhone;
    return emailMatch || phoneMatch;
  });
  return entry ? { id: entry.profile.id, ...entry } : null;
}

function recordLoginResult(userId, success) {
  const store = loadLocalStore();
  const user = store.users[userId];
  if (!user) return;
  if (success) {
    user.failedLoginAttempts = 0;
    user.lockedUntil = null;
    user.lastLoginAt = new Date().toISOString();
  } else {
    user.failedLoginAttempts = (user.failedLoginAttempts || 0) + 1;
    if (user.failedLoginAttempts >= 5) {
      user.lockedUntil = Date.now() + 5 * 60 * 1000; // 5-minute cooldown
    }
  }
  saveLocalStore();
}

async function findUserByEmail(email) {
  return findUserByIdentifier(email);
}

async function getProfile(userId) {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const snap = await db.collection('users').doc(userId).get();
    if (!snap.exists) return null;
    return snap.data().profile;
  }
  return getOrCreateLocalUser(userId).profile;
}

async function updateProfile(userId, patch) {
  const { isFirebaseReady, db } = getFirebase();
  const sanitized = { ...patch };
  if (sanitized.fullName) {
    sanitized.firstName = sanitized.fullName.trim().split(/\s+/)[0] || sanitized.fullName.trim();
  }

  if (isFirebaseReady && db) {
    const ref = db.collection('users').doc(userId);
    const updateMap = {};
    for (const [k, v] of Object.entries(sanitized)) {
      updateMap[`profile.${k}`] = v;
    }
    await ref.update(updateMap);
    const updated = await ref.get();
    return updated.data().profile;
  }

  const user = getOrCreateLocalUser(userId);
  user.profile = { ...user.profile, ...sanitized };
  saveLocalStore();
  return user.profile;
}

async function getPlan(userId) {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const snap = await db.collection('users').doc(userId).get();
    return snap.exists && snap.data().plan ? snap.data().plan : DEFAULT_PLAN;
  }
  return getOrCreateLocalUser(userId).plan;
}

async function completeExercise(userId, exerciseId, completed = true) {
  const plan = await getPlan(userId);
  const updatedExercises = plan.exercises.map((exercise) =>
    exercise.id === exerciseId ? { ...exercise, completed } : exercise
  );
  const allDone = updatedExercises.every((e) => e.completed);
  const updatedPlan = {
    ...plan,
    exercises: updatedExercises,
    completedSessionsThisWeek: allDone
      ? Math.min(plan.totalSessionsThisWeek, Math.max(plan.completedSessionsThisWeek, plan.totalSessionsThisWeek))
      : plan.completedSessionsThisWeek,
  };

  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    await db.collection('users').doc(userId).update({ plan: updatedPlan });
    return updatedPlan;
  }

  const user = getOrCreateLocalUser(userId);
  user.plan = updatedPlan;
  saveLocalStore();
  return updatedPlan;
}

async function resetSession(userId) {
  const plan = await getPlan(userId);
  const updatedPlan = {
    ...plan,
    exercises: plan.exercises.map((e, i) => ({ ...e, completed: i === 0 })),
  };

  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    await db.collection('users').doc(userId).update({ plan: updatedPlan });
    return updatedPlan;
  }

  const user = getOrCreateLocalUser(userId);
  user.plan = updatedPlan;
  saveLocalStore();
  return updatedPlan;
}

async function listCheckIns(userId) {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const snap = await db
      .collection('users')
      .doc(userId)
      .collection('checkIns')
      .orderBy('createdAt', 'desc')
      .get();
    return snap.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
  }
  const user = getOrCreateLocalUser(userId);
  return [...user.checkIns].sort((a, b) => b.createdAt.localeCompare(a.createdAt));
}

async function addCheckIn(userId, payload) {
  const now = new Date();
  const entry = {
    id: createId('ci'),
    dateLabel: payload.dateLabel || now.toLocaleDateString('en-GB', { weekday: 'short', day: 'numeric', month: 'short' }),
    shortDateLabel: payload.shortDateLabel || now.toLocaleDateString('en-GB', { day: 'numeric', month: 'short' }),
    isoDate: payload.isoDate || now.toISOString().slice(0, 10),
    discomfort: Number(payload.discomfort),
    movement: payload.movement || 'About the same',
    note: (payload.note || '').trim() || `Movement felt ${(payload.movement || 'about the same').toLowerCase()}.`,
    createdAt: now.toISOString(),
  };

  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    await db.collection('users').doc(userId).collection('checkIns').doc(entry.id).set(entry);
    return entry;
  }

  const user = getOrCreateLocalUser(userId);
  user.checkIns.unshift(entry);
  saveLocalStore();
  return entry;
}

async function getTherapist() {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const snap = await db.collection('therapists').doc(DEFAULT_THERAPIST.id).get();
    return snap.exists ? snap.data() : DEFAULT_THERAPIST;
  }
  const store = loadLocalStore();
  return store.therapists[DEFAULT_THERAPIST.id] || DEFAULT_THERAPIST;
}

async function listVisits(userId) {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const snap = await db
      .collection('users')
      .doc(userId)
      .collection('visits')
      .orderBy('createdAt', 'desc')
      .get();
    return snap.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
  }
  return [...getOrCreateLocalUser(userId).visits];
}

async function createVisit(userId, payload) {
  const visit = {
    id: createId('visit'),
    type: payload.type || 'Video follow-up',
    therapistId: DEFAULT_THERAPIST.id,
    therapistName: DEFAULT_THERAPIST.name,
    dateLabel: payload.dateLabel,
    fullDateLabel: payload.fullDateLabel,
    isoDate: payload.isoDate,
    timeLabel: payload.timeLabel,
    durationMinutes: 25,
    status: 'upcoming',
    videoLink: `https://meet.kineticphysio.app/room/${createId('call')}`,
    createdAt: new Date().toISOString(),
  };

  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    await db.collection('users').doc(userId).collection('visits').doc(visit.id).set(visit);
    return visit;
  }

  const user = getOrCreateLocalUser(userId);
  user.visits = [visit, ...user.visits.map((v) => ({ ...v, status: v.status === 'upcoming' ? 'replaced' : v.status }))];
  saveLocalStore();
  return visit;
}

async function updateVisit(userId, visitId, patch) {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const ref = db.collection('users').doc(userId).collection('visits').doc(visitId);
    await ref.update(patch);
    const snap = await ref.get();
    return snap.exists ? snap.data() : null;
  }

  const user = getOrCreateLocalUser(userId);
  const idx = user.visits.findIndex((v) => v.id === visitId);
  if (idx === -1) return null;
  user.visits[idx] = { ...user.visits[idx], ...patch };
  saveLocalStore();
  return user.visits[idx];
}

async function cancelVisit(userId, visitId) {
  return updateVisit(userId, visitId, { status: 'cancelled' });
}

async function listMessages(userId) {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const snap = await db
      .collection('users')
      .doc(userId)
      .collection('messages')
      .orderBy('createdAt', 'asc')
      .get();
    return snap.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
  }
  return [...getOrCreateLocalUser(userId).messages];
}

async function sendMessage(userId, { text, senderName }) {
  const now = new Date();
  const message = {
    id: createId('msg'),
    senderRole: 'patient',
    senderName: senderName || 'Maya Patel',
    text: text.trim(),
    timeLabel: now.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' }),
    dateGroup: 'MONDAY, 14 SEPTEMBER',
    createdAt: now.toISOString(),
  };

  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    await db.collection('users').doc(userId).collection('messages').doc(message.id).set(message);
    return message;
  }

  const user = getOrCreateLocalUser(userId);
  user.messages.push(message);
  saveLocalStore();
  return message;
}

async function getReminders(userId) {
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    const snap = await db
      .collection('users')
      .doc(userId)
      .collection('settings')
      .doc('reminders')
      .get();
    return snap.exists ? snap.data() : DEFAULT_REMINDERS;
  }
  return { ...getOrCreateLocalUser(userId).reminders };
}

async function updateReminders(userId, patch) {
  const current = await getReminders(userId);
  const updated = { ...current, ...patch };
  const { isFirebaseReady, db } = getFirebase();
  if (isFirebaseReady && db) {
    await db.collection('users').doc(userId).collection('settings').doc('reminders').set(updated);
    return updated;
  }
  const user = getOrCreateLocalUser(userId);
  user.reminders = updated;
  saveLocalStore();
  return updated;
}

async function seedFirestoreIfConfigured() {
  const { isFirebaseReady, db } = getFirebase();
  if (!isFirebaseReady || !db) {
    loadLocalStore();
    return { mode: 'local-json', seeded: true };
  }

  await db.collection('therapists').doc(DEFAULT_THERAPIST.id).set(DEFAULT_THERAPIST, { merge: true });
  const userRef = db.collection('users').doc(DEFAULT_USER_ID);
  const userSnap = await userRef.get();
  if (!userSnap.exists) {
    const seed = buildSeedState().users[DEFAULT_USER_ID];
    await userRef.set({ profile: seed.profile, plan: seed.plan });
    const batch = db.batch();
    seed.checkIns.forEach((ci) => batch.set(userRef.collection('checkIns').doc(ci.id), ci));
    seed.visits.forEach((v) => batch.set(userRef.collection('visits').doc(v.id), v));
    seed.messages.forEach((m) => batch.set(userRef.collection('messages').doc(m.id), m));
    batch.set(userRef.collection('settings').doc('reminders'), seed.reminders);
    await batch.commit();
  }
  return { mode: 'firebase-firestore', seeded: true };
}

module.exports = {
  verifyPassword,
  createUserAccount,
  loginOrCreateGoogleUser,
  findUserByIdentifier,
  findUserByEmail,
  recordLoginResult,
  getProfile,
  updateProfile,
  getPlan,
  completeExercise,
  resetSession,
  listCheckIns,
  addCheckIn,
  getTherapist,
  listVisits,
  createVisit,
  updateVisit,
  cancelVisit,
  listMessages,
  sendMessage,
  getReminders,
  updateReminders,
  seedFirestoreIfConfigured,
};
