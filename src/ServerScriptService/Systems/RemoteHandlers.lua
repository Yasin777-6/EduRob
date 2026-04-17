local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteNames = require(ReplicatedStorage.Shared.Constants.RemoteNames)
local ArenaService = require(script.Parent.Parent.Services.ArenaService)
local LessonService = require(script.Parent.Parent.Services.LessonService)
local ProgressionService = require(script.Parent.Parent.Services.ProgressionService)
local TeleportService = require(script.Parent.Parent.Services.TeleportService)

local RemoteHandlers = {}

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")

function RemoteHandlers.initialize()
	local requestLessonState = remotesFolder:WaitForChild(RemoteNames.RequestLessonState)
	local submitLessonAnswer = remotesFolder:WaitForChild(RemoteNames.SubmitLessonAnswer)
	local teleportToLesson = remotesFolder:WaitForChild(RemoteNames.TeleportToLesson)
	local teleportToHub = remotesFolder:WaitForChild(RemoteNames.TeleportToHub)
	local requestArenaState = remotesFolder:WaitForChild(RemoteNames.RequestArenaState)
	local startArenaChallenge = remotesFolder:WaitForChild(RemoteNames.StartArenaChallenge)
	local submitArenaChallenge = remotesFolder:WaitForChild(RemoteNames.SubmitArenaChallenge)
	local resetLesson = remotesFolder:WaitForChild(RemoteNames.ResetLesson)
	local lessonStateUpdated = remotesFolder:WaitForChild(RemoteNames.LessonStateUpdated)

	requestLessonState.OnServerInvoke = function(player)
		return LessonService.getLessonState(player)
	end

	submitLessonAnswer.OnServerInvoke = function(player, lessonId, submittedCode)
		local result = LessonService.submitAnswer(player, lessonId, submittedCode)
		local latestState = LessonService.getLessonState(player)

		lessonStateUpdated:FireClient(player, latestState)

		return result
	end

	teleportToLesson.OnServerInvoke = function(player, lessonId)
		return TeleportService.teleportPlayerToLesson(player, lessonId)
	end

	teleportToHub.OnServerInvoke = function(player)
		return TeleportService.teleportPlayerToHub(player)
	end

	requestArenaState.OnServerInvoke = function(player)
		return ArenaService.getArenaState(player)
	end

	startArenaChallenge.OnServerInvoke = function(player)
		return ArenaService.startSoloChallenge(player)
	end

	submitArenaChallenge.OnServerInvoke = function(player, submittedCode)
		return ArenaService.submitSoloChallenge(player, submittedCode)
	end

	resetLesson.OnServerEvent:Connect(function(_, lessonId)
		LessonService.resetLesson(lessonId)
	end)

	Players.PlayerRemoving:Connect(function(player)
		ArenaService.clearPlayerState(player)
		ProgressionService.savePlayerState(player)
		ProgressionService.clearPlayerState(player)
	end)
end

return RemoteHandlers
