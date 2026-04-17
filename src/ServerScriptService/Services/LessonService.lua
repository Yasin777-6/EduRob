local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lessons = require(ReplicatedStorage.Shared.Data.Lessons)
local LessonStatus = require(ReplicatedStorage.Shared.Constants.LessonStatus)
local LessonValidator = require(script.Parent.Parent.MissionLogic.LessonValidator)
local ProgressionService = require(script.Parent.ProgressionService)
local WorldActionService = require(script.Parent.WorldActionService)

local LessonService = {}

function LessonService.getLessonState(player)
	local playerData = ProgressionService.getPlayerState(player)
	local snapshot = {}

	for lessonId, lessonDefinition in pairs(Lessons) do
		snapshot[lessonId] = {
			id = lessonDefinition.id,
			title = lessonDefinition.title,
			zoneId = lessonDefinition.zoneId,
			order = lessonDefinition.order,
			concept = lessonDefinition.concept,
			difficulty = lessonDefinition.difficulty,
			objective = lessonDefinition.objective,
			hint = lessonDefinition.hint,
			starterCode = lessonDefinition.starterCode,
			status = playerData.lessonState[lessonId] or "Locked",
		}
	end

	return snapshot
end

function LessonService.submitAnswer(player, lessonId, submittedCode)
	local lessonDefinition = Lessons[lessonId]

	if not lessonDefinition then
		return {
			success = false,
			message = "Lesson not found.",
		}
	end

	local lessonStatus = ProgressionService.getLessonStatus(player, lessonId)

	if lessonStatus ~= LessonStatus.Unlocked and lessonStatus ~= LessonStatus.Completed then
		return {
			success = false,
			message = "Lesson is locked.",
		}
	end

	local previewMessage = WorldActionService.previewAction(lessonId, submittedCode)

	local isCorrect = LessonValidator.validate(lessonDefinition, submittedCode)

	if not isCorrect then
		return {
			success = false,
			message = previewMessage or "FAILED. Check the required value or syntax.",
		}
	end

	ProgressionService.markLessonCompleted(player, lessonId)
	WorldActionService.applyAction(lessonId, lessonDefinition.worldAction, submittedCode)

	return {
		success = true,
		message = "Lesson complete.",
		lessonId = lessonId,
		worldAction = lessonDefinition.worldAction,
		reward = lessonDefinition.reward,
		submittedCode = submittedCode,
	}
end

function LessonService.resetLesson(lessonId)
	local lessonDefinition = Lessons[lessonId]

	if lessonDefinition then
		WorldActionService.resetAction(lessonId)
	end
end

return LessonService
