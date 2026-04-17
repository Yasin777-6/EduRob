local TweenService = game:GetService("TweenService")

local UiFactory = require(script.Parent.UiFactory)

local LessonPanelView = {}
LessonPanelView.__index = LessonPanelView

function LessonPanelView.new(playerGui, theme)
	local self = setmetatable({}, LessonPanelView)

	self.theme = theme
	self.levelRows = {}

	local screenGui = UiFactory.create("ScreenGui", {
		Name = "LuaLabUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	})

	self.menuToggleButton = UiFactory.create("TextButton", {
		Name = "MenuToggleButton",
		Position = UDim2.fromOffset(18, 132),
		Size = UDim2.fromOffset(150, 44),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "lessons",
		Parent = screenGui,
	})
	UiFactory.createCorner(self.menuToggleButton, theme.CornerRadius)

	self.arenaButton = UiFactory.create("TextButton", {
		Name = "ArenaButton",
		Position = UDim2.fromOffset(18, 184),
		Size = UDim2.fromOffset(150, 44),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "arena",
		Parent = screenGui,
	})
	UiFactory.createCorner(self.arenaButton, theme.CornerRadius)

	self.profileButton = UiFactory.create("TextButton", {
		Name = "ProfileButton",
		Position = UDim2.fromOffset(18, 236),
		Size = UDim2.fromOffset(150, 44),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "profile",
		Parent = screenGui,
	})
	UiFactory.createCorner(self.profileButton, theme.CornerRadius)

	local root = UiFactory.create("Frame", {
		Name = "Root",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(760, 500),
		BackgroundColor3 = theme.Colors.background,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 2,
		Visible = false,
		Parent = screenGui,
	})
	UiFactory.createCorner(root, theme.CornerRadius)

	local headerBar = UiFactory.create("Frame", {
		Name = "HeaderBar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = theme.Colors.header,
		BorderSizePixel = 0,
		Parent = root,
	})
	UiFactory.createCorner(headerBar, theme.CornerRadius)

	self.headerTitle = UiFactory.create("TextLabel", {
		Name = "HeaderTitle",
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.fromOffset(360, 24),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 22,
		TextColor3 = theme.Colors.text,
		Text = "lua-lab-terminal",
		Parent = headerBar,
	})

	self.levelsButton = UiFactory.create("TextButton", {
		Name = "LevelsButton",
		Position = UDim2.new(1, -224, 0, 8),
		Size = UDim2.fromOffset(96, 30),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "rooms",
		Parent = headerBar,
	})
	UiFactory.createCorner(self.levelsButton, theme.CornerRadius)

	self.closeButton = UiFactory.create("TextButton", {
		Name = "CloseButton",
		Position = UDim2.new(1, -112, 0, 8),
		Size = UDim2.fromOffset(96, 30),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "close",
		Parent = headerBar,
	})
	UiFactory.createCorner(self.closeButton, theme.CornerRadius)

	local detailPanel = UiFactory.create("Frame", {
		Name = "DetailPanel",
		Position = UDim2.fromOffset(14, 58),
		Size = UDim2.fromOffset(732, 428),
		BackgroundColor3 = theme.Colors.panel,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Parent = root,
	})
	UiFactory.createCorner(detailPanel, theme.CornerRadius)

	self.screenGui = screenGui
	self.root = root
	self.detailPanel = detailPanel

	self.titleLabel = UiFactory.create("TextLabel", {
		Name = "TitleLabel",
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(480, 34),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 26,
		TextColor3 = theme.Colors.text,
		Text = "$ waiting_for_terminal",
		Parent = detailPanel,
	})

	self.statusLabel = UiFactory.create("TextLabel", {
		Name = "StatusLabel",
		Position = UDim2.fromOffset(16, 52),
		Size = UDim2.fromOffset(700, 24),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 16,
		TextColor3 = theme.Colors.mutedText,
		Text = "Open a room terminal to begin.",
		Parent = detailPanel,
	})

	self.objectiveLabel = UiFactory.create("TextLabel", {
		Name = "ObjectiveLabel",
		Position = UDim2.fromOffset(16, 90),
		Size = UDim2.fromOffset(700, 54),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "Objective: connect to a coding terminal.",
		Parent = detailPanel,
	})

	self.hintLabel = UiFactory.create("TextLabel", {
		Name = "HintLabel",
		Position = UDim2.fromOffset(16, 148),
		Size = UDim2.fromOffset(700, 26),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 16,
		TextColor3 = theme.Colors.mutedText,
		Text = "Hint: press E on the room terminal.",
		Parent = detailPanel,
	})

	self.codeScroller = UiFactory.create("ScrollingFrame", {
		Name = "CodeScroller",
		Position = UDim2.fromOffset(16, 182),
		Size = UDim2.fromOffset(700, 170),
		CanvasSize = UDim2.fromOffset(0, 170),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollBarThickness = 8,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		BackgroundColor3 = Color3.fromRGB(5, 8, 6),
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Parent = detailPanel,
	})
	UiFactory.createCorner(self.codeScroller, theme.CornerRadius)

	self.codeBox = UiFactory.create("TextBox", {
		Name = "CodeBox",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(676, 154),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = false,
		TextEditable = true,
		Font = Enum.Font.Code,
		TextSize = 22,
		TextColor3 = theme.Colors.text,
		PlaceholderText = "-- current room lesson will load here",
		PlaceholderColor3 = theme.Colors.mutedText,
		Text = "",
		Parent = self.codeScroller,
	})

	self.runButton = UiFactory.create("TextButton", {
		Name = "RunButton",
		Position = UDim2.fromOffset(16, 368),
		Size = UDim2.fromOffset(120, 42),
		BackgroundColor3 = theme.Colors.accent,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.background,
		Text = "run",
		Parent = detailPanel,
	})

	self.resetButton = UiFactory.create("TextButton", {
		Name = "ResetButton",
		Position = UDim2.fromOffset(146, 368),
		Size = UDim2.fromOffset(120, 42),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "reset",
		Parent = detailPanel,
	})

	self.hubButton = UiFactory.create("TextButton", {
		Name = "HubButton",
		Position = UDim2.fromOffset(596, 368),
		Size = UDim2.fromOffset(120, 42),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "hub",
		Parent = detailPanel,
	})

	for _, button in ipairs({ self.runButton, self.resetButton, self.hubButton }) do
		UiFactory.createCorner(button, theme.CornerRadius)
	end

	self.feedbackLabel = UiFactory.create("TextLabel", {
		Name = "FeedbackLabel",
		Position = UDim2.fromOffset(16, 404),
		Size = UDim2.fromOffset(400, 18),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.mutedText,
		Text = "Waiting for terminal connection.",
		Parent = detailPanel,
	})

	self.resultPanel = UiFactory.create("Frame", {
		Name = "ResultPanel",
		Position = UDim2.fromOffset(430, 360),
		Size = UDim2.fromOffset(286, 56),
		BackgroundColor3 = Color3.fromRGB(18, 28, 22),
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Parent = detailPanel,
	})
	UiFactory.createCorner(self.resultPanel, theme.CornerRadius)

	self.resultLabel = UiFactory.create("TextLabel", {
		Name = "ResultLabel",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextWrapped = true,
		TextColor3 = theme.Colors.mutedText,
		Text = "status: waiting",
		Parent = self.resultPanel,
	})

	self.statusBanner = UiFactory.create("Frame", {
		Name = "StatusBanner",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 56),
		Size = UDim2.fromOffset(420, 74),
		BackgroundColor3 = Color3.fromRGB(4, 8, 5),
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 2,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 20,
		Parent = root,
	})
	UiFactory.createCorner(self.statusBanner, theme.CornerRadius)

	self.statusBannerText = UiFactory.create("TextLabel", {
		Name = "StatusBannerText",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 28,
		TextWrapped = true,
		TextColor3 = theme.Colors.text,
		Text = "",
		ZIndex = 21,
		Parent = self.statusBanner,
	})

	self.successOverlay = UiFactory.create("Frame", {
		Name = "SuccessOverlay",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(4, 8, 5),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 30,
		Parent = root,
	})
	UiFactory.createCorner(self.successOverlay, theme.CornerRadius)

	self.successText = UiFactory.create("TextLabel", {
		Name = "SuccessText",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(420, 120),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = Enum.Font.Code,
		TextSize = 38,
		TextColor3 = Color3.fromRGB(87, 214, 144),
		Text = "SUCCESS\nlesson complete",
		ZIndex = 31,
		Parent = self.successOverlay,
	})

	self.levelsPanel = UiFactory.create("Frame", {
		Name = "LevelsPanel",
		Position = UDim2.fromOffset(18, 74),
		Size = UDim2.fromOffset(420, 520),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Visible = false,
		Parent = screenGui,
	})
	UiFactory.createCorner(self.levelsPanel, theme.CornerRadius)

	self.levelsTitle = UiFactory.create("TextLabel", {
		Name = "LevelsTitle",
		Position = UDim2.fromOffset(16, 14),
		Size = UDim2.fromOffset(240, 24),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 24,
		TextColor3 = theme.Colors.text,
		Text = "lesson travel",
		Parent = self.levelsPanel,
	})

	self.levelsHint = UiFactory.create("TextLabel", {
		Name = "LevelsHint",
		Position = UDim2.fromOffset(16, 42),
		Size = UDim2.fromOffset(320, 18),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 15,
		TextColor3 = theme.Colors.mutedText,
		Text = "Teleport to any unlocked room from here.",
		Parent = self.levelsPanel,
	})

	self.levelsCloseButton = UiFactory.create("TextButton", {
		Name = "LevelsCloseButton",
		Position = UDim2.new(1, -98, 0, 12),
		Size = UDim2.fromOffset(82, 30),
		BackgroundColor3 = theme.Colors.panel,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "close",
		Parent = self.levelsPanel,
	})
	UiFactory.createCorner(self.levelsCloseButton, theme.CornerRadius)

	self.levelsScroll = UiFactory.create("ScrollingFrame", {
		Name = "LevelsScroll",
		Position = UDim2.fromOffset(16, 72),
		Size = UDim2.fromOffset(388, 430),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		BackgroundColor3 = theme.Colors.background,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Parent = self.levelsPanel,
	})
	UiFactory.createCorner(self.levelsScroll, theme.CornerRadius)
	UiFactory.createPadding(self.levelsScroll, 8)
	UiFactory.create("UIListLayout", {
		Padding = UDim.new(0, 6),
		Parent = self.levelsScroll,
	})

	self.arenaPanel = UiFactory.create("Frame", {
		Name = "ArenaPanel",
		Position = UDim2.fromOffset(18, 74),
		Size = UDim2.fromOffset(430, 560),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Visible = false,
		Parent = screenGui,
	})
	UiFactory.createCorner(self.arenaPanel, theme.CornerRadius)

	self.arenaTitle = UiFactory.create("TextLabel", {
		Name = "ArenaTitle",
		Position = UDim2.fromOffset(16, 14),
		Size = UDim2.fromOffset(260, 24),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 24,
		TextColor3 = theme.Colors.text,
		Text = "code arena",
		Parent = self.arenaPanel,
	})

	self.arenaCloseButton = UiFactory.create("TextButton", {
		Name = "ArenaCloseButton",
		Position = UDim2.new(1, -98, 0, 12),
		Size = UDim2.fromOffset(82, 30),
		BackgroundColor3 = theme.Colors.panel,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "close",
		Parent = self.arenaPanel,
	})
	UiFactory.createCorner(self.arenaCloseButton, theme.CornerRadius)

	self.arenaRankLabel = UiFactory.create("TextLabel", {
		Name = "ArenaRankLabel",
		Position = UDim2.fromOffset(16, 50),
		Size = UDim2.fromOffset(390, 22),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "rank: newbie | rating: 0",
		Parent = self.arenaPanel,
	})

	self.arenaStatsLabel = UiFactory.create("TextLabel", {
		Name = "ArenaStatsLabel",
		Position = UDim2.fromOffset(16, 76),
		Size = UDim2.fromOffset(390, 18),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 15,
		TextColor3 = theme.Colors.mutedText,
		Text = "wins 0 | losses 0 | peak 0",
		Parent = self.arenaPanel,
	})

	self.arenaObjectiveLabel = UiFactory.create("TextLabel", {
		Name = "ArenaObjectiveLabel",
		Position = UDim2.fromOffset(16, 108),
		Size = UDim2.fromOffset(390, 54),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "Start a solo ranked bug-fix race.",
		Parent = self.arenaPanel,
	})

	self.arenaHintLabel = UiFactory.create("TextLabel", {
		Name = "ArenaHintLabel",
		Position = UDim2.fromOffset(16, 164),
		Size = UDim2.fromOffset(390, 18),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 15,
		TextColor3 = theme.Colors.mutedText,
		Text = "Hint: finish 5 lessons to unlock arena.",
		Parent = self.arenaPanel,
	})

	self.arenaCodeScroller = UiFactory.create("ScrollingFrame", {
		Name = "ArenaCodeScroller",
		Position = UDim2.fromOffset(16, 194),
		Size = UDim2.fromOffset(398, 220),
		CanvasSize = UDim2.fromOffset(0, 220),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollBarThickness = 8,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		BackgroundColor3 = Color3.fromRGB(5, 8, 6),
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Parent = self.arenaPanel,
	})
	UiFactory.createCorner(self.arenaCodeScroller, theme.CornerRadius)

	self.arenaCodeBox = UiFactory.create("TextBox", {
		Name = "ArenaCodeBox",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(374, 204),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = false,
		TextEditable = true,
		Font = Enum.Font.Code,
		TextSize = 20,
		TextColor3 = theme.Colors.text,
		PlaceholderText = "-- ranked challenge code appears here",
		PlaceholderColor3 = theme.Colors.mutedText,
		Text = "",
		Parent = self.arenaCodeScroller,
	})

	self.arenaStartButton = UiFactory.create("TextButton", {
		Name = "ArenaStartButton",
		Position = UDim2.fromOffset(16, 430),
		Size = UDim2.fromOffset(126, 42),
		BackgroundColor3 = theme.Colors.accent,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.background,
		Text = "start ranked",
		Parent = self.arenaPanel,
	})
	UiFactory.createCorner(self.arenaStartButton, theme.CornerRadius)

	self.arenaRunButton = UiFactory.create("TextButton", {
		Name = "ArenaRunButton",
		Position = UDim2.fromOffset(152, 430),
		Size = UDim2.fromOffset(98, 42),
		BackgroundColor3 = theme.Colors.panel,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "submit",
		Parent = self.arenaPanel,
	})
	UiFactory.createCorner(self.arenaRunButton, theme.CornerRadius)

	self.arenaResultLabel = UiFactory.create("TextLabel", {
		Name = "ArenaResultLabel",
		Position = UDim2.fromOffset(16, 484),
		Size = UDim2.fromOffset(398, 60),
		BackgroundColor3 = theme.Colors.panel,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Font = Enum.Font.Code,
		TextSize = 16,
		TextColor3 = theme.Colors.mutedText,
		Text = "No active arena run.",
		Parent = self.arenaPanel,
	})
	UiFactory.createCorner(self.arenaResultLabel, theme.CornerRadius)

	self.profilePanel = UiFactory.create("Frame", {
		Name = "ProfilePanel",
		Position = UDim2.fromOffset(18, 74),
		Size = UDim2.fromOffset(400, 280),
		BackgroundColor3 = theme.Colors.panelAlt,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Visible = false,
		Parent = screenGui,
	})
	UiFactory.createCorner(self.profilePanel, theme.CornerRadius)

	self.profileTitle = UiFactory.create("TextLabel", {
		Name = "ProfileTitle",
		Position = UDim2.fromOffset(16, 14),
		Size = UDim2.fromOffset(220, 24),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code,
		TextSize = 24,
		TextColor3 = theme.Colors.text,
		Text = "profile",
		Parent = self.profilePanel,
	})

	self.profileCloseButton = UiFactory.create("TextButton", {
		Name = "ProfileCloseButton",
		Position = UDim2.new(1, -98, 0, 12),
		Size = UDim2.fromOffset(82, 30),
		BackgroundColor3 = theme.Colors.panel,
		BorderColor3 = theme.Colors.border,
		BorderSizePixel = 1,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "close",
		Parent = self.profilePanel,
	})
	UiFactory.createCorner(self.profileCloseButton, theme.CornerRadius)

	self.profileStatsLabel = UiFactory.create("TextLabel", {
		Name = "ProfileStatsLabel",
		Position = UDim2.fromOffset(16, 56),
		Size = UDim2.fromOffset(360, 196),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Font = Enum.Font.Code,
		TextSize = 18,
		TextColor3 = theme.Colors.text,
		Text = "rating: 0",
		Parent = self.profilePanel,
	})

	return self
end

function LessonPanelView:refreshCodeLayout()
	local textBounds = game:GetService("TextService"):GetTextSize(
		self.codeBox.Text ~= "" and self.codeBox.Text or self.codeBox.PlaceholderText,
		self.codeBox.TextSize,
		self.codeBox.Font,
		Vector2.new(self.codeBox.AbsoluteSize.X > 0 and self.codeBox.AbsoluteSize.X or 676, 100000)
	)

	local height = math.max(154, textBounds.Y + 20)
	self.codeBox.Size = UDim2.fromOffset(676, height)
	self.codeScroller.CanvasSize = UDim2.fromOffset(0, height + 16)
end

function LessonPanelView:refreshArenaCodeLayout()
	local textBounds = game:GetService("TextService"):GetTextSize(
		self.arenaCodeBox.Text ~= "" and self.arenaCodeBox.Text or self.arenaCodeBox.PlaceholderText,
		self.arenaCodeBox.TextSize,
		self.arenaCodeBox.Font,
		Vector2.new(self.arenaCodeBox.AbsoluteSize.X > 0 and self.arenaCodeBox.AbsoluteSize.X or 374, 100000)
	)

	local height = math.max(204, textBounds.Y + 20)
	self.arenaCodeBox.Size = UDim2.fromOffset(374, height)
	self.arenaCodeScroller.CanvasSize = UDim2.fromOffset(0, height + 16)
end

function LessonPanelView:setVisible(isVisible)
	self.root.Visible = isVisible
end

function LessonPanelView:isVisible()
	return self.root.Visible
end

function LessonPanelView:setMenuVisible(isVisible)
	self.levelsPanel.Visible = isVisible
end

function LessonPanelView:toggleLevels()
	self.levelsPanel.Visible = not self.levelsPanel.Visible
end

function LessonPanelView:setArenaVisible(isVisible)
	self.arenaPanel.Visible = isVisible
end

function LessonPanelView:toggleArena()
	self.arenaPanel.Visible = not self.arenaPanel.Visible
end

function LessonPanelView:setProfileVisible(isVisible)
	self.profilePanel.Visible = isVisible
end

function LessonPanelView:toggleProfile()
	self.profilePanel.Visible = not self.profilePanel.Visible
end

function LessonPanelView:setFeedback(message, isSuccess)
	self.feedbackLabel.Text = message or ""
	self.feedbackLabel.TextColor3 = isSuccess and self.theme.Colors.success or self.theme.Colors.error
end

function LessonPanelView:setResultState(kind, message)
	if kind == "success" then
		self.resultPanel.BackgroundColor3 = Color3.fromRGB(10, 34, 16)
		self.resultLabel.TextColor3 = self.theme.Colors.success
		self.resultLabel.Text = "SUCCESS\n" .. (message or "lesson complete")
	elseif kind == "error" then
		self.resultPanel.BackgroundColor3 = Color3.fromRGB(42, 12, 12)
		self.resultLabel.TextColor3 = self.theme.Colors.error
		self.resultLabel.Text = "FAILED\n" .. (message or "try again")
	elseif kind == "running" then
		self.resultPanel.BackgroundColor3 = Color3.fromRGB(18, 28, 22)
		self.resultLabel.TextColor3 = self.theme.Colors.text
		self.resultLabel.Text = "RUNNING\nchecking solution..."
	else
		self.resultPanel.BackgroundColor3 = Color3.fromRGB(18, 28, 22)
		self.resultLabel.TextColor3 = self.theme.Colors.mutedText
		self.resultLabel.Text = "status: waiting"
	end
end

function LessonPanelView:showStatusBanner(text, textColor, duration)
	self.statusBanner.Visible = true
	self.statusBanner.BackgroundTransparency = 1
	self.statusBannerText.TextTransparency = 1
	self.statusBannerText.TextColor3 = textColor
	self.statusBannerText.Text = text

	local fadeIn = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local fadeOut = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, duration or 2.2)

	TweenService:Create(self.statusBanner, fadeIn, {
		BackgroundTransparency = 0.02,
	}):Play()
	TweenService:Create(self.statusBannerText, fadeIn, {
		TextTransparency = 0,
	}):Play()

	local out1 = TweenService:Create(self.statusBanner, fadeOut, {
		BackgroundTransparency = 1,
	})
	local out2 = TweenService:Create(self.statusBannerText, fadeOut, {
		TextTransparency = 1,
	})

	out1.Completed:Connect(function()
		self.statusBanner.Visible = false
	end)

	out1:Play()
	out2:Play()
end

function LessonPanelView:renderLessonDetails(lesson)
	self.titleLabel.Text = "$ " .. lesson.id
	self.statusLabel.Text = string.format("status=%s concept=%s difficulty=%s", lesson.status:lower(), lesson.concept:lower(), lesson.difficulty:lower())
	self.objectiveLabel.Text = "Objective: " .. lesson.objective
	self.hintLabel.Text = "Hint: " .. lesson.hint
	self.codeBox.Text = lesson.starterCode
	self:setResultState("idle")
	self:refreshCodeLayout()
end

function LessonPanelView:updateLessonMetadata(lesson)
	self.titleLabel.Text = "$ " .. lesson.id
	self.statusLabel.Text = string.format("status=%s concept=%s difficulty=%s", lesson.status:lower(), lesson.concept:lower(), lesson.difficulty:lower())
	self.objectiveLabel.Text = "Objective: " .. lesson.objective
	self.hintLabel.Text = "Hint: " .. lesson.hint
end

function LessonPanelView:renderArenaState(arenaState)
	self.arenaRankLabel.Text = string.format("rank: %s | rating: %d", string.lower(arenaState.rankTitle or "newbie"), arenaState.rating or 0)
	self.arenaRankLabel.TextColor3 = arenaState.rankColor or self.theme.Colors.text
	self.arenaStatsLabel.Text = string.format("wins %d | losses %d | peak %d", arenaState.wins or 0, arenaState.losses or 0, arenaState.peakRating or 0)

	if not arenaState.unlocked then
		self.arenaObjectiveLabel.Text = string.format("Arena locked. Complete %d lessons to unlock ranked bug-fix races.", arenaState.requiredCompletedLessons or 5)
		self.arenaHintLabel.Text = "Keep progressing in the learning hub first."
		self.arenaCodeBox.Text = ""
		self.arenaStartButton.Text = "locked"
		self.arenaStartButton.AutoButtonColor = false
		self.arenaStartButton.Active = false
		self.arenaRunButton.AutoButtonColor = false
		self.arenaRunButton.Active = false
	elseif arenaState.activeChallenge then
		self.arenaObjectiveLabel.Text = arenaState.activeChallenge.title .. "\n\n" .. arenaState.activeChallenge.objective
		self.arenaHintLabel.Text = string.format("Hint: %s | Attempts %d/%d", arenaState.activeChallenge.hint, arenaState.activeChallenge.attempts or 0, arenaState.activeChallenge.maxAttempts or 5)
		if self.arenaCodeBox.Text == "" or self.arenaCodeBox.Text == self.arenaCodeBox.PlaceholderText then
			self.arenaCodeBox.Text = arenaState.activeChallenge.starterCode or ""
		end
		self.arenaStartButton.Text = "restart"
		self.arenaStartButton.AutoButtonColor = true
		self.arenaStartButton.Active = true
		self.arenaRunButton.AutoButtonColor = true
		self.arenaRunButton.Active = true
	else
		self.arenaObjectiveLabel.Text = "Start a solo ranked bug-fix race.\n\nYou get one short deterministic puzzle and up to five attempts."
		self.arenaHintLabel.Text = "Faster solves give more rating. Too many wrong attempts can cost rating."
		self.arenaCodeBox.Text = ""
		self.arenaStartButton.Text = "start ranked"
		self.arenaStartButton.AutoButtonColor = true
		self.arenaStartButton.Active = true
		self.arenaRunButton.AutoButtonColor = false
		self.arenaRunButton.Active = false
	end

	if arenaState.lastResult then
		local lastResult = arenaState.lastResult
		local prefix = lastResult.status == "success" and "SUCCESS" or "FAILED"
		self.arenaResultLabel.TextColor3 = lastResult.status == "success" and self.theme.Colors.success or self.theme.Colors.error
		self.arenaResultLabel.Text = string.format(
			"%s\nrating %+d -> %d | time %.1fs | attempts %d",
			prefix,
			lastResult.ratingDelta or 0,
			lastResult.rating or 0,
			lastResult.timeSeconds or 0,
			lastResult.attempts or 0
		)
	else
		self.arenaResultLabel.TextColor3 = self.theme.Colors.mutedText
		self.arenaResultLabel.Text = "No active arena run."
	end

	self:refreshArenaCodeLayout()
end

function LessonPanelView:renderProfile(arenaState, completedLessons)
	self.profileStatsLabel.Text = string.format(
		"rank: %s\nrating: %d\npeak rating: %d\nranked wins: %d\nranked losses: %d\nmatches: %d\ncompleted lessons: %d",
		arenaState.rankTitle or "Newbie",
		arenaState.rating or 0,
		arenaState.peakRating or 0,
		arenaState.wins or 0,
		arenaState.losses or 0,
		arenaState.matches or 0,
		completedLessons or 0
	)
end

function LessonPanelView:clearLevels()
	for _, child in ipairs(self.levelsScroll:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end

	self.levelRows = {}
end

function LessonPanelView:updateLevels(orderedLessons, onActivate)
	self:clearLevels()

	for _, lesson in ipairs(orderedLessons) do
		local statusColor = self.theme.Colors.mutedText
		local backgroundColor = self.theme.Colors.panel
		local buttonEnabled = false

		if lesson.status == "Completed" then
			statusColor = self.theme.Colors.success
			backgroundColor = Color3.fromRGB(10, 34, 16)
			buttonEnabled = true
		elseif lesson.status == "Unlocked" then
			statusColor = self.theme.Colors.text
			backgroundColor = Color3.fromRGB(20, 26, 32)
			buttonEnabled = true
		else
			backgroundColor = Color3.fromRGB(28, 14, 14)
		end

		local row = UiFactory.create("TextButton", {
			Name = lesson.id,
			Size = UDim2.new(1, -8, 0, 42),
			BackgroundColor3 = backgroundColor,
			BorderColor3 = self.theme.Colors.border,
			BorderSizePixel = 1,
			Font = Enum.Font.Code,
			TextSize = 16,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = statusColor,
			Text = string.format("%02d  %s\n%s", lesson.order, lesson.title, lesson.status:upper()),
			AutoButtonColor = buttonEnabled,
			Active = buttonEnabled,
			Parent = self.levelsScroll,
		})
		UiFactory.createCorner(row, self.theme.CornerRadius)

		if buttonEnabled and onActivate then
			row.Activated:Connect(function()
				onActivate(lesson)
			end)
		end

		self.levelRows[lesson.id] = row
	end
end

function LessonPanelView:playSuccess()
	self:showStatusBanner("SUCCESS  lesson complete", Color3.fromRGB(87, 214, 144), 2.6)
	self.successOverlay.Visible = true
	self.successOverlay.BackgroundTransparency = 1
	self.successText.TextTransparency = 1
	self.successOverlay.BackgroundColor3 = Color3.fromRGB(4, 8, 5)
	self.successText.TextColor3 = Color3.fromRGB(87, 214, 144)
	self.successText.Text = "SUCCESS\nlesson complete"

	local fadeIn = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local fadeOut = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 2.4)

	TweenService:Create(self.successOverlay, fadeIn, {
		BackgroundTransparency = 0.08,
	}):Play()
	TweenService:Create(self.successText, fadeIn, {
		TextTransparency = 0,
	}):Play()

	local out1 = TweenService:Create(self.successOverlay, fadeOut, {
		BackgroundTransparency = 1,
	})
	local out2 = TweenService:Create(self.successText, fadeOut, {
		TextTransparency = 1,
	})

	out1.Completed:Connect(function()
		self.successOverlay.Visible = false
	end)

	out1:Play()
	out2:Play()
end

function LessonPanelView:playFailure()
	self:showStatusBanner("FAILED  try again", Color3.fromRGB(255, 104, 104), 2.0)
	self.successOverlay.Visible = true
	self.successOverlay.BackgroundColor3 = Color3.fromRGB(4, 8, 5)
	self.successOverlay.BackgroundTransparency = 1
	self.successText.TextTransparency = 1
	self.successText.TextColor3 = Color3.fromRGB(255, 104, 104)
	self.successText.Text = "FAILED\ntry again"

	local fadeIn = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local fadeOut = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 1.8)

	TweenService:Create(self.successOverlay, fadeIn, {
		BackgroundTransparency = 0.08,
	}):Play()
	TweenService:Create(self.successText, fadeIn, {
		TextTransparency = 0,
	}):Play()

	local out1 = TweenService:Create(self.successOverlay, fadeOut, {
		BackgroundTransparency = 1,
	})
	local out2 = TweenService:Create(self.successText, fadeOut, {
		TextTransparency = 1,
	})

	out1.Completed:Connect(function()
		self.successOverlay.Visible = false
		self.successOverlay.BackgroundColor3 = Color3.fromRGB(4, 8, 5)
		self.successText.TextColor3 = Color3.fromRGB(87, 214, 144)
		self.successText.Text = "SUCCESS\nlesson complete"
	end)

	out1:Play()
	out2:Play()
end

return LessonPanelView
