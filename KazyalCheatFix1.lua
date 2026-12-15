-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 1/5
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

local oldGui = CoreGui:FindFirstChild("KazyalCheatGui")
if oldGui then
	oldGui:Destroy()
end

pcall(function()
	RunService:UnbindFromRenderStep("KazyalCheatCameraLock")
end)

local State = {
	AimLock = false,
	ShowFov = true,
	FovRadius = 220,
	MaxFovRadius = 900,
	Smoothness = 0.55,
	TeamCheck = false,
	HitboxExpand = false,
	HitboxSize = 4,

	AutoJump = false,
	NoJumpDelay = false,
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
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)
-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 2/5
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KazyalCheatGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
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
local OriginalHitboxes = {}

local function clearVisualByKey(key)
	if Highlights[key] then
		pcall(function() Highlights[key]:Destroy() end)
		Highlights[key] = nil
	end
	if TracerLines[key] then
		pcall(function()
			TracerLines[key].Visible = false
			TracerLines[key]:Remove()
		end)
		TracerLines[key] = nil
	end
end

local function restoreHitboxes()
	for part, orig in pairs(OriginalHitboxes) do
		if part and part.Parent then
			pcall(function()
				part.Size = orig.Size
				part.Transparency = orig.Transparency
				part.CanCollide = orig.CanCollide
			end)
		end
		OriginalHitboxes[part] = nil
	end
end

local function getPlayerTargets()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			if not (State.TeamCheck and LocalPlayer.Team and player.Team == LocalPlayer.Team) then
				table.insert(list, { key = player.Name, player = player, model = player.Character })
			end
		end
	end
	return list
end

local function applyHighlight(key, char)
	if not char or not char.Parent then
		if Highlights[key] then
			Highlights[key].Enabled = false
		end
		return
	end

	local hl = Highlights[key]
	if not hl or not hl.Parent or hl.Adornee ~= char then
		if hl then
			pcall(function() hl:Destroy() end)
		end
		local newHl = Instance.new("Highlight")
		newHl.Name = "KazyalPurpleESP"
		newHl.Adornee = char
		newHl.FillColor = Color3.fromRGB(147, 51, 234)
		newHl.OutlineColor = Color3.fromRGB(216, 180, 254)
		newHl.FillTransparency = 0.35
		newHl.OutlineTransparency = 0.05
		newHl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		newHl.Parent = ScreenGui
		Highlights[key] = newHl
		hl = newHl
	end
	hl.Enabled = State.PurpleEsp
end

local function updateHitboxes(targets)
	if not State.HitboxExpand then
		if next(OriginalHitboxes) ~= nil then
			restoreHitboxes()
		end
		return
	end

	local activeRoots = {}
	for _, item in ipairs(targets) do
		local char = item.model
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
		if root and root:IsA("BasePart") and (not hum or hum.Health > 0) then
			activeRoots[root] = true
			if not OriginalHitboxes[root] then
				OriginalHitboxes[root] = {
					Size = root.Size,
					Transparency = root.Transparency,
					CanCollide = root.CanCollide,
				}
			end
			pcall(function()
				root.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
				root.Transparency = 0.75
				root.CanCollide = false
			end)
		end
	end

	for part, orig in pairs(OriginalHitboxes) do
		if not activeRoots[part] then
			if part and part.Parent then
				pcall(function()
					part.Size = orig.Size
					part.Transparency = orig.Transparency
					part.CanCollide = orig.CanCollide
				end)
			end
			OriginalHitboxes[part] = nil
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	clearVisualByKey(player.Name)
end)

task.spawn(function()
	while ScreenGui.Parent do
		local activeKeys = {}
		local targets = getPlayerTargets()
		for _, item in ipairs(targets) do
			activeKeys[item.key] = true
			pcall(applyHighlight, item.key, item.model)
		end
		pcall(updateHitboxes, targets)
		for k in pairs(Highlights) do
			if not activeKeys[k] then
				clearVisualByKey(k)
			end
		end
		for k in pairs(TracerLines) do
			if not activeKeys[k] then
				clearVisualByKey(k)
			end
		end
		task.wait(0.2)
	end
end)

local function getAimPart(char)
	if not char then return nil end
	return char:FindFirstChild("Head")
		or char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function getClosestTargetInFov(cam)
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPart = nil
	local bestDist = State.FovRadius

	for _, item in ipairs(getPlayerTargets()) do
		local char = item.model
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local aimPart = getAimPart(char)
		if aimPart and (not hum or hum.Health > 0) then
			local screenPos, onScreen = cam:WorldToViewportPoint(aimPart.Position)
			if onScreen and screenPos.Z > 0 then
				local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
				if dist <= bestDist then
					bestDist = dist
					bestPart = aimPart
				end
			end
		end
	end

	return bestPart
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

local fovMaxUpdater = nil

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
	local currentMax = maxVal

	local function setValue(val)
		current = math.clamp(math.floor(val + 0.5), minVal, currentMax)
		local ratio = (current - minVal) / math.max(1, (currentMax - minVal))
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
		setValue(minVal + relX * (currentMax - minVal))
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

	return function(newMax)
		currentMax = math.max(minVal + 1, newMax)
		setValue(current)
	end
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

fovMaxUpdater = addSlider(combatCol, "Размер круга", 40, State.MaxFovRadius, State.FovRadius, "px", function(v)
	State.FovRadius = v
	FovGui.Size = UDim2.fromOffset(v * 2, v * 2)
end)

addSlider(combatCol, "Плавность слежки", 5, 100, math.floor(State.Smoothness * 100), "%", function(v)
	State.Smoothness = v / 100
end)

addToggle(combatCol, "Hitbox Expand", State.HitboxExpand, function(v)
	State.HitboxExpand = v
	if not v then
		restoreHitboxes()
	end
end)

addSlider(combatCol, "Размер Hitbox", 2, 12, State.HitboxSize, "", function(v)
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
	if not v then
		for k in pairs(TracerLines) do
			clearVisualByKey(k)
		end
	end
end)

addToggle(playerCol, "Anti AFK", State.AntiAfk, function(v)
	State.AntiAfk = v
end)
-- KazyalCheat | VARO PVP (Roblox Delta) — Часть 5/5
RunService:BindToRenderStep("KazyalCheatCameraLock", Enum.RenderPriority.Camera.Value + 2, function()
	pcall(function()
		local cam = workspace.CurrentCamera
		if not cam then return end

		local maxScreenHalf = math.floor(math.max(cam.ViewportSize.X, cam.ViewportSize.Y) * 0.65)
		if math.abs(State.MaxFovRadius - maxScreenHalf) > 20 then
			State.MaxFovRadius = maxScreenHalf
			if fovMaxUpdater then
				fovMaxUpdater(maxScreenHalf)
			end
		end

		if State.AimLock then
			local targetPart = getClosestTargetInFov(cam)
			if targetPart then
				local camPos = cam.CFrame.Position
				local desired = CFrame.lookAt(camPos, targetPart.Position)
				local alpha = math.clamp(State.Smoothness, 0.05, 1)
				cam.CFrame = CFrame.new(camPos, camPos + cam.CFrame.LookVector:Lerp(desired.LookVector, alpha).Unit)
			end
		end

		if State.Tracers and Drawing then
			local origin = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)
			for _, item in ipairs(getPlayerTargets()) do
				local char = item.model
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local root = getAimPart(char)
				local line = TracerLines[item.key]
				if not line then
					local ok, created = pcall(function() return Drawing.new("Line") end)
					if ok and created then
						created.Color = Color3.fromRGB(175, 95, 255)
						created.Thickness = 1.6
						created.Transparency = 0.85
						TracerLines[item.key] = created
						line = created
					end
				end
				if line then
					if root and (not hum or hum.Health > 0) then
						local pos, onScreen = cam:WorldToViewportPoint(root.Position)
						if onScreen and pos.Z > 0 then
							line.From = origin
							line.To = Vector2.new(pos.X, pos.Y)
							line.Visible = true
						else
							line.Visible = false
						end
					else
						line.Visible = false
					end
				end
			end
		elseif Drawing then
			for _, line in pairs(TracerLines) do
				pcall(function() line.Visible = false end)
			end
		end
	end)
end)

RunService.RenderStepped:Connect(function()
	pcall(function()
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
	end)
end)
