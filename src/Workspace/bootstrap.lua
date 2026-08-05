-- Workspace bootstrap: creates a SpawnLocation and a basic baseplate for testing
local Workspace = game:GetService("Workspace")

-- Baseplate
local base = Instance.new("Part")
base.Name = "Baseplate"
base.Anchored = true
base.Size = Vector3.new(512, 1, 512)
base.Position = Vector3.new(0, 0, 0)
base.BrickColor = BrickColor.new("Medium stone grey")
base.Parent = Workspace

-- Default spawn area
local spawn = Instance.new("SpawnLocation")
spawn.Name = "LobbySpawn"
spawn.Size = Vector3.new(6,1,6)
spawn.Position = Vector3.new(0, 5, 0)
spawn.Parent = Workspace

-- Folder for live instances
local folder = Instance.new("Folder")
folder.Name = "GameInstances"
folder.Parent = Workspace

print("Workspace bootstrap created")
