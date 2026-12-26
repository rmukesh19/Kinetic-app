require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const { initFirebase } = require('./config/firebase');
const { seedFirestoreIfConfigured } = require('./services/database');
const apiRoutes = require('./routes/api');
const { errorHandler } = require('./middleware/errorHandler');

const PORT = Number(process.env.PORT) || 4000;
const app = express();

app.use(helmet());
app.use(compression());
app.use(
  cors({
    origin: process.env.CORS_ORIGIN || '*',
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  })
);
app.use(express.json({ limit: '1mb' }));

app.use(apiRoutes);
app.use(errorHandler);

async function start() {
  const { isFirebaseReady } = initFirebase();
  const seedInfo = await seedFirestoreIfConfigured();

  app.listen(PORT, () => {
    console.log(
      `Kinetic Physio API running on http://localhost:${PORT} (mode: ${
        isFirebaseReady ? 'Firebase Firestore' : 'Local JSON fallback'
      }, store: ${seedInfo.mode})`
    );
  });
}

start().catch((error) => {
  console.error('Failed to start server:', error);
  process.exit(1);
});
