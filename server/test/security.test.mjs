import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { writeFile, mkdir, mkdtemp, rm, symlink } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import http from 'node:http';

async function fixture(t, options = {}) {
  const root = await mkdtemp(join(tmpdir(), 'replog-security-'));
  const staticDir = join(root, 'public');
  await mkdir(staticDir);
  await writeFile(join(staticDir, 'index.html'), '<p>RepLog test</p>');
  await writeFile(join(staticDir, 'hidden.txt'), 'synthetic-only');
  await writeFile(join(root, 'private.json'), '{"test":"private"}');
  await symlink(join(root, 'private.json'), join(staticDir, 'linked.json'));
  const token = 'synthetic-local-test-token-123456789';
  const child = spawn(process.execPath, [fileURLToPath(new URL('../index.mjs', import.meta.url))], {
    env: { ...process.env, HOST: '127.0.0.1', PORT: '0', DATA_DIR: join(root, 'data'),
      STATIC_DIR: staticDir, SYNC_TOKEN: token, CORS_ORIGINS: 'https://allowed.example',
      OLLAMA_URL: '', OLLAMA_MODEL: '', ...options },
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  t.after(async () => {
    if (child.exitCode == null && child.signalCode == null) {
      const exited = new Promise(resolve => child.once('exit', resolve));
      child.kill();
      await exited;
    }
    await rm(root, { recursive: true, force: true });
  });
  const port = await new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error('server startup timeout')), 10_000);
    child.stdout.on('data', data => {
      const match = String(data).match(/listening on 127\.0\.0\.1:(\d+)/);
      if (match) { clearTimeout(timer); resolve(match[1]); }
    });
    child.on('exit', code => { clearTimeout(timer); reject(new Error('server exited ' + code)); });
    child.on('error', error => { clearTimeout(timer); reject(error); });
  });
  return { url: 'http://127.0.0.1:' + port, headers: { Authorization: 'Bearer ' + token, 'Content-Type': 'application/json' } };
}

test('rejects disallowed browser origins and serves only permitted static files', async t => {
  const { url, headers } = await fixture(t);
  const api = url + '/api/sync';
  assert.equal((await fetch(api, { headers: { ...headers, Origin: 'https://other.example' } })).status, 403);
  const allowed = await fetch(api, { headers: { ...headers, Origin: 'https://allowed.example' } });
  assert.equal(allowed.status, 200);
  assert.equal(allowed.headers.get('access-control-allow-origin'), 'https://allowed.example');
  assert.equal((await fetch(url + '/')).status, 200);
  assert.equal((await fetch(url + '/linked.json')).status, 404);
  assert.equal((await fetch(url + '/hidden.txt')).status, 404);
});

test('rejects malformed or oversized JSON without changing the saved state', async t => {
  const { url, headers } = await fixture(t);
  const put = (body, extra = {}) => fetch(url + '/api/sync', { method: 'PUT', headers: { ...headers, ...extra }, body });
  assert.equal((await put('{}', { 'Content-Type': 'application/json-invalid' })).status, 415);
  for (const body of ['null', '[]', '{', '{"expectedRevision":9007199254740992}']) {
    assert.equal((await put(body)).status, 400);
  }
  // A declared oversized body is rejected before receiving it in memory.
  const largeStatus = await new Promise((resolve, reject) => {
    const req = http.request(url + '/api/recognize', {
      method: 'POST', headers: { ...headers, 'Content-Length': 3_100_001 },
    }, res => { res.resume(); resolve(res.statusCode); });
    req.on('error', reject);
    req.end();
  });
  assert.equal(largeStatus, 413);
  const state = await (await fetch(url + '/api/sync', { headers })).json();
  assert.equal(state.revision, 0);
});

test('does not follow a recognition redirect or expose malformed upstream content', async t => {
  let redirected = 0, mode = 'redirect';
  const upstream = http.createServer((req, res) => {
    req.resume();
    if (req.url === '/redirected') { redirected++; return res.end('unexpected'); }
    if (mode === 'redirect') { res.writeHead(307, { Location: '/redirected' }); return res.end(); }
    res.setHeader('Content-Type', 'application/json');
    res.end(JSON.stringify({ message: { content: 'null' } }));
  });
  await new Promise(resolve => upstream.listen(0, '127.0.0.1', resolve));
  t.after(() => new Promise(resolve => upstream.close(resolve)));
  const { url, headers } = await fixture(t, { OLLAMA_URL: 'http://127.0.0.1:' + upstream.address().port, OLLAMA_MODEL: 'test-model' });
  const request = () => fetch(url + '/api/recognize', { method: 'POST', headers, body: JSON.stringify({ image: 'data:image/png;base64,AAAA' }) });
  assert.equal((await request()).status, 502);
  assert.equal(redirected, 0);
  mode = 'invalid';
  const response = await request();
  assert.equal(response.status, 502);
  assert.equal((await response.json()).error, 'Lokales KI-Modell nicht erreichbar oder ungültige Antwort.');
});
