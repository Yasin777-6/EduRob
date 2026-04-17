local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lessons = require(ReplicatedStorage.Shared.Data.Lessons)
local LessonWorldConfig = require(ReplicatedStorage.Shared.Data.LessonWorldConfig)

local LabBuilder = {}

local ROOM_SIZE = Vector3.new(48, 20, 48)

local GENERATED_ATTRIBUTE = "LuaLabGeneratedWorld"
local WORLD_VERSION_ATTRIBUTE = "LuaLabWorldVersion"
local WORLD_VERSION = 5

local function clearFolder(folderName)
	local existing = Workspace:FindFirstChild(folderName)

	if existing then
		existing:Destroy()
	end
end

local function markGenerated(instance)
	instance:SetAttribute(GENERATED_ATTRIBUTE, true)
	instance:SetAttribute(WORLD_VERSION_ATTRIBUTE, WORLD_VERSION)
	return instance
end

local function createPart(properties)
	local part = Instance.new("Part")
	part.Name = properties.Name or "Part"
	part.Anchored = properties.Anchored ~= false
	part.CanCollide = properties.CanCollide ~= false
	part.Size = properties.Size or Vector3.new(4, 1, 4)
	part.Position = properties.Position or Vector3.new()
	part.Color = properties.Color or Color3.fromRGB(255, 255, 255)
	part.Material = properties.Material or Enum.Material.SmoothPlastic
	part.Transparency = properties.Transparency or 0
	part.Parent = properties.Parent

	return part
end

local function createSurfaceText(part, text, textSize, textColor, backgroundTransparency, face)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "SurfaceText"
	surfaceGui.Face = face or Enum.NormalId.Front
	surfaceGui.Parent = part

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = backgroundTransparency or 0
	textLabel.BackgroundColor3 = Color3.fromRGB(16, 22, 31)
	textLabel.TextColor3 = textColor or Color3.fromRGB(240, 244, 255)
	textLabel.TextScaled = false
	textLabel.TextSize = textSize or 32
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextWrapped = true
	textLabel.Text = text
	textLabel.Parent = surfaceGui

	return textLabel
end

local function createWallSign(parent, name, position, size, text, textSize)
	local sign = createPart({
		Name = name,
		Parent = parent,
		Size = size,
		Position = position,
		Color = Color3.fromRGB(16, 22, 31),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})

	createSurfaceText(sign, text, textSize or 36, Color3.fromRGB(240, 244, 255), 0.15, Enum.NormalId.Back)

	return sign
end

local function createNeonStrip(parent, name, size, position, color)
	return createPart({
		Name = name,
		Parent = parent,
		Size = size,
		Position = position,
		Color = color,
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.12,
	})
end

local function tryCloneOverrideAsset(parent, lessonId, roomCenter)
	return false
end

local function createRoomShell(parent, center, themeColor)
	local roomFolder = Instance.new("Folder")
	roomFolder.Name = "Geometry"
	roomFolder.Parent = parent

	createPart({
		Name = "Floor",
		Parent = roomFolder,
		Size = Vector3.new(ROOM_SIZE.X, 1, ROOM_SIZE.Z),
		Position = center + Vector3.new(0, -0.5, 0),
		Color = Color3.fromRGB(235, 238, 245),
	})

	local wallThickness = 1
	local wallHeight = ROOM_SIZE.Y

	createPart({
		Name = "BackWall",
		Parent = roomFolder,
		Size = Vector3.new(ROOM_SIZE.X, wallHeight, wallThickness),
		Position = center + Vector3.new(0, wallHeight / 2 - 0.5, -ROOM_SIZE.Z / 2),
		Color = Color3.fromRGB(215, 222, 235),
	})

	createPart({
		Name = "LeftWall",
		Parent = roomFolder,
		Size = Vector3.new(wallThickness, wallHeight, ROOM_SIZE.Z),
		Position = center + Vector3.new(-ROOM_SIZE.X / 2, wallHeight / 2 - 0.5, 0),
		Color = Color3.fromRGB(215, 222, 235),
	})

	createPart({
		Name = "RightWall",
		Parent = roomFolder,
		Size = Vector3.new(wallThickness, wallHeight, ROOM_SIZE.Z),
		Position = center + Vector3.new(ROOM_SIZE.X / 2, wallHeight / 2 - 0.5, 0),
		Color = Color3.fromRGB(215, 222, 235),
	})

	createPart({
		Name = "Accent",
		Parent = roomFolder,
		Size = Vector3.new(ROOM_SIZE.X - 8, 1, 2),
		Position = center + Vector3.new(0, 0.5, -ROOM_SIZE.Z / 2 + 2),
		Color = themeColor,
		Material = Enum.Material.Neon,
	})

	return roomFolder
end

local function createTerminal(parent, center, themeColor)
	local terminalBase = createPart({
		Name = "TerminalBase",
		Parent = parent,
		Size = Vector3.new(8, 2, 6),
		Position = center + Vector3.new(-16, 1, -11),
		Color = Color3.fromRGB(16, 22, 18),
		Material = Enum.Material.Metal,
	})

	local terminalScreen = createPart({
		Name = "TerminalScreen",
		Parent = parent,
		Size = Vector3.new(7, 5, 0.6),
		Position = center + Vector3.new(-16, 5, -13.6),
		Color = Color3.fromRGB(5, 8, 6),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
	createSurfaceText(terminalScreen, "coding terminal\n\npress e to open", 34, Color3.fromRGB(190, 255, 190), 0.08, Enum.NormalId.Front)

	local keyboard = createPart({
		Name = "TerminalKeyboard",
		Parent = parent,
		Size = Vector3.new(6, 0.4, 3),
		Position = center + Vector3.new(-16, 2.25, -11),
		Color = Color3.fromRGB(12, 18, 15),
		Material = Enum.Material.SmoothPlastic,
	})

	local accentStrip = createPart({
		Name = "TerminalAccent",
		Parent = parent,
		Size = Vector3.new(7.4, 0.25, 0.25),
		Position = center + Vector3.new(-16, 7.45, -13.25),
		Color = themeColor,
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TerminalPrompt"
	prompt.ActionText = "Open Terminal"
	prompt.ObjectText = "Coding Terminal"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 12
	prompt.Parent = terminalBase

	local screenPrompt = Instance.new("ProximityPrompt")
	screenPrompt.Name = "ScreenPrompt"
	screenPrompt.ActionText = "Open Terminal"
	screenPrompt.ObjectText = "Coding Terminal"
	screenPrompt.KeyboardKeyCode = Enum.KeyCode.E
	screenPrompt.HoldDuration = 0
	screenPrompt.RequiresLineOfSight = false
	screenPrompt.MaxActivationDistance = 14
	screenPrompt.Parent = terminalScreen

	return terminalBase, terminalScreen, keyboard
end

local function createTitle(parent, center, lessonDef)
	createWallSign(
		parent,
		"LessonSign",
		center + Vector3.new(0, 9, -ROOM_SIZE.Z / 2 + 0.7),
		Vector3.new(30, 11, 0.2),
		lessonDef.title .. "\n\n" .. lessonDef.objective .. "\n\nHint: " .. lessonDef.hint,
		40
	)
end

local function createExit(parent, center, options)
	options = options or {}

	local padOffset = options.padOffset or Vector3.new(0, 0.5, 20)
	local signOffset = options.signOffset or Vector3.new(0, 5, 15)
	local beamOffset = options.beamOffset or Vector3.new(0, 4, 20)
	local signText = options.signText or "EXIT"
	local padSize = options.padSize or Vector3.new(10, 1, 10)

	local exitPad = createPart({
		Name = "ExitPad",
		Parent = parent,
		Size = padSize,
		Position = center + padOffset,
		Color = Color3.fromRGB(87, 214, 144),
		Material = Enum.Material.Neon,
	})

	createPart({
		Name = "ExitArchLeft",
		Parent = parent,
		Size = Vector3.new(1, 8, 1),
		Position = center + padOffset + Vector3.new(-padSize.X / 2 + 0.5, 4, 0),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ExitArchRight",
		Parent = parent,
		Size = Vector3.new(1, 8, 1),
		Position = center + padOffset + Vector3.new(padSize.X / 2 - 0.5, 4, 0),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ExitArchTop",
		Parent = parent,
		Size = Vector3.new(padSize.X, 1, 1),
		Position = center + padOffset + Vector3.new(0, 7.5, 0),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ExitBeacon",
		Parent = parent,
		Size = Vector3.new(padSize.X - 1, 6, 0.3),
		Position = center + beamOffset,
		Color = Color3.fromRGB(180, 255, 208),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.3,
	})

	createWallSign(parent, "ExitSign", center + signOffset, Vector3.new(14, 6, 0.2), signText, 46)

	return exitPad
end

local function createHub()
	local config = LessonWorldConfig.hub
	local hubFolder = Instance.new("Folder")
	hubFolder.Name = "LuaLabHub"
	hubFolder.Parent = Workspace
	markGenerated(hubFolder)

	createPart({
		Name = "HubFloor",
		Parent = hubFolder,
		Size = config.size,
		Position = Vector3.new(0, 0, 0),
		Color = Color3.fromRGB(241, 244, 252),
	})

	createPart({
		Name = "HubRing",
		Parent = hubFolder,
		Size = Vector3.new(56, 1, 56),
		Position = Vector3.new(0, 0.02, 0),
		Color = Color3.fromRGB(225, 232, 246),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "HubCenterGlow",
		Parent = hubFolder,
		Size = Vector3.new(18, 1, 18),
		Position = Vector3.new(0, 0.08, 0),
		Color = Color3.fromRGB(77, 163, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.2,
	})

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "HubSpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = config.spawnPosition - Vector3.new(0, 1, 0)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Color = Color3.fromRGB(77, 163, 255)
	spawn.Parent = hubFolder

	createWallSign(
		hubFolder,
		"HubTitle",
		Vector3.new(0, 12, -58),
		Vector3.new(52, 18, 0.2),
		"Lua Lab\n\n1. Open the lesson menu\n2. Pick a room\n3. Press E on the coding terminal\n4. Solve the task\n5. Step on EXIT to return",
		42
	)

	createWallSign(
		hubFolder,
		"HubCenterSign",
		Vector3.new(0, 7, -20),
		Vector3.new(24, 10, 0.2),
		"START HERE\n\nUse the menu to travel.\nBasics is the easiest zone.",
		28
	)

	createWallSign(
		hubFolder,
		"ZoneGuide",
		Vector3.new(-42, 7, 22),
		Vector3.new(26, 18, 0.2),
		"BASICS\n\nBooleans\nStrings\nNumbers\n\nBest first stop",
		30
	)

	createWallSign(
		hubFolder,
		"LogicGuide",
		Vector3.new(42, 7, 22),
		Vector3.new(26, 18, 0.2),
		"LOGIC\n\nMath\nIf / Else\nComparisons\n\nSystems react here",
		30
	)

	createWallSign(
		hubFolder,
		"LoopsGuide",
		Vector3.new(-42, 7, 58),
		Vector3.new(26, 18, 0.2),
		"LOOPS\n\nfor\nwhile\n\nRepeated actions",
		30
	)

	createWallSign(
		hubFolder,
		"FunctionsGuide",
		Vector3.new(42, 7, 58),
		Vector3.new(26, 18, 0.2),
		"FUNCTIONS\n\nCalls\nParameters\nReturns",
		30
	)

	createWallSign(
		hubFolder,
		"ProjectsGuide",
		Vector3.new(0, 7, 94),
		Vector3.new(30, 18, 0.2),
		"MINI PROJECTS\n\nRobot dialogue\nGuess number\nSecurity gate\n\nUse these for demos",
		30
	)

	createWallSign(
		hubFolder,
		"ArenaGuide",
		Vector3.new(58, 8, -18),
		Vector3.new(28, 20, 0.2),
		"CODE ARENA\n\nSolo ranked bug-fix race\n\nFinish 5 lessons to unlock\nUse the left menu to enter",
		30
	)

	createWallSign(
		hubFolder,
		"ArenaRanks",
		Vector3.new(58, 8, 16),
		Vector3.new(28, 22, 0.2),
		"RANKS\n\nNewbie\nApprentice\nSolver\nScript Coder\nLogic Master\nArena Engineer\nLua Expert\nRoblox Architect",
		24
	)

	createPart({
		Name = "ArenaPad",
		Parent = hubFolder,
		Size = Vector3.new(26, 1, 26),
		Position = Vector3.new(58, 0.04, 0),
		Color = Color3.fromRGB(40, 22, 22),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ArenaGlow",
		Parent = hubFolder,
		Size = Vector3.new(16, 1, 16),
		Position = Vector3.new(58, 0.08, 0),
		Color = Color3.fromRGB(251, 113, 133),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.18,
	})
end

local function buildDoorRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter, {
		padOffset = Vector3.new(0, 0.5, 21),
		signOffset = Vector3.new(0, 5.5, 14),
		beamOffset = Vector3.new(0, 4, 20.8),
	})
	createTerminal(parent, config.roomCenter, config.themeColor)

	createNeonStrip(
		parent,
		"DoorGuideStrip",
		Vector3.new(8, 0.15, 18),
		config.roomCenter + Vector3.new(0, 0.08, 10),
		Color3.fromRGB(255, 220, 120)
	)

	createPart({
		Name = "DoorFrame",
		Parent = parent,
		Size = Vector3.new(14, 14, 1.4),
		Position = config.roomCenter + Vector3.new(0, 6.5, 15),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "DoorHeader",
		Parent = parent,
		Size = Vector3.new(17, 2, 2.2),
		Position = config.roomCenter + Vector3.new(0, 12.8, 14.8),
		Color = Color3.fromRGB(34, 44, 58),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "Door",
		Parent = parent,
		Size = Vector3.new(9, 11, 0.9),
		Position = config.roomCenter + Vector3.new(0, 5.5, 14.5),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
	})

	createPart({
		Name = "DoorCenterSeal",
		Parent = parent,
		Size = Vector3.new(0.35, 11, 0.35),
		Position = config.roomCenter + Vector3.new(0, 5.5, 14.05),
		Color = Color3.fromRGB(255, 245, 153),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.2,
	})

	createPart({
		Name = "DoorPanelLeft",
		Parent = parent,
		Size = Vector3.new(2.6, 10, 0.4),
		Position = config.roomCenter + Vector3.new(-2.5, 5.5, 14.02),
		Color = Color3.fromRGB(255, 220, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.15,
	})

	createPart({
		Name = "DoorPanelLeftInset",
		Parent = parent,
		Size = Vector3.new(1.3, 8.2, 0.2),
		Position = config.roomCenter + Vector3.new(-2.5, 5.5, 13.86),
		Color = Color3.fromRGB(255, 245, 153),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.25,
	})

	createPart({
		Name = "DoorPanelRight",
		Parent = parent,
		Size = Vector3.new(2.6, 10, 0.4),
		Position = config.roomCenter + Vector3.new(2.5, 5.5, 14.02),
		Color = Color3.fromRGB(255, 220, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.15,
	})

	createPart({
		Name = "DoorPanelRightInset",
		Parent = parent,
		Size = Vector3.new(1.3, 8.2, 0.2),
		Position = config.roomCenter + Vector3.new(2.5, 5.5, 13.86),
		Color = Color3.fromRGB(255, 245, 153),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.25,
	})

	createPart({
		Name = "DoorControlPedestal",
		Parent = parent,
		Size = Vector3.new(1.6, 4.2, 1.6),
		Position = config.roomCenter + Vector3.new(-8.5, 2.1, 12.6),
		Color = Color3.fromRGB(45, 55, 72),
		Material = Enum.Material.Metal,
	})

	local controlScreen = createPart({
		Name = "DoorControlScreen",
		Parent = parent,
		Size = Vector3.new(1.2, 1.6, 0.2),
		Position = config.roomCenter + Vector3.new(-8.5, 3.1, 11.72),
		Color = Color3.fromRGB(10, 18, 12),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
	createSurfaceText(controlScreen, "ACCESS", 18, Color3.fromRGB(190, 255, 190), 0.12, Enum.NormalId.Front)

	createWallSign(
		parent,
		"DoorGoalSign",
		config.roomCenter + Vector3.new(11, 6, 12),
		Vector3.new(8, 8, 0.2),
		"MAKE THE\nDOOR GREEN",
		28
	)
end

local function buildBotRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		local display = createPart({
			Name = "NameDisplay",
			Parent = parent,
			Size = Vector3.new(12, 4.2, 1),
			Position = config.roomCenter + Vector3.new(0, 12.6, 4),
			Color = Color3.fromRGB(16, 22, 31),
		})
		createSurfaceText(display, "UNKNOWN", 48, Color3.fromRGB(240, 244, 255), 0.1, Enum.NormalId.Front)
		return
	end

	createPart({
		Name = "BotStand",
		Parent = parent,
		Size = Vector3.new(8, 1, 8),
		Position = config.roomCenter + Vector3.new(0, 0.5, 4),
		Color = Color3.fromRGB(53, 63, 82),
	})

	createPart({
		Name = "BotBody",
		Parent = parent,
		Size = Vector3.new(5, 6, 3),
		Position = config.roomCenter + Vector3.new(0, 4, 4),
		Color = Color3.fromRGB(152, 161, 182),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotHead",
		Parent = parent,
		Size = Vector3.new(4, 3.2, 3.2),
		Position = config.roomCenter + Vector3.new(0, 8.4, 4),
		Color = Color3.fromRGB(191, 198, 214),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotEyeLeft",
		Parent = parent,
		Size = Vector3.new(0.6, 0.6, 0.3),
		Position = config.roomCenter + Vector3.new(-0.8, 8.6, 2.25),
		Color = config.themeColor,
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "BotEyeRight",
		Parent = parent,
		Size = Vector3.new(0.6, 0.6, 0.3),
		Position = config.roomCenter + Vector3.new(0.8, 8.6, 2.25),
		Color = config.themeColor,
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "BotArmLeft",
		Parent = parent,
		Size = Vector3.new(1, 5, 1),
		Position = config.roomCenter + Vector3.new(-3.4, 4.2, 4),
		Color = Color3.fromRGB(191, 198, 214),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotArmRight",
		Parent = parent,
		Size = Vector3.new(1, 5, 1),
		Position = config.roomCenter + Vector3.new(3.4, 4.2, 4),
		Color = Color3.fromRGB(191, 198, 214),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotLegLeft",
		Parent = parent,
		Size = Vector3.new(1.2, 4, 1.2),
		Position = config.roomCenter + Vector3.new(-1.2, 1.8, 4),
		Color = Color3.fromRGB(191, 198, 214),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotLegRight",
		Parent = parent,
		Size = Vector3.new(1.2, 4, 1.2),
		Position = config.roomCenter + Vector3.new(1.2, 1.8, 4),
		Color = Color3.fromRGB(191, 198, 214),
		Material = Enum.Material.Metal,
	})

	local display = createPart({
		Name = "NameDisplay",
		Parent = parent,
		Size = Vector3.new(12, 4.2, 1),
		Position = config.roomCenter + Vector3.new(0, 12.6, 4),
		Color = Color3.fromRGB(16, 22, 31),
	})
	createSurfaceText(display, "UNKNOWN", 48, Color3.fromRGB(240, 244, 255), 0.1, Enum.NormalId.Front)
end

local function buildPlatformRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter, {
		padOffset = Vector3.new(0, 12.5, 18),
		signOffset = Vector3.new(0, 17, 18),
		beamOffset = Vector3.new(0, 16, 18),
		signText = "REACH EXIT",
		padSize = Vector3.new(12, 1, 10),
	})
	createTerminal(parent, config.roomCenter, config.themeColor)

	createPart({
		Name = "LiftPit",
		Parent = parent,
		Size = Vector3.new(14, 2, 14),
		Position = config.roomCenter + Vector3.new(0, -0.8, 4),
		Color = Color3.fromRGB(27, 35, 48),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "LiftPlatform",
		Parent = parent,
		Size = Vector3.new(12, 1.2, 12),
		Position = config.roomCenter + Vector3.new(0, 0.6, 4),
		Color = Color3.fromRGB(87, 214, 144),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "LiftCore",
		Parent = parent,
		Size = Vector3.new(6.4, 0.5, 6.4),
		Position = config.roomCenter + Vector3.new(0, 1.2, 4),
		Color = Color3.fromRGB(200, 255, 215),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.18,
	})

	createPart({
		Name = "LiftColumn",
		Parent = parent,
		Size = Vector3.new(4, 14, 4),
		Position = config.roomCenter + Vector3.new(0, 6.5, 4),
		Color = Color3.fromRGB(72, 84, 102),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "UpperWalkway",
		Parent = parent,
		Size = Vector3.new(14, 1, 14),
		Position = config.roomCenter + Vector3.new(0, 12, 18),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "WalkwayRailLeft",
		Parent = parent,
		Size = Vector3.new(0.6, 2.4, 14),
		Position = config.roomCenter + Vector3.new(-6.8, 13.2, 18),
		Color = Color3.fromRGB(108, 122, 145),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "WalkwayRailRight",
		Parent = parent,
		Size = Vector3.new(0.6, 2.4, 14),
		Position = config.roomCenter + Vector3.new(6.8, 13.2, 18),
		Color = Color3.fromRGB(108, 122, 145),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "LiftGuideLeft",
		Parent = parent,
		Size = Vector3.new(0.6, 15, 15),
		Position = config.roomCenter + Vector3.new(-6.8, 7, 4),
		Color = Color3.fromRGB(90, 102, 128),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "LiftGuideRight",
		Parent = parent,
		Size = Vector3.new(0.6, 15, 15),
		Position = config.roomCenter + Vector3.new(6.8, 7, 4),
		Color = Color3.fromRGB(90, 102, 128),
		Material = Enum.Material.Metal,
	})

	createNeonStrip(
		parent,
		"LiftTargetGlow",
		Vector3.new(12, 0.2, 3),
		config.roomCenter + Vector3.new(0, 12.1, 12),
		Color3.fromRGB(87, 214, 144)
	)

	createWallSign(
		parent,
		"LiftGoalSign",
		config.roomCenter + Vector3.new(13, 7, 8),
		Vector3.new(9, 9, 0.2),
		"RAISE THE\nPLATFORM\nTO THE EXIT",
		28
	)
end

local function buildBridgeRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		createPart({
			Name = "Bridge",
			Parent = parent,
			Size = Vector3.new(16, 1, 8),
			Position = config.roomCenter + Vector3.new(0, 0.5, 10),
			Color = Color3.fromRGB(99, 102, 110),
			Transparency = 0.75,
			CanCollide = false,
		})
		return
	end

	createPart({
		Name = "ReactorShell",
		Parent = parent,
		Size = Vector3.new(10, 7, 10),
		Position = config.roomCenter + Vector3.new(-12, 4, 0),
		Color = Color3.fromRGB(44, 54, 72),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorCore",
		Parent = parent,
		Size = Vector3.new(3.6, 5.4, 3.6),
		Position = config.roomCenter + Vector3.new(-12, 4.2, 0),
		Color = config.themeColor,
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.15,
	})

	createPart({
		Name = "ReactorTopCap",
		Parent = parent,
		Size = Vector3.new(8, 0.8, 8),
		Position = config.roomCenter + Vector3.new(-12, 7.9, 0),
		Color = Color3.fromRGB(90, 102, 128),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorBaseRing",
		Parent = parent,
		Size = Vector3.new(11, 0.6, 11),
		Position = config.roomCenter + Vector3.new(-12, 0.8, 0),
		Color = Color3.fromRGB(28, 35, 48),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorColumnA",
		Parent = parent,
		Size = Vector3.new(1, 6, 1),
		Position = config.roomCenter + Vector3.new(-8.6, 4, -3.4),
		Color = Color3.fromRGB(110, 120, 142),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorColumnB",
		Parent = parent,
		Size = Vector3.new(1, 6, 1),
		Position = config.roomCenter + Vector3.new(-15.4, 4, -3.4),
		Color = Color3.fromRGB(110, 120, 142),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorColumnC",
		Parent = parent,
		Size = Vector3.new(1, 6, 1),
		Position = config.roomCenter + Vector3.new(-8.6, 4, 3.4),
		Color = Color3.fromRGB(110, 120, 142),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorColumnD",
		Parent = parent,
		Size = Vector3.new(1, 6, 1),
		Position = config.roomCenter + Vector3.new(-15.4, 4, 3.4),
		Color = Color3.fromRGB(110, 120, 142),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorPipeLeft",
		Parent = parent,
		Size = Vector3.new(2.2, 1.2, 6),
		Position = config.roomCenter + Vector3.new(-18.3, 2.4, 0),
		Color = Color3.fromRGB(76, 86, 106),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorPipeRight",
		Parent = parent,
		Size = Vector3.new(2.2, 1.2, 6),
		Position = config.roomCenter + Vector3.new(-5.7, 2.4, 0),
		Color = Color3.fromRGB(76, 86, 106),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ReactorVentLeft",
		Parent = parent,
		Size = Vector3.new(0.3, 4.6, 5.2),
		Position = config.roomCenter + Vector3.new(-16.85, 4, 0),
		Color = Color3.fromRGB(132, 146, 170),
		Material = Enum.Material.Metal,
		CanCollide = false,
	})

	createPart({
		Name = "ReactorVentRight",
		Parent = parent,
		Size = Vector3.new(0.3, 4.6, 5.2),
		Position = config.roomCenter + Vector3.new(-7.15, 4, 0),
		Color = Color3.fromRGB(132, 146, 170),
		Material = Enum.Material.Metal,
		CanCollide = false,
	})

	createPart({
		Name = "ReactorRingVertical",
		Parent = parent,
		Size = Vector3.new(0.6, 6.6, 6.6),
		Position = config.roomCenter + Vector3.new(-12, 4.2, 0),
		Color = Color3.fromRGB(200, 214, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.2,
	})

	createPart({
		Name = "ReactorRingHorizontal",
		Parent = parent,
		Size = Vector3.new(6.6, 6.6, 0.6),
		Position = config.roomCenter + Vector3.new(-12, 4.2, 0),
		Color = Color3.fromRGB(200, 214, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.2,
	})

	createPart({
		Name = "ReactorEnergyRingA",
		Parent = parent,
		Size = Vector3.new(5.8, 0.25, 5.8),
		Position = config.roomCenter + Vector3.new(-12, 2.3, 0),
		Color = Color3.fromRGB(255, 245, 153),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.18,
	})

	createPart({
		Name = "ReactorEnergyRingB",
		Parent = parent,
		Size = Vector3.new(5.2, 0.25, 5.2),
		Position = config.roomCenter + Vector3.new(-12, 4.2, 0),
		Color = Color3.fromRGB(255, 245, 153),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.18,
	})

	createPart({
		Name = "ReactorEnergyRingC",
		Parent = parent,
		Size = Vector3.new(5.8, 0.25, 5.8),
		Position = config.roomCenter + Vector3.new(-12, 6.1, 0),
		Color = Color3.fromRGB(255, 245, 153),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.18,
	})

	local reactorDisplay = createPart({
		Name = "ReactorDisplay",
		Parent = parent,
		Size = Vector3.new(3.8, 2.2, 0.3),
		Position = config.roomCenter + Vector3.new(-12, 8.8, -5.2),
		Color = Color3.fromRGB(8, 14, 10),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
	createSurfaceText(reactorDisplay, "REACTOR\nUNSTABLE", 20, Color3.fromRGB(255, 220, 220), 0.1, Enum.NormalId.Front)

	createPart({
		Name = "Bridge",
		Parent = parent,
		Size = Vector3.new(16, 1, 8),
		Position = config.roomCenter + Vector3.new(0, 0.5, 10),
		Color = Color3.fromRGB(99, 102, 110),
		Transparency = 0.75,
		CanCollide = false,
	})

	createPart({
		Name = "BridgeRailLeft",
		Parent = parent,
		Size = Vector3.new(16, 1.2, 0.35),
		Position = config.roomCenter + Vector3.new(0, 1.35, 6.2),
		Color = Color3.fromRGB(255, 213, 79),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.75,
	})

	createPart({
		Name = "BridgeRailRight",
		Parent = parent,
		Size = Vector3.new(16, 1.2, 0.35),
		Position = config.roomCenter + Vector3.new(0, 1.35, 13.8),
		Color = Color3.fromRGB(255, 213, 79),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.75,
	})
end

local function buildGateRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		return
	end

	createPart({
		Name = "KeyPedestal",
		Parent = parent,
		Size = Vector3.new(4, 2, 4),
		Position = config.roomCenter + Vector3.new(-12, 1, 0),
		Color = Color3.fromRGB(255, 213, 79),
	})

	createPart({
		Name = "Gate",
		Parent = parent,
		Size = Vector3.new(10, 12, 1),
		Position = config.roomCenter + Vector3.new(0, 6, 18),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
	})

	createPart({
		Name = "GateFrameTop",
		Parent = parent,
		Size = Vector3.new(12, 1.2, 1.4),
		Position = config.roomCenter + Vector3.new(0, 12.2, 18),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "GateFrameLeft",
		Parent = parent,
		Size = Vector3.new(1.2, 12, 1.4),
		Position = config.roomCenter + Vector3.new(-5.6, 6, 18),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "GateFrameRight",
		Parent = parent,
		Size = Vector3.new(1.2, 12, 1.4),
		Position = config.roomCenter + Vector3.new(5.6, 6, 18),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "GateStripeA",
		Parent = parent,
		Size = Vector3.new(9, 0.5, 0.3),
		Position = config.roomCenter + Vector3.new(0, 8.5, 17.35),
		Color = Color3.fromRGB(255, 220, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "GateStripeB",
		Parent = parent,
		Size = Vector3.new(9, 0.5, 0.3),
		Position = config.roomCenter + Vector3.new(0, 5.8, 17.35),
		Color = Color3.fromRGB(255, 220, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})
end

local function buildHallwayRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter, {
		padOffset = Vector3.new(0, 0.5, 21),
		signOffset = Vector3.new(0, 5.5, 15),
		beamOffset = Vector3.new(0, 4, 20.5),
	})
	createTerminal(parent, config.roomCenter, config.themeColor)

	createPart({
		Name = "HallwayLane",
		Parent = parent,
		Size = Vector3.new(14, 1, 24),
		Position = config.roomCenter + Vector3.new(0, 0.55, 10),
		Color = Color3.fromRGB(55, 65, 81),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "HallwayLaneGlow",
		Parent = parent,
		Size = Vector3.new(10, 0.2, 20),
		Position = config.roomCenter + Vector3.new(0, 1.15, 10),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.2,
	})

	local statusBoard = createPart({
		Name = "HallwayStatusBoard",
		Parent = parent,
		Size = Vector3.new(14, 4, 0.8),
		Position = config.roomCenter + Vector3.new(0, 10, -2),
		Color = Color3.fromRGB(16, 22, 31),
		Material = Enum.Material.SmoothPlastic,
	})
	createSurfaceText(statusBoard, "ALERT MODE", 34, Color3.fromRGB(255, 210, 210), 0.1, Enum.NormalId.Front)

	createWallSign(
		parent,
		"SafeModeSign",
		config.roomCenter + Vector3.new(-15, 7, 8),
		Vector3.new(9, 8, 0.2),
		"SAFE\nSHIELD",
		30
	)

	createWallSign(
		parent,
		"AlarmModeSign",
		config.roomCenter + Vector3.new(15, 7, 8),
		Vector3.new(9, 8, 0.2),
		"ALERT\nMODE",
		30
	)

	createPart({
		Name = "SafetyShield",
		Parent = parent,
		Size = Vector3.new(12, 10, 0.8),
		Position = config.roomCenter + Vector3.new(0, 6, 14.2),
		Color = Color3.fromRGB(77, 163, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.55,
	})

	createPart({
		Name = "ShieldEmitterBase",
		Parent = parent,
		Size = Vector3.new(3, 3, 3),
		Position = config.roomCenter + Vector3.new(-6.5, 1.5, 14),
		Color = Color3.fromRGB(48, 62, 85),
		Material = Enum.Material.Metal,
	})

	createNeonStrip(
		parent,
		"ShieldEmitterGlow",
		Vector3.new(2.2, 0.25, 2.2),
		config.roomCenter + Vector3.new(-6.5, 3.1, 14),
		Color3.fromRGB(77, 163, 255)
	)

	createPart({
		Name = "AlertBeacon",
		Parent = parent,
		Size = Vector3.new(3.2, 6, 3.2),
		Position = config.roomCenter + Vector3.new(11, 3, 6),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "AlertBeaconBase",
		Parent = parent,
		Size = Vector3.new(4.4, 1.2, 4.4),
		Position = config.roomCenter + Vector3.new(11, 0.6, 6),
		Color = Color3.fromRGB(58, 40, 40),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "AlertGlow",
		Parent = parent,
		Size = Vector3.new(4.4, 0.3, 4.4),
		Position = config.roomCenter + Vector3.new(11, 6.2, 6),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "ModeColumnLeft",
		Parent = parent,
		Size = Vector3.new(2.2, 8, 2.2),
		Position = config.roomCenter + Vector3.new(-11, 4, 6),
		Color = Color3.fromRGB(76, 86, 106),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ModeColumnRight",
		Parent = parent,
		Size = Vector3.new(2.2, 8, 2.2),
		Position = config.roomCenter + Vector3.new(11, 4, 6),
		Color = Color3.fromRGB(76, 86, 106),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "SafeLightLeft",
		Parent = parent,
		Size = Vector3.new(2.4, 2.4, 0.4),
		Position = config.roomCenter + Vector3.new(-11, 7.2, 4.8),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "SafeLightRight",
		Parent = parent,
		Size = Vector3.new(2.4, 2.4, 0.4),
		Position = config.roomCenter + Vector3.new(11, 7.2, 4.8),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createNeonStrip(
		parent,
		"WarningStripCenter",
		Vector3.new(8, 0.2, 10),
		config.roomCenter + Vector3.new(0, 1.12, 9),
		Color3.fromRGB(239, 99, 99)
	)

	createWallSign(
		parent,
		"ShieldGoalSign",
		config.roomCenter + Vector3.new(0, 6, 19),
		Vector3.new(10, 8, 0.2),
		"TURN THE\nSHIELD BLUE",
		28
	)
end

local function buildLaunchpadRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	createPart({
		Name = "LaunchPad",
		Parent = parent,
		Size = Vector3.new(10, 1, 10),
		Position = config.roomCenter + Vector3.new(0, 0.5, 8),
		Color = Color3.fromRGB(99, 102, 110),
		Material = Enum.Material.Neon,
	})
end

local function buildLightsRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		return
	end

	for index = 1, 5 do
		createPart({
			Name = "BlinkLight" .. tostring(index),
			Parent = parent,
			Size = Vector3.new(3, 3, 3),
			Position = config.roomCenter + Vector3.new(-12 + ((index - 1) * 6), 7, 8),
			Color = Color3.fromRGB(70, 78, 95),
			Material = Enum.Material.Neon,
		})
	end
end

local function buildElevatorRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		local display = createPart({
			Name = "CountdownDisplay",
			Parent = parent,
			Size = Vector3.new(8, 3, 1),
			Position = config.roomCenter + Vector3.new(0, 10, -2),
			Color = Color3.fromRGB(16, 22, 31),
		})
		createSurfaceText(display, "3", 34, Color3.fromRGB(240, 244, 255), 0.15, Enum.NormalId.Front)
		return
	end

	local display = createPart({
		Name = "CountdownDisplay",
		Parent = parent,
		Size = Vector3.new(8, 3, 1),
		Position = config.roomCenter + Vector3.new(0, 10, -2),
		Color = Color3.fromRGB(16, 22, 31),
	})
	createSurfaceText(display, "3", 34, Color3.fromRGB(240, 244, 255), 0.15, Enum.NormalId.Front)

	createPart({
		Name = "ElevatorPlatform",
		Parent = parent,
		Size = Vector3.new(12, 1, 12),
		Position = config.roomCenter + Vector3.new(0, 1.5, 10),
		Color = Color3.fromRGB(136, 145, 166),
	})

	createPart({
		Name = "ElevatorCore",
		Parent = parent,
		Size = Vector3.new(5, 12, 5),
		Position = config.roomCenter + Vector3.new(0, 6, 10),
		Color = Color3.fromRGB(64, 74, 94),
		Material = Enum.Material.Metal,
	})

	createNeonStrip(
		parent,
		"ElevatorCoreGlow",
		Vector3.new(3.6, 8, 3.6),
		config.roomCenter + Vector3.new(0, 6.2, 10),
		Color3.fromRGB(251, 113, 133)
	)

	createPart({
		Name = "ElevatorRailLeft",
		Parent = parent,
		Size = Vector3.new(0.5, 13, 13),
		Position = config.roomCenter + Vector3.new(-6.2, 6.5, 10),
		Color = Color3.fromRGB(90, 102, 128),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "ElevatorRailRight",
		Parent = parent,
		Size = Vector3.new(0.5, 13, 13),
		Position = config.roomCenter + Vector3.new(6.2, 6.5, 10),
		Color = Color3.fromRGB(90, 102, 128),
		Material = Enum.Material.Metal,
	})
end

local function buildFunctionBridgeRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		createPart({
			Name = "FunctionBridge",
			Parent = parent,
			Size = Vector3.new(18, 1, 8),
			Position = config.roomCenter + Vector3.new(0, 0.5, 10),
			Color = Color3.fromRGB(99, 102, 110),
			Transparency = 0.75,
			CanCollide = false,
		})
		return
	end

	createPart({
		Name = "FunctionBridge",
		Parent = parent,
		Size = Vector3.new(18, 1, 8),
		Position = config.roomCenter + Vector3.new(0, 0.5, 10),
		Color = Color3.fromRGB(99, 102, 110),
		Transparency = 0.75,
		CanCollide = false,
	})

	createPart({
		Name = "FunctionBridgeRailLeft",
		Parent = parent,
		Size = Vector3.new(18, 1, 0.35),
		Position = config.roomCenter + Vector3.new(0, 1.1, 6.2),
		Color = Color3.fromRGB(167, 139, 250),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.75,
	})

	createPart({
		Name = "FunctionBridgeRailRight",
		Parent = parent,
		Size = Vector3.new(18, 1, 0.35),
		Position = config.roomCenter + Vector3.new(0, 1.1, 13.8),
		Color = Color3.fromRGB(167, 139, 250),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.75,
	})

	createPart({
		Name = "BridgeConsole",
		Parent = parent,
		Size = Vector3.new(5, 4, 4),
		Position = config.roomCenter + Vector3.new(-12, 2, 0),
		Color = Color3.fromRGB(79, 70, 229),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BridgeConsoleDesk",
		Parent = parent,
		Size = Vector3.new(7, 1.2, 5.4),
		Position = config.roomCenter + Vector3.new(-12, 1.2, 0),
		Color = Color3.fromRGB(48, 42, 90),
		Material = Enum.Material.Metal,
	})

	local bridgeScreen = createPart({
		Name = "BridgeConsoleScreen",
		Parent = parent,
		Size = Vector3.new(4.2, 2.8, 0.2),
		Position = config.roomCenter + Vector3.new(-12, 4.6, -1.9),
		Color = Color3.fromRGB(10, 10, 24),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
	createSurfaceText(bridgeScreen, "CALL\nopenBridge()", 20, Color3.fromRGB(220, 212, 255), 0.08, Enum.NormalId.Front)

	for index = -1, 1 do
		createNeonStrip(
			parent,
			"BridgeConsoleKey" .. tostring(index),
			Vector3.new(0.6, 0.15, 0.6),
			config.roomCenter + Vector3.new(-12 + (index * 0.8), 2.25, 1),
			Color3.fromRGB(167, 139, 250)
		)
	end
end

local function buildConveyorRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	createPart({
		Name = "ConveyorTrack",
		Parent = parent,
		Size = Vector3.new(22, 1, 8),
		Position = config.roomCenter + Vector3.new(0, 0.5, 8),
		Color = Color3.fromRGB(82, 82, 91),
	})

	createPart({
		Name = "SpeedArrows",
		Parent = parent,
		Size = Vector3.new(18, 1, 2),
		Position = config.roomCenter + Vector3.new(0, 1.1, 8),
		Color = Color3.fromRGB(34, 197, 94),
		Material = Enum.Material.Neon,
		Transparency = 0.65,
	})
end

local function buildRewardRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	local display = createPart({
		Name = "RewardDisplay",
		Parent = parent,
		Size = Vector3.new(11, 3.2, 1),
		Position = config.roomCenter + Vector3.new(0, 10.4, 4),
		Color = Color3.fromRGB(16, 22, 31),
	})
	createSurfaceText(display, "0 COINS", 34, Color3.fromRGB(240, 244, 255), 0.15, Enum.NormalId.Front)

	createPart({
		Name = "RewardMachine",
		Parent = parent,
		Size = Vector3.new(12, 11, 7),
		Position = config.roomCenter + Vector3.new(0, 5.5, 4),
		Color = Color3.fromRGB(234, 179, 8),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "RewardChute",
		Parent = parent,
		Size = Vector3.new(4, 1.4, 2.6),
		Position = config.roomCenter + Vector3.new(0, 2.3, 0.6),
		Color = Color3.fromRGB(120, 94, 14),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "RewardSlotGlow",
		Parent = parent,
		Size = Vector3.new(4.2, 0.35, 1.2),
		Position = config.roomCenter + Vector3.new(0, 2.4, 0.95),
		Color = Color3.fromRGB(255, 239, 153),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.1,
	})

	createPart({
		Name = "RewardSideLightLeft",
		Parent = parent,
		Size = Vector3.new(0.5, 8, 0.4),
		Position = config.roomCenter + Vector3.new(-5.2, 5.8, 0.55),
		Color = Color3.fromRGB(255, 230, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.18,
	})

	createPart({
		Name = "RewardSideLightRight",
		Parent = parent,
		Size = Vector3.new(0.5, 8, 0.4),
		Position = config.roomCenter + Vector3.new(5.2, 5.8, 0.55),
		Color = Color3.fromRGB(255, 230, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.18,
	})

	for index = 1, 6 do
		local row = math.floor((index - 1) / 3)
		local column = (index - 1) % 3
		createPart({
			Name = "RewardCoin" .. tostring(index),
			Parent = parent,
			Size = Vector3.new(1.4, 1.4, 0.25),
			Position = config.roomCenter + Vector3.new(-1.8 + (column * 1.8), 1.7 + (row * 1.3), -0.8),
			Color = Color3.fromRGB(255, 220, 80),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Transparency = 1,
		})
	end
end

local function buildRobotProjectRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		local display = createPart({
			Name = "NameDisplay",
			Parent = parent,
			Size = Vector3.new(16, 4.2, 1),
			Position = config.roomCenter + Vector3.new(0, 13.1, 6),
			Color = Color3.fromRGB(16, 22, 31),
		})
		createSurfaceText(display, "READY TO CHAT", 42, Color3.fromRGB(240, 244, 255), 0.1, Enum.NormalId.Front)

		createWallSign(
			parent,
			"UserInputSign",
			config.roomCenter + Vector3.new(15, 6, 5),
			Vector3.new(10, 8, 0.2),
			'user says:\n"hello"\n"bye"\n"???"',
			30
		)
		return
	end

	createPart({
		Name = "DialogueStage",
		Parent = parent,
		Size = Vector3.new(16, 1, 16),
		Position = config.roomCenter + Vector3.new(0, 0.5, 6),
		Color = Color3.fromRGB(40, 48, 68),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotStand",
		Parent = parent,
		Size = Vector3.new(8, 1, 8),
		Position = config.roomCenter + Vector3.new(0, 1, 6),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotBody",
		Parent = parent,
		Size = Vector3.new(5, 6, 3),
		Position = config.roomCenter + Vector3.new(0, 4.5, 6),
		Color = Color3.fromRGB(152, 161, 182),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotHead",
		Parent = parent,
		Size = Vector3.new(4, 3.2, 3.2),
		Position = config.roomCenter + Vector3.new(0, 8.9, 6),
		Color = Color3.fromRGB(191, 198, 214),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "BotEyeLeft",
		Parent = parent,
		Size = Vector3.new(0.7, 0.7, 0.3),
		Position = config.roomCenter + Vector3.new(-0.85, 9.1, 4.25),
		Color = config.themeColor,
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "BotEyeRight",
		Parent = parent,
		Size = Vector3.new(0.7, 0.7, 0.3),
		Position = config.roomCenter + Vector3.new(0.85, 9.1, 4.25),
		Color = config.themeColor,
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	local display = createPart({
		Name = "NameDisplay",
		Parent = parent,
		Size = Vector3.new(16, 4.2, 1),
		Position = config.roomCenter + Vector3.new(0, 13.1, 6),
		Color = Color3.fromRGB(16, 22, 31),
	})
	createSurfaceText(display, "READY TO CHAT", 42, Color3.fromRGB(240, 244, 255), 0.1, Enum.NormalId.Front)

	createWallSign(
		parent,
		"UserInputSign",
		config.roomCenter + Vector3.new(15, 6, 5),
		Vector3.new(10, 8, 0.2),
		'user says:\n"hello"\n"bye"\n"???"',
		30
	)
end

local function buildGuessProjectRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	createPart({
		Name = "GameCabinet",
		Parent = parent,
		Size = Vector3.new(14, 12, 6),
		Position = config.roomCenter + Vector3.new(0, 6, 6),
		Color = Color3.fromRGB(80, 37, 92),
		Material = Enum.Material.Metal,
	})

	local display = createPart({
		Name = "RewardDisplay",
		Parent = parent,
		Size = Vector3.new(10, 4, 0.8),
		Position = config.roomCenter + Vector3.new(0, 9.5, 2.6),
		Color = Color3.fromRGB(16, 22, 31),
	})
	createSurfaceText(display, "GUESS GAME\nOFFLINE", 30, Color3.fromRGB(255, 240, 255), 0.15, Enum.NormalId.Front)

	createPart({
		Name = "GameWheel",
		Parent = parent,
		Size = Vector3.new(7, 7, 0.6),
		Position = config.roomCenter + Vector3.new(0, 5.2, 2.4),
		Color = Color3.fromRGB(244, 114, 182),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.12,
	})

	createPart({
		Name = "GamePointer",
		Parent = parent,
		Size = Vector3.new(0.6, 5, 0.4),
		Position = config.roomCenter + Vector3.new(0, 5.2, 2.05),
		Color = Color3.fromRGB(255, 255, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})
end

local function buildSecurityProjectRoom(parent, lessonDef, config)
	createRoomShell(parent, config.roomCenter, config.themeColor)
	createTitle(parent, config.roomCenter, lessonDef)
	createExit(parent, config.roomCenter)
	createTerminal(parent, config.roomCenter, config.themeColor)

	if tryCloneOverrideAsset(parent, lessonDef.id, config.roomCenter) then
		createWallSign(
			parent,
			"SecurityRules",
			config.roomCenter + Vector3.new(14, 6, 8),
			Vector3.new(10, 8, 0.2),
			"RULE:\nkey = true\naccess >= 2",
			30
		)
		return
	end

	createPart({
		Name = "KeyPedestal",
		Parent = parent,
		Size = Vector3.new(4, 2, 4),
		Position = config.roomCenter + Vector3.new(-12, 1, 0),
		Color = Color3.fromRGB(255, 213, 79),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "Gate",
		Parent = parent,
		Size = Vector3.new(10, 12, 1),
		Position = config.roomCenter + Vector3.new(0, 6, 18),
		Color = Color3.fromRGB(239, 99, 99),
		Material = Enum.Material.Neon,
	})

	createPart({
		Name = "GateFrameTop",
		Parent = parent,
		Size = Vector3.new(12, 1.2, 1.4),
		Position = config.roomCenter + Vector3.new(0, 12.2, 18),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "GateFrameLeft",
		Parent = parent,
		Size = Vector3.new(1.2, 12, 1.4),
		Position = config.roomCenter + Vector3.new(-5.6, 6, 18),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "GateFrameRight",
		Parent = parent,
		Size = Vector3.new(1.2, 12, 1.4),
		Position = config.roomCenter + Vector3.new(5.6, 6, 18),
		Color = Color3.fromRGB(53, 63, 82),
		Material = Enum.Material.Metal,
	})

	createPart({
		Name = "GateStripeA",
		Parent = parent,
		Size = Vector3.new(9, 0.5, 0.3),
		Position = config.roomCenter + Vector3.new(0, 8.5, 17.35),
		Color = Color3.fromRGB(255, 220, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createPart({
		Name = "GateStripeB",
		Parent = parent,
		Size = Vector3.new(9, 0.5, 0.3),
		Position = config.roomCenter + Vector3.new(0, 5.8, 17.35),
		Color = Color3.fromRGB(255, 220, 120),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})

	createWallSign(
		parent,
		"SecurityRules",
		config.roomCenter + Vector3.new(14, 6, 8),
		Vector3.new(10, 8, 0.2),
		"RULE:\nkey = true\naccess >= 2",
		30
	)
end

local templateBuilders = {
	door = buildDoorRoom,
	bot = buildBotRoom,
	platform = buildPlatformRoom,
	bridge = buildBridgeRoom,
	gate = buildGateRoom,
	hallway = buildHallwayRoom,
	launchpad = buildLaunchpadRoom,
	lights = buildLightsRoom,
	elevator = buildElevatorRoom,
	function_bridge = buildFunctionBridgeRoom,
	conveyor = buildConveyorRoom,
	reward = buildRewardRoom,
	project_robot = buildRobotProjectRoom,
	project_guess = buildGuessProjectRoom,
	project_security = buildSecurityProjectRoom,
}

function LabBuilder.build()
	clearFolder("LuaLabHub")
	clearFolder("LuaLabLessons")

	createHub()

	local lessonsFolder = Instance.new("Folder")
	lessonsFolder.Name = "LuaLabLessons"
	lessonsFolder.Parent = Workspace
	markGenerated(lessonsFolder)

	for lessonId, lessonConfig in pairs(LessonWorldConfig.lessons) do
		local lessonDefinition = Lessons[lessonId]
		local builder = templateBuilders[lessonConfig.template]

		if lessonDefinition and builder then
			local roomFolder = Instance.new("Folder")
			roomFolder.Name = lessonId
			roomFolder.Parent = lessonsFolder
			roomFolder:SetAttribute("LessonId", lessonId)

			builder(roomFolder, lessonDefinition, lessonConfig)
		end
	end
end

function LabBuilder.hasBuiltWorld()
	local hub = Workspace:FindFirstChild("LuaLabHub")
	local lessons = Workspace:FindFirstChild("LuaLabLessons")

	return hub ~= nil and lessons ~= nil
end

function LabBuilder.getBuiltWorldVersion()
	local hub = Workspace:FindFirstChild("LuaLabHub")
	local lessons = Workspace:FindFirstChild("LuaLabLessons")

	if not hub or not lessons then
		return nil
	end

	return math.min(
		tonumber(hub:GetAttribute(WORLD_VERSION_ATTRIBUTE)) or 0,
		tonumber(lessons:GetAttribute(WORLD_VERSION_ATTRIBUTE)) or 0
	)
end

function LabBuilder.isBuiltWorldOutdated()
	local builtVersion = LabBuilder.getBuiltWorldVersion()
	return builtVersion ~= nil and builtVersion < WORLD_VERSION
end

function LabBuilder.buildIfMissing()
	if not LabBuilder.hasBuiltWorld() then
		LabBuilder.build()
	end
end

function LabBuilder.clearGeneratedWorld()
	clearFolder("LuaLabHub")
	clearFolder("LuaLabLessons")
end

return LabBuilder
