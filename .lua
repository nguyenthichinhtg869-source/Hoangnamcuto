--[[
    HoangNamCuToHub v3
    Fly (CFrame based) + Player Speed (WalkSpeed lock + optional CFrame speed)
    Colorful animated menu: rainbow border, switches, gradient cards.
    Uses only standard Roblox APIs, so it works on Delta and other executors.
    Controls:
      PC     : F = toggle Fly | WASD = move | Space/E = up | Q/Ctrl = down
      Mobile : joystick to move, hold the Up / Down buttons in the menu
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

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

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 90)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 180, 0)),
	ColorSequenceKeypoint.new(0.40, Color3.fromRGB(80, 255, 120)),
	ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 200, 255)),
	ColorSequenceKeypoint.new(0.80, Color3.fromRGB(150, 90, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 60, 90)),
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

local WIDTH, HEIGHT, BAR = 300, 306, 38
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
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
}, title)

local minBtn = make("TextButton", {
	Size = UDim2.fromOffset(22, 22),
	Position = UDim2.new(1, -56, 0, 8),
	BackgroundColor3 = Color3.fromRGB(255, 189, 46),
	Text = "-",
	TextColor3 = Color3.fromRGB(70, 40, 0),
	Font = Enum.Font.GothamBold,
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
	Font = Enum.Font.GothamBold,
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

-- Drag (mouse + touch)
do
	local dragging, dragStart, startPos
	connect(title.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			local changed
			changed = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					changed:Disconnect()
				end
			end)
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- Card with colored side bar
local function makeCard(y, h, accent)
	local card = make("Frame", {
		Size = UDim2.fromOffset(CARD_W, h),
		Position = UDim2.fromOffset(8, y),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, content)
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
		Font = Enum.Font.GothamBold,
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
local function makeButton(card, x, y, w, h, text, accent, textSize)
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(w, h),
		Position = UDim2.fromOffset(x, y),
		BackgroundColor3 = WHITE,
		Text = text,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = textSize or 16,
		AutoButtonColor = true,
	}, card)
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
		Font = Enum.Font.GothamBold,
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
		Font = Enum.Font.GothamBold,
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
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			State[key] = true
		end
	end)
	connect(btn.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			State[key] = false
		end
	end)
end

------------------------------------------------------------------
-- Card 1: Fly
------------------------------------------------------------------
local flyCard = makeCard(8, 112, C_FLY)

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

------------------------------------------------------------------
-- Card 2: Speed
------------------------------------------------------------------
local speedCard = makeCard(128, 110, C_SPEED)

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

make("TextLabel", {
	Size = UDim2.new(1, -16, 0, 18),
	Position = UDim2.fromOffset(8, 244),
	BackgroundTransparency = 1,
	Text = "PC: F = Fly  |  Space/E up  |  Q/Ctrl down",
	TextColor3 = MUTED,
	Font = Enum.Font.Gotham,
	TextSize = 12,
}, content)

------------------------------------------------------------------
-- Minimize / keyboard / animation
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

-- Keyboard shortcut: F toggles Fly
connect(UserInputService.InputBegan, function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		setFly(not State.Fly)
	end
end)

-- Rainbow border + color-cycling title
connect(RunService.RenderStepped, function()
	local t = os.clock()
	rimGrad.Rotation = (t * 80) % 360
	titleLabel.TextColor3 = Color3.fromHSV((t * 0.2) % 1, 0.6, 1)
end)

-- Open animation
TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
}):Play()

------------------------------------------------------------------
-- Close / cleanup
------------------------------------------------------------------
local function cleanup()
	State.Fly = false
	State.CSpeed = false
	State.Up = false
	State.Down = false
	stopFly()
	pcall(function()
		RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
	end)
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
closeBtn.Activated:Connect(cleanup)

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = "HoangNamCuToHub",
		Text = "v3 loaded! Fly + Speed ready.",
		Duration = 4,
	})
end)
