local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local TeleportService = require(script.Parent.Parent.Services.TeleportService)

local ExitService = {}

local exitDebounce = {}

local function getPlayerFromHit(hit)
	local character = hit and hit.Parent

	if not character then
		return nil
	end

	return Players:GetPlayerFromCharacter(character)
end

local function canTrigger(player, exitId)
	local key = tostring(player.UserId) .. ":" .. exitId
	local now = os.clock()
	local lastTrigger = exitDebounce[key]

	if lastTrigger and (now - lastTrigger) < 1 then
		return false
	end

	exitDebounce[key] = now
	return true
end

function ExitService.initialize()
	local lessonsFolder = Workspace:FindFirstChild("LuaLabLessons")

	if not lessonsFolder then
		return
	end

	for _, lessonFolder in ipairs(lessonsFolder:GetChildren()) do
		local exitPad = lessonFolder:FindFirstChild("ExitPad")

		if exitPad then
			local exitId = lessonFolder.Name

			exitPad.Touched:Connect(function(hit)
				local player = getPlayerFromHit(hit)

				if player and canTrigger(player, exitId) then
					TeleportService.teleportPlayerToHub(player)
				end
			end)
		end
	end
end

return ExitService
