-- GameRunner.server.lua
-- Simple data-driven game runner used by the hub.
-- Expects `gameData` with fields: parts = { {pos={x,y,z}, size={x,y,z}, color={r,g,b}} }, spawn = {x,y,z}

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local GameRunner = {}
GameRunner.__index = GameRunner

local function toVector3(t)
    if type(t) ~= "table" then return Vector3.new() end
    return Vector3.new(t[1] or t.x or 0, t[2] or t.y or 0, t[3] or t.z or 0)
end

local function toColor3(t)
    if type(t) ~= "table" then return Color3.fromRGB(200, 200, 200) end
    local r = t[1] or t.r or 200
    local g = t[2] or t.g or 200
    local b = t[3] or t.b or 200
    return Color3.fromRGB(math.clamp(r,0,255), math.clamp(g,0,255), math.clamp(b,0,255))
end

function GameRunner:Start(container, gameData, ctx)
    -- Clear container
    for _, v in pairs(container:GetChildren()) do v:Destroy() end

    -- Create spawn
    local spawnPos = toVector3(gameData.spawn)
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "GameSpawn"
    spawn.Position = spawnPos
    spawn.Size = Vector3.new(6,1,6)
    spawn.Parent = container

    -- Create parts
    for i, p in ipairs(gameData.parts or {}) do
        local part = Instance.new("Part")
        part.Anchored = true
        part.Position = toVector3(p.pos)
        part.Size = toVector3(p.size) or Vector3.new(4,1,4)
        part.BrickColor = BrickColor.new(toColor3(p.color))
        part.Name = p.name or ("Part"..i)
        part.Parent = container
        if p.canCollect then
            part.Touched:Connect(function(hit)
                local plr = Players:GetPlayerFromCharacter(hit.Parent)
                if plr then
                    -- award simple leaderstats points if they exist
                    local stats = plr:FindFirstChild("leaderstats")
                    if stats and stats:FindFirstChild("Score") then
                        stats.Score.Value = stats.Score.Value + (p.points or 1)
                    end
                end
            end)
        end
    end

    -- Parent container to Workspace
    container.Parent = game.Workspace

    -- Optional: auto-clean after 5 minutes
    delay(300, function()
        if container and container.Parent then
            container:Destroy()
        end
    end)
end

return setmetatable({}, { __call = function(_, ...) local self = setmetatable({}, GameRunner); self:Start(...); return self end })
