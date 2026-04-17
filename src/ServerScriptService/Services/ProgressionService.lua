local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ArenaConfig = require(ReplicatedStorage.Shared.Config.ArenaConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)
local LessonStatus = require(ReplicatedStorage.Shared.Constants.LessonStatus)
local Zones = require(ReplicatedStorage.Shared.Data.Zones)
local PlayerProgressStore = require(script.Parent.Parent.Data.PlayerProgressStore)

local ProgressionService = {}

local function unlockZoneLessons(player, zoneId)
	for _, zone in ipairs(Zones) do
		if zone.id == zoneId then
			for _, lessonId in ipairs(zone.lessonIds) do
				PlayerProgressStore.setUnlocked(player, lessonId)
			end
		end
	end
end

function ProgressionService.getPlayerState(player)
	return PlayerProgressStore.get(player)
end

function ProgressionService.getArenaProfile(player)
	local playerData = PlayerProgressStore.get(player)
	return playerData.arena
end

function ProgressionService.isArenaUnlocked(player)
	local playerData = PlayerProgressStore.get(player)
	return playerData.completedCount >= ArenaConfig.UnlockCompletedLessons
end

function ProgressionService.loadPlayerState(player)
	return PlayerProgressStore.load(player)
end

function ProgressionService.applyUnlocks(player)
	local playerData = PlayerProgressStore.get(player)

	for zoneId, requiredCompletions in pairs(ProgressionConfig.ZoneUnlockRequirements) do
		if playerData.completedCount >= requiredCompletions then
			unlockZoneLessons(player, zoneId)
		end
	end

	return playerData
end

function ProgressionService.markLessonCompleted(player, lessonId)
	local playerData = PlayerProgressStore.markCompleted(player, lessonId)

	ProgressionService.applyUnlocks(player)

	return playerData
end

function ProgressionService.getLessonStatus(player, lessonId)
	local playerData = PlayerProgressStore.get(player)

	return playerData.lessonState[lessonId] or LessonStatus.Locked
end

function ProgressionService.clearPlayerState(player)
	PlayerProgressStore.clear(player)
end

function ProgressionService.savePlayerState(player)
	return PlayerProgressStore.save(player)
end

function ProgressionService.updateArenaProfile(player, updater)
	return PlayerProgressStore.updateArena(player, updater)
end

return ProgressionService
