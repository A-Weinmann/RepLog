import http from 'node:http';
import { DatabaseSync } from 'node:sqlite';
import { createHash, timingSafeEqual } from 'node:crypto';
import { mkdirSync, realpathSync, statSync, createReadStream } from 'node:fs';
import { resolve, dirname, extname, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { pipeline } from 'node:stream/promises';
import { validateSnapshot, MUSCLES, TYPES } from './domain/snapshot.ts';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const DATA = resolve(process.env.DATA_DIR ?? resolve(ROOT, 'data'));
// Optional legacy web output; do not point this at source, data or secrets.
const STATIC = resolve(process.env.STATIC_DIR ?? resolve(ROOT, 'dist'));
const TOKEN = process.env.SYNC_TOKEN ?? '';
const OLLAMA_URL = process.env.OLLAMA_URL ?? '';
const OLLAMA_MODEL = process.env.OLLAMA_MODEL ?? '';
const ORIGINS = new Set((process.env.CORS_ORIGINS ?? '').split(',').map(x => x.trim()).filter(Boolean));
const LIMIT = 64 * 1024 * 1024;
const MAX_UPLOADS = 2;

process.umask(0o077);
mkdirSync(DATA, { recursive: true, mode: 0o700 });
const db = new DatabaseSync(resolve(DATA, 'replog.sqlite'));
db.exec('PRAGMA journal_mode=WAL; PRAGMA synchronous=FULL; CREATE TABLE IF NOT EXISTS snapshots (id INTEGER PRIMARY KEY CHECK(id=1), revision INTEGER NOT NULL, snapshot TEXT NOT NULL, updated_at TEXT NOT NULL)');
const get = db.prepare('SELECT revision, snapshot, updated_at FROM snapshots WHERE id=1');
const write = db.prepare('INSERT INTO snapshots(id,revision,snapshot,updated_at) VALUES(1,?,?,?) ON CONFLICT(id) DO UPDATE SET revision=excluded.revision,snapshot=excluded.snapshot,updated_at=excluded.updated_at');

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}
function getSnapshot() {
  const row = get.get();
  return row ? { revision: row.revision, snapshot: JSON.parse(row.snapshot), updatedAt: row.updated_at }
    : { revision: 0, snapshot: null, updatedAt: null };
}
function send(res, status, value) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  res.end(JSON.stringify(value));
}
const digest = s => createHash('sha256').update(s).digest();
function allowed(req) {
  return TOKEN.length >= 24 && timingSafeEqual(digest(req.headers.authorization ?? ''), digest('Bearer ' + TOKEN));
}

let activeUploads = 0;
async function withUpload(task) {
  if (activeUploads >= MAX_UPLOADS) throw new HttpError(429, 'Zu viele parallele Anfragen.');
  activeUploads++;
  try {
    return await task();
  } finally {
    activeUploads--;
  }
}

async function readJson(req, max = LIMIT) {
  const contentType = String(req.headers['content-type'] ?? '').split(';')[0].trim().toLowerCase();
  if (contentType !== 'application/json') throw new HttpError(415, 'JSON-Anfrage erforderlich.');
  if (Number(req.headers['content-length'] ?? 0) > max) throw new HttpError(413, 'Anfrage zu groß.');
  let size = 0;
  const chunks = [];
  // Do not destroy the socket before a 413 can be returned for chunked bodies.
  for await (const chunk of req.iterator({ destroyOnReturn: false })) {
    size += chunk.length;
    if (size > max) throw new HttpError(413, 'Anfrage zu groß.');
    chunks.push(chunk);
  }
  let body;
  try {
    body = JSON.parse(Buffer.concat(chunks).toString('utf8'));
  } catch {
    throw new HttpError(400, 'Ungültiges JSON.');
  }
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw new HttpError(400, 'JSON-Objekt erforderlich.');
  }
  return body;
}

const mime = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8', '.json': 'application/json',
  '.webmanifest': 'application/manifest+json', '.png': 'image/png',
  '.webp': 'image/webp', '.svg': 'image/svg+xml', '.ico': 'image/x-icon',
};

async function staticFile(req, res, path) {
  if (!['GET', 'HEAD'].includes(req.method)) return send(res, 405, { error: 'Methode nicht erlaubt.' });
  let decoded;
  try {
    decoded = decodeURIComponent(path);
  } catch {
    return send(res, 400, { error: 'Ungültiger Pfad.' });
  }
  const rel = decoded === '/' ? 'index.html' : decoded.replace(/^\/+/, '');
  const candidate = resolve(STATIC, rel);
  if (!candidate.startsWith(STATIC + sep) || rel.split(/[\\/]/).some(s => s.startsWith('.'))) {
    return send(res, 404, { error: 'Nicht gefunden.' });
  }
  let file;
  try {
    const root = realpathSync(STATIC);
    file = realpathSync(candidate);
    // Resolving symlinks prevents an accidental link to external data from being served.
    if (!file.startsWith(root + sep) || !statSync(file).isFile()) throw new Error('not a public file');
  } catch {
    return send(res, 404, { error: 'Keine Web-Oberfläche installiert oder Datei nicht gefunden.' });
  }
  if (!Object.hasOwn(mime, extname(file))) return send(res, 404, { error: 'Nicht gefunden.' });
  res.writeHead(200, {
    'Content-Type': mime[extname(file)],
    'Cache-Control': rel.startsWith('assets/') ? 'public,max-age=31536000,immutable' : 'no-cache',
    'X-Content-Type-Options': 'nosniff',
    'Content-Security-Policy': "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; connect-src 'self' https: http://localhost:* http://127.0.0.1:*; object-src 'none'; base-uri 'self'; frame-ancestors 'none'",
  });
  if (req.method === 'HEAD') return res.end();
  await pipeline(createReadStream(file), res);
}

async function recognize(body) {
  if (!OLLAMA_URL || !OLLAMA_MODEL) throw new HttpError(503, 'Lokaler KI-Dienst ist nicht konfiguriert.');
  if (typeof body.image !== 'string' || body.image.length > 3_000_000 ||
      !/^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+$/.test(body.image)) {
    throw new HttpError(400, 'Ungültiges Gerätefoto.');
  }

  let proposal;
  try {
    const response = await fetch(OLLAMA_URL.replace(/\/$/, '') + '/api/chat', {
      method: 'POST',
      redirect: 'error',
      headers: { 'Content-Type': 'application/json' },
      signal: AbortSignal.timeout(110000),
      body: JSON.stringify({
        model: OLLAMA_MODEL, stream: false, format: 'json',
        messages: [
          { role: 'system', content: 'Analysiere ausschließlich das Fitnessgerät. Antworte als JSON mit name (Deutsch), type (einer aus ' + TYPES.join(', ') + '), primary und secondary (Arrays aus ' + MUSCLES.join(', ') + '), notes (kurzer Hinweis auf Unsicherheit). Keine Trainings- oder medizinische Beratung. Wenn unbekannt, leer lassen.' },
          { role: 'user', content: 'Welches Fitnessgerät / welche Übung ist hier dargestellt?', images: [body.image.split(',')[1]] },
        ],
      }),
    });
    if (!response.ok || !response.body) {
      await response.body?.cancel();
      throw new Error('upstream status');
    }
    const reader = response.body.getReader();
    const chunks = [];
    let size = 0;
    try {
      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        size += value.byteLength;
        if (size > 1024 * 1024) throw new Error('upstream response too large');
        chunks.push(Buffer.from(value));
      }
    } finally {
      await reader.cancel().catch(() => {});
      reader.releaseLock();
    }
    const json = JSON.parse(Buffer.concat(chunks).toString('utf8'));
    proposal = JSON.parse(json.message.content);
    if (!proposal || typeof proposal !== 'object' || Array.isArray(proposal)) throw new Error('invalid proposal');
  } catch {
    throw new HttpError(502, 'Lokales KI-Modell nicht erreichbar oder ungültige Antwort.');
  }
  return {
    name: typeof proposal.name === 'string' ? proposal.name.slice(0, 100) : '',
    type: TYPES.includes(proposal.type) ? proposal.type : 'Sonstiges',
    primary: Array.isArray(proposal.primary) ? [...new Set(proposal.primary.filter(x => MUSCLES.includes(x)))] : [],
    secondary: Array.isArray(proposal.secondary) ? [...new Set(proposal.secondary.filter(x => MUSCLES.includes(x)))] : [],
    notes: typeof proposal.notes === 'string' ? proposal.notes.slice(0, 1000) : 'KI-Vorschlag manuell prüfen.',
  };
}

function saveSnapshot(body) {
  const expected = body.expectedRevision;
  if (!Number.isSafeInteger(expected) || expected < 0) throw new HttpError(400, 'Ungültige erwartete Revision.');
  let snapshot;
  try {
    snapshot = validateSnapshot(body.snapshot);
  } catch {
    throw new HttpError(400, 'Ungültige oder nicht unterstützte Sicherung.');
  }
  const updatedAt = new Date().toISOString();
  db.exec('BEGIN IMMEDIATE');
  try {
    const revision = get.get()?.revision ?? 0;
    if (revision !== expected) throw new HttpError(409, 'Versionskonflikt: Serverdaten wurden geändert. Keine Daten überschrieben.');
    write.run(revision + 1, JSON.stringify(snapshot), updatedAt);
    db.exec('COMMIT');
    return { revision: revision + 1, snapshot, updatedAt };
  } catch (error) {
    db.exec('ROLLBACK');
    throw error;
  }
}

let aiBusy = false;
const server = http.createServer(async (req, res) => {
  try {
    const path = new URL(req.url, 'http://local').pathname;
    const origin = req.headers.origin;
    if (!path.startsWith('/api/')) return await staticFile(req, res, path);
    if (origin && !ORIGINS.has(origin)) return send(res, 403, { error: 'Unzulässiger Web-Ursprung.' });
    if (origin) {
      res.setHeader('Access-Control-Allow-Origin', origin);
      res.setHeader('Vary', 'Origin');
      res.setHeader('Access-Control-Allow-Headers', 'Authorization, Content-Type');
      res.setHeader('Access-Control-Allow-Methods', 'GET, PUT, POST, OPTIONS');
    }
    if (req.method === 'OPTIONS') return res.writeHead(origin ? 204 : 403).end();
    if (path === '/api/health' && req.method === 'GET') return send(res, 200, { ok: true, syncEnabled: TOKEN.length >= 24 });
    if (TOKEN.length < 24) return send(res, 503, { error: 'SYNC_TOKEN mit mindestens 24 Zeichen auf dem Server konfigurieren.' });
    if (!allowed(req)) return send(res, 401, { error: 'Server-Token ungültig.' });
    if (path === '/api/sync' && req.method === 'GET') return send(res, 200, getSnapshot());
    if (path === '/api/sync' && req.method === 'PUT') {
      return await withUpload(async () => send(res, 200, saveSnapshot(await readJson(req))));
    }
    if (path === '/api/recognize' && req.method === 'POST') {
      if (aiBusy) return send(res, 429, { error: 'Eine Erkennung läuft bereits.' });
      aiBusy = true;
      try {
        return await withUpload(async () => send(res, 200, await recognize(await readJson(req, 3_100_000))));
      } finally {
        aiBusy = false;
      }
    }
    return send(res, 404, { error: 'API-Endpunkt nicht gefunden.' });
  } catch (error) {
    // Unexpected messages may contain paths, data, URLs or upstream content.
    const expected = error instanceof HttpError;
    if (!expected) console.error('RepLog: interner HTTP-Fehler');
    if (!res.headersSent) {
      if (!req.complete) {
        res.setHeader('Connection', 'close');
        req.resume();
      }
      send(res, expected ? error.status : 500, { error: expected ? error.message : 'Interner Serverfehler.' });
    } else {
      res.destroy();
    }
  }
});
server.requestTimeout = 130000;
server.headersTimeout = 15000;
const port = Number(process.env.PORT ?? 8787), host = process.env.HOST ?? '127.0.0.1';
server.listen(port, host, () => console.log('RepLog listening on ' + host + ':' + server.address().port));
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => server.close(() => { db.close(); process.exit(0); }));
