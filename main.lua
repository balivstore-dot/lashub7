local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local RepStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- =====================
-- GROUPED STATE TABLES  (fixes register limit)
-- =====================
local Farm = {
	MAX_POINTS = 10,
	points = {},
	markers = {},
	isActive = false,
	patrolThread = nil,
	hidden = false,
}

local Misc = {
	isMinimized = false,
	antiAfking = false,
	antiAfkThread = nil,
	rainbowOn = false,
	rainbowThread = nil,
	fullbrightOn = false,
	origBrightness = Lighting.Brightness,
	origAmbient = Lighting.Ambient,
	origOutdoor = Lighting.OutdoorAmbient,
}

local Move = {
	walkspeedOn = false,
	jumpPowerOn = false,
	hipHeightOn = false,
	noclipOn = false,
	noclipConn = nil,
	infiniteJumpOn = false,
	infiniteJumpConn = nil,
	flyOn = false,
	flyThread = nil,
	flySpeed = 50,
}

local ESP = {
	names = false,
	highlight = false,
	health = false,
	distance = false,
	objects = {},
}

local PVP = {
	healOn = false,
	healConn = nil,
	lastHealTime = 0,
	HEAL_RATE = 38.9,
	eatOn = false,
	eatConn = nil,
	lastEatTime = 0,
	EAT_COOLDOWN = 0.5,
	selectedFood = "Bloodfruit",
	FOOD_OPTIONS = {"Berry", "Bloodfruit", "Lemon"},
	dropdownOpen = false,
	auraOn = false,
	auraConn = nil,
}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LasHub"
screenGui.ResetOnSpawn = false
screenGui.Parent = player.PlayerGui

-- =====================
-- SOUNDS
-- =====================

local function makeSound(id)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = 0.5
	s.Parent = screenGui
	return s
end

local openSound = makeSound("rbxassetid://139487580236703")
local toggleSound = makeSound("rbxassetid://140207837688369")
local clickSound = makeSound("rbxassetid://138470560522298")

-- =====================
-- TOGGLE BUTTON
-- =====================

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 60, 0, 60)
toggleBtn.Position = UDim2.new(0, 20, 0.5, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
toggleBtn.Text = ""
toggleBtn.BorderSizePixel = 0
toggleBtn.ZIndex = 10
toggleBtn.Parent = screenGui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 14)

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(255, 255, 255)
toggleStroke.Thickness = 2
toggleStroke.Transparency = 0.3
toggleStroke.Parent = toggleBtn

task.spawn(function()
	while true do
		TweenService:Create(toggleStroke, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Transparency = 0.8
		}):Play()
		task.wait(1.2)
		TweenService:Create(toggleStroke, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Transparency = 0.1
		}):Play()
		task.wait(1.2)
	end
end)

local toggleIcon = Instance.new("ImageLabel")
toggleIcon.Size = UDim2.new(0.7, 0, 0.7, 0)
toggleIcon.Position = UDim2.new(0.15, 0, 0.15, 0)
toggleIcon.BackgroundTransparency = 1
toggleIcon.Image = "rbxassetid://96731036329107"
toggleIcon.ZIndex = 11
toggleIcon.Parent = toggleBtn

-- =====================
-- MAIN PANEL
-- =====================

local PANEL_W = 620
local PANEL_H = 420
local HEADER_H = 60
local SIDEBAR_W = 160

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
frame.Position = UDim2.new(0.5, -PANEL_W/2, 0.5, -PANEL_H/2)
frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
frame.BorderSizePixel = 0
frame.Visible = false
frame.ZIndex = 5
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(255, 255, 255)
panelStroke.Thickness = 1
panelStroke.Transparency = 0.85
panelStroke.Parent = frame

local panelGrad = Instance.new("UIGradient")
panelGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 20)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 8))
})
panelGrad.Rotation = 135
panelGrad.Parent = frame

-- =====================
-- HEADER
-- =====================

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, HEADER_H)
header.Position = UDim2.new(0, 0, 0, 0)
header.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
header.BorderSizePixel = 0
header.ZIndex = 6
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 16)

local headerGrad = Instance.new("UIGradient")
headerGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 12))
})
headerGrad.Rotation = 90
headerGrad.Parent = header

local headerFix = Instance.new("Frame")
headerFix.Size = UDim2.new(1, 0, 0.5, 0)
headerFix.Position = UDim2.new(0, 0, 0.5, 0)
headerFix.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
headerFix.BorderSizePixel = 0
headerFix.ZIndex = 6
headerFix.Parent = header

local headerBorder = Instance.new("Frame")
headerBorder.Size = UDim2.new(1, 0, 0, 1)
headerBorder.Position = UDim2.new(0, 0, 1, -1)
headerBorder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
headerBorder.BackgroundTransparency = 0.85
headerBorder.BorderSizePixel = 0
headerBorder.ZIndex = 7
headerBorder.Parent = header

local headerLogo = Instance.new("ImageLabel")
headerLogo.Size = UDim2.new(0, 36, 0, 36)
headerLogo.Position = UDim2.new(0, 14, 0.5, -18)
headerLogo.BackgroundTransparency = 1
headerLogo.Image = "rbxassetid://96731036329107"
headerLogo.ZIndex = 7
headerLogo.Parent = header

local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(0.4, 0, 1, 0)
headerTitle.Position = UDim2.new(0, 58, 0, 0)
headerTitle.BackgroundTransparency = 1
headerTitle.Text = "LasHub"
headerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
headerTitle.TextScaled = true
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.ZIndex = 7
headerTitle.Parent = header

local function makeHeaderBtn(text, xOffset, bgColor, textColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 28, 0, 28)
	btn.Position = UDim2.new(1, xOffset, 0.5, -14)
	btn.BackgroundColor3 = bgColor
	btn.Text = text
	btn.TextColor3 = textColor or Color3.new(0, 0, 0)
	btn.TextScaled = true
	btn.Font = Enum.Font.GothamBold
	btn.BorderSizePixel = 0
	btn.ZIndex = 8
	btn.Parent = header
	Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
	return btn
end

local closeBtn = makeHeaderBtn("X", -42, Color3.fromRGB(240, 240, 240), Color3.fromRGB(20, 20, 20))
local minBtn = makeHeaderBtn("-", -78, Color3.fromRGB(60, 60, 60), Color3.fromRGB(240, 240, 240))

-- =====================
-- BODY
-- =====================

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -HEADER_H)
body.Position = UDim2.new(0, 0, 0, HEADER_H)
body.BackgroundTransparency = 1
body.ZIndex = 5
body.Parent = frame

-- =====================
-- SIDEBAR
-- =====================

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, SIDEBAR_W, 1, 0)
sidebar.Position = UDim2.new(0, 0, 0, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 6
sidebar.Parent = body

local sidebarGrad = Instance.new("UIGradient")
sidebarGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 20)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 10))
})
sidebarGrad.Rotation = 180
sidebarGrad.Parent = sidebar

local sidebarFix = Instance.new("Frame")
sidebarFix.Size = UDim2.new(1, 0, 1, 0)
sidebarFix.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
sidebarFix.BorderSizePixel = 0
sidebarFix.ZIndex = 5
sidebarFix.Parent = body

-- PLAYER CARD
local playerCard = Instance.new("Frame")
playerCard.Size = UDim2.new(1, -16, 0, 80)
playerCard.Position = UDim2.new(0, 8, 0, 8)
playerCard.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
playerCard.BorderSizePixel = 0
playerCard.ZIndex = 7
playerCard.Parent = sidebar
Instance.new("UICorner", playerCard).CornerRadius = UDim.new(0, 12)

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(255, 255, 255)
cardStroke.Thickness = 1
cardStroke.Transparency = 0.8
cardStroke.Parent = playerCard

local cardGrad = Instance.new("UIGradient")
cardGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 15))
})
cardGrad.Rotation = 135
cardGrad.Parent = playerCard

local profileFrame = Instance.new("Frame")
profileFrame.Size = UDim2.new(0, 52, 0, 52)
profileFrame.Position = UDim2.new(0, 10, 0.5, -26)
profileFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
profileFrame.BorderSizePixel = 0
profileFrame.ZIndex = 8
profileFrame.Parent = playerCard
Instance.new("UICorner", profileFrame).CornerRadius = UDim.new(1, 0)

local profileImg = Instance.new("ImageLabel")
profileImg.Size = UDim2.new(1, -4, 1, -4)
profileImg.Position = UDim2.new(0, 2, 0, 2)
profileImg.BackgroundTransparency = 1
profileImg.ZIndex = 9
profileImg.Parent = profileFrame
Instance.new("UICorner", profileImg).CornerRadius = UDim.new(1, 0)

task.spawn(function()
	local ok, content = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and content then
		profileImg.Image = content
	end
end)

local playerNameLabel = Instance.new("TextLabel")
playerNameLabel.Size = UDim2.new(1, -72, 1, 0)
playerNameLabel.Position = UDim2.new(0, 68, 0, 0)
playerNameLabel.BackgroundTransparency = 1
playerNameLabel.Text = player.Name
playerNameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
playerNameLabel.TextScaled = true
playerNameLabel.Font = Enum.Font.GothamBold
playerNameLabel.TextXAlignment = Enum.TextXAlignment.Left
playerNameLabel.ZIndex = 8
playerNameLabel.Parent = playerCard

local sidebarScroll = Instance.new("ScrollingFrame")
sidebarScroll.Size = UDim2.new(1, 0, 1, -100)
sidebarScroll.Position = UDim2.new(0, 0, 0, 100)
sidebarScroll.BackgroundTransparency = 1
sidebarScroll.BorderSizePixel = 0
sidebarScroll.ScrollBarThickness = 0
sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
sidebarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
sidebarScroll.ZIndex = 7
sidebarScroll.Parent = sidebar

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Padding = UDim.new(0, 5)
sidebarLayout.Parent = sidebarScroll

local sidebarPad = Instance.new("UIPadding")
sidebarPad.PaddingTop = UDim.new(0, 8)
sidebarPad.PaddingLeft = UDim.new(0, 8)
sidebarPad.PaddingRight = UDim.new(0, 8)
sidebarPad.Parent = sidebarScroll

local sideDiv = Instance.new("Frame")
sideDiv.Size = UDim2.new(0, 1, 1, 0)
sideDiv.Position = UDim2.new(0, SIDEBAR_W, 0, 0)
sideDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sideDiv.BackgroundTransparency = 0.88
sideDiv.BorderSizePixel = 0
sideDiv.ZIndex = 7
sideDiv.Parent = body

-- =====================
-- CONTENT AREA
-- =====================

local contentArea = Instance.new("ScrollingFrame")
contentArea.Size = UDim2.new(1, -SIDEBAR_W - 1, 1, 0)
contentArea.Position = UDim2.new(0, SIDEBAR_W + 1, 0, 0)
contentArea.BackgroundTransparency = 1
contentArea.BorderSizePixel = 0
contentArea.ScrollBarThickness = 3
contentArea.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
contentArea.ScrollBarImageTransparency = 0.7
contentArea.CanvasSize = UDim2.new(0, 0, 0, 0)
contentArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentArea.ZIndex = 6
contentArea.Parent = body

local contentLayout = Instance.new("UIListLayout")
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Padding = UDim.new(0, 8)
contentLayout.Parent = contentArea

local contentPad = Instance.new("UIPadding")
contentPad.PaddingTop = UDim.new(0, 12)
contentPad.PaddingLeft = UDim.new(0, 12)
contentPad.PaddingRight = UDim.new(0, 12)
contentPad.PaddingBottom = UDim.new(0, 12)
contentPad.Parent = contentArea

-- =====================
-- SECTION SYSTEM
-- =====================

local sections = {}

local function makeSection(name)
	local sideBtn = Instance.new("TextButton")
	sideBtn.Size = UDim2.new(1, 0, 0, 38)
	sideBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
	sideBtn.Text = name
	sideBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
	sideBtn.TextScaled = true
	sideBtn.Font = Enum.Font.GothamBold
	sideBtn.BorderSizePixel = 0
	sideBtn.ZIndex = 8
	sideBtn.LayoutOrder = #sections + 1
	sideBtn.Parent = sidebarScroll
	Instance.new("UICorner", sideBtn).CornerRadius = UDim.new(0, 10)

	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 0)
	container.AutomaticSize = Enum.AutomaticSize.Y
	container.BackgroundTransparency = 1
	container.Visible = false
	container.ZIndex = 6
	container.LayoutOrder = #sections + 1
	container.Parent = contentArea

	local containerLayout = Instance.new("UIListLayout")
	containerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	containerLayout.Padding = UDim.new(0, 8)
	containerLayout.Parent = container

	local section = {btn = sideBtn, container = container, name = name}
	table.insert(sections, section)

	sideBtn.MouseButton1Click:Connect(function()
		clickSound:Play()
		for _, s in ipairs(sections) do
			s.container.Visible = false
			s.btn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
			s.btn.TextColor3 = Color3.fromRGB(180, 180, 180)
		end
		container.Visible = true
		sideBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		sideBtn.TextColor3 = Color3.fromRGB(10, 10, 10)
	end)

	return container
end

-- =====================
-- FACTORIES
-- =====================

local function makeToggleSwitch(parent, labelText)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 52)
	container.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	container.BorderSizePixel = 0
	container.ZIndex = 7
	container.Parent = parent
	Instance.new("UICorner", container).CornerRadius = UDim.new(0, 12)

	local cStroke = Instance.new("UIStroke")
	cStroke.Color = Color3.fromRGB(255, 255, 255)
	cStroke.Thickness = 1
	cStroke.Transparency = 0.9
	cStroke.Parent = container

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.65, 0, 1, 0)
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
	lbl.TextScaled = true
	lbl.Font = Enum.Font.Gotham
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = container

	local switchBg = Instance.new("TextButton")
	switchBg.Size = UDim2.new(0, 56, 0, 28)
	switchBg.Position = UDim2.new(1, -68, 0.5, -14)
	switchBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	switchBg.Text = ""
	switchBg.BorderSizePixel = 0
	switchBg.ZIndex = 8
	switchBg.Parent = container
	Instance.new("UICorner", switchBg).CornerRadius = UDim.new(1, 0)

	local circle = Instance.new("Frame")
	circle.Size = UDim2.new(0, 20, 0, 20)
	circle.Position = UDim2.new(0, 4, 0.5, -10)
	circle.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
	circle.BorderSizePixel = 0
	circle.ZIndex = 9
	circle.Parent = switchBg
	Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

	local function setState(on)
		TweenService:Create(switchBg, TweenInfo.new(0.2), {
			BackgroundColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 40, 40)
		}):Play()
		TweenService:Create(circle, TweenInfo.new(0.2), {
			BackgroundColor3 = on and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(150, 150, 150),
			Position = on and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 4, 0.5, -10)
		}):Play()
	end

	switchBg.MouseButton1Click:Connect(function()
		toggleSound:Play()
	end)

	return switchBg, setState
end

local function makeTapButton(parent, labelText, style)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 52)
	btn.BorderSizePixel = 0
	btn.ZIndex = 7
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

	if style == "primary" then
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.TextColor3 = Color3.fromRGB(10, 10, 10)
		btn.Text = labelText
	else
		btn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
		btn.TextColor3 = Color3.fromRGB(200, 200, 200)
		btn.Text = labelText
		local bStroke = Instance.new("UIStroke")
		bStroke.Color = Color3.fromRGB(255, 255, 255)
		bStroke.Thickness = 1
		bStroke.Transparency = 0.85
		bStroke.Parent = btn
	end

	btn.MouseButton1Click:Connect(function()
		clickSound:Play()
	end)

	return btn
end

local function makeSliderRow(parent, labelText, minVal, maxVal, defaultVal)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 75)
	container.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	container.BorderSizePixel = 0
	container.ZIndex = 7
	container.Parent = parent
	Instance.new("UICorner", container).CornerRadius = UDim.new(0, 12)

	local cStroke = Instance.new("UIStroke")
	cStroke.Color = Color3.fromRGB(255, 255, 255)
	cStroke.Thickness = 1
	cStroke.Transparency = 0.9
	cStroke.Parent = container

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.6, 0, 0, 28)
	lbl.Position = UDim2.new(0, 14, 0, 8)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
	lbl.TextScaled = true
	lbl.Font = Enum.Font.Gotham
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = container

	local valLabel = Instance.new("TextLabel")
	valLabel.Size = UDim2.new(0.35, 0, 0, 28)
	valLabel.Position = UDim2.new(0.65, -14, 0, 8)
	valLabel.BackgroundTransparency = 1
	valLabel.Text = tostring(defaultVal)
	valLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	valLabel.TextScaled = true
	valLabel.Font = Enum.Font.GothamBold
	valLabel.TextXAlignment = Enum.TextXAlignment.Right
	valLabel.ZIndex = 8
	valLabel.Parent = container

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -28, 0, 6)
	track.Position = UDim2.new(0, 14, 0, 48)
	track.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	track.BorderSizePixel = 0
	track.ZIndex = 8
	track.Parent = container
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	fill.BorderSizePixel = 0
	fill.ZIndex = 9
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("TextButton")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), -9, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.Text = ""
	knob.BorderSizePixel = 0
	knob.ZIndex = 10
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local currentVal = defaultVal
	local sliding = false

	local function updateSlider(inputX)
		local trackPos = track.AbsolutePosition.X
		local trackSize = track.AbsoluteSize.X
		local alpha = math.clamp((inputX - trackPos) / trackSize, 0, 1)
		currentVal = math.round(minVal + alpha * (maxVal - minVal))
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, -9, 0.5, -9)
		valLabel.Text = tostring(currentVal)
		return currentVal
	end

	knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliding and (
			input.UserInputType == Enum.UserInputType.MouseMovement or
				input.UserInputType == Enum.UserInputType.Touch
			) then
			updateSlider(input.Position.X)
		end
	end)

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateSlider(input.Position.X)
		end
	end)

	local function getValue() return currentVal end
	return container, getValue
end

-- =====================
-- SECTIONS
-- =====================

local infoSection = makeSection("Info")
local mainSection = makeSection("Main")
local pvpSection  = makeSection("PVP")
local farmSection = makeSection("Farm")
local espSection  = makeSection("ESP")
local miscSection = makeSection("Misc")

-- =====================
-- INFO SECTION
-- =====================

local infoCard = Instance.new("Frame")
infoCard.Size = UDim2.new(1, 0, 0, 120)
infoCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
infoCard.BorderSizePixel = 0
infoCard.ZIndex = 7
infoCard.Parent = infoSection
Instance.new("UICorner", infoCard).CornerRadius = UDim.new(0, 12)

local infoStroke = Instance.new("UIStroke")
infoStroke.Color = Color3.fromRGB(255, 255, 255)
infoStroke.Thickness = 1
infoStroke.Transparency = 0.9
infoStroke.Parent = infoCard

local infoLogo = Instance.new("ImageLabel")
infoLogo.Size = UDim2.new(0, 48, 0, 48)
infoLogo.Position = UDim2.new(0.5, -24, 0, 12)
infoLogo.BackgroundTransparency = 1
infoLogo.Image = "rbxassetid://96731036329107"
infoLogo.ZIndex = 8
infoLogo.Parent = infoCard

local infoTitle = Instance.new("TextLabel")
infoTitle.Size = UDim2.new(1, 0, 0, 24)
infoTitle.Position = UDim2.new(0, 0, 0, 64)
infoTitle.BackgroundTransparency = 1
infoTitle.Text = "LasHub"
infoTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
infoTitle.TextScaled = true
infoTitle.Font = Enum.Font.GothamBold
infoTitle.ZIndex = 8
infoTitle.Parent = infoCard

local infoVersion = Instance.new("TextLabel")
infoVersion.Size = UDim2.new(1, 0, 0, 20)
infoVersion.Position = UDim2.new(0, 0, 0, 90)
infoVersion.BackgroundTransparency = 1
infoVersion.Text = "Version V1"
infoVersion.TextColor3 = Color3.fromRGB(150, 150, 150)
infoVersion.TextScaled = true
infoVersion.Font = Enum.Font.Gotham
infoVersion.ZIndex = 8
infoVersion.Parent = infoCard

local creditsCard = Instance.new("Frame")
creditsCard.Size = UDim2.new(1, 0, 0, 60)
creditsCard.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
creditsCard.BorderSizePixel = 0
creditsCard.ZIndex = 7
creditsCard.Parent = infoSection
Instance.new("UICorner", creditsCard).CornerRadius = UDim.new(0, 12)

local creditsStroke = Instance.new("UIStroke")
creditsStroke.Color = Color3.fromRGB(255, 255, 255)
creditsStroke.Thickness = 1
creditsStroke.Transparency = 0.9
creditsStroke.Parent = creditsCard

local creditsLabel = Instance.new("TextLabel")
creditsLabel.Size = UDim2.new(1, 0, 0.5, 0)
creditsLabel.Position = UDim2.new(0, 14, 0, 8)
creditsLabel.BackgroundTransparency = 1
creditsLabel.Text = "Credits"
creditsLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
creditsLabel.TextScaled = true
creditsLabel.Font = Enum.Font.Gotham
creditsLabel.TextXAlignment = Enum.TextXAlignment.Left
creditsLabel.ZIndex = 8
creditsLabel.Parent = creditsCard

local creditsName = Instance.new("TextLabel")
creditsName.Size = UDim2.new(1, 0, 0.5, 0)
creditsName.Position = UDim2.new(0, 14, 0.5, 0)
creditsName.BackgroundTransparency = 1
creditsName.Text = "SoullessDev"
creditsName.TextColor3 = Color3.fromRGB(255, 255, 255)
creditsName.TextScaled = true
creditsName.Font = Enum.Font.GothamBold
creditsName.TextXAlignment = Enum.TextXAlignment.Left
creditsName.ZIndex = 8
creditsName.Parent = creditsCard

-- =====================
-- MAIN SECTION
-- =====================

local wsSwitch, setWs = makeToggleSwitch(mainSection, "Walk Speed")
local wsSliderRow, getWsVal = makeSliderRow(mainSection, "Speed", 1, 22, 16)
local jpSwitch, setJp = makeToggleSwitch(mainSection, "Jump Power")
local jpSliderRow, getJpVal = makeSliderRow(mainSection, "Power", 1, 100, 50)
local hhSwitch, setHh = makeToggleSwitch(mainSection, "Hip Height")
local hhSliderRow, getHhVal = makeSliderRow(mainSection, "Height", 1, 5, 2)
local infiniteJumpSwitch, setInfiniteJump = makeToggleSwitch(mainSection, "Infinite Jump")
local noclipSwitch, setNoclip = makeToggleSwitch(mainSection, "Noclip")
local flySwitch, setFly = makeToggleSwitch(mainSection, "Fly")

-- =====================
-- PVP SECTION
-- =====================

local pvpLabelCard = Instance.new("Frame")
pvpLabelCard.Size = UDim2.new(1, 0, 0, 44)
pvpLabelCard.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
pvpLabelCard.BorderSizePixel = 0
pvpLabelCard.ZIndex = 7
pvpLabelCard.Parent = pvpSection
Instance.new("UICorner", pvpLabelCard).CornerRadius = UDim.new(0, 12)

local pvpLabelStroke = Instance.new("UIStroke")
pvpLabelStroke.Color = Color3.fromRGB(255, 255, 255)
pvpLabelStroke.Thickness = 1
pvpLabelStroke.Transparency = 0.88
pvpLabelStroke.Parent = pvpLabelCard

local pvpLabel = Instance.new("TextLabel")
pvpLabel.Size = UDim2.new(1, -14, 1, 0)
pvpLabel.Position = UDim2.new(0, 14, 0, 0)
pvpLabel.BackgroundTransparency = 1
pvpLabel.Text = "Combat Utilities"
pvpLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
pvpLabel.TextScaled = true
pvpLabel.Font = Enum.Font.Gotham
pvpLabel.TextXAlignment = Enum.TextXAlignment.Left
pvpLabel.ZIndex = 8
pvpLabel.Parent = pvpLabelCard

local autoHealSwitch, setAutoHeal = makeToggleSwitch(pvpSection, "Auto Heal")
local thresholdSliderRow, getThresholdVal = makeSliderRow(pvpSection, "Health Threshold (%)", 1, 100, 50)
local autoEatSwitch, setAutoEat = makeToggleSwitch(pvpSection, "Auto Eat")
local hungerSliderRow, getHungerThresholdVal = makeSliderRow(pvpSection, "Hunger Threshold (%)", 1, 100, 40)
local killAuraSwitch, setKillAura = makeToggleSwitch(pvpSection, "Kill Aura")
local auraRangeSlider, getAuraRange = makeSliderRow(pvpSection, "Aura Range (studs)", 5, 30, 10)

-- Food dropdown
local dropdownContainer = Instance.new("Frame")
dropdownContainer.Size = UDim2.new(1, 0, 0, 52)
dropdownContainer.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
dropdownContainer.BorderSizePixel = 0
dropdownContainer.ZIndex = 7
dropdownContainer.ClipsDescendants = false
dropdownContainer.Parent = pvpSection
Instance.new("UICorner", dropdownContainer).CornerRadius = UDim.new(0, 12)

local ddStroke = Instance.new("UIStroke")
ddStroke.Color = Color3.fromRGB(255, 255, 255)
ddStroke.Thickness = 1
ddStroke.Transparency = 0.9
ddStroke.Parent = dropdownContainer

local ddLabel = Instance.new("TextLabel")
ddLabel.Size = UDim2.new(0.45, 0, 1, 0)
ddLabel.Position = UDim2.new(0, 14, 0, 0)
ddLabel.BackgroundTransparency = 1
ddLabel.Text = "Food Item"
ddLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
ddLabel.TextScaled = true
ddLabel.Font = Enum.Font.Gotham
ddLabel.TextXAlignment = Enum.TextXAlignment.Left
ddLabel.ZIndex = 8
ddLabel.Parent = dropdownContainer

local ddBtn = Instance.new("TextButton")
ddBtn.Size = UDim2.new(0, 160, 0, 34)
ddBtn.Position = UDim2.new(1, -172, 0.5, -17)
ddBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ddBtn.Text = PVP.selectedFood .. "  ▾"
ddBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ddBtn.TextScaled = true
ddBtn.Font = Enum.Font.GothamBold
ddBtn.BorderSizePixel = 0
ddBtn.ZIndex = 20
ddBtn.Parent = dropdownContainer
Instance.new("UICorner", ddBtn).CornerRadius = UDim.new(0, 8)

local ddBtnStroke = Instance.new("UIStroke")
ddBtnStroke.Color = Color3.fromRGB(255, 255, 255)
ddBtnStroke.Thickness = 1
ddBtnStroke.Transparency = 0.8
ddBtnStroke.Parent = ddBtn

local ddList = Instance.new("Frame")
ddList.Size = UDim2.new(0, 160, 0, #PVP.FOOD_OPTIONS * 36)
ddList.Position = UDim2.new(1, -172, 1, 4)
ddList.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
ddList.BorderSizePixel = 0
ddList.Visible = false
ddList.ZIndex = 30
ddList.Parent = dropdownContainer
Instance.new("UICorner", ddList).CornerRadius = UDim.new(0, 8)

local ddListStroke = Instance.new("UIStroke")
ddListStroke.Color = Color3.fromRGB(255, 255, 255)
ddListStroke.Thickness = 1
ddListStroke.Transparency = 0.8
ddListStroke.Parent = ddList

local ddListLayout = Instance.new("UIListLayout")
ddListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ddListLayout.Parent = ddList

for i, foodName in ipairs(PVP.FOOD_OPTIONS) do
	local optBtn = Instance.new("TextButton")
	optBtn.Size = UDim2.new(1, 0, 0, 36)
	optBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
	optBtn.Text = foodName
	optBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
	optBtn.TextScaled = true
	optBtn.Font = Enum.Font.Gotham
	optBtn.BorderSizePixel = 0
	optBtn.ZIndex = 31
	optBtn.LayoutOrder = i
	optBtn.Parent = ddList
	if i == 1 then Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 8) end
	optBtn.MouseEnter:Connect(function() TweenService:Create(optBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(40, 40, 40)}):Play() end)
	optBtn.MouseLeave:Connect(function() TweenService:Create(optBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(22, 22, 22)}):Play() end)
	optBtn.MouseButton1Click:Connect(function()
		clickSound:Play()
		PVP.selectedFood = foodName
		ddBtn.Text = PVP.selectedFood .. "  ▾"
		ddList.Visible = false
		PVP.dropdownOpen = false
	end)
end

ddBtn.MouseButton1Click:Connect(function()
	clickSound:Play()
	PVP.dropdownOpen = not PVP.dropdownOpen
	ddList.Visible = PVP.dropdownOpen
	ddBtn.Text = PVP.selectedFood .. (PVP.dropdownOpen and "  ▴" or "  ▾")
end)

-- =====================
-- FARM SECTION
-- =====================

local addPosBtn = makeTapButton(farmSection, "Add Pos", "primary")
local startSwitch, setStart = makeToggleSwitch(farmSection, "Start Pos")
local hideSwitch, setHide = makeToggleSwitch(farmSection, "Hide Pos")
local resetBtn = makeTapButton(farmSection, "Reset", "secondary")

-- =====================
-- ESP SECTION
-- =====================

local espNameSwitch, setEspName = makeToggleSwitch(espSection, "Player Name")
local espHighlightSwitch, setEspHighlight = makeToggleSwitch(espSection, "Player Highlight")
local espHealthSwitch, setEspHealth = makeToggleSwitch(espSection, "Player Health")
local espDistSwitch, setEspDist = makeToggleSwitch(espSection, "Distance")

-- =====================
-- MISC SECTION
-- =====================

local antiAfkSwitch, setAntiAfk = makeToggleSwitch(miscSection, "Anti AFK")
local rainbowSwitch, setRainbow = makeToggleSwitch(miscSection, "Rainbow Character")
local fullbrightSwitch, setFullbright = makeToggleSwitch(miscSection, "Fullbright")

-- Show Info by default
sections[1].container.Visible = true
sections[1].btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sections[1].btn.TextColor3 = Color3.fromRGB(10, 10, 10)

-- =====================
-- HEADER DRAG
-- =====================

local headerDragging = false
local headerDragStart, frameDragStart

header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		headerDragging = true
		headerDragStart = input.Position
		frameDragStart = frame.Position
	end
end)

header.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		headerDragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if headerDragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement or
			input.UserInputType == Enum.UserInputType.Touch
		) then
		local delta = input.Position - headerDragStart
		frame.Position = UDim2.new(
			frameDragStart.X.Scale,
			frameDragStart.X.Offset + delta.X,
			frameDragStart.Y.Scale,
			frameDragStart.Y.Offset + delta.Y
		)
	end
end)

-- =====================
-- TOGGLE BUTTON DRAG + OPEN/CLOSE
-- =====================

local toggleDragging = false
local toggleDragStart, toggleStartPos
local toggleDragMoved = false

toggleBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		toggleDragging = true
		toggleDragMoved = false
		toggleDragStart = input.Position
		toggleStartPos = toggleBtn.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if toggleDragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement or
			input.UserInputType == Enum.UserInputType.Touch
		) then
		local delta = input.Position - toggleDragStart
		if delta.Magnitude > 5 then toggleDragMoved = true end
		toggleBtn.Position = UDim2.new(
			toggleStartPos.X.Scale,
			toggleStartPos.X.Offset + delta.X,
			toggleStartPos.Y.Scale,
			toggleStartPos.Y.Offset + delta.Y
		)
	end
end)

local function openPanel()
	openSound:Play()
	toggleBtn.Visible = false
	frame.Size = UDim2.new(0, 0, 0, 0)
	frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame.Visible = true
	TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, PANEL_W, 0, PANEL_H),
		Position = UDim2.new(0.5, -PANEL_W/2, 0.5, -PANEL_H/2)
	}):Play()
end

local function closePanel()
	clickSound:Play()
	local tween = TweenService:Create(frame, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 0, 0, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0)
	})
	tween:Play()
	tween.Completed:Connect(function()
		frame.Visible = false
		frame.Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
		frame.Position = UDim2.new(0.5, -PANEL_W/2, 0.5, -PANEL_H/2)
		Misc.isMinimized = false
		body.Visible = true
		toggleBtn.Visible = true
		minBtn.Text = "-"
	end)
end

toggleBtn.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		toggleDragging = false
		if not toggleDragMoved then openPanel() end
	end
end)

closeBtn.MouseButton1Click:Connect(function() closePanel() end)

minBtn.MouseButton1Click:Connect(function()
	clickSound:Play()
	Misc.isMinimized = not Misc.isMinimized
	if Misc.isMinimized then
		body.Visible = false
		minBtn.Text = "+"
		TweenService:Create(frame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
			Size = UDim2.new(0, PANEL_W, 0, HEADER_H)
		}):Play()
	else
		minBtn.Text = "-"
		TweenService:Create(frame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
			Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
		}):Play()
		task.wait(0.2)
		body.Visible = true
	end
end)

-- =====================
-- ESP FUNCTIONS
-- =====================

local function createEsp(target)
	if target == player then return end
	local targetChar = target.Character
	if not targetChar then return end

	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 0.7
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Enabled = ESP.highlight
	highlight.Parent = targetChar

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 110, 0, 55)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 1000
	billboard.Enabled = ESP.names or ESP.health or ESP.distance
	billboard.Parent = targetChar

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0.4, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = target.Name
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Visible = ESP.names
	nameLabel.Parent = billboard

	local healthLabel = Instance.new("TextLabel")
	healthLabel.Size = UDim2.new(1, 0, 0.3, 0)
	healthLabel.Position = UDim2.new(0, 0, 0.4, 0)
	healthLabel.BackgroundTransparency = 1
	healthLabel.TextScaled = true
	healthLabel.Font = Enum.Font.Gotham
	healthLabel.Visible = ESP.health
	healthLabel.Parent = billboard

	local distLabel = Instance.new("TextLabel")
	distLabel.Size = UDim2.new(1, 0, 0.3, 0)
	distLabel.Position = UDim2.new(0, 0, 0.7, 0)
	distLabel.BackgroundTransparency = 1
	distLabel.TextScaled = true
	distLabel.Font = Enum.Font.Gotham
	distLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	distLabel.Visible = ESP.distance
	distLabel.Parent = billboard

	local healthConn = RunService.Heartbeat:Connect(function()
		local char = target.Character
		if not char then return end
		local hum = char:FindFirstChild("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		local myRoot = character:FindFirstChild("HumanoidRootPart")
		if hum then
			local hp = math.floor(hum.Health)
			local ratio = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
			healthLabel.Text = tostring(hp)
			healthLabel.TextColor3 = Color3.fromRGB(math.floor(255*(1-ratio)), math.floor(255*ratio), 0)
			highlight.FillColor = Color3.fromRGB(math.floor(255*(1-ratio)), math.floor(255*ratio), 0)
			highlight.OutlineColor = Color3.fromRGB(math.floor(255*(1-ratio)), math.floor(255*ratio), 0)
		end
		if root and myRoot then
			distLabel.Text = tostring(math.floor((root.Position - myRoot.Position).Magnitude)) .. "m"
		end
	end)

	ESP.objects[target.Name] = {
		highlight = highlight, billboard = billboard,
		nameLabel = nameLabel, healthLabel = healthLabel,
		distLabel = distLabel, conn = healthConn
	}
end

local function removeEsp(targetName)
	local obj = ESP.objects[targetName]
	if obj then
		if obj.highlight and obj.highlight.Parent then obj.highlight:Destroy() end
		if obj.billboard and obj.billboard.Parent then obj.billboard:Destroy() end
		if obj.conn then obj.conn:Disconnect() end
		ESP.objects[targetName] = nil
	end
end

local function refreshAllEsp()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local obj = ESP.objects[p.Name]
			if obj then
				obj.billboard.Enabled = ESP.names or ESP.health or ESP.distance
				obj.nameLabel.Visible = ESP.names
				obj.healthLabel.Visible = ESP.health
				obj.distLabel.Visible = ESP.distance
				obj.highlight.Enabled = ESP.highlight
			else
				if ESP.names or ESP.highlight or ESP.health or ESP.distance then
					createEsp(p)
				end
			end
		end
	end
end

Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function()
		task.wait(0.5)
		if ESP.names or ESP.highlight or ESP.health or ESP.distance then createEsp(p) end
	end)
end)

Players.PlayerRemoving:Connect(function(p) removeEsp(p.Name) end)

-- =====================
-- FARM FUNCTIONS
-- =====================

local function createMarker(position, index)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(2, 2, 2)
	part.Position = position
	part.Anchored = true
	part.CanCollide = false
	part.BrickColor = BrickColor.new("White")
	part.Material = Enum.Material.Neon
	part.Transparency = Farm.hidden and 1 or 0
	part.Parent = workspace

	local billboard = Instance.new("BillboardGui", part)
	billboard.Size = UDim2.new(0, 50, 0, 50)
	billboard.AlwaysOnTop = true
	billboard.Enabled = not Farm.hidden

	local txt = Instance.new("TextLabel", billboard)
	txt.Size = UDim2.new(1, 0, 1, 0)
	txt.Text = tostring(index)
	txt.TextColor3 = Color3.new(1, 1, 1)
	txt.BackgroundTransparency = 1
	txt.TextScaled = true
	txt.Font = Enum.Font.GothamBold

	return part
end

local function stopPatrol()
	if Farm.patrolThread then task.cancel(Farm.patrolThread); Farm.patrolThread = nil end
	Farm.isActive = false
	setStart(false)
end

local function startPatrol()
	Farm.patrolThread = task.spawn(function()
		local i = 1
		while Farm.isActive do
			if #Farm.points == 0 then break end
			local target = Farm.points[i]
			local rootPart = character:WaitForChild("HumanoidRootPart")
			local startPosition = rootPart.Position
			local steps = math.max(1, math.floor((startPosition - target).Magnitude / 0.8))
			for s = 1, steps do
				if not Farm.isActive then break end
				rootPart.CFrame = CFrame.new(startPosition:Lerp(target, s / steps))
				task.wait(0.05)
			end
			rootPart.CFrame = CFrame.new(target)
			task.wait(4)
			i = i + 1
			if i > #Farm.points then i = 1 end
		end
	end)
end

-- =====================
-- MISC FUNCTIONS
-- =====================

local function stopAntiAfk()
	Misc.antiAfking = false
	if Misc.antiAfkThread then task.cancel(Misc.antiAfkThread); Misc.antiAfkThread = nil end
	setAntiAfk(false)
end

local function startAntiAfk()
	Misc.antiAfkThread = task.spawn(function()
		while Misc.antiAfking do player:Move(Vector3.new(0, 0, 0)); task.wait(60) end
	end)
end

local function stopRainbow()
	Misc.rainbowOn = false
	if Misc.rainbowThread then task.cancel(Misc.rainbowThread); Misc.rainbowThread = nil end
	setRainbow(false)
	if character then
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.BrickColor = BrickColor.new("Medium stone grey")
			end
		end
	end
end

local function startRainbow()
	Misc.rainbowThread = task.spawn(function()
		local hue = 0
		while Misc.rainbowOn do
			hue = (hue + 0.01) % 1
			local color = Color3.fromHSV(hue, 1, 1)
			if character then
				for _, part in ipairs(character:GetDescendants()) do
					if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
						part.Color = color
					end
				end
			end
			task.wait(0.05)
		end
	end)
end

-- =====================
-- MOVE FUNCTIONS
-- =====================

local function stopNoclip()
	Move.noclipOn = false
	if Move.noclipConn then Move.noclipConn:Disconnect(); Move.noclipConn = nil end
	setNoclip(false)
	if character then
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = true end
		end
	end
end

local function startNoclip()
	Move.noclipConn = RunService.Stepped:Connect(function()
		if not Move.noclipOn then return end
		if character then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = false end
			end
		end
	end)
end

local function stopFly()
	Move.flyOn = false
	if Move.flyThread then task.cancel(Move.flyThread); Move.flyThread = nil end
	setFly(false)
	if character then
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if rootPart then
			local bg = rootPart:FindFirstChild("FlyBodyGyro")
			local bv = rootPart:FindFirstChild("FlyBodyVelocity")
			if bg then bg:Destroy() end
			if bv then bv:Destroy() end
		end
		humanoid.PlatformStand = false
	end
end

local function startFly()
	local rootPart = character:WaitForChild("HumanoidRootPart")
	humanoid.PlatformStand = true

	local bg = Instance.new("BodyGyro")
	bg.Name = "FlyBodyGyro"
	bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	bg.CFrame = rootPart.CFrame
	bg.Parent = rootPart

	local bv = Instance.new("BodyVelocity")
	bv.Name = "FlyBodyVelocity"
	bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	bv.Velocity = Vector3.zero
	bv.Parent = rootPart

	Move.flyThread = task.spawn(function()
		while Move.flyOn do
			local cam = workspace.CurrentCamera
			local moveDir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end
			bv.Velocity = moveDir.Magnitude > 0 and moveDir.Unit * Move.flySpeed or Vector3.zero
			bg.CFrame = cam.CFrame
			task.wait()
		end
	end)
end

local function stopInfiniteJump()
	Move.infiniteJumpOn = false
	if Move.infiniteJumpConn then Move.infiniteJumpConn:Disconnect(); Move.infiniteJumpConn = nil end
	setInfiniteJump(false)
end

local function startInfiniteJump()
	Move.infiniteJumpConn = UserInputService.JumpRequest:Connect(function()
		if Move.infiniteJumpOn and humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
	end)
end

-- =====================
-- PVP FUNCTIONS
-- =====================

local function stopAutoHeal()
	PVP.healOn = false
	if PVP.healConn then PVP.healConn:Disconnect(); PVP.healConn = nil end
	setAutoHeal(false)
end

local function startAutoHeal()
	PVP.healConn = RunService.Heartbeat:Connect(function()
		if not PVP.healOn then return end
		local hum = character and character:FindFirstChild("Humanoid")
		if not hum or hum.Health <= 0 then return end
		-- only fire when HP is below threshold
		if (hum.Health / hum.MaxHealth) >= (getThresholdVal() / 100) then return end
		-- 38.6 CPS
		local now = tick()
		if (now - PVP.lastHealTime) < (1/38.6) then return end
		PVP.lastHealTime = now
		-- fire through the game's own eat system
		local ok, ev = pcall(function()
			return RepStorage.Events.UseBagItem
		end)
		if ok and ev then ev:FireServer(PVP.selectedFood) end
	end)
end

local function stopAutoEat()
	PVP.eatOn = false
	if PVP.eatConn then PVP.eatConn:Disconnect(); PVP.eatConn = nil end
	setAutoEat(false)
end

local function startAutoEat()
	PVP.eatConn = RunService.Heartbeat:Connect(function()
		if not PVP.eatOn then return end
		-- 38.6 CPS
		local now = tick()
		if (now - PVP.lastEatTime) < (1/38.6) then return end
		local hum = character and character:FindFirstChild("Humanoid")
		if not hum or hum.Health <= 0 then return end
		-- fire through the game's own eat system
		local ok, ev = pcall(function()
			return RepStorage.Events.UseBagItem
		end)
		if ok and ev then
			ev:FireServer(PVP.selectedFood)
			PVP.lastEatTime = now
		end
	end)
end

local function stopKillAura()
	PVP.auraOn = false
	if PVP.auraConn then PVP.auraConn:Disconnect(); PVP.auraConn = nil end
	setKillAura(false)
end

local function startKillAura()
	local ok, swingEvent = pcall(function()
		return RepStorage.Events.SwingTool
	end)
	if not ok or not swingEvent then stopKillAura(); return end

	-- use RelativeTime just like the game client does
	local relTime = RepStorage:FindFirstChild("RelativeTime")
	local lastAuraSwing = 0

	PVP.auraConn = RunService.Heartbeat:Connect(function()
		if not PVP.auraOn then return end

		local root = character and character:FindFirstChild("HumanoidRootPart")
		local hum = character and character:FindFirstChild("Humanoid")
		if not root or not hum or hum.Health <= 0 then return end

		-- need a tool equipped, get it from character
		local equippedTool = nil
		for _, v in ipairs(character:GetChildren()) do
			if v:IsA("Tool") or (v:IsA("Model") and v:FindFirstChild("Handle")) then
				equippedTool = v
				break
			end
		end
		if not equippedTool then return end

		-- respect swing speed using RelativeTime like the real client
		local now = relTime and relTime.Value or tick()
		if (now - lastAuraSwing) < (1/3) then return end -- default swing speed
		lastAuraSwing = now

		local range = getAuraRange()
		local closest, closestDist = nil, math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			if p == player then continue end
			local c = p.Character; if not c then continue end
			local r = c:FindFirstChild("HumanoidRootPart")
			local h = c:FindFirstChild("Humanoid")
			if not r or not h or h.Health <= 0 then continue end
			if player.Team and p.Team and player.Team == p.Team then continue end
			local d = (root.Position - r.Position).Magnitude
			if d < closestDist then closestDist = d; closest = p end
		end
		if not closest or closestDist > range then return end

		local tChar = closest.Character; if not tChar then return end
		local parts = {}
		for _, p in ipairs(tChar:GetDescendants()) do
			if p:IsA("BasePart") then table.insert(parts, p) end
		end
		if #parts == 0 then return end

		swingEvent:FireServer(now, parts)
	end)
end

-- =====================
-- BUTTON LOGIC
-- =====================

wsSwitch.MouseButton1Click:Connect(function()
	Move.walkspeedOn = not Move.walkspeedOn
	setWs(Move.walkspeedOn)
	humanoid.WalkSpeed = Move.walkspeedOn and getWsVal() or 16
end)

jpSwitch.MouseButton1Click:Connect(function()
	Move.jumpPowerOn = not Move.jumpPowerOn
	setJp(Move.jumpPowerOn)
	humanoid.JumpPower = Move.jumpPowerOn and getJpVal() or 50
end)

hhSwitch.MouseButton1Click:Connect(function()
	Move.hipHeightOn = not Move.hipHeightOn
	setHh(Move.hipHeightOn)
	humanoid.HipHeight = Move.hipHeightOn and getHhVal() or 2
end)

infiniteJumpSwitch.MouseButton1Click:Connect(function()
	Move.infiniteJumpOn = not Move.infiniteJumpOn
	setInfiniteJump(Move.infiniteJumpOn)
	if Move.infiniteJumpOn then startInfiniteJump() else stopInfiniteJump() end
end)

noclipSwitch.MouseButton1Click:Connect(function()
	Move.noclipOn = not Move.noclipOn
	setNoclip(Move.noclipOn)
	if Move.noclipOn then startNoclip() else stopNoclip() end
end)

flySwitch.MouseButton1Click:Connect(function()
	Move.flyOn = not Move.flyOn
	setFly(Move.flyOn)
	if Move.flyOn then startFly() else stopFly() end
end)

autoHealSwitch.MouseButton1Click:Connect(function()
	PVP.healOn = not PVP.healOn
	setAutoHeal(PVP.healOn)
	if PVP.healOn then startAutoHeal() else stopAutoHeal() end
end)

autoEatSwitch.MouseButton1Click:Connect(function()
	PVP.eatOn = not PVP.eatOn
	setAutoEat(PVP.eatOn)
	if PVP.eatOn then startAutoEat() else stopAutoEat() end
end)

killAuraSwitch.MouseButton1Click:Connect(function()
	PVP.auraOn = not PVP.auraOn
	setKillAura(PVP.auraOn)
	if PVP.auraOn then startKillAura() else stopKillAura() end
end)

addPosBtn.MouseButton1Click:Connect(function()
	if #Farm.points >= Farm.MAX_POINTS then return end
	local position = character.HumanoidRootPart.Position
	table.insert(Farm.points, position)
	table.insert(Farm.markers, createMarker(position, #Farm.points))
end)

startSwitch.MouseButton1Click:Connect(function()
	if not Farm.isActive and #Farm.points < 1 then return end
	Farm.isActive = not Farm.isActive
	setStart(Farm.isActive)
	if Farm.isActive then startPatrol() else stopPatrol() end
end)

hideSwitch.MouseButton1Click:Connect(function()
	Farm.hidden = not Farm.hidden
	setHide(Farm.hidden)
	for _, m in ipairs(Farm.markers) do
		m.Transparency = Farm.hidden and 1 or 0
		local bb = m:FindFirstChildOfClass("BillboardGui")
		if bb then bb.Enabled = not Farm.hidden end
	end
end)

resetBtn.MouseButton1Click:Connect(function()
	stopPatrol()
	Farm.points = {}
	for _, m in ipairs(Farm.markers) do m:Destroy() end
	Farm.markers = {}
	Farm.hidden = false
	setHide(false)
end)

espNameSwitch.MouseButton1Click:Connect(function()
	ESP.names = not ESP.names
	setEspName(ESP.names)
	refreshAllEsp()
end)

espHighlightSwitch.MouseButton1Click:Connect(function()
	ESP.highlight = not ESP.highlight
	setEspHighlight(ESP.highlight)
	refreshAllEsp()
end)

espHealthSwitch.MouseButton1Click:Connect(function()
	ESP.health = not ESP.health
	setEspHealth(ESP.health)
	refreshAllEsp()
end)

espDistSwitch.MouseButton1Click:Connect(function()
	ESP.distance = not ESP.distance
	setEspDist(ESP.distance)
	refreshAllEsp()
end)

antiAfkSwitch.MouseButton1Click:Connect(function()
	Misc.antiAfking = not Misc.antiAfking
	setAntiAfk(Misc.antiAfking)
	if Misc.antiAfking then startAntiAfk() else stopAntiAfk() end
end)

rainbowSwitch.MouseButton1Click:Connect(function()
	Misc.rainbowOn = not Misc.rainbowOn
	setRainbow(Misc.rainbowOn)
	if Misc.rainbowOn then startRainbow() else stopRainbow() end
end)

fullbrightSwitch.MouseButton1Click:Connect(function()
	Misc.fullbrightOn = not Misc.fullbrightOn
	setFullbright(Misc.fullbrightOn)
	if Misc.fullbrightOn then
		Lighting.Brightness = 2
		Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
	else
		Lighting.Brightness = Misc.origBrightness
		Lighting.Ambient = Misc.origAmbient
		Lighting.OutdoorAmbient = Misc.origOutdoor
	end
end)

-- =====================
-- RESPAWN
-- =====================
player.CharacterAdded:Connect(function(newChar)
	character = newChar
	humanoid = newChar:WaitForChild("Humanoid")
	stopPatrol()
	stopAntiAfk()
	stopAutoHeal()
	stopAutoEat()
	stopKillAura()
	Move.walkspeedOn = false
	Move.jumpPowerOn = false
	Move.hipHeightOn = false
	setWs(false)
	setJp(false)
	setHh(false)
	stopNoclip()
	stopFly()
	stopInfiniteJump()
	if Misc.rainbowOn then
		task.wait(0.5)
		startRainbow()
	end
end)