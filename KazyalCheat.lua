-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 1/5
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local oldGui = CoreGui:FindFirstChild("KazyalCheatGui")
if oldGui then
	oldGui:Destroy()
end

local State = {
	AimLock = false,
	ShowFov = true,
	FovRadius = 160,
	MaxFovRadius = 900,
	Smoothness = 0.22,
	TeamCheck = false,
	HitboxExpand = false,
	HitboxSize = 6,

	AutoJump = false,
	NoJumpDelay = true,
	SpeedHack = false,
	WalkSpeed = 24,
	JumpPower = 55,

	PurpleEsp = true,
	Tracers = false,

	AntiAfk = true,
	MenuVisible = true,
}

LocalPlayer.Idled:Connect(function()
	if State.AntiAfk then
		local VirtualUser = game:GetService("VirtualUser")
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end
end)
-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 2/5
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KazyalCheatGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local okGui = pcall(function()
	ScreenGui.Parent = CoreGui
end)
if not okGui then
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local FovGui = Instance.new("Frame")
FovGui.Name = "KazyalFovCircle"
FovGui.AnchorPoint = Vector2.new(0.5, 0.5)
FovGui.BackgroundTransparency = 1
FovGui.Size = UDim2.fromOffset(State.FovRadius * 2, State.FovRadius * 2)
FovGui.Position = UDim2.fromScale(0.5, 0.5)
FovGui.Visible = State.ShowFov
FovGui.Parent = ScreenGui

local FovCorner = Instance.new("UICorner")
FovCorner.CornerRadius = UDim.new(1, 0)
FovCorner.Parent = FovGui

local FovStroke = Instance.new("UIStroke")
FovStroke.Color = Color3.fromRGB(168, 85, 247)
FovStroke.Thickness = 2
FovStroke.Transparency = 0.15
FovStroke.Parent = FovGui

local Highlights = {}
local TracerLines = {}

local function getDrawingTracer(player)
	if not Drawing then return nil end
	if not TracerLines[player] then
		local line = Drawing.new("Line")
		line.Visible = false
		line.Color = Color3.fromRGB(175, 95, 255)
		line.Thickness = 1.6
		line.Transparency = 0.85
		TracerLines[player] = line
	end
	return TracerLines[player]
end

local function clearPlayerVisuals(player)
	if Highlights[player] then
		Highlights[player]:Destroy()
		Highlights[player] = nil
	end
	if TracerLines[player] then
		pcall(function()
			TracerLines[player]:Remove()
		end)
		TracerLines[player] = nil
	end
end

local function updatePurpleEsp(player)
	if player == LocalPlayer then return end
	local char = player.Character
	if not char then
		if Highlights[player] then
			Highlights[player].Enabled = false
		end
		return
	end

	local hl = Highlights[player]
	if not hl or hl.Parent ~= char then
		if hl then hl:Destroy() end
		hl = Instance.new("Highlight")
		hl.Name = "KazyalPurpleESP"
		hl.Adornee = char
		hl.FillColor = Color3.fromRGB(147, 51, 234)
		hl.OutlineColor = Color3.fromRGB(216, 180, 254)
		hl.FillTransparency = 0.42
		hl.OutlineTransparency = 0.05
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = char
		Highlights[player] = hl
	end
	hl.Enabled = State.PurpleEsp
end

Players.PlayerRemoving:Connect(clearPlayerVisuals)

local function getClosestTargetInFov()
	local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
	local bestPlayer = nil
	local bestDist = State.FovRadius

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			if State.TeamCheck and LocalPlayer.Team and player.Team == LocalPlayer.Team then
				continue
			end
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
			if hum and hum.Health > 0 and root then
				local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
				if onScreen and screenPos.Z > 0 then
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if dist <= bestDist then
						bestDist = dist
						bestPlayer = player
					end
				end
			end
		end
	end

	return bestPlayer
end
-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 3/5
local MainHolder = Instance.new("Frame")
MainHolder.Name = "MainHolder"
MainHolder.Size = UDim2.fromOffset(780, 380)
MainHolder.Position = UDim2.new(0.5, -390, 0.5, -190)
MainHolder.BackgroundTransparency = 1
MainHolder.Parent = ScreenGui

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 30)
TopBar.Position = UDim2.fromOffset(0, -34)
TopBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainHolder

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 6)
TopCorner.Parent = TopBar

local TopTitle = Instance.new("TextLabel")
TopTitle.Size = UDim2.new(1, -90, 1, 0)
TopTitle.Position = UDim2.fromOffset(10, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Font = Enum.Font.GothamBold
TopTitle.TextSize = 13
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.TextColor3 = Color3.fromRGB(216, 180, 254)
TopTitle.Text = "KAZYALCHEAT  |  VARO PVP"
TopTitle.Parent = TopBar

local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.fromOffset(74, 22)
HideBtn.Position = UDim2.new(1, -80, 0.5, -11)
HideBtn.BackgroundColor3 = Color3.fromRGB(126, 34, 206)
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 11
HideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HideBtn.Text = "Скрыть"
HideBtn.Parent = TopBar

local HideCorner = Instance.new("UICorner")
HideCorner.CornerRadius = UDim.new(0, 5)
HideCorner.Parent = HideBtn

local ReopenBtn = Instance.new("TextButton")
ReopenBtn.Name = "ReopenKazyal"
ReopenBtn.Size = UDim2.fromOffset(116, 32)
ReopenBtn.Position = UDim2.new(0, 14, 0.5, -16)
ReopenBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
ReopenBtn.Font = Enum.Font.GothamBold
ReopenBtn.TextSize = 12
ReopenBtn.TextColor3 = Color3.fromRGB(216, 180, 254)
ReopenBtn.Text = "KazyalCheat"
ReopenBtn.Visible = false
ReopenBtn.Parent = ScreenGui

local ReopenCorner = Instance.new("UICorner")
ReopenCorner.CornerRadius = UDim.new(0, 8)
ReopenCorner.Parent = ReopenBtn

local ReopenStroke = Instance.new("UIStroke")
ReopenStroke.Color = Color3.fromRGB(147, 51, 234)
ReopenStroke.Thickness = 1.5
ReopenStroke.Parent = ReopenBtn

local function setMenuVisible(vis)
	State.MenuVisible = vis
	MainHolder.Visible = vis
	ReopenBtn.Visible = not vis
end

HideBtn.MouseButton1Click:Connect(function()
	setMenuVisible(false)
end)

ReopenBtn.MouseButton1Click:Connect(function()
	setMenuVisible(true)
end)

do
	local dragging = false
	local dragInput, dragStart, startPos

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainHolder.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			MainHolder.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end
-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 4/5
local ColumnsRow = Instance.new("Frame")
ColumnsRow.Size = UDim2.fromScale(1, 1)
ColumnsRow.BackgroundTransparency = 1
ColumnsRow.Parent = MainHolder

local RowLayout = Instance.new("UIListLayout")
RowLayout.FillDirection = Enum.FillDirection.Horizontal
RowLayout.Padding = UDim.new(0, 10)
RowLayout.Parent = ColumnsRow

local function createColumn(titleText)
	local col = Instance.new("Frame")
	col.Size = UDim2.fromOffset(186, 360)
	col.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
	col.BorderSizePixel = 0
	col.Parent = ColumnsRow

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = col

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(60, 45, 80)
	stroke.Thickness = 1
	stroke.Parent = col

	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, 32)
	header.BackgroundColor3 = Color3.fromRGB(32, 26, 42)
	header.BorderSizePixel = 0
	header.Font = Enum.Font.GothamBold
	header.TextSize = 13
	header.TextColor3 = Color3.fromRGB(233, 213, 255)
	header.Text = titleText
	header.Parent = col

	local hCorner = Instance.new("UICorner")
	hCorner.CornerRadius = UDim.new(0, 6)
	hCorner.Parent = header

	local list = Instance.new("Frame")
	list.Size = UDim2.new(1, 0, 1, -36)
	list.Position = UDim2.fromOffset(0, 36)
	list.BackgroundTransparency = 1
	list.Parent = col

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = list

	local collapsed = false
	header.MouseButton1Click:Connect(function()
		collapsed = not collapsed
		list.Visible = not collapsed
		col.Size = collapsed and UDim2.fromOffset(186, 32) or UDim2.fromOffset(186, 360)
	end)

	return list
end

local function addToggle(parent, labelText, initialValue, onChanged)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -10, 0, 26)
	btn.BackgroundTransparency = 1
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Parent = parent

	local active = initialValue
	local function refreshVisual()
		btn.Text = (active and "●  " or "○  ") .. labelText
		btn.TextColor3 = active and Color3.fromRGB(216, 180, 254) or Color3.fromRGB(175, 175, 190)
	end
	refreshVisual()

	btn.MouseButton1Click:Connect(function()
		active = not active
		refreshVisual()
		if onChanged then
			onChanged(active)
		end
	end)
end

local function addSlider(parent, labelText, minVal, maxVal, initialVal, formatSuffix, onChanged)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, -10, 0, 36)
	wrap.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
	wrap.BorderSizePixel = 0
	wrap.Parent = parent

	local wCorner = Instance.new("UICorner")
	wCorner.CornerRadius = UDim.new(0, 5)
	wCorner.Parent = wrap

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -8, 0, 16)
	title.Position = UDim2.fromOffset(6, 2)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 11
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(210, 210, 225)
	title.Parent = wrap

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -12, 0, 6)
	track.Position = UDim2.fromOffset(6, 23)
	track.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
	track.BorderSizePixel = 0
	track.Parent = wrap

	local tCorner = Instance.new("UICorner")
	tCorner.CornerRadius = UDim.new(1, 0)
	tCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fCorner = Instance.new("UICorner")
	fCorner.CornerRadius = UDim.new(1, 0)
	fCorner.Parent = fill

	local current = initialVal
	local function setValue(val)
		current = math.clamp(math.floor(val + 0.5), minVal, maxVal)
		local ratio = (current - minVal) / math.max(1, (maxVal - minVal))
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		title.Text = string.format("%s: %d%s", labelText, current, formatSuffix or "")
		if onChanged then
			onChanged(current)
		end
	end
	setValue(initialVal)

	local sliding = false
	local function updateFromInput(input)
		local relX = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		setValue(minVal + relX * (maxVal - minVal))
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromInput(input)
		end
	end)

	track.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input)
		end
	end)
end

local combatCol = createColumn("Combat")
local movementCol = createColumn("Movement")
local visualsCol = createColumn("Visuals")
local playerCol = createColumn("Player")

addToggle(combatCol, "Target Lock (Слежка)", State.AimLock, function(v)
	State.AimLock = v
end)

addToggle(combatCol, "FOV Circle (Круг)", State.ShowFov, function(v)
	State.ShowFov = v
	FovGui.Visible = v
end)

addSlider(combatCol, "Размер круга", 40, State.MaxFovRadius, State.FovRadius, "px", function(v)
	State.FovRadius = v
	FovGui.Size = UDim2.fromOffset(v * 2, v * 2)
end)

addSlider(combatCol, "Плавность слежки", 5, 100, math.floor(State.Smoothness * 100), "%", function(v)
	State.Smoothness = v / 100
end)

addToggle(combatCol, "Hitbox Expand", State.HitboxExpand, function(v)
	State.HitboxExpand = v
end)

addSlider(combatCol, "Размер Hitbox", 2, 16, State.HitboxSize, "", function(v)
	State.HitboxSize = v
end)

addToggle(combatCol, "Team Check", State.TeamCheck, function(v)
	State.TeamCheck = v
end)

addToggle(movementCol, "Auto Jump", State.AutoJump, function(v)
	State.AutoJump = v
end)

addToggle(movementCol, "No Jump Delay", State.NoJumpDelay, function(v)
	State.NoJumpDelay = v
end)

addToggle(movementCol, "Speed / Jump Boost", State.SpeedHack, function(v)
	State.SpeedHack = v
end)

addSlider(movementCol, "WalkSpeed", 16, 65, State.WalkSpeed, "", function(v)
	State.WalkSpeed = v
end)

addSlider(movementCol, "JumpPower", 40, 120, State.JumpPower, "", function(v)
	State.JumpPower = v
end)

addToggle(visualsCol, "Purple ESP", State.PurpleEsp, function(v)
	State.PurpleEsp = v
end)

addToggle(visualsCol, "Tracers", State.Tracers, function(v)
	State.Tracers = v
end)

addToggle(playerCol, "Anti AFK", State.AntiAfk, function(v)
	State.AntiAfk = v
end)
-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 5/5
RunService.RenderStepped:Connect(function()
	local maxScreenHalf = math.max(Camera.ViewportSize.X, Camera.ViewportSize.Y) * 0.65
	if math.abs(State.MaxFovRadius - maxScreenHalf) > 20 then
		State.MaxFovRadius = math.floor(maxScreenHalf)
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			updatePurpleEsp(player)

			local tracer = getDrawingTracer(player)
			if tracer then
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if State.Tracers and root and hum and hum.Health > 0 then
					local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
					if onScreen and pos.Z > 0 then
						tracer.From = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y)
						tracer.To = Vector2.new(pos.X, pos.Y)
						tracer.Visible = true
					else
						tracer.Visible = false
					end
				else
					tracer.Visible = false
				end
			end
		end
	end

	if State.AimLock then
		local target = getClosestTargetInFov()
		local tChar = target and target.Character
		local tRoot = tChar and (tChar:FindFirstChild("Head") or tChar:FindFirstChild("HumanoidRootPart"))
		if tRoot then
			local desiredCFrame = CFrame.lookAt(Camera.CFrame.Position, tRoot.Position)
			Camera.CFrame = Camera.CFrame:Lerp(desiredCFrame, math.clamp(State.Smoothness, 0.05, 1))
		end
	end

	local lChar = LocalPlayer.Character
	local lHum = lChar and lChar:FindFirstChildOfClass("Humanoid")
	if lHum and lHum.Health > 0 then
		if State.NoJumpDelay then
			lHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end

		if State.SpeedHack then
			lHum.WalkSpeed = State.WalkSpeed
			lHum.UseJumpPower = true
			lHum.JumpPower = State.JumpPower
		end

		if State.AutoJump and lHum.FloorMaterial ~= Enum.Material.Air then
			lHum.Jump = true
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				if State.HitboxExpand then
					root.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
					root.Transparency = 0.75
					root.Color = Color3.fromRGB(168, 85, 247)
					root.Material = Enum.Material.Neon
					root.CanCollide = false
				else
					root.Size = Vector3.new(2, 2, 1)
					root.Transparency = 1
					root.Material = Enum.Material.Plastic
				end
			end
		end
	end
end)
