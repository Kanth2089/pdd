/**
 * StudyTime AI — Node.js Express Backend
 * Acts as an API proxy layer between Flutter and the Python AI engine.
 * Provides REST endpoints for chat, profile, timetable, progress, and exams.
 * 
 * Architecture:
 * Flutter → Node.js (port 3000) → Python FastAPI (port 8001) → MySQL (pdd)
 */

const express      = require('express');
const cors         = require('cors');
const bodyParser   = require('body-parser');
const morgan       = require('morgan');

// Route modules
const chatRoutes      = require('./routes/chat');
const profileRoutes   = require('./routes/profile');
const timetableRoutes = require('./routes/timetable');
const progressRoutes  = require('./routes/progress');
const examRoutes      = require('./routes/exams');

// Middleware
const authMiddleware = require('./middleware/authMiddleware');

const app  = express();
const PORT = process.env.PORT || 3000;

// ── Global Middleware ──────────────────────────────────────────────────────────
app.use(cors({ origin: '*', methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'] }));
app.use(bodyParser.json({ limit: '5mb' }));
app.use(bodyParser.urlencoded({ extended: true }));
app.use(morgan('combined'));

// ── Health Check ──────────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    name:    'StudyTime AI Node.js Backend',
    version: '2.0.0',
    status:  'running',
    python_engine: 'http://127.0.0.1:8001',
    endpoints: [
      'POST /api/chat',
      'GET  /api/profile/:userId',
      'POST /api/timetable/generate',
      'GET  /api/timetable/:userId',
      'GET  /api/progress/:userId',
      'GET  /api/exams',
      'GET  /api/health',
    ],
  });
});

app.get('/api/health', async (req, res) => {
  const nlpService = require('./services/nlpService');
  const nlpStatus  = await nlpService.getHealth().catch(() => ({ status: 'unreachable' }));
  res.json({
    node_server: 'ok',
    python_engine: nlpStatus,
    timestamp: new Date().toISOString(),
  });
});

// ── Routes ─────────────────────────────────────────────────────────────────────
// Auth middleware validates that userId is present in the request
app.use('/api/chat',      authMiddleware, chatRoutes);
app.use('/api/profile',   authMiddleware, profileRoutes);
app.use('/api/timetable', authMiddleware, timetableRoutes);
app.use('/api/progress',  authMiddleware, progressRoutes);
app.use('/api/exams',     authMiddleware, examRoutes);

// ── Global Error Handler ──────────────────────────────────────────────────────
app.use((err, req, res, next) => {
  console.error('[ERROR]', err.message);
  res.status(500).json({
    success: false,
    error:   'Internal server error',
    message: err.message,
  });
});

// ── 404 Handler ───────────────────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ success: false, error: 'Endpoint not found' });
});

// ── Start Server ──────────────────────────────────────────────────────────────
app.listen(PORT, '127.0.0.1', () => {
  console.log('='.repeat(60));
  console.log(`  StudyTime AI Node.js Server`);
  console.log(`  Listening on http://127.0.0.1:${PORT}`);
  console.log(`  Python AI Engine: http://127.0.0.1:8001`);
  console.log('='.repeat(60));
});

module.exports = app;
