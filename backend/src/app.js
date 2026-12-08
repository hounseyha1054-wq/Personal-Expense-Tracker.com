const express = require('express');
const path = require('path');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const morgan = require('morgan');
const routes = require('./routes');
const errorHandler = require('./middleware/errorHandler');

const app = express();

// The API runs behind one reverse proxy (Render). Trust it so req.ip is the real client
// address; otherwise rate limiting treats every user as the same IP.
app.set('trust proxy', 1);

// Security headers with Helmet (allow cross-origin loading of avatar images)
app.use(
  helmet({
    crossOriginResourcePolicy: { policy: 'cross-origin' },
  })
);

// Serve static uploaded files (e.g. user avatars)
// Avatars are public images. The web app (Flutter CanvasKit) can only draw a
// cross-origin image when the response carries a CORS header, so allow any
// origin to read these files. The API itself keeps the strict allow-list below.
app.use('/uploads', cors(), express.static(path.join(__dirname, '../uploads')));

// CORS Configuration with Security Fix
const configuredOrigins = process.env.CORS_ORIGIN
  ? process.env.CORS_ORIGIN.split(',').map((o) => o.trim())
  : [];

// Security Fix: Validate no wildcards in production
if (process.env.NODE_ENV === 'production' && configuredOrigins.includes('*')) {
  throw new Error(
    'CORS_ORIGIN cannot use wildcard (*) in production. ' +
    'Please specify explicit allowed origins.'
  );
}

// Set environment-specific defaults
const allowedOrigins = configuredOrigins.length > 0 
  ? configuredOrigins 
  : (process.env.NODE_ENV === 'production' 
      ? [] // No default in production - must be explicit
      : ['http://localhost:3000', 'http://127.0.0.1:3000']); // Dev defaults

app.use(
  cors({
    origin: (origin, callback) => {
      // Allow requests with no origin (mobile apps, server-to-server)
      if (!origin) return callback(null, true);

      // Check if origin is in whitelist
      if (allowedOrigins.includes(origin)) {
        return callback(null, true);
      }

      // In development, also allow localhost/127.0.0.1 with any port
      if (process.env.NODE_ENV !== 'production') {
        if (/^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)) {
          return callback(null, true);
        }
      }

      // Reject all other origins
      return callback(new Error('Not allowed by CORS'));
    },
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS', 'PATCH'],
    allowedHeaders: [
      'Content-Type',
      'Authorization',
      'X-Requested-With',
      'Accept',
      'Origin',
    ],
    credentials: true,
    optionsSuccessStatus: 200,
  })
);

// Pre-flight support across all routes
app.options('*', cors());

// Global Rate Limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 300, // max 300 requests per window per IP
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: 'Too many requests from this IP, please try again after 15 minutes',
  },
});
app.use(limiter);

// Security Fix: Strict Rate Limiting for Authentication Endpoints
// Only failed attempts count: the app calls /auth/sync and /auth/me on every launch,
// so counting successful calls would lock out normal users (and shared networks).
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 20, // Max 20 failed requests per window per IP for auth endpoints
  skipSuccessfulRequests: true,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: 'Too many authentication attempts. Please try again after 15 minutes.',
  },
});

// Apply stricter rate limiting to auth routes
app.use('/api/v1/auth', authLimiter);

// Body parsing
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true, limit: '1mb' }));

// Logging
if (process.env.NODE_ENV !== 'test') {
  app.use(morgan('dev'));
}

// Mount API v1 routes
app.use('/api/v1', routes);

// 404 Route Handler
app.use('*', (req, res) => {
  res.status(404).json({
    success: false,
    message: `API endpoint not found: ${req.method} ${req.originalUrl}`,
  });
});

// Centralized Error Handling Middleware
app.use(errorHandler);

module.exports = app;
