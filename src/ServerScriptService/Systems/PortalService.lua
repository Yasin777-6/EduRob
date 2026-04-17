local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local TeleportService = require(script.Parent.Parent.Services.TeleportService)

local PortalService = {}

local portalDebounce = {}

local function getPlayerFromHit(hit)
	local character = hit and hit.Parent

	if not character then
		return nil
	end

	return Players:GetPlayerFromCharacter(character)
end

local function canTrigger(player, lessonId)
	local key = tostring(player.UserId) .. ":" .. lessonId
	local now = os.clock()
	local lastTrigger = portalDebounce[key]

	if lastTrigger and (now - lastTrigger) < 1 then
		return false
	end

	portalDebounce[key] = now
	return true
end

function PortalService.initialize()
	local hub = Workspace:FindFirstChild("LuaLabHub")
	local portalsFolder = hub and hub:FindFirstChild("LessonPortals")

	if not portalsFolder then
		return
	end

	for _, portal in ipairs(portalsFolder:GetChildren()) do
		if portal:IsA("BasePart") then
			local prompt = portal:FindFirstChild("PortalPrompt")
			local lessonId = portal:GetAttribute("LessonId")

			if prompt and lessonId then
				prompt.Triggered:Connect(function(player)
					if canTrigger(player, lessonId) then
						TeleportService.teleportPlayerToLesson(player, lessonId)
					end
				end)
			end

			if lessonId then
				portal.Touched:Connect(function(hit)
					local player = getPlayerFromHit(hit)

					if player and canTrigger(player, lessonId) then
						TeleportService.teleportPlayerToLesson(player, lessonId)
					end
				end)
			end
		end
	end
end

return PortalService
