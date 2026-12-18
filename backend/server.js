require('dotenv').config();
const app = require('./src/app');
const connectDB = require('./src/config/database');

const PORT = process.env.PORT || 5000;
const DB_RETRY_MS = 5000;

// Open the port first. The host (Render) only routes traffic once the port is
// bound, and a slow or failed database connection must not stop the server from
// waking up: a dead server answers through the host's proxy with no CORS
// headers, which the browser reports as a CORS error.
app.listen(PORT, '0.0.0.0', () => {
  console.log(`[Server] Expense Tracker API running on http://localhost:${PORT}/api/v1`);
  console.log(`[Server] Environment: ${process.env.NODE_ENV || 'development'}`);
});

// Connect to MongoDB in the background and keep retrying until it succeeds.
// Until then, queries wait briefly (Mongoose buffering) and then fail with a
// normal JSON error instead of the whole process exiting.
const connectWithRetry = () => {
  connectDB().catch((err) => {
    console.error(
      `[Server] Database connection failed: ${err.message}. Retrying in ${DB_RETRY_MS / 1000}s`
    );
    setTimeout(connectWithRetry, DB_RETRY_MS);
  });
};
connectWithRetry();

// Log instead of dying on a stray rejected promise.
process.on('unhandledRejection', (reason) => {
  console.error('[Server] Unhandled promise rejection:', reason);
});
