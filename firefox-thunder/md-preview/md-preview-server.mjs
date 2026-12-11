#!/usr/bin/env node
// Ryoku Live Markdown Preview Server for Neovim + Joplin CLI
// Zero external dependencies (Node.js stdlib + offline vendor assets in ~/.local/share/md-preview/vendor)

import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';

const HOME = os.homedir();
const VENDOR_DIR = path.join(HOME, '.local', 'share', 'md-preview', 'vendor');
const JOPLIN_RES_DIRS = [
  path.join(HOME, '.config', 'joplin', 'resources'),
  path.join(HOME, '.config', 'joplin-desktop', 'resources'),
];

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.woff2': 'font/woff2',
  '.woff': 'font/woff',
  '.ttf': 'font/ttf',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif': 'image/gif',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
  '.bmp': 'image/bmp',
  '.pdf': 'application/pdf',
  '.json': 'application/json; charset=utf-8',
};

let state = {
  title: 'Markdown Preview',
  markdown: '',
  baseDir: process.cwd(),
  line: 1,
  totalLines: 1,
};

const clients = new Set();

function broadcast(payload) {
  const data = `data: ${JSON.stringify(payload)}\n\n`;
  for (const res of clients) {
    try {
      res.write(data);
    } catch {
      clients.delete(res);
    }
  }
}

function findJoplinResource(id) {
  if (!/^[a-zA-Z0-9_-]+$/.test(id)) return null;
  for (const dir of JOPLIN_RES_DIRS) {
    if (!fs.existsSync(dir)) continue;
    const exact = path.join(dir, id);
    if (fs.existsSync(exact) && fs.statSync(exact).isFile()) return exact;
    try {
      const entries = fs.readdirSync(dir);
      const match = entries.find((f) => f.startsWith(id + '.'));
      if (match) return path.join(dir, match);
    } catch {
      // ignore
    }
  }
  return null;
}

function serveFile(res, filePath) {
  if (!filePath || !fs.existsSync(filePath) || !fs.statSync(filePath).isFile()) {
    res.writeHead(404);
    res.end('Not found');
    return;
  }
  const ext = path.extname(filePath).toLowerCase();
  res.writeHead(200, {
    'Content-Type': MIME[ext] || 'application/octet-stream',
    'Cache-Control': 'no-cache',
  });
  fs.createReadStream(filePath).pipe(res);
}

const HTML = `<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Markdown Preview</title>
<link rel="stylesheet" href="/vendor/katex.min.css" />
<style>
  :root {
    --bg: #000000;
    --bg-card: #09090e;
    --bg-elev: #13111a;
    --bg-sel: #301934;
    --fg: #ece7f2;
    --fg-dim: #9a91a8;
    --border: rgba(184, 136, 194, 0.16);
    --border-strong: rgba(184, 136, 194, 0.38);
    --lav: #b888c2;
    --lav-hi: #cfa0db;
    --blue: #87afd7;
    --sage: #87af87;
    --gold: #d7af87;
    --rose: #d7879f;
    --teal: #87afaf;
  }
  * { box-sizing: border-box; }
  html, body {
    margin: 0;
    padding: 0;
    background: var(--bg);
    color: var(--fg);
    font-family: "Google Sans", "Inter", system-ui, -apple-system, sans-serif;
    font-size: 16px;
    line-height: 1.72;
    color-scheme: dark;
  }
  ::selection { background: var(--bg-sel); color: #f8f5fa; }
  ::-webkit-scrollbar { width: 8px; height: 8px; }
  ::-webkit-scrollbar-track { background: #000; }
  ::-webkit-scrollbar-thumb { background: #2c2438; border-radius: 4px; }
  ::-webkit-scrollbar-thumb:hover { background: var(--lav); }

  .topbar {
    position: sticky;
    top: 0;
    z-index: 20;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding: 8px 20px;
    background: rgba(6, 6, 10, 0.9);
    backdrop-filter: blur(10px);
    border-bottom: 1px solid var(--border);
    font-size: 13px;
    color: var(--fg-dim);
  }
  .topbar-left {
    display: flex;
    align-items: center;
    gap: 10px;
    min-width: 0;
  }
  .dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: var(--sage);
    flex: 0 0 auto;
    box-shadow: 0 0 8px rgba(135, 175, 135, 0.6);
  }
  .dot.off { background: var(--rose); box-shadow: none; }
  .doc-title {
    color: var(--fg);
    font-weight: 600;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .topbar-actions { display: flex; align-items: center; gap: 6px; }
  .btn {
    background: var(--bg-elev);
    color: var(--fg-dim);
    border: 1px solid var(--border);
    border-radius: 7px;
    padding: 4px 10px;
    font-size: 12px;
    cursor: pointer;
    transition: all 140ms ease;
    font-family: inherit;
  }
  .btn:hover { color: var(--fg); border-color: var(--border-strong); }
  .btn.active { background: var(--bg-sel); color: #f5effa; border-color: var(--border-strong); }

  main {
    max-width: 900px;
    margin: 0 auto;
    padding: 28px 32px 120px;
  }

  /* Typography */
  h1, h2, h3, h4, h5, h6 {
    margin-top: 1.6em;
    margin-bottom: 0.6em;
    line-height: 1.3;
    font-weight: 700;
    letter-spacing: -0.01em;
  }
  h1 { font-size: 1.9em; color: var(--lav-hi); border-bottom: 1px solid var(--border); padding-bottom: 0.3em; }
  h2 { font-size: 1.5em; color: var(--blue); border-bottom: 1px solid rgba(135,175,215,0.16); padding-bottom: 0.25em; }
  h3 { font-size: 1.25em; color: var(--sage); }
  h4 { font-size: 1.1em; color: var(--gold); }
  h5 { font-size: 1.0em; color: var(--rose); }
  h6 { font-size: 0.95em; color: var(--teal); }
  p { margin: 0.75em 0; }
  strong { color: #f7f2fc; font-weight: 650; }
  em { color: #dad0e4; }
  a { color: var(--blue); text-decoration: none; border-bottom: 1px solid rgba(135,175,215,0.35); }
  a:hover { color: var(--lav-hi); border-bottom-color: var(--lav-hi); }
  hr { border: none; border-top: 1px solid var(--border); margin: 2em 0; }

  ul, ol { padding-left: 1.6em; margin: 0.6em 0; }
  li { margin: 0.25em 0; }
  li::marker { color: var(--lav); }
  input[type="checkbox"] { accent-color: var(--lav); transform: scale(1.1); margin-right: 6px; }

  blockquote {
    margin: 1em 0;
    padding: 0.6em 1.1em;
    border-left: 3px solid var(--lav);
    background: var(--bg-card);
    border-radius: 0 8px 8px 0;
    color: var(--fg-dim);
  }
  blockquote p:first-child { margin-top: 0; }
  blockquote p:last-child { margin-bottom: 0; }

  /* Tables */
  table {
    width: 100%;
    border-collapse: collapse;
    margin: 1.2em 0;
    background: var(--bg-card);
    border-radius: 8px;
    overflow: hidden;
    border: 1px solid var(--border);
  }
  th, td {
    padding: 9px 13px;
    border: 1px solid var(--border);
    text-align: left;
    vertical-align: top;
  }
  th {
    background: var(--bg-elev);
    color: var(--lav-hi);
    font-weight: 600;
  }
  tr:nth-child(even) td { background: rgba(255, 255, 255, 0.015); }

  /* Inline & Block Code */
  code {
    font-family: "JetBrainsMono Nerd Font", "JetBrains Mono", monospace;
    font-size: 0.88em;
    background: var(--bg-elev);
    color: #dfc9ec;
    padding: 2px 6px;
    border-radius: 5px;
  }
  .code-wrap {
    position: relative;
    margin: 1.1em 0;
  }
  pre {
    margin: 0;
    padding: 14px 16px;
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: 10px;
    overflow-x: auto;
    line-height: 1.55;
  }
  pre code {
    background: transparent;
    padding: 0;
    color: var(--fg);
    font-size: 0.86em;
  }
  .copy-btn {
    position: absolute;
    top: 8px;
    right: 8px;
    background: rgba(19, 17, 26, 0.88);
    color: var(--fg-dim);
    border: 1px solid var(--border);
    border-radius: 6px;
    padding: 3px 9px;
    font-size: 11px;
    cursor: pointer;
    opacity: 0;
    transition: opacity 140ms ease, color 140ms ease, border-color 140ms ease;
  }
  .code-wrap:hover .copy-btn, .copy-btn:focus { opacity: 1; }
  .copy-btn:hover { color: #f5effa; border-color: var(--lav); }

  /* Highlight.js Ryoku tokens */
  .hljs-keyword, .hljs-selector-tag, .hljs-built_in { color: #cfa0db; }
  .hljs-string, .hljs-attr, .hljs-template-variable { color: #9ec49e; }
  .hljs-number, .hljs-literal, .hljs-type { color: #e2be96; }
  .hljs-title, .hljs-function, .hljs-section { color: #87afd7; }
  .hljs-comment, .hljs-quote { color: #6d657d; font-style: italic; }
  .hljs-variable, .hljs-params { color: #ece7f2; }
  .hljs-operator, .hljs-punctuation { color: #b2a7c4; }

  /* KaTeX Math */
  .katex-display {
    overflow-x: auto;
    overflow-y: hidden;
    padding: 10px 14px;
    margin: 1em 0;
    background: rgba(19, 17, 26, 0.55);
    border: 1px solid rgba(184, 136, 194, 0.12);
    border-radius: 8px;
  }
  .katex { font-size: 1.08em; color: #f2ecf8; }

  /* Images & Mermaid */
  main img {
    max-width: 100%;
    height: auto;
    border-radius: 8px;
    border: 1px solid var(--border);
    background: #0c0b10;
    cursor: zoom-in;
    margin: 8px 0;
    display: inline-block;
  }
  .mermaid-box {
    margin: 1.2em 0;
    padding: 16px;
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: 10px;
    overflow-x: auto;
    text-align: center;
    cursor: zoom-in;
  }
  .mermaid-box svg { max-width: 100%; height: auto; }
  .mermaid-err {
    text-align: left;
    color: var(--rose);
    font-family: "JetBrains Mono", monospace;
    font-size: 12px;
    white-space: pre-wrap;
  }

  /* Lightbox Zoom Modal */
  #lightbox {
    display: none;
    position: fixed;
    inset: 0;
    z-index: 100;
    background: rgba(0, 0, 0, 0.92);
    backdrop-filter: blur(6px);
    align-items: center;
    justify-content: center;
    padding: 28px;
    cursor: zoom-out;
  }
  #lightbox.open { display: flex; }
  #lightbox-inner {
    max-width: 96vw;
    max-height: 94vh;
    overflow: auto;
    background: #0b0a10;
    border: 1px solid var(--border-strong);
    border-radius: 12px;
    padding: 18px;
  }
  #lightbox-inner img { max-width: 92vw; max-height: 88vh; display: block; border: none; }
  #lightbox-inner svg { width: 88vw; max-height: 88vh; height: auto; display: block; }
</style>
</head>
<body>
  <header class="topbar">
    <div class="topbar-left">
      <span id="dot" class="dot"></span>
      <span id="doc-title" class="doc-title">Markdown Preview</span>
    </div>
    <div class="topbar-actions">
      <button id="sync-btn" class="btn active" title="Sincronizar scroll con el cursor de Neovim">Sync: ON</button>
      <button id="zoom-out" class="btn" title="Reducir letra">A-</button>
      <button id="zoom-in" class="btn" title="Aumentar letra">A+</button>
    </div>
  </header>
  <main id="content"></main>
  <div id="lightbox"><div id="lightbox-inner"></div></div>

  <script src="/vendor/marked.min.js"></script>
  <script src="/vendor/katex.min.js"></script>
  <script src="/vendor/mermaid.min.js"></script>
  <script src="/vendor/highlight.min.js"></script>
  <script>
    const contentEl = document.getElementById('content');
    const titleEl = document.getElementById('doc-title');
    const dotEl = document.getElementById('dot');
    const syncBtn = document.getElementById('sync-btn');
    const lightbox = document.getElementById('lightbox');
    const lightboxInner = document.getElementById('lightbox-inner');

    let syncScroll = true;
    let fontSize = 16;
    let renderSeq = 0;

    syncBtn.addEventListener('click', () => {
      syncScroll = !syncScroll;
      syncBtn.textContent = syncScroll ? 'Sync: ON' : 'Sync: OFF';
      syncBtn.classList.toggle('active', syncScroll);
    });
    document.getElementById('zoom-in').addEventListener('click', () => {
      fontSize = Math.min(24, fontSize + 1);
      document.body.style.fontSize = fontSize + 'px';
    });
    document.getElementById('zoom-out').addEventListener('click', () => {
      fontSize = Math.max(12, fontSize - 1);
      document.body.style.fontSize = fontSize + 'px';
    });

    lightbox.addEventListener('click', () => {
      lightbox.classList.remove('open');
      lightboxInner.innerHTML = '';
    });
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') {
        lightbox.classList.remove('open');
        lightboxInner.innerHTML = '';
      }
    });

    mermaid.initialize({
      startOnLoad: false,
      securityLevel: 'loose',
      theme: 'base',
      themeVariables: {
        darkMode: true,
        background: '#09090e',
        primaryColor: '#1b1526',
        primaryTextColor: '#ece7f2',
        primaryBorderColor: '#b888c2',
        secondaryColor: '#141926',
        secondaryTextColor: '#ece7f2',
        secondaryBorderColor: '#87afd7',
        tertiaryColor: '#142018',
        tertiaryBorderColor: '#87af87',
        lineColor: '#b888c2',
        textColor: '#ece7f2',
        mainBkg: '#1b1526',
        nodeBorder: '#b888c2',
        clusterBkg: '#0e0c14',
        clusterBorder: '#4c3861',
        edgeLabelBackground: '#0d0c12',
        actorBkg: '#1b1526',
        actorBorder: '#b888c2',
        actorTextColor: '#ece7f2',
        signalColor: '#cfa0db',
        signalTextColor: '#ece7f2',
        noteBkgColor: '#181420',
        noteBorderColor: '#87afd7',
        noteTextColor: '#ece7f2',
        fontFamily: 'Google Sans, Inter, sans-serif',
      },
    });

    function sanitizeMermaid(code) {
      return code.replace(/\\|([^|\\n]+)\\|/g, (full, label) => {
        const t = label.trim();
        if (t.startsWith('"') && t.endsWith('"')) return full;
        if (/[()]/.test(t)) return '|"' + t.replace(/"/g, "'") + '"|';
        return full;
      });
    }

    function renderLatex(expr, displayMode) {
      try {
        return katex.renderToString(expr.trim(), {
          displayMode,
          throwOnError: false,
          strict: false,
          trust: true,
        });
      } catch (e) {
        return '<code>' + expr.replace(/</g, '&lt;') + '</code>';
      }
    }

    function preprocessMarkdown(md, baseDir) {
      const stash = [];
      const put = (html) => {
        const key = 'ZZRYOKUSTASH' + stash.length + 'ZZ';
        stash.push(html);
        return key;
      };

      // 1. Protect fenced code blocks (keep mermaid blocks separately!)
      let text = md.replace(/(^|\\n)(\`\`\`|~~~)([^\\n]*)\\n([\\s\\S]*?)\\n\\2(?=[ \\t]*(?:\\n|$))/g, (m, lead, fence, info, body) => {
        const lang = info.trim().toLowerCase();
        if (lang === 'mermaid') {
          return lead + put('<div class="mermaid-box" data-mermaid="' + encodeURIComponent(body) + '">Renderizando diagrama...</div>');
        }
        return lead + put(m.slice(lead.length));
      });

      // 2. Protect inline code
      text = text.replace(/\`([^\`\\n]+)\`/g, (m) => put(m));

      // 3. Rewrite Joplin resource URLs :/id -> /joplin-res/id
      text = text.replace(/(!?\\[[^\\]]*\\])\\(:\\/([a-zA-Z0-9_-]+)\\)/g, '$1(/joplin-res/$2)');
      text = text.replace(/(<img\\b[^>]*?\\bsrc=["']):\\/([a-zA-Z0-9_-]+)(["'])/gi, '$1/joplin-res/$2$3');

      // 4. Display math $$...$$
      text = text.replace(/\\$\\$([\\s\\S]+?)\\$\\$/g, (_m, expr) => {
        return put(renderLatex(expr, true));
      });

      // 5. Display math \\[...\\] (only if it looks like math, not [dBm] or [activo])
      text = text.replace(/\\\\\\[([\\s\\S]+?)\\\\\\]/g, (m, expr) => {
        if (/[\\\\_^=<>+\\-*/]|\\n/.test(expr)) {
          return put(renderLatex(expr, true));
        }
        return m;
      });

      // 6. Inline math \\(...\\) (including Joplin's \\(...\\\\))
      text = text.replace(/\\\\\\(([^\\n]+?)\\\\\\\\?\\)/g, (m, expr) => {
        const t = expr.trim();
        if (t.length > 0 && t.length < 400 && (/[\\\\_^=<>+\\-*/]/.test(t) || /^[a-zA-Z0-9]+$/.test(t))) {
          return put(renderLatex(t, false));
        }
        return m;
      });

      // 7. Inline math $...$
      text = text.replace(/(?<!\\\\)\\$(?!\\$)([^\\n$]+?)(?<!\\\\)\\$(?!\\$)/g, (m, expr) => {
        if (/^\\s|\\s$/.test(expr) && !/[\\\\_^=]/.test(expr)) return m;
        return put(renderLatex(expr, false));
      });

      // Restore protected code fences (kept as markdown for marked) while keeping HTML stashes as tokens
      const htmlStash = [];
      text = text.replace(/ZZRYOKUSTASH(\\d+)ZZ/g, (_m, i) => {
        const val = stash[Number(i)];
        if (val.startsWith('\`') || val.startsWith('~')) return val;
        const idx = htmlStash.length;
        htmlStash.push(val);
        return 'ZZHTMLTOKEN' + idx + 'ZZ';
      });

      marked.setOptions({ gfm: true, breaks: false });
      let html = marked.parse(text);

      // Restore math & mermaid HTML tokens
      html = html.replace(/ZZHTMLTOKEN(\\d+)ZZ/g, (_m, i) => htmlStash[Number(i)]);

      // Rewrite relative local image src
      if (baseDir) {
        html = html.replace(/(<img\\b[^>]*?\\bsrc=["'])([^"']+)(["'])/gi, (full, pre, src, post) => {
          if (/^(https?:|data:|\\/joplin-res\\/|\\/local-file\\?)/i.test(src)) return full;
          return pre + '/local-file?path=' + encodeURIComponent(src) + post;
        });
      }

      return html;
    }

    async function renderDocument(payload) {
      const seq = ++renderSeq;
      titleEl.textContent = payload.title || 'Markdown Preview';
      document.title = (payload.title || 'Markdown') + ' — Preview';

      const prevScroll = window.scrollY;
      contentEl.innerHTML = preprocessMarkdown(payload.markdown || '', payload.baseDir || '');

      // Highlight code blocks & attach copy buttons
      contentEl.querySelectorAll('pre').forEach((pre) => {
        const code = pre.querySelector('code');
        if (code && window.hljs) {
          try { hljs.highlightElement(code); } catch {}
        }
        const wrap = document.createElement('div');
        wrap.className = 'code-wrap';
        pre.parentNode.insertBefore(wrap, pre);
        wrap.appendChild(pre);
        const btn = document.createElement('button');
        btn.className = 'copy-btn';
        btn.textContent = 'Copiar';
        btn.addEventListener('click', async () => {
          try {
            await navigator.clipboard.writeText(pre.innerText);
            btn.textContent = 'Copiado ✓';
            setTimeout(() => (btn.textContent = 'Copiar'), 1400);
          } catch {}
        });
        wrap.appendChild(btn);
      });

      // Lightbox on images
      contentEl.querySelectorAll('img').forEach((img) => {
        img.addEventListener('click', () => {
          lightboxInner.innerHTML = '';
          const clone = document.createElement('img');
          clone.src = img.src;
          clone.alt = img.alt;
          lightboxInner.appendChild(clone);
          lightbox.classList.add('open');
        });
      });

      // Render Mermaid diagrams asynchronously
      const boxes = Array.from(contentEl.querySelectorAll('.mermaid-box'));
      for (let i = 0; i < boxes.length; i++) {
        if (seq !== renderSeq) return;
        const box = boxes[i];
        const raw = decodeURIComponent(box.dataset.mermaid || '');
        const clean = sanitizeMermaid(raw);
        try {
          const { svg } = await mermaid.render('mmd_' + seq + '_' + i, clean);
          if (seq !== renderSeq) return;
          box.innerHTML = svg;
          box.addEventListener('click', () => {
            lightboxInner.innerHTML = svg;
            lightbox.classList.add('open');
          });
        } catch (err) {
          box.innerHTML = '<div class="mermaid-err">Error Mermaid: ' + String(err.message || err).replace(/</g, '&lt;') + '</div>';
        }
      }

      if (payload.line && payload.totalLines && syncScroll) {
        scrollToLine(payload.line, payload.totalLines, false);
      } else {
        window.scrollTo({ top: prevScroll });
      }
    }

    function scrollToLine(line, totalLines, smooth = true) {
      if (!syncScroll || !totalLines || totalLines <= 1) return;
      const ratio = Math.max(0, Math.min(1, (line - 1) / Math.max(1, totalLines - 1)));
      const maxScroll = Math.max(0, document.documentElement.scrollHeight - window.innerHeight);
      window.scrollTo({
        top: Math.round(ratio * maxScroll),
        behavior: smooth ? 'smooth' : 'auto',
      });
    }

    const ev = new EventSource('/events');
    ev.onopen = () => dotEl.classList.remove('off');
    ev.onerror = () => dotEl.classList.add('off');
    ev.onmessage = (e) => {
      try {
        const msg = JSON.parse(e.data);
        if (msg.type === 'content') renderDocument(msg);
        else if (msg.type === 'cursor') scrollToLine(msg.line, msg.totalLines, true);
        else if (msg.type === 'shutdown') { dotEl.classList.add('off'); ev.close(); }
      } catch {}
    };
  </script>
</body>
</html>`;

function readBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    req.on('data', (c) => chunks.push(c));
    req.on('end', () => resolve(Buffer.concat(chunks).toString('utf8')));
    req.on('error', reject);
  });
}

const server = http.createServer(async (req, res) => {
  const urlObj = new URL(req.url, 'http://127.0.0.1');
  const pathname = urlObj.pathname;

  if (req.method === 'GET' && pathname === '/') {
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-cache' });
    res.end(HTML);
    return;
  }

  if (req.method === 'GET' && pathname === '/events') {
    res.writeHead(200, {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache',
      Connection: 'keep-alive',
    });
    clients.add(res);
    res.write(`data: ${JSON.stringify({ type: 'content', ...state })}\n\n`);
    req.on('close', () => clients.delete(res));
    return;
  }

  if (req.method === 'GET' && pathname.startsWith('/vendor/')) {
    const rel = pathname.slice('/vendor/'.length);
    const full = path.resolve(VENDOR_DIR, rel);
    if (!full.startsWith(VENDOR_DIR + path.sep)) {
      res.writeHead(403);
      res.end('Forbidden');
      return;
    }
    serveFile(res, full);
    return;
  }

  if (req.method === 'GET' && pathname.startsWith('/joplin-res/')) {
    const id = pathname.slice('/joplin-res/'.length);
    const full = findJoplinResource(id);
    serveFile(res, full);
    return;
  }

  if (req.method === 'GET' && pathname === '/local-file') {
    const rel = urlObj.searchParams.get('path') || '';
    const full = path.isAbsolute(rel) ? path.resolve(rel) : path.resolve(state.baseDir || process.cwd(), rel);
    serveFile(res, full);
    return;
  }

  if (req.method === 'POST' && pathname === '/update') {
    try {
      const body = JSON.parse(await readBody(req));
      state = {
        title: body.title ?? state.title,
        markdown: body.markdown ?? state.markdown,
        baseDir: body.baseDir ?? state.baseDir,
        line: body.line ?? state.line,
        totalLines: body.totalLines ?? state.totalLines,
      };
      broadcast({ type: 'content', ...state });
      res.writeHead(200);
      res.end('ok');
    } catch (e) {
      res.writeHead(400);
      res.end(String(e));
    }
    return;
  }

  if (req.method === 'POST' && pathname === '/cursor') {
    try {
      const body = JSON.parse(await readBody(req));
      state.line = body.line ?? state.line;
      state.totalLines = body.totalLines ?? state.totalLines;
      broadcast({ type: 'cursor', line: state.line, totalLines: state.totalLines });
      res.writeHead(200);
      res.end('ok');
    } catch (e) {
      res.writeHead(400);
      res.end(String(e));
    }
    return;
  }

  if (req.method === 'POST' && pathname === '/shutdown') {
    broadcast({ type: 'shutdown' });
    res.writeHead(200);
    res.end('bye');
    setTimeout(() => process.exit(0), 50);
    return;
  }

  res.writeHead(404);
  res.end('Not found');
});

// Optional CLI standalone mode: md-preview-server.mjs <file.md>
const cliFile = process.argv[2];
if (cliFile && fs.existsSync(cliFile)) {
  const abs = path.resolve(cliFile);
  const load = () => {
    try {
      const md = fs.readFileSync(abs, 'utf8');
      state = {
        title: path.basename(abs),
        markdown: md,
        baseDir: path.dirname(abs),
        line: 1,
        totalLines: md.split('\n').length,
      };
      broadcast({ type: 'content', ...state });
    } catch {}
  };
  load();
  fs.watch(abs, { persistent: false }, load);
}

server.listen(0, '127.0.0.1', () => {
  const { port } = server.address();
  process.stdout.write(`PORT=${port}\n`);
});

process.on('SIGTERM', () => process.exit(0));
process.on('SIGINT', () => process.exit(0));
