--[[
    HoangNamCuToHub v13.4 UNIVERSAL (CHILLING)
    Compatible : Delta, Fluxus, Codex, Arceus X, Hydrogen, Wave, Solara & Standard Executors
    Platform   : Roblox - Pet Simulator 99 (Client-Side)
    Theme      : CHILLING (Deep Violet & Mint)
    Tabs       : Main | Farm | Info | Server | Rank | Optimize | Settings | Webhook
]]

local function runHoangNamHub()
	if not game:IsLoaded() then
		pcall(function()
			game.Loaded:Wait()
		end)
	end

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
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local player = Players.LocalPlayer
	if not player then
		local t0 = os.clock()
		while not Players.LocalPlayer and (os.clock() - t0) < 15 do
			task.wait(0.1)
		end
		player = Players.LocalPlayer
	end
	if not player then
		return
	end

	local env = (type(getgenv) == "function" and getgenv()) or _G
	local startTime = os.time()

	-- Clean previous instance safely
	if type(env.HoangNamCuToHubCleanup) == "function" then
		pcall(env.HoangNamCuToHubCleanup)
	end
	pcall(function()
		RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
	end)

	------------------------------------------------------------------
	-- 1. Core State & Universal Executor Safe Helpers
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
		Alive = true,
	}

	local connections = {}
	local function connect(signal, fn)
		if not signal then
			return nil
		end
		local ok, c = pcall(function()
			return signal:Connect(fn)
		end)
		if ok and c then
			connections[#connections + 1] = c
			return c
		end
		return nil
	end

	local cleanup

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

	-- Universal GUI Parent Resolver (Tested for Delta, Fluxus, Codex, CoreGui, PlayerGui)
	local function createRootScreenGui()
		local candidates = {}
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then
				candidates[#candidates + 1] = h
			end
		end
		local pg = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
		if pg then
			candidates[#candidates + 1] = pg
		end
		local okC, cg = pcall(function()
			return game:GetService("CoreGui")
		end)
		if okC and typeof(cg) == "Instance" then
			candidates[#candidates + 1] = cg
		end

		for _, parentObj in ipairs(candidates) do
			local oldGui = parentObj:FindFirstChild("HoangNamCuToHub")
			if oldGui then
				pcall(function()
					oldGui:Destroy()
				end)
			end
			local sg = Instance.new("ScreenGui")
			sg.Name = "HoangNamCuToHub"
			sg.ResetOnSpawn = false
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			pcall(function()
				sg.IgnoreGuiInset = true
			end)
			pcall(function()
				sg.DisplayOrder = 9999
			end)
			local okParent = pcall(function()
				sg.Parent = parentObj
			end)
			if okParent and sg.Parent == parentObj then
				return sg
			end
			pcall(function()
				sg:Destroy()
			end)
		end

		-- Last-resort fallback
		local fallbackPg = player:WaitForChild("PlayerGui")
		local sg = Instance.new("ScreenGui")
		sg.Name = "HoangNamCuToHub"
		sg.ResetOnSpawn = false
		sg.Parent = fallbackPg
		return sg
	end

	local function getHttpRequest()
		if type(syn) == "table" and type(syn.request) == "function" then
			return syn.request
		end
		if type(http) == "table" and type(http.request) == "function" then
			return http.request
		end
		if type(http_request) == "function" then
			return http_request
		end
		if type(request) == "function" then
			return request
		end
		if type(fluxus) == "table" and type(fluxus.request) == "function" then
			return fluxus.request
		end
		return nil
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

	local canRequire = (type(require) == "function")
	local moduleCache = {}
	local function safeRequire(inst)
		if not canRequire or typeof(inst) ~= "Instance" or not inst:IsA("ModuleScript") then
			return nil
		end
		if moduleCache[inst] ~= nil then
			return moduleCache[inst] or nil
		end
		local ok, mod = pcall(require, inst)
		if ok and mod ~= nil then
			moduleCache[inst] = mod
			return mod
		end
		moduleCache[inst] = false
		return nil
	end

	local function libraryFolder()
		return ReplicatedStorage:FindFirstChild("Library")
	end

	local function libraryClientModule(name)
		local lib = libraryFolder()
		local client = lib and lib:FindFirstChild("Client")
		return client and client:FindFirstChild(name)
	end

	------------------------------------------------------------------
	-- 2. Movement: Fly, WalkSpeed Lock, CFrame Speed, Independent Anti-AFK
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
			if pm and canRequire then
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
	connect(RunService.Stepped, applySpeed)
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

	local boundRenderStep = pcall(function()
		RunService:BindToRenderStep("HoangNamCuToHubLoop", Enum.RenderPriority.Camera.Value - 1, onFrame)
	end)
	if not boundRenderStep then
		connect(RunService.RenderStepped, onFrame)
	end

	-- Anti-AFK (Completely independent of White/Black Screen Saver)
	local afkActive = false
	local afkConn
	local afkInputConn
	local afkHeartbeatConn
	local afkLastPulse = 0
	local afkPulseCount = 0
	local afkLastReason = "Ready"
	local afkLastRealInput = os.clock()
	local afkPulseToken = 0

	local function is3DRenderingActive()
		local ok, val = pcall(function()
			return RunService:Is3dRenderingEnabled()
		end)
		if ok then
			return val == true
		end
		return true
	end

	local function pulseAntiAfk(reason)
		if not afkActive or not State.Alive then
			return
		end
		afkPulseToken = afkPulseToken + 1
		local token = afkPulseToken
		afkPulseCount = afkPulseCount + 1
		afkLastPulse = os.time()
		afkLastReason = reason or "Keepalive"

		local cam = workspace.CurrentCamera
		local camCf = (cam and cam.CFrame) or CFrame.new()

		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new(0, 0), camCf)
		end)

		if is3DRenderingActive() and not State.Fly and cam and cam.CameraType ~= Enum.CameraType.Scriptable then
			pcall(function()
				local origCf = cam.CFrame
				cam.CFrame = origCf * CFrame.Angles(0, 0.0015, 0)
				task.delay(0.08, function()
					if afkActive and State.Alive and token == afkPulseToken and not State.Fly and workspace.CurrentCamera == cam and cam.CameraType ~= Enum.CameraType.Scriptable then
						pcall(function()
							if is3DRenderingActive() then
								cam.CFrame = origCf
							end
						end)
					end
				end)
			end)
		end
	end

	local function setAntiAfk(on)
		afkActive = on and true or false
		afkPulseToken = afkPulseToken + 1
		if afkActive then
			afkLastRealInput = os.clock()
			if not afkConn and player and player.Idled then
				afkConn = player.Idled:Connect(function(idleTime)
					if afkActive and State.Alive then
						pulseAntiAfk("Idled(" .. tostring(math.floor(tonumber(idleTime) or 0)) .. "s)")
					end
				end)
			end
			if not afkInputConn then
				afkInputConn = UserInputService.InputBegan:Connect(function()
					afkLastRealInput = os.clock()
				end)
			end
			if not afkHeartbeatConn then
				local nextPulseAt = os.clock() + 300
				afkHeartbeatConn = RunService.Heartbeat:Connect(function()
					if not afkActive or not State.Alive then
						return
					end
					local now = os.clock()
					if now >= nextPulseAt or (now - afkLastRealInput) >= 600 then
						nextPulseAt = now + 300
						afkLastRealInput = now
						pulseAntiAfk("Timer")
					end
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
			afkLastReason = "OFF"
		end
	end

	------------------------------------------------------------------
	-- 3. SUPER FIX LAG Optimizer Engine (Deduplicated, Batched, Restorable)
	------------------------------------------------------------------
	local function rawGet(i, p)
		return i[p]
	end

	local function rawSet(i, p, v)
		i[p] = v
	end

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
						for _ = 1, batchLimit do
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
		Features[#Features + 1] = F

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
			if type(sethiddenproperty) == "function" and type(gethiddenproperty) == "function" then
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
	-- 4. Fast Save / Zone / Pet Reader (Universal Safe Lookup)
	------------------------------------------------------------------
	local getSaveData
	do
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

		local gcCache = { t = -100, data = nil }
		local function findSaveViaGC()
			if type(getgc) ~= "function" then
				return nil
			end
			local now = os.clock()
			if gcCache.data and now - gcCache.t < 45 then
				return gcCache.data
			end
			if not gcCache.data and now - gcCache.t < 15 then
				return nil
			end
			gcCache.t = now
			gcCache.data = nil
			local ok, objs = pcall(getgc, true)
			if not ok or type(objs) ~= "table" then
				return nil
			end
			for i = 1, #objs do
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

		function getSaveData()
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
	end

	-- Live Zone Reader (Zone 1, Zone Event, Current Map Area)
	local ZoneInfo = {
		display = "Detecting...",
		rawId = nil,
		isEvent = false,
		source = "none",
	}

	local function formatZoneValue(val, isEventHint)
		if val == nil then
			return nil
		end
		if type(val) == "table" then
			local id = val.Id or val.id or val.ZoneId or val.Name or val.name or val.DisplayName or val.Title
			local num = val.ZoneNumber or val.Number or val.Index or val.Tier
			if id ~= nil then
				local s = tostring(id)
				if num and not string.find(s, tostring(num), 1, true) then
					return "Zone " .. tostring(num) .. " (" .. s .. ")"
				end
				return s
			end
			if num ~= nil then
				return "Zone " .. tostring(num)
			end
			return nil
		end
		local s = tostring(val)
		if s == "" then
			return nil
		end
		local numOnly = s:match("^%d+$")
		if numOnly then
			return "Zone " .. numOnly
		end
		if isEventHint and not string.find(string.lower(s), "event", 1, true) then
			return "Zone Event (" .. s .. ")"
		end
		return s
	end

	local function updateCurrentZone()
		local bestZone = nil
		local isEvent = false
		local source = "none"

		for _, modName in ipairs({ "EventCmds", "EventZoneCmds", "EventMapCmds" }) do
			local mod = safeRequire(libraryClientModule(modName))
			if type(mod) == "table" then
				for _, fnName in ipairs({ "GetCurrentZone", "GetZone", "GetActiveZone", "GetCurrentEvent", "InEvent" }) do
					if type(mod[fnName]) == "function" then
						local ok, res = pcall(mod[fnName])
						if ok and res ~= nil and res ~= false then
							if res == true then
								isEvent = true
							else
								local fmt = formatZoneValue(res, true)
								if fmt then
									bestZone = fmt
									isEvent = true
									source = modName .. "." .. fnName
									break
								end
							end
						end
					end
				end
			end
			if bestZone then
				break
			end
		end

		if not bestZone then
			for _, modName in ipairs({ "MapCmds", "ZoneCmds", "WorldCmds", "AreaCmds" }) do
				local mod = safeRequire(libraryClientModule(modName))
				if type(mod) == "table" then
					for _, fnName in ipairs({ "GetCurrentZone", "GetZone", "GetPlayerZone", "GetMaxZone" }) do
						if type(mod[fnName]) == "function" then
							local ok, res = pcall(mod[fnName])
							if ok and res ~= nil then
								local fmt = formatZoneValue(res, false)
								if fmt then
									bestZone = fmt
									source = modName .. "." .. fnName
									if string.find(string.lower(fmt), "event", 1, true) then
										isEvent = true
									end
									break
								end
							end
						end
					end
				end
				if bestZone then
					break
				end
			end
		end

		if not bestZone then
			for _, attr in ipairs({ "CurrentZone", "Zone", "ZoneId", "EventZone", "Area", "MapZone" }) do
				local ok, v = pcall(function()
					return player:GetAttribute(attr)
				end)
				if ok and v ~= nil and tostring(v) ~= "" then
					local ev = string.find(string.lower(attr), "event", 1, true) ~= nil
					bestZone = formatZoneValue(v, ev)
					isEvent = ev or string.find(string.lower(tostring(bestZone)), "event", 1, true) ~= nil
					source = "PlayerAttr." .. attr
					break
				end
			end
		end

		if not bestZone then
			local things = workspace:FindFirstChild("__THINGS")
			local brkFolder = things and things:FindFirstChild("Breakables")
			if brkFolder then
				local kids = brkFolder:GetChildren()
				for i = 1, math.min(#kids, 15) do
					local item = kids[i]
					local okZ, z = pcall(function()
						return item:GetAttribute("ZoneId") or item:GetAttribute("Zone") or item:GetAttribute("Area")
					end)
					if okZ and z ~= nil and tostring(z) ~= "" then
						bestZone = formatZoneValue(z, false)
						isEvent = string.find(string.lower(tostring(bestZone)), "event", 1, true) ~= nil
						source = "Breakables.ZoneId"
						break
					end
				end
			end
		end

		if not bestZone then
			local data = getSaveData()
			if type(data) == "table" then
				for _, k in ipairs({ "CurrentZone", "Zone", "MaxZone", "UnlockedZones" }) do
					local v = data[k]
					if type(v) == "string" or type(v) == "number" then
						bestZone = formatZoneValue(v, false)
						source = "Save." .. k
						break
					end
				end
			end
		end

		if bestZone then
			if isEvent and not string.find(string.lower(bestZone), "event", 1, true) then
				bestZone = "Zone Event | " .. bestZone
			end
			ZoneInfo.display = bestZone
			ZoneInfo.rawId = bestZone
			ZoneInfo.isEvent = isEvent
			ZoneInfo.source = source
		else
			ZoneInfo.display = "Unknown"
			ZoneInfo.rawId = nil
			ZoneInfo.isEvent = false
			ZoneInfo.source = "none"
		end
		return ZoneInfo.display
	end

	-- Fast Equipped Pets Reader (Works even when getgc/require are restricted)
	local PetDiag = { text = "", list = {}, total = 0, statusCode = "No Data" }
	local getEquippedPets, getPetInventorySummary

	do
		local function petName(d)
			if type(d) ~= "table" then
				return nil
			end
			local id = d.id or d.Id or d.name or d.Name
			if id == nil or tostring(id) == "" then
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

		local function ownedByMe(item)
			for _, key in ipairs({ "Owner", "OwnerId", "OwnerUserId", "UserId", "Player", "PlayerName" }) do
				local okA, a = pcall(function()
					return item:GetAttribute(key)
				end)
				if okA and a ~= nil then
					local s = tostring(a)
					return s == tostring(player.UserId) or string.lower(s) == string.lower(player.Name)
				end
				local child = item:FindFirstChild(key)
				if child and child:IsA("ValueBase") then
					local v = child.Value
					return v == player
						or tostring(v) == tostring(player.UserId)
						or string.lower(tostring(v)) == string.lower(player.Name)
				end
			end
			return false
		end

		local function equippedFromWorkspace(invPets)
			if not invPets then
				return nil
			end
			local things = workspace:FindFirstChild("__THINGS")
			local wsPets = things and things:FindFirstChild("Pets")
			if not wsPets then
				return nil
			end
			local list = {}
			for _, item in ipairs(wsPets:GetChildren()) do
				local d = invPets[item.Name]
				if type(d) == "table" then
					list[#list + 1] = d
				end
			end
			return list
		end

		local function equippedFromAttributes()
			local list = {}
			local things = workspace:FindFirstChild("__THINGS")
			local wsPets = things and things:FindFirstChild("Pets")
			if wsPets then
				for _, item in ipairs(wsPets:GetChildren()) do
					if (item:IsA("Model") or item:IsA("Folder")) and ownedByMe(item) then
						local okN, n = pcall(function()
							return item:GetAttribute("PetName") or item:GetAttribute("DisplayName") or item:GetAttribute("Id")
						end)
						local petId = (okN and type(n) == "string" and n ~= "") and n or nil
						if petId then
							list[#list + 1] = { id = petId }
						end
					end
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

		function getEquippedPets()
			local data, via = getSaveData()
			local invPets = nil
			if data and type(data.Inventory) == "table" and type(data.Inventory.Pet) == "table" then
				invPets = data.Inventory.Pet
			end

			local list, source
			local l1 = equippedFromCmds(invPets)
			if l1 and #l1 > 0 then
				list, source = l1, "PetCmds.GetEquipped"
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
			if not list and invPets then
				local l4 = equippedFromWorkspace(invPets)
				if l4 and #l4 > 0 then
					list, source = l4, "Workspace.__THINGS.Pets + Save"
				end
			end
			if not list then
				local l5 = equippedFromAttributes()
				if #l5 > 0 then
					list, source = l5, "Workspace attributes"
				end
			end

			local saveTxt
			if data then
				saveTxt = "Save: OK (" .. tostring(via) .. (invPets and ", pet inventory found)" or ", no Inventory.Pet)")
			else
				saveTxt = "Save: limited on executor"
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
				if not data and not list then
					PetDiag.statusCode = "No Data"
					return "No Data (Cannot read equipped pet data)", 0, {}
				end
				PetDiag.statusCode = "None"
				return "No Data (0 equipped pets)", 0, {}
			end

			PetDiag.statusCode = "OK"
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

		local invCache = { t = 0, text = nil }
		function getPetInventorySummary()
			if os.time() - invCache.t < 15 then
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

		local iconIndex, iconCache = nil, {}
		local function buildIconIndex()
			iconIndex = {}
			local dir = ReplicatedStorage:FindFirstChild("__DIRECTORY")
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

		function PetDiag.dump()
			local lines = {}
			local function add(s)
				lines[#lines + 1] = s
			end
			add("== HN pet & zone debug (v13.4 UNIVERSAL) ==")
			add("Zone: " .. tostring(ZoneInfo.display) .. " (via " .. tostring(ZoneInfo.source) .. ")")
			add("require: " .. type(require) .. " | getgc: " .. tostring(type(getgc) == "function") .. " | gethui: " .. tostring(type(gethui) == "function"))
			local data, via = getSaveData()
			add("Save: " .. (data and ("OK via " .. tostring(via)) or "NOT readable"))
			add(PetDiag.text)
			return table.concat(lines, "\n")
		end
	end

	------------------------------------------------------------------
	-- 5. Multi-Tap Breakables Farm Engine (Reads Real Game Data Only)
	------------------------------------------------------------------
	local Farm = {
		Enabled = false,
		MultiCount = 5,
		TapRate = 10,
		MaxRange = 160,
		NearbyCount = 0,
		TotalTaps = 0,
		LastTargetCount = 0,
		MethodName = "Scanning...",
		Note = "Idle. Reads breakables from workspace.__THINGS.Breakables.",
	}

	local cachedTapInvoker = nil
	local tapSearchTried = false

	local function resolveBreakableTapper()
		if cachedTapInvoker then
			return cachedTapInvoker, Farm.MethodName
		end
		if tapSearchTried then
			return nil, Farm.MethodName
		end
		tapSearchTried = true

		local brkCmds = safeRequire(libraryClientModule("BreakableCmds"))
		if type(brkCmds) == "table" then
			for _, fnName in ipairs({ "Tap", "Click", "Damage", "Hit", "Attack" }) do
				if type(brkCmds[fnName]) == "function" then
					Farm.MethodName = "BreakableCmds." .. fnName
					cachedTapInvoker = function(uid, inst)
						pcall(brkCmds[fnName], uid, inst)
					end
					return cachedTapInvoker, Farm.MethodName
				end
			end
		end

		local netMod = safeRequire(libraryClientModule("Network"))
		if type(netMod) == "table" and type(netMod.Fire) == "function" then
			local netFolder = ReplicatedStorage:FindFirstChild("Network")
			local candidateName = nil
			if netFolder then
				for _, obj in ipairs(netFolder:GetChildren()) do
					local low = string.lower(obj.Name)
					if string.find(low, "breakable", 1, true) and (string.find(low, "tap", 1, true) or string.find(low, "click", 1, true) or string.find(low, "damage", 1, true)) then
						candidateName = obj.Name
						break
					end
				end
			end
			if candidateName then
				Farm.MethodName = "Network.Fire(" .. candidateName .. ")"
				cachedTapInvoker = function(uid)
					pcall(netMod.Fire, candidateName, uid)
				end
				return cachedTapInvoker, Farm.MethodName
			end
		end

		local netFolder = ReplicatedStorage:FindFirstChild("Network")
		if netFolder then
			for _, obj in ipairs(netFolder:GetDescendants()) do
				if obj:IsA("RemoteEvent") or obj:IsA("UnreliableRemoteEvent") then
					local low = string.lower(obj.Name)
					if string.find(low, "breakable", 1, true) and (string.find(low, "tap", 1, true) or string.find(low, "click", 1, true) or string.find(low, "damage", 1, true)) then
						Farm.MethodName = "Remote:" .. obj.Name
						cachedTapInvoker = function(uid)
							pcall(function()
								obj:FireServer(uid)
							end)
						end
						return cachedTapInvoker, Farm.MethodName
					end
				end
			end
		end

		Farm.MethodName = "Not Found (Game Remote Unexposed)"
		return nil, Farm.MethodName
	end

	local function getBreakablePosition(inst)
		if inst:IsA("BasePart") then
			return inst.Position
		end
		if inst:IsA("Model") then
			if inst.PrimaryPart then
				return inst.PrimaryPart.Position
			end
			local ok, cf = pcall(function()
				return inst:GetBoundingBox()
			end)
			if ok and typeof(cf) == "CFrame" then
				return cf.Position
			end
			local part = inst:FindFirstChildWhichIsA("BasePart", true)
			if part then
				return part.Position
			end
		end
		return nil
	end

	local function getNearbyBreakables(limit)
		local things = workspace:FindFirstChild("__THINGS")
		local brkFolder = things and things:FindFirstChild("Breakables")
		if not brkFolder then
			Farm.NearbyCount = 0
			return {}
		end
		local root = getRoot()
		local origin = root and root.Position or nil
		local candidates = {}

		for _, item in ipairs(brkFolder:GetChildren()) do
			if item and item.Parent then
				local uid = tonumber(item.Name) or item.Name
				local pos = getBreakablePosition(item)
				local dist = (origin and pos) and (pos - origin).Magnitude or 0
				if not origin or not pos or dist <= Farm.MaxRange then
					candidates[#candidates + 1] = {
						uid = uid,
						inst = item,
						dist = dist,
					}
				end
			end
		end

		Farm.NearbyCount = #candidates
		table.sort(candidates, function(a, b)
			return a.dist < b.dist
		end)

		local picked = {}
		for i = 1, math.min(#candidates, limit) do
			picked[#picked + 1] = candidates[i]
		end
		return picked
	end

	local farmLoopToken = 0
	local function setFarmEnabled(on)
		Farm.Enabled = on and true or false
		farmLoopToken = farmLoopToken + 1
		local myToken = farmLoopToken

		if not Farm.Enabled then
			Farm.Note = "OFF"
			return
		end

		task.spawn(function()
			while Farm.Enabled and State.Alive and myToken == farmLoopToken do
				local tapFn, methodLabel = resolveBreakableTapper()
				local targets = getNearbyBreakables(Farm.MultiCount)
				Farm.LastTargetCount = #targets

				if not tapFn then
					Farm.Note = "No valid game Tap remote exposed (" .. tostring(methodLabel) .. ")."
					task.wait(1)
				elseif #targets == 0 then
					Farm.Note = "Scanning breakables in " .. tostring(ZoneInfo.display) .. " (0 in range)."
					task.wait(0.35)
				else
					for _, t in ipairs(targets) do
						if not Farm.Enabled or not State.Alive or myToken ~= farmLoopToken then
							break
						end
						tapFn(t.uid, t.inst)
						Farm.TotalTaps = Farm.TotalTaps + 1
					end
					Farm.Note = "Active: " .. tostring(#targets) .. " breakables | " .. tostring(Farm.TapRate) .. " taps/s"
					local interval = 1 / math.clamp(Farm.TapRate, 1, 30)
					task.wait(interval)
				end
			end
		end)
	end

	------------------------------------------------------------------
	-- 6. Verified Event Leaderboard, Clan Rank & Points/Hour
	------------------------------------------------------------------
	local UI = {}
	local refreshRankUI = function() end
	local scanGen = 0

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

	local function pickPreferredStat(list)
		if #list == 0 then
			return nil
		end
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

	local function evaluateLeaderboardGui(board, targetNames, requireScore)
		local containers = { board }
		for _, d in ipairs(board:GetDescendants()) do
			if d:IsA("ScrollingFrame") or d:IsA("Frame") then
				if d:FindFirstChildOfClass("UIListLayout") or d:FindFirstChildOfClass("UIGridLayout") then
					containers[#containers + 1] = d
				end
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
						local explicitRank = nil
						local bestScore = nil
						local matchedTarget = false
						local hasName = false

						for _, raw in ipairs(texts) do
							local low = string.lower(raw)
							local rMatch = low:match("^#%s*(%d+)$")
							if rMatch then
								local rn = tonumber(rMatch)
								if rn and rn >= 1 and rn <= 500 then
									explicitRank = rn
								end
							end

							if not rMatch then
								local sc = parseFormattedNumber(raw)
								if sc and sc >= 0 then
									if not bestScore or sc > bestScore then
										bestScore = sc
									end
								end
							end

							for _, tName in ipairs(targetNames) do
								if tName ~= "" then
									local tLow = string.lower(tName)
									if low == tLow or low == ("@" .. tLow) or string.find(low, tLow, 1, true) then
										matchedTarget = true
									end
								end
							end

							if raw:match("[a-zA-Z]") and not parseFormattedNumber(raw) then
								hasName = true
							end
						end

						if hasName and (bestScore ~= nil or explicitRank ~= nil) then
							entries[#entries + 1] = {
								matched = matchedTarget,
								score = bestScore,
								explicitRank = explicitRank,
							}
						end
					end
				end
			end

			if #entries >= 2 then
				local scoredEntries = {}
				for _, e in ipairs(entries) do
					if e.score ~= nil then
						scoredEntries[#scoredEntries + 1] = e
					end
				end

				if #scoredEntries >= 2 then
					table.sort(scoredEntries, function(a, b)
						return (a.score or -1) > (b.score or -1)
					end)
					for idx, e in ipairs(scoredEntries) do
						if e.matched and e.score ~= nil then
							return e.explicitRank or idx, e.score
						end
					end
				end

				if not requireScore then
					for _, e in ipairs(entries) do
						if e.matched and e.explicitRank then
							return e.explicitRank, e.score
						end
					end
				end
			end
		end

		return nil, nil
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

	local function scanRanks()
		if Rank.busy or not State.Alive then
			return
		end
		Rank.busy = true
		Rank.lastScan = os.time()
		scanGen = scanGen + 1
		local myGen = scanGen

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

				local n = 0
				for _, d in ipairs(workspace:GetDescendants()) do
					if not State.Alive or myGen ~= scanGen then
						return
					end
					consider(d)
					n = n + 1
					if n % 400 == 0 then
						task.wait()
					end
				end
				local pg = player:FindFirstChild("PlayerGui")
				if pg then
					for _, d in ipairs(pg:GetDescendants()) do
						if not State.Alive or myGen ~= scanGen then
							return
						end
						consider(d)
					end
				end

				if not State.Alive or myGen ~= scanGen then
					return
				end

				local clanName = Rank.clanName ~= "" and Rank.clanName or detectClanName()
				local eventRank, eventScore, clanRank = nil, nil, nil
				local found = #candidates

				for _, board in ipairs(candidates) do
					if ancestorMatches(board, CLAN_KEYS) then
						if clanName ~= "" then
							local r = evaluateLeaderboardGui(board, { clanName }, false)
							if type(r) == "number" and r >= 1 and (not clanRank or r < clanRank) then
								clanRank = r
							end
						end
					end
					if ancestorMatches(board, EVENT_KEYS) then
						local r, sc = evaluateLeaderboardGui(board, { player.Name, player.DisplayName }, true)
						if type(r) == "number" and r >= 1 and (not eventRank or r < eventRank) then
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
				if found == 0 then
					Rank.note = "No Event/Clan leaderboard GUI replicated -> Unranked."
				elseif not eventRank then
					Rank.note = "Boards scanned (" .. tostring(found) .. "): no verified score/rank -> Unranked."
				else
					Rank.note = "Verified Event Rank #" .. tostring(eventRank)
						.. (eventScore and (" (" .. abbr(eventScore) .. " pts)") or "")
				end
			end)
			if myGen == scanGen then
				Rank.busy = false
				if not ok then
					Rank.updated = os.time()
					Rank.note = "Scan error -> Unranked."
				end
				refreshRankUI()
			end
		end)
	end

	local function rankText(r)
		if type(r) == "number" and r >= 1 then
			return "#" .. tostring(math.floor(r))
		end
		return "Unranked"
	end

	------------------------------------------------------------------
	-- 7. Server Hop (Real Public API Servers Only) & Rejoin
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

	------------------------------------------------------------------
	-- 8. GUI Construction (CHILLING: Deep Violet & Mint, Universal)
	------------------------------------------------------------------
	local WHITE = Color3.fromRGB(255, 255, 255)
	local C = {
		bg1 = Color3.fromRGB(28, 22, 52),
		bg2 = Color3.fromRGB(13, 14, 30),
		side = Color3.fromRGB(18, 16, 38),
		card = Color3.fromRGB(30, 27, 58),
		cardStroke = Color3.fromRGB(88, 78, 140),
		ice = Color3.fromRGB(188, 168, 255),
		ice2 = Color3.fromRGB(86, 224, 196),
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

	local function make(class, props, parent)
		local inst = Instance.new(class)
		for k, v in pairs(props) do
			pcall(function()
				inst[k] = v
			end)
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
		pcall(function()
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		end)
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
						if ch then
							ch:Disconnect()
						end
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
						if ch then
							ch:Disconnect()
						end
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

	local gui = createRootScreenGui()

	-- Screen Saver Overlay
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
		Size = UDim2.new(0.94, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1,
	}, overlay)
	make("UISizeConstraint", { MaxSize = Vector2.new(660, 600) }, ovPanel)
	make("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, ovPanel)

	local ovTitle = make("TextLabel", {
		ZIndex = 52,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Text = "HN FIX LAG  |  CHILLING V13.4",
		Font = FONT_BLACK,
		TextSize = 22,
		LayoutOrder = ord(ovPanel),
	}, ovPanel)

	local ovBody = make("Frame", {
		ZIndex = 52,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = ord(ovPanel),
	}, ovPanel)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 14),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, ovBody)
	local ovStats = make("Frame", {
		ZIndex = 52,
		Size = UDim2.new(0.42, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
	}, ovBody)
	make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, ovStats)
	local ovPetsCol = make("Frame", {
		ZIndex = 52,
		Size = UDim2.new(0.54, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, ovBody)
	make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, ovPetsCol)

	local ovLabels, ovValues = {}, {}
	local function addOvRow(label)
		local row = make("Frame", {
			ZIndex = 52,
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			LayoutOrder = ord(ovStats),
		}, ovStats)
		ovLabels[#ovLabels + 1] = make("TextLabel", {
			ZIndex = 53,
			Size = UDim2.new(0.45, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = label,
			Font = FONT_MED,
			TextSize = 14,
			TextXAlignment = LEFT,
		}, row)
		local v = make("TextLabel", {
			ZIndex = 53,
			Size = UDim2.new(0.55, 0, 1, 0),
			Position = UDim2.fromScale(0.45, 0),
			BackgroundTransparency = 1,
			Text = "--",
			Font = FONT_BOLD,
			TextSize = 14,
			TextXAlignment = RIGHT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		ovValues[#ovValues + 1] = v
		return v
	end

	local ovPlayer = addOvRow("Player")
	local ovZone = addOvRow("Current Zone")
	local ovUptime = addOvRow("Uptime")
	local ovFps = addOvRow("FPS")
	local ovPing = addOvRow("Ping")
	local ovPoints = addOvRow("Points / Hour")
	local ovEvent = addOvRow("Event Rank")
	local ovClan = addOvRow("Clan Rank")

	local ovPetsHeader = make("TextLabel", {
		ZIndex = 52,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "Equipped Pets (Fast Reader)",
		Font = FONT_BLACK,
		TextSize = 14,
		TextXAlignment = LEFT,
		LayoutOrder = ord(ovPetsCol),
	}, ovPetsCol)

	local ovPets = make("TextLabel", {
		ZIndex = 52,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = "Reading pets...",
		Font = FONT_MED,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = LEFT,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = ord(ovPetsCol),
	}, ovPetsCol)

	local ovPetGrid = make("Frame", {
		ZIndex = 52,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = ord(ovPetsCol),
	}, ovPetsCol)
	make("UIGridLayout", {
		CellSize = UDim2.new(0.5, -3, 0, 38),
		CellPadding = UDim2.fromOffset(4, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, ovPetGrid)

	local ScreenMode = nil
	local ShowStats = true
	local float
	local main
	local whiteSw, blackSw

	local function applyScreenMode()
		local on = ScreenMode ~= nil
		local white = ScreenMode == "white"
		overlay.Visible = on
		overlay.BackgroundColor3 = white and Color3.fromRGB(245, 246, 252) or Color3.fromRGB(5, 5, 10)
		ovPanel.Visible = ShowStats
		local titleColor = white and Color3.fromRGB(45, 32, 95) or C.ice2
		local labelColor = white and Color3.fromRGB(90, 95, 125) or C.muted
		local valueColor = white and Color3.fromRGB(25, 22, 55) or C.text
		ovTitle.TextColor3 = titleColor
		for _, l in ipairs(ovLabels) do
			l.TextColor3 = labelColor
		end
		for _, v in ipairs(ovValues) do
			v.TextColor3 = valueColor
		end
		ovPets.TextColor3 = valueColor
		ovPetsHeader.TextColor3 = titleColor

		if on then
			updateCurrentZone()
			if UI.refreshPets then
				UI.refreshPets()
			end
		end

		pcall(function()
			RunService:Set3dRenderingEnabled(not on)
		end)
		if float then
			float.Visible = on or (main and not main.Visible)
		end
	end

	-- Responsive Main Window sizing (Safe fallback if ViewportSize is not ready yet)
	local cam = workspace.CurrentCamera
	local vpSize = (cam and cam.ViewportSize) or Vector2.new(800, 600)
	if vpSize.X <= 10 or vpSize.Y <= 10 then
		vpSize = Vector2.new(800, 600)
	end
	local isSmallScreen = vpSize.X < 620 or vpSize.Y < 420
	local WIDTH = isSmallScreen and math.clamp(math.floor(vpSize.X * 0.92), 340, 520) or 560
	local HEIGHT = isSmallScreen and math.clamp(math.floor(vpSize.Y * 0.82), 280, 336) or 342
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

	make("TextLabel", {
		Size = UDim2.fromOffset(SIDEBAR_W - 44, 16),
		Position = UDim2.fromOffset(44, 9),
		BackgroundTransparency = 1,
		Text = "HN FIX LAG",
		TextColor3 = C.ice2,
		Font = FONT_BLACK,
		TextSize = isSmallScreen and 11 or 12,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, sidebar)
	make("TextLabel", {
		Size = UDim2.fromOffset(SIDEBAR_W - 44, 13),
		Position = UDim2.fromOffset(44, 25),
		BackgroundTransparency = 1,
		Text = "CHILLING V13.4",
		TextColor3 = C.ice,
		Font = FONT_MED,
		TextSize = 9,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, sidebar)
	make("TextLabel", {
		Size = UDim2.fromOffset(SIDEBAR_W - 14, 13),
		Position = UDim2.fromOffset(8, 43),
		BackgroundTransparency = 1,
		Text = "HoangNamCuToHub",
		TextColor3 = C.muted,
		Font = FONT_MED,
		TextSize = 9,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, sidebar)

	-- User Chip
	local chipH = 36
	local chip = make("Frame", {
		Size = UDim2.fromOffset(SIDEBAR_W - 14, chipH),
		Position = UDim2.fromOffset(7, HEIGHT - chipH - 6),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}, sidebar)
	corner(chip, 9)
	stroke(chip, C.cardStroke, 1, 0.5)
	local avatar = make("Frame", {
		Size = UDim2.fromOffset(22, 22),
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
		TextSize = 12,
	}, avatar)
	make("TextLabel", {
		Size = UDim2.fromOffset(SIDEBAR_W - 48, 13),
		Position = UDim2.fromOffset(34, 4),
		BackgroundTransparency = 1,
		Text = player.Name,
		TextColor3 = C.text,
		Font = FONT_BOLD,
		TextSize = 10,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, chip)
	make("TextLabel", {
		Size = UDim2.fromOffset(SIDEBAR_W - 48, 12),
		Position = UDim2.fromOffset(34, 18),
		BackgroundTransparency = 1,
		Text = "Universal",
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

	-- Sidebar Navigation (8 Tabs)
	local TAB_NAMES = { "Main", "Farm", "Info", "Server", "Rank", "Optimize", "Settings", "Webhook" }
	local pages, navButtons = {}, {}
	local navTop = 58
	local navBottom = HEIGHT - chipH - 10
	local navStep = math.floor((navBottom - navTop) / #TAB_NAMES)
	local navBtnH = math.max(18, navStep - 2)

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
			TextSize = isSmallScreen and 10 or 11,
			TextXAlignment = LEFT,
			AutoButtonColor = false,
		}, sidebar)
		corner(btn, 7)
		make("UIPadding", { PaddingLeft = UDim.new(0, 21) }, btn)
		local dot = make("Frame", {
			Size = UDim2.fromOffset(6, 6),
			Position = UDim2.fromOffset(13, y + math.floor((navBtnH - 6) / 2)),
			BackgroundColor3 = C.ice2,
			BorderSizePixel = 0,
		}, sidebar)
		corner(dot, 3)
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
			pcall(function()
				TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
					Position = UDim2.fromOffset(obj.on and 23 or 3, 3),
				}):Play()
				TweenService:Create(track, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
					BackgroundColor3 = obj.on and C.ice2 or C.track,
				}):Play()
			end)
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

	local function addStepper(card, labelText, initial, step, onChange, minVal, maxVal)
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
			value = sanitize(n, value, minVal or 1, maxVal or 1e6)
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
		UI.afkSwitch = addSwitch(cAfk, "Anti AFK (Keepalive + Idled)", false, function(on)
			setAntiAfk(on)
			if UI.afkStatus then
				UI.afkStatus.Text = on
					and ("Anti AFK: ON (Pulses: " .. tostring(afkPulseCount) .. ")")
					or "Anti AFK: OFF"
			end
		end)
		UI.afkStatus = addText(cAfk, "Anti AFK: OFF", C.muted)
	end

	------------------------------------------------------------------
	-- Page 2: Farm (Multi-Tap Breakables from Game Data)
	------------------------------------------------------------------
	do
		local pFarm = pages[2]

		local cFarm = newCard(pFarm, "Multi-Tap Breakables (Game Data)")
		UI.farmSwitch = addSwitch(cFarm, "Enable Multi-Tap Breakables", false, function(on)
			setFarmEnabled(on)
			if UI.farmStatus then
				UI.farmStatus.Text = Farm.Note
			end
		end)
		addStepper(cFarm, "Breakables / Cycle", Farm.MultiCount, 1, function(v)
			Farm.MultiCount = v
		end, 1, 15)
		addStepper(cFarm, "Tap Speed (Taps/s)", Farm.TapRate, 2, function(v)
			Farm.TapRate = v
		end, 1, 30)
		addStepper(cFarm, "Scan Radius (Studs)", Farm.MaxRange, 20, function(v)
			Farm.MaxRange = v
		end, 20, 400)

		UI.farmZone = addInfoRow(cFarm, "Active Zone")
		UI.farmNearby = addInfoRow(cFarm, "Breakables in Range")
		UI.farmMethod = addInfoRow(cFarm, "Game Tap Hook")
		UI.farmTaps = addInfoRow(cFarm, "Session Taps")
		UI.farmStatus = addText(cFarm, Farm.Note, C.text)

		local rescanFarmBtn = addButton(cFarm, "Re-detect Game Tap Remote & Zone", C.ice2, C.dark)
		connect(rescanFarmBtn.Activated, function()
			cachedTapInvoker = nil
			tapSearchTried = false
			resolveBreakableTapper()
			updateCurrentZone()
			getNearbyBreakables(Farm.MultiCount)
			if UI.farmMethod then
				UI.farmMethod.Text = Farm.MethodName
			end
			if UI.farmZone then
				UI.farmZone.Text = ZoneInfo.display
			end
			if UI.farmNearby then
				UI.farmNearby.Text = tostring(Farm.NearbyCount)
			end
		end)
		addText(cFarm, "Reads breakable UIDs from workspace.__THINGS.Breakables and uses existing game tap remotes only.")
	end

	------------------------------------------------------------------
	-- Page 3: Info
	------------------------------------------------------------------
	do
		local pInfo = pages[3]

		local cPlayer = newCard(pInfo, "Player & Live Zone")
		addInfoRow(cPlayer, "Username").Text = "@" .. player.Name
		addInfoRow(cPlayer, "Display Name").Text = player.DisplayName
		addInfoRow(cPlayer, "User ID").Text = tostring(player.UserId)
		UI.infoZone = addInfoRow(cPlayer, "Current Zone")

		local cServer = newCard(pInfo, "Game & Server Telemetry")
		local infoGame = addInfoRow(cServer, "Game", 28, true)
		infoGame.Text = "Loading..."
		UI.infoPlayers = addInfoRow(cServer, "Players in Server")
		UI.infoPing = addInfoRow(cServer, "Ping")
		UI.infoFps = addInfoRow(cServer, "FPS")
		UI.infoUptime = addInfoRow(cServer, "Script Uptime")

		local cPets = newCard(pInfo, "Equipped Pets (Local Player Only)")
		UI.petsLabel = addText(cPets, "Scanning equipped pets...", C.text)
		UI.petsDiag = addText(cPets, "", C.muted)
		local petsBtn = addButton(cPets, "Refresh Equipped Pets", C.ice2, C.dark)
		local dumpBtn = addButton(cPets, "Copy Pet & Zone Debug Info", C.ice, C.dark)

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
			if sigText == lastPetSig and #list > 0 then
				return
			end
			lastPetSig = sigText
			for _, ch in ipairs(ovPetGrid:GetChildren()) do
				if ch:IsA("Frame") then
					ch:Destroy()
				end
			end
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
					BackgroundColor3 = Color3.fromRGB(20, 26, 50),
					BorderSizePixel = 0,
					LayoutOrder = i,
				}, ovPetGrid)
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
					TextColor3 = Color3.fromRGB(240, 244, 255),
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

		UI.lastPets = ""
		function UI.refreshPets()
			if not State.Alive then
				return
			end
			local ok, text = pcall(getEquippedPets)
			if not ok then
				text = "No Data (" .. tostring(text) .. ")"
				PetDiag.list = {}
				PetDiag.total = 0
			end
			local okInv, inv = pcall(getPetInventorySummary)
			if not okInv then
				inv = nil
			end
			local full = text
			if inv and inv ~= "" then
				full = full .. "\n" .. inv
			end
			UI.lastPets = full
			if UI.petsLabel then
				UI.petsLabel.Text = full
			end
			if UI.petsDiag and not UI.petsDumpShown then
				UI.petsDiag.Text = PetDiag.text
			end
			local status
			if PetDiag.total > 0 then
				status = tostring(PetDiag.total) .. " equipped"
			else
				status = text
			end
			if inv and inv ~= "" then
				status = status .. "\n" .. inv
			end
			if ovPets then
				ovPets.Text = status
			end
			pcall(renderPetGrid)
			if PetDiag.total == 0 then
				lastPetSig = nil
			end
		end

		connect(petsBtn.Activated, function()
			UI.petsDumpShown = false
			UI.refreshPets()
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

		local function bindPetEvents()
			local things = workspace:FindFirstChild("__THINGS")
			local wsPets = things and things:FindFirstChild("Pets")
			if wsPets then
				connect(wsPets.ChildAdded, function()
					if State.Alive then
						task.delay(0.15, UI.refreshPets)
					end
				end)
				connect(wsPets.ChildRemoved, function()
					if State.Alive then
						task.delay(0.15, UI.refreshPets)
					end
				end)
			end
			local eqFolder = player:FindFirstChild("EquippedPets")
			if eqFolder then
				connect(eqFolder.ChildAdded, function()
					if State.Alive then
						task.delay(0.15, UI.refreshPets)
					end
				end)
				connect(eqFolder.ChildRemoved, function()
					if State.Alive then
						task.delay(0.15, UI.refreshPets)
					end
				end)
			end
		end

		task.spawn(function()
			bindPetEvents()
			if not workspace:FindFirstChild("__THINGS") then
				local things = workspace:WaitForChild("__THINGS", 15)
				if things and State.Alive then
					bindPetEvents()
				end
			end
		end)
	end

	------------------------------------------------------------------
	-- Page 4: Server
	------------------------------------------------------------------
	do
		local pServer = pages[4]
		local cHop = newCard(pServer, "Server Management")
		UI.hopPlayers = addInfoRow(cHop, "Current Players")
		local hopBtn, rejoinBtn = addButtonPair(cHop, "Hop Low Server", "Rejoin Server", C.ice, C.ice2)
		UI.serverStatus = addText(cHop, "Ready. Searches real public servers with the lowest player count.", C.text)
		connect(hopBtn.Activated, hopLowServer)
		connect(rejoinBtn.Activated, rejoinServer)
	end

	------------------------------------------------------------------
	-- Page 5: Rank
	------------------------------------------------------------------
	do
		local pRank = pages[5]

		local cBoards = newCard(pRank, "Event & Clan Leaderboards")
		local rankEvent = addInfoRow(cBoards, "Event Rank")
		local rankClan = addInfoRow(cBoards, "Top Clan")
		addTextBox(cBoards, "Clan Name (Optional)", "auto-detect", function(text)
			Rank.clanName = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
			scanRanks()
		end)
		local rankRefreshBtn = addButton(cBoards, "Refresh Leaderboards", C.ice2, C.dark)
		local rankStatus = addText(cBoards, "Waiting for initial scan...")

		local cPts = newCard(pRank, "Points / Hour Tracker")
		UI.ptsStat = addInfoRow(cPts, "Tracked Stat")
		UI.ptsRate = addInfoRow(cPts, "Points / Hour")
		UI.ptsGain = addInfoRow(cPts, "Session Gain")
		local nextStatBtn, resetPtsBtn = addButtonPair(cPts, "Next Stat", "Reset", C.ice, C.ice2)
		addText(cPts, "Tracks verified numeric leaderstats. Displays Unranked if leaderboard data is absent.")

		refreshRankUI = function()
			rankEvent.Text = rankText(Rank.event)
			rankClan.Text = rankText(Rank.clan)
			ovEvent.Text = rankText(Rank.event)
			ovClan.Text = rankText(Rank.clan)
			rankStatus.Text = Rank.note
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

		local function hookLeaderstats(ls)
			if not ls then
				return
			end
			for _, child in ipairs(ls:GetChildren()) do
				if child:IsA("NumberValue") or child:IsA("IntValue") then
					connect(child.Changed, function()
						if not Points.inst and State.Alive then
							setTrackedStat(child)
						end
					end)
				end
			end
			connect(ls.ChildAdded, function(child)
				if State.Alive and (child:IsA("NumberValue") or child:IsA("IntValue")) then
					if not Points.inst then
						setTrackedStat(child)
					end
					connect(child.Changed, function()
						if not Points.inst and State.Alive then
							setTrackedStat(child)
						end
					end)
				end
			end)
		end

		local initLs = player:FindFirstChild("leaderstats")
		if initLs then
			hookLeaderstats(initLs)
		else
			connect(player.ChildAdded, function(child)
				if child.Name == "leaderstats" then
					hookLeaderstats(child)
				end
			end)
		end
	end

	------------------------------------------------------------------
	-- Page 6: Optimize – SUPER FIX LAG
	------------------------------------------------------------------
	do
		local pOpt = pages[6]

		local cOpt = newCard(pOpt, "SUPER FIX LAG (Client Visual Optimizer)")
		local ultraBtn = addButton(cOpt, "SUPER FIX LAG – ULTRA MODE", C.ice2, C.dark, 34)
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
				if blackSw then
					blackSw.set(false, true)
				end
			elseif ScreenMode == "white" then
				ScreenMode = nil
			end
			applyScreenMode()
		end)
		blackSw = addSwitch(cScreen, "Black Screen", false, function(on)
			if on then
				ScreenMode = "black"
				if whiteSw then
					whiteSw.set(false, true)
				end
			elseif ScreenMode == "black" then
				ScreenMode = nil
			end
			applyScreenMode()
		end)
		addSwitch(cScreen, "Show Stats & Zone on Screen", true, function(on)
			ShowStats = on
			applyScreenMode()
		end)
		addText(cScreen, "Auto-reads PS99 Zone (Zone 1, Zone Event...) and Equipped Pets while disabling 3D rendering.")
	end

	------------------------------------------------------------------
	-- Page 7: Settings
	------------------------------------------------------------------
	do
		local pSet = pages[7]

		local cMenu = newCard(pSet, "Interface Controls")
		addText(cMenu, "PC: RightShift toggles menu | F toggles Fly.\nMobile / Delta: Tap '-' to minimize into the floating HN button.")

		local cScript = newCard(pSet, "Script Lifecycle")
		addText(cScript, "Stop Script disables Fly, Speed, Anti-AFK, Farm, Optimizer, re-enables 3D Rendering, restores properties, and removes UI cleanly.")
		local STOP_TEXT = "Stop Script"
		local stopBtn = addButton(cScript, STOP_TEXT, C.red, WHITE, 30)
		local pendingStop = false
		connect(stopBtn.Activated, function()
			if pendingStop then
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
	-- Page 8: Webhook (Verified New Hatches / Drops Only, Zero False Positives)
	------------------------------------------------------------------
	do
		local pWebhook = pages[8]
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

		local function postWebhook(title, body, embedColor)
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
			local payload = HttpService:JSONEncode({
				username = "HN FIX LAG",
				embeds = { {
					title = title,
					description = body,
					color = embedColor or 5693636,
					footer = { text = "HoangNamCuToHub v13.4 UNIVERSAL | Pet Simulator 99" },
					timestamp = DateTime.now():ToIsoDate(),
				} },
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
				"HN FIX LAG – Connection Test",
				"Player: @" .. player.Name .. " (" .. tostring(player.UserId) .. ")\nZone: " .. tostring(ZoneInfo.display) .. "\nStatus: Webhook verified.",
				5693636
			)
		end)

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

			local bucket = math.floor(os.time() / 120)
			local hash = kind .. "|" .. cleanMsg .. "|" .. tostring(bucket)
			if sentEventHashes[hash] then
				return
			end
			sentEventHashes[hash] = true

			postWebhook(
				"New " .. kind .. " Pet Verified!",
				"Account: @" .. player.Name
					.. "\nRarity: " .. kind
					.. "\nZone: " .. tostring(ZoneInfo.display)
					.. "\nVerified Event: " .. cleanMsg
					.. "\nGame: Pet Simulator 99",
				16766074
			)
		end

		task.spawn(function()
			local pg = player:WaitForChild("PlayerGui", 15)
			if not pg or not State.Alive then
				return
			end
			connect(pg.DescendantAdded, function(inst)
				if not webhookEnabled or not State.Alive then
					return
				end
				if isTextObj(inst) then
					task.defer(function()
						if inst and inst.Parent and State.Alive then
							handleVerifiedAnnouncement(inst.Text)
						end
					end)
				end
			end)
		end)
	end

	selectTab(1)

	------------------------------------------------------------------
	-- 9. Floating HN Button & Keyboard Shortcuts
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
			setMenuVisible(not main.Visible)
		end
	end)

	------------------------------------------------------------------
	-- 10. Main Update Loop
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

		local zoneText = updateCurrentZone()
		if UI.infoZone then
			UI.infoZone.Text = zoneText
		end
		if UI.farmZone then
			UI.farmZone.Text = zoneText
		end

		UI.infoUptime.Text = upText
		UI.infoPing.Text = pingText
		UI.infoFps.Text = tostring(curFps)
		UI.infoPlayers.Text = playersText
		UI.hopPlayers.Text = playersText

		if UI.farmNearby then
			UI.farmNearby.Text = tostring(Farm.NearbyCount)
		end
		if UI.farmMethod then
			UI.farmMethod.Text = Farm.MethodName
		end
		if UI.farmTaps then
			UI.farmTaps.Text = abbr(Farm.TotalTaps)
		end
		if UI.farmStatus then
			UI.farmStatus.Text = Farm.Note
		end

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
			UI.ptsStat.Text = Points.name
			UI.ptsRate.Text = abbr(rate) .. " /h"
			UI.ptsGain.Text = abbr(Points.inst.Value - Points.base)
		else
			UI.ptsStat.Text = "none"
			UI.ptsRate.Text = "--"
			UI.ptsGain.Text = "--"
		end

		if UI.afkStatus then
			UI.afkStatus.Text = afkActive
				and ("Anti AFK: ON (" .. tostring(afkLastReason) .. ") | Pulses: " .. tostring(afkPulseCount) .. (afkLastPulse > 0 and (" | Last: " .. fmtTime(os.time() - afkLastPulse) .. " ago") or ""))
				or "Anti AFK: OFF"
		end
		UI.optStatus.Text = OptOn
			and ("Status: ACTIVE (" .. tostring(totalChanges()) .. " properties optimized)")
			or "Status: OFF"

		petTimer = petTimer + 1
		if petTimer >= 2 or UI.lastPets == "" then
			petTimer = 0
			UI.refreshPets()
		end

		local now = os.time()
		if not Rank.busy and now - Rank.lastScan >= 25 and (Rank.lastScan > 0 or up >= 3) then
			scanRanks()
		end

		if overlay.Visible and ShowStats then
			ovPlayer.Text = (player.DisplayName ~= player.Name)
				and (player.DisplayName .. " (@" .. player.Name .. ")")
				or ("@" .. player.Name)
			ovZone.Text = zoneText
			ovUptime.Text = upText
			ovFps.Text = tostring(curFps)
			ovPing.Text = pingText
			ovPoints.Text = (Points.inst and Points.inst.Parent)
				and (abbr(rate) .. " /h (" .. Points.name .. ")")
				or "--"
		end
	end

	connect(RunService.RenderStepped, function(dt)
		if not State.Alive then
			return
		end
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

	task.spawn(function()
		task.wait(0.8)
		if State.Alive then
			updateCurrentZone()
			resolveBreakableTapper()
			UI.refreshPets()
			scanRanks()
		end
	end)

	------------------------------------------------------------------
	-- 11. Full Cleanup & Restore (Stop Script)
	------------------------------------------------------------------
	function cleanup()
		if not State.Alive then
			return
		end
		State.Alive = false
		State.Fly = false
		State.CSpeed = false
		State.Up = false
		State.Down = false
		setFarmEnabled(false)
		scanGen = scanGen + 1
		afkPulseToken = afkPulseToken + 1
		stopFly()

		pcall(function()
			RunService:UnbindFromRenderStep("HoangNamCuToHubLoop")
		end)

		for _, F in ipairs(Features) do
			pcall(F.disable)
		end
		if addConn then
			addConn:Disconnect()
			addConn = nil
		end
		pendingQueue = {}

		ScreenMode = nil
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

	------------------------------------------------------------------
	-- 12. Startup Toast Notification
	------------------------------------------------------------------
	local NOTICE = "HN FIX LAG v13.4 UNIVERSAL loaded!"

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

	pcall(function()
		TweenService:Create(toast, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -math.min(WIDTH, 320) / 2, 0, 12),
		}):Play()
	end)
	task.delay(3.5, function()
		if toast and toast.Parent and State.Alive then
			pcall(function()
				TweenService:Create(toast, TweenInfo.new(0.35), {
					Position = UDim2.new(0.5, -math.min(WIDTH, 320) / 2, 0, -56),
				}):Play()
			end)
		end
	end)
	task.delay(4.2, function()
		if toast and toast.Parent then
			toast:Destroy()
		end
	end)

	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "HN FIX LAG",
			Text = NOTICE,
			Duration = 4,
		})
	end)
end

local okRun, errRun = xpcall(runHoangNamHub, debug.traceback)
if not okRun then
	warn("[HoangNamCuToHub] Error: " .. tostring(errRun))
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "HN FIX LAG Error",
			Text = tostring(errRun):sub(1, 120),
			Duration = 8,
		})
	end)
end
