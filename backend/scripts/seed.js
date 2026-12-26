require('dotenv').config();
const { initFirebase } = require('../src/config/firebase');
const { seedFirestoreIfConfigured } = require('../src/services/database');

async function run() {
  initFirebase();
  const result = await seedFirestoreIfConfigured();
  console.log('Seed complete:', result);
  process.exit(0);
}

run().catch((err) => {
  console.error('Seed failed:', err);
  process.exit(1);
});
