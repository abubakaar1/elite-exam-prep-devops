// Elite Exam Prep - Backend API (Express + PostgreSQL)
// 3-tier DevOps lab exam: Frontend -> Backend/API -> Database
const express = require('express');
const cors = require('cors');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 5000;
app.use(cors());
app.use(express.json());

// ---- Database layer -------------------------------------------------------
let pool = null;
let dbStatus = 'fallback (in-memory seed)';
const seedSubjects = [
  { id: 1, name: 'Mathematics', level: 'A Level', code: '9709' },
  { id: 2, name: 'Physics', level: 'A Level', code: '9702' },
  { id: 3, name: 'Chemistry', level: 'A Level', code: '9701' },
  { id: 4, name: 'Biology', level: 'IGCSE', code: '0610' },
  { id: 5, name: 'Computer Science', level: 'IGCSE', code: '0478' },
  { id: 6, name: 'Mathematics', level: 'IB', code: 'MAA-HL' },
];
let seedPapers = [
  { id: 1, subject: 'Mathematics', level: 'A Level', year: 2025, session: 'May/June', paper_type: 'Question Paper', variant: 'P1' },
  { id: 2, subject: 'Mathematics', level: 'A Level', year: 2025, session: 'May/June', paper_type: 'Mark Scheme', variant: 'P1' },
  { id: 3, subject: 'Physics', level: 'A Level', year: 2024, session: 'Oct/Nov', paper_type: 'Question Paper', variant: 'P2' },
  { id: 4, subject: 'Chemistry', level: 'A Level', year: 2024, session: 'May/June', paper_type: 'Question Paper', variant: 'P1' },
  { id: 5, subject: 'Computer Science', level: 'IGCSE', year: 2025, session: 'Feb/March', paper_type: 'Question Paper', variant: 'P1' },
  { id: 6, subject: 'Biology', level: 'IGCSE', year: 2023, session: 'Oct/Nov', paper_type: 'Mark Scheme', variant: 'P2' },
  { id: 7, subject: 'Mathematics', level: 'IB', year: 2025, session: 'May', paper_type: 'Question Paper', variant: 'P1' },
  { id: 8, subject: 'Physics', level: 'A Level', year: 2023, session: 'May/June', paper_type: 'Mark Scheme', variant: 'P4' },
];

async function initDb(retries = 10) {
  if (!process.env.DATABASE_URL) { console.log('DATABASE_URL not set, using in-memory seed'); return; }
  const { Pool } = require('pg');
  pool = new Pool({ connectionString: process.env.DATABASE_URL });
  for (let i = 1; i <= retries; i++) {
    try {
      await pool.query('SELECT 1');
      dbStatus = 'connected (PostgreSQL)';
      console.log('Connected to PostgreSQL');
      return;
    } catch (e) {
      console.log(`DB not ready (attempt ${i}/${retries}): ${e.message}`);
      await new Promise(r => setTimeout(r, 3000));
    }
  }
  dbStatus = 'fallback (DB unreachable)';
  pool = null;
}

async function query(sql, params, fallback) {
  if (pool) { const r = await pool.query(sql, params); return r.rows; }
  return fallback();
}

// ---- API routes -----------------------------------------------------------
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', service: 'elite-exam-prep-backend', database: dbStatus, time: new Date().toISOString() });
});

app.get('/api/subjects', async (req, res) => {
  try {
    const rows = await query('SELECT * FROM subjects ORDER BY id', [], () => seedSubjects);
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/papers', async (req, res) => {
  const { search = '', level = '' } = req.query;
  try {
    const rows = await query(
      `SELECT p.id, s.name AS subject, s.level, p.year, p.session, p.paper_type, p.variant
       FROM papers p JOIN subjects s ON s.id = p.subject_id
       WHERE ($1 = '' OR s.name ILIKE '%' || $1 || '%')
         AND ($2 = '' OR s.level = $2)
       ORDER BY p.year DESC, p.id`,
      [search, level],
      () => seedPapers.filter(p =>
        (!search || p.subject.toLowerCase().includes(search.toLowerCase())) &&
        (!level || p.level === level))
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.post('/api/papers', async (req, res) => {
  const { subject, level, year, session, paper_type, variant } = req.body || {};
  if (!subject || !year || !paper_type) {
    return res.status(400).json({ error: 'subject, year and paper_type are required' });
  }
  try {
    if (pool) {
      const s = await pool.query(
        'INSERT INTO subjects(name, level, code) VALUES($1,$2,$3) ON CONFLICT(name, level) DO UPDATE SET name=EXCLUDED.name RETURNING id',
        [subject, level || 'A Level', 'CUSTOM']);
      const r = await pool.query(
        'INSERT INTO papers(subject_id, year, session, paper_type, variant) VALUES($1,$2,$3,$4,$5) RETURNING id',
        [s.rows[0].id, year, session || 'May/June', paper_type, variant || 'P1']);
      return res.status(201).json({ id: r.rows[0].id, subject, level, year, session, paper_type, variant });
    }
    const paper = { id: seedPapers.length + 1, subject, level: level || 'A Level', year: Number(year), session: session || 'May/June', paper_type, variant: variant || 'P1' };
    seedPapers.unshift(paper);
    res.status(201).json(paper);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/stats', async (req, res) => {
  try {
    if (pool) {
      const r = await pool.query(`SELECT
        (SELECT COUNT(*)::int FROM subjects) AS subjects,
        (SELECT COUNT(*)::int FROM papers) AS papers,
        (SELECT COUNT(DISTINCT level)::int FROM subjects) AS levels`);
      return res.json({ ...r.rows[0], database: dbStatus });
    }
    res.json({ subjects: seedSubjects.length, papers: seedPapers.length, levels: 3, database: dbStatus });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Demo login (for Selenium form test). Demo account: student@elite.edu / exam123
app.post('/api/login', (req, res) => {
  const { email, password } = req.body || {};
  if (email === 'student@elite.edu' && password === 'exam123') {
    return res.json({ message: 'Login successful', user: { name: 'Demo Student', email } });
  }
  res.status(401).json({ error: 'Invalid email or password' });
});

// Serve frontend locally (in Docker, Nginx serves it and proxies /api here)
const frontendDir = path.join(__dirname, '..', 'frontend');
if (fs.existsSync(path.join(frontendDir, 'index.html'))) {
  app.use(express.static(frontendDir));
}

if (require.main === module) {
  initDb().then(() => app.listen(PORT, () => console.log(`Backend listening on port ${PORT}`)));
}
module.exports = app;
