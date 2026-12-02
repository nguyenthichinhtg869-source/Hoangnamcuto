--[[
    HoangNamCuToHub
    Features: Fly (adjustable speed) + Player Speed (adjustable, no cap)
    Uses only standard Roblox APIs, so it works on Delta and other executors.
    Controls:
      PC     : F = toggle Fly | WASD = move | Space/E = up | Q/Ctrl = down
      Mobile : joystick to move, hold the Up / Down buttons in the menu
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

-- Clean up an older copy if the script is executed twice
if env.HoangNamCuToHubCleanup then
	pcall(env.HoangNamCuToHubCleanup)
end

------------------------------------------------------------------
-- State
------------------------------------------------------------------
local State = {
	Fly = false,
	FlySpeed = 60,
	Speed = false,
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
-- Fly
------------------------------------------------------------------
local flyBV, flyBG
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

local function stopFly()
	if flyBV then
		flyBV:Destroy()
		flyBV = nil
	end
	if flyBG then
		flyBG:Destroy()
		flyBG = nil
	end
	local hum = getHum()
	if hum then
		hum.PlatformStand = false
	end
end

local function startFly()
	local root, hum = getRoot(), getHum()
	if not root or not hum then
		return
	end
	stopFly()

	flyBV = Instance.new("BodyVelocity")
	flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	flyBV.Velocity = Vector3.new(0, 0, 0)
	flyBV.Parent = root

	flyBG = Instance.new("BodyGyro")
	flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	flyBG.P = 90000
	flyBG.D = 500
	flyBG.CFrame = root.CFrame
	flyBG.Parent = root

	hum.PlatformStand = true
end

connect(RunService.RenderStepped, function()
	if not State.Fly then
		return
	end
	local hum, root = getHum(), getRoot()
	local cam = workspace.CurrentCamera
	if not hum or not root or not cam then
		return
	end
	if not flyBV or flyBV.Parent ~= root or not flyBG or flyBG.Parent ~= root then
		startFly()
	end
	if not flyBV then
		return
	end

	local mv = getMoveVector()
	local dir = cam.CFrame.LookVector * (-mv.Z) + cam.CFrame.RightVector * mv.X
	dir = dir + Vector3.new(0, getVertical(), 0)
	if dir.Magnitude > 1 then
		dir = dir.Unit
	end

	flyBV.Velocity = dir * State.FlySpeed
	flyBG.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
end)

------------------------------------------------------------------
-- Player speed (re-applied every frame so games cannot reset it)
------------------------------------------------------------------
connect(RunService.Heartbeat, function()
	if State.Speed then
		local hum = getHum()
		if hum and hum.WalkSpeed ~= State.WalkSpeed then
			hum.WalkSpeed = State.WalkSpeed
		end
	end
end)

------------------------------------------------------------------
-- GUI
------------------------------------------------------------------
local COLOR_BG = Color3.fromRGB(22, 22, 30)
local COLOR_BAR = Color3.fromRGB(34, 34, 46)
local COLOR_BTN = Color3.fromRGB(48, 48, 64)
local COLOR_ON = Color3.fromRGB(46, 160, 87)
local COLOR_OFF = Color3.fromRGB(170, 50, 60)
local COLOR_GOLD = Color3.fromRGB(255, 205, 0)
local COLOR_TEXT = Color3.fromRGB(235, 235, 245)

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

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

local WIDTH, HEIGHT, BAR = 300, 290, 34

local main = make("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
	Position = UDim2.new(0.5, -WIDTH / 2, 0.5, -HEIGHT / 2),
	BackgroundColor3 = COLOR_BG,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
}, gui)
corner(main, 12)

local title = make("Frame", {
	Name = "Title",
	Size = UDim2.new(1, 0, 0, BAR),
	BackgroundColor3 = COLOR_BAR,
	BorderSizePixel = 0,
}, main)
corner(title, 12)

make("TextLabel", {
	Size = UDim2.new(1, -80, 1, 0),
	Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1,
	Text = "HoangNamCuToHub",
	TextColor3 = COLOR_GOLD,
	Font = Enum.Font.SourceSansBold,
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
}, title)

local minBtn = make("TextButton", {
	Size = UDim2.fromOffset(28, 24),
	Position = UDim2.new(1, -66, 0, 5),
	BackgroundColor3 = COLOR_BTN,
	Text = "-",
	TextColor3 = COLOR_TEXT,
	Font = Enum.Font.SourceSansBold,
	TextSize = 20,
	AutoButtonColor = true,
}, title)
corner(minBtn, 6)

local closeBtn = make("TextButton", {
	Size = UDim2.fromOffset(28, 24),
	Position = UDim2.new(1, -34, 0, 5),
	BackgroundColor3 = COLOR_OFF,
	Text = "X",
	TextColor3 = COLOR_TEXT,
	Font = Enum.Font.SourceSansBold,
	TextSize = 16,
	AutoButtonColor = true,
}, title)
corner(closeBtn, 6)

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

-- Toggle button
local function makeToggle(text, y, onChange)
	local btn = make("TextButton", {
		Size = UDim2.new(1, -24, 0, 36),
		Position = UDim2.fromOffset(12, y),
		BackgroundColor3 = COLOR_OFF,
		Text = text .. ": OFF",
		TextColor3 = COLOR_TEXT,
		Font = Enum.Font.SourceSansBold,
		TextSize = 20,
		AutoButtonColor = true,
	}, content)
	corner(btn, 8)

	local on = false
	local function set(v)
		on = v
		btn.Text = text .. ": " .. (on and "ON" or "OFF")
		btn.BackgroundColor3 = on and COLOR_ON or COLOR_OFF
		onChange(on)
	end
	connect(btn.Activated, function()
		set(not on)
	end)
	return set
end

-- Stepper: label, [-] [textbox] [+]
local function makeStepper(labelText, y, initial, step, onChange)
	make("TextLabel", {
		Size = UDim2.fromOffset(90, 32),
		Position = UDim2.fromOffset(12, y),
		BackgroundTransparency = 1,
		Text = labelText,
		TextColor3 = COLOR_TEXT,
		Font = Enum.Font.SourceSansBold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, content)

	local minus = make("TextButton", {
		Size = UDim2.fromOffset(32, 32),
		Position = UDim2.fromOffset(106, y),
		BackgroundColor3 = COLOR_BTN,
		Text = "-",
		TextColor3 = COLOR_TEXT,
		Font = Enum.Font.SourceSansBold,
		TextSize = 22,
	}, content)
	corner(minus, 6)

	local box = make("TextBox", {
		Size = UDim2.fromOffset(110, 32),
		Position = UDim2.fromOffset(142, y),
		BackgroundColor3 = COLOR_BAR,
		Text = tostring(initial),
		PlaceholderText = "number",
		TextColor3 = COLOR_GOLD,
		Font = Enum.Font.SourceSansBold,
		TextSize = 18,
		ClearTextOnFocus = false,
	}, content)
	corner(box, 6)

	local plus = make("TextButton", {
		Size = UDim2.fromOffset(32, 32),
		Position = UDim2.fromOffset(256, y),
		BackgroundColor3 = COLOR_BTN,
		Text = "+",
		TextColor3 = COLOR_TEXT,
		Font = Enum.Font.SourceSansBold,
		TextSize = 22,
	}, content)
	corner(plus, 6)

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

-- Fly toggle + speed
local setFly = makeToggle("Fly", 10, function(on)
	State.Fly = on
	if on then
		startFly()
	else
		stopFly()
	end
end)

makeStepper("Fly Speed", 54, State.FlySpeed, 10, function(v)
	State.FlySpeed = v
end)

-- Up / Down (hold) for mobile
local function holdButton(text, x, key)
	local btn = make("TextButton", {
		Size = UDim2.new(0.5, -18, 0, 34),
		Position = UDim2.new(x, x == 0 and 12 or 6, 0, 96),
		BackgroundColor3 = COLOR_BTN,
		Text = text,
		TextColor3 = COLOR_TEXT,
		Font = Enum.Font.SourceSansBold,
		TextSize = 18,
		AutoButtonColor = true,
	}, content)
	corner(btn, 8)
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
holdButton("Up (hold)", 0, "Up")
holdButton("Down (hold)", 0.5, "Down")

-- Speed toggle + value
local setSpeed = makeToggle("Speed", 144, function(on)
	if on then
		local hum = getHum()
		State.OrigSpeed = hum and hum.WalkSpeed or 16
		State.Speed = true
	else
		State.Speed = false
		local hum = getHum()
		if hum then
			hum.WalkSpeed = State.OrigSpeed
		end
	end
end)

makeStepper("Speed", 188, State.WalkSpeed, 10, function(v)
	State.WalkSpeed = v
end)

make("TextLabel", {
	Size = UDim2.new(1, -24, 0, 32),
	Position = UDim2.fromOffset(12, 228),
	BackgroundTransparency = 1,
	Text = "Type any number in the box, no limit. PC: F = Fly",
	TextColor3 = Color3.fromRGB(150, 150, 170),
	Font = Enum.Font.SourceSans,
	TextSize = 14,
	TextWrapped = true,
}, content)

-- Minimize
local minimized = false
connect(minBtn.Activated, function()
	minimized = not minimized
	content.Visible = not minimized
	main.Size = UDim2.fromOffset(WIDTH, minimized and BAR or HEIGHT)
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

------------------------------------------------------------------
-- Close / cleanup
------------------------------------------------------------------
local function cleanup()
	State.Fly = false
	State.Up = false
	State.Down = false
	stopFly()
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
		Text = "Loaded! Fly + Speed ready.",
		Duration = 4,
	})
end)
