local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LessonWorldConfig = require(ReplicatedStorage.Shared.Data.LessonWorldConfig)
local LessonStatus = require(ReplicatedStorage.Shared.Constants.LessonStatus)
local ProgressionService = require(script.Parent.ProgressionService)

local TeleportService = {}

local function getCharacterRoot(player)
	local character = player.Character

	if not character then
		return nil
	end

	return character:FindFirstChild("HumanoidRootPart")
end

function TeleportService.teleportPlayerToLesson(player, lessonId)
	local lessonStatus = ProgressionService.getLessonStatus(player, lessonId)

	if lessonStatus ~= LessonStatus.Unlocked and lessonStatus ~= LessonStatus.Completed then
		return {
			success = false,
			message = "Lesson is locked.",
		}
	end

	local lessonConfig = LessonWorldConfig.lessons[lessonId]
	local rootPart = getCharacterRoot(player)

	if not lessonConfig or not rootPart then
		return {
			success = false,
			message = "Teleport failed.",
	}
	end

	rootPart.CFrame = CFrame.new(lessonConfig.spawn)

	return {
		success = true,
		message = "Teleported.",
	}
end

function TeleportService.teleportPlayerToHub(player)
	local rootPart = getCharacterRoot(player)
	local hubConfig = LessonWorldConfig.hub

	if rootPart then
		rootPart.CFrame = CFrame.new(hubConfig.spawnPosition + Vector3.new(0, 0, 4))
		return {
			success = true,
			message = "Returned to hub.",
		}
	end

	return {
		success = false,
		message = "Hub teleport failed.",
	}
end

return TeleportService
