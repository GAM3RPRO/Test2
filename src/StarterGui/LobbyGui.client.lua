-- Client lobby UI script (StarterGui)
-- This script creates a simple ScreenGui with a list of uploaded games.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local remotes = ReplicatedStorage:WaitForChild("HubRemotes")
local GetGameList = remotes:WaitForChild("GetGameList")
local JoinGame = remotes:WaitForChild("JoinGame")

local StarterGui = game:GetService("StarterGui")
local playerGui = player:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui")
screen.Name = "HubLobbyGui"
screen.ResetOnSpawn = false
screen.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 220)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundTransparency = 0.25
frame.Parent = screen

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -10, 0, 30)
title.Position = UDim2.new(0,5,0,5)
title.Text = "Game Hub Lobby"
title.Parent = frame

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -10, 1, -50)
list.Position = UDim2.new(0,5,0,40)
list.CanvasSize = UDim2.new(0,0,0,0)
list.Parent = frame

local UIList = Instance.new("UIListLayout")
UIList.Parent = list
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Padding = UDim.new(0, 6)

local function refresh()
    local ok, result = pcall(function()
        return GetGameList:InvokeServer()
    end)
    if not ok then return end

    -- clear
    for _, c in pairs(list:GetChildren()) do if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end end

    for i, g in ipairs(result or {}) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 40)
        btn.Text = ("%s — by %s"):format(g.title, g.author or "unknown")
        btn.LayoutOrder = i
        btn.Parent = list
        btn.MouseButton1Click:Connect(function()
            JoinGame:FireServer(g.id)
        end)
    end
end

-- initial fetch
refresh()

-- Add a refresh button
local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(0, 80, 0, 24)
refreshBtn.Position = UDim2.new(1, -90, 0, 5)
refreshBtn.Text = "Refresh"
refreshBtn.Parent = frame
refreshBtn.MouseButton1Click:Connect(refresh)

print("Lobby GUI loaded")
