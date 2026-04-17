local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ProgressionConfig = require(ReplicatedStorage.Shared.Config.ProgressionConfig)
local ArenaConfig = require(ReplicatedStorage.Shared.Config.ArenaConfig)
local LessonStatus = require(ReplicatedStorage.Shared.Constants.LessonStatus)

local PlayerProgressStore = {}

local PROFILE_STORE_NAME = "LuaLabPlayerProgress_v1"

local sessionData = {}
local progressStore

local function getProgressStore()
	if progressStore == nil then
		local success, store = pcall(function()
			return DataStoreService:GetDataStore(PROFILE_STORE_NAME)
		end)

		if success then
			progressStore = store
		else
			progressStore = false
		end
	end

	return progressStore or nil
end

local function buildDefaultLessonState()
	local lessonState = {}

	for _, lessonId in ipairs(ProgressionConfig.StartingUnlockedLessons) do
		lessonState[lessonId] = LessonStatus.Unlocked
	end

	return lessonState
end

local function buildDefaultProfile()
	return {
		completedCount = 0,
		lessonState = buildDefaultLessonState(),
		arena = {
			rating = ArenaConfig.DefaultRating,
			peakRating = ArenaConfig.DefaultRating,
			matches = 0,
			wins = 0,
			losses = 0,
		},
	}
end

local function cloneLessonState(source)
	local lessonState = {}

	for lessonId, status in pairs(source) do
		lessonState[lessonId] = status
	end

	return lessonState
end

local function sanitizeProfile(rawProfile)
	local defaultProfile = buildDefaultProfile()

	if type(rawProfile) ~= "table" then
		return defaultProfile
	end

	local sanitizedLessonState = cloneLessonState(defaultProfile.lessonState)
	local rawLessonState = rawProfile.lessonState

	if type(rawLessonState) == "table" then
		for lessonId, status in pairs(rawLessonState) do
			if status == LessonStatus.Unlocked or status == LessonStatus.Completed then
				sanitizedLessonState[lessonId] = status
			end
		end
	end

	return {
		completedCount = tonumber(rawProfile.completedCount) or 0,
		lessonState = sanitizedLessonState,
		arena = {
			rating = math.max(0, tonumber(rawProfile.arena and rawProfile.arena.rating) or ArenaConfig.DefaultRating),
			peakRating = math.max(0, tonumber(rawProfile.arena and rawProfile.arena.peakRating) or ArenaConfig.DefaultRating),
			matches = math.max(0, tonumber(rawProfile.arena and rawProfile.arena.matches) or 0),
			wins = math.max(0, tonumber(rawProfile.arena and rawProfile.arena.wins) or 0),
			losses = math.max(0, tonumber(rawProfile.arena and rawProfile.arena.losses) or 0),
		},
	}
end

local function canUseDataStore()
	if RunService:IsStudio() then
		return ProgressionConfig.EnableDataStoreInStudio == true
	end

	return true
end

function PlayerProgressStore.load(player)
	local userId = player.UserId

	if sessionData[userId] then
		return sessionData[userId]
	end

	local profile = buildDefaultProfile()
	local store = getProgressStore()

	if store and canUseDataStore() then
		local success, savedData = pcall(function()
			return store:GetAsync(tostring(userId))
		end)

		if success then
			profile = sanitizeProfile(savedData)
		else
			warn("[LuaLab] Failed to load progress for userId " .. tostring(userId))
		end
	end

	sessionData[userId] = profile
	return profile
end

function PlayerProgressStore.get(player)
	return PlayerProgressStore.load(player)
end

function PlayerProgressStore.markCompleted(player, lessonId)
	local playerData = PlayerProgressStore.get(player)

	if playerData.lessonState[lessonId] ~= LessonStatus.Completed then
		playerData.lessonState[lessonId] = LessonStatus.Completed
		playerData.completedCount += 1
	end

	return playerData
end

function PlayerProgressStore.setUnlocked(player, lessonId)
	local playerData = PlayerProgressStore.get(player)

	if playerData.lessonState[lessonId] ~= LessonStatus.Completed then
		playerData.lessonState[lessonId] = LessonStatus.Unlocked
	end

	return playerData
end

function PlayerProgressStore.save(player)
	local userId = player.UserId
	local playerData = sessionData[userId]
	local store = getProgressStore()

	if not playerData or not store or not canUseDataStore() then
		return false
	end

	local payload = {
		completedCount = playerData.completedCount,
		lessonState = cloneLessonState(playerData.lessonState),
		arena = {
			rating = playerData.arena.rating,
			peakRating = playerData.arena.peakRating,
			matches = playerData.arena.matches,
			wins = playerData.arena.wins,
			losses = playerData.arena.losses,
		},
	}

	local success = pcall(function()
		store:SetAsync(tostring(userId), payload)
	end)

	if not success then
		warn("[LuaLab] Failed to save progress for userId " .. tostring(userId))
	end

	return success
end

function PlayerProgressStore.clear(player)
	sessionData[player.UserId] = nil
end

function PlayerProgressStore.updateArena(player, updater)
	local playerData = PlayerProgressStore.get(player)

	if type(playerData.arena) ~= "table" then
		playerData.arena = buildDefaultProfile().arena
	end

	if updater then
		updater(playerData.arena, playerData)
	end

	playerData.arena.rating = math.max(0, tonumber(playerData.arena.rating) or ArenaConfig.DefaultRating)
	playerData.arena.peakRating = math.max(playerData.arena.rating, tonumber(playerData.arena.peakRating) or ArenaConfig.DefaultRating)
	playerData.arena.matches = math.max(0, tonumber(playerData.arena.matches) or 0)
	playerData.arena.wins = math.max(0, tonumber(playerData.arena.wins) or 0)
	playerData.arena.losses = math.max(0, tonumber(playerData.arena.losses) or 0)

	return playerData
end

return PlayerProgressStore
