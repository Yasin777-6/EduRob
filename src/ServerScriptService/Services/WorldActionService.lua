local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LessonWorldConfig = require(ReplicatedStorage.Shared.Data.LessonWorldConfig)
local WorldActionService = {}

local function findLessonFolder(lessonId)
	local lessonsFolder = Workspace:FindFirstChild("LuaLabLessons")

	if not lessonsFolder then
		return nil
	end

	return lessonsFolder:FindFirstChild(lessonId)
end

local function findLabelTarget(part)
	if not part then
		return nil
	end

	local surfaceText = part:FindFirstChild("SurfaceText")

	if surfaceText then
		return surfaceText:FindFirstChildWhichIsA("TextLabel")
	end

	local billboard = part:FindFirstChild("Label")

	if not billboard then
		return nil
	end

	return billboard:FindFirstChildWhichIsA("TextLabel")
end

local function setRoomCompletedLook(lessonFolder)
	for _, child in ipairs(lessonFolder:GetDescendants()) do
		if child:IsA("BasePart") then
			if child.Name == "Floor" then
				child.Color = Color3.fromRGB(180, 245, 198)
			elseif child.Name == "Accent" then
				child.Color = Color3.fromRGB(87, 214, 144)
			elseif child.Name == "BackWall" or child.Name == "LeftWall" or child.Name == "RightWall" then
				child.Color = Color3.fromRGB(196, 236, 208)
			elseif child.Name == "ExitPad" then
				child.Color = Color3.fromRGB(87, 214, 144)
			elseif child.Name == "LessonSign" or child.Name == "ExitSign" then
				child.Color = Color3.fromRGB(22, 94, 50)
			elseif child.Name == "TerminalAccent" then
				child.Color = Color3.fromRGB(87, 214, 144)
			elseif child.Name == "TerminalScreen" then
				child.Color = Color3.fromRGB(8, 26, 12)
			end
		end
	end
end

local function resetRoomCompletedLook(lessonFolder)
	local lessonId = lessonFolder.Name
	local lessonConfig = LessonWorldConfig.lessons[lessonId]
	local accentColor = lessonConfig and lessonConfig.themeColor or Color3.fromRGB(77, 163, 255)

	for _, child in ipairs(lessonFolder:GetDescendants()) do
		if child:IsA("BasePart") then
			if child.Name == "Floor" then
				child.Color = Color3.fromRGB(235, 238, 245)
			elseif child.Name == "Accent" then
				child.Color = accentColor
			elseif child.Name == "BackWall" or child.Name == "LeftWall" or child.Name == "RightWall" then
				child.Color = Color3.fromRGB(215, 222, 235)
			elseif child.Name == "ExitPad" then
				child.Color = Color3.fromRGB(87, 214, 144)
			elseif child.Name == "LessonSign" or child.Name == "ExitSign" then
				child.Color = Color3.fromRGB(16, 22, 31)
			elseif child.Name == "TerminalAccent" then
				child.Color = accentColor
			elseif child.Name == "TerminalScreen" then
				child.Color = Color3.fromRGB(5, 8, 6)
			end
		end
	end
end

local function setPartColor(part, color)
	if part then
		part.Color = color
	end
end

local function setPartTransparency(part, transparency, canCollide)
	if part then
		part.Transparency = transparency
		if canCollide ~= nil then
			part.CanCollide = canCollide
		end
	end
end

local function findDescendantByName(parent, targetName)
	if not parent then
		return nil
	end

	for _, descendant in ipairs(parent:GetDescendants()) do
		if descendant.Name == targetName then
			return descendant
		end
	end

	return nil
end

local function findGeneratorTaskValue(lessonFolder)
	local reactor = lessonFolder and (lessonFolder:FindFirstChild("ReactorShell") or lessonFolder:FindFirstChild("Generator"))

	if reactor and reactor:IsA("Model") then
		local taskCompleted = reactor:FindFirstChild("TaskCompleted")
		if taskCompleted and taskCompleted:IsA("BoolValue") then
			return taskCompleted, reactor
		end
	end

	local taskCompleted = findDescendantByName(lessonFolder, "TaskCompleted")
	if taskCompleted and taskCompleted:IsA("BoolValue") then
		return taskCompleted, taskCompleted.Parent
	end

	return nil, reactor
end

local function pulsePart(part, targetColor, targetTransparency)
	if not part then
		return
	end

	TweenService:Create(part, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Color = targetColor or part.Color,
		Transparency = targetTransparency or part.Transparency,
	}):Play()
end

local function spinRotor(part, turns, duration)
	if not part then
		return
	end

	local startCFrame = part.CFrame
	local goal = { CFrame = startCFrame * CFrame.Angles(0, math.rad(180 * turns), 0) }
	TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), goal):Play()
end

local function applyOpenDoor(lessonFolder)
	local door = lessonFolder and lessonFolder:FindFirstChild("Door")
	local panelLeft = lessonFolder and lessonFolder:FindFirstChild("DoorPanelLeft")
	local panelRight = lessonFolder and lessonFolder:FindFirstChild("DoorPanelRight")
	local panelLeftInset = lessonFolder and lessonFolder:FindFirstChild("DoorPanelLeftInset")
	local panelRightInset = lessonFolder and lessonFolder:FindFirstChild("DoorPanelRightInset")
	local centerSeal = lessonFolder and lessonFolder:FindFirstChild("DoorCenterSeal")
	setPartColor(door, Color3.fromRGB(87, 214, 144))
	setPartTransparency(door, 0.35, false)
	setPartColor(panelLeft, Color3.fromRGB(87, 214, 144))
	setPartColor(panelRight, Color3.fromRGB(87, 214, 144))
	setPartColor(panelLeftInset, Color3.fromRGB(200, 255, 215))
	setPartColor(panelRightInset, Color3.fromRGB(200, 255, 215))
	setPartColor(centerSeal, Color3.fromRGB(200, 255, 215))
end

local function resetOpenDoor(lessonFolder)
	local door = lessonFolder and lessonFolder:FindFirstChild("Door")
	local panelLeft = lessonFolder and lessonFolder:FindFirstChild("DoorPanelLeft")
	local panelRight = lessonFolder and lessonFolder:FindFirstChild("DoorPanelRight")
	local panelLeftInset = lessonFolder and lessonFolder:FindFirstChild("DoorPanelLeftInset")
	local panelRightInset = lessonFolder and lessonFolder:FindFirstChild("DoorPanelRightInset")
	local centerSeal = lessonFolder and lessonFolder:FindFirstChild("DoorCenterSeal")
	setPartColor(door, Color3.fromRGB(239, 99, 99))
	setPartTransparency(door, 0, true)
	setPartColor(panelLeft, Color3.fromRGB(255, 220, 120))
	setPartColor(panelRight, Color3.fromRGB(255, 220, 120))
	setPartColor(panelLeftInset, Color3.fromRGB(255, 245, 153))
	setPartColor(panelRightInset, Color3.fromRGB(255, 245, 153))
	setPartColor(centerSeal, Color3.fromRGB(255, 245, 153))
end

local function extractBotName(submittedCode)
	if not submittedCode then
		return nil
	end

	return string.match(submittedCode, "botName%s*=%s*\"([^\"]+)\"")
end

local function applyUpdateBotName(lessonFolder, submittedCode)
	local display = lessonFolder and lessonFolder:FindFirstChild("NameDisplay")
	local label = findLabelTarget(display)
	local botName = extractBotName(submittedCode) or "SPARKY"

	if label then
		label.Text = string.upper(botName)
		label.TextSize = 48
	end

	setPartColor(display, Color3.fromRGB(77, 163, 255))
end

local function previewUpdateBotName(lessonFolder, submittedCode)
	local display = lessonFolder and lessonFolder:FindFirstChild("NameDisplay")
	local label = findLabelTarget(display)
	local botName = string.match(submittedCode, "botName%s*=%s*\"([^\"]+)\"")

	if label and botName then
		label.Text = string.upper(botName)
		label.TextSize = 48
		setPartColor(display, Color3.fromRGB(77, 163, 255))
	end
end

local function resetUpdateBotName(lessonFolder)
	local display = lessonFolder and lessonFolder:FindFirstChild("NameDisplay")
	local label = findLabelTarget(display)

	if label then
		label.Text = "UNKNOWN"
		label.TextSize = 48
	end

	setPartColor(display, Color3.fromRGB(16, 22, 31))
end

local function applyRaisePlatform(lessonFolder)
	local platform = lessonFolder and lessonFolder:FindFirstChild("LiftPlatform")
	local core = lessonFolder and lessonFolder:FindFirstChild("LiftCore")

	if platform then
		platform.Position = Vector3.new(platform.Position.X, 12.5, platform.Position.Z)
	end

	if core then
		core.Position = Vector3.new(core.Position.X, 13.1, core.Position.Z)
		setPartColor(core, Color3.fromRGB(220, 255, 225))
	end
end

local function previewRaisePlatform(lessonFolder, submittedCode)
	local platform = lessonFolder and lessonFolder:FindFirstChild("LiftPlatform")
	local core = lessonFolder and lessonFolder:FindFirstChild("LiftCore")
	local value = tonumber(string.match(submittedCode, "platformHeight%s*=%s*(%-?%d+)"))

	if platform and value then
		local clampedValue = math.clamp(value, 0, 12)
		platform.Position = Vector3.new(platform.Position.X, 0.5 + clampedValue, platform.Position.Z)

		if core then
			core.Position = Vector3.new(core.Position.X, 1.1 + clampedValue, core.Position.Z)
		end
	end

	return value
end

local function resetRaisePlatform(lessonFolder)
	local platform = lessonFolder and lessonFolder:FindFirstChild("LiftPlatform")
	local core = lessonFolder and lessonFolder:FindFirstChild("LiftCore")

	if platform then
		platform.Position = Vector3.new(platform.Position.X, 0.6, platform.Position.Z)
	end

	if core then
		core.Position = Vector3.new(core.Position.X, 1.2, core.Position.Z)
		setPartColor(core, Color3.fromRGB(200, 255, 215))
	end
end

local function applyActivateBridge(lessonFolder)
	local bridge = lessonFolder and lessonFolder:FindFirstChild("Bridge")
	local reactor = lessonFolder and (lessonFolder:FindFirstChild("ReactorShell") or lessonFolder:FindFirstChild("Generator"))
	local reactorCore = lessonFolder and (lessonFolder:FindFirstChild("ReactorCore") or lessonFolder:FindFirstChild("GeneratorCore"))
	local ringA = lessonFolder and (lessonFolder:FindFirstChild("ReactorEnergyRingA") or lessonFolder:FindFirstChild("GeneratorEnergyRingA"))
	local ringB = lessonFolder and (lessonFolder:FindFirstChild("ReactorEnergyRingB") or lessonFolder:FindFirstChild("GeneratorEnergyRingB"))
	local ringC = lessonFolder and (lessonFolder:FindFirstChild("ReactorEnergyRingC") or lessonFolder:FindFirstChild("GeneratorEnergyRingC"))
	local bridgeRailLeft = lessonFolder and lessonFolder:FindFirstChild("BridgeRailLeft")
	local bridgeRailRight = lessonFolder and lessonFolder:FindFirstChild("BridgeRailRight")
	local rotorA = lessonFolder and (lessonFolder:FindFirstChild("ReactorRingVertical") or lessonFolder:FindFirstChild("GeneratorRotor"))
	local rotorB = lessonFolder and (lessonFolder:FindFirstChild("ReactorRingHorizontal") or lessonFolder:FindFirstChild("GeneratorRotorCross"))
	local reactorDisplay = lessonFolder and (lessonFolder:FindFirstChild("ReactorDisplay") or lessonFolder:FindFirstChild("GeneratorDisplay"))
	local reactorLabel = findLabelTarget(reactorDisplay)
	local taskCompleted = findGeneratorTaskValue(lessonFolder)

	setPartTransparency(bridge, 0, true)
	setPartColor(bridge, Color3.fromRGB(255, 213, 79))
	if reactor and reactor:IsA("BasePart") then
		setPartColor(reactor, Color3.fromRGB(255, 213, 79))
	end
	pulsePart(reactorCore, Color3.fromRGB(255, 245, 153), 0.02)
	pulsePart(ringA, Color3.fromRGB(255, 245, 153), 0.02)
	pulsePart(ringB, Color3.fromRGB(255, 245, 153), 0.02)
	pulsePart(ringC, Color3.fromRGB(255, 245, 153), 0.02)
	pulsePart(rotorA, Color3.fromRGB(255, 245, 153), 0.02)
	pulsePart(rotorB, Color3.fromRGB(255, 245, 153), 0.02)
	spinRotor(rotorA, 8, 0.55)
	spinRotor(rotorB, 8, 0.55)
	setPartTransparency(bridgeRailLeft, 0.08, false)
	setPartTransparency(bridgeRailRight, 0.08, false)
	if reactorLabel then
		reactorLabel.Text = "REACTOR\nSTABLE"
		reactorLabel.TextColor3 = Color3.fromRGB(220, 255, 220)
	end

	if taskCompleted then
		taskCompleted.Value = true
	end
end

local function resetActivateBridge(lessonFolder)
	local bridge = lessonFolder and lessonFolder:FindFirstChild("Bridge")
	local reactor = lessonFolder and (lessonFolder:FindFirstChild("ReactorShell") or lessonFolder:FindFirstChild("Generator"))
	local reactorCore = lessonFolder and (lessonFolder:FindFirstChild("ReactorCore") or lessonFolder:FindFirstChild("GeneratorCore"))
	local ringA = lessonFolder and (lessonFolder:FindFirstChild("ReactorEnergyRingA") or lessonFolder:FindFirstChild("GeneratorEnergyRingA"))
	local ringB = lessonFolder and (lessonFolder:FindFirstChild("ReactorEnergyRingB") or lessonFolder:FindFirstChild("GeneratorEnergyRingB"))
	local ringC = lessonFolder and (lessonFolder:FindFirstChild("ReactorEnergyRingC") or lessonFolder:FindFirstChild("GeneratorEnergyRingC"))
	local bridgeRailLeft = lessonFolder and lessonFolder:FindFirstChild("BridgeRailLeft")
	local bridgeRailRight = lessonFolder and lessonFolder:FindFirstChild("BridgeRailRight")
	local rotorA = lessonFolder and (lessonFolder:FindFirstChild("ReactorRingVertical") or lessonFolder:FindFirstChild("GeneratorRotor"))
	local rotorB = lessonFolder and (lessonFolder:FindFirstChild("ReactorRingHorizontal") or lessonFolder:FindFirstChild("GeneratorRotorCross"))
	local reactorDisplay = lessonFolder and (lessonFolder:FindFirstChild("ReactorDisplay") or lessonFolder:FindFirstChild("GeneratorDisplay"))
	local reactorLabel = findLabelTarget(reactorDisplay)
	local taskCompleted = findGeneratorTaskValue(lessonFolder)

	setPartTransparency(bridge, 0.75, false)
	setPartColor(bridge, Color3.fromRGB(99, 102, 110))
	if reactor and reactor:IsA("BasePart") then
		setPartColor(reactor, Color3.fromRGB(44, 54, 72))
	end
	setPartColor(reactorCore, Color3.fromRGB(255, 213, 79))
	setPartTransparency(reactorCore, 0.15, false)
	setPartColor(ringA, Color3.fromRGB(255, 245, 153))
	setPartColor(ringB, Color3.fromRGB(255, 245, 153))
	setPartColor(ringC, Color3.fromRGB(255, 245, 153))
	setPartTransparency(ringA, 0.18, false)
	setPartTransparency(ringB, 0.18, false)
	setPartTransparency(ringC, 0.18, false)
	setPartColor(rotorA, Color3.fromRGB(200, 214, 255))
	setPartColor(rotorB, Color3.fromRGB(200, 214, 255))
	setPartTransparency(rotorA, 0.2, false)
	setPartTransparency(rotorB, 0.2, false)
	setPartTransparency(bridgeRailLeft, 0.75, false)
	setPartTransparency(bridgeRailRight, 0.75, false)
	if reactorLabel then
		reactorLabel.Text = "REACTOR\nUNSTABLE"
		reactorLabel.TextColor3 = Color3.fromRGB(255, 220, 220)
	end

	if taskCompleted then
		taskCompleted.Value = false
	end
end

local function applyOpenGate(lessonFolder)
	local gate = lessonFolder and lessonFolder:FindFirstChild("Gate")
	local stripeA = lessonFolder and lessonFolder:FindFirstChild("GateStripeA")
	local stripeB = lessonFolder and lessonFolder:FindFirstChild("GateStripeB")
	setPartColor(gate, Color3.fromRGB(87, 214, 144))
	setPartTransparency(gate, 0.35, false)
	setPartColor(stripeA, Color3.fromRGB(87, 214, 144))
	setPartColor(stripeB, Color3.fromRGB(87, 214, 144))
end

local function resetOpenGate(lessonFolder)
	local gate = lessonFolder and lessonFolder:FindFirstChild("Gate")
	local stripeA = lessonFolder and lessonFolder:FindFirstChild("GateStripeA")
	local stripeB = lessonFolder and lessonFolder:FindFirstChild("GateStripeB")
	setPartColor(gate, Color3.fromRGB(239, 99, 99))
	setPartTransparency(gate, 0, true)
	setPartColor(stripeA, Color3.fromRGB(255, 220, 120))
	setPartColor(stripeB, Color3.fromRGB(255, 220, 120))
end

local function applySafeHallway(lessonFolder)
	for _, child in ipairs(lessonFolder:GetChildren()) do
		if string.find(child.Name, "SafeLight", 1, true) then
			setPartColor(child, Color3.fromRGB(77, 163, 255))
		elseif string.find(child.Name, "WarningStrip", 1, true) then
			setPartColor(child, Color3.fromRGB(77, 163, 255))
		end
	end

	local board = lessonFolder and lessonFolder:FindFirstChild("HallwayStatusBoard")
	local boardLabel = findLabelTarget(board)
	if boardLabel then
		boardLabel.Text = "SHIELD ON"
		boardLabel.TextColor3 = Color3.fromRGB(210, 235, 255)
	end

	local laneGlow = lessonFolder and lessonFolder:FindFirstChild("HallwayLaneGlow")
	local shield = lessonFolder and lessonFolder:FindFirstChild("SafetyShield")
	local beacon = lessonFolder and (lessonFolder:FindFirstChild("AlertBeacon") or lessonFolder:FindFirstChild("AlarmSiren"))
	local alertGlow = lessonFolder and lessonFolder:FindFirstChild("AlertGlow")
	setPartColor(laneGlow, Color3.fromRGB(77, 163, 255))
	setPartColor(shield, Color3.fromRGB(77, 163, 255))
	setPartTransparency(shield, 0.2, false)
	setPartColor(beacon, Color3.fromRGB(110, 120, 142))
	setPartColor(alertGlow, Color3.fromRGB(110, 120, 142))
end

local function resetSafeHallway(lessonFolder)
	for _, child in ipairs(lessonFolder:GetChildren()) do
		if string.find(child.Name, "SafeLight", 1, true) then
			setPartColor(child, Color3.fromRGB(239, 99, 99))
		elseif string.find(child.Name, "WarningStrip", 1, true) then
			setPartColor(child, Color3.fromRGB(239, 99, 99))
		end
	end

	local board = lessonFolder and lessonFolder:FindFirstChild("HallwayStatusBoard")
	local boardLabel = findLabelTarget(board)
	if boardLabel then
		boardLabel.Text = "ALERT MODE"
		boardLabel.TextColor3 = Color3.fromRGB(255, 210, 210)
	end

	local laneGlow = lessonFolder and lessonFolder:FindFirstChild("HallwayLaneGlow")
	local shield = lessonFolder and lessonFolder:FindFirstChild("SafetyShield")
	local beacon = lessonFolder and (lessonFolder:FindFirstChild("AlertBeacon") or lessonFolder:FindFirstChild("AlarmSiren"))
	local alertGlow = lessonFolder and lessonFolder:FindFirstChild("AlertGlow")
	setPartColor(laneGlow, Color3.fromRGB(239, 99, 99))
	setPartColor(shield, Color3.fromRGB(77, 163, 255))
	setPartTransparency(shield, 0.55, false)
	setPartColor(beacon, Color3.fromRGB(239, 99, 99))
	setPartColor(alertGlow, Color3.fromRGB(239, 99, 99))
end

local function applyActivateLaunchPad(lessonFolder)
	local launchPad = lessonFolder and lessonFolder:FindFirstChild("LaunchPad")
	setPartColor(launchPad, Color3.fromRGB(245, 158, 11))
end

local function resetActivateLaunchPad(lessonFolder)
	local launchPad = lessonFolder and lessonFolder:FindFirstChild("LaunchPad")
	setPartColor(launchPad, Color3.fromRGB(99, 102, 110))
end

local function applyBlinkLights(lessonFolder)
	for _, child in ipairs(lessonFolder:GetChildren()) do
		if string.find(child.Name, "BlinkLight", 1, true) then
			setPartColor(child, Color3.fromRGB(56, 189, 248))
		end
	end
end

local function resetBlinkLights(lessonFolder)
	for _, child in ipairs(lessonFolder:GetChildren()) do
		if string.find(child.Name, "BlinkLight", 1, true) then
			setPartColor(child, Color3.fromRGB(70, 78, 95))
		end
	end
end

local function applyLaunchElevator(lessonFolder)
	local elevator = lessonFolder and lessonFolder:FindFirstChild("ElevatorPlatform")
	local display = lessonFolder and lessonFolder:FindFirstChild("CountdownDisplay")
	local label = findLabelTarget(display)

	if elevator then
		elevator.Position = Vector3.new(elevator.Position.X, 13.5, elevator.Position.Z)
	end

	if label then
		label.Text = "LIFT OFF"
	end
end

local function resetLaunchElevator(lessonFolder)
	local elevator = lessonFolder and lessonFolder:FindFirstChild("ElevatorPlatform")
	local display = lessonFolder and lessonFolder:FindFirstChild("CountdownDisplay")
	local label = findLabelTarget(display)

	if elevator then
		elevator.Position = Vector3.new(elevator.Position.X, 1.5, elevator.Position.Z)
	end

	if label then
		label.Text = "3"
	end
end

local function applyDeployBridge(lessonFolder)
	local bridge = lessonFolder and lessonFolder:FindFirstChild("FunctionBridge")
	local railLeft = lessonFolder and lessonFolder:FindFirstChild("FunctionBridgeRailLeft")
	local railRight = lessonFolder and lessonFolder:FindFirstChild("FunctionBridgeRailRight")
	local console = lessonFolder and lessonFolder:FindFirstChild("BridgeConsole")
	local screen = lessonFolder and lessonFolder:FindFirstChild("BridgeConsoleScreen")

	setPartTransparency(bridge, 0, true)
	setPartTransparency(railLeft, 0.08, false)
	setPartTransparency(railRight, 0.08, false)
	setPartColor(bridge, Color3.fromRGB(167, 139, 250))
	setPartColor(console, Color3.fromRGB(196, 181, 253))
	setPartColor(screen, Color3.fromRGB(22, 16, 44))
end

local function resetDeployBridge(lessonFolder)
	local bridge = lessonFolder and lessonFolder:FindFirstChild("FunctionBridge")
	local railLeft = lessonFolder and lessonFolder:FindFirstChild("FunctionBridgeRailLeft")
	local railRight = lessonFolder and lessonFolder:FindFirstChild("FunctionBridgeRailRight")
	local console = lessonFolder and lessonFolder:FindFirstChild("BridgeConsole")
	local screen = lessonFolder and lessonFolder:FindFirstChild("BridgeConsoleScreen")

	setPartTransparency(bridge, 0.75, false)
	setPartTransparency(railLeft, 0.75, false)
	setPartTransparency(railRight, 0.75, false)
	setPartColor(bridge, Color3.fromRGB(99, 102, 110))
	setPartColor(console, Color3.fromRGB(79, 70, 229))
	setPartColor(screen, Color3.fromRGB(10, 10, 24))
end

local function applyBoostPlatform(lessonFolder)
	local arrows = lessonFolder and lessonFolder:FindFirstChild("SpeedArrows")
	local conveyor = lessonFolder and lessonFolder:FindFirstChild("ConveyorTrack")

	setPartTransparency(arrows, 0, true)
	setPartColor(conveyor, Color3.fromRGB(34, 197, 94))
end

local function resetBoostPlatform(lessonFolder)
	local arrows = lessonFolder and lessonFolder:FindFirstChild("SpeedArrows")
	local conveyor = lessonFolder and lessonFolder:FindFirstChild("ConveyorTrack")

	setPartTransparency(arrows, 0.65, true)
	setPartColor(conveyor, Color3.fromRGB(82, 82, 91))
end

local function applyDispenseReward(lessonFolder)
	local display = lessonFolder and lessonFolder:FindFirstChild("RewardDisplay")
	local machine = lessonFolder and lessonFolder:FindFirstChild("RewardMachine")
	local slotGlow = lessonFolder and lessonFolder:FindFirstChild("RewardSlotGlow")
	local sideLightLeft = lessonFolder and lessonFolder:FindFirstChild("RewardSideLightLeft")
	local sideLightRight = lessonFolder and lessonFolder:FindFirstChild("RewardSideLightRight")
	local label = findLabelTarget(display)

	if label then
		label.Text = "25 COINS"
	end

	setPartColor(machine, Color3.fromRGB(250, 204, 21))
	setPartColor(slotGlow, Color3.fromRGB(255, 246, 179))
	setPartColor(sideLightLeft, Color3.fromRGB(255, 246, 179))
	setPartColor(sideLightRight, Color3.fromRGB(255, 246, 179))

	for _, child in ipairs(lessonFolder:GetChildren()) do
		if string.find(child.Name, "RewardCoin", 1, true) then
			setPartTransparency(child, 0.02, false)
			pulsePart(child, Color3.fromRGB(255, 236, 120), 0.02)
		end
	end
end

local function applyProgramRobotProject(lessonFolder)
	local display = lessonFolder and lessonFolder:FindFirstChild("NameDisplay")
	local label = findLabelTarget(display)

	if label then
		label.Text = "HELLO, PLAYER!"
		label.TextSize = 42
	end

	local eyeLeft = lessonFolder and lessonFolder:FindFirstChild("BotEyeLeft")
	local eyeRight = lessonFolder and lessonFolder:FindFirstChild("BotEyeRight")
	setPartColor(eyeLeft, Color3.fromRGB(87, 214, 144))
	setPartColor(eyeRight, Color3.fromRGB(87, 214, 144))
end

local function resetProgramRobotProject(lessonFolder)
	local display = lessonFolder and lessonFolder:FindFirstChild("NameDisplay")
	local label = findLabelTarget(display)

	if label then
		label.Text = "UNKNOWN"
		label.TextSize = 42
	end

	local eyeLeft = lessonFolder and lessonFolder:FindFirstChild("BotEyeLeft")
	local eyeRight = lessonFolder and lessonFolder:FindFirstChild("BotEyeRight")
	setPartColor(eyeLeft, Color3.fromRGB(99, 102, 241))
	setPartColor(eyeRight, Color3.fromRGB(99, 102, 241))
end

local function applyReadyGuessProject(lessonFolder)
	local display = lessonFolder and lessonFolder:FindFirstChild("RewardDisplay")
	local label = findLabelTarget(display)
	local wheel = lessonFolder and lessonFolder:FindFirstChild("GameWheel")
	local pointer = lessonFolder and lessonFolder:FindFirstChild("GamePointer")

	if label then
		label.Text = "GAME READY"
	end

	pulsePart(wheel, Color3.fromRGB(255, 164, 206), 0.02)
	spinRotor(wheel, 6, 0.7)
	pulsePart(pointer, Color3.fromRGB(255, 255, 255), 0.02)
end

local function resetReadyGuessProject(lessonFolder)
	local display = lessonFolder and lessonFolder:FindFirstChild("RewardDisplay")
	local label = findLabelTarget(display)
	local wheel = lessonFolder and lessonFolder:FindFirstChild("GameWheel")
	local pointer = lessonFolder and lessonFolder:FindFirstChild("GamePointer")

	if label then
		label.Text = "GUESS GAME\nOFFLINE"
	end

	setPartColor(wheel, Color3.fromRGB(244, 114, 182))
	setPartTransparency(wheel, 0.12, false)
	setPartColor(pointer, Color3.fromRGB(255, 255, 255))
end

local function applySecureGateProject(lessonFolder)
	local gate = lessonFolder and lessonFolder:FindFirstChild("Gate")
	local stripeA = lessonFolder and lessonFolder:FindFirstChild("GateStripeA")
	local stripeB = lessonFolder and lessonFolder:FindFirstChild("GateStripeB")
	setPartColor(gate, Color3.fromRGB(45, 212, 191))
	setPartTransparency(gate, 0.3, false)
	setPartColor(stripeA, Color3.fromRGB(45, 212, 191))
	setPartColor(stripeB, Color3.fromRGB(45, 212, 191))
end

local function resetSecureGateProject(lessonFolder)
	local gate = lessonFolder and lessonFolder:FindFirstChild("Gate")
	local stripeA = lessonFolder and lessonFolder:FindFirstChild("GateStripeA")
	local stripeB = lessonFolder and lessonFolder:FindFirstChild("GateStripeB")
	setPartColor(gate, Color3.fromRGB(239, 99, 99))
	setPartTransparency(gate, 0, true)
	setPartColor(stripeA, Color3.fromRGB(255, 220, 120))
	setPartColor(stripeB, Color3.fromRGB(255, 220, 120))
end

local function resetDispenseReward(lessonFolder)
	local display = lessonFolder and lessonFolder:FindFirstChild("RewardDisplay")
	local machine = lessonFolder and lessonFolder:FindFirstChild("RewardMachine")
	local slotGlow = lessonFolder and lessonFolder:FindFirstChild("RewardSlotGlow")
	local sideLightLeft = lessonFolder and lessonFolder:FindFirstChild("RewardSideLightLeft")
	local sideLightRight = lessonFolder and lessonFolder:FindFirstChild("RewardSideLightRight")
	local label = findLabelTarget(display)

	if label then
		label.Text = "0 COINS"
	end

	setPartColor(machine, Color3.fromRGB(234, 179, 8))
	setPartColor(slotGlow, Color3.fromRGB(255, 239, 153))
	setPartColor(sideLightLeft, Color3.fromRGB(255, 230, 120))
	setPartColor(sideLightRight, Color3.fromRGB(255, 230, 120))

	for _, child in ipairs(lessonFolder:GetChildren()) do
		if string.find(child.Name, "RewardCoin", 1, true) then
			setPartTransparency(child, 1, false)
			setPartColor(child, Color3.fromRGB(255, 220, 80))
		end
	end
end

local actionHandlers = {
	OpenDoor = applyOpenDoor,
	UpdateBotName = applyUpdateBotName,
	RaisePlatform = applyRaisePlatform,
	ActivateBridge = applyActivateBridge,
	OpenGate = applyOpenGate,
	SafeHallway = applySafeHallway,
	ActivateLaunchPad = applyActivateLaunchPad,
	BlinkLights = applyBlinkLights,
	LaunchElevator = applyLaunchElevator,
	DeployBridge = applyDeployBridge,
	BoostPlatform = applyBoostPlatform,
	DispenseReward = applyDispenseReward,
	ProgramRobotProject = applyProgramRobotProject,
	ReadyGuessProject = applyReadyGuessProject,
	SecureGateProject = applySecureGateProject,
}

local resetHandlers = {
	open_the_door = resetOpenDoor,
	name_the_bot = resetUpdateBotName,
	lift_the_platform = resetRaisePlatform,
	power_calculator = resetActivateBridge,
	key_check = resetOpenGate,
	safe_or_alarm = resetSafeHallway,
	compare_values = resetActivateLaunchPad,
	blink_the_lights = resetBlinkLights,
	count_to_launch = resetLaunchElevator,
	repair_the_bridge_function = resetDeployBridge,
	speed_booster = resetBoostPlatform,
	reward_machine = resetDispenseReward,
	robot_dialogue_project = resetProgramRobotProject,
	guess_number_project = resetReadyGuessProject,
	security_gate_project = resetSecureGateProject,
}

function WorldActionService.previewAction(lessonId, submittedCode)
	local lessonFolder = findLessonFolder(lessonId)

	if not lessonFolder then
		return nil
	end

	if lessonId == "lift_the_platform" then
		local value = previewRaisePlatform(lessonFolder, submittedCode)

		if value then
			if value < 12 then
				return "Preview: platform moved, but it still needs to go higher."
			elseif value > 12 then
				return "Preview: platform moved too high. Lower the value."
			end
		end
	elseif lessonId == "name_the_bot" or lessonId == "robot_dialogue_project" then
		previewUpdateBotName(lessonFolder, submittedCode)
	elseif lessonId == "power_calculator" then
		local taskCompleted = findGeneratorTaskValue(lessonFolder)
		local reactorCore = lessonFolder:FindFirstChild("ReactorCore") or lessonFolder:FindFirstChild("GeneratorCore") or findDescendantByName(lessonFolder, "MovingCylinder")
		local rotorA = lessonFolder:FindFirstChild("ReactorRingVertical") or lessonFolder:FindFirstChild("GeneratorRotor")
		local rotorB = lessonFolder:FindFirstChild("ReactorRingHorizontal") or lessonFolder:FindFirstChild("GeneratorRotorCross")
		local reactorDisplay = lessonFolder:FindFirstChild("ReactorDisplay") or lessonFolder:FindFirstChild("GeneratorDisplay")
		local reactorLabel = findLabelTarget(reactorDisplay)

		pulsePart(reactorCore, Color3.fromRGB(255, 230, 120), 0.08)
		spinRotor(rotorA, 2, 0.45)
		spinRotor(rotorB, 2, 0.45)
		if reactorLabel then
			reactorLabel.Text = "REACTOR\nCHARGING..."
			reactorLabel.TextColor3 = Color3.fromRGB(255, 240, 170)
		end

		if taskCompleted then
			taskCompleted.Value = false
		end

		return "Preview: reactor charge changed, but it still needs the exact power value."
	end

	return nil
end

function WorldActionService.applyAction(lessonId, actionName, submittedCode)
	local handler = actionHandlers[actionName]
	local lessonFolder = findLessonFolder(lessonId)

	if handler and lessonFolder then
		handler(lessonFolder, submittedCode)
		setRoomCompletedLook(lessonFolder)
	end
end

function WorldActionService.resetAction(lessonId)
	local lessonFolder = findLessonFolder(lessonId)
	local handler = resetHandlers[lessonId]

	if lessonFolder and handler then
		handler(lessonFolder)
		resetRoomCompletedLook(lessonFolder)
	end
end

return WorldActionService
