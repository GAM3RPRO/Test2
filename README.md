Web Game Hub (branch: web-hub)

This branch contains a web-playable port of the Game Hub prototype so users can upload small JSON-based levels and play them in the browser.

How to run locally
1. Checkout this branch: git checkout web-hub
2. Install deps: npm install
3. Start the server: npm start
4. Open http://localhost:3000 in a browser

What it includes
- server.js: Express server with a simple REST API (/api/games) and static file serving from /public
- public/: frontend (Three.js) showing a canvas, a games list, upload textarea and join button
- In-memory storage (no persistence) and basic validation for uploads

Notes & next steps
- This is a minimal prototype. I can add persistent storage (SQLite, JSON file, or an actual DB), user accounts, moderation, and a nicer UI.
- The original Roblox branch (bloxytoria) still exists in the repo if you want to keep both implementations.
