-- Upload GUI (StarterGui) - simple textbox to paste JSON-like table
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local remotes = ReplicatedStorage:WaitForChild("HubRemotes")
local UploadGame = remotes:WaitForChild("UploadGame")

local playerGui = player:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui")
screen.Name = "HubUploadGui"
screen.ResetOnSpawn = false
screen.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 220)
frame.Position = UDim2.new(0, 20, 0, 260)
frame.BackgroundTransparency = 0.25
frame.Parent = screen

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -10, 0, 30)
title.Position = UDim2.new(0,5,0,5)
title.Text = "Upload Simple Game (data-driven)"
title.Parent = frame

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -10, 1, -90)
input.Position = UDim2.new(0,5,0,40)
input.TextWrapped = true
input.Text = "{ title = \"Mini-level\", author = \"Creator\", spawn = {0,5,0}, parts = { {pos={0,0,0}, size={10,1,10}, color={200,200,200}}, {pos={5,2,0}, size={2,2,2}, color={255,150,0}, canCollect=true, points=5} } }"
input.ClearTextOnFocus = false
input.Parent = frame

local submit = Instance.new("TextButton")
submit.Size = UDim2.new(0, 120, 0, 30)
submit.Position = UDim2.new(1, -130, 1, -40)
submit.Text = "Upload"
submit.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -140, 0, 30)
status.Position = UDim2.new(0,5,1,-40)
status.Text = "Ready"
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local function tryUpload()
    local raw = input.Text
    local func
    -- very unsafe: attempt to parse with loadstring limited environment
    local ok, compiled = pcall(function()
        func = loadstring("return "..raw)
        if func then setfenv(func, {}) end
    end)
    if not func then
        status.Text = "Invalid data format"
        return
    end
    local ok2, data = pcall(function() return func() end)
    if not ok2 or type(data) ~= "table" then
        status.Text = "Upload failed: not a table"
        return
    end
    -- send to server
    local success, idOrErr = UploadGame:InvokeServer(data)
    if success then
        status.Text = "Uploaded as id: "..tostring(idOrErr)
    else
        status.Text = "Upload error: "..tostring(idOrErr)
    end
end

submit.MouseButton1Click:Connect(tryUpload)

print("Upload GUI loaded")
