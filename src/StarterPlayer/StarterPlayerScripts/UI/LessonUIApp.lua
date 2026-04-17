local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LessonController = require(script.Parent.Parent.Controllers.LessonController)
local LessonPanelView = require(script.Parent.LessonPanelView)
local Theme = require(ReplicatedStorage.Shared.Config.UITheme)

local LessonUIApp = {}
LessonUIApp.__index = LessonUIApp

local function debugLog(message)
	warn("[LuaLab][UIApp] " .. message)
end

function LessonUIApp.new()
	local self = setmetatable({}, LessonUIApp)

	self.player = Players.LocalPlayer
	self.playerGui = self.player:WaitForChild("PlayerGui")
	self.lessonController = LessonController.new()
	self.view = LessonPanelView.new(self.playerGui, Theme)
	self.selectedLessonId = nil
	self.arenaState = nil
	debugLog("LessonUIApp constructed")

	return self
end

function LessonUIApp:openTerminalForLesson(lessonId)
	self.view:setMenuVisible(false)
	self.view:setVisible(true)
	self:selectLesson(lessonId)
	self.view:setFeedback("Terminal connected.", true)
end

function LessonUIApp:refreshLessonMenu()
	self.view:updateLevels(self.lessonController:getOrderedLessons(), function(lesson)
		debugLog("Teleport menu selected " .. lesson.id)
		local result = self.lessonController:teleportToLesson(lesson.id)
		self.view:setFeedback(result.message, result.success)
		if result.success then
			self.view:setMenuVisible(false)
		end
	end)
end

function LessonUIApp:getCompletedLessonsCount()
	local completed = 0

	for _, lesson in ipairs(self.lessonController:getOrderedLessons()) do
		if lesson.status == "Completed" then
			completed += 1
		end
	end

	return completed
end

function LessonUIApp:renderArenaAndProfile()
	if self.arenaState then
		self.view:renderArenaState(self.arenaState)
		self.view:renderProfile(self.arenaState, self:getCompletedLessonsCount())
	end
end

function LessonUIApp:refreshArenaState()
	self.arenaState = self.lessonController:fetchArenaState()
	self:renderArenaAndProfile()
end

function LessonUIApp:selectLesson(lessonId)
	local lesson = self.lessonController:getLessonById(lessonId)

	if not lesson or lesson.status == "Locked" then
		self.view:setFeedback("This lesson is locked.", false)
		return
	end

	self.selectedLessonId = lessonId
	self.view:renderLessonDetails(lesson)
	self.view:setFeedback("", false)
end

function LessonUIApp:refreshSelectedLessonMetadata()
	if not self.selectedLessonId then
		return
	end

	local lesson = self.lessonController:getLessonById(self.selectedLessonId)

	if lesson then
		self.view:updateLessonMetadata(lesson)
	end
end

function LessonUIApp:bindRemotes()
	debugLog("Binding remotes")
	self.lessonController:bindStateUpdates(function()
		debugLog("Received lesson state update")
		self:refreshLessonMenu()
		self:refreshArenaState()
		self:refreshSelectedLessonMetadata()
	end)

	self.lessonController:bindOpenLessonEditor(function(lessonId)
		debugLog("Received OpenLessonEditor for " .. lessonId)
		self:openTerminalForLesson(lessonId)
	end)
end

function LessonUIApp:bindButtons()
	debugLog("Binding buttons")
	self.view.codeBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.view:refreshCodeLayout()
	end)

	self.view.menuToggleButton.Activated:Connect(function()
		self.view:setArenaVisible(false)
		self.view:setProfileVisible(false)
		self.view:toggleLevels()
	end)

	self.view.arenaButton.Activated:Connect(function()
		self.view:setMenuVisible(false)
		self.view:setProfileVisible(false)
		self.view:toggleArena()
	end)

	self.view.profileButton.Activated:Connect(function()
		self.view:setMenuVisible(false)
		self.view:setArenaVisible(false)
		self.view:toggleProfile()
	end)

	self.view.levelsButton.Activated:Connect(function()
		self.view:toggleLevels()
	end)

	self.view.levelsCloseButton.Activated:Connect(function()
		self.view:setMenuVisible(false)
	end)

	self.view.arenaCloseButton.Activated:Connect(function()
		self.view:setArenaVisible(false)
	end)

	self.view.profileCloseButton.Activated:Connect(function()
		self.view:setProfileVisible(false)
	end)

	self.view.closeButton.Activated:Connect(function()
		self.view:setVisible(false)
		self.view:setFeedback("Terminal closed.", true)
	end)

	self.view.runButton.Activated:Connect(function()
		debugLog("Run button activated")
		self.view.feedbackLabel.Text = "RUNNING..."
		self.view.feedbackLabel.TextColor3 = Theme.Colors.text
		self.view:setResultState("running")
		self.view:showStatusBanner("RUNNING", Theme.Colors.text, 0.6)

		if not self.selectedLessonId then
			self.view:setFeedback("Open the room terminal first.", false)
			return
		end

		debugLog("Submitting lesson " .. self.selectedLessonId)
		local result = self.lessonController:submitAnswer(self.selectedLessonId, self.view.codeBox.Text)
		debugLog("Submit result success=" .. tostring(result.success) .. " message=" .. tostring(result.message))
		self.view:setFeedback(result.message, result.success)

		if result.success then
			self.view.feedbackLabel.Text = "SUCCESS: " .. result.message
			self.view.feedbackLabel.TextColor3 = Theme.Colors.success
			self.view:setResultState("success", result.message)
			self.view:playSuccess()
			self:refreshLessonMenu()
		else
			self.view.feedbackLabel.Text = "FAILED: " .. result.message
			self.view.feedbackLabel.TextColor3 = Theme.Colors.error
			self.view:setResultState("error", result.message)
			self.view:playFailure()
		end
	end)

	self.view.arenaCodeBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.view:refreshArenaCodeLayout()
	end)

	self.view.arenaStartButton.Activated:Connect(function()
		debugLog("Arena start button activated")
		local result = self.lessonController:startArenaChallenge()
		self.arenaState = result.arenaState or self.arenaState
		self:renderArenaAndProfile()
		if self.arenaState and self.arenaState.activeChallenge then
			self.view.arenaCodeBox.Text = self.arenaState.activeChallenge.starterCode or ""
			self.view:refreshArenaCodeLayout()
		end
		self.view.arenaResultLabel.TextColor3 = result.success and Theme.Colors.success or Theme.Colors.error
		self.view.arenaResultLabel.Text = result.message
	end)

	self.view.arenaRunButton.Activated:Connect(function()
		debugLog("Arena submit button activated")
		local result = self.lessonController:submitArenaChallenge(self.view.arenaCodeBox.Text)
		self.arenaState = result.arenaState or self.arenaState
		self:renderArenaAndProfile()
		self.view.arenaResultLabel.TextColor3 = result.success and Theme.Colors.success or Theme.Colors.error
		self.view.arenaResultLabel.Text = result.message .. "\n" .. self.view.arenaResultLabel.Text
	end)

	self.view.resetButton.Activated:Connect(function()
		debugLog("Reset button activated")
		if not self.selectedLessonId then
			self.view:setFeedback("Open the room terminal first.", false)
			return
		end

		self.lessonController:resetLesson(self.selectedLessonId)

		local lesson = self.lessonController:getLessonById(self.selectedLessonId)
		if lesson then
			self.view.codeBox.Text = lesson.starterCode
			self.view:refreshCodeLayout()
		end

		self.view:setFeedback("Lesson reset.", true)
		self.view:setResultState("idle")
	end)

	self.view.hubButton.Activated:Connect(function()
		debugLog("Hub button activated")
		local result = self.lessonController:teleportToHub()
		self.view:setFeedback(result.message, result.success)
	end)
end

function LessonUIApp:start()
	debugLog("Starting app")
	self:bindRemotes()
	self:bindButtons()
	self.lessonController:fetchLessonState()
	debugLog("Fetched lesson state")
	self:refreshLessonMenu()
	self:refreshArenaState()
	self.view:setVisible(false)
	self.view:setMenuVisible(true)
	self.view:setArenaVisible(false)
	self.view:setProfileVisible(false)
	debugLog("Terminal window hidden until room terminal opens it")
end

return LessonUIApp
