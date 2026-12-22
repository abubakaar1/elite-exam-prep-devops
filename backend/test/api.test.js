// Automated API tests - run in CI/CD pipeline (npm test)
const http = require('http');
process.env.PORT = 0;
const app = require('../server');

function req(server, method, path, body) {
  return new Promise((resolve, reject) => {
    const { port } = server.address();
    const data = body ? JSON.stringify(body) : null;
    const r = http.request({ host: '127.0.0.1', port, path, method,
      headers: { 'Content-Type': 'application/json', ...(data ? { 'Content-Length': Buffer.byteLength(data) } : {}) } },
      res => { let b = ''; res.on('data', c => b += c); res.on('end', () => resolve({ status: res.statusCode, body: JSON.parse(b || '{}') })); });
    r.on('error', reject);
    if (data) r.write(data);
    r.end();
  });
}

(async () => {
  const server = app.listen(0);
  let passed = 0, failed = 0;
  const check = (name, cond) => { console.log(`${cond ? 'PASS' : 'FAIL'}: ${name}`); cond ? passed++ : failed++; };
  try {
    let r = await req(server, 'GET', '/api/health');
    check('GET /api/health returns ok', r.status === 200 && r.body.status === 'ok');
    r = await req(server, 'GET', '/api/subjects');
    check('GET /api/subjects returns subjects', r.status === 200 && Array.isArray(r.body) && r.body.length >= 3);
    r = await req(server, 'GET', '/api/papers');
    check('GET /api/papers returns papers', r.status === 200 && r.body.length >= 3);
    r = await req(server, 'GET', '/api/papers?search=Physics');
    check('GET /api/papers?search=Physics filters', r.body.every(p => p.subject === 'Physics'));
    r = await req(server, 'POST', '/api/login', { email: 'student@elite.edu', password: 'exam123' });
    check('POST /api/login valid credentials', r.status === 200);
    r = await req(server, 'POST', '/api/login', { email: 'x@y.z', password: 'wrong' });
    check('POST /api/login invalid credentials rejected', r.status === 401);
    r = await req(server, 'GET', '/api/stats');
    check('GET /api/stats returns counts', r.status === 200 && r.body.papers >= 3);
  } finally { server.close(); }
  console.log(`\nTests: ${passed} passed, ${failed} failed`);
  process.exit(failed ? 1 : 0);
})();
