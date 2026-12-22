// Frontend logic: talks to backend API at /api (Nginx proxies it in Docker/K8s)
const API = '/api';

async function loadStats() {
  try {
    const r = await fetch(`${API}/stats`);
    const s = await r.json();
    document.getElementById('stat-subjects').textContent = s.subjects;
    document.getElementById('stat-papers').textContent = s.papers;
    document.getElementById('stat-levels').textContent = s.levels;
    document.getElementById('stat-db').textContent = s.database.includes('PostgreSQL') ? 'PostgreSQL' : 'Seed';
    document.getElementById('api-status').textContent = `✅ Backend API connected | Database: ${s.database}`;
  } catch (e) {
    document.getElementById('api-status').textContent = '❌ Backend API not reachable';
  }
}

async function loadPapers() {
  const search = document.getElementById('search-input').value;
  const level = document.getElementById('level-filter').value;
  const r = await fetch(`${API}/papers?search=${encodeURIComponent(search)}&level=${encodeURIComponent(level)}`);
  const papers = await r.json();
  const body = document.getElementById('papers-body');
  body.innerHTML = papers.length
    ? papers.map(p => `<tr><td>${p.subject}</td><td>${p.level}</td><td>${p.year}</td><td>${p.session}</td><td>${p.paper_type}</td><td>${p.variant}</td></tr>`).join('')
    : '<tr><td colspan="6">No papers found</td></tr>';
}

document.getElementById('search-btn').addEventListener('click', loadPapers);
document.getElementById('search-input').addEventListener('keyup', e => { if (e.key === 'Enter') loadPapers(); });

document.getElementById('add-form').addEventListener('submit', async e => {
  e.preventDefault();
  const r = await fetch(`${API}/papers`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      subject: document.getElementById('add-subject').value,
      level: document.getElementById('add-level').value,
      year: document.getElementById('add-year').value,
      paper_type: document.getElementById('add-type').value,
      session: 'May/June', variant: 'P1'
    })
  });
  document.getElementById('add-msg').textContent = r.ok ? '✅ Paper added successfully' : '❌ Failed to add paper';
  loadPapers(); loadStats();
});

document.getElementById('login-form').addEventListener('submit', async e => {
  e.preventDefault();
  const r = await fetch(`${API}/login`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      email: document.getElementById('login-email').value,
      password: document.getElementById('login-password').value
    })
  });
  const data = await r.json();
  document.getElementById('login-msg').textContent = r.ok ? `✅ ${data.message} - Welcome, ${data.user.name}` : `❌ ${data.error}`;
});

loadStats();
loadPapers();
