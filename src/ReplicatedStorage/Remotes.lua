-- Remotes module (placeholder) placed in ReplicatedStorage for client/server comms
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = ReplicatedStorage:FindFirstChild("HubRemotes")
if not Remotes then
    Remotes = Instance.new("Folder")
    Remotes.Name = "HubRemotes"
    Remotes.Parent = ReplicatedStorage
end

-- Ensure named remotes exist for the clients to use (these are created/used by GameManager.server.lua too)
local function ensure(name, class)
    local obj = Remotes:FindFirstChild(name)
    if not obj then
        obj = Instance.new(class)
        obj.Name = name
        obj.Parent = Remotes
    end
    return obj
end

ensure("GetGameList", "RemoteFunction")
ensure("UploadGame", "RemoteFunction")
ensure("JoinGame", "RemoteEvent")

return Remotes
