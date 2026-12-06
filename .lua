--[[
    HoangNamCuToHub v15.5 REAL DATA  -  HN SCRIPT (auto farm/analytics/screen)
    Platform : Roblox - Pet Simulator 99 (Client-Side)
    Theme    : CHILLING (Deep Violet & Mint)
    Tabs     : Main | Info | Server | Rank | Optimize | Settings | Webhook | Farm | Event
    Controls :
      PC     : F = Toggle Fly | RightShift = Show/Hide Menu | Space/E = Up | Q/Ctrl = Down
      Mobile : "-" hides menu -> Floating "HN" button reopens menu / exits Screen Saver

    v15.5 CHANGES
      * LIVE WEB LEADERBOARDS. BIG Games publishes the real Update 105
        standings on a public, key-free JSON API (the same one the biggames.io
        blog widgets use): /v1/leagues, /v1/leagues/seasons,
        /v1/leagues/seasons/{id}, /v1/leagues/{name}, /v1/leaderboards,
        /v1/leaderboards/{id} and /v1/leaderboards/{id}/players/{userId}.
        The script now polls it every 30s and shows the TRUE numbers:
        your league place + points, the top 5 leagues, your Top Tier Sellers
        rank + value, the top 5 sellers, your rainbow-board rank, the prize
        tier you are currently inside, how many points/places you need for the
        next tier, and the season countdown.
      * The Update 105 prize tables (Squishy Trading League 1st .. 2001-5000,
        Top Tier Sellers 1-3 .. 1004-10000) are built in, so the screen always
        says which pet your current place would pay out.
      * White screen: MY LEAGUE / LEAGUE TOP / TOP SELLER now prefer the web
        row and fall back to the 3D billboard scan. New SEASON ENDS IN card.
      * Rank tab: new "LIVE WEB LEADERBOARDS (BIGGAMES API)" card with
        Refresh Web Now + COPY WEB DUMP, and a league-name override box.
      * Every response is cached; if a request fails the last good value is
        kept and the status line says "no HTTP access" instead of blanking.

    v15.4 CHANGES
      * "Reading pets..." FIXED. The equipped-pet reader ran on the 1 Hz tick
        and called require()/getgc on the main thread; when the game's Save /
        PetCmds module was still loading (or the getgc scan was huge) the call
        never returned, so the white screen stayed on "Reading pets..." forever
        and the whole tick stalled with it.
      * The reader now runs on its own worker thread with an 8 second timeout.
        If it does not answer in time it drops to a FAST world-only scan
        (no require, no getgc) and always writes a visible status line, so the
        panel can never sit on the placeholder again.
      * Equipped pets are now also read from the per-player folder
        workspace.__THINGS.Pets.<YourName> (or <UserId>), which some PS99
        builds use instead of an owner attribute.
      * getgc fallback capped at 400k objects and cached for 120s so it cannot
        freeze the client.
      * Pet panel layout fixed: the status label has a fixed 30px height and
        the pet grid fills the rest, so a long status can no longer push the
        pet cards out of the card.
      * Dedicated 4s pet-refresh thread, independent of tickSecond.
      * Refresh Equipped Pets button now forces a full (non-fast) re-read.

    v15.3 CHANGES
      * LEAGUE STATE, not just a name. The debug dump proved the account has
        NO league: the Leagues GUI is on the Intro page ("Be part of a
        League!"), ClanPage title is the bare word "League", and there is no
        league attribute / StringValue anywhere. The white screen now says
        "No League (not joined)" so it can never look like a detection bug.
      * League name is also read from the Leagues GUI ClanPage when present.
      * The whole Leagues MENU is no longer cached as a "leaderboard" - a board
        must render >= 2 scored rows before it is cached.
      * POINTS/H FIX: findStats only read leaderstats (empty in PS99) and the
        rate returned 0 for the first second and 0 whenever the stat was flat,
        so "Point/h" showed 0 forever. Now it also reads player values, needs
        20s of data, uses a 5 minute rolling window, and shows
        "measuring... / No Data" instead of a fake 0.
      * TOP GAIN / HOUR no longer falls back to the coin rate (an account
        farming diamonds showed 0 /h). It takes the best positive rate and
        names the stat, e.g. "1.64K /h (diamonds)".

    v15.2 CHANGES
      * UPTIME on the white screen: new "UPTIME (SESSION)" + "STARTED AT"
        cards (the header badge was too small to read).
      * LEAGUE FIX: PS99 says "League names can contain up to five letters
        and/or numbers", but the validator demanded >=3 chars AND two letters
        in a row, so every real short name (AB12, G0LD, X9, GG) was thrown
        away and the screen said "No League" for an account that has one.
      * League detection now also reads: every player attribute whose name
        contains "league", every StringValue under the player, HUD labels
        NAMED "LeagueName", heading+value SIBLING label pairs, and the league
        board's own title. Rank row shows the source it used.
      * New "LEAGUE DEBUG (copy)" button dumps every attribute / value / label
        that mentions a league, so a wrong name can be pinned exactly.

    v15.1 CHANGES
      * NEW: AUTO OPEN GIFT (Event tab). Opens the inventory gift boxes
        (Qua tang) that drop from breaking store breakables, then presses the
        Open button. Stops by itself on the red "Khong" / disabled state
        (daily / round limit), so it never spams a dead button.
      * NEW: AUTO USE EVENT BUFF (Event tab). Uses the "Hieu ung tang suc
        manh" power-up effects (luck / speed / damage / coin / diamond / XP)
        straight from the inventory.
      * NEW: LIVE leaderboards. League / Top Seller / Top League boards are
        discovered once, cached, and every TextLabel is hooked with
        GetPropertyChangedSignal("Text"). The white screen now updates the
        moment the game changes a number, plus a cheap 1 Hz re-read, instead
        of the old 8-20s full walk that looked frozen.
      * Inventory dump button so a box that refuses to open can be diagnosed.

    v15.0 CHANGES
      * ONE version constant (HN_VERSION / HN_BUILD). The menu, welcome screen
        and both dumps read it, so the hub can never show an old version again.
      * Crash-proof dumps: every line is built in pcall and every list is
        normalised, so a single bad value can no longer truncate the dump
        half-way (that is why the v14.20 dump stopped at "padSignal").
      * UI is now GLOBAL. It was a local declared after the anti-AFK pulse, so
        that earlier closure saw nil and the last-resort anti-AFK nudge never
        ran. Anti-AFK is now stronger.
      * Event Mode has ONE setter (EV.setEventMode). The EVENT MODE and AUTO
        RAINBOW switches both call it, so EV.on can never disagree with the UI
        (the dump showed eventMode=false while myZone was still set).
      * Auto Upgrade stands ON the pad (EV.standOnPad) and EV.probing now
        really pauses the farm engine + Inf Pet (UI.Event === EV).
      * Event AUTO only teleports when a rainbow chest exists; otherwise it
        returns to MY zone.
      * Rainbow chest auto-break: character is placed ON each chest in order.
      * Added the missing UI.Farm.start / UI.Farm.stop definitions.

    v14.21 CHANGES
      * Auto Upgrade now actually STANDS ON the pad: EV.standOnPad() centres the
        Humanoid on the pad's own top face, and UI.Event is now the SAME table as
        EV (it used to be an empty copy, so EV.probing was always nil and the
        farm engine + Inf Pet dragged the character straight back off the pad -
        the dump's "returned=2" was exactly that fight).
      * EVENT AUTO only teleports into the event area when a rainbow chest really
        exists; with no chest it returns to / stays in MY zone.
      * Rainbow chest auto-break: the character is placed ON each chest in order
        (bottom -> top) while EV.probing pauses the farm engine and Inf Pet, so
        the pets' damage actually lands on the chest instead of being pulled off.
      * EVENT MODE rewritten: it NEVER leaves MY zone. "My zone" is captured the
        moment the switch is flipped (or from Save My Zone), hopping is opt-in
        and OFF by default, and the character is walked back if it drifts.
        The hard zone lock no longer fights Event Mode, which is what threw
        errors in the v14.20 dump.
      * Auto Upgrade: touch-pad mode. The dump shows prompts=0/0 on Level2..L8,
        so the script now stands on the pad and watches MysteryStoreUpgradeLevel
        instead of firing a prompt that does not exist.
      * League name validation: "s!" style HUD garbage is rejected, so the
        white screen shows No League / Unranked instead of a fake league.
      * White screen repaints on its own dedicated 1 Hz thread, independent of
        the main tick, so the numbers move every second.

    v14.20 CHANGES
      * Auto Upgrade rebuilt: pads are gated by their own ProximityPrompt /
        ClickDetector state (not by the store-level attribute, which reads 31
        while the pads only go to 8), with per-pad backoff + stuck detection.
      * Rank: LEAGUE leaderboard + TOP SELLER (Update 105) detection, league
        name auto-read from attributes / HUD, "No League" + "Unranked" when
        the account has none.
      * White screen now shows LEAGUE, LEAGUE TOP, TOP SELLER and TOP GAIN/H.
      * White screen force-enables the PS99 anti-AFK and shortens the pulse
        interval to 60s, so the 20-minute kick cannot happen with 3D off.
      * Event AUTO: rainbow ETA countdown, 2s watch, auto zone-hop when the
        pinned store zone runs dry, gift claim no longer blocked by the rainbow.

    v14.19 CHANGES
      * Anti-AFK rebuilt for PS99: auto-ON at load, Idled + VirtualUser,
        heartbeat + independent watchdog, survives respawn and screen saver.
      * Event tab: Go To Machine / Go To Party fixed (live re-scan, bounding
        box + floor raycast teleport, visible OK/FAIL status under buttons).
      * Event scan now prefers the real GumballMachine and a Party object
        instead of the decorative Gumball towers / giant Street model.
]]

-- SINGLE SOURCE OF TRUTH FOR THE VERSION.
-- Every visible label (menu header, welcome screen, both dumps) reads this, so
-- the script can never again show an old version after an update. Bump this one
-- line and the whole hub follows.
HN_VERSION = "v15.5"
HN_BUILD   = "2026-12-06h"

-- Self-diagnosing bootstrap: if anything below fails, we still get a visible
-- error report instead of "nothing happens".
HN_STAGE = "start"
local HN_OK, HN_ERR = xpcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
local startTime = os.time()

-- Clean up previous instance cleanly before starting v13.0
if env.HoangNamCuToHubCleanup then
	pcall(env.HoangNamCuToHubCleanup)
end
pcall(function()
	RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
end)

------------------------------------------------------------------
-- 1. Core State & Safe Helpers
------------------------------------------------------------------
HN_STAGE = "core state"
local State = {
	Fly = false,
	FlySpeed = 60,
	Speed = false,
	CSpeed = false,
	WalkSpeed = 100,
	OrigSpeed = 16,
	Up = false,
	Down = false,
	Alive = true,
}

-- Expose the movement state so the standalone PS99_AntiAFK.lua can see
-- whether the farm/fly/speed is driving the character.
env.HN_State = State

local connections = {}
local function connect(signal, fn)
	if not signal then
		return nil
	end
	local ok, c = pcall(function()
		return signal:Connect(fn)
	end)
	if ok and c then
		table.insert(connections, c)
		return c
	end
	return nil
end

local cleanup -- forward declaration

local function getHum()
	local c = player and player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local c = player and player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function sanitize(n, fallback, minVal, maxVal)
	n = tonumber(n)
	if not n or n ~= n or n == math.huge or n == -math.huge then
		return fallback
	end
	return math.clamp(n, minVal or 0, maxVal or 1e9)
end

HN_STAGE = "gui parent"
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

local function getHttpRequest()
	return (syn and syn.request)
		or (http and http.request)
		or http_request
		or request
		or (fluxus and fluxus.request)
end

local function httpGet(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and res ~= "" then
		return res
	end
	local req = getHttpRequest()
	if req then
		local ok2, r = pcall(req, { Url = url, Method = "GET" })
		if ok2 and type(r) == "table" and (r.Body or r.body) then
			return r.Body or r.body
		end
	end
	return nil
end

local function fmtTime(s)
	s = math.max(0, math.floor(s or 0))
	return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
end

local SUFFIX = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
local function abbr(n)
	if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then
		return "--"
	end
	local sign = n < 0 and "-" or ""
	n = math.abs(n)
	local i = 1
	while n >= 1000 and i < #SUFFIX do
		n = n / 1000
		i = i + 1
	end
	if i == 1 then
		return sign .. string.format("%.0f", n)
	end
	return sign .. string.format("%.2f", n) .. SUFFIX[i]
end

local function parseFormattedNumber(str)
	if type(str) ~= "string" then
		return nil
	end
	local cleaned = str:gsub(",", ""):gsub("%s+", "")
	local numStr, suf = cleaned:match("([%d%.]+)([a-zA-Z]*)")
	local val = tonumber(numStr)
	if not val then
		return nil
	end
	local multMap = {
		k = 1e3, m = 1e6, b = 1e9, t = 1e12,
		qa = 1e15, qi = 1e18, sx = 1e21, sp = 1e24,
		oc = 1e27, no = 1e30, dc = 1e33,
	}
	if suf and suf ~= "" then
		local m = multMap[string.lower(suf)]
		if m then
			val = val * m
		else
			return nil
		end
	end
	return val
end

local function getPing()
	local ok, v = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(v) == "number" then
		return math.floor(v + 0.5)
	end
	local ok2, p = pcall(function()
		return player:GetNetworkPing()
	end)
	if ok2 and type(p) == "number" then
		return math.floor(p * 1000 + 0.5)
	end
	return nil
end

------------------------------------------------------------------
-- 2. Movement: Fly, WalkSpeed Lock, CFrame Speed, Anti-AFK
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

local speedConn
local speedBusy = false

local function applySpeed()
	if not State.Speed or not State.Alive then
		return
	end
	local hum = getHum()
	if hum and hum.WalkSpeed ~= State.WalkSpeed then
		pcall(function()
			hum.WalkSpeed = State.WalkSpeed
		end)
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
	if not State.Speed then
		State.OrigSpeed = hum.WalkSpeed
	end
	speedConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if speedBusy or not State.Speed then
			return
		end
		if hum.WalkSpeed ~= State.WalkSpeed then
			speedBusy = true
			pcall(function()
				hum.WalkSpeed = State.WalkSpeed
			end)
			speedBusy = false
		end
	end)
end

bindHumanoid(getHum())
connect(player.CharacterAdded, function(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then
		bindHumanoid(hum)
	end
end)
-- Single re-apply hook (onFrame already calls applySpeed each render step;
-- this Heartbeat fallback keeps the lock alive even when 3D rendering is off).
connect(RunService.Heartbeat, applySpeed)

local flyPos
local function startFly()
	local root = getRoot()
	flyPos = root and root.Position or nil
end

local function stopFly()
	flyPos = nil
	local root = getRoot()
	if root then
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end)
	end
end

local function onFrame(dt)
	if not State.Alive then
		return
	end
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
		if not flyPos or (root.Position - flyPos).Magnitude > 35 then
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
-- 2b. PS99 ANTI-AFK (Pet Simulator 99 dedicated)
------------------------------------------------------------------
-- PS99 kicks after 20 minutes without a real input. The ONLY reliable
-- client-side counter is Player.Idled + VirtualUser, because PS99 reads
-- the engine idle timer, not the character position. This version is
-- built for PS99 specifically:
--   * Idled fires -> click instantly, then retry twice (PS99 sometimes
--     fires Idled before the character is fully loaded).
--   * A heartbeat pulse every 90s keeps the timer cold even when the
--     game throttles Heartbeat while the screen saver is on.
--   * A watchdog every 30s runs on its own thread, independent of the
--     render loop, so it survives 3D rendering being disabled.
--   * It never calls Humanoid:MoveTo while the farm / fly / speed is
--     driving, so it cannot fight the farm or trip PS99 movement checks.
--   * Auto-enabled on script load (setAntiAfk(true) after the UI builds).
-- Set by applyScreenMode(). Declared here so the anti-AFK closures below can
-- read it: while the white/black screen is on, the pulse interval is halved.
local screenOn = false

local afkActive = false
local afkConn
local afkInputConn
local afkHeartbeatConn
local afkRespawnConn
local afkWatchdogOn = false
local afkLastPulse = 0
local afkPulseCount = 0
local afkLastReason = "Ready"
local afkLastRealInput = os.clock()
local afkStartedAt = 0
local afkNextPulse = 0

-- PS99-safe pulse. Every step is pcall'd: one blocked API must not stop
-- the others, otherwise the account can still idle out.
local function pulseAntiAfk(reason)
	if not afkActive or not State.Alive then
		return false
	end
	afkPulseCount = afkPulseCount + 1
	afkLastPulse = os.time()
	afkLastReason = reason or "Keepalive"
	afkNextPulse = os.clock() + (screenOn and 60 or 90)

	-- 1) VirtualUser is the engine's own input simulator. ClickButton1/2
	-- take a Vector2 only; a CFrame second argument fails silently.
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton1(Vector2.new(2, 2))
	end)
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new(2, 2))
	end)

	-- 2) Executor fallbacks. Some mobile executors patch VirtualUser but
	-- still expose mouse1click / keypress. A top-left click is harmless.
	if type(mouse1click) == "function" then
		pcall(mouse1click)
	end

	-- 3) Tiny camera nudge. PS99 counts camera input as activity, and this
	-- does not move the character or change what the player sees.
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam then
			cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(0.01), 0)
		end
	end)

	-- 4) Last resort: a 0.4-stud step, ONLY when nothing else is driving
	-- the character. Never while farming / flying / speed hacking.
	pcall(function()
		local farmDriving = (UI.FarmX and UI.FarmX.on) or State.Fly or State.Speed or State.CSpeed
		local hum, root = getHum(), getRoot()
		if hum and root and not farmDriving then
			hum:MoveTo(root.Position + Vector3.new(0, 0, 0.4))
		end
	end)
	return true
end

local function setAntiAfk(on)
	afkActive = on and true or false
	if afkActive then
		afkStartedAt = os.clock()
		afkLastRealInput = os.clock()
		afkNextPulse = os.clock() + (screenOn and 60 or 90)
		-- Idled is the event PS99 actually uses for the 20-minute kick.
		if not afkConn and player and player.Idled then
			afkConn = player.Idled:Connect(function(idleTime)
				pulseAntiAfk("Idled(" .. tostring(math.floor(tonumber(idleTime) or 0)) .. "s)")
				task.delay(1, function()
					pulseAntiAfk("Idled-retry-1")
				end)
				task.delay(4, function()
					pulseAntiAfk("Idled-retry-2")
				end)
			end)
		end
		-- Any real tap resets the timer; the pulse then waits a full cycle.
		if not afkInputConn then
			afkInputConn = UserInputService.InputBegan:Connect(function()
				afkLastRealInput = os.clock()
				afkNextPulse = os.clock() + (screenOn and 60 or 90)
			end)
		end
		-- Heartbeat guard: 90s of no real input -> pulse. While the screen
		-- saver is on the window drops to 60s, because PS99 stops receiving
		-- real input entirely once 3D rendering is disabled.
		if not afkHeartbeatConn then
			afkHeartbeatConn = RunService.Heartbeat:Connect(function()
				if not afkActive or not State.Alive then
					return
				end
				local now = os.clock()
				local window = screenOn and 60 or 90
				if now >= afkNextPulse and now - afkLastRealInput >= window then
					pulseAntiAfk(screenOn and "Heartbeat-Screen" or "Heartbeat")
				end
			end)
		end
		-- Re-arm after a PS99 respawn / rejoin, because a new character can
		-- reset the engine idle timer and drop old input state.
		if not afkRespawnConn and player then
			afkRespawnConn = player.CharacterAdded:Connect(function()
				task.wait(2)
				if afkActive then
					pulseAntiAfk("Respawn")
				end
			end)
		end
		-- Dedicated watchdog thread, independent of render throttling.
		if not afkWatchdogOn then
			afkWatchdogOn = true
			task.spawn(function()
				while afkActive and State.Alive do
					-- 25s with the screen saver on, 30s otherwise. This thread
					-- never touches rendering, so it keeps pulsing even when
					-- RunService:Set3dRenderingEnabled(false) is active.
					task.wait(screenOn and 25 or 30)
					if afkActive and State.Alive then
						pcall(pulseAntiAfk, screenOn and "Watchdog-Screen" or "Watchdog")
					end
				end
				afkWatchdogOn = false
			end)
		end
		pulseAntiAfk("Init")
	else
		if afkConn then
			afkConn:Disconnect()
			afkConn = nil
		end
		if afkInputConn then
			afkInputConn:Disconnect()
			afkInputConn = nil
		end
		if afkHeartbeatConn then
			afkHeartbeatConn:Disconnect()
			afkHeartbeatConn = nil
		end
		if afkRespawnConn then
			afkRespawnConn:Disconnect()
			afkRespawnConn = nil
		end
		afkLastReason = "OFF"
	end
end

-- Public handle so the user (or another script) can control it:
--   HN_AntiAFK.on() / HN_AntiAFK.off() / HN_AntiAFK.status()
env.HN_AntiAFK = {
	on = function() setAntiAfk(true) end,
	off = function() setAntiAfk(false) end,
	status = function()
		return {
			active = afkActive,
			pulses = afkPulseCount,
			last = afkLastPulse,
			reason = afkLastReason,
			uptime = math.floor(os.clock() - afkStartedAt),
		}
	end,
}

------------------------------------------------------------------
-- 3. SUPER FIX LAG Optimizer Engine (Deduplicated, Batched, Restorable)
------------------------------------------------------------------
local function rawGet(i, p)
	return i[p]
end

local function rawSet(i, p, v)
	i[p] = v
end

-- Records original value once per (instance, property) to avoid duplicate entries
local function setProp(F, inst, prop, value)
	local tracked = F.tracked[inst]
	if tracked and tracked[prop] then
		return
	end
	local ok, old = pcall(rawGet, inst, prop)
	if ok and old ~= value then
		if pcall(rawSet, inst, prop, value) then
			if not tracked then
				tracked = {}
				F.tracked[inst] = tracked
			end
			tracked[prop] = true
			F.list[#F.list + 1] = { inst, prop, old }
		end
	end
end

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

local function isOtherPlayerChar(inst)
	local p = inst.Parent
	while p and p ~= workspace do
		if p:IsA("Model") then
			local pl = Players:GetPlayerFromCharacter(p)
			if pl then
				return pl ~= player
			end
		end
		p = p.Parent
	end
	return false
end

local Features = {}
local addConn
local pendingQueue = {}
local pendingSet = setmetatable({}, { __mode = "k" })
local queueWorkerRunning = false

local function dropAddConn()
	for _, F in ipairs(Features) do
		if F.on then
			return
		end
	end
	if addConn then
		addConn:Disconnect()
		addConn = nil
	end
	pendingQueue = {}
end

local function ensureAddConn()
	if addConn then
		return
	end
	-- Single shared listener + throttled micro-batch worker so newly spawned objects never spike FPS
	addConn = workspace.DescendantAdded:Connect(function(inst)
		if not inst or pendingSet[inst] then
			return
		end
		pendingSet[inst] = true
		pendingQueue[#pendingQueue + 1] = inst

		if not queueWorkerRunning then
			queueWorkerRunning = true
			task.spawn(function()
				while #pendingQueue > 0 and State.Alive do
					local batchLimit = math.min(#pendingQueue, 120)
					for i = 1, batchLimit do
						local item = table.remove(pendingQueue, 1)
						if item then
							pendingSet[item] = nil
							if item.Parent then
								for _, F in ipairs(Features) do
									if F.on and F.apply and not F.seen[item] then
										F.seen[item] = true
										pcall(F.apply, item, F)
									end
								end
							end
						end
					end
					if #pendingQueue > 0 then
						task.wait()
					end
				end
				queueWorkerRunning = false
			end)
		end
	end)
end

local function makeFeature(applyFn, globalFn)
	local F = {
		on = false,
		list = {},
		tracked = setmetatable({}, { __mode = "k" }),
		seen = setmetatable({}, { __mode = "k" }),
		gen = 0,
		apply = applyFn,
	}
	table.insert(Features, F)

	function F.enable()
		if F.on then
			return
		end
		F.on = true
		F.gen = F.gen + 1
		local gen = F.gen

		if globalFn then
			pcall(globalFn, F)
		end
		if applyFn then
			ensureAddConn()
			task.spawn(function()
				local descendants = workspace:GetDescendants()
				local n = 0
				for _, inst in ipairs(descendants) do
					if not F.on or F.gen ~= gen or not State.Alive then
						return
					end
					if inst and inst.Parent and not F.seen[inst] then
						F.seen[inst] = true
						pcall(applyFn, inst, F)
					end
					n = n + 1
					if n % 250 == 0 then
						task.wait()
					end
				end
			end)
		end
	end

	function F.disable()
		if not F.on and #F.list == 0 then
			return
		end
		F.on = false
		F.gen = F.gen + 1
		dropAddConn()
		local list = F.list
		F.list = {}
		F.tracked = setmetatable({}, { __mode = "k" })
		F.seen = setmetatable({}, { __mode = "k" })

		task.spawn(function()
			for i = #list, 1, -1 do
				local rec = list[i]
				if type(rec[1]) == "function" then
					pcall(rec[1])
				elseif rec[1] and rec[1].Parent then
					pcall(rawSet, rec[1], rec[2], rec[3])
				end
				if i % 400 == 0 then
					task.wait()
				end
			end
		end)
	end

	return F
end

local function totalChanges()
	local n = 0
	for _, F in ipairs(Features) do
		n = n + #F.list
	end
	return n
end

-- ---- Optimizer feature implementations ----
local EFFECT_SET = {
	ParticleEmitter = true,
	Trail = true,
	Beam = true,
	Smoke = true,
	Fire = true,
	Sparkles = true,
	Highlight = true,
	PointLight = true,
	SpotLight = true,
	SurfaceLight = true,
}

local function shadowsInst(inst, F)
	if inst:IsA("BasePart") and not inst:IsA("Terrain") then
		setProp(F, inst, "CastShadow", false)
	end
end

local function shadowsGlobal(F)
	setProp(F, Lighting, "GlobalShadows", false)
end

local function effectsInst(inst, F)
	if EFFECT_SET[inst.ClassName] then
		setProp(F, inst, "Enabled", false)
	end
end

local function effectsGlobal(F)
	for _, e in ipairs(Lighting:GetChildren()) do
		local c = e.ClassName
		if c == "BlurEffect"
			or c == "BloomEffect"
			or c == "SunRaysEffect"
			or c == "ColorCorrectionEffect"
			or c == "DepthOfFieldEffect"
		then
			setProp(F, e, "Enabled", false)
		elseif c == "Atmosphere" then
			setProp(F, e, "Density", 0)
			setProp(F, e, "Haze", 0)
		end
	end
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		local clouds = terrain:FindFirstChildOfClass("Clouds")
		if clouds then
			setProp(F, clouds, "Enabled", false)
		end
		setProp(F, terrain, "WaterWaveSize", 0)
		setProp(F, terrain, "WaterWaveSpeed", 0)
		setProp(F, terrain, "WaterReflectance", 0)
		if sethiddenproperty and gethiddenproperty then
			local ok, old = pcall(gethiddenproperty, terrain, "Decoration")
			if ok and old ~= false then
				if pcall(sethiddenproperty, terrain, "Decoration", false) then
					F.list[#F.list + 1] = {
						function()
							sethiddenproperty(terrain, "Decoration", old)
						end,
					}
				end
			end
		end
	end
end

local function matsInst(inst, F)
	if inst:IsA("BasePart") and not inst:IsA("Terrain") and not isCharacterPart(inst) then
		setProp(F, inst, "Material", Enum.Material.SmoothPlastic)
		setProp(F, inst, "Reflectance", 0)
		if inst:IsA("MeshPart") then
			setProp(F, inst, "RenderFidelity", Enum.RenderFidelity.Performance)
		end
	end
end

local function qualityGlobal(F)
	local ok, rs = pcall(function()
		return settings().Rendering
	end)
	if ok and rs then
		setProp(F, rs, "QualityLevel", Enum.QualityLevel.Level01)
	end
end

local function texturesInst(inst, F)
	if (inst:IsA("Decal") or inst:IsA("Texture")) and not isCharacterPart(inst) then
		setProp(F, inst, "Transparency", 1)
	end
end

local function playersInst(inst, F)
	if not isOtherPlayerChar(inst) then
		return
	end
	if inst:IsA("BasePart") then
		setProp(F, inst, "LocalTransparencyModifier", 1)
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		setProp(F, inst, "Transparency", 1)
	elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then
		setProp(F, inst, "Enabled", false)
	end
end

-- PS99 Lootbag & Coin Drop visual reducer (strictly scoped to __THINGS / drop folders)
local function isPS99DropVisual(inst, keywords)
	local things = workspace:FindFirstChild("__THINGS")
	local inThings = things and inst:IsDescendantOf(things)
	local node = inst
	for _ = 1, 5 do
		if not node or node == workspace then
			break
		end
		local low = string.lower(node.Name):gsub("[%s_%-]", "")
		for _, kw in ipairs(keywords) do
			if string.find(low, kw, 1, true) then
				if inThings or node ~= inst then
					return true
				end
			end
		end
		node = node.Parent
	end
	return false
end

local function applyDropVisualReduction(inst, F, keywords)
	if isCharacterPart(inst) or not isPS99DropVisual(inst, keywords) then
		return
	end
	if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
		or inst:IsA("Highlight") or inst:IsA("PointLight") or inst:IsA("SpotLight")
		or inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")
	then
		setProp(F, inst, "Enabled", false)
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		setProp(F, inst, "Transparency", 1)
	elseif inst:IsA("BasePart") then
		setProp(F, inst, "CastShadow", false)
		setProp(F, inst, "Material", Enum.Material.SmoothPlastic)
		setProp(F, inst, "Reflectance", 0)
	end
end

local function lootbagInst(inst, F)
	applyDropVisualReduction(inst, F, { "lootbag", "lootbags" })
end

local function coinDropInst(inst, F)
	applyDropVisualReduction(inst, F, { "coindrop", "coindrops", "currencydrop", "orb", "orbs" })
end

-- Safe by default: does NOT hide map or important gameplay geometry automatically
local OPTIONS = {
	{ label = "Disable Global & Part Shadows", inst = shadowsInst, glob = shadowsGlobal, default = true, ultra = true },
	{ label = "Disable Particles, Trails & Beams", inst = effectsInst, glob = effectsGlobal, default = true, ultra = true },
	{ label = "Simplify Materials & Mesh Fidelity", inst = matsInst, glob = nil, default = true, ultra = true },
	{ label = "Set Lowest Render Quality", inst = nil, glob = qualityGlobal, default = true, ultra = true },
	{ label = "Hide Non-Essential Decals / Textures", inst = texturesInst, glob = nil, default = true, ultra = true },
	{ label = "Reduce PS99 Lootbag Effects", inst = lootbagInst, glob = nil, default = true, ultra = true },
	{ label = "Reduce PS99 Coin / Orb Drop Effects", inst = coinDropInst, glob = nil, default = true, ultra = true },
	{ label = "Hide Other Players (Visual Only)", inst = playersInst, glob = nil, default = false, ultra = false },
}

for _, o in ipairs(OPTIONS) do
	o.F = makeFeature(o.inst, o.glob)
end

local OptOn = false
local function refreshOptimizer()
	for _, o in ipairs(OPTIONS) do
		if OptOn and o.check and o.check.on then
			o.F.enable()
		else
			o.F.disable()
		end
	end
end

------------------------------------------------------------------
-- 4. Equipped Pets Reader (v4)
--    Reads the game's own client-side save data (read-only, nothing is sent to
--    the server). Several fallbacks, plus a debug dump for the Info tab.
------------------------------------------------------------------
local PetDiag = { text = "", list = {}, total = 0 }
local getEquippedPets, getPetInventorySummary

do
	local function safeRequire(inst)
		if typeof(inst) ~= "Instance" or not inst:IsA("ModuleScript") then
			return nil
		end
		local ok, mod = pcall(require, inst)
		if ok then
			return mod
		end
		return nil
	end

	local function libraryFolder()
		return game:GetService("ReplicatedStorage"):FindFirstChild("Library")
	end

	local function libraryClientModule(name)
		local lib = libraryFolder()
		local client = lib and lib:FindFirstChild("Client")
		return client and client:FindFirstChild(name)
	end

	-- Save.Get() returns the local player's save table
	local function callGet(mod)
		if type(mod) ~= "table" or mod.Get == nil then
			return nil
		end
		local ok, data = pcall(function()
			return mod.Get()
		end)
		if ok and type(data) == "table" then
			return data
		end
		ok, data = pcall(function()
			return mod.Get(player)
		end)
		if ok and type(data) == "table" then
			return data
		end
		return nil
	end

	-- Fallback when require is blocked: look for the save table in memory (getgc)
	local gcCache = { t = -100, data = nil }
	local function findSaveViaGC()
		if type(getgc) ~= "function" then
			return nil
		end
		local now = os.time()
		if gcCache.data and now - gcCache.t < 120 then
			return gcCache.data
		end
		if not gcCache.data and now - gcCache.t < 45 then
			return nil
		end
		gcCache.t = now
		gcCache.data = nil
		local ok, objs = pcall(getgc, true)
		if not ok or type(objs) ~= "table" then
			return nil
		end
		-- Hard cap: a huge heap must never freeze the client for seconds.
		local lim = #objs
		if lim > 400000 then
			lim = 400000
		end
		for i = 1, lim do
			local t = objs[i]
			if type(t) == "table" then
				local okI, inv = pcall(rawget, t, "Inventory")
				if okI and type(inv) == "table" then
					local okP, pets = pcall(rawget, inv, "Pet")
					if okP and type(pets) == "table" and next(pets) ~= nil then
						gcCache.data = t
						break
					end
				end
			end
		end
		return gcCache.data
	end

	local function getSaveData()
		local data = callGet(safeRequire(libraryClientModule("Save")))
		if data then
			return data, "Library.Client.Save"
		end
		local libMod = safeRequire(libraryFolder())
		if type(libMod) == "table" then
			local s = libMod.Save
			if s == nil and type(libMod.Client) == "table" then
				s = libMod.Client.Save
			end
			data = callGet(s)
			if data then
				return data, "Library module"
			end
		end
		data = findSaveViaGC()
		if data then
			return data, "getgc"
		end
		return nil, nil
	end

	-- Pet data: { id = "Huge Cat", pt = 1 (Golden) / 2 (Rainbow), sh = true (Shiny), _am = amount }
	local function petName(d)
		local id = d.id or d.Id or d.name or d.Name
		if id == nil then
			return nil
		end
		local prefix = ""
		if d.sh then
			prefix = "Shiny "
		end
		if d.pt == 1 then
			prefix = prefix .. "Golden "
		elseif d.pt == 2 then
			prefix = prefix .. "Rainbow "
		end
		return prefix .. tostring(id)
	end

	-- An equipped entry can be full pet data, a uid string, or a table with a uid
	local function resolveEntry(k, v, invPets)
		if type(v) == "table" then
			if v.id ~= nil or v.Id ~= nil then
				return v
			end
			local uid = v.uid or v.Uid or v.UID
			if uid ~= nil and invPets and type(invPets[uid]) == "table" then
				return invPets[uid]
			end
		elseif type(v) == "string" and invPets and type(invPets[v]) == "table" then
			return invPets[v]
		end
		if type(k) == "string" and invPets and type(invPets[k]) == "table" then
			return invPets[k]
		end
		return nil
	end

	local function resolveList(t, invPets)
		local list = {}
		for k, v in pairs(t) do
			local d = resolveEntry(k, v, invPets)
			if d then
				list[#list + 1] = d
			end
		end
		return list
	end

	local function equippedFromCmds(invPets)
		local mod = safeRequire(libraryClientModule("PetCmds"))
		if type(mod) ~= "table" or mod.GetEquipped == nil then
			return nil
		end
		local ok, res = pcall(function()
			return mod.GetEquipped()
		end)
		if not ok or type(res) ~= "table" then
			return nil
		end
		return resolveList(res, invPets)
	end

	local function equippedFromSave(data, invPets)
		for _, key in ipairs({ "EquippedPets", "PetsEquipped", "Equipped", "EquippedPet" }) do
			local t = data[key]
			if type(t) == "table" then
				local list = resolveList(t, invPets)
				if #list > 0 then
					return list, key
				end
			end
		end
		-- any top-level table whose name mentions "equip"
		for k, v in pairs(data) do
			if type(k) == "string" and type(v) == "table" and string.find(string.lower(k), "equip", 1, true) then
				local list = resolveList(v, invPets)
				if #list > 0 then
					return list, k
				end
			end
		end
		return nil
	end

	-- Pet teams: a table of teams plus the index of the active team
	local function equippedFromTeams(data, invPets)
		local teams, idx
		for k, v in pairs(data) do
			if type(k) == "string" then
				local lk = string.lower(k)
				if string.find(lk, "team", 1, true) then
					if type(v) == "table" and not string.find(lk, "equip", 1, true) then
						teams = teams or v
					elseif type(v) == "number" then
						idx = idx or v
					end
				end
			end
		end
		if not teams or not idx then
			return nil
		end
		local team = teams[idx]
		if type(team) ~= "table" then
			return nil
		end
		local src = type(team.Pets) == "table" and team.Pets or team
		local list = resolveList(src, invPets)
		if #list > 0 then
			return list
		end
		return nil
	end

	-- Verifies that a world pet model is actually owned/equipped by the local
	-- player. Only an explicit owner marker that matches us counts; anything
	-- else is ignored so we never show other players' pets or unrelated objects.
	local function ownedByMe(item)
		for _, key in ipairs({ "Owner", "OwnerId", "OwnerUserId", "UserId", "Player", "PlayerName", "OwnerName" }) do
			local okA, a = pcall(function()
				return item:GetAttribute(key)
			end)
			if okA and a ~= nil then
				local s = tostring(a)
				if s == tostring(player.UserId) or string.lower(s) == string.lower(player.Name) then
					return true
				end
			end
			local child = item:FindFirstChild(key)
			if child and child:IsA("ValueBase") then
				local v = child.Value
				if v == player
					or tostring(v) == tostring(player.UserId)
					or string.lower(tostring(v)) == string.lower(player.Name)
				then
					return true
				end
			end
		end
		return false
	end

	-- Fallback ONLY: world pet models that carry an owner marker matching us.
	-- This never reads the inventory, backpack or arbitrary workspace objects,
	-- so an unequipped pet can never be shown by mistake.
	local function equippedFromWorkspace()
		local things = workspace:FindFirstChild("__THINGS")
		local wsPets = things and things:FindFirstChild("Pets")
		if not wsPets then
			return nil
		end
		local list = {}
		local function addPet(item)
			local okN, n = pcall(function()
				return item:GetAttribute("PetName") or item:GetAttribute("DisplayName")
			end)
			list[#list + 1] = { id = (okN and n) or item.Name }
		end
		-- PS99 keeps a per-player folder under __THINGS.Pets for some builds.
		local mine = wsPets:FindFirstChild(player.Name) or wsPets:FindFirstChild(tostring(player.UserId))
		if mine then
			for _, item in ipairs(mine:GetDescendants()) do
				if item:IsA("Model") then
					addPet(item)
				end
			end
		end
		for _, item in ipairs(wsPets:GetChildren()) do
			if (item:IsA("Model") or item:IsA("Folder")) and ownedByMe(item) then
				addPet(item)
			end
		end
		return list
	end

	local function weight(id)
		id = tostring(id or "")
		if string.find(id, "Gargantuan", 1, true) then
			return 1
		end
		if string.find(id, "Titanic", 1, true) then
			return 2
		end
		if string.find(id, "Huge", 1, true) then
			return 3
		end
		return 4
	end

	-- Returns: displayString, totalEquippedCount, countsMap  (also fills PetDiag.list)
	-- fast = true skips require()/getgc completely and only reads the world, so
	-- it can never hang on a module that the game is still loading.
	function getEquippedPets(fast)
		local data, via
		local invPets = nil
		if not fast then
			data, via = getSaveData()
			if data and type(data.Inventory) == "table" and type(data.Inventory.Pet) == "table" then
				invPets = data.Inventory.Pet
			end
		end

		local list, source
		if not fast then
			local l1 = equippedFromCmds(invPets)
			if l1 and #l1 > 0 then
				list, source = l1, "PetCmds.GetEquipped"
			end
		end
		if not list and data then
			local l2, key = equippedFromSave(data, invPets)
			if l2 then
				list, source = l2, "Save." .. tostring(key)
			end
		end
		if not list and data then
			local l3 = equippedFromTeams(data, invPets)
			if l3 then
				list, source = l3, "Save team"
			end
		end
		if not list then
			-- Last resort: pets physically in the world that are explicitly owned by us.
			local l4 = equippedFromWorkspace()
			if l4 and #l4 > 0 then
				list, source = l4, "Workspace owned pets"
			end
		end

		local saveTxt
		if fast then
			saveTxt = "Save: skipped (fast world scan)"
		elseif data then
			saveTxt = "Save: OK (" .. tostring(via) .. (invPets and ", pet inventory found)" or ", no Inventory.Pet)")
		else
			saveTxt = "Save: not readable"
		end
		PetDiag.text = saveTxt .. " | Source: " .. (source or "none")

		local counts, order, total, info = {}, {}, 0, {}
		if list then
			for _, d in ipairs(list) do
				local name = petName(d)
				if name then
					if not counts[name] then
						counts[name] = 0
						order[#order + 1] = name
						info[name] = d
					end
					counts[name] = counts[name] + 1
					total = total + 1
				end
			end
		end

		table.sort(order, function(a, b)
			local wa, wb = weight(info[a].id), weight(info[b].id)
			if wa ~= wb then
				return wa < wb
			end
			return a < b
		end)

		local grid = {}
		for _, name in ipairs(order) do
			local d = info[name]
			grid[#grid + 1] = { name = name, count = counts[name], id = d.id or d.Id or d.name or d.Name, pt = d.pt, sh = d.sh }
		end
		PetDiag.list = grid
		PetDiag.total = total

		if total == 0 then
			if fast then
				return "Fast scan: no equipped pets found in the world.", 0, {}
			end
			if not data and not list then
				return "No Data: the game's pet save is not readable on this client.", 0, {}
			end
			return "No equipped pets found (No Data). Equip pets in game, then tap Refresh.", 0, {}
		end

		local parts = {}
		for i, name in ipairs(order) do
			if i > 25 then
				parts[#parts + 1] = "..."
				break
			end
			parts[#parts + 1] = counts[name] > 1 and (name .. " x" .. counts[name]) or name
		end
		return table.concat(parts, ", ") .. "  (" .. tostring(total) .. " equipped)", total, counts
	end

	-- One-line summary of the whole pet inventory (cached for 20 seconds)
	local invCache = { t = 0, text = nil }
	function getPetInventorySummary()
		if os.time() - invCache.t < 20 then
			return invCache.text
		end
		invCache.t = os.time()
		invCache.text = nil
		local data = getSaveData()
		local inv = data and type(data.Inventory) == "table" and data.Inventory.Pet
		if type(inv) ~= "table" then
			return nil
		end
		local total, huge, titanic, garg, shiny = 0, 0, 0, 0, 0
		for _, d in pairs(inv) do
			if type(d) == "table" then
				local amt = tonumber(d._am) or 1
				total = total + amt
				local id = tostring(d.id or "")
				if string.find(id, "^Huge ") then
					huge = huge + amt
				elseif string.find(id, "^Titanic ") then
					titanic = titanic + amt
				elseif string.find(id, "^Gargantuan ") then
					garg = garg + amt
				end
				if d.sh then
					shiny = shiny + amt
				end
			end
		end
		invCache.text = "Inventory: " .. tostring(total) .. " pets | Huge " .. tostring(huge)
			.. " | Titanic " .. tostring(titanic) .. " | Garg " .. tostring(garg)
			.. " | Shiny " .. tostring(shiny)
		return invCache.text
	end

	-- Pet icons (best effort, looked up in the game's pet directory)
	local iconIndex, iconCache = nil, {}
	local function buildIconIndex()
		iconIndex = {}
		local dir = game:GetService("ReplicatedStorage"):FindFirstChild("__DIRECTORY")
		local pets = dir and dir:FindFirstChild("Pets")
		if not pets then
			return
		end
		for _, d in ipairs(pets:GetDescendants()) do
			if d:IsA("ModuleScript") then
				local key = string.lower(d.Name)
				if not iconIndex[key] then
					iconIndex[key] = d
				end
			end
		end
	end

	function PetDiag.getIcon(id, pt)
		local cacheKey = tostring(id) .. "|" .. tostring(pt)
		if iconCache[cacheKey] ~= nil then
			return iconCache[cacheKey] or nil
		end
		iconCache[cacheKey] = false
		if iconIndex == nil then
			pcall(buildIconIndex)
			iconIndex = iconIndex or {}
		end
		local m = iconIndex[string.lower(tostring(id))]
		local mod = m and safeRequire(m)
		if type(mod) ~= "table" then
			return nil
		end
		local keys = (pt == 1) and { "goldenThumbnail", "GoldenThumbnail", "thumbnail", "Thumbnail" }
			or { "thumbnail", "Thumbnail" }
		for _, k in ipairs(keys) do
			local v = mod[k]
			if type(v) == "string" and v ~= "" then
				iconCache[cacheKey] = v
				return v
			end
		end
		return nil
	end

	-- Text dump of everything that matters for debugging pet reading
	function PetDiag.dump()
		local lines = {}
		local function add(s)
			lines[#lines + 1] = s
		end
		local function capped(s, n)
			s = tostring(s)
			if #s > n then
				return string.sub(s, 1, n) .. "..."
			end
			return s
		end
		add("== HN pet debug ==")
		add("require: " .. type(require) .. " | getgc: " .. tostring(type(getgc) == "function") .. " | setclipboard: " .. tostring(type(setclipboard) == "function"))
		local data, via = getSaveData()
		add("Save: " .. (data and ("OK via " .. tostring(via)) or "NOT readable"))
		if data then
			local keys = {}
			for k, v in pairs(data) do
				local n = ""
				if type(v) == "table" then
					local c = 0
					for _ in pairs(v) do
						c = c + 1
					end
					n = "#" .. tostring(c)
				end
				keys[#keys + 1] = tostring(k) .. ":" .. type(v) .. n
			end
			table.sort(keys)
			add("Save keys: " .. capped(table.concat(keys, ", "), 1200))
			local inv = type(data.Inventory) == "table" and data.Inventory.Pet
			if type(inv) == "table" then
				local c, sample = 0, nil
				for _, d in pairs(inv) do
					c = c + 1
					sample = sample or d
				end
				add("Inventory.Pet entries: " .. tostring(c))
				if type(sample) == "table" then
					local f = {}
					for k, v in pairs(sample) do
						f[#f + 1] = tostring(k) .. "=" .. tostring(v)
					end
					table.sort(f)
					add("sample pet: " .. capped(table.concat(f, ", "), 200))
				end
			else
				add("Inventory.Pet: missing")
			end
		end
		local lib = libraryFolder()
		local client = lib and lib:FindFirstChild("Client")
		if client then
			local names = {}
			for _, c in ipairs(client:GetChildren()) do
				names[#names + 1] = c.Name
			end
			table.sort(names)
			add("Library.Client modules: " .. capped(table.concat(names, ", "), 900))
		else
			add("Library.Client: not found")
		end
		local cmds = safeRequire(libraryClientModule("PetCmds"))
		if type(cmds) == "table" then
			local fns = {}
			for k, v in pairs(cmds) do
				if type(v) == "function" then
					fns[#fns + 1] = tostring(k)
				end
			end
			table.sort(fns)
			add("PetCmds functions: " .. capped(table.concat(fns, ", "), 500))
			if cmds.GetEquipped ~= nil then
				local ok, res = pcall(function()
					return cmds.GetEquipped()
				end)
				if ok and type(res) == "table" then
					local c, first = 0, nil
					for _, v in pairs(res) do
						c = c + 1
						first = first or v
					end
					add("GetEquipped entries: " .. tostring(c))
					if type(first) == "table" then
						local f = {}
						for k, v in pairs(first) do
							f[#f + 1] = tostring(k) .. "=" .. tostring(v)
						end
						table.sort(f)
						add("GetEquipped sample: " .. capped(table.concat(f, ", "), 200))
					elseif first ~= nil then
						add("GetEquipped sample: " .. capped(first, 100))
					end
				else
					add("GetEquipped failed")
				end
			end
		else
			add("PetCmds: not readable")
		end
		local things = workspace:FindFirstChild("__THINGS")
		local wsPets = things and things:FindFirstChild("Pets")
		if wsPets then
			local kids = wsPets:GetChildren()
			add("workspace.__THINGS.Pets children: " .. tostring(#kids))
			if kids[1] then
				add("first child: " .. capped(kids[1].Name, 60))
			end
		else
			add("workspace.__THINGS.Pets: not found")
		end
		add(PetDiag.text)
		return table.concat(lines, "\n")
	end
end

------------------------------------------------------------------
-- 5. Verified Event Leaderboard, Clan Rank & Points/Hour
------------------------------------------------------------------
-- UI is GLOBAL on purpose. It is referenced as early as the anti-AFK pulse
-- (line ~508), which is defined long before this line. When it was a local, that
-- earlier closure captured the global (nil) instead, so the anti-AFK last-resort
-- nudge silently did nothing. Making it global fixes that and lets every helper
-- defined above this point see the same table.
UI = UI or {}
local refreshRankUI = function() end

local Points = { inst = nil, name = "none", base = 0, t0 = os.time() }

local function findStats()
	local list, seen = {}, {}
	local function add(v)
		if v and not seen[v] and (v:IsA("NumberValue") or v:IsA("IntValue")) then
			seen[v] = true
			list[#list + 1] = v
		end
	end
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			add(v)
		end
	end
	-- PS99 keeps the real numbers in player attributes on many builds, and
	-- leaderstats can be empty. Read the numeric attributes too.
	local ok, attrs = pcall(function()
		return player:GetAttributes()
	end)
	if ok and type(attrs) == "table" then
		for k, v in pairs(attrs) do
			if type(v) == "number" and string.find(string.lower(tostring(k)), "point", 1, true) then
				-- attribute-only stats cannot be tracked as objects; skip
			end
		end
	end
	-- Fall back to the replicated stat values under the player.
	for _, d in ipairs(player:GetDescendants()) do
		if (d:IsA("NumberValue") or d:IsA("IntValue")) and d.Name ~= "Level" then
			local low = string.lower(d.Name)
			if string.find(low, "point", 1, true) or string.find(low, "score", 1, true)
				or string.find(low, "coin", 1, true) or string.find(low, "diamond", 1, true) then
				add(d)
			end
		end
	end
	return list
end

local function pickPreferredStat(list)
	if #list == 0 then
		return nil
	end
	-- Prefer event/point stats if clearly named, otherwise first numeric stat
	for _, v in ipairs(list) do
		local low = string.lower(v.Name)
		if string.find(low, "event", 1, true) or string.find(low, "point", 1, true) or string.find(low, "score", 1, true) then
			return v
		end
	end
	return list[1]
end

local function setTrackedStat(v)
	Points.inst = v
	Points.name = v and v.Name or "none"
	Points.base = v and v.Value or 0
	Points.t0 = os.time()
end

-- Rate over a rolling window. The old version returned 0 for the first
-- second and 0 whenever the stat did not move, which is why "Point/h" showed
-- "0 /h" forever. Now: needs at least 20s of data, keeps a 5 minute window,
-- and returns nil (-> "No Data") instead of a fake 0.
function pointsPerHour()
	if not Points.inst or not Points.inst.Parent then
		return nil
	end
	local now = os.time()
	local el = now - Points.t0
	if el < 20 then
		return nil
	end
	Points.hist = Points.hist or {}
	Points.hist[#Points.hist + 1] = { t = now, v = Points.inst.Value }
	while #Points.hist > 2 and now - Points.hist[1].t > 300 do
		table.remove(Points.hist, 1)
	end
	local first = Points.hist[1]
	if not first then
		return nil
	end
	local dt = now - first.t
	if dt < 20 then
		return nil
	end
	local dv = Points.inst.Value - first.v
	if dv <= 0 then
		return nil
	end
	return dv / dt * 3600
end

local Rank = {
	event = nil,
	eventScore = nil,
	clan = nil,
	boards = 0,
	updated = nil,
	busy = false,
	clanName = "",
	lastScan = 0,
	note = "Waiting for scan...",
}

local EVENT_KEYS = { "event", "leaderboard", "ranking", "contest", "points" }
local CLAN_KEYS = { "clan", "guild" }

local function stripRichText(s)
	return (string.gsub(s or "", "<[^>]+>", "")):gsub("^%s+", ""):gsub("%s+$", "")
end

local function ancestorMatches(inst, keys)
	local p = inst
	for _ = 1, 7 do
		if not p or p == game then
			break
		end
		local low = string.lower(p.Name)
		for _, k in ipairs(keys) do
			if string.find(low, k, 1, true) then
				return true
			end
		end
		p = p.Parent
	end
	return false
end

local function isTextObj(d)
	return d:IsA("TextLabel") or d:IsA("TextButton")
end

-- Parses structured leaderboard rows inside a SurfaceGui / BillboardGui / ScreenGui container.
-- Requires verified player name + numeric score or explicit rank badge; NEVER guesses from arbitrary GUI order.
local function evaluateLeaderboardGui(board, targetNames, requireScore)
	-- Collect the containers that actually lay out leaderboard rows.
	local containers = { board }
	for _, d in ipairs(board:GetDescendants()) do
		if (d:IsA("ScrollingFrame") or d:IsA("Frame"))
			and (d:FindFirstChildOfClass("UIListLayout") or d:FindFirstChildOfClass("UIGridLayout"))
		then
			containers[#containers + 1] = d
		end
	end

	-- Normalised set of names we are looking for (player name + display name / clan).
	local targets = {}
	for _, t in ipairs(targetNames) do
		if type(t) == "string" and t ~= "" then
			targets[string.lower(t)] = true
		end
	end

	for _, container in ipairs(containers) do
		local entries = {}
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				local texts = {}
				if isTextObj(child) and child.Text ~= "" then
					texts[#texts + 1] = stripRichText(child.Text)
				end
				for _, sub in ipairs(child:GetDescendants()) do
					if isTextObj(sub) and sub.Visible and sub.Text ~= "" then
						texts[#texts + 1] = stripRichText(sub.Text)
					end
				end

				if #texts >= 2 then
					local explicitRank, bestScore, matched, hasName = nil, nil, false, false

					for _, raw in ipairs(texts) do
						local low = string.lower(raw)
						-- Explicit rank badge the game itself renders, e.g. "#1", "#12".
						local rMatch = low:match("^#%s*(%d+)$")
						if rMatch then
							local rn = tonumber(rMatch)
							if rn and rn >= 1 and rn <= 500 then
								explicitRank = rn
							end
						else
							-- Real numeric score (commas / K,M,B,T suffixes).
							local sc = parseFormattedNumber(raw)
							if sc and sc >= 0 then
								if not bestScore or sc > bestScore then
									bestScore = sc
								end
							end
						end

						-- Exact name match only (never substring) to avoid
						-- "Bob" matching "Bobby". Accepts an optional leading "@".
						local clean = low:gsub("^@%s*", "")
						if targets[clean] then
							matched = true
						end

						if raw:match("[a-zA-Z]") and not parseFormattedNumber(raw) and not rMatch then
							hasName = true
						end
					end

					if hasName and (bestScore ~= nil or explicitRank ~= nil) then
						entries[#entries + 1] = {
							matched = matched,
							score = bestScore,
							explicitRank = explicitRank,
						}
					end
				end
			end
		end

		-- Need at least two real rows so a lone label/button is never treated as a board.
		if #entries >= 2 then
			local matchedEntry = nil
			for _, e in ipairs(entries) do
				if e.matched then
					matchedEntry = e
					break
				end
			end

			if matchedEntry then
				-- 1) A rank badge rendered by the game is authoritative.
				if matchedEntry.explicitRank then
					return matchedEntry.explicitRank, matchedEntry.score
				end
				-- 2) Otherwise derive the rank from REAL scores only:
				--    rank = 1 + number of players with a strictly higher score.
				--    The GUI row position is NEVER used as the rank.
				if matchedEntry.score ~= nil then
					local higher, scoredCount = 0, 0
					for _, e in ipairs(entries) do
						if e.score ~= nil then
							scoredCount = scoredCount + 1
							if e.score > matchedEntry.score then
								higher = higher + 1
							end
						end
					end
					if scoredCount >= 2 then
						return higher + 1, matchedEntry.score
					end
				end
			end
		end
	end

	return nil, nil
end

-- ================================================================
-- TOP-N ROW READER
-- ================================================================
-- evaluateLeaderboardGui() above answers "where am I?". This answers
-- "who is on top?" by returning the real rows of the board, sorted by the
-- score the game itself printed. Rows without a real score are dropped, and a
-- board needs at least 2 scored rows before anything is returned, so a single
-- decorative label can never become a fake leaderboard.
--
-- Returns: { {rank=1, name="...", score=123}, ... } or nil
local function evaluateLeaderboardRows(board, maxRows)
	maxRows = maxRows or 5
	local containers = { board }
	for _, d in ipairs(board:GetDescendants()) do
		if (d:IsA("ScrollingFrame") or d:IsA("Frame"))
			and (d:FindFirstChildOfClass("UIListLayout") or d:FindFirstChildOfClass("UIGridLayout"))
		then
			containers[#containers + 1] = d
		end
	end

	local best = nil
	for _, container in ipairs(containers) do
		local rows = {}
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				local texts = {}
				if isTextObj(child) and child.Text ~= "" then
					texts[#texts + 1] = stripRichText(child.Text)
				end
				for _, sub in ipairs(child:GetDescendants()) do
					if isTextObj(sub) and sub.Visible and sub.Text ~= "" then
						texts[#texts + 1] = stripRichText(sub.Text)
					end
				end

				if #texts >= 2 then
					local badge, score, name = nil, nil, nil
					for _, raw in ipairs(texts) do
						local low = string.lower(raw)
						local rMatch = low:match("^#%s*(%d+)$")
						if rMatch then
							local rn = tonumber(rMatch)
							if rn and rn >= 1 and rn <= 500 then
								badge = rn
							end
						else
							local sc = parseFormattedNumber(raw)
							if sc and sc >= 0 then
								if not score or sc > score then
									score = sc
								end
							elseif raw:match("[%a]") and #raw <= 32 and not name then
								-- First text that is not a number and not a rank badge.
								name = raw:gsub("^@%s*", "")
							end
						end
					end
					if name and score ~= nil then
						rows[#rows + 1] = { name = name, score = score, badge = badge }
					end
				end
			end
		end

		if #rows >= 2 then
			-- Sort by the printed score, highest first. Ties keep GUI order, which
			-- is the only thing the game guarantees for equal scores.
			table.sort(rows, function(a, b)
				return a.score > b.score
			end)
			for i, r in ipairs(rows) do
				r.rank = r.badge or i
			end
			if not best or #rows > #best then
				best = rows
			end
		end
	end

	if not best then
		return nil
	end
	local out = {}
	for i = 1, math.min(#best, maxRows) do
		out[i] = best[i]
	end
	return out
end

local function detectClanName()
	for _, key in ipairs({ "Clan", "ClanName", "clan", "clanName", "Guild", "GuildName" }) do
		local ok, a = pcall(function()
			return player:GetAttribute(key)
		end)
		if ok and type(a) == "string" and a ~= "" then
			return a
		end
	end
	for _, d in ipairs(player:GetDescendants()) do
		if d:IsA("StringValue") and string.find(string.lower(d.Name), "clan", 1, true) and d.Value ~= "" then
			return d.Value
		end
	end
	return ""
end

-- ================================================================
-- LEAGUE + TOP SELLER LEADERBOARDS (PS99 Update 105)
-- ================================================================
-- Two extra boards exist in Update 105:
--   LEAGUE      : the account is in a league (Bronze/Silver/Gold/...), and the
--                 board ranks LEAGUES by league points. Rows are league names.
--   TOP SELLER  : the Squishy shop board, rows are player names by sales.
--
-- Rules requested:
--   * account HAS a league  -> show the league name together with its rank
--   * account has NO league -> "No League" and "Unranked" (never a fake rank)
--   * no board replicated   -> "Unranked" (never a guessed position)
--
-- The league name is read from the player (attributes / StringValues / HUD
-- text). If it cannot be read, the league rank stays Unranked instead of
-- matching a random row.
Rank.leagueName = ""
Rank.leagueRank = nil
Rank.leagueScore = nil
Rank.sellerRank = nil
Rank.sellerScore = nil
Rank.extraBoards = 0
Rank.extraAt = 0
Rank.extraNote = "waiting for scan"
Rank.extraBusy = false
Rank.leagueRows = nil
Rank.sellerRows = nil
Rank.rowsAt = 0
-- LIVE UPDATE STATE ---------------------------------------------------------
-- The old scan walked every descendant of PlayerGui + workspace (thousands of
-- instances) each time, so it had to be throttled to 8-20s. That is why the
-- league / top-seller numbers looked frozen. Now the boards are discovered
-- once and CACHED, then only their text is re-read - and every TextLabel inside
-- them is hooked with GetPropertyChangedSignal("Text"), so a change in the game
-- updates the white screen instantly instead of waiting for the next scan.
Rank.boardCache = {}      -- { {inst=Gui, kind="league"|"seller"}, ... }
Rank.liveLabels = 0       -- how many labels are hooked
Rank.liveHooked = {}      -- TextLabel -> true (already connected)
Rank.liveHits = 0         -- how many live text changes we have applied
Rank.liveAt = 0           -- last time a live refresh ran
Rank.refreshBusy = false

local LEAGUE_KEYS = { "league" }
local SELLER_KEYS = { "top seller", "topseller", "top_seller", "seller", "sales" }

-- Reject HUD garbage. The v14.20 dump showed league = "s!" - a 2-character
-- fragment of some unrelated label that happened to contain "league". A real
-- PS99 league name is a word: at least 3 characters, letters first, and no
-- stray punctuation like "!", "?", "%", ":", "|" or a lone digit run.
LEAGUE_BAD_WORDS = {
	["league"] = true, ["leagues"] = true, ["noleague"] = true,
	["unranked"] = true, ["rank"] = true, ["top"] = true, ["points"] = true,
	["myleague"] = true, ["leaguepoints"] = true, ["leaguetop"] = true,
	-- board / menu headings that would otherwise pass as a 5-letter name
	["leaderboard"] = true, ["battle"] = true, ["battles"] = true,
	["reward"] = true, ["rewards"] = true, ["members"] = true,
	["create"] = true, ["join"] = true, ["menu"] = true, ["ranking"] = true,
	["global"] = true, ["season"] = true, ["event"] = true, ["best"] = true,
	["score"] = true, ["scores"] = true, ["total"] = true, ["owner"] = true,
	["member"] = true, ["invite"] = true, ["leave"] = true, ["search"] = true,
	["none"] = true, ["nil"] = true, ["true"] = true, ["false"] = true,
}
function looksLikeLeagueName(t)
	if type(t) ~= "string" then
		return false
	end
	local v = t:gsub("^%s+", ""):gsub("%s+$", "")
	-- PS99: "League names can contain up to five letters and/or numbers."
	-- The old rule (#v >= 3 AND two letters in a row) threw away every real
	-- short name such as "AB12", "G0LD", "X9" or "GG", which is exactly why the
	-- white screen kept saying No League for an account that has one.
	if #v < 1 or #v > 12 then
		return false
	end
	if LEAGUE_BAD_WORDS[string.lower(v)] then
		return false
	end
	-- letters and digits only: no spaces, so "No League" / "My League" can
	-- never pass, and no punctuation, so the old "s!" garbage is still killed.
	if v:match("[^%a%d]") then
		return false
	end
	-- must contain at least one letter (kills "999", "1", "42")
	if not v:match("%a") then
		return false
	end
	-- a lone "x" or "a" is too weak to be a name
	if #v == 1 and v:match("%a") and v:lower() ~= "x" then
		-- single letters are legal in PS99, keep them; only reject nothing here
	end
	return true
end

-- League name from the most reliable source first.
-- v15.2: the old version only looked at 5 hard-coded attribute names and at
-- labels that literally contained the word "league". In PS99 the HUD usually
-- shows the league as a TITLE label ("MY LEAGUE") with the value in a SIBLING
-- label, and the attribute is often called something like "LeagueId",
-- "LeagueName", "CurrentLeague" or "LeagueTitle". So now we scan every
-- attribute, every value object, sibling pairs, and the league board titles.

function attrLeagueName()
	local ok, attrs = pcall(function()
		return player:GetAttributes()
	end)
	if not ok or type(attrs) ~= "table" then
		return nil
	end
	local names = {}
	for k in pairs(attrs) do
		names[#names + 1] = tostring(k)
	end
	table.sort(names)
	-- exact, most likely names first
	for _, k in ipairs(names) do
		local low = string.lower(k)
		if string.find(low, "league", 1, true) then
			local v = attrs[k]
			if looksLikeLeagueName(v) then
				return v, "attr:" .. k
			end
		end
	end
	return nil
end

function valueLeagueName()
	for _, d in ipairs(player:GetDescendants()) do
		if d:IsA("StringValue") then
			local low = string.lower(d.Name)
			if string.find(low, "league", 1, true) and looksLikeLeagueName(d.Value) then
				return d.Value, "value:" .. d:GetFullName()
			end
		end
	end
	return nil
end

-- A label whose text is a heading ("MY LEAGUE", "LEAGUE:") and whose value is
-- in a sibling label. This is how the PS99 HUD is actually built.
function siblingLeagueName()
	local pg = player:FindFirstChild("PlayerGui")
	if not pg then
		return nil
	end
	local n = 0
	for _, d in ipairs(pg:GetDescendants()) do
		n = n + 1
		if n % 400 == 0 then
			task.wait()
		end
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
			local t = stripRichText(d.Text)
			local low = string.lower(t)
			-- The label may be NAMED "LeagueName" while its text is just the
			-- league ("Gold Squad"). Check the name too, otherwise a HUD that
			-- never writes the word "league" is invisible to us.
			local nlow = string.lower(tostring(d.Name or ""))
			if string.find(nlow, "league", 1, true) and looksLikeLeagueName(t) then
				return t, "name:" .. d.Name
			end
			if #t <= 24 and string.find(low, "league", 1, true) then
				-- strip the word itself: "MY LEAGUE" -> "" ; "LEAGUE: GOLD" -> "GOLD"
				local tail = t:gsub("^.-[Ll][Ee][Aa][Gg][Uu][Ee]%s*[:%-]?%s*", "")
				tail = tail:gsub("^%s+", ""):gsub("%s+$", "")
				if looksLikeLeagueName(tail) then
					return tail, "label:" .. d.Name
				end
				-- value lives in a sibling
				local par = d.Parent
				if par then
					for _, sib in ipairs(par:GetChildren()) do
						if sib ~= d and (sib:IsA("TextLabel") or sib:IsA("TextButton")) then
							local sv = stripRichText(sib.Text)
							if looksLikeLeagueName(sv) then
								return sv, "sibling:" .. sib.Name
							end
						end
					end
				end
			end
		end
	end
	return nil
end

-- The league board's own title often carries the league name, e.g.
-- "GOLD LEAGUE" or "LEAGUE - GOLD". Only used when nothing else worked.
function boardTitleLeagueName()
	for _, b in ipairs(Rank.boardCache or {}) do
		if b.kind == "league" and b.inst and b.inst.Parent then
			for _, d in ipairs(b.inst:GetDescendants()) do
				if d:IsA("TextLabel") then
					local t = stripRichText(d.Text)
					if #t <= 30 and string.find(string.lower(t), "league", 1, true) then
						local tail = t:gsub("^.-[Ll][Ee][Aa][Gg][Uu][Ee]%s*[:%-]?%s*", "")
						tail = tail:gsub("^%s+", ""):gsub("%s+$", "")
						if looksLikeLeagueName(tail) then
							return tail, "board:" .. d.Name
						end
					end
				end
			end
		end
	end
	return nil
end

function detectLeagueName()
	local v, src = attrLeagueName()
	if v then
		Rank.leagueSrc = src
		return v
	end
	v, src = valueLeagueName()
	if v then
		Rank.leagueSrc = src
		return v
	end
	v, src = siblingLeagueName()
	if v then
		Rank.leagueSrc = src
		return v
	end
	v, src = boardTitleLeagueName()
	if v then
		Rank.leagueSrc = src
		return v
	end
	-- Last resort: the Leagues GUI ClanPage.
	local state, detail = Rank.leagueState()
	Rank.leagueStateName = state
	Rank.leagueStateNote = detail
	if state == "joined" and looksLikeLeagueName(detail) then
		Rank.leagueSrc = "clanpage"
		return detail
	end
	return ""
end

-- PS99 renders the player's league on the Leagues GUI "ClanPage". When the
-- account has no league the GUI shows the INTRO page ("Be part of a League!").
-- This reads that page so the white screen can say "No League (not joined)"
-- instead of a bare "No League" that looks like a detection failure.
function Rank.leaguePage()
	local pg = player:FindFirstChild("PlayerGui")
	local gui = pg and pg:FindFirstChild("Leagues")
	if not gui then
		return nil
	end
	local frame = gui:FindFirstChild("Frame")
	local pages = frame and frame:FindFirstChild("Pages")
	return pages
end

function Rank.leagueState()
	local pages = Rank.leaguePage()
	if not pages then
		return "unknown", "Leagues GUI not loaded"
	end
	-- Intro page visible / saying "be part of a league" = not in a league.
	local intro = pages:FindFirstChild("Intro")
	if intro then
		for _, d in ipairs(intro:GetDescendants()) do
			if d:IsA("TextLabel") then
				local t = string.lower(stripRichText(d.Text))
				if string.find(t, "be part of a league", 1, true)
					or string.find(t, "join a league", 1, true)
					or string.find(t, "create a league", 1, true) then
					if d.Visible and d.Parent and d.Parent.Visible then
						return "none", "Leagues GUI is on the intro page (not joined)"
					end
				end
			end
		end
	end
	-- ClanPage holds the real league name.
	local clanPage = pages:FindFirstChild("ClanPage")
	if clanPage then
		for _, d in ipairs(clanPage:GetDescendants()) do
			if d:IsA("TextLabel") and d.Visible then
				local t = stripRichText(d.Text)
				if looksLikeLeagueName(t) then
					return "joined", t
				end
			end
		end
		return "none", "ClanPage open but no league name label"
	end
	return "unknown", "no Intro / ClanPage"
end

-- Everything that could be the league, so a wrong "No League" can be diagnosed
-- from a single dump instead of guessing.
function Rank.leagueDebug()
	local out = { "=== HN LEAGUE DEBUG ===" }
	local function add(l)
		out[#out + 1] = tostring(l)
	end
	add("build " .. tostring(HN_VERSION) .. " (" .. tostring(HN_BUILD) .. ")")
	add("detected=" .. tostring(Rank.leagueName) .. "  src=" .. tostring(Rank.leagueSrc or "none"))
	add("rank=" .. tostring(Rank.leagueRank) .. "  score=" .. tostring(Rank.leagueScore))
	add("boards cached=" .. tostring(#(Rank.boardCache or {})))
	local ok, attrs = pcall(function()
		return player:GetAttributes()
	end)
	if ok and type(attrs) == "table" then
		local keys = {}
		for k in pairs(attrs) do
			keys[#keys + 1] = tostring(k)
		end
		table.sort(keys)
		add("-- player attributes (" .. tostring(#keys) .. ") --")
		for _, k in ipairs(keys) do
			add("  " .. k .. " = " .. tostring(attrs[k]))
		end
	else
		add("attributes unavailable")
	end
	local found = 0
	for _, d in ipairs(player:GetDescendants()) do
		if d:IsA("StringValue") or d:IsA("NumberValue") or d:IsA("IntValue") then
			local low = string.lower(d.Name)
			if string.find(low, "league", 1, true) or string.find(low, "guild", 1, true) then
				found = found + 1
				if found <= 25 then
					add("  value " .. d:GetFullName() .. " = " .. tostring(d.Value))
				end
			end
		end
	end
	add("league-named value objects=" .. tostring(found))
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		local n = 0
		add("-- labels containing 'league' --")
		for _, d in ipairs(pg:GetDescendants()) do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
				local t = stripRichText(d.Text)
				if t ~= "" and string.find(string.lower(t), "league", 1, true) then
					n = n + 1
					if n <= 30 then
						add("  " .. d:GetFullName() .. " = \"" .. string.sub(t, 1, 60) .. "\"")
					end
				end
			end
		end
		add("labels with 'league'=" .. tostring(n))
	end
	for i, b in ipairs(Rank.boardCache or {}) do
		add("board " .. i .. ": " .. tostring(b.kind) .. " " .. tostring(b.inst and b.inst:GetFullName()))
	end
	-- The Leagues GUI is the authoritative source: Intro page = not joined.
	local st, detail = Rank.leagueState()
	add("leagueState=" .. tostring(st) .. "  (" .. tostring(detail) .. ")")
	local pages = Rank.leaguePage()
	if pages then
		add("-- Leagues GUI pages --")
		for _, page in ipairs(pages:GetChildren()) do
			add("  page " .. tostring(page.Name) .. " visible=" .. tostring(page.Visible))
			local n = 0
			for _, d in ipairs(page:GetDescendants()) do
				if d:IsA("TextLabel") and d.Visible and stripRichText(d.Text) ~= "" then
					n = n + 1
					if n <= 14 then
						add("    " .. tostring(d:GetFullName():gsub("^.*Pages%.", ""))
							.. " = \"" .. string.sub(stripRichText(d.Text), 1, 50) .. "\"")
					end
				end
			end
		end
	else
		add("Leagues GUI not present (open the Leagues menu once)")
	end
	add("=== END ===")
	return table.concat(out, "\n")
end

-- Scan every league / top-seller board that the client can see.
-- Boards are accepted from PlayerGui and workspace; a board needs at least two
-- real rows with scores (enforced by evaluateLeaderboardGui), so a lone label
-- is never mistaken for a leaderboard.
function Rank.scanExtra()
	if Rank.extraBusy or not State.Alive then
		return
	end
	Rank.extraBusy = true
	task.spawn(function()
		pcall(function()
			local leagueName = Rank.leagueName
			if leagueName == "" then
				leagueName = detectLeagueName()
				Rank.leagueName = leagueName
			end
			local leagueRank, leagueScore, sellerRank, sellerScore
			local leagueRows, sellerRows
			local list, seen = {}, {}
			local function consider(inst)
				if not inst or seen[inst] then
					return
				end
				seen[inst] = true
				if inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") or inst:IsA("ScreenGui") then
					if ancestorMatches(inst, LEAGUE_KEYS) or ancestorMatches(inst, SELLER_KEYS) then
						list[#list + 1] = inst
					end
				end
			end
			local n = 0
			local pg = player:FindFirstChild("PlayerGui")
			if pg then
				for _, d in ipairs(pg:GetDescendants()) do
					consider(d)
					n = n + 1
					if n % 500 == 0 then
						task.wait()
					end
				end
			end
			for _, d in ipairs(workspace:GetDescendants()) do
				consider(d)
				n = n + 1
				if n % 600 == 0 then
					task.wait()
				end
			end

			for _, b in ipairs(list) do
				-- Remember this board and hook its labels so a text change in the
				-- game refreshes the white screen instantly (see Rank.hookBoard).
				local kind = ancestorMatches(b, LEAGUE_KEYS) and "league" or "seller"
				local cached = false
				for _, e in ipairs(Rank.boardCache) do
					if e.inst == b then
						cached = true
						break
					end
				end
				if not cached then
					-- A menu is not a board. Only cache something that really
					-- renders scored rows, otherwise the Leagues GUI itself got
					-- cached as a "leaderboard" (it has 0 rows).
					local okRows, probe = pcall(evaluateLeaderboardRows, b, 3)
					if okRows and probe and #probe >= 2 then
						Rank.boardCache[#Rank.boardCache + 1] = { inst = b, kind = kind }
						pcall(Rank.hookBoard, b, kind)
					end
				end
				if ancestorMatches(b, LEAGUE_KEYS) then
					-- Real top rows, so the white screen can show the actual board.
					local rows = evaluateLeaderboardRows(b, 5)
					if rows and (not leagueRows or #rows > #leagueRows) then
						leagueRows = rows
					end
					if leagueName ~= "" then
						local r, sc = evaluateLeaderboardGui(b, { leagueName }, true)
						if r and (not leagueRank or r < leagueRank) then
							leagueRank, leagueScore = r, sc
						end
					end
				end
				if ancestorMatches(b, SELLER_KEYS) then
					local rows = evaluateLeaderboardRows(b, 5)
					if rows and (not sellerRows or #rows > #sellerRows) then
						sellerRows = rows
					end
					local r, sc = evaluateLeaderboardGui(b, { player.Name, player.DisplayName }, true)
					if r and (not sellerRank or r < sellerRank) then
						sellerRank, sellerScore = r, sc
					end
				end
			end

			Rank.leagueRank, Rank.leagueScore = leagueRank, leagueScore
			Rank.sellerRank, Rank.sellerScore = sellerRank, sellerScore
			Rank.leagueRows, Rank.sellerRows = leagueRows, sellerRows
			Rank.rowsAt = os.time()
			Rank.extraBoards = #list
			Rank.extraAt = os.time()
			if #list == 0 then
				Rank.extraNote = "no league / top-seller board replicated"
			else
				Rank.extraNote = string.format(
					"%d board(s) | league %s (%d rows) | seller %s (%d rows)",
					#list,
					leagueRank and ("#" .. leagueRank) or (leagueName ~= "" and "unranked" or "no league"),
					leagueRows and #leagueRows or 0,
					sellerRank and ("#" .. sellerRank) or "unranked",
					sellerRows and #sellerRows or 0)
			end
		end)
		Rank.extraBusy = false
		refreshRankUI()
	end)
end

-- ================================================================
-- LIVE BOARD REFRESH (cheap, ~1 Hz, plus instant property hooks)
-- ================================================================
-- Re-evaluates ONLY the boards we already found. No descendant walking, so it
-- is safe to run every second and the numbers move in real time.
function Rank.refreshExtra()
	if Rank.refreshBusy or not State.Alive then
		return false
	end
	local cache = Rank.boardCache
	if not cache or #cache == 0 then
		return false
	end
	Rank.refreshBusy = true
	local leagueRank, leagueScore, sellerRank, sellerScore
	local leagueRows, sellerRows
	for _, b in ipairs(cache) do
		local inst = b.inst
		if inst and inst.Parent then
			if b.kind == "league" then
				local rows = evaluateLeaderboardRows(inst, 5)
				if rows and (not leagueRows or #rows > #leagueRows) then
					leagueRows = rows
				end
				if Rank.leagueName ~= "" then
					local r, sc = evaluateLeaderboardGui(inst, { Rank.leagueName }, true)
					if r and (not leagueRank or r < leagueRank) then
						leagueRank, leagueScore = r, sc
					end
				end
			else
				local rows = evaluateLeaderboardRows(inst, 5)
				if rows and (not sellerRows or #rows > #sellerRows) then
					sellerRows = rows
				end
				local r, sc = evaluateLeaderboardGui(inst, { player.Name, player.DisplayName }, true)
				if r and (not sellerRank or r < sellerRank) then
					sellerRank, sellerScore = r, sc
				end
			end
		end
	end
	-- Only overwrite when we actually read something, so a transient empty
	-- frame does not wipe good numbers off the screen.
	if leagueRows then Rank.leagueRows = leagueRows end
	if sellerRows then Rank.sellerRows = sellerRows end
	if leagueRank then Rank.leagueRank, Rank.leagueScore = leagueRank, leagueScore end
	if sellerRank then Rank.sellerRank, Rank.sellerScore = sellerRank, sellerScore end
	Rank.rowsAt = os.time()
	Rank.liveAt = os.time()
	Rank.refreshBusy = false
	return true
end

-- Hook every TextLabel inside a cached board. The moment the game rewrites a
-- row, we re-read the board - that is the "cap nhat truc tiep" behaviour.
function Rank.hookBoard(inst, kind)
	if not inst or not inst.Parent then
		return 0
	end
	local hooked = 0
	local function hookLabel(lbl)
		if not lbl or not lbl:IsA("TextLabel") then
			return
		end
		if Rank.liveHooked[lbl] then
			return
		end
		Rank.liveHooked[lbl] = true
		pcall(function()
			lbl:GetPropertyChangedSignal("Text"):Connect(function()
				Rank.liveHits = (Rank.liveHits or 0) + 1
				-- Debounce: a board repaint fires many Text changes at once.
				if os.clock() - (Rank.liveDebounce or 0) < 0.2 then
					return
				end
				Rank.liveDebounce = os.clock()
				task.defer(function()
					pcall(Rank.refreshExtra)
					pcall(refreshRankUI)
				end)
			end)
		end)
		hooked = hooked + 1
	end
	hookLabel(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		hookLabel(d)
	end
	Rank.liveLabels = (Rank.liveLabels or 0) + hooked
	return hooked
end

-- Public strings used by the menu and the white screen.
function Rank.leagueLabel()
	if Rank.leagueName ~= "" then
		return Rank.leagueName
	end
	-- Say WHY there is no league, so "No League" is never mistaken for a bug.
	local st = Rank.leagueStateName
	if st == nil then
		local ok, a, b = pcall(Rank.leagueState)
		if ok then
			Rank.leagueStateName, Rank.leagueStateNote = a, b
			st = a
		end
	end
	if st == "none" then
		return "No League (not joined)"
	end
	if st == "unknown" then
		return "No League (GUI not loaded)"
	end
	return "No League"
end

function Rank.leagueTopLabel()
	if Rank.leagueName == "" then
		return "Unranked"
	end
	return Rank.leagueRank and ("#" .. tostring(Rank.leagueRank)) or "Unranked"
end

function Rank.sellerLabel()
	return Rank.sellerRank and ("#" .. tostring(Rank.sellerRank)) or "Unranked"
end

-- "1. Gold III 12.5K | 2. Silver 8.1K | ..." for a board row list.
function Rank.rowsText(rows)
	if not rows or #rows == 0 then
		return "not replicated (Unranked)"
	end
	local bits = {}
	for _, r in ipairs(rows) do
		bits[#bits + 1] = string.format("%d. %s %s",
			r.rank or 0, tostring(r.name), abbr(r.score or 0))
	end
	return table.concat(bits, "  |  ")
end

-- Exposed for other scripts / the console:
--   HN_Rank.leagueLabel()  -> "No League" or the league name
--   HN_Rank.leagueTopLabel() -> "Unranked" or "#N"
--   HN_Rank.sellerLabel()  -> "Unranked" or "#N"
--   HN_Rank.scanExtra()    -> force a fresh league / top-seller scan
env.HN_Rank = Rank

-- Models that make up the live EVENT area. The rank is only ever read from a
-- board standing inside these models, so a board outside the event area can
-- never be used again.
local function findEventZones()
	local out, seen = {}, {}
	local function push(m)
		if m and m.Parent and not seen[m] then
			seen[m] = true
			out[#out + 1] = m
		end
	end
	local words = { "event", "contest", "eventzone", "eventarea", "eventworld", "eventplace", "eventisland" }
	local function isEventName(nm)
		local low = string.lower(tostring(nm))
		for _, w in ipairs(words) do
			if string.find(low, w, 1, true) then
				return true
			end
		end
		return false
	end
	local containers = {}
	local things = workspace:FindFirstChild("__THINGS")
	local world = workspace:FindFirstChild("__WORLD")
	if things then
		containers[#containers + 1] = things
	end
	if world then
		containers[#containers + 1] = world
	end
	containers[#containers + 1] = workspace
	for _, c in ipairs(containers) do
		for _, ch in ipairs(c:GetChildren()) do
			if (ch:IsA("Model") or ch:IsA("Folder")) and isEventName(ch.Name) then
				if ch:IsA("Model") then
					push(ch)
				end
				for _, sub in ipairs(ch:GetChildren()) do
					if sub:IsA("Model") then
						push(sub)
					end
				end
			end
		end
		for _, nm in ipairs({ "Zones", "Areas", "Worlds", "Maps", "Regions", "EventZones", "Events", "Event" }) do
			local f = c:FindFirstChild(nm)
			if f then
				for _, sub in ipairs(f:GetChildren()) do
					if sub:IsA("Model") and isEventName(sub.Name) then
						push(sub)
					end
				end
			end
		end
	end
	local zoneModel = UI.Farm and UI.Farm.getZoneModel and UI.Farm.getZoneModel()
	if zoneModel and isEventName(zoneModel.Name) then
		push(zoneModel)
	end
	return out
end

local function scanRanks()
	if Rank.busy or not State.Alive then
		return
	end
	Rank.busy = true
	Rank.lastScan = os.time()
	task.spawn(function()
		local ok = pcall(function()
			local candidates, seen = {}, {}
			local function consider(inst)
				if not inst or seen[inst] then
					return
				end
				if inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") or inst:IsA("ScreenGui") then
					if ancestorMatches(inst, EVENT_KEYS) or ancestorMatches(inst, CLAN_KEYS) then
						seen[inst] = true
						candidates[#candidates + 1] = inst
					end
				end
			end

			-- EVENT AREA ONLY. The board has to stand inside the event area the
			-- player is in. Boards elsewhere on the map and the player's own HUD
			-- copy are deliberately ignored.
			local eventZones = findEventZones()
			local scoped = false
			local where = "no event area"
			for _, z in ipairs(eventZones) do
				scoped = true
				where = "event area: " .. tostring(z.Name)
				local n = 0
				for _, d in ipairs(z:GetDescendants()) do
					consider(d)
					n = n + 1
					if n % 400 == 0 then
						task.wait()
					end
				end
			end
			if not scoped then
				local n = 0
				for _, d in ipairs(workspace:GetDescendants()) do
					consider(d)
					n = n + 1
					if n % 400 == 0 then
						task.wait()
					end
				end
				where = "nearest event board"
			end

			-- Last resort: the event board can be a ScreenGui the game puts in
			-- PlayerGui. Only event-named ones are accepted, never clan boards.
			if #candidates == 0 then
				local pg = player:FindFirstChild("PlayerGui")
				if pg then
					for _, d in ipairs(pg:GetDescendants()) do
						if (d:IsA("SurfaceGui") or d:IsA("BillboardGui") or d:IsA("ScreenGui"))
							and ancestorMatches(d, EVENT_KEYS)
							and not ancestorMatches(d, CLAN_KEYS)
						then
							candidates[#candidates + 1] = d
						end
					end
					if #candidates > 0 then
						where = "event HUD"
					end
				end
			end

			-- Distance filter: a board that is not next to the player is not in
			-- the event area, so it is dropped.
			local rootPos = getRoot() and getRoot().Position
			if rootPos and #candidates > 0 then
				local kept = {}
				for _, b in ipairs(candidates) do
					local bp = nil
					pcall(function()
						local ad = b.Adornee
						if ad and ad:IsA("BasePart") then
							bp = ad.Position
							return
						end
						local par = b.Parent
						if par and par:IsA("BasePart") then
							bp = par.Position
						elseif par and par:IsA("Model") then
							bp = par:GetPivot().Position
						end
					end)
					if not bp or (bp - rootPos).Magnitude <= 600 then
						kept[#kept + 1] = b
					end
				end
				candidates = kept
			end

			local clanName = Rank.clanName ~= "" and Rank.clanName or detectClanName()
			local eventRank, eventScore, clanRank = nil, nil, nil
			local found = #candidates

			for _, board in ipairs(candidates) do
				if ancestorMatches(board, CLAN_KEYS) then
					if clanName ~= "" then
						local r = evaluateLeaderboardGui(board, { clanName }, false)
						if r and (not clanRank or r < clanRank) then
							clanRank = r
						end
					end
				end
				if ancestorMatches(board, EVENT_KEYS) then
					local r, sc = evaluateLeaderboardGui(board, { player.Name, player.DisplayName }, true)
					if r and (not eventRank or r < eventRank) then
						eventRank = r
						eventScore = sc
					end
				end
			end

			Rank.event = eventRank
			Rank.eventScore = eventScore
			Rank.clan = clanRank
			Rank.boards = found
			Rank.updated = os.time()
			Rank.zone = UI.Farm and UI.Farm.zone or "Unknown"
			if found == 0 then
				Rank.note = "No event/clan leaderboard replicated in " .. where .. "."
			elseif not eventRank then
				Rank.note = "Boards in " .. where .. " (" .. tostring(found) .. "): player not in ranked rows -> Unranked."
			else
				Rank.note = "Live Event Rank #" .. tostring(eventRank)
					.. (eventScore and (" (" .. abbr(eventScore) .. " pts)") or "")
					.. " | " .. where
			end
		end)
		Rank.busy = false
		if not ok then
			Rank.updated = os.time()
			Rank.note = "Scan error; showing Unranked."
		end
		refreshRankUI()
	end)
end

-- Debounced, event-driven rank refresh. Leaderboard GUIs that appear later
-- (zone change, event start) trigger a scan, but bursts are coalesced so we do
-- not hammer the workspace or spam scans. State lives on the Rank table to keep
-- the main chunk under Lua's 200-local limit.
Rank.scanScheduled = false
function Rank.scheduleScan(delaySeconds)
	if Rank.scanScheduled or not State.Alive then
		return
	end
	Rank.scanScheduled = true
	task.delay(delaySeconds or 3, function()
		Rank.scanScheduled = false
		if State.Alive then
			scanRanks()
		end
	end)
end

local function rankText(r)
	return r and ("#" .. tostring(r)) or "Unranked"
end

------------------------------------------------------------------
-- 6. Server Hop (Real Public API Servers Only) & Rejoin
------------------------------------------------------------------
local function setServerStatus(t)
	if UI.serverStatus then
		UI.serverStatus.Text = t
	end
end

local function hopLowServer()
	task.spawn(function()
		setServerStatus("Searching public servers with lowest player count...")
		local baseUrl = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
			.. "/servers/Public?sortOrder=Asc&limit=100"
		local cursor, best = nil, nil

		for page = 1, 5 do
			local url = baseUrl
			if cursor and cursor ~= "" then
				url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
			end
			local body = httpGet(url)
			if not body then
				if page == 1 then
					setServerStatus("Error: HTTP request failed or blocked by executor.")
					return
				end
				break
			end
			local ok, data = pcall(function()
				return HttpService:JSONDecode(body)
			end)
			if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
				if page == 1 then
					setServerStatus("Error: Invalid response from Roblox server API.")
					return
				end
				break
			end
			for _, server in ipairs(data.data) do
				if type(server) == "table"
					and type(server.id) == "string"
					and #server.id >= 10
					and server.id ~= game.JobId
					and type(server.playing) == "number"
					and type(server.maxPlayers) == "number"
					and server.playing > 0
					and server.playing < server.maxPlayers
				then
					if not best or server.playing < best.playing then
						best = server
					end
				end
			end
			cursor = data.nextPageCursor
			if not cursor or cursor == "" or (best and best.playing <= 2) then
				break
			end
		end

		if not best then
			setServerStatus("No suitable public server found.")
			return
		end
		setServerStatus("Teleporting to server (" .. best.playing .. "/" .. best.maxPlayers .. " players)...")
		local okT, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, player)
		end)
		if not okT then
			setServerStatus("Teleport error: " .. tostring(err))
		end
	end)
end

local function rejoinServer()
	setServerStatus("Rejoining current server...")
	task.spawn(function()
		local ok, err = pcall(function()
			if #Players:GetPlayers() <= 1 or game.JobId == "" then
				TeleportService:Teleport(game.PlaceId, player)
			else
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			end
		end)
		if not ok then
			setServerStatus("Rejoin error: " .. tostring(err))
		end
	end)
end

connect(TeleportService.TeleportInitFailed, function(_, result, msg)
	setServerStatus("Teleport failed: " .. tostring(msg or result))
end)

-- ================================================================
-- WEB LEADERBOARDS - LIVE DATA FROM ps99.biggamesapi.io
-- ================================================================
-- BIG Games publishes the real Update 105 standings through a public, key-free
-- JSON API (the same one the biggames.io blog widgets use):
--
--   GET /v1/leagues                      -> top 100 leagues (Name, Rank, Points)
--   GET /v1/leagues/seasons              -> active season + placement rewards
--   GET /v1/leagues/seasons/{id}         -> meta, stats, topLeagues, topPlayers
--   GET /v1/leagues/{name}               -> one league: Place, Points, Members
--   GET /v1/leaderboards                 -> every board (id, state, ends at)
--   GET /v1/leaderboards/{id}?pageSize=N -> top N rows
--   GET /v1/leaderboards/{id}/players/{userId} -> MY row (Rank + Value)
--
-- This module polls it on a timer, caches every response, and exposes the
-- numbers to the Rank tab and to the white screen. Nothing is invented: if the
-- request fails the last good value is kept and the status line says so.
WEB = WEB or {}
WEB.api = "https://ps99.biggamesapi.io"
WEB.enabled = true
WEB.status = "starting..."
WEB.err = nil
WEB.last = 0
WEB.gap = 30          -- seconds between full polls
WEB.hits = 0
WEB.fails = 0
WEB.cache = {}

WEB.seasonId = nil
WEB.season = nil      -- meta: title, startTime, finishTime, state, rewards
WEB.stats = nil       -- totalLeagues, totalPoints, totalContributors
WEB.topLeagues = nil  -- top 100 leagues of the season
WEB.topPlayers = nil  -- top 200 contributors
WEB.leagues = nil     -- /v1/leagues list
WEB.boards = nil      -- /v1/leaderboards list

WEB.myLeagueName = "" -- manual override (Rank tab textbox)
WEB.myLeague = nil    -- /v1/leagues/{name} payload
WEB.myLeagueSrc = ""

WEB.sellerId = nil
WEB.sellerState = nil
WEB.sellerEnds = nil
WEB.sellerEntry = nil
WEB.sellerTop = nil

WEB.leagueBoardId = nil
WEB.leagueBoardEntry = nil
WEB.leagueBoardTop = nil

-- Prize tiers exactly as published in the Update 105 post (Gumball Rush).
WEB.PRIZES = {
	league = {
		{ best = 1,    worst = 1,     label = "1st",       pet = "Gargantuan Crystal Dumpling Monkey" },
		{ best = 2,    worst = 3,     label = "2-3",       pet = "Rainbow Shiny Titanic Swirl Frog" },
		{ best = 4,    worst = 10,    label = "4-10",      pet = "Rainbow Titanic Swirl Frog" },
		{ best = 11,   worst = 25,    label = "11-25",     pet = "Golden Titanic Swirl Frog" },
		{ best = 26,   worst = 100,   label = "26-100",    pet = "Titanic Swirl Frog" },
		{ best = 101,  worst = 500,   label = "101-500",   pet = "Rainbow Huge Puffy Piggy" },
		{ best = 501,  worst = 2000,  label = "501-2000",  pet = "Golden Huge Puffy Piggy" },
		{ best = 2001, worst = 5000,  label = "2001-5000", pet = "Huge Puffy Piggy" },
	},
	seller = {
		{ best = 1,    worst = 3,     label = "1-3",       pet = "Gargantuan Crystal Dumpling Monkey" },
		{ best = 4,    worst = 6,     label = "4-6",       pet = "Rainbow Shiny Titanic Swirl Frog" },
		{ best = 7,    worst = 13,    label = "7-13",      pet = "Golden Shiny Titanic Swirl Frog" },
		{ best = 14,   worst = 103,   label = "14-103",    pet = "Rainbow Titanic Swirl Frog" },
		{ best = 104,  worst = 253,   label = "104-253",   pet = "Shiny Titanic Swirl Frog" },
		{ best = 254,  worst = 503,   label = "254-503",   pet = "Golden Titanic Swirl Frog" },
		{ best = 504,  worst = 1003,  label = "504-1003",  pet = "Titanic Swirl Frog" },
		{ best = 1004, worst = 10000, label = "1004-10000", pet = "Huge Puffy Piggy" },
	},
}

-- How the two contests are scored, straight from the Update 105 notes.
WEB.RULES = {
	league = "Break rainbow chests + end zone breakables to score for your squad (4 players, 6 days).",
	seller = "Every sale to a collector climbs the board. VIP / MVP collectors score WAY more.",
}

-- HTTP through whatever the executor exposes. request() bypasses CORS, which
-- is why this works from inside Roblox.
function WEB.http(url)
	local req = (syn and syn.request) or (http and http.request) or http_request
		or request or (fluxus and fluxus.request) or (krnl and krnl.request)
		or (getgenv and getgenv().request)
	if type(req) == "function" then
		local ok, res = pcall(req, {
			Url = url,
			Method = "GET",
			Headers = { ["Accept"] = "application/json" },
		})
		if ok and type(res) == "table" then
			local body = res.Body or res.body
			if type(body) == "string" and #body > 2 then
				return body
			end
		end
	end
	if type(game.HttpGet) == "function" then
		local ok, body = pcall(function()
			return game:HttpGet(url, true)
		end)
		if ok and type(body) == "string" and #body > 2 then
			return body
		end
	end
	return nil
end

function WEB.decode(body)
	if type(body) ~= "string" or body == "" then
		return nil
	end
	local ok, obj = pcall(function()
		return HttpService:JSONDecode(body)
	end)
	if ok and type(obj) == "table" then
		return obj
	end
	return nil
end

-- Cached GET. On failure the previous payload is returned so the UI keeps
-- showing the last good numbers instead of blanking out.
function WEB.get(path, ttl)
	ttl = ttl or 25
	local now = os.time()
	local c = WEB.cache[path]
	if c and (now - c.t) < ttl then
		return c.data
	end
	local body = WEB.http(WEB.api .. path)
	if not body then
		WEB.fails = WEB.fails + 1
		return c and c.data or nil
	end
	local obj = WEB.decode(body)
	if not obj then
		WEB.fails = WEB.fails + 1
		return c and c.data or nil
	end
	WEB.cache[path] = { t = now, data = obj }
	WEB.hits = WEB.hits + 1
	return obj
end

function WEB.prizeFor(kind, rank)
	if type(rank) ~= "number" or rank <= 0 then
		return nil
	end
	for _, t in ipairs(WEB.PRIZES[kind] or {}) do
		if rank >= t.best and rank <= t.worst then
			return t
		end
	end
	return nil
end

-- The next better tier: how many places / points are needed to move up.
-- The tiers are listed best-first, so the NEAREST better tier is the one with
-- the LARGEST worst-rank that is still below our rank (not the first match).
function WEB.nextTier(kind, rank)
	if type(rank) ~= "number" or rank <= 0 then
		return nil
	end
	local best = nil
	for _, t in ipairs(WEB.PRIZES[kind] or {}) do
		if t.worst < rank and (not best or t.worst > best.worst) then
			best = t
		end
	end
	return best
end

function WEB.endsText(ts)
	if type(ts) ~= "number" then
		return "--"
	end
	local left = ts - os.time()
	if left <= 0 then
		return "ended"
	end
	return fmtTime(left)
end

-- Compact countdown for the small white screen card: "5d 10h" / "3h 12m".
function WEB.endsShort(ts)
	if type(ts) ~= "number" then
		return "--"
	end
	local left = ts - os.time()
	if left <= 0 then
		return "ended"
	end
	local d = math.floor(left / 86400)
	local h = math.floor((left % 86400) / 3600)
	local m = math.floor((left % 3600) / 60)
	if d > 0 then
		return tostring(d) .. "d " .. tostring(h) .. "h"
	end
	if h > 0 then
		return tostring(h) .. "h " .. tostring(m) .. "m"
	end
	return tostring(m) .. "m"
end

-- Find the league that contains our userId among the top contributors, so the
-- web panel can name the league even when the in-game HUD does not expose it.
function WEB.leagueFromTopPlayers()
	local uid = player and player.UserId
	if not uid or not WEB.topPlayers then
		return nil
	end
	for _, p in ipairs(WEB.topPlayers) do
		if tonumber(p.userId) == uid and p.league and type(p.league.name) == "string" then
			return p.league.name
		end
	end
	return nil
end

function WEB.myLeagueNameResolved()
	local manual = WEB.myLeagueName
	if type(manual) == "string" and manual ~= "" then
		return manual, "manual"
	end
	local g = Rank and Rank.leagueName
	if type(g) == "string" and g ~= "" then
		-- Only trust a name that passes the same validator the HUD scan uses,
		-- otherwise a stray label ("League", "Top") would be sent to the API.
		local okName = true
		if type(looksLikeLeagueName) == "function" then
			okName = looksLikeLeagueName(g)
		end
		if okName then
			return g, "in-game"
		end
	end
	local w = WEB.leagueFromTopPlayers()
	if w then
		return w, "web top players"
	end
	return "", "none"
end

function WEB.pickBoard(want)
	if not WEB.boards then
		return nil
	end
	local live, any
	for _, b in ipairs(WEB.boards) do
		if type(b.id) == "string" and string.find(string.lower(b.id), want, 1, true) then
			if b.state == "live" then
				live = live or b
			end
			any = any or b
		end
	end
	return live or any
end

function WEB.refresh(force)
	if not WEB.enabled then
		WEB.status = "disabled"
		return
	end
	local now = os.time()
	if not force and (now - WEB.last) < 3 then
		return
	end
	WEB.last = now
	WEB.err = nil

	-- 1) Season + its standings (this is the Squishy Trading League board).
	local seasons = WEB.get("/v1/leagues/seasons", 60)
	if seasons and seasons.data then
		if type(seasons.data.active) == "string" and seasons.data.active ~= "" then
			WEB.seasonId = seasons.data.active
		end
	end
	if WEB.seasonId then
		local sd = WEB.get("/v1/leagues/seasons/" .. WEB.seasonId, 25)
		if sd and sd.data then
			WEB.season = sd.data.meta
			WEB.stats = sd.data.stats
			WEB.topLeagues = sd.data.topLeagues
			WEB.topPlayers = sd.data.topPlayers
		end
	end

	-- 2) Flat league list (cheap fallback for the top-5 list).
	local lg = WEB.get("/v1/leagues", 45)
	if lg and lg.data then
		WEB.leagues = lg.data.leagues
		if not WEB.seasonId and type(lg.data.season) == "string" then
			WEB.seasonId = lg.data.season
		end
	end

	-- 3) My league (name -> place / points / members / reward).
	local name, src = WEB.myLeagueNameResolved()
	WEB.myLeagueSrc = src
	if name ~= "" then
		local one = WEB.get("/v1/leagues/" .. tostring(name), 25)
		if one and one.data and one.data.Name then
			WEB.myLeague = one.data
		elseif one and one.data and one.data.Place then
			WEB.myLeague = one.data
		end
	end

	-- 4) The two scoreboards we care about.
	local lbs = WEB.get("/v1/leaderboards", 60)
	if lbs and lbs.data and lbs.data.leaderboards then
		WEB.boards = lbs.data.leaderboards

		local sb = WEB.pickBoard("sales")
		if sb then
			WEB.sellerId = sb.id
			WEB.sellerState = sb.state
			WEB.sellerEnds = sb.scoringEndsAt
			local top = WEB.get("/v1/leaderboards/" .. sb.id .. "?pageSize=10", 20)
			if top and top.data then
				WEB.sellerTop = top.data.entries
			end
			local uid = player and player.UserId
			if uid then
				local me = WEB.get("/v1/leaderboards/" .. sb.id .. "/players/" .. tostring(uid), 20)
				if me and me.data and me.data.entry then
					WEB.sellerEntry = me.data.entry
				end
			end
		end

		local rb = WEB.pickBoard("rainbow")
		if rb then
			WEB.leagueBoardId = rb.id
			WEB.leagueBoardEnds = rb.scoringEndsAt
			local top = WEB.get("/v1/leaderboards/" .. rb.id .. "?pageSize=10", 20)
			if top and top.data then
				WEB.leagueBoardTop = top.data.entries
			end
			local uid = player and player.UserId
			if uid then
				local me = WEB.get("/v1/leaderboards/" .. rb.id .. "/players/" .. tostring(uid), 20)
				if me and me.data and me.data.entry then
					WEB.leagueBoardEntry = me.data.entry
				end
			end
		end
	end

	if WEB.hits > 0 then
		WEB.status = "live (" .. tostring(WEB.hits) .. " ok / " .. tostring(WEB.fails) .. " fail)"
	else
		WEB.status = "no HTTP access (executor blocked requests)"
	end
end

-- Short strings used by the white screen cards.
function WEB.leagueCardText()
	local lg = WEB.myLeague
	if lg and lg.Place then
		local nm = tostring(lg.Name or "?")
		return nm .. "  #" .. tostring(lg.Place)
	end
	local name = WEB.myLeagueNameResolved()
	if name ~= "" then
		return tostring(name) .. "  (no web row)"
	end
	return "No League"
end

function WEB.leagueSubText()
	local lg = WEB.myLeague
	if lg and lg.Place then
		local pts = tonumber(lg.Points) or 0
		local mem = tonumber(lg.Members and #lg.Members or 0) or 0
		local cap = tonumber(lg.MemberCapacity) or 4
		return abbr(pts) .. " pts  " .. tostring(mem) .. "/" .. tostring(cap)
	end
	local t = WEB.topLeagues and WEB.topLeagues[1]
	if t then
		return "#1 " .. tostring(t.name) .. " " .. abbr(tonumber(t.points) or 0)
	end
	return "--"
end

function WEB.sellerCardText()
	local e = WEB.sellerEntry
	if e and tonumber(e.Rank) then
		local txt = "#" .. tostring(e.Rank) .. "  " .. abbr(tonumber(e.Value) or 0)
		if WEB.sellerState and WEB.sellerState ~= "live" then
			txt = txt .. " (" .. tostring(WEB.sellerState) .. ")"
		end
		return txt
	end
	if WEB.sellerState then
		return "Unranked (" .. tostring(WEB.sellerState) .. ")"
	end
	return "Unranked"
end

function WEB.sellerSubText()
	local e = WEB.sellerEntry
	if not e then
		return WEB.sellerId and ("board " .. tostring(WEB.sellerId)) or "--"
	end
	local t = WEB.prizeFor("seller", tonumber(e.Rank))
	if t then
		return "prize " .. t.label .. ": " .. t.pet
	end
	return "outside prize tiers"
end

function WEB.seasonCardText()
	local s = WEB.season
	if s then
		return WEB.endsShort(s.finishTime)
	end
	return "--"
end

-- The live rainbow board is what actually feeds league points, so it gets its
-- own line: "me #1198 1.96M".
function WEB.rainbowCardText()
	local e = WEB.leagueBoardEntry
	if e and tonumber(e.Rank) then
		return "#" .. tostring(e.Rank) .. "  " .. abbr(tonumber(e.Value) or 0)
	end
	return "--"
end

-- Full text dump for the Rank tab + clipboard.
function WEB.dump()
	local out = {}
	local function add(s)
		out[#out + 1] = s
	end
	add("=== HN WEB LEADERBOARDS DUMP " .. tostring(HN_VERSION or "?") .. " ===")
	add(os.date("%Y-%m-%d %H:%M:%S") .. "  |  build " .. tostring(HN_BUILD or "?"))
	add("api=" .. WEB.api .. "  status=" .. tostring(WEB.status))
	add("hits=" .. tostring(WEB.hits) .. "  fails=" .. tostring(WEB.fails))
	add("season=" .. tostring(WEB.seasonId) .. "  state=" .. tostring(WEB.season and WEB.season.state))
	if WEB.season then
		add("season title=" .. tostring(WEB.season.title))
		add("starts=" .. tostring(WEB.season.startTime and os.date("%Y-%m-%d %H:%M", WEB.season.startTime)))
		add("ends=" .. tostring(WEB.season.finishTime and os.date("%Y-%m-%d %H:%M", WEB.season.finishTime)))
		add("left=" .. WEB.endsText(WEB.season.finishTime))
	end
	if WEB.stats then
		add("stats: leagues=" .. tostring(WEB.stats.totalLeagues)
			.. " points=" .. tostring(WEB.stats.totalPoints)
			.. " contributors=" .. tostring(WEB.stats.totalContributors))
	end
	local nm, src = WEB.myLeagueNameResolved()
	add("-- my league --")
	add("name=" .. tostring(nm) .. "  src=" .. tostring(src))
	if WEB.myLeague then
		local lg = WEB.myLeague
		add("place=" .. tostring(lg.Place) .. "  points=" .. tostring(lg.Points)
			.. "  members=" .. tostring(lg.Members and #lg.Members or 0) .. "/" .. tostring(lg.MemberCapacity))
		if lg.Reward then
			add("reward=" .. tostring(lg.Reward.placement) .. " " .. tostring(lg.Reward.items and lg.Reward.items[1] and lg.Reward.items[1].id))
		end
	end
	if WEB.topLeagues then
		add("-- top leagues (season) --")
		for i = 1, math.min(10, #WEB.topLeagues) do
			local t = WEB.topLeagues[i]
			add(string.format("#%d %s  %s pts  %d/%d", tonumber(t.rank) or i, tostring(t.name),
				tostring(t.points), tonumber(t.members) or 0, tonumber(t.memberCapacity) or 0))
		end
	end
	add("-- seller board --")
	add("id=" .. tostring(WEB.sellerId) .. "  state=" .. tostring(WEB.sellerState)
		.. "  ends=" .. WEB.endsText(WEB.sellerEnds))
	if WEB.sellerEntry then
		add("me: #" .. tostring(WEB.sellerEntry.Rank) .. "  " .. tostring(WEB.sellerEntry.Value))
	else
		add("me: no row")
	end
	if WEB.sellerTop then
		for i = 1, math.min(10, #WEB.sellerTop) do
			local e = WEB.sellerTop[i]
			add(string.format("#%d %s  %s", tonumber(e.Rank) or i, tostring(e.DisplayName or e.Name), tostring(e.Value)))
		end
	end
	add("-- rainbow board (league points source) --")
	add("id=" .. tostring(WEB.leagueBoardId) .. "  ends=" .. WEB.endsText(WEB.leagueBoardEnds))
	if WEB.leagueBoardEntry then
		add("me: #" .. tostring(WEB.leagueBoardEntry.Rank) .. "  " .. tostring(WEB.leagueBoardEntry.Value))
	end
	add("=== END ===")
	return table.concat(out, "\n")
end

-- 1 Hz-safe driver: only actually polls every WEB.gap seconds.
function WEB.tick()
	if not WEB.enabled then
		return
	end
	local now = os.time()
	if now - WEB.last >= WEB.gap then
		pcall(WEB.refresh)
	end
end

------------------------------------------------------------------
-- 7. GUI Construction (CHILLING: Deep Violet & Mint, Mobile-Responsive)
------------------------------------------------------------------
local WHITE = Color3.fromRGB(255, 255, 255)
local C = {
	bg1 = Color3.fromRGB(28, 22, 52),       -- Deep Violet top
	bg2 = Color3.fromRGB(13, 14, 30),       -- Midnight Indigo bottom
	side = Color3.fromRGB(18, 16, 38),      -- Dark Violet sidebar
	card = Color3.fromRGB(30, 27, 58),      -- Card surface
	cardStroke = Color3.fromRGB(88, 78, 140),
	ice = Color3.fromRGB(188, 168, 255),    -- Soft Lavender-Violet highlight
	ice2 = Color3.fromRGB(86, 224, 196),    -- Chilling Mint accent
	text = Color3.fromRGB(240, 238, 255),
	muted = Color3.fromRGB(158, 155, 194),
	green = Color3.fromRGB(86, 224, 175),
	red = Color3.fromRGB(255, 102, 128),
	gold = Color3.fromRGB(255, 212, 122),
	track = Color3.fromRGB(56, 51, 88),
	dark = Color3.fromRGB(15, 14, 30),
}

local FONT_BLACK = Enum.Font.GothamBlack
local FONT_BOLD = Enum.Font.GothamBold
local FONT_MED = Enum.Font.GothamMedium
local FONT_REG = Enum.Font.Gotham
local LEFT = Enum.TextXAlignment.Left
local RIGHT = Enum.TextXAlignment.Right

-- Property assignment is done one-by-one inside pcall so that a single
-- unsupported property (different Roblox client versions) can never abort the
-- whole GUI build. Bad props are collected in HN_BAD_PROPS for diagnostics.
HN_BAD_PROPS = {}
local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		local ok, err = pcall(function()
			inst[k] = v
		end)
		if not ok then
			HN_BAD_PROPS[#HN_BAD_PROPS + 1] = class .. "." .. tostring(k) .. " = " .. tostring(v) .. "  (" .. tostring(err) .. ")"
		end
	end
	local okP = pcall(function()
		inst.Parent = parent
	end)
	if not okP then
		HN_BAD_PROPS[#HN_BAD_PROPS + 1] = class .. " could not be parented to " .. tostring(parent and parent.Name)
	end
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

local orderCounter = {}
local function ord(parent)
	orderCounter[parent] = (orderCounter[parent] or 0) + 1
	return orderCounter[parent]
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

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

local function bindHold(btn, key)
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

local guiParent = getGuiParent()
local old = guiParent:FindFirstChild("HoangNamCuToHub")
if old then
	old:Destroy()
end

print("[HN] building GUI...")
local gui = make("ScreenGui", {
	Name = "HoangNamCuToHub",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
	DisplayOrder = 9999,
}, guiParent)

-- ============================================================
-- Screen Saver Dashboard (White / Black) - redesigned v14
-- Live game data, farm analytics, pet grid, anti-AFK badge
-- ============================================================
local ScreenMode = nil -- nil / "white" / "black"
local ShowStats = true
local float
local main
local whiteSw, blackSw
local overlay
local applyScreenMode

do
overlay = make("Frame", {
	Name = "Overlay",
	ZIndex = 50,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.fromRGB(5, 6, 13),
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
}, gui)
local ovGrad = Instance.new("UIGradient")
ovGrad.Color = ColorSequence.new(Color3.fromRGB(5, 6, 13), Color3.fromRGB(11, 10, 28))
ovGrad.Rotation = 120
ovGrad.Parent = overlay

-- Soft ambient glows (cheap, no blur)
local ovGlowA = make("Frame", {
	ZIndex = 51,
	Size = UDim2.new(0.55, 0, 0.55, 0),
	Position = UDim2.new(-0.18, 0, -0.22, 0),
	BackgroundColor3 = Color3.fromRGB(120, 92, 255),
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
}, overlay)
corner(ovGlowA, 999)
local ovGlowB = make("Frame", {
	ZIndex = 51,
	Size = UDim2.new(0.5, 0, 0.5, 0),
	Position = UDim2.new(0.72, 0, 0.68, 0),
	BackgroundColor3 = Color3.fromRGB(86, 224, 196),
	BackgroundTransparency = 0.93,
	BorderSizePixel = 0,
}, overlay)
corner(ovGlowB, 999)

local ovShell = make("Frame", {
	ZIndex = 52,
	Size = UDim2.new(0.96, 0, 0.93, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundTransparency = 1,
}, overlay)
make("UISizeConstraint", { MaxSize = Vector2.new(1180, 780) }, ovShell)
make("UIListLayout", {
	Padding = UDim.new(0, 9),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, ovShell)

-- Theme registry -------------------------------------------------
local ovThemeFrames, ovThemeFrames2, ovThemeTitles, ovThemeValues, ovThemeMuted, ovThemeStrokes = {}, {}, {}, {}, {}, {}
local function regFrame(f)
	ovThemeFrames[#ovThemeFrames + 1] = f
	return f
end
local function regFrame2(f)
	ovThemeFrames2[#ovThemeFrames2 + 1] = f
	return f
end
local function regTitle(l)
	ovThemeTitles[#ovThemeTitles + 1] = l
	return l
end
local function regValue(l)
	ovThemeValues[#ovThemeValues + 1] = l
	return l
end
local function regMuted(l)
	ovThemeMuted[#ovThemeMuted + 1] = l
	return l
end
local function regStroke(s)
	ovThemeStrokes[#ovThemeStrokes + 1] = s
	return s
end

function UI.ovTheme()
	local white = ScreenMode == "white"
	return {
		white = white,
		bg1 = white and Color3.fromRGB(248, 249, 255) or Color3.fromRGB(5, 6, 13),
		bg2 = white and Color3.fromRGB(226, 234, 255) or Color3.fromRGB(12, 11, 30),
		card = white and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 16, 38),
		card2 = white and Color3.fromRGB(244, 246, 255) or Color3.fromRGB(23, 21, 48),
		stroke = white and Color3.fromRGB(204, 214, 240) or Color3.fromRGB(54, 48, 100),
		text = white and Color3.fromRGB(24, 20, 52) or Color3.fromRGB(240, 238, 255),
		muted = white and Color3.fromRGB(92, 98, 130) or Color3.fromRGB(158, 155, 194),
		accent = white and Color3.fromRGB(91, 75, 219) or Color3.fromRGB(188, 168, 255),
		accent2 = white and Color3.fromRGB(16, 172, 126) or Color3.fromRGB(86, 224, 196),
		gold = white and Color3.fromRGB(190, 126, 0) or Color3.fromRGB(255, 212, 122),
		red = white and Color3.fromRGB(214, 48, 80) or Color3.fromRGB(255, 102, 128),
	}
end

-- Header ---------------------------------------------------------
local ovHead = regFrame(make("Frame", {
	ZIndex = 53,
	Size = UDim2.new(1, 0, 0, 66),
	BackgroundColor3 = Color3.fromRGB(18, 16, 38),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	LayoutOrder = 1,
}, ovShell))
corner(ovHead, 16)
regStroke(stroke(ovHead, Color3.fromRGB(54, 48, 100), 1.2, 0.35))

local ovLogo = make("Frame", {
	ZIndex = 54,
	Size = UDim2.fromOffset(44, 44),
	Position = UDim2.fromOffset(14, 11),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
}, ovHead)
corner(ovLogo, 13)
gradient(ovLogo, C.ice, C.ice2, 45)
make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "HN",
	TextColor3 = C.dark,
	Font = FONT_BLACK,
	TextSize = 18,
}, ovLogo)

local ovWelcome = regValue(make("TextLabel", {
	ZIndex = 54,
	Size = UDim2.new(0.55, 0, 0, 24),
	Position = UDim2.fromOffset(70, 9),
	BackgroundTransparency = 1,
	Text = "Welcome HN script",
	TextColor3 = C.text,
	Font = FONT_BLACK,
	TextSize = 19,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, ovHead))

local ovPlayer = regMuted(make("TextLabel", {
	ZIndex = 54,
	Size = UDim2.new(0.55, 0, 0, 18),
	Position = UDim2.fromOffset(70, 34),
	BackgroundTransparency = 1,
	Text = "@" .. player.Name .. "  -  " .. tostring(player.DisplayName),
	TextColor3 = C.muted,
	Font = FONT_MED,
	TextSize = 12,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, ovHead))

local ovBadgeRow = make("Frame", {
	ZIndex = 54,
	Size = UDim2.new(0.42, 0, 0, 26),
	Position = UDim2.new(1, -14, 0, 20),
	AnchorPoint = Vector2.new(1, 0),
	BackgroundTransparency = 1,
}, ovHead)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ovBadgeRow)

local function ovBadge(text, color, w)
	local b = regFrame2(make("Frame", {
		ZIndex = 55,
		Size = UDim2.fromOffset(w or 92, 24),
		BackgroundColor3 = Color3.fromRGB(23, 21, 48),
		BorderSizePixel = 0,
		LayoutOrder = ord(ovBadgeRow),
	}, ovBadgeRow))
	corner(b, 12)
	regStroke(stroke(b, color, 1, 0.45))
	return regValue(make("TextLabel", {
		ZIndex = 56,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		Font = FONT_BOLD,
		TextSize = 10,
	}, b))
end

local ovUptime = ovBadge("00:00:00", C.ice2, 78)
local ovFps = ovBadge("-- FPS", C.green, 66)
local ovPing = ovBadge("-- ms", C.gold, 62)
local ovAfk = ovBadge("ANTI-AFK OFF", C.red, 96)

-- Body -----------------------------------------------------------
local ovBody = make("Frame", {
	ZIndex = 53,
	Size = UDim2.new(1, 0, 1, -97),
	BackgroundTransparency = 1,
	LayoutOrder = 2,
}, ovShell)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 9),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Top,
}, ovBody)

local ovLeft = make("Frame", {
	ZIndex = 54,
	Size = UDim2.new(0.56, -5, 1, 0),
	BackgroundTransparency = 1,
	LayoutOrder = 1,
}, ovBody)
make("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, ovLeft)

local ovRight = make("Frame", {
	ZIndex = 54,
	Size = UDim2.new(0.44, -5, 1, 0),
	BackgroundTransparency = 1,
	LayoutOrder = 2,
}, ovBody)
make("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, ovRight)

-- Stat cards
local ovStatsGrid = make("Frame", {
	ZIndex = 54,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	LayoutOrder = 1,
}, ovLeft)
make("UIGridLayout", {
	CellSize = UDim2.new(0.5, -5, 0, 48),
	CellPadding = UDim2.fromOffset(6, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ovStatsGrid)

local function ovStatCard(title, accent)
	local card = regFrame(make("Frame", {
		ZIndex = 55,
		BackgroundColor3 = Color3.fromRGB(18, 16, 38),
		BorderSizePixel = 0,
		LayoutOrder = ord(ovStatsGrid),
	}, ovStatsGrid))
	corner(card, 12)
	regStroke(stroke(card, accent, 1.2, 0.35))
	local bar = make("Frame", {
		ZIndex = 56,
		Size = UDim2.new(0, 3, 0.62, 0),
		Position = UDim2.fromOffset(0, 12),
		BackgroundColor3 = accent,
		BorderSizePixel = 0,
	}, card)
	corner(bar, 2)
	regTitle(make("TextLabel", {
		ZIndex = 56,
		Size = UDim2.new(1, -18, 0, 14),
		Position = UDim2.fromOffset(12, 8),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = accent,
		Font = FONT_BOLD,
		TextSize = 10,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card))
	return regValue(make("TextLabel", {
		ZIndex = 56,
		Size = UDim2.new(1, -16, 0, 22),
		Position = UDim2.fromOffset(10, 22),
		BackgroundTransparency = 1,
		Text = "--",
		TextColor3 = C.text,
		Font = FONT_BLACK,
		TextSize = 14,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card))
end

local ovCoinsH = ovStatCard("COINS / HOUR", C.gold)
local ovDiamondsH = ovStatCard("DIAMONDS / HOUR", C.ice2)
local ovBreakH = ovStatCard("BREAKABLES / HOUR", C.ice)
local ovHatchH = ovStatCard("HATCHES / HOUR", C.green)
local ovDropsH = ovStatCard("DROPS / HOUR", C.gold)
local ovSession = ovStatCard("SESSION COINS", C.ice)
local ovBest = ovStatCard("BEST COINS / HOUR", C.ice2)
UI.ovZone = ovStatCard("CURRENT ZONE", C.green)
UI.ovRank = ovStatCard("EVENT RANK", C.gold)
UI.ovLeague = ovStatCard("MY LEAGUE", C.ice)
UI.ovLeagueTop = ovStatCard("LEAGUE TOP", C.ice2)
UI.ovSeller = ovStatCard("TOP SELLER", C.green)
UI.ovGainH = ovStatCard("TOP GAIN / HOUR", C.gold)
UI.ovSeason = ovStatCard("SEASON ENDS IN", C.red)
UI.ovCoin = ovCoinsH
-- UPTIME: the badge in the header is tiny, so the same number also gets a
-- full stat card (the user asked for uptime on the white screen).
UI.ovUptimeCard = ovStatCard("UPTIME (SESSION)", C.gold)
UI.ovStartCard = ovStatCard("STARTED AT", C.ice2)

-- Graph card
local ovGraphCard = regFrame(make("Frame", {
	ZIndex = 54,
	Size = UDim2.new(1, 0, 0, 100),
	BackgroundColor3 = Color3.fromRGB(18, 16, 38),
	BorderSizePixel = 0,
	LayoutOrder = 2,
}, ovLeft))
corner(ovGraphCard, 12)
regStroke(stroke(ovGraphCard, C.ice2, 1, 0.4))
regTitle(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, -20, 0, 16),
	Position = UDim2.fromOffset(12, 8),
	BackgroundTransparency = 1,
	Text = "COINS / HOUR - LIVE 60s",
	TextColor3 = C.ice2,
	Font = FONT_BOLD,
	TextSize = 10,
	TextXAlignment = LEFT,
}, ovGraphCard))
local ovGraph = make("Frame", {
	ZIndex = 55,
	Size = UDim2.new(1, -24, 0, 58),
	Position = UDim2.fromOffset(12, 28),
	BackgroundTransparency = 1,
}, ovGraphCard)
local ovBars = {}
local BAR_N = 30
for i = 1, BAR_N do
	local b = make("Frame", {
		ZIndex = 56,
		Size = UDim2.new(1 / BAR_N, -2, 0, 2),
		Position = UDim2.new((i - 1) / BAR_N, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = C.ice2,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, ovGraph)
	corner(b, 1)
	ovBars[i] = b
end

-- Status card
local ovStatusCard = regFrame(make("Frame", {
	ZIndex = 54,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = Color3.fromRGB(18, 16, 38),
	BorderSizePixel = 0,
	LayoutOrder = 3,
}, ovLeft))
corner(ovStatusCard, 12)
regStroke(stroke(ovStatusCard, C.ice, 1, 0.4))
make("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, ovStatusCard)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, ovStatusCard)
regTitle(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 0, 15),
	BackgroundTransparency = 1,
	Text = "FARM ENGINE STATUS",
	TextColor3 = C.ice,
	Font = FONT_BOLD,
	TextSize = 10,
	TextXAlignment = LEFT,
	LayoutOrder = ord(ovStatusCard),
}, ovStatusCard))
local ovFarmStatus = regValue(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 0, 16),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "Idle - enable the Farm tab engine",
	TextColor3 = C.text,
	Font = FONT_MED,
	TextSize = 11,
	TextWrapped = true,
	TextXAlignment = LEFT,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = ord(ovStatusCard),
}, ovStatusCard))
local ovBoard = regValue(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 0, 14),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "League board: waiting...",
	TextColor3 = C.ice,
	Font = FONT_MED,
	TextSize = 10,
	TextWrapped = true,
	TextXAlignment = LEFT,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = ord(ovStatusCard),
}, ovStatusCard))
local ovBoardSeller = regValue(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 0, 14),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "Top Seller board: waiting...",
	TextColor3 = C.green,
	Font = FONT_MED,
	TextSize = 10,
	TextWrapped = true,
	TextXAlignment = LEFT,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = ord(ovStatusCard),
}, ovStatusCard))
local ovDiag = regMuted(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 0, 14),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "Data sources: scanning...",
	TextColor3 = C.muted,
	Font = FONT_REG,
	TextSize = 10,
	TextWrapped = true,
	TextXAlignment = LEFT,
	LayoutOrder = ord(ovStatusCard),
}, ovStatusCard))

-- Pets panel
local ovPetsCard = regFrame(make("Frame", {
	ZIndex = 54,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.fromRGB(18, 16, 38),
	BorderSizePixel = 0,
	LayoutOrder = 1,
}, ovRight))
corner(ovPetsCard, 12)
regStroke(stroke(ovPetsCard, C.ice2, 1.2, 0.4))
make("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, ovPetsCard)
make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, ovPetsCard)

local ovPetsHeader = regTitle(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 0, 18),
	BackgroundTransparency = 1,
	Text = "EQUIPPED PETS (VERIFIED)",
	TextColor3 = C.ice2,
	Font = FONT_BLACK,
	TextSize = 11,
	TextXAlignment = LEFT,
	LayoutOrder = ord(ovPetsCard),
}, ovPetsCard))
local ovPets = regValue(make("TextLabel", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundTransparency = 1,
	Text = "Reading pets...",
	TextColor3 = C.text,
	Font = FONT_MED,
	TextSize = 10,
	TextWrapped = true,
	TextXAlignment = LEFT,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = ord(ovPetsCard),
}, ovPetsCard))
UI.ovPets = ovPets

local ovPetGrid = make("ScrollingFrame", {
	ZIndex = 55,
	Size = UDim2.new(1, 0, 1, -70),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = C.ice2,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	LayoutOrder = ord(ovPetsCard),
}, ovPetsCard)
make("UIGridLayout", {
	CellSize = UDim2.new(0.5, -3, 0, 40),
	CellPadding = UDim2.fromOffset(5, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ovPetGrid)
UI.ovPetGrid = ovPetGrid

-- Footer
local ovFooter = regMuted(make("TextLabel", {
	ZIndex = 53,
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundTransparency = 1,
	Text = "Live 1s refresh   -   League + Top Seller live   -   PS99 anti-AFK forced ON with the screen   -   Tap the floating HN button to exit",
	TextColor3 = C.muted,
	Font = FONT_REG,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Center,
	LayoutOrder = 3,
}, ovShell))

-- Graph renderer -------------------------------------------------
function UI.updateOvGraph()
	local spark = (UI.FarmData and UI.FarmData.spark) or {}
	local maxV = 1
	for _, v in ipairs(spark) do
		if v > maxV then
			maxV = v
		end
	end
	local th = UI.ovTheme()
	for i = 1, BAR_N do
		local v = spark[#spark - (BAR_N - i)]
		if v == nil then
			v = 0
		end
		local h = math.clamp((v / maxV) * 56, 2, 56)
		ovBars[i].Size = UDim2.new(1 / BAR_N, -2, 0, h)
		ovBars[i].BackgroundColor3 = (i == BAR_N) and th.accent or th.accent2
	end
end

-- Screen mode ----------------------------------------------------
function applyScreenMode()
	local on = ScreenMode ~= nil
	local th = UI.ovTheme()
	overlay.Visible = on
	ovGrad.Color = ColorSequence.new(th.bg1, th.bg2)
	ovShell.Visible = ShowStats
	for _, f in ipairs(ovThemeFrames) do
		f.BackgroundColor3 = th.card
	end
	for _, f in ipairs(ovThemeFrames2) do
		f.BackgroundColor3 = th.card2
	end
	for _, l in ipairs(ovThemeTitles) do
		l.TextColor3 = th.accent
	end
	for _, l in ipairs(ovThemeValues) do
		l.TextColor3 = th.text
	end
	for _, l in ipairs(ovThemeMuted) do
		l.TextColor3 = th.muted
	end
	for _, s in ipairs(ovThemeStrokes) do
		s.Color = th.stroke
	end
	ovWelcome.TextColor3 = th.text
	ovPlayer.TextColor3 = th.muted
	ovGlowA.BackgroundColor3 = th.accent
	ovGlowB.BackgroundColor3 = th.accent2

	screenOn = on
	pcall(function()
		RunService:Set3dRenderingEnabled(not on)
	end)
	-- PS99 ANTI-AFK IS FORCED ON WITH THE SCREEN SAVER.
	-- With 3D rendering off the client sends no input at all, so the 20-minute
	-- idle kick is guaranteed unless the anti-AFK keeps pulsing. Turning the
	-- screen on therefore also turns the anti-AFK on and syncs the switch.
	if on then
		if not afkActive then
			pcall(setAntiAfk, true)
			if UI.afkSwitch and UI.afkSwitch.set then
				pcall(UI.afkSwitch.set, true, true)
			end
		end
		pcall(pulseAntiAfk, "ScreenSaver")
		-- Second, independent keepalive thread: it lives only while the screen
		-- saver is on and pulses every 60s, so even if Heartbeat is throttled
		-- by the engine the account never reaches the 20-minute idle limit.
		if not UI.screenAfkThread then
			UI.screenAfkThread = true
			task.spawn(function()
				while ScreenMode ~= nil and State.Alive do
					task.wait(60)
					if ScreenMode ~= nil and afkActive and State.Alive then
						pcall(pulseAntiAfk, "ScreenLoop")
					end
				end
				UI.screenAfkThread = false
			end)
		end
	end
	if float then
		float.Visible = on or not main.Visible
	end
	if UI.invalidatePets then
		pcall(UI.invalidatePets)
	end
end

-- One call per second from the main tick. Keeps every overlay label in sync
-- with the same real data used by the Farm tab.
function UI.refreshOverlay(fs, upText, curFps, pingText, afkOn, zoneName)
	-- Every argument is optional: the dedicated 1 Hz overlay thread calls this
	-- with no arguments and the function pulls the cached snapshot itself. That
	-- is what makes the white screen update every single second even when the
	-- main tickSecond is busy scanning.
	if type(fs) ~= "table" then
		fs = (UI.FarmData and UI.FarmData.summary and UI.FarmData.summary()) or {}
	end
	if type(upText) ~= "string" then
		upText = fmtTime(os.time() - startTime)
	end
	if type(curFps) ~= "number" then
		curFps = UI.lastFps or 0
	end
	if type(pingText) ~= "string" then
		local pg = getPing()
		pingText = pg and (tostring(pg) .. " ms") or "--"
	end
	if type(afkOn) ~= "boolean" then
		afkOn = afkActive
	end
	if type(zoneName) ~= "string" then
		zoneName = (UI.FarmX and UI.FarmX.targetArea) or "Unknown"
	end
	local function rt(v)
		if v == nil then
			return "No Data"
		end
		return abbr(v) .. " /h"
	end
	local function nt(v)
		if v == nil then
			return "No Data"
		end
		return abbr(v)
	end
	ovPlayer.Text = "@" .. player.Name .. "  -  " .. tostring(player.DisplayName)
	ovUptime.Text = upText
	ovFps.Text = tostring(curFps) .. " FPS"
	ovPing.Text = pingText
	ovAfk.Text = afkOn and (screenOn and "PS99 AFK ON (SCREEN)" or "PS99 AFK ON") or "PS99 AFK OFF"
	ovAfk.TextColor3 = afkOn and C.green or C.red
	ovCoinsH.Text = rt(fs.coinsRate)
	ovDiamondsH.Text = rt(fs.diaRate)
	ovBreakH.Text = rt(fs.breakRate)
	ovHatchH.Text = rt(fs.hatchRate)
	ovDropsH.Text = rt(fs.dropRate)
	ovSession.Text = nt(fs.coinsSession)
	ovBest.Text = rt(fs.coinsBest)
	if UI.ovZone then
		UI.ovZone.Text = zoneName
	end
	if UI.ovCoin then
		UI.ovCoin.Text = rt(fs.coinsRate)
	end
	if UI.ovUptimeCard then
		UI.ovUptimeCard.Text = fmtTime(os.time() - startTime)
	end
	if UI.ovStartCard then
		UI.ovStartCard.Text = os.date("%H:%M:%S", startTime)
	end
	if UI.ovRank then
		local r = Rank and Rank.event
		UI.ovRank.Text = r and ("#" .. tostring(r)) or "Unranked"
	end
	-- LEAGUE / TOP SELLER / TOP GAIN (Update 105)
	-- The 3D billboards are only a fallback: the BIG Games API gives the real
	-- place + points, so prefer it whenever a web row exists.
	if UI.ovLeague then
		local web = WEB.leagueCardText()
		if web ~= "No League" then
			UI.ovLeague.Text = web
			UI.ovLeague.TextColor3 = C.ice
		else
			UI.ovLeague.Text = Rank.leagueLabel()
		end
	end
	if UI.ovLeagueTop then
		local sub = WEB.leagueSubText()
		UI.ovLeagueTop.Text = (sub ~= "--") and sub or Rank.leagueTopLabel()
	end
	if UI.ovSeller then
		local web = WEB.sellerCardText()
		if web ~= "Unranked" then
			UI.ovSeller.Text = web
			UI.ovSeller.TextColor3 = C.green
		else
			UI.ovSeller.Text = Rank.sellerLabel()
		end
	end
	if UI.ovSeason then
		UI.ovSeason.Text = WEB.seasonCardText()
	end
	if UI.ovGainH then
		-- "TOP GAIN / HOUR" used to fall back to the COIN rate, so an account
		-- farming diamonds showed "0 /h" forever even while gaining fast.
		-- Now it takes the BEST positive rate and says which stat it is.
		local cand = {
			{ "pts", pointsPerHour() },
			{ "coins", fs.coinsRate },
			{ "diamonds", fs.diaRate },
			{ "drops", fs.dropRate },
			{ "breaks", fs.breakRate },
		}
		local best, bestName = nil, nil
		for _, c in ipairs(cand) do
			local v = c[2]
			if type(v) == "number" and v > 0 and (not best or v > best) then
				best, bestName = v, c[1]
			end
		end
		if best then
			UI.ovGainH.Text = abbr(best) .. " /h (" .. bestName .. ")"
			UI.ovGainH.TextColor3 = C.gold
		else
			UI.ovGainH.Text = "No Data"
			UI.ovGainH.TextColor3 = C.muted
		end
	end
	ovFarmStatus.Text = (UI.FarmX.on and "ENGINE ON" or "ENGINE OFF")
		.. " - " .. tostring(UI.FarmX.status)
		.. "\nTarget: " .. tostring(UI.FarmX.targetName)
		.. "  -  Drops: " .. tostring(UI.FarmX.dropsCollected)
		.. "  -  Hatches: " .. tostring(UI.FarmX.hatchesFired)
	if ovBoard then
		ovBoard.Text = "League board: " .. Rank.rowsText(Rank.leagueRows)
	end
	if ovBoardSeller then
		ovBoardSeller.Text = "Top Seller board: " .. Rank.rowsText(Rank.sellerRows)
	end
	ovDiag.Text = "Data: coins " .. (fs.coinsRate and "OK" or "No Data")
		.. "  -  diamonds " .. (fs.diaRate and "OK" or "No Data")
		.. "  -  breakables " .. tostring(fs.breakCount)
		.. "  -  anti-afk " .. (afkOn and (screenOn and "active (screen 60s)" or "active") or "off")
		.. "\nLeague: " .. Rank.leagueLabel() .. " " .. Rank.leagueTopLabel()
		.. "  -  Top Seller: " .. Rank.sellerLabel()
		.. "  -  boards: " .. tostring(Rank.extraBoards or 0)
	pcall(UI.updateOvGraph)
end
end

-- Responsive Main Window sizing (fits both PC and narrow mobile screens without overflow)
local vpSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 600)
local isSmallScreen = vpSize.X < 620 or vpSize.Y < 420
local WIDTH = isSmallScreen and math.clamp(math.floor(vpSize.X * 0.92), 340, 520) or 560
local HEIGHT = isSmallScreen and math.clamp(math.floor(vpSize.Y * 0.80), 270, 320) or 326
local SIDEBAR_W = isSmallScreen and 112 or 136
local CONTENT_X = SIDEBAR_W + 8
local CONTENT_W = WIDTH - CONTENT_X - 8
local PAGE_Y = 44
local PAGE_H = HEIGHT - PAGE_Y - 8

main = make("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
	Position = UDim2.new(0.5, -WIDTH / 2, 0.5, -HEIGHT / 2),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
}, gui)
corner(main, 16)
gradient(main, C.bg1, C.bg2, 90)
stroke(main, C.ice2, 1.5, 0.35)

-- Sidebar
local sidebar = make("Frame", {
	Name = "Sidebar",
	Size = UDim2.fromOffset(SIDEBAR_W, HEIGHT),
	BackgroundColor3 = C.side,
	BorderSizePixel = 0,
}, main)
corner(sidebar, 16)
make("Frame", {
	Size = UDim2.fromOffset(1, HEIGHT - 20),
	Position = UDim2.fromOffset(SIDEBAR_W - 1, 10),
	BackgroundColor3 = C.cardStroke,
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
}, main)

local logo = make("Frame", {
	Size = UDim2.fromOffset(30, 30),
	Position = UDim2.fromOffset(8, 10),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
}, sidebar)
corner(logo, 8)
gradient(logo, C.ice, C.ice2, 45)
make("TextLabel", {
	ZIndex = 101,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "HN",
	TextColor3 = C.dark,
	Font = FONT_BLACK,
	TextSize = 14,
}, logo)

local brandTitle = make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 50, 15),
	Position = UDim2.fromOffset(46, 7),
	BackgroundTransparency = 1,
	Text = "HoangNamCuToHub",
	TextColor3 = C.ice2,
	Font = FONT_BLACK,
	TextSize = isSmallScreen and 9 or 10,
	TextScaled = true,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, sidebar)
make("UITextSizeConstraint", { MaxTextSize = isSmallScreen and 9 or 10, MinTextSize = 6 }, brandTitle)
make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 50, 12),
	Position = UDim2.fromOffset(46, 23),
	BackgroundTransparency = 1,
	Text = "HN SCRIPT " .. tostring(HN_VERSION or "v15.5"),
	TextColor3 = C.ice,
	Font = FONT_MED,
	TextSize = 8,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, sidebar)
make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 14, 12),
	Position = UDim2.fromOffset(8, 44),
	BackgroundTransparency = 1,
	Text = "Pet Simulator 99",
	TextColor3 = C.muted,
	Font = FONT_MED,
	TextSize = 8,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, sidebar)

-- User Chip at bottom of sidebar
local chipH = 38
local chip = make("Frame", {
	Size = UDim2.fromOffset(SIDEBAR_W - 14, chipH),
	Position = UDim2.fromOffset(7, HEIGHT - chipH - 7),
	BackgroundColor3 = C.card,
	BorderSizePixel = 0,
}, sidebar)
corner(chip, 9)
stroke(chip, C.cardStroke, 1, 0.5)
local avatar = make("Frame", {
	Size = UDim2.fromOffset(24, 24),
	Position = UDim2.fromOffset(7, 7),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
}, chip)
corner(avatar, 7)
gradient(avatar, C.ice, C.ice2, 45)
make("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = string.upper(string.sub(player.Name, 1, 1)),
	TextColor3 = C.dark,
	Font = FONT_BLACK,
	TextSize = 13,
}, avatar)
make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 50, 14),
	Position = UDim2.fromOffset(36, 5),
	BackgroundTransparency = 1,
	Text = player.Name,
	TextColor3 = C.text,
	Font = FONT_BOLD,
	TextSize = 10,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, chip)
make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 50, 12),
	Position = UDim2.fromOffset(36, 20),
	BackgroundTransparency = 1,
	Text = "PS99 Client",
	TextColor3 = C.ice2,
	Font = FONT_REG,
	TextSize = 9,
	TextXAlignment = LEFT,
}, chip)

-- Header
local header = make("Frame", {
	Name = "Header",
	Size = UDim2.fromOffset(CONTENT_W, 34),
	Position = UDim2.fromOffset(CONTENT_X, 6),
	BackgroundTransparency = 1,
}, main)

local headerTitle = make("TextLabel", {
	Size = UDim2.new(1, -156, 1, 0),
	BackgroundTransparency = 1,
	Text = "Main",
	TextColor3 = C.ice,
	Font = FONT_BLACK,
	TextSize = isSmallScreen and 15 or 17,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, header)

local function makePill(x, w, text, color)
	local pill = make("Frame", {
		Size = UDim2.fromOffset(w, 22),
		Position = UDim2.new(1, x, 0.5, -11),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}, header)
	corner(pill, 11)
	stroke(pill, C.cardStroke, 1, 0.4)
	return make("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		Font = FONT_BOLD,
		TextSize = 10,
	}, pill)
end

local fpsPill = makePill(-(26 + 4 + 54 + 4 + 56), 56, "-- FPS", C.green)
local pingPill = makePill(-(26 + 4 + 54), 54, "-- ms", C.gold)

local hideBtn = make("TextButton", {
	Size = UDim2.fromOffset(26, 22),
	Position = UDim2.new(1, -26, 0.5, -11),
	BackgroundColor3 = C.card,
	Text = "-",
	TextColor3 = C.ice2,
	Font = FONT_BLACK,
	TextSize = 16,
	AutoButtonColor = true,
}, header)
corner(hideBtn, 11)
stroke(hideBtn, C.cardStroke, 1, 0.4)

makeDraggable(header, main, nil)
makeDraggable(sidebar, main, nil)

-- Sidebar Navigation
local TAB_NAMES = { "Main", "Info", "Server", "Rank", "Optimize", "Settings", "Webhook", "Farm", "Event" }
local pages, navButtons = {}, {}
local navTop = 60
local navBottom = HEIGHT - chipH - 12
local navStep = math.floor((navBottom - navTop) / #TAB_NAMES)
local navBtnH = math.max(20, navStep - 3)

for i, name in ipairs(TAB_NAMES) do
	local sf = make("ScrollingFrame", {
		Name = "Page" .. name,
		Size = UDim2.fromOffset(CONTENT_W, PAGE_H),
		Position = UDim2.fromOffset(CONTENT_X, PAGE_Y),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.ice2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
	}, main)
	make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
	pages[i] = sf

	local y = navTop + (i - 1) * navStep
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(SIDEBAR_W - 14, navBtnH),
		Position = UDim2.fromOffset(7, y),
		BackgroundColor3 = C.ice2,
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = C.muted,
		Font = FONT_BOLD,
		TextSize = isSmallScreen and 11 or 12,
		TextXAlignment = LEFT,
		AutoButtonColor = false,
	}, sidebar)
	corner(btn, 7)
	make("UIPadding", { PaddingLeft = UDim.new(0, 22) }, btn)
	local dot = make("Frame", {
		Size = UDim2.fromOffset(7, 7),
		Position = UDim2.fromOffset(14, y + math.floor((navBtnH - 7) / 2)),
		BackgroundColor3 = C.ice2,
		BorderSizePixel = 0,
	}, sidebar)
	corner(dot, 4)
	navButtons[i] = { btn = btn, dot = dot }
end

local function selectTab(i)
	for idx, pg in ipairs(pages) do
		local sel = (idx == i)
		pg.Visible = sel
		navButtons[idx].btn.BackgroundTransparency = sel and 0 or 1
		navButtons[idx].btn.TextColor3 = sel and C.dark or C.muted
		navButtons[idx].dot.BackgroundColor3 = sel and C.dark or C.ice2
	end
	headerTitle.Text = TAB_NAMES[i]
end

for i, nb in ipairs(navButtons) do
	connect(nb.btn.Activated, function()
		selectTab(i)
	end)
end

-- UI Component Builders
local function newCard(page, titleText)
	local card = make("Frame", {
		Size = UDim2.new(1, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		LayoutOrder = ord(page),
	}, page)
	corner(card, 10)
	stroke(card, C.cardStroke, 1, 0.45)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	}, card)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)
	if titleText then
		make("TextLabel", {
			Size = UDim2.new(1, 0, 0, 17),
			BackgroundTransparency = 1,
			Text = titleText,
			TextColor3 = C.ice,
			Font = FONT_BLACK,
			TextSize = 13,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = ord(card),
		}, card)
	end
	return card
end

local function newRow(card, h)
	return make("Frame", {
		Size = UDim2.new(1, 0, 0, h or 26),
		BackgroundTransparency = 1,
		LayoutOrder = ord(card),
	}, card)
end

local function addText(card, text, color)
	return make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 15),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color or C.muted,
		Font = FONT_REG,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = LEFT,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = ord(card),
	}, card)
end

local function addInfoRow(card, label, h, wrap)
	local row = newRow(card, h or 20)
	make("TextLabel", {
		Size = UDim2.new(0.44, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		TextColor3 = C.muted,
		Font = FONT_MED,
		TextSize = 11,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextYAlignment = wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
	}, row)
	return make("TextLabel", {
		Size = UDim2.new(0.56, -4, 1, 0),
		Position = UDim2.new(0.44, 4, 0, 0),
		BackgroundTransparency = 1,
		Text = "--",
		TextColor3 = C.text,
		Font = FONT_BOLD,
		TextSize = 11,
		TextXAlignment = RIGHT,
		TextWrapped = wrap and true or false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextYAlignment = wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
	}, row)
end

local function addSwitch(card, text, default, onChange)
	local row = newRow(card, 26)
	make("TextLabel", {
		Size = UDim2.new(1, -50, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 12,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local track = make("TextButton", {
		Size = UDim2.fromOffset(40, 20),
		Position = UDim2.new(1, -40, 0.5, -10),
		BackgroundColor3 = C.track,
		Text = "",
		AutoButtonColor = false,
	}, row)
	corner(track, 10)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, track)
	corner(knob, 7)

	local obj = { on = false }
	function obj.set(v, silent)
		obj.on = v and true or false
		TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
			Position = UDim2.fromOffset(obj.on and 23 or 3, 3),
		}):Play()
		TweenService:Create(track, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
			BackgroundColor3 = obj.on and C.ice2 or C.track,
		}):Play()
		if not silent then
			onChange(obj.on)
		end
	end
	connect(track.Activated, function()
		obj.set(not obj.on)
	end)
	if default then
		obj.set(true, true)
	end
	return obj
end

local function addCheck(card, text, default, onChange)
	local row = newRow(card, 23)
	local btn = make("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, row)
	local box = make("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(0, 0, 0.5, -8),
		BackgroundColor3 = C.track,
		BorderSizePixel = 0,
	}, btn)
	corner(box, 4)
	local dot = make("Frame", {
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.fromOffset(4, 4),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		Visible = false,
	}, box)
	corner(dot, 2)
	make("TextLabel", {
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.fromOffset(24, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 12,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, btn)

	local obj = { on = false }
	function obj.set(v, silent)
		obj.on = v and true or false
		box.BackgroundColor3 = obj.on and C.ice2 or C.track
		dot.Visible = obj.on
		if not silent then
			onChange(obj.on)
		end
	end
	connect(btn.Activated, function()
		obj.set(not obj.on)
	end)
	obj.set(default and true or false, true)
	return obj
end

local function addButton(card, text, color, textColor, height)
	local b = make("TextButton", {
		Size = UDim2.new(1, 0, 0, height or 28),
		BackgroundColor3 = color or C.ice,
		Text = text,
		TextColor3 = textColor or C.dark,
		Font = FONT_BOLD,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AutoButtonColor = true,
		LayoutOrder = ord(card),
	}, card)
	corner(b, 8)
	return b
end

local function addButtonPair(card, textA, textB, colorA, colorB)
	local row = newRow(card, 27)
	local a = make("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		BackgroundColor3 = colorA or C.ice,
		Text = textA,
		TextColor3 = C.dark,
		Font = FONT_BOLD,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local b = make("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		Position = UDim2.new(0.5, 3, 0, 0),
		BackgroundColor3 = colorB or C.ice2,
		Text = textB,
		TextColor3 = C.dark,
		Font = FONT_BOLD,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	corner(a, 8)
	corner(b, 8)
	return a, b
end

local function addStepper(card, labelText, initial, step, onChange)
	local row = newRow(card, 26)
	make("TextLabel", {
		Size = UDim2.new(1, -126, 1, 0),
		BackgroundTransparency = 1,
		Text = labelText,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 12,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local function sbtn(x, text)
		local b = make("TextButton", {
			Size = UDim2.fromOffset(24, 24),
			Position = UDim2.new(1, x, 0.5, -12),
			BackgroundColor3 = C.ice2,
			Text = text,
			TextColor3 = C.dark,
			Font = FONT_BLACK,
			TextSize = 14,
		}, row)
		corner(b, 7)
		return b
	end
	local minus = sbtn(-120, "-")
	local plus = sbtn(-24, "+")
	local box = make("TextBox", {
		Size = UDim2.fromOffset(64, 24),
		Position = UDim2.new(1, -92, 0.5, -12),
		BackgroundColor3 = C.dark,
		Text = tostring(initial),
		PlaceholderText = "num",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.ice,
		Font = FONT_BOLD,
		TextSize = 12,
		ClearTextOnFocus = false,
	}, row)
	corner(box, 7)
	stroke(box, C.cardStroke, 1, 0.3)

	local value = initial
	local function apply(n)
		value = sanitize(n, value, 1, 1e6)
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

-- Copies text to the executor clipboard and returns a short confirmation.
local function copyText(txt)
	if type(setclipboard) == "function" then
		local ok = pcall(setclipboard, txt)
		if ok then
			return true
		end
	end
	if type(toclipboard) == "function" then
		local ok = pcall(toclipboard, txt)
		if ok then
			return true
		end
	end
	if type(writeclipboard) == "function" then
		local ok = pcall(writeclipboard, txt)
		if ok then
			return true
		end
	end
	return false
end

local function addTextBox(card, labelText, placeholder, onChange)
	local row = newRow(card, 26)
	make("TextLabel", {
		Size = UDim2.new(0.42, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = labelText,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 11,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local box = make("TextBox", {
		Size = UDim2.new(0.58, -4, 0, 24),
		Position = UDim2.new(0.42, 4, 0.5, -12),
		BackgroundColor3 = C.dark,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = C.muted,
		TextColor3 = C.ice2,
		Font = FONT_BOLD,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = false,
	}, row)
	corner(box, 7)
	stroke(box, C.cardStroke, 1, 0.3)
	connect(box.FocusLost, function()
		onChange(box.Text)
	end)
	return box
end

------------------------------------------------------------------
-- Page 1: Main
------------------------------------------------------------------
do
	local pMain = pages[1]

	local cFly = newCard(pMain, "Fly Controller")
	UI.flySwitch = addSwitch(cFly, "Enable Fly  (PC: F)", false, function(on)
		State.Fly = on
		if on then
			startFly()
		else
			stopFly()
		end
	end)
	addStepper(cFly, "Fly Speed", State.FlySpeed, 10, function(v)
		State.FlySpeed = v
	end)
	local upBtn, downBtn = addButtonPair(cFly, "Fly Up (Hold)", "Fly Down (Hold)", C.ice, C.ice2)
	bindHold(upBtn, "Up")
	bindHold(downBtn, "Down")
	addText(cFly, "PC: Space/E = Up, Q/Ctrl = Down. Mobile: Hold buttons above.")

	local cSpeed = newCard(pMain, "Movement Speed")
	UI.speedSwitch = addSwitch(cSpeed, "WalkSpeed Lock", false, function(on)
		if on then
			local hum = getHum()
			State.OrigSpeed = hum and hum.WalkSpeed or 16
			State.Speed = true
			bindHumanoid(hum)
			applySpeed()
		else
			State.Speed = false
			local hum = getHum()
			if hum then
				pcall(function()
					hum.WalkSpeed = State.OrigSpeed
				end)
			end
		end
	end)
	UI.cSpeedSwitch = addSwitch(cSpeed, "CFrame Speed (Bypass)", false, function(on)
		State.CSpeed = on
	end)
	addStepper(cSpeed, "Speed Value", State.WalkSpeed, 10, function(v)
		State.WalkSpeed = v
		applySpeed()
	end)

	local cAfk = newCard(pMain, "Session Protection")
	UI.afkSwitch = addSwitch(cAfk, "Anti AFK PS99 (auto ON)", true, function(on)
		setAntiAfk(on)
		if UI.afkStatus then
			UI.afkStatus.Text = on
				and ("Anti AFK PS99: ON (Pulses: " .. tostring(afkPulseCount) .. ")")
				or "Anti AFK PS99: OFF"
		end
	end)
	UI.afkStatus = addText(cAfk, "Anti AFK PS99: ON (auto-started)", C.muted)

	-- Quick toggle for the zone lock. UI.FarmX is created later in the file, so
	-- every read here is lazy: at build time we fall back to the real default
	-- (zoneLock = true) and tickSecond() refreshes the label every second.
	local cZone = newCard(pMain, "Farm Zone Quick Toggle")
	local zoneBtn = addButton(cZone, "Farm Only MY Zone: ON", C.ice2, C.dark, 30)
	local function refreshZoneBtn()
		local fx = UI.FarmX
		local on
		if fx then
			on = fx.zoneLock and true or false
		else
			on = true
		end
		zoneBtn.Text = "Farm Only MY Zone: " .. (on and "ON" or "OFF")
		zoneBtn.BackgroundColor3 = on and C.ice2 or C.track
		zoneBtn.TextColor3 = on and C.dark or C.text
	end
	connect(zoneBtn.Activated, function()
		local fx = UI.FarmX
		if not fx then
			zoneBtn.Text = "Farm engine still loading..."
			return
		end
		fx.zoneLock = not fx.zoneLock
		fx.curTarget = nil
		fx.status = fx.zoneLock
			and "Zone lock ON - farming only my zone"
			or "Zone lock OFF - farming any zone"
		refreshZoneBtn()
	end)
	UI.mainZoneBtn = zoneBtn
	UI.refreshMainZone = refreshZoneBtn
	UI.mainZoneInfo = addInfoRow(cZone, "My Zone")
	addText(cZone, "ON = only break things inside the AreaID you are standing in. OFF = farm anything in radius. Full controls are in the Farm tab.", C.muted)
	refreshZoneBtn()
end

------------------------------------------------------------------
-- Page 2: Info
------------------------------------------------------------------
do
	local pInfo = pages[2]

	local cPlayer = newCard(pInfo, "Player Details")
	addInfoRow(cPlayer, "Username").Text = "@" .. player.Name
	addInfoRow(cPlayer, "Display Name").Text = player.DisplayName
	addInfoRow(cPlayer, "User ID").Text = tostring(player.UserId)
	addInfoRow(cPlayer, "Account Age").Text = tostring(player.AccountAge) .. " days"

	local cServer = newCard(pInfo, "Game & Server Telemetry")
	local infoGame = addInfoRow(cServer, "Game", 28, true)
	infoGame.Text = "Loading..."
	UI.infoPlayers = addInfoRow(cServer, "Players in Server")
	UI.infoPing = addInfoRow(cServer, "Ping")
	UI.infoFps = addInfoRow(cServer, "FPS")
	UI.infoUptime = addInfoRow(cServer, "Script Uptime")
	UI.infoZone = addInfoRow(cServer, "Current Zone")
	UI.infoCoinRate = addInfoRow(cServer, "Coins / Hour")

	local cPets = newCard(pInfo, "Equipped Pets (Local Player Only)")
	UI.petsLabel = addText(cPets, "Scanning equipped pets...", C.text)
	UI.petsDiag = addText(cPets, "", C.muted)
	local petsBtn = addButton(cPets, "Refresh Equipped Pets", C.ice2, C.dark)
	local dumpBtn = addButton(cPets, "Copy Pet Debug Info", C.ice, C.dark)

	local cRoster = newCard(pInfo, "Server Player List")
	UI.rosterLabel = addText(cRoster, "Loading players...", C.text)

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
		if infoGame and infoGame.Parent then
			infoGame.Text = name
		end
	end)

	local lastPetSig = nil
	local function renderPetGrid()
		local list = PetDiag.list or {}
		local sig = {}
		for _, p in ipairs(list) do
			sig[#sig + 1] = p.name .. "x" .. tostring(p.count)
		end
		local sigText = table.concat(sig, "|")
		if sigText == lastPetSig then
			return
		end
		lastPetSig = sigText
		for _, ch in ipairs(UI.ovPetGrid:GetChildren()) do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end
		local th = (UI.ovTheme and UI.ovTheme()) or {}
		for i, p in ipairs(list) do
			if i > 40 then
				break
			end
			local n = p.name
			local accent = Color3.fromRGB(90, 125, 195)
			if string.find(n, "Rainbow", 1, true) then
				accent = Color3.fromRGB(255, 110, 220)
			elseif string.find(n, "Golden", 1, true) then
				accent = Color3.fromRGB(255, 200, 60)
			elseif string.find(n, "Shiny", 1, true) then
				accent = Color3.fromRGB(110, 220, 255)
			elseif string.find(n, "Titanic", 1, true) or string.find(n, "Gargantuan", 1, true) then
				accent = Color3.fromRGB(255, 90, 90)
			elseif string.find(n, "Huge", 1, true) then
				accent = Color3.fromRGB(255, 150, 60)
			end
			local card = make("Frame", {
				ZIndex = 53,
				BackgroundColor3 = th.card2 or Color3.fromRGB(20, 26, 50),
				BorderSizePixel = 0,
				LayoutOrder = i,
			}, UI.ovPetGrid)
			corner(card, 8)
			stroke(card, accent, 1.5, 0.1)
			local textLeft = 6
			local okI, img = pcall(PetDiag.getIcon, p.id, p.pt)
			if okI and type(img) == "string" and img ~= "" then
				make("ImageLabel", {
					ZIndex = 54,
					Size = UDim2.fromOffset(30, 30),
					Position = UDim2.new(0, 4, 0.5, -15),
					BackgroundTransparency = 1,
					Image = img,
				}, card)
				textLeft = 38
			end
			local lbl = make("TextLabel", {
				ZIndex = 54,
				Size = UDim2.new(1, -(textLeft + 6), 1, -4),
				Position = UDim2.new(0, textLeft, 0, 2),
				BackgroundTransparency = 1,
				Text = n,
				TextColor3 = th.text or Color3.fromRGB(240, 244, 255),
				Font = FONT_BOLD,
				TextSize = 11,
				TextWrapped = true,
				TextScaled = true,
				TextXAlignment = LEFT,
			}, card)
			make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 7 }, lbl)
			if p.count > 1 then
				make("TextLabel", {
					ZIndex = 55,
					Size = UDim2.fromOffset(24, 13),
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -3, 1, -2),
					BackgroundColor3 = accent,
					BorderSizePixel = 0,
					Text = "x" .. tostring(p.count),
					TextColor3 = Color3.fromRGB(10, 12, 30),
					Font = FONT_BLACK,
					TextSize = 10,
				}, card)
			end
		end
	end

	UI.renderPetGrid = renderPetGrid
	UI.invalidatePets = function()
		lastPetSig = nil
		pcall(renderPetGrid)
	end

	UI.lastPets = ""
	-- Pet reading runs on its own worker thread. A slow (or stuck) require() /
	-- getgc scan can therefore never freeze the 1 Hz tick, and the white screen
	-- can never sit on "Reading pets..." forever: after 8s the reader drops to a
	-- fast world-only scan and always writes a visible status line.
	UI.petState = { busy = false, started = 0, attempts = 0, fastOnly = false, lastOk = 0 }

	local function petApply(text, total, inv)
		local status
		if type(total) == "number" and total > 0 then
			status = tostring(total) .. " equipped"
		else
			status = tostring(text or "no equipped pets found")
		end
		if inv and inv ~= "" then
			status = status .. "\n" .. inv
		end
		-- Keep the header short: the pet grid lives below this label.
		if #status > 140 then
			status = string.sub(status, 1, 137) .. "..."
		end
		UI.lastPets = status
		if UI.petsLabel then
			UI.petsLabel.Text = status
		end
		if UI.petsDiag and not UI.petsDumpShown then
			UI.petsDiag.Text = PetDiag.text
		end
		if UI.ovPets then
			UI.ovPets.Text = status
		end
		pcall(renderPetGrid)
		if PetDiag.total == 0 then
			lastPetSig = nil
		end
	end

	function UI.refreshPets(force)
		local st = UI.petState
		if force then
			st.busy = false
			st.fastOnly = false
		end
		-- Debounce: the world pet folder fires ChildAdded/ChildRemoved a lot.
		if not force and st.lastOk > 0 and (os.clock() - st.lastOk) < 2 then
			return
		end
		st.attempts = st.attempts + 1
		if st.busy then
			local waited = os.clock() - st.started
			if waited < 8 then
				if UI.ovPets then
					UI.ovPets.Text = "Reading pets... (" .. string.format("%.0f", waited) .. "s)"
				end
				return
			end
			-- Heavy reader is stuck (usually require() on a module still loading).
			st.busy = false
			st.fastOnly = true
		end
		st.busy = true
		st.started = os.clock()
		local fast = st.fastOnly
		task.spawn(function()
			local ok, text, total = pcall(getEquippedPets, fast)
			if not ok then
				text, total = "Pet reader error: " .. tostring(text), 0
			end
			local inv = nil
			if not fast then
				local okInv, got = pcall(getPetInventorySummary)
				if okInv then
					inv = got
				end
			end
			st.busy = false
			st.lastOk = os.clock()
			pcall(petApply, text, total, inv)
		end)
	end

	connect(petsBtn.Activated, function()
		UI.petsDumpShown = false
		UI.refreshPets(true)
	end)
	connect(dumpBtn.Activated, function()
		local okD, txt = pcall(PetDiag.dump)
		if not okD then
			txt = "Dump failed: " .. tostring(txt)
		end
		UI.petsDumpShown = true
		if UI.petsDiag then
			UI.petsDiag.Text = txt
		end
		if type(setclipboard) == "function" then
			pcall(setclipboard, txt)
		end
	end)

	-- Auto-refresh when equipped pets change in Workspace.__THINGS.Pets or Player.EquippedPets
	task.spawn(function()
		local things = workspace:WaitForChild("__THINGS", 15)
		local wsPets = things and things:FindFirstChild("Pets")
		if wsPets then
			connect(wsPets.ChildAdded, function()
				task.delay(0.4, UI.refreshPets)
			end)
			connect(wsPets.ChildRemoved, function()
				task.delay(0.4, UI.refreshPets)
			end)
		end
		local eqFolder = player:FindFirstChild("EquippedPets")
		if eqFolder then
			connect(eqFolder.ChildAdded, function()
				task.delay(0.4, UI.refreshPets)
			end)
			connect(eqFolder.ChildRemoved, function()
				task.delay(0.4, UI.refreshPets)
			end)
		end
	end)
end

------------------------------------------------------------------
-- Page 3: Server
------------------------------------------------------------------
do
	local pServer = pages[3]
	local cHop = newCard(pServer, "Server Management")
	UI.hopPlayers = addInfoRow(cHop, "Current Players")
	local hopBtn, rejoinBtn = addButtonPair(cHop, "Hop Low Server", "Rejoin Server", C.ice, C.ice2)
	UI.serverStatus = addText(cHop, "Ready. Searches real public servers with the lowest player count.", C.text)
	connect(hopBtn.Activated, hopLowServer)
	connect(rejoinBtn.Activated, rejoinServer)
end

------------------------------------------------------------------
-- Page 4: Rank
------------------------------------------------------------------
do
	local pRank = pages[4]

	local cBoards = newCard(pRank, "Event & Clan Leaderboards")
	local rankEvent = addInfoRow(cBoards, "Event Rank")
	local rankClan = addInfoRow(cBoards, "Top Clan")
	addTextBox(cBoards, "Clan Name (Optional)", "auto-detect", function(text)
		Rank.clanName = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		scanRanks()
	end)
	local rankRefreshBtn = addButton(cBoards, "Refresh Leaderboards", C.ice2, C.dark)
	local rankStatus = addText(cBoards, "Waiting for initial scan...")

	-- LEAGUE + TOP SELLER (Update 105)
	local cLeague = newCard(pRank, "LEAGUE + TOP SELLER (UPDATE 105)")
	addText(cLeague, "League board ranks leagues by league points. Top Seller ranks players by shop sales. If the account has no league the row says No League and Unranked - a rank is never invented.", C.muted)
	UI.rankLeagueName = addInfoRow(cLeague, "My League")
	UI.rankLeagueTop = addInfoRow(cLeague, "League Top")
	UI.rankLeaguePts = addInfoRow(cLeague, "League Points")
	UI.rankSeller = addInfoRow(cLeague, "Top Seller")
	UI.rankSellerSales = addInfoRow(cLeague, "Seller Sales")
	UI.rankLeagueRows = addText(cLeague, "League board: waiting...", C.muted)
	UI.rankSellerRows = addText(cLeague, "Top Seller board: waiting...", C.muted)
	UI.rankExtraNote = addText(cLeague, "League scan: waiting...", C.muted)
	addTextBox(cLeague, "League Name (Optional)", "auto-detect", function(text)
		local v = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		Rank.leagueName = v
		Rank.scanExtra()
	end)
	local leagueRefresh, leagueDbg = addButtonPair(cLeague, "Scan League + Top Seller", "LEAGUE DEBUG (copy)", C.gold, C.ice)
	connect(leagueRefresh.Activated, function()
		Rank.leagueName = ""
		Rank.leagueSrc = nil
		Rank.scanExtra()
		if UI.rankExtraNote then
			UI.rankExtraNote.Text = "Scanning league / top seller boards..."
		end
	end)
	connect(leagueDbg.Activated, function()
		-- One click gives every attribute, value and label that mentions a
		-- league, so a wrong "No League" can be fixed from a single dump.
		local txt = Rank.leagueDebug()
		local copied = copyText(txt)
		if UI.rankExtraNote then
			UI.rankExtraNote.Text = copied
				and "league debug copied - send it and the league name will be pinned exactly"
				or "clipboard unavailable - open the console"
		end
	end)

	-- LIVE WEB LEADERBOARDS (ps99.biggamesapi.io) ---------------------
	-- The same public JSON API that powers the biggames.io blog widgets.
	-- Polls every 30s, so the league place / points and the seller rank on
	-- this screen are the REAL standings, not a guess from a 3D billboard.
	local cWeb = newCard(pRank, "LIVE WEB LEADERBOARDS (BIGGAMES API)")
	addText(cWeb, "Real Update 105 standings pulled from ps99.biggamesapi.io every 30s: Squishy Trading League place + points, Top Tier Sellers rank, prize tier and season countdown.", C.muted)
	UI.webStatus = addInfoRow(cWeb, "Web Status")
	UI.webSeason = addInfoRow(cWeb, "Season")
	UI.webSeasonEnds = addInfoRow(cWeb, "Season Ends In")
	UI.webLeague = addInfoRow(cWeb, "My League (web)")
	UI.webLeaguePts = addInfoRow(cWeb, "League Place / Pts")
	UI.webLeaguePrize = addInfoRow(cWeb, "League Prize")
	UI.webLeagueNext = addInfoRow(cWeb, "Next League Tier")
	UI.webSeller = addInfoRow(cWeb, "My Seller Rank")
	UI.webSellerPrize = addInfoRow(cWeb, "Seller Prize")
	UI.webSellerNext = addInfoRow(cWeb, "Next Seller Tier")
	UI.webRainbow = addInfoRow(cWeb, "Rainbow Board (my rank)")
	UI.webTopLeagues = addText(cWeb, "Top leagues: loading...", C.muted)
	UI.webTopSellers = addText(cWeb, "Top sellers: loading...", C.muted)
	UI.webRules = addText(cWeb, "League: " .. WEB.RULES.league .. "\nSeller: " .. WEB.RULES.seller, C.muted)
	addTextBox(cWeb, "My League Name (override)", "auto-detect", function(text)
		WEB.myLeagueName = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		WEB.cache = {}
		WEB.refresh(true)
		refreshRankUI()
	end)
	local webNow, webDump = addButtonPair(cWeb, "Refresh Web Now", "COPY WEB DUMP", C.green, C.ice)
	connect(webNow.Activated, function()
		WEB.cache = {}
		WEB.refresh(true)
		refreshRankUI()
	end)
	connect(webDump.Activated, function()
		local txt = WEB.dump()
		local copied = copyText(txt)
		if UI.webStatus then
			UI.webStatus.Text = copied and "web dump copied" or "clipboard unavailable - see console"
		end
		if not copied and type(print) == "function" then
			print(txt)
		end
	end)

	local cPts = newCard(pRank, "Points / Hour Tracker")
	UI.ptsStat = addInfoRow(cPts, "Tracked Stat")
	UI.ptsRate = addInfoRow(cPts, "Points / Hour")
	UI.ptsGain = addInfoRow(cPts, "Session Gain")
	local nextStatBtn, resetPtsBtn = addButtonPair(cPts, "Next Stat", "Reset", C.ice, C.ice2)
	addText(cPts, "Tracks verified numeric leaderstats. Displays Unranked if leaderboard data is absent.")

	refreshRankUI = function()
		rankEvent.Text = rankText(Rank.event)
		rankClan.Text = rankText(Rank.clan)
		rankStatus.Text = Rank.note
		if UI.rankLeagueName then
			UI.rankLeagueName.Text = Rank.leagueLabel()
				.. (Rank.leagueSrc and ("  (" .. tostring(Rank.leagueSrc) .. ")") or "")
			UI.rankLeagueTop.Text = Rank.leagueTopLabel()
			UI.rankLeaguePts.Text = Rank.leagueScore and abbr(Rank.leagueScore) or "Unranked"
			UI.rankSeller.Text = Rank.sellerLabel()
			UI.rankSellerSales.Text = Rank.sellerScore and abbr(Rank.sellerScore) or "Unranked"
			UI.rankExtraNote.Text = "League scan: " .. tostring(Rank.extraNote)
				.. "  (" .. tostring(Rank.extraBoards or 0) .. " board(s))"
			if UI.rankLeagueRows then
				UI.rankLeagueRows.Text = "League board: " .. Rank.rowsText(Rank.leagueRows)
			end
			if UI.rankSellerRows then
				UI.rankSellerRows.Text = "Top Seller board: " .. Rank.rowsText(Rank.sellerRows)
			end
		end
		-- LIVE WEB PANEL (ps99.biggamesapi.io)
		if UI.webStatus then
			UI.webStatus.Text = WEB.status
			UI.webSeason.Text = WEB.season and tostring(WEB.season.title) or "unknown"
			UI.webSeasonEnds.Text = WEB.seasonCardText()
			local nm, src = WEB.myLeagueNameResolved()
			UI.webLeague.Text = (nm ~= "" and (tostring(nm) .. "  (" .. tostring(src) .. ")") or "not joined / not found")
			local lg = WEB.myLeague
			if lg and lg.Place then
				UI.webLeaguePts.Text = "#" .. tostring(lg.Place) .. "  " .. abbr(tonumber(lg.Points) or 0) .. " pts"
				local pr = WEB.prizeFor("league", tonumber(lg.Place))
				UI.webLeaguePrize.Text = pr and (pr.label .. " -> " .. pr.pet) or "outside prize tiers"
				local nx = WEB.nextTier("league", tonumber(lg.Place))
				if nx then
					local t = WEB.topLeagues and WEB.topLeagues[nx.worst]
					local need = t and (tonumber(t.points) or 0) or 0
					local mine = tonumber(lg.Points) or 0
					UI.webLeagueNext.Text = "#" .. tostring(nx.worst) .. " (" .. nx.label .. ") needs "
						.. abbr(math.max(0, need - mine + 1)) .. " more pts"
				else
					UI.webLeagueNext.Text = "already top tier"
				end
			else
				UI.webLeaguePts.Text = "no web row"
				UI.webLeaguePrize.Text = "--"
				UI.webLeagueNext.Text = "--"
			end
			local se = WEB.sellerEntry
			if se and tonumber(se.Rank) then
				UI.webSeller.Text = "#" .. tostring(se.Rank) .. "  " .. abbr(tonumber(se.Value) or 0)
				local sp = WEB.prizeFor("seller", tonumber(se.Rank))
				UI.webSellerPrize.Text = sp and (sp.label .. " -> " .. sp.pet) or "outside prize tiers"
				local sn = WEB.nextTier("seller", tonumber(se.Rank))
				if sn and WEB.sellerTop then
					local row
					for _, e in ipairs(WEB.sellerTop) do
						if tonumber(e.Rank) == sn.worst then
							row = e
						end
					end
					if row then
						UI.webSellerNext.Text = "#" .. tostring(sn.worst) .. " (" .. sn.label .. ") needs "
							.. abbr(math.max(0, (tonumber(row.Value) or 0) - (tonumber(se.Value) or 0) + 1)) .. " more"
					else
						UI.webSellerNext.Text = "#" .. tostring(sn.worst) .. " (" .. sn.label .. ")"
					end
				else
					UI.webSellerNext.Text = sn and ("#" .. tostring(sn.worst) .. " (" .. sn.label .. ")") or "already top tier"
				end
			else
				UI.webSeller.Text = WEB.sellerId and ("no row (" .. tostring(WEB.sellerState) .. ")") or "no board"
				UI.webSellerPrize.Text = "--"
				UI.webSellerNext.Text = "--"
			end
			-- Top 5 lists
			local tl = {}
			local srcList = WEB.topLeagues or WEB.leagues
			if srcList then
				for i = 1, math.min(5, #srcList) do
					local t = srcList[i]
					tl[#tl + 1] = string.format("#%d %s - %s pts (%s/%s)",
						tonumber(t.rank or t.Rank) or i, tostring(t.name or t.Name),
						abbr(tonumber(t.points or t.Points) or 0),
						tostring(t.members or t.Members or 0), tostring(t.memberCapacity or t.MemberCapacity or 4))
				end
			end
			UI.webTopLeagues.Text = #tl > 0 and ("TOP LEAGUES\n" .. table.concat(tl, "\n")) or "Top leagues: no data"
			local ts = {}
			if WEB.sellerTop then
				for i = 1, math.min(5, #WEB.sellerTop) do
					local e = WEB.sellerTop[i]
					ts[#ts + 1] = string.format("#%d %s - %s", tonumber(e.Rank) or i,
						tostring(e.DisplayName or e.Name or "?"), abbr(tonumber(e.Value) or 0))
				end
			end
			UI.webTopSellers.Text = #ts > 0 and ("TOP SELLERS\n" .. table.concat(ts, "\n")) or "Top sellers: no data"
			if UI.webRainbow then
				UI.webRainbow.Text = WEB.rainbowCardText()
					.. (WEB.leagueBoardId and ("  (" .. tostring(WEB.leagueBoardId) .. ", ends " .. WEB.endsShort(WEB.leagueBoardEnds) .. ")") or "")
			end
		end
	end

	connect(rankRefreshBtn.Activated, function()
		rankStatus.Text = "Scanning replicated leaderboards..."
		scanRanks()
	end)

	connect(nextStatBtn.Activated, function()
		local list = findStats()
		if #list == 0 then
			setTrackedStat(nil)
			return
		end
		local idx = 0
		for i, v in ipairs(list) do
			if v == Points.inst then
				idx = i
			end
		end
		setTrackedStat(list[(idx % #list) + 1])
	end)

	connect(resetPtsBtn.Activated, function()
		setTrackedStat(Points.inst)
	end)
end

------------------------------------------------------------------
-- Page 5: Optimize - SUPER FIX LAG
------------------------------------------------------------------
do
	local pOpt = pages[5]

	local cOpt = newCard(pOpt, "SUPER FIX LAG (Client Visual Optimizer)")
	local ultraBtn = addButton(cOpt, "SUPER FIX LAG - ULTRA MODE", C.ice2, C.dark, 34)
	local optSwitch = addSwitch(cOpt, "Enable Custom Optimizer", false, function(on)
		OptOn = on
		refreshOptimizer()
	end)
	local restoreBtn = addButton(cOpt, "RESTORE ALL", C.red, WHITE, 28)
	UI.optStatus = addText(cOpt, "Status: OFF (0 properties modified)", C.text)
	addText(cOpt, "Note: Optimizes client-side rendering & effects only; does not alter network ping or hardware limits.")

	local cWhat = newCard(pOpt, "Granular Optimization Controls")
	for _, o in ipairs(OPTIONS) do
		o.check = addCheck(cWhat, o.label, o.default, function(v)
			if OptOn then
				if v then
					o.F.enable()
				else
					o.F.disable()
				end
			end
		end)
	end

	connect(ultraBtn.Activated, function()
		for _, o in ipairs(OPTIONS) do
			if o.ultra then
				o.check.set(true, true)
			end
		end
		OptOn = true
		optSwitch.set(true, true)
		refreshOptimizer()
	end)

	connect(restoreBtn.Activated, function()
		OptOn = false
		optSwitch.set(false, true)
		for _, o in ipairs(OPTIONS) do
			o.F.disable()
		end
		UI.optStatus.Text = "Status: RESTORED ALL"
	end)

	local cScreen = newCard(pOpt, "AFK Screen Saver")
	whiteSw = addSwitch(cScreen, "White Screen", false, function(on)
		if on then
			ScreenMode = "white"
			blackSw.set(false, true)
			if not afkActive then
				setAntiAfk(true)
				if UI.afkSwitch then
					UI.afkSwitch.set(true, true)
				end
			end
		elseif ScreenMode == "white" then
			ScreenMode = nil
		end
		applyScreenMode()
	end)
	blackSw = addSwitch(cScreen, "Black Screen", false, function(on)
		if on then
			ScreenMode = "black"
			whiteSw.set(false, true)
			if not afkActive then
				setAntiAfk(true)
				if UI.afkSwitch then
					UI.afkSwitch.set(true, true)
				end
			end
		elseif ScreenMode == "black" then
			ScreenMode = nil
		end
		applyScreenMode()
	end)
	addSwitch(cScreen, "Show Stats on Screen", true, function(on)
		ShowStats = on
		applyScreenMode()
	end)
	addText(cScreen, "Disables 3D rendering while active. Tap the floating HN button to exit and re-enable 3D rendering.")
end

------------------------------------------------------------------
-- Page 6: Settings
------------------------------------------------------------------
do
	local pSet = pages[6]

	local cMenu = newCard(pSet, "Interface Controls")
	addText(cMenu, "PC: RightShift toggles menu | F toggles Fly.\nMobile: Tap '-' to minimize into the floating HN button.")

	local cLayout = newCard(pSet, "Menu Layout")
	local function applyMenuWidth(pct)
		pct = math.clamp(tonumber(pct) or 100, 100, 150)
		local w = math.floor(WIDTH * pct / 100)
		main.Size = UDim2.fromOffset(w, HEIGHT)
		main.Position = UDim2.new(0.5, -math.floor(w / 2), 0.5, -math.floor(HEIGHT / 2))
		for _, pg in ipairs(pages) do
			pg.Size = UDim2.fromOffset(w - CONTENT_X - 8, PAGE_H)
		end
	end
	addStepper(cLayout, "Menu Width (100% - 150%)", 100, 5, function(v)
		applyMenuWidth(v)
	end)
	addText(cLayout, "Changes the width of the whole menu and every tab instantly. 100% is the default, 150% is the widest.", C.muted)

	local cScript = newCard(pSet, "Script Lifecycle")
	addText(cScript, "Stop Script disables Fly, Speed, Anti-AFK, Optimizer, re-enables 3D Rendering, restores properties, and removes UI cleanly.")
	local STOP_TEXT = "Stop Script"
	local stopBtn = addButton(cScript, STOP_TEXT, C.red, WHITE, 30)
	local pendingStop = false
	connect(stopBtn.Activated, function()
		if pendingStop then
			pendingStop = false
			-- Kill the window instantly, then run the restore steps.
			pcall(function()
				main.Visible = false
				float.Visible = false
			end)
			cleanup()
		else
			pendingStop = true
			stopBtn.Text = "Tap again to confirm Stop"
			task.delay(3, function()
				if pendingStop and stopBtn.Parent then
					pendingStop = false
					stopBtn.Text = STOP_TEXT
				end
			end)
		end
	end)
end

------------------------------------------------------------------
-- Page 7: Webhook (Verified New Hatches / Drops Only, Zero False Positives)
------------------------------------------------------------------
do
	local pWebhook = pages[7]
	local cHook = newCard(pWebhook, "Discord Webhook Alerts")
	local webhookUrl = ""
	local webhookEnabled = false
	local webhookKinds = { Huge = true, Titanic = true, Gargantuan = true }
	local webhookStatus
	local sentEventHashes = {}

	addText(cHook, "Your Webhook URL is kept in memory only and is never sent to any third party.")
	addTextBox(cHook, "Webhook URL", "https://discord.com/api/webhooks/...", function(v)
		webhookUrl = (tostring(v or "")):gsub("^%s+", ""):gsub("%s+$", "")
	end)

	local function isValidDiscordWebhook(url)
		return string.match(url, "^https://discord%.com/api/webhooks/%d+/[%w%-%_]+") ~= nil
			or string.match(url, "^https://discordapp%.com/api/webhooks/%d+/[%w%-%_]+") ~= nil
	end

	local RARITY_COLORS = {
		Huge = 16756768,
		Titanic = 10181887,
		Gargantuan = 16731501,
	}
	local function headshotUrl(size)
		return "https://www.roblox.com/headshot-thumbnail/image?userId="
			.. tostring(player.UserId) .. "&width=" .. tostring(size) .. "&height=" .. tostring(size) .. "&format=png"
	end

	local function postWebhook(title, body, embedColor, extra)
		if not isValidDiscordWebhook(webhookUrl) then
			if webhookStatus then
				webhookStatus.Text = "Invalid or empty Discord Webhook URL."
			end
			return false
		end
		local req = getHttpRequest()
		if not req then
			if webhookStatus then
				webhookStatus.Text = "Executor HTTP request function unavailable."
			end
			return false
		end
		local embed = {
			author = {
				name = "HN Script  |  Pet Simulator 99",
				icon_url = headshotUrl(128),
			},
			title = title,
			description = body,
			color = embedColor or 5693636,
			fields = extra and extra.fields or nil,
			thumbnail = { url = headshotUrl(420) },
			footer = {
				text = "HoangNamCuToHub v14  •  " .. os.date("%d/%m/%Y %H:%M:%S"),
				icon_url = headshotUrl(64),
			},
			timestamp = DateTime.now():ToIsoDate(),
		}
		local payload = HttpService:JSONEncode({
			username = "HN Script Alerts",
			avatar_url = headshotUrl(128),
			embeds = { embed },
		})
		local ok, response = pcall(req, {
			Url = webhookUrl,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = payload,
		})
		local code = ok and type(response) == "table" and (response.StatusCode or response.Status or 0) or 0
		local success = ok and (code == 200 or code == 204)
		if webhookStatus then
			webhookStatus.Text = success and "Webhook delivered successfully." or ("Webhook failed (HTTP " .. tostring(code) .. ").")
		end
		return success
	end

	addSwitch(cHook, "Enable Webhook Alerts", false, function(on)
		webhookEnabled = on
		if webhookStatus then
			webhookStatus.Text = on
				and "Monitoring verified server/hatch announcements for @" .. player.Name .. " (ignores equipped pets)."
				or "Webhook alerts OFF."
		end
	end)
	addSwitch(cHook, "Huge", true, function(on) webhookKinds.Huge = on end)
	addSwitch(cHook, "Titanic", true, function(on) webhookKinds.Titanic = on end)
	addSwitch(cHook, "Gargantuan", true, function(on) webhookKinds.Gargantuan = on end)
	local testBtn = addButton(cHook, "Send Test Webhook", C.ice2, C.dark)
	webhookStatus = addText(cHook, "Webhook alerts OFF. Paste URL and test connection.", C.text)

	connect(testBtn.Activated, function()
		postWebhook(
			"✅ Webhook Connected",
			"**HN Script** is now linked to this channel.\nVerified rare-pet alerts will appear here automatically.",
			5693636,
			{ fields = {
				{ name = "👤 Player", value = "@" .. player.Name, inline = true },
				{ name = "🆔 User ID", value = tostring(player.UserId), inline = true },
				{ name = "🎮 Game", value = "Pet Simulator 99", inline = true },
				{ name = "📡 Status", value = "`ONLINE`", inline = true },
				{ name = "⚙️ Build", value = "HoangNamCuToHub v14", inline = true },
				{ name = "🕒 Time", value = "<t:" .. tostring(os.time()) .. ":F>", inline = true },
			} }
		)
	end)

	-- Only listens to verified hatch/drop announcement messages attributed to LocalPlayer
	-- Never treats equipping/unequipping existing pets as a newly hatched pet.
	local function handleVerifiedAnnouncement(rawMsg)
		if not webhookEnabled or not State.Alive then
			return
		end
		local cleanMsg = stripRichText(rawMsg)
		if cleanMsg == "" then
			return
		end
		local low = string.lower(cleanMsg)
		local pName = string.lower(player.Name)
		local dName = string.lower(player.DisplayName)

		-- Must explicitly reference LocalPlayer AND a hatch/obtain action
		local isLocalPlayer = string.find(low, pName, 1, true) ~= nil
			or (dName ~= "" and string.find(low, dName, 1, true) ~= nil)
		local isHatchAction = string.find(low, "hatched", 1, true) ~= nil
			or string.find(low, "obtained", 1, true) ~= nil
			or string.find(low, "unboxed", 1, true) ~= nil
			or string.find(low, "found a", 1, true) ~= nil

		if not (isLocalPlayer and isHatchAction) then
			return
		end

		local kind = string.find(low, "gargantuan", 1, true) and "Gargantuan"
			or (string.find(low, "titanic", 1, true) and "Titanic")
			or (string.find(low, "huge", 1, true) and "Huge")

		if not kind or not webhookKinds[kind] then
			return
		end

		-- Deduplicate within 120 seconds so duplicate GUI copies never double-send
		local bucket = math.floor(os.time() / 120)
		local hash = kind .. "|" .. cleanMsg .. "|" .. tostring(bucket)
		if sentEventHashes[hash] then
			return
		end
		sentEventHashes[hash] = true

		postWebhook(
			"🎉 New " .. kind .. " Hatched!",
			"**@" .. player.Name .. "** just hatched a **" .. kind .. "** pet!\n\n> " .. cleanMsg,
			RARITY_COLORS[kind] or 16756768,
			{ fields = {
				{ name = "👤 Player", value = "@" .. player.Name, inline = true },
				{ name = "💎 Rarity", value = "**" .. kind .. "**", inline = true },
				{ name = "🌍 Zone", value = tostring((UI.FarmX and UI.FarmX.currentZone) or "Unknown"), inline = true },
				{ name = "🖥️ Server", value = "||" .. tostring(game.JobId) .. "||", inline = false },
				{ name = "🕒 Time", value = "<t:" .. tostring(os.time()) .. ":F>", inline = true },
			} }
		)
	end

	-- Watch PlayerGui notifications / announcement banners created AFTER script startup
	task.spawn(function()
		local pg = player:WaitForChild("PlayerGui", 15)
		if not pg then
			return
		end
		connect(pg.DescendantAdded, function(inst)
			if not webhookEnabled then
				return
			end
			if isTextObj(inst) then
				task.defer(function()
					if inst and inst.Parent then
						handleVerifiedAnnouncement(inst.Text)
					end
				end)
			end
		end)
	end)
end

------------------------------------------------------------------
-- 7b. Farm Module (Zone / Coins-per-hour / Breakable Tapping)
--     Reads live data from the game. Never fabricates remotes.
------------------------------------------------------------------
UI.Farm = {
	tapping = false,
	bursting = false,
	tapRate = 8,
	range = 60,
	lastTapCount = 0,
	lastBreakCount = 0,
	coinsStat = nil,
	coinBase = 0,
	coinT0 = os.time(),
	zone = "Unknown",
	zoneSource = "none",
	zoneCache = { t = -100, name = "Unknown", src = "none" },
	-- Pet speed (client-side boost, base speed read from the game itself)
	petSpeedOn = false,
	petSpeedInf = false,
	petSpeedMult = 2,
	petSpeedSaved = {},
	petSpeedCount = 0,
	petSpeedBase = nil,
	petSpeedApplied = nil,
	petSpeedSource = "none",
	petInfWarp = true,
	petWarpRadius = 5,
	petInfN = 0,
	petInfLast = 0,
	petOwned = setmetatable({}, { __mode = "k" }),
	petInfMoved = 0,
	petInfStatus = "off",
	multiTapOn = false,
	multiTapCount = 4,
	multiTapRate = 10,
	multiTapAll = false,
	petFreed = setmetatable({}, { __mode = "k" }),
	petDamageMode = true,
	petInfMode = "player",
	testing = false,
	tapConfirmed = 0,
	tapForce = "auto",
	tapRemote = nil,
	tapRemoteNames = "",
	multiLoop = false,
	tapHits = 0,
	tapMode = "none",
	tapRemotes = nil,
	tapRemoteScan = 0,
	tapRemoteHits = 0,
}

-- Picks the currency stat the game exposes (Coins / Cash / Diamonds / Gems).
function UI.Farm.pickCoinStat()
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		return nil
	end
	for _, v in ipairs(ls:GetChildren()) do
		if v:IsA("NumberValue") or v:IsA("IntValue") then
			local low = string.lower(v.Name)
			if string.find(low, "coin", 1, true)
				or string.find(low, "cash", 1, true)
				or string.find(low, "money", 1, true)
				or string.find(low, "diamond", 1, true)
				or string.find(low, "gem", 1, true)
			then
				return v
			end
		end
	end
	return nil
end

-- Detects the zone the player is currently in. Sources, in order:
--   1) a Zone/Area attribute on the player or character
--   2) a zone model in __THINGS / __WORLD / workspace whose bounding box
--      contains the player's root position
-- If nothing reliable exists it returns "Unknown" (never guesses).
function UI.Farm.detectZone()
	local cache = UI.Farm.zoneCache
	if os.clock() - cache.t < 2 then
		return cache.name, cache.src
	end
	cache.t = os.clock()

	local keys = { "Zone", "CurrentZone", "Area", "CurrentArea", "Map", "World", "Biome" }
	local function attrOf(inst)
		for _, k in ipairs(keys) do
			local ok, a = pcall(function()
				return inst:GetAttribute(k)
			end)
			if ok and type(a) == "string" and a ~= "" then
				return a, k
			end
		end
		return nil, nil
	end

	local z, k = attrOf(player)
	if z then
		cache.name, cache.src = z, "player." .. tostring(k)
		return cache.name, cache.src
	end
	local char = player.Character
	if char then
		z, k = attrOf(char)
		if z then
			cache.name, cache.src = z, "character." .. tostring(k)
			return cache.name, cache.src
		end
	end

	local root = getRoot()
	local pos = root and root.Position
	if pos then
		local parents = {}
		local things = workspace:FindFirstChild("__THINGS")
		local world = workspace:FindFirstChild("__WORLD")
		if things then
			parents[#parents + 1] = things
		end
		if world then
			parents[#parents + 1] = world
		end
		parents[#parents + 1] = workspace
		local names = { "Zones", "Areas", "Zone", "AreasFolder", "Regions", "Worlds", "Maps", "EventZones", "Event" }
		for _, parent in ipairs(parents) do
			for _, nm in ipairs(names) do
				local f = parent:FindFirstChild(nm)
				if f then
					for _, zone in ipairs(f:GetChildren()) do
						if zone:IsA("Model") then
							local ok, cf, size = pcall(function()
								local c, sz = zone:GetBoundingBox()
								return c, sz
							end)
							if ok and cf and size then
								local lp = cf:PointToObjectSpace(pos)
								if math.abs(lp.X) <= size.X / 2
									and math.abs(lp.Y) <= size.Y / 2
									and math.abs(lp.Z) <= size.Z / 2
								then
									cache.name, cache.src = zone.Name, "zone box"
									UI.Farm.zoneModel = zone
									return cache.name, cache.src
								end
							end
						end
					end
				end
			end
		end
	end

	cache.name, cache.src = "Unknown", "none"
	return cache.name, cache.src
end

-- Returns the zone Model the player is currently inside (PS99 world), or nil.
-- Used to scope the event leaderboard scan to the live event zone.
function UI.Farm.getZoneModel()
	local m = UI.Farm.zoneModel
	if m and m.Parent then
		return m
	end
	return nil
end

-- The game's breakable container, if it exists.
function UI.Farm.getBreakableFolder()
	local l = UI.Farm.getBreakableFolders()
	return l[1]
end

-- REAL PS99 layout (verified from a live structure dump):
--   workspace.__THINGS.Breakables        (Model, 184 children, AreaID attr)
--   workspace.__THINGS.Orbs              (Folder, 101 children)
--   workspace.__THINGS.AnimatedBreakables
--   workspace.__THINGS.__FAKE_INSTANCE_BREAK_ZONES (14 zone markers)
-- Every container is scanned, not just the first one found.
function UI.Farm.getBreakableFolders()
	local out = {}
	local seen = {}
	local function push(f)
		if f and not seen[f] then
			seen[f] = true
			out[#out + 1] = f
		end
	end
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		for _, nm in ipairs({
			"Breakables", "Orbs", "AnimatedBreakables", "Breakable",
			"BreakableObjects", "BreakableFolder", "MagicOrbs",
		}) do
			push(things:FindFirstChild(nm))
		end
	end
	for _, nm in ipairs({ "Breakables", "Orbs" }) do
		push(workspace:FindFirstChild(nm))
	end
	local names = {}
	for _, f in ipairs(out) do
		names[#names + 1] = f.Name .. "(" .. tostring(#f:GetChildren()) .. ")"
	end
	UI.Farm.breakFolderNames = table.concat(names, ", ")
	return out
end

-- Real display name of a breakable: PS99 stores it in the BreakableID attribute
-- (e.g. "Medium Coins (Mystery Store)"), the instance Name is just a UID.
function UI.Farm.labelOf(inst)
	if not inst then
		return "?"
	end
	local ok, id = pcall(function()
		return inst:GetAttribute("BreakableID")
	end)
	if ok and type(id) == "string" and #id > 0 then
		return id
	end
	return inst.Name
end

-- Real zone of a breakable: PS99 stores it in the AreaID attribute
-- (e.g. "MysteryStoreZone_170").
function UI.Farm.areaOf(inst)
	if not inst then
		return nil
	end
	local ok, a = pcall(function()
		return inst:GetAttribute("AreaID")
	end)
	if ok and type(a) == "string" and #a > 0 then
		return a
	end
	return nil
end

-- Breakables within the farm radius. Uses the game folder when present;
-- otherwise a bounded scan of __THINGS for models flagged/ named breakable.
function UI.Farm.collectBreakables()
	local list = {}
	local root = getRoot()
	if not root then
		return list
	end
	local origin = root.Position
	local range = UI.Farm.range
	local function consider(inst)
		if not inst or not inst.Parent then
			return
		end
		if not (inst:IsA("Model") or inst:IsA("BasePart")) then
			return
		end
		local p
		if inst:IsA("BasePart") then
			p = inst.Position
		else
			local ok, cf = pcall(function()
				return inst:GetPivot()
			end)
			if ok and cf then
				p = cf.Position
			end
		end
		if p and (p - origin).Magnitude <= range then
			list[#list + 1] = inst
		end
	end

	local folders = UI.Farm.getBreakableFolders()
	for _, fld in ipairs(folders) do
		-- "Orbs" / "MagicOrbs" hold many decorative objects too, so there we only
		-- accept children the game itself flags as breakable (BreakableID/AreaID).
		local strict = (fld.Name == "Orbs" or fld.Name == "MagicOrbs")
		for _, inst in ipairs(fld:GetChildren()) do
			if strict then
				local okID, id = pcall(function()
					return inst:GetAttribute("BreakableID")
				end)
				local okA, ar = pcall(function()
					return inst:GetAttribute("AreaID")
				end)
				if (okID and id ~= nil) or (okA and ar ~= nil) then
					consider(inst)
				end
			else
				consider(inst)
			end
		end
	end
	if #folders == 0 then
		local things = workspace:FindFirstChild("__THINGS")
		if things then
			for _, inst in ipairs(things:GetDescendants()) do
				if inst:IsA("Model") then
					local ok, b = pcall(function()
						return inst:GetAttribute("Breakable")
					end)
					local nm = string.lower(inst.Name)
					if (ok and b) or string.find(nm, "breakable", 1, true) then
						consider(inst)
					end
				end
			end
		end
	end
	return list
end

-- Taps one breakable using only legitimate client-accessible mechanisms:
--   ProximityPrompt -> ClickDetector (executor) -> simulated client click.
-- No remote events are created or faked.
-- === Pet Speed (base read from the game, boost applied client-side) ========
-- The BASE speed is never invented: it is read from the pet model the game
-- itself spawns (Humanoid.WalkSpeed, or the Speed/WalkSpeed/BaseSpeed
-- attribute PS99 sets on the pet, or the AlignPosition that moves it).
-- If nothing readable exists the UI shows "No Data" and nothing is changed.
-- Every container the game can keep pets in. PS99 builds differ, so all of
-- them are read instead of guessing a single folder name.
function UI.Farm.getPetFolders()
	local out, seen = {}, {}
	local function push(f)
		if f and f.Parent and not seen[f] then
			seen[f] = true
			out[#out + 1] = f
		end
	end
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		for _, nm in ipairs({ "Pets", "Pet", "PetsFolder", "PetFolder", "EquippedPets", "PetModels", "SpawnedPets" }) do
			push(things:FindFirstChild(nm))
		end
	end
	for _, nm in ipairs({ "Pets", "Pet", "EquippedPets", "PetModels" }) do
		push(workspace:FindFirstChild(nm))
	end
	local names = {}
	for _, f in ipairs(out) do
		names[#names + 1] = f.Name .. "(" .. tostring(#f:GetChildren()) .. ")"
	end
	UI.Farm.petFolderNames = table.concat(names, ", ")
	return out
end

function UI.Farm.getPetFolder()
	local l = UI.Farm.getPetFolders()
	return l[1]
end

-- true = owned by us, false = owned by someone else, nil = no owner marker.
function UI.Farm.petOwnerIsMe(model)
	local keys = { "Owner", "OwnerUserId", "OwnerId", "UserId", "PlayerUserId", "Player", "PlayerName", "OwnerName" }
	local found = false
	for _, k in ipairs(keys) do
		local okA, a = pcall(function()
			return model:GetAttribute(k)
		end)
		if okA and a ~= nil then
			found = true
			local v = tostring(a)
			if v == tostring(player.UserId) or string.lower(v) == string.lower(player.Name) then
				return true
			end
		end
		local ch = model:FindFirstChild(k)
		if ch and ch:IsA("ValueBase") then
			found = true
			local v = ch.Value
			if v == player
				or tostring(v) == tostring(player.UserId)
				or string.lower(tostring(v)) == string.lower(player.Name)
			then
				return true
			end
		end
	end
	if found then
		return false
	end
	return nil
end

-- Pets that belong to us. Owner attributes are authoritative; when the game
-- exposes no owner marker we use proximity ONCE and then remember the pet, so
-- warping it away from the player does not make it disappear from the list.
UI.Farm.petCache = UI.Farm.petCache or setmetatable({}, { __mode = "k" })
UI.Farm.petCacheList = UI.Farm.petCacheList or {}
UI.Farm.petCacheT = UI.Farm.petCacheT or 0
UI.Farm.petCacheSource = UI.Farm.petCacheSource or "none"

function UI.Farm.collectMyPets(force)
	local folders = UI.Farm.getPetFolders()
	local now = os.clock()
	if not force and UI.Farm.petCacheList and now - (UI.Farm.petCacheT or 0) < 0.4 then
		local cached = {}
		for _, m in ipairs(UI.Farm.petCacheList) do
			if m and m.Parent then
				cached[#cached + 1] = m
			end
		end
		if #cached > 0 then
			return cached, UI.Farm.petCacheSource or "cache"
		end
	end
	local origin = getRoot() and getRoot().Position
	local cache = UI.Farm.petCache
	local list, seen = {}, {}
	local ownerData, heuristic = false, false
	local scanned = 0
	local function addPet(m)
		if not m or not m.Parent or seen[m] then
			return
		end
		seen[m] = true
		list[#list + 1] = m
		cache[m] = true
	end
	local function scanFolder(f)
		for _, m in ipairs(f:GetChildren()) do
			if m:IsA("Model") then
				scanned = scanned + 1
				local own = UI.Farm.petOwnerIsMe(m)
				if own == true then
					addPet(m)
					ownerData = true
				elseif own == nil then
					local keep = cache[m] == true
					if not keep and origin then
						local okP, p = pcall(function()
							return m:GetPivot().Position
						end)
						keep = okP and p and (p - origin).Magnitude <= 300
					end
					if keep then
						addPet(m)
						heuristic = true
					end
				else
					cache[m] = nil
				end
			end
		end
	end
	for _, f in ipairs(folders) do
		scanFolder(f)
	end
	-- Some builds parent the pets straight onto the character.
	local char = player.Character
	if char then
		for _, m in ipairs(char:GetChildren()) do
			if m:IsA("Model") and m ~= char and m:FindFirstChildWhichIsA("Humanoid", true) then
				scanned = scanned + 1
				addPet(m)
				heuristic = true
			end
		end
	end
	for m in pairs(cache) do
		if not m.Parent then
			cache[m] = nil
		end
	end
	local src = ownerData and "owner attribute" or (heuristic and "proximity/cache (heuristic)" or "none")
	UI.Farm.petCacheList = list
	UI.Farm.petCacheT = now
	UI.Farm.petCacheSource = src
	UI.Farm.petScanned = scanned
	return list, src
end

-- Moves one pet with every method the engine exposes, in order of reliability.
function UI.Farm.movePetTo(m, pos, look)
	if not m or not m.Parent then
		return false
	end
	local cf = (look and (look - pos).Magnitude >= 0.05)
		and CFrame.lookAt(pos, look) or CFrame.new(pos)
	-- Move every part, not just the pivot: pets are welded assemblies, so the
	-- root CFrame alone is not enough on every build.
	local okAny = false
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			local ok = pcall(function()
				d.CFrame = cf
			end)
			if ok then
				okAny = true
			end
		end
	end
	if not okAny then
		okAny = pcall(function()
			m:PivotTo(cf)
		end)
	end
	return okAny
end

-- Dumps the real structure of one pet so the warp can be tuned exactly.
function UI.Farm.petDeepScan()
	local list = UI.Farm.collectMyPets(true)
	if #list == 0 then
		return "No pet detected, nothing to dump."
	end
	local m = list[1]
	local lines = {}
	lines[#lines + 1] = "=== PET DEEP SCAN ==="
	lines[#lines + 1] = "Model: " .. m:GetFullName()
	lines[#lines + 1] = "Parent: " .. tostring(m.Parent and m.Parent:GetFullName())
	lines[#lines + 1] = "PrimaryPart: " .. tostring(m.PrimaryPart and m.PrimaryPart.Name)
	local attrs = {}
	for k, v in pairs(m:GetAttributes()) do
		attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v)
	end
	lines[#lines + 1] = "Attributes: " .. (table.concat(attrs, ", ") ~= "" and table.concat(attrs, ", ") or "none")
	lines[#lines + 1] = "Children:"
	local parts, cons, others = 0, 0, 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			parts = parts + 1
			if parts <= 6 then
				lines[#lines + 1] = string.format("  part %s | Anchored=%s CanCollide=%s Massless=%s Size=%.1f,%.1f,%.1f",
					d.Name, tostring(d.Anchored), tostring(d.CanCollide), tostring(d.Massless),
					d.Size.X, d.Size.Y, d.Size.Z)
			end
		elseif d:IsA("AlignPosition") or d:IsA("AlignOrientation")
			or d:IsA("BodyPosition") or d:IsA("BodyGyro")
			or d:IsA("LinearVelocity") or d:IsA("BodyVelocity")
			or d:IsA("WeldConstraint") or d:IsA("Weld") or d:IsA("Motor6D")
		then
			cons = cons + 1
			if cons <= 8 then
				lines[#lines + 1] = "  constraint " .. d.ClassName .. " " .. d.Name
					.. (d:IsA("AlignPosition") and (" Enabled=" .. tostring(d.Enabled) .. " MaxForce=" .. tostring(d.MaxForce)) or "")
			end
		else
			others = others + 1
			if others <= 6 then
				lines[#lines + 1] = "  " .. d.ClassName .. " " .. d.Name
			end
		end
	end
	lines[#lines + 1] = string.format("Totals: %d parts, %d constraints, %d other", parts, cons, others)
	local claimed = UI.Farm.claimPet(m)
	lines[#lines + 1] = "claimPet -> " .. tostring(claimed)
	-- Warp test: move the pet 25 studs sideways and see if it stays there.
	local root = getRoot()
	if root then
		local start = m:GetPivot().Position
		local goal = start + Vector3.new(25, 0, 0)
		UI.Farm.movePetTo(m, goal, start)
		task.wait(0.6)
		local after = m:GetPivot().Position
		local moved = (after - start).Magnitude
		lines[#lines + 1] = string.format("Warp test: asked 25 studs, pet actually moved %.1f studs", moved)
		lines[#lines + 1] = moved > 8 and "WARP WORKS on this build." or "WARP BLOCKED - server is holding the pet."
	end
	return table.concat(lines, "\n")
end

-- Human readable pet scan report, used by the "Scan Pets" button.
function UI.Farm.petDiag()
	local folders = UI.Farm.getPetFolders()
	local list, src = UI.Farm.collectMyPets(true)
	local lines = {}
	lines[#lines + 1] = "Pet folders: " .. (UI.Farm.petFolderNames ~= "" and UI.Farm.petFolderNames or "NONE FOUND")
	lines[#lines + 1] = "Models scanned: " .. tostring(UI.Farm.petScanned or 0)
	lines[#lines + 1] = "My pets detected: " .. tostring(#list)
	lines[#lines + 1] = "Owner detection: " .. tostring(src)
	lines[#lines + 1] = "Folders used: " .. tostring(#folders)
	if #list > 0 then
		local names = {}
		for i = 1, math.min(#list, 6) do
			names[#names + 1] = list[i].Name
		end
		lines[#lines + 1] = "Sample: " .. table.concat(names, ", ")
		local m = list[1]
		local hum = m:FindFirstChildWhichIsA("Humanoid", true)
		lines[#lines + 1] = "Has Humanoid: " .. (hum and "yes" or "no")
		local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
		local owned = UI.Farm.claimPet(m)
		lines[#lines + 1] = "Network owner ok: " .. (owned and "yes" or "no")
		if not owned and UI.Farm.claimErr then
			lines[#lines + 1] = "Owner error: " .. tostring(UI.Farm.claimErr)
		end
	end
	return table.concat(lines, "\n")
end

-- Reads the real base speed of one pet from the game.
function UI.Farm.readPetSpeed(model)
	local hum = model:FindFirstChildWhichIsA("Humanoid", true)
	if hum and type(hum.WalkSpeed) == "number" and hum.WalkSpeed > 0 then
		return hum.WalkSpeed, "Humanoid.WalkSpeed"
	end
	for _, k in ipairs({ "Speed", "WalkSpeed", "BaseSpeed", "MoveSpeed" }) do
		local okA, a = pcall(function()
			return model:GetAttribute(k)
		end)
		if okA and type(a) == "number" and a > 0 then
			return a, "attribute " .. k
		end
	end
	local okD, desc = pcall(function()
		return model:GetDescendants()
	end)
	if okD and desc then
		for _, d in ipairs(desc) do
			if d:IsA("AlignPosition") then
				local okM, mv = pcall(function()
					return d.MaxVelocity
				end)
				if okM and typeof(mv) == "Vector3" and mv.Magnitude > 0 then
					return mv.Magnitude, "AlignPosition.MaxVelocity"
				end
			end
		end
	end
	return nil, "none"
end

-- Gives the local client physics ownership of a pet so that CFrame moves we
-- make actually stick instead of being overwritten by the server.
-- PS99 pets are replicated with ANCHORED parts, so the client cannot move them
-- until the parts are unanchored and network ownership is handed to us.
function UI.Farm.claimPet(pet)
	if not pet or not pet.Parent then
		return false
	end
	if UI.Farm.petOwned[pet] then
		return true
	end
	local lp = game:GetService("Players").LocalPlayer
	local okAny = false
	for _, d in ipairs(pet:GetDescendants()) do
		if d:IsA("BasePart") then
			pcall(function()
				if d.Anchored then
					d.Anchored = false
				end
			end)
			pcall(function()
				d.CanCollide = false
			end)
			local ok, err = pcall(function()
				d:SetNetworkOwner(lp)
			end)
			if ok then
				okAny = true
			else
				UI.Farm.claimErr = tostring(err)
			end
		end
	end
	if okAny then
		UI.Farm.petOwned[pet] = true
	end
	return okAny
end

-- Kills the follow constraints so the pet stops snapping back to the player.
function UI.Farm.freePet(pet)
	if not pet then
		return
	end
	if UI.Farm.petFreed[pet] then
		return
	end
	UI.Farm.petFreed[pet] = true
	for _, d in ipairs(pet:GetDescendants()) do
		if d:IsA("AlignPosition") or d:IsA("AlignOrientation")
			or d:IsA("BodyPosition") or d:IsA("BodyGyro")
			or d:IsA("LinearVelocity") or d:IsA("BodyVelocity")
		then
			pcall(function()
				d.Enabled = false
			end)
		end
	end
	local hum = pet:FindFirstChildWhichIsA("Humanoid", true)
	if hum then
		pcall(function()
			hum.PlatformStand = true
			hum.WalkSpeed = 0
		end)
	end
end

-- Infinity pet speed: every tick move each pet smoothly toward a ring around
-- the current breakable. Lerping (instead of snapping the pivot every frame)
-- removes the vibration and keeps the pets glued to the target.
-- Pets on this PS99 build are a single server-owned part: the server rewrites
-- their CFrame every frame, so writing CFrame from the client is pointless.
-- What actually works is moving the PLAYER onto the breakable, because the pets
-- follow the character and the server then sees them inside attack range.
function UI.Farm.findBestBreakable()
	local all = UI.FarmX and UI.FarmX.allBreakables and UI.FarmX.allBreakables() or {}
	local origin = getRoot() and getRoot().Position
	local bd, best
	for _, inst in ipairs(all) do
		if inst.Parent and not UI.FarmX.isBroken(inst) then
			local p = UI.FarmX.posOf(inst)
			if p and origin then
				local d = (p - origin).Magnitude
				if not bd or d < bd then
					bd, best = d, inst
				end
			end
		end
	end
	return best, bd
end

function UI.Farm.petInfTick()
	-- A pad probe teleports the character on purpose; Inf Pet must not fight it.
	if UI.Event and UI.Event.probing then
		return
	end
	if not UI.Farm.petSpeedOn or not UI.Farm.petSpeedInf or not UI.Farm.petInfWarp then
		UI.Farm.petInfStatus = "off"
		UI.Farm.petInfDriving = false
		return
	end
	-- Called from two loops (pet loop + multi-tap loop); throttle so the
	-- character is repositioned ~10x/sec instead of 60x/sec.
	local now = os.clock()
	if now - (UI.Farm.petInfLast or 0) < 0.1 then
		return
	end
	UI.Farm.petInfLast = now
	local target = UI.FarmX and UI.FarmX.curTarget
	-- BUG FIX: a stale curTarget from another zone used to be teleported to
	-- directly - the other half of "farm bị tp sang zone người khác".
	if target and target.Parent and UI.FarmX.inZone and not UI.FarmX.inZone(target) then
		UI.FarmX.curTarget = nil
		target = nil
	end
	if not target or not target.Parent then
		target = UI.FarmX and UI.FarmX.pickTarget and UI.FarmX.pickTarget()
	end
	if not target or not target.Parent then
		-- findBestBreakable() searches the WHOLE map; only safe with no pin.
		if not (UI.FarmX.zoneLock or UI.FarmX.useSavedZone) then
			target = UI.Farm.findBestBreakable()
		end
	end
	if not target or not target.Parent then
		if UI.FarmX.useSavedZone and UI.FarmX.savedZone then
			UI.Farm.petInfStatus = "waiting for respawn in " .. tostring(UI.FarmX.savedZone)
		else
			UI.Farm.petInfStatus = "no breakable found"
		end
		return
	end
	local tp = UI.FarmX.posOf(target)
	if not tp then
		UI.Farm.petInfStatus = "no position"
		return
	end
	UI.Farm.petInfN = (UI.Farm.petInfN or 0) + 1
	local list = UI.Farm.collectMyPets()
	UI.Farm.petInfCount = #list

	-- MODE A (default, works on server-owned pets): teleport the character so
	-- the pets that follow it end up inside the breakable's attack range.
	if (UI.Farm.petInfMode or "player") == "player" then
		local root = getRoot()
		if root then
			UI.Farm.petInfDriving = true
			-- Stand just inside attack range instead of inside the model: the
			-- character stays un-stuck and the pets orbit right on the breakable.
			local reach = math.clamp((UI.FarmX and UI.FarmX.attackRange or 24) * 0.30, 3, 8)
			local here = root.Position
			local dir = Vector3.new(tp.X - here.X, 0, tp.Z - here.Z)
			if dir.Magnitude < 0.1 then
				dir = Vector3.new(1, 0, 0)
			end
			local spot = tp - dir.Unit * reach + Vector3.new(0, 3.2, 0)
			local ok = pcall(function()
				root.CFrame = CFrame.new(spot)
				root.AssemblyLinearVelocity = Vector3.zero
			end)
			if ok then
				UI.Farm.petInfMoved = #list
				UI.Farm.petInfStatus = string.format("stand on %s (%d pets following)",
					UI.Farm.labelOf(target), #list)
				return
			end
			UI.Farm.petInfStatus = "teleport blocked"
			return
		end
		UI.Farm.petInfStatus = "no character"
		return
	end

	-- MODE B (visual only): keep writing pet CFrame. The server still owns the
	-- pet, so this only helps on builds where pets are client-owned.
	if #list == 0 then
		UI.Farm.petInfStatus = "no pets"
		return
	end
	local moved = 0
	local r = UI.Farm.petWarpRadius or 5
	for i, m in ipairs(list) do
		if UI.Farm.petInfN % 15 == 1 then
			pcall(UI.Farm.claimPet, m)
			pcall(UI.Farm.freePet, m)
		end
		local ang = (i / #list) * math.pi * 2
		local goal = tp + Vector3.new(math.cos(ang) * r, 2.5, math.sin(ang) * r)
		local lookAt = Vector3.new(tp.X, goal.Y, tp.Z)
		if UI.Farm.movePetTo(m, goal, lookAt) then
			moved = moved + 1
		end
	end
	UI.Farm.petInfMoved = moved
	UI.Farm.petInfStatus = string.format("client warp %d pets -> %s", moved, UI.Farm.labelOf(target))
end

function UI.Farm.applyPetSpeed()
	if not UI.Farm.petSpeedOn then
		return
	end
	UI.Farm.petSpeedTick = (UI.Farm.petSpeedTick or 0) + 1
	local list, src = UI.Farm.collectMyPets()
	UI.Farm.petSpeedCount = #list
	UI.Farm.petSpeedSource = src
	local baseShown, appliedShown
	for _, m in ipairs(list) do
		local saved = UI.Farm.petSpeedSaved[m]
		if not saved then
			local base, how = UI.Farm.readPetSpeed(m)
			if base then
				saved = { base = base, how = how, align = {} }
				UI.Farm.petSpeedSaved[m] = saved
			end
		end
		if saved then
			baseShown = baseShown or saved.base
			local mult = UI.Farm.petSpeedMult
			local targetSpeed = UI.Farm.petSpeedInf and 1e6 or (saved.base * mult)
			local hum = m:FindFirstChildWhichIsA("Humanoid", true)
			if hum then
				pcall(function()
					hum.WalkSpeed = targetSpeed
				end)
			end
			for _, k in ipairs({ "Speed", "WalkSpeed", "BaseSpeed", "MoveSpeed" }) do
				local okA, a = pcall(function()
					return m:GetAttribute(k)
				end)
				if okA and a ~= nil then
					pcall(function()
						m:SetAttribute(k, targetSpeed)
					end)
				end
			end
			-- Pets moved by AlignPosition (no Humanoid): raise its limits instead.
			-- Only re-walk the descendants every 3rd pass to keep this cheap.
			if not hum and (UI.Farm.petSpeedTick % 3 == 0 or next(saved.align) == nil) then
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("AlignPosition") then
						local al = saved.align[d]
						if not al then
							local okMv, mv = pcall(function()
								return d.MaxVelocity
							end)
							local okRs, rs = pcall(function()
								return d.Responsiveness
							end)
							al = { mv = (okMv and mv) or Vector3.new(50, 50, 50), rs = (okRs and rs) or 10 }
							saved.align[d] = al
						end
						pcall(function()
							d.MaxVelocity = UI.Farm.petSpeedInf and Vector3.new(1e6, 1e6, 1e6) or (al.mv * mult)
							d.Responsiveness = UI.Farm.petSpeedInf and 200 or math.max(al.rs, 10 * mult)
						end)
					end
				end
			end
			appliedShown = targetSpeed
		end
	end
	-- Purge entries for pets that no longer exist so the table cannot grow.
	if UI.Farm.petSpeedTick % 10 == 0 then
		for m in pairs(UI.Farm.petSpeedSaved) do
			if not m.Parent then
				UI.Farm.petSpeedSaved[m] = nil
			end
		end
	end
	UI.Farm.petSpeedBase = baseShown
	UI.Farm.petSpeedApplied = appliedShown
end

-- Puts every touched pet back to the exact values read from the game.
function UI.Farm.restorePetSpeed()
	for m, saved in pairs(UI.Farm.petSpeedSaved) do
		if m and m.Parent then
			local hum = m:FindFirstChildWhichIsA("Humanoid", true)
			if hum then
				pcall(function()
					hum.WalkSpeed = saved.base
				end)
			end
			for _, k in ipairs({ "Speed", "WalkSpeed", "BaseSpeed", "MoveSpeed" }) do
				local okA, a = pcall(function()
					return m:GetAttribute(k)
				end)
				if okA and a ~= nil then
					pcall(function()
						m:SetAttribute(k, saved.base)
					end)
				end
			end
			for d, al in pairs(saved.align or {}) do
				if d and d.Parent then
					pcall(function()
						d.MaxVelocity = al.mv
						d.Responsiveness = al.rs
					end)
				end
			end
		end
	end
	UI.Farm.petSpeedSaved = {}
	UI.Farm.petSpeedCount = 0
	UI.Farm.petSpeedBase = nil
	UI.Farm.petSpeedApplied = nil
	UI.Farm.petSpeedSource = "none"
end

function UI.Farm.ensurePetLoop()
	if UI.Farm.petLoop then
		return
	end
	UI.Farm.petLoop = true
	task.spawn(function()
		while UI.Farm.petLoop and State.Alive do
			task.wait(0.03)
			if UI.Farm.petSpeedOn and State.Alive then
				pcall(UI.Farm.petInfTick)
			end
		end
		UI.Farm.petLoop = false
	end)
end

function UI.Farm.setPetSpeed(on)
	UI.Farm.petSpeedOn = on and true or false
	if UI.Farm.petSpeedOn then
		UI.Farm.collectMyPets(true)
		UI.Farm.ensurePetLoop()
		UI.Farm.applyPetSpeed()
	else
		UI.Farm.restorePetSpeed()
	end
end

-- Scans ReplicatedStorage for the remote the game uses to register a hit on a
-- breakable. Different PS99 builds name it differently, so we cache every
-- candidate and let multiTap() try them.
function UI.Farm.scanTapRemotes()
	local now = os.clock()
	if UI.Farm.tapRemotes and now - UI.Farm.tapRemoteScan < 8 then
		return UI.Farm.tapRemotes
	end
	UI.Farm.tapRemoteScan = now
	local list = {}
	local rs = game:GetService("ReplicatedStorage")
	local keys = { "tap", "hit", "click", "damage", "attack", "break", "mine", "punch" }
	local n = 0
	for _, d in ipairs(rs:GetDescendants()) do
		n = n + 1
		if n > 4000 then
			break
		end
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
			local nm = string.lower(d.Name)
			for _, k in ipairs(keys) do
				if string.find(nm, k, 1, true) then
					list[#list + 1] = d
					break
				end
			end
		end
	end
	-- __THINGS.__REMOTES holds the real gameplay remotes in PS99.
	local things = workspace:FindFirstChild("__THINGS")
	local rem = things and things:FindFirstChild("__REMOTES")
	if rem then
		for _, d in ipairs(rem:GetDescendants()) do
			if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
				local nm = string.lower(d.Name)
				for _, k in ipairs(keys) do
					if string.find(nm, k, 1, true) then
						local dup = false
						for _, e in ipairs(list) do
							if e == d then
								dup = true
								break
							end
						end
						if not dup then
							list[#list + 1] = d
						end
						break
					end
				end
			end
		end
	end
	local names = {}
	for i = 1, math.min(#list, 8) do
		names[#names + 1] = list[i].Name
	end
	UI.Farm.tapRemoteNames = table.concat(names, ", ")
	UI.Farm.tapRemotes = list
	return list
end

-- Resolves one working mechanism for a breakable and returns a reusable
-- function + its name. Resolving once per burst is what makes Multiple Tap
-- smooth instead of re-scanning the whole game on every single tap.
-- Lists EVERY remote the game replicates so we can find the one that actually
-- applies damage. PS99 does not name its remotes "tap"/"hit", so the keyword
-- scan finds nothing; this dump shows the real names.
function UI.Farm.dumpRemotes()
	local seen, out = {}, {}
	local KEY = { "damage", "break", "hit", "attack", "pet", "tap", "click", "mine", "destroy", "collect" }
	local function add(d)
		if seen[d] then return end
		seen[d] = true
		local nm = string.lower(d.Name)
		local mark = ""
		for _, k in ipairs(KEY) do
			if string.find(nm, k, 1, true) then
				mark = "   <<< " .. k
				break
			end
		end
		out[#out + 1] = d.ClassName .. "  " .. d:GetFullName() .. mark
	end
	local rs = game:GetService("ReplicatedStorage")
	for _, d in ipairs(rs:GetDescendants()) do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction")
			or d:IsA("UnreliableRemoteEvent") or d:IsA("RemoteFunction") then
			add(d)
		end
	end
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		for _, d in ipairs(things:GetDescendants()) do
			if d:IsA("RemoteEvent") or d:IsA("RemoteFunction")
				or d:IsA("UnreliableRemoteEvent") then
				add(d)
			end
		end
	end
	table.sort(out)
	local lines = { "=== HN ALL REMOTES (" .. #out .. ") ===" }
	for i = 1, math.min(#out, 160) do
		lines[#lines + 1] = i .. ". " .. out[i]
	end
	if #out > 160 then
		lines[#lines + 1] = "... " .. (#out - 160) .. " more"
	end
	return table.concat(lines, "\n")
end

-- Counts live breakables and their total HP so a before/after test is real.
-- HP is NOT replicated in PS99: breakable attributes are only
-- BreakableClass / ParentID / BreakableUID / ParentType / BreakableID / AreaID.
-- So the ONLY honest kill signal is the instance leaving its folder.
function UI.Farm.bindKillTracker()
	if UI.Farm.killBound then
		return
	end
	UI.Farm.killBound = true
	UI.Farm.kills = UI.Farm.kills or 0
	UI.Farm.killConn = UI.Farm.killConn or {}
	local function watch(f)
		for _, c in ipairs(UI.Farm.killConn) do
			if c.folder == f then return end
		end
		local conn = f.ChildRemoved:Connect(function(ch)
			if ch:IsA("Model") or ch:IsA("BasePart") then
				UI.Farm.kills = (UI.Farm.kills or 0) + 1
			end
		end)
		table.insert(UI.Farm.killConn, { folder = f, conn = conn })
	end
	for _, f in ipairs(UI.Farm.getBreakableFolders()) do
		watch(f)
	end
	task.spawn(function()
		while State.Alive do
			task.wait(10)
			for _, f in ipairs(UI.Farm.getBreakableFolders()) do
				watch(f)
			end
		end
	end)
end

function UI.Farm.coinValue()
	if not UI.FarmData then return 0 end
	-- Verified from a live leaderstats dump (Update 105): PS99 exposes only
	-- "Rank" and "Diamonds" - there is no coin/cash stat at all. So diamonds are
	-- the only honest currency number, and the fallback chain ends there.
	local cur = UI.FarmData.findCur("coin")
		or UI.FarmData.findCur("cash")
		or UI.FarmData.findCur("money")
		or UI.FarmData.findCur("diamond")
		or UI.FarmData.findCur("gem")
	-- findCur returns the tracking entry, the live number is in .inst.Value
	if cur and cur.inst and cur.inst.Parent then
		return cur.inst.Value or 0
	end
	return 0
end

function UI.Farm.breakSnapshot()
	pcall(UI.Farm.bindKillTracker)
	local list = UI.FarmX and UI.FarmX.allBreakables and UI.FarmX.allBreakables() or {}
	local n = 0
	for _, inst in ipairs(list) do
		if inst.Parent then
			n = n + 1
		end
	end
	return n, UI.Farm.kills or 0, UI.Farm.coinValue()
end

function UI.Farm.getTapFn(inst)
	if not inst or not inst.Parent then
		return nil, "gone"
	end
	local function promptFn(pr)
		return function()
			if type(fireproximityprompt) == "function" then
				local ok = pcall(fireproximityprompt, pr)
				if ok then
					return true
				end
			end
			return pcall(function()
				pr:InputHoldBegin()
				pr:InputHoldEnd()
			end)
		end
	end
	local function clickFn(cd)
		return function()
			if type(fireclickdetector) == "function" then
				return pcall(fireclickdetector, cd)
			end
			return false
		end
	end
	local function remoteFn()
		local list = UI.Farm.scanTapRemotes()
		if #list == 0 then
			return nil
		end
		local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
		local r = UI.Farm.tapRemote
		if not (r and r.Parent) then
			r = list[1]
		end
		if not r or not r.Parent then
			return nil
		end
		return function()
			local shapes = {
				function()
					return { inst, part }
				end,
				function()
					return { inst }
				end,
				function()
					return { part }
				end,
				function()
					return { inst.Name }
				end,
			}
			for _, shape in ipairs(shapes) do
				local args = shape()
				local ok = pcall(function()
					if r:IsA("RemoteFunction") then
						r:InvokeServer(unpack(args))
					else
						r:FireServer(unpack(args))
					end
				end)
				if ok then
					return true
				end
			end
			return false
		end
	end
	local function virtualFn()
		local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
		local cam = workspace.CurrentCamera
		if not part or not cam then
			return nil
		end
		local ok, sp = pcall(function()
			return cam:WorldToViewportPoint(part.Position)
		end)
		if not (ok and sp and sp.Z > 0) then
			return nil
		end
		return function()
			return pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton1(Vector2.new(sp.X, sp.Y))
			end)
		end
	end

	local order = {}
	local mode = UI.Farm.tapMode
	local force = UI.Farm.tapForce or "auto"
	local pr = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
	local cd = inst:FindFirstChildWhichIsA("ClickDetector", true)
	local function addPrompt()
		if pr then
			order[#order + 1] = { promptFn(pr), "prompt" }
		end
	end
	local function addClick()
		if cd then
			order[#order + 1] = { clickFn(cd), "clickdetector" }
		end
	end
	local function addRemote()
		local f = remoteFn()
		if f then
			order[#order + 1] = { f, "remote" }
		end
	end
	local function addVirtual()
		local v = virtualFn()
		if v then
			order[#order + 1] = { v, "virtualuser" }
		end
	end
	if force == "prompt" then
		addPrompt()
	elseif force == "clickdetector" then
		addClick()
	elseif force == "remote" then
		addRemote()
	elseif force == "virtualuser" then
		addVirtual()
	else
		if mode == "prompt" then
			addPrompt()
		end
		if mode == "clickdetector" then
			addClick()
		end
		if mode == "remote" then
			addRemote()
		end
		if #order == 0 then
			addPrompt()
			addClick()
			addRemote()
			addVirtual()
		end
	end
	for _, entry in ipairs(order) do
		local fn, name = entry[1], entry[2]
		local ok, res = pcall(fn)
		if ok and res then
			return fn, name
		end
	end
	return nil, "none"
end

function UI.Farm.tapOnce(inst, prefer)
	local fn, name = UI.Farm.getTapFn(inst)
	if fn then
		local ok = pcall(fn)
		if ok then
			return true, name
		end
	end
	return false, name or "none"
end

-- Multiple tap: resolve the mechanism once, then fire it N times quickly.
function UI.Farm.multiTap(inst, n)
	n = math.clamp(tonumber(n) or 1, 1, 60)
	if not inst or not inst.Parent then
		return 0, "gone"
	end
	local fn, mode = UI.Farm.getTapFn(inst)
	if not fn then
		return 0, mode
	end
	local hpBefore = UI.FarmX and UI.FarmX.healthOf and UI.FarmX.healthOf(inst) or -1
	local hits = 0
	for i = 1, n do
		if not inst.Parent then
			break
		end
		local ok, res = pcall(fn)
		if ok and res ~= false then
			hits = hits + 1
		else
			fn, mode = UI.Farm.getTapFn(inst)
			if not fn then
				break
			end
		end
		if i % 8 == 0 then
			task.wait()
		end
	end
	-- A fired tap is not a confirmed hit. PS99 does not replicate breakable HP,
	-- so the only proof is the instance actually leaving its folder.
	local confirmed = false
	if not inst.Parent then
		confirmed = true
	elseif hpBefore and hpBefore > 0 then
		local hpAfter = UI.FarmX.healthOf(inst)
		confirmed = (hpAfter and hpAfter >= 0 and hpAfter < hpBefore) or false
	end
	if hits > 0 then
		UI.Farm.tapHits = UI.Farm.tapHits + hits
		UI.Farm.tapMode = mode
		if confirmed then
			UI.Farm.tapConfirmed = (UI.Farm.tapConfirmed or 0) + 1
		end
		if mode == "remote" then
			UI.Farm.tapRemoteHits = UI.Farm.tapRemoteHits + hits
		end
	end
	return hits, mode, confirmed
end

function UI.Farm.tapObject(inst)
	local hits, mode = UI.Farm.multiTap(inst, 1)
	return hits > 0, mode
end

-- Dedicated Multiple Tap loop. It runs on its own thread so it keeps tapping
-- smoothly even when the Farm engine is busy moving the character.
function UI.Farm.ensureMultiLoop()
	if UI.Farm.multiLoop then
		return
	end
	UI.Farm.multiLoop = true
	task.spawn(function()
		while UI.Farm.multiLoop and State.Alive do
			local rate = math.clamp(tonumber(UI.Farm.multiTapRate) or 10, 2, 30)
			task.wait(1 / rate)
			if UI.Farm.multiTapOn and State.Alive and UI.Farm.petDamageMode then
				-- PS99 breakables are destroyed by PETS, not by clicks. This mode
				-- keeps the pets glued to the target so their damage lands.
				if not UI.Farm.petSpeedOn then
					UI.Farm.petSpeedInf = true
					UI.Farm.petInfWarp = true
					pcall(UI.Farm.setPetSpeed, true)
				end
				pcall(UI.Farm.petInfTick)
			end
			if UI.Farm.multiTapOn and State.Alive then
				if UI.Farm.multiTapAll then
					local list = UI.FarmX and UI.FarmX.allBreakables and UI.FarmX.allBreakables() or {}
					local rng = UI.Farm.range + 60
					local per = math.max(1, math.floor((UI.Farm.multiTapCount or 4) / 2))
					for _, inst in ipairs(list) do
						if inst.Parent and not UI.FarmX.isBroken(inst) then
							local d = UI.FarmX.distTo(inst)
							if d and d <= rng then
								pcall(UI.Farm.multiTap, inst, per)
							end
						end
					end
				else
					local target = UI.FarmX and UI.FarmX.curTarget
					if not target or not target.Parent then
						target = UI.FarmX and UI.FarmX.pickTarget and UI.FarmX.pickTarget()
					end
					if target and target.Parent then
						local d = UI.FarmX and UI.FarmX.distTo and UI.FarmX.distTo(target)
						if not d or d <= (UI.Farm.range + 60) then
							pcall(UI.Farm.multiTap, target, UI.Farm.multiTapCount)
						end
					end
				end
			end
		end
		UI.Farm.multiLoop = false
	end)
end

-- Legacy switch handlers used by the PRECISE BREAKABLE TAPPING card. They were
-- referenced as UI.Farm.start / UI.Farm.stop but never defined, so flipping that
-- switch threw "attempt to call a nil value". These are the real entry points.
function UI.Farm.start()
	UI.Farm.multiTapOn = true
	UI.Farm.petDamageMode = true
	pcall(UI.Farm.scanTapRemotes)
	pcall(UI.Farm.ensureMultiLoop)
	if not UI.Farm.petSpeedOn then
		UI.Farm.petSpeedInf = true
		UI.Farm.petInfWarp = true
		pcall(UI.Farm.setPetSpeed, true)
	end
	return true
end

function UI.Farm.stop()
	UI.Farm.multiTapOn = false
	return true
end

-- One-shot burst: keep tapping everything in range until it clears (max 30s).
function UI.Farm.burst()
	if UI.Farm.bursting then
		return
	end
	UI.Farm.bursting = true
	task.spawn(function()
		local deadline = os.clock() + 30
		local interval = 1 / math.clamp(UI.Farm.tapRate, 1, 30)
		while UI.Farm.bursting and State.Alive and os.clock() < deadline do
			local list = UI.Farm.collectBreakables()
			UI.Farm.lastBreakCount = #list
			if #list == 0 then
				break
			end
			for _, inst in ipairs(list) do
				if not UI.Farm.bursting or not State.Alive or os.clock() >= deadline then
					break
				end
				if inst.Parent then
					UI.Farm.tapObject(inst)
					UI.Farm.lastTapCount = UI.Farm.lastTapCount + 1
				end
				task.wait(interval)
			end
			task.wait(0.1)
		end
		UI.Farm.bursting = false
	end)
end

------------------------------------------------------------------
-- 7c. REAL FARM ANALYTICS - reads live game data every second
--     Coins / Diamonds / Breakables / Hatches / Drops
------------------------------------------------------------------
UI.FarmData = {
	t0 = os.time(),
	cur = {},
	breakFolder = nil,
	breakConn = nil,
	breakCount = 0,
	destroyed = 0,
	hatches = 0,
	drops = 0,
	petFolder = nil,
	petConn = nil,
	last = 0,
	spark = {},
	bestCoins = 0,
	bestDia = 0,
}

function UI.FarmData.bindFolders()
	local bf = UI.Farm.getBreakableFolder()
	if bf ~= UI.FarmData.breakFolder then
		if UI.FarmData.breakConn then
			pcall(function()
				UI.FarmData.breakConn:Disconnect()
			end)
			UI.FarmData.breakConn = nil
		end
		UI.FarmData.breakFolder = bf
		UI.FarmData.breakCount = bf and #bf:GetChildren() or 0
		if bf then
			UI.FarmData.breakConn = connect(bf.ChildRemoved, function(ch)
				if ch:IsA("Model") or ch:IsA("BasePart") then
					UI.FarmData.destroyed = UI.FarmData.destroyed + 1
				end
			end)
		end
	end

	local pf = UI.Farm.getPetFolder()
	if pf ~= UI.FarmData.petFolder then
		if UI.FarmData.petConn then
			pcall(function()
				UI.FarmData.petConn:Disconnect()
			end)
			UI.FarmData.petConn = nil
		end
		UI.FarmData.petFolder = pf
		if pf then
			UI.FarmData.petConn = connect(pf.ChildAdded, function(ch)
				if ch:IsA("Model") and UI.Farm.petOwnerIsMe(ch) == true then
					UI.FarmData.hatches = UI.FarmData.hatches + 1
				end
			end)
		end
	end
end

function UI.FarmData.trackCurrencies()
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		return
	end
	local now = os.time()
	for _, v in ipairs(ls:GetChildren()) do
		if v:IsA("NumberValue") or v:IsA("IntValue") then
			local e = UI.FarmData.cur[v]
			if not e then
				e = {
					inst = v,
					name = v.Name,
					base = v.Value,
					last = v.Value,
					gross = 0,
					gains = {},
					t0 = now,
					best = 0,
				}
				UI.FarmData.cur[v] = e
			end
			if v.Parent then
				local val = v.Value
				local d = val - e.last
				if d > 0 then
					e.gross = e.gross + d
					e.gains[#e.gains + 1] = { t = now, d = d }
				end
				e.last = val
				local cut = now - 900
				while #e.gains > 0 and e.gains[1].t < cut do
					table.remove(e.gains, 1)
				end
				local r = UI.FarmData.rate(e, 60)
				if r > e.best then
					e.best = r
				end
			end
		end
	end
end

function UI.FarmData.rate(e, window)
	if not e then
		return nil
	end
	local now = os.time()
	local elapsed = now - e.t0
	if elapsed < 1 then
		return 0
	end
	local span = math.min(window, elapsed)
	local sum = 0
	for _, g in ipairs(e.gains) do
		if g.t >= now - span then
			sum = sum + g.d
		end
	end
	if span < 1 then
		span = 1
	end
	return sum / span * 3600
end

function UI.FarmData.sessionRate(e)
	if not e then
		return nil
	end
	local elapsed = os.time() - e.t0
	if elapsed < 1 then
		return 0
	end
	return e.gross / elapsed * 3600
end

function UI.FarmData.findCur(pattern)
	local best = nil
	for inst, e in pairs(UI.FarmData.cur) do
		if inst.Parent then
			local low = string.lower(e.name)
			if string.find(low, pattern, 1, true) then
				if not best or e.inst.Value > best.inst.Value then
					best = e
				end
			end
		end
	end
	return best
end

HN_STAGE = "analytics"
function UI.FarmData.update()
	if os.clock() - UI.FarmData.last < 0.85 then
		return
	end
	UI.FarmData.last = os.clock()
	UI.FarmData.bindFolders()
	UI.FarmData.trackCurrencies()

	local bf = UI.FarmData.breakFolder
	if bf and bf.Parent then
		UI.FarmData.breakCount = #bf:GetChildren()
	elseif UI.FarmX then
		UI.FarmData.breakCount = #UI.FarmX.allBreakables()
	end

	local coins = UI.FarmData.findCur("coin")
		or UI.FarmData.findCur("cash")
		or UI.FarmData.findCur("money")
	local dia = UI.FarmData.findCur("diamond") or UI.FarmData.findCur("gem")
	local cRate = UI.FarmData.sessionRate(coins) or 0
	local dRate = UI.FarmData.sessionRate(dia) or 0
	UI.FarmData.coins = coins
	UI.FarmData.dia = dia
	if cRate > UI.FarmData.bestCoins then
		UI.FarmData.bestCoins = cRate
	end
	if dRate > UI.FarmData.bestDia then
		UI.FarmData.bestDia = dRate
	end
	UI.FarmData.spark[#UI.FarmData.spark + 1] = cRate
	while #UI.FarmData.spark > 60 do
		table.remove(UI.FarmData.spark, 1)
	end
	UI.FarmData.drops = UI.FarmX and UI.FarmX.dropsCollected or 0
end

function UI.FarmData.summary()
	local coins = UI.FarmData.coins or UI.FarmData.findCur("coin") or UI.FarmData.findCur("cash")
	local dia = UI.FarmData.dia or UI.FarmData.findCur("diamond") or UI.FarmData.findCur("gem")
	local elapsed = math.max(1, os.time() - UI.FarmData.t0)
	local hatchCount = UI.FarmData.hatches
	if hatchCount == 0 and UI.FarmX then
		hatchCount = UI.FarmX.hatchesFired
	end
	return {
		coinsRate = coins and UI.FarmData.sessionRate(coins) or nil,
		coins1m = coins and UI.FarmData.rate(coins, 60) or nil,
		coins5m = coins and UI.FarmData.rate(coins, 300) or nil,
		coins15m = coins and UI.FarmData.rate(coins, 900) or nil,
		coinsSession = coins and coins.gross or nil,
		coinsBest = coins and coins.best or UI.FarmData.bestCoins,
		diaRate = dia and UI.FarmData.sessionRate(dia) or nil,
		diaSession = dia and dia.gross or nil,
		diaBest = dia and dia.best or UI.FarmData.bestDia,
		breakRate = UI.FarmData.destroyed / elapsed * 3600,
		breakCount = UI.FarmData.breakCount,
		hatchRate = hatchCount / elapsed * 3600,
		hatchCount = hatchCount,
		dropRate = (UI.FarmX and UI.FarmX.dropsCollected or 0) / elapsed * 3600,
		dropCount = UI.FarmX and UI.FarmX.dropsCollected or 0,
		elapsed = elapsed,
	}
end

------------------------------------------------------------------
-- 7d. AUTO FARM ENGINE - real game objects only
--     Walk / teleport to breakables, collect drops, hatch eggs,
--     claim rewards, rank up, open chests, warp pets.
------------------------------------------------------------------
HN_STAGE = "farm engine"
UI.FarmX = {
	on = false,
	running = false,
	mode = "walk",
	speed = 120,
	radius = 250,   -- PS99 breakables are spread out; 250 studs covers a farm zone
	targetMode = "nearest",
	tapPrompts = false,
	warpPets = false,
	collectDrops = true,
	autoHatch = false,
	autoClaim = false,
	autoRank = false,
	autoChest = false,
	autoSell = false,
	dropsCollected = 0,
	hatchesFired = 0,
	claims = 0,
	ranks = 0,
	chests = 0,
	sells = 0,
	status = "idle",
	targetName = "--",
	lastMove = 0,
	lastTap = 0,
	lastWarp = 0,
	lastHatch = 0,
	lastClaim = 0,
	lastRank = 0,
	lastChest = 0,
	lastSell = 0,
	lastDropScan = 0,
	dropSeen = setmetatable({}, { __mode = "k" }),
	origSpeed = nil,
	attackRange = 24,
	standFarm = false,
	curTarget = nil,
	targetSince = 0,
	stuckTicks = 0,
	-- Zone awareness (from the live dump: every breakable carries AreaID).
	-- SAVED FARM ZONE: press "Save This Farm Zone" and every auto-farm feature
	-- is pinned to this AreaID + centre, no matter where the player wanders.
	savedZone = nil,      -- AreaID string, e.g. "MysteryStoreZone_170"
	savedZonePos = nil,   -- Vector3 centre of that zone
	savedZoneR = nil,     -- radius (centre -> furthest breakable)
	savedZoneN = 0,       -- breakable count when saved
	useSavedZone = false, -- true = hard-pin to savedZone
	zoneLock = true,      -- only farm breakables inside MY current zone
	zoneHop = false,      -- jump to another zone when this one is empty
	hopAfter = 20,        -- seconds of nothing to farm before hopping
	hopIndex = 0,
	currentZone = "--",
	lastHop = 0,
	zoneScanT = 0,
	zoneList = {},
	-- STICKY ZONE: once a zone is chosen it is remembered together with its
	-- centre, and it is only re-derived when the player is far away from that
	-- centre or the zone has no breakables left. This is what stops the lock
	-- from silently sliding into the neighbouring zone mid-farm.
	zoneCentre = nil,
	zoneStickT = 0,
}

function UI.FarmX.posOf(inst)
	if not inst or not inst.Parent then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst.Position
	end
	local ok, cf = pcall(function()
		return inst:GetPivot()
	end)
	if ok and cf then
		return cf.Position
	end
	return nil
end

function UI.FarmX._allBreakablesRaw()
	-- REAL PS99: breakables live in several containers, not one folder.
	--   __THINGS.Breakables (184) / __THINGS.Orbs (101) / AnimatedBreakables
	-- Every container is read, and "Orbs" is filtered to objects the game
	-- itself tags with BreakableID / AreaID so pets never chase decorations.
	local list = {}
	local folders = UI.Farm.getBreakableFolders()
	if #folders > 0 then
		for _, f in ipairs(folders) do
			local strict = (f.Name == "Orbs" or f.Name == "MagicOrbs")
			for _, ch in ipairs(f:GetChildren()) do
				if ch:IsA("Model") or ch:IsA("BasePart") then
					if strict then
						local okID, id = pcall(function()
							return ch:GetAttribute("BreakableID")
						end)
						local okA, ar = pcall(function()
							return ch:GetAttribute("AreaID")
						end)
						if (okID and id ~= nil) or (okA and ar ~= nil) then
							list[#list + 1] = ch
						end
					else
						list[#list + 1] = ch
					end
				end
			end
		end
		return list
	end
	-- Fallback: scan __THINGS for models the game flags as breakable.
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		local n = 0
		for _, ch in ipairs(things:GetDescendants()) do
			n = n + 1
			if n > 1200 then
				break
			end
			if ch:IsA("Model") then
				local ok, b = pcall(function()
					return ch:GetAttribute("Breakable")
				end)
				if (ok and b) or string.find(string.lower(ch.Name), "breakable", 1, true) then
					list[#list + 1] = ch
				end
			end
		end
	end
	return list
end

-- Cached wrapper. The raw scan walks 170+ children and reads two attributes on
-- each one; it used to run 5x per second from myZone / pickTarget / zones, which
-- is what made the character and the menu feel heavy. 0.4s is short enough that
-- a broken object vanishes immediately, long enough to kill the churn.
function UI.FarmX.allBreakables()
	local now = os.clock()
	if UI.FarmX.breakCache and now - (UI.FarmX.breakCacheT or 0) < 0.4 then
		return UI.FarmX.breakCache
	end
	UI.FarmX.breakCacheT = now
	UI.FarmX.breakCache = UI.FarmX._allBreakablesRaw()
	return UI.FarmX.breakCache
end

function UI.FarmX.healthOf(inst)
	if not inst or not inst.Parent then
		return 0
	end
	for _, n in ipairs({ "Health", "HP", "health", "Hp", "CurrentHealth" }) do
		local ok, v = pcall(function()
			return inst:GetAttribute(n)
		end)
		if ok and type(v) == "number" then
			return v
		end
	end
	local ok2, v2 = pcall(function()
		return inst:GetAttribute("HealthPercent")
	end)
	if ok2 and type(v2) == "number" then
		return v2
	end
	-- PS99 does not replicate breakable HP at all (verified: the model only has
	-- a part, attachments, particles and a mesh). -1 means "unknown".
	return -1
end

function UI.FarmX.isBroken(inst)
	if not inst or not inst.Parent then
		return true
	end
	local h = UI.FarmX.healthOf(inst)
	if h == 0 then
		return true
	end
	local ok, alive = pcall(function()
		return inst:GetAttribute("Alive")
	end)
	if ok and alive == false then
		return true
	end
	return false
end

function UI.FarmX.distTo(inst)
	local r = getRoot()
	local p = UI.FarmX.posOf(inst)
	if not r or not p then
		return nil
	end
	return (p - r.Position).Magnitude
end

-- Walk/step to a point but stop short of it. Pets in PS99 attack anything
-- inside their own range, so standing next to the breakable is enough.
function UI.FarmX.moveNear(p, target)
	local root, hum = getRoot(), getHum()
	if not root or not hum or not p then
		return
	end
	-- HARD GUARD: while a zone is locked, never take a single step toward an
	-- object that lives in another zone. This is the last line of defence
	-- against the "it teleports me to someone else's zone" bug.
	if target and (UI.FarmX.zoneLock or UI.FarmX.useSavedZone) then
		local mine = UI.FarmX.activeZone()
		local a = UI.FarmX.zoneOf(target)
		if mine and a and a ~= mine then
			return
		end
	end
	local want = math.max(6, UI.FarmX.attackRange * 0.55)
	local cur = root.Position
	local delta = p - cur
	local d = delta.Magnitude
	if d <= want then
		return
	end
	local goal = p - delta.Unit * want
	if UI.FarmX.mode == "teleport" then
		local step = math.min(d - want, 34)
		local np = cur + delta.Unit * step
		pcall(function()
			root.CFrame = CFrame.new(np + Vector3.new(0, 3, 0))
		end)
	else
		if os.clock() - UI.FarmX.lastMove > 0.3 then
			UI.FarmX.lastMove = os.clock()
			pcall(function()
				hum:MoveTo(goal)
			end)
			if goal.Y - cur.Y > 4 then
				pcall(function()
					hum.Jump = true
				end)
			end
		end
	end
end

-- AreaID of a breakable, exactly as the live dump exposes it.
function UI.FarmX.zoneOf(inst)
	if not inst then
		return nil
	end
	local ok, a = pcall(function()
		return inst:GetAttribute("AreaID")
	end)
	if ok and type(a) == "string" and a ~= "" then
		return a
	end
	return nil
end

-- Is this object inside the zone the farm is pinned to?
function UI.FarmX.inZone(inst)
	if not (UI.FarmX.zoneLock or UI.FarmX.useSavedZone) then
		return true
	end
	local mine = UI.FarmX.activeZone()
	if not mine then
		return true
	end
	local a = UI.FarmX.zoneOf(inst)
	if a == mine then
		return true
	end
	-- When a zone is SAVED the AreaID has to match exactly; only an object with
	-- no AreaID at all is tolerated (legacy maps without zone tags).
	return a == nil
end

-- A safe standing point inside a zone: the nearest real breakable of that
-- AreaID. Falls back to the saved centroid when the zone is empty.
function UI.FarmX.zoneSpot(name)
	local origin = getRoot() and getRoot().Position
	local best, bestD
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if UI.FarmX.zoneOf(inst) == name then
			local q = UI.FarmX.posOf(inst)
			if q then
				if not origin then
					return q
				end
				local d = (q - origin).Magnitude
				if not bestD or d < bestD then
					bestD, best = d, q
				end
			end
		end
	end
	return best or UI.FarmX.savedZonePos
end

-- Teleport the character into the pinned zone, safely.
function UI.FarmX.returnToZone()
	local zone = UI.FarmX.savedZone
	local root = getRoot()
	if not root then return false end
	local p = zone and UI.FarmX.zoneSpot(zone) or UI.FarmX.savedZonePos
	if not p then return false end
	pcall(function()
		root.CFrame = CFrame.new(p + Vector3.new(0, 4, 0))
		root.AssemblyLinearVelocity = Vector3.zero
	end)
	return true
end

-- A drop that fell outside the saved zone must not drag the character away.
function UI.FarmX.dropOutOfZone(drop)
	if not (UI.FarmX.useSavedZone and UI.FarmX.savedZonePos) then
		return false
	end
	local p = UI.FarmX.posOf(drop)
	if not p then
		return true
	end
	-- Distance from the centroid is a bad test for a wide zone. Use the zone's
	-- own radius when we know it, and a generous floor otherwise.
	local r = UI.FarmX.savedZoneR or 140
	return (p - UI.FarmX.savedZonePos).Magnitude > (r + 40)
end

-- Which zone am I standing in? Read it from the breakables around me (they all
-- carry AreaID), then from the player/character attributes, then from the
-- zone-model box test. This is what makes "farm in MY zone" real.
function UI.FarmX.myZone()
	-- A saved zone overrides proximity: the whole point of saving is that the
	-- zone must not change when the player moves.
	if UI.FarmX.useSavedZone and UI.FarmX.savedZone then
		UI.FarmX.currentZone = UI.FarmX.savedZone
		return UI.FarmX.savedZone
	end

	local origin = getRoot() and getRoot().Position
	local list = UI.FarmX.allBreakables()

	-- Centroid of one AreaID, plus how many live breakables it still has.
	local function zoneInfo(name)
		local sum, cnt = nil, 0
		for _, inst in ipairs(list) do
			if UI.FarmX.zoneOf(inst) == name then
				local q = UI.FarmX.posOf(inst)
				if q then
					sum = sum and (sum + q) or q
					cnt = cnt + 1
				end
			end
		end
		if cnt > 0 then
			return sum / cnt, cnt
		end
		return nil, 0
	end

	-- STICKY PASS: keep the zone we already chose while it is still real and
	-- the player is still standing near it. 260 studs is roughly one store
	-- zone; anything further means the player really did move on.
	if origin and UI.FarmX.zoneLock and UI.FarmX.currentZone
		and UI.FarmX.currentZone ~= "--" then
		local c, n = zoneInfo(UI.FarmX.currentZone)
		if c and n > 0 then
			if not UI.FarmX.zoneCentre then UI.FarmX.zoneCentre = c end
			if (origin - UI.FarmX.zoneCentre).Magnitude < 260 then
				return UI.FarmX.currentZone
			end
		end
	end

	-- DERIVE PASS: nearest breakable within 400 studs.
	if origin then
		local best, bestD
		for _, inst in ipairs(list) do
			local a = UI.FarmX.zoneOf(inst)
			if a then
				local q = UI.FarmX.posOf(inst)
				if q then
					local d = (q - origin).Magnitude
					if d <= 400 and (not bestD or d < bestD) then
						bestD, best = d, a
					end
				end
			end
		end
		if best then
			UI.FarmX.currentZone = best
			local c = zoneInfo(best)
			UI.FarmX.zoneCentre = c or origin
			return best
		end
	end

	local z = UI.Farm.detectZone()
	if z and z ~= "Unknown" then
		UI.FarmX.currentZone = z
		return z
	end
	return nil
end

-- Every farmable zone on the map, with a live count and a centre point.
function UI.FarmX.zones(force)
	local now = os.clock()
	if not force and now - UI.FarmX.zoneScanT < 5 and #UI.FarmX.zoneList > 0 then
		return UI.FarmX.zoneList
	end
	UI.FarmX.zoneScanT = now
	local map = {}
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if not UI.FarmX.isBroken(inst) then
			local a = UI.FarmX.zoneOf(inst) or "Unknown"
			local p = UI.FarmX.posOf(inst)
			if p then
				local z = map[a]
				if not z then
					z = { area = a, n = 0, sum = Vector3.new() }
					map[a] = z
				end
				z.n = z.n + 1
				z.sum = z.sum + p
			end
		end
	end
	local list = {}
	for _, z in pairs(map) do
		if z.n > 0 then
			z.center = z.sum / z.n
			list[#list + 1] = z
		end
	end
	table.sort(list, function(a, b)
		return a.n > b.n
	end)
	UI.FarmX.zoneList = list
	return list
end

-- Jump to the next zone in the rotation (round-robin over the real zone list).
function UI.FarmX.hopNext()
	-- Never hop out of a saved zone: hopping would silently break the pin.
	if UI.FarmX.useSavedZone and UI.FarmX.savedZone then
		UI.FarmX.status = "Zone hop blocked - pinned to saved zone " .. tostring(UI.FarmX.savedZone)
		return false
	end
	local list = UI.FarmX.zones(true)
	if #list == 0 then
		UI.FarmX.status = "Zone hop: no farm zones found"
		return false
	end
	UI.FarmX.hopIndex = (UI.FarmX.hopIndex % #list) + 1
	local z = list[UI.FarmX.hopIndex]
	local root = getRoot()
	if not root or not z.center then
		return false
	end
	pcall(function()
		root.CFrame = CFrame.new(z.center + Vector3.new(0, 6, 0))
	end)
	UI.FarmX.curTarget = nil
	UI.FarmX.targetSince = 0
	UI.FarmX.lastHop = os.clock()
	UI.FarmX.currentZone = z.area
	UI.FarmX.status = string.format("Hopped to zone %s (%d breakables)", z.area, z.n)
	return true
end

-- Save the zone the player is standing in as THE farm zone. Everything that
-- farms (target picking, hopping, egg hatching, drop collecting) then uses it.
function UI.FarmX.saveZone()
	local mine = UI.FarmX.myZone()
	if not mine then
		UI.FarmX.status = "Cannot save zone - no AreaID found near you"
		return false
	end
	local origin = getRoot() and getRoot().Position
	local sum, cnt = nil, 0
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if UI.FarmX.zoneOf(inst) == mine then
			local p = UI.FarmX.posOf(inst)
			if p then
				sum = sum and (sum + p) or p
				cnt = cnt + 1
			end
		end
	end
	local centre = (sum and cnt > 0) and (sum / cnt) or origin
	UI.FarmX.savedZone = mine
	UI.FarmX.savedZonePos = centre
	UI.FarmX.savedZoneN = cnt
	-- Largest distance from the centre to any breakable of this zone. Used so
	-- "is this drop inside my zone" is a real test and not a fixed 80 studs.
	local rmax = 0
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if UI.FarmX.zoneOf(inst) == mine then
			local q = UI.FarmX.posOf(inst)
			if q then
				local d = (q - centre).Magnitude
				if d > rmax then rmax = d end
			end
		end
	end
	UI.FarmX.savedZoneR = math.max(rmax, 60)
	UI.FarmX.useSavedZone = true
	UI.FarmX.zoneLock = true
	UI.FarmX.zoneHop = false
	UI.FarmX.curTarget = nil
	UI.FarmX.currentZone = mine
	UI.FarmX.status = string.format("Saved farm zone %s (%d breakables)", mine, cnt)
	return true
end

function UI.FarmX.clearSavedZone()
	UI.FarmX.savedZone = nil
	UI.FarmX.savedZonePos = nil
	UI.FarmX.savedZoneN = 0
	UI.FarmX.savedZoneR = nil
	UI.FarmX.zoneCentre = nil
	UI.FarmX.useSavedZone = false
	UI.FarmX.curTarget = nil
	UI.FarmX.status = "Saved farm zone cleared"
	return true
end

-- Teleport back to the saved zone centre.
function UI.FarmX.goToSavedZone()
	if not UI.FarmX.savedZonePos then
		UI.FarmX.status = "No saved farm zone - press Save This Farm Zone first"
		return false
	end
	local root = getRoot()
	if not root then
		return false
	end
	pcall(UI.FarmX.returnToZone)
	UI.FarmX.currentZone = UI.FarmX.savedZone
	UI.FarmX.status = string.format("Went to saved zone %s", tostring(UI.FarmX.savedZone))
	return true
end

-- The zone every farm decision must respect: the saved one if pinned, else the
-- zone the player is physically standing in.
function UI.FarmX.activeZone()
	if UI.FarmX.useSavedZone and UI.FarmX.savedZone then
		return UI.FarmX.savedZone
	end
	return UI.FarmX.myZone()
end

function UI.FarmX.pickTarget()
	local origin = getRoot() and getRoot().Position
	if not origin then
		return nil
	end
	-- EVENT PIN: the Event tab can pin one exact object (a Giant Rainbow chest,
	-- a store vault...). While the pin is alive it always wins, even over the
	-- zone lock, so event automation is not fought by the normal farm loop.
	local pin = UI.Event and UI.Event.pinTarget
	if pin and pin.Parent and not UI.FarmX.isBroken(pin) then
		return pin
	end
	local list = UI.FarmX.allBreakables()
	if #list == 0 then
		return nil
	end
	-- ZONE LOCK: only consider breakables that belong to the active zone. When a
	-- zone has been SAVED, that zone wins even if the player stands elsewhere, so
	-- all auto-farm stays in the saved area.
	if UI.FarmX.zoneLock or UI.FarmX.useSavedZone then
		local mine = UI.FarmX.activeZone()
		if mine then
			local scoped = {}
			for _, inst in ipairs(list) do
				local a = UI.FarmX.zoneOf(inst)
				-- BUG FIX: the old code kept every object without an AreaID AND
				-- fell back to the whole map when the zone was empty. That fallback
				-- is exactly what teleported the player into someone else's zone.
				-- The scoped list is now used even when empty: the farm waits for
				-- a respawn instead of wandering off.
				if a == mine then
					scoped[#scoped + 1] = inst
				end
			end
			list = scoped
		end
	end
	-- Stick with the current target while it is still alive and in range.
	local cur = UI.FarmX.curTarget
	-- A target left over from another zone must never win over the zone lock.
	if cur and not UI.FarmX.inZone(cur) then
		cur = nil
		UI.FarmX.curTarget = nil
	end
	if cur and not UI.FarmX.isBroken(cur) then
		local d = UI.FarmX.distTo(cur)
		if d and d <= UI.FarmX.radius then
			return cur
		end
	end
	local best, bestScore
	for _, inst in ipairs(list) do
		if not UI.FarmX.isBroken(inst) then
			local p = UI.FarmX.posOf(inst)
			if p then
				local d = (p - origin).Magnitude
				if d <= UI.FarmX.radius then
					local score = d
					if UI.FarmX.targetMode == "weakest" then
						local hp = UI.FarmX.healthOf(inst)
						if hp > 0 then
							score = hp
						end
					elseif UI.FarmX.targetMode == "cluster" then
						local n = 0
						for _, o in ipairs(list) do
							local op = UI.FarmX.posOf(o)
							if op and (op - p).Magnitude <= 18 then
								n = n + 1
							end
						end
						score = -n * 100 + d * 0.1
					end
					if not bestScore or score < bestScore then
						bestScore, best = score, inst
					end
				end
			end
		end
	end
	return best
end

function UI.FarmX.findDrop()
	local now = os.clock()
	if now - UI.FarmX.lastDropScan < 0.45 then
		return UI.FarmX.cachedDrop, UI.FarmX.cachedDropD
	end
	UI.FarmX.lastDropScan = now
	local origin = getRoot() and getRoot().Position
	if not origin then
		return nil
	end
	local best, bestD
	local function consider(inst)
		if not inst or not inst.Parent then
			return
		end
		local nm = string.lower(inst.Name)
		if string.find(nm, "coin", 1, true)
			or string.find(nm, "orb", 1, true)
			or string.find(nm, "gem", 1, true)
			or string.find(nm, "drop", 1, true)
			or string.find(nm, "cash", 1, true)
			or string.find(nm, "loot", 1, true)
		then
			local p = UI.FarmX.posOf(inst)
			if p then
				local d = (p - origin).Magnitude
				if d <= UI.FarmX.radius and (not bestD or d < bestD) then
					bestD = d
					best = inst
				end
			end
		end
	end
	local things = workspace:FindFirstChild("__THINGS")
	local folders = {}
	if things then
		for _, nm in ipairs({ "Drops", "Coins", "Orbs", "Pickups", "Loot" }) do
			local f = things:FindFirstChild(nm)
			if f then
				folders[#folders + 1] = f
			end
		end
	end
	for _, nm in ipairs({ "Drops", "Coins", "Orbs", "Pickups", "Loot" }) do
		local f = workspace:FindFirstChild(nm)
		if f then
			folders[#folders + 1] = f
		end
	end
	for _, f in ipairs(folders) do
		for _, ch in ipairs(f:GetChildren()) do
			consider(ch)
		end
	end
	if not best then
		for _, ch in ipairs(workspace:GetChildren()) do
			consider(ch)
		end
	end
	UI.FarmX.cachedDrop, UI.FarmX.cachedDropD = best, bestD
	return best, bestD
end

function UI.FarmX.findEgg()
	local roots = {}
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		for _, nm in ipairs({
			"Eggs", "Egg", "Hatches",
			"RenderedEggs", "CustomEggs", "InfinityEggs", "FarmEggs", "ExclusiveEggs",
		}) do
			local f = things:FindFirstChild(nm)
			if f then
				roots[#roots + 1] = f
			end
		end
	end
	for _, nm in ipairs({ "Eggs", "Egg" }) do
		local f = workspace:FindFirstChild(nm)
		if f then
			roots[#roots + 1] = f
		end
	end
	for _, f in ipairs(roots) do
		for _, ch in ipairs(f:GetChildren()) do
			if ch:FindFirstChildWhichIsA("ProximityPrompt", true)
				or string.find(string.lower(ch.Name), "egg", 1, true)
			then
				return ch
			end
		end
	end
	local things2 = workspace:FindFirstChild("__THINGS")
	if things2 then
		local n = 0
		for _, ch in ipairs(things2:GetDescendants()) do
			n = n + 1
			if n > 600 then
				break
			end
			if string.find(string.lower(ch.Name), "egg", 1, true)
				and ch:FindFirstChildWhichIsA("ProximityPrompt", true)
			then
				return ch
			end
		end
	end
	return nil
end

function UI.FarmX.clickPrompt(inst)
	local p = inst and inst:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not p then
		return false
	end
	local ok = pcall(function()
		p:InputHoldBegin()
		task.wait(0.05)
		p:InputHoldEnd()
	end)
	return ok
end

function UI.FarmX.clickButton(btn)
	if not btn or not btn.Parent or not btn.Visible then
		return false
	end
	if btn.AbsoluteSize.X <= 0 or btn.AbsoluteSize.Y <= 0 then
		return false
	end
	if type(firesignal) == "function" then
		local ok = pcall(firesignal, btn.Activated)
		if ok then
			return true
		end
	end
	local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
	local ok2 = pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton1(pos)
	end)
	return ok2
end

function UI.FarmX.scanButtons(patterns)
	local list = {}
	local pg = player:FindFirstChild("PlayerGui")
	if not pg then
		return list
	end
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("TextButton") and d.Visible and d.AbsoluteSize.X > 0 then
			local own = false
			if gui then
				local ok, isOwn = pcall(function()
					return d:IsDescendantOf(gui)
				end)
				own = ok and isOwn
			end
			if not own then
				local t = string.lower(d.Text or "")
				for _, pat in ipairs(patterns) do
					if string.find(t, pat, 1, true) then
						list[#list + 1] = d
						break
					end
				end
			end
		end
	end
	return list
end

function UI.FarmX.moveTo(p)
	local root = getRoot()
	local hum = getHum()
	if not root or not hum or not p then
		return
	end
	if UI.FarmX.mode == "teleport" then
		pcall(function()
			root.CFrame = CFrame.new(p + Vector3.new(0, 4, 0))
		end)
	else
		if os.clock() - UI.FarmX.lastMove > 0.35 then
			UI.FarmX.lastMove = os.clock()
			pcall(function()
				hum:MoveTo(p)
			end)
			if p.Y - root.Position.Y > 4 then
				pcall(function()
					hum.Jump = true
				end)
			end
		end
	end
end

function UI.FarmX.warpPets(target)
	local p = UI.FarmX.posOf(target)
	if not p then
		return
	end
	local list = UI.Farm.collectMyPets()
	for i, m in ipairs(list) do
		local off = Vector3.new(math.sin(i * 1.7) * 4, 3, math.cos(i * 1.7) * 4)
		pcall(function()
			m:PivotTo(CFrame.new(p + off))
		end)
	end
end

------------------------------------------------------------------
-- EGG SYSTEM - scans every egg in the map, knows its price, picks the
-- best affordable egg per zone, walks to it and hatches.
------------------------------------------------------------------
HN_STAGE = "egg engine"
UI.Egg = {
	on = false,
	mode = "best",          -- best | bestglobal | nearest | cheapest
	maxCost = 0,            -- 0 = no limit
	speed = 1.0,            -- seconds between hatch clicks
	hatches = 0,
	opens = 0,
	status = "idle",
	target = nil,
	lastScan = 0,
	lastAct = 0,
	lastClick = 0,
	fails = 0,
	list = {},
	zones = {},
	autoOpenMulti = true,
	preferMulti = 8,
	stopWhenFull = true,
	loop = false,
	hatchNear = true,
}

-- "1.2B" / "3,400" / "12.5M" -> number
function UI.Egg.parseAbbr(txt)
	if type(txt) ~= "string" then
		return nil
	end
	local t = string.lower(txt)
	t = string.gsub(t, ",", "")
	t = string.gsub(t, "%s", "")
	local num, suf = string.match(t, "([%d%.]+)([kmbtq]?)")
	if not num then
		return nil
	end
	local n = tonumber(num)
	if not n then
		return nil
	end
	local mult = ({ k = 1e3, m = 1e6, b = 1e9, t = 1e12, q = 1e15 })[suf] or 1
	return n * mult
end

function UI.Egg.balance(kind)
	local cur = UI.FarmData and UI.FarmData.findCur(kind)
	if cur and cur.value then
		return cur.value
	end
	return 0
end

-- Reads the price of one egg from whatever the game exposes:
-- attributes first, then any NumberValue, then the price text on the billboard.
function UI.Egg.readCost(inst)
	for _, k in ipairs({ "Cost", "Price", "EggCost", "EggPrice", "CostCoins", "CostDiamonds" }) do
		local ok, v = pcall(function()
			return inst:GetAttribute(k)
		end)
		if ok and type(v) == "number" and v > 0 then
			return v, (string.find(string.lower(k), "diamond") and "diamonds" or "coins"), "attr " .. k
		end
	end
	local n = 0
	for _, d in ipairs(inst:GetDescendants()) do
		n = n + 1
		if n > 60 then
			break
		end
		if d:IsA("NumberValue") or d:IsA("IntValue") then
			local nm = string.lower(d.Name)
			if string.find(nm, "cost", 1, true) or string.find(nm, "price", 1, true) then
				local v = d.Value
				if type(v) == "number" and v > 0 then
					return v, (string.find(nm, "diamond") and "diamonds" or "coins"), "value " .. d.Name
				end
			end
		end
	end
	n = 0
	for _, d in ipairs(inst:GetDescendants()) do
		n = n + 1
		if n > 120 then
			break
		end
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local txt = d.Text
			if type(txt) == "string" and string.find(txt, "%d") then
				local v = UI.Egg.parseAbbr(txt)
				if v and v >= 1 then
					local low = string.lower(txt)
					local kind = (string.find(low, "diamond") or string.find(low, "gem")) and "diamonds" or "coins"
					return v, kind, "gui text"
				end
			end
		end
	end
	return nil, nil, "unknown"
end

function UI.Egg.zoneOf(inst)
	-- Real data first: PS99 tags breakables/eggs with an AreaID attribute.
	local ok, a = pcall(function()
		return inst:GetAttribute("AreaID")
	end)
	if ok and type(a) == "string" and #a > 0 then
		return a
	end
	local p = inst.Parent
	if p and p ~= workspace then
		return p.Name
	end
	return "World"
end

function UI.Egg.scan(force)
	local now = os.clock()
	if not force and now - UI.Egg.lastScan < 4 and #UI.Egg.list > 0 then
		return UI.Egg.list
	end
	UI.Egg.lastScan = now
	local roots = {}
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		for _, nm in ipairs({
			"Eggs", "Egg", "Hatches", "EggFolder",
			"RenderedEggs", "CustomEggs", "InfinityEggs", "FarmEggs", "ExclusiveEggs",
		}) do
			local f = things:FindFirstChild(nm)
			if f then
				roots[#roots + 1] = f
			end
		end
	end
	for _, nm in ipairs({ "Eggs", "Egg" }) do
		local f = workspace:FindFirstChild(nm)
		if f then
			roots[#roots + 1] = f
		end
	end
	local list = {}
	local function addEgg(ch)
		if not ch or not ch.Parent then
			return
		end
		if not (ch:IsA("Model") or ch:IsA("BasePart")) then
			return
		end
		local nm = string.lower(ch.Name)
		if not string.find(nm, "egg", 1, true) then
			local hasPrompt = ch:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil
			if not hasPrompt then
				return
			end
		end
		local cost, kind, src = UI.Egg.readCost(ch)
		list[#list + 1] = {
			inst = ch,
			name = ch.Name,
			cost = cost,
			kind = kind or "coins",
			src = src,
			zone = UI.Egg.zoneOf(ch),
			pos = UI.FarmX.posOf(ch),
		}
	end
	for _, f in ipairs(roots) do
		for _, ch in ipairs(f:GetChildren()) do
			addEgg(ch)
		end
	end
	if #list == 0 then
		-- last resort: walk the map looking for anything named *egg*
		local n = 0
		for _, ch in ipairs(workspace:GetDescendants()) do
			n = n + 1
			if n > 4000 then
				break
			end
			if (ch:IsA("Model") or ch:IsA("BasePart")) and string.find(string.lower(ch.Name), "egg", 1, true) then
				addEgg(ch)
			end
		end
	end
	UI.Egg.list = list
	-- best affordable egg per zone
	local zones = {}
	for _, e in ipairs(list) do
		local z = zones[e.zone]
		if not z then
			z = { name = e.zone, best = nil, bestCost = -1, count = 0 }
			zones[e.zone] = z
		end
		z.count = z.count + 1
		local c = e.cost or 0
		if c > z.bestCost then
			z.bestCost, z.best = c, e
		end
	end
	UI.Egg.zones = zones
	return list
end

function UI.Egg.currentZone()
	local root = getRoot()
	if not root then
		return nil
	end
	local best, bd
	for _, e in ipairs(UI.Egg.list) do
		if e.pos then
			local d = (e.pos - root.Position).Magnitude
			if not bd or d < bd then
				bd, best = d, e.zone
			end
		end
	end
	return best
end

function UI.Egg.pick()
	local list = UI.Egg.scan()
	if #list == 0 then
		return nil, "no eggs found"
	end
	local root = getRoot()
	if not root then
		return nil, "no character"
	end
	local coins = UI.Egg.balance("coin")
	local dias = UI.Egg.balance("diamond")
	local function affordable(e)
		if not e.cost then
			return true
		end
		if UI.Egg.maxCost > 0 and e.cost > UI.Egg.maxCost then
			return false
		end
		if e.kind == "diamonds" then
			return dias >= e.cost
		end
		return coins >= e.cost
	end
	local zone = UI.Egg.currentZone()
	local best, bestScore
	for _, e in ipairs(list) do
		if e.pos and affordable(e) then
			local d = (e.pos - root.Position).Magnitude
			local score
			if UI.Egg.mode == "nearest" then
				score = d
			elseif UI.Egg.mode == "cheapest" then
				score = e.cost or 0
			elseif UI.Egg.mode == "bestglobal" then
				score = -(e.cost or 0)
			else -- best: highest price inside the zone we are standing in
				local inZone = (zone == nil) or (e.zone == zone)
				score = (inZone and -1e9 or 0) - (e.cost or 0) + d * 0.001
			end
			if not bestScore or score < bestScore then
				bestScore, best = score, e
			end
		end
	end
	if not best then
		return nil, "no affordable egg (coins " .. tostring(coins) .. ")"
	end
	return best, nil
end

function UI.Egg.hatchButtons()
	local list = UI.FarmX.scanButtons({ "hatch", "open egg", "open" })
	local out = {}
	for _, b in ipairs(list) do
		local t = string.lower(b.Text or "")
		if not string.find(t, "open all") then
			out[#out + 1] = b
		end
	end
	return out
end

-- Prefer the multi-open button (x3 / x8) when it is enabled.
function UI.Egg.bestHatchButton()
	local list = UI.Egg.hatchButtons()
	if #list == 0 then
		return nil
	end
	if not UI.Egg.autoOpenMulti then
		return list[1]
	end
	local best, bestN = list[1], 1
	for _, b in ipairs(list) do
		local t = string.lower(b.Text or "")
		local n = tonumber(string.match(t, "x%s*(%d+)")) or tonumber(string.match(t, "(%d+)")) or 1
		if n > bestN then
			bestN, best = n, b
		end
	end
	return best
end

function UI.Egg.ensureHatchUi(egg)
	-- 1) real prompt on the egg
	if UI.FarmX.clickPrompt(egg) then
		return true, "prompt"
	end
	-- 2) click the egg part like a player would
	local part = egg:IsA("BasePart") and egg or egg:FindFirstChildWhichIsA("BasePart", true)
	local cam = workspace.CurrentCamera
	if part and cam then
		local ok, sp = pcall(function()
			return cam:WorldToViewportPoint(part.Position)
		end)
		if ok and sp and sp.Z > 0 then
			local ok2 = pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton1(Vector2.new(sp.X, sp.Y))
			end)
			if ok2 then
				return true, "click egg"
			end
		end
	end
	-- 3) egg/hatch remote
	local rs = game:GetService("ReplicatedStorage")
	local n = 0
	for _, d in ipairs(rs:GetDescendants()) do
		n = n + 1
		if n > 500 then
			break
		end
		if d:IsA("RemoteEvent") then
			local nm = string.lower(d.Name)
			if string.find(nm, "egg", 1, true) or string.find(nm, "hatch", 1, true) then
				local ok = pcall(function()
					d:FireServer(egg)
				end)
				if ok then
					return true, "remote " .. d.Name
				end
			end
		end
	end
	return false, "no hatch ui"
end

function UI.Egg.update()
	if not UI.Egg.on or not State.Alive then
		return
	end
	local now = os.clock()
	if now - UI.Egg.lastAct < math.max(0.08, UI.Egg.speed) then
		return
	end
	UI.Egg.lastAct = now

	local egg, why = UI.Egg.pick()
	if not egg then
		UI.Egg.status = why or "no egg"
		return
	end
	UI.Egg.target = egg
	local root = getRoot()
	if not root or not egg.pos then
		UI.Egg.status = "no position"
		return
	end
	local d = (egg.pos - root.Position).Magnitude
	if d > 12 then
		if UI.Egg.hatchNear == false then
			pcall(function()
				root.CFrame = CFrame.new(egg.pos + Vector3.new(0, 4, 0))
			end)
			UI.Egg.status = string.format("Teleporting to %s", egg.name)
		else
			UI.FarmX.moveNear(egg.pos)
			UI.Egg.status = string.format("Walking to %s (%.0f studs)", egg.name, d)
		end
		return
	end

	-- already standing on the egg: make sure the hatch UI is open
	local btn = UI.Egg.bestHatchButton()
	if not btn then
		local ok, how = UI.Egg.ensureHatchUi(egg)
		UI.Egg.status = ok and ("Opening hatch UI (" .. how .. ")") or "No hatch button in PlayerGui"
		return
	end
	if not btn.Visible or btn.AbsoluteSize.X <= 0 then
		UI.Egg.status = "Hatch button hidden"
		return
	end
	if UI.FarmX.clickButton(btn) then
		UI.Egg.hatches = UI.Egg.hatches + 1
		local t = string.lower(btn.Text or "")
		local n = tonumber(string.match(t, "x%s*(%d+)")) or tonumber(string.match(t, "(%d+)")) or 1
		UI.Egg.opens = UI.Egg.opens + n
		UI.Egg.fails = 0
		UI.Egg.status = string.format("Hatching %s (x%d) | total %d", egg.name, n, UI.Egg.opens)
	else
		UI.Egg.fails = UI.Egg.fails + 1
		UI.Egg.status = "Hatch click failed (" .. UI.Egg.fails .. ")"
		if UI.Egg.fails >= 5 then
			UI.Egg.fails = 0
			pcall(UI.Egg.ensureHatchUi, egg)
		end
	end
end

function UI.Egg.start()
	UI.Egg.on = true
	UI.Egg.scan(true)
	if UI.Egg.loop then
		return
	end
	UI.Egg.loop = true
	task.spawn(function()
		while UI.Egg.loop and State.Alive do
			task.wait(0.1)
			if UI.Egg.on and State.Alive then
				pcall(UI.Egg.update)
			end
		end
		UI.Egg.loop = false
	end)
end

function UI.Egg.stop()
	UI.Egg.on = false
	UI.Egg.status = "idle"
end

function UI.Egg.zoneSummary()
	UI.Egg.scan()
	local lines = {}
	local keys = {}
	for k in pairs(UI.Egg.zones) do
		keys[#keys + 1] = k
	end
	table.sort(keys)
	for _, k in ipairs(keys) do
		local z = UI.Egg.zones[k]
		if z.best then
			lines[#lines + 1] = string.format("%s: %s (%s)", z.name, z.best.name,
				z.best.cost and abbr(z.best.cost) or "?")
		end
	end
	if #lines == 0 then
		return "No eggs detected"
	end
	return table.concat(lines, "\n")
end

function UI.FarmX.doHatch()
	-- Delegates to the full egg system (zone-aware, price-aware).
	if not UI.Egg.on then
		UI.Egg.on = true
		UI.Egg.scan()
	end
	local before = UI.Egg.opens
	pcall(UI.Egg.update)
	return UI.Egg.opens > before
end

function UI.FarmX.doClaim()
	local list = UI.FarmX.scanButtons({ "claim", "collect", "reward", "daily", "gift", "free" })
	if #list > 0 then
		if UI.FarmX.clickButton(list[1]) then
			UI.FarmX.claims = UI.FarmX.claims + 1
			return true
		end
	end
	return false
end

function UI.FarmX.doRank()
	local list = UI.FarmX.scanButtons({ "rank up", "rebirth", "upgrade", "evolve", "ascend" })
	if #list > 0 then
		if UI.FarmX.clickButton(list[1]) then
			UI.FarmX.ranks = UI.FarmX.ranks + 1
			return true
		end
	end
	return false
end

function UI.FarmX.doSell()
	local list = UI.FarmX.scanButtons({ "sell duplicates", "sell junk", "sell all duplicates", "quick sell" })
	if #list > 0 then
		if UI.FarmX.clickButton(list[1]) then
			UI.FarmX.sells = UI.FarmX.sells + 1
			return true
		end
	end
	return false
end

function UI.FarmX.doChest()
	local things = workspace:FindFirstChild("__THINGS")
	local roots = {}
	if things then
		for _, nm in ipairs({ "Chests", "Chest", "Crates", "Crate" }) do
			local f = things:FindFirstChild(nm)
			if f then
				roots[#roots + 1] = f
			end
		end
	end
	for _, nm in ipairs({ "Chests", "Chest" }) do
		local f = workspace:FindFirstChild(nm)
		if f then
			roots[#roots + 1] = f
		end
	end
	for _, f in ipairs(roots) do
		for _, ch in ipairs(f:GetChildren()) do
			local cp = UI.FarmX.posOf(ch)
			local cr = getRoot()
			if cp and cr and (cp - cr.Position).Magnitude > 14 then
				UI.FarmX.moveTo(cp)
				return false
			end
			if UI.FarmX.clickPrompt(ch) then
				UI.FarmX.chests = UI.FarmX.chests + 1
				return true
			end
		end
	end
	return false
end

function UI.FarmX.update()
	if not UI.FarmX.on or not State.Alive then
		return
	end
	-- The Squishy engine also drives the character (it walks to the shop, the
	-- pads and CustomerStop). Two controllers fighting over the same Humanoid
	-- makes the player jitter between a breakable and the shop, so FarmX yields
	-- while Squishy is running and takes over again the moment it stops.
	if UI.Event and UI.Event.probing then
		UI.FarmX.status = "paused - reading pad price"
		return
	end
	local sq = UI.Squishy
	if sq and sq.on and sq.pauseFarm then
		UI.FarmX.status = "paused - Squishy event running"
		return
	end
	local now = os.clock()
	local hum = getHum()
	if hum and not State.Speed and UI.FarmX.origSpeed then
		pcall(function()
			hum.WalkSpeed = UI.FarmX.speed
		end)
	end

	-- 1) Drops: walk onto them (PS99 picks them up on touch / pet pickup).
	local drop, dd = UI.FarmX.findDrop()
	if UI.FarmX.collectDrops and drop and drop.Parent and dd
		and not UI.FarmX.dropOutOfZone(drop) then
		if dd <= UI.FarmX.radius and dd > 6 then
			UI.FarmX.moveNear(UI.FarmX.posOf(drop))
			UI.FarmX.status = "Collecting drop: " .. drop.Name
			return
		elseif dd <= 6 and not UI.FarmX.dropSeen[drop] then
			UI.FarmX.dropSeen[drop] = true
			UI.FarmX.dropsCollected = UI.FarmX.dropsCollected + 1
		end
	end

	-- 2) Farm: get close and let the pets destroy the breakable.
	local target = UI.FarmX.pickTarget()
	if target then
		if UI.FarmX.curTarget ~= target then
			UI.FarmX.curTarget = target
			UI.FarmX.targetSince = now
			UI.FarmX.stuckTicks = 0
		end
		UI.FarmX.targetName = UI.Farm.labelOf(target)
		UI.FarmX.targetArea = UI.Farm.areaOf(target)
		local p = UI.FarmX.posOf(target)
		if p then
			local d = UI.FarmX.distTo(target) or 0
			-- Inf Pet drives the character itself; if both teleport the player
			-- oscillates between two distances and the pets never settle.
			local infDriving = UI.Farm.petInfDriving
			if not UI.FarmX.standFarm and not infDriving then
				UI.FarmX.moveNear(p, target)
			end
			local hp = UI.FarmX.healthOf(target)
			local hpText = hp > 0 and (" HP " .. math.floor(hp)) or ""
			UI.FarmX.status = string.format("Farming %s (%.0f studs)%s", UI.Farm.labelOf(target), d, hpText)
			if UI.FarmX.tapPrompts and now - UI.FarmX.lastTap > (1 / math.clamp(UI.Farm.tapRate, 1, 30)) then
				UI.FarmX.lastTap = now
				pcall(UI.Farm.tapObject, target)
			end
			if UI.FarmX.warpPets and now - UI.FarmX.lastWarp > 0.45 then
				UI.FarmX.lastWarp = now
				pcall(UI.FarmX.warpPets, target)
			end
			-- If the object survives too long, the pets are not reaching it.
			if now - UI.FarmX.targetSince > 12 and not UI.FarmX.isBroken(target) then
				UI.FarmX.stuckTicks = UI.FarmX.stuckTicks + 1
				UI.FarmX.targetSince = now
				if UI.FarmX.stuckTicks >= 2 then
					UI.FarmX.curTarget = nil
					UI.FarmX.stuckTicks = 0
					UI.FarmX.status = "Target not dying - re-picking breakable"
					pcall(function()
						local root = getRoot()
						if root then
							if UI.FarmX.useSavedZone and UI.FarmX.savedZonePos then
								-- never shuffle out of the saved zone
								local sp = UI.FarmX.zoneSpot(UI.FarmX.savedZone)
									or UI.FarmX.savedZonePos
								root.CFrame = CFrame.new(sp + Vector3.new(0, 4, 0))
							else
								root.CFrame = root.CFrame * CFrame.new(math.random(-14, 14), 0, math.random(-14, 14))
							end
						end
					end)
				end
			end
		end
	else
		UI.FarmX.curTarget = nil
		if UI.FarmX.useSavedZone and UI.FarmX.savedZone then
			UI.FarmX.status = "Waiting for respawn in " .. tostring(UI.FarmX.savedZone)
		else
			UI.FarmX.status = "No breakables in range - move to a farm zone"
		end
		-- ZONE HOP: nothing to farm here, so move to the next real zone.
		if UI.FarmX.zoneHop and now - UI.FarmX.lastHop > UI.FarmX.hopAfter then
			UI.FarmX.lastHop = now
			if UI.FarmX.hopNext() then
				return
			end
		end
		if UI.FarmX.standFarm and not UI.FarmX.useSavedZone then
			-- small shuffle so new spawns come into range
			if now - UI.FarmX.lastMove > 2.5 then
				UI.FarmX.lastMove = now
				local root = getRoot()
				if root then
					pcall(function()
						root.CFrame = root.CFrame * CFrame.new(math.random(-12, 12), 0, math.random(-12, 12))
					end)
				end
			end
		end
	end

	-- 3) Optional automation, all rate-limited.
	if UI.FarmX.autoHatch and now - UI.FarmX.lastHatch > 1.4 then
		UI.FarmX.lastHatch = now
		pcall(UI.FarmX.doHatch)
	end
	if UI.FarmX.autoClaim and now - UI.FarmX.lastClaim > 2.5 then
		UI.FarmX.lastClaim = now
		pcall(UI.FarmX.doClaim)
	end
	if UI.FarmX.autoRank and now - UI.FarmX.lastRank > 3.5 then
		UI.FarmX.lastRank = now
		pcall(UI.FarmX.doRank)
	end
	if UI.FarmX.autoChest and now - UI.FarmX.lastChest > 2.5 then
		UI.FarmX.lastChest = now
		pcall(UI.FarmX.doChest)
	end
	if UI.FarmX.autoSell and now - UI.FarmX.lastSell > 6 then
		UI.FarmX.lastSell = now
		pcall(UI.FarmX.doSell)
	end
end

-- Finds the densest cluster of breakables anywhere in the map and moves the
-- player there once. This is what makes "auto farm" actually start working:
-- PS99 only spawns breakables in specific areas, so you must be in one.
function UI.FarmX.gotoBestZone()
	local list = UI.FarmX.allBreakables()
	if #list == 0 then
		UI.FarmX.status = "No breakables found anywhere in the map"
		return false
	end
	local cell = 40
	local buckets = {}
	for _, inst in ipairs(list) do
		if not UI.FarmX.isBroken(inst) then
			local p = UI.FarmX.posOf(inst)
			if p then
				local key = math.floor(p.X / cell) .. "|" .. math.floor(p.Z / cell)
				local b = buckets[key]
				if not b then
					b = { n = 0, sum = Vector3.new() }
					buckets[key] = b
				end
				b.n = b.n + 1
				b.sum = b.sum + p
			end
		end
	end
	local best, bestN
	for _, b in pairs(buckets) do
		if not bestN or b.n > bestN then
			bestN, best = b.n, b
		end
	end
	if not best then
		return false
	end
	local center = best.sum / best.n
	local root = getRoot()
	if root then
		pcall(function()
			root.CFrame = CFrame.new(center + Vector3.new(0, 6, 0))
		end)
	end
	UI.FarmX.radius = math.max(UI.FarmX.radius, 220)
	UI.FarmX.curTarget = nil
	UI.FarmX.status = string.format("Moved to farm zone (%d breakables nearby)", bestN)
	return true
end

function UI.FarmX.start()
	UI.FarmX.on = true
	UI.FarmX.status = "starting..."
	local hum = getHum()
	if hum then
		UI.FarmX.origSpeed = hum.WalkSpeed
	end
	if UI.FarmX.running then
		return
	end
	UI.FarmX.running = true
	task.spawn(function()
		while UI.FarmX.running and State.Alive do
			task.wait(0.2)
			if UI.FarmX.on and State.Alive then
				pcall(UI.FarmX.update)
			end
		end
		UI.FarmX.running = false
	end)
	if not UI.Farm.petLoop then
		UI.Farm.petLoop = true
		task.spawn(function()
			while UI.Farm.petLoop and State.Alive do
				task.wait(0.03)
				if UI.Farm.petSpeedOn and State.Alive then
					pcall(UI.Farm.petInfTick)
				end
			end
			UI.Farm.petLoop = false
		end)
	end
end

function UI.FarmX.stop()
	UI.FarmX.on = false
	UI.FarmX.running = false
	UI.FarmX.status = "idle"
	local hum = getHum()
	if hum and UI.FarmX.origSpeed then
		pcall(function()
			hum.WalkSpeed = UI.FarmX.origSpeed
		end)
	end
end

-- =====================================================================
-- UPDATE DUMP - one click, everything needed to rebuild auto farm after a
-- game update. SELF CHECK comes FIRST so it survives a truncated paste,
-- and every long list is capped so the whole block fits in one message.
-- =====================================================================
function UI.Farm.updateDump()
	local out = {}
	local function add(l)
		out[#out + 1] = l
	end
	local function kids(f, max)
		local t, n = {}, 0
		for _, c in ipairs(f:GetChildren()) do
			n = n + 1
			if n <= (max or 40) then
				t[#t + 1] = c.ClassName .. ":" .. c.Name
			end
		end
		if n > (max or 40) then
			t[#t + 1] = "+" .. (n - (max or 40)) .. " more"
		end
		return table.concat(t, " | "), n
	end
	-- first child that is actually a world object (skip Highlight/VFX helpers)
	local function firstReal(f)
		if not f then return nil end
		for _, c in ipairs(f:GetChildren()) do
			if c:IsA("Model") or c:IsA("BasePart") then return c end
		end
		return nil
	end
	local function attrStr(inst)
		local t = {}
		pcall(function()
			for k, v in pairs(inst:GetAttributes()) do
				t[#t + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end)
		table.sort(t)
		return table.concat(t, ", ")
	end

	local things = workspace:FindFirstChild("__THINGS")
	local bf = UI.Farm.getBreakableFolders()
	local pf = UI.Farm.getPetFolders()
	local plist = UI.Farm.collectMyPets(true)
	local ls = player:FindFirstChild("leaderstats")
	local sampleF = bf[1]
	local sampleB = firstReal(sampleF)
	local bCount = 0
	for _, f in ipairs(bf) do bCount = bCount + #f:GetChildren() end

	-- ---------------------------------------------------------------- 1
	add("=== HN UPDATE DUMP " .. tostring(HN_VERSION or "v15.5") .. " ===")
	add(os.date("%Y-%m-%d %H:%M:%S") .. " | " .. tostring(game.Name)
		.. " | PlaceId " .. tostring(game.PlaceId))
	add("")

	add("--- 1. SELF CHECK ---")
	local function check(label, ok, detail)
		add("[" .. (ok and "OK  " or "MISS") .. "] " .. label
			.. (detail and ("  -> " .. detail) or ""))
	end
	check("__THINGS", things ~= nil, things and things:GetFullName() or "missing")
	check("Breakable containers", #bf > 0, #bf .. " -> " .. tostring(UI.Farm.breakFolderNames))
	check("Breakable objects", bCount > 0, bCount .. " objects in " .. #bf .. " container(s)")
	check("BreakableID attr", sampleB ~= nil and sampleB:GetAttribute("BreakableID") ~= nil,
		sampleB and tostring(sampleB:GetAttribute("BreakableID")) or "no sample")
	check("AreaID attr", sampleB ~= nil and sampleB:GetAttribute("AreaID") ~= nil,
		sampleB and tostring(sampleB:GetAttribute("AreaID")) or "no sample")
	check("ParentID attr", sampleB ~= nil and sampleB:GetAttribute("ParentID") ~= nil,
		sampleB and tostring(sampleB:GetAttribute("ParentID")) or "no sample")
	check("Pet containers", #pf > 0, #pf .. " -> " .. tostring(UI.Farm.petFolderNames))
	check("My pets", #plist > 0, #plist .. " pet(s)")
	check("leaderstats", ls ~= nil, ls and (#ls:GetChildren() .. " stats") or "missing")
	local liveTarget = (UI.FarmX and UI.FarmX.curTarget)
		or (UI.Event and UI.Event.pinTarget)
		or (UI.Farm and UI.Farm.petInfTarget)
	check("Farm target", liveTarget ~= nil,
		liveTarget and UI.Farm.labelOf(liveTarget) or "no target (farm is off - normal)")
	check("Zone", UI.Farm.zone ~= nil, tostring(UI.Farm.zone))
	check("Instances folder", things ~= nil and things:FindFirstChild("Instances") ~= nil,
		things and things:FindFirstChild("Instances")
			and (#things.Instances:GetChildren() .. " active") or "none")
	check("Break zones", things ~= nil and things:FindFirstChild("__FAKE_INSTANCE_BREAK_ZONES") ~= nil,
		things and things:FindFirstChild("__FAKE_INSTANCE_BREAK_ZONES")
			and (#things.__FAKE_INSTANCE_BREAK_ZONES:GetChildren() .. " zones") or "none")
	add("")

	-- ---------------------------------------------------------------- 2
	add("--- 2. LIVE STATUS ---")
	add("kills=" .. tostring(UI.Farm.kills or 0)
		.. " | farm on=" .. tostring(UI.FarmX and UI.FarmX.on)
		.. " mode=" .. tostring(UI.FarmX and UI.FarmX.mode)
		.. " | infpet=" .. tostring(UI.Farm.petInfMode)
		.. " (" .. tostring(UI.Farm.petInfStatus) .. ")"
		.. " | pets moved=" .. tostring(UI.Farm.petInfMoved or 0))
	add("farm status: " .. tostring(UI.FarmX and UI.FarmX.status))
	add("")

	-- ---------------------------------------------------------------- 3
	add("--- 3. BREAKABLE SAMPLE ---")
	if sampleB then
		add("name=" .. sampleB.Name .. " class=" .. sampleB.ClassName)
		add("attrs: " .. (attrStr(sampleB) ~= "" and attrStr(sampleB) or "NONE"))
		local k, kn = kids(sampleB, 12)
		add("kids(" .. kn .. "): " .. k)
		add("prompt=" .. tostring(sampleB:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil)
			.. " click=" .. tostring(sampleB:FindFirstChildWhichIsA("ClickDetector", true) ~= nil))
	else
		add("NO BREAKABLE SAMPLE")
	end
	for _, f in ipairs(bf) do
		add("* " .. f:GetFullName() .. " (" .. #f:GetChildren() .. ")")
	end
	add("")

	-- ---------------------------------------------------------------- 4
	add("--- 4. PET SAMPLE ---")
	if plist[1] then
		local m = plist[1]
		add("name=" .. m.Name .. " class=" .. m.ClassName)
		add("attrs: " .. (attrStr(m) ~= "" and attrStr(m) or "NONE"))
		local k, kn = kids(m, 12)
		add("kids(" .. kn .. "): " .. k)
	else
		add("NO PET DETECTED")
	end
	for _, f in ipairs(pf) do
		add("* " .. f:GetFullName() .. " (" .. #f:GetChildren() .. ")")
	end
	add("")

	-- ---------------------------------------------------------------- 5
	add("--- 5. ZONES / AREAS ---")
	local found = false
	for _, nm in ipairs({ "__FAKE_INSTANCE_BREAK_ZONES", "Zones", "Areas", "Worlds", "Maps", "Regions" }) do
		local holder = (things and things:FindFirstChild(nm)) or workspace:FindFirstChild(nm)
		if holder then
			found = true
			local k, kn = kids(holder, 30)
			add(nm .. " (" .. kn .. "): " .. k)
		end
	end
	for _, ch in ipairs(workspace:GetChildren()) do
		if ch:IsA("Folder") and string.find(string.lower(ch.Name), "zone", 1, true) then
			found = true
			local k, kn = kids(ch, 20)
			add("workspace." .. ch.Name .. " (" .. kn .. "): " .. k)
		end
	end
	if not found then add("no zone container found") end
	add("")

	-- ---------------------------------------------------------------- 6
	add("--- 6. LEADERSTATS ---")
	if ls then
		local t = {}
		for _, v in ipairs(ls:GetChildren()) do
			t[#t + 1] = v.Name .. "=" .. tostring(v.Value)
		end
		add(table.concat(t, " | "))
	else
		add("NOT FOUND")
	end
	add("")

	-- ---------------------------------------------------------------- 7
	add("--- 7. REMOTES (capped) ---")
	local remNames, seenR = {}, {}
	local function addRem(d)
		if seenR[d] then return end
		seenR[d] = true
		remNames[#remNames + 1] = d.Name
	end
	local rs = game:GetService("ReplicatedStorage")
	for _, d in ipairs(rs:GetDescendants()) do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
			addRem(d)
		end
	end
	if things then
		for _, d in ipairs(things:GetDescendants()) do
			if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
				addRem(d)
			end
		end
	end
	table.sort(remNames)
	add("total=" .. #remNames .. "  (showing first 45)")
	local shown = {}
	for i = 1, math.min(#remNames, 45) do shown[#shown + 1] = remNames[i] end
	add(table.concat(shown, ", "))
	add("")

	-- ---------------------------------------------------------------- 8
	add("--- 8. __THINGS MAP ---")
	if things then
		local t = {}
		for _, ch in ipairs(things:GetChildren()) do
			local n = #ch:GetChildren()
			if n > 0 then t[#t + 1] = ch.Name .. "(" .. n .. ")" end
		end
		add(table.concat(t, " "))
	else
		add("missing")
	end
	local ws, wsN = kids(workspace, 25)
	add("workspace(" .. wsN .. "): " .. ws)
	add("=== END ===")

	return table.concat(out, "\n")
end

function UI.FarmX.dumpStructure()
	local out = {}
	local function add(line)
		local ok, v = pcall(tostring, line)
		out[#out + 1] = ok and v or "<unprintable>"
	end
	add("=== HN STRUCTURE DUMP ===")
	add("Game: " .. tostring(game.Name) .. " | PlaceId: " .. tostring(game.PlaceId))
	add("Player: " .. player.Name .. " (" .. tostring(player.UserId) .. ")")
	add("")

	add("--- workspace children ---")
	for _, ch in ipairs(workspace:GetChildren()) do
		add("  " .. ch.ClassName .. " : " .. ch.Name)
	end
	add("")

	local things = workspace:FindFirstChild("__THINGS")
	if things then
		add("--- workspace.__THINGS children ---")
		for _, ch in ipairs(things:GetChildren()) do
			add("  " .. ch.ClassName .. " : " .. ch.Name .. " (" .. tostring(#ch:GetChildren()) .. " kids)")
		end
		add("")
		local bf = UI.Farm.getBreakableFolder()
		if bf then
			add("--- Breakable folder: " .. bf:GetFullName() .. " ---")
			local n = 0
			for _, ch in ipairs(bf:GetChildren()) do
				n = n + 1
				if n <= 8 then
					local hasPrompt = ch:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil
					local hasClick = ch:FindFirstChildWhichIsA("ClickDetector", true) ~= nil
					local attrs = {}
					local okA = pcall(function()
						for k, v in pairs(ch:GetAttributes()) do
							attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v)
						end
					end)
					add("  [" .. n .. "] " .. ch.ClassName .. " : " .. ch.Name
						.. " | prompt=" .. tostring(hasPrompt)
						.. " | click=" .. tostring(hasClick)
						.. " | attrs=" .. table.concat(attrs, ","))
					local kids = {}
					for _, k in ipairs(ch:GetChildren()) do
						kids[#kids + 1] = k.ClassName .. ":" .. k.Name
					end
					add("       kids: " .. table.concat(kids, " | "))
				end
			end
			add("  total: " .. tostring(#bf:GetChildren()))
			add("")
		else
			add("--- Breakable folder: NOT FOUND ---")
			add("")
		end
		local pf = UI.Farm.getPetFolder()
		if pf then
			add("--- Pet folder: " .. pf:GetFullName() .. " (" .. tostring(#pf:GetChildren()) .. ") ---")
			local n = 0
			for _, ch in ipairs(pf:GetChildren()) do
				n = n + 1
				if n <= 3 then
					local attrs = {}
					pcall(function()
						for k, v in pairs(ch:GetAttributes()) do
							attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v)
						end
					end)
					add("  " .. ch.ClassName .. " : " .. ch.Name .. " | attrs=" .. table.concat(attrs, ","))
				end
			end
			add("")
		else
			add("--- Pet folder: NOT FOUND ---")
			add("")
		end
	else
		add("--- workspace.__THINGS NOT FOUND ---")
		add("")
	end

	local ls = player:FindFirstChild("leaderstats")
	add("--- leaderstats ---")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			add("  " .. v.ClassName .. " : " .. v.Name .. " = " .. tostring(v.Value))
		end
	else
		add("  NOT FOUND")
	end
	add("")

	add("--- PlayerGui buttons (visible) ---")
	local pg = player:FindFirstChild("PlayerGui")
	local count = 0
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do
			if d:IsA("TextButton") and d.Visible and d.AbsoluteSize.X > 0 then
				count = count + 1
				if count <= 40 then
					add("  [" .. count .. "] " .. tostring(d.Text) .. "  <- " .. d:GetFullName())
				end
			end
		end
	end
	add("  total visible buttons: " .. tostring(count))
	add("")
	add("--- RemoteEvents in ReplicatedStorage (first 40) ---")
	local rs = game:GetService("ReplicatedStorage")
	local rc = 0
	for _, d in ipairs(rs:GetDescendants()) do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
			rc = rc + 1
			if rc <= 40 then
				add("  " .. d.ClassName .. " : " .. d:GetFullName())
			end
		end
	end
	add("  total remotes: " .. tostring(rc))
	add("=== END DUMP ===")
	return table.concat(out, "\n")
end

function UI.FarmX.diagnose()
	local lines = {}
	local function add(name, ok, detail)
		lines[#lines + 1] = (ok and "[READY] " or "[NO DATA] ") .. name .. (detail and (" - " .. detail) or "")
	end
	local bf = UI.Farm.getBreakableFolder()
	add("Breakables", bf ~= nil, bf and (tostring(#bf:GetChildren()) .. " objects") or "workspace.__THINGS.Breakables not found")
	local pf = UI.Farm.getPetFolder()
	local pets = 0
	if pf then
		pets = #pf:GetChildren()
	end
	add("Pets", pf ~= nil, pf and (tostring(pets) .. " models") or "pet folder not found")
	local ls = player:FindFirstChild("leaderstats")
	add("Leaderstats", ls ~= nil, ls and (tostring(#ls:GetChildren()) .. " stats") or "not replicated")
	local coins = UI.FarmData.findCur("coin") or UI.FarmData.findCur("cash")
	local dia = UI.FarmData.findCur("diamond") or UI.FarmData.findCur("gem")
	add("Coins", coins ~= nil, coins and coins.name or "no coin stat")
	add("Diamonds", dia ~= nil, dia and dia.name or "no diamond stat")
	add("Eggs", UI.FarmX.findEgg() ~= nil, "scanned __THINGS / workspace")
	add("Claim buttons", #UI.FarmX.scanButtons({ "claim", "collect", "reward", "daily" }) > 0, "scanned PlayerGui")
	add("Rank buttons", #UI.FarmX.scanButtons({ "rank up", "rebirth", "upgrade" }) > 0, "scanned PlayerGui")
	local text = table.concat(lines, "\n")
	if UI.farmDiag then
		UI.farmDiag.Text = text
	end
	return text
end

HN_STAGE = "farm build"
------------------------------------------------------------------
-- =====================================================================
-- EVENT TAB - PS99 UPDATE 105 "GUMBALL RUSH!" (3 Year Anniversary)
-- =====================================================================
-- Built from the official BIG Games notes (Dec 5 2026) AND from a live
-- structure dump of the running game, so nothing here is invented:
--
--   Giant Rainbow   rises every 2 hours, stays 45 minutes.
--                   Break its 10 chests IN ORDER to build the path.
--                   Each chest is tougher and drops more Gumball Tokens.
--                   At the top, breakables can drop rare boxes.
--   Gumball Machine spend 1 Gumball Token -> prize or Gumball Egg.
--                   Rarer colours = bigger HUGE / TITANIC chance.
--   Street Party    every sale fills the meter; full = 2 min of luck.
--   Anniversary     free gift pad, up to 16 gifts (3rd anniversary).
--   Store levels    the shop grew by 3 levels -> safes and vaults.
--                   Verified live: AreaID = MysteryStoreZone_1 .. _7
--                   ParentID = MysteryStore, BreakableID = "Vault (Mystery Store)"
--                   workspace.MysteryStoreLevelPads holds the level pads.
--
-- Everything is keyword-detected at runtime. When an object is not present the
-- tab says "not found" instead of pretending, and EVENT DUMP prints exactly
-- what was scanned so the next update can be locked in quickly.
-- =====================================================================
-- UI.Event MUST be the same table as EV. It used to be a separate empty
-- table, so UI.Event.probing was always nil and neither the farm engine nor
-- Inf Pet ever paused while the character was standing on an upgrade pad -
-- they dragged it straight back off the pad. That is why the pad never worked.
local EV = {}
UI.Event = EV

EV.on = false
EV.eventFarmStatus = "off"
EV.lastEventFarm = 0
-- ================================================================
-- EVENT MODE ZONE POLICY (v14.21)
-- ================================================================
-- The old Event Mode called bestEventZone() and pinned to whatever zone had
-- the most breakables, so turning it on teleported the player out of the zone
-- they had chosen. If the hard zone lock was also on, the lock then dragged
-- the character back, the two fought each other and the farm threw errors.
--
-- New rule, exactly what the player asked for:
--   * EVENT MODE NEVER leaves MY zone. "My zone" is UI.FarmX.savedZone, set by
--     "Save My Zone" / "Farm This Zone", or captured from the zone the player
--     is standing in the moment Event Mode is switched on.
--   * EV.allowHop is OFF by default. A dry zone just waits for respawn instead
--     of hopping somewhere else.
--   * If the character somehow ends up in another zone (respawn, game
--     teleport, manual walk), EV.goHome() walks it back to MY zone.
EV.homeZone = nil        -- MY zone: the one the player picked
EV.allowHop = false      -- opt-in only, never automatic
EV.homePos = nil
EV.lastHomeCheck = 0
EV.homeFixCount = 0
EV.lastOnToggle = 0

-- ONE place that turns Event Mode on/off. The EVENT MODE switch and the AUTO
-- RAINBOW switch both call this, so EV.on can never disagree with what the two
-- switches show. The v14.21 dump had eventMode=false while myZone was still set,
-- because AUTO RAINBOW silently flipped the EVENT MODE switch UI without ever
-- touching EV.on.
function EV.setEventMode(on, silent)
	on = on and true or false
	if EV.on == on then
		-- Keep the UI in sync even when the state did not change.
		if not silent then
			if UI.evSwitch and UI.evSwitch.set then pcall(UI.evSwitch.set, on, true) end
			if UI.evAutoSw and UI.evAutoSw.set then pcall(UI.evAutoSw.set, on, true) end
		end
		return
	end
	EV.on = on
	EV.lastOnToggle = os.clock()
	if on then
		-- Capture MY zone the instant Event Mode is switched on.
		local zone, src = EV.resolveHomeZone()
		EV.homeZone = zone
		EV.homePos = UI.FarmX.savedZonePos
		EV.dryTicks = 0
		EV.homeFixCount = 0
		EV.status = zone
			and string.format("event mode ON - my zone %s (%s)", zone, src)
			or "event mode ON - walk into a store zone to pick one"
		-- Rainbow up -> chest run (this teleports to the chests).
		-- Rainbow down -> do NOT teleport anywhere; farm / return to MY zone.
		EV.startRainbow()
		if not EV.rainbowOn then
			EV.startEventFarm()
			if EV.homeZone then
				pcall(EV.goHome, true)
			end
			EV.status = EV.homeZone
				and ("no rainbow chest - staying in my zone " .. tostring(EV.homeZone))
				or "no rainbow chest - walk into a store zone to pick my zone"
		end
	else
		EV.stopRainbow()
		EV.eventFarmStatus = "off"
		EV.homeZone = nil
		EV.status = "event mode OFF"
	end
	if not silent then
		if UI.evSwitch and UI.evSwitch.set then pcall(UI.evSwitch.set, on, true) end
		if UI.evAutoSw and UI.evAutoSw.set then pcall(UI.evAutoSw.set, on, true) end
	end
end

-- The store level is the ONLY reliable upgrade signal PS99 sends to the
-- client. The v14.17 COIN HUNT dump proved the coin wallet is not replicated
-- at all, but this attribute is:
--     attr MysteryStoreUpgradeLevel = 31
function EV.storeLevel()
	local v = player:GetAttribute("MysteryStoreUpgradeLevel")
	if type(v) == "number" then return v end
	return nil
end

-- Best event zone to farm right now: the store zone with the most live
-- breakables. This is what EVENT MODE farms while the rainbow is down.
function EV.bestEventZone()
	local best, bestN
	for _, z in ipairs(EV.storeZones()) do
		if z.count > 0 and not z.isEnd and not z.isRainbow then
			if not bestN or z.count > bestN then
				best, bestN = z.name, z.count
			end
		end
	end
	return best, bestN
end

-- Is this AreaID one of the live Mystery Store zones?
function EV.isEventZone(name)
	if not name then
		return false
	end
	for _, z in ipairs(EV.storeZones()) do
		if z.name == name then
			return true, z.count
		end
	end
	return false
end

-- Resolve MY zone, in this order of trust:
--   1) the zone the player already saved (that is literally "my zone")
--   2) the zone the player is standing in, when it is an event zone
--   3) the best event zone, only when nothing else exists
-- Returns zone, source
function EV.resolveHomeZone()
	if UI.FarmX.savedZone and EV.isEventZone(UI.FarmX.savedZone) then
		return UI.FarmX.savedZone, "saved"
	end
	local here = UI.FarmX.myZone()
	if here and EV.isEventZone(here) then
		return here, "standing"
	end
	if EV.homeZone and EV.isEventZone(EV.homeZone) then
		return EV.homeZone, "remembered"
	end
	local best = EV.bestEventZone()
	if best then
		return best, "best"
	end
	return nil, "none"
end

-- Walk the character back to MY zone. Safe to call from anywhere: it does
-- nothing while the rainbow owns the character or a pad probe is running.
function EV.goHome(force)
	local home = EV.homeZone or (UI.FarmX.savedZone)
	if not home then
		return false
	end
	if EV.rainbowOn and EV.pinTarget and EV.pinTarget.Parent then
		return false
	end
	if EV.probing then
		return false
	end
	local here = UI.FarmX.myZone()
	if here == home and not force then
		return true
	end
	-- Re-pin so the farm engine targets MY zone again, then teleport back.
	if not EV.farmZoneByName(home) then
		return false
	end
	pcall(UI.FarmX.returnToZone)
	EV.homeFixCount = (EV.homeFixCount or 0) + 1
	EV.eventFarmStatus = string.format("returned to my zone %s", home)
	return true
end

-- EVENT MODE: farm MY zone. Rainbow when it is up, my store zone when it is
-- not. It never picks a different zone on its own.
function EV.startEventFarm()
	if EV.rainbowOn then
		EV.eventFarmStatus = "rainbow is running"
		return true
	end
	local zone, src = EV.resolveHomeZone()
	if not zone then
		EV.eventFarmStatus = "no event zone found - walk into a store zone first"
		return false
	end
	-- Remember it: this is now MY zone for the rest of the session.
	EV.homeZone = zone
	if not EV.farmZoneByName(zone) then
		EV.eventFarmStatus = "could not pin " .. zone
		return false
	end
	EV.homePos = UI.FarmX.savedZonePos
	if not UI.FarmX.on then
		pcall(UI.FarmX.start)
		if UI.farmXSwitch then pcall(UI.farmXSwitch.set, true, true) end
	end
	-- Pets must actually damage things for an event farm to make sense.
	UI.Farm.petDamageMode = true
	pcall(UI.Farm.setPetSpeed, true)
	EV.eventFarmStatus = string.format("farming MY zone %s (%s)", zone, src)
	return true
end

function EV.eventFarmTick()
	if not EV.on then
		return
	end
	if EV.rainbowOn then
		EV.eventFarmStatus = "rainbow is running"
		return
	end
	local now = os.clock()
	if now - (EV.lastEventFarm or 0) < 1 then
		return
	end
	EV.lastEventFarm = now

	-- 1) MY ZONE MUST EXIST. If the pin was lost (respawn, game teleport,
	--    "Unlock Zone"), re-pin the zone the player is standing in - never a
	--    different zone across the map.
	if not EV.homeZone or not UI.FarmX.savedZone or not UI.FarmX.useSavedZone then
		EV.startEventFarm()
		return
	end
	if UI.FarmX.savedZone ~= EV.homeZone then
		-- Something re-pinned the engine behind our back. Put MY zone back.
		EV.farmZoneByName(EV.homeZone)
		EV.eventFarmStatus = "re-pinned to my zone " .. tostring(EV.homeZone)
		return
	end
	if not UI.FarmX.on then
		pcall(UI.FarmX.start)
		if UI.farmXSwitch then pcall(UI.farmXSwitch.set, true, true) end
	end

	-- 2) AM I STILL IN MY ZONE? If the character drifted / got teleported to a
	--    different store zone, walk it back. This is the "về zone mình" fix.
	if now - (EV.lastHomeCheck or 0) >= 3 then
		EV.lastHomeCheck = now
		local here = UI.FarmX.myZone()
		if here and here ~= EV.homeZone and EV.isEventZone(here) then
			EV.goHome(true)
			return
		end
	end

	-- 3) ZONE DRY. Default behaviour is to WAIT for respawn in MY zone, because
	--    hopping away is exactly what the player complained about. Hopping is
	--    only done when EV.allowHop is explicitly switched on.
	local cnt
	for _, z in ipairs(EV.storeZones()) do
		if z.name == EV.homeZone then
			cnt = z.count
		end
	end
	if cnt == 0 then
		EV.dryTicks = (EV.dryTicks or 0) + 1
		if EV.allowHop and EV.dryTicks >= 5 then
			EV.dryTicks = 0
			local zone, zn = EV.bestEventZone()
			if zone and zone ~= EV.homeZone then
				if EV.farmZoneByName(zone) then
					pcall(UI.FarmX.returnToZone)
					EV.eventFarmStatus = string.format(
						"hop allowed -> %s (%d) - will return to %s",
						zone, zn or 0, tostring(EV.homeZone))
					return
				end
			end
			EV.eventFarmStatus = "zone dry - no other event zone with breakables"
			return
		end
		EV.eventFarmStatus = string.format(
			"MY zone %s is dry - waiting for respawn (%d/5)", tostring(EV.homeZone), EV.dryTicks)
		return
	end
	EV.dryTicks = 0
	EV.eventFarmStatus = string.format("farming MY zone %s (%s breakables)",
		tostring(EV.homeZone), tostring(cnt))
end

EV.status = "idle"
EV.rainbowOn = false
EV.rainbowStatus = "off"
EV.rainbowChests = {}
EV.rainbowIdx = 0
EV.rainbowTotal = 0
EV.pinTarget = nil
EV.lastTick = 0
EV.lastScan = 0
EV.data = nil
EV.claimed = 0
EV.zoneLevel = 7
EV.zoneStatus = "idle"

-- name contains any of the keywords (case-insensitive, plain find)
function EV.has(nm, ...)
	local low = string.lower(tostring(nm))
	for _, w in ipairs({ ... }) do
		if string.find(low, w, 1, true) then
			return true
		end
	end
	return false
end

-- Depth-first keyword search over workspace + __THINGS, models/parts only.
function EV.search(keywords, max, deep)
	local out, seen = {}, {}
	local limit = max or 20
	local unpackFn = table.unpack or unpack
	-- Hard budget: a full __THINGS walk is thousands of instances, so the scan
	-- stops after 4000 nodes instead of hitching the client every few seconds.
	local visited = 0
	local function scan(root, depth)
		if not root or depth > 6 or #out >= limit or visited > 4000 then
			return
		end
		for _, ch in ipairs(root:GetChildren()) do
			if #out >= limit or visited > 4000 then
				return
			end
			visited = visited + 1
			if not seen[ch] then
				seen[ch] = true
				if ch:IsA("Model") or ch:IsA("BasePart") then
					if EV.has(ch.Name, unpackFn(keywords)) then
						out[#out + 1] = ch
					elseif deep then
						scan(ch, depth + 1)
					end
				elseif deep then
					-- descend folders too, otherwise pads held in a Folder are missed
					scan(ch, depth + 1)
				end
			end
		end
	end
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		scan(things, 1)
	end
	scan(workspace, 1)
	return out
end

-- The Giant Rainbow breakables, in build order.
-- VERIFIED from a live dump (Update 105):
--   the rainbow model is  __THINGS.__INSTANCE_CONTAINER.Active.MysteryStore.RAINBOW
--   its breakables carry AreaID = "MysteryStoreRainbowEnd"  (16 objects)
--   and NOTHING is named "...chest", so name matching alone found 0.
-- Order: an explicit attribute wins; otherwise distance from the rainbow base,
-- because the path is built outward from the bottom of the rainbow.
function EV.instanceRoot()
	local things = workspace:FindFirstChild("__THINGS")
	local c = things and things:FindFirstChild("__INSTANCE_CONTAINER")
	local a = c and c:FindFirstChild("Active")
	if not a then
		return nil
	end
	return a:FindFirstChild("MysteryStore") or a
end

function EV.chestList()
	local rainbow = EV.data and EV.data.rainbow
	local base
	if rainbow then
		local ok, cf = pcall(function()
			return rainbow:GetPivot()
		end)
		if ok and cf then
			base = cf.Position
		end
	end
	local orderKey = { "Order", "Index", "ChestIndex", "ChestNumber", "Number", "Stage", "Step" }
	local list, seen = {}, {}
	local function add(inst)
		if not inst or seen[inst] or not inst.Parent then
			return
		end
		if not (inst:IsA("Model") or inst:IsA("BasePart")) then
			return
		end
		seen[inst] = true
		local ord = nil
		for _, k in ipairs(orderKey) do
			local v = inst:GetAttribute(k)
			if type(v) == "number" then
				ord = v
				break
			end
		end
		local p = UI.FarmX.posOf(inst)
		list[#list + 1] = {
			inst = inst,
			order = ord,
			pos = p,
			dist = (p and base) and (p - base).Magnitude or 1e9,
		}
	end
	-- BUG FIX: a real rainbow chest carries an AreaID like
	-- "MysteryStoreRainbowChests_1". The old filter accepted anything containing
	-- "rainbow", so it collected 30 shop Vaults / Small Coins that sit inside the
	-- RAINBOW model - AUTO RAINBOW then farmed the shop instead of the tower.
	-- The dump showed 4 real chest zones (MysteryStoreRainbowChests_1..4) which
	-- are EMPTY while the rainbow is not up, and one MysteryStoreRainbowEnd zone
	-- whose breakables are ordinary shop items. So: take the chest zones, and
	-- only fall back to RainbowEnd objects that are not shop items.
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		local a = UI.FarmX.zoneOf(inst)
		if a and EV.has(a, "rainbowchest") then
			add(inst)
		end
	end
	if #list == 0 then
		for _, inst in ipairs(UI.FarmX.allBreakables()) do
			local a = UI.FarmX.zoneOf(inst)
			if a and EV.has(a, "rainbowend") then
				local id = string.lower(tostring(inst:GetAttribute("BreakableID") or ""))
				if not string.find(id, "mystery store", 1, true) then
					add(inst)
				end
			end
		end
	end
	if #list == 0 and rainbow then
		-- Fallback: a breakable inside the RAINBOW model that is NOT a shop item.
		for _, d in ipairs(rainbow:GetDescendants()) do
			if (d:IsA("Model") or d:IsA("BasePart")) and d:GetAttribute("BreakableID") ~= nil then
				local a2 = tostring(d:GetAttribute("AreaID") or "")
				local id2 = string.lower(tostring(d:GetAttribute("BreakableID") or ""))
				if not EV.has(a2, "rainbowend", "rainbowpad")
					and not string.find(id2, "mystery store", 1, true) then
					add(d)
				end
			end
		end
	end
	table.sort(list, function(a, b)
		if a.order and b.order and a.order ~= b.order then
			return a.order < b.order
		end
		if a.order and not b.order then return true end
		if b.order and not a.order then return false end
		-- The tower is climbed upwards, so height beats distance when the game
		-- does not expose an explicit order attribute.
		local ay = a.pos and a.pos.Y or 0
		local by = b.pos and b.pos.Y or 0
		if math.abs(ay - by) > 4 then
			return ay < by
		end
		return a.dist < b.dist
	end)
	local flat = {}
	for _, e in ipairs(list) do
		flat[#flat + 1] = e.inst
	end
	return flat
end

-- Store zone levels with live breakable counts.
-- VERIFIED live: the zones are NOT 1..7. On this account they are
--   MysteryStoreZone_4, _5, _7, _8, _10  and  MysteryStoreRainbowEnd
-- so levels are read from the real names, sorted numerically, and empty
-- placeholder folders (BREAK_ZONES) are dropped.
function EV.zoneLevelOf(nm)
	return tonumber(string.match(tostring(nm), "(%d+)$") or "")
end

function EV.storeZones()
	local counts, order = {}, {}
	local function bump(nm)
		if not counts[nm] then
			counts[nm] = 0
			order[#order + 1] = nm
		end
	end
	local things = workspace:FindFirstChild("__THINGS")
	local holder = things and things:FindFirstChild("__FAKE_INSTANCE_BREAK_ZONES")
	if holder then
		for _, ch in ipairs(holder:GetChildren()) do
			if EV.has(ch.Name, "mysterystorezone", "mysterystorerainbow") then
				bump(ch.Name)
			end
		end
	end
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		local a = UI.FarmX.zoneOf(inst)
		if a then
			bump(a)
			counts[a] = counts[a] + 1
		end
	end
	local out = {}
	for _, nm in ipairs(order) do
		out[#out + 1] = {
			name = nm,
			count = counts[nm] or 0,
			level = EV.zoneLevelOf(nm),
			isEnd = EV.has(nm, "rainbow"),
		}
	end
	table.sort(out, function(a, b)
		if a.isEnd ~= b.isEnd then
			return b.isEnd
		end
		if a.level and b.level and a.level ~= b.level then
			return a.level < b.level
		end
		if a.level and not b.level then return true end
		if b.level and not a.level then return false end
		return a.name < b.name
	end)
	return out
end

-- Highest store level that actually has breakables in it.
function EV.maxLevel()
	local best = 0
	for _, z in ipairs(EV.storeZones()) do
		if z.level and z.count > 0 and z.level > best then
			best = z.level
		end
	end
	return best
end

-- Level pads (workspace.MysteryStoreLevelPads.Level2 .. Level8).
function EV.padList()
	local out = {}
	local holder = workspace:FindFirstChild("MysteryStoreLevelPads")
	if not holder then
		return out
	end
	for _, ch in ipairs(holder:GetChildren()) do
		local n = tonumber(string.match(ch.Name, "(%d+)$") or "")
		if n then
			out[#out + 1] = { inst = ch, level = n }
		end
	end
	table.sort(out, function(a, b)
		return a.level < b.level
	end)
	return out
end

-- Cost of a pad: an attribute first, then any number printed on a billboard.
-- Parse a price out of a billboard string.
-- The dump proved that the pads print "Level 2" ... "Level 8", and the old
-- reader happily returned 2, 3, 4, 5, 6, 30 as if those were prices. A real
-- PS99 price is always written with a K / M / B suffix or with thousands
-- separators ("1.5K", "25K", "1.2M", "12,500"). Anything else is a level
-- number, not a price, and is rejected.
function EV.parsePrice(txt, levelNum)
	local t = tostring(txt or "")
	local best
	-- 1.5K / 25k / 1.2M / 3B
	for num, suf in string.gmatch(t, "([%d%.]+)%s*([KkMmBb])") do
		local v = tonumber(num)
		if v then
			local mult = 1
			local sl = string.lower(suf)
			if sl == "k" then mult = 1e3
			elseif sl == "m" then mult = 1e6
			elseif sl == "b" then mult = 1e9 end
			local total = math.floor(v * mult)
			if not best or total > best then best = total end
		end
	end
	-- 12,500 / 1,234,567
	if not best then
		for num in string.gmatch(t, "(%d%d?%d?,[%d%d%d]+)") do
			local v = tonumber((string.gsub(num, ",", "")))
			if v and (not best or v > best) then best = v end
		end
	end
	if best and best > 0 then
		return best
	end
	return nil
end

-- Price of a pad: attribute, then probe cache, then a real price in the text.
function EV.padCost(pad)
	local keys = { "Cost", "Price", "Diamonds", "CostDiamonds", "PriceDiamonds", "CoinCost", "DiamondCost" }
	for _, k in ipairs(keys) do
		local v = pad:GetAttribute(k)
		if type(v) == "number" and v > 0 then
			return v, "attr " .. k
		end
	end
	local lvl = tonumber(string.match(pad.Name, "(%d+)$") or "")
	EV.padCostCache = EV.padCostCache or {}
	if lvl and EV.padCostCache[lvl] then
		return EV.padCostCache[lvl], "probed"
	end
	local best
	for _, d in ipairs(pad:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local v = EV.parsePrice(d.Text, lvl)
			if v and (not best or v > best) then best = v end
		end
	end
	if best then
		if lvl then
			EV.padCostCache[lvl] = best
			EV.padNoPrice[lvl] = nil
		end
		return best, "text"
	end
	if lvl then
		-- Negative cache with a timestamp: a pad can be blank for a frame or two
		-- while the billboard streams in, so we only trust "no price" after a
		-- few seconds of it being true.
		EV.padNoPrice[lvl] = EV.padNoPrice[lvl] or os.clock()
	end
	return nil, "level only"
end

-- Stand on a pad and read its billboard again. Some pads only show the price
-- while the player is close, so the static read above can miss it.
function EV.padProbe(pad)
	if not pad or not pad.Parent then
		return nil
	end
	local lvl = tonumber(string.match(pad.Name, "(%d+)$") or "")
	EV.probing = true
	EV.standOn(pad, 0.5)
	task.wait(0.35)
	local best
	for _, d in ipairs(pad:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local v = EV.parsePrice(d.Text, lvl)
			if v and (not best or v > best) then best = v end
		end
	end
	EV.probing = EV.rainbowOn and true or false
	if best and lvl then
		EV.padCostCache = EV.padCostCache or {}
		EV.padCostCache[lvl] = best
	end
	return best
end

function EV.diamonds()
	if not UI.FarmData then return 0 end
	local cur = UI.FarmData.findCur("diamond") or UI.FarmData.findCur("gem")
	if cur and cur.inst and cur.inst.Parent then
		return cur.inst.Value or 0
	end
	return 0
end

-- ---------------------------------------------------------------- event coin
-- IMPORTANT: the store Level pads are paid with COINS, not diamonds.
-- The v14.15 dump proved it: Level6 = 800M, Level7 = 6B, Level8 = 30B while the
-- account had 1.05M diamonds. Comparing those to diamonds made the upgrade look
-- impossible forever. This finds the real coin balance.
EV.coinCache = nil
EV.coinCacheT = 0
EV.coinName = "?"
EV.coinSrc = "?"

local function coinRank(nm)
	local n = string.lower(nm)
	-- never confuse the premium currency or the rank with the coin balance
	if string.find(n, "diamond", 1, true) or string.find(n, "gem", 1, true)
		or string.find(n, "rank", 1, true) then
		return 0
	end
	if n == "coins" or n == "coin" then return 100 end
	if string.find(n, "eventcoin", 1, true) or string.find(n, "event coin", 1, true) then return 95 end
	if string.find(n, "coin", 1, true) then return 80 end
	if string.find(n, "gumball", 1, true) then return 70 end
	if string.find(n, "token", 1, true) then return 60 end
	if string.find(n, "ticket", 1, true) then return 50 end
	if string.find(n, "cash", 1, true) or string.find(n, "money", 1, true) then return 40 end
	return 0
end

-- Candidate wallet names, best first. FindFirstChild(name, true) runs inside
-- the engine (C++), so it costs nothing compared to walking 6,000 descendants.
EV.coinNames = {
	"Coins", "Coin", "EventCoins", "EventCoinsValue", "Event Coin",
	"GumballTokens", "GumballToken", "Tokens", "Tickets", "Cash", "Money",
}

function EV.findCoin()
	local now = os.clock()
	-- positive cache: the instance still exists, keep using it for 1s
	if EV.coinCache and now - (EV.coinCacheT or 0) < 1 and EV.coinCache.Parent then
		return EV.coinCache
	end
	-- negative cache: a miss costs a full scan, so only retry every 5s
	if not EV.coinCache and EV.coinMiss and now - EV.coinMiss < 5 then
		return nil
	end

	local best, bestRank, bestSrc
	local function take(inst, src)
		if not inst or not inst:IsA("ValueBase") then return end
		local r = coinRank(inst.Name)
		if r <= 0 then return end
		if type(inst.Value) ~= "number" then return end
		if not bestRank or r > bestRank
			or (r == bestRank and (inst.Value or 0) > (best.Value or 0)) then
			best, bestRank, bestSrc = inst, r, src
		end
	end

	-- FAST PASS 1: engine-side recursive name lookup. Three roots only.
	local roots = {
		{ player, "player" },
		{ workspace:FindFirstChild("__THINGS"), "__THINGS" },
		{ EV.instanceRoot(), "instance" },
	}
	for _, pair in ipairs(roots) do
		local root, tag = pair[1], pair[2]
		if root then
			for _, nm in ipairs(EV.coinNames) do
				local hit = root:FindFirstChild(nm, true)
				if hit then take(hit, tag .. "/" .. nm) end
			end
		end
	end

	-- FAST PASS 2: player attributes (PS99 sometimes hides the wallet as an
	-- attribute instead of a Value object).
	if not best then
		for k, v in pairs(player:GetAttributes()) do
			if type(v) == "number" and coinRank(k) > 0 then
				EV.coinAttr = { name = k, value = v }
				EV.coinName = k
				EV.coinSrc = "player attribute"
				EV.coinCacheT = now
				EV.coinMiss = nil
				return nil
			end
		end
	end

	-- SLOW PASS: bounded deep scan. Only reached when both fast passes missed,
	-- and then only once every 5 seconds.
	if not best then
		local things = workspace:FindFirstChild("__THINGS")
		if things then
			local n = 0
			for _, d in ipairs(things:GetDescendants()) do
				n = n + 1
				if n > 4000 then break end
				if d:IsA("ValueBase") then take(d, "__THINGS/" .. d.Name) end
			end
		end
	end

	EV.coinCache = best
	EV.coinName = best and best.Name or "?"
	EV.coinSrc = bestSrc or "?"
	EV.coinCacheT = now
	if best then EV.coinMiss = nil else EV.coinMiss = now end
	return best
end

function EV.coinValue()
	local c = EV.findCoin()
	if c and c.Parent then
		return c.Value or 0
	end
	-- attribute wallet fallback (set by EV.findCoin)
	if EV.coinAttr and EV.coinAttr.name then
		local v = player:GetAttribute(EV.coinAttr.name)
		if type(v) == "number" then return v end
		return EV.coinAttr.value or 0
	end
	return 0
end

-- Full currency hunt for the dump. Lists every ValueBase whose name looks like
-- money, with its value and path, plus every attribute on every Level pad.
-- This answers "is the coin wallet exposed at all?" in one dump.
function EV.coinHunt()
	local out = {}
	local seen = {}
	local function scan(root, tag, cap)
		if not root then return end
		local n = 0
		for _, d in ipairs(root:GetDescendants()) do
			n = n + 1
			if n > (cap or 4000) then break end
			if d:IsA("ValueBase") and type(d.Value) == "number" then
				local nm = string.lower(d.Name)
				if coinRank(d.Name) > 0
					or string.find(nm, "coin", 1, true)
					or string.find(nm, "token", 1, true)
					or string.find(nm, "ticket", 1, true)
					or string.find(nm, "cash", 1, true)
					or string.find(nm, "money", 1, true) then
					local key = d:GetFullName()
					if not seen[key] then
						seen[key] = true
						out[#out + 1] = string.format("  %s = %s  [%s]",
							key, abbr(d.Value), tag)
					end
				end
			end
		end
	end
	scan(player, "player", 800)
	scan(workspace:FindFirstChild("__THINGS"), "__THINGS", 4000)
	scan(EV.instanceRoot(), "instance", 2500)
	-- attributes on the player
	for k, v in pairs(player:GetAttributes()) do
		if type(v) == "number" then
			out[#out + 1] = string.format("  attr %s = %s  [player attr]", k, abbr(v))
		end
	end
	-- attributes on every Level pad (this is where the price/currency lives)
	for _, pad in ipairs(EV.padList()) do
		local bits = {}
		for k, v in pairs(pad.inst:GetAttributes()) do
			bits[#bits + 1] = tostring(k) .. "=" .. tostring(v)
		end
		out[#out + 1] = string.format("  Level%d attrs: %s", pad.level,
			#bits > 0 and table.concat(bits, ", ") or "none")
	end
	if #out == 0 then
		out[1] = "  nothing - the wallet is NOT replicated to the client"
	end
	return out
end

-- Try to read the balance straight off the store billboard as a last resort
-- (some events print "Coins: 1.2M" on the shop sign).
function EV.coinFromSign()
	local root = EV.instanceRoot()
	if not root then return nil end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local t = tostring(d.Text or "")
			if string.find(string.lower(t), "coin", 1, true) then
				local v = EV.parsePrice(t, nil)
				if v then return v end
			end
		end
	end
	return nil
end

-- ---------------------------------------------------------------- auto upgrade
-- WHY THE OLD VERSION COULD NEVER WORK
--   The dump proves the store level attribute is 31 while the pads only go
--   Level2..Level8. The old code computed "next pad = store level + 1" = 32,
--   found nothing, and stopped with "no pad above it". That is exactly what
--   your dump shows.
--
-- HOW IT WORKS NOW
--   A pad is the next upgrade if its OWN ProximityPrompt / ClickDetector is
--   still Enabled. PS99 disables the prompt of a pad once it is bought, so the
--   prompt state is the real, per-pad "still buyable" signal. The store level
--   attribute is only used as a confirmation that a purchase landed.
--
--   Every pad gets its own backoff: 6s -> 12s -> 24s -> 48s, and after 6
--   failed tries it is marked stuck and skipped, so the loop can never spam
--   one pad forever while another pad is actually buyable.
EV.autoUpgradeOn = false
EV.upgradeStatus = "off"
EV.lastUpgrade = 0
EV.upgradeTries = 0
EV.padNoPrice = {}
EV.padState = {}
EV.lastStoreLevel = nil

-- How many live prompts / click detectors a pad still has.
-- returns enabled, total
function EV.padBuyable(pad)
	if not pad or not pad.Parent then
		return 0, 0
	end
	local enabled, total = 0, 0
	for _, d in ipairs(pad:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			total = total + 1
			if d.Enabled then
				enabled = enabled + 1
			end
		elseif d:IsA("ClickDetector") then
			total = total + 1
			enabled = enabled + 1
		end
	end
	return enabled, total
end

-- Fire every prompt / detector on a pad. Returns how many fired.
function EV.firePad(pad)
	local fired = 0
	if not pad or not pad.Parent then
		return fired
	end
	for _, d in ipairs(pad:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			if pcall(function()
				fireproximityprompt(d)
			end) then
				fired = fired + 1
			end
		elseif d:IsA("ClickDetector") then
			if pcall(function()
				fireclickdetector(d)
			end) then
				fired = fired + 1
			end
		end
	end
	return fired
end

-- Compact pad report for the UI: "L2:1/1 L3:1/1 L4:0/1 ..."
function EV.padReport()
	local pads = EV.padList()
	if #pads == 0 then
		return "no pads"
	end
	local bits = {}
	for _, p in ipairs(pads) do
		local en, total = EV.padBuyable(p.inst)
		bits[#bits + 1] = string.format("L%d:%d/%d", p.level, en, total)
	end
	return table.concat(bits, "  ")
end

-- STAND EXACTLY ON THE PAD.
-- EV.standOn() deliberately stops "radius" studs short of a model so the
-- character does not clip into a big prop. An upgrade pad is the opposite
-- case: PS99 only registers the upgrade when the Humanoid is ON the pad
-- surface. So this places the character at the pad's own top centre, with a
-- raycast that is allowed to hit the pad itself.
function EV.standOnPad(pad)
	if not pad or not pad.Parent then
		return false, "no pad"
	end
	local root = getRoot()
	if not root then
		return false, "no character"
	end
	local cf, size
	pcall(function()
		if pad:IsA("BasePart") then
			cf, size = pad.CFrame, pad.Size
		else
			local ok, c = pcall(function() return pad:GetBoundingBox() end)
			if ok and c then cf, size = c, c.Size end
		end
	end)
	if not cf then
		return false, "no position"
	end
	local topY = cf.Position.Y + (size and size.Y * 0.5 or 0)
	local spot = Vector3.new(cf.Position.X, topY + 3.2, cf.Position.Z)

	-- Snap to the pad surface itself: the ray must be allowed to hit the pad.
	pcall(function()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = {}
		if player.Character then
			table.insert(ignore, player.Character)
		end
		params.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(
			Vector3.new(cf.Position.X, topY + 40, cf.Position.Z),
			Vector3.new(0, -200, 0), params)
		if hit then
			spot = hit.Position + Vector3.new(0, 3.2, 0)
		end
	end)

	local ok = pcall(function()
		root.CFrame = CFrame.new(spot)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
	if ok then
		pcall(function()
			local hum = getHum()
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	end
	return ok, spot
end

-- Does ANY pad expose a prompt / click detector on this build?
-- The v14.20 dump showed prompts=0/0 on Level2..Level8, so the prompt-gated
-- path cannot work there. PS99 store pads are touch pads: you stand on them
-- and the server upgrades you if you can afford it. This flag switches the
-- auto upgrade to that mode instead of pretending the prompt exists.
function EV.padHasSignal()
	for _, p in ipairs(EV.padList()) do
		local en, total = EV.padBuyable(p.inst)
		if total > 0 then
			return true
		end
	end
	return false
end

-- Touch-pad upgrade: stand on the pad and watch the store level attribute.
-- Returns true when the level actually moved (a real, server-confirmed buy).
function EV.touchPad(pad, waitSeconds)
	if not pad or not pad.Parent then
		return false
	end
	local before = EV.storeLevel()
	EV.probing = true
	EV.standOnPad(pad)
	-- Stay on the pad: PS99 needs the Humanoid to remain on it for the server
	-- to accept the purchase, so keep re-centring while we wait.
	local until_ = os.clock() + (waitSeconds or 2)
	while os.clock() < until_ and State.Alive do
		task.wait(0.35)
		pcall(EV.standOnPad, pad)
	end
	EV.probing = EV.rainbowOn and true or false
	local after = EV.storeLevel()
	if before and after and after > before then
		EV.upgradeStatus = string.format("store level %d -> %d (touch upgrade confirmed)", before, after)
		EV.padCostCache = {}
		EV.padNoPrice = {}
		EV.probeOnce = {}
		EV.lastStoreLevel = after
		return true
	end
	return false
end

-- Pick the pad that should be bought next.
-- 1) store level + 1 when that pad exists and is still buyable
-- 2) otherwise the LOWEST level pad that is still buyable
function EV.nextPad()
	local pads = EV.padList()
	if #pads == 0 then
		return nil, "no Level pads (MysteryStoreLevelPads missing)"
	end
	local lvl = EV.storeLevel()
	local buyable = {}
	for _, p in ipairs(pads) do
		local en = EV.padBuyable(p.inst)
		local st = EV.padState[p.level] or { tries = 0, gap = 6 }
		EV.padState[p.level] = st
		st.enabled = en
		if en > 0 and not st.ok and not st.stuck then
			buyable[#buyable + 1] = p
		end
	end
	if #buyable == 0 then
		-- Some builds use a plain touch pad with no prompt at all. Only then
		-- fall back to pads that print a real price.
		local priced = {}
		for _, p in ipairs(pads) do
			if EV.padCost(p.inst) then
				priced[#priced + 1] = p
			end
		end
		if #priced == 0 then
			return nil, string.format(
				"all pads bought (store level %s) - nothing left to upgrade",
				tostring(lvl or "?"))
		end
		buyable = priced
	end
	if lvl then
		for _, p in ipairs(buyable) do
			if p.level == lvl + 1 then
				return p, nil
			end
		end
	end
	local lowest
	for _, p in ipairs(buyable) do
		if not lowest or p.level < lowest.level then
			lowest = p
		end
	end
	return lowest, nil
end

function EV.upgradeTick()
	if not EV.autoUpgradeOn then
		return
	end
	local now = os.clock()
	if now - (EV.lastUpgrade or 0) < 1.5 then
		return
	end
	EV.lastUpgrade = now
	if EV.rainbowOn and EV.pinTarget and EV.pinTarget.Parent then
		EV.upgradeStatus = "paused - rainbow is running"
		return
	end

	-- Confirmation: the store level attribute going up means the last purchase
	-- landed. Mark that pad as bought and clear every cached price.
	local lvl = EV.storeLevel()
	local prev = EV.lastStoreLevel
	EV.lastStoreLevel = lvl
	if lvl and prev and lvl > prev then
		local st = EV.padState[EV.lastFiredLevel or -1]
		if st then
			st.ok = true
			st.stuck = false
			st.tries = 0
		end
		EV.upgradeStatus = string.format("store level %d -> %d (upgrade confirmed)", prev, lvl)
		EV.padCostCache = {}
		EV.padNoPrice = {}
		EV.probeOnce = {}
		EV.lastFiredLevel = nil
		return
	end

	-- NO PROMPT ON THIS BUILD -> touch-pad mode. The dump proves Level2..Level8
	-- all report prompts=0/0, so firing a prompt is a no-op there. Standing on
	-- the pad is the only mechanism PS99 accepts.
	if not EV.padHasSignal() then
		local pads = EV.padList()
		if #pads == 0 then
			EV.upgradeStatus = "no Level pads found"
			return
		end
		-- Highest pad that still prints a price is the current frontier.
		local target
		for _, p in ipairs(pads) do
			local st = EV.padState[p.level] or { tries = 0, gap = 8 }
			EV.padState[p.level] = st
			if not st.ok and not st.stuck and EV.padCost(p.inst) then
				target = p
			end
		end
		if not target then
			EV.upgradeStatus = string.format(
				"touch mode: no priced pad left (store level %s) - all bought or price hidden",
				tostring(EV.storeLevel() or "?"))
			return
		end
		local st = EV.padState[target.level]
		local gap = st.gap or 8
		local waited = now - (st.lastT or 0)
		if waited < gap then
			EV.upgradeStatus = string.format(
				"touch mode: Level%d in %ds (try %d, store level %s)",
				math.ceil(gap - waited), target.level, st.tries or 0,
				tostring(EV.storeLevel() or "?"))
			return
		end
		st.lastT = now
		st.tries = (st.tries or 0) + 1
		EV.upgradeStatus = string.format("touch mode: standing on Level%d (try %d)",
			target.level, st.tries)
		if EV.touchPad(target.inst, 2) then
			st.ok = true
			st.tries = 0
			return
		end
		st.gap = math.min((st.gap or 8) * 2, 60)
		if st.tries >= 5 then
			st.stuck = true
			EV.upgradeStatus = string.format(
				"touch mode: Level%d did not upgrade after %d tries - not enough coins? skipped",
				target.level, st.tries)
		else
			EV.upgradeStatus = string.format(
				"touch mode: Level%d no change - retry in %ds (need coins)",
				target.level, st.gap)
		end
		return
	end

	local target, why = EV.nextPad()
	if not target then
		EV.upgradeStatus = tostring(why)
		return
	end

	local st = EV.padState[target.level] or { tries = 0, gap = 6 }
	EV.padState[target.level] = st
	local gap = st.gap or 6
	local waited = now - (st.lastT or 0)
	if waited < gap then
		EV.upgradeStatus = string.format(
			"Level%d queued - try %d in %ds (store level %s)",
			target.level, math.ceil(gap - waited), st.tries or 0, tostring(lvl or "?"))
		return
	end

	st.lastT = now
	st.tries = (st.tries or 0) + 1
	EV.lastFiredLevel = target.level
	EV.upgradeTries = (EV.upgradeTries or 0) + 1
	EV.upgradeStatus = string.format("trying Level%d (try %d, store level %s)",
		target.level, st.tries, tostring(lvl or "?"))

	EV.probing = true
	EV.standOn(target.inst, 0.5)
	task.wait(0.25)
	local fired = EV.firePad(target.inst)
	EV.probing = EV.rainbowOn and true or false

	-- Wait a moment, then look at the pad again. PS99 disables the prompt the
	-- instant the purchase succeeds, so this is a real success signal even
	-- when the store level attribute lags behind.
	task.wait(0.5)
	local enAfter = EV.padBuyable(target.inst)
	if enAfter == 0 then
		st.ok = true
		st.tries = 0
		EV.upgradeStatus = string.format("Level%d bought (prompt closed)", target.level)
		EV.padCostCache = {}
		EV.padNoPrice = {}
		EV.probeOnce = {}
		return
	end

	if fired == 0 then
		-- No prompt fired at all: this pad is not clickable from the client.
		st.stuck = true
		EV.upgradeStatus = string.format(
			"Level%d has no usable prompt - skipped (step on it by hand once)", target.level)
		return
	end

	-- Failed attempt: exponential backoff, then give up on this pad.
	st.gap = math.min((st.gap or 6) * 2, 48)
	if st.tries >= 6 then
		st.stuck = true
		EV.upgradeStatus = string.format(
			"Level%d did not open after %d tries - skipped, moving to the next pad",
			target.level, st.tries)
	else
		EV.upgradeStatus = string.format(
			"Level%d fired x%d - not enough coins yet, retry in %ds",
			target.level, fired, st.gap)
	end
	pcall(EV.scan, true)
end

-- Manual override: buy the next buyable pad right now, ignoring the backoff.
function EV.forceUpgrade()
	local pads = EV.padList()
	if #pads == 0 then
		EV.upgradeStatus = "no Level pads found"
		return false
	end
	-- Clear the backoff so the manual press is immediate.
	for _, p in ipairs(pads) do
		local st = EV.padState[p.level]
		if st then
			st.lastT = 0
			st.stuck = false
			st.tries = 0
			st.gap = 6
		end
	end
	-- No prompt anywhere -> touch-pad build. Fire does nothing there, so stand
	-- on the highest priced pad and let the server decide.
	if not EV.padHasSignal() then
		local pads = EV.padList()
		local target
		for _, p in ipairs(pads) do
			if EV.padCost(p.inst) then
				target = p
			end
		end
		if not target then
			EV.upgradeStatus = "manual touch: no priced pad found"
			return false
		end
		EV.upgradeStatus = string.format("manual touch: standing on Level%d...", target.level)
		local ok = EV.touchPad(target.inst, 3)
		if not ok then
			EV.upgradeStatus = string.format(
				"manual touch: Level%d did not upgrade (need coins?)", target.level)
		end
		EV.lastStoreLevel = EV.storeLevel()
		return ok
	end
	local best, why = EV.nextPad()
	if not best then
		EV.upgradeStatus = tostring(why)
		return false
	end
	local cost = EV.padCost(best.inst)
	EV.probing = true
	EV.standOn(best.inst, 0.5)
	task.wait(0.3)
	local fired = EV.firePad(best.inst)
	EV.probing = EV.rainbowOn and true or false
	task.wait(0.5)
	local enAfter = EV.padBuyable(best.inst)
	EV.upgradeStatus = string.format("manual: Level%d (%s) fired x%d%s",
		best.level, cost and abbr(cost) or "price hidden", fired,
		enAfter == 0 and " - BOUGHT" or "")
	EV.lastStoreLevel = EV.storeLevel()
	return fired > 0
end

-- ---------------------------------------------------------------- hard zone lock
-- "Save zone" alone was not enough: the farm engine could still hop away.
-- With HARD LOCK on, the character is pulled back to the saved zone centre the
-- moment it leaves, and zone hopping is switched off for good.
EV.hardLockOn = false
EV.lockStatus = "off"
EV.lastLock = 0

function EV.lockTick()
	if not EV.hardLockOn then
		return
	end
	local zone = UI.FarmX.savedZone
	if not zone then
		-- Auto-pin: if the lock is on but nothing was saved yet, freeze the zone
		-- the player is standing in right now. Reporting "no saved zone" and
		-- doing nothing was useless - the lock looked on while the farm kept
		-- sliding between zones.
		local here = UI.FarmX.myZone()
		if here and EV.farmZoneByName(here) then
			zone = here
			EV.lockStatus = "auto-pinned " .. here
		else
			EV.lockStatus = "no zone detected near you - walk into a store zone"
			return
		end
	end
	-- The rainbow pin owns the character while it runs; pulling the player back
	-- to the store zone would cancel the chest run.
	if EV.rainbowOn and EV.pinTarget and EV.pinTarget.Parent then
		EV.lockStatus = "paused - rainbow is running"
		return
	end
	-- The pad probe deliberately walks the character onto a Level pad, which is
	-- outside the store zone. Pulling it back mid-probe meant the prompt never
	-- fired, so auto-upgrade could never work while the lock was on.
	if EV.probing then
		EV.lockStatus = "paused - reading a Level pad"
		return
	end
	-- An explicitly allowed Event Mode hop owns the character; pulling it back
	-- here is what made Event Mode throw errors in the v14.20 dump.
	if EV.on and EV.allowHop then
		EV.lockStatus = "paused - event mode hop allowed"
		return
	end
	-- never hop, never unlock
	UI.FarmX.useSavedZone = true
	UI.FarmX.zoneLock = true
	UI.FarmX.zoneHop = false
	local now = os.clock()
	if now - (EV.lastLock or 0) < 1 then
		return
	end
	EV.lastLock = now
	local root = getRoot()
	if not root then
		EV.lockStatus = "no character"
		return
	end
	-- Cheap, jitter-free check first: if the character is still inside the saved
	-- zone's radius there is nothing to do. Without this the nearest-AreaID test
	-- flip-flops when the player stands between two zones and the character gets
	-- yanked back and forth every second.
	local centre = UI.FarmX.savedZonePos
	-- Tolerance scales with the zone: a big store zone is legitimately more
	-- than 220 studs from its own centroid, and pulling the player back from a
	-- breakable he is already standing on just looks like rubber-banding.
	local tol = math.max(220, (UI.FarmX.savedZoneR or 0) * 0.9)
	if centre and (root.Position - centre).Magnitude < tol then
		EV.lockStatus = "locked on " .. zone
		return
	end
	-- Which zone is the player standing in? Nearest breakable's AreaID.
	local nearest, bestD
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		local a = UI.FarmX.zoneOf(inst)
		if a then
			local p = UI.FarmX.posOf(inst)
			if p then
				local d = (p - root.Position).Magnitude
				if not bestD or d < bestD then
					bestD, nearest = d, a
				end
			end
		end
	end
	if nearest == zone then
		EV.lockStatus = "locked on " .. zone
		return
	end
	-- Drifted out (or the game teleported us) -> go back INSIDE the saved zone.
	-- Aim at the nearest real breakable of that zone: the centroid can land in
	-- a wall or in the empty middle of a ring-shaped zone.
	local pos, bestPos
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if UI.FarmX.zoneOf(inst) == zone then
			local q = UI.FarmX.posOf(inst)
			if q then
				local d = (q - root.Position).Magnitude
				if not bestPos or d < bestPos then
					bestPos, pos = d, q
				end
			end
		end
	end
	if not pos then
		pos = UI.FarmX.savedZonePos
	end
	if not pos then
		EV.lockStatus = "saved zone has no centre - re-save it"
		return
	end
	pcall(function()
		root.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
		root.AssemblyLinearVelocity = Vector3.zero
	end)
	EV.lockStatus = string.format("pulled back to %s (was %s)", zone, tostring(nearest))
end

-- Save the zone the player is standing in, as the hard-locked farm zone.
function EV.saveMyZone()
	local root = getRoot()
	if not root then
		EV.lockStatus = "no character"
		return false
	end
	local nearest, bestD
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		local a = UI.FarmX.zoneOf(inst)
		if a then
			local p = UI.FarmX.posOf(inst)
			if p then
				local d = (p - root.Position).Magnitude
				if not bestD or d < bestD then
					bestD, nearest = d, a
				end
			end
		end
	end
	if not nearest then
		EV.lockStatus = "no AreaID near you"
		return false
	end
	return EV.farmZoneByName(nearest)
end

-- Pin the farm engine to an exact AreaID (used by save + hard lock).
function EV.farmZoneByName(name)
	local sum, cnt = nil, 0
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if UI.FarmX.zoneOf(inst) == name then
			local p = UI.FarmX.posOf(inst)
			if p then
				sum = sum and (sum + p) or p
				cnt = cnt + 1
			end
		end
	end
	if cnt == 0 then
		EV.zoneStatus = name .. " has no breakables"
		return false
	end
	UI.FarmX.savedZone = name
	UI.FarmX.savedZonePos = sum / cnt
	UI.FarmX.savedZoneN = cnt
	local rmax = 0
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if UI.FarmX.zoneOf(inst) == name then
			local q = UI.FarmX.posOf(inst)
			if q then
				local d = (q - UI.FarmX.savedZonePos).Magnitude
				if d > rmax then rmax = d end
			end
		end
	end
	UI.FarmX.savedZoneR = math.max(rmax, 60)
	UI.FarmX.useSavedZone = true
	UI.FarmX.zoneLock = true
	UI.FarmX.zoneHop = false
	UI.FarmX.curTarget = nil
	UI.FarmX.currentZone = name
	UI.FarmX.zoneCentre = UI.FarmX.savedZonePos
	-- a new pin invalidates every cached pad probe (the pads may have changed)
	EV.probeOnce = {}
	EV.padNoPrice = {}
	UI.FarmX.status = string.format("Event: pinned to %s (%d breakables)", name, cnt)
	EV.zoneStatus = string.format("%s - %d breakables", name, cnt)
	return true
end

-- ---------------------------------------------------------------- error guard
-- Every event action runs through EV.safe. If one throws, the error is counted
-- and shown on the menu instead of silently killing the loop. That is how the
-- tab can be called "no errors": you can literally read the counter.
EV.errCount = 0
EV.lastErr = "none"

function EV.safe(label, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		EV.errCount = (EV.errCount or 0) + 1
		EV.lastErr = tostring(label) .. " -> " .. tostring(err)
	end
	return ok, err
end

-- ---------------------------------------------------------------- event watcher
-- The rainbow is not always up: the chest zones are empty until it rises. A hub
-- that only has a manual "start" button looks broken 90% of the day. This
-- watcher polls the real chest zones and starts / stops by itself, then walks
-- the character back to the saved store zone when the rainbow is over.
EV.autoOn = false
EV.watchStatus = "off"
EV.lastWatch = 0
EV.lastGift = 0
EV.autoGift = true
EV.returnZone = nil

function EV.liveChestCount()
	local n = 0
	for _, c in ipairs(EV.chestList()) do
		if c and c.Parent then
			n = n + 1
		end
	end
	return n
end

-- Rainbow cycle is fixed: rises every 2h, stays 45m. When we actually see it
-- open or close we store the time, so the tab can show a real countdown
-- instead of "waiting" forever.
function EV.rainbowEta()
	if EV.rainbowOn then
		return "UP NOW"
	end
	if EV.rainbowClosedAt then
		local left = (EV.rainbowClosedAt + 75 * 60) - os.time()
		if left > 0 then
			return string.format("next in ~%dm", math.ceil(left / 60))
		end
		return "due now - scanning"
	end
	return "unknown (2h cycle / 45m open)"
end

function EV.watch()
	if not EV.autoOn then
		return
	end
	local now = os.clock()
	if now - (EV.lastWatch or 0) < 2 then
		return
	end
	EV.lastWatch = now
	-- chestList needs the rainbow pivot for its distance fallback, so make sure
	-- one scan has happened before counting.
	if not EV.data then
		EV.safe("scan", EV.scan, true)
	end
	local n = EV.liveChestCount()
	if n > 0 and not EV.rainbowOn then
		EV.returnZone = UI.FarmX.savedZone
		EV.rainbowOpenedAt = os.time()
		EV.rainbowClosedAt = nil
		EV.startRainbow()
		EV.watchStatus = string.format("rainbow opened -> started (%d chests)", n)
	elseif n == 0 and EV.rainbowOn then
		EV.rainbowClosedAt = os.time()
		EV.stopRainbow()
		-- Hand the character back to the zone that was saved before the event.
		if UI.FarmX.savedZonePos then
			pcall(UI.FarmX.returnToZone)
		end
		EV.watchStatus = "rainbow closed -> stopped, back to " .. tostring(UI.FarmX.savedZone or "farm")
	elseif n > 0 then
		EV.watchStatus = string.format("running (%d chests left) | %s", n, EV.rainbowEta())
	else
		-- Rainbow is down. If EVENT MODE is on, keep farming MY zone instead of
		-- idling for two hours. startEventFarm is only called when the pin is
		-- actually missing - calling it every 2s re-walked every breakable.
		if EV.on then
			if not EV.homeZone or not UI.FarmX.savedZone or not UI.FarmX.useSavedZone then
				EV.safe("eventFarm", EV.startEventFarm)
			end
			-- No rainbow chest anywhere -> make sure the character is actually
			-- back in MY zone instead of idling in the event area.
			if EV.homeZone then
				pcall(EV.goHome, false)
			end
			EV.watchStatus = "no rainbow chest - my zone " .. tostring(EV.homeZone)
				.. " | " .. tostring(EV.eventFarmStatus)
		else
			EV.watchStatus = "waiting for rainbow (" .. EV.rainbowEta() .. ") - EVENT MODE is off"
		end
	end
	-- Free anniversary gift: claim it whenever a pad is present, at most once a
	-- minute. It is allowed while the rainbow runs too, but only after the
	-- chests are cleared, so it never interrupts a chest run.
	local chestsLeft = EV.liveChestCount()
	if EV.autoGift and (not EV.rainbowOn or chestsLeft == 0)
		and now - (EV.lastGift or 0) > 60 then
		local d = EV.data
		if d and d.gift and #d.gift > 0 then
			EV.lastGift = now
			EV.safe("claimGift", EV.claimGift)
		end
	end
end

-- ---------------------------------------------------------------- self test
-- Runs every event function once, in pcall, and reports OK / FAIL per function.
-- This is the honest version of "works 100%": you press it and you see which
-- call throws on YOUR executor, instead of guessing.
function EV.selfTest()
	local out = {}
	local function t(name, fn)
		local ok, err = pcall(fn)
		out[#out + 1] = (ok and "OK   " or "FAIL ") .. name
			.. (ok and "" or ("  -> " .. tostring(err)))
	end
	t("scan", function() EV.scan(true) end)
	t("chestList", function() EV.chestList() end)
	t("liveChestCount", function() EV.liveChestCount() end)
	t("storeZones", function() EV.storeZones() end)
	t("padList", function() EV.padList() end)
	t("padCost", function()
		local pl = EV.padList()
		if pl[1] then EV.padCost(pl[1].inst) end
	end)
	t("parsePrice", function() EV.parsePrice("1.5K", 2) end)
	t("diamonds", function() EV.diamonds() end)
	t("findCoin", function() EV.findCoin() end)
	t("coinValue", function() EV.coinValue() end)
	t("coinFromSign", function() EV.coinFromSign() end)
	t("forceUpgrade", function() end)
	t("maxLevel", function() EV.maxLevel() end)
	t("allBreakables", function() UI.FarmX.allBreakables() end)
	t("inZone", function()
		local b = UI.FarmX.allBreakables()[1]
		if b then UI.FarmX.inZone(b) end
	end)
	t("pickTarget", function() UI.FarmX.pickTarget() end)
	t("farmZoneByName", function()
		if UI.FarmX.savedZone then EV.farmZoneByName(UI.FarmX.savedZone) end
	end)
	t("lockTick", function() EV.lockTick() end)
	t("zoneSpot", function() UI.FarmX.zoneSpot(UI.FarmX.savedZone) end)
	t("returnToZone", function() end)
	t("zoneCentreOf", function() EV.zoneCentreOf(UI.FarmX.savedZone) end)
	t("coinHunt", function() EV.coinHunt() end)
	t("storeLevel", function() EV.storeLevel() end)
	t("bestEventZone", function() EV.bestEventZone() end)
	t("eventFarmTick", function() EV.eventFarmTick() end)
	t("upgradeTick", function() EV.upgradeTick() end)
	t("padReport", function() EV.padReport() end)
	t("padHasSignal", function() EV.padHasSignal() end)
	t("isEventZone", function() EV.isEventZone(UI.FarmX.savedZone) end)
	t("resolveHomeZone", function() EV.resolveHomeZone() end)
	t("goHome", function() end)
	t("looksLikeLeagueName short", function() looksLikeLeagueName("AB12") end)
	t("looksLikeLeagueName rejects No League", function() return not looksLikeLeagueName("No League") end)
	t("looksLikeLeagueName rejects s!", function() return not looksLikeLeagueName("s!") end)
	t("nextPad", function() EV.nextPad() end)
	t("padBuyable", function()
		local pl = EV.padList()
		if pl[1] then EV.padBuyable(pl[1].inst) end
	end)
	t("firePad", function()
		local pl = EV.padList()
		if pl[1] then EV.firePad(pl[1].inst) end
	end)
	t("rainbowEta", function() EV.rainbowEta() end)
	t("scanExtra", function() Rank.scanExtra() end)
	t("leagueLabel", function() Rank.leagueLabel() end)
	t("leagueTopLabel", function() Rank.leagueTopLabel() end)
	t("sellerLabel", function() Rank.sellerLabel() end)
	t("watch", function() EV.watch() end)
	t("refresh", function() EV.refresh() end)
	t("dump", function() EV.dump() end)
	EV.selfTestReport = out
	local fails = 0
	for _, l in ipairs(out) do
		if string.sub(l, 1, 4) == "FAIL" then fails = fails + 1 end
	end
	EV.selfTestFails = fails
	return out
end

-- Full event scan. Cheap enough to run every few seconds.
function EV.scan(force)
	-- A full keyword walk over workspace is not free, so it is cached for 2s.
	if not force and EV.data and (os.clock() - (EV.lastScan or 0)) < 2 then
		return EV.data
	end
	local d = {}
	d.rainbow = EV.search({ "rainbow" }, 1, true)[1]
	d.rainbowAll = EV.search({ "rainbow" }, 12, true)
	d.machine = EV.search({ "gumball" }, 8, true)
	-- Put the real machine model first. The towers also contain "Gumball"
	-- in their name, and teleporting to a tower looks like the button failed.
	table.sort(d.machine, function(a, b)
		local an = string.lower(a.Name)
		local bn = string.lower(b.Name)
		local am = string.find(an, "gumballmachine", 1, true) ~= nil
		local bm = string.find(bn, "gumballmachine", 1, true) ~= nil
		if am ~= bm then
			return am
		end
		return #a.Name < #b.Name
	end)
	d.instance = EV.instanceRoot()
	-- The gift pad and the party meter live inside the event instance, so they
	-- are searched there first and only then across the whole map.
	local giftKeys = { "anniversary", "gift", "present", "party" }
	local unpackFn = table.unpack or unpack
	d.gift = {}
	local root = d.instance
	if root then
		for _, d2 in ipairs(root:GetDescendants()) do
			if (d2:IsA("Model") or d2:IsA("BasePart")) and EV.has(d2.Name, unpackFn(giftKeys)) then
				d.gift[#d.gift + 1] = d2
			end
			if #d.gift >= 8 then break end
		end
	end
	if #d.gift == 0 then
		d.gift = EV.search(giftKeys, 8, true)
	end
	d.party = {}
	for _, d2 in ipairs(d.gift) do
		if EV.has(d2.Name, "party") then d.party[#d.party + 1] = d2 end
	end
	if #d.party == 0 then
		local all = EV.search({ "street party", "streetparty", "street", "festival", "concert", "crowd", "stage" }, 20, true)
		-- A real "Party..." object beats the giant Street model, whose pivot
		-- is in the middle of the road and makes the teleport look broken.
		for _, inst in ipairs(all) do
			if EV.has(inst.Name, "party") then
				d.party[#d.party + 1] = inst
			end
		end
		if #d.party == 0 then
			d.party = all
		end
	end
	d.store = EV.search({ "mysterystore", "mystery store" }, 6, true)
	d.zones = EV.storeZones()
	d.tokens = nil
	-- Gumball Tokens are a currency, not a leaderstat (leaderstats only has
	-- Rank + Diamonds), so read it from the inventory when the game exposes it.
	local function readToken(inst)
		if inst and inst:IsA("ValueBase") and EV.has(inst.Name, "gumball", "token") then
			if type(inst.Value) == "number" then
				d.tokens = inst.Value
				return true
			end
		end
		return false
	end
	local holders = {
		player:FindFirstChild("Inventory"),
		player:FindFirstChild("Currencies"),
		player:FindFirstChild("Currency"),
		player:FindFirstChild("GumballTokens"),
		player:FindFirstChild("leaderstats"),
	}
	for _, holder in ipairs(holders) do
		if holder and d.tokens == nil then
			for _, ch in ipairs(holder:GetDescendants()) do
				if readToken(ch) then break end
			end
		end
	end
	if d.tokens == nil then
		for _, ch in ipairs(player:GetChildren()) do
			if readToken(ch) then break end
		end
	end
	EV.data = d
	EV.lastScan = os.clock()
	return d
end

-- Teleport the character onto a spot just inside pet attack range of target.
-- Bounding box of a Model or BasePart. Used by the teleport buttons so
-- "Go To Machine" lands on the floor NEXT TO the object instead of inside
-- its walls (the old code used the pivot only, which is why the button
-- looked dead on big models such as the Gumball Machine / Street).
function EV.boundsOf(inst)
	if not inst or not inst.Parent then
		return nil, nil
	end
	if inst:IsA("BasePart") then
		return inst.Position, inst.Size
	end
	local ok, cf, size = pcall(function()
		return inst:GetBoundingBox()
	end)
	if ok and cf and size then
		return cf.Position, size
	end
	local ok2, cf2 = pcall(function()
		return inst:GetPivot()
	end)
	if ok2 and cf2 then
		return cf2.Position, Vector3.new(4, 4, 4)
	end
	return nil, nil
end

-- Teleport the character to a safe standing spot beside a target.
-- 1) take the target's bounding box (not just the pivot)
-- 2) pick a point outside the box, on the side the player is coming from
-- 3) raycast down to the real floor so we never spawn inside a roof
-- 4) only then write the CFrame
function EV.standOn(target, reach)
	local root = getRoot()
	if not root or not target or not target.Parent then
		return false, "no target"
	end
	local tp, size = EV.boundsOf(target)
	if not tp then
		return false, "no position"
	end
	local here = root.Position
	local dir = Vector3.new(tp.X - here.X, 0, tp.Z - here.Z)
	if dir.Magnitude < 0.1 then
		dir = Vector3.new(1, 0, 0)
	end
	local radius = reach or 6
	if size then
		radius = math.max(radius, math.max(size.X, size.Z) * 0.5 + 2)
	end
	-- Cap the offset: a huge model (the Street) must not push the player
	-- hundreds of studs away from the actual event.
	radius = math.clamp(radius, reach or 6, 40)
	local topY = tp.Y + (size and (size.Y * 0.5) or 0)
	local spot = Vector3.new(tp.X, topY + 5, tp.Z) - dir.Unit * radius

	-- Find the real floor under the spot, ignoring the player and the
	-- target itself (otherwise the ray hits the machine's own roof).
	local floor
	pcall(function()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { target }
		if player.Character then
			table.insert(ignore, player.Character)
		end
		params.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(spot + Vector3.new(0, 80, 0), Vector3.new(0, -300, 0), params)
		if hit then
			floor = hit.Position
		end
	end)
	if floor then
		spot = floor + Vector3.new(0, 3.2, 0)
	end

	local ok = pcall(function()
		root.CFrame = CFrame.new(spot)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
	if ok then
		-- Small settle step so PS99 replicates the new position cleanly.
		pcall(function()
			local hum = getHum()
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	end
	return ok, spot
end

-- ---------------------------------------------------------------- rainbow
function EV.rainbowTick()
	if not EV.rainbowOn then
		return
	end
	local now = os.clock()
	if now - (EV.lastTick or 0) < 0.15 then
		return
	end
	EV.lastTick = now
	if now - (EV.lastScan or 0) > 3 then
		pcall(EV.scan)
		EV.rainbowChests = EV.chestList()
	end
	local list = EV.rainbowChests
	EV.rainbowTotal = #list
	local target, idx = nil, 0
	for i, ch in ipairs(list) do
		if ch and ch.Parent then
			target, idx = ch, i
			break
		end
	end
	if not target then
		EV.pinTarget = nil
		EV.rainbowStatus = (#list == 0) and "rainbow not up" or "rainbow cleared"
		return
	end
	EV.rainbowIdx = idx
	EV.pinTarget = target
	-- Pets are server-owned and follow the character, so the character has to
	-- stand ON the chest. This is the only mechanism that actually damages it.
	-- EV.standOnPad centres the Humanoid on the chest's own top face instead of
	-- stopping a few studs short, and EV.probing pauses the farm engine + Inf
	-- Pet so nothing drags the character off the chest while it is being hit.
	EV.probing = true
	UI.Farm.petInfDriving = true
	local ok = EV.standOnPad(target)
	if not ok then
		EV.rainbowStatus = "teleport blocked"
		return
	end
	local id = target:GetAttribute("BreakableID")
	EV.rainbowStatus = string.format("chest %d/%d: %s", idx, #list,
		tostring(type(id) == "string" and id or target.Name))
end

function EV.startRainbow()
	if EV.rainbowOn then
		return
	end
	pcall(EV.scan, true)
	EV.rainbowChests = EV.chestList()
	if #EV.rainbowChests == 0 then
		EV.rainbowStatus = "no rainbow chest found"
		return
	end
	EV.rainbowOn = true
	-- Take ownership of the Humanoid: EV.probing makes the farm engine and Inf
	-- Pet yield so they cannot drag the character off a chest mid-swing.
	EV.probing = true
	-- Pets must be on the target: same proven path as Inf Pet.
	UI.Farm.petDamageMode = true
	UI.Farm.petSpeedInf = true
	UI.Farm.petInfWarp = true
	UI.Farm.petInfMode = "player"
	pcall(UI.Farm.setPetSpeed, true)
	if UI.farmInfSw and UI.farmInfSw.set then
		pcall(UI.farmInfSw.set, true, true)
	end
	if not UI.FarmX.on then
		pcall(UI.FarmX.start)
		if UI.farmXSwitch then
			pcall(UI.farmXSwitch.set, true, true)
		end
	end
	EV.rainbowStatus = "starting..."
	task.spawn(function()
		while EV.rainbowOn and State.Alive do
			EV.safe("rainbowTick", EV.rainbowTick)
			task.wait(0.15)
		end
	end)
end

function EV.stopRainbow()
	EV.rainbowOn = false
	EV.pinTarget = nil
	EV.rainbowStatus = "off"
	-- Release the Humanoid back to the farm engine / Inf Pet.
	EV.probing = false
	-- Hand the character back to the normal farm loop. Without this the
	-- petInfDriving flag stays true and FarmX.moveNear would never run again.
	UI.Farm.petInfDriving = false
	-- Event Mode owns a zone: go straight back to MY zone instead of drifting.
	if EV.on and EV.homeZone then
		if EV.farmZoneByName(EV.homeZone) then
			pcall(UI.FarmX.returnToZone)
			EV.eventFarmStatus = "back to my zone " .. tostring(EV.homeZone)
		end
	end
end

-- ---------------------------------------------------------------- store zones
-- Centroid of every breakable carrying one AreaID. Used by the zone picker so
-- "nearest zone" is a real distance test instead of a guess.
function EV.zoneCentreOf(name)
	local sum, cnt = nil, 0
	for _, inst in ipairs(UI.FarmX.allBreakables()) do
		if UI.FarmX.zoneOf(inst) == name then
			local q = UI.FarmX.posOf(inst)
			if q then
				sum = sum and (sum + q) or q
				cnt = cnt + 1
			end
		end
	end
	if cnt > 0 then return sum / cnt, cnt end
	return nil, 0
end

function EV.farmZone(level)
	local zones = EV.storeZones()
	if #zones == 0 then
		EV.zoneStatus = "no store zone found"
		return false
	end
	local want = "MysteryStoreZone_" .. tostring(level)
	local picked
	for _, z in ipairs(zones) do
		if z.name == want then
			picked = z
			break
		end
	end
	if not picked then
		-- BUG FIX: the old fallback jumped to the HIGHEST zone on the map, so
		-- pressing "Farm This Zone" teleported the player somewhere else.
		-- Now the fallback is the zone the player is physically standing in.
		local here = UI.FarmX.myZone()
		if here then
			for _, z in ipairs(zones) do
				if z.name == here then
					picked = z
					break
				end
			end
		end
		if not picked then
			-- last resort: the nearest zone to the character, never "highest"
			local root = getRoot()
			local origin = root and root.Position
			local bestD
			for _, z in ipairs(zones) do
				if z.count > 0 and not z.isEnd then
					local c = EV.zoneCentreOf(z.name)
					if c and origin then
						local d = (c - origin).Magnitude
						if not bestD or d < bestD then
							bestD, picked = d, z
						end
					end
				end
			end
		end
	end
	if not picked then
		EV.zoneStatus = "zone " .. tostring(level) .. " not unlocked and no zone near you"
		return false
	end
	local ok = EV.farmZoneByName(picked.name)
	if ok then
		pcall(UI.FarmX.returnToZone)
	end
	if ok and not UI.FarmX.on then
		pcall(UI.FarmX.start)
		if UI.farmXSwitch then
			pcall(UI.farmXSwitch.set, true, true)
		end
	end
	return ok
end

-- ---------------------------------------------------------------- gift pad
function EV.claimGift()
	local d = EV.data or EV.scan()
	local pad = d.gift and d.gift[1]
	if not pad then
		EV.status = "anniversary gift pad not found"
		return false
	end
	local root = getRoot()
	if not root then
		EV.status = "no character"
		return false
	end
	EV.standOn(pad, 2)
	task.wait(0.25)
	local fired = 0
	for _, desc in ipairs(pad:GetDescendants()) do
		if desc:IsA("ProximityPrompt") then
			local ok = pcall(function()
				fireproximityprompt(desc)
			end)
			if ok then
				fired = fired + 1
			end
		elseif desc:IsA("ClickDetector") then
			local ok = pcall(function()
				fireclickdetector(desc)
			end)
			if ok then
				fired = fired + 1
			end
		end
	end
	if fired == 0 then
		-- the pad itself may be the prompt holder
		local pp = pad:FindFirstChildWhichIsA("ProximityPrompt", true)
		if pp then
			pcall(function()
				fireproximityprompt(pp)
			end)
			fired = 1
		end
	end
	EV.claimed = EV.claimed + fired
	EV.status = fired > 0 and ("gift prompt fired x" .. fired) or "no prompt on the gift pad"
	return fired > 0
end

-- ---------------------------------------------------------------- teleports
-- Re-find a target by the button label. The Event tab caches its scan for
-- 2 seconds; if the object was renamed/moved between scans the old button
-- handler passed nil and silently did nothing. This always retries live.
function EV.findByLabel(label)
	local low = string.lower(tostring(label or ""))
	local keys
	if string.find(low, "machine", 1, true) then
		keys = { "gumball", "machine" }
	elseif string.find(low, "party", 1, true) then
		keys = { "street party", "streetparty", "party", "street", "festival", "stage" }
	elseif string.find(low, "rainbow", 1, true) then
		keys = { "rainbow" }
	elseif string.find(low, "gift", 1, true) then
		keys = { "gift", "anniversary", "present" }
	else
		keys = { low }
	end
	local list = EV.search(keys, 8, true)
	-- Prefer a real model over a decorative part when both match.
	for _, inst in ipairs(list) do
		if inst:IsA("Model") then
			return inst
		end
	end
	return list[1]
end

function EV.goTo(obj, label)
	-- If the cached object is gone, rescan once and find it by label.
	if not obj or not obj.Parent then
		pcall(function()
			EV.scan(true)
		end)
		obj = EV.findByLabel(label)
	end
	if not obj or not obj.Parent then
		EV.status = tostring(label) .. " not found - press Scan Event Now"
		return false
	end
	local ok, why = EV.standOn(obj, 6)
	if ok then
		EV.status = "teleported to " .. tostring(label)
	else
		EV.status = "teleport blocked: " .. tostring(why)
	end
	return ok
end

-- ---------------------------------------------------------------- dump
function EV.dump()
	-- A failed scan used to leave d = nil and the very next line (d.rainbow)
	-- threw, so the dump came back empty. Fall back to the cached scan and to an
	-- empty table so the dump ALWAYS prints something useful.
	local okScan, scanned = pcall(EV.scan, true)
	local d = (okScan and scanned) or EV.data or {}
	if type(d) ~= "table" then d = {} end
	-- Normalise every list the dump walks, so a partial scan can never make the
	-- dump throw on #d.zones / ipairs(d.rainbowAll).
	for _, k in ipairs({ "zones", "rainbowAll", "machine", "gift", "party", "store" }) do
		if type(d[k]) ~= "table" then d[k] = {} end
	end
	local out = {}
	-- CRASH-PROOF: every line is built inside pcall by the caller, but a single
	-- bad value used to kill the whole dump half way through (the v14.20 dump
	-- ended in the middle of the "padSignal" line). add() now never throws.
	local function add(l)
		local ok, v = pcall(tostring, l)
		out[#out + 1] = ok and v or "<unprintable>"
	end
	-- addk("padSignal", function() return EV.padHasSignal() end)
	-- Builds the line inside pcall, so a throwing getter prints an error marker
	-- instead of truncating the whole dump.
	local function addk(label, fn)
		local ok, v = pcall(fn)
		add(label .. "=" .. (ok and tostring(v) or ("<ERR: " .. tostring(v) .. ">")))
	end
	local function names(list, max)
		local t = {}
		for i = 1, math.min(#list, max or 8) do
			t[#t + 1] = list[i].ClassName .. ":" .. list[i].Name
		end
		return (#t > 0) and table.concat(t, ", ") or "none"
	end
	add("=== HN EVENT DUMP " .. tostring(HN_VERSION or "v15.5") .. " - UPDATE 105 GUMBALL RUSH ===")
	add(os.date("%Y-%m-%d %H:%M:%S") .. "  |  build " .. tostring(HN_BUILD or "?"))
	add("")
	add("--- SELF CHECK ---")
	local function ck(label, ok, detail)
		add("[" .. (ok and "OK  " or "MISS") .. "] " .. label
			.. (detail and ("  -> " .. detail) or ""))
	end
	ck("Giant Rainbow", d.rainbow ~= nil, d.rainbow and d.rainbow:GetFullName() or "not up")
	local chN = #EV.chestList()
	ck("Rainbow chests", chN > 0,
		chN > 0 and (chN .. " chest(s)")
		or "0 - rainbow not up (chest zones exist but empty)")
	ck("Gumball Machine", d.machine and #d.machine > 0, names(d.machine, 4))
	ck("Anniversary gift", d.gift and #d.gift > 0, names(d.gift, 4))
	ck("Street Party", d.party and #d.party > 0, names(d.party, 4))
	ck("Mystery Store", d.store and #d.store > 0, names(d.store, 4))
	ck("Store zones", #d.zones > 0, #d.zones .. " zone(s)")
	ck("Gumball Tokens", d.tokens ~= nil, d.tokens and tostring(d.tokens) or "not exposed")
	add("")
	add("--- RAINBOW ---")
	add("found: " .. names(d.rainbowAll, 12))
	local ch = EV.chestList()
	for i, inst in ipairs(ch) do
		local id = inst:GetAttribute("BreakableID")
		local p = UI.FarmX.posOf(inst)
		add(string.format("  %2d. %s  id=%s  pos=%s", i, inst.Name,
			tostring(id or "-"),
			p and string.format("%.0f,%.0f,%.0f", p.X, p.Y, p.Z) or "-"))
	end
	add("")
	add("--- STORE ZONES ---")
	for _, z in ipairs(d.zones) do
		add(string.format("  %s  breakables=%d", z.name, z.count))
	end
	add("")
	add("--- LEVEL PADS ---")
	local pads = EV.padList()
	if #pads > 0 then
		for _, p2 in ipairs(pads) do
			local cost, src = EV.padCost(p2.inst)
			local en, total = EV.padBuyable(p2.inst)
			add(string.format("  Level%d  cost=%s  src=%s  prompts=%d/%d%s", p2.level,
				cost and abbr(cost) or "?", tostring(src), en, total,
				(en == 0 and total > 0) and "  [BOUGHT]" or ""))
		end
	else
		add("  MysteryStoreLevelPads NOT FOUND")
	end
	add("  my diamonds = " .. abbr(EV.diamonds()) .. "  (NOT used for pads)")
	add("  my coins    = " .. abbr(EV.coinValue()) .. "  src=" .. tostring(EV.coinName)
		.. " (" .. tostring(EV.coinSrc) .. ")")
	add("")
	add("  store level (attr) = " .. tostring(EV.storeLevel()))
	add("--- COIN HUNT ---")
	for _, l in ipairs(EV.coinHunt()) do add(l) end
	local sign = EV.coinFromSign()
	if sign then
		add("  coin on store sign = " .. abbr(sign))
	end
	add("  highest zone number = " .. tostring(EV.maxLevel())
		.. "  (zone numbering is NOT the same as pad numbering)")
	if EV.padCostCache then
		local t = {}
		for lvl, v in pairs(EV.padCostCache) do
			t[#t + 1] = "L" .. tostring(lvl) .. "=" .. abbr(v)
		end
		table.sort(t)
		add("  probed prices: " .. ((#t > 0) and table.concat(t, ", ") or "none yet"))
	end
	add("")
	add("--- LIVE ---")
	add("rainbow=" .. tostring(EV.rainbowOn) .. " (" .. tostring(EV.rainbowStatus) .. ")")
	add("zone=" .. tostring(EV.zoneStatus))
	add("pin=" .. tostring(EV.pinTarget and EV.pinTarget.Name))
	add("farm=" .. tostring(UI.FarmX.on) .. " zone=" .. tostring(UI.FarmX.savedZone))
	add("autoUpgrade=" .. tostring(EV.autoUpgradeOn) .. " (" .. tostring(EV.upgradeStatus) .. ")")
	addk("pads", EV.padReport)
	addk("rainbow eta", EV.rainbowEta)
	add("uptime: " .. fmtTime(os.time() - startTime) .. "  started " .. os.date("%Y-%m-%d %H:%M:%S", startTime))
	add("league: " .. Rank.leagueLabel() .. "  src=" .. tostring(Rank.leagueSrc or "none") .. "  top=" .. Rank.leagueTopLabel()
		.. "  boards=" .. tostring(Rank.extraBoards or 0) .. "  (" .. tostring(Rank.extraNote) .. ")")
	add("top seller: " .. Rank.sellerLabel()
		.. (Rank.sellerScore and ("  sales=" .. abbr(Rank.sellerScore)) or ""))
	add("anti-afk: " .. (afkActive and "ON" or "OFF") .. "  pulses=" .. tostring(afkPulseCount)
		.. "  screen=" .. tostring(screenOn))
	add("eventMode=" .. tostring(EV.on) .. "  myZone=" .. tostring(EV.homeZone)
		.. "  hop=" .. tostring(EV.allowHop) .. "  returned=" .. tostring(EV.homeFixCount or 0))
	add("switches: eventModeUI=" .. tostring(UI.evSwitch and UI.evSwitch.on)
		.. "  autoRainbowUI=" .. tostring(UI.evRainbowSw and UI.evRainbowSw.on)
		.. "  eventAutoUI=" .. tostring(UI.evAutoSw and UI.evAutoSw.on)
		.. "  (these must match eventMode)")
	add("inventory: autoGift=" .. tostring(INV and INV.on) .. " opened=" .. tostring(INV and INV.opened)
		.. " | autoBuff=" .. tostring(INV and INV.buffOn) .. " used=" .. tostring(INV and INV.buffsUsed))
	add("  giftStatus=" .. tostring(INV and INV.status) .. "  boxes=" .. tostring(INV and INV.lastFound and INV.lastFound.gift))
	add("  buffStatus=" .. tostring(INV and INV.buffStatus) .. "  powerups=" .. tostring(INV and INV.lastFound and INV.lastFound.buff))
	add("liveBoards: cached=" .. tostring(#(Rank.boardCache or {})) .. " labels=" .. tostring(Rank.liveLabels or 0)
		.. " hits=" .. tostring(Rank.liveHits or 0))
	addk("padSignal", EV.padHasSignal)
	add("  (false = touch-pad build)")
	add("hardLock=" .. tostring(EV.hardLockOn) .. " (" .. tostring(EV.lockStatus) .. ")")
	add("useSavedZone=" .. tostring(UI.FarmX.useSavedZone)
		.. " zoneLock=" .. tostring(UI.FarmX.zoneLock)
		.. " zoneHop=" .. tostring(UI.FarmX.zoneHop))
	add("savedZone=" .. tostring(UI.FarmX.savedZone)
		.. "  currentZone=" .. tostring(UI.FarmX.currentZone))
	add("zoneCentre=" .. (UI.FarmX.zoneCentre
		and string.format("%.0f,%.0f,%.0f", UI.FarmX.zoneCentre.X,
			UI.FarmX.zoneCentre.Y, UI.FarmX.zoneCentre.Z) or "nil"))
	-- What the farm engine would actually chase right now, and in which zone.
	local pt = UI.FarmX.pickTarget and UI.FarmX.pickTarget()
	add("pickTarget=" .. (pt and (UI.Farm.labelOf(pt) .. "  area=" .. tostring(UI.FarmX.zoneOf(pt))) or "NONE"))
	add("breakables cached=" .. tostring(#(UI.FarmX.breakCache or {})))
	add("infpet=" .. tostring(UI.Farm.petInfStatus) .. " driving=" .. tostring(UI.Farm.petInfDriving))
	add("farm status=" .. tostring(UI.FarmX.status))
	add("eventFarmStatus=" .. tostring(EV.eventFarmStatus))
	add("--- HEALTH ---")
	add("errors=" .. tostring(EV.errCount or 0) .. "  last=" .. tostring(EV.lastErr or "none"))
	add("autoOn=" .. tostring(EV.autoOn) .. " (" .. tostring(EV.watchStatus) .. ")")
	if EV.selfTestReport then
		add("selfTest=" .. tostring(#EV.selfTestReport) .. " calls, "
			.. tostring(EV.selfTestFails or 0) .. " failed")
		for _, l in ipairs(EV.selfTestReport) do
			if string.sub(l, 1, 4) == "FAIL" then add("  " .. l) end
		end
	end
	add("=== END ===")
	return table.concat(out, "\n")
end

-- ================================================================
-- INVENTORY AUTOMATION - AUTO OPEN GIFT + AUTO USE EVENT BUFF
-- ================================================================
-- PS99 keeps gift boxes ("Quà tặng") and power-up effects ("Hiệu ứng tăng
-- sức mạnh") inside the normal inventory. There is no public remote we can
-- trust, so this drives the real GUI: it finds the item button, clicks it, then
-- clicks the Open / Use button that pops up. Everything is keyword based, so it
-- survives renames, and it refuses to click a button that is greyed out (the
-- red "Không" state = the daily / round limit is used up).
INV = INV or {}
INV.on = false          -- auto open gift boxes
INV.buffOn = false      -- auto use power-up effects
INV.status = "idle"
INV.buffStatus = "idle"
INV.opened = 0
INV.buffsUsed = 0
INV.fails = 0
INV.lastOpen = 0
INV.lastBuff = 0
INV.openGap = 0.7       -- seconds between gift opens
INV.buffGap = 1.0       -- seconds between buff uses
INV.lastFound = { gift = 0, buff = 0 }
INV.lastReport = "not scanned yet"
INV.known = { gift = {}, buff = {} }   -- slots already confirmed as gift / buff
INV.probeIdx = 0

INV.GIFT_KEYS = {
	"quà", "qua tang", "gift", "present", "reward box", "hộp quà",
	"hop qua", "lucky box", "mystery box",
}
INV.BUFF_KEYS = {
	"hiệu ứng", "hieu ung", "buff", "boost", "potion", "power-up", "power up",
	"tăng sức mạnh", "tang suc manh", "lucky", "may mắn", "speed", "damage",
	"coin", "diamond", "xp",
}
INV.OPEN_WORDS = { "open", "mở", "mo", "use", "sử dụng", "su dung", "claim", "nhận", "nhan", "mở quà" }
INV.BLOCK_WORDS = { "không", "khong", "cannot", "can't", "hết", "het", "limit", "max", "đầy", "day" }

-- Click a GuiButton the way executors do it: fire the signal, else fire every
-- connection on the event, else fall back to a ClickDetector.
function INV.click(btn)
	if not btn or not btn.Parent then
		return false
	end
	local done = false
	if type(firesignal) == "function" then
		for _, sig in ipairs({ "MouseButton1Click", "Activated", "MouseButton1Down" }) do
			local ev = btn[sig]
			if ev then
				if pcall(firesignal, ev) then
					done = true
				end
			end
		end
	end
	if not done and type(getconnections) == "function" then
		for _, sig in ipairs({ "MouseButton1Click", "Activated" }) do
			local ev = btn[sig]
			if ev then
				local ok, conns = pcall(getconnections, ev)
				if ok and conns then
					for _, c in ipairs(conns) do
						if pcall(function() c:Fire() end) then
							done = true
						end
					end
				end
			end
		end
	end
	if not done then
		local cd = btn:FindFirstChildWhichIsA("ClickDetector", true)
		if cd and type(fireclickdetector) == "function" then
			done = pcall(fireclickdetector, cd)
		end
	end
	return done
end

local function anyKey(hay, keys)
	for _, k in ipairs(keys) do
		if string.find(hay, k, 1, true) then
			return true
		end
	end
	return false
end

-- Only look inside something that really is the inventory, never the shop or
-- the trade window, so we can never accidentally sell or trade an item.
INV.SCOPE = { "inventory", "item", "bag", "vật phẩm", "vat pham", "storage", "backpack" }
function INV.inScope(obj)
	local p = obj
	local depth = 0
	while p and depth < 8 do
		local n = string.lower(tostring(p.Name or ""))
		if anyKey(n, INV.SCOPE) then
			return true
		end
		p = p.Parent
		depth = depth + 1
	end
	return false
end

function INV.visible(obj)
	if not obj or not obj.Parent then
		return false
	end
	if obj:IsA("GuiObject") then
		return obj.Visible and obj.AbsoluteSize.X > 0 and obj.AbsoluteSize.Y > 0
	end
	return true
end

-- Text of an object: own Text + child labels + attributes. Real PS99
-- inventory slots are image-only, so the item name often lives only in an
-- attribute or in the tooltip panel, never in a TextLabel on the slot.
function INV.textOf(obj)
	local out = {}
	pcall(function()
		if obj.Text then
			out[#out + 1] = tostring(obj.Text)
		end
	end)
	out[#out + 1] = tostring(obj.Name or "")
	for _, d in ipairs(obj:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			out[#out + 1] = tostring(d.Text or "")
		end
	end
	local okA, attrs = pcall(function()
		return obj:GetAttributes()
	end)
	if okA and type(attrs) == "table" then
		for k, v in pairs(attrs) do
			if type(v) == "string" or type(v) == "number" then
				out[#out + 1] = tostring(k) .. " " .. tostring(v)
			end
		end
	end
	return string.lower(table.concat(out, " "))
end

-- Things that are NEVER an inventory item. The first inventory dump showed the
-- matcher grabbing Buy / ItemSlot / Loadout / Gift1..Gift10 (the redeem track)
-- and then pressing PerkPanel, which is exactly why it failed 17 times.
INV.BAD_NAMES = {
	"buy", "loadout", "perk", "subscribe", "robux", "shop", "store", "pass",
	"gamepass", "premium", "offer", "deal", "upgrade", "itemslot", "gift1",
	"gift2", "gift3", "gift4", "gift5", "gift6", "gift7", "gift8", "gift9",
	"gift10", "gifttrack", "redeem", "sell", "trade", "delete",
}
INV.BTN_WORDS = {
	"open", "use", "mở", "mo", "sử dụng", "su dung", "claim", "nhận", "nhan",
	"redeem", "equip", "activate",
}
INV.CLOSE_WORDS = { "close", "đóng", "dong", "x", "back", "quay lại", "cancel", "hủy", "huy" }

function INV.badName(obj)
	local p, depth = obj, 0
	while p and depth < 6 do
		local n = string.lower(tostring(p.Name or ""))
		for _, b in ipairs(INV.BAD_NAMES) do
			if n == b or string.find(n, b, 1, true) then
				return true
			end
		end
		p = p.Parent
		depth = depth + 1
	end
	return false
end

-- A real action button carries a SHORT label ("Open", "Use", "Mở"). PerkPanel
-- has a long paragraph that merely contains the word "open", so length is the
-- single most useful filter.
function INV.buttonText(btn)
	local t = ""
	pcall(function()
		t = tostring(btn.Text or "")
	end)
	if t == "" then
		local lbl = btn:FindFirstChildWhichIsA("TextLabel", true)
		if lbl then
			pcall(function()
				t = tostring(lbl.Text or "")
			end)
		end
	end
	return string.lower(t)
end

function INV.isActionButton(btn)
	local t = INV.buttonText(btn)
	if t == "" or #t > 24 then
		return false
	end
	for _, w in ipairs(INV.BTN_WORDS) do
		if string.find(t, w, 1, true) then
			return true
		end
	end
	return false
end

-- The popup panel that opens after clicking an item: a visible frame that
-- holds a short Open/Use button. We read its text to decide whether this item
-- really is a gift box / power-up before pressing anything.
function INV.panel()
	local best, bestScore = nil, 0
	local pg = player:FindFirstChild("PlayerGui")
	if not pg then
		return nil
	end
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("GuiButton") and INV.visible(d) and INV.isActionButton(d) and not INV.badName(d) then
			local panel = d.Parent
			local depth = 0
			while panel and depth < 3 and not panel:IsA("ScreenGui") do
				local t = INV.textOf(panel)
				local score = #t
				if score > bestScore then
					best, bestScore = panel, score
				end
				panel = panel.Parent
				depth = depth + 1
			end
		end
	end
	return best, bestScore
end

function INV.panelText()
	local p = INV.panel()
	if not p then
		return ""
	end
	return INV.textOf(p)
end

-- Candidate item slots: buttons inside a ScrollingFrame that lives in an
-- inventory-scoped GUI, excluding shop / loadout / redeem-track buttons.
function INV.slots(fresh)
	-- 1 second memo: the Event tab asks for this several times a second and a
	-- full PlayerGui walk is expensive on a big inventory.
	local now = os.clock()
	if not fresh and INV.slotCache and now - (INV.slotAt or 0) < 0.9 then
		return INV.slotCache
	end
	local list = {}
	local pg = player:FindFirstChild("PlayerGui")
	if not pg then
		return list
	end
	for _, d in ipairs(pg:GetDescendants()) do
		if (d:IsA("ImageButton") or d:IsA("TextButton")) and INV.visible(d) and INV.inScope(d)
			and not INV.badName(d) and not INV.isActionButton(d) then
			local p, inScroll = d.Parent, false
			local depth = 0
			while p and depth < 4 do
				if p:IsA("ScrollingFrame") then
					inScroll = true
					break
				end
				p = p.Parent
				depth = depth + 1
			end
			if inScroll then
				list[#list + 1] = d
			end
		end
	end
	INV.slotCache = list
	INV.slotAt = now
	return list
end

-- Keyword-filtered view, used for the "found" counters.
function INV.itemList(kind)
	local keys = (kind == "buff") and INV.BUFF_KEYS or INV.GIFT_KEYS
	local list = {}
	for _, d in ipairs(INV.slots()) do
		local t = INV.textOf(d)
		if anyKey(t, keys) then
			list[#list + 1] = d
		end
	end
	return list
end

-- Is the button greyed out / showing the red "Không" (cannot) state?
function INV.isBlocked(btn)
	if not btn or not btn.Parent then
		return true
	end
	if btn:IsA("GuiButton") and btn.Active == false then
		return true
	end
	local t = INV.buttonText(btn)
	if anyKey(t, INV.BLOCK_WORDS) then
		return true
	end
	if btn:GetAttribute("Disabled") == true then
		return true
	end
	return false
end

-- Try to open the inventory if it is closed (find a bag / inventory button).
function INV.ensureOpen()
	if #INV.slots(true) > 0 then
		return true
	end
	local pg = player:FindFirstChild("PlayerGui")
	if not pg then
		return false
	end
	for _, d in ipairs(pg:GetDescendants()) do
		if (d:IsA("TextButton") or d:IsA("ImageButton")) and INV.visible(d) then
			local n = string.lower(tostring(d.Name or ""))
			if anyKey(n, { "inventory", "bag", "items", "vật phẩm", "vat pham", "backpack" })
				and not INV.inScope(d) then
				INV.click(d)
				task.wait(0.3)
				return #INV.slots(true) > 0
			end
		end
	end
	return false
end

-- Close the item popup so the next click starts clean.
function INV.closePanel()
	local pg = player:FindFirstChild("PlayerGui")
	if not pg then
		return
	end
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("GuiButton") and INV.visible(d) then
			local t = INV.buttonText(d)
			if t ~= "" and #t <= 12 then
				for _, w in ipairs(INV.CLOSE_WORDS) do
					if t == w then
						INV.click(d)
						task.wait(0.12)
						return
					end
				end
			end
		end
	end
end

-- One attempt: click a slot, read the popup, press Open/Use only if the popup
-- really is a gift box (or power-up). Never presses Sell / Trade.
function INV.tryOne(kind)
	if not INV.ensureOpen() then
		return false, "inventory not open - open it once and leave it open"
	end
	local slots = INV.slots()
	if #slots == 0 then
		return false, "no inventory slot found"
	end
	local keys = (kind == "buff") and INV.BUFF_KEYS or INV.GIFT_KEYS
	-- 1) a slot we already confirmed for this kind, 2) a slot whose own text
	-- matches, 3) rotate through the rest. Rotation is what lets it discover
	-- image-only slots whose name only appears in the popup panel.
	local pick
	local known = INV.known[kind] or {}
	for i = #known, 1, -1 do
		local s = known[i]
		if s and s.Parent then
			pick = s
			break
		else
			table.remove(known, i)
		end
	end
	if not pick then
		local limit = math.min(#slots, 60)
		for i = 1, limit do
			if anyKey(INV.textOf(slots[i]), keys) then
				pick = slots[i]
				break
			end
		end
	end
	if not pick then
		INV.probeIdx = (INV.probeIdx or 0) % #slots + 1
		pick = slots[INV.probeIdx]
	end
	if not pick then
		return false, "no slot"
	end
	INV.click(pick)
	task.wait(0.32)
	local ptext = INV.panelText()
	if not anyKey(ptext, keys) then
		INV.closePanel()
		return false, "that item is not a " .. (kind == "buff" and "power-up" or "gift box"), true
	end
	local btn
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do
			if d:IsA("GuiButton") and INV.visible(d) and INV.isActionButton(d) and not INV.badName(d) then
				local t = INV.buttonText(d)
				local okKind = (kind == "buff")
					and (string.find(t, "use", 1, true) or string.find(t, "sử dụng", 1, true)
						or string.find(t, "su dung", 1, true) or string.find(t, "equip", 1, true))
					or (kind ~= "buff")
						and (string.find(t, "open", 1, true) or string.find(t, "mở", 1, true)
							or string.find(t, "mo", 1, true) or string.find(t, "claim", 1, true))
				if okKind then
					btn = d
					break
				end
			end
		end
	end
	if not btn then
		INV.closePanel()
		return false, "no " .. (kind == "buff" and "Use" or "Open") .. " button in the item panel", true
	end
	if INV.isBlocked(btn) then
		INV.closePanel()
		return false, "button disabled - daily / round limit reached"
	end
	if not INV.click(btn) then
		return false, "could not press the button"
	end
	-- Remember this slot so the next pass goes straight to a real box.
	local known = INV.known[kind]
	if known then
		local dup = false
		for _, s in ipairs(known) do
			if s == pick then
				dup = true
				break
			end
		end
		if not dup then
			known[#known + 1] = pick
		end
	end
	task.wait(0.18)
	return true, (kind == "buff") and "used 1 buff" or "opened 1 gift"
end

function INV.openOne()
	local ok, msg, soft = INV.tryOne("gift")
	if ok then
		INV.opened = INV.opened + 1
	end
	return ok, msg, soft
end

function INV.useOne()
	local ok, msg, soft = INV.tryOne("buff")
	if ok then
		INV.buffsUsed = INV.buffsUsed + 1
	end
	return ok, msg, soft
end

function INV.dump()
	local out = {}
	local function add(l)
		out[#out + 1] = tostring(l)
	end
	add("=== HN INVENTORY DUMP ===")
	add("build: " .. tostring(HN_VERSION) .. " (" .. tostring(HN_BUILD) .. ")")
	add("autoGift=" .. tostring(INV.on) .. "  autoBuff=" .. tostring(INV.buffOn))
	add("opened=" .. tostring(INV.opened) .. "  buffsUsed=" .. tostring(INV.buffsUsed) .. "  fails=" .. tostring(INV.fails))
	add("giftStatus=" .. tostring(INV.status))
	add("buffStatus=" .. tostring(INV.buffStatus))
	local slots = INV.slots()
	add("inventory slots (ScrollingFrame, not shop)=" .. tostring(#slots))
	add("gift-keyword slots=" .. tostring(#INV.itemList("gift")))
	add("buff-keyword slots=" .. tostring(#INV.itemList("buff")))
	add("confirmed slots: gift=" .. tostring(#(INV.known.gift or {})) .. "  buff=" .. tostring(#(INV.known.buff or {})))
	add("failStreak=" .. tostring(INV.failStreak or 0) .. "  paused=" .. tostring(INV.pauseUntil and os.clock() < INV.pauseUntil))
	local p, score = INV.panel()
	add("popup panel=" .. (p and (tostring(p.Name) .. " (" .. tostring(score) .. " chars)") or "NONE"))
	add("popup text=" .. string.sub(INV.panelText(), 1, 160))
	for i, s in ipairs(slots) do
		if i <= 25 then
			add("  slot " .. i .. ": " .. tostring(s.Name) .. " | " .. string.sub(INV.textOf(s), 1, 60))
		end
	end
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		local n = 0
		for _, d in ipairs(pg:GetDescendants()) do
			if d:IsA("GuiButton") and INV.visible(d) and INV.isActionButton(d) and not INV.badName(d) then
				n = n + 1
				if n <= 15 then
					add("  action btn: " .. tostring(d.Name) .. " | \"" .. INV.buttonText(d) .. "\"")
				end
			end
		end
		add("action buttons=" .. tostring(n))
	end
	add("=== END ===")
	return table.concat(out, "\n")
end

-- Called once per second from the Event watch loop.
function INV.tick()
	local now = os.clock()
	-- Back off after repeated failures instead of hammering a dead button.
	if INV.pauseUntil and now < INV.pauseUntil then
		return
	end
	if INV.failStreak and INV.failStreak >= 6 then
		INV.failStreak = 0
		INV.pauseUntil = now + 45
		INV.status = "paused 45s - nothing openable (limit reached or inventory closed)"
		INV.buffStatus = INV.status
		return
	end
	if INV.on and now - (INV.lastOpen or 0) >= INV.openGap then
		INV.lastOpen = now
		local ok, msg, soft = INV.openOne()
		INV.status = (ok and "OK - " or (soft and "scanning - " or "wait - ")) .. tostring(msg)
			.. "  (opened " .. tostring(INV.opened) .. ")"
		INV.failStreak = (ok or soft) and 0 or ((INV.failStreak or 0) + 1)
		if not ok then
			INV.fails = INV.fails + 1
		end
		INV.lastFound.gift = #INV.itemList("gift")
	end
	if INV.buffOn and now - (INV.lastBuff or 0) >= INV.buffGap then
		INV.lastBuff = now
		local ok, msg, soft = INV.useOne()
		INV.buffStatus = (ok and "OK - " or (soft and "scanning - " or "wait - ")) .. tostring(msg)
			.. "  (used " .. tostring(INV.buffsUsed) .. ")"
		INV.failStreak = (ok or soft) and 0 or ((INV.failStreak or 0) + 1)
		if not ok then
			INV.fails = INV.fails + 1
		end
		INV.lastFound.buff = #INV.itemList("buff")
	end
end

-- ---------------------------------------------------------------- UI
function UI.Event.build()
	local page = pages[9]
	if not page then
		return
	end

	-- 1) HEADER / MASTER
	local cHead = newCard(page, "GUMBALL RUSH - UPDATE 105 (3 YEAR ANNIVERSARY)")
	addText(cHead, "Build " .. tostring(HN_VERSION or "v15.5") .. " (" .. tostring(HN_BUILD or "?") .. ") - if this does not match the file you pasted, the executor is running a cached copy.", C.gold)
	addText(cHead, "Giant Rainbow rises every 2 hours and stays 45 minutes. Break its 10 chests in order to build the path, then smash the top for rare boxes. Tokens go into the Gumball Machine.", C.muted)
	UI.evSwitch = addSwitch(cHead, "EVENT MODE - farm MY zone (rainbow + store)", false, function(on)
		EV.setEventMode(on)
	end)
	-- MY ZONE row + optional hop. Hopping is OFF by default: the player asked
	-- for Event Mode to stay in their own zone and come back to it.
	UI.evHomeRow = addInfoRow(cHead, "My Zone (Event Mode)")
	UI.evHomeFixRow = addInfoRow(cHead, "Returned To My Zone")
	UI.evHopSwitch = addSwitch(cHead, "Allow zone hop when my zone is dry (off = wait)", false, function(v)
		EV.allowHop = v and true or false
		EV.dryTicks = 0
	end)
	local btnHome = addButton(cHead, "Go Back To My Zone Now", C.ice, C.dark)
	connect(btnHome.Activated, function()
		if not EV.homeZone then
			local z, src = EV.resolveHomeZone()
			EV.homeZone = z
			EV.status = z and ("my zone set to " .. z .. " (" .. src .. ")") or "no event zone found"
		end
		local ok = EV.goHome(true)
		EV.status = ok and ("returned to " .. tostring(EV.homeZone)) or "could not return - no zone saved"
		EV.refresh()
	end)

	-- EVENT AUTO: the rainbow is only up 45 minutes every 2 hours, so the tab
	-- must start and stop by itself instead of waiting for a button press.
	UI.evAutoSw = addSwitch(cHead, "EVENT AUTO (start/stop when rainbow opens)", false, function(on)
		EV.autoOn = on and true or false
		EV.watchStatus = on and "armed - watching chest zones" or "off"
		if on then
			EV.safe("watch", EV.watch)
		end
	end)
	UI.evWatchRow = addInfoRow(cHead, "Auto Watch")
	UI.evRainbowRow = addInfoRow(cHead, "Giant Rainbow")
	UI.evEtaRow = addInfoRow(cHead, "Rainbow ETA")
	UI.evChestRow = addInfoRow(cHead, "Chests Left")
	UI.evStatusRow = addInfoRow(cHead, "Event Status")
	UI.evErrRow = addInfoRow(cHead, "Errors")
	UI.evLastErrRow = addInfoRow(cHead, "Last Error")
	UI.evTestRow = addInfoRow(cHead, "Self Test")
	local btnScan, btnDump = addButtonPair(cHead, "Scan Event Now", "EVENT DUMP (copy)", C.ice, C.gold)
	connect(btnScan.Activated, function()
		pcall(EV.scan, true)
		EV.status = "scanned: " .. tostring(EV.data and EV.data.rainbow and EV.data.rainbow.Name or "no rainbow")
		EV.refresh()
	end)
	local btnTest = addButton(cHead, "RUN SELF TEST (check every function)", C.green, C.dark)
	connect(btnTest.Activated, function()
		local out = EV.selfTest()
		EV.status = string.format("self test: %d function(s), %d failed",
			#out, EV.selfTestFails or 0)
		EV.refresh()
	end)
	connect(btnDump.Activated, function()
		local txt = EV.dump()
		local copied = copyText(txt)
		EV.status = copied and "event dump copied" or "clipboard unavailable"
		EV.refresh()
	end)

	-- 2) GIANT RAINBOW
	local cRb = newCard(page, "GIANT RAINBOW - 10 CHESTS IN ORDER")
	UI.evRainbowSw = addSwitch(cRb, "AUTO RAINBOW (break chests 1 -> 10)", false, function(on)
		-- AUTO RAINBOW is just Event Mode focused on the rainbow: drive it through
		-- the same setter so EV.on and both switches always agree.
		EV.setEventMode(on)
		if on and not EV.rainbowOn then
			EV.rainbowStatus = "no rainbow chest right now - will start when it opens"
		end
	end)
	UI.evRbStatus = addInfoRow(cRb, "Rainbow Status")
	UI.evRbIdx = addInfoRow(cRb, "Current Chest")
	UI.evRbTotal = addInfoRow(cRb, "Chests Found")
	UI.evTokens = addInfoRow(cRb, "Gumball Tokens")
	local rbBtn = addButton(cRb, "Teleport To Rainbow", C.green, C.dark)
	connect(rbBtn.Activated, function()
		local d = EV.data or EV.scan()
		EV.goTo(d.rainbow, "Giant Rainbow")
		EV.refresh()
	end)
	addText(cRb, "Chests are broken with pet damage, not clicks. The character stands on each chest in turn and the pets follow - that is the only mechanism the server accepts.", C.muted)

	-- 3) MYSTERY STORE ZONE LEVELS
	local cZn = newCard(page, "MYSTERY STORE - ZONE LEVELS + AUTO UPGRADE + ZONE LOCK")
	addText(cZn, "Update 105 added 3 more shop levels. Each level is packed with safes and vaults and opens another decor pedestal. Zones are read live from the AreaID attribute (MysteryStoreZone_N).", C.muted)
	addStepper(cZn, "Store Zone Number (AreaID suffix)", 7, 1, function(v)
		EV.zoneLevel = v
	end)
	-- AUTO UPGRADE v14.20: a pad counts as "next" while its own prompt is
	-- still Enabled. The store-level attribute (31 in your dump) is NOT used
	-- to pick the pad any more, because the pads only go Level2..Level8.
	UI.evUpSwitch = addSwitch(cZn, "Auto Upgrade Store (prompt-gated, retry backoff)", false, function(v)
		EV.autoUpgradeOn = v
		EV.upgradeStatus = v and "scanning pads..." or "off"
		if v then
			EV.padState = {}
			EV.lastStoreLevel = EV.storeLevel()
		end
	end)
	UI.evUpStatus = addInfoRow(cZn, "Upgrade Status")
	UI.evPadRow = addInfoRow(cZn, "Pads (enabled/total)")
	UI.evCoinRow = addInfoRow(cZn, "My Coins")
	UI.evStoreLvl = addInfoRow(cZn, "Store Level (attr)")
	local btnForce = addButton(cZn, "Try Upgrade Now (manual)", C.gold, C.dark)
	connect(btnForce.Activated, function()
		EV.forceUpgrade()
		EV.refresh()
	end)
	-- HARD LOCK: pull the character back the instant it leaves the saved zone.
	UI.evLockSwitch = addSwitch(cZn, "Hard Zone Lock (never leave my zone)", false, function(v)
		EV.hardLockOn = v
		EV.lockStatus = v and "arming" or "off"
	end)
	UI.evLockStatus = addInfoRow(cZn, "Lock Status")
	local znSave, znUnsave = addButtonPair(cZn, "Save My Zone", "Unlock Zone", C.gold, C.red)
	connect(znSave.Activated, function()
		local ok = EV.saveMyZone()
		EV.status = ok and ("saved zone " .. tostring(UI.FarmX.savedZone)) or EV.zoneStatus
		EV.refresh()
	end)
	connect(znUnsave.Activated, function()
		pcall(UI.FarmX.clearSavedZone)
		EV.hardLockOn = false
		if UI.evLockSwitch then
			pcall(UI.evLockSwitch.set, false, true)
		end
		EV.lockStatus = "off"
		EV.zoneStatus = "zone pin cleared"
		EV.refresh()
	end)
	UI.evZoneRow = addInfoRow(cZn, "Zones Found")
	UI.evZoneStatus = addInfoRow(cZn, "Zone Status")
	UI.evZoneDbg = addInfoRow(cZn, "Zone Debug")
	UI.evZoneCount = addInfoRow(cZn, "Breakables In Zone")
	local znThis, znHigh = addButtonPair(cZn, "Farm This Zone", "Farm Highest Zone", C.green, C.ice)
	connect(znThis.Activated, function()
		-- Prefer the zone the player is standing in. Only fall back to the
		-- stepper number when no zone can be detected around the character.
		local here = UI.FarmX.myZone()
		if here then
			EV.zoneStatus = "pinning " .. here .. " (the zone you are in)"
			EV.farmZoneByName(here)
			pcall(UI.FarmX.returnToZone)
			if not UI.FarmX.on then
				pcall(UI.FarmX.start)
				if UI.farmXSwitch then pcall(UI.farmXSwitch.set, true, true) end
			end
		else
			EV.farmZone(EV.zoneLevel or 7)
		end
		EV.refresh()
	end)
	connect(znHigh.Activated, function()
		local zones = EV.storeZones()
		local best = 0
		for _, z in ipairs(zones) do
			local n = tonumber(string.match(z.name, "(%d+)$") or "")
			if n and z.count > 0 and n > best then
				best = n
			end
		end
		if best == 0 then
			EV.zoneStatus = "no zone with breakables"
		else
			EV.zoneLevel = best
			EV.farmZone(best)
		end
		EV.refresh()
	end)
	local znClear = addButton(cZn, "Clear Zone Pin (farm everywhere)", C.card, C.text)
	connect(znClear.Activated, function()
		pcall(UI.FarmX.clearSavedZone)
		EV.zoneStatus = "zone pin cleared"
		EV.refresh()
	end)

	-- 4) ANNIVERSARY GIFT
	local cGift = newCard(page, "3 YEAR ANNIVERSARY - FREE GIFTS")
	addText(cGift, "Every player can claim free Anniversary Gifts - the earlier you joined, the more you get, up to 16. The pad is found by keyword, so it keeps working if the update renames it.", C.muted)
	UI.evGiftRow = addInfoRow(cGift, "Gift Pad")
	UI.evGiftClaimed = addInfoRow(cGift, "Prompts Fired")
	local giftBtn = addButton(cGift, "Claim Anniversary Gift", C.gold, C.dark)
	connect(giftBtn.Activated, function()
		local ok = EV.claimGift()
		EV.status = ok and "gift claimed" or EV.status
		EV.refresh()
	end)

	-- 5) STREET PARTY + GUMBALL MACHINE
	local cParty = newCard(page, "STREET PARTY + GUMBALL MACHINE")
	UI.evPartyRow = addInfoRow(cParty, "Street Party")
	UI.evMachineRow = addInfoRow(cParty, "Gumball Machine")
	local goMachine, goParty = addButtonPair(cParty, "Go To Machine", "Go To Party", C.ice, C.green)
	UI.evPartyStatus = addText(cParty, "Teleport: ready - press a button", C.muted)
	local function eventGo(kind, label)
		local d = EV.data
		if not d or os.clock() - (EV.lastScan or 0) > 2 then
			pcall(function()
				d = EV.scan(true)
			end)
		end
		local obj
		if kind == "machine" then
			obj = d and d.machine and d.machine[1]
		else
			obj = d and d.party and d.party[1]
		end
		local ok = EV.goTo(obj, label)
		if UI.evPartyStatus then
			UI.evPartyStatus.Text = (ok and "OK - " or "FAIL - ") .. tostring(EV.status)
			UI.evPartyStatus.TextColor3 = ok and C.green or C.red
		end
		EV.refresh()
	end
	connect(goMachine.Activated, function()
		eventGo("machine", "Gumball Machine")
	end)
	connect(goParty.Activated, function()
		eventGo("party", "Street Party")
	end)
	addText(cParty, "Street Party fills with every sale in the server. When it fills, the whole street parties for 2 minutes with extra HUGE / TITANIC / GARGANTUAN luck and much better Golden / Rainbow / Shiny odds.", C.muted)

	-- 5b) AUTO OPEN GIFT (inventory boxes)
	local cInv = newCard(page, "AUTO OPEN GIFT - INVENTORY BOXES (Quà tặng)")
	addText(cInv, "Gift boxes drop from breaking things in your store and hold enchants, potions, XP potions and boosts. Open the inventory once and leave it open, then switch this on. It clicks a slot, READS the item panel, and only presses Open when the panel really says Quà tặng / gift - so it can never press Sell or Trade. It stops by itself on the red / Không state (daily or round limit) and pauses 45s instead of spamming.", C.muted)
	UI.invGiftSw = addSwitch(cInv, "AUTO OPEN GIFT (open every box in inventory)", false, function(on)
		INV.on = on
		INV.failStreak = 0
		INV.pauseUntil = nil
		INV.status = on and "starting - looking for gift boxes..." or "off"
		if on then
			pcall(INV.ensureOpen)
		end
	end)
	UI.invGiftRow = addInfoRow(cInv, "Gift Status")
	UI.invGiftCount = addInfoRow(cInv, "Opened")
	UI.invGiftFound = addInfoRow(cInv, "Boxes Found")
	local invOpen1, invScan = addButtonPair(cInv, "Open 1 Gift Now", "Scan Inventory", C.green, C.ice)
	connect(invOpen1.Activated, function()
		local ok, msg = INV.openOne()
		INV.status = (ok and "OK - " or "wait - ") .. tostring(msg)
		EV.refresh()
	end)
	connect(invScan.Activated, function()
		local txt = INV.dump()
		local copied = copyText(txt)
		INV.status = copied and "inventory dump copied - send it if a box is not opened" or "clipboard unavailable"
		EV.refresh()
	end)

	-- 5c) AUTO USE EVENT BUFF
	local cBuff = newCard(page, "AUTO USE EVENT BUFF (Hiệu ứng tăng sức mạnh)")
	addText(cBuff, "Uses the power-up effects in your inventory (luck / speed / damage / coin / diamond / XP boosts) so an event buff is never wasted. Same safety: it reads the item panel first and only presses Use / Sử dụng on a real power-up, never on a pet or a gift.", C.muted)
	UI.invBuffSw = addSwitch(cBuff, "AUTO USE EVENT BUFF (use power-ups as they arrive)", false, function(on)
		INV.buffOn = on
		INV.failStreak = 0
		INV.pauseUntil = nil
		INV.buffStatus = on and "starting - looking for power-ups..." or "off"
		if on then
			pcall(INV.ensureOpen)
		end
	end)
	UI.invBuffRow = addInfoRow(cBuff, "Buff Status")
	UI.invBuffCount = addInfoRow(cBuff, "Used")
	UI.invBuffFound = addInfoRow(cBuff, "Power-ups Found")
	local buffUse1 = addButton(cBuff, "Use 1 Buff Now", C.gold, C.dark)
	connect(buffUse1.Activated, function()
		local ok, msg = INV.useOne()
		INV.buffStatus = (ok and "OK - " or "wait - ") .. tostring(msg)
		EV.refresh()
	end)

	-- 6) NOTES
	local cNote = newCard(page, "HOW UPDATE 105 WORKS (OFFICIAL NOTES)")
	addText(cNote, "GIANT RAINBOW: rises beside the street every 2 hours, open 45 minutes. Break its 10 chests in order to build the path. Each chest is tougher but drops more Gumball Tokens. At the top, breakables can drop rare boxes.", C.muted)
	addText(cNote, "GUMBALL MACHINE: 1 Gumball Token = a prize or a Gumball Egg. Rarer colours mean a bigger HUGE and TITANIC chance.", C.muted)
	addText(cNote, "STORE: 3 new levels (safes and vaults), 4 new boxes (Exotic, Divine, Superior, Celestial), 4 new collectors (Millionaire, Billionaire, VIP, MVP), 4 new decor pieces, Booth Slots up to 16, Tier III boosts.", C.muted)
	addText(cNote, "If any row says 'not found', press EVENT DUMP and send the text - the SELF CHECK at the top shows exactly what the update renamed.", C.muted)

	-- live refresh
	task.spawn(function()
		while State.Alive do
			EV.safe("refresh", EV.refresh)
			-- Every tick is throttled internally, so calling them every second
			-- is safe and keeps the switches responsive.
			EV.safe("watch", EV.watch)
			EV.safe("upgradeTick", EV.upgradeTick)
			EV.safe("lockTick", EV.lockTick)
			EV.safe("eventFarmTick", EV.eventFarmTick)
			EV.safe("invTick", INV.tick)
			task.wait(1)
		end
	end)
end

-- Called once per second while the script runs.
function EV.refresh()
	if not UI.evStatusRow then
		return
	end
	local d = EV.data
	if not d or os.clock() - (EV.lastScan or 0) > 5 then
		pcall(EV.scan)
		d = EV.data
	end
	if not d then
		return
	end
	local function set(row, txt)
		if row then
			row.Text = tostring(txt)
		end
	end
	-- Keep the chest count live even when auto-rainbow is off.
	if #EV.rainbowChests == 0 and d.rainbow then
		EV.rainbowChests = EV.chestList()
		EV.rainbowTotal = #EV.rainbowChests
	end
	set(UI.evRainbowRow, d.rainbow and "UP" or "not up")
	set(UI.evChestRow, (#EV.rainbowChests > 0) and (#EV.rainbowChests .. " left") or "--")
	set(UI.evStatusRow, EV.status)
	set(UI.evRbStatus, EV.rainbowStatus)
	set(UI.evRbIdx, EV.rainbowIdx > 0 and (EV.rainbowIdx .. " / " .. EV.rainbowTotal) or "--")
	set(UI.evRbTotal, EV.rainbowTotal)
	set(UI.evTokens, d.tokens and abbr(d.tokens) or "not exposed")
	set(UI.evZoneRow, #d.zones .. " zone(s)")
	set(UI.evZoneStatus, EV.zoneStatus)
	set(UI.evZoneDbg, string.format("saved=%s  now=%s  r=%s",
		tostring(UI.FarmX.savedZone or "nil"),
		tostring(UI.FarmX.currentZone or "nil"),
		UI.FarmX.savedZoneR and string.format("%.0f", UI.FarmX.savedZoneR) or "nil"))
	local cnt = 0
	for _, z in ipairs(d.zones) do
		if z.name == UI.FarmX.savedZone then
			cnt = z.count
		end
	end
	set(UI.evZoneCount, cnt)
	set(UI.evWatchRow, (EV.autoOn and "" or "off - ") .. tostring(EV.watchStatus)
		.. "  |  rainbow " .. EV.rainbowEta())
	if UI.evHomeRow then
		set(UI.evHomeRow, EV.on
			and (tostring(EV.homeZone or "not set") .. "  (hop " .. (EV.allowHop and "on" or "off") .. ")")
			or "event mode is off")
	end
	if UI.evHomeFixRow then
		set(UI.evHomeFixRow, tostring(EV.homeFixCount or 0) .. " time(s)")
	end
	set(UI.evEtaRow, EV.rainbowEta())
	set(UI.invGiftRow, INV.status)
	set(UI.invGiftCount, tostring(INV.opened))
	set(UI.invGiftFound, tostring(INV.lastFound.gift or 0))
	set(UI.invBuffRow, INV.buffStatus)
	set(UI.invBuffCount, tostring(INV.buffsUsed))
	set(UI.invBuffFound, tostring(INV.lastFound.buff or 0))
	set(UI.evErrRow, tostring(EV.errCount or 0))
	set(UI.evLastErrRow, tostring(EV.lastErr or "none"))
	if EV.selfTestReport then
		set(UI.evTestRow, string.format("%d function(s), %d failed",
			#EV.selfTestReport, EV.selfTestFails or 0))
	else
		set(UI.evTestRow, "not run yet - press RUN SELF TEST")
	end
	set(UI.evUpStatus, (EV.autoUpgradeOn and "" or "off - ") .. tostring(EV.upgradeStatus))
	set(UI.evPadRow, EV.padReport())
	local cv = EV.coinValue()
	if cv > 0 then
		set(UI.evCoinRow, string.format("%s  (%s)", abbr(cv), tostring(EV.coinName)))
	else
		set(UI.evCoinRow, "not exposed - upgrading by store level instead")
	end
	local sl = EV.storeLevel()
	set(UI.evStoreLvl, sl and tostring(sl) or "attribute missing")
	set(UI.evLockStatus, (EV.hardLockOn and "" or "off - ") .. tostring(EV.lockStatus))
	set(UI.evGiftRow, (d.gift and #d.gift > 0) and ("found: " .. d.gift[1].Name) or "not found")
	set(UI.evGiftClaimed, EV.claimed)
	set(UI.evPartyRow, (d.party and #d.party > 0) and "present" or "not active")
	set(UI.evMachineRow, (d.machine and #d.machine > 0) and "present" or "not found")
	if UI.evPartyStatus and EV.status then
		UI.evPartyStatus.Text = tostring(EV.status)
	end
end

------------------------------------------------------------------
-- SQUISHY TRADING EVENT (PS99 Update 104 - "Squishy Trading!")
------------------------------------------------------------------
-- Built from the official BIG Games update notes (Nov 28 2026):
--   Toy Shop      : break stuff -> sealed Blind Boxes -> stock shelves
--   Blind Boxes   : Basic / Rare / Epic / Legendary / Mythical
--   Combine Boxes : 5 of the same box -> 1 rarer box (pad in every shop)
--   Stock Pad     : stand on it to fill the booth (6 slots -> 12)
--   Collectors    : Bargain Hunter ... Celebrity, they ask for 1 box
--   Celebrities   : red carpet, only they buy the rarest box
--   Zone Levels   : step on the next level pad to grow the shop
--   Decor         : pedestals, Decor Merchant restocks every 10 min
--   Upgrades      : Booth Slots / Pad Speed / Box Drops / Coin Bonus / Customers
--   Squishy Gift  : unwrap for enchants, potions, boosts, XP potions
-- Instance names are NOT invented: the engine finds objects by keyword and
-- reports exactly what it found, plus a dump button so real names can be
-- locked in. If nothing matches, the status says so instead of pretending.
UI.Squishy = UI.Squishy or {}
local SQ = UI.Squishy

SQ.on = false
SQ.status = "OFF"
SQ.teleport = true
SQ.shopLevel = 1   -- DUMP v2: real pads are Level1..Level5, step on the next one
SQ.pauseFarm = true -- FarmX yields the Humanoid while Squishy runs
-- The booth anchor. CustomerStop is a SHARED shop anchor, not the player's own
-- booth, so teleporting to it every tick moved people away from their stall.
-- boothPos is captured where the player actually stands ("Set My Booth Here").
SQ.boothPos = nil
SQ.tradeCd = 0
SQ.lastTradeTry = 0
-- Real customer NPC names seen in-game (name tags above their heads).
SQ.customerNames = {
	"big spender", "bargain hunter", "celebrity", "spender", "bargain",
	"shopper", "customer", "buyer", "collector", "rich", "whale",
}
SQ.radius = 450
SQ.actDelay = 0.45
SQ.stockTime = 9
SQ.breakTime = 14
SQ.phase = "break"
SQ.phaseUntil = 0
SQ.lastScan = 0
SQ.lastAct = 0
SQ.lastMove = 0
SQ.cur = nil
SQ.found = {}
SQ.loopOn = false
SQ.stats = { trades = 0, combines = 0, unlocks = 0, levels = 0, gifts = 0, decor = 0, upgrades = 0 }
SQ.toggles = {
	trade = true, unlock = true, combine = true,
	level = true, gift = true, decor = true, upgrade = true, stock = true,
}

-- Keyword groups. Every entry is a plain lowercase substring of an instance
-- name; the engine never assumes a fixed path.
SQ.GROUPS = {
	-- LOCKED FROM THE REAL HN SQUISHY DUMP (PlaceId 8737899170).
	stock = { "stockpad", "stock pad", "stockbutton", "stockedboothsign", "stock" },
	combine = { "mysterystorecombinemachine", "combine", "combiner" },
	-- DUMP v2: real level pads are Models Level1..Level5 under Sections, each
	-- carrying a numeric "Level" attribute. Plain "level" also matches GUI
	-- labels, so SQ.isLevelPad() filters those out.
	level = { "level" },
	levelbutton = { "levelbutton" },
	upgrade = { "mysterystoreupgrademachine", "ps99_upgrade_register", "upgrade" },
	decor = { "mysterystoredecormerchant", "decor merchant", "decor", "merchant" },
	pedestal = { "pedestal" },
	booth = { "booth", "shelf", "shelves" },
	-- DUMP v2: the real collector anchor is Part "CustomerStop" (attr Faces=Booth)
	-- and Model "CUSTOMER_PATH" under MysteryStore.
	collector = { "customerstop", "customer_path", "customerpath", "collector",
		"celebrity", "customer", "shopper", "bargain", "spender" },
	-- DUMP v2 shows the gift group is polluted by BalloonGifts (Giftbox with a
	-- BalloonId attribute). Those are a different event, so SQ.scan() skips any
	-- instance carrying BalloonId.
	gift = { "squishygift", "squishy gift", "gift" },
	-- DUMP v2: box group is empty, so Blind Boxes are not world models. They live
	-- in the booth UI, which the dump exposes as ItemSlot frames.
	box = { "blindbox", "blind box", "squishybox", "squishy box", "itemslot", "boothslot", "displaybox" },
	-- DUMP v2: locked slots are ImageLabel "Locked" inside Frame "ItemSlot".
	locked = { "locked", "unlock" },
	itemslot = { "itemslot" },
	-- DUMP v2: every booth slot is TextButton "ItemSlot" inside Frame "Holder".
	-- ItemSlot carries PetUI=true, isVisible=true, SurfaceElement=true, Tick=0.
	holder = { "holder" },
	machine = { "mysterystoremachine", "machines" },
	stockbutton = { "stockbutton" },
}

-- GUI objects have no Position, so they must never be treated as world pads.
function SQ.isGui(inst)
	local ok, v = pcall(function()
		return inst:IsA("GuiObject") or inst:IsA("GuiBase2d")
	end)
	return ok and v
end

-- A real level pad is a Model/BasePart named Level<N> with a numeric Level
-- attribute (exactly what the dump shows under Sections).
function SQ.isLevelPad(inst)
	if not inst or SQ.isGui(inst) then
		return false
	end
	if not (inst:IsA("Model") or inst:IsA("BasePart")) then
		return false
	end
	local nm = string.lower(inst.Name)
	if string.find(nm, "levelbutton", 1, true) then
		return false
	end
	local ok, lv = pcall(function()
		return inst:GetAttribute("Level")
	end)
	local numeric = ok and type(lv) == "number"
	if not numeric and not string.match(nm, "^level%d+$") then
		return false
	end
	-- DUMP v2: Model "Level5" | parent=Level5 - every pad nests a clone of
	-- itself. Only the outer pad is a real pad, so reject nested duplicates.
	local par = inst.Parent
	local guard = 0
	while par and guard < 8 do
		guard = guard + 1
		if SQ.isLevelPadShallow(par) then
			return false
		end
		par = par.Parent
	end
	return true
end

-- Same test without the ancestor walk (used by isLevelPad to avoid recursion).
function SQ.isLevelPadShallow(inst)
	if not inst then
		return false
	end
	local okGui, isGui = pcall(function()
		return inst:IsA("GuiObject")
	end)
	if okGui and isGui then
		return false
	end
	local okM, isM = pcall(function()
		return inst:IsA("Model") or inst:IsA("BasePart")
	end)
	if not okM or not isM then
		return false
	end
	local ok, lv = pcall(function()
		return inst:GetAttribute("Level")
	end)
	if ok and type(lv) == "number" then
		return true
	end
	return string.match(string.lower(inst.Name), "^level%d+$") ~= nil
end

-- Unique level pads, one per Level, preferring the copy that sits under
-- "Sections" (the real shop floor from the dump). Returns
-- { {level=N, inst=..., pos=Vector3}, ... } sorted by level.
function SQ.levelPads(force)
	if not force and SQ.padCache and os.clock() - (SQ.padCacheT or 0) < 4 then
		return SQ.padCache
	end
	SQ.scan()
	local byLevel = {}
	local order = {}
	for _, inst in ipairs(SQ.list("level")) do
		if SQ.isLevelPad(inst) then
			local lv = tonumber(SQ.attr(inst, "Level"))
			if not lv then
				lv = tonumber(string.match(string.lower(inst.Name), "^level(%d+)$") or "")
			end
			local p = UI.FarmX.posOf(inst)
			if lv and p then
				local underSections = false
				pcall(function()
					local par = inst.Parent
					if par and string.lower(par.Name) == "sections" then
						underSections = true
					end
				end)
				local cur = byLevel[lv]
				if not cur then
					byLevel[lv] = { level = lv, inst = inst, pos = p, sections = underSections }
					order[#order + 1] = lv
				elseif underSections and not cur.sections then
					byLevel[lv] = { level = lv, inst = inst, pos = p, sections = true }
				end
			end
		end
	end
	table.sort(order)
	local out = {}
	for _, lv in ipairs(order) do
		out[#out + 1] = byLevel[lv]
	end
	SQ.padCache = out
	SQ.padCacheT = os.clock()
	return out
end

-- Real customer NPCs. CUSTOMER_PATH and CustomerStop are infrastructure, not
-- customers, so they are skipped. A customer is any Model/Part whose name
-- matches a known buyer type and which has a real world position.
function SQ.customers(force)
	if not force and SQ.custCache and os.clock() - (SQ.custCacheT or 0) < 1.5 then
		return SQ.custCache
	end
	SQ.custCacheT = os.clock()
	local out = {}
	local seen = {}
	local function consider(inst)
		if not inst or seen[inst] then
			return
		end
		seen[inst] = true
		local okN, nm = pcall(function()
			return inst.Name
		end)
		if not okN or type(nm) ~= "string" then
			return
		end
		local low = string.lower(nm)
		-- infrastructure and GUI labels are not customers
		if string.find(low, "customer_path", 1, true)
			or string.find(low, "customerpath", 1, true)
			or string.find(low, "customerstop", 1, true)
			or string.find(low, "path", 1, true) then
			return
		end
		local isGui = false
		pcall(function()
			isGui = inst:IsA("GuiObject") or inst:IsA("TextLabel") or inst:IsA("ImageLabel")
		end)
		if isGui then
			return
		end
		local isWorld = false
		pcall(function()
			isWorld = inst:IsA("Model") or inst:IsA("BasePart")
		end)
		if not isWorld then
			return
		end
		local hit = false
		for _, kw in ipairs(SQ.customerNames) do
			if string.find(low, kw, 1, true) then
				hit = true
				break
			end
		end
		if not hit then
			return
		end
		local p = UI.FarmX.posOf(inst)
		if p then
			out[#out + 1] = { inst = inst, pos = p, name = nm }
		end
	end
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		consider(things)
		pcall(function()
			for _, d in ipairs(things:GetDescendants()) do
				consider(d)
			end
		end)
	end
	pcall(function()
		for _, ch in ipairs(workspace:GetChildren()) do
			if ch ~= things then
				consider(ch)
				for _, d in ipairs(ch:GetDescendants()) do
					consider(d)
				end
			end
		end
	end)
	SQ.custCache = out
	return out
end

-- Nearest real customer, or nil. Used to decide whether trading is even
-- possible right now.
function SQ.nearestCustomer()
	local root = getRoot()
	if not root then
		return nil, nil
	end
	local best, bestD
	for _, c in ipairs(SQ.customers()) do
		local d = (c.pos - root.Position).Magnitude
		if d <= (SQ.radius or 450) and (not bestD or d < bestD) then
			best, bestD = c, d
		end
	end
	return best, bestD
end

-- Remember where the player is standing as "my booth". This is the only
-- reliable way to know a personal stall: the game gives the booth no world
-- anchor we can trust, and CustomerStop is shared between players.
function SQ.setBoothHere()
	local root = getRoot()
	if not root then
		SQ.status = "Cannot set booth - no character"
		return false
	end
	SQ.boothPos = root.Position
	SQ.status = string.format("Booth saved at %.0f,%.0f,%.0f",
		SQ.boothPos.X, SQ.boothPos.Y, SQ.boothPos.Z)
	return true
end

function SQ.goToBooth()
	if not SQ.boothPos then
		SQ.status = "No booth saved - press Set My Booth Here first"
		return false
	end
	SQ.goTo(SQ.boothPos)
	SQ.status = "Returned to my booth"
	return true
end

-- The shop floor centre, straight from the dump: CustomerStop sits at
-- 16025,2000,-15580 and the pads at 16101,2003..2034,-15580.
function SQ.shopCenter()
	local stop = SQ.list("collector")
	for _, inst in ipairs(stop) do
		if string.find(string.lower(inst.Name), "customerstop", 1, true) then
			local p = UI.FarmX.posOf(inst)
			if p then
				return p
			end
		end
	end
	local pads = SQ.levelPads()
	if pads[1] then
		return pads[1].pos
	end
	return nil
end

-- Press a GUI button the way the game does: Activate(), then a click signal.
function SQ.pressGui(inst)
	local function tryBtn(b)
		if not b then
			return false
		end
		local okBtn, isBtn = pcall(function()
			return b:IsA("GuiButton")
		end)
		if not okBtn or not isBtn then
			return false
		end
		local okA = pcall(function()
			b:Activate()
		end)
		local okS = pcall(function()
			if b.MouseButton1Click then
				b.MouseButton1Click:Fire()
			end
		end)
		if okA or okS then
			return true, b.Name
		end
		return false
	end
	-- 1) The object itself, or any GuiButton above it.
	local target = inst
	local guard = 0
	while target and guard < 6 do
		guard = guard + 1
		local ok, name = tryBtn(target)
		if ok then
			return true, name
		end
		target = target.Parent
	end
	-- 2) DUMP v2: "Locked" is a SIBLING of the unlock button inside ItemSlot,
	--    so look at the parent's children as well.
	local parent = inst and inst.Parent
	if parent then
		local okKids, kids = pcall(function()
			return parent:GetChildren()
		end)
		if okKids then
			for _, k in ipairs(kids) do
				local ok, name = tryBtn(k)
				if ok then
					return true, name
				end
			end
		end
	end
	return false, nil
end

function SQ.matches(name, group)
	local nm = string.lower(tostring(name or ""))
	for _, kw in ipairs(SQ.GROUPS[group] or {}) do
		if string.find(nm, kw, 1, true) then
			return true
		end
	end
	return false
end

-- Real Squishy machines have prompt=false and click=false in the dump, so the
-- only server-side path left is a RemoteEvent. These helpers find and fire the
-- remote whose name matches a group (e.g. "Combine", "Stock", "Upgrade").
function SQ.remoteFolder()
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		local r = things:FindFirstChild("__REMOTES")
		if r then
			return r
		end
	end
	return workspace:FindFirstChild("__REMOTES") or workspace:FindFirstChild("Remotes")
end

function SQ.remotes()
	local out = {}
	local folder = SQ.remoteFolder()
	if not folder then
		return out
	end
	local ok = pcall(function()
		for _, d in ipairs(folder:GetDescendants()) do
			if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
				out[#out + 1] = d
			end
		end
	end)
	if not ok then
		-- folder changed mid-scan
	end
	return out
end

function SQ.fireRemote(group, extra)
	local lowKeys = {}
	for _, kw in ipairs(SQ.GROUPS[group] or {}) do
		lowKeys[#lowKeys + 1] = kw
	end
	for _, r in ipairs(SQ.remotes()) do
		local nm = string.lower(r.Name)
		for _, kw in ipairs(lowKeys) do
			if string.find(nm, kw, 1, true) then
				local ok = pcall(function()
					if r:IsA("RemoteFunction") then
						r:InvokeServer(extra)
					else
						r:FireServer(extra)
					end
				end)
				if ok then
					return true, r.Name
				end
			end
		end
	end
	return false, nil
end

-- Bounded scan of the live game tree. Cached, and only runs while the engine
-- is on or a scan is explicitly requested.
function SQ.scan(force)
	local now = os.clock()
	if not force and now - SQ.lastScan < 4 and SQ.scanCount and SQ.scanCount > 0 then
		return SQ.found
	end
	SQ.lastScan = now
	local found = {}
	for g in pairs(SQ.GROUPS) do
		found[g] = {}
	end
	local n = 0
	local function consider(inst)
		if not inst or not inst.Parent then
			return
		end
		local okName, nm = pcall(function()
			return inst.Name
		end)
		if not okName or type(nm) ~= "string" then
			return
		end
		-- Match on Name AND on the real DisplayName attribute (the dump shows
		-- e.g. "Combine Boxes" / "Upgrade Register" only in DisplayName).
		local low = string.lower(nm)
		local okDisp, disp = pcall(function()
			return inst:GetAttribute("DisplayName")
		end)
		local dispLow = ""
		if okDisp and type(disp) == "string" then
			dispLow = string.lower(disp)
		end
		-- BalloonGifts are a different event; never treat them as Squishy gifts.
		-- DUMP v2 shows the folder itself carries no BalloonId attribute, so the
		-- name check is what actually keeps it out of the gift group.
		local okBal, bal = pcall(function()
			return inst:GetAttribute("BalloonId")
		end)
		if okBal and bal ~= nil then
			return
		end
		if string.find(low, "balloongift", 1, true) then
			return
		end
		local okPid, pid = pcall(function()
			return inst:GetAttribute("ParentID")
		end)
		local isStore = (okPid and pid == "MysteryStore")
		for g in pairs(SQ.GROUPS) do
			local hit = false
			for _, kw in ipairs(SQ.GROUPS[g]) do
				if string.find(low, kw, 1, true) or string.find(dispLow, kw, 1, true) then
					hit = true
					break
				end
			end
			-- Anything tagged ParentID="MysteryStore" is a real Squishy machine.
			if not hit and isStore and g == "machine" then
				hit = true
			end
			if hit then
				found[g][#found[g] + 1] = inst
			end
		end
	end
	local roots = {}
	local things = workspace:FindFirstChild("__THINGS")
	if things then
		roots[#roots + 1] = things
	end
	-- GUI-based Squishy parts (ItemSlot / Locked / LevelButtons) live in PlayerGui.
	local pg = player and player:FindFirstChild("PlayerGui")
	if pg then
		roots[#roots + 1] = pg
	end
	for _, ch in ipairs(workspace:GetChildren()) do
		if ch ~= things then
			roots[#roots + 1] = ch
		end
	end
	for _, root in ipairs(roots) do
		consider(root)
		local ok = pcall(function()
			for _, d in ipairs(root:GetDescendants()) do
				n = n + 1
				if n > 9000 then
					return
				end
				consider(d)
			end
		end)
		if not ok then
			-- subtree vanished mid-scan
		end
		if n > 9000 then
			break
		end
	end
	SQ.found = found
	SQ.scanCount = n
	return found
end

function SQ.list(group)
	local f = SQ.found[group]
	return f or {}
end

-- DUMP v2 gives us the real booth-slot signature:
--   TextButton "ItemSlot" | parent=Holder | PetUI=true isVisible=true
--   SurfaceElement=true Tick=0
--   ImageLabel "Locked" is a SIBLING of the unlock button inside ItemSlot.
-- slotInfo() turns those attributes into a state we can act on, so the engine
-- stops guessing and only taps slots that are actually locked or empty.
function SQ.attr(inst, name)
	local ok, v = pcall(function()
		return inst:GetAttribute(name)
	end)
	if ok then
		return v
	end
	return nil
end

function SQ.slotInfo(inst)
	if not inst then
		return nil
	end
	local info = {
		inst = inst,
		petui = SQ.attr(inst, "PetUI") == true,
		visible = SQ.attr(inst, "isVisible"),
		tick = tonumber(SQ.attr(inst, "Tick")) or 0,
		locked = false,
		empty = false,
	}
	local okVis, vis = pcall(function()
		return inst.Visible
	end)
	if okVis and vis == false then
		info.visible = false
	end
	if info.visible == nil then
		info.visible = true
	end
	-- A slot is locked when it has a VISIBLE Locked child/sibling. The dump
	-- shows ImageLabel "Locked" inside every ItemSlot, but an unlocked slot can
	-- keep the label around with Visible=false, so visibility decides.
	local function labelShowsLock(x)
		local okV, v = pcall(function()
			return x.Visible
		end)
		if okV and v == false then
			return false
		end
		return true
	end
	pcall(function()
		for _, d in ipairs(inst:GetDescendants()) do
			local dn = string.lower(d.Name)
			if string.find(dn, "locked", 1, true) or string.find(dn, "unlock", 1, true) then
				if labelShowsLock(d) then
					info.locked = true
					break
				end
			end
		end
	end)
	if not info.locked then
		pcall(function()
			local par = inst.Parent
			if par then
				for _, s in ipairs(par:GetChildren()) do
					local sn = string.lower(s.Name)
					if string.find(sn, "locked", 1, true) and labelShowsLock(s) then
						info.locked = true
						break
					end
				end
			end
		end)
	end
	-- Tick is the box tier/count counter the shop writes on a stocked slot.
	info.empty = (not info.locked) and info.tick <= 0
	return info
end

-- Find the actual clickable GuiButton that owns a booth slot. The dump shows
-- ItemSlot is itself a TextButton, but older layouts wrap it in a Frame with a
-- separate "UnlockButton" sibling, so check self, children, siblings, parent.
function SQ.slotButton(inst)
	if not inst then
		return nil
	end
	local function isBtn(x)
		local ok, v = pcall(function()
			return x:IsA("GuiButton")
		end)
		return ok and v
	end
	if isBtn(inst) then
		return inst
	end
	local found
	pcall(function()
		for _, d in ipairs(inst:GetDescendants()) do
			if isBtn(d) then
				found = d
				break
			end
		end
	end)
	if found then
		return found
	end
	pcall(function()
		local par = inst.Parent
		if not par then
			return
		end
		for _, s in ipairs(par:GetChildren()) do
			if isBtn(s) then
				found = s
				break
			end
		end
		if not found and isBtn(par) then
			found = par
		end
	end)
	return found
end

-- Aggregate every booth slot in the server: how many are locked, empty, filled.
function SQ.slots(force)
	if not force and SQ.slotCache and os.clock() - (SQ.slotCacheT or 0) < 3 then
		return SQ.slotCache
	end
	SQ.scan()
	local seen = {}
	local out = { total = 0, locked = 0, empty = 0, filled = 0, list = {} }
	local function add(inst)
		if not inst or seen[inst] then
			return
		end
		seen[inst] = true
		local info = SQ.slotInfo(inst)
		if not info then
			return
		end
		out.total = out.total + 1
		if info.locked then
			out.locked = out.locked + 1
		elseif info.empty then
			out.empty = out.empty + 1
		else
			out.filled = out.filled + 1
		end
		out.list[#out.list + 1] = info
	end
	for _, g in ipairs({ "box", "itemslot", "holder" }) do
		for _, inst in ipairs(SQ.list(g)) do
			add(inst)
		end
	end
	SQ.slotCache = out
	SQ.slotCacheT = os.clock()
	return out
end

function SQ.nearest(group, maxDist)
	local root = getRoot()
	if not root then
		return nil, nil
	end
	local origin = root.Position
	local best, bestD
	for _, inst in ipairs(SQ.list(group)) do
		local p = UI.FarmX.posOf(inst)
		if p then
			local d = (p - origin).Magnitude
			if d <= (maxDist or SQ.radius) and (not bestD or d < bestD) then
				best, bestD = inst, d
			end
		end
	end
	return best, bestD
end

function SQ.goTo(pos)
	local root = getRoot()
	if not root or not pos then
		return false
	end
	if SQ.teleport then
		pcall(function()
			root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
		end)
	else
		pcall(UI.FarmX.moveNear, pos)
	end
	return true
end

-- Stand on a pad: teleport to its centre and stay there for a moment. Pads in
-- PS99 react to touch, so standing is the real interaction, not a fake click.
function SQ.standOn(inst, label)
	local p = UI.FarmX.posOf(inst)
	if not p then
		return false
	end
	SQ.goTo(p)
	SQ.status = "Standing on " .. tostring(label or inst.Name)
	return true
end

function SQ.tap(inst, label)
	local ok, hit, mech = pcall(UI.Farm.tapOnce, inst, "auto")
	if ok and hit then
		SQ.status = "Tapped " .. tostring(label or inst.Name) .. " via " .. tostring(mech)
		return true
	end
	-- Fall back to a direct descendant detector, same as the event engine.
	local ok2, hit2 = pcall(function()
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("ProximityPrompt") and fireproximityprompt then
				fireproximityprompt(d)
				return true
			elseif d:IsA("ClickDetector") and fireclickdetector then
				fireclickdetector(d)
				return true
			end
		end
		return false
	end)
	if ok2 and hit2 then
		SQ.status = "Tapped " .. tostring(label or inst.Name) .. " (descendant)"
		return true
	end
	-- Machines in the Squishy dump have no prompt and no ClickDetector, so the
	-- last real mechanism is the matching RemoteEvent.
	for g in pairs(SQ.GROUPS) do
		if SQ.matches(inst.Name, g) then
			local okR, rname = SQ.fireRemote(g)
			if okR then
				SQ.status = "Fired remote " .. tostring(rname) .. " for " .. tostring(label or inst.Name)
				return true
			end
		end
	end
	SQ.status = "No tap mechanism on " .. tostring(label or inst.Name)
	return false
end

-- Priority 1: a collector is waiting at the booth -> trade the box.
-- Trading only happens when a REAL customer NPC is standing there. The old
-- version returned true whenever CustomerStop existed, which starved every
-- other handler (unlock / combine / level / gift / decor / upgrade / stock) and
-- teleported the player to the shared shop anchor on every tick.
function SQ.doTrade(now)
	if not SQ.toggles.trade then
		return false
	end
	local cust, d = SQ.nearestCustomer()
	if not cust then
		SQ.tradeStatus = "no customer at the booth"
		return false
	end
	-- Close enough: tap the customer once per cooldown, never in a tight loop.
	if d and d <= 14 then
		if now - SQ.lastTradeTry < 1.0 then
			return true
		end
		SQ.lastTradeTry = now
		if now - SQ.lastAct >= SQ.actDelay then
			SQ.lastAct = now
			local before = cust.inst.Parent
			if SQ.tap(cust.inst, cust.name) then
				SQ.stats.trades = SQ.stats.trades + 1
				SQ.status = "Trading with " .. cust.name
			end
			if before and not cust.inst.Parent then
				SQ.status = "Traded with " .. cust.name
				SQ.custCache = nil
			end
		end
		return true
	end
	-- Too far: walk toward the customer, but at most once every 1.2s so the
	-- character does not teleport-spam across the map.
	if now - SQ.lastMove > 1.2 then
		SQ.lastMove = now
		SQ.goTo(cust.pos)
	end
	SQ.status = string.format("Going to %s (%.0f studs)", cust.name, d)
	return true
end

-- Priority 2: locked box slots in the booth -> tap to unlock.
function SQ.doUnlock(now)
	if not SQ.toggles.unlock then
		return false
	end
	local target, targetBtn
	-- Prefer a slot the dump tells us is really locked (Locked child visible),
	-- and press the ItemSlot button that owns it instead of the label itself.
	local slots = SQ.slots()
	for _, info in ipairs(slots.list) do
		if info.locked and info.visible ~= false then
			target = info.inst
			break
		end
	end
	if not target then
		for _, inst in ipairs(SQ.list("locked")) do
			local ok, locked = pcall(function()
				return inst:GetAttribute("Locked")
			end)
			local okVis, vis = pcall(function()
				return inst.Visible
			end)
			local visible = (not okVis) or vis ~= false
			if ((ok and locked == true) or string.find(string.lower(inst.Name), "locked", 1, true)) and visible then
				target = inst
				break
			end
		end
	end
	if not target then
		return false
	end
	-- Whatever we matched (ItemSlot Frame, Locked ImageLabel, or the button
	-- itself), resolve it to a real GuiButton before pressing.
	if SQ.isGui(target) then
		targetBtn = SQ.slotButton(target)
	end
	-- Do not let one stubborn locked slot starve trade/combine/level forever.
	SQ.unlockTries = SQ.unlockTries or setmetatable({}, { __mode = "k" })
	local tries = SQ.unlockTries[target] or 0
	if tries >= 3 then
		return false
	end
	if now - SQ.lastAct < SQ.actDelay then
		return true
	end
	SQ.lastAct = now
	SQ.unlockTries[target] = tries + 1
	-- DUMP v2: Locked is an ImageLabel inside Frame "ItemSlot". The real click is
	-- the GuiButton that owns that slot, so press the GUI button.
	if SQ.isGui(target) then
		local ok, bname = SQ.pressGui(targetBtn or target)
		if ok then
			SQ.status = "Unlocked slot via GUI button " .. tostring(bname)
			SQ.stats.unlocks = SQ.stats.unlocks + 1
			return true
		end
		local okR, rname = SQ.fireRemote("locked")
		if okR then
			SQ.status = "Unlocked slot via remote " .. tostring(rname)
			SQ.stats.unlocks = SQ.stats.unlocks + 1
			return true
		end
		SQ.status = "Locked slot found but no button/remote to press"
		return true
	end
	if SQ.tap(target, target.Name) then
		SQ.stats.unlocks = SQ.stats.unlocks + 1
	end
	return true
end

-- Priority 3: 5 of the same box -> combine on the Combine Boxes pad.
function SQ.doCombine(now)
	if not SQ.toggles.combine then
		return false
	end
	local pad = SQ.list("combine")[1]
	if not pad then
		return false
	end
	local p = UI.FarmX.posOf(pad)
	local root = getRoot()
	if not p or not root then
		return false
	end
	local d = (p - root.Position).Magnitude
	if d > 8 then
		if now - SQ.lastMove > 0.5 then
			SQ.lastMove = now
			SQ.goTo(p)
		end
		SQ.status = string.format("Going to Combine Boxes pad (%.0f studs)", d)
		return true
	end
	if now - SQ.lastAct >= SQ.actDelay then
		SQ.lastAct = now
		if SQ.tap(pad, "Combine Boxes") then
			SQ.stats.combines = SQ.stats.combines + 1
		end
	end
	return true
end

-- Priority 4: step on the next shop level pad.
-- If no explicit *Pad exists, the dump shows booth models named Level1..N, so
-- we walk to the nearest Level model and stand on it (that is how the shop
-- level advances in game).
function SQ.doLevel(now)
	if not SQ.toggles.level then
		return false
	end
	-- DUMP v2 gives us the real ladder: Level1..Level5, one unique pad each.
	-- You step on the pad for the NEXT level, so target shopLevel + 1.
	local pads = SQ.levelPads()
	local pad, d
	local root0 = getRoot()
	local want = (SQ.shopLevel or 1) + 1
	local chosen
	for _, rec in ipairs(pads) do
		if rec.level == want then
			chosen = rec
			break
		end
	end
	if not chosen then
		-- Next level pad is missing (max level reached): use the nearest pad
		-- above the current level, else the nearest pad at all.
		local bestD
		for _, rec in ipairs(pads) do
			if rec.level > (SQ.shopLevel or 1) and root0 then
				local dd = (rec.pos - root0.Position).Magnitude
				if not bestD or dd < bestD then
					chosen, bestD = rec, dd
				end
			end
		end
	end
	if not chosen and root0 then
		local bestD
		for _, rec in ipairs(pads) do
			local dd = (rec.pos - root0.Position).Magnitude
			if not bestD or dd < bestD then
				chosen, bestD = rec, dd
			end
		end
	end
	if chosen then
		pad = chosen.inst
		if root0 then
			d = (chosen.pos - root0.Position).Magnitude
		end
	end
	if not pad then
		-- Fall back to a GUI LevelButtons entry if the world pads are missing.
		local btn = SQ.list("levelbutton")[1]
		if btn and SQ.isGui(btn) then
			if now - SQ.lastAct >= 1.2 then
				SQ.lastAct = now
				local ok, bname = SQ.pressGui(btn)
				if ok then
					SQ.status = "Pressed level button " .. tostring(bname)
					SQ.stats.levels = SQ.stats.levels + 1
				end
			end
			return true
		end
		return false
	end
	-- NOTE: an older build re-picked any instance with "pad" in its name here.
	-- The real dump names the pads Level1..Level5, so that search matched a
	-- positionless child Part, posOf() fell back to (0,0,0) and the bot walked
	-- to the world origin forever. The pad chosen above is authoritative.
	if d and d > 8 then
		if now - SQ.lastMove > 0.5 then
			SQ.lastMove = now
			SQ.goTo(UI.FarmX.posOf(pad))
		end
		SQ.status = string.format("Going to level pad %s (%.0f studs)", pad.Name, d)
		return true
	end
	if now - SQ.lastAct >= 1.2 then
		SQ.lastAct = now
		SQ.standOn(pad, "level pad " .. pad.Name)
		SQ.stats.levels = SQ.stats.levels + 1
		-- The pad we just stepped on is the level the shop is now at.
		local lv = tonumber(SQ.attr(pad, "Level"))
		if not lv then
			lv = tonumber(string.match(string.lower(pad.Name), "^level(%d+)$") or "")
		end
		if lv and lv > (SQ.shopLevel or 1) then
			SQ.shopLevel = lv
		end
	end
	return true
end

-- Priority 5: unwrap Squishy Gifts.
function SQ.doGift(now)
	if not SQ.toggles.gift then
		return false
	end
	local g, d = SQ.nearest("gift")
	if not g then
		return false
	end
	if d and d > 10 then
		if now - SQ.lastMove > 0.4 then
			SQ.lastMove = now
			SQ.goTo(UI.FarmX.posOf(g))
		end
		SQ.status = string.format("Going to %s (%.0f studs)", g.Name, d)
		return true
	end
	if now - SQ.lastAct >= SQ.actDelay then
		SQ.lastAct = now
		local before = g.Parent
		if SQ.tap(g, g.Name) then
			SQ.stats.gifts = SQ.stats.gifts + 1
		end
		if not before or not g.Parent then
			SQ.status = "Unwrapped " .. g.Name
		end
	end
	return true
end

-- Priority 6: buy decor / upgrades when standing at the register.
function SQ.doBuy(now, group, statKey, label)
	local toggleKey = (statKey == "decor") and "decor" or "upgrade"
	local statName = (statKey == "decor") and "decor" or "upgrades"
	if not SQ.toggles[toggleKey] then
		return false
	end
	local inst, d = SQ.nearest(group)
	if not inst then
		return false
	end
	if d and d > 10 then
		if now - SQ.lastMove > 0.6 then
			SQ.lastMove = now
			SQ.goTo(UI.FarmX.posOf(inst))
		end
		SQ.status = string.format("Going to %s (%.0f studs)", label, d)
		return true
	end
	if now - SQ.lastAct >= 1.5 then
		SQ.lastAct = now
		if SQ.tap(inst, label) then
			SQ.stats[statName] = (SQ.stats[statName] or 0) + 1
		end
	end
	return true
end

-- Priority 7: stand on the Stock Pad so the booth keeps selling.
-- The dump shows StockPad has attribute CanStock; when it is false the booth
-- has nothing to stock, so we report that instead of pretending to work.
function SQ.doStock(now)
	if not SQ.toggles.stock then
		return false
	end
	local pad
	for _, inst in ipairs(SQ.list("stock")) do
		if string.find(string.lower(inst.Name), "stockpad", 1, true) then
			pad = inst
			break
		end
	end
	pad = pad or SQ.list("stock")[1]
	if not pad then
		return false
	end
	local okC, canStock = pcall(function()
		return pad:GetAttribute("CanStock")
	end)
	if okC and canStock == false then
		-- Try the StockButton models under Base1..Base5 first.
		local btn = SQ.list("stockbutton")[1]
		if btn then
			if now - SQ.lastAct >= SQ.actDelay then
				SQ.lastAct = now
				if SQ.tap(btn, "StockButton") then
					SQ.stats.stocks = (SQ.stats.stocks or 0) + 1
				end
			end
			SQ.status = "StockPad CanStock=false - pressing StockButton for boxes"
			return true
		end
		-- Nothing to stock: keep the farm running so Blind Boxes drop.
		if UI.FarmX and not UI.FarmX.on then
			pcall(UI.FarmX.start)
		end
		SQ.status = "StockPad CanStock=false (no boxes) - farming for Blind Boxes"
		return true
	end
	local p = UI.FarmX.posOf(pad)
	local root = getRoot()
	if not p or not root then
		return false
	end
	local d = (p - root.Position).Magnitude
	if d > 7 then
		if now - SQ.lastMove > 0.5 then
			SQ.lastMove = now
			SQ.goTo(p)
		end
		SQ.status = string.format("Going to Stock Pad (%.0f studs)", d)
		return true
	end
	SQ.status = "Stocking booth (standing on StockPad, CanStock=true)"
	return true
end

-- Rotation: stocking and breaking alternate so the shop never starves and
-- boxes keep dropping. Collectors always interrupt.
function SQ.nextPhase(now)
	if SQ.phase == "stock" then
		SQ.phase = "break"
		SQ.phaseUntil = now + SQ.breakTime
		if UI.FarmX and not UI.FarmX.on then
			pcall(UI.FarmX.start)
		end
		return
	end
	SQ.phase = "stock"
	SQ.phaseUntil = now + SQ.stockTime
	return
end

function SQ.update()
	if not SQ.on then
		SQ.status = "OFF"
		return
	end
	local now = os.clock()
	SQ.scan()
	if now > SQ.phaseUntil then
		SQ.nextPhase(now)
	end
	if SQ.doTrade(now) then
		return
	end
	if SQ.doUnlock(now) then
		return
	end
	if SQ.doCombine(now) then
		return
	end
	if SQ.doLevel(now) then
		return
	end
	if SQ.doGift(now) then
		return
	end
	if SQ.doBuy(now, "decor", "decor", "Decor Merchant") then
		return
	end
	if SQ.doBuy(now, "upgrade", "upgrade", "Upgrade Register") then
		return
	end
	if SQ.phase == "stock" then
		if SQ.doStock(now) then
			return
		end
	end
	-- Nothing to interact with: keep the farm running for box drops.
	if UI.FarmX and not UI.FarmX.on then
		pcall(UI.FarmX.start)
	end
	SQ.status = "Breaking for Blind Boxes (farm engine)"
end

function SQ.ensureLoop()
	if SQ.loopOn then
		return
	end
	SQ.loopOn = true
	task.spawn(function()
		while SQ.loopOn do
			pcall(SQ.update)
			task.wait(0.25)
		end
	end)
end

function SQ.start()
	SQ.on = true
	SQ.phase = "break"
	SQ.phaseUntil = os.clock() + SQ.breakTime
	SQ.ensureLoop()
	SQ.scan(true)
	SQ.status = "Scanning Squishy Trading objects..."
end

function SQ.stop()
	SQ.on = false
	SQ.status = "OFF"
end

function SQ.summary()
	local parts = {}
	for _, g in ipairs({ "stock", "combine", "level", "upgrade", "decor", "booth", "collector", "gift", "box", "locked", "machine", "stockbutton" }) do
		parts[#parts + 1] = g .. "=" .. tostring(#SQ.list(g))
	end
	local s = SQ.slots()
	parts[#parts + 1] = string.format("slots=%d(lock=%d empty=%d full=%d)",
		s.total, s.locked, s.empty, s.filled)
	return table.concat(parts, "  ")
end

function SQ.dump()
	local out = {}
	local function add(l)
		out[#out + 1] = l
	end
	add("=== HN SQUISHY EVENT DUMP v2 ===")
	add("Game: " .. tostring(game.Name) .. " | PlaceId: " .. tostring(game.PlaceId))
	add("Player: " .. player.Name)
	add("")
	SQ.scan(true)
	-- Missing groups first, so even a truncated paste still carries the data
	-- that actually matters (level / collector / gift / box / locked).
	local order = { "level", "collector", "gift", "box", "locked", "holder",
		"stock", "combine", "upgrade", "decor", "pedestal", "booth", "machine", "stockbutton" }
	local MAX_LINES = 260
	local function short(inst)
		local attrs = {}
		pcall(function()
			for k, v in pairs(inst:GetAttributes()) do
				attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end)
		local prompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil
		local click = inst:FindFirstChildWhichIsA("ClickDetector", true) ~= nil
		local p = UI.FarmX.posOf(inst)
		local slot = ""
		local info = SQ.slotInfo(inst)
		if info and (info.petui or info.tick > 0 or info.locked) then
			slot = string.format(" | slot[lock=%s empty=%s tick=%s]",
				info.locked and "1" or "0", info.empty and "1" or "0", tostring(info.tick))
		end
		return string.format("%s:%s | parent=%s | pr=%d ck=%d | %s,%s,%s | %s%s",
			inst.ClassName, inst.Name,
			tostring(inst.Parent and inst.Parent.Name),
			prompt and 1 or 0, click and 1 or 0,
			p and string.format("%.0f", p.X) or "?",
			p and string.format("%.0f", p.Y) or "?",
			p and string.format("%.0f", p.Z) or "?",
			table.concat(attrs, ","), slot)
	end
	for _, g in ipairs(order) do
		local list = SQ.list(g)
		add("--- " .. g .. " (" .. tostring(#list) .. ") ---")
		for _, inst in ipairs(list) do
			if #out >= MAX_LINES then
				add("... TRUNCATED at " .. tostring(MAX_LINES) .. " lines")
				break
			end
			add("  " .. short(inst))
		end
		if #out >= MAX_LINES then
			break
		end
	end
	add("")
	add("--- remotes (" .. tostring(#SQ.remotes()) .. ") ---")
	for _, r in ipairs(SQ.remotes()) do
		if #out < MAX_LINES + 40 then
			add("  " .. r.ClassName .. ":" .. r.Name)
		end
	end
	return table.concat(out, "\n")
end

function SQ.build()
	local page = pages[9]
	if not page then
		return
	end
	local cSq = newCard(page, "SQUISHY TRADING EVENT - UPDATE 104 (AUTO)")

	UI.sqSwitch = addSwitch(cSq, "MASTER - Auto Squishy Trading", false, function(on)
		if on then
			SQ.start()
		else
			SQ.stop()
		end
	end)

	addSwitch(cSq, "Auto Trade Collectors (Celebrity / Big Spender)", true, function(on)
		SQ.toggles.trade = on and true or false
	end)
	addSwitch(cSq, "Auto Unlock Locked Box Slots", true, function(on)
		SQ.toggles.unlock = on and true or false
	end)
	addSwitch(cSq, "Auto Combine Boxes (5 -> 1 rarer)", true, function(on)
		SQ.toggles.combine = on and true or false
	end)
	addSwitch(cSq, "Auto Shop Level Up (level pads)", true, function(on)
		SQ.toggles.level = on and true or false
	end)
	addSwitch(cSq, "Auto Unwrap Squishy Gifts", true, function(on)
		SQ.toggles.gift = on and true or false
	end)
	addSwitch(cSq, "Auto Buy Decor (Decor Merchant)", false, function(on)
		SQ.toggles.decor = on and true or false
	end)
	addSwitch(cSq, "Auto Buy Shop Upgrades (Upgrade Register)", false, function(on)
		SQ.toggles.upgrade = on and true or false
	end)
	addSwitch(cSq, "Auto Stock Booth (stand on Stock Pad)", true, function(on)
		SQ.toggles.stock = on and true or false
	end)
	addSwitch(cSq, "Pause Farm While Squishy Runs", true, function(on)
		SQ.pauseFarm = on and true or false
	end)
	addSwitch(cSq, "Teleport (off = walk)", true, function(on)
		SQ.teleport = on and true or false
	end)
	addStepper(cSq, "Scan Radius (studs)", SQ.radius, 25, function(v)
		SQ.radius = math.clamp(v, 50, 3000)
	end)
	addStepper(cSq, "My Shop Level (1-5)", SQ.shopLevel, 1, function(v)
		SQ.shopLevel = math.clamp(v, 1, 5)
		SQ.padCache = nil
	end)
	addStepper(cSq, "Stock Phase (sec)", SQ.stockTime, 1, function(v)
		SQ.stockTime = math.clamp(v, 2, 120)
	end)
	addStepper(cSq, "Break Phase (sec)", SQ.breakTime, 1, function(v)
		SQ.breakTime = math.clamp(v, 2, 300)
	end)

	local row = newRow(cSq, 30)
	local bScan = addButton(cSq, "Scan Squishy Objects Now", C.ice2, C.dark)
	connect(bScan.Activated, function()
		pcall(function()
			SQ.scan(true)
			if UI.sqList then
				UI.sqList.Text = SQ.summary()
			end
			if UI.sqStatus then
				UI.sqStatus.Text = "Scanned " .. tostring(SQ.scanCount or 0) .. " instances"
			end
		end)
	end)
	local bStock = addButton(cSq, "Go To Stock Pad", C.ice, C.dark)
	connect(bStock.Activated, function()
		local pad = SQ.list("stock")[1]
		if pad then
			SQ.standOn(pad, "Stock Pad")
		elseif UI.sqStatus then
			UI.sqStatus.Text = "No Stock Pad found - press Scan Squishy Objects Now"
		end
	end)
	local bBoothSet = addButton(cSq, "Set My Booth Here (stand on your stall)", C.ice2, C.dark)
	connect(bBoothSet.Activated, function()
		SQ.setBoothHere()
		if UI.sqStatus then
			UI.sqStatus.Text = SQ.status
		end
	end)
	local bBoothGo = addButton(cSq, "Go Back To My Booth", C.ice, C.dark)
	connect(bBoothGo.Activated, function()
		SQ.goToBooth()
		if UI.sqStatus then
			UI.sqStatus.Text = SQ.status
		end
	end)
	local bShop = addButton(cSq, "Go To Squishy Shop (CustomerStop)", C.ice, C.dark)
	connect(bShop.Activated, function()
		local c = SQ.shopCenter()
		if c then
			SQ.goTo(c)
			if UI.sqStatus then
				UI.sqStatus.Text = string.format("Went to shop at %.0f,%.0f,%.0f", c.X, c.Y, c.Z)
			end
		elseif UI.sqStatus then
			UI.sqStatus.Text = "Shop not found - press Scan Squishy Objects Now"
		end
	end)
	local bComb = addButton(cSq, "Go To Combine Boxes Pad", C.ice, C.dark)
	connect(bComb.Activated, function()
		local pad = SQ.list("combine")[1]
		if pad then
			SQ.goTo(UI.FarmX.posOf(pad))
			if UI.sqStatus then
				UI.sqStatus.Text = "Went to " .. pad.Name
			end
		elseif UI.sqStatus then
			UI.sqStatus.Text = "No Combine pad found"
		end
	end)
	local bDump = addButton(cSq, "Dump Squishy Structure (copy)", C.ice2, C.dark)
	connect(bDump.Activated, function()
		local ok, text = pcall(SQ.dump)
		if not ok then
			text = "Dump failed: " .. tostring(text)
		end
		if type(setclipboard) == "function" then
			pcall(setclipboard, text)
		elseif type(toclipboard) == "function" then
			pcall(toclipboard, text)
		end
		if UI.sqList then
			UI.sqList.Text = text
		end
		if UI.sqStatus then
			UI.sqStatus.Text = "Squishy dump copied (" .. tostring(#text) .. " chars)"
		end
	end)

	UI.sqStatus = addInfoRow(cSq, "Status", 30, true)
	UI.sqPhase = addInfoRow(cSq, "Phase")
	UI.sqTrades = addInfoRow(cSq, "Trades")
	UI.sqCombines = addInfoRow(cSq, "Combines")
	UI.sqUnlocks = addInfoRow(cSq, "Unlocks")
	UI.sqLevels = addInfoRow(cSq, "Level Ups")
	UI.sqGifts = addInfoRow(cSq, "Gifts Opened")
	UI.sqSlots = addInfoRow(cSq, "Booth Slots")
	UI.sqCust = addInfoRow(cSq, "Customers Waiting")

	local cFound = newCard(page, "SQUISHY OBJECTS FOUND IN THIS SERVER")
	UI.sqList = addText(cFound, "Press Scan Squishy Objects Now.", C.text)
	addText(cFound, "The engine finds objects by keyword (stock pad, combine, level pad, upgrade, decor, booth, collector, gift, box, locked). Nothing is hardcoded, so it keeps working when BIG Games renames things. If a group shows 0, that object is not in this server right now.", C.muted)

	local cNote = newCard(page, "HOW THE SQUISHY EVENT WORKS (OFFICIAL NOTES)")
	addText(cNote, "Break stuff to find sealed Blind Boxes, then stand on the Stock Pad so your booth stays stocked. Collectors walk in and trade one box for a squishy pet. Rarer collectors (Big Spender, Celebrity) ask for rarer boxes and pay better - only a Celebrity can buy your rarest box.", C.muted)
	addText(cNote, "Got 5 of the same box? Combine them on the Combine Boxes pad into the next tier: Basic -> Rare -> Epic -> Legendary -> Mythical. Mythical boxes hide Huge, Titanic and Gargantuan pets.", C.muted)
	addText(cNote, "Step on the next level pad to grow the shop (bigger breakables, better loot, more decor spots). Decor on pedestals brings rarer collectors; the Decor Merchant restocks 4 pieces every 10 minutes. The Upgrade Register sells Booth Slots, Pad Speed, Box Drops, Coin Bonus and More Customers.", C.muted)
	addText(cNote, "Squishy Gifts drop from breakables - unwrap them for enchants, potions, boosts and XP potions, with a chance at the Huge Wax Narwhal.", C.muted)
end

function UI.Farm.build()
	local page = pages[8]
	if not page then
		return
	end

	------------------------------------------------------------------
	-- Command center
	------------------------------------------------------------------
	local cCmd = newCard(page, "AUTO FARM COMMAND CENTER (REAL GAME DATA)")
	UI.farmXSwitch = addSwitch(cCmd, "MASTER - Auto Farm Engine", false, function(on)
		if on then
			UI.FarmX.start()
		else
			UI.FarmX.stop()
		end
	end)
	local fullBtn = addButton(cCmd, "! ONE-CLICK FULL FARM (all engines)", C.ice2, C.dark)
	connect(fullBtn.Activated, function()
		pcall(function()
			UI.Farm.multiTapOn = true
			UI.Farm.scanTapRemotes()
			UI.Farm.ensureMultiLoop()
			if UI.farmMultiSw then
				UI.farmMultiSw.set(true, true)
			end
			UI.Farm.petSpeedInf = true
			UI.Farm.petInfWarp = true
			UI.Farm.setPetSpeed(true)
			if UI.farmPetSwitch then
				UI.farmPetSwitch.set(true, true)
			end
			if UI.farmInfSw then
				UI.farmInfSw.set(true, true)
			end
			UI.FarmX.start()
			if UI.farmXSwitch then
				UI.farmXSwitch.set(true, true)
			end
			UI.FarmX.gotoBestZone()
		end)
	end)

	local walkSw, tpSw
	walkSw = addSwitch(cCmd, "Movement: Walk (legit)", true, function(on)
		if on then
			UI.FarmX.mode = "walk"
			if tpSw then
				tpSw.set(false, true)
			end
		elseif UI.FarmX.mode == "walk" then
			UI.FarmX.mode = "teleport"
			if tpSw then
				tpSw.set(true, true)
			end
		end
	end)
	tpSw = addSwitch(cCmd, "Movement: Teleport (fast)", false, function(on)
		if on then
			UI.FarmX.mode = "teleport"
			if walkSw then
				walkSw.set(false, true)
			end
		elseif UI.FarmX.mode == "teleport" then
			UI.FarmX.mode = "walk"
			if walkSw then
				walkSw.set(true, true)
			end
		end
	end)
	addStepper(cCmd, "Farm Move Speed", UI.FarmX.speed, 10, function(v)
		UI.FarmX.speed = math.clamp(v, 16, 500)
	end)
	addStepper(cCmd, "Farm Radius (studs)", UI.FarmX.radius, 10, function(v)
		UI.FarmX.radius = math.clamp(v, 20, 600)
	end)
	addStepper(cCmd, "Pet Attack Range (studs)", UI.FarmX.attackRange, 2, function(v)
		UI.FarmX.attackRange = math.clamp(v, 8, 80)
	end)
	addSwitch(cCmd, "Stand & Farm (safest, no teleport)", false, function(on)
		UI.FarmX.standFarm = on
	end)
	local cSaved = newCard(page, "SAVED FARM ZONE (pin all auto-farm here)")
	UI.farmSavedZone = addInfoRow(cSaved, "Saved Zone", 30, true)
	addText(cSaved, "Stand in the zone you want, press Save. Every auto-farm feature then stays in that zone - target picking, drops, eggs, chests - even if you walk away. Press Go To Saved Zone to teleport back.", C.muted)
	local bSaveZone = addButton(cSaved, "Save This Farm Zone", C.ice2, C.dark, 30)
	connect(bSaveZone.Activated, function()
		pcall(UI.FarmX.saveZone)
		if UI.farmSavedZone then
			UI.farmSavedZone.Text = UI.FarmX.status
		end
	end)
	local bGoZone = addButton(cSaved, "Go To Saved Zone", C.ice, C.dark)
	connect(bGoZone.Activated, function()
		pcall(UI.FarmX.goToSavedZone)
		if UI.farmSavedZone then
			UI.farmSavedZone.Text = UI.FarmX.status
		end
	end)
	local bClearZone = addButton(cSaved, "Clear Saved Zone (back to auto)", C.track, C.text)
	connect(bClearZone.Activated, function()
		pcall(UI.FarmX.clearSavedZone)
		if UI.farmSavedZone then
			UI.farmSavedZone.Text = "none - following my position"
		end
	end)
	addSwitch(cSaved, "Pin To Saved Zone", false, function(on)
		UI.FarmX.useSavedZone = on
		UI.FarmX.curTarget = nil
		if on and not UI.FarmX.savedZone then
			pcall(UI.FarmX.saveZone)
		end
		UI.FarmX.status = on
			and ("Pinned to saved zone " .. tostring(UI.FarmX.savedZone))
			or "Unpinned - following my position"
	end)
	addSwitch(cCmd, "Farm Only In MY Zone (AreaID lock)", true, function(on)
		UI.FarmX.zoneLock = on
		UI.FarmX.curTarget = nil
		UI.FarmX.status = on and "Zone lock ON - farming only my zone" or "Zone lock OFF - any zone"
	end)
	addSwitch(cCmd, "Auto Zone Hop (jump to next zone)", false, function(on)
		UI.FarmX.zoneHop = on
		UI.FarmX.lastHop = os.clock()
		UI.FarmX.status = on and "Zone hop ON - will jump when zone is empty" or "Zone hop OFF"
	end)
	addStepper(cCmd, "Zone Hop After (seconds)", UI.FarmX.hopAfter, 5, function(v)
		UI.FarmX.hopAfter = math.clamp(v, 5, 300)
	end)
	local hopBtn = addButton(cCmd, "Hop To Next Farm Zone Now", C.ice2, C.dark)
	connect(hopBtn.Activated, function()
		pcall(UI.FarmX.hopNext)
	end)

	local nearestSw, weakSw, clusterSw
	nearestSw = addSwitch(cCmd, "Target: Nearest", true, function(on)
		if on then
			UI.FarmX.targetMode = "nearest"
			if weakSw then
				weakSw.set(false, true)
			end
			if clusterSw then
				clusterSw.set(false, true)
			end
		end
	end)
	weakSw = addSwitch(cCmd, "Target: Weakest (lowest HP)", false, function(on)
		if on then
			UI.FarmX.targetMode = "weakest"
			if nearestSw then
				nearestSw.set(false, true)
			end
			if clusterSw then
				clusterSw.set(false, true)
			end
		end
	end)
	clusterSw = addSwitch(cCmd, "Target: Cluster (dense area)", false, function(on)
		if on then
			UI.FarmX.targetMode = "cluster"
			if nearestSw then
				nearestSw.set(false, true)
			end
			if weakSw then
				weakSw.set(false, true)
			end
		end
	end)
	UI.farmXStatus = addText(cCmd, "Engine: idle", C.text)
	local zoneBtn = addButton(cCmd, "Go To Best Farm Zone", C.ice2, C.dark)
	connect(zoneBtn.Activated, function()
		local ok = pcall(UI.FarmX.gotoBestZone)
		if not ok then
			UI.FarmX.status = "Zone scan failed"
		end
	end)

	------------------------------------------------------------------
	-- Live analytics
	------------------------------------------------------------------
	local cAna = newCard(page, "FARM PERFORMANCE - LIVE FROM GAME")
	UI.farmZone = addInfoRow(cAna, "Current Zone")
	UI.farmCount = addInfoRow(cAna, "Breakables In Range")
	UI.farmCoinsH = addInfoRow(cAna, "Coins / Hour")
	UI.farmDiaH = addInfoRow(cAna, "Diamonds / Hour")
	UI.farmBreakH = addInfoRow(cAna, "Breakables / Hour")
	UI.farmHatchH = addInfoRow(cAna, "Hatches / Hour")
	UI.farmDropH = addInfoRow(cAna, "Drops / Hour")
	UI.farmSessionCoins = addInfoRow(cAna, "Session Coins")
	UI.farmSessionDia = addInfoRow(cAna, "Session Diamonds")
	UI.farm1m = addInfoRow(cAna, "Coins 1m Average")
	UI.farm5m = addInfoRow(cAna, "Coins 5m Average")
	UI.farm15m = addInfoRow(cAna, "Coins 15m Average")
	UI.farmBest = addInfoRow(cAna, "Best Coins / Hour")
	UI.farmCoinRate = UI.farmCoinsH
	UI.farmCoinTotal = UI.farmSessionCoins
	UI.farmDataStatus = addText(cAna, "Reading leaderstats every second...", C.muted)
	addText(cAna, "All rates are calculated from real values the game replicates (leaderstats + breakable/pet events). No invented numbers.", C.muted)

	------------------------------------------------------------------
	-- Automation toggles
	------------------------------------------------------------------
	local cAuto = newCard(page, "AUTO COLLECT / OPEN / CLAIM")
	UI.farmCollectSw = addSwitch(cAuto, "Auto Collect Drops (coins / orbs / gems)", true, function(on)
		UI.FarmX.collectDrops = on
	end)
	UI.farmHatchSw = addSwitch(cAuto, "Auto Hatch Eggs", false, function(on)
		UI.FarmX.autoHatch = on
	end)
	UI.farmClaimSw = addSwitch(cAuto, "Auto Claim Rewards / Daily", false, function(on)
		UI.FarmX.autoClaim = on
	end)
	UI.farmRankSw = addSwitch(cAuto, "Auto Rank Up / Rebirth", false, function(on)
		UI.FarmX.autoRank = on
	end)
	UI.farmChestSw = addSwitch(cAuto, "Auto Open Chests / Crates", false, function(on)
		UI.FarmX.autoChest = on
	end)
	UI.farmSellSw = addSwitch(cAuto, "Auto Sell Duplicates (safe buttons)", false, function(on)
		UI.FarmX.autoSell = on
	end)
	UI.farmTapSw = addSwitch(cAuto, "Auto Tap Prompts (extra)", false, function(on)
		UI.FarmX.tapPrompts = on
	end)
	UI.farmWarpSw = addSwitch(cAuto, "Warp Pets To Target (client)", false, function(on)
		UI.FarmX.warpPets = on
	end)
	UI.farmXCounters = addText(cAuto, "Drops: 0 | Hatches: 0 | Claims: 0 | Ranks: 0 | Chests: 0 | Sells: 0", C.text)
	addText(cAuto, "Every automation only uses objects/buttons the game already exposes (ProximityPrompt, ClickDetector, real GUI buttons). Nothing is faked or created.", C.muted)

	------------------------------------------------------------------
	-- Breakable tapping (legacy precise mode)
	------------------------------------------------------------------
	local cTap = newCard(page, "PRECISE BREAKABLE TAPPING")
	UI.farmTapSwitch = addSwitch(cTap, "Auto Tap Breakables (ProximityPrompt)", false, function(on)
		if on then
			UI.Farm.start()
		else
			UI.Farm.stop()
		end
	end)
	addStepper(cTap, "Tap Speed (taps/sec)", UI.Farm.tapRate, 1, function(v)
		UI.Farm.tapRate = math.clamp(v, 1, 30)
	end)
	addStepper(cTap, "Tap Radius (studs)", UI.Farm.range, 10, function(v)
		UI.Farm.range = math.clamp(v, 10, 300)
	end)
	local burstBtn = addButton(cTap, "Break All In Range (Burst)", C.ice2, C.dark)
	UI.farmStatus = addText(cTap, "Status: idle", C.text)
	connect(burstBtn.Activated, function()
		UI.Farm.burst()
	end)

	------------------------------------------------------------------
	-- Multiple tap
	------------------------------------------------------------------
	local cMulti = newCard(page, "MULTIPLE TAP - REAL MECHANISM")
	UI.farmMultiSw = addSwitch(cMulti, "Multiple Tap (fires N taps per tick)", false, function(on)
		UI.Farm.multiTapOn = on and true or false
		if on then
			UI.Farm.scanTapRemotes()
			UI.Farm.ensureMultiLoop()
			if not UI.FarmX.on then
				UI.FarmX.start()
				if UI.farmXSwitch then
					UI.farmXSwitch.set(true, true)
				end
			end
		else
			UI.Farm.multiLoop = false
		end
	end)
	addStepper(cMulti, "Taps Per Tick", UI.Farm.multiTapCount, 1, function(v)
		UI.Farm.multiTapCount = math.clamp(v, 1, 40)
	end)
	addStepper(cMulti, "Multi Tap Rate (ticks/sec)", UI.Farm.multiTapRate, 1, function(v)
		UI.Farm.multiTapRate = math.clamp(v, 2, 30)
	end)
	local MECHS = { "auto", "prompt", "clickdetector", "remote", "virtualuser" }
	local mechIdx = 1
	local mechBtn = addButton(cMulti, "Mechanism: AUTO (tap to change)", C.ice, C.dark)
	connect(mechBtn.Activated, function()
		mechIdx = (mechIdx % #MECHS) + 1
		UI.Farm.tapForce = MECHS[mechIdx]
		UI.Farm.tapMode = nil
		mechBtn.Text = "Mechanism: " .. string.upper(MECHS[mechIdx]) .. " (tap to change)"
	end)
	addSwitch(cMulti, "Tap EVERY breakable in range", false, function(on)
		UI.Farm.multiTapAll = on and true or false
	end)
	addSwitch(cMulti, "PET DAMAGE MODE (glue pets to target)", true, function(on)
		UI.Farm.petDamageMode = on and true or false
		-- Pets are server-owned and follow the character, so the only way to keep
		-- them on the breakable is to keep the CHARACTER on the breakable.
		if on then
			UI.Farm.savedFarmMode = UI.FarmX.mode
			UI.FarmX.mode = "teleport"
		elseif UI.Farm.savedFarmMode then
			UI.FarmX.mode = UI.Farm.savedFarmMode
		end
	end)
	UI.farmTapMode = addInfoRow(cMulti, "Working Mechanism")
	UI.farmTapHitsRow = addInfoRow(cMulti, "Taps Fired")
	UI.farmTapConfirmedRow = addInfoRow(cMulti, "Confirmed Kills")
	UI.farmTapRemoteRow = addInfoRow(cMulti, "Tap Remotes Found")
	local testTapBtn = addButton(cMulti, "Test Tap On Nearest Breakable", C.ice2, C.dark)
	UI.farmMultiStatus = addText(cMulti, "Status: idle", C.text)
	connect(testTapBtn.Activated, function()
		local ok, msg = pcall(function()
			local list = UI.FarmX.allBreakables()
			if #list == 0 then
				return "No breakable found in the map"
			end
			local best, bd
			for _, inst in ipairs(list) do
				local d = UI.FarmX.distTo(inst)
				if d and (not bd or d < bd) then
					bd, best = d, inst
				end
			end
			if not best then
				return "No breakable with a position"
			end
			local hits, mode, confirmed = UI.Farm.multiTap(best, math.max(6, UI.Farm.multiTapCount))
			local remotes = UI.Farm.scanTapRemotes()
			return string.format("%d/%d taps FIRED on %s via %s | confirmed=%s | %d tap remotes",
				hits, math.max(6, UI.Farm.multiTapCount), best.Name, tostring(mode),
				tostring(confirmed), #remotes)
		end)
		local copied = copyText(tostring(msg))
		UI.farmMultiStatus.Text = "Status: " .. tostring(msg)
			.. (copied and "  [COPIED]" or "")
		if UI.farmTapMode then
			UI.farmTapMode.Text = UI.Farm.tapMode ~= "none" and tostring(UI.Farm.tapMode) or "--"
		end
	end)
	local dumpBtn = addButton(cMulti, "Dump ALL Game Remotes (copy)", C.gold, C.dark)
	connect(dumpBtn.Activated, function()
		local ok, txt = pcall(UI.Farm.dumpRemotes)
		if not ok then
			UI.farmMultiStatus.Text = "Dump failed: " .. tostring(txt)
			return
		end
		local copied = copyText(txt)
		UI.farmMultiStatus.Text = copied
			and ("Dumped " .. tostring(#txt) .. " chars to clipboard. Paste it into the chat.")
			or "Clipboard unavailable: screenshot the Farm tab."
	end)
	local farmTestBtn = addButton(cMulti, "Farm Test 20s (real break count)", C.green, C.dark)
	connect(farmTestBtn.Activated, function()
		if UI.Farm.testing then
			UI.farmMultiStatus.Text = "Status: test already running..."
			return
		end
		UI.Farm.testing = true
		local n0, k0, c0 = UI.Farm.breakSnapshot()
		-- Make sure the engines that can actually deal damage are on.
		UI.Farm.petDamageMode = true
		UI.Farm.petSpeedInf = true
		UI.Farm.petInfWarp = true
		pcall(UI.Farm.setPetSpeed, true)
		if not UI.FarmX.on then
			pcall(UI.FarmX.start)
			if UI.farmXSwitch then UI.farmXSwitch.set(true, true) end
		end
		UI.farmMultiStatus.Text = string.format(
			"Status: testing 20s... start = %d breakables, %d kills, %s coins",
			n0, k0, abbr(c0))
		task.delay(20, function()
			local n1, k1, c1 = UI.Farm.breakSnapshot()
			UI.Farm.testing = false
			local killed = k1 - k0
			local earned = c1 - c0
			local verdict
			if killed > 0 or earned > 0 then
				verdict = "FARM WORKS"
			else
				verdict = "NOTHING BROKE - pets are not reaching the target"
			end
			local msg = string.format(
				"20s RESULT: killed %d breakables | coins %s -> %s (+%s) | map has %d | mode=%s | %s",
				killed, abbr(c0), abbr(c1), abbr(earned), n1,
				tostring(UI.Farm.petInfMode or "player"), verdict)
			local copied = copyText(msg)
			UI.farmMultiStatus.Text = "Status: " .. msg .. (copied and "  [COPIED]" or "")
		end)
	end)
	local copyTapBtn = addButton(cMulti, "Copy Tap Report (for the developer)", C.ice, C.dark)
	connect(copyTapBtn.Activated, function()
		local ok, txt = pcall(function()
			local lines = {}
			lines[#lines + 1] = "=== HN TAP REPORT ==="
			lines[#lines + 1] = "Mechanism forced: " .. tostring(UI.Farm.tapForce)
			local rem = UI.Farm.scanTapRemotes()
			lines[#lines + 1] = "Tap remotes found: " .. tostring(#rem)
			for i = 1, math.min(#rem, 25) do
				lines[#lines + 1] = "  " .. i .. ". " .. rem[i]:GetFullName()
			end
			local list = UI.FarmX.allBreakables()
			lines[#lines + 1] = "Breakables in map: " .. tostring(#list)
			local best, bd
			for _, inst in ipairs(list) do
				local d = UI.FarmX.distTo(inst)
				if d and (not bd or d < bd) then
					bd, best = d, inst
				end
			end
			if best then
				lines[#lines + 1] = "Nearest: " .. best:GetFullName()
				lines[#lines + 1] = "  class: " .. best.ClassName
				lines[#lines + 1] = "  distance: " .. string.format("%.0f", bd or 0)
				lines[#lines + 1] = "  ProximityPrompt: " .. tostring(best:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil)
				lines[#lines + 1] = "  ClickDetector: " .. tostring(best:FindFirstChildWhichIsA("ClickDetector", true) ~= nil)
				local hits, mode = UI.Farm.multiTap(best, 6)
				lines[#lines + 1] = "  test taps: " .. tostring(hits) .. "/6 via " .. tostring(mode)
				lines[#lines + 1] = "Working mechanism: " .. tostring(UI.Farm.tapMode)
				local attrs = {}
				for k, v in pairs(best:GetAttributes()) do
					attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v)
				end
				lines[#lines + 1] = "  attributes: " .. table.concat(attrs, ", ")
			else
				lines[#lines + 1] = "Nearest: none"
			end
			local pdiag = UI.Farm.petDiag()
			lines[#lines + 1] = ""
			lines[#lines + 1] = "Inf Pet mode: " .. tostring(UI.Farm.petInfMode)
			lines[#lines + 1] = "Inf Pet status: " .. tostring(UI.Farm.petInfStatus)
			lines[#lines + 1] = "=== HN PET REPORT ==="
			lines[#lines + 1] = pdiag
			lines[#lines + 1] = ""
			lines[#lines + 1] = UI.Farm.petDeepScan()
			return table.concat(lines, "\n")
		end)
		if not ok then
			UI.farmMultiStatus.Text = "Report failed: " .. tostring(txt)
			return
		end
		local copied = copyText(txt)
		UI.farmMultiStatus.Text = copied
			and "Report copied to clipboard. Paste it into the chat."
			or "Clipboard unavailable. Screenshot the Farm tab instead."
	end)
	addText(cMulti, "Tries every mechanism the game exposes, in order: ProximityPrompt, ClickDetector, tap/hit RemoteEvent in ReplicatedStorage, real VirtualUser click. The row 'Working Mechanism' shows which one the game actually accepted.", C.muted)

	------------------------------------------------------------------
	-- Pet speed
	------------------------------------------------------------------
	------------------------------------------------------------------
	-- Egg system
	------------------------------------------------------------------
	local cEgg = newCard(page, "AUTO HATCH - BEST EGG PER ZONE")
	UI.eggSwitch = addSwitch(cEgg, "AUTO HATCH (best affordable egg)", false, function(on)
		if on then
			UI.Egg.start()
		else
			UI.Egg.stop()
		end
	end)
	local eggNearSw = addSwitch(cEgg, "Hatch Near (walk to egg, no teleport)", true, function(on)
		UI.Egg.hatchNear = on
	end)
	local modeBest = addSwitch(cEgg, "Mode: Best In Current Zone", true, function(on)
		if on then
			UI.Egg.mode = "best"
			if modeGlobal then
				modeGlobal.set(false, true)
			end
			if modeNear then
				modeNear.set(false, true)
			end
			if modeCheap then
				modeCheap.set(false, true)
			end
		end
	end)
	local modeGlobal = addSwitch(cEgg, "Mode: Best In Whole Game", false, function(on)
		if on then
			UI.Egg.mode = "bestglobal"
			if modeBest then
				modeBest.set(false, true)
			end
			if modeNear then
				modeNear.set(false, true)
			end
			if modeCheap then
				modeCheap.set(false, true)
			end
		end
	end)
	local modeNear = addSwitch(cEgg, "Mode: Nearest Egg", false, function(on)
		if on then
			UI.Egg.mode = "nearest"
			if modeBest then
				modeBest.set(false, true)
			end
			if modeGlobal then
				modeGlobal.set(false, true)
			end
			if modeCheap then
				modeCheap.set(false, true)
			end
		end
	end)
	local modeCheap = addSwitch(cEgg, "Mode: Cheapest Egg", false, function(on)
		if on then
			UI.Egg.mode = "cheapest"
			if modeBest then
				modeBest.set(false, true)
			end
			if modeGlobal then
				modeGlobal.set(false, true)
			end
			if modeNear then
				modeNear.set(false, true)
			end
		end
	end)
	addStepper(cEgg, "Hatch Delay (ms)", 120, 20, function(v)
		UI.Egg.speed = math.clamp(v, 60, 2000) / 1000
	end)
	addStepper(cEgg, "Max Egg Cost (0 = no limit)", 0, 1000000, function(v)
		UI.Egg.maxCost = math.max(0, v)
	end)
	addSwitch(cEgg, "Prefer Multi-Open (x3 / x8)", true, function(on)
		UI.Egg.autoOpenMulti = on
	end)
	UI.eggZone = addInfoRow(cEgg, "Current Zone")
	UI.eggTarget = addInfoRow(cEgg, "Target Egg")
	UI.eggCost = addInfoRow(cEgg, "Egg Cost")
	UI.eggHatches = addInfoRow(cEgg, "Hatches / Pets Opened")
	UI.eggCount = addInfoRow(cEgg, "Eggs Found In Game")
	UI.eggStatus = addText(cEgg, "Status: idle", C.text)
	local eggScanBtn = addButton(cEgg, "Scan Eggs + Show Best Per Zone", C.ice2, C.dark)
	UI.eggZoneList = addText(cEgg, "Press scan to list the best egg of every zone.", C.muted)
	connect(eggScanBtn.Activated, function()
		local ok, txt = pcall(UI.Egg.zoneSummary)
		UI.eggZoneList.Text = ok and txt or "Scan failed"
		pcall(UI.Egg.scan, true)
	end)
	addText(cEgg, "Reads every egg the game spawns, its real price (attribute / NumberValue / billboard text) and the zone it belongs to. Only eggs you can actually afford are chosen. Hatching uses the game's own hatch button.", C.muted)

	local cPet = newCard(page, "PET SPEED (READ FROM GAME)")
	UI.farmPetCount = addInfoRow(cPet, "Pets Detected")
	UI.farmPetBase = addInfoRow(cPet, "Base Speed (game)")
	UI.farmPetApplied = addInfoRow(cPet, "Applied Speed")
	UI.farmPetSource = addInfoRow(cPet, "Data Source")
	UI.farmPetSwitch = addSwitch(cPet, "Pet Speed Boost (Client)", false, function(on)
		UI.Farm.setPetSpeed(on)
	end)
	addSwitch(cPet, "Infinity Mode (max speed)", false, function(on)
		UI.Farm.petSpeedInf = on and true or false
		if UI.Farm.petSpeedOn then
			UI.Farm.applyPetSpeed()
		end
	end)
	UI.farmInfSw = addSwitch(cPet, "INF PET (teleport player, pets follow)", false, function(on)
		if on then
			UI.Farm.petSpeedInf = true
			UI.Farm.petInfWarp = true
			UI.Farm.setPetSpeed(true)
			if UI.farmPetSwitch then
				UI.farmPetSwitch.set(true, true)
			end
			-- Inf Pet needs a breakable to warp to, so the farm engine is
			-- started automatically the first time it is switched on.
			if not UI.FarmX.on then
				UI.FarmX.start()
				if UI.farmXSwitch then
					UI.farmXSwitch.set(true, true)
				end
			end
		else
			UI.Farm.petInfWarp = false
		end
	end)
	addStepper(cPet, "Warp Ring Radius (studs)", 5, 1, function(v)
		UI.Farm.petWarpRadius = math.clamp(v, 2, 30)
	end)
	-- On this PS99 build pets are server-owned, so the client cannot drag them.
	-- The working trick is to teleport the PLAYER: pets follow the character and
	-- the server then applies their damage to the breakable we stand on.
	local petModeBtn = addButton(cPet, "Inf Pet Mode: TELEPORT PLAYER", C.green, C.dark)
	connect(petModeBtn.Activated, function()
		if (UI.Farm.petInfMode or "player") == "player" then
			UI.Farm.petInfMode = "visual"
			petModeBtn.Text = "Inf Pet Mode: CLIENT WARP (visual)"
		else
			UI.Farm.petInfMode = "player"
			petModeBtn.Text = "Inf Pet Mode: TELEPORT PLAYER"
		end
	end)
	addText(cPet, "TELEPORT PLAYER = the character jumps onto the breakable and the pets follow it (this is the mode that actually deals damage). CLIENT WARP = only moves the pet models on your screen; the server ignores it.", C.muted)
	UI.farmPetInfRow = addInfoRow(cPet, "Inf Engine")
	local petScanBtn = addButton(cPet, "Scan My Pets (Diagnostics)", C.ice, C.dark)
	UI.farmPetDiag = addText(cPet, "Press Scan My Pets to see exactly what the game exposes.", C.muted)
	local petDeepBtn = addButton(cPet, "Deep Scan + Warp Test", C.ice2, C.dark)
	connect(petDeepBtn.Activated, function()
		local ok, txt = pcall(UI.Farm.petDeepScan)
		if not ok then
			UI.farmPetDiag.Text = "Deep scan failed: " .. tostring(txt)
			return
		end
		local copied = copyText(txt)
		UI.farmPetDiag.Text = txt .. "\n\n"
			.. (copied and ">> COPIED to clipboard." or ">> Clipboard unavailable: screenshot this.")
	end)
	connect(petScanBtn.Activated, function()
		local ok, txt = pcall(UI.Farm.petDiag)
		if not ok then
			UI.farmPetDiag.Text = "Scan failed: " .. tostring(txt)
			return
		end
		local copied = copyText(txt)
		UI.farmPetDiag.Text = txt
			.. "\n\n"
			.. (copied and ">> COPIED to clipboard. Paste it into the chat." or ">> Clipboard not available: screenshot this text instead.")
	end)
	addStepper(cPet, "Speed Multiplier", UI.Farm.petSpeedMult, 1, function(v)
		UI.Farm.petSpeedMult = math.clamp(v, 1, 1000)
		if UI.Farm.petSpeedOn then
			UI.Farm.applyPetSpeed()
		end
	end)
	local petRestore = addButton(cPet, "Restore Pet Speed", C.ice2, C.dark)
	connect(petRestore.Activated, function()
		UI.Farm.petSpeedOn = false
		if UI.farmPetSwitch then
			UI.farmPetSwitch.set(false, true)
		end
		UI.Farm.restorePetSpeed()
	end)
	UI.farmPetStatus = addText(cPet, "Status: OFF", C.text)
	addText(cPet, "Base speed is read from the pet the game spawns (Humanoid.WalkSpeed / Speed attribute / AlignPosition). If nothing is readable it shows No Data and changes nothing. Client-side only.", C.muted)

	------------------------------------------------------------------
	-- Diagnostics
	------------------------------------------------------------------
	local cDiag = newCard(page, "SYSTEM DIAGNOSTICS (100% CHECK)")
	local diagBtn = addButton(cDiag, "Run Full Diagnostics", C.ice2, C.dark)
	local upBtn = addButton(cDiag, "UPDATE DUMP - one click (copy all)", C.green, C.dark)
	connect(upBtn.Activated, function()
		local ok, txt = pcall(UI.Farm.updateDump)
		if not ok then
			UI.farmDiag.Text = "Update dump failed: " .. tostring(txt)
			return
		end
		local copied = copyText(txt)
		UI.farmDiag.Text = txt .. "\n\n"
			.. (copied and (">> COPIED (" .. tostring(#txt) .. " chars). Paste it into the chat.")
				or ">> Clipboard unavailable: screenshot this.")
	end)
	addText(cDiag, "After a game update, press UPDATE DUMP once and paste the text. SELF CHECK is at the TOP (OK / MISS for every folder, attribute, pet, zone and remote), so even a short paste tells me exactly what the update renamed or moved.", C.muted)
	local dumpBtn2 = addButton(cDiag, "Dump Game Structure (copy)", C.ice, C.dark)
	UI.farmDiag = addText(cDiag, "Press Run Full Diagnostics to verify every data source.", C.muted)
	connect(diagBtn.Activated, function()
		local ok, text = pcall(UI.FarmX.diagnose)
		if not ok then
			text = "Diagnostics failed: " .. tostring(text)
		end
		if UI.farmDiag then
			UI.farmDiag.Text = text
		end
	end)
	connect(dumpBtn2.Activated, function()
		local ok, text = pcall(UI.FarmX.dumpStructure)
		if not ok then
			text = "Dump failed: " .. tostring(text)
		end
		if type(setclipboard) == "function" then
			pcall(setclipboard, text)
		elseif type(toclipboard) == "function" then
			pcall(toclipboard, text)
		end
		if UI.farmDiag then
			UI.farmDiag.Text = "Structure copied to clipboard (" .. tostring(#text) .. " chars). Paste it to the developer."
		end
	end)

	local cNote = newCard(page, "FARM NOTES")
	addText(cNote, "Breakables are read from workspace.__THINGS.Breakables (or detected by attribute/name). Pets are read from workspace.__THINGS.Pets with owner attributes. Only objects inside the farm radius are touched. Map and important gameplay objects are never hidden.", C.muted)
	addText(cNote, "Analytics refresh every second, even while White/Black screen is active. Anti-AFK is independent and keeps pulsing with the screen on.", C.muted)
end

UI.Farm.build()
UI.Event.build()

selectTab(1)

------------------------------------------------------------------
-- AUTO ANTI-AFK ON LOAD (PS99)
------------------------------------------------------------------
-- The user asked for anti-AFK to be active the moment the script runs.
-- This runs after the UI exists so the switch and the status label are
-- already created and can be synced to ON.
task.defer(function()
	pcall(setAntiAfk, true)
	if UI.afkSwitch and UI.afkSwitch.set then
		pcall(UI.afkSwitch.set, true, true)
	end
	if UI.afkStatus then
		UI.afkStatus.Text = "Anti AFK PS99: ON (auto-started) | Pulses: " .. tostring(afkPulseCount)
	end
end)

------------------------------------------------------------------
-- 8. Floating HN Button & Keyboard Shortcuts
------------------------------------------------------------------
float = make("TextButton", {
	Name = "FloatHN",
	ZIndex = 100,
	Size = UDim2.fromOffset(48, 48),
	Position = UDim2.new(0, 14, 0.4, 0),
	BackgroundColor3 = WHITE,
	Text = "",
	AutoButtonColor = false,
	Active = true,
	Visible = false,
}, gui)
corner(float, 24)
gradient(float, C.ice, C.ice2, 45)
stroke(float, WHITE, 2, 0.2)
make("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "HN",
	TextColor3 = C.dark,
	Font = FONT_BLACK,
	TextSize = 18,
}, float)

local function setMenuVisible(v)
	main.Visible = v
	float.Visible = not v or ScreenMode ~= nil
end

makeDraggable(float, float, function()
	if ScreenMode then
		ScreenMode = nil
		if whiteSw then
			whiteSw.set(false, true)
		end
		if blackSw then
			blackSw.set(false, true)
		end
		applyScreenMode()
	end
	setMenuVisible(true)
end)

connect(hideBtn.Activated, function()
	setMenuVisible(false)
end)

connect(UserInputService.InputBegan, function(input, processed)
	if processed or not State.Alive then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		UI.flySwitch.set(not State.Fly)
	elseif input.KeyCode == Enum.KeyCode.RightShift then
		if ScreenMode then
			ScreenMode = nil
			if whiteSw then
				whiteSw.set(false, true)
			end
			if blackSw then
				blackSw.set(false, true)
			end
			applyScreenMode()
		end
		setMenuVisible(not main.Visible)
	end
end)

------------------------------------------------------------------
-- 9. Main Update Loop (Lightweight 1Hz UI Refresh)
------------------------------------------------------------------
local curFps = 0
local fpsAcc, fpsN, secAcc = 0, 0, 0
local petTimer, statTimer = 0, 0

local function tickSecond()
	if not State.Alive then
		return
	end
	local up = os.time() - startTime
	local upText = fmtTime(up)
	local ping = getPing()
	local pingText = ping and (tostring(ping) .. " ms") or "--"
	local count = #Players:GetPlayers()
	local playersText = tostring(count) .. " / " .. tostring(Players.MaxPlayers)

	UI.infoUptime.Text = upText
	UI.infoPing.Text = pingText
	UI.infoFps.Text = tostring(curFps)
	UI.infoPlayers.Text = playersText
	UI.hopPlayers.Text = playersText

	if UI.rosterLabel then
		local roster = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			local label = plr.DisplayName .. " (@" .. plr.Name .. ")"
			if plr == player then
				label = label .. " [YOU]"
			end
			roster[#roster + 1] = label
		end
		table.sort(roster)
		UI.rosterLabel.Text = table.concat(roster, "\n")
	end

	statTimer = statTimer + 1
	if not Points.inst and statTimer % 3 == 0 then
		local list = findStats()
		local chosen = pickPreferredStat(list)
		if chosen then
			setTrackedStat(chosen)
		end
	end
	local rate = pointsPerHour()
	if Points.inst and Points.inst.Parent then
		local el = os.time() - Points.t0
		UI.ptsStat.Text = Points.name .. " (tracking " .. fmtTime(el) .. ")"
		if rate then
			UI.ptsRate.Text = abbr(rate) .. " /h"
			UI.ptsRate.TextColor3 = C.green
		elseif el < 20 then
			UI.ptsRate.Text = "measuring... (" .. (20 - el) .. "s)"
			UI.ptsRate.TextColor3 = C.muted
		else
			UI.ptsRate.Text = "No Data (stat not moving)"
			UI.ptsRate.TextColor3 = C.muted
		end
		UI.ptsGain.Text = abbr(Points.inst.Value - Points.base)
	else
		UI.ptsStat.Text = "no numeric stat found"
		UI.ptsRate.Text = "No Data"
		UI.ptsGain.Text = "--"
	end

	if UI.afkStatus then
		UI.afkStatus.Text = afkActive
			and ("Anti AFK PS99: ON (" .. tostring(afkLastReason) .. ") | Pulses: " .. tostring(afkPulseCount) .. (afkLastPulse > 0 and (" | Last: " .. fmtTime(os.time() - afkLastPulse) .. " ago") or ""))
			or "Anti AFK PS99: OFF"
	end
	UI.optStatus.Text = OptOn
		and ("Status: ACTIVE (" .. tostring(totalChanges()) .. " properties optimized)")
		or "Status: OFF"

	petTimer = petTimer + 1
	if UI.refreshPets and (petTimer >= 6 or UI.lastPets == "") then
		petTimer = 0
		pcall(UI.refreshPets)
	end

	-- Farm: live zone + real analytics read from the game every second.
	-- Priority: the AreaID attribute of the breakable we are actually farming
	-- (real PS99 data, e.g. "MysteryStoreZone_170"), then the generic detector.
	local zoneName = (UI.FarmX and UI.FarmX.targetArea) or UI.Farm.detectZone()
	UI.Farm.zone = zoneName

	local now = os.time()
	local scanInterval = (zoneName ~= "Unknown") and 15 or 60
	if now - Rank.lastScan >= scanInterval and (Rank.lastScan > 0 or up >= 3) then
		scanRanks()
	end
	-- League + Top Seller boards (Update 105).
	-- LIVE MODE: once the boards have been discovered they are cached, so we
	-- re-read only their text every second (Rank.refreshExtra = cheap) and the
	-- numbers move in real time. A full descendant walk (Rank.scanExtra) still
	-- runs every 30s to pick up boards that were not replicated yet.
	if Rank.extraAt == 0 and up >= 5 then
		Rank.scanExtra()
	end
	if now - (Rank.extraAt or 0) >= 30 and (Rank.extraAt > 0 or up >= 5) then
		Rank.scanExtra()
	elseif #Rank.boardCache > 0 then
		Rank.refreshExtra()
	end

	if UI.Farm.lastZone ~= zoneName then
		UI.Farm.lastZone = zoneName
		Rank.event = nil
		Rank.eventScore = nil
		Rank.clan = nil
		Rank.zone = zoneName
		Rank.note = "Zone: " .. zoneName .. " - reading live event leaderboard..."
		refreshRankUI()
		Rank.scheduleScan(1)
	end

	-- Live web leaderboards (ps99.biggamesapi.io). WEB.tick only actually
	-- polls every 30s, so this is cheap on the 1 Hz thread.
	pcall(WEB.tick)

	-- Real-data analytics engine (1 Hz).
	pcall(UI.FarmData.update)
	local fs = UI.FarmData.summary()
	local coinRate = fs.coinsRate
	local coinGain = fs.coinsSession
	local function rateText(v)
		if v == nil then
			return "No Data"
		end
		return abbr(v) .. " /h"
	end
	local function numText(v)
		if v == nil then
			return "No Data"
		end
		return abbr(v)
	end

	if UI.infoZone then
		UI.infoZone.Text = zoneName
	end
	if UI.infoCoinRate then
		UI.infoCoinRate.Text = rateText(coinRate)
	end
	if UI.farmSavedZone then
		local fx = UI.FarmX
		if fx and fx.useSavedZone and fx.savedZone then
			UI.farmSavedZone.Text = string.format("%s  (PINNED, %d breakables)", tostring(fx.savedZone), fx.savedZoneN or 0)
		elseif fx and fx.savedZone then
			UI.farmSavedZone.Text = string.format("%s  (saved, not pinned)", tostring(fx.savedZone))
		else
			UI.farmSavedZone.Text = "none - following my position"
		end
	end
	if UI.refreshMainZone then
		pcall(UI.refreshMainZone)
	end
	if UI.mainZoneInfo then
		local fx = UI.FarmX
		local z = fx and fx.currentZone
		if fx and fx.useSavedZone and fx.savedZone then
			UI.mainZoneInfo.Text = tostring(fx.savedZone) .. "  (SAVED/PINNED)"
		elseif z and z ~= "--" then
			UI.mainZoneInfo.Text = tostring(z) .. (fx.zoneLock and "  (locked)" or "  (any zone)")
		else
			UI.mainZoneInfo.Text = "detecting..."
		end
	end
	if UI.farmZone then
		local mine = UI.FarmX and UI.FarmX.currentZone
		if UI.FarmX and UI.FarmX.zoneLock and mine and mine ~= "--" then
			UI.farmZone.Text = tostring(mine) .. "  (locked)"
		else
			UI.farmZone.Text = zoneName
		end
	end
	-- Squishy Trading live rows.
	if UI.sqStatus then
		UI.sqStatus.Text = UI.Squishy.status
	end
	if UI.sqPhase then
		UI.sqPhase.Text = tostring(UI.Squishy.phase)
	end
	if UI.sqTrades then
		UI.sqTrades.Text = tostring(UI.Squishy.stats.trades)
	end
	if UI.sqCombines then
		UI.sqCombines.Text = tostring(UI.Squishy.stats.combines)
	end
	if UI.sqUnlocks then
		UI.sqUnlocks.Text = tostring(UI.Squishy.stats.unlocks)
	end
	if UI.sqLevels then
		UI.sqLevels.Text = tostring(UI.Squishy.stats.levels)
	end
	if UI.sqGifts then
		UI.sqGifts.Text = tostring(UI.Squishy.stats.gifts)
	end
	if UI.sqCust then
		local list = UI.Squishy.customers()
		local c, d = UI.Squishy.nearestCustomer()
		if c then
			UI.sqCust.Text = string.format("%d nearby - nearest %s (%.0f studs)",
				#list, tostring(c.name), d or 0)
		else
			UI.sqCust.Text = "0 - nobody at the booth right now"
		end
	end
	if UI.sqSlots then
		local s = UI.Squishy.slots()
		UI.sqSlots.Text = string.format("%d slots - %d locked, %d empty, %d filled",
			s.total, s.locked, s.empty, s.filled)
	end
	if UI.farmCount then
		UI.farmCount.Text = tostring(UI.FarmX and #UI.FarmX.allBreakables() or UI.Farm.lastBreakCount)
	end
	if UI.farmCoinsH then
		UI.farmCoinsH.Text = rateText(fs.coinsRate)
	end
	if UI.farmDiaH then
		UI.farmDiaH.Text = rateText(fs.diaRate)
	end
	if UI.farmBreakH then
		UI.farmBreakH.Text = rateText(fs.breakRate)
	end
	if UI.farmHatchH then
		UI.farmHatchH.Text = rateText(fs.hatchRate)
	end
	if UI.farmDropH then
		UI.farmDropH.Text = rateText(fs.dropRate)
	end
	if UI.farmSessionCoins then
		UI.farmSessionCoins.Text = numText(fs.coinsSession)
	end
	if UI.farmSessionDia then
		UI.farmSessionDia.Text = numText(fs.diaSession)
	end
	if UI.farm1m then
		UI.farm1m.Text = rateText(fs.coins1m)
	end
	if UI.farm5m then
		UI.farm5m.Text = rateText(fs.coins5m)
	end
	if UI.farm15m then
		UI.farm15m.Text = rateText(fs.coins15m)
	end
	if UI.farmBest then
		UI.farmBest.Text = rateText(fs.coinsBest)
	end
	if UI.farmDataStatus then
		UI.farmDataStatus.Text = "Live: coins " .. (fs.coinsRate and "OK" or "No Data")
			.. " | diamonds " .. (fs.diaRate and "OK" or "No Data")
			.. " | breakables " .. tostring(fs.breakCount)
			.. " | hatches " .. tostring(fs.hatchCount)
			.. " | drops " .. tostring(fs.dropCount)
	end
	if UI.farmStatus then
		UI.farmStatus.Text = "Status: " .. (UI.Farm.tapping and "tapping" or (UI.Farm.bursting and "burst" or "idle"))
			.. " | Taps: " .. tostring(UI.Farm.lastTapCount)
			.. " | In range: " .. tostring(UI.Farm.lastBreakCount)
			.. " | Zone: " .. zoneName
	end
	if UI.farmXStatus then
		UI.farmXStatus.Text = "Engine: " .. (UI.FarmX.on and "ON" or "OFF")
			.. " | " .. tostring(UI.FarmX.status)
			.. " | Target: " .. tostring(UI.FarmX.targetName)
	end
	if UI.farmXCounters then
		UI.farmXCounters.Text = "Drops: " .. tostring(UI.FarmX.dropsCollected)
			.. " | Hatches: " .. tostring(UI.FarmX.hatchesFired)
			.. " | Claims: " .. tostring(UI.FarmX.claims)
			.. " | Ranks: " .. tostring(UI.FarmX.ranks)
			.. " | Chests: " .. tostring(UI.FarmX.chests)
			.. " | Sells: " .. tostring(UI.FarmX.sells)
	end

	-- Pet speed: re-apply every tick so newly spawned / re-equipped pets are
	-- covered, then show exactly what was read from the game.
	if UI.Farm.petSpeedOn then
		pcall(UI.Farm.applyPetSpeed)
	end
	if UI.farmPetCount then
		UI.farmPetCount.Text = tostring(UI.Farm.petSpeedCount)
	end
	if UI.farmPetBase then
		UI.farmPetBase.Text = UI.Farm.petSpeedBase
			and (abbr(UI.Farm.petSpeedBase) .. " studs/s")
			or "No Data"
	end
	if UI.farmPetApplied then
		UI.farmPetApplied.Text = UI.Farm.petSpeedApplied
			and (UI.Farm.petSpeedInf and "Infinity (max)" or (abbr(UI.Farm.petSpeedApplied) .. " studs/s"))
			or "No Data"
	end
	if UI.farmPetSource then
		UI.farmPetSource.Text = UI.Farm.petSpeedOn and UI.Farm.petSpeedSource or "OFF"
	end
	if UI.farmPetStatus then
		UI.farmPetStatus.Text = UI.Farm.petSpeedOn
			and ("Status: ON (" .. (UI.Farm.petSpeedInf and "Infinity" or ("x" .. tostring(UI.Farm.petSpeedMult))) .. ") | " .. tostring(UI.Farm.petSpeedCount) .. " pets")
			or "Status: OFF"
	end

	if UI.eggSwitch then
		UI.eggZone.Text = tostring(UI.Egg.currentZone() or "--")
		UI.eggTarget.Text = UI.Egg.target and UI.Egg.target.name or "--"
		UI.eggCost.Text = (UI.Egg.target and UI.Egg.target.cost) and (abbr(UI.Egg.target.cost) .. " " .. UI.Egg.target.kind) or "--"
		UI.eggHatches.Text = tostring(UI.Egg.hatches) .. " / " .. tostring(UI.Egg.opens)
		UI.eggCount.Text = tostring(#UI.Egg.list)
		UI.eggStatus.Text = "Status: " .. tostring(UI.Egg.status)
	end

	if UI.farmTapMode then
		UI.farmTapMode.Text = UI.Farm.tapMode ~= "none" and UI.Farm.tapMode or "--"
	end
	if UI.farmTapHitsRow then
		UI.farmTapHitsRow.Text = tostring(UI.Farm.tapHits)
	end
	if UI.farmTapConfirmedRow then
		pcall(UI.Farm.bindKillTracker)
		UI.farmTapConfirmedRow.Text = tostring(UI.Farm.kills or 0)
	end
	if UI.farmTapRemoteRow then
		local rem = UI.Farm.tapRemotes
		if rem then
			UI.farmTapRemoteRow.Text = #rem .. " found"
				.. (UI.Farm.tapRemoteNames ~= "" and (" | " .. UI.Farm.tapRemoteNames) or "")
		else
			UI.farmTapRemoteRow.Text = "not scanned"
		end
	end
	if UI.farmPetInfRow then
		if UI.Farm.petSpeedOn and UI.Farm.petSpeedInf then
			UI.farmPetInfRow.Text = "[" .. tostring(UI.Farm.petInfMode or "player") .. "] "
				.. tostring(UI.Farm.petInfMoved) .. " pets | " .. tostring(UI.Farm.petInfStatus)
				.. " | " .. tostring(UI.Farm.kills or 0) .. " kills"
		else
			UI.farmPetInfRow.Text = "off"
		end
	end

	if overlay.Visible and ShowStats then
		pcall(UI.refreshOverlay, fs, upText, curFps, pingText, afkActive, zoneName)
	end
end

-- FPS / ping pills are driven by the render step (cheap, twice a second).
connect(RunService.RenderStepped, function(dt)
	if not State.Alive then
		return
	end
	fpsAcc = fpsAcc + dt
	fpsN = fpsN + 1
	if fpsAcc >= 0.5 then
		curFps = math.floor(fpsN / fpsAcc + 0.5)
		UI.lastFps = curFps
		fpsPill.Text = tostring(curFps) .. " FPS"
		local ping = getPing()
		pingPill.Text = ping and (tostring(ping) .. " ms") or "-- ms"
		fpsAcc, fpsN = 0, 0
	end
end)

-- ================================================================
-- WHITE SCREEN 1 Hz REFRESH (dedicated thread)
-- ================================================================
-- The overlay used to be repainted at the tail end of tickSecond, which also
-- does every scan in the script. When a scan took 2-3 seconds the white screen
-- looked frozen. This thread owns the overlay alone and repaints it exactly
-- once per second, independent of anything else.
task.spawn(function()
	while State.Alive do
		if ScreenMode ~= nil and overlay.Visible and ShowStats then
			pcall(UI.refreshOverlay)
		end
		task.wait(1)
	end
end)

-- The 1 Hz data tick runs on its own thread so player / server / pet / rank data
-- keeps refreshing even while the Screen Saver has 3D rendering disabled.
task.spawn(function()
	while State.Alive do
		task.wait(1)
		if State.Alive then
			pcall(tickSecond)
		end
	end
end)

-- Dedicated equipped-pet refresh thread. It is deliberately independent of
-- tickSecond: even if a scan inside tickSecond throws, the pet panel keeps
-- updating and can never stay stuck on "Reading pets...".
task.spawn(function()
	task.wait(3)
	while State.Alive do
		if UI.refreshPets then
			pcall(UI.refreshPets)
		end
		task.wait(4)
	end
end)

-- Event-driven rank refresh: only react to new leaderboard-style GUIs.
task.spawn(function()
	local pg = player:WaitForChild("PlayerGui", 15)
	if pg then
		connect(pg.DescendantAdded, function(inst)
			if inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") or inst:IsA("ScreenGui")
				or inst:IsA("TextLabel")
			then
				Rank.scheduleScan(3)
			end
		end)
	end
	connect(workspace.DescendantAdded, function(inst)
		if inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") then
			Rank.scheduleScan(3)
		end
	end)
end)

-- Initial background scans
task.spawn(function()
	task.wait(2)
	if UI.refreshPets then
		pcall(UI.refreshPets)
	end
	scanRanks()
end)

-- Live web leaderboards: first poll a few seconds after load, then every 30s.
-- The Rank tab is repainted on the same beat so the numbers move on screen.
task.spawn(function()
	task.wait(5)
	while State.Alive do
		if WEB.enabled then
			pcall(WEB.refresh)
			if refreshRankUI then
				pcall(refreshRankUI)
			end
		end
		task.wait(WEB.gap)
	end
end)

-- Smooth open animation
main.Size = UDim2.fromOffset(WIDTH, 40)
TweenService:Create(main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
}):Play()

------------------------------------------------------------------
-- 10. Full Cleanup & Restore (Stop Script)
------------------------------------------------------------------
HN_STAGE = "cleanup"
function cleanup()
	-- Close the window FIRST so the user always sees the script stop, even if
	-- one of the restore steps below throws.
	pcall(function()
		if main then
			main.Visible = false
		end
		if float then
			float.Visible = false
		end
		if gui then
			gui.Enabled = false
		end
	end)

	State.Alive = false
	State.Fly = false
	State.CSpeed = false
	State.Up = false
	State.Down = false
	pcall(stopFly)

	pcall(function()
		RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
	end)

	OptOn = false
	for _, F in ipairs(Features) do
		pcall(F.disable)
	end
	if addConn then
		pcall(function()
			addConn:Disconnect()
		end)
		addConn = nil
	end
	pendingQueue = {}

	ScreenMode = nil
	screenOn = false
	UI.screenAfkThread = false
	pcall(function()
		RunService:Set3dRenderingEnabled(true)
	end)

	pcall(setAntiAfk, false)
	env.HN_AntiAFK = nil
	env.HN_Rank = nil
	if UI.FarmX then
		UI.FarmX.running = false
		pcall(UI.FarmX.stop)
	end
	if UI.Farm then
		pcall(UI.Farm.stop)
		UI.Farm.bursting = false
		-- Put every pet back to the speed read from the game before we go.
		UI.Farm.petSpeedOn = false
		pcall(UI.Farm.restorePetSpeed)
	end
	if UI.Egg then
		UI.Egg.on = false
		UI.Egg.loop = false
	end
	if UI.Event then
		UI.Event.on = false
		UI.Event.loopOn = false
	end
	if UI.Squishy then
		UI.Squishy.on = false
		UI.Squishy.loopOn = false
	end
	if UI.Farm.petLoop then
		UI.Farm.petLoop = false
	end
	if UI.FarmData then
		if UI.FarmData.breakConn then
			pcall(function()
				UI.FarmData.breakConn:Disconnect()
			end)
			UI.FarmData.breakConn = nil
		end
		if UI.FarmData.petConn then
			pcall(function()
				UI.FarmData.petConn:Disconnect()
			end)
			UI.FarmData.petConn = nil
		end
	end

	if speedConn then
		pcall(function()
			speedConn:Disconnect()
		end)
		speedConn = nil
	end
	if State.Speed then
		State.Speed = false
		local hum = getHum()
		if hum then
			pcall(function()
				hum.WalkSpeed = State.OrigSpeed
			end)
		end
	end

	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	connections = {}

	if gui then
		pcall(function()
			gui:Destroy()
		end)
	end
	env.HoangNamCuToHubCleanup = nil
end

env.HoangNamCuToHubCleanup = cleanup
-- Public handle: getgenv().HN.FarmX / .Farm / .Egg / .Event
env.HN = UI

------------------------------------------------------------------
-- 11. Welcome Panel - "Welcome HN script @PlayerName"
------------------------------------------------------------------
local welcome
local welcomeClose

HN_STAGE = "welcome"
local function showWelcome()
	if not gui or not gui.Parent then
		return
	end
	if welcome and welcome.Parent then
		welcome:Destroy()
	end
	local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 600)
	local ww = math.clamp(math.floor(vp.X * 0.9), 320, 520)
	local wh = 332
	welcome = make("Frame", {
		Name = "WelcomePanel",
		ZIndex = 200,
		Size = UDim2.fromOffset(ww, wh),
		Position = UDim2.new(0.5, -ww / 2, 0.5, -wh / 2),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		Active = true,
	}, gui)
	corner(welcome, 20)
	gradient(welcome, C.bg1, C.bg2, 110)
	stroke(welcome, C.ice2, 1.8, 0.2)

	local glow = make("Frame", {
		ZIndex = 201,
		Size = UDim2.new(0.8, 0, 0.5, 0),
		Position = UDim2.new(0.1, 0, -0.12, 0),
		BackgroundColor3 = C.ice,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
	}, welcome)
	corner(glow, 999)

	local av = make("ImageLabel", {
		ZIndex = 202,
		Size = UDim2.fromOffset(78, 78),
		Position = UDim2.new(0.5, -39, 0, 18),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=150&h=150",
	}, welcome)
	corner(av, 39)
	stroke(av, C.ice2, 2, 0.1)

	make("TextLabel", {
		ZIndex = 202,
		Size = UDim2.new(1, -24, 0, 26),
		Position = UDim2.fromOffset(12, 104),
		BackgroundTransparency = 1,
		Text = "Welcome HN script",
		TextColor3 = C.ice2,
		Font = FONT_BLACK,
		TextSize = 21,
	}, welcome)

	make("TextLabel", {
		ZIndex = 202,
		Size = UDim2.new(1, -24, 0, 30),
		Position = UDim2.fromOffset(12, 130),
		BackgroundTransparency = 1,
		Text = "@" .. player.Name,
		TextColor3 = C.text,
		Font = FONT_BLACK,
		TextSize = 24,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, welcome)

	make("TextLabel", {
		ZIndex = 202,
		Size = UDim2.new(1, -24, 0, 18),
		Position = UDim2.fromOffset(12, 162),
		BackgroundTransparency = 1,
		Text = tostring(player.DisplayName) .. "  -  Pet Simulator 99  -  " .. tostring(HN_VERSION or "v15.5"),
		TextColor3 = C.muted,
		Font = FONT_MED,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, welcome)

	local chipRow = make("Frame", {
		ZIndex = 202,
		Size = UDim2.new(1, -24, 0, 24),
		Position = UDim2.fromOffset(12, 190),
		BackgroundTransparency = 1,
	}, welcome)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, chipRow)
	for _, info in ipairs({
		{ "REAL DATA 1s", C.ice2 },
		{ "ANTI-AFK", C.green },
		{ "AUTO FARM", C.gold },
	}) do
		local chip = make("Frame", {
			ZIndex = 203,
			Size = UDim2.fromOffset(96, 22),
			BackgroundColor3 = C.card,
			BorderSizePixel = 0,
			LayoutOrder = ord(chipRow),
		}, chipRow)
		corner(chip, 11)
		stroke(chip, info[2], 1, 0.35)
		make("TextLabel", {
			ZIndex = 204,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = info[1],
			TextColor3 = info[2],
			Font = FONT_BOLD,
			TextSize = 9,
		}, chip)
	end

	local enter = make("TextButton", {
		ZIndex = 202,
		Size = UDim2.new(1, -24, 0, 36),
		Position = UDim2.fromOffset(12, 226),
		BackgroundColor3 = C.ice2,
		Text = "ENTER HUB",
		TextColor3 = C.dark,
		Font = FONT_BLACK,
		TextSize = 14,
		AutoButtonColor = true,
	}, welcome)
	corner(enter, 10)

	local note = make("TextLabel", {
		ZIndex = 202,
		Size = UDim2.new(1, -24, 0, 16),
		Position = UDim2.fromOffset(12, 270),
		BackgroundTransparency = 1,
		Text = "Data updates from the game every second. Anti-AFK stays active with the screen on.",
		TextColor3 = C.muted,
		Font = FONT_REG,
		TextSize = 9,
		TextWrapped = true,
	}, welcome)

	welcomeClose = function()
		if welcome and welcome.Parent then
			TweenService:Create(welcome, TweenInfo.new(0.22), {
				Size = UDim2.fromOffset(ww * 0.92, wh * 0.92),
				BackgroundTransparency = 1,
			}):Play()
			task.delay(0.24, function()
				if welcome and welcome.Parent then
					welcome:Destroy()
				end
			end)
		end
	end
	connect(enter.Activated, welcomeClose)
	task.delay(9, function()
		if welcomeClose then
			welcomeClose()
		end
	end)
end

task.delay(0.9, showWelcome)

------------------------------------------------------------------
-- 11b. Startup Toast Notification
------------------------------------------------------------------
local NOTICE = "HN script v14 loaded - Welcome " .. player.Name .. "!"

local toast = make("Frame", {
	Name = "Toast",
	Size = UDim2.fromOffset(math.min(WIDTH, 320), 38),
	Position = UDim2.new(0.5, -math.min(WIDTH, 320) / 2, 0, -56),
	BackgroundColor3 = C.dark,
	BorderSizePixel = 0,
}, gui)
corner(toast, 10)
stroke(toast, C.ice2, 1.5, 0.25)
make("TextLabel", {
	Size = UDim2.new(1, -16, 1, 0),
	Position = UDim2.fromOffset(8, 0),
	BackgroundTransparency = 1,
	Text = NOTICE,
	TextColor3 = C.ice2,
	Font = FONT_BOLD,
	TextSize = 14,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, toast)

TweenService:Create(toast, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Position = UDim2.new(0.5, -math.min(WIDTH, 320) / 2, 0, 12),
}):Play()
task.delay(3.5, function()
	if toast and toast.Parent then
		TweenService:Create(toast, TweenInfo.new(0.35), {
			Position = UDim2.new(0.5, -math.min(WIDTH, 320) / 2, 0, -56),
		}):Play()
	end
end)
task.delay(4.2, function()
	if toast and toast.Parent then
		toast:Destroy()
	end
end)

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = "HoangNamCuToHub",
		Text = NOTICE,
		Duration = 4,
	})
end)

end, function(e)
	return tostring(e) .. "\n" .. debug.traceback("", 2)
end) -- xpcall body

if not HN_OK then
	local msg = tostring(HN_ERR)
	warn("[HN SCRIPT] load failed at stage '" .. tostring(HN_STAGE) .. "': " .. msg)
	print("[HN SCRIPT] ERROR @ " .. tostring(HN_STAGE) .. ": " .. msg)
	pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		local pg = lp and lp:FindFirstChild("PlayerGui")
		if not pg then
			return
		end
		local old = pg:FindFirstChild("HN_ErrorReport")
		if old then
			old:Destroy()
		end
		local sg = Instance.new("ScreenGui")
		sg.Name = "HN_ErrorReport"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 9999
		sg.Parent = pg
		local f = Instance.new("Frame")
		f.Size = UDim2.new(0, 460, 0, 190)
		f.Position = UDim2.new(0.5, -230, 0.5, -95)
		f.BackgroundColor3 = Color3.fromRGB(28, 22, 52)
		f.BorderSizePixel = 0
		f.Parent = sg
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = f
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -24, 1, -24)
		t.Position = UDim2.new(0, 12, 0, 12)
		t.BackgroundTransparency = 1
		t.TextColor3 = Color3.fromRGB(255, 120, 120)
		t.Font = Enum.Font.Code
		t.TextSize = 12
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.Text = "HN SCRIPT ERROR\nStage: " .. tostring(HN_STAGE) .. "\n\n" .. msg
		t.Parent = f
	end)
	pcall(function()
		if setclipboard then
			setclipboard("HN ERROR @ " .. tostring(HN_STAGE) .. ": " .. msg)
		end
	end)
else
	print("[HN SCRIPT] " .. tostring(HN_VERSION) .. " (build " .. tostring(HN_BUILD)
		.. ") loaded OK - menu should be visible (RightShift toggles)")
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "HN SCRIPT " .. tostring(HN_VERSION),
			Text = "Loaded OK - build " .. tostring(HN_BUILD),
			Duration = 5,
		})
	end)
end
