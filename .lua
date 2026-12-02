--[[
    HoangNamCuToHub v5
    Tab Move  : Fly (CFrame based) + Player Speed (WalkSpeed lock + CFrame speed)
    Tab Visual: Super Optimize (FPS boost), Delete Map (hide map), Clear Terrain, FPS counter
    Tab Info  : Game name, Roblox username, uptime, Stop Script button
    Red x button hides the menu and shows a floating "HN" button (tap it to reopen).
    Stop Script (Info tab) fully stops the script and restores everything.
    Everything is client side and uses standard Roblox APIs, so it works on Delta
    and other executors.
    Controls:
      PC     : F = toggle Fly | RightShift = show/hide menu
               WASD = move | Space/E = up | Q/Ctrl = down
      Mobile : joystick to move, hold the Up / Down buttons in the menu
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
local startTime = os.time()

-- Clean up an older copy if the script is executed twice
if env.HoangNamCuToHubCleanup then
	pcall(env.HoangNamCuToHubCleanup)
end
pcall(function()
	RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
end)

------------------------------------------------------------------
-- State
------------------------------------------------------------------
local State = {
	Fly = false,
	FlySpeed = 60,
	Speed = false,
	CSpeed = false,
	WalkSpeed = 100,
	OrigSpeed = 16,
	Up = false,
	Down = false,
}

local connections = {}
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local cleanup -- defined at the bottom (full stop of the script)

------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------
local function getHum()
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function sanitize(n, fallback)
	n = tonumber(n)
	if not n or n ~= n then
		return fallback
	end
	return math.clamp(n, 0, 1e9)
end

local function getGuiParent()
	local ok, ui = pcall(function()
		return gethui and gethui()
	end)
	if ok and ui then
		return ui
	end
	ok, ui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and ui then
		local probe = Instance.new("Folder")
		local okParent = pcall(function()
			probe.Parent = ui
		end)
		probe:Destroy()
		if okParent then
			return ui
		end
	end
	return player:WaitForChild("PlayerGui")
end

------------------------------------------------------------------
-- Input
------------------------------------------------------------------
local controls
local controlsTried = false

local function getControls()
	if controlsTried then
		return controls
	end
	controlsTried = true
	pcall(function()
		local ps = player:FindFirstChild("PlayerScripts")
		local pm = ps and ps:FindFirstChild("PlayerModule")
		if pm then
			controls = require(pm):GetControls()
		end
	end)
	return controls
end

-- Returns Vector3: x = right, z = back (W gives z = -1)
local function getMoveVector()
	local c = getControls()
	if c then
		local ok, v = pcall(function()
			return c:GetMoveVector()
		end)
		if ok and typeof(v) == "Vector3" then
			return v
		end
	end
	local hum = getHum()
	local cam = workspace.CurrentCamera
	if hum and cam then
		local localDir = cam.CFrame:VectorToObjectSpace(hum.MoveDirection)
		return Vector3.new(localDir.X, 0, localDir.Z)
	end
	return Vector3.new(0, 0, 0)
end

local function getVertical()
	local v = 0
	local typing = UserInputService:GetFocusedTextBox() ~= nil
	local up = State.Up
	local down = State.Down
	if not typing then
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
			up = true
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			down = true
		end
	end
	if up then
		v = v + 1
	end
	if down then
		v = v - 1
	end
	return v
end

------------------------------------------------------------------
-- Speed lock (WalkSpeed is re-applied on every event the game could race with)
------------------------------------------------------------------
local speedConn
local busy = false

local function applySpeed()
	if not State.Speed then
		return
	end
	local hum = getHum()
	if hum and hum.WalkSpeed ~= State.WalkSpeed then
		hum.WalkSpeed = State.WalkSpeed
	end
end

local function bindHumanoid(hum)
	if speedConn then
		speedConn:Disconnect()
		speedConn = nil
	end
	if not hum then
		return
	end
	speedConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if busy or not State.Speed then
			return
		end
		if hum.WalkSpeed ~= State.WalkSpeed then
			busy = true
			hum.WalkSpeed = State.WalkSpeed
			busy = false
		end
	end)
end

bindHumanoid(getHum())
connect(player.CharacterAdded, function(char)
	bindHumanoid(char:WaitForChild("Humanoid", 10))
end)
connect(RunService.Stepped, applySpeed)
connect(RunService.Heartbeat, applySpeed)

------------------------------------------------------------------
-- Fly (CFrame based) + CFrame speed
------------------------------------------------------------------
local flyPos

local function startFly()
	local root = getRoot()
	flyPos = root and root.Position or nil
end

local function stopFly()
	flyPos = nil
	local root = getRoot()
	if root then
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end
end

local function onFrame(dt)
	if dt > 0.1 then
		dt = 0.1
	end
	applySpeed()

	local hum, root = getHum(), getRoot()
	local cam = workspace.CurrentCamera
	if not hum or not root or not cam then
		return
	end

	if State.Fly then
		if not flyPos or (root.Position - flyPos).Magnitude > 30 then
			flyPos = root.Position
		end
		local mv = getMoveVector()
		local dir = cam.CFrame.LookVector * (-mv.Z) + cam.CFrame.RightVector * mv.X + Vector3.new(0, getVertical(), 0)
		if dir.Magnitude > 1 then
			dir = dir.Unit
		end
		flyPos = flyPos + dir * State.FlySpeed * dt

		local look = cam.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.01 then
			flat = Vector3.new(0, 0, -1)
		end
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		root.CFrame = CFrame.new(flyPos, flyPos + flat)
	elseif State.CSpeed then
		local md = hum.MoveDirection
		if md.Magnitude > 0 then
			root.CFrame = root.CFrame + md * State.WalkSpeed * dt
		end
	end
end

RunService:BindToRenderStep("HoangNamCuToHubLoop", Enum.RenderPriority.Camera.Value - 1, onFrame)

------------------------------------------------------------------
-- Super Optimize / Delete Map
-- Client side only. Every change is recorded so switching OFF restores it.
-- Big maps are processed in small chunks so the game never freezes.
------------------------------------------------------------------
local function rawGet(i, p)
	return i[p]
end

local function rawSet(i, p, v)
	i[p] = v
end

-- Sets a property and remembers the old value in list
local function setProp(list, inst, prop, value)
	local ok, old = pcall(rawGet, inst, prop)
	if ok and old ~= value then
		if pcall(rawSet, inst, prop, value) then
			list[#list + 1] = { inst, prop, old }
		end
	end
end

-- True if inst belongs to a character (players and NPCs stay untouched)
local function isCharacterPart(inst)
	local p = inst.Parent
	while p and p ~= workspace do
		if p:FindFirstChildOfClass("Humanoid") then
			return true
		end
		p = p.Parent
	end
	return false
end

local function optimizeInstance(inst, list)
	if inst:IsA("BasePart") then
		if not inst:IsA("Terrain") and not isCharacterPart(inst) then
			setProp(list, inst, "Material", Enum.Material.SmoothPlastic)
			setProp(list, inst, "Reflectance", 0)
			setProp(list, inst, "CastShadow", false)
			if inst:IsA("MeshPart") then
				setProp(list, inst, "RenderFidelity", Enum.RenderFidelity.Performance)
			end
		end
	elseif
		inst:IsA("ParticleEmitter")
		or inst:IsA("Trail")
		or inst:IsA("Beam")
		or inst:IsA("Smoke")
		or inst:IsA("Fire")
		or inst:IsA("Sparkles")
		or inst:IsA("PointLight")
		or inst:IsA("SpotLight")
		or inst:IsA("SurfaceLight")
	then
		setProp(list, inst, "Enabled", false)
	end
end

local function optimizeGlobals(list)
	setProp(list, Lighting, "GlobalShadows", false)
	for _, e in ipairs(Lighting:GetChildren()) do
		if
			e:IsA("BlurEffect")
			or e:IsA("BloomEffect")
			or e:IsA("SunRaysEffect")
			or e:IsA("ColorCorrectionEffect")
			or e:IsA("DepthOfFieldEffect")
		then
			setProp(list, e, "Enabled", false)
		elseif e:IsA("Atmosphere") then
			setProp(list, e, "Density", 0)
			setProp(list, e, "Haze", 0)
		end
	end

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		setProp(list, terrain, "WaterWaveSize", 0)
		setProp(list, terrain, "WaterWaveSpeed", 0)
		setProp(list, terrain, "WaterReflectance", 0)
		if sethiddenproperty and gethiddenproperty then
			local ok, old = pcall(gethiddenproperty, terrain, "Decoration")
			if ok and old ~= false then
				pcall(sethiddenproperty, terrain, "Decoration", false)
				list[#list + 1] = {
					function()
						sethiddenproperty(terrain, "Decoration", old)
					end,
				}
			end
		end
	end

	local okR, rs = pcall(function()
		return settings().Rendering
	end)
	if okR and rs then
		setProp(list, rs, "QualityLevel", Enum.QualityLevel.Level01)
	end
end

local function hideInstance(inst, list)
	if inst:IsA("BasePart") then
		if not inst:IsA("Terrain") and not isCharacterPart(inst) then
			setProp(list, inst, "LocalTransparencyModifier", 1)
		end
	elseif inst:IsA("Decal") then
		if not isCharacterPart(inst) then
			setProp(list, inst, "Transparency", 1)
		end
	end
end

-- A feature = apply function for every instance (+ optional one-time globals)
local function makeFeature(applyFn, globalFn)
	local F = { on = false, list = {}, gen = 0, conn = nil }

	function F.enable()
		if F.on then
			return
		end
		F.on = true
		F.gen = F.gen + 1
		local gen = F.gen
		local list = F.list

		if globalFn then
			pcall(globalFn, list)
		end

		-- Things that spawn later get the same treatment
		F.conn = workspace.DescendantAdded:Connect(function(inst)
			task.defer(function()
				if F.on and F.gen == gen and inst.Parent then
					pcall(applyFn, inst, list)
				end
			end)
		end)

		task.spawn(function()
			local n = 0
			for _, inst in ipairs(workspace:GetDescendants()) do
				if not F.on or F.gen ~= gen then
					return
				end
				pcall(applyFn, inst, list)
				n = n + 1
				if n % 300 == 0 then
					task.wait()
				end
			end
		end)
	end

	function F.disable()
		if not F.on then
			return
		end
		F.on = false
		F.gen = F.gen + 1
		if F.conn then
			F.conn:Disconnect()
			F.conn = nil
		end
		local list = F.list
		F.list = {}
		task.spawn(function()
			for i = #list, 1, -1 do
				local rec = list[i]
				if type(rec[1]) == "function" then
					pcall(rec[1])
				else
					pcall(rawSet, rec[1], rec[2], rec[3])
				end
				if i % 500 == 0 then
					task.wait()
				end
			end
		end)
	end

	return F
end

local OptFeature = makeFeature(optimizeInstance, optimizeGlobals)
local MapFeature = makeFeature(hideInstance, nil)

------------------------------------------------------------------
-- GUI style helpers
------------------------------------------------------------------
local WHITE = Color3.fromRGB(255, 255, 255)
local TXT = Color3.fromRGB(240, 238, 255)
local MUTED = Color3.fromRGB(150, 145, 190)
local TRACK_OFF = Color3.fromRGB(70, 66, 100)

local C_FLY = Color3.fromRGB(0, 200, 255)
local C_FLY2 = Color3.fromRGB(130, 110, 255)
local C_SPEED = Color3.fromRGB(255, 110, 175)
local C_GREEN = Color3.fromRGB(70, 225, 125)
local C_ORANGE = Color3.fromRGB(255, 170, 60)
local C_GOLD = Color3.fromRGB(255, 205, 0)
local C_RED = Color3.fromRGB(255, 80, 90)

local FONT_BLACK = Enum.Font.GothamBlack
local FONT_BOLD = Enum.Font.GothamBold
local FONT_MED = Enum.Font.GothamMedium
local FONT_REG = Enum.Font.Gotham

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 90)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 180, 0)),
	ColorSequenceKeypoint.new(0.40, Color3.fromRGB(80, 255, 120)),
	ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 200, 255)),
	ColorSequenceKeypoint.new(0.80, Color3.fromRGB(150, 90, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 60, 90)),
})

local TITLE_GRADIENT = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(0, 225, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(180, 125, 255)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 120, 180)),
})

local function darken(c, f)
	return Color3.new(c.R * f, c.G * f, c.B * f)
end

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function stroke(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function gradient(inst, c1, c2, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rot or 90
	g.Parent = inst
	return g
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

-- Drag handle moves target. onTap runs when released without moving (a tap).
local function makeDraggable(handle, target, onTap)
	local dragging, dragStart, startPos, moved
	connect(handle.InputBegan, function(input)
		if isPress(input) then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = target.Position
			local ch
			ch = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					ch:Disconnect()
					if onTap and not moved then
						onTap()
					end
				end
			end)
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			if d.Magnitude > 6 then
				moved = true
			end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

------------------------------------------------------------------
-- GUI
------------------------------------------------------------------
local guiParent = getGuiParent()
local old = guiParent:FindFirstChild("HoangNamCuToHub")
if old then
	old:Destroy()
end

local gui = make("ScreenGui", {
	Name = "HoangNamCuToHub",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, guiParent)

local WIDTH, BAR, TABH, PAGE_H = 300, 38, 30, 246
local HEIGHT = BAR + TABH + PAGE_H
local CARD_W = WIDTH - 16

local main = make("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(WIDTH, BAR),
	Position = UDim2.new(0.5, -WIDTH / 2, 0.5, -HEIGHT / 2),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
}, gui)
corner(main, 14)
gradient(main, Color3.fromRGB(32, 22, 62), Color3.fromRGB(12, 14, 34), 90)

-- Rainbow rotating border
local rim = stroke(main, WHITE, 2.5, 0)
local rimGrad = Instance.new("UIGradient")
rimGrad.Color = RAINBOW
rimGrad.Parent = rim

-- Title bar
local TITLE_COLOR = Color3.fromRGB(40, 30, 74)
local title = make("Frame", {
	Name = "Title",
	Size = UDim2.new(1, 0, 0, BAR),
	BackgroundColor3 = TITLE_COLOR,
	BorderSizePixel = 0,
}, main)
corner(title, 14)
make("Frame", {
	Size = UDim2.new(1, 0, 0, 14),
	Position = UDim2.new(0, 0, 1, -14),
	BackgroundColor3 = TITLE_COLOR,
	BorderSizePixel = 0,
}, title)

local titleLabel = make("TextLabel", {
	Size = UDim2.new(1, -84, 1, 0),
	Position = UDim2.fromOffset(14, 0),
	BackgroundTransparency = 1,
	Text = "HoangNamCuToHub",
	TextColor3 = WHITE,
	Font = FONT_BLACK,
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
}, title)
do
	local tg = Instance.new("UIGradient")
	tg.Color = TITLE_GRADIENT
	tg.Parent = titleLabel
end

local minBtn = make("TextButton", {
	Size = UDim2.fromOffset(22, 22),
	Position = UDim2.new(1, -56, 0, 8),
	BackgroundColor3 = Color3.fromRGB(255, 189, 46),
	Text = "-",
	TextColor3 = Color3.fromRGB(70, 40, 0),
	Font = FONT_BOLD,
	TextSize = 16,
	AutoButtonColor = true,
}, title)
corner(minBtn, 11)

local closeBtn = make("TextButton", {
	Size = UDim2.fromOffset(22, 22),
	Position = UDim2.new(1, -30, 0, 8),
	BackgroundColor3 = Color3.fromRGB(255, 95, 87),
	Text = "x",
	TextColor3 = Color3.fromRGB(90, 10, 10),
	Font = FONT_BOLD,
	TextSize = 14,
	AutoButtonColor = true,
}, title)
corner(closeBtn, 11)

local content = make("Frame", {
	Name = "Content",
	Size = UDim2.new(1, 0, 1, -BAR),
	Position = UDim2.fromOffset(0, BAR),
	BackgroundTransparency = 1,
}, main)

makeDraggable(title, main, nil)

-- Floating "HN" button (shown when the menu is hidden)
local float = make("TextButton", {
	Name = "FloatHN",
	Size = UDim2.fromOffset(50, 50),
	Position = UDim2.new(0, 14, 0.4, 0),
	BackgroundColor3 = WHITE,
	Text = "",
	AutoButtonColor = false,
	Active = true,
	Visible = false,
}, gui)
corner(float, 25)
gradient(float, Color3.fromRGB(44, 32, 82), Color3.fromRGB(16, 14, 38), 90)
local floatRim = stroke(float, WHITE, 2.5, 0)
local floatGrad = Instance.new("UIGradient")
floatGrad.Color = RAINBOW
floatGrad.Parent = floatRim

local floatText = make("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "HN",
	TextColor3 = WHITE,
	Font = FONT_BLACK,
	TextSize = 20,
}, float)
do
	local fg = Instance.new("UIGradient")
	fg.Color = TITLE_GRADIENT
	fg.Rotation = 45
	fg.Parent = floatText
end

local function setMenuVisible(v)
	main.Visible = v
	float.Visible = not v
end

makeDraggable(float, float, function()
	setMenuVisible(true)
end)

-- Tabs
local tabBar = make("Frame", {
	Name = "Tabs",
	Size = UDim2.new(1, 0, 0, TABH),
	BackgroundTransparency = 1,
}, content)

local function makePage(name, visible)
	return make("Frame", {
		Name = name,
		Size = UDim2.new(1, 0, 0, PAGE_H),
		Position = UDim2.fromOffset(0, TABH),
		BackgroundTransparency = 1,
		Visible = visible,
	}, content)
end

local pageMove = makePage("PageMove", true)
local pageVisual = makePage("PageVisual", false)
local pageInfo = makePage("PageInfo", false)

local tabs = {}
local function selectTab(idx)
	for i, t in ipairs(tabs) do
		local active = (i == idx)
		t.page.Visible = active
		t.btn.TextColor3 = active and WHITE or MUTED
		if active then
			t.grad.Color = ColorSequence.new(t.accent, darken(t.accent, 0.55))
		else
			t.grad.Color = ColorSequence.new(Color3.fromRGB(52, 46, 92), Color3.fromRGB(36, 32, 66))
		end
	end
end

local function makeTab(idx, text, x, page, accent)
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(90, 26),
		Position = UDim2.fromOffset(x, 2),
		BackgroundColor3 = WHITE,
		Text = text,
		TextColor3 = MUTED,
		Font = FONT_BOLD,
		TextSize = 13,
		AutoButtonColor = false,
	}, tabBar)
	corner(btn, 8)
	local grad = gradient(btn, WHITE, WHITE, 90)
	tabs[idx] = { btn = btn, grad = grad, page = page, accent = accent }
	connect(btn.Activated, function()
		selectTab(idx)
	end)
end

makeTab(1, "Move", 8, pageMove, C_FLY)
makeTab(2, "Visual", 105, pageVisual, C_GREEN)
makeTab(3, "Info", 202, pageInfo, C_GOLD)
selectTab(1)

-- Card with colored side bar
local function makeCard(parent, y, h, accent)
	local card = make("Frame", {
		Size = UDim2.fromOffset(CARD_W, h),
		Position = UDim2.fromOffset(8, y),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, parent)
	corner(card, 10)
	gradient(card, Color3.fromRGB(48, 41, 88), Color3.fromRGB(30, 27, 58), 90)
	stroke(card, accent, 1.2, 0.5)
	local bar = make("Frame", {
		Size = UDim2.new(0, 4, 1, 0),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, card)
	gradient(bar, accent, darken(accent, 0.55), 90)
	return card
end

-- Switch (label on the left, sliding switch on the right)
local function makeSwitch(card, y, text, accent, onChange)
	make("TextLabel", {
		Size = UDim2.fromOffset(160, 28),
		Position = UDim2.fromOffset(14, y),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = TXT,
		Font = FONT_MED,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card)

	local track = make("TextButton", {
		Size = UDim2.fromOffset(46, 24),
		Position = UDim2.fromOffset(CARD_W - 14 - 46, y + 2),
		BackgroundColor3 = TRACK_OFF,
		Text = "",
		AutoButtonColor = false,
	}, card)
	corner(track, 12)

	local knob = make("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, track)
	corner(knob, 9)

	local on = false
	local function set(v)
		on = v
		TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
			Position = UDim2.fromOffset(on and 25 or 3, 3),
		}):Play()
		TweenService:Create(track, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
			BackgroundColor3 = on and accent or TRACK_OFF,
		}):Play()
		onChange(on)
	end
	connect(track.Activated, function()
		set(not on)
	end)
	return set
end

-- Glossy colored button
local function makeButton(parent, x, y, w, h, text, accent, textSize)
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(w, h),
		Position = UDim2.fromOffset(x, y),
		BackgroundColor3 = WHITE,
		Text = text,
		TextColor3 = WHITE,
		Font = FONT_BOLD,
		TextSize = textSize or 16,
		AutoButtonColor = true,
	}, parent)
	corner(btn, 8)
	gradient(btn, accent, darken(accent, 0.6), 90)
	return btn
end

-- Stepper: label, [-] [textbox] [+]
local function makeStepper(card, y, labelText, accent, initial, step, onChange)
	make("TextLabel", {
		Size = UDim2.fromOffset(84, 28),
		Position = UDim2.fromOffset(14, y),
		BackgroundTransparency = 1,
		Text = labelText,
		TextColor3 = TXT,
		Font = FONT_MED,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card)

	local minus = makeButton(card, 102, y, 30, 28, "-", accent, 18)

	local box = make("TextBox", {
		Size = UDim2.fromOffset(100, 28),
		Position = UDim2.fromOffset(136, y),
		BackgroundColor3 = Color3.fromRGB(20, 18, 42),
		Text = tostring(initial),
		PlaceholderText = "number",
		PlaceholderColor3 = MUTED,
		TextColor3 = accent,
		Font = FONT_BOLD,
		TextSize = 15,
		ClearTextOnFocus = false,
	}, card)
	corner(box, 8)
	stroke(box, accent, 1, 0.4)

	local plus = makeButton(card, 240, y, 30, 28, "+", accent, 18)

	local value = initial
	local function apply(n)
		value = sanitize(n, value)
		box.Text = tostring(value)
		onChange(value)
	end
	connect(box.FocusLost, function()
		apply(box.Text)
	end)
	connect(minus.Activated, function()
		apply(value - step)
	end)
	connect(plus.Activated, function()
		apply(value + step)
	end)
end

-- Hold button (for Up / Down on mobile)
local function makeHold(card, x, y, w, text, accent, key)
	local btn = makeButton(card, x, y, w, 28, text, accent, 14)
	connect(btn.InputBegan, function(input)
		if isPress(input) then
			State[key] = true
			local ch
			ch = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					State[key] = false
					ch:Disconnect()
				end
			end)
		end
	end)
	connect(btn.InputEnded, function(input)
		if isPress(input) then
			State[key] = false
		end
	end)
end

------------------------------------------------------------------
-- Tab 1 (Move): Fly card + Speed card
------------------------------------------------------------------
local flyCard = makeCard(pageMove, 8, 112, C_FLY)

local setFly = makeSwitch(flyCard, 8, "Fly", C_FLY, function(on)
	State.Fly = on
	if on then
		startFly()
	else
		stopFly()
	end
end)

makeStepper(flyCard, 42, "Fly Speed", C_FLY, State.FlySpeed, 10, function(v)
	State.FlySpeed = v
end)

local HOLD_W = (CARD_W - 28 - 8) / 2
makeHold(flyCard, 14, 76, HOLD_W, "Up (hold)", C_FLY, "Up")
makeHold(flyCard, 14 + HOLD_W + 8, 76, HOLD_W, "Down (hold)", C_FLY2, "Down")

local speedCard = makeCard(pageMove, 128, 110, C_SPEED)

makeSwitch(speedCard, 8, "Speed", C_GREEN, function(on)
	if on then
		local hum = getHum()
		State.OrigSpeed = hum and hum.WalkSpeed or 16
		State.Speed = true
		bindHumanoid(hum)
	else
		State.Speed = false
		local hum = getHum()
		if hum then
			hum.WalkSpeed = State.OrigSpeed
		end
	end
end)

makeSwitch(speedCard, 40, "CFrame Speed", C_ORANGE, function(on)
	State.CSpeed = on
end)

makeStepper(speedCard, 74, "Speed", C_SPEED, State.WalkSpeed, 10, function(v)
	State.WalkSpeed = v
end)

------------------------------------------------------------------
-- Tab 2 (Visual): Super Optimize, Delete Map, FPS, Clear Terrain
------------------------------------------------------------------
local visCard = makeCard(pageVisual, 8, 146, C_GREEN)

makeSwitch(visCard, 8, "Super Optimize", C_GREEN, function(on)
	if on then
		OptFeature.enable()
	else
		OptFeature.disable()
	end
end)

makeSwitch(visCard, 40, "Delete Map", C_ORANGE, function(on)
	if on then
		MapFeature.enable()
	else
		MapFeature.disable()
	end
end)

make("TextLabel", {
	Size = UDim2.fromOffset(84, 28),
	Position = UDim2.fromOffset(14, 74),
	BackgroundTransparency = 1,
	Text = "FPS",
	TextColor3 = TXT,
	Font = FONT_MED,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
}, visCard)

local fpsLabel = make("TextLabel", {
	Size = UDim2.fromOffset(100, 28),
	Position = UDim2.fromOffset(CARD_W - 14 - 100, 74),
	BackgroundTransparency = 1,
	Text = "--",
	TextColor3 = C_GREEN,
	Font = FONT_BOLD,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Right,
}, visCard)

local CLEAR_TEXT = "Clear Terrain (rejoin to undo)"
local clearBtn = makeButton(visCard, 14, 108, CARD_W - 28, 30, CLEAR_TEXT, C_SPEED, 13)
local pendingClear = false
connect(clearBtn.Activated, function()
	if pendingClear then
		pendingClear = false
		pcall(function()
			workspace.Terrain:Clear()
		end)
		clearBtn.Text = "Terrain cleared"
		task.delay(2, function()
			clearBtn.Text = CLEAR_TEXT
		end)
	else
		pendingClear = true
		clearBtn.Text = "Tap again to confirm"
		task.delay(3, function()
			if pendingClear then
				pendingClear = false
				clearBtn.Text = CLEAR_TEXT
			end
		end)
	end
end)

make("TextLabel", {
	Size = UDim2.new(1, -24, 0, 44),
	Position = UDim2.fromOffset(12, 162),
	BackgroundTransparency = 1,
	Text = "Delete Map hides the map (players stay visible) and you still stand on it. Only you see these changes. Switch OFF to restore.",
	TextColor3 = MUTED,
	Font = FONT_REG,
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, pageVisual)

------------------------------------------------------------------
-- Tab 3 (Info): game, username, uptime, Stop Script
------------------------------------------------------------------
local infoCard = makeCard(pageInfo, 8, 150, C_GOLD)

local function caption(y, text)
	make("TextLabel", {
		Size = UDim2.fromOffset(CARD_W - 28, 14),
		Position = UDim2.fromOffset(14, y),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = MUTED,
		Font = FONT_BOLD,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, infoCard)
end

caption(8, "GAME")
local gameLabel = make("TextLabel", {
	Size = UDim2.fromOffset(CARD_W - 28, 34),
	Position = UDim2.fromOffset(14, 22),
	BackgroundTransparency = 1,
	Text = "Loading...",
	TextColor3 = TXT,
	Font = FONT_BOLD,
	TextSize = 14,
	TextWrapped = true,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, infoCard)

caption(60, "ROBLOX USERNAME")
local userText = "@" .. player.Name
if player.DisplayName ~= player.Name then
	userText = userText .. "  (" .. player.DisplayName .. ")"
end
make("TextLabel", {
	Size = UDim2.fromOffset(CARD_W - 28, 20),
	Position = UDim2.fromOffset(14, 74),
	BackgroundTransparency = 1,
	Text = userText,
	TextColor3 = C_FLY,
	Font = FONT_BOLD,
	TextSize = 15,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
}, infoCard)

caption(100, "UPTIME (since script started)")
local uptimeLabel = make("TextLabel", {
	Size = UDim2.fromOffset(CARD_W - 28, 28),
	Position = UDim2.fromOffset(14, 114),
	BackgroundTransparency = 1,
	Text = "00:00:00",
	TextColor3 = C_GREEN,
	Font = Enum.Font.RobotoMono,
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
}, infoCard)

-- Game name (needs one web request, so it loads in the background)
task.spawn(function()
	local name
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
		name = info.Name
	else
		name = game.Name
	end
	if gameLabel and gameLabel.Parent then
		gameLabel.Text = name
	end
end)

-- Stop Script (two taps so it cannot be pressed by accident)
local STOP_TEXT = "Stop Script"
local stopBtn = makeButton(pageInfo, 8, 166, CARD_W, 34, STOP_TEXT, C_RED, 15)
local pendingStop = false
connect(stopBtn.Activated, function()
	if pendingStop then
		cleanup()
	else
		pendingStop = true
		stopBtn.Text = "Tap again to stop"
		task.delay(3, function()
			if pendingStop and stopBtn.Parent then
				pendingStop = false
				stopBtn.Text = STOP_TEXT
			end
		end)
	end
end)

make("TextLabel", {
	Size = UDim2.new(1, -24, 0, 30),
	Position = UDim2.fromOffset(12, 206),
	BackgroundTransparency = 1,
	Text = "Stop Script closes the menu, turns every feature off and restores the game.",
	TextColor3 = MUTED,
	Font = FONT_REG,
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, pageInfo)

------------------------------------------------------------------
-- Minimize / hide / keyboard / animation
------------------------------------------------------------------
local minimized = false
connect(minBtn.Activated, function()
	minimized = not minimized
	local info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	if minimized then
		local tw = TweenService:Create(main, info, { Size = UDim2.fromOffset(WIDTH, BAR) })
		tw:Play()
		tw.Completed:Connect(function()
			if minimized then
				content.Visible = false
			end
		end)
	else
		content.Visible = true
		TweenService:Create(main, info, { Size = UDim2.fromOffset(WIDTH, HEIGHT) }):Play()
	end
	minBtn.Text = minimized and "+" or "-"
end)

-- Red x: hide the menu, the floating HN button appears
connect(closeBtn.Activated, function()
	setMenuVisible(false)
end)

connect(UserInputService.InputBegan, function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		setFly(not State.Fly)
	elseif input.KeyCode == Enum.KeyCode.RightShift then
		setMenuVisible(not main.Visible)
	end
end)

-- Rainbow borders + FPS counter + uptime
local anim = 0
local fpsAcc, fpsN = 0, 0
local lastUp = -1
connect(RunService.RenderStepped, function(dt)
	anim = anim + dt
	local rot = (anim * 80) % 360
	rimGrad.Rotation = rot
	floatGrad.Rotation = rot

	fpsAcc = fpsAcc + dt
	fpsN = fpsN + 1
	if fpsAcc >= 0.5 then
		fpsLabel.Text = tostring(math.floor(fpsN / fpsAcc + 0.5))
		fpsAcc, fpsN = 0, 0
	end

	local up = os.time() - startTime
	if up ~= lastUp then
		lastUp = up
		uptimeLabel.Text = string.format("%02d:%02d:%02d", math.floor(up / 3600), math.floor((up % 3600) / 60), up % 60)
	end
end)

-- Open animation
TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
}):Play()

------------------------------------------------------------------
-- Stop the script completely (restores everything that was changed)
------------------------------------------------------------------
function cleanup()
	State.Fly = false
	State.CSpeed = false
	State.Up = false
	State.Down = false
	stopFly()
	pcall(function()
		RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
	end)
	OptFeature.disable()
	MapFeature.disable()
	if speedConn then
		speedConn:Disconnect()
		speedConn = nil
	end
	if State.Speed then
		State.Speed = false
		local hum = getHum()
		if hum then
			hum.WalkSpeed = State.OrigSpeed
		end
	end
	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	connections = {}
	if gui then
		gui:Destroy()
	end
	env.HoangNamCuToHubCleanup = nil
end

env.HoangNamCuToHubCleanup = cleanup

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = "HoangNamCuToHub",
		Text = "v5 loaded! Move / Visual / Info ready.",
		Duration = 4,
	})
end)
