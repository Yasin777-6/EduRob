local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local RemoteNames = require(ReplicatedStorage.Shared.Constants.RemoteNames)

local TerminalService = {}

local terminalDebounce = {}

local function fireOpenEditor(player, lessonId)
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	local openLessonEditor = remotesFolder and remotesFolder:FindFirstChild(RemoteNames.OpenLessonEditor)

	if openLessonEditor then
		openLessonEditor:FireClient(player, lessonId)
	end
end

local function canTrigger(player, lessonId)
	local key = tostring(player.UserId) .. ":" .. lessonId
	local now = os.clock()
	local lastTrigger = terminalDebounce[key]

	if lastTrigger and (now - lastTrigger) < 1 then
		return false
	end

	terminalDebounce[key] = now
	return true
end

local function connectPrompt(prompt, lessonId)
	prompt.Triggered:Connect(function(player)
		if canTrigger(player, lessonId) then
			fireOpenEditor(player, lessonId)
		end
	end)
end

function TerminalService.initialize()
	local lessonsFolder = Workspace:FindFirstChild("LuaLabLessons")

	if not lessonsFolder then
		return
	end

	for _, lessonFolder in ipairs(lessonsFolder:GetChildren()) do
		local lessonId = lessonFolder:GetAttribute("LessonId")
		local terminalBase = lessonFolder:FindFirstChild("TerminalBase")
		local terminalScreen = lessonFolder:FindFirstChild("TerminalScreen")

		if lessonId and terminalBase then
			local basePrompt = terminalBase:FindFirstChild("TerminalPrompt")

			if basePrompt then
				connectPrompt(basePrompt, lessonId)
			end
		end

		if lessonId and terminalScreen then
			local screenPrompt = terminalScreen:FindFirstChild("ScreenPrompt")

			if screenPrompt then
				connectPrompt(screenPrompt, lessonId)
			end
		end
	end
end

return TerminalService
