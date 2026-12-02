
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

game:GetService("Lighting")
game:GetService("UserInputService")

local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Actors = require(ReplicatedStorage.Modules.Actors)
local Ragdolls = require(ReplicatedStorage.Modules.Ragdolls)
local Lighting = require(ReplicatedStorage.Modules.Schematics.Lighting)
local Util = require(ReplicatedStorage.Modules.Util)
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting)
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes)
local Maid = require(ReplicatedStorage.Modules.Misc.Maid)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Network = require(ReplicatedStorage.Modules.Network)

require(ReplicatedStorage.Modules.AchievementUtil)

local Device = require(ReplicatedStorage.Modules.Device)
local Projectiles = require(ReplicatedStorage.Modules.Projectiles)
local sv_AzureConstruct = require(script.sv_AzureConstruct)
local sv_Golem = require(script.sv_Golem)
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local spawn = task.spawn
local delay = task.delay
local _ = coroutine.close
local v27 = RunService:IsClient()
local v28 = RunService:IsServer()
local v29 = RunService:IsStudio()

TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)

local v30 = v27 and Players.LocalPlayer

if v27 then
	local _ = workspace.CurrentCamera
end

local t1 = {
	DivotSize = 3,
	DivotSizeDeviance = 0.25,
	DivotDepth = 0,
	WidthDeviance = 0.12,
	Tweens = true,
	AwayRotation = -45,
	AwayRotationDeviance = 1,
	RandomRotation = 25,
	TimeInterval = 0.01,
	TweenConfig = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
}

local function changeProp(p1, p2, p3) -- line: 64
	if p3 ~= p1[p2] then
		p1[p2] = p3
	end
end
local function reconcile(p4, p5) -- line: 70
	for k, v in pairs(p5) do
		if p4[k] == nil then
			p4[k] = v
		end
	end

	return p4
end
local function cWait(n1: number, p6: ((...any) -> ...any)?, ...) -- line: 82
	-- upvalues: RunService (copy)
	local elapsed = os.clock()

	while n1 > os.clock() - elapsed do
		if p6(...) then
			return true
		end

		RunService.PostSimulation:Wait()
	end

	if p6(...) then
		return true
	end

	return false
end
local function checkForPathInDict(t2: {[any]: any}, s1: string) -- line: 96
	local parts = string.split(s1, "/")

	for i = 1, #parts do
		if not t2[parts[i]] then
			return false
		end

		t2 = t2[parts[i]]
	end

	return true
end
local function flattenVector(vector3: Vector3) -- line: 109
	return (Vector3.new(vector3.X, 0, vector3.Z))
end
local function sv_reward(p7, s2: string, p8) -- line: 113
	-- upvalues: Actors (copy)
	Actors:IncrementActorStats(p7.Player, {
		Action = p8,
		RewardType = s2 .. "KillerAction"
	})
end
local function flRandom(p9, p10) -- line: 123
	return p9 + Random.new():NextNumber() * (p10 - p9)
end
local function __displayWarn(s3: string) -- line: 130
	-- upvalues: v29 (copy)
	if v29 then
		warn(`[Azure]: { s3 }`)
	end
end
local function __getStunValidator(p11) -- line: 139
	-- upvalues: Util (copy)
	return function() -- line: 140
		-- upvalues: Util (copy), p11 (copy)
		if Util:IsAlive(p11.Rig) and not p11.Rig:GetAttribute("Stunned") then
			return false
		end

		return true
	end
end

local t3 = {}

local function freezeStamina(s4: string, n2: number) -- line: 146
	-- upvalues: t3 (copy), Sprinting (copy)
	local elapsed = os.clock()

	t3[s4] = elapsed
	Sprinting:SetStaminaFrozen(s4, true)
	task.delay(n2, function() -- line: 151
		-- upvalues: t3 (copy), s4 (copy), elapsed (copy), Sprinting (copy)
		if t3[s4] ~= elapsed then
			return
		end

		t3[s4] = nil
		Sprinting:SetStaminaFrozen(s4, false)
	end)
end
local function beamProjectile(p12, p13, p14, p15) -- line: 161
	local v96 = p15 ^ 2
	local v97 = p13 * p15
	local v98 = 0.5 * p12 * v96 + v97 + p14
	local v99 = v98 - (p12 * v96 + v97) / 3
	local v100 = (0.125 * p12 * v96 + 0.5 * v97 + p14 - 0.125 * (p14 + v98)) / 0.375 - v99
	local magnitude = (v100 - p14).magnitude
	local magnitude2 = (v99 - v98).magnitude
	local unit = (p14 - v98).unit
	local unit2 = (v100 - p14).unit
	local unit3 = unit2:Cross(unit).unit
	local unit4 = (v99 - v98).unit
	local unit5 = unit4:Cross(unit).unit
	local unit6 = unit3:Cross(unit2).unit
	local cFrame = CFrame.new(p14.x, p14.y, p14.z, unit2.x, unit3.x, unit6.x, unit2.y, unit3.y, unit6.y, unit2.z, unit3.z, unit6.z)
	local cFrame2 = CFrame.new(v98.x, v98.y, v98.z, unit4.x, unit5.x, unit6.x, unit4.y, unit5.y, unit6.y, unit4.z, unit5.z, unit6.z)

	return magnitude, -magnitude2, cFrame, cFrame2
end
local function getTrajectoryPoints(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p16) -- line: 193
	-- upvalues: beamProjectile (copy)
	local t4 = {}
	local v116 = vector3_3
	local n3 = 5

	for i = 0.05, 5, 0.05 do
		local v119 = i ^ 2
		local v120 = vector3_2 * i
		local v121 = vector3 * 0.5 * v119 + v120 + vector3_3
		local v122 = vector.create(v121.x, v121.y, v121.z)
		local v123 = v122 - v116
		local raycastResult = workspace:Raycast(v116, v123, p16)

		if raycastResult then
			n3 = i - 0.05 + (raycastResult.Position - v116).Magnitude / v123.Magnitude * 0.05
			table.insert(t4, raycastResult.Position)

			return t4, beamProjectile(vector3, vector3_2, vector3_3, n3)
		end

		table.insert(t4, v122)
		v116 = v122
	end

	return t4, beamProjectile(vector3, vector3_2, vector3_3, n3)
end
local function __pcallMethod(s5: string, p17, ...) -- line: 236
	local ok, result = pcall(function(...) -- line: 238
		-- upvalues: p17 (copy), s5 (copy)
		if p17.Behavior[s5] then
			return p17.Behavior[s5](p17.Behavior, p17, ...)
		end
	end, ...)

	if not ok then
		warn(`[Azure]: Failed to call .{ s5 }() due to: { result }, { debug.traceback() }`)

		return
	end

	return result
end
local function __playSound(t5: {[any]: any}, s6: string, t6: {[any]: any}?) -- line: 256
	-- upvalues: Util (copy), Sounds (copy)
	local v132 = Util:CopyTable(t6 or {
		Volume = 0.35,
		PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
	})

	if not t6 or (not t6.Parent or not true) and not t6.Position then
		v132.Parent = t5.Rig.PrimaryPart
	end

	return Sounds:Play(t5.Config.Sounds[s6], v132)
end

local t7 = {
	GroundBulb = 3,
	Vine = 3
}

local function getConstructLimit(p18, s7: string) -- line: 272
	-- upvalues: t7 (copy)
	local v135 = p18.Config.ConstructLimits or (p18.Config.MaxConstructs or p18.Config.TrapLimits)
	local v136 = v135 and v135[s7]

	if typeof(v136) == "number" then
		return v136
	end

	local v137 = p18.Config.ConstructConfigs and p18.Config.ConstructConfigs[s7]
	local v138 = v137 and (v137.Limit or (v137.MaxAmount or v137.MaxCount))

	if typeof(v138) == "number" then
		return v138
	end

	return t7[s7] or 3
end
local function __cullConstruct(p19, s8: string, n4: number) -- line: 292
	local t8 = {}

	for _, v in pairs(p19.State.Constructs) do
		if s8 == v.Type then
			table.insert(t8, v)
		end
	end

	if n4 <= #t8 then
		table.sort(t8, function(p20, p21) -- line: 301
			return (p20.CreationIndex or 0) < (p21.CreationIndex or 0)
		end)
		t8[1]:Destroy()
	end

	table.clear(t8)
end
local function hasActiveGolem(p22) -- line: 309
	return p22.State and (p22.State.Golems and next(p22.State.Golems) ~= nil)
end

local t9 = {
	getTentacles = function(_, p24) -- line: 324
		return p24.Rig:FindFirstChild("AZURETENTACLESRIG"):FindFirstChild("Tentacles")
	end,
	getGrabbingTentacle = function(_, _, p27) -- line: 328
		return p27:FindFirstChild("Top.R")
	end,
	OnStunnedAbsolute = function(_, p29) -- line: 332
		-- upvalues: Statuses (copy)
		if p29 and (p29.State and p29.State.ControllingGolem) then
			Statuses:ApplyStatus(p29.Rig, "Slowness", {
				Level = 2,
				Duration = 2.5,
				AppliedFrom = "Azure"
			})
			Statuses:ApplyStatus(p29.Rig, "Helpless", {
				Level = 1,
				Duration = 2.5,
				AppliedFrom = "Azure"
			})
		end
	end
}

if v28 then
	function t9.sv_GetBlockingConstruct(_: {[any]: any}, p30, vector3: Vector3) -- line: 340
		local PlacementRadius = p30.Config.PlacementRadius
		local PlacementYFactor = p30.Config.PlacementYFactor

		for _, v in pairs(p30.State.Constructs) do
			local v160 = v.Root and v.Root.Position

			if v160 then
				if not (PlacementRadius >= ((v160 - vector3) * Vector3.new(1, PlacementYFactor, 1)).Magnitude) then
					continue
				end

				return v
			end

			warn("idk what happened here tbh")
		end

		return nil
	end
	function t9.sv_AddOblationProgress(_: {[any]: any}, p31, n5: number) -- line: 362
		-- upvalues: __pcallMethod (copy)
		if p31.State and (p31.State.Golems and next(p31.State.Golems) ~= nil) then
			return
		end

		if workspace:GetAttribute("CooldownsDisabled") then
			n5 = 22222
		end

		local v164 = p31.State.OblationProgress + n5
		local v165 = math.floor(v164 / 100)
		local v166 = v164 % 100

		if p31.State.Oblation > p31.Config.Oblation.Max and v165 > 0 then
			p31.State.OblationProgress = 99

			return
		end

		if v165 > 0 then
			__pcallMethod("sv_IncreaseOblation", p31, v165)
		end

		p31.State.OblationProgress = v166
	end
	function t9.sv_IncreaseOblation(_: {[any]: any}, p32, n6: number) -- line: 387
		if p32.State and (p32.State.Golems and next(p32.State.Golems) ~= nil) then
			return
		end

		p32.State.Oblation = math.clamp(p32.State.Oblation + (n6 or 1), 0, p32.Config.Oblation.Max)
		p32.Rig:SetAttribute("Oblation", p32.State.Oblation)
	end
	function t9.sv_DecreaseOblation(_: {[any]: any}, p33, n7: number) -- line: 396
		p33.State.Oblation = math.clamp(p33.State.Oblation - (n7 or 1), 0, p33.Config.Oblation.Max)
		p33.Rig:SetAttribute("Oblation", p33.State.Oblation)
	end
	function t9.sv_CreateConstruct(_: {[any]: any}, p34, s9: string, t15: {[any]: any}) -- line: 401
		-- upvalues: Util (copy), sv_AzureConstruct (copy), checkForPathInDict (copy), Maid (copy), Network (copy)
		local v177 = Util:CopyTable(t15 or {})

		v177.Meta = Util:CopyTable(p34.Config.ConstructConfigs[s9])

		local v178 = sv_AzureConstruct.new(s9, p34, v177)

		p34.State.ConstructCreationIndex = (p34.State.ConstructCreationIndex or 0) + 1
		v178.CreationIndex = p34.State.ConstructCreationIndex

		local UUID = v178.UUID
		local v180 = Util:CopyTable(t15 or {})

		v180.UUID = v178.UUID
		v180.Type = s9
		v180.Root = v178.Root
		p34:PCallAllClients("CreateConstruct", v180)
		v178:AddCallback("PostNetwork", function(p35, ...) -- line: 417
			-- upvalues: p34 (copy), v180 (copy)
			p34:PCallAllClients("ConstructEvent", v180, p35, ...)
		end, "FireAllClients")
		p34.State.Constructs[UUID] = v178
		v178:AddCallback("OnDestroyed", function() -- line: 423
			-- upvalues: p34 (copy), v180 (copy), UUID (copy)
			p34:PCallAllClients("DestroyConstruct", v180)
			p34.State.Constructs[UUID] = nil
		end, "RemoveFromActor")
		v178.Prompt.Triggered:Connect(function(p36) -- line: 428
			-- upvalues: Util (copy), v178 (copy), checkForPathInDict (copy), Maid (copy), Network (copy), p34 (copy)
			local s10 = nil
			local Character = p36.Character

			if not Util:IsAlive(Character) then
				s10 = "You're dead."
			elseif tostring(Character.Parent) ~= "Survivors" then
				s10 = "You're no survivor."
			elseif Character:GetAttribute("AzureQTEActive") then
				s10 = "You're busy."
			elseif vector.magnitude(Character.PrimaryPart.Position - v178.Root.Position) > 10 then
				s10 = "Move closer."
			elseif v178.QTEActive then
				s10 = "Someone's already working on this."
			elseif Character.PrimaryPart.Anchored or checkForPathInDict(v178 or {}, "newConstruct/Callbacks/ServerQTEEnd/QTEEndedServer") then
				s10 = "You can't do that right now."
			elseif not v178.QTEEnabled then
				s10 = "It's angry."
			elseif not v178:HasLOS(Character) then
				s10 = "You can't see it."
			end

			if not s10 then
				v178.QTETokenIndex = (v178.QTETokenIndex or 0) + 1

				local QTETokenIndex = v178.QTETokenIndex
				local Humanoid = Character:FindFirstChildOfClass("Humanoid")
				local v735 = Maid.new()
				local Health = Humanoid.Health

				warn("server began qte")
				warn("server firing start to client")
				v178:ToggleQTEEnabled("BeingWorkedOn", false)
				Character:SetAttribute("AzureQTEActive", true)
				v178:StartQTE(p36)
				Network:FireClientConnection(p36, `{ p34.Player.Name }AzureBeginQTE`, "REMOTE_EVENT", v178.Root)
				v735:Add(Character.AncestryChanged:Connect(function() -- line: 466
					-- upvalues: v178 (copy)
					warn("server automatically ended qte")
					v178:EndQTE()
				end))
				v735:Add(Humanoid.HealthChanged:Connect(function() -- line: 471
					-- upvalues: Health (ref), Humanoid (copy), v178 (copy)
					if Health > Humanoid.Health then
						warn("server automatically ended qte")
						v178:EndQTE()
					end

					Health = Humanoid.Health
				end))
				v735:Add(Character.PrimaryPart:GetPropertyChangedSignal("Position"):Connect(function() -- line: 479
					-- upvalues: Character (copy), v178 (copy)
					if vector.magnitude(Character.PrimaryPart.Position - v178.Root.Position) > 7.5 then
						warn("server automatically ended qte")
						v178:EndQTE()
					end
				end))
				v178:AddCallback("ServerQTEEnd", function() -- line: 486
					-- upvalues: v178 (copy), Character (copy), p36 (copy), Network (copy), p34 (copy), QTETokenIndex (copy), v735 (copy)
					warn("server qteend called by callback function")
					v178:ToggleQTEEnabled("BeingWorkedOn", true)
					Character:SetAttribute("AzureQTEActive", nil)

					if p36 then
						warn("server firing to original player")
						Network:FireClientConnection(p36, `{ p34.Player.Name }AzureForceQTEStop`, "REMOTE_EVENT", v178.Root, QTETokenIndex)
					end

					v735:Destroy()
					v178:RemoveCallback("ServerQTEEnd", "QTEEndedServer")
				end, "QTEEndedServer")

				return
			end

			Network:FireClientConnection(p36, `{ p34.Player.Name }AzureQTEWarning`, "REMOTE_EVENT", s10)
		end)
		p34.Maid:Add(v178)

		return v178
	end
	function t9.sv_OnMeleeHit(_: {[any]: any}, p37, p38) -- line: 510
		for _, v in pairs(p37.State.Constructs) do
			if v.Type == "Vine" and p38 == v.AttachedCharacter then
				v:FireConnection("Release", p38)
			end
		end
	end
	function t9.sv_CreateGolemRig(_: {[any]: any}, p39, _: boolean) -- line: 521
		-- upvalues: Util (copy)
		if not Util:IsAlive(p39 and p39.Rig) then
			warn("he dead")
		end

		local clone = p39.Config.Instances.Golem:Clone()

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false
				descendant.Massless = true
				descendant.RootPriority = -10
			end
		end

		clone:PivotTo(p39:GetPivot())
		clone.Parent = p39.Rig
		clone.PrimaryPart.RootJoint.Part0 = p39.Rig.PrimaryPart
		clone.PrimaryPart.RootJoint.Parent = p39.Rig.PrimaryPart
		clone.PrimaryPart:Destroy()

		return clone
	end
	function t9.sv_ToggleAzureVisible(_: {[any]: any}, p40, b2: boolean) -- line: 542
		if not b2 then
			for _, descendant in ipairs(p40.Rig:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					descendant:SetAttribute("OGTransparency", descendant.Transparency)
					descendant.Transparency = 1
				elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("BillboardGui") then
					descendant:SetAttribute("OGEnabled", descendant.Enabled)
					descendant.Enabled = false
				end
			end

			return
		end

		for _, descendant in ipairs(p40.Rig:GetDescendants()) do
			if (descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant:GetAttribute("OGTransparency") then
				descendant.Transparency = descendant:GetAttribute("OGTransparency")
			elseif (descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("BillboardGui")) and descendant:GetAttribute("OGEnabled") then
				descendant.Enabled = descendant:GetAttribute("OGEnabled")
			end
		end
	end
	function t9.sv_CreateAzureStatue(_: {[any]: any}, p41, cFrame: CFrame) -- line: 567
		-- upvalues: Util (copy)
		local clone = p41.Config.Instances.KillerFlower:Clone()

		clone:PivotTo(cFrame)
		clone.Parent = workspace.Map
		p41:PCallAllClients("AnimateAzureStatue", clone, false)

		local clone2 = p41.Rig:Clone()

		for _, descendant in ipairs(clone2:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true
				descendant.CanCollide = false
				descendant.CanQuery = false
			end
		end

		clone2.PrimaryPart.Anchored = true
		clone2.Parent = workspace.Map

		local v206 = Util:LoadAnimationFromID(clone2, p41.Config.Animations.GolemStateEnter)
		local v207 = Util:LoadAnimationFromID(clone2, p41.Config.Animations.GolemStateIdle)

		v206.Stopped:Once(function() -- line: 587
			-- upvalues: v207 (copy)
			v207:Play()
		end)
		p41.State.FakeAzureStatue = clone2
		v206:Play()

		return clone
	end
	function t9.sv_CreateGolemStatue(_: {[any]: any}, p42, p43) -- line: 596
		local clone = p43:Clone()

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.Material = Enum.Material.Slate
				descendant.Color = Color3.new(0.2, 0.2, 0.2)
			elseif descendant:IsA("Decal") or descendant:IsA("SurfaceAppearance") or descendant:IsA("JointInstance") then
				descendant:Destroy()
			end
		end

		p42.Config.Instances.GolemStatue.SurfaceAppearance:Clone().Parent = clone["Cube.001"]
		clone.Parent = workspace.Map.Ingame

		return clone
	end
	function t9.sv_DestroyAzureStatue(_: {[any]: any}, p44, p45) -- line: 617
		-- upvalues: Debris (copy), Util (copy)
		Debris:AddItem(p45, 1)
		p44:PCallAllClients("AnimateAzureStatue", p45, true)
		p44.Rig:PivotTo(p44.State.FakeAzureStatue:GetPivot())
		p44.State.FakeAzureStatue:Destroy()
		p44.State.FakeAzureStatue = nil

		local v217 = Util:LoadAnimationFromID(p44.Rig, p44.Config.Animations.GolemStateExit)

		v217:Play(0)
		v217.Stopped:Once(function() -- line: 627
			-- upvalues: Util (copy), p44 (copy)
			Util:ToggleAnchored(p44.Rig, "AzureReturn", false)
		end)
		Util:ToggleAnchored(p44.Rig, "AzureReturn", true)
	end
	function t9.sv_DestroyGolemStatue(_: {[any]: any}, _, p47) -- line: 633
		p47:Destroy()
	end

	local function sv_getGolemTransferCooldown(p48) -- line: 637
		return p48.Config.Golem.TransferCooldown or (p48.Config.GolemTransferCooldown or 3)
	end

	local u54 = nil

	local function sv_clearGolemSpawnLock(p49, p50) -- line: 643
		if p50 and p50 ~= p49.Cache.GolemSpawnLockToken then
			return
		end

		if not p49.State.GolemSpawnLocked then
			return
		end

		p49.State.GolemSpawnLocked = nil
		p49.Cache.GolemSpawnLockToken = nil
		p49.AbilitiesDisabled = false
		p49.DisabledAbilities = nil
		p49:PCallLocal("SetGolemSpawnAbilityLocks", false)
	end
	local function sv_startGolemSpawnLock(p51, p52, n8: number, b3: boolean?) -- line: 659
		-- upvalues: u54 (ref)
		if n8 <= 0 then
			if b3 and u54 then
				u54(p51, p52)
			end

			return
		end

		local elapsed = os.clock()

		p51.State.GolemSpawnLocked = true
		p51.Cache.GolemSpawnLockToken = elapsed
		p51:PCallLocal("SetGolemSpawnAbilityLocks", true)
		p51.AbilitiesDisabled = true
		p51.DisabledAbilities = {
			Slash = true,
			Sow = true,
			Blossom = true,
			Grab = true,
			Unravel = true
		}
		task.delay(n8, function() -- line: 680
			-- upvalues: p51 (copy), p52 (copy), elapsed (copy), b3 (copy), u54 (ref)
			if not p51.State or p51.State.ControllingGolem ~= p52 then
				return
			end

			local v737 = p51
			local v738 = elapsed

			if (not v738 or v738 == v737.Cache.GolemSpawnLockToken) and v737.State.GolemSpawnLocked then
				v737.State.GolemSpawnLocked = nil
				v737.Cache.GolemSpawnLockToken = nil
				v737.AbilitiesDisabled = false
				v737.DisabledAbilities = nil
				v737:PCallLocal("SetGolemSpawnAbilityLocks", false)
			end

			if b3 and p51.State and p51.State.ControllingGolem == p52 and u54 then
				u54(p51, p52)
			end
		end)
	end
	local function sv_updateGolemLifetimeDisplay(p53, p54) -- line: 692
		if p54 and (p54.UUID and p54.RemainingLifetime) then
			p53:PCallLocal("UpdateGolemLifetime", p54.UUID, p54.RemainingLifetime)
		end
	end
	local function sv_pauseGolemLifetime(p55, p56) -- line: 698
		if not p56 then
			return
		end

		if p56.LifetimeStartedAt then
			local v233 = os.clock() - p56.LifetimeStartedAt

			p56.RemainingLifetime = math.max((p56.RemainingLifetime or 0) - v233, 0)
			p56.LifetimeStartedAt = nil
		end

		p56.LifetimeToken = (p56.LifetimeToken or 0) + 1

		if p56 and p56.UUID and p56.RemainingLifetime then
			p55:PCallLocal("UpdateGolemLifetime", p56.UUID, p56.RemainingLifetime)
		end
	end

	function u54(p57, p58) -- line: 713
		if not p58 then
			return false
		end

		local v236 = p58.RemainingLifetime or p58.Lifetime

		if not v236 or v236 <= 0 then
			p58:Destroy()

			return false
		end

		p58.RemainingLifetime = v236
		p58.LifetimeStartedAt = os.clock()
		p58.LifetimeToken = (p58.LifetimeToken or 0) + 1

		local LifetimeToken = p58.LifetimeToken

		if p58 and p58.UUID and p58.RemainingLifetime then
			p57:PCallLocal("UpdateGolemLifetime", p58.UUID, p58.RemainingLifetime)
		end

		task.delay(v236, function() -- line: 730
			-- upvalues: p58 (copy), LifetimeToken (copy), p57 (copy)
			if p58.LifetimeToken ~= LifetimeToken then
				return
			end

			if p57.State and p57.State.Golems and p57.State.Golems[p58.UUID] == p58 and p58.BeingControlled then
				p58.RemainingLifetime = 0
				p58:Destroy()
			end
		end)

		return true
	end
	function t9.sv_ControlGolem(_: {[any]: any}, p59, p60, s11: string) -- line: 743
		-- upvalues: u54 (ref), __pcallMethod (copy), Util (copy), __playSound (copy), Sounds (copy), sv_startGolemSpawnLock (copy)
		if p59.State.ControllingGolem then
			return
		end

		local v242 = s11 == "Newborn" or s11 == "EmpoweredNewborn"
		local v243 = p59.Config.GolemSpawn.Windup or 0
		local v244 = v242 and v243 > 0

		if v244 then
			local v245 = p60.RemainingLifetime or p60.Lifetime

			if not v245 or v245 <= 0 then
				p60:Destroy()

				return
			end

			p60.RemainingLifetime = v245
			p60.LifetimeStartedAt = nil
			p60.LifetimeToken = (p60.LifetimeToken or 0) + 1

			if p60 and p60.UUID and p60.RemainingLifetime then
				p59:PCallLocal("UpdateGolemLifetime", p60.UUID, p60.RemainingLifetime)
			end
		elseif not u54(p59, p60) then
			return
		end

		if p60.Statue then
			__pcallMethod("sv_DestroyGolemStatue", p59, p60.Statue)
			p60.Statue = nil
		end

		p60.BeingControlled = true
		Util:GiveStackableAttribute(p59.Rig, "StunnedDisabled", "Golem")
		p59.Config.StatusData = {
			TotalTimeMult = 0.75,
			ExcludeIfAppliedFrom = "Azure"
		}

		local v246 = p59.Rig.PrimaryPart.CFrame * CFrame.new(0, -p59.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
		local v247 = __pcallMethod("sv_CreateAzureStatue", p59, v246)

		p59.State.GolemReturnDummy = {
			Rig = v247,
			CFrame = p59.Rig.PrimaryPart.CFrame
		}

		if v247 then
			p59.Maid:Add(v247)
		end

		__playSound(p59, "GolemAzureLeave", {
			Position = v246.Position
		})

		local v248 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v248.Parent = p59.Rig.PrimaryPart
		Sounds:Play(p59.Config.Sounds.GolemControlled, v248)
		p59.Maid:Add(v247)
		__pcallMethod("sv_ToggleAzureVisible", p59, false)

		local PrimaryPartCFrame = p59.Rig.PrimaryPart.CFrame

		p59:PivotTo(p60.CFrame)

		local Empowered = p60.Empowered
		local v251 = __pcallMethod("sv_CreateGolemRig", p59, s11 == "EmpoweredNewborn")

		if v251 then
			p59.Maid:Add(v251)
		end

		if Empowered then
			local v252 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			})

			v252.Parent = p59.Rig.PrimaryPart
			Sounds:Play(p59.Config.Sounds.GolemEnragedSpawn, v252)

			local v253 = __playSound(p59, "GolemEnragedIdle", {
				Looped = true
			})

			game.Debris:AddItem(v253, p59.Config.Golem.EnragedLifetime)
		end

		p59.State.CurrentGolemRig = v251
		p59.State.ControllingGolem = p60
        p59.Rig:SetAttribute("FBAzureGolemActive", true)
        p59.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p59.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p59.State.GolemShieldConnection then p59.State.GolemShieldConnection:Disconnect() end
        p59.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p59.Maid:Add(p59.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)
		p59.Rig:SetAttribute("FootstepOverride", "GolemFootsteps")
		Util:CreateSpeedMultiplier(p59.Player, 0, "AzureGolemControl", if s11 ~= "Control" then p59.Config.GolemSpawn.Windup else 0, true)
		Util:CreateSpeedMultiplier(p59.Player, p59.Config.Golem.WalkspeedMultiplier, "GolemDefaultWalkspeed")
		Util:SetSpeedCap(p59.Rig, "GolemSpeedy", p59.Config.Golem.WalkspeedMultiplier * p59.Config.SprintSpeed + 5)

		local t24 = {
			Slash = p59.Config.Smash.Cooldown,
			Sow = p59.Config.GolemShockwave.Cooldown,
			Blossom = p59.Config.GolemFissure.Cooldown
		}

		p59.Cache.BaseCooldownTicks = {}
		p59.Cache.GolemTimeFlag = os.clock()

		for _, v in ipairs({
			"Slash",
			"Sow",
			"Blossom"
		}) do
			p59.Cache.BaseCooldownTicks[v] = p59:IsOnCooldown(v)

			local v257 = p60.Cooldowns[v] or 0
			local v258 = os.clock() - v257

			p59:SetCooldownOf(v, (math.max(0, (t24[v] or 3) - v258)))
		end

		p59:PCallLocal("ControlGolem", p60.UUID, p60.Empowered, p60.RemainingLifetime, not v244, PrimaryPartCFrame)

		if v242 then
			sv_startGolemSpawnLock(p59, p60, v243, v244)
			p59:PlayVoiceline("CreateGolem", {
				Priority = 2
			})
		else
			p59:SetCooldownOf("Unravel", p59.Config.Golem.TransferCooldown or (p59.Config.GolemTransferCooldown or 3))
		end

		for _, v in pairs(p59.State.RootDistances) do
			v.Origin = p59.Rig.PrimaryPart.Position + Vector3.new(0, -p59.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
		end
	end
	function t9.sv_ReleaseGolem(_, p62, p63) -- line: 854
		-- upvalues: Util (copy), __playSound (copy), __pcallMethod (copy), Sounds (copy)
		if not p62.State.ControllingGolem or p63 ~= p62.State.ControllingGolem then
			return
		end

		p62.Config.StatusData = nil
		Util:RemoveStackableAttribute(p62.Rig, "StunnedDisabled", "Golem")
		Util:GiveInvincible(p62.Rig, "GolemSwitch", p62.Config.Golem.InvulnOnSwitch)
        p62.Rig:SetAttribute("FBAzureTransitionToken", (p62.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p62.Rig:SetAttribute("FBAzureGolemTransition", true)
        p62.Rig:SetAttribute("FBAzureGolemActive", false)
        if p62.State.GolemShieldConnection then p62.State.GolemShieldConnection:Disconnect(); p62.State.GolemShieldConnection = nil end
        for _, effect in p62.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end

		local GolemReturnDummy = p62.State.GolemReturnDummy

		if not GolemReturnDummy then
			warn("oh thats not good")

			return
		end

		p63.CFrame = p62:GetPivot()
		p63.BeingControlled = false

		if p63 then
			if p63.LifetimeStartedAt then
				local v265 = os.clock() - p63.LifetimeStartedAt

				p63.RemainingLifetime = math.max((p63.RemainingLifetime or 0) - v265, 0)
				p63.LifetimeStartedAt = nil
			end

			p63.LifetimeToken = (p63.LifetimeToken or 0) + 1

			if p63 and p63.UUID and p63.RemainingLifetime then
				p62:PCallLocal("UpdateGolemLifetime", p63.UUID, p63.RemainingLifetime)
			end
		end

		Util:SetSpeedCap(p62.Rig, "GolemSpeedy", 223, 0)
		__playSound(p62, "GolemReleased", {
			Position = p63.CFrame.Position
		})
		p62:PlayVoiceline("ReleaseGolem", {
			Priority = 2
		})

		local v266 = __pcallMethod("sv_CreateGolemStatue", p62, p62.State.CurrentGolemRig)

		p62.State.CurrentGolemRig:Destroy()
		p62.State.CurrentGolemRig = nil
		p63.Statue = v266

		local PrimaryPartCFrame = p62.Rig.PrimaryPart.CFrame

		__pcallMethod("sv_DestroyAzureStatue", p62, GolemReturnDummy.Rig)
		p62.State.GolemReturnDummy = nil
		p62.State.ControllingGolem = nil
		p62.Rig:SetAttribute("FootstepOverride", nil)
		Util:CreateSpeedMultiplier(p62.Player, 1, "AzureGolemControl", 0)
		Util:CreateSpeedMultiplier(p62.Player, 1, "GolemDefaultWalkspeed", 0)

		for _, v in ipairs({
			"Slash",
			"Sow",
			"Blossom"
		}) do
			p62:SetCooldownOf(v, (math.max((p62.Cache.BaseCooldownTicks[v] or 0) - (os.clock() - p62.Cache.GolemTimeFlag), 0)))
			p62.Cache.BaseCooldownTicks[v] = p62:IsOnCooldown(v)
		end

		p62.Cache.BaseCooldownTicks = nil
		p62.Cache.GolemTimeFlag = nil
		p62:PCallLocal("ReleaseGolem", p63.UUID, v266, p63.CFrame, p63.RemainingLifetime, PrimaryPartCFrame)

		if p62.State.GolemSpawnLocked then
			p62.State.GolemSpawnLocked = nil
			p62.Cache.GolemSpawnLockToken = nil
			p62.AbilitiesDisabled = false
			p62.DisabledAbilities = nil
			p62:PCallLocal("SetGolemSpawnAbilityLocks", false)
		end

		p62:SetCooldownOf("Unravel", p62.Config.Golem.TransferCooldown or (p62.Config.GolemTransferCooldown or 3))
		__pcallMethod("sv_ToggleAzureVisible", p62, true)

		local v270 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v270.Parent = p62.Rig.PrimaryPart
		Sounds:Play(p62.Config.Sounds.GolemAzureReturn, v270)

		for _, v in pairs(p62.State.RootDistances) do
			v.Origin = p62:GetPivot().Position
		end
	end
	function t9.sv_GrabSurvivor(_: {[any]: any}, p64, p65) -- line: 917
		-- upvalues: Util (copy), __pcallMethod (copy), __playSound (copy), Sounds (copy), Network (copy), RunService (copy), Ragdolls (copy), Statuses (copy), Hitboxes (copy), Actors (copy), TweenService (copy), spawn (copy)
		if p64.State.GrabbingFlag then
			return
		end

        if not require(game.ReplicatedStorage.Modules.GrabOwnership).CanEnter(p64.Rig, p65, "Azure") then return end
		p64.State.GrabbingFlag = true

		local Grab = p64.Config.Grab
		local Actor = Util:GetActor(p65)

		if Actor and Actor.GetPivot then
			Actor:GetPivot()
		else
			p65:GetPivot()
		end

		__pcallMethod("sv_OnMeleeHit", p64, p65)
		Util:CreateSpeedMultiplier(p65, 0, "AzureGrab")
		Util:GiveStackableAttribute(p65, "Airborne", "AzureGrab")
		p65:SetAttribute("AzureGrabbed", true)

		if Actor then
			Actor:DisableAbilities("AzureGrabbing", true)
		end

		local n9 = 0

		for _, child in p65:GetChildren() do
			if child:IsA("BasePart") then
				n9 += child:GetMass()
			end
		end

		__playSound(p64, "Grabbed", {
			Parent = p65.PrimaryPart
		})

		local v281 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v281.Parent = p64.Rig.PrimaryPart
		Sounds:Play(p64.Config.Sounds.Grab, v281)
		p64:PlayVoiceline("GrabHit", {
			Priority = 2
		})
		Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", true)

		local v282 = Util:LoadAnimationFromID(p64.Rig, p64.Config.Animations.GrabThrow, false)
		local v283 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimThrow, false)
		local v284 = Util:LoadAnimationFromID(p64.Rig, p64.Config.Animations.GrabShootSuccess, false)
		local v285 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimSuccess, false)
		local v286 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimIdle, false)
		local v287 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimWalk, false)

		v284:Play(0.025)
		v285:Play(0.025)
		p65.Humanoid.PlatformStand = true

		for _, descendant in pairs(p65:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true
			end
		end

		p65.PrimaryPart.Massless = true
		Util:ToggleAnchored(p64.Rig, "AzureGrab", true)

		local Weld = Instance.new("Weld")

		Weld.Part0 = p64.Rig.PrimaryPart
		Weld.Part1 = p65.PrimaryPart
		Weld.C0 = CFrame.new(0, 0, 0)
		Weld.Parent = p65.PrimaryPart

		local u291 = false

		v284.Stopped:Once(function() -- line: 979
			-- upvalues: u291 (ref)
			u291 = true
		end)

		while u291 == false and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false and (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() ~= true do
			task.wait()
		end

		Util:ToggleAnchored(p64.Rig, "AzureGrab", false)

		if (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
			p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
			p64.State.GrabbingFlag = false
			Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
			Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

			if Actor then
				Actor:DisableAbilities("AzureGrabbing", false)
			end

			v284:Stop()
			v285:Stop()
			Weld:Destroy()
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			pcall(function() -- line: 1021
				-- upvalues: p65 (copy)
				p65:SetAttribute("AzureGrabbed", nil)
				p65.PrimaryPart.Massless = false
				p65.Humanoid.PlatformStand = false
			end)

			return
		end

		p64.AbilitiesDisabled = false
		p64.DisabledAbilities = {
			Sow = true,
			Blossom = true,
			Unravel = true
		}
		p64.Rig:SetAttribute("MoveAnimationOverwrite", "Grab")
		v286:Play()

		local function u292() -- line: 1040
		end

		local connection = RunService.Heartbeat:Connect(function() -- line: 1041
			-- upvalues: p64 (copy), v286 (copy), v287 (copy)
			local n10 = 0

			pcall(function() -- line: 1042
				-- upvalues: n10 (ref), p64 (copy)
				n10 = p64.Rig.PrimaryPart.AssemblyLinearVelocity.Magnitude
			end)

			if n10 > 0.03 then
				if v286.IsPlaying == true then
					v286:Stop()
				end

				if v287.IsPlaying == false then
					v287:Play()
				end
			else
				if v286.IsPlaying == false then
					v286:Play()
				end

				if v287.IsPlaying == true then
					v287:Stop()
				end
			end
		end)
		local connection2 = RunService.Heartbeat:Connect(function() -- line: 1062
			-- upvalues: Util (copy), p65 (copy), u292 (ref), p64 (copy)
			if Util:IsAlive(p65) ~= true then
				u292()
			end

			if Util:IsAlive(p64.Rig) ~= true then
				u292()
			end
		end)

		function u292() -- line: 1071
			-- upvalues: connection (copy), connection2 (copy), Weld (copy), v286 (copy), v287 (copy), p65 (copy), p64 (copy)
			connection:Disconnect()
			connection2:Disconnect()
			Weld:Destroy()
			v286:Stop()
			v287:Stop()

			if p65 then
				if p65:FindFirstChild("Humanoid") then
					p65.Humanoid.PlatformStand = false
				end

				if p65.PrimaryPart then
					p65.PrimaryPart.Massless = false
				end
			end

			if p64 and p64.Rig then
				p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
			end

			if p64 and p64.DisabledAbilities then
				p64.DisabledAbilities.Sow = nil
				p64.DisabledAbilities.Blossom = nil
				p64.DisabledAbilities.Unravel = nil
			end
		end

		v283:GetMarkerReachedSignal("Throw"):Once(function() -- line: 1091
			-- upvalues: u292 (ref), Ragdolls (copy), p65 (copy), v283 (copy)
			u292()
			Ragdolls.EnableRagdoll(p65)
			v283:Stop()
		end)

		local v295 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v295.Parent = p64.Rig.PrimaryPart
		Sounds:Play(p64.Config.Sounds.GrabThrow, v295)
		Network:FireClientConnection(p64.Player, "SetTrackingMousePosition", "REMOTE_EVENT")
		p64:PCallAllClients("OnHomingStart")
		p64:PCallLocal("OnHomingStart")
		p64.State.ThrowRequest = false

		local elapsed = os.clock()

		while os.clock() - elapsed <= p64.Config.Grab.HoldMaxDuration and p64.State.ThrowRequest ~= true and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false and (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() ~= true do
			task.wait()
		end

		p64.State.ThrowRequest = nil
		p64:PCallAllClients("OnHomingStopped")
		p64:PCallLocal("OnHomingStopped")

		if (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
			p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
			p64.State.GrabbingFlag = false
			Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
			Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

			if Actor then
				Actor:DisableAbilities("AzureGrabbing", false)
			end

			connection:Disconnect()
			connection2:Disconnect()
			Weld:Destroy()
			v286:Stop()
			v287:Stop()
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			pcall(function() -- line: 1149
				-- upvalues: p65 (copy)
				p65:SetAttribute("AzureGrabbed", nil)
				p65.PrimaryPart.Massless = false
				p65.Humanoid.PlatformStand = false
			end)
			pcall(function() -- line: 1154
				-- upvalues: p64 (copy)
				p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
			end)

			return
		end

		local function throw(vector3: Vector3) -- line: 1161
			-- upvalues: p65 (copy), Grab (copy), n9 (ref), p64 (copy), Util (copy), Sounds (copy), __playSound (copy), Statuses (copy), Actor (copy), Ragdolls (copy), Hitboxes (copy), Actors (copy), TweenService (copy), RunService (copy)
			local PrimaryPart = p65.PrimaryPart
			local t26 = {}
			local u743 = vector3 * Grab.ThrowVelocity

			PrimaryPart.AssemblyLinearVelocity = u743

			local elapsed2 = os.clock()
			local connection3 = nil
			local raycastParams = RaycastParams.new()

			raycastParams.FilterDescendantsInstances = { workspace.Players }
			raycastParams.CollisionGroup = "Survivors"
			raycastParams.RespectCanCollide = true

			local BodyVelocity = Instance.new("BodyVelocity", PrimaryPart)

			BodyVelocity.MaxForce = Vector3.new(1, 1, 1) * n9 * 70000
			BodyVelocity.Velocity = u743
			BodyVelocity.P = 10000000000

			local v748 = p64
			local v749 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			})

			v749.Parent = v748.Rig.PrimaryPart
			Sounds:Play(v748.Config.Sounds.GrabThrow, v749)
			__playSound(p64, "GrabThrown", {
				Parent = p65.PrimaryPart
			})
			p64:PlayVoiceline("GrabThrow", {
				Priority = 2
			})

			local clone = p64.Config.Instances.ThrowTrailVFX:Clone()

			for _, child in ipairs(clone:GetChildren()) do
				child.Parent = p65:FindFirstChild("Torso") or p65.PrimaryPart
				table.insert(t26, child)
			end

			p64:PCallAllClients("OnThrown", p65)

			local function endThrow(vector3_4: Vector3, raycastResult: RaycastResult?) -- line: 1192
				-- upvalues: t26 (copy), p64 (copy), p65 (copy), Grab (copy), Statuses (copy), connection3 (ref), BodyVelocity (copy), Util (copy), Actor (copy), __playSound (copy), Ragdolls (copy), Hitboxes (copy), Actors (copy), TweenService (copy)
				for _, v in ipairs(t26 or {}) do
					v:Destroy()
				end

				p64.State.GrabbingFlag = nil

				if p65 then
					p65:SetAttribute("AzureGrabbed", nil)
				end

				local v960 = Grab.CloseThrowDistance or 20
				local v961 = false

				if raycastResult and p64.Rig and p64.Rig.PrimaryPart then
					v961 = v960 >= (raycastResult.Position - p64.Rig.PrimaryPart.Position).Magnitude
				end

				local v962 = not v961 and 2 or 4

				if v961 then
					Statuses:ApplyStatus(p64.Rig, "Slowness", {
						Level = 2,
						Duration = 2
					})
				end

				Statuses:ApplyStatus(p64.Rig, "Helpless", {
					Level = 1,
					Duration = v962
				})
				task.delay(0.65, function() -- line: 1214
					-- upvalues: p64 (copy)
					p64.AbilitiesDisabled = false
					p64.DisabledAbilities = {}
				end)
				task.delay(v962, function() -- line: 1219
					-- upvalues: p64 (copy)
					p64:PCallLocal("SetGrabAbilityLocks", false)
				end)
				p64:PCallLocal("SetGrabStaminaRegenReduction", false)

				if connection3 then
					connection3:Disconnect()
				end

				if BodyVelocity then
					BodyVelocity:Destroy()
				end

				if Util:IsAlive(p65) then
					Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
					Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

					if Actor then
						Actor:DisableAbilities("AzureGrabbing", false)
					end

					if raycastResult then
						local raycastResultPosition = raycastResult.Position
						local Normal = raycastResult.Normal
						local Instance2 = raycastResult.Instance
						local Unit = vector3_4.Unit
						local Unit2 = Normal.Unit
						local v968 = (Unit - 2 * Unit:Dot(Unit2) * Unit2) / 4

						__playSound(p64, "GrabImpact", {
							RollOffMaxDistance = 300,
							Position = raycastResultPosition
						})

						local clone3 = p64.Config.Instances.SlamVFX:Clone()

						clone3.Parent = workspace.Terrain
						clone3.CFrame = CFrame.new(raycastResultPosition, raycastResultPosition + Normal) * CFrame.Angles(1.5707963267948966, 0, 0)
						game.Debris:AddItem(clone3, 4)
						Util:EmitParticles(clone3)

						local cFrame = CFrame.new(raycastResultPosition + Normal * 2)

						if Actor then
							Actor:PivotTo(cFrame)
						else
							p65:PivotTo(cFrame)
						end

						Ragdolls.AddProfile(p65, {
							Velocity = v968
						})
						Ragdolls.EnableRagdoll(p65, p64.Config.Grab.RagdollDuration)
						p65.PrimaryPart.AssemblyLinearVelocity = v968
						p64:PCallAllClients("OnGroundExplode", raycastResultPosition, Instance2)
						Hitboxes:CreateHitbox(p64.Player, {
							Time = 0.05,
							Knockback = false,
							HitMultiple = true,
							ExecuteOnKill = false,
							Size = Vector3.new(1, 1, 1) * Grab.BlastRadius * 2,
							Shape = Enum.PartType.Ball,
							Damage = function(p66) -- line: 1270
								-- upvalues: p65 (copy), p64 (copy), Actors (copy), Grab (copy), Util (copy), TweenService (copy)
								if p66 == p65 then
									local v1023 = p64

									Actors:IncrementActorStats(v1023.Player, {
										Action = "Threw Survivor",
										RewardType = "EasyKillerAction"
									})

									return Grab.Damage
								end

								if tostring(p66.Parent) == "Survivors" then
									local v1024 = p64

									Actors:IncrementActorStats(v1024.Player, {
										Action = "Threw Survivor into Survivor",
										RewardType = "EasyKillerAction"
									})
								end

								local Actor2 = Util:GetActor(p66)
								local v1026 = if not Actor2 or not Actor2.GetPivot then p66:GetPivot() else Actor2:GetPivot()
								local Magnitude = (p64:GetPivot().Position - v1026.Position).Magnitude
								local Value = TweenService:GetValue(math.clamp(1 - Magnitude / Grab.BlastRadius, 0, 1), Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

								return Grab.Damage * Value
							end,
							CFrame = CFrame.new(raycastResultPosition),
							Connections = {
								Hit = function(p67) -- line: 1292
									-- upvalues: p65 (copy), Util (copy), p64 (copy), Grab (copy), Ragdolls (copy)
									if p67 == p65 then
										return
									end

									local Actor3 = Util:GetActor(p67)
									local Unit3 = (((if not Actor3 or not Actor3.GetPivot then p67:GetPivot() else Actor3:GetPivot())).Position - p64:GetPivot().Position).Unit
									local v1032 = (Vector3.new(Unit3.X, 0, Unit3.Z) + Vector3.new(0, 0.6000000238418579, 0)) * Grab.KnockbackPower

									p67.PrimaryPart.AssemblyLinearVelocity = v1032
									Ragdolls.AddProfile(p67, {
										Velocity = v1032
									})
									Ragdolls.EnableRagdoll(p67, p64.Config.Grab.RagdollDuration)
								end
							}
						})
					end
				end

				p64:PCallAllClients("OnThrowEnded", p65)
			end

			local elapsed3 = os.clock()

			connection3 = RunService.Heartbeat:Connect(function(dt) -- line: 1319
				-- upvalues: Util (copy), p65 (copy), p64 (copy), elapsed2 (copy), endThrow (copy), u743 (ref), Grab (copy), PrimaryPart (copy), elapsed3 (copy), raycastParams (copy), BodyVelocity (copy)
				if not Util:IsAlive(p65) or (not Util:IsAlive(p64.Rig) or not (os.clock() - elapsed2 < 3)) then
					endThrow(u743)

					return
				end

				u743 -= Vector3.new(0, 1, 0) * workspace.Gravity * Grab.GravityCoefficient * dt

				local v972 = u743 * dt * 2

				if v972.Magnitude < 2 then
					v972 = u743.Unit * 5

					if v972 ~= v972 then
						endThrow(u743)

						return
					end
				end

				local _ = PrimaryPart.Position + v972
				local v974 = os.clock() - elapsed3
				local raycastResult = workspace:Raycast(PrimaryPart.Position, v972, raycastParams)

				if v974 > 0.2 and not raycastResult then
					raycastResult = workspace:Raycast(PrimaryPart.Position, Vector3.new(-0, -3.4000000953674316, -0), raycastParams)
				end

				if raycastResult then
					endThrow(u743, raycastResult)

					return
				end

				BodyVelocity.Velocity = u743
			end)
		end

		spawn(function() -- line: 1349
			-- upvalues: v282 (copy), v283 (copy), Util (copy), p64 (copy), p65 (copy), Actor (copy), connection (copy), connection2 (copy), Weld (copy), v286 (copy), v287 (copy), Network (copy), throw (copy)
			v282:Play()
			v283:Play()

			local u755 = false

			v283:GetMarkerReachedSignal("Throw"):Once(function() -- line: 1354
				-- upvalues: u755 (ref)
				u755 = true
			end)

			while u755 == false and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false do
				local v756 = p64

				if (function() -- line: 140
					-- upvalues: Util (copy), v756 (copy)
					if Util:IsAlive(v756.Rig) and not v756.Rig:GetAttribute("Stunned") then
						return false
					end

					return true
				end)() == true then
					break
				end

				task.wait()
			end

			local v757 = p64

			if (function() -- line: 140
				-- upvalues: Util (copy), v757 (copy)
				if Util:IsAlive(v757.Rig) and not v757.Rig:GetAttribute("Stunned") then
					return false
				end

				return true
			end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
				p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
				p64.State.GrabbingFlag = false
				Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
				Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

				if Actor then
					Actor:DisableAbilities("AzureGrabbing", false)
				end

				connection:Disconnect()
				connection2:Disconnect()
				Weld:Destroy()
				v286:Stop()
				v287:Stop()
				v282:Stop()
				v283:Stop()
				Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
				p64.AbilitiesDisabled = false
				p64.DisabledAbilities = {}
				pcall(function() -- line: 1399
					-- upvalues: p65 (copy)
					p65:SetAttribute("AzureGrabbed", nil)
					p65.PrimaryPart.Massless = false
					p65.Humanoid.PlatformStand = false
				end)
				pcall(function() -- line: 1404
					-- upvalues: p64 (copy)
					p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
				end)

				return
			end

			local v758 = p64.State.MousePosition or p64:GetPivot().LookVector

			Network:FireClientConnection(p64.Player, "SetTrackingMousePosition", "REMOTE_EVENT", v758)
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			p64:PCallLocal("SetGrabAbilityLocks", false)
			p64:PCallLocal("SetGrabStaminaRegenReduction", false)
			p64.State.GrabbingFlag = nil
			task.defer(function() -- line: 1442
				-- upvalues: p64 (copy), throw (copy), v758 (copy)
				p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownSuccess)
				throw(v758)
			end)
		end)
	end
	function t9.sv_MissGrab(_, p69) -- line: 1449
		-- upvalues: Util (copy)
		p69:SetCooldownOf("Grab", p69.Config.Grab.CooldownMiss)
		Util:CreateSpeedMultiplier(p69.Rig, p69.Config.Grab.MissSlowness, "AzureGrabMissed", p69.Config.Grab.MissSlownessDuration)
	end
	function t9.sv_UpdateFlowers(_: {[any]: any}, p70, p71, n11: number) -- line: 1455
		p70:PCallAllClients("UpdateFlowers", p71, n11)
	end
else
	local function getRandomRotationCF(n12: number) -- line: 1460
		return CFrame.Angles(math.rad((Random.new():NextNumber(-n12, n12))), math.rad((Random.new():NextNumber(-n12, n12))), (math.rad((Random.new():NextNumber(-n12, n12)))))
	end
	local function getRandomScaleVector(n13: number) -- line: 1464
		local v306 = n13 or 0.25

		return (Vector3.new(Random.new():NextNumber(1 - v306, v306 + 1), Random.new():NextNumber(1 - v306, v306 + 1), Random.new():NextNumber(1 - v306, v306 + 1)))
	end
	local function getAbilityIcon(s12: string) -- line: 1469
		-- upvalues: v30 (copy)
		local v308 = v30 and v30:FindFirstChild("PlayerGui")
		local v309 = v308 and v308:FindFirstChild("MainUI")
		local v310 = v309 and v309:FindFirstChild("AbilityContainer")

		return v310 and v310:FindFirstChild(s12)
	end
	local function setAbilityCount(p72, s13: string, n14: number, n15: number) -- line: 1477
		-- upvalues: v30 (copy)
		local v315 = v30 and v30:FindFirstChild("PlayerGui")
		local v316 = v315 and v315:FindFirstChild("MainUI")
		local v317 = v316 and v316:FindFirstChild("AbilityContainer")
		local v318 = v317 and v317:FindFirstChild(s13)
		local v319 = v318 and v318:FindFirstChild("Charges")

		if not v319 then
			return
		end

		p72.Cache.AbilityCountTextColors = p72.Cache.AbilityCountTextColors or {}

		if not p72.Cache.AbilityCountTextColors[s13] then
			p72.Cache.AbilityCountTextColors[s13] = v319.TextColor3
		end

		local v320 = math.min(n14, n15)

		v319.Text = not (v320 > 0) and "" or tostring(v320)
		v319.TextColor3 = if not (n15 <= v320) then p72.Cache.AbilityCountTextColors[s13] else Color3.fromRGB(255, 70, 70)
	end
	local function setAbilityIconVisible(p73, s14: string, b4: boolean) -- line: 1494
		-- upvalues: v30 (copy)
		local v324 = v30 and v30:FindFirstChild("PlayerGui")
		local v325 = v324 and v324:FindFirstChild("MainUI")
		local v326 = v325 and v325:FindFirstChild("AbilityContainer")
		local v327 = v326 and v326:FindFirstChild(s14)

		if not v327 then
			return
		end

		p73.Cache.HiddenAbilityIconSizes = p73.Cache.HiddenAbilityIconSizes or {}

		local HiddenAbilityIconSizes = p73.Cache.HiddenAbilityIconSizes

		if b4 then
			if HiddenAbilityIconSizes[s14] then
				v327.Size = HiddenAbilityIconSizes[s14]
				HiddenAbilityIconSizes[s14] = nil
			end

			v327.Visible = true

			return
		end

		if not HiddenAbilityIconSizes[s14] then
			HiddenAbilityIconSizes[s14] = v327.Size
		end

		v327.Visible = false
		v327.Size = UDim2.fromScale(0, 0)
	end
	local function updateConstructCounters(p74) -- line: 1518
		-- upvalues: setAbilityCount (copy), getConstructLimit (copy)
		local v330 = p74.State.ConstructCounts or {}

		setAbilityCount(p74, "Sow", v330.GroundBulb or 0, (getConstructLimit(p74, "GroundBulb")))
		setAbilityCount(p74, "Blossom", v330.Vine or 0, (getConstructLimit(p74, "Vine")))
	end
	local function getGolemLifetimeBarData(p75) -- line: 1525
		local Golems = p75.State.Golems

		if not Golems then
			return nil
		end

		local v333 = p75.State.ControllingGolem or p75.State.SelectedGolem
		local v334 = v333 and Golems[v333]

		if v334 then
			return v334
		end

		for _, v in pairs(Golems) do
			return v
		end

		return nil
	end
	local function updateGolemLifetimeBar(p76) -- line: 1544
		local Unravel = p76.Behavior.Abilities.Unravel
		local Golems = p76.State.Golems
		local v340, g344

		if not Golems then
			v340 = nil
		else
			local v341 = p76.State.ControllingGolem or p76.State.SelectedGolem

			v340 = v341 and Golems[v341]

			if v340 then
			else
				g344 = nil

				for _, v in pairs(Golems) do
					v340 = v
					g344 = true

					if g344 then
						break
					end
				end

				if not g344 then
					v340 = nil
				end
			end
		end

		g344 = false

		if not v340 or not v340.Lifetime or not v340.RemainingLifetime then
			Unravel.ChargeDuration = nil
			Unravel.CurrentRecharge = nil
			Unravel.RechargeInverted = nil
			Unravel.RechargePaused = nil

			return
		end

		local v345 = math.clamp(v340.RemainingLifetime, 0, v340.Lifetime)

		if p76.State.ControllingGolem and v340.LifetimeStartedAt then
			v345 = math.max(v345 - (os.clock() - v340.LifetimeStartedAt), 0)
		end

		Unravel.ChargeDuration = v340.Lifetime
		Unravel.CurrentRecharge = math.clamp(v340.Lifetime - v345, 0, v340.Lifetime)
		Unravel.RechargeInverted = true
		Unravel.RechargePaused = not p76.State.ControllingGolem or not v340.LifetimeStartedAt
	end

	function t9.lcl_DenyBuild(_: {[any]: any}, p77, _: string) -- line: 1566
		-- upvalues: Util (copy), __playSound (copy)
		Util:CreateWarning("AzureBuildNo", "Move further away from your other plants.")
		__playSound(p77, "BuildDenied", {
			Parent = workspace
		})
	end
	function t9.lcl_SetGolemSpawnAbilityLocks(_: {[any]: any}, _, b5: boolean) -- line: 1571
		-- upvalues: Util (copy)
		task.defer(function() -- line: 1572
			-- upvalues: Util (copy), b5 (copy)
			for _, v in ipairs({
				"Slash",
				"Sow",
				"Blossom",
				"Unravel"
			}) do
				Util:ToggleLockForAbilityIcon(v, "GolemSpawn", b5)
			end
		end)
	end
	function t9.lcl_SetGrabAbilityLocks(_: {[any]: any}, _, b6: boolean) -- line: 1579
		-- upvalues: Util (copy)
		task.defer(function() -- line: 1580
			-- upvalues: Util (copy), b6 (copy)
			for _, v in ipairs({
				"Slash",
				"Sow",
				"Blossom",
				"Unravel"
			}) do
				Util:ToggleLockForAbilityIcon(v, "AzureGrab", b6)
			end
		end)
	end
	function t9.lcl_SetGrabStaminaRegenReduction(_: {[any]: any}, p80, b7: boolean) -- line: 1588
		-- upvalues: Sprinting (copy)
		if b7 then
			if p80.Cache.AzureGrabStaminaGain == nil then
				p80.Cache.AzureGrabStaminaGain = Sprinting.StaminaGain or 20
			end

			Sprinting.StaminaGain = p80.Cache.AzureGrabStaminaGain * 0.25
		elseif p80.Cache.AzureGrabStaminaGain ~= nil then
			Sprinting.StaminaGain = p80.Cache.AzureGrabStaminaGain
			p80.Cache.AzureGrabStaminaGain = nil
		end

		if not b7 then
			p80.Cache.AzureGrabConnected = nil
		end
	end
	function t9.lcl_RegisterSeeker(_: {[any]: any}, p81, t33: {[any]: any}) -- line: 1603
		-- upvalues: v29 (copy)
		p81.State.ActiveSeekers = p81.State.ActiveSeekers or {}

		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = true
		Part.CanTouch = true
		Part.Transparency = not v29 and 1 or 0.9
		Part.Size = Vector3.new(8, 8, 8)
		Part.Anchored = true
		Part.Name = "SeekerHoverHitbox"
		Part.Parent = workspace.Map.Ingame
		Part.Shape = Enum.PartType.Ball
		Part.CFrame = t33.CFrame
		Part:SetAttribute("UUID", t33.UUID)
		p81.State.ActiveSeekers[t33.UUID] = {
			Selectable = false,
			HoverHitbox = Part
		}
	end
	function t9.lcl_UnregisterSeeker(_: {[any]: any}, p82, t35: {[any]: any}) -- line: 1622
		p82.State.ActiveSeekers = p82.State.ActiveSeekers or {}

		local v365 = p82.State.ActiveSeekers[t35.UUID]

		if v365 then
			v365.HoverHitbox:Destroy()
			table.clear(v365)
			p82.State.ActiveSeekers[t35.UUID] = nil
		end
	end
	function t9.lcl_CreateGolemStatueHighlight(_: {[any]: any}, _, p84) -- line: 1632
		local Highlight = Instance.new("Highlight")

		Highlight.FillTransparency = 0.9
		Highlight.OutlineTransparency = 0.7
		Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		Highlight.FillColor = Color3.new(0.341176, 0.12549, 0.384314)
		Highlight.Parent = p84

		return Highlight
	end
	function t9.lcl_ToggleStatueHighlight(_: {[any]: any}, _, p86, b8: boolean) -- line: 1643
		p86.FillTransparency = not b8 and 0.9 or 0.1
		p86.OutlineTransparency = not b8 and 0.7 or 0.1
		p86.FillColor = if not b8 then Color3.new(0.341176, 0.12549, 0.384314) else Color3.new(0.701961, 0, 1)
	end
	function t9.lcl_CreateGolem(_: {[any]: any}, p87, t39: {[any]: any}) -- line: 1649
		-- upvalues: v29 (copy), updateGolemLifetimeBar (copy), Util (copy), TweenService (copy)
		if not p87.State.Golems then
			return
		end

		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = true
		Part.CanTouch = true
		Part.Transparency = not v29 and 1 or 0.9
		Part.Size = Vector3.new(8, 8, 8)
		Part.Anchored = true
		Part.Name = "GolemHoverHitbox"
		Part.Parent = workspace.Map.Ingame
		Part.Shape = Enum.PartType.Ball
		Part.CFrame = t39.CFrame
		Part:SetAttribute("UUID", t39.UUID)
		p87.State.Golems[t39.UUID] = {
			Selectable = false,
			HoverHitbox = Part,
			Lifetime = t39.Lifetime,
			RemainingLifetime = t39.RemainingLifetime or t39.Lifetime
		}
		updateGolemLifetimeBar(p87)
		p87.Animations.GolemSpawn:Play()
		Util:ApplyCameraShake(0.25, 4.8)
		p87.Behavior:EnableStomping(p87)

		local MassInfectionShockwaveVignette = p87.Config.Instances.MassInfectionShockwaveVignette
		local v379 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v379.Name = "AZURELONGSHINE"
		v379.Parent = p87.Player.PlayerGui

		local ImageLabel = v379:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(4.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(4.8, function() -- line: 1691
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(5.8, function() -- line: 1698
				-- upvalues: v379 (copy)
				v379:Destroy()
			end)
		end
	end
	function t9.lcl_UpdateGolemLifetime(_: {[any]: any}, p88, p89, n16: number?) -- line: 1704
		-- upvalues: updateGolemLifetimeBar (copy)
		local v385 = p88.State.Golems and p88.State.Golems[p89]

		if not v385 then
			return
		end

		v385.RemainingLifetime = n16

		if p89 == p88.State.ControllingGolem then
			v385.LifetimeStartedAt = os.clock()
		else
			v385.LifetimeStartedAt = nil
		end

		updateGolemLifetimeBar(p88)
	end
	function t9.lcl_DestroyGolem(_, p91, p92) -- line: 1717
		-- upvalues: __pcallMethod (copy), TweenService (copy)
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p91, false)

		local v389 = p91.State.Golems[p92]

		if not v389 then
			return
		end

		if v389.HoverHitbox then
			v389.HoverHitbox:Destroy()
		end

		if v389.Highlight then
			v389.Highlight:Destroy()
			v389.Highlight = nil
		end

		p91.State.Golems[p92] = nil
		table.clear(v389)

		if not next(p91.State.Golems) then
			p91.Behavior.Abilities.Unravel.ChargeDuration = nil
			p91.Behavior.Abilities.Unravel.CurrentRecharge = nil
			p91.Behavior.Abilities.Unravel.RechargeInverted = nil
			p91.Behavior.Abilities.Unravel.RechargePaused = nil
		end

		local MassInfectionShockwaveVignette = p91.Config.Instances.MassInfectionShockwaveVignette
		local v391 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v391.Name = "AZUREQUICKSHINE"
		v391.Parent = p91.Player.PlayerGui

		local ImageLabel = v391:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1754
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1761
				-- upvalues: v391 (copy)
				v391:Destroy()
			end)
		end
	end
	function t9.lcl_ControlGolem(_: {[any]: any}, p93, p94, p95, n17: number?, b9: boolean?, cFrame: CFrame?) -- line: 1768
		-- upvalues: Util (copy), setAbilityIconVisible (copy), Sprinting (copy), TweenService (copy), RunService (copy), updateGolemLifetimeBar (copy)
		local v400 = p93.State.Golems[p94]

		if not v400 then
			return
		end

		v400.RemainingLifetime = n17 or v400.RemainingLifetime
		v400.LifetimeStartedAt = if b9 ~= false then os.clock() else nil
		v400.Statue = nil

		if v400.Highlight then
			v400.Highlight:Destroy()
			v400.Highlight = nil
		end

		if not p95 then
			p93.Behavior.Abilities.Unravel.Name = "Burrowing"
		else
			Util:ToggleLockForAbilityIcon("Unravel", "PowerGolem", true)
		end

		p93.Behavior.Abilities.Slash.Name = "Pummeling"
		p93.Behavior.Abilities.Sow.Name = "Blooming"
		p93.Behavior.Abilities.Blossom.Name = "Unearthing"
		setAbilityIconVisible(p93, "Grab", false)
		Util:ToggleLockForAbilityIcon("Grab", "Golem", true)
		p93.Cache.CachedStaminaData = {
			Stamina = Sprinting.Stamina,
			MaxStamina = Sprinting.MaxStamina
		}
		p93.Cache.LastStamina = Sprinting.Stamina

		local Stamina = p93.Config.Golem.Stamina
		local v402 = v400.LastStamina or 40
		local v403 = v400.LastExited or 0
		local v404 = math.clamp(v402 + (os.clock() - v403) * p93.Config.Golem.StaminaGainIdle, 0, Stamina)

		Sprinting.MaxStamina = Stamina
		Sprinting.Stamina = v404

		if cFrame == nil then
			local v405 = Util:CreateCameraOffset(p93.Rig, Vector3.new(0, 0, 0), "Golem")

			TweenService:Create(v405, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 4, 0)
			}):Play()
		else
			local v406 = cFrame.Position + Vector3.new(0, 1.5, 0)
			local v407 = Util:CreateCameraOffset(p93.Rig, Vector3.new(0, 0, 0), "Golem")
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Value = 0
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play()

			local connection = nil

			connection = RunService.RenderStepped:Connect(function(_: number) -- line: 1820
				-- upvalues: NumberValue (copy), v406 (copy), p93 (copy), v407 (copy), connection (ref)
				local NumberValueValue = NumberValue.Value
				local v765 = v406

				v407.Value = (p93.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(v765):Lerp(Vector3.new(0, 4, 0), NumberValue.Value)

				if NumberValueValue >= 1 then
					connection:Disconnect()
				end
			end)
		end

		local MassInfectionShockwaveVignette = p93.Config.Instances.MassInfectionShockwaveVignette
		local v411 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v411.Name = "AZUREQUICKSHINE"
		v411.Parent = p93.Player.PlayerGui

		local ImageLabel = v411:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1847
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1854
				-- upvalues: v411 (copy)
				v411:Destroy()
			end)
		end

		p93.State.ControllingGolem = p94
		p93.AnimationType = "Golem"
		updateGolemLifetimeBar(p93)
	end
	function t9.lcl_ReleaseGolem(_: {[any]: any}, p96, p97, p98, p99, n19: number?, cFrame: CFrame?) -- line: 1864
		-- upvalues: __pcallMethod (copy), Sprinting (copy), Util (copy), TweenService (copy), RunService (copy), v30 (copy), updateGolemLifetimeBar (copy)
		local v420 = p96.State.Golems[p97]

		if not v420 then
			return
		end

		v420.HoverHitbox.CFrame = p99
		v420.Statue = p98
		v420.Highlight = __pcallMethod("lcl_CreateGolemStatueHighlight", p96, p98)
		v420.RemainingLifetime = n19 or v420.RemainingLifetime
		v420.LifetimeStartedAt = nil
		v420.LastExited = os.clock()
		v420.LastStamina = Sprinting.Stamina
		p96.Behavior.Abilities.Unravel.Name = "Inflorescence"
		p96.Behavior.Abilities.Slash.Name = "Perforating"
		p96.Behavior.Abilities.Sow.Name = "Seeker Bulb"
		p96.Behavior.Abilities.Blossom.Name = "Stigmatize"

		local v421 = p96.Cache.CachedStaminaData or {}
		local v422 = v421.MaxStamina or p96.Config.MaxStamina
		local v423 = math.clamp(v421.Stamina or (p96.Cache.LastStamina or v422), 0, v422)

		Sprinting.MaxStamina = v422
		Sprinting.Stamina = v423

		if cFrame == nil then
			local v424 = Util:CreateCameraOffset(p96.Rig, Vector3.new(0, 4, 0), "Golem", 0.75)

			TweenService:Create(v424, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Value = Vector3.new(0, 0, 0)
			}):Play()
		else
			local v425 = cFrame.Position + Vector3.new(0, 1.5, 0)
			local v426 = Util:CreateCameraOffset(p96.Rig, Vector3.new(0, 0, 0), "Golem")
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Value = 0
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play()

			local connection = nil

			connection = RunService.RenderStepped:Connect(function(_: number) -- line: 1901
				-- upvalues: NumberValue (copy), v425 (copy), p96 (copy), v426 (copy), connection (ref)
				local NumberValueValue = NumberValue.Value
				local v768 = v425 + Vector3.new(0, 4, 0)

				v426.Value = (p96.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(v768):Lerp(Vector3.new(0, 0, 0), NumberValue.Value)

				if NumberValueValue >= 1 then
					connection:Disconnect()
				end
			end)
		end

		Util:ToggleLockForAbilityIcon("Grab", "Golem", false)

		local v429 = v30 and v30:FindFirstChild("PlayerGui")
		local v430 = v429 and v429:FindFirstChild("MainUI")
		local v431 = v430 and v430:FindFirstChild("AbilityContainer")
		local v432 = v431 and v431:FindFirstChild("Grab")

		if v432 then
			p96.Cache.HiddenAbilityIconSizes = p96.Cache.HiddenAbilityIconSizes or {}

			local HiddenAbilityIconSizes = p96.Cache.HiddenAbilityIconSizes

			if HiddenAbilityIconSizes.Grab then
				v432.Size = HiddenAbilityIconSizes.Grab
				HiddenAbilityIconSizes.Grab = nil
			end

			v432.Visible = true
		end

		p96.State.ControllingGolem = nil
		p96.AnimationType = nil
		updateGolemLifetimeBar(p96)

		local MassInfectionShockwaveVignette = p96.Config.Instances.MassInfectionShockwaveVignette
		local v435 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v435.Name = "AZUREQUICKSHINE"
		v435.Parent = p96.Player.PlayerGui

		local ImageLabel = v435:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1938
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1945
				-- upvalues: v435 (copy)
				v435:Destroy()
			end)
		end
	end
	function t9.lcl_OnHomingStopped(_, p101) -- line: 1951
		p101.LookFlag = nil
		p101.Cache.HomingInstances = nil
	end
	function t9.lcl_OnHomingStart(_, p103) -- line: 1964
		-- upvalues: Util (copy), TweenService (copy), RunService (copy)
		local Attachment = Instance.new("Attachment", p103.Rig.PrimaryPart)
		local clone = p103.Config.Instances.HomingLooker:Clone()

		clone.Attachment0 = Attachment
		clone.CFrame = p103.Rig.PrimaryPart.CFrame
		clone.Parent = p103.Rig.PrimaryPart

		local v443 = Util:CreateFOVMultiplier(p103.Player, 1, "ScopeAzure")

		TweenService:Create(v443, TweenInfo.new(1.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play()
		p103.LookFlag = true
		p103.Rig.Humanoid.AutoRotate = false
		p103.Rig:SetAttribute("DirectionalMovementDisabled", true)
		task.spawn(function() -- line: 1976
			-- upvalues: Util (copy), p103 (copy), TweenService (copy), RunService (copy), clone (copy), v443 (copy), Attachment (copy)
			local v769 = Util:CreateCameraOffset(p103.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming")

			TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(-2.5, 1, 0)
			}):Play()
			RunService:BindToRenderStep("AzureCameraUpdate", Enum.RenderPriority.Camera.Value + 2, function() -- line: 1980
				-- upvalues: clone (copy), p103 (copy)
				local LookVector = workspace.CurrentCamera.CFrame.LookVector
				local vector3 = Vector3.new(LookVector.X, 0, LookVector.Z)

				if vector3 ~= vector3 then
					return
				end

				clone.CFrame = CFrame.new(p103.Rig.PrimaryPart.Position, p103.Rig.PrimaryPart.Position + vector3)
			end)

			while p103.LookFlag do
				RunService.Heartbeat:Wait()
			end

			TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(0, 0, 0)
			}):Play()
			TweenService:Create(v443, TweenInfo.new(0.3), {
				Value = 1
			}):Play()
			task.delay(0.3, function() -- line: 1997
				-- upvalues: v769 (copy), v443 (copy)
				v769:Destroy()
				v443:Destroy()
			end)
			RunService:UnbindFromRenderStep("AzureCameraUpdate")
			Attachment:Destroy()
			clone:Destroy()
			p103.Rig.Humanoid.AutoRotate = true
			p103.Rig:SetAttribute("DirectionalMovementDisabled", nil)
		end)
	end
	function t9.lcl_InitHomingUI(_: {[any]: any}, _, p105) -- line: 2009
		-- upvalues: TweenService (copy)
		local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		for _, descendant in pairs(p105:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				local t44 = {
					ImageTransparency = descendant.ImageTransparency
				}

				descendant.ImageTransparency = 1
				TweenService:Create(descendant, tweenInfo, t44):Play()
			elseif descendant:IsA("TextLabel") then
				local t45 = {
					TextTransparency = descendant.TextTransparency,
					TextStrokeTransparency = descendant.TextStrokeTransparency
				}

				descendant.TextTransparency = 1
				descendant.TextStrokeTransparency = 1
				TweenService:Create(descendant, tweenInfo, t45):Play()
			end
		end
	end
	function t9.lcl_UpdateHomingUI(_: {[any]: any}, _, p107, p108) -- line: 2032
		local v456 = math.clamp(p108, 0, 1)
		local RingFrame = p107.RingFrame
		local LeftFill = RingFrame.LeftClip.LeftFill
		local RightFill = RingFrame.RightClip.RightFill
		local UIGradient = LeftFill.UIGradient
		local UIGradient2 = RightFill.UIGradient
		local v462 = v456 * 360

		if v456 <= 0 then
			LeftFill.Visible = false
			RightFill.Visible = false

			return
		end

		RightFill.Visible = true

		if v462 <= 180 then
			LeftFill.Visible = false
			UIGradient2.Enabled = true
			UIGradient2.Rotation = v462

			return
		end

		UIGradient2.Enabled = true
		UIGradient2.Rotation = 180
		LeftFill.Visible = true
		UIGradient.Enabled = true
		UIGradient.Rotation = v462
	end
	function t9.lcl_DestroyHomingUI(_: {[any]: any}, _, p110) -- line: 2065
		-- upvalues: TweenService (copy)
		local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		for _, descendant in pairs(p110:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				TweenService:Create(descendant, tweenInfo, {
					ImageTransparency = 1
				}):Play()
			elseif descendant:IsA("TextLabel") then
				TweenService:Create(descendant, tweenInfo, {
					TextTransparency = 1,
					TextStrokeTransparency = 1
				}):Play()
			end
		end

		game.Debris:AddItem(p110, 0.6)
	end
	function t9.lcl_StartMouseTracking(_, p112) -- line: 2077
		-- upvalues: getTrajectoryPoints (copy), spawn (copy)
		local Attachment = Instance.new("Attachment")
		local Attachment2 = Instance.new("Attachment")
		local clone = p112.Config.Instances.TrajectoryBeam:Clone()
		local clone4 = p112.Config.Instances.TrajectoryTarget:Clone()
		local Grab = p112.Config.Grab
		local ThrowVelocity = Grab.ThrowVelocity
		local v477 = workspace.Gravity * Grab.GravityCoefficient
		local raycastParams = RaycastParams.new()

		raycastParams.RespectCanCollide = true
		raycastParams.CollisionGroup = "Killers"
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = workspace.Players:GetDescendants()
		Attachment2.Parent = workspace.Terrain
		clone.Parent = workspace.Map.Ingame
		clone4.Parent = workspace.Map.Ingame
		clone.Attachment0 = Attachment
		clone.Attachment1 = Attachment2

		local n21 = 0
		local t48 = {}

		for _, descendant in ipairs(p112.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") then
				table.insert(t48, descendant)
			end
		end

		local n22 = 0

		while p112.State and p112.State.TrackingMousePosition do
			if not p112.State.MousePosition then
				task.wait()
			else
				local v484 = p112.State.GrabbedRoot or p112.Rig.PrimaryPart
				local CFrame2 = v484.CFrame
				local v486 = (p112.State.MousePosition or Vector3.new(0, 0, 1)).Unit * ThrowVelocity
				local _, v488, v489, v490, v491 = getTrajectoryPoints(Vector3.new(0, 1, 0) * -v477, v486, CFrame2.Position, raycastParams)
				local v492 = math.clamp(n21 * 2, 0, (math.max(0, 0.75 - n22)))

				if v492 > 0 then
					for _, _ in t48 do
					end
				end

				n22 += v492
				Attachment.Parent = v484
				clone.CurveSize0 = v488
				clone.CurveSize1 = v489
				Attachment.CFrame = Attachment.Parent.CFrame:inverse() * v490
				Attachment2.CFrame = Attachment2.Parent.CFrame:inverse() * v491
				clone4:PivotTo(v491)
				n21 = task.wait()
			end
		end

		spawn(function() -- line: 2141
			-- upvalues: t48 (copy)
			for _ = 1, 16 do
				for _, _ in t48 do
				end

				task.wait()
			end
		end)
		Attachment:Destroy()
		Attachment2:Destroy()
		clone:Destroy()
		clone4:Destroy()
	end
	function t9.cl_UpdateFlowers(_: {[any]: any}, p113, p114, n23: number) -- line: 2156
		-- upvalues: TweenService (copy)
		local function createOneFlower(p115) -- line: 2157
			-- upvalues: p113 (copy), TweenService (copy)
			local clone = p113.Config.Instances.InfectionFlower:Clone()
			local v775 = math.random(0, 1)

			if v775 == 0 then
				v775 = -1
			end

			local v776 = p115:FindFirstChild("Torso") or p115:FindFirstChild("UpperTorso")

			if v776 == nil then
				return
			end

			local v777 = CFrame.new((math.random() - 0.5) * v776.Size.X, (math.random() - 0.5) * v776.Size.Y, v775 * v776.Size.Z / 2) * CFrame.Angles(v775 ~= -1 and 1.5707963267948966 or -1.5707963267948966, 0, 0) * CFrame.Angles(0, math.random() * 2 * 3.141592653589793, 0)
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Name = "SizeValue"
			NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 2175
				-- upvalues: clone (copy), NumberValue (copy)
				clone:ScaleTo((math.max(NumberValue.Value, 0.01)))
			end)
			NumberValue.Value = 0.01
			NumberValue.Parent = clone

			local Weld = Instance.new("Weld")

			Weld.C0 = v777
			Weld.Part0 = v776
			Weld.Part1 = clone.PrimaryPart
			Weld.Parent = clone.PrimaryPart

			for _, descendant in pairs(clone:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant ~= clone.PrimaryPart then
					local Weld2 = Instance.new("Weld")

					Weld2.C0 = clone.PrimaryPart.CFrame:ToObjectSpace(descendant.CFrame)
					Weld2.Part0 = clone.PrimaryPart
					Weld2.Part1 = descendant
					Weld2.Parent = descendant
					descendant.Anchored = false
				end
			end

			clone.PrimaryPart.Anchored = false
			clone.Parent = p115
			TweenService:Create(NumberValue, TweenInfo.new(0.5), {
				Value = 0.6
			}):Play()

			return {
				Character = p115,
				FlowerModel = clone,
				FlowerSize = NumberValue,
				FlowerWeld = Weld
			}
		end
		local function deleteOneFlower(p116) -- line: 2209
			-- upvalues: p113 (copy), TweenService (copy)
			local v784 = p113.State.FlowersGenerated[p116]

			if v784 == nil then
				return
			end

			local v785 = v784.Flowers[1]

			if v785 == nil then
				return
			end

			TweenService:Create(v785.FlowerSize, TweenInfo.new(1), {
				Value = 0
			}):Play()
			task.delay(1, function() -- line: 2222
				-- upvalues: v785 (copy)
				v785.FlowerModel:Destroy()
			end)
			table.remove(v784.Flowers, 1)
			v784.Count = v784.Count - 1
		end
		local function deleteAllFlowers(p117) -- line: 2229
			-- upvalues: p113 (copy), deleteOneFlower (copy)
			local v787 = p113.State.FlowersGeneratedDatat[p117]

			if v787 == nil then
				return
			end

			for _ = #v787.Flowers, 1, -1 do
				deleteOneFlower(p117)
			end
		end

		local v502 = p113.State.FlowersGenerated[p114]

		if v502 == nil then
			v502 = {
				Count = 0,
				Flowers = {}
			}
			p113.State.FlowersGenerated[p114] = v502
		end

		if n23 ~= v502.Count then
			if n23 < v502.Count then
				for _ = #v502.Flowers, n23 + 1, -1 do
					deleteOneFlower(p114)
				end
			elseif n23 > v502.Count then
				for _ = 1, n23 - v502.Count do
					local v505 = createOneFlower(p114)

					table.insert(v502.Flowers, v505)
					v502.Count = v502.Count + 1
				end
			end
		end

		if v502.Count == 0 then
			p113.State.FlowersGenerated[p114] = nil
		end
	end
	function t9.lcl_ClearRemoveAllFlowers(_, p119) -- line: 2270
		-- upvalues: t9 (copy)
		local FlowersGenerated = p119.State.FlowersGenerated

		if FlowersGenerated == nil then
			return
		end

		for k, _ in pairs(FlowersGenerated) do
			t9:cl_UpdateFlowers(p119, k, 0)
		end
	end
	function t9.cl_ListenForCrackRoots(_: {[any]: any}, p120, p121) -- line: 2281
		-- upvalues: t1 (copy), getRandomScaleVector (copy), getRandomRotationCF (copy), TweenService (copy), v30 (copy), Util (copy), Debris (copy)
		local u514 = true
		local t51 = {}
		local t52 = {}
		local CrackVisualiserOptions = p120.Config.CrackVisualiserOptions
		local v518 = t1

		for k, v in pairs(v518) do
			if CrackVisualiserOptions[k] == nil then
				CrackVisualiserOptions[k] = v
			end
		end

		local v521 = CrackVisualiserOptions

		local function onChildAdded(p122) -- line: 2287
			-- upvalues: t51 (copy), v521 (copy), getRandomScaleVector (copy), getRandomRotationCF (copy), TweenService (copy), t52 (copy), p121 (copy)
			if t51[p122] then
				return
			end

			t51[p122] = true

			local DivotSize = v521.DivotSize

			for i = 0, p122.Size.Z, DivotSize / 2 do
				for j = -1, 1, 2 do
					local v793 = DivotSize * getRandomScaleVector(v521.DivotSizeDeviance)
					local Part = Instance.new("Part")
					local v795 = p122.Size.X * v521.WidthMultiplier
					local v796 = v795 * j * 0.75 + Random.new():NextNumber(-v795 * v521.WidthDeviance, v795 * v521.WidthDeviance)
					local cFrame = CFrame.new(v796, -v521.DivotDepth, -i + p122.Size.Z / 2)
					local AwayRotation = v521.AwayRotation
					local AwayRotationDeviance = v521.AwayRotationDeviance
					local v800 = CFrame.fromAxisAngle(p122.CFrame.RightVector * j, (math.rad((Random.new():NextNumber(AwayRotation - AwayRotationDeviance, AwayRotation + AwayRotationDeviance))))) * getRandomRotationCF(v521.RandomRotation)

					if v521.Tweens and v521.TweenConfig then
						Part.CFrame = p122.CFrame * cFrame * getRandomRotationCF(360) - p122.CFrame.YVector * 3
						TweenService:Create(Part, v521.TweenConfig, {
							Size = v793,
							CFrame = p122.CFrame * cFrame * v800
						}):Play()
					else
						Part.CFrame = p122.CFrame * cFrame * v800
						Part.Size = v793
					end

					Part.CanCollide = false
					Part.CanQuery = false
					Part.CanTouch = false
					Part.Material = p122.Material
					Part.Color = p122.Color
					Part.Anchored = true
					Part.Parent = workspace.Map
					table.insert(t52, Part)

					if v521.TimeInterval > 0 then
						task.wait(v521.TimeInterval)
					end

					if not p121.Parent then
						break
					end
				end
			end
		end

		p121.ChildAdded:Connect(onChildAdded)

		for _, child in p121:GetChildren() do
			onChildAdded(child)
		end

		task.spawn(function() -- line: 2340
			-- upvalues: p121 (copy), u514 (ref), v30 (copy), Util (copy), t51 (copy), p120 (copy)
			local v801 = tostring(p121) .. "SpeedMultiplier"

			while u514 do
				local Character = v30.Character

				if tostring(Character.Parent) ~= "Survivors" or not Util:IsAlive(Character) then
					task.wait()
				else
					local SpeedMultipliers = Character:FindFirstChild("SpeedMultipliers")

					if not SpeedMultipliers then
						task.wait()
					else
						local overlapParams = OverlapParams.new()

						overlapParams.FilterType = Enum.RaycastFilterType.Include
						overlapParams.FilterDescendantsInstances = { Character.PrimaryPart }

						local v805 = false

						for k, _ in pairs(t51) do
							if #workspace:GetPartsInPart(k, overlapParams) > 0 then
								v805 = true

								break
							end
						end

						if v805 then
							if not SpeedMultipliers:FindFirstChild(v801) then
								Util:CreateSpeedMultiplier(Character, p120.Config.GolemFissure.VictimSpeedMult, v801)
							end
						elseif SpeedMultipliers:FindFirstChild(v801) then
							SpeedMultipliers:FindFirstChild(v801):Destroy()
						end

						task.wait(0.016666666666666666)

						if not u514 and SpeedMultipliers:FindFirstChild(v801) then
							SpeedMultipliers:FindFirstChild(v801):Destroy()
						end
					end
				end
			end
		end)
		p121.AncestryChanged:Connect(function() -- line: 2388
			-- upvalues: u514 (ref), t52 (copy), v521 (copy), TweenService (copy), Debris (copy)
			u514 = nil

			for _, v in ipairs(t52) do
				if v521.Tweens and v521.TweenConfig then
					TweenService:Create(v, v521.TweenConfig, {
						Size = Vector3.new(0, 0, 0)
					}):Play()
					Debris:AddItem(v, 3)
				else
					v:Destroy()
				end
			end
		end)
	end
	function t9.cl_OnHomingStart(_, p124) -- line: 2402
		-- upvalues: v30 (copy), __playSound (copy), TweenService (copy)
		if p124.Player == v30 then
			return
		end

		__playSound(p124, "GrabWarning", {
			RollOffMaxDistance = 100
		})

		local clone = p124.Config.Instances.EyeGlintVFX:Clone()

		clone.Parent = p124.Rig.Head
		clone.VFX:Emit(6)
		game.Debris:AddItem(clone, 2)

		local clone5 = p124.Config.Instances.HomingSpotlightOthers:Clone()
		local t53 = {
			Angle = clone5.Angle,
			Range = clone5.Range,
			Color = clone5.Color,
			Brightness = clone5.Brightness
		}

		clone5.Color = Color3.new(1, 1, 1)
		clone5.Range = 0
		clone5.Angle = 0
		clone5.Brightness = 1
		clone5.Parent = p124.Rig.PrimaryPart
		TweenService:Create(clone5, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), t53):Play()
		p124.Cache = p124.Cache or {}
		p124.Cache.HomeInstances = {
			SpotLight = clone5
		}
	end
	function t9.cl_OnHomingStopped(_, p126) -- line: 2426
		-- upvalues: v30 (copy), TweenService (copy)
		if p126.Player == v30 then
			return
		end

		local v532 = p126.Cache and (p126.Cache.HomeInstances and p126.Cache.HomeInstances.SpotLight)

		if not v532 then
			warn("theres nothing")

			return
		end

		TweenService:Create(v532, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Angle = 0,
			Brightness = 0,
			Range = 0
		}):Play()
		game.Debris:AddItem(v532, 0.9)
		table.clear(p126.Cache.HomeInstances)
		p126.Cache.HomeInstances = nil
	end
	function t9.cl_UpdateTentacleTrackingPart(_, p128, p129) -- line: 2439
		-- upvalues: RunService (copy), __pcallMethod (copy), v29 (copy), Util (copy)
		p128.State.GrabbedRoot = p129

		local PreAnimation = RunService.PreAnimation

		if p128.UpdateTentacleConnection then
			p128.UpdateTentacleConnection:Disconnect()
			p128.UpdateTentacleConnection = nil
		end

		if p128.BezierBoneTracker then
			p128.BezierBoneTracker:Destroy()
			p128.BezierBoneTracker = nil
		end

		local v537 = __pcallMethod("getTentacles", p128)

		if not v537 and v29 then
			warn("[Azure]: This Azure has no tentacles!")
		end

		local v538 = __pcallMethod("getGrabbingTentacle", p128, v537)

		if not p129 or not v538 then
			if v29 then
				warn("[Azure]: Failed to get grabbing tentacle!")
			end

			return
		end

		v538.Transform = CFrame.identity

		local Torso = p128.Rig:FindFirstChild("Torso")
		local TorsoCFrame = Torso.CFrame
		local elapsed = os.clock()
		local t54 = {}

		repeat
			table.insert(t54, v538)
			v538 = v538:FindFirstChildOfClass("Bone")
		until not v538

		local u543 = Torso.Position - TorsoCFrame.LookVector * 0.8 + TorsoCFrame.UpVector * 0.4
		local u544 = Torso.Position + TorsoCFrame.RightVector * 1 * 7 + TorsoCFrame.UpVector * 7 - TorsoCFrame.LookVector * 4
		local p129Position = p129.Position

		p128.BezierBoneTracker = Util:BezierBoneTracking(v537, t54, u543, u544, p129Position, 1, 1)
		p128.UpdateTentacleConnection = PreAnimation:Connect(function(_) -- line: 2490
			-- upvalues: p128 (copy), Torso (copy), p129 (copy), u543 (ref), u544 (ref), p129Position (ref), elapsed (copy)
			if not p128.BezierBoneTracker then
				return
			end

			local TorsoCFrame2 = Torso.CFrame
			local p129CFrame = p129.CFrame

			u543 = Torso.Position - TorsoCFrame2.LookVector * 0.8 + TorsoCFrame2.UpVector * 0.4
			u544 = Torso.Position + TorsoCFrame2.RightVector * 1 * 7 + TorsoCFrame2.UpVector * 7 - TorsoCFrame2.LookVector * 4
			p129Position = p129CFrame.Position
			p128.BezierBoneTracker.StartPoint = u543
			p128.BezierBoneTracker.ControlPoint = u544
			p128.BezierBoneTracker.EndPoint = p129Position
			p128.BezierBoneTracker.Time = math.clamp((os.clock() - elapsed) / 0.1, 0.1, 1)
		end)
		p128.Maid:Add(p128.UpdateTentacleConnection)
		p128.Maid:Add(p128.BezierBoneTracker)
	end
	function t9.cl_OnThrown(_, p132, p133) -- line: 2519
		-- upvalues: Util (copy)
		local PrimaryPart = p133.PrimaryPart

		if not PrimaryPart then
			return
		end

		local clone = p132.Config.Instances.ThrowWindVFX:Clone()

		clone.Parent = workspace.Terrain
		p132.Cache = p132.Cache or {}
		p132.Cache.TrailVFXInstances = p132.Cache.TrailVFXInstances or {}
		p132.Cache.TrailVFXInstances[p133] = clone
		p132.Maid:Add(clone)
		task.spawn(function() -- line: 2532
			-- upvalues: clone (copy), Util (copy), p133 (copy), PrimaryPart (copy), p132 (copy)
			while clone.Parent and Util:IsAlive(p133) do
				local AssemblyLinearVelocity = PrimaryPart.AssemblyLinearVelocity

				if AssemblyLinearVelocity.Magnitude <= 0.01 then
					AssemblyLinearVelocity = Vector3.new(0, 1, 0)
				end

				clone.WorldCFrame = CFrame.new(PrimaryPart.Position, PrimaryPart.Position - AssemblyLinearVelocity)
				task.wait()
			end

			if p132.Cache.TrailVFXInstances[p133] then
				local v814 = p132.Cache.TrailVFXInstances[p133]

				p132.Cache.TrailVFXInstances[p133] = nil
				v814:Destroy()
			end
		end)
	end
	function t9.cl_OnThrowEnded(_, p135, p136) -- line: 2550
		if p135.Cache and (p135.Cache.TrailVFXInstances and p135.Cache.TrailVFXInstances[p136]) then
			local v554 = p135.Cache.TrailVFXInstances[p136]

			p135.Cache.TrailVFXInstances[p136] = nil
			v554:Destroy()
		end
	end
	function t9.cl_CreateConstruct(_: {[any]: any}, p137, t56: {[any]: any}) -- line: 2558
		-- upvalues: v30 (copy), updateConstructCounters (copy), __pcallMethod (copy)
		if p137.Player ~= v30 then
		end

		local t56Type = t56.Type

		t56.Owner = p137.Player

		local v559 = p137.Config.ClientConstructBehavior[t56Type]

		if not v559 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { t56Type }`)

			return
		end

		local v560 = p137.Config.ConstructConfigs and p137.Config.ConstructConfigs[t56Type]

		if not v560 then
			warn(`[{ script:GetFullName() }]: No server construct data for type: { t56Type }`)
		end

		t56.Model = p137.Config.Instances[`{ t56Type }Model`]

		for k, v in pairs(p137.Config.ClientConstructConfigs[t56Type]) do
			t56[k] = v
		end

		t56.Meta = v560 or {}
		v559.Create(t56)

		if p137.Player == v30 and (t56.Type == "GroundBulb" or t56.Type == "Vine") then
			p137.State.ConstructCounts = p137.State.ConstructCounts or {}
			p137.State.ConstructCounts[t56.Type] = (p137.State.ConstructCounts[t56.Type] or 0) + 1
			updateConstructCounters(p137)
		end

		if t56.Type == "Seeker" and p137.Player == v30 then
			v559.CreateLocalUI(t56.UUID)
			__pcallMethod("lcl_RegisterSeeker", p137, t56)
		end
	end
	function t9.cl_ConstructEvent(_, p139, p140, p141, ...) -- line: 2606
		-- upvalues: v30 (copy)
		local p140Type = p140.Type
		local v568 = p139.Config.ClientConstructBehavior[p140Type]

		if not v568 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { p140Type }`)

			return
		end

		local v569 = v568[p141]

		if v569 then
			v569(p140.UUID, ...)
		else
			warn(`[{ script:GetFullName() }]: No client construct event for { p141 }`)
		end

		if p139.Player == v30 and p140.Type == "Seeker" and p141 == "OnDetectedChanged" then
			local v570 = p139.State.ActiveSeekers[p140.UUID]

			if v570 then
				warn("event thing", p140, p141, ...)
				v570.Selectable = table.pack(...)[1] > 0
			end
		end
	end
	function t9.cl_DestroyConstruct(_, p143, p144) -- line: 2630
		-- upvalues: v30 (copy), updateConstructCounters (copy), __pcallMethod (copy)
		local p144Type = p144.Type
		local v575 = p143.Config.ClientConstructBehavior[p144Type]

		if not v575 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { p144Type }`)

			return
		end

		v575.Destroy(p144.UUID)

		if p143.Player == v30 and (p144.Type == "GroundBulb" or p144.Type == "Vine") then
			p143.State.ConstructCounts = p143.State.ConstructCounts or {}
			p143.State.ConstructCounts[p144.Type] = math.max((p143.State.ConstructCounts[p144.Type] or 1) - 1, 0)
			updateConstructCounters(p143)
		end

		if p144.Type == "Seeker" and p143.Player == v30 then
			__pcallMethod("lcl_UnregisterSeeker", p143, p144)
		end
	end
	function t9.cl_OnGroundExplode(_: {[any]: any}, _, vector3: Vector3, p146, n24: number) -- line: 2651
		-- upvalues: delay (copy), TweenService (copy)
		local v581 = n24 or 1
		local SavedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel
		local v583 = ((if SavedQualityLevel ~= Enum.SavedQualitySetting.Automatic then math.floor((tonumber((3 + SavedQualityLevel.Value) / 13))) else 2)) or 0

		for _ = 1, math.random(1, (math.floor(v583 / 2) + 1) * v581) do
			local Part = Instance.new("Part")

			Part.Size = Vector3.new(2 + Random.new():NextNumber() * 1, 1.5 + Random.new():NextNumber() * 1.5, 2 + Random.new():NextNumber() * 1) * (v581 / 2 + 0.5)
			Part.CanCollide = false
			Part.CanQuery = false
			Part.CanTouch = false
			Part.Color = p146.Color
			Part.Material = p146.Material
			Part.Transparency = p146.Transparency + 0.1
			Part.CFrame = CFrame.new(vector3)
			Part.AssemblyLinearVelocity = Vector3.new(math.random(-45, 45), math.random(25, 75), math.random(-45, 45)) * v581
			Part.AssemblyAngularVelocity = Vector3.new(math.random(-45, 45), math.random(-45, 45), math.random(-45, 45)) * v581
			Part.Parent = workspace
			delay(1, function() -- line: 2671
				-- upvalues: TweenService (copy), Part (copy)
				TweenService:Create(Part, TweenInfo.new(0.5), {
					Transparency = 1
				}):Play()
			end)
			game:GetService("Debris"):AddItem(Part, 2)
		end
	end
	function t9.cl_StartRoots(_, p148) -- line: 2678
		p148.State.RootsFromGolem = {}
	end
	function t9.cl_GREP(_: {[any]: any}, p149, cFrame: CFrame, vector3: Vector3, b10: boolean) -- line: 2682
		-- upvalues: TweenService (copy)
		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = false
		Part.CanTouch = false
		Part.AudioCanCollide = false
		Part.Anchored = true
		Part.Transparency = 1
		Part.Size = vector3
		Part.CFrame = cFrame

		local children = p149.Config.Instances.RootImages:GetChildren()
		local clone = children[math.random(1, #children)]:Clone()

		clone.Transparency = 1
		clone.Parent = Part
		Part.Parent = workspace
		TweenService:Create(clone, TweenInfo.new(0.3), {
			Transparency = 0
		}):Play()

		local n25 = 1

		if b10 ~= true then
			n25 = #p149.State.RootsFromGolem + 1
		end

		table.insert(p149.State.RootsFromGolem, n25, Part)
	end
	function t9.cl_HideAllRoots(_, p151) -- line: 2709
		-- upvalues: TweenService (copy), Debris (copy)
		task.spawn(function() -- line: 2710
			-- upvalues: p151 (copy), TweenService (copy), Debris (copy)
			local v815 = table.clone(p151.State.RootsFromGolem)

			p151.State.RootsFromGolem = nil

			for i = #v815, 1, -1 do
				local v817 = v815[i]

				if v817 then
					local Decal = v817:FindFirstChildOfClass("Decal")

					if Decal then
						TweenService:Create(Decal, TweenInfo.new(0.3), {
							Transparency = 1
						}):Play()
					end
				end

				task.wait(0.016666666666666666)
				Debris:AddItem(v817, 1)
			end
		end)
	end
	function t9.cl_AnimateAzureStatue(_: {[any]: any}, _, p153, b11: boolean?) -- line: 2727
		-- upvalues: TweenService (copy)
		local v603 = b11 ~= false and 1 or 0
		local v604 = b11 ~= false and 0 or 1
		local NumberValue = Instance.new("NumberValue")

		NumberValue.Value = v603
		NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 2732
			-- upvalues: NumberValue (copy), p153 (copy)
			local NumberValueValue = NumberValue.Value

			p153:ScaleTo((math.max(NumberValueValue, 0.01)))
		end)

		if b11 == true then
			TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = v604
			}):Play()

			return
		end

		TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Value = v604
		}):Play()
	end
	function t9.EnableStomping(p154, p155) -- line: 2744
		-- upvalues: Players (copy), Util (copy)
		assert(p154, "must pass killerInfo as argument")

		local LocalPlayer = Players.LocalPlayer

		if LocalPlayer ~= p155.Player then
			return
		end

		for k, v in pairs(p155.Animations) do
			if k:find("GolemWalk") then
				v.KeyframeReached:Connect(function(keyframe) -- line: 2751
					-- upvalues: LocalPlayer (copy), Util (copy)
					if keyframe == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.1, 0.2)
					end
				end)
			elseif k:find("GolemRun") then
				v.KeyframeReached:Connect(function(keyframe) -- line: 2757
					-- upvalues: LocalPlayer (copy), Util (copy)
					if keyframe == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.2, 0.15)
					end
				end)
			end
		end
	end
end

t9.Abilities = {
	Slash = {
		LayoutOrder = 1,
		Name = "Perforating",
		Icon = "rbxassetid://123556520269026",
		KeybindType = "MainAbility",
		Cooldown = 1.8,
		Callback = function(p156, p157) -- line: 2774
			-- upvalues: RunService (copy), Util (copy), Sounds (copy), spawn (copy), cWait (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
			local Slash = p156.Config.Slash;

			("%*AzureCancel"):format(p156.Player.Name)

			if RunService:IsServer() then
				if p156.State.GrabbingFlag == true then
					if p156.State.ThrowRequest == false then
						p156.State.ThrowRequest = true
					end

					return {
						IsGolem = false,
						IgnoreHit = true
					}
				end

				if p156.State.ControllingGolem then
					if p156.State.GolemSpawnLocked then
						return nil
					end

					p156.AbilitiesDisabled = true
					p156.State.ControllingGolem.Cooldowns.Slash = os.clock()

					local Empowered = p156.State.ControllingGolem.Empowered
					local v615 = if not p156.State.ControllingGolem.Empowered then p156.Config.Smash else p156.Config.SmashPower
					local v616 = not Empowered and "SmashPower" or "SmashPowerWindup"
					local v617 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v617.Parent = p156.Rig.PrimaryPart
					Sounds:Play(p156.Config.Sounds[v616], v617)
					p156:SetCooldownOf("Slash", v615.Cooldown or 2)
					task.delay(v615.Windup + v615.Linger + 0.25, function() -- line: 2802
						-- upvalues: p156 (copy)
						p156.AbilitiesDisabled = false
					end)
					spawn(function() -- line: 2806
						-- upvalues: p156 (copy), cWait (copy), v615 (copy), Empowered (copy), Util (copy), Sounds (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
						local GolemTimeFlag = p156.Cache.GolemTimeFlag

						if cWait(v615.Windup, function() -- line: 2808
							-- upvalues: p156 (copy), GolemTimeFlag (copy)
							if p156.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							p156.AbilitiesDisabled = false

							return
						end

						local v823 = p156
						local v824 = not Empowered and "Smash" or "SmashPower"
						local v825 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v825.Parent = v823.Rig.PrimaryPart
						Sounds:Play(v823.Config.Sounds[v824], v825)
						Hitboxes:CreateHitbox(p156.Player, {
							Size = Vector3.new(8, 4, 10),
							Knockback = 2,
							HitMultiple = true,
							ExecuteOnKill = false,
							CFrameOffset = CFrame.new(0, 0, -3.5),
							Damage = function(p158) -- line: 2820
								-- upvalues: Statuses (copy), v615 (copy), __pcallMethod (copy), p156 (copy)
								local n26 = 0
								local v980 = Statuses:PlayerHasStatus(p158, "Atropa")

								if v980 then
									n26 = (v980.Level or 1) * v615.DamagePerAtropa
									v980.Data = v980.Data or {}
									v980.Data.IsHit = true
									__pcallMethod("sv_IncreaseOblation", p156, (math.ceil(v980.Level or 1)))
									Statuses:RemoveStatus(p158, "Atropa")
								end

								return v615.Damage + n26
							end,
							Time = v615.Linger,
							DeathProfile = {
								KillEffects = {
									Split = true
								}
							},
							AbilityType = t9.Abilities.Slash.KeybindType,
							Connections = {
								Hit = function(p159, p160) -- line: 2843
									-- upvalues: Util (copy), p156 (copy), Sounds (copy), __pcallMethod (copy)
									Util:CreateSpeedMultiplier(p159, 1.5, "HitSpeedBonus", 1.25)

									if p160 then
										p156:PlayVoiceline("SmashHit", {
											Priority = 2
										})

										local v983 = p156
										local v984 = Util:CopyTable({
											Volume = 0.35,
											PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
										})

										v984.Parent = v983.Rig.PrimaryPart
										Sounds:Play(v983.Config.Sounds.SmashHit, v984)
									end

									__pcallMethod("sv_OnMeleeHit", p156, p159)
								end
							}
						})
					end)

					return {
						IsGolem = true,
						IgnoreHit = false
					}
				end

				p156.AbilitiesDisabled = true

				local v618 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v618.Parent = p156.Rig.PrimaryPart
				Sounds:Play(p156.Config.Sounds.SlashWindup, v618)
				spawn(function() -- line: 2864
					-- upvalues: cWait (copy), Slash (copy), p156 (copy), Util (copy), Sounds (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
					local v826 = cWait
					local Windup = Slash.Windup
					local v828 = p156

					if v826(Windup, function() -- line: 140
						-- upvalues: Util (copy), v828 (copy)
						if Util:IsAlive(v828.Rig) and not v828.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end) then
						p156.AbilitiesDisabled = false

						return
					end

					local v829 = p156
					local v830 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v830.Parent = v829.Rig.PrimaryPart
					Sounds:Play(v829.Config.Sounds.Slash, v830)
					os.clock()
					Hitboxes:CreateHitbox(p156.Player, {
						Size = Vector3.new(4.5, 6, 8.5),
						Knockback = 2,
						HitMultiple = false,
						ExecuteOnKill = true,
						CFrameOffset = function() -- line: 2879
							return CFrame.new(0, 0, -2.25)
						end,
						Damage = function(p161) -- line: 2880
							-- upvalues: Statuses (copy), Slash (copy), __pcallMethod (copy), p156 (copy)
							local n27 = 0
							local v987 = Statuses:PlayerHasStatus(p161, "Atropa")

							if v987 then
								n27 = (v987.Level or 1) * Slash.DamagePerAtropa
								v987.Data = v987.Data or {}
								v987.Data.IsHit = true
								__pcallMethod("sv_IncreaseOblation", p156, (math.ceil(v987.Level or 1)))
								Statuses:RemoveStatus(p161, "Atropa")
							end

							return Slash.Damage + n27
						end,
						Time = Slash.Linger,
						AbilityType = t9.Abilities.Slash.KeybindType,
						Connections = {
							Hit = function(p162, p163) -- line: 2903
								-- upvalues: Util (copy), p156 (copy), Sounds (copy), __pcallMethod (copy)
								Util:CreateSpeedMultiplier(p162, 1.5, "HitSpeedBonus", 1.25)

								if p163 then
									p156:PlayVoiceline("StabHit", {
										Priority = 2
									})

									local v990 = p156
									local v991 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									})

									v991.Parent = v990.Rig.PrimaryPart
									Sounds:Play(v990.Config.Sounds.SlashHit, v991)
								end

								__pcallMethod("sv_OnMeleeHit", p156, p162)
							end
						}
					})
					task.delay(Slash.Endlag, function() -- line: 2915
						-- upvalues: p156 (copy)
						p156.AbilitiesDisabled = false
					end)
				end)

				return
			end

			if RunService:IsClient() then
				if p157 == nil then
					p157 = {
						IsGolem = false,
						IgnoreHit = false
					}
				end

				if p157.IgnoreHit == true then
					return
				end

				if p157.IsGolem then
					p156.Animations.GolemSlash:Play(nil, 0.8, nil)

					return
				end

				p156.Animations.Slash:Play(0.2)
			end
		end
	},
	Grab = {
		LayoutOrder = 4,
		Icon = "rbxassetid://115907381502841",
		KeybindType = "AltAbility3",
		Cooldown = 1,
		Name = "Enstrangle",
		Callback = function(p164, _: boolean?) -- line: 2946
			-- upvalues: v28 (copy), Util (copy), Sounds (copy), __pcallMethod (copy), ReplicatedStorage (copy), Projectiles (copy), t9 (copy)
			local Grab = p164.Config.Grab

			if v28 then
				if p164.State.GrabbingFlag == true then
					if p164.State.ThrowRequest == false then
						p164.State.ThrowRequest = true
					end

					return
				end

				if p164.State.ControllingGolem then
					return nil
				end

				p164.AbilitiesDisabled = true

				local v622 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v622.Parent = p164.Rig.PrimaryPart
				Sounds:Play(p164.Config.Sounds.SlashWindup, v622)

				local v623 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabWindup, true)
				local v624 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabShootFailed, true)
				local v625 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabShoot, true)

				v623:Play()
				v623.Stopped:Wait()

				if (function() -- line: 140
					-- upvalues: Util (copy), p164 (copy)
					if Util:IsAlive(p164.Rig) and not p164.Rig:GetAttribute("Stunned") then
						return false
					end

					return true
				end)() == true then
					p164.AbilitiesDisabled = false
					v625:Stop()
					v624:Stop()
					__pcallMethod("sv_MissGrab", p164)

					return
				end

				v625:Play()

				local v626 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v626.Parent = p164.Rig.PrimaryPart
				Sounds:Play(p164.Config.Sounds.Slash, v626)

				local v627 = Grab.ProjectileLifetime or Grab.Linger
				local v628 = Grab.ProjectileHitboxSize or Vector3.new(4.5, 6, 4)
				local v629 = Grab.ProjectileStartOffset or 2
				local v630 = math.max((Grab.ProjectileRange or 15) - v629 - v628.Z / 2, 0)
				local v631 = Grab.ProjectileSpeed or v630 / math.max(v627, 0.05)
				local u632 = false
				local u633 = nil
				local clone = ReplicatedStorage.Assets.Instances.Nothingburger:Clone()

				for _, v in ipairs({
					clone,
					table.unpack(clone:GetDescendants())
				}) do
					if v:IsA("BasePart") then
						v.Transparency = 1
						v.CanCollide = false
						v.CanQuery = false
						v.CanTouch = false
					end
				end

				local raycastParams = RaycastParams.new()

				raycastParams.RespectCanCollide = true
				raycastParams.CollisionGroup = "Killers"
				raycastParams.FilterType = Enum.RaycastFilterType.Exclude
				raycastParams.FilterDescendantsInstances = {
					workspace.Players,
					clone
				}
				u633 = Projectiles.new({
					Owner = p164.Player,
					Lifetime = v627,
					InitialCFrame = p164:GetPivot() * CFrame.new(0, 0, -v629),
					InitialVelocity = p164:GetPivot().LookVector * v631,
					Model = clone,
					CastParams = raycastParams,
					HitboxConfig = {
						Damage = 0,
						Knockback = 0,
						HitMultiple = false,
						PredictVelocity = false,
						ExecuteOnKill = false,
						Size = v628,
						Time = v627,
						AbilityType = t9.Abilities.Grab.KeybindType,
						Connections = {
							Hit = function(p165, p166) -- line: 3018
								-- upvalues: u632 (ref), p164 (copy), Util (copy), Sounds (copy), v624 (copy), v625 (copy), u633 (ref), __pcallMethod (copy)
								if u632 or p165 == p164.Rig then
									return
								end

								u632 = true

								if p166 then
									p164:PlayVoiceline("StabHit", {
										Priority = 2
									})

									local v833 = p164
									local v834 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									})

									v834.Parent = v833.Rig.PrimaryPart
									Sounds:Play(v833.Config.Sounds.SlashHit, v834)
								end

								v624:Destroy()
								v625:Stop()
								u633:Destroy()
								__pcallMethod("sv_GrabSurvivor", p164, p165)
							end
						}
					},
					Callbacks = {
						HitOther = function(p167) -- line: 3038
							p167:Destroy()
						end,
						Ended = function() -- line: 3041
							-- upvalues: u632 (ref), v625 (copy), v624 (copy), __pcallMethod (copy), p164 (copy)
							if u632 then
								return
							end

							u632 = true
							v625:Stop()
							v624:Play()
							__pcallMethod("sv_MissGrab", p164)
							p164.AbilitiesDisabled = false
						end
					}
				})
				u633:Launch()

				return
			end
		end
	},
	Sow = {
		LayoutOrder = 2,
		Name = "Seeker Bulb",
		Icon = "rbxassetid://109787679155717",
		KeybindType = "AltAbility1",
		Cooldown = 12,
		Callback = function(p168, s16: string) -- line: 3072
			-- upvalues: v28 (copy), spawn (copy), Util (copy), Sounds (copy), TweenService (copy), cWait (copy), Debris (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), delay (copy), __cullConstruct (copy), getConstructLimit (copy), __pcallMethod (copy), freezeStamina (copy)
			if v28 then
				local Sow = p168.Config.Sow

				if p168.State.ControllingGolem then
					if p168.State.GolemSpawnLocked then
						return "Cancel"
					end

					p168.AbilitiesDisabled = true

					local GolemTimeFlag = p168.Cache.GolemTimeFlag
					local GolemShockwave = p168.Config.GolemShockwave

					p168.State.ControllingGolem.Cooldowns.Sow = os.clock()
					p168:SetCooldownOf("Sow", GolemShockwave.Cooldown)
					spawn(function() -- line: 3089
						-- upvalues: p168 (copy), Util (copy), Sounds (copy), GolemShockwave (copy), TweenService (copy), cWait (copy), GolemTimeFlag (copy), Debris (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), delay (copy)
						p168:PlayVoiceline("ShockwaveGolem", {
							Priority = 2
						})

						local v836 = p168
						local v837 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v837.Parent = v836.Rig.PrimaryPart
						Sounds:Play(v836.Config.Sounds.ShockwaveWindup, v837)

						local v838 = Util:CreateSpeedMultiplier(p168.Player, GolemShockwave.Lunge, "GolemShockwaveLunge")

						TweenService:Create(v838, TweenInfo.new(GolemShockwave.Windup, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Value = 0.1
						}):Play()

						if cWait(GolemShockwave.Windup, function() -- line: 3095
							-- upvalues: p168 (copy), GolemTimeFlag (copy)
							if p168.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							TweenService:Create(v838, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
								Value = 1
							}):Play()
							Debris:AddItem(v838, 0.2)
							p168.AbilitiesDisabled = false

							return
						end

						TweenService:Create(v838, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							Value = 1
						}):Play()
						Debris:AddItem(v838, 1)
						Hitboxes:CreateHitbox(p168.Player, {
							Time = 0.05,
							Knockback = false,
							HitMultiple = true,
							ExecuteOnKill = false,
							Size = Vector3.new(1, 1, 1) * GolemShockwave.Radius * 2,
							Shape = Enum.PartType.Ball,
							Damage = function(p169) -- line: 3110
								-- upvalues: Util (copy), p168 (copy), TweenService (copy), GolemShockwave (copy)
								local Actor = Util:GetActor(p169)
								local v994 = if not Actor or not Actor.GetPivot then p169:GetPivot() else Actor:GetPivot()
								local Magnitude = (p168:GetPivot().Position - v994.Position).Magnitude
								local Value = TweenService:GetValue(math.clamp(1 - Magnitude / GolemShockwave.Radius, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

								return GolemShockwave.Damage * Value
							end,
							CFrameOffset = CFrame.new(0, -2, 0),
							DeathProfile = {
								KillEffects = {
									Flatten = true
								}
							},
							Connections = {
								Hit = function(p170) -- line: 3126
									-- upvalues: Util (copy), p168 (copy), GolemShockwave (copy), Actors (copy), Ragdolls (copy)
									local Actor = Util:GetActor(p170)
									local Unit = (((if not Actor or not Actor.GetPivot then p170:GetPivot() else Actor:GetPivot())).Position - p168:GetPivot().Position).Unit
									local v1000 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6000000238418579, 0)) * GolemShockwave.KnockbackPower

									if tostring(p170.Parent) == "Survivors" then
										local v1001 = p168

										Actors:IncrementActorStats(v1001.Player, {
											Action = "Hit Survivor with Shockwave",
											RewardType = "EasyKillerAction"
										})
									end

									p170.PrimaryPart.AssemblyLinearVelocity = v1000
									Ragdolls.AddProfile(p170, {
										Velocity = v1000
									})
									Ragdolls.EnableRagdoll(p170, 0.8)
								end
							}
						})

						local v839 = p168
						local v840 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v840.Parent = v839.Rig.PrimaryPart
						Sounds:Play(v839.Config.Sounds.Shockwave, v840)
						delay(GolemShockwave.Endlag, function() -- line: 3148
							-- upvalues: p168 (copy)
							p168.AbilitiesDisabled = false
						end)
					end)

					return "Golem"
				end

				if p168.State.Oblation < 0 then
					p168:SetCooldownOf("Sow", 1)

					return "Cancel"
				end

				p168:PlayVoiceline("Seeker", {
					Priority = 2
				})
				p168.AbilitiesDisabled = true
				spawn(function() -- line: 3164
					-- upvalues: Util (copy), p168 (copy), Sow (copy), cWait (copy), Sounds (copy), __cullConstruct (copy), getConstructLimit (copy), __pcallMethod (copy)
					Util:CreateSpeedMultiplier(p168.Rig, 0.6, "PlacingBuilding", Sow.Windup + Sow.Endlag - 0.1, true)

					local v841 = cWait
					local Windup = Sow.Windup
					local v843 = p168
					local v844 = v841(Windup, function() -- line: 140
						-- upvalues: Util (copy), v843 (copy)
						if Util:IsAlive(v843.Rig) and not v843.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end)
					local v845 = p168
					local v846 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v846.Parent = v845.Rig.PrimaryPart
					Sounds:Play(v845.Config.Sounds.SowWindup, v846)

					if v844 then
						p168.AbilitiesDisabled = false

						return
					end

					__cullConstruct(p168, "GroundBulb", (getConstructLimit(p168, "GroundBulb")))
					__pcallMethod("sv_DecreaseOblation", p168, 0)

					local v847 = p168
					local v848 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v848.Parent = v847.Rig.PrimaryPart
					Sounds:Play(v847.Config.Sounds.Sow, v848)

					local raycastParams = RaycastParams.new()

					raycastParams.FilterType = Enum.RaycastFilterType.Exclude
					raycastParams.FilterDescendantsInstances = { workspace.Players }
					raycastParams.CollisionGroup = "Killers"
					raycastParams.RespectCanCollide = true

					local Pivot = p168:GetPivot()
					local PivotPosition = Pivot.Position
					local LookVector = Pivot.LookVector
					local v853 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * Sow.Range
					local v854 = workspace:Raycast(PivotPosition, v853, raycastParams) or workspace:Raycast(PivotPosition + v853, Vector3.new(-0, -20, -0), raycastParams)
					local v855 = if not v854 then Pivot else CFrame.new(v854.Position, v854.Position + v854.Normal)
					local v856 = __pcallMethod("sv_GetBlockingConstruct", p168, v855.Position)

					if v856 then
						v856:FireAllClients("DenyBuild")
						p168:PCallLocal("DenyBuild", v856.UUID)
						p168:SetCooldownOf("Sow", 0)
						p168.AbilitiesDisabled = false
						__pcallMethod("sv_IncreaseOblation", p168, 0)

						return
					end

					local v857 = __pcallMethod("sv_CreateConstruct", p168, "GroundBulb", {
						CFrame = v855
					})

					local function createHitVFX(cFrame: CFrame) -- line: 3206
						-- upvalues: p168 (copy), Util (copy)
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = cFrame
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end

					v857:AddCallback("OnSurfaceHit", function(p171) -- line: 3214
						-- upvalues: p168 (copy), Util (copy)
						local cFrame = CFrame.new(p171.Position)
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = cFrame
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end, "VFX")
					v857:AddCallback("OnCharacterHit", function(p172) -- line: 3217
						-- upvalues: p168 (copy), Util (copy)
						if tostring(p172.Parent) ~= "Survivors" then
						end

						local Pivot2 = p172:GetPivot()
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = Pivot2
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end, "VFX")

					local v859 = cWait
					local Endlag = Sow.Endlag
					local v861 = p168

					v859(Endlag, function() -- line: 140
						-- upvalues: Util (copy), v861 (copy)
						if Util:IsAlive(v861.Rig) and not v861.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end)
					p168.AbilitiesDisabled = false
				end)

				return "Plant"
			end

			if s16 == "Golem" then
				p168.Animations.GolemShockwave:Play(nil, nil, 1.5)

				local GolemShockwave = p168.Config.GolemShockwave

				freezeStamina("GolemShockwave", GolemShockwave.Windup + 0.9)
				task.delay(GolemShockwave.Windup, function() -- line: 3237
					-- upvalues: Util (copy), GolemShockwave (copy)
					Util:ApplyCameraShake(0.2, GolemShockwave.Endlag)
				end)

				return
			end

			if s16 == "Plant" then
				p168.Animations.Sow:Play()
			end
		end
	},
	Blossom = {
		LayoutOrder = 3,
		Name = "Stigmatize",
		Icon = "rbxassetid://117545955019424",
		KeybindType = "AltAbility2",
		Cooldown = 15,
		Callback = function(p173, s17: string) -- line: 3253
			-- upvalues: v28 (copy), Util (copy), spawn (copy), __playSound (copy), cWait (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), v29 (copy), delay (copy), __pcallMethod (copy), Sounds (copy), __cullConstruct (copy), getConstructLimit (copy)
			local Blossom = p173.Config.Blossom

			if v28 then
				if p173.State.ControllingGolem then
					if p173.State.GolemSpawnLocked then
						return "Cancel"
					end

					p173.AbilitiesDisabled = true

					local GolemTimeFlag = p173.Cache.GolemTimeFlag
					local GolemFissure = p173.Config.GolemFissure

					p173.State.ControllingGolem.Cooldowns.Blossom = os.clock()
					p173:SetCooldownOf("Blossom", GolemFissure.Cooldown)
					local fbmUnearthingNoSelfSlow = true
					p173:PlayVoiceline("StompGolem", {
						Priority = 2
					})
					spawn(function() -- line: 3272
						-- upvalues: __playSound (copy), p173 (copy), cWait (copy), GolemFissure (copy), GolemTimeFlag (copy), spawn (copy), Hitboxes (copy), Actors (copy), Util (copy), Ragdolls (copy), v29 (copy), delay (copy)
						__playSound(p173, "FissureWindup", {
							RollOffMaxDistance = 100
						})

						if cWait(GolemFissure.Windup, function() -- line: 3274
							-- upvalues: p173 (copy), GolemTimeFlag (copy)
							if p173.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							p173.AbilitiesDisabled = false

							return
						end

						local raycastParams = RaycastParams.new()

						raycastParams.FilterType = Enum.RaycastFilterType.Exclude
						raycastParams.FilterDescendantsInstances = { workspace.Players }
						raycastParams.CollisionGroup = "Killers"
						raycastParams.RespectCanCollide = true

						local Model = Instance.new("Model", workspace.Map.Ingame)

						Model.Name = "GolemCracks" .. game.HttpService:GenerateGUID(false)
						p173.Maid:Add(Model)
						game.Debris:AddItem(Model, GolemFissure.CrackLifetime)
						p173:PCallAllClients("ListenForCrackRoots", Model)

						local n28 = 0
						local LookVector = p173:GetPivot().LookVector
						local vector3 = Vector3.new(LookVector.X, 0, LookVector.Z)
						local Position = p173:GetPivot().Position
						local u868 = Position
						local v869 = GolemFissure.GroundProbeHeight or 6
						local v870 = GolemFissure.GroundProbeDepth or 18

						spawn(function() -- line: 3301
							-- upvalues: __playSound (copy), p173 (copy), n28 (ref), GolemFissure (copy), Position (copy), u868 (ref), vector3 (copy), v869 (copy), v870 (copy), raycastParams (copy), Hitboxes (copy), Actors (copy), Util (copy), Ragdolls (copy), v29 (copy), Model (copy)
							local t60 = {}
							local n29 = 0

							__playSound(p173, "FissureStomp", {
								RollOffMaxDistance = 250
							})

							while n28 < GolemFissure.Distance do
								n29 += 1

								local v1012 = ((if not (n28 <= 0) then u868 + vector3 * GolemFissure.StudInterval else Position)) + Vector3.new(0, v869, 0)
								local raycastResult = workspace:Raycast(v1012, Vector3.new(0, -(v869 + v870), 0), raycastParams)

								if not raycastResult then
									return
								end

								__playSound(p173, "FissureExplosion", {
									Position = raycastResult.Position,
									PlaybackSpeed = 0.9 + Random.new():NextNumber() * 0.20000000000000007
								})
								p173:PCallAllClients("OnGroundExplode", raycastResult.Position, raycastResult.Instance)
								Hitboxes:CreateHitbox(p173.Player, {
									Time = 0.04,
									Knockback = false,
									HitMultiple = true,
									ExecuteOnKill = false,
									Size = Vector3.new(1, 1, 1) * GolemFissure.HitboxSize,
									Shape = Enum.PartType.Ball,
									Damage = function(p174) -- line: 3323
										-- upvalues: t60 (copy), p173 (copy), Actors (copy), GolemFissure (copy)
										if t60[p174] then
											return 0
										end

										t60[p174] = true

										if tostring(p174.Parent) == "Survivors" then
											local v1034 = p173

											Actors:IncrementActorStats(v1034.Player, {
												Action = "Hit Survivor with Fissure",
												RewardType = "EasyKillerAction"
											})
										end

										return GolemFissure.Damage
									end,
									CFrame = CFrame.new(raycastResult.Position),
									CastPoint = raycastResult.Position + Vector3.new(0, 0.5, 0),
									Connections = {
										Hit = function(p175) -- line: 3341
											-- upvalues: Util (copy), p173 (copy), GolemFissure (copy), Ragdolls (copy)
											local Actor = Util:GetActor(p175)
											local Unit = (((if not Actor or not Actor.GetPivot then p175:GetPivot() else Actor:GetPivot())).Position - p173:GetPivot().Position).Unit
											local v1038 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6000000238418579, 0)) * GolemFissure.KnockbackPower

											p175.PrimaryPart.AssemblyLinearVelocity = v1038
											Ragdolls.AddProfile(p175, {
												Velocity = v1038
											})
											Ragdolls.EnableRagdoll(p175, 1)
										end
									}
								})

								if u868 then
									local v1014 = u868 - raycastResult.Position
									local Instance3 = raycastResult.Instance

									os.clock()

									local Part = Instance.new("Part")

									Part.CanCollide = false
									Part.Anchored = true
									Part.Transparency = not v29 and 1 or 0.5
									Part.CFrame = CFrame.lookAt(raycastResult.Position + v1014 / 2, raycastResult.Position + v1014)
									Part.Size = Vector3.new(GolemFissure.CrackWidth, GolemFissure.CrackHeight, v1014.Magnitude)
									Part.CollisionGroup = "Killers"
									Part.Name = tostring(n29)
									Part.Color = Instance3.Color
									Part.Material = Instance3.Material
									Part.Parent = Model
								end

								n28 += GolemFissure.StudInterval
								u868 = raycastResult.Position
								task.wait(GolemFissure.TimeInterval)
							end
						end)
						delay(GolemFissure.Endlag, function() -- line: 3428
							-- upvalues: p173 (copy)
							p173.AbilitiesDisabled = false
						end)
					end)

					return "Golem"
				end

				if p173.State.Oblation < 0 then
					p173:SetCooldownOf("Blossom", 1)

					return "Cancel"
				end

				p173:PlayVoiceline("Stigmatize", {
					Priority = 2
				})
				__pcallMethod("sv_DecreaseOblation", p173, 0)
				p173.AbilitiesDisabled = true

				local v649 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v649.Parent = p173.Rig.PrimaryPart
				Sounds:Play(p173.Config.Sounds.Blossom, v649)
				spawn(function() -- line: 3447
					-- upvalues: Util (copy), p173 (copy), Blossom (copy), cWait (copy), __pcallMethod (copy), __cullConstruct (copy), getConstructLimit (copy), Actors (copy), delay (copy)
					Util:CreateSpeedMultiplier(p173.Rig, 0.2, "PlacingBuilding", Blossom.Windup + Blossom.Endlag - 0.1, true)

					local v871 = cWait
					local Windup = Blossom.Windup
					local v873 = p173

					if v871(Windup, function() -- line: 140
						-- upvalues: Util (copy), v873 (copy)
						if Util:IsAlive(v873.Rig) and not v873.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end) then
						p173.AbilitiesDisabled = false

						return
					end

					local raycastParams = RaycastParams.new()

					raycastParams.FilterType = Enum.RaycastFilterType.Exclude
					raycastParams.FilterDescendantsInstances = { workspace.Players }
					raycastParams.CollisionGroup = "Killers"
					raycastParams.RespectCanCollide = true

					local Position = p173:GetPivot().Position
					local raycastResult = workspace:Raycast(p173:GetPivot().Position, Vector3.new(0, -9, 0), raycastParams)
					local v877 = CFrame.new((if not raycastResult then Position + Vector3.new(-0, -20, -0) else raycastResult.Position)) * p173:GetPivot().Rotation
					local v878 = __pcallMethod("sv_GetBlockingConstruct", p173, v877.Position)

					if v878 then
						p173:PCallLocal("DenyBuild", v878.UUID)
						p173:SetCooldownOf("Blossom", 0)
						p173.AbilitiesDisabled = false

						return
					end

					__cullConstruct(p173, "Vine", (getConstructLimit(p173, "Vine")))
					__pcallMethod("sv_CreateConstruct", p173, "Vine", {
						CFrame = v877
					}):AddCallback("OnCharacterHit", function(p176) -- line: 3479
						-- upvalues: p173 (copy), Actors (copy)
						if tostring(p176.Parent) == "Survivors" then
							local v1018 = p173

							Actors:IncrementActorStats(v1018.Player, {
								Action = "Trapped Survivor with Vine",
								RewardType = "RegularKillerAction"
							})
							p173:PlayVoiceline("StigmatizeGrab", {
								Priority = 2
							})
						end
					end, "Reward")
					delay(Blossom.Endlag, function() -- line: 3486
						-- upvalues: p173 (copy)
						p173.AbilitiesDisabled = false
					end)
				end)

				return "Plant"
			end

			if s17 == "Plant" then
				p173.Animations.Stigmatize:Play(0.025, nil, 1.55)
				Util:ToggleSprinting("Blossom", false, Blossom.Windup + Blossom.Endlag)

				return
			end

			if s17 == "Golem" then
				p173.Animations.GolemFissure:Play(nil, nil, 0.8125)

				local GolemFissure = p173.Config.GolemFissure

				task.delay(GolemFissure.Windup, function() -- line: 3502
					-- upvalues: Util (copy), GolemFissure (copy)
					Util:ApplyCameraShake(0.1, GolemFissure.Endlag)
				end)
			end
		end
	},
	Unravel = {
		LayoutOrder = 5,
		Name = "Inflorescence",
		Icon = "rbxassetid://109425766636886",
		KeybindType = "AltAbility4",
		Callback = function(p177, _: string) -- line: 3516
			-- upvalues: v28 (copy), __pcallMethod (copy), Actors (copy), __playSound (copy), sv_Golem (copy)
			local _ = p177.Config.Unravel

			if v28 then
				if p177.State.GolemSpawnLocked then
					return "Cancel"
				end

				if p177.State.ControllingGolem then
					if p177.State.ControllingGolem.Empowered then
						return "Cancel"
					end

					__pcallMethod("sv_ReleaseGolem", p177, p177.State.ControllingGolem)

					return "Release"
				end

				local _, v655 = next(p177.State.Golems)

				if v655 then
					p177:PlayVoiceline("SwapGolem", {
						Priority = 2
					})
					__pcallMethod("sv_ControlGolem", p177, v655, "Control")

					return
				end

				if p177.Config.Oblation.Max > p177.State.Oblation then
					p177:SetCooldownOf("Unravel", 1)

					return "Cancel"
				end

				Actors:IncrementActorStats(p177.Player, {
					Action = "Summoned a Golem",
					RewardType = "RegularKillerAction"
				})

				local Pivot = p177:GetPivot()
				local v657 = p177.Config.Oblation.Max - p177.State.Oblation + 1

				__pcallMethod("sv_DecreaseOblation", p177, p177.Config.Oblation.Max)
				__playSound(p177, "GolemSpawned", {
					Position = Pivot.Position
				})

				local v658 = p177.Config.Golem.BaseLifetime + p177.Config.Golem.LifetimePerOblation * v657
				local v659 = sv_Golem.new(p177, Pivot, v658)
				local UUID = v659.UUID

				v659.Lifetime = v658
				v659.RemainingLifetime = v658
				v659.LifetimeToken = 0
				p177:PCallLocal("CreateGolem", {
					UUID = UUID,
					CFrame = Pivot,
					Lifetime = v658,
					RemainingLifetime = v658
				})
				p177:PCallAllClients("StartRoots")
				p177.Maid:Add(v659)
				v659.Empowered = false
				p177.State.Golems[UUID] = v659
				v659:AddCallback("OnDestroyed", function() -- line: 3565
					-- upvalues: __pcallMethod (copy), p177 (copy), v659 (copy), UUID (copy)
					__pcallMethod("sv_ReleaseGolem", p177, v659)

					if v659.Statue then
						__pcallMethod("sv_DestroyGolemStatue", p177, v659.Statue)
					end

					p177.State.Golems[UUID] = nil
					p177:PCallLocal("DestroyGolem", UUID)
					p177:PCallAllClients("HideAllRoots")
				end, "ServerOnDestroyed")
				__pcallMethod("sv_ControlGolem", p177, v659, "Newborn")

				return
			end
		end
	}
}

function t9.Created(_, p179) -- line: 3592
	-- upvalues: Maid (copy), v28 (copy), Util (copy), Network (copy), RunService (copy), __pcallMethod (copy), Actors (copy), Hitboxes (copy), spawn (copy), v30 (copy), Device (copy), TweenService (copy)
	local Config = p179.Config

	p179.Maid = Maid.new()
	p179.Meta = {}
	p179.Instances = {}
	p179.State = {}
	p179.State.Oblation = Config.Oblation.Start
	p179.State.OblationTickFlag = 0
	p179.State.OblationProgress = 0
	p179.State.KilledSurvivors = 0
	p179.State.Constructs = {}
	p179.State.ConstructCreationIndex = 0
	p179.State.Golems = {}
	p179.State.FlowersGenerated = {}
	p179.NetworkConnections = {}
	p179.ConnectionDictionary = {}
	p179.Rig:SetAttribute("Oblation", p179.State.Oblation)

	if v28 then
		task.spawn(function() -- line: 3616
			-- upvalues: Util (copy), p179 (copy)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabWindup, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShoot, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShootFailed, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShootSuccess, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabWalk, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabThrow, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimSuccess, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimWalk, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimThrow, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateEnter, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateExit, true)
		end)

		function p179.PCallAllClients(_: {[any]: any}, s19: string, ...) -- line: 3635
			-- upvalues: Network (copy), p179 (copy)
			warn("calling function", s19)
			Network:FireAllClientConnection(`{ p179.Player.Name }PCallAllClients`, "REMOTE_EVENT", s19, ...)
		end
		function p179.PCallLocal(_: {[any]: any}, s20: string, ...) -- line: 3640
			-- upvalues: Network (copy), p179 (copy)
			Network:FireClientConnection(p179.Player, `{ p179.Player.Name }PCallLocal`, "REMOTE_EVENT", s20, ...)
		end

		local t63 = {}

		p179.Maid:Add(RunService.Heartbeat:Connect(function(_: number) -- line: 3652
			-- upvalues: t63 (copy), Util (copy), __pcallMethod (copy), p179 (copy), Config (copy)
			for _, child in ipairs(workspace.Players.Survivors:GetChildren()) do
				if not t63[child] and Util:IsAlive(child) and child.Humanoid.Health <= child.Humanoid.MaxHealth / 2 then
					__pcallMethod("sv_AddOblationCharge", p179, Config.Oblation.BuildPerInjured)
					t63[child] = true
					child.AncestryChanged:Once(function() -- line: 3664
						-- upvalues: t63 (copy), child (copy)
						t63[child] = nil
					end)
				end
			end
		end))
		p179.NetworkConnections.EndAzureQTE = {
			`{ p179.Player.Name }EndAzureQTE`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }EndAzureQTE`, "REMOTE_EVENT", function(p180, p181, b13: boolean) -- line: 3673
			-- upvalues: Util (copy), p179 (copy), Actors (copy)
			if not Util:IsAlive(p180 and p180.Character) and p180.Character.Parent.Name == "Survivors" then
				return
			end

			local v889 = nil

			for _, v in pairs(p179.State.Constructs) do
				if p181 == v.Root then
					v889 = v

					break
				end
			end

			if not v889 or p180 ~= v889.WorkedOnBy then
				return
			end

			if Util:GetActor(p180) and b13 then
				Actors:IncrementActorStats(p180, {
					Action = "Disarmed an Azure trap",
					Money = 5,
					EXP = 5,
					RewardType = nil
				})
			end

			v889:GiveCharacterAtropa(p180.Character, p179.Config.AtropaOnDefuse)
			v889:EndQTE(b13)
		end)
		p179.NetworkConnections.UpdateMouse = {
			`{ p179.Player.Name }AzureUpdateMouse`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureUpdateMouse`, "UREMOTE_EVENT", function(p182, vector3: Vector3) -- line: 3705
			-- upvalues: p179 (copy)
			if p182 ~= p179.Player then
				p182:Kick()

				return
			end

			if vector3.X ~= vector3.X or vector3.Y ~= vector3.Y or vector3.Z ~= vector3.Z then
				p182:Kick()
			end

			if vector3.Magnitude <= 0.001 or math.isinf(vector3.Magnitude) then
				vector3 = Vector3.new(0, 0, 1)
			end

			p179.State.MousePosition = vector3
			p179.State.LastMouseUpdate = os.clock()
		end)
		p179.NetworkConnections.Grab = {
			`{ p179.Player.Name }AzureRequestGrab`,
			"REMOTE_FUNCTION"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureRequestGrab`, "REMOTE_FUNCTION", function(p183, p184) -- line: 3718
			-- upvalues: p179 (copy), Hitboxes (copy), spawn (copy), __pcallMethod (copy)
			if p183 ~= p179.Player then
				return false
			end

			if not p179.State.HomingActive then
				return false
			end

			if not Hitboxes:LineOfSight(p179.Rig, p184) then
				return false
			end

			p179.AbilitiesDisabled = true
			p179.DisabledAbilities = {}
			spawn(function() -- line: 3734
				-- upvalues: p179 (copy), __pcallMethod (copy), p184 (copy)
				p179.State.HomingActive = false
				__pcallMethod("sv_GrabSurvivor", p179, p184)
			end)

			return true
		end)
		p179.State.RootDistances = {
			[1] = {
				Distance = 0,
				Origin = nil
			},
			[2] = {
				Distance = 3.3333333333333335,
				Origin = nil
			},
			[3] = {
				Distance = 6.666666666666667,
				Origin = nil
			}
		}

		local vector3 = Vector3.new(0, 0, 0)

		p179.Maid:Add(RunService.Heartbeat:Connect(function() -- line: 3759
			-- upvalues: p179 (copy), vector3 (ref)
			local t64 = {}
			local v897 = p179.Rig.PrimaryPart.Position + Vector3.new(0, -p179.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
			local Magnitude = (v897 - vector3).Magnitude

			if Magnitude <= 0.001 then
				return
			end

			for _, v in pairs(p179.State.RootDistances) do
				if v.Origin == nil then
					v.Origin = v897
				end

				local v901 = v.Distance + Magnitude

				if v901 >= 10 then
					t64[#t64 + 1] = {
						v.Origin,
						v897
					}
					v901 %= 10
					v.Origin = v897
				end

				v.Distance = v901
			end

			vector3 = v897

			local _, v903 = next(p179.State.Golems)

			if v903 == nil then
				return
			end

			local v904 = p179.State.ControllingGolem ~= nil

			for _, v in pairs(t64) do
				local v907 = v[1] - v[2]
				local v908 = if not (v907.Magnitude <= 0.001) then v907.Unit else Vector3.new(0, 0, 1)
				local v909 = CFrame.new(v[2], v[2] + v908) * CFrame.new((math.random() - 0.5) / 0.5 * 5 / 4, 0, -5)

				p179:PCallAllClients("GREP", v909, Vector3.new(5, 0, 10), not v904)
			end
		end))

		return
	end

	local v666 = p179.Player == v30
	local u667 = nil

	p179.NetworkConnections.PCallAllClients = {
		`{ p179.Player.Name }PCallAllClients`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }PCallAllClients`, "REMOTE_EVENT", function(p185, ...) -- line: 3814
		-- upvalues: __pcallMethod (copy), p179 (copy)
		__pcallMethod("cl_" .. p185, p179, ...)
	end)
	p179.NetworkConnections.BeginQTE = {
		`{ p179.Player.Name }AzureBeginQTE`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureBeginQTE`, "REMOTE_EVENT", function(p186) -- line: 3819
		-- upvalues: p179 (copy), u667 (ref), Network (copy)
		warn("client received message to begin qte")

		local Behavior = require(p179.Config.Instances.ClientQTEModules.Behavior)
		local UI = require(p179.Config.Instances.ClientQTEModules.UI)

		u667 = Behavior.new(UI, p186)
		u667:AddCallback("OnDestroyed", function(b14: boolean) -- line: 3827
			-- upvalues: u667 (ref), Network (copy), p179 (copy), p186 (copy)
			warn("client ondestroyed callback called")
			u667 = nil
			Network:FireServerConnection(`{ p179.Player.Name }EndAzureQTE`, "REMOTE_EVENT", p186, b14)
		end, "FireServer")
	end)
	p179.NetworkConnections.ServerForceEndQTE = {
		`{ p179.Player.Name }AzureForceQTEStop`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureForceQTEStop`, "REMOTE_EVENT", function(p187) -- line: 3836
		-- upvalues: u667 (ref)
		warn("client received message to end qte")

		if u667 and p187 == u667.WorkingOn then
			warn("client destroying qte object from server request")
			u667:Destroy()
		end
	end)
	p179.NetworkConnections.awdangit = {
		`{ p179.Player.Name }AzureQTEWarning`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureQTEWarning`, "REMOTE_EVENT", function(s21: string) -- line: 3845
		-- upvalues: Util (copy)
		Util:CreateWarning("son", s21)
	end)

	if v666 then
		p179.State.ActiveSeekers = {}
		p179.State.ConstructCounts = {
			GroundBulb = 0,
			Vine = 0
		}
		p179.NetworkConnections.PCallLocal = {
			`{ p179.Player.Name }PCallLocal`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }PCallLocal`, "REMOTE_EVENT", function(p188, ...) -- line: 3853
			-- upvalues: __pcallMethod (copy), p179 (copy)
			__pcallMethod("lcl_" .. p188, p179, ...)
		end)
		p179.NetworkConnections.GetHover = {
			`{ p179.Player.Name }AzureGetHover`,
			"REMOTE_FUNCTION"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureGetHover`, "REMOTE_FUNCTION", function() -- line: 3858
			-- upvalues: p179 (copy)
			if p179.State.SelectedGolem then
				return {
					p179.State.SelectedGolem,
					"Golem"
				}
			end

			if p179.State.SelectedSeeker then
				return {
					p179.State.SelectedSeeker,
					"Seeker"
				}
			end

			return nil
		end)

		local v668 = v30:GetAttribute("Device") or "PC"
		local CurrentCamera = workspace.CurrentCamera
		local Mouse = v30:GetMouse()
		local clone = p179.Config.Instances.OhMyGodBruh:Clone()

		clone.Parent = v30.PlayerGui.TemporaryUI
		p179.Maid:Add(clone)

		if Device:GetPlayerDevice() == "Mobile" then
			clone.Position = UDim2.fromScale(0.9, 0.075)
		end

		p179.Cache.OblationAbilityLocks = p179.Cache.OblationAbilityLocks or {}

		local function setOblationLock(s22: string, b15: boolean) -- line: 3881
			-- upvalues: p179 (copy), Util (copy)
			if b15 == p179.Cache.OblationAbilityLocks[s22] then
				return
			end

			p179.Cache.OblationAbilityLocks[s22] = b15
			Util:ToggleLockForAbilityIcon(s22, "Oblation", b15)
		end

		local n31 = -1
		local NumberValue = Instance.new("NumberValue")

		NumberValue.Value = 0
		p179.ConnectionDictionary.LocalTick = RunService.Heartbeat:Connect(function(dt: number) -- line: 3893
			-- upvalues: p179 (copy), n31 (ref), TweenService (copy), clone (copy), NumberValue (copy), CurrentCamera (copy), v668 (copy), Mouse (copy), __pcallMethod (copy), Util (copy)
			local v920 = 1 - 0.95 ^ (dt * 60)
			local v921 = p179.Rig:GetAttribute("Oblation") or 0
			local Start = p179.Config.Oblation.Start
			local Max = p179.Config.Oblation.Max
			local v924 = math.clamp((v921 - Start) / (Max - Start), 0, 1)

			if v921 ~= n31 then
				TweenService:Create(clone.Fill, TweenInfo.new(0.3), {
					Size = UDim2.fromScale(1.5, v924 * 0.9 + 0.35)
				}):Play()
				n31 = v921
			end

			if math.abs(v924 - 1) <= 0.001 then
				NumberValue.Value = math.lerp(NumberValue.Value, 90, v920)
			elseif math.abs(v924) <= 0.001 then
				NumberValue.Value = math.lerp(NumberValue.Value, 0, v920)
			end

			local Spawn = clone.Spawn

			Spawn.Rotation = Spawn.Rotation + NumberValue.Value * dt

			local Spawn2 = clone.Spawn

			Spawn2.Rotation = Spawn2.Rotation % 360

			if p179.State.ControllingGolem then
				p179.State.LastCameraCFrame = CurrentCamera.CFrame
				p179.State.LastCameraFocus = CurrentCamera.Focus
			end

			local v927 = if v668 ~= "PC" then Ray.new(CurrentCamera.CFrame.Position, CurrentCamera.CFrame.LookVector) else CurrentCamera:ScreenPointToRay(Mouse.X, Mouse.Y)
			local ray = Ray.new(v927.Origin, v927.Direction.Unit * 450)
			local raycastParams = RaycastParams.new()

			raycastParams.CollisionGroup = "Killers"
			raycastParams.FilterDescendantsInstances = {}
			raycastParams.FilterType = Enum.RaycastFilterType.Include

			if not p179.State.ControllingGolem then
				for _, v in pairs(p179.State.ActiveSeekers) do
					if v.HoverHitbox and v.HoverHitbox:GetAttribute("UUID") and v.Selectable then
						raycastParams:AddToFilter(v.HoverHitbox)
					end
				end

				local v932 = workspace:Spherecast(ray.Origin, 7, ray.Direction, raycastParams)

				if v932 and v932.Instance then
					local UUID = v932.Instance:GetAttribute("UUID")

					p179.State.SelectedSeeker = UUID
					p179.State.SelectedGolem = nil
				else
					p179.State.SelectedSeeker = nil
					p179.State.SelectedGolem = nil
				end
			else
				p179.State.SelectedSeeker = nil
				p179.State.SelectedGolem = nil
			end

			for k, _ in pairs(p179.State.ActiveSeekers) do
				__pcallMethod("cl_ConstructEvent", p179, {
					Type = "Seeker",
					UUID = k
				}, "UpdateSelectionStatus", k == p179.State.SelectedSeeker)
			end

			for _, v in pairs(p179.State.Golems) do
				local Highlight = v.Highlight
				local Statue = v.Statue

				if Highlight and Statue then
					__pcallMethod("lcl_ToggleStatueHighlight", p179, Highlight, false)
				end
			end

			local v940 = p179.State.ControllingGolem ~= nil
			local v941 = next(p179.State.Golems) ~= nil

			p179.Behavior.Abilities.Unravel.Name = if not v940 then if not v941 then not p179.State.SelectedSeeker and "Inflorescence" or "Create" else "Control" else "Burrowing"

			local v942 = not v940 and (not v941 and v921 < 15)

			if v942 == p179.Cache.OblationAbilityLocks.Unravel then
				return
			end

			p179.Cache.OblationAbilityLocks.Unravel = v942
			Util:ToggleLockForAbilityIcon("Unravel", "Oblation", v942)
		end)
		Network:SetConnection("SetTrackingMousePosition", "REMOTE_EVENT", function(vector3: Vector3) -- line: 3980
			-- upvalues: p179 (copy), spawn (copy), __pcallMethod (copy), RunService (copy), Network (copy), Util (copy), v30 (copy), TweenService (copy)
			p179.State.TrackingMousePosition = not vector3 or false

			if not vector3 then
				spawn(function() -- line: 3984
					-- upvalues: __pcallMethod (copy), p179 (copy)
					__pcallMethod("lcl_StartMouseTracking", p179)
				end)
				RunService:BindToRenderStep("MouseTracking", 1, function() -- line: 3988
					-- upvalues: p179 (copy), Network (copy)
					local CurrentCameraCFrame = workspace.CurrentCamera.CFrame
					local Unit = (CurrentCameraCFrame.LookVector - CurrentCameraCFrame.RightVector * 0.1 + CurrentCameraCFrame.UpVector * 0.2).Unit

					p179.State.MousePosition = Unit
					Network:FireServerConnection(`{ p179.Player.Name }AzureUpdateMouse`, "UREMOTE_EVENT", Unit)
				end)

				local v944 = Util:CreateFOVMultiplier(v30, 1, "AzureAiming")

				TweenService:Create(v944, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Value = 1.2
				}):Play()

				return
			end

			local v945 = Util:CreateFOVMultiplier(v30, 1.2, "AzureAiming", 0.7)

			TweenService:Create(v945, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 1
			}):Play()
			p179.State.MousePosition = vector3
			RunService:UnbindFromRenderStep("MouseTracking")
		end)
	end
end
function t9.Destroyed(_, p190) -- line: 4018
	-- upvalues: v27 (copy), __pcallMethod (copy), v28 (copy), v29 (copy), Network (copy)
	warn("actorInfo destroyed called", debug.traceback())

	if p190.Destroyed then
		warn("nononono")

		return
	end

	p190.Destroyed = true

	if v27 then
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p190, false)
		__pcallMethod("lcl_SetGrabAbilityLocks", p190, false)
		__pcallMethod("lcl_SetGrabStaminaRegenReduction", p190, false)
		__pcallMethod("lcl_ClearRemoveAllFlowers", p190)
	end

	warn("Destroying maid......")
	p190.Maid:Destroy()

	local v677 = `{ not v28 and "CLIENT" or "SERVER" } | Destroyed Maid!`

	if v29 then
		warn(`[Azure]: { v677 }`)
	end

	for v678, v679 in p190.ConnectionDictionary do
		local v680 = `{ not v28 and "CLIENT" or "SERVER" } | Disconnected connection: { v679 }`

		if v29 then
			warn(`[Azure]: { v680 }`)
		end

		v679:Disconnect()
		p190.NetworkConnections[v678] = nil
	end

	for v681, v682 in p190.NetworkConnections do
		local v683 = `{ not v28 and "CLIENT" or "SERVER" } | Disconnected network connection: { v682[2] }/{ v682[1] }`

		if v29 then
			warn(`[Azure]: { v683 }`)
		end

		Network:RemoveConnection(v682[1], v682[2])
		p190.NetworkConnections[v681] = nil
	end

	for _, v685 in p190.Instances do
		if typeof(v685) == "table" then
			for _, v687 in v685 do
				if v687 and v687.Parent then
					local v688 = `{ not v28 and "CLIENT" or "SERVER" } | Removed instance reference: { v687 }`

					if v29 then
						warn(`[Azure]: { v688 }`)
					end

					v687:Destroy()
				end
			end
		else
			v685:Destroy()
		end
	end

	warn("actorInfo destroyed finished", debug.traceback())
end
function t9.OnIntroduction(_, p192, _, p194) -- line: 4070
	-- upvalues: Lighting (copy), Players (copy), Util (copy), spawn (copy), TweenService (copy)
	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 3)
	local CurrentCamera = workspace.CurrentCamera

	local function __initialize() -- line: 4073
		-- upvalues: Lighting (copy), p192 (copy), Players (copy), Util (copy), p194 (copy), CurrentCamera (copy)
		Lighting:SetCustomLighting(p192.Config.Instances.VictoryLighting)
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true)
		Util:PlayDummyCutsceneAnimations(p192, p194, "Introduction")

		if not CurrentCamera then
			return
		end

		CurrentCamera.FieldOfView = 18
	end

	workspace.Misc:WaitForChild(p192.Player.Name .. "CameraRig", 3)

	local clone = p192.Config.Instances.Spawn:Clone()

	clone.PrimaryPart.Anchored = true
	clone:SetPrimaryPartCFrame(KillerCutsceneBackground.PrimaryPart.CFrame)
	clone.Parent = KillerCutsceneBackground
	game.Debris:AddItem(clone, 15)

	local v697 = Util:LoadAnimationFromID(clone, p192.Config.Animations.Introduction.SpawnRig, true)

	v697:Play(0)

	local timestamp = tick()

	v697.TimePosition = tick() - timestamp
	spawn(__initialize)
	task.delay(p194, function() -- line: 4098
		-- upvalues: Players (copy), Lighting (copy)
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil)
		Lighting:SetAsCurrentLighting()
	end)
	task.wait(1.2666666666666666)

	local MassInfectionShockwaveVignette = p192.Config.Instances.MassInfectionShockwaveVignette
	local v700 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

	v700.Name = "AZUREQUICKSHINE"
	v700.Parent = p192.Player.PlayerGui

	local ImageLabel = v700:FindFirstChildOfClass("ImageLabel")

	if MassInfectionShockwaveVignette then
		ImageLabel.ImageTransparency = 1
		TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play()
		task.delay(0.2, function() -- line: 4117
			-- upvalues: TweenService (copy), ImageLabel (copy)
			TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play()
		end)
		task.delay(1, function() -- line: 4124
			-- upvalues: v700 (copy)
			v700:Destroy()
		end)
	end

	task.wait(1.5333333333333334)

	local MassInfectionShockwaveVignette2 = p192.Config.Instances.MassInfectionShockwaveVignette
	local v703 = MassInfectionShockwaveVignette2 and MassInfectionShockwaveVignette2:Clone()

	v703.Name = "AZUREQUICKSHINE"
	v703.Parent = p192.Player.PlayerGui

	local ImageLabel2 = v703:FindFirstChildOfClass("ImageLabel")

	if MassInfectionShockwaveVignette2 then
		ImageLabel2.ImageTransparency = 1
		TweenService:Create(ImageLabel2, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play()
		task.delay(0.2, function() -- line: 4144
			-- upvalues: TweenService (copy), ImageLabel2 (copy)
			TweenService:Create(ImageLabel2, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play()
		end)
		task.delay(1, function() -- line: 4151
			-- upvalues: v703 (copy)
			v703:Destroy()
		end)
	end
end
function t9.OnVictory(_: {[any]: any}, p195, p196, p197, p198) -- line: 4158
	-- upvalues: Players (copy), Lighting (copy), Util (copy), TweenService (copy), v30 (copy)
	if p195 == "Start" then
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true)

		local CurrentCamera = workspace.CurrentCamera

		CurrentCamera.FieldOfView = 40
		Lighting:SetCustomLighting(p196.Config.Instances.VictoryLighting)
		task.spawn(function() -- line: 4167
			-- upvalues: p196 (copy), p197 (copy), Util (copy), TweenService (copy), CurrentCamera (copy), p198 (copy)
			local timestamp = tick()
			local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5)
			local clone = p196.Config.Instances.GhostKnife:Clone()

			clone.Parent = p197.PrimaryPart
			clone.GhostWeld.Part0 = p197["Right Arm"]
			game.Debris:AddItem(clone, 15)

			local clone6 = p196.Config.Instances.Golem:Clone()

			p196.Config.Instances.AnimController:Clone().Parent = clone6
			clone6.PrimaryPart.Anchored = true
			clone6:SetPrimaryPartCFrame(KillerCutsceneBackground.PrimaryPart.CFrame)
			clone6.Parent = KillerCutsceneBackground
			clone6:PivotTo(clone6:GetPrimaryPartCFrame() * CFrame.new(0, -3, 0) * CFrame.Angles(0, 0, 0))
			game.Debris:AddItem(clone6, 15)

			local v950 = Util:LoadAnimationFromID(clone6, "rbxassetid://106484303976581", true)

			v950:Play(0)
			v950.TimePosition = tick() - timestamp
			TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				FieldOfView = 55
			}):Play()
			task.wait(4.25)

			local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)

			ColorCorrectionEffect.Name = "AzureStabCC"
			ColorCorrectionEffect.Contrast = 0
			ColorCorrectionEffect.Brightness = 0
			ColorCorrectionEffect.Saturation = 0
			ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
			TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				Brightness = 0,
				Contrast = 1,
				Saturation = 4,
				TintColor = Color3.new(0.72549, 0, 0.92549)
			}):Play()
			game.Debris:AddItem(ColorCorrectionEffect, p198)
			TweenService:Create(CurrentCamera, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				FieldOfView = 65
			}):Play()
			task.wait(2.5833333333333335)

			local ColorCorrectionEffect2 = Instance.new("ColorCorrectionEffect", game.Lighting)

			ColorCorrectionEffect2.Name = "AzureStabCC2"
			ColorCorrectionEffect2.Contrast = 0
			ColorCorrectionEffect2.Brightness = 0
			ColorCorrectionEffect2.TintColor = Color3.new(1, 1, 1)
			game.Debris:AddItem(ColorCorrectionEffect2, p198)
			TweenService:Create(ColorCorrectionEffect2, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Brightness = -2,
				Contrast = 1,
				Saturation = 3,
				TintColor = Color3.new(0, 0, 0)
			}):Play()
		end)

		return
	end

	if p195 == "End" then
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil)
		Lighting:SetAsCurrentLighting()

		local AzureStabCC = v30.PlayerGui:FindFirstChild("AzureStabCC")

		if AzureStabCC then
			AzureStabCC:Destroy()
		end

		local AzureStabCC2 = v30.PlayerGui:FindFirstChild("AzureStabCC2")

		if AzureStabCC2 then
			AzureStabCC2:Destroy()
		end
	end
end
function t9.OnInflictedDamage(p199, _, n32: number) -- line: 4246
	-- upvalues: __pcallMethod (copy)
	__pcallMethod("sv_AddOblationProgress", p199, n32 * p199.Config.Oblation.BuildPerDamage)
end
function t9.OnKill(p201, p202, _: number) -- line: 4250
	if p202.Parent == workspace.Players.Survivors then
		local State = p201.State

		State.KilledSurvivors = State.KilledSurvivors + 1
	end
end
function t9.OnExecution(_,actor,victim)
 return require(script.ExecutionCompatibility).Run(actor,victim)
end;


return t9

