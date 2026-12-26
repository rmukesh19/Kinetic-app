const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');

let firestoreDb = null;
let firebaseAuth = null;
let isFirebaseReady = false;

function initFirebase() {
  if (process.env.USE_LOCAL_DB === 'true') {
    return { isFirebaseReady: false, db: null, auth: null };
  }

  try {
    let credential = null;

    if (process.env.FIREBASE_SERVICE_ACCOUNT_PATH) {
      const resolvedPath = path.resolve(process.env.FIREBASE_SERVICE_ACCOUNT_PATH);
      if (fs.existsSync(resolvedPath)) {
        const serviceAccount = JSON.parse(fs.readFileSync(resolvedPath, 'utf8'));
        credential = admin.credential.cert(serviceAccount);
      }
    } else if (
      process.env.FIREBASE_PROJECT_ID &&
      process.env.FIREBASE_CLIENT_EMAIL &&
      process.env.FIREBASE_PRIVATE_KEY
    ) {
      credential = admin.credential.cert({
        projectId: process.env.FIREBASE_PROJECT_ID,
        clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
        privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n'),
      });
    }

    if (credential) {
      if (!admin.apps.length) {
        admin.initializeApp({ credential });
      }
      firestoreDb = admin.firestore();
      firestoreDb.settings({ ignoreUndefinedProperties: true });
      firebaseAuth = admin.auth();
      isFirebaseReady = true;
    }
  } catch (error) {
    console.warn('[firebase] Could not initialize Firebase Admin SDK:', error.message);
    isFirebaseReady = false;
  }

  return { isFirebaseReady, db: firestoreDb, auth: firebaseAuth };
}

module.exports = {
  initFirebase,
  getFirebase: () => ({ isFirebaseReady, db: firestoreDb, auth: firebaseAuth }),
};
