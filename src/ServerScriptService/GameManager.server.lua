-- GameManager.server.lua
-- Located in ServerScriptService

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
--local DataStoreService = game:GetService("DataStoreService") -- optional for persistence

-- Folder to keep game instances in Workspace
local Workspace = game:GetService("Workspace")
local gameInstancesFolder = Workspace:FindFirstChild("GameInstances") or Instance.new("Folder", Workspace)
gameInstancesFolder.Name = "GameInstances"

-- Remote objects
local remotesFolder = ReplicatedStorage:FindFirstChild("HubRemotes") or Instance.new("Folder", ReplicatedStorage)
remotesFolder.Name = "HubRemotes"

local GetGameList = remotesFolder:FindFirstChild("GetGameList") or Instance.new("RemoteFunction", remotesFolder)
GetGameList.Name = "GetGameList"
local UploadGame = remotesFolder:FindFirstChild("UploadGame") or Instance.new("RemoteFunction", remotesFolder)
UploadGame.Name = "UploadGame"
local JoinGame = remotesFolder:FindFirstChild("JoinGame") or Instance.new("RemoteEvent", remotesFolder)
JoinGame.Name = "JoinGame"

-- In-memory game registry for prototype. Structure: { id = { title=..., author=..., data=... } }
local games = {}
local nextId = 1

-- Basic validation for uploaded game data (expects a table with parts array and spawn)
local function validateGameData(data)
    if type(data) ~= "table" then return false, "game must be a table" end
    if type(data.title) ~= "string" or #data.title == 0 then return false, "missing title" end
    if type(data.author) ~= "string" then return false, "missing author" end
    if type(data.parts) ~= "table" then return false, "missing parts array" end
    if type(data.spawn) ~= "table" then return false, "missing spawn position" end
    -- further validation could be added to limit part counts and sizes
    if #data.parts > 200 then return false, "too many parts (limit 200)" end
    return true
end

-- RemoteFunction handlers
GetGameList.OnServerInvoke = function(player)
    local list = {}
    for id, g in pairs(games) do
        table.insert(list, { id = id, title = g.title, author = g.author })
    end
    return list
end

UploadGame.OnServerInvoke = function(player, gameData)
    -- Simple security: only allow players to upload small JSON-like tables
    local ok, err = validateGameData(gameData)
    if not ok then return false, err end

    local id = tostring(nextId)
    nextId = nextId + 1
    games[id] = {
        title = gameData.title,
        author = player.Name or gameData.author,
        data = gameData,
    }
    return true, id
end

JoinGame.OnServerEvent:Connect(function(player, gameId)
    local g = games[tostring(gameId)]
    if not g then return end
    -- Create instance folder
    local instanceFolder = Instance.new("Folder")
    instanceFolder.Name = "Game_"..tostring(gameId) .. "_" .. player.UserId
    instanceFolder.Parent = gameInstancesFolder
    -- Spawn the game using a lightweight runner
    local ok, err = pcall(function()
        local runner = require(script:FindFirstChild("GameRunner"))
        runner:Start(instanceFolder, g.data, { player = player })
    end)
    if not ok then
        warn("Failed to start game instance:", err)
    end
end)

print("GameManager loaded")
