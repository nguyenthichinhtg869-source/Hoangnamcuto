--[[
    HoangNamCuToHub v11 CHILLING  -  HN FIX LAG
    Tabs: Main | Info | Server | Rank | Optimize | Settings | Webhook
      Main     : Fly, Speed (WalkSpeed lock / CFrame), Anti AFK
      Info     : player info, game, players in server, ping, FPS, uptime, equipped pets
      Server   : Hop to a low-player server, Rejoin server
      Rank     : Event Leaderboard + Top Clan rank (Unranked if not in the top), Points/h
      Optimize : max lag reduction (every option can be restored), White/Black screen with stats
      Settings : Stop Script (stops everything and restores the game)
    Client-side UI and visual helpers. Auto-scans client-replicated pet data; PS99 authoritative inventory may remain server-side.
    Controls:
      PC     : F = Fly | RightShift = show/hide menu | Space/E up | Q/Ctrl down
      Mobile : "-" hides the menu and shows the floating HN button (tap it to reopen)
]]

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

-- Clean up an older copy if the script is executed twice
if env.HoangNamCuToHubCleanup then
	pcall(env.HoangNamCuToHubCleanup)
end
pcall(function()
	RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
end)

------------------------------------------------------------------
-- State / helpers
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

local function httpGet(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and res ~= "" then
		return res
	end
	local req = request or http_request or (syn and syn.request)
	if req then
		local ok2, r = pcall(req, { Url = url, Method = "GET" })
		if ok2 and type(r) == "table" and (r.Body or r.body) then
			return r.Body or r.body
		end
	end
	return nil
end

local function fmtTime(s)
	return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
end

local SUFFIX = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx" }
local function abbr(n)
	if type(n) ~= "number" or n ~= n then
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
-- Input / Fly / Speed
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

-- Speed lock (WalkSpeed is re-applied on every event the game could race with)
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

-- Fly (CFrame based) + CFrame speed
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

-- Anti AFK
local afkConn
local function setAntiAfk(on)
	if on then
		if not afkConn then
			afkConn = player.Idled:Connect(function()
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end)
		end
	elseif afkConn then
		afkConn:Disconnect()
		afkConn = nil
	end
end

------------------------------------------------------------------
-- Optimizer engine (client side only, every change is recorded and restorable)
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

-- True if inst belongs to a character (players and NPCs)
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

-- True if inst belongs to the character of ANOTHER player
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
end

local function ensureAddConn()
	if addConn then
		return
	end
	-- One shared listener: things that spawn later get the same treatment
	addConn = workspace.DescendantAdded:Connect(function(inst)
		task.defer(function()
			if not inst.Parent then
				return
			end
			for _, F in ipairs(Features) do
				if F.on and F.apply then
					pcall(F.apply, inst, F.list)
				end
			end
		end)
	end)
end

local function makeFeature(applyFn, globalFn)
	local F = { on = false, list = {}, gen = 0, apply = applyFn }
	table.insert(Features, F)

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
		if applyFn then
			ensureAddConn()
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
	end

	function F.disable()
		if not F.on then
			return
		end
		F.on = false
		F.gen = F.gen + 1
		dropAddConn()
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

local function totalChanges()
	local n = 0
	for _, F in ipairs(Features) do
		n = n + #F.list
	end
	return n
end

-- ---- option implementations ----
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

local function shadowsInst(inst, list)
	if inst:IsA("BasePart") and not inst:IsA("Terrain") then
		setProp(list, inst, "CastShadow", false)
	end
end

local function shadowsGlobal(list)
	setProp(list, Lighting, "GlobalShadows", false)
end

local function effectsInst(inst, list)
	if EFFECT_SET[inst.ClassName] then
		setProp(list, inst, "Enabled", false)
	end
end

local function effectsGlobal(list)
	for _, e in ipairs(Lighting:GetChildren()) do
		local c = e.ClassName
		if
			c == "BlurEffect"
			or c == "BloomEffect"
			or c == "SunRaysEffect"
			or c == "ColorCorrectionEffect"
			or c == "DepthOfFieldEffect"
		then
			setProp(list, e, "Enabled", false)
		elseif c == "Atmosphere" then
			setProp(list, e, "Density", 0)
			setProp(list, e, "Haze", 0)
		end
	end
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		local clouds = terrain:FindFirstChildOfClass("Clouds")
		if clouds then
			setProp(list, clouds, "Enabled", false)
		end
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
end

local function matsInst(inst, list)
	if inst:IsA("BasePart") and not inst:IsA("Terrain") and not isCharacterPart(inst) then
		setProp(list, inst, "Material", Enum.Material.SmoothPlastic)
		setProp(list, inst, "Reflectance", 0)
		if inst:IsA("MeshPart") then
			setProp(list, inst, "RenderFidelity", Enum.RenderFidelity.Performance)
		end
	end
end

local function qualityGlobal(list)
	local ok, rs = pcall(function()
		return settings().Rendering
	end)
	if ok and rs then
		setProp(list, rs, "QualityLevel", Enum.QualityLevel.Level01)
	end
end

local function texturesInst(inst, list)
	if inst:IsA("Decal") and not isCharacterPart(inst) then
		setProp(list, inst, "Transparency", 1)
	end
end

local function playersInst(inst, list)
	if inst:IsA("BasePart") then
		if isOtherPlayerChar(inst) then
			setProp(list, inst, "LocalTransparencyModifier", 1)
		end
	elseif inst:IsA("Decal") then
		if isOtherPlayerChar(inst) then
			setProp(list, inst, "Transparency", 1)
		end
	elseif inst:IsA("BillboardGui") then
		if isOtherPlayerChar(inst) then
			setProp(list, inst, "Enabled", false)
		end
	end
end

local function mapInst(inst, list)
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



-- Pet Simulator 99: hide local Lootbag / Coin Drop visuals without destroying instances.
-- This is a visual-only client optimization; original properties are restored when disabled.
local function hasNamedAncestor(inst, keywords)
	local node = inst
	for _ = 1, 6 do
		if not node or node == workspace then
			break
		end
		local name = string.lower(node.Name):gsub("[%s_%-]", "")
		for _, key in ipairs(keywords) do
			if string.find(name, key, 1, true) then
				return true
			end
		end
		node = node.Parent
	end
	return false
end

local function hideDropVisual(inst, list, keywords)
	if not hasNamedAncestor(inst, keywords) then
		return
	end
	if inst:IsA("BasePart") then
		setProp(list, inst, "LocalTransparencyModifier", 1)
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		setProp(list, inst, "Transparency", 1)
	elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")
		or inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
		or inst:IsA("Highlight") then
		setProp(list, inst, "Enabled", false)
	end
end

local function lootbagInst(inst, list)
	hideDropVisual(inst, list, { "lootbag", "lootbags" })
end

local function coinDropInst(inst, list)
	hideDropVisual(inst, list, { "coindrop", "coindrops", "coin", "currencydrop" })
end

local OPTIONS = {
	{ label = "No Shadows", inst = shadowsInst, glob = shadowsGlobal, default = true },
	{ label = "Particles & Effects Off", inst = effectsInst, glob = effectsGlobal, default = true },
	{ label = "Simple Materials", inst = matsInst, glob = nil, default = true },
	{ label = "Low Render Quality", inst = nil, glob = qualityGlobal, default = true },
	{ label = "Hide Textures / Decals", inst = texturesInst, glob = nil, default = true },
	{ label = "Hide Other Players", inst = playersInst, glob = nil, default = false },
	{ label = "Hide Map (Local)", inst = mapInst, glob = nil, default = false },
	{ label = "Remove Lootbag Effects (PS99)", inst = lootbagInst, glob = nil, default = false },
	{ label = "Remove Coin Drop Effects (PS99)", inst = coinDropInst, glob = nil, default = false },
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
-- Data: points per hour, leaderboard ranks, pets
------------------------------------------------------------------
local UI = {}
local refreshRankUI = function() end

-- Points / hour: tracks one numeric leaderstat
local Points = { inst = nil, name = "none", base = 0, t0 = os.time() }

local function findStats()
	local list = {}
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			if v:IsA("NumberValue") or v:IsA("IntValue") then
				list[#list + 1] = v
			end
		end
	end
	return list
end

local function setTrackedStat(v)
	Points.inst = v
	Points.name = v and v.Name or "none"
	Points.base = v and v.Value or 0
	Points.t0 = os.time()
end

local function pointsPerHour()
	if not Points.inst or not Points.inst.Parent then
		return nil
	end
	local el = os.time() - Points.t0
	if el < 1 then
		return 0
	end
	return (Points.inst.Value - Points.base) / el * 3600
end

-- Leaderboards (best effort: reads the game's own leaderboard GUIs)
local Rank = { event = nil, clan = nil, boards = 0, updated = nil, busy = false, clanName = "", lastScan = 0 }
local EVENT_KEYS = { "leaderboard", "ranking", "event" }
local CLAN_KEYS = { "clan", "guild" }

local function clean(s)
	return string.lower((string.gsub(s or "", "<[^>]+>", "")))
end

local function nameMatches(inst, keys)
	local p = inst
	local depth = 0
	while p and p ~= game and depth < 6 do
		local n = string.lower(p.Name)
		for _, k in ipairs(keys) do
			if string.find(n, k, 1, true) then
				return true
			end
		end
		p = p.Parent
		depth = depth + 1
	end
	return false
end

local function entryOf(label, root)
	local entry = label
	while entry.Parent and entry.Parent ~= root do
		local par = entry.Parent
		if par:FindFirstChildOfClass("UIListLayout") or par:FindFirstChildOfClass("UIGridLayout") then
			return entry, par
		end
		entry = par
	end
	return label.Parent, nil
end

local function isTextObj(d)
	return d:IsA("TextLabel") or d:IsA("TextButton")
end

local function rankNumberFrom(entry)
	local objs = { entry }
	for _, d in ipairs(entry:GetDescendants()) do
		objs[#objs + 1] = d
	end
	-- 1) labels like "#12"
	for _, d in ipairs(objs) do
		if isTextObj(d) then
			local n = string.match(clean(d.Text), "^#%s*(%d+)%s*$")
			if n then
				return tonumber(n)
			end
		end
	end
	-- 2) labels like "12" / "12." (rank numbers are small)
	for _, d in ipairs(objs) do
		if isTextObj(d) then
			local n = string.match(clean(d.Text), "^%s*(%d+)%s*[%.%):]?%s*$")
			if n and tonumber(n) <= 200 then
				return tonumber(n)
			end
		end
	end
	-- 3) "12. Name"
	for _, d in ipairs(objs) do
		if isTextObj(d) then
			local n = string.match(clean(d.Text), "^#?(%d+)[%.%):%s]")
			if n and tonumber(n) <= 200 then
				return tonumber(n)
			end
		end
	end
	return nil
end

local function indexIn(entry, par)
	local sibs = {}
	for _, c in ipairs(par:GetChildren()) do
		if c:IsA("GuiObject") and c.ClassName == entry.ClassName and c.Visible then
			sibs[#sibs + 1] = c
		end
	end
	table.sort(sibs, function(a, b)
		if a.LayoutOrder ~= b.LayoutOrder then
			return a.LayoutOrder < b.LayoutOrder
		end
		return a.AbsolutePosition.Y < b.AbsolutePosition.Y
	end)
	for i, c in ipairs(sibs) do
		if c == entry then
			return i
		end
	end
	return nil
end

local function findRankIn(root, target)
	target = string.lower(target or "")
	if target == "" then
		return nil
	end
	for _, d in ipairs(root:GetDescendants()) do
		if isTextObj(d) then
			local t = clean(d.Text)
			if t ~= "" and string.find(t, target, 1, true) then
				local entry, par = entryOf(d, root)
				local r = entry and rankNumberFrom(entry)
				if not r and par and entry then
					r = indexIn(entry, par)
				end
				if r then
					return r
				end
			end
		end
	end
	return nil
end

local function detectClanName()
	for _, key in ipairs({ "Clan", "ClanName", "clan", "clanName", "Guild" }) do
		local a = player:GetAttribute(key)
		if type(a) == "string" and a ~= "" then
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

local function scanRanks()
	if Rank.busy then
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
				local class = inst.ClassName
				local namedBoard = nameMatches(inst, EVENT_KEYS) or nameMatches(inst, CLAN_KEYS)
				if class == "SurfaceGui" or class == "BillboardGui" or class == "ScreenGui" or namedBoard then
					seen[inst] = true
					candidates[#candidates + 1] = inst
				end
			end

			local n = 0
			for _, d in ipairs(workspace:GetDescendants()) do
				consider(d)
				n = n + 1
				if n % 400 == 0 then
					task.wait()
				end
			end
			local pg = player:FindFirstChild("PlayerGui")
			if pg then
				consider(pg)
				for _, d in ipairs(pg:GetDescendants()) do
					consider(d)
				end
			end

			local clanName = Rank.clanName
			if clanName == "" then
				clanName = detectClanName()
			end
			local eventRank, clanRank, found = nil, nil, 0
			for _, board in ipairs(candidates) do
				if nameMatches(board, CLAN_KEYS) then
					found = found + 1
					if clanName ~= "" then
						local r = findRankIn(board, clanName)
						if r and (not clanRank or r < clanRank) then
							clanRank = r
						end
					end
				elseif nameMatches(board, EVENT_KEYS) then
					found = found + 1
					local r = findRankIn(board, player.Name) or findRankIn(board, player.DisplayName)
					if r and (not eventRank or r < eventRank) then
						eventRank = r
					end
				end
			end
			Rank.event = eventRank
			Rank.clan = clanRank
			Rank.boards = found
			Rank.updated = os.time()
		end)
		Rank.busy = false
		if not ok then
			Rank.updated = os.time()
		end
		refreshRankUI()
	end)
end

local function rankText(r)
	return r and ("#" .. tostring(r)) or "Unranked"
end

-- Start rank scanning automatically and rescan when game UI panels appear.
task.spawn(function()
	task.wait(3)
	scanRanks()
end)

task.spawn(function()
	local pg = player:WaitForChild("PlayerGui", 20)
	if not pg then return end
	local queued = false
	pg.DescendantAdded:Connect(function(inst)
		if not (inst:IsA("ScreenGui") or inst:IsA("Frame") or inst:IsA("ScrollingFrame")) then
			return
		end
		if queued then return end
		queued = true
		task.delay(2, function()
			queued = false
			scanRanks()
		end)
	end)
end)


-- Automatic pet reader (client-replicated data only).
-- PS99's authoritative inventory is server-side; this scanner does not invoke
-- undocumented remotes or claim access to data the client has not received.
local function getPets()
    local counts, order = {}, {}
    local total = 0
    local sources = {}

    local function add(name, source)
        if name == nil then return end
        name = tostring(name)
        if name == "" or #name > 100 then return end
        if not counts[name] then
            counts[name] = 0
            order[#order + 1] = name
        end
        counts[name] = counts[name] + 1
        total = total + 1
        sources[source] = true
    end

    local function valueOf(container, keys)
        for _, key in ipairs(keys) do
            local attr = container:GetAttribute(key)
            if attr ~= nil and (type(attr) == "string" or type(attr) == "number") then
                return attr
            end
            local child = container:FindFirstChild(key)
            if child and child:IsA("ValueBase") then
                local value = child.Value
                if type(value) == "string" or type(value) == "number" then
                    return value
                end
            end
        end
        return nil
    end

    local function belongsToLocalPlayer(inst)
        local owner = valueOf(inst, {"Owner", "OwnerId", "OwnerName", "Player", "PlayerName", "UserId"})
        if owner == nil then return true end
        return owner == player.UserId
            or tostring(owner) == tostring(player.UserId)
            or tostring(owner) == player.Name
            or tostring(owner) == player.DisplayName
    end

    local function petName(inst)
        return valueOf(inst, {"PetName", " petName", "Name", "DisplayName"})
            or inst:GetAttribute("PetId")
            or inst.Name
    end

    local function scanPetContainer(container, source)
        if not container then return end
        for _, inst in ipairs(container:GetDescendants()) do
            if inst:IsA("Model") or inst:IsA("Tool") then
                local n = petName(inst)
                local lower = string.lower(tostring(n or ""))
                local tagged = inst:GetAttribute("PetName") ~= nil
                    or inst:GetAttribute("PetId") ~= nil
                    or inst:FindFirstChild("PetName") ~= nil
                    or string.find(lower, "huge", 1, true) ~= nil
                    or string.find(lower, "titanic", 1, true) ~= nil
                    or string.find(lower, "gargantuan", 1, true) ~= nil
                if tagged and belongsToLocalPlayer(inst) then
                    add(n, source)
                end
            end
        end
    end

    -- Scan only replicated, client-visible locations; no private server calls.
    scanPetContainer(player:FindFirstChild("Inventory"), "Player.Inventory")
    scanPetContainer(player:FindFirstChild("Pets"), "Player.Pets")
    scanPetContainer(player:FindFirstChild("EquippedPets"), "Player.EquippedPets")
    scanPetContainer(player:FindFirstChild("Backpack"), "Backpack")
    if player.Character then
        scanPetContainer(player.Character, "Character")
    end

    local things = workspace:FindFirstChild("__THINGS")
    if things then
        for _, child in ipairs(things:GetChildren()) do
            if string.find(string.lower(child.Name), "pet", 1, true) then
                scanPetContainer(child, "Workspace.__THINGS." .. child.Name)
            end
        end
    end

    if total == 0 then
        return "No pet inventory data replicated to this client. Full PS99 inventory cannot be read from this view.", 0, {}, {}
    end

    local parts = {}
    for i, name in ipairs(order) do
        if i > 30 then
            parts[#parts + 1] = "..."
            break
        end
        parts[#parts + 1] = counts[name] > 1 and (name .. " x" .. counts[name]) or name
    end

    local sourceNames = {}
    for source in pairs(sources) do
        sourceNames[#sourceNames + 1] = source
    end
    table.sort(sourceNames)

    return "Client-visible pets (" .. total .. "): " .. table.concat(parts, ", ")
        .. "\nSources: " .. table.concat(sourceNames, ", "), total, counts, sources
end

-- Server hop / rejoin
local function setServerStatus(t)
	if UI.serverStatus then
		UI.serverStatus.Text = t
	end
end

local function hopLowServer()
	task.spawn(function()
		setServerStatus("Searching low-player servers...")
		local baseUrl = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
			.. "/servers/Public?sortOrder=Asc&limit=100"
		local cursor, best = nil, nil
		-- Scan several pages so the choice is not limited to the first 100 server IDs.
		for page = 1, 5 do
			local url = baseUrl
			if cursor and cursor ~= "" then
				url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
			end
			local body = httpGet(url)
			if not body then
				if page == 1 then
					setServerStatus("Could not load server list (HTTP unavailable)")
					return
				end
				break
			end
			local ok, data = pcall(function()
				return HttpService:JSONDecode(body)
			end)
			if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
				if page == 1 then
					setServerStatus("Invalid server-list response")
					return
				end
				break
			end
			for _, server in ipairs(data.data) do
				if type(server) == "table"
					and type(server.id) == "string"
					and server.id ~= game.JobId
					and type(server.playing) == "number"
					and type(server.maxPlayers) == "number"
					and server.playing < server.maxPlayers
				then
					if not best or server.playing < best.playing then
						best = server
					end
				end
			end
			cursor = data.nextPageCursor
			if not cursor or cursor == "" then
				break
			end
		end
		if not best then
			setServerStatus("No other public server found")
			return
		end
		setServerStatus("Joining server: " .. best.playing .. "/" .. best.maxPlayers .. " players...")
		local okT, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, player)
		end)
		if not okT then
			setServerStatus("Teleport failed: " .. tostring(err))
		end
	end)
end

local function rejoinServer()
	setServerStatus("Rejoining...")
	task.spawn(function()
		local ok, err = pcall(function()
			if #Players:GetPlayers() <= 1 then
				TeleportService:Teleport(game.PlaceId, player)
			else
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			end
		end)
		if not ok then
			setServerStatus("Rejoin failed: " .. tostring(err))
		end
	end)
end

connect(TeleportService.TeleportInitFailed, function(_, result, msg)
	setServerStatus("Teleport failed: " .. tostring(msg or result))
end)

------------------------------------------------------------------
-- GUI helpers
------------------------------------------------------------------
local WHITE = Color3.fromRGB(255, 255, 255)
-- CHILLING theme: deep charcoal / violet with a relaxed mint accent.
local C = {
	bg1 = Color3.fromRGB(25, 23, 43),
	bg2 = Color3.fromRGB(10, 13, 27),
	side = Color3.fromRGB(16, 17, 34),
	card = Color3.fromRGB(27, 27, 49),
	cardStroke = Color3.fromRGB(83, 75, 126),
	ice = Color3.fromRGB(190, 174, 255),
	ice2 = Color3.fromRGB(91, 211, 190),
	text = Color3.fromRGB(237, 234, 255),
	muted = Color3.fromRGB(153, 151, 185),
	green = Color3.fromRGB(91, 220, 171),
	red = Color3.fromRGB(255, 105, 130),
	gold = Color3.fromRGB(255, 211, 125),
	track = Color3.fromRGB(55, 52, 82),
	dark = Color3.fromRGB(15, 15, 30),
}

local FONT_BLACK = Enum.Font.GothamBlack
local FONT_BOLD = Enum.Font.GothamBold
local FONT_MED = Enum.Font.GothamMedium
local FONT_REG = Enum.Font.Gotham
local LEFT = Enum.TextXAlignment.Left
local RIGHT = Enum.TextXAlignment.Right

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

local orderCounter = {}
local function ord(parent)
	orderCounter[parent] = (orderCounter[parent] or 0) + 1
	return orderCounter[parent]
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

------------------------------------------------------------------
-- GUI: ScreenGui + overlay (white / black screen with stats)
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
	IgnoreGuiInset = true,
	DisplayOrder = 9999,
}, guiParent)

local overlay = make("Frame", {
	Name = "Overlay",
	ZIndex = 50,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	Active = true,
	Visible = false,
}, gui)

local ovPanel = make("Frame", {
	ZIndex = 51,
	Size = UDim2.fromOffset(360, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundTransparency = 1,
}, overlay)
make("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, ovPanel)

local ovTitle = make("TextLabel", {
	ZIndex = 52,
	Size = UDim2.new(1, 0, 0, 36),
	BackgroundTransparency = 1,
	Text = "HN FIX LAG",
	Font = FONT_BLACK,
	TextSize = 28,
	LayoutOrder = ord(ovPanel),
}, ovPanel)

local ovLabels, ovValues = {}, {}
local function addOvRow(label)
	local row = make("Frame", {
		ZIndex = 52,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		LayoutOrder = ord(ovPanel),
	}, ovPanel)
	ovLabels[#ovLabels + 1] = make("TextLabel", {
		ZIndex = 53,
		Size = UDim2.new(0.5, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		Font = FONT_MED,
		TextSize = 15,
		TextXAlignment = LEFT,
	}, row)
	local v = make("TextLabel", {
		ZIndex = 53,
		Size = UDim2.new(0.5, 0, 1, 0),
		Position = UDim2.fromScale(0.5, 0),
		BackgroundTransparency = 1,
		Text = "--",
		Font = FONT_BOLD,
		TextSize = 15,
		TextXAlignment = RIGHT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	ovValues[#ovValues + 1] = v
	return v
end

local ovPlayer = addOvRow("Player")
local ovUptime = addOvRow("Uptime")
local ovFps = addOvRow("FPS")
local ovPoints = addOvRow("Points / hour")
local ovEvent = addOvRow("Event Leaderboard")
local ovClan = addOvRow("Top Clan")

local ovPets = make("TextLabel", {
	ZIndex = 52,
	Size = UDim2.new(1, 0, 0, 20),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "",
	Font = FONT_MED,
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = ord(ovPanel),
}, ovPanel)

local ScreenMode = nil -- nil / "white" / "black"
local ShowStats = true
local float
local main
local whiteSw, blackSw

local function applyScreenMode()
	local on = ScreenMode ~= nil
	local white = ScreenMode ~= "black"
	overlay.Visible = on
	overlay.BackgroundColor3 = white and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
	ovPanel.Visible = ShowStats
	local titleColor = white and Color3.fromRGB(20, 45, 90) or C.ice
	local labelColor = white and Color3.fromRGB(95, 115, 145) or C.muted
	local valueColor = white and Color3.fromRGB(20, 45, 90) or C.text
	ovTitle.TextColor3 = titleColor
	for _, l in ipairs(ovLabels) do
		l.TextColor3 = labelColor
	end
	for _, v in ipairs(ovValues) do
		v.TextColor3 = valueColor
	end
	ovPets.TextColor3 = labelColor
	-- Turning off 3D rendering saves a lot of GPU/CPU
	pcall(function()
		RunService:Set3dRenderingEnabled(not on)
	end)
	if float then
		float.Visible = on or not main.Visible
	end
end

------------------------------------------------------------------
-- GUI: main window (sidebar + header + pages)
------------------------------------------------------------------
local WIDTH, HEIGHT = 560, 316
local SIDEBAR_W = 136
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
stroke(main, C.ice, 1.5, 0.45)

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
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
}, main)

local logo = make("Frame", {
	Size = UDim2.fromOffset(34, 34),
	Position = UDim2.fromOffset(10, 10),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
}, sidebar)
corner(logo, 9)
gradient(logo, C.ice, C.ice2, 45)
make("TextLabel", {
	ZIndex = 101,
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "HN",
	TextColor3 = C.dark,
	Font = FONT_BLACK,
	TextSize = 16,
}, logo)

make("TextLabel", {
	Size = UDim2.fromOffset(84, 18),
	Position = UDim2.fromOffset(50, 10),
	BackgroundTransparency = 1,
	Text = "HN FIX LAG",
	TextColor3 = C.ice,
	Font = FONT_BLACK,
	TextSize = 13,
	TextXAlignment = LEFT,
}, sidebar)
make("TextLabel", {
	Size = UDim2.fromOffset(84, 14),
	Position = UDim2.fromOffset(50, 28),
	BackgroundTransparency = 1,
	Text = "CHILLING  |  v11",
	TextColor3 = C.muted,
	Font = FONT_MED,
	TextSize = 10,
	TextXAlignment = LEFT,
}, sidebar)
make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 16, 14),
	Position = UDim2.fromOffset(10, 46),
	BackgroundTransparency = 1,
	Text = "HoangNamCuToHub",
	TextColor3 = C.muted,
	Font = FONT_MED,
	TextSize = 10,
	TextXAlignment = LEFT,
}, sidebar)

-- User chip (bottom of the sidebar)
local chip = make("Frame", {
	Size = UDim2.fromOffset(SIDEBAR_W - 16, 44),
	Position = UDim2.fromOffset(8, HEIGHT - 52),
	BackgroundColor3 = C.card,
	BorderSizePixel = 0,
}, sidebar)
corner(chip, 10)
stroke(chip, C.cardStroke, 1, 0.5)
local avatar = make("Frame", {
	Size = UDim2.fromOffset(28, 28),
	Position = UDim2.fromOffset(8, 8),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
}, chip)
corner(avatar, 8)
gradient(avatar, C.ice, C.ice2, 45)
make("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = string.upper(string.sub(player.Name, 1, 1)),
	TextColor3 = C.dark,
	Font = FONT_BLACK,
	TextSize = 15,
}, avatar)
make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 16 - 46, 16),
	Position = UDim2.fromOffset(42, 7),
	BackgroundTransparency = 1,
	Text = player.Name,
	TextColor3 = C.text,
	Font = FONT_BOLD,
	TextSize = 11,
	TextXAlignment = LEFT,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, chip)
make("TextLabel", {
	Size = UDim2.fromOffset(SIDEBAR_W - 16 - 46, 14),
	Position = UDim2.fromOffset(42, 23),
	BackgroundTransparency = 1,
	Text = "RShift hides",
	TextColor3 = C.muted,
	Font = FONT_REG,
	TextSize = 9,
	TextXAlignment = LEFT,
}, chip)

-- Header (drag handle, tab title, FPS / ping pills, hide button)
local header = make("Frame", {
	Name = "Header",
	Size = UDim2.fromOffset(CONTENT_W, 34),
	Position = UDim2.fromOffset(CONTENT_X, 6),
	BackgroundTransparency = 1,
}, main)

local headerTitle = make("TextLabel", {
	Size = UDim2.new(1, -170, 1, 0),
	BackgroundTransparency = 1,
	Text = "Main",
	TextColor3 = C.ice,
	Font = FONT_BLACK,
	TextSize = 18,
	TextXAlignment = LEFT,
}, header)

local function makePill(x, w, text, color)
	local pill = make("Frame", {
		Size = UDim2.fromOffset(w, 24),
		Position = UDim2.new(1, x, 0.5, -12),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}, header)
	corner(pill, 12)
	stroke(pill, C.cardStroke, 1, 0.4)
	return make("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		Font = FONT_BOLD,
		TextSize = 11,
	}, pill)
end

local fpsPill = makePill(-(26 + 6 + 60 + 6 + 62), 62, "-- FPS", C.green)
local pingPill = makePill(-(26 + 6 + 60), 60, "-- ms", C.gold)

local hideBtn = make("TextButton", {
	Size = UDim2.fromOffset(26, 24),
	Position = UDim2.new(1, -26, 0.5, -12),
	BackgroundColor3 = C.card,
	Text = "-",
	TextColor3 = C.ice,
	Font = FONT_BLACK,
	TextSize = 16,
	AutoButtonColor = true,
}, header)
corner(hideBtn, 12)
stroke(hideBtn, C.cardStroke, 1, 0.4)

makeDraggable(header, main, nil)
makeDraggable(sidebar, main, nil)

-- Pages + sidebar navigation
local TAB_NAMES = { "Main", "Info", "Server", "Rank", "Optimize", "Settings", "Webhook" }
local pages, navButtons = {}, {}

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

	local y = 66 + (i - 1) * 29
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(SIDEBAR_W - 16, 26),
		Position = UDim2.fromOffset(8, y),
		BackgroundColor3 = C.ice,
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = C.muted,
		Font = FONT_BOLD,
		TextSize = 13,
		TextXAlignment = LEFT,
		AutoButtonColor = false,
	}, sidebar)
	corner(btn, 8)
	make("UIPadding", { PaddingLeft = UDim.new(0, 28) }, btn)
	local dot = make("Frame", {
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.fromOffset(18, y + 9),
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

-- Card + row builders
local function newCard(page, titleText)
	local card = make("Frame", {
		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		LayoutOrder = ord(page),
	}, page)
	corner(card, 10)
	stroke(card, C.cardStroke, 1, 0.45)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
	}, card)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)
	if titleText then
		make("TextLabel", {
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Text = titleText,
			TextColor3 = C.ice,
			Font = FONT_BLACK,
			TextSize = 14,
			TextXAlignment = LEFT,
			LayoutOrder = ord(card),
		}, card)
	end
	return card
end

local function newRow(card, h)
	return make("Frame", {
		Size = UDim2.new(1, 0, 0, h or 28),
		BackgroundTransparency = 1,
		LayoutOrder = ord(card),
	}, card)
end

local function addText(card, text, color)
	return make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color or C.muted,
		Font = FONT_REG,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = LEFT,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = ord(card),
	}, card)
end

local function addInfoRow(card, label, h, wrap)
	local row = newRow(card, h or 22)
	make("TextLabel", {
		Size = UDim2.new(0, 130, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		TextColor3 = C.muted,
		Font = FONT_MED,
		TextSize = 12,
		TextXAlignment = LEFT,
		TextYAlignment = wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
	}, row)
	return make("TextLabel", {
		Size = UDim2.new(1, -134, 1, 0),
		Position = UDim2.fromOffset(134, 0),
		BackgroundTransparency = 1,
		Text = "--",
		TextColor3 = C.text,
		Font = FONT_BOLD,
		TextSize = 12,
		TextXAlignment = RIGHT,
		TextWrapped = wrap and true or false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextYAlignment = wrap and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
	}, row)
end

-- Switch with label. Returns {on=bool, set=function(v, silent)}
local function addSwitch(card, text, default, onChange)
	local row = newRow(card, 28)
	make("TextLabel", {
		Size = UDim2.new(1, -56, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 13,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	local track = make("TextButton", {
		Size = UDim2.fromOffset(42, 22),
		Position = UDim2.new(1, -42, 0.5, -11),
		BackgroundColor3 = C.track,
		Text = "",
		AutoButtonColor = false,
	}, row)
	corner(track, 11)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, track)
	corner(knob, 8)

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

-- Check box row. Returns {on=bool, set=function(v, silent)}
local function addCheck(card, text, default, onChange)
	local row = newRow(card, 24)
	local btn = make("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, row)
	local box = make("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(0, 0, 0.5, -9),
		BackgroundColor3 = C.track,
		BorderSizePixel = 0,
	}, btn)
	corner(box, 5)
	local dot = make("Frame", {
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.fromOffset(5, 5),
		BackgroundColor3 = C.dark,
		BorderSizePixel = 0,
		Visible = false,
	}, box)
	corner(dot, 2)
	make("TextLabel", {
		Size = UDim2.new(1, -28, 1, 0),
		Position = UDim2.fromOffset(28, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 13,
		TextXAlignment = LEFT,
	}, btn)

	local obj = { on = false }
	function obj.set(v, silent)
		obj.on = v and true or false
		box.BackgroundColor3 = obj.on and C.ice or C.track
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

local function addButton(card, text, color, textColor)
	local b = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = color or C.ice,
		Text = text,
		TextColor3 = textColor or C.dark,
		Font = FONT_BOLD,
		TextSize = 13,
		AutoButtonColor = true,
		LayoutOrder = ord(card),
	}, card)
	corner(b, 8)
	return b
end

local function addButtonPair(card, textA, textB, colorA, colorB)
	local row = newRow(card, 28)
	local a = make("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		BackgroundColor3 = colorA or C.ice,
		Text = textA,
		TextColor3 = C.dark,
		Font = FONT_BOLD,
		TextSize = 13,
	}, row)
	local b = make("TextButton", {
		Size = UDim2.new(0.5, -3, 1, 0),
		Position = UDim2.new(0.5, 3, 0, 0),
		BackgroundColor3 = colorB or C.ice2,
		Text = textB,
		TextColor3 = C.dark,
		Font = FONT_BOLD,
		TextSize = 13,
	}, row)
	corner(a, 8)
	corner(b, 8)
	return a, b
end

-- Stepper: label, [-] [textbox] [+]
local function addStepper(card, labelText, initial, step, onChange)
	local row = newRow(card, 28)
	make("TextLabel", {
		Size = UDim2.new(1, -154, 1, 0),
		BackgroundTransparency = 1,
		Text = labelText,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 13,
		TextXAlignment = LEFT,
	}, row)
	local function sbtn(x, text)
		local b = make("TextButton", {
			Size = UDim2.fromOffset(26, 26),
			Position = UDim2.new(1, x, 0.5, -13),
			BackgroundColor3 = C.ice2,
			Text = text,
			TextColor3 = C.dark,
			Font = FONT_BLACK,
			TextSize = 16,
		}, row)
		corner(b, 8)
		return b
	end
	local minus = sbtn(-148, "-")
	local plus = sbtn(-26, "+")
	local box = make("TextBox", {
		Size = UDim2.fromOffset(88, 26),
		Position = UDim2.new(1, -118, 0.5, -13),
		BackgroundColor3 = C.dark,
		Text = tostring(initial),
		PlaceholderText = "number",
		PlaceholderColor3 = C.muted,
		TextColor3 = C.ice,
		Font = FONT_BOLD,
		TextSize = 13,
		ClearTextOnFocus = false,
	}, row)
	corner(box, 8)
	stroke(box, C.cardStroke, 1, 0.3)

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

local function addTextBox(card, labelText, placeholder, onChange)
	local row = newRow(card, 28)
	make("TextLabel", {
		Size = UDim2.new(1, -160, 1, 0),
		BackgroundTransparency = 1,
		Text = labelText,
		TextColor3 = C.text,
		Font = FONT_MED,
		TextSize = 13,
		TextXAlignment = LEFT,
	}, row)
	local box = make("TextBox", {
		Size = UDim2.fromOffset(150, 26),
		Position = UDim2.new(1, -150, 0.5, -13),
		BackgroundColor3 = C.dark,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = C.muted,
		TextColor3 = C.ice,
		Font = FONT_BOLD,
		TextSize = 12,
		ClearTextOnFocus = false,
	}, row)
	corner(box, 8)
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

local cFly = newCard(pMain, "Fly")
UI.flySwitch = addSwitch(cFly, "Fly  (PC: F)", false, function(on)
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
local upBtn, downBtn = addButtonPair(cFly, "Up (hold)", "Down (hold)", C.ice, C.ice2)
bindHold(upBtn, "Up")
bindHold(downBtn, "Down")

local cSpeed = newCard(pMain, "Speed")
addSwitch(cSpeed, "Speed (WalkSpeed lock)", false, function(on)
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
addSwitch(cSpeed, "CFrame Speed", false, function(on)
	State.CSpeed = on
end)
addStepper(cSpeed, "Speed value", State.WalkSpeed, 10, function(v)
	State.WalkSpeed = v
end)
addText(cSpeed, "Type any number in the box, there is no limit.")

local cPatch = newCard(pMain, "Patches")
addSwitch(cPatch, "Anti AFK", false, function(on)
	setAntiAfk(on)
end)

end

------------------------------------------------------------------
-- Page 2: Info
------------------------------------------------------------------
do
local pInfo = pages[2]

local cPlayer = newCard(pInfo, "Player")
addInfoRow(cPlayer, "Username").Text = "@" .. player.Name
addInfoRow(cPlayer, "Display name").Text = player.DisplayName
addInfoRow(cPlayer, "User ID").Text = tostring(player.UserId)
addInfoRow(cPlayer, "Account age").Text = tostring(player.AccountAge) .. " days"

local cServer = newCard(pInfo, "Game & Server")
local infoGame = addInfoRow(cServer, "Game", 34, true)
infoGame.Text = "Loading..."
UI.infoPlayers = addInfoRow(cServer, "Players in server")
UI.infoPing = addInfoRow(cServer, "Ping")
UI.infoFps = addInfoRow(cServer, "FPS")
UI.infoUptime = addInfoRow(cServer, "Uptime (script)")
local cRoster = newCard(pInfo, "Players in this server")
UI.rosterLabel = addText(cRoster, "Loading player list...", C.text)

local cPets = newCard(pInfo, "Auto-scanned Pets (client-visible data only)")
UI.petsLabel = addText(cPets, "Auto-scanning...", C.text)
local petsBtn = addButton(cPets, "Refresh pets")

-- Game name needs one web request, so it loads in the background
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

UI.lastPets = ""
function UI.refreshPets()
	local ok, text = pcall(getPets)
	if not ok then
		text = "No pet data detected (depends on the game)"
	end
	UI.lastPets = text
	UI.petsLabel.Text = text
	ovPets.Text = text
end
connect(petsBtn.Activated, UI.refreshPets)

end

------------------------------------------------------------------
-- Page 3: Server
------------------------------------------------------------------
do
local pServer = pages[3]
local cHop = newCard(pServer, "Server Hop")
UI.hopPlayers = addInfoRow(cHop, "Players in server")
local hopBtn, rejoinBtn = addButtonPair(cHop, "Hop Low Server", "Rejoin Server", C.ice, C.ice2)
UI.serverStatus = addText(cHop, "Ready. Hop Low Server joins the public server with the fewest players.")
connect(hopBtn.Activated, hopLowServer)
connect(rejoinBtn.Activated, rejoinServer)

end

------------------------------------------------------------------
-- Page 4: Rank
------------------------------------------------------------------
do
local pRank = pages[4]

local cBoards = newCard(pRank, "Leaderboards")
local rankEvent = addInfoRow(cBoards, "Event Leaderboard")
local rankClan = addInfoRow(cBoards, "Top Clan")
addTextBox(cBoards, "Clan name (optional)", "auto detect", function(text)
	Rank.clanName = text or ""
end)
local rankRefreshBtn = addButton(cBoards, "Refresh ranks")
local rankStatus = addText(cBoards, "Not scanned yet.")

local cPts = newCard(pRank, "Points / hour")
UI.ptsStat = addInfoRow(cPts, "Tracked stat")
UI.ptsRate = addInfoRow(cPts, "Points / hour")
UI.ptsGain = addInfoRow(cPts, "Gained")
local nextStatBtn, resetPtsBtn = addButtonPair(cPts, "Next stat", "Reset", C.ice, C.ice2)
addText(cPts, "Uses the numeric stats in the game's leaderstats. If the game has none, this stays empty.")

refreshRankUI = function()
	rankEvent.Text = rankText(Rank.event)
	rankClan.Text = rankText(Rank.clan)
	ovEvent.Text = rankText(Rank.event)
	ovClan.Text = rankText(Rank.clan)
	if Rank.updated then
		rankStatus.Text = "Updated " .. fmtTime(Rank.updated % 86400) .. " UTC | boards found: " .. tostring(Rank.boards)
	end
end

connect(rankRefreshBtn.Activated, function()
	rankStatus.Text = "Auto-scanning..."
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
-- Page 5: Optimize
------------------------------------------------------------------
do
local pOpt = pages[5]

local cOpt = newCard(pOpt, "Optimizer")
local optSwitch = addSwitch(cOpt, "Optimizer", false, function(on)
	OptOn = on
	refreshOptimizer()
end)
UI.optStatus = addText(cOpt, "Optimizer OFF", C.text)
local maxBtn = addButton(cOpt, "MAX LAG REDUCTION")
addText(cOpt, "MAX turns every option below ON. Hide Other Players and Hide Map can affect gameplay visuals; switch them off if needed. Switch Optimizer OFF to restore supported changes.")

local cWhat = newCard(pOpt, "What To Optimize")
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

connect(maxBtn.Activated, function()
	for _, o in ipairs(OPTIONS) do
		o.check.set(true, true)
	end
	OptOn = true
	optSwitch.set(true, true)
	refreshOptimizer()
end)

local cScreen = newCard(pOpt, "Screen Saver")
local statsSw
whiteSw = addSwitch(cScreen, "White Screen", false, function(on)
	if on then
		ScreenMode = "white"
		blackSw.set(false, true)
	elseif ScreenMode == "white" then
		ScreenMode = nil
	end
	applyScreenMode()
end)
blackSw = addSwitch(cScreen, "Black Screen", false, function(on)
	if on then
		ScreenMode = "black"
		whiteSw.set(false, true)
	elseif ScreenMode == "black" then
		ScreenMode = nil
	end
	applyScreenMode()
end)
statsSw = addSwitch(cScreen, "Show Stats on Screen", true, function(on)
	ShowStats = on
	applyScreenMode()
end)
addText(cScreen, "The screen saver also turns 3D rendering off. Tap the floating HN button above the screen to restore the menu.")

local CLEAR_TEXT = "Clear Terrain (rejoin to undo)"
local clearBtn = addButton(cScreen, CLEAR_TEXT, C.red, WHITE)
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

end

------------------------------------------------------------------
-- Page 6: Settings
------------------------------------------------------------------
do
local pSet = pages[6]

local cMenu = newCard(pSet, "Menu")
addText(cMenu, "Tap '-' (top right) to hide the menu. A floating HN button appears, tap it to open the menu again. PC: RightShift shows/hides.")

local cScript = newCard(pSet, "Script")
addText(cScript, "Stop Script closes the menu, turns every feature off and restores the game.")
local STOP_TEXT = "Stop Script"
local stopBtn = addButton(cScript, STOP_TEXT, C.red, WHITE)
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

end

------------------------------------------------------------------
-- Page 7: Webhook (automatic monitoring of newly replicated pet entries)
------------------------------------------------------------------
do
local pWebhook = pages[7]
local cHook = newCard(pWebhook, "Discord Webhook")
local webhookUrl = ""
local webhookEnabled = false
local webhookKinds = { Huge = true, Titanic = true, Gargantuan = true }
local webhookStatus

addText(cHook, "Paste a Discord webhook URL. Keep it private: anyone with this URL can post to your channel.")
addTextBox(cHook, "Webhook URL", "https://discord.com/api/webhooks/...", function(v)
    webhookUrl = tostring(v or "")
end)

local function postWebhook(title, body)
    if webhookUrl == "" then
        if webhookStatus then webhookStatus.Text = "Paste a webhook URL first." end
        return false
    end
    local req = request or http_request or (syn and syn.request)
    if not req then
        if webhookStatus then webhookStatus.Text = "HTTP request is unavailable in this environment." end
        return false
    end
    local payload = HttpService:JSONEncode({
        username = "HN FIX LAG",
        embeds = {{
            title = title,
            description = body,
            color = 5814783,
            footer = { text = "HN FIX LAG | Pet Simulator 99" },
            timestamp = DateTime.now():ToIsoDate()
        }}
    })
    local ok, response = pcall(req, {
        Url = webhookUrl,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = payload
    })
    local code = ok and type(response) == "table" and (response.StatusCode or response.Status or 0) or 0
    local success = ok and (code == 200 or code == 204)
    if webhookStatus then
        webhookStatus.Text = success and "Webhook sent successfully." or "Webhook failed. Check URL / executor HTTP support."
    end
    return success
end

local hookToggle = addSwitch(cHook, "Enable Webhook alerts", false, function(on)
    webhookEnabled = on
    webhookStatus.Text = on and "Auto-scanning replicated pet objects only. Full inventory requires a supported game data source." or "Webhook alerts OFF."
end)
addSwitch(cHook, "Huge", true, function(on) webhookKinds.Huge = on end)
addSwitch(cHook, "Titanic", true, function(on) webhookKinds.Titanic = on end)
addSwitch(cHook, "Gargantuan", true, function(on) webhookKinds.Gargantuan = on end)
local testBtn = addButton(cHook, "Send Test Webhook")
webhookStatus = addText(cHook, "Webhook alerts OFF. Paste URL and send a test.", C.text)
connect(testBtn.Activated, function()
    postWebhook("HN FIX LAG — Test", "Webhook connection test from @" .. player.Name .. " (" .. tostring(player.UserId) .. ").")
end)

-- Poll automatically for newly visible rare-pet entries.
-- Initial scan establishes a baseline to avoid sending old inventory as new loot.
task.spawn(function()
    local previousCounts = nil
    while gui and gui.Parent do
        task.wait(8)
        if webhookEnabled then
            local ok, _, _, counts = pcall(getPets)
            if ok and type(counts) == "table" then
                if previousCounts then
                    for petName, count in pairs(counts) do
                        local oldCount = previousCounts[petName] or 0
                        if count > oldCount then
                            local lower = string.lower(petName)
                            local kind =
                                string.find(lower, "gargantuan", 1, true) and "Gargantuan"
                                or (string.find(lower, "titanic", 1, true) and "Titanic")
                                or (string.find(lower, "huge", 1, true) and "Huge")
                            if kind and webhookKinds[kind] then
                                postWebhook(kind .. " pet detected",
                                    "Account: @" .. player.Name
                                    .. "\nPet: " .. petName
                                    .. "\nObserved count: " .. tostring(count)
                                    .. "\nGame: Pet Simulator 99"
                                    .. "\nSource: client-replicated data; verify in-game.")
                            end
                        end
                    end
                end
                previousCounts = counts
                if webhookStatus then
                    webhookStatus.Text = "Auto-scanning client-visible pet data. Inventory access depends on PS99 replication."
                end
            end
        else
            previousCounts = nil
        end
    end
end)
end

selectTab(1)

------------------------------------------------------------------
-- Floating HN button (shown when the menu is hidden)
------------------------------------------------------------------
float = make("TextButton", {
	Name = "FloatHN",
	ZIndex = 100,
	Size = UDim2.fromOffset(50, 50),
	Position = UDim2.new(0, 14, 0.4, 0),
	BackgroundColor3 = WHITE,
	Text = "",
	AutoButtonColor = false,
	Active = true,
	Visible = false,
}, gui)
corner(float, 25)
gradient(float, C.ice, C.ice2, 45)
stroke(float, WHITE, 2, 0.2)
make("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "HN",
	TextColor3 = C.dark,
	Font = FONT_BLACK,
	TextSize = 20,
}, float)

local function setMenuVisible(v)
	main.Visible = v
	float.Visible = not v or ScreenMode ~= nil
end

makeDraggable(float, float, function()
	if ScreenMode then
		ScreenMode = nil
		if whiteSw then whiteSw.set(false, true) end
		if blackSw then blackSw.set(false, true) end
		applyScreenMode()
	end
	setMenuVisible(true)
end)
connect(hideBtn.Activated, function()
	setMenuVisible(false)
end)

connect(UserInputService.InputBegan, function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		UI.flySwitch.set(not State.Fly)
	elseif input.KeyCode == Enum.KeyCode.RightShift then
		setMenuVisible(not main.Visible)
	end
end)

------------------------------------------------------------------
-- Main loop: FPS, uptime, labels, overlay stats, periodic scans
------------------------------------------------------------------
local curFps = 0
local fpsAcc, fpsN, secAcc = 0, 0, 0
local petTimer, statTimer = 0, 0

local function tickSecond()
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
				label = label .. "  [YOU]"
			end
			roster[#roster + 1] = label
		end
		table.sort(roster)
		UI.rosterLabel.Text = table.concat(roster, "\n")
	end

	-- Points per hour (auto pick the first leaderstat when it appears)
	statTimer = statTimer + 1
	if not Points.inst and statTimer % 3 == 0 then
		local list = findStats()
		if #list > 0 then
			setTrackedStat(list[1])
		end
	end
	local rate = pointsPerHour()
	if Points.inst and Points.inst.Parent then
		UI.ptsStat.Text = Points.name
		UI.ptsRate.Text = abbr(rate) .. " /h"
		UI.ptsGain.Text = abbr(Points.inst.Value - Points.base)
	else
		UI.ptsStat.Text = "none"
		UI.ptsRate.Text = "--"
		UI.ptsGain.Text = "--"
	end

	UI.optStatus.Text = OptOn and ("Optimizer ON | " .. tostring(totalChanges()) .. " objects optimized") or "Optimizer OFF"

	-- Pets and ranks refresh in the background
	petTimer = petTimer + 1
	if petTimer >= 8 or UI.lastPets == "" then
		petTimer = 0
		UI.refreshPets()
	end
	local now = os.time()
	if now - Rank.lastScan >= 20 and (Rank.lastScan > 0 or up >= 3) then
		scanRanks()
	end

	-- White / black screen stats
	if overlay.Visible and ShowStats then
		ovPlayer.Text = (player.DisplayName ~= player.Name) and (player.DisplayName .. " (@" .. player.Name .. ")") or ("@" .. player.Name)
		ovUptime.Text = upText
		ovFps.Text = tostring(curFps)
		ovPoints.Text = (Points.inst and Points.inst.Parent) and (abbr(rate) .. " /h  (" .. Points.name .. ")") or "--"
	end
end

connect(RunService.RenderStepped, function(dt)
	fpsAcc = fpsAcc + dt
	fpsN = fpsN + 1
	if fpsAcc >= 0.5 then
		curFps = math.floor(fpsN / fpsAcc + 0.5)
		fpsPill.Text = tostring(curFps) .. " FPS"
		local ping = getPing()
		pingPill.Text = ping and (tostring(ping) .. " ms") or "-- ms"
		fpsAcc, fpsN = 0, 0
	end
	secAcc = secAcc + dt
	if secAcc >= 1 then
		secAcc = 0
		pcall(tickSecond)
	end
end)

-- Open animation
main.Size = UDim2.fromOffset(WIDTH, 40)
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
	for _, F in ipairs(Features) do
		F.disable()
	end
	if addConn then
		addConn:Disconnect()
		addConn = nil
	end
	pcall(function()
		RunService:Set3dRenderingEnabled(true)
	end)
	setAntiAfk(false)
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

------------------------------------------------------------------
-- Startup notice: HN FIX LAG da chay thanh cong
------------------------------------------------------------------
local NOTICE = "HN FIX LAG đã chạy thành công"

local toast = make("Frame", {
	Name = "Toast",
	Size = UDim2.fromOffset(340, 42),
	Position = UDim2.new(0.5, -170, 0, -60),
	BackgroundColor3 = C.dark,
	BorderSizePixel = 0,
}, gui)
corner(toast, 12)
stroke(toast, C.ice, 1.5, 0.3)
make("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = NOTICE,
	TextColor3 = C.ice,
	Font = Enum.Font.SourceSansBold,
	TextSize = 22,
}, toast)
TweenService:Create(toast, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Position = UDim2.new(0.5, -170, 0, 14),
}):Play()
task.delay(4, function()
	if toast.Parent then
		TweenService:Create(toast, TweenInfo.new(0.4), { Position = UDim2.new(0.5, -170, 0, -60) }):Play()
	end
end)
task.delay(5, function()
	if toast.Parent then
		toast:Destroy()
	end
end)

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = "HN FIX LAG",
		Text = NOTICE,
		Duration = 5,
	})
end)
