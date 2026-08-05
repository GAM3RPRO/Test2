# Game Hub Prototype for Roblox (Rojo project)

This repository now contains a prototype "Game Hub" for Roblox which allows creators to upload data-driven mini-games and players to join/play them in a shared place.

What this is
- A Rojo-compatible project layout (project.json) so you can open this in Roblox Studio with Rojo.
- Data-driven "mini-games": creators submit small Lua-style tables that describe a spawn and parts; the hub instantiates those parts for each player who joins a game.

Files added
- src/ServerScriptService/GameManager.server.lua — handles game registry, uploads, and starting instances.
- src/ServerScriptService/GameRunner.server.lua — lightweight runner that spawns parts from the uploaded data.
- src/ReplicatedStorage/Remotes.lua — ensures RemoteFunctions/Events are present.
- src/StarterGui/LobbyGui.client.lua — simple lobby UI to list and join games.
- src/StarterGui/UploadGui.client.lua — UI for creators to paste a data table and upload a game.

How to use (developer / local testing)
1. Install Rojo (https://rojo.space/) and open the project.
2. From the repo root run: rojo serve --port 34865
3. In Roblox Studio, open "Command Bar" and run: game:GetService("StudioService"):SetRemote("http://localhost:34865") (or use the Rojo plugin to connect). Alternatively use the Rojo plugin / instructions from Rojo docs.
4. Play the place in Studio (Play Solo). Use the Upload UI to paste the sample data table (see example in the upload box) and click Upload. Then use the Lobby UI Refresh and join your uploaded game.

Limitations & Security
- For safety, this prototype accepts only data tables (not arbitrary executable scripts). The Upload GUI uses loadstring to parse the table; in a production game you must replace this with a secure parser and moderation flow.
- The system currently stores games in memory only. Persistent storage (DataStoreService) and moderation should be added before publishing.
- This prototype is minimal and intended as a starting point. It demonstrates the pattern of data-driven user-created mini-games without executing arbitrary code on the server.

Next steps you can ask me to implement
- DataStore persistence for uploaded games with owner-based access and moderation queue.
- A more friendly upload UI that validates and previews levels before publishing.
- Leaderboards, matchmaking, and game-specific rules.
- Packaging/export instructions for creating a downloadable .rbxlx place file (requires exporting from Roblox Studio locally).

If you'd like, I can continue and add persistence and a moderation queue or wire up a preview system for uploads. Also tell me if you prefer a different upload format (JSON via an external web form, or pre-approved templates).