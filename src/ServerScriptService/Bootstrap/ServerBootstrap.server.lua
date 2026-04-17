local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LabBuilder = require(script.Parent.Parent.Systems.LabBuilder)
local ExitService = require(script.Parent.Parent.Systems.ExitService)
local TerminalService = require(script.Parent.Parent.Systems.TerminalService)
local ProgressionService = require(script.Parent.Parent.Services.ProgressionService)
local RemoteHandlers = require(script.Parent.Parent.Systems.RemoteHandlers)
local RemoteSetup = require(script.Parent.Parent.Systems.RemoteSetup)
local WorldBuildConfig = require(ReplicatedStorage.Shared.Config.WorldBuildConfig)

if WorldBuildConfig.UseSavedWorldWhenAvailable and LabBuilder.hasBuiltWorld() then
	if WorldBuildConfig.RebuildOutdatedSavedWorld and LabBuilder.isBuiltWorldOutdated() then
		LabBuilder.build()
	end
elseif WorldBuildConfig.BuildWorldAtRuntimeIfMissing then
	LabBuilder.buildIfMissing()
else
	warn("[LuaLab] Runtime world generation is disabled. Using only saved Workspace rooms.")
end

RemoteSetup.initialize()
RemoteHandlers.initialize()
TerminalService.initialize()
ExitService.initialize()

Players.PlayerAdded:Connect(function(player)
	ProgressionService.loadPlayerState(player)
	ProgressionService.applyUnlocks(player)
end)

game:BindToClose(function()
	if RunService:IsStudio() then
		task.wait(1)
	end

	for _, player in ipairs(Players:GetPlayers()) do
		ProgressionService.savePlayerState(player)
	end
end)
