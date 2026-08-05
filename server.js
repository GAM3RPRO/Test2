// server.js - simple Express API + static server for the Web Game Hub
const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
app.use(cors());
app.use(express.json({ limit: '100kb' }));

// In-memory registry
const games = {};
let nextId = 1;

function validateGame(game) {
  if (!game || typeof game !== 'object') return 'game must be an object';
  if (!game.title || typeof game.title !== 'string') return 'missing title';
  if (!Array.isArray(game.parts)) return 'parts must be an array';
  if (!Array.isArray(game.spawn) || game.spawn.length !== 3) return 'spawn must be [x,y,z]';
  if (game.parts.length > 500) return 'too many parts (max 500)';
  for (let p of game.parts) {
    if (!Array.isArray(p.pos) || p.pos.length !== 3) return 'each part.pos must be [x,y,z]';
    if (!Array.isArray(p.size) || p.size.length !== 3) return 'each part.size must be [x,y,z]';
  }
  return null;
}

// API
app.get('/api/games', (req, res) => {
  const list = Object.keys(games).map(id => ({ id, title: games[id].title, author: games[id].author }));
  res.json(list);
});

app.post('/api/games', (req, res) => {
  const data = req.body;
  const err = validateGame(data);
  if (err) return res.status(400).json({ ok: false, error: err });
  const id = String(nextId++);
  games[id] = {
    id,
    title: data.title,
    author: data.author || 'anonymous',
    spawn: data.spawn,
    parts: data.parts
  };
  res.json({ ok: true, id });
});

app.get('/api/games/:id', (req, res) => {
  const g = games[req.params.id];
  if (!g) return res.status(404).json({ error: 'not found' });
  res.json(g);
});

// Serve frontend
app.use(express.static(path.join(__dirname, 'public')));

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Web Hub running on http://localhost:${PORT}`));
