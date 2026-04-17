local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ArenaConfig = require(ReplicatedStorage.Shared.Config.ArenaConfig)
local ArenaChallenges = require(ReplicatedStorage.Shared.Data.ArenaChallenges)
local LessonValidator = require(script.Parent.Parent.MissionLogic.LessonValidator)
local ProgressionService = require(script.Parent.ProgressionService)

local ArenaService = {}

local activeChallenges = {}

local function getRankInfo(rating)
	local selectedTier = ArenaConfig.RankTiers[1]

	for _, tier in ipairs(ArenaConfig.RankTiers) do
		if rating >= tier.min then
			selectedTier = tier
		else
			break
		end
	end

	return {
		title = selectedTier.title,
		color = selectedTier.color,
	}
end

local function buildArenaState(player, extra)
	local arenaProfile = ProgressionService.getArenaProfile(player)
	local unlocked = ProgressionService.isArenaUnlocked(player)
	local rankInfo = getRankInfo(arenaProfile.rating or 0)
	local state = {
		unlocked = unlocked,
		rating = arenaProfile.rating or 0,
		peakRating = arenaProfile.peakRating or 0,
		matches = arenaProfile.matches or 0,
		wins = arenaProfile.wins or 0,
		losses = arenaProfile.losses or 0,
		rankTitle = rankInfo.title,
		rankColor = rankInfo.color,
		requiredCompletedLessons = ArenaConfig.UnlockCompletedLessons,
	}

	if extra then
		for key, value in pairs(extra) do
			state[key] = value
		end
	end

	return state
end

local function getActiveChallenge(player)
	return activeChallenges[player.UserId]
end

function ArenaService.getArenaState(player)
	local active = getActiveChallenge(player)

	return buildArenaState(player, {
		activeChallenge = active and {
			id = active.id,
			title = active.title,
			objective = active.objective,
			hint = active.hint,
			starterCode = active.starterCode,
			attempts = active.attempts,
			maxAttempts = ArenaConfig.MaxAttemptsPerChallenge,
		} or nil,
	})
end

function ArenaService.startSoloChallenge(player)
	if not ProgressionService.isArenaUnlocked(player) then
		return {
			success = false,
			message = "Complete more lessons to unlock the arena.",
			arenaState = ArenaService.getArenaState(player),
		}
	end

	local arenaProfile = ProgressionService.getArenaProfile(player)
	local nextIndex = ((arenaProfile.matches or 0) % #ArenaChallenges) + 1
	local challenge = ArenaChallenges[nextIndex]

	activeChallenges[player.UserId] = {
		id = challenge.id,
		title = challenge.title,
		objective = challenge.objective,
		hint = challenge.hint,
		starterCode = challenge.starterCode,
		expectedAnswer = challenge.expectedAnswer,
		attempts = 0,
		startedAt = os.clock(),
	}

	return {
		success = true,
		message = "Ranked challenge started.",
		arenaState = ArenaService.getArenaState(player),
	}
end

function ArenaService.submitSoloChallenge(player, submittedCode)
	local active = getActiveChallenge(player)

	if not active then
		return {
			success = false,
			message = "Start a ranked challenge first.",
			arenaState = ArenaService.getArenaState(player),
		}
	end

	active.attempts += 1
	local isCorrect = LessonValidator.validate({
		expectedAnswer = active.expectedAnswer,
	}, submittedCode)

	if not isCorrect then
		if active.attempts >= ArenaConfig.MaxAttemptsPerChallenge then
			local arenaProfile = ProgressionService.updateArenaProfile(player, function(profile)
				profile.matches += 1
				profile.losses += 1
				profile.rating = math.max(0, profile.rating - 12)
			end).arena
			local state = buildArenaState(player, {
				activeChallenge = nil,
				lastResult = {
					status = "failed",
					ratingDelta = -12,
					rating = arenaProfile.rating,
					timeSeconds = math.floor(os.clock() - active.startedAt),
					attempts = active.attempts,
				},
			})

			activeChallenges[player.UserId] = nil

			return {
				success = false,
				message = "Arena failed. Rating -12.",
				arenaState = state,
			}
		end

		return {
			success = false,
			message = string.format("Wrong answer. Attempts %d/%d.", active.attempts, ArenaConfig.MaxAttemptsPerChallenge),
			arenaState = ArenaService.getArenaState(player),
		}
	end

	local elapsedSeconds = os.clock() - active.startedAt
	local baseDelta

	if elapsedSeconds <= 15 then
		baseDelta = 30
	elseif elapsedSeconds <= 30 then
		baseDelta = 24
	elseif elapsedSeconds <= 60 then
		baseDelta = 18
	else
		baseDelta = 12
	end

	local finalDelta = math.max(8, baseDelta - ((active.attempts - 1) * 3))
	local arenaProfile = ProgressionService.updateArenaProfile(player, function(profile)
		profile.matches += 1
		profile.wins += 1
		profile.rating += finalDelta
		profile.peakRating = math.max(profile.peakRating, profile.rating)
	end).arena

	local state = buildArenaState(player, {
		activeChallenge = nil,
		lastResult = {
			status = "success",
			ratingDelta = finalDelta,
			rating = arenaProfile.rating,
			timeSeconds = math.floor(elapsedSeconds * 10 + 0.5) / 10,
			attempts = active.attempts,
		},
	})

	activeChallenges[player.UserId] = nil

	return {
		success = true,
		message = string.format("Arena clear. Rating +%d.", finalDelta),
		arenaState = state,
	}
end

function ArenaService.clearPlayerState(player)
	activeChallenges[player.UserId] = nil
end

return ArenaService
