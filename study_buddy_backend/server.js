const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();

// ── Middleware ─────────────────────────────────────────────
app.use(cors({
  origin: '*',  // Allow all origins including emulator
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// ── Health check route ─────────────────────────────────────
// Visit http://localhost:3000/health to confirm server works
app.get('/health', (req, res) => {
  res.json({ status: 'Server is running!', time: new Date() });
});

// ── Routes ─────────────────────────────────────────────────
app.use('/api/auth',     require('./routes/auth'));
app.use('/api/ai',       require('./routes/ai'));
app.use('/api/quiz',     require('./routes/quiz'));
app.use('/api/schedule', require('./routes/schedule'));
app.use('/api/upload',   require('./routes/upload'));
app.use('/api/notes',    require('./routes/notes'));

// ── Global error handler ───────────────────────────────────
app.use((err, req, res, next) => {
  console.error('Server error:', err.message);
  res.status(500).json({ error: 'Internal server error: ' + err.message });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`✅ Server running on port ${PORT}`);
  console.log(`✅ Health check: http://localhost:${PORT}/health`);
});