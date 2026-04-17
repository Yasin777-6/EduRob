local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteNames = require(ReplicatedStorage.Shared.Constants.RemoteNames)
local LessonWorldConfig = require(ReplicatedStorage.Shared.Data.LessonWorldConfig)

local LessonController = {}
LessonController.__index = LessonController

function LessonController.new()
	local self = setmetatable({}, LessonController)

	self.remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
	self.lessonState = {}

	return self
end

function LessonController:fetchLessonState()
	local requestLessonState = self.remotesFolder:WaitForChild(RemoteNames.RequestLessonState)
	self.lessonState = requestLessonState:InvokeServer()

	return self.lessonState
end

function LessonController:submitAnswer(lessonId, submittedCode)
	local submitLessonAnswer = self.remotesFolder:WaitForChild(RemoteNames.SubmitLessonAnswer)
	return submitLessonAnswer:InvokeServer(lessonId, submittedCode)
end

function LessonController:resetLesson(lessonId)
	local resetLesson = self.remotesFolder:WaitForChild(RemoteNames.ResetLesson)
	resetLesson:FireServer(lessonId)
end

function LessonController:getLessonById(lessonId)
	return self.lessonState[lessonId]
end

function LessonController:getOrderedLessons()
	local orderedLessons = {}

	for _, lesson in pairs(self.lessonState) do
		table.insert(orderedLessons, lesson)
	end

	table.sort(orderedLessons, function(a, b)
		return a.order < b.order
	end)

	return orderedLessons
end

function LessonController:getSpawnForLesson(lessonId)
	local config = LessonWorldConfig.lessons[lessonId]
	return config and config.spawn or nil
end

function LessonController:teleportToLesson(lessonId)
	local teleportToLesson = self.remotesFolder:WaitForChild(RemoteNames.TeleportToLesson)
	return teleportToLesson:InvokeServer(lessonId)
end

function LessonController:teleportToHub()
	local teleportToHub = self.remotesFolder:WaitForChild(RemoteNames.TeleportToHub)
	return teleportToHub:InvokeServer()
end

function LessonController:bindStateUpdates(callback)
	local lessonStateUpdated = self.remotesFolder:WaitForChild(RemoteNames.LessonStateUpdated)

	lessonStateUpdated.OnClientEvent:Connect(function(latestState)
		self.lessonState = latestState

		if callback then
			callback(latestState)
		end
	end)
end

function LessonController:bindOpenLessonEditor(callback)
	local openLessonEditor = self.remotesFolder:WaitForChild(RemoteNames.OpenLessonEditor)

	openLessonEditor.OnClientEvent:Connect(function(lessonId)
		if callback then
			callback(lessonId)
		end
	end)
end

function LessonController:fetchArenaState()
	local requestArenaState = self.remotesFolder:WaitForChild(RemoteNames.RequestArenaState)
	return requestArenaState:InvokeServer()
end

function LessonController:startArenaChallenge()
	local startArenaChallenge = self.remotesFolder:WaitForChild(RemoteNames.StartArenaChallenge)
	return startArenaChallenge:InvokeServer()
end

function LessonController:submitArenaChallenge(submittedCode)
	local submitArenaChallenge = self.remotesFolder:WaitForChild(RemoteNames.SubmitArenaChallenge)
	return submitArenaChallenge:InvokeServer(submittedCode)
end

return LessonController
