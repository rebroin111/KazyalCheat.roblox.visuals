-- KazyalCheat | Block PVP (Roblox Delta) — Часть 1/6
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer

local oldGui = CoreGui:FindFirstChild("KazyalCheatGui")
if oldGui then
	oldGui:Destroy()
end

pcall(function()
	RunService:UnbindFromRenderStep("KazyalCheatCameraLock")
end)
pcall(function()
	RunService:UnbindFromRenderStep("KazyalCheatVisualStep")
end)

local AimPartsOrder = { "Head", "Root", "Torso" }

local State = {
	AimLock = false,
	AimPartMode = "Root", -- "Head", "Root", "Torso"
	TriggerSwing = false,
	TriggerDelay = 0.14,
	ShowFov = true,
	FovRadius = 185,
	MaxFovRadius = 750,
	FovHoldMultiplier = 1.35,
	Smoothness = 0.55,
	StickyPinEnabled = false,
	ShowPinButton = true,
	TeamCheck = false,
	HitboxExpand = false,
	HitboxSize = 4,

	HitCritSoundEnabled = true, -- звонкий звук крита при ударе по противнику
	KillSoundEnabled = true, -- звук "казуал чит бустит" при убийстве
	SoundVolume = 100, -- %
	KillSoundFile = "KazyalCheat/kazyal_cheat_boost.mp3",
	KillSoundUrl = "", -- опционально прямая ссылка на .mp3/.ogg
	KillSoundId = "rbxassetid://0", -- запасной SoundId для "казуал чит бустит"
	HitCritSoundId = "rbxassetid://12222208", -- звонкий звук крита при ударе

	AutoJump = false,
	NoJumpDelay = false,
	SpeedHack = false,
	WalkSpeed = 24,
	JumpPower = 55,

	OffScreenArrows = true,
	HitMarker = true,
	Radar2D = true,
	RadarRange = 45,

	PurpleEsp = false,
	NameTags = false,
	FloorCircle = false,
	Tracers = false,
	ArrayList = true,
	TargetHud = true,
	ThreatAlert = true,
	ThreatRadius = 14,
	Crosshair = false,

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
-- KazyalCheat | Block PVP (Roblox Delta) — Часть 2/6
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
FovStroke.Thickness = 1.8
FovStroke.Transparency = 0.18
FovStroke.Parent = FovGui

local CrosshairFrame = Instance.new("Frame")
CrosshairFrame.Name = "PulseCrosshair"
CrosshairFrame.AnchorPoint = Vector2.new(0.5, 0.5)
CrosshairFrame.Position = UDim2.fromScale(0.5, 0.5)
CrosshairFrame.Size = UDim2.fromOffset(12, 12)
CrosshairFrame.BackgroundTransparency = 1
CrosshairFrame.Visible = State.Crosshair
CrosshairFrame.Parent = ScreenGui

local chStroke = Instance.new("UIStroke")
chStroke.Color = Color3.fromRGB(216, 180, 254)
chStroke.Thickness = 1.4
chStroke.Parent = CrosshairFrame

local chCorner = Instance.new("UICorner")
chCorner.CornerRadius = UDim.new(1, 0)
chCorner.Parent = CrosshairFrame

local HitMarkerFrame = Instance.new("Frame")
HitMarkerFrame.Name = "PulseHitMarker"
HitMarkerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
HitMarkerFrame.Position = UDim2.fromScale(0.5, 0.5)
HitMarkerFrame.Size = UDim2.fromOffset(22, 22)
HitMarkerFrame.BackgroundTransparency = 1
HitMarkerFrame.Visible = false
HitMarkerFrame.Parent = ScreenGui

local hmStroke = Instance.new("UIStroke")
hmStroke.Color = Color3.fromRGB(244, 114, 182)
hmStroke.Thickness = 1.8
hmStroke.Parent = HitMarkerFrame

local hmCorner = Instance.new("UICorner")
hmCorner.CornerRadius = UDim.new(1, 0)
hmCorner.Parent = HitMarkerFrame

local ArrowIndicator = Instance.new("TextLabel")
ArrowIndicator.Name = "PulseOffScreenArrow"
ArrowIndicator.AnchorPoint = Vector2.new(0.5, 0.5)
ArrowIndicator.Size = UDim2.fromOffset(24, 24)
ArrowIndicator.BackgroundColor3 = Color3.fromRGB(24, 16, 36)
ArrowIndicator.BackgroundTransparency = 0.22
ArrowIndicator.BorderSizePixel = 0
ArrowIndicator.Font = Enum.Font.GothamBold
ArrowIndicator.TextSize = 12
ArrowIndicator.TextColor3 = Color3.fromRGB(233, 213, 255)
ArrowIndicator.Text = "➤"
ArrowIndicator.Visible = false
ArrowIndicator.Parent = ScreenGui

local arCorner = Instance.new("UICorner")
arCorner.CornerRadius = UDim.new(1, 0)
arCorner.Parent = ArrowIndicator

local arStroke = Instance.new("UIStroke")
arStroke.Color = Color3.fromRGB(168, 85, 247)
arStroke.Thickness = 1
arStroke.Parent = ArrowIndicator

local RadarFrame = Instance.new("Frame")
RadarFrame.Name = "PulseRadar2D"
RadarFrame.Position = UDim2.new(0, 10, 0, 10)
RadarFrame.Size = UDim2.fromOffset(88, 88)
RadarFrame.BackgroundColor3 = Color3.fromRGB(16, 14, 24)
RadarFrame.BackgroundTransparency = 0.25
RadarFrame.BorderSizePixel = 0
RadarFrame.Visible = State.Radar2D
RadarFrame.Parent = ScreenGui

local rdCorner = Instance.new("UICorner")
rdCorner.CornerRadius = UDim.new(1, 0)
rdCorner.Parent = RadarFrame

local rdStroke = Instance.new("UIStroke")
rdStroke.Color = Color3.fromRGB(147, 51, 234)
rdStroke.Thickness = 1.2
rdStroke.Parent = RadarFrame

local rdCenterDot = Instance.new("Frame")
rdCenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
rdCenterDot.Position = UDim2.fromScale(0.5, 0.5)
rdCenterDot.Size = UDim2.fromOffset(5, 5)
rdCenterDot.BackgroundColor3 = Color3.fromRGB(243, 232, 255)
rdCenterDot.BorderSizePixel = 0
rdCenterDot.Parent = RadarFrame

local rdCenterCorner = Instance.new("UICorner")
rdCenterCorner.CornerRadius = UDim.new(1, 0)
rdCenterCorner.Parent = rdCenterDot

local RadarDotsFolder = Instance.new("Folder")
RadarDotsFolder.Name = "RadarDots"
RadarDotsFolder.Parent = RadarFrame

local PinButton = Instance.new("TextButton")
PinButton.Name = "StickyPinButton"
PinButton.AnchorPoint = Vector2.new(1, 0.5)
PinButton.Position = UDim2.new(1, -12, 0.56, 0)
PinButton.Size = UDim2.fromOffset(84, 30)
PinButton.BackgroundColor3 = Color3.fromRGB(22, 18, 32)
PinButton.BackgroundTransparency = 0.12
PinButton.BorderSizePixel = 0
PinButton.Font = Enum.Font.GothamBold
PinButton.TextSize = 10
PinButton.TextColor3 = Color3.fromRGB(216, 180, 254)
PinButton.Text = "PIN: OFF"
PinButton.Visible = State.ShowPinButton
PinButton.Parent = ScreenGui

local pinCorner = Instance.new("UICorner")
pinCorner.CornerRadius = UDim.new(0, 7)
pinCorner.Parent = PinButton

local pinStroke = Instance.new("UIStroke")
pinStroke.Color = Color3.fromRGB(147, 51, 234)
pinStroke.Thickness = 1.3
pinStroke.Parent = PinButton

local ArrayHolder = Instance.new("Frame")
ArrayHolder.Name = "PulseArrayList"
ArrayHolder.AnchorPoint = Vector2.new(1, 0)
ArrayHolder.Position = UDim2.new(1, -10, 0, 10)
ArrayHolder.Size = UDim2.fromOffset(145, 220)
ArrayHolder.BackgroundTransparency = 1
ArrayHolder.Visible = State.ArrayList
ArrayHolder.Parent = ScreenGui

local ArrayLayout = Instance.new("UIListLayout")
ArrayLayout.FillDirection = Enum.FillDirection.Vertical
ArrayLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ArrayLayout.Padding = UDim.new(0, 3)
ArrayLayout.Parent = ArrayHolder

local ArrayLabels = {}
local function refreshArrayList()
	if not State.ArrayList then
		ArrayHolder.Visible = false
		return
	end
	ArrayHolder.Visible = true

	local activeNames = {}
	local order = {
		{ "Lock (" .. State.AimPartMode .. ")", State.AimLock },
		{ "Sticky Pin", State.StickyPinEnabled },
		{ "Trigger", State.TriggerSwing },
		{ "CritHit", State.HitCritSoundEnabled },
		{ "KillSound", State.KillSoundEnabled },
		{ "Hitbox", State.HitboxExpand },
		{ "AutoJump", State.AutoJump },
		{ "NoJumpDelay", State.NoJumpDelay },
		{ "Speed", State.SpeedHack },
		{ "Arrows", State.OffScreenArrows },
		{ "HitMarker", State.HitMarker },
		{ "Radar2D", State.Radar2D },
		{ "TargetHUD", State.TargetHud },
		{ "Threat", State.ThreatAlert },
		{ "AntiAFK", State.AntiAfk },
	}

	for _, entry in ipairs(order) do
		if entry[2] then
			table.insert(activeNames, entry[1])
		end
	end

	for _, lbl in ipairs(ArrayLabels) do
		lbl:Destroy()
	end
	table.clear(ArrayLabels)

	for _, modName in ipairs(activeNames) do
		local pill = Instance.new("TextLabel")
		pill.Size = UDim2.fromOffset(118, 17)
		pill.BackgroundColor3 = Color3.fromRGB(20, 16, 28)
		pill.BackgroundTransparency = 0.2
		pill.BorderSizePixel = 0
		pill.Font = Enum.Font.GothamBold
		pill.TextSize = 10
		pill.TextColor3 = Color3.fromRGB(216, 180, 254)
		pill.Text = modName
		pill.Parent = ArrayHolder

		local pCorner = Instance.new("UICorner")
		pCorner.CornerRadius = UDim.new(0, 4)
		pCorner.Parent = pill

		local pStroke = Instance.new("UIStroke")
		pStroke.Color = Color3.fromRGB(139, 92, 246)
		pStroke.Thickness = 0.9
		pStroke.Transparency = 0.35
		pStroke.Parent = pill

		table.insert(ArrayLabels, pill)
	end
end

local ThreatFrame = Instance.new("Frame")
ThreatFrame.Name = "PulseThreatAlert"
ThreatFrame.AnchorPoint = Vector2.new(0.5, 0)
ThreatFrame.Position = UDim2.new(0.5, 0, 0.045, 0)
ThreatFrame.Size = UDim2.fromOffset(176, 22)
ThreatFrame.BackgroundColor3 = Color3.fromRGB(32, 14, 46)
ThreatFrame.BackgroundTransparency = 0.16
ThreatFrame.BorderSizePixel = 0
ThreatFrame.Visible = false
ThreatFrame.Parent = ScreenGui

local trCorner = Instance.new("UICorner")
trCorner.CornerRadius = UDim.new(0, 5)
trCorner.Parent = ThreatFrame

local trStroke = Instance.new("UIStroke")
trStroke.Color = Color3.fromRGB(236, 72, 153)
trStroke.Thickness = 1.1
trStroke.Parent = ThreatFrame

local trLabel = Instance.new("TextLabel")
trLabel.Size = UDim2.fromScale(1, 1)
trLabel.BackgroundTransparency = 1
trLabel.Font = Enum.Font.GothamBold
trLabel.TextSize = 10
trLabel.TextColor3 = Color3.fromRGB(251, 207, 232)
trLabel.Text = "THREAT NEAR"
trLabel.Parent = ThreatFrame

local TargetHudFrame = Instance.new("Frame")
TargetHudFrame.Name = "PulseTargetHud"
TargetHudFrame.AnchorPoint = Vector2.new(0.5, 0)
TargetHudFrame.Position = UDim2.new(0.5, 0, 0.095, 0)
TargetHudFrame.Size = UDim2.fromOffset(192, 54)
TargetHudFrame.BackgroundColor3 = Color3.fromRGB(18, 15, 26)
TargetHudFrame.BackgroundTransparency = 0.16
TargetHudFrame.BorderSizePixel = 0
TargetHudFrame.Visible = false
TargetHudFrame.Parent = ScreenGui

local thCorner = Instance.new("UICorner")
thCorner.CornerRadius = UDim.new(0, 6)
thCorner.Parent = TargetHudFrame

local thStroke = Instance.new("UIStroke")
thStroke.Color = Color3.fromRGB(168, 85, 247)
thStroke.Thickness = 1.1
thStroke.Parent = TargetHudFrame

local thName = Instance.new("TextLabel")
thName.Size = UDim2.new(0.62, -6, 0, 15)
thName.Position = UDim2.fromOffset(6, 3)
thName.BackgroundTransparency = 1
thName.Font = Enum.Font.GothamBold
thName.TextSize = 11
thName.TextXAlignment = Enum.TextXAlignment.Left
thName.TextColor3 = Color3.fromRGB(243, 232, 255)
thName.Text = "Target"
thName.Parent = TargetHudFrame

local thBadge = Instance.new("TextLabel")
thBadge.Size = UDim2.fromOffset(60, 14)
thBadge.Position = UDim2.new(1, -66, 0, 4)
thBadge.BackgroundColor3 = Color3.fromRGB(88, 28, 135)
thBadge.BorderSizePixel = 0
thBadge.Font = Enum.Font.GothamBold
thBadge.TextSize = 8
thBadge.TextColor3 = Color3.fromRGB(243, 232, 255)
thBadge.Text = "IN FOV"
thBadge.Parent = TargetHudFrame

local thBadgeCorner = Instance.new("UICorner")
thBadgeCorner.CornerRadius = UDim.new(0, 4)
thBadgeCorner.Parent = thBadge

local thInfo = Instance.new("TextLabel")
thInfo.Size = UDim2.new(1, -12, 0, 13)
thInfo.Position = UDim2.fromOffset(6, 19)
thInfo.BackgroundTransparency = 1
thInfo.Font = Enum.Font.GothamMedium
thInfo.TextSize = 10
thInfo.TextXAlignment = Enum.TextXAlignment.Left
thInfo.TextColor3 = Color3.fromRGB(216, 180, 254)
thInfo.Text = "HP: --/--  |  Dist: --m"
thInfo.Parent = TargetHudFrame

local thHpTrack = Instance.new("Frame")
thHpTrack.Size = UDim2.new(1, -12, 0, 6)
thHpTrack.Position = UDim2.fromOffset(6, 39)
thHpTrack.BackgroundColor3 = Color3.fromRGB(42, 34, 56)
thHpTrack.BorderSizePixel = 0
thHpTrack.Parent = TargetHudFrame

local thHpTrackCorner = Instance.new("UICorner")
thHpTrackCorner.CornerRadius = UDim.new(1, 0)
thHpTrackCorner.Parent = thHpTrack

local thHpFill = Instance.new("Frame")
thHpFill.Size = UDim2.new(1, 0, 1, 0)
thHpFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
thHpFill.BorderSizePixel = 0
thHpFill.Parent = thHpTrack

local thHpFillCorner = Instance.new("UICorner")
thHpFillCorner.CornerRadius = UDim.new(1, 0)
thHpFillCorner.Parent = thHpFill

local KillBanner = Instance.new("TextLabel")
KillBanner.Name = "KazyalKillBanner"
KillBanner.AnchorPoint = Vector2.new(0.5, 0)
KillBanner.Position = UDim2.new(0.5, 0, 0.17, 0)
KillBanner.Size = UDim2.fromOffset(220, 22)
KillBanner.BackgroundColor3 = Color3.fromRGB(36, 14, 54)
KillBanner.BackgroundTransparency = 0.14
KillBanner.BorderSizePixel = 0
KillBanner.Font = Enum.Font.GothamBold
KillBanner.TextSize = 10
KillBanner.TextColor3 = Color3.fromRGB(251, 207, 232)
KillBanner.Text = "КАЗУАЛ ЧИТ БУСТИТ"
KillBanner.Visible = false
KillBanner.Parent = ScreenGui

local kbCorner = Instance.new("UICorner")
kbCorner.CornerRadius = UDim.new(0, 5)
kbCorner.Parent = KillBanner

local kbStroke = Instance.new("UIStroke")
kbStroke.Color = Color3.fromRGB(244, 114, 182)
kbStroke.Thickness = 1.1
kbStroke.Parent = KillBanner
-- KazyalCheat | Block PVP (Roblox Delta) — Часть 3/6
local Highlights = {}
local NameTagGuis = {}
local FloorCircles = {}
local TracerLines = {}
local OriginalHitboxes = {}
local StickyTarget = nil
local PinnedPlayer = nil

local killSound = Instance.new("Sound")
killSound.Name = "KazyalKillBoostSound"
killSound.Parent = SoundService

local hitCritSound = Instance.new("Sound")
hitCritSound.Name = "KazyalHitCritSound"
hitCritSound.PlaybackSpeed = 1.18
hitCritSound.Parent = SoundService

local resolvedCustomKillAsset = nil
local resolvedCustomKillTried = false
local killBannerUntil = 0
local lastKillTriggerAt = 0
local lastHitCritAt = 0

local function syncSoundVolumes()
	local volScale = math.clamp((State.SoundVolume or 100) / 100, 0, 2)
	killSound.Volume = volScale
	hitCritSound.Volume = math.clamp(volScale * 1.15, 0, 2)
end

local function playHitCritSound()
	if not State.HitCritSoundEnabled then return end
	local now = os.clock()
	if now - lastHitCritAt < 0.11 then return end
	lastHitCritAt = now

	syncSoundVolumes()
	if State.HitCritSoundId and State.HitCritSoundId ~= "" and State.HitCritSoundId ~= "rbxassetid://0" then
		hitCritSound.SoundId = tostring(State.HitCritSoundId)
		pcall(function()
			hitCritSound:Stop()
			hitCritSound:Play()
		end)
	end
end

local function resolveKillSoundId()
	syncSoundVolumes()

	if not resolvedCustomKillTried then
		resolvedCustomKillTried = true
		pcall(function()
			if typeof(isfile) == "function" and typeof(getcustomasset) == "function" and State.KillSoundFile and State.KillSoundFile ~= "" then
				if isfile(State.KillSoundFile) then
					resolvedCustomKillAsset = getcustomasset(State.KillSoundFile)
					return
				end
			end
			if typeof(writefile) == "function" and typeof(getcustomasset) == "function" and State.KillSoundUrl and State.KillSoundUrl ~= "" and State.KillSoundFile and State.KillSoundFile ~= "" then
				local okHttp, bytes = pcall(function()
					return game:HttpGet(State.KillSoundUrl)
				end)
				if okHttp and type(bytes) == "string" and #bytes > 64 then
					if typeof(makefolder) == "function" then
						pcall(makefolder, "KazyalCheat")
					end
					writefile(State.KillSoundFile, bytes)
					resolvedCustomKillAsset = getcustomasset(State.KillSoundFile)
				end
			end
		end)
	end

	if resolvedCustomKillAsset then
		return resolvedCustomKillAsset
	end
	if State.KillSoundId and State.KillSoundId ~= "" and State.KillSoundId ~= "rbxassetid://0" then
		return tostring(State.KillSoundId)
	end
	return nil
end

local function triggerKillFeedback(victimName)
	local now = os.clock()
	if now - lastKillTriggerAt < 0.75 then
		return
	end
	lastKillTriggerAt = now

	if State.KillSoundEnabled then
		local sid = resolveKillSoundId()
		if sid then
			killSound.SoundId = sid
			pcall(function()
				killSound:Stop()
				killSound:Play()
			end)
		end
	end

	killBannerUntil = now + 1.35
	local who = victimName and (" [" .. victimName .. "]") or ""
	KillBanner.Text = "КАЗУАЛ ЧИТ БУСТИТ" .. who
	kbStroke.Color = Color3.fromRGB(244, 114, 182)
	KillBanner.Visible = true
end

local trackedTargetPlayer = nil
local trackedTargetHp = nil

local function checkTargetCombatEvents(currentTarget)
	if currentTarget and currentTarget.player and currentTarget.player.Parent then
		local hp = currentTarget.hum and currentTarget.hum.Health or 0
		if trackedTargetPlayer == currentTarget.player then
			if trackedTargetHp and trackedTargetHp > 0 and hp < trackedTargetHp - 0.05 then
				playHitCritSound()
			end
			if (trackedTargetHp and trackedTargetHp > 0) and hp <= 0 then
				triggerKillFeedback(currentTarget.player.Name)
				trackedTargetPlayer = nil
				trackedTargetHp = nil
				return
			end
		end
		trackedTargetPlayer = currentTarget.player
		trackedTargetHp = hp
	elseif trackedTargetPlayer then
		if not trackedTargetPlayer.Parent or not trackedTargetPlayer.Character or not trackedTargetPlayer.Character.Parent then
			triggerKillFeedback(trackedTargetPlayer.Name)
		end
		trackedTargetPlayer = nil
		trackedTargetHp = nil
	end
end

local function clearVisualByKey(key)
	if Highlights[key] then
		pcall(function() Highlights[key]:Destroy() end)
		Highlights[key] = nil
	end
	if NameTagGuis[key] then
		pcall(function() NameTagGuis[key]:Destroy() end)
		NameTagGuis[key] = nil
	end
	if FloorCircles[key] then
		pcall(function() FloorCircles[key]:Destroy() end)
		FloorCircles[key] = nil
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

local function getAnchorPart(char)
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("Head")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function getAimPart(char)
	if not char then return nil end
	if State.AimPartMode == "Head" then
		return char:FindFirstChild("Head")
			or char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")
			or char:FindFirstChildWhichIsA("BasePart")
	elseif State.AimPartMode == "Torso" then
		return char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")
			or char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("Head")
			or char:FindFirstChildWhichIsA("BasePart")
	else
		return char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")
			or char:FindFirstChild("Head")
			or char:FindFirstChildWhichIsA("BasePart")
	end
end

local function refreshPinButton()
	if State.StickyPinEnabled and PinnedPlayer and PinnedPlayer.Parent then
		PinButton.Text = "PIN: " .. string.sub(PinnedPlayer.Name, 1, 7)
		PinButton.BackgroundColor3 = Color3.fromRGB(131, 24, 67)
		pinStroke.Color = Color3.fromRGB(244, 114, 182)
	elseif State.StickyPinEnabled then
		PinButton.Text = "PIN: WAIT"
		PinButton.BackgroundColor3 = Color3.fromRGB(88, 28, 135)
		pinStroke.Color = Color3.fromRGB(192, 132, 252)
	else
		PinButton.Text = "PIN: OFF"
		PinButton.BackgroundColor3 = Color3.fromRGB(22, 18, 32)
		pinStroke.Color = Color3.fromRGB(147, 51, 234)
	end
end

local function applyHighlight(key, char)
	if not State.PurpleEsp or not char or not char.Parent then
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
	hl.Enabled = true
end

local function applyNameTag(key, player, char)
	local anchor = getAnchorPart(char)
	if not State.NameTags or not char or not char.Parent or not anchor then
		if NameTagGuis[key] then
			NameTagGuis[key].Enabled = false
		end
		return
	end

	local bb = NameTagGuis[key]
	if not bb or not bb.Parent or bb.Adornee ~= anchor then
		if bb then
			pcall(function() bb:Destroy() end)
		end
		local newBb = Instance.new("BillboardGui")
		newBb.Name = "KazyalNameTag"
		newBb.Adornee = anchor
		newBb.AlwaysOnTop = true
		newBb.Size = UDim2.fromOffset(120, 18)
		newBb.StudsOffset = Vector3.new(0, 3.0, 0)
		newBb.Parent = ScreenGui

		local lbl = Instance.new("TextLabel")
		lbl.Name = "TagLabel"
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundColor3 = Color3.fromRGB(18, 15, 26)
		lbl.BackgroundTransparency = 0.25
		lbl.BorderSizePixel = 0
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 10
		lbl.TextColor3 = Color3.fromRGB(233, 213, 255)
		lbl.Parent = newBb

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 4)
		corner.Parent = lbl

		NameTagGuis[key] = newBb
		bb = newBb
	end

	bb.Enabled = true
	local lbl = bb:FindFirstChild("TagLabel")
	local myRoot = LocalPlayer.Character and getAnchorPart(LocalPlayer.Character)
	local distText = "?"
	if myRoot then
		distText = string.format("%dm", math.floor((anchor.Position - myRoot.Position).Magnitude + 0.5))
	end
	if lbl then
		lbl.Text = string.format("%s | %s", player.Name, distText)
	end
end

local function applyFloorCircle(key, char)
	local anchor = getAnchorPart(char)
	if not State.FloorCircle or not char or not char.Parent or not anchor then
		if FloorCircles[key] then
			FloorCircles[key].Enabled = false
		end
		return
	end

	local bb = FloorCircles[key]
	if not bb or not bb.Parent or bb.Adornee ~= anchor then
		if bb then
			pcall(function() bb:Destroy() end)
		end
		local newBb = Instance.new("BillboardGui")
		newBb.Name = "KazyalFloorCircle"
		newBb.Adornee = anchor
		newBb.AlwaysOnTop = true
		newBb.Size = UDim2.fromOffset(56, 56)
		newBb.StudsOffset = Vector3.new(0, -2.7, 0)
		newBb.Parent = ScreenGui

		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.Size = UDim2.fromScale(0.9, 0.9)
		ring.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
		ring.BackgroundTransparency = 0.75
		ring.Parent = newBb

		local rCorner = Instance.new("UICorner")
		rCorner.CornerRadius = UDim.new(1, 0)
		rCorner.Parent = ring

		local rStroke = Instance.new("UIStroke")
		rStroke.Color = Color3.fromRGB(216, 180, 254)
		rStroke.Thickness = 1.6
		rStroke.Parent = ring

		FloorCircles[key] = newBb
		bb = newBb
	end

	bb.Enabled = true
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
	if StickyTarget and StickyTarget.player == player then
		StickyTarget = nil
	end
	if PinnedPlayer == player then
		PinnedPlayer = nil
		State.StickyPinEnabled = false
		refreshPinButton()
		refreshArrayList()
	end
end)

task.spawn(function()
	while ScreenGui.Parent do
		local activeKeys = {}
		local targets = getPlayerTargets()
		for _, item in ipairs(targets) do
			activeKeys[item.key] = true
			pcall(applyHighlight, item.key, item.model)
			pcall(applyNameTag, item.key, item.player, item.model)
			pcall(applyFloorCircle, item.key, item.model)
		end
		pcall(updateHitboxes, targets)
		for k in pairs(Highlights) do
			if not activeKeys[k] then clearVisualByKey(k) end
		end
		for k in pairs(NameTagGuis) do
			if not activeKeys[k] then clearVisualByKey(k) end
		end
		for k in pairs(FloorCircles) do
			if not activeKeys[k] then clearVisualByKey(k) end
		end
		for k in pairs(TracerLines) do
			if not activeKeys[k] then clearVisualByKey(k) end
		end
		task.wait(0.15)
	end
end)

local function buildTargetEntry(cam, center, player, char, allowOffscreen)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local aimPart = getAimPart(char)
	if not aimPart or (hum and hum.Health <= 0) then
		return nil
	end

	local screenPos, onScreen = cam:WorldToViewportPoint(aimPart.Position)
	local inBounds = onScreen
		and screenPos.Z > 0
		and screenPos.X >= -25
		and screenPos.X <= cam.ViewportSize.X + 25
		and screenPos.Y >= -25
		and screenPos.Y <= cam.ViewportSize.Y + 25

	if not inBounds and not allowOffscreen then
		return nil
	end

	local dist = inBounds and (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude or math.huge
	return {
		part = aimPart,
		player = player,
		char = char,
		hum = hum,
		screenDist = dist,
		onScreen = inBounds,
	}
end

local function getTargetWithHold(cam)
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local holdRadius = State.FovRadius * State.FovHoldMultiplier

	if State.StickyPinEnabled then
		if PinnedPlayer and PinnedPlayer.Parent and PinnedPlayer.Character then
			local pinnedEntry = buildTargetEntry(cam, center, PinnedPlayer, PinnedPlayer.Character, true)
			if pinnedEntry then
				pinnedEntry.isPinned = true
				pinnedEntry.inHoldBuffer = (not pinnedEntry.onScreen) or (pinnedEntry.screenDist > State.FovRadius)
				StickyTarget = pinnedEntry
				return pinnedEntry
			end
		end
		PinnedPlayer = nil
		refreshPinButton()
	end

	if StickyTarget and StickyTarget.player and StickyTarget.player.Parent and StickyTarget.char and StickyTarget.char.Parent then
		local heldEntry = buildTargetEntry(cam, center, StickyTarget.player, StickyTarget.char, false)
		if heldEntry and heldEntry.screenDist <= holdRadius then
			heldEntry.isPinned = false
			heldEntry.inHoldBuffer = heldEntry.screenDist > State.FovRadius
			StickyTarget = heldEntry
			return heldEntry
		end
		StickyTarget = nil
	end

	local bestEntry = nil
	local bestDist = State.FovRadius

	for _, item in ipairs(getPlayerTargets()) do
		local entry = buildTargetEntry(cam, center, item.player, item.model, false)
		if entry and entry.screenDist <= bestDist then
			bestDist = entry.screenDist
			entry.isPinned = false
			entry.inHoldBuffer = false
			bestEntry = entry
		end
	end

	StickyTarget = bestEntry
	return bestEntry
end

PinButton.MouseButton1Click:Connect(function()
	if State.StickyPinEnabled then
		State.StickyPinEnabled = false
		PinnedPlayer = nil
	else
		local cam = workspace.CurrentCamera
		local candidate = StickyTarget and StickyTarget.player
		if not candidate and cam then
			local entry = getTargetWithHold(cam)
			candidate = entry and entry.player
		end
		if candidate then
			PinnedPlayer = candidate
			State.StickyPinEnabled = true
		end
	end
	refreshPinButton()
	refreshArrayList()
end)

local function getNearestThreat()
	local myRoot = LocalPlayer.Character and getAnchorPart(LocalPlayer.Character)
	if not myRoot then return nil, math.huge end

	local nearestPlayer = nil
	local nearestDist = math.huge

	for _, item in ipairs(getPlayerTargets()) do
		local hum = item.model and item.model:FindFirstChildOfClass("Humanoid")
		local anchor = getAnchorPart(item.model)
		if anchor and (not hum or hum.Health > 0) then
			local d = (anchor.Position - myRoot.Position).Magnitude
			if d < nearestDist then
				nearestDist = d
				nearestPlayer = item.player
			end
		end
	end

	return nearestPlayer, nearestDist
end

local function updateRadar2D(cam)
	for _, child in ipairs(RadarDotsFolder:GetChildren()) do
		child:Destroy()
	end

	if not State.Radar2D then
		RadarFrame.Visible = false
		return
	end
	RadarFrame.Visible = true

	local myRoot = LocalPlayer.Character and getAnchorPart(LocalPlayer.Character)
	if not myRoot then return end

	local yaw = math.atan2(-cam.CFrame.LookVector.X, -cam.CFrame.LookVector.Z)
	local cosY = math.cos(yaw)
	local sinY = math.sin(yaw)
	local maxRadiusPx = 36

	for _, item in ipairs(getPlayerTargets()) do
		local hum = item.model and item.model:FindFirstChildOfClass("Humanoid")
		local anchor = getAnchorPart(item.model)
		if anchor and (not hum or hum.Health > 0) then
			local offset = anchor.Position - myRoot.Position
			local flatDist = Vector2.new(offset.X, offset.Z).Magnitude
			if flatDist <= State.RadarRange then
				local rx = offset.X * cosY - offset.Z * sinY
				local rz = offset.X * sinY + offset.Z * cosY

				local normX = math.clamp(rx / math.max(1, State.RadarRange), -1, 1)
				local normY = math.clamp(rz / math.max(1, State.RadarRange), -1, 1)

				local dot = Instance.new("Frame")
				dot.AnchorPoint = Vector2.new(0.5, 0.5)
				dot.Size = UDim2.fromOffset(6, 6)
				dot.Position = UDim2.new(0.5, normX * maxRadiusPx, 0.5, normY * maxRadiusPx)
				dot.BackgroundColor3 = (PinnedPlayer == item.player or (StickyTarget and StickyTarget.player == item.player))
					and Color3.fromRGB(244, 114, 182)
					or Color3.fromRGB(192, 132, 252)
				dot.BorderSizePixel = 0
				dot.Parent = RadarDotsFolder

				local dCorner = Instance.new("UICorner")
				dCorner.CornerRadius = UDim.new(1, 0)
				dCorner.Parent = dot
			end
		end
	end
end
-- KazyalCheat | Block PVP (Roblox Delta) — Часть 4/6
local MainHolder = Instance.new("Frame")
MainHolder.Name = "MainHolder"
MainHolder.Size = UDim2.fromOffset(598, 252)
MainHolder.Position = UDim2.new(0.5, -299, 0.5, -126)
MainHolder.BackgroundTransparency = 1
MainHolder.Parent = ScreenGui

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 24)
TopBar.Position = UDim2.fromOffset(0, -28)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 15, 26)
TopBar.BackgroundTransparency = 0.08
TopBar.BorderSizePixel = 0
TopBar.Parent = MainHolder

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 6)
TopCorner.Parent = TopBar

local TopStroke = Instance.new("UIStroke")
TopStroke.Color = Color3.fromRGB(126, 34, 206)
TopStroke.Thickness = 1
TopStroke.Parent = TopBar

local TopTitle = Instance.new("TextLabel")
TopTitle.Size = UDim2.new(1, -68, 1, 0)
TopTitle.Position = UDim2.fromOffset(8, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Font = Enum.Font.GothamBold
TopTitle.TextSize = 11
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.TextColor3 = Color3.fromRGB(216, 180, 254)
TopTitle.Text = "PULSE / KAZYALCHEAT  •  BLOCK PVP"
TopTitle.Parent = TopBar

local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.fromOffset(58, 18)
HideBtn.Position = UDim2.new(1, -62, 0.5, -9)
HideBtn.BackgroundColor3 = Color3.fromRGB(107, 33, 168)
HideBtn.BorderSizePixel = 0
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 10
HideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HideBtn.Text = "Скрыть"
HideBtn.Parent = TopBar

local HideCorner = Instance.new("UICorner")
HideCorner.CornerRadius = UDim.new(0, 4)
HideCorner.Parent = HideBtn

local ReopenBtn = Instance.new("TextButton")
ReopenBtn.Name = "ReopenKazyal"
ReopenBtn.Size = UDim2.fromOffset(96, 26)
ReopenBtn.Position = UDim2.new(0, 10, 0.5, -13)
ReopenBtn.BackgroundColor3 = Color3.fromRGB(18, 15, 26)
ReopenBtn.BorderSizePixel = 0
ReopenBtn.Font = Enum.Font.GothamBold
ReopenBtn.TextSize = 11
ReopenBtn.TextColor3 = Color3.fromRGB(216, 180, 254)
ReopenBtn.Text = "KazyalCheat"
ReopenBtn.Visible = false
ReopenBtn.Parent = ScreenGui

local ReopenCorner = Instance.new("UICorner")
ReopenCorner.CornerRadius = UDim.new(0, 6)
ReopenCorner.Parent = ReopenBtn

local ReopenStroke = Instance.new("UIStroke")
ReopenStroke.Color = Color3.fromRGB(147, 51, 234)
ReopenStroke.Thickness = 1.2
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

local ColumnsRow = Instance.new("Frame")
ColumnsRow.Size = UDim2.fromScale(1, 1)
ColumnsRow.BackgroundTransparency = 1
ColumnsRow.Parent = MainHolder

local RowLayout = Instance.new("UIListLayout")
RowLayout.FillDirection = Enum.FillDirection.Horizontal
RowLayout.Padding = UDim.new(0, 6)
RowLayout.Parent = ColumnsRow

local toggleSetters = {}
local COL_WIDTH = 145
local COL_HEIGHT = 248

local function createColumn(titleText)
	local col = Instance.new("Frame")
	col.Size = UDim2.fromOffset(COL_WIDTH, COL_HEIGHT)
	col.BackgroundColor3 = Color3.fromRGB(18, 15, 26)
	col.BackgroundTransparency = 0.1
	col.BorderSizePixel = 0
	col.Parent = ColumnsRow

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = col

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(76, 29, 149)
	stroke.Thickness = 1
	stroke.Parent = col

	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, 24)
	header.BackgroundColor3 = Color3.fromRGB(30, 20, 46)
	header.BorderSizePixel = 0
	header.Font = Enum.Font.GothamBold
	header.TextSize = 11
	header.TextColor3 = Color3.fromRGB(233, 213, 255)
	header.Text = titleText
	header.Parent = col

	local hCorner = Instance.new("UICorner")
	hCorner.CornerRadius = UDim.new(0, 6)
	hCorner.Parent = header

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, 0, 1, -28)
	list.Position = UDim2.fromOffset(0, 27)
	list.BackgroundTransparency = 1
	list.ScrollBarThickness = 2
	list.CanvasSize = UDim2.fromOffset(0, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.Parent = col

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 2)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = list

	local collapsed = false
	header.MouseButton1Click:Connect(function()
		collapsed = not collapsed
		list.Visible = not collapsed
		col.Size = collapsed and UDim2.fromOffset(COL_WIDTH, 24) or UDim2.fromOffset(COL_WIDTH, COL_HEIGHT)
	end)

	return list
end

local function addToggle(parent, labelText, initialValue, onChanged)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, 19)
	btn.BackgroundTransparency = 1
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 10
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Parent = parent

	local active = initialValue
	local function refreshVisual()
		btn.Text = (active and "▸ " or "· ") .. labelText
		btn.TextColor3 = active and Color3.fromRGB(216, 180, 254) or Color3.fromRGB(156, 150, 172)
	end
	refreshVisual()

	local function setVal(newVal, fireCallback)
		active = not not newVal
		refreshVisual()
		if fireCallback and onChanged then
			onChanged(active)
		end
	end

	btn.MouseButton1Click:Connect(function()
		setVal(not active, true)
	end)

	return setVal
end

local function addCycleButton(parent, prefixLabel, initialValue, onChanged)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, 19)
	btn.BackgroundColor3 = Color3.fromRGB(28, 22, 38)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	btn.TextColor3 = Color3.fromRGB(233, 213, 255)
	btn.Parent = parent

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 4)
	bCorner.Parent = btn

	local idx = 1
	for i, v in ipairs(AimPartsOrder) do
		if v == initialValue then
			idx = i
			break
		end
	end

	local function refresh()
		btn.Text = prefixLabel .. ": " .. AimPartsOrder[idx]
	end
	refresh()

	btn.MouseButton1Click:Connect(function()
		idx = (idx % #AimPartsOrder) + 1
		refresh()
		if onChanged then
			onChanged(AimPartsOrder[idx])
		end
	end)
end

local fovMaxUpdater = nil

local function addSlider(parent, labelText, minVal, maxVal, initialVal, formatSuffix, onChanged)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, -8, 0, 26)
	wrap.BackgroundColor3 = Color3.fromRGB(25, 22, 34)
	wrap.BorderSizePixel = 0
	wrap.Parent = parent

	local wCorner = Instance.new("UICorner")
	wCorner.CornerRadius = UDim.new(0, 4)
	wCorner.Parent = wrap

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -6, 0, 12)
	title.Position = UDim2.fromOffset(5, 1)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamMedium
	title.TextSize = 9
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(205, 196, 224)
	title.Parent = wrap

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -10, 0, 5)
	track.Position = UDim2.fromOffset(5, 17)
	track.BackgroundColor3 = Color3.fromRGB(48, 42, 62)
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
-- KazyalCheat | Block PVP (Roblox Delta) — Часть 5/6
local combatCol = createColumn("Combat")
local movementCol = createColumn("Movement")
local visualsCol = createColumn("Visuals")
local playerCol = createColumn("Player")

toggleSetters.AimLock = addToggle(combatCol, "Target Lock", State.AimLock, function(v)
	State.AimLock = v
	if not v then
		StickyTarget = nil
	end
	refreshArrayList()
end)

toggleSetters.ShowPinButton = addToggle(combatCol, "PIN Button", State.ShowPinButton, function(v)
	State.ShowPinButton = v
	PinButton.Visible = v
end)

addCycleButton(combatCol, "Aim Part", State.AimPartMode, function(mode)
	State.AimPartMode = mode
	refreshArrayList()
end)

toggleSetters.TriggerSwing = addToggle(combatCol, "Trigger Swing", State.TriggerSwing, function(v)
	State.TriggerSwing = v
	refreshArrayList()
end)

toggleSetters.HitCritSoundEnabled = addToggle(combatCol, "Hit Crit Sound", State.HitCritSoundEnabled, function(v)
	State.HitCritSoundEnabled = v
	refreshArrayList()
end)

toggleSetters.KillSoundEnabled = addToggle(combatCol, "Kill Sound", State.KillSoundEnabled, function(v)
	State.KillSoundEnabled = v
	refreshArrayList()
end)

addSlider(combatCol, "Sound Vol", 0, 150, State.SoundVolume, "%", function(v)
	State.SoundVolume = v
	syncSoundVolumes()
end)

toggleSetters.ShowFov = addToggle(combatCol, "FOV Circle", State.ShowFov, function(v)
	State.ShowFov = v
	FovGui.Visible = v
end)

fovMaxUpdater = addSlider(combatCol, "FOV Size", 40, State.MaxFovRadius, State.FovRadius, "px", function(v)
	State.FovRadius = v
	FovGui.Size = UDim2.fromOffset(v * 2, v * 2)
end)

addSlider(combatCol, "Hold Buffer", 100, 180, math.floor(State.FovHoldMultiplier * 100), "%", function(v)
	State.FovHoldMultiplier = v / 100
end)

addSlider(combatCol, "Smoothness", 5, 100, math.floor(State.Smoothness * 100), "%", function(v)
	State.Smoothness = v / 100
end)

toggleSetters.HitboxExpand = addToggle(combatCol, "Hitbox Expand", State.HitboxExpand, function(v)
	State.HitboxExpand = v
	if not v then
		restoreHitboxes()
	end
	refreshArrayList()
end)

addSlider(combatCol, "Hitbox Size", 2, 12, State.HitboxSize, "", function(v)
	State.HitboxSize = v
end)

toggleSetters.TeamCheck = addToggle(combatCol, "Team Check", State.TeamCheck, function(v)
	State.TeamCheck = v
end)

toggleSetters.AutoJump = addToggle(movementCol, "Auto Jump", State.AutoJump, function(v)
	State.AutoJump = v
	refreshArrayList()
end)

toggleSetters.NoJumpDelay = addToggle(movementCol, "No Jump Delay", State.NoJumpDelay, function(v)
	State.NoJumpDelay = v
	refreshArrayList()
end)

toggleSetters.SpeedHack = addToggle(movementCol, "Speed Boost", State.SpeedHack, function(v)
	State.SpeedHack = v
	refreshArrayList()
end)

addSlider(movementCol, "WalkSpeed", 16, 65, State.WalkSpeed, "", function(v)
	State.WalkSpeed = v
end)

addSlider(movementCol, "JumpPower", 40, 120, State.JumpPower, "", function(v)
	State.JumpPower = v
end)

toggleSetters.OffScreenArrows = addToggle(visualsCol, "OffScreen Arrows", State.OffScreenArrows, function(v)
	State.OffScreenArrows = v
	if not v then
		ArrowIndicator.Visible = false
	end
	refreshArrayList()
end)

toggleSetters.HitMarker = addToggle(visualsCol, "Hit Marker", State.HitMarker, function(v)
	State.HitMarker = v
	if not v then
		HitMarkerFrame.Visible = false
	end
	refreshArrayList()
end)

toggleSetters.Radar2D = addToggle(visualsCol, "2D Radar", State.Radar2D, function(v)
	State.Radar2D = v
	RadarFrame.Visible = v
	refreshArrayList()
end)

addSlider(visualsCol, "Radar Range", 15, 100, State.RadarRange, "m", function(v)
	State.RadarRange = v
end)

toggleSetters.TargetHud = addToggle(visualsCol, "Target HUD", State.TargetHud, function(v)
	State.TargetHud = v
	if not v then
		TargetHudFrame.Visible = false
	end
	refreshArrayList()
end)

toggleSetters.ThreatAlert = addToggle(visualsCol, "Threat Alert", State.ThreatAlert, function(v)
	State.ThreatAlert = v
	if not v then
		ThreatFrame.Visible = false
	end
	refreshArrayList()
end)

addSlider(visualsCol, "Threat Dist", 6, 35, State.ThreatRadius, "m", function(v)
	State.ThreatRadius = v
end)

toggleSetters.Crosshair = addToggle(visualsCol, "Crosshair", State.Crosshair, function(v)
	State.Crosshair = v
	CrosshairFrame.Visible = v
end)

toggleSetters.ArrayList = addToggle(visualsCol, "ArrayList", State.ArrayList, function(v)
	State.ArrayList = v
	refreshArrayList()
end)

toggleSetters.NameTags = addToggle(visualsCol, "NameTags", State.NameTags, function(v)
	State.NameTags = v
end)

toggleSetters.FloorCircle = addToggle(visualsCol, "Floor Circle", State.FloorCircle, function(v)
	State.FloorCircle = v
end)

toggleSetters.PurpleEsp = addToggle(visualsCol, "Purple ESP", State.PurpleEsp, function(v)
	State.PurpleEsp = v
end)

toggleSetters.Tracers = addToggle(visualsCol, "Tracers", State.Tracers, function(v)
	State.Tracers = v
	if not v then
		for k in pairs(TracerLines) do
			clearVisualByKey(k)
		end
	end
end)

toggleSetters.AntiAfk = addToggle(playerCol, "Anti AFK", State.AntiAfk, function(v)
	State.AntiAfk = v
	refreshArrayList()
end)

local panicBtn = Instance.new("TextButton")
panicBtn.Size = UDim2.new(1, -8, 0, 22)
panicBtn.BackgroundColor3 = Color3.fromRGB(107, 33, 168)
panicBtn.BorderSizePixel = 0
panicBtn.Font = Enum.Font.GothamBold
panicBtn.TextSize = 10
panicBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
panicBtn.Text = "Panic Reset"
panicBtn.Parent = playerCol

local panicCorner = Instance.new("UICorner")
panicCorner.CornerRadius = UDim.new(0, 4)
panicCorner.Parent = panicBtn

panicBtn.MouseButton1Click:Connect(function()
	StickyTarget = nil
	PinnedPlayer = nil
	trackedTargetPlayer = nil
	trackedTargetHp = nil
	State.StickyPinEnabled = false
	refreshPinButton()
	for name, setter in pairs(toggleSetters) do
		if name ~= "AntiAfk" then
			State[name] = false
			setter(false, false)
		end
	end
	FovGui.Visible = false
	CrosshairFrame.Visible = false
	HitMarkerFrame.Visible = false
	ArrowIndicator.Visible = false
	RadarFrame.Visible = false
	TargetHudFrame.Visible = false
	ThreatFrame.Visible = false
	KillBanner.Visible = false
	restoreHitboxes()
	for k in pairs(Highlights) do clearVisualByKey(k) end
	for k in pairs(NameTagGuis) do clearVisualByKey(k) end
	for k in pairs(FloorCircles) do clearVisualByKey(k) end
	for k in pairs(TracerLines) do clearVisualByKey(k) end
	local lChar = LocalPlayer.Character
	local lHum = lChar and lChar:FindFirstChildOfClass("Humanoid")
	if lHum then
		pcall(function()
			lHum.WalkSpeed = 16
			lHum.JumpPower = 50
		end)
	end
	refreshArrayList()
end)

refreshArrayList()
refreshPinButton()
syncSoundVolumes()
-- KazyalCheat | Block PVP (Roblox Delta) — Часть 6/6
local lastTriggerTime = 0
local hitMarkerUntil = 0

local function flashHitMarker()
	if not State.HitMarker then return end
	hitMarkerUntil = os.clock() + 0.14
	HitMarkerFrame.Visible = true
end

local function tryTriggerSwing(hasTargetInRange)
	local now = os.clock()
	if now - lastTriggerTime < State.TriggerDelay then
		return
	end
	lastTriggerTime = now

	flashHitMarker()
	if hasTargetInRange then
		playHitCritSound()
	end

	pcall(function()
		local char = LocalPlayer.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		if tool and tool.Activate then
			tool:Activate()
		end
	end)

	pcall(function()
		if typeof(mouse1click) == "function" then
			mouse1click()
		end
	end)
end

local function updateOffScreenArrow(cam)
	if not State.OffScreenArrows then
		ArrowIndicator.Visible = false
		return
	end

	local nearestPlr, nearestDist = getNearestThreat()
	if not nearestPlr or not nearestPlr.Character then
		ArrowIndicator.Visible = false
		return
	end

	local anchor = getAnchorPart(nearestPlr.Character)
	if not anchor then
		ArrowIndicator.Visible = false
		return
	end

	local screenPos, onScreen = cam:WorldToViewportPoint(anchor.Position)
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local distFromCenter = onScreen and (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude or math.huge

	if onScreen and screenPos.Z > 0 and distFromCenter <= State.FovRadius then
		ArrowIndicator.Visible = false
		return
	end

	local rel = cam.CFrame:PointToObjectSpace(anchor.Position)
	local angle = math.atan2(-rel.Y, rel.X)
	if not onScreen and screenPos.Z <= 0 then
		angle = angle + math.pi
	end

	local orbitRadius = math.max(46, math.min(State.FovRadius + 20, math.min(cam.ViewportSize.X, cam.ViewportSize.Y) * 0.38))
	local ax = center.X + math.cos(angle) * orbitRadius
	local ay = center.Y + math.sin(angle) * orbitRadius

	ArrowIndicator.Position = UDim2.fromOffset(ax, ay)
	ArrowIndicator.Rotation = math.deg(angle)
	ArrowIndicator.Text = "➤"
	ArrowIndicator.Visible = true
end

RunService:BindToRenderStep("KazyalCheatCameraLock", Enum.RenderPriority.Camera.Value + 2, function()
	pcall(function()
		local cam = workspace.CurrentCamera
		if not cam then return end

		local now = os.clock()
		if State.HitMarker and now > hitMarkerUntil then
			HitMarkerFrame.Visible = false
		end
		if KillBanner.Visible and now > killBannerUntil then
			KillBanner.Visible = false
		end

		local maxScreenHalf = math.floor(math.max(cam.ViewportSize.X, cam.ViewportSize.Y) * 0.6)
		if math.abs(State.MaxFovRadius - maxScreenHalf) > 20 then
			State.MaxFovRadius = maxScreenHalf
			if fovMaxUpdater then
				fovMaxUpdater(maxScreenHalf)
			end
		end

		local closest = getTargetWithHold(cam)
		checkTargetCombatEvents(closest)

		if State.ShowFov then
			FovGui.Visible = true
			if closest and closest.isPinned then
				FovStroke.Color = Color3.fromRGB(244, 114, 182)
				FovStroke.Thickness = 2.4
			elseif closest and closest.inHoldBuffer then
				FovStroke.Color = Color3.fromRGB(236, 72, 153)
				FovStroke.Thickness = 2.1
			elseif closest then
				FovStroke.Color = Color3.fromRGB(192, 132, 252)
				FovStroke.Thickness = 2.0
			else
				FovStroke.Color = Color3.fromRGB(168, 85, 247)
				FovStroke.Thickness = 1.8
			end
		else
			FovGui.Visible = false
		end

		if State.AimLock and closest and closest.part then
			local camPos = cam.CFrame.Position
			local desired = CFrame.lookAt(camPos, closest.part.Position)
			local baseAlpha = math.clamp(State.Smoothness, 0.05, 1)
			local effectiveAlpha = closest.inHoldBuffer and math.clamp(baseAlpha * 0.55, 0.03, 0.85) or baseAlpha
			cam.CFrame = CFrame.new(camPos, camPos + cam.CFrame.LookVector:Lerp(desired.LookVector, effectiveAlpha).Unit)
		end

		if State.TriggerSwing and closest and closest.onScreen and closest.screenDist <= math.min(State.FovRadius * 1.15, 95) then
			tryTriggerSwing(true)
		end

		updateOffScreenArrow(cam)
		updateRadar2D(cam)

		if State.ThreatAlert then
			local threatPlr, threatDist = getNearestThreat()
			if threatPlr and threatDist <= State.ThreatRadius then
				ThreatFrame.Visible = true
				trLabel.Text = string.format("⚠ %s  |  %dm", threatPlr.Name, math.floor(threatDist + 0.5))
			else
				ThreatFrame.Visible = false
			end
		else
			ThreatFrame.Visible = false
		end

		if State.TargetHud and closest and closest.player then
			TargetHudFrame.Visible = true
			thName.Text = closest.player.Name
			if closest.isPinned then
				thBadge.Text = "PINNED"
				thBadge.BackgroundColor3 = Color3.fromRGB(190, 24, 93)
			elseif State.AimLock then
				thBadge.Text = closest.inHoldBuffer and "HOLDING" or "LOCKED"
				thBadge.BackgroundColor3 = closest.inHoldBuffer and Color3.fromRGB(157, 23, 77) or Color3.fromRGB(147, 51, 234)
			else
				thBadge.Text = "IN FOV"
				thBadge.BackgroundColor3 = Color3.fromRGB(88, 28, 135)
			end

			local hp = closest.hum and math.max(0, closest.hum.Health) or 0
			local maxHp = closest.hum and math.max(1, closest.hum.MaxHealth) or 100
			local ratio = math.clamp(hp / maxHp, 0, 1)
			thHpFill.Size = UDim2.new(ratio, 0, 1, 0)
			if ratio > 0.5 then
				thHpFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
			elseif ratio > 0.25 then
				thHpFill.BackgroundColor3 = Color3.fromRGB(234, 179, 8)
			else
				thHpFill.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
			end

			local myRoot = LocalPlayer.Character and getAnchorPart(LocalPlayer.Character)
			local distText = "--"
			if myRoot and closest.part then
				distText = string.format("%dm", math.floor((closest.part.Position - myRoot.Position).Magnitude + 0.5))
			end
			thInfo.Text = string.format("HP: %d/%d  |  Dist: %s", math.floor(hp + 0.5), math.floor(maxHp + 0.5), distText)
		else
			TargetHudFrame.Visible = false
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
