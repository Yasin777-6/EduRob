local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local debugGui = Instance.new("ScreenGui")
debugGui.Name = "LuaLabBootDebug"
debugGui.ResetOnSpawn = false
debugGui.IgnoreGuiInset = true
debugGui.Parent = playerGui

local debugLabel = Instance.new("TextLabel")
debugLabel.Name = "BootStatus"
debugLabel.Size = UDim2.fromOffset(760, 90)
debugLabel.Position = UDim2.fromOffset(20, 20)
debugLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
debugLabel.BackgroundTransparency = 0.2
debugLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
debugLabel.TextWrapped = true
debugLabel.Font = Enum.Font.GothamBold
debugLabel.TextSize = 20
debugLabel.TextXAlignment = Enum.TextXAlignment.Left
debugLabel.TextYAlignment = Enum.TextYAlignment.Top
debugLabel.Text = "[LuaLab] Bootstrap started"
debugLabel.Parent = debugGui

local function setDebugStatus(text)
	debugLabel.Text = text
	warn(text)
end

setDebugStatus("[LuaLab] Bootstrap started")

local ok, result = pcall(function()
	setDebugStatus("[LuaLab] Requiring LessonUIApp")
	local LessonUIApp = require(script.Parent.UI.LessonUIApp)
	setDebugStatus("[LuaLab] LessonUIApp required successfully")
	local app = LessonUIApp.new()
	setDebugStatus("[LuaLab] LessonUIApp.new() succeeded")
	app:start()
	setDebugStatus("[LuaLab] app:start() succeeded")
	return app
end)

if not ok then
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LuaLabErrorUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromOffset(700, 80)
	label.Position = UDim2.fromOffset(20, 20)
	label.BackgroundColor3 = Color3.fromRGB(120, 20, 20)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextWrapped = true
	label.Font = Enum.Font.GothamBold
	label.TextSize = 20
	label.Text = "Lua Lab UI failed to start. Check output for client script errors.\n\n" .. tostring(result)
	label.Parent = screenGui

	warn("[LuaLab] Client bootstrap failed:", result)
end
