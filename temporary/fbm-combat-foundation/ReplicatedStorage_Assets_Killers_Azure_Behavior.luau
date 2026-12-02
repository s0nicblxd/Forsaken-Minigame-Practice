




local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local TweenService = game:GetService("TweenService");
local Players = game:GetService("Players");
local Debris = game:GetService("Debris");
game:GetService("Lighting");
game:GetService("UserInputService");
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local Actors = require(ReplicatedStorage.Modules.Actors);
local Ragdolls = require(ReplicatedStorage.Modules.Ragdolls);
local Lighting = require(ReplicatedStorage.Modules.Schematics.Lighting);
local Util = require(ReplicatedStorage.Modules.Util);
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting);
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes);
local Maid = require(ReplicatedStorage.Modules.Misc.Maid);
local Statuses = require(ReplicatedStorage.Modules.Statuses);
local Network = require(ReplicatedStorage.Modules.Network);
require(ReplicatedStorage.Modules.AchievementUtil);
local Device = require(ReplicatedStorage.Modules.Device);
local Projectiles = require(ReplicatedStorage.Modules.Projectiles);
local sv_AzureConstruct = require(script.sv_AzureConstruct);
local sv_Golem = require(script.sv_Golem);
local resolveAzureGrabConfig = require(script.GrabConfigDefaults);
local AnimationSupport = require(script.OptionalAnimations);
local spawn = task.spawn;
local delay = task.delay;
local u1 = RunService:IsClient();
local u2 = RunService:IsServer();
local u3 = RunService:IsStudio();
TweenInfo.new(1);
Random.new();
TweenInfo.new(0.2);
local u4;

if u1 then
	u4 = Players.LocalPlayer;
else
	u4 = u1;
end;

local u5 = {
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
};

local function changeProp(p6, p7, p8)
	if p8 ~= p6[p7] then
		p6[p7] = p8;
	end;
end;

local function reconcile(p9, p10)
	for i, v in pairs(p10) do
		if p9[i] == nil then
			p9[i] = v;
		end;
	end;

	return p9;
end;

local function cWait(p11, p12, ...)

	local v13 = os.clock();

	while os.clock() - v13 < p11 do
		if p12(...) then
			return true;
		end;

		RunService.PostSimulation:Wait();
	end;

	return p12(...) and true or false;
end;

local function checkForPathInDict(p14, p15)
	local v16 = string.split(p15, "/");

	for i = 1, #v16 do
		if not p14[v16[i]] then
			return false;
		end;

		p14 = p14[v16[i]];
	end;

	return true;
end;

local function flattenVector(p17)
	return Vector3.new(p17.X, 0, p17.Z);
end;

local function sv_reward(p18, p19, p20)

	Actors:IncrementActorStats(p18.Player, {
		Action = p20,
		RewardType = p19 .. "KillerAction"
	});
end;

local function flRandom(p21, p22)
	return p21 + Random.new():NextNumber() * (p22 - p21);
end;

local function __displayWarn(p23)
end;

local function __getStunValidator(u24)

	return function()

		return (not Util:IsAlive(u24.Rig) or u24.Rig:GetAttribute("Stunned")) and true or false;
	end;
end;

local u25 = {};

local function freezeStamina(u26, p27)

	local u28 = os.clock();
	u25[u26] = u28;
	Sprinting:SetStaminaFrozen(u26, true);
	task.delay(p27, function()

		if u25[u26] ~= u28 then
			return;
		end;

		u25[u26] = nil;
		Sprinting:SetStaminaFrozen(u26, false);
	end);
end;

local function beamProjectile(p29, p30, p31, p32)
	local v33 = p32 ^ 2;
	local v34 = p30 * p32;
	local v35 = 0.5 * p29 * v33 + v34 + p31;
	local v36 = v35 - (p29 * v33 + v34) / 3;
	local v37 = (0.125 * p29 * v33 + 0.5 * v34 + p31 - 0.125 * (p31 + v35)) / 0.375 - v36;
	local magnitude = (v37 - p31).magnitude;
	local magnitude2 = (v36 - v35).magnitude;
	local unit = (p31 - v35).unit;
	local unit2 = (v37 - p31).unit;
	local unit3 = unit2:Cross(unit).unit;
	local unit4 = (v36 - v35).unit;
	local unit5 = unit4:Cross(unit).unit;
	local unit6 = unit3:Cross(unit2).unit;
	local v38 = CFrame.new(p31.x, p31.y, p31.z, unit2.x, unit3.x, unit6.x, unit2.y, unit3.y, unit6.y, unit2.z, unit3.z, unit6.z);
	local v39 = CFrame.new(v35.x, v35.y, v35.z, unit4.x, unit5.x, unit6.x, unit4.y, unit5.y, unit6.y, unit4.z, unit5.z, unit6.z);

	return magnitude, -magnitude2, v38, v39;
end;

local function getTrajectoryPoints(p40, p41, p42, p43)

	local v44 = p42;
	local v45 = {};

	for i = 0.05, 5, 0.05 do
		local v46 = p40 * 0.5 * i ^ 2 + p41 * i + p42;
		local v47 = vector.create(v46.x, v46.y, v46.z);
		local v48 = v47 - v44;
		local v49 = workspace:Raycast(v44, v48, p43);

		if v49 then
			local v50 = i - 0.05 + (v49.Position - v44).Magnitude / v48.Magnitude * 0.05;
			table.insert(v45, v49.Position);

			return v45, beamProjectile(p40, p41, p42, v50);
		end;

		table.insert(v45, v47);
		v44 = v47;
	end;

	return v45, beamProjectile(p40, p41, p42, 5);
end;

local clientDrawnConstructs = {};

local function __pcallMethod(u51, u52, ...)
	local success, result = pcall(function(...)

		if u52.Behavior[u51] then
			return u52.Behavior[u51](u52.Behavior, u52, ...);
		end;
	end, ...);

	if success then
		return result;
	end;

	warn((`[Azure]: Failed to call .{u51}() due to: {result}, {debug.traceback()}`));
end;

local function __playSound(p53, p54, p55)

	local v56 = Util:CopyTable(p55 or {
		Volume = 0.35,
		PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
	});

	if not (p55 and (p55.Parent or p55.Position)) then
		v56.Parent = p53.Rig.PrimaryPart;
	end;

	return Sounds:Play(p53.Config.Sounds[p54], v56);
end;

local u57 = {
	GroundBulb = 3,
	Vine = 3
};

local function getConstructLimit(p58, p59)

	local v60 = p58.Config.ConstructLimits or (p58.Config.MaxConstructs or p58.Config.TrapLimits);

	if v60 then
		v60 = v60[p59];
	end;

	if typeof(v60) == "number" then
		return v60;
	end;

	local v61 = p58.Config.ConstructConfigs and p58.Config.ConstructConfigs[p59];

	if v61 then
		v61 = v61.Limit or (v61.MaxAmount or v61.MaxCount);
	end;

	return typeof(v61) ~= "number" and (u57[p59] or 3) or v61;
end;

local function __cullConstruct(p62, p63, p64)
	local v65 = {};

	for _, v in pairs(p62.State.Constructs) do
		if p63 == v.Type then
			table.insert(v65, v);
		end;
	end;

	if p64 <= #v65 then
		table.sort(v65, function(p66, p67)
			return (p66.CreationIndex or 0) < (p67.CreationIndex or 0);
		end);
		v65[1]:Destroy();
	end;

	table.clear(v65);
end;

local function hasActiveGolem(p68)
	local v69 = p68.State and p68.State.Golems and next(p68.State.Golems) ~= nil;

	return v69;
end;

local u77 = {
	getTentacles = function(p70, p71)
		return p71.Rig:FindFirstChild("AZURETENTACLESRIG"):FindFirstChild("Tentacles");
	end,

	getGrabbingTentacle = function(p72, p73, p74)
		return p74:FindFirstChild("Top.R");
	end,

	OnStunnedAbsolute = function(p75, p76)

		if p76 and (p76.State and p76.State.ControllingGolem) then
			Statuses:ApplyStatus(p76.Rig, "Slowness", {
				Level = 2,
				Duration = 2.5,
				AppliedFrom = "Azure"
			});
			Statuses:ApplyStatus(p76.Rig, "Helpless", {
				Level = 1,
				Duration = 2.5,
				AppliedFrom = "Azure"
			});
		end;
	end
};

if u2 then
	function u77.sv_IsNearPlantSpawn(_, actor, position)
		local radius = actor.Config.PlantSpawnExclusionRadius or 20

		for _, part in workspace:GetDescendants() do
			if not part:IsA("BasePart") then continue end
			local isSpawn = part:IsA("SpawnLocation")
			local ancestor = part.Parent
			while not isSpawn and ancestor and ancestor ~= workspace do
				isSpawn = ancestor.Name == "SpawnPoints" or ancestor.Name == "BotSpawns"
				ancestor = ancestor.Parent
			end
			if isSpawn and (part.Position - position).Magnitude <= radius then
				return true
			end
		end
		return false
	end;

	function u77.sv_GetBlockingConstruct(p78, p79, p80)
		local PlacementRadius = p79.Config.PlacementRadius;
		local PlacementYFactor = p79.Config.PlacementYFactor;

		for _, v in pairs(p79.State.Constructs) do
			local v81 = v.Root and v.Root.Position;

			if v81 and ((v81 - p80) * Vector3.new(1, PlacementYFactor, 1)).Magnitude <= PlacementRadius then
				return v;
			end;
		end;

		return nil;
	end;

	function u77.sv_AddOblationProgress(p82, p83, p84)

		if p83.State and (p83.State.Golems and next(p83.State.Golems) ~= nil) then
			return;
		end;

		local v85 = math.max(0, tonumber(p84) or 0);
		local v86 = p83.State.OblationProgress + v85;
		local v87 = math.floor(v86 / 100);

		if p83.State.Oblation >= p83.Config.Oblation.Max and v87 > 0 then
			p83.State.OblationProgress = 99;

			return;
		end;

		if v87 > 0 then
			__pcallMethod("sv_IncreaseOblation", p83, v87);
		end;

		p83.State.OblationProgress = v86 % 100;
	end;

	function u77.sv_IncreaseOblation(p88, p89, p90)
		if p89.State and (p89.State.Golems and next(p89.State.Golems) ~= nil) then
			return;
		end;

		p89.State.Oblation = math.clamp(p89.State.Oblation + (p90 or 1), 0, p89.Config.Oblation.Max);
		p89.Rig:SetAttribute("Oblation", p89.State.Oblation);
	end;

	function u77.sv_DecreaseOblation(p91, p92, p93)
		p92.State.Oblation = math.clamp(p92.State.Oblation - (p93 or 1), 0, p92.Config.Oblation.Max);
		p92.Rig:SetAttribute("Oblation", p92.State.Oblation);
	end;

	function u77.sv_CreateConstruct(p94, u95, p96, p97)

		local v98 = Util:CopyTable(p97 or {});
		v98.Meta = Util:CopyTable(u95.Config.ConstructConfigs[p96]);
		local u99 = sv_AzureConstruct.new(p96, u95, v98);
		u95.State.ConstructCreationIndex = (u95.State.ConstructCreationIndex or 0) + 1;
		u99.CreationIndex = u95.State.ConstructCreationIndex;
		local UUID = u99.UUID;
		local u100 = Util:CopyTable(p97 or {});
		u100.UUID = u99.UUID;
		u100.Type = p96;
		u100.Root = u99.Root;
		u95:PCallAllClients("CreateConstruct", u100);
		u99:AddCallback("PostNetwork", function(p101, ...)

			u95:PCallAllClients("ConstructEvent", u100, p101, ...);
		end, "FireAllClients");
		u95.State.Constructs[UUID] = u99;
		u99:AddCallback("OnDestroyed", function()

			u95:PCallAllClients("DestroyConstruct", u100);
			u95.State.Constructs[UUID] = nil;
		end, "RemoveFromActor");
		u99.Prompt.Triggered:Connect(function(u102)

			local Character = u102.Character;
			local v103 = not Util:IsAlive(Character) and "You\'re dead." or ((tostring(Character.Parent) ~= "Survivors" and not workspace:GetAttribute("FriendlyFire")) and "You\'re no survivor." or (Character:GetAttribute("AzureQTEActive") and "You\'re busy." or (vector.magnitude(Character.PrimaryPart.Position - u99.Root.Position) > 10 and "Move closer." or (u99.QTEActive and "Someone\'s already working on this." or ((Character.PrimaryPart.Anchored or checkForPathInDict(u99 or {}, "newConstruct/Callbacks/ServerQTEEnd/QTEEndedServer")) and "You can\'t do that right now." or (not u99.QTEEnabled and "It\'s angry." or (not u99:HasLOS(Character) and "You can\'t see it." or nil)))))));

			if v103 then
				Network:FireClientConnection(u102, `{u95.Player.Name}AzureQTEWarning`, "REMOTE_EVENT", v103);

				return;
			end;

			u99.QTETokenIndex = (u99.QTETokenIndex or 0) + 1;
			local QTETokenIndex = u99.QTETokenIndex;
			local u104 = Character:FindFirstChildOfClass("Humanoid");
			local u105 = Maid.new();
			local Health = u104.Health;
			u99:ToggleQTEEnabled("BeingWorkedOn", false);
			Character:SetAttribute("AzureQTEActive", true);
			u99:StartQTE(u102);
			Network:FireClientConnection(u102, `{u95.Player.Name}AzureBeginQTE`, "REMOTE_EVENT", u99.Root);
			u105:Add(Character.AncestryChanged:Connect(function()

				u99:EndQTE();
			end));
			u105:Add(u104.HealthChanged:Connect(function()

				if Health > u104.Health then
					u99:EndQTE();
				end;

				Health = u104.Health;
			end));
			u105:Add(Character.PrimaryPart:GetPropertyChangedSignal("Position"):Connect(function()

				if vector.magnitude(Character.PrimaryPart.Position - u99.Root.Position) > 7.5 then
					u99:EndQTE();
				end;
			end));
			u99:AddCallback("ServerQTEEnd", function()

				u99:ToggleQTEEnabled("BeingWorkedOn", true);
				Character:SetAttribute("AzureQTEActive", nil);

				if u102 then
					Network:FireClientConnection(u102, `{u95.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT", u99.Root, QTETokenIndex);
				end;

				u105:Destroy();
				u99:RemoveCallback("ServerQTEEnd", "QTEEndedServer");
			end, "QTEEndedServer");
		end);
		u95.Maid:Add(u99);

		return u99;
	end;

	function u77.sv_OnMeleeHit(p106, p107, p108)
		for _, v in pairs(p107.State.Constructs) do
			if v.Type == "Vine" and p108 == v.AttachedCharacter then
				v:FireConnection("Release", p108);
			end;
		end;
	end;

	function u77.sv_CreateGolemRig(p109, p110, p111)
		local v112 = p110.Config.Instances.Golem:Clone();

		for _, descendant in ipairs(v112:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false;
				descendant.Massless = true;
				descendant.RootPriority = -10;
			end;
		end;

		v112:PivotTo(p110:GetPivot());
		v112.Parent = p110.Rig;
		v112.PrimaryPart.RootJoint.Part0 = p110.Rig.PrimaryPart;
		v112.PrimaryPart.RootJoint.Parent = p110.Rig.PrimaryPart;
		v112.PrimaryPart:Destroy();

		return v112;
	end;

	function u77.sv_ToggleAzureVisible(p113, p114, p115)
		if p115 then
			for _, descendant in ipairs(p114.Rig:GetDescendants()) do
				if (descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant:GetAttribute("OGTransparency") then
					descendant.Transparency = descendant:GetAttribute("OGTransparency");
				elseif (descendant:IsA("ParticleEmitter") or (descendant:IsA("Beam") or (descendant:IsA("Trail") or descendant:IsA("BillboardGui")))) and descendant:GetAttribute("OGEnabled") then
					descendant.Enabled = descendant:GetAttribute("OGEnabled");
				end;
			end;

			return;
		end;

		for _, descendant in ipairs(p114.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				descendant:SetAttribute("OGTransparency", descendant.Transparency);
				descendant.Transparency = 1;
			elseif descendant:IsA("ParticleEmitter") or (descendant:IsA("Beam") or (descendant:IsA("Trail") or descendant:IsA("BillboardGui"))) then
				descendant:SetAttribute("OGEnabled", descendant.Enabled);
				descendant.Enabled = false;
			end;
		end;
	end;

	function u77.sv_CreateAzureStatue(p116, p117, p118)

		local v119 = p117.Config.Instances.KillerFlower:Clone();
		v119:PivotTo(p118);
		v119.Parent = workspace.Map;
		p117:PCallAllClients("AnimateAzureStatue", v119, false);
		local v120 = p117.Rig:Clone();

		for _, descendant in ipairs(v120:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true;
				descendant.CanCollide = false;
				descendant.CanQuery = false;
			end;
		end;

		v120.PrimaryPart.Anchored = true;
		v120.Parent = workspace.Map;
		local v121 = AnimationSupport.Load(Util, v120, p117.Config.Animations.GolemStateEnter, false, "GolemStateEnter");
		local u122 = AnimationSupport.Load(Util, v120, p117.Config.Animations.GolemStateIdle, false, "GolemStateIdle");
		v121.Stopped:Once(function()

			u122:Play();
		end);
		p117.State.FakeAzureStatue = v120;
		v121:Play();

		return v119;
	end;

	function u77.sv_CreateGolemStatue(p123, p124, p125)
		local v126 = p125:Clone();

		for _, descendant in ipairs(v126:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true;
				descendant.CanCollide = false;
				descendant.CanQuery = false;
				descendant.Material = Enum.Material.Slate;
				descendant.Color = Color3.new(0.2, 0.2, 0.2);
			elseif descendant:IsA("Decal") or (descendant:IsA("SurfaceAppearance") or descendant:IsA("JointInstance")) then
				descendant:Destroy();
			end;
		end;

		p124.Config.Instances.GolemStatue.SurfaceAppearance:Clone().Parent = v126["Cube.001"];
		v126.Parent = workspace.Map.Ingame;

		return v126;
	end;

	function u77.sv_DestroyAzureStatue(p127, u128, p129)

		Debris:AddItem(p129, 1);
		u128:PCallAllClients("AnimateAzureStatue", p129, true);
		u128.Rig:PivotTo(u128.State.FakeAzureStatue:GetPivot());
		u128.State.FakeAzureStatue:Destroy();
		u128.State.FakeAzureStatue = nil;
		local rig = u128.Rig
		local root = rig.PrimaryPart
		local humanoid = rig:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then return end
		local key = "AzureReturn_" .. tostring(os.clock())
		local finished, track, stopped, died = false, nil, nil, nil
		local function release()
			if finished then return end
			finished = true
			if stopped then stopped:Disconnect() end
			if died then died:Disconnect() end
			if track then track:Stop(0.1); track:Destroy() end

			Util:RemoveStackableProperty(root, "Anchored", key)
			if root.Parent and not root.Anchored then
				local ok, err = pcall(function()
					if u128.Player and u128.Player.Parent == game:GetService("Players") then
						root:SetNetworkOwner(u128.Player)
					else
						root:SetNetworkOwnershipAuto()
					end
				end)
				if not ok then warn("[Azure return] Physics handoff: " .. tostring(err)) end
			end
		end
		Util:GiveStackableProperty(root, "Anchored", key)

		task.delay(5, release)
		died = humanoid.Died:Connect(release)
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then release(); return end
		local ok, err = pcall(function()
			track = AnimationSupport.Load(Util, rig, u128.Config.Animations.GolemStateExit, false, "GolemStateExit")
			track.Looped = false
			stopped = track.Stopped:Connect(release)
			track:Play(0, 1, 1.5)
		end)
		if not ok then
			release()
			warn("[Azure return] Exit animation failed: " .. tostring(err))
		end
	end;

	function u77.sv_DestroyGolemStatue(p131, p132, p133)
		p133:Destroy();
	end;

	local function sv_getGolemTransferCooldown(p134)
		return p134.Config.Golem.TransferCooldown or (p134.Config.GolemTransferCooldown or 3);
	end;

	local u135 = nil;

	local function sv_clearGolemSpawnLock(p136, p137)
		if p137 and p137 ~= p136.Cache.GolemSpawnLockToken then
			return;
		end;

		if not p136.State.GolemSpawnLocked then
			return;
		end;

		p136.State.GolemSpawnLocked = nil;
		p136.Cache.GolemSpawnLockToken = nil;
		p136.AbilitiesDisabled = false;
		p136.DisabledAbilities = nil;
		p136:PCallLocal("SetGolemSpawnAbilityLocks", false);
	end;

	local function sv_startGolemSpawnLock(u138, u139, p140, u141)

		if p140 <= 0 then
			if u141 and u135 then
				u135(u138, u139);
			end;

			return;
		end;

		local u142 = os.clock();
		u138.State.GolemSpawnLocked = true;
		u138.Cache.GolemSpawnLockToken = u142;
		u138:PCallLocal("SetGolemSpawnAbilityLocks", true);
		u138.AbilitiesDisabled = true;
		u138.DisabledAbilities = {
			Slash = true,
			Sow = true,
			Blossom = true,
			Grab = true,
			Unravel = true
		};
		task.delay(p140, function()

			if not u138.State or u138.State.ControllingGolem ~= u139 then
				return;
			end;

			local v143 = u138;
			local v144 = u142;

			if (not v144 or v144 == v143.Cache.GolemSpawnLockToken) and v143.State.GolemSpawnLocked then
				v143.State.GolemSpawnLocked = nil;
				v143.Cache.GolemSpawnLockToken = nil;
				v143.AbilitiesDisabled = false;
				v143.DisabledAbilities = nil;
				v143:PCallLocal("SetGolemSpawnAbilityLocks", false);
			end;

			if u141 and (u138.State and (u138.State.ControllingGolem == u139 and u135)) then
				u135(u138, u139);
			end;
		end);
	end;

	local function sv_updateGolemLifetimeDisplay(p145, p146)
		if p146 and (p146.UUID and p146.RemainingLifetime) then
			p145:PCallLocal("UpdateGolemLifetime", p146.UUID, p146.RemainingLifetime);
		end;
	end;

	local function sv_pauseGolemLifetime(p147, p148)
		if not p148 then
			return;
		end;

		if p148.LifetimeStartedAt then
			local v149 = os.clock() - p148.LifetimeStartedAt;
			p148.RemainingLifetime = math.max((p148.RemainingLifetime or 0) - v149, 0);
			p148.LifetimeStartedAt = nil;
		end;

		p148.LifetimeToken = (p148.LifetimeToken or 0) + 1;

		if p148 and (p148.UUID and p148.RemainingLifetime) then
			p147:PCallLocal("UpdateGolemLifetime", p148.UUID, p148.RemainingLifetime);
		end;
	end;

	u135 = function(u150, u151)
		if not u151 then
			return false;
		end;

		local v152 = u151.RemainingLifetime or u151.Lifetime;

		if not v152 or v152 <= 0 then
			u151:Destroy();

			return false;
		end;

		u151.RemainingLifetime = v152;
		u151.LifetimeStartedAt = os.clock();
		u151.LifetimeToken = (u151.LifetimeToken or 0) + 1;
		local LifetimeToken = u151.LifetimeToken;

		if u151 and (u151.UUID and u151.RemainingLifetime) then
			u150:PCallLocal("UpdateGolemLifetime", u151.UUID, u151.RemainingLifetime);
		end;

		task.delay(v152, function()

			if u151.LifetimeToken ~= LifetimeToken then
				return;
			end;

			if u150.State and (u150.State.Golems and (u150.State.Golems[u151.UUID] == u151 and u151.BeingControlled)) then
				u151.RemainingLifetime = 0;
				u151:Destroy();
			end;
		end);

		return true;
	end;

	function u77.sv_ControlGolem(p153, p154, p155, p156)

		if p154.State.ControllingGolem then
			return;
		end;

		local v157 = p156 == "Newborn" and true or p156 == "EmpoweredNewborn";
		local v158 = p154.Config.GolemSpawn.Windup or 0;
		local v159;

		if v157 then
			v159 = v158 > 0;
		else
			v159 = v157;
		end;

		if v159 then
			local v160 = p155.RemainingLifetime or p155.Lifetime;

			if not v160 or v160 <= 0 then
				p155:Destroy();

				return;
			end;

			p155.RemainingLifetime = v160;
			p155.LifetimeStartedAt = nil;
			p155.LifetimeToken = (p155.LifetimeToken or 0) + 1;

			if p155 and (p155.UUID and p155.RemainingLifetime) then
				p154:PCallLocal("UpdateGolemLifetime", p155.UUID, p155.RemainingLifetime);
			end;
		elseif not u135(p154, p155) then
			return;
		end;

		if p155.Statue then
			__pcallMethod("sv_DestroyGolemStatue", p154, p155.Statue);
			p155.Statue = nil;
		end;



		Util:GiveInvincible(p154.Rig, "AzureInflorescence_" .. tostring(os.clock()), 5);
		p155.BeingControlled = true;
		Util:GiveStackableAttribute(p154.Rig, "StunnedDisabled", "Golem");
		p154.Config.StatusData = {
			TotalTimeMult = 0.75,
			ExcludeIfAppliedFrom = "Azure"
		};
		local v161 = p154.Rig.PrimaryPart.CFrame * CFrame.new(0, -p154.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		local v162 = __pcallMethod("sv_CreateAzureStatue", p154, v161);
		p154.State.GolemReturnDummy = {
			Rig = v162,
			CFrame = p154.Rig.PrimaryPart.CFrame
		};

		if v162 then
			p154.Maid:Add(v162);
		end;

		__playSound(p154, "GolemAzureLeave", {
			Position = v161.Position
		});
		local v163 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		});
		v163.Parent = p154.Rig.PrimaryPart;
		Sounds:Play(p154.Config.Sounds.GolemControlled, v163);
		p154.Maid:Add(v162);
		__pcallMethod("sv_ToggleAzureVisible", p154, false);
		local CFrame2 = p154.Rig.PrimaryPart.CFrame;
		p154:PivotTo(p155.CFrame);
		local Empowered = p155.Empowered;
		local v164 = __pcallMethod("sv_CreateGolemRig", p154, p156 == "EmpoweredNewborn");

		if v164 then
			p154.Maid:Add(v164);
		end;

		if Empowered then
			local v165 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v165.Parent = p154.Rig.PrimaryPart;
			Sounds:Play(p154.Config.Sounds.GolemEnragedSpawn, v165);
			local v166 = __playSound(p154, "GolemEnragedIdle", {
				Looped = true
			});
			game.Debris:AddItem(v166, p154.Config.Golem.EnragedLifetime);
		end;

		p154.State.CurrentGolemRig = v164;
		p154.State.ControllingGolem = p155;
        p154.Rig:SetAttribute("FBAzureGolemActive", true)
        p154.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p154.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p154.State.GolemShieldConnection then p154.State.GolemShieldConnection:Disconnect() end
        p154.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p154.Maid:Add(p154.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)
		p154.Rig:SetAttribute("FootstepOverride", "GolemFootsteps");
		Util:CreateSpeedMultiplier(p154.Player, 0, "AzureGolemControl", p156 == "Control" and 0 or p154.Config.GolemSpawn.Windup, true);
		Util:CreateSpeedMultiplier(p154.Player, p154.Config.Golem.WalkspeedMultiplier, "GolemDefaultWalkspeed");
		Util:SetSpeedCap(p154.Rig, "GolemSpeedy", p154.Config.Golem.WalkspeedMultiplier * p154.Config.SprintSpeed + 5);
		local v167 = {
			Slash = p154.Config.Smash.Cooldown,
			Sow = p154.Config.GolemShockwave.Cooldown,
			Blossom = p154.Config.GolemFissure.Cooldown
		};
		p154.Cache.BaseCooldownTicks = {};
		p154.Cache.GolemTimeFlag = os.clock();

		for _, v in ipairs({ "Slash", "Sow", "Blossom" }) do
			p154.Cache.BaseCooldownTicks[v] = p154:IsOnCooldown(v);
			local v168 = p155.Cooldowns[v] or 0;
			local v169 = os.clock() - v168;
			p154:SetCooldownOf(v, (math.max(0, (v167[v] or 3) - v169)));
		end;

		p154:PCallLocal("ControlGolem", p155.UUID, p155.Empowered, p155.RemainingLifetime, not v159, CFrame2);

		if v157 then
			sv_startGolemSpawnLock(p154, p155, v158, v159);
			p154:PlayVoiceline("CreateGolem", {
				Priority = 2
			});
		else
			p154:SetCooldownOf("Unravel", p154.Config.Golem.TransferCooldown or (p154.Config.GolemTransferCooldown or 3));
		end;

		for _, v in pairs(p154.State.RootDistances) do
			v.Origin = p154.Rig.PrimaryPart.Position + Vector3.new(0, -p154.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		end;
	end;

	function u77.sv_ReleaseGolem(p170, p171, p172)

		if not p171.State.ControllingGolem or p172 ~= p171.State.ControllingGolem then
			return;
		end;

		p171.Config.StatusData = nil;
		Util:RemoveStackableAttribute(p171.Rig, "StunnedDisabled", "Golem");
		Util:GiveInvincible(p171.Rig, "GolemSwitch_" .. tostring(os.clock()), p171.Config.Golem.InvulnOnSwitch);
        p171.Rig:SetAttribute("FBAzureTransitionToken", (p171.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p171.Rig:SetAttribute("FBAzureGolemTransition", true)
        p171.Rig:SetAttribute("FBAzureGolemActive", false)
        if p171.State.GolemShieldConnection then p171.State.GolemShieldConnection:Disconnect(); p171.State.GolemShieldConnection = nil end
        for _, effect in p171.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end
		local GolemReturnDummy = p171.State.GolemReturnDummy;

		if not GolemReturnDummy then
			return;
		end;

		p172.CFrame = p171:GetPivot();
		p172.BeingControlled = false;

		if p172 then
			if p172.LifetimeStartedAt then
				local v173 = os.clock() - p172.LifetimeStartedAt;
				p172.RemainingLifetime = math.max((p172.RemainingLifetime or 0) - v173, 0);
				p172.LifetimeStartedAt = nil;
			end;

			p172.LifetimeToken = (p172.LifetimeToken or 0) + 1;

			if p172 and (p172.UUID and p172.RemainingLifetime) then
				p171:PCallLocal("UpdateGolemLifetime", p172.UUID, p172.RemainingLifetime);
			end;
		end;

		Util:SetSpeedCap(p171.Rig, "GolemSpeedy", 223, 0);
		__playSound(p171, "GolemReleased", {
			Position = p172.CFrame.Position
		});
		p171:PlayVoiceline("ReleaseGolem", {
			Priority = 2
		});
		local v174 = __pcallMethod("sv_CreateGolemStatue", p171, p171.State.CurrentGolemRig);
		p171.State.CurrentGolemRig:Destroy();
		p171.State.CurrentGolemRig = nil;
		p172.Statue = v174;
		local CFrame2 = p171.Rig.PrimaryPart.CFrame;
		__pcallMethod("sv_DestroyAzureStatue", p171, GolemReturnDummy.Rig);
		p171.State.GolemReturnDummy = nil;
		p171.State.ControllingGolem = nil;
		p171.Rig:SetAttribute("FootstepOverride", nil);
		Util:CreateSpeedMultiplier(p171.Player, 1, "AzureGolemControl", 0);
		Util:CreateSpeedMultiplier(p171.Player, 1, "GolemDefaultWalkspeed", 0);

		for _, v in ipairs({ "Slash", "Sow", "Blossom" }) do
			local v175 = (p171.Cache.BaseCooldownTicks[v] or 0) - (os.clock() - p171.Cache.GolemTimeFlag);
			p171:SetCooldownOf(v, (math.max(v175, 0)));
			p171.Cache.BaseCooldownTicks[v] = p171:IsOnCooldown(v);
		end;

		p171.Cache.BaseCooldownTicks = nil;
		p171.Cache.GolemTimeFlag = nil;
		p171:PCallLocal("ReleaseGolem", p172.UUID, v174, p172.CFrame, p172.RemainingLifetime, CFrame2);

		if p171.State.GolemSpawnLocked then
			p171.State.GolemSpawnLocked = nil;
			p171.Cache.GolemSpawnLockToken = nil;
			p171.AbilitiesDisabled = false;
			p171.DisabledAbilities = nil;
			p171:PCallLocal("SetGolemSpawnAbilityLocks", false);
		end;

		p171:SetCooldownOf("Unravel", p171.Config.Golem.TransferCooldown or (p171.Config.GolemTransferCooldown or 3));
		__pcallMethod("sv_ToggleAzureVisible", p171, true);
		local v176 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		});
		v176.Parent = p171.Rig.PrimaryPart;
		Sounds:Play(p171.Config.Sounds.GolemAzureReturn, v176);

		for _, v in pairs(p171.State.RootDistances) do
			v.Origin = p171:GetPivot().Position;
		end;
	end;


	function u77.sv_GrabSurvivor(_, actor, victim)
		if actor.State.GrabbingFlag then return end
		local rig, grab = actor.Rig, resolveAzureGrabConfig(actor)
		local function alive(model)
			return model and model:IsDescendantOf(workspace) and model.PrimaryPart
				and model:FindFirstChildOfClass("Humanoid") and Util:IsAlive(model)
		end
		if not alive(rig) or not alive(victim) then
			u77:sv_MissGrab(actor)
			return
		end
        local grabLease = require(game.ReplicatedStorage.Modules.GrabOwnership).Acquire(rig, victim, "Azure", 45)
        if not grabLease then u77:sv_MissGrab(actor); return end
		local root, humanoid = rig.PrimaryPart, rig:FindFirstChildOfClass("Humanoid")
		local victimRoot, victimHumanoid = victim.PrimaryPart, victim:FindFirstChildOfClass("Humanoid")
		local victimActor = Util:GetActor(victim)
		local tracks, connections, objects, physics = {}, {}, {}, {}
		local phase, cleaned, detached = "pull", false, false
		local ragdolled = false
		local oldAnchored, oldAutoRotate = root.Anchored, humanoid.AutoRotate
		local oldPlatformStand = victimHumanoid.PlatformStand
		local invincibleKey = "AzureGrab_" .. tostring(os.clock())
		local freeze, victimSpeed, attachment
		local frozen = false
		local invincibleUntil
		local function safe(fn)
			local ok, err = pcall(fn)
			if not ok then warn("[Azure Enstrangle] cleanup: " .. tostring(err)) end
		end
		local function valid()
			return not cleaned and grabLease.Active and not actor.Destroyed and alive(rig) and alive(victim)
				and rig.PrimaryPart == root and victim.PrimaryPart == victimRoot
				and (phase == "flight" or not rig:GetAttribute("Stunned"))
		end
		local function speedLock(model, name)
			assert(valid(), "Grab cancelled before applying movement lock")
			local folder = model:FindFirstChild("SpeedMultipliers")
			if not folder then
				folder = Instance.new("Folder")
				folder.Name = "SpeedMultipliers"
				folder.Parent = model
			end
			local previous = folder:FindFirstChild(name)
			if previous then previous:Destroy() end
			local value = Instance.new("NumberValue")
			value.Name = name
			value.Value = 0
			value.Parent = folder
			return value
		end
		local function own(object)
			table.insert(objects, object)
			return object
		end
		local function unfreeze()
			if not frozen then return end
			frozen = false
			if freeze then freeze:Destroy(); freeze = nil end
			if root.Parent then
				root.Anchored = oldAnchored
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero


				if not oldAnchored then
					safe(function()
						if actor.Player and actor.Player.Parent == game:GetService("Players") then
							root:SetNetworkOwner(actor.Player)
						else
							root:SetNetworkOwnershipAuto()
						end
					end)
				end
			end
			if humanoid.Parent then humanoid.AutoRotate = oldAutoRotate end
		end
		local function detach()
			if detached then return end
			detached = true
			for _, object in objects do safe(function() object:Destroy() end) end
			for part, props in physics do
				if part.Parent then
					part.Massless = props.Massless
					part.CanCollide = props.CanCollide
				end
			end
			for name, track in tracks do
				if name ~= "GrabThrow" and name ~= "GrabVictimThrow" then
					safe(function() track:Stop(0.05) end)
				end
			end
		end
		local function cleanup()
			if cleaned then return end
			cleaned = true
            grabLease:Release("Completed")
			for _, connection in connections do connection:Disconnect() end
			safe(detach)
			safe(unfreeze)
			for _, track in tracks do
				safe(function() track:Stop(0); track:Destroy() end)
			end
			if phase ~= "impact" or not invincibleUntil or os.clock() >= invincibleUntil then
				safe(function() Util:RemoveInvincible(rig, invincibleKey) end)
			end
			if victimSpeed then safe(function() victimSpeed:Destroy() end) end
			safe(function() Util:RemoveStackableAttribute(victim, "Airborne", "AzureGrab") end)
			safe(function()
				victim:SetAttribute("AzureGrabbed", nil)
				victim:SetAttribute("IgnoreNoclip", nil)
				if victimHumanoid.Parent and not ragdolled then victimHumanoid.PlatformStand = oldPlatformStand end
				if victimRoot.Parent and not victimRoot.Anchored then victimRoot:SetNetworkOwnershipAuto() end
			end)
			if victimActor then safe(function() victimActor:DisableAbilities("AzureGrabbing", false) end) end
			safe(function() rig:SetAttribute("MoveAnimationOverwrite", nil) end)
			actor.State.GrabbingFlag = nil
			actor.State.ThrowRequest = nil
			actor.State.AzureGrabCleanup = nil
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {}
			safe(function() actor:PCallLocal("SetGrabAbilityLocks", false) end)
			safe(function() actor:PCallLocal("SetGrabStaminaRegenReduction", false) end)
			safe(function() actor:PCallLocal("SetGrabSprintDisabled", false) end)
			safe(function() Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT", Vector3.new(0, 0, -1)) end)
			safe(function() actor:PCallAllClients("OnHomingStopped") end)
			safe(function() actor:PCallLocal("OnHomingStopped") end)
			safe(function() actor:PCallAllClients("OnThrowEnded", victim) end)
			safe(function() actor:PCallLocal("ResetGrabVisuals") end)
			if ragdolled and phase ~= "impact" and alive(victim) then
				safe(function() Ragdolls.DisableRagdoll(victim) end)
			end
		end
        grabLease:OnRelease(cleanup)
		actor.State.GrabbingFlag = true
		actor.State.ThrowRequest = nil
		actor.State.AzureGrabCleanup = cleanup

		for _, model in {rig, victim} do
			table.insert(connections, model.Destroying:Connect(cleanup))
			table.insert(connections, model.AncestryChanged:Connect(function()
				if not model:IsDescendantOf(workspace) then cleanup() end
			end))
			local hum = model:FindFirstChildOfClass("Humanoid")
			table.insert(connections, hum.Died:Connect(cleanup))
		end

		local function load(name, model)
			assert(valid(), "Grab cancelled before loading animation")
			local track = AnimationSupport.Load(Util, model, actor.Config.Animations[name], false, name)
			track.Looped = name:match("Idle$") ~= nil or name:match("Walk$") ~= nil
				or name:match("Run$") ~= nil or name == "GrabPullingLoop" or name == "GrabVictimHooked"
			track.Priority = Enum.AnimationPriority.Action
			tracks[name] = track
			return track
		end
		local function waitTrack(track, maxTime, update, marker)
			local began, stopped, reached = os.clock(), false, false
			local stoppedConnection = track.Stopped:Connect(function() stopped = true end)
			table.insert(connections, stoppedConnection)
			local markerConnection
			if marker then
				markerConnection = track:GetMarkerReachedSignal(marker):Connect(function() reached = true end)
				table.insert(connections, markerConnection)
			end
			track:Play(0.025)
			while valid() do
				local elapsed = os.clock() - began
				if update then update(elapsed) end

				local deadline = track.Length > 0 and math.min(track.Length + 0.25, maxTime) or maxTime
				if reached or stopped or elapsed >= deadline then break end
				task.wait()
			end
			stoppedConnection:Disconnect()
			if markerConnection then markerConnection:Disconnect() end
			return valid()
		end
		local function applyImpact(result, velocity, releasedAt)
			if not valid() then return end
			local position, normal = result.Position, result.Normal


			local hitboxFolder = workspace:FindFirstChild("Hitboxes")
			if hitboxFolder then
				local display = Instance.new("Part")
				display.Name = tostring(actor.Player) .. "Hitbox"
				display.Shape = Enum.PartType.Ball
				display.Size = Vector3.new(1, 1, 1) * grab.BlastRadius * 2
				display.CFrame = CFrame.new(position)
				display.Color = Color3.new(0.5, 1, 0.5)
				display.Transparency = 1
				display.Anchored = true
				display.CanCollide = false
				display.CanTouch = false
				display.CanQuery = false
				display.CastShadow = false
				display.Parent = hitboxFolder
				Debris:AddItem(display, 0.36)
			end
			phase = "impact"
			local close = (position - root.Position).Magnitude <= (grab.CloseThrowDistance or 20)
			if close then
				local helpless = Statuses:ApplyStatus(rig, "Helpless", {
					Level = 1, Duration = grab.CloseThrowHelpless or 4
				})

				if helpless then helpless.TimeRequired = grab.CloseThrowHelpless or 4 end
				local slowness = Statuses:ApplyStatus(rig, "Slowness", {Level = 2, Duration = 2})
				if slowness then slowness.TimeRequired = 2 end
			end
			victim:SetAttribute("AzureGrabbed", nil)

			victim:SetAttribute("AzureThrowLandedUntil", os.clock() + (grab.PlantTriggerDuration or 1.5))
			local bounce = (velocity - 2 * velocity:Dot(normal) * normal) / 4
			victim:PivotTo(CFrame.new(position + normal * 2))
			Ragdolls.AddProfile(victim, {Velocity = bounce})
			Ragdolls.EnableRagdoll(victim, grab.RagdollDuration)
			victimRoot.AssemblyLinearVelocity = bounce
			__playSound(actor, "GrabImpact", {RollOffMaxDistance = 300, Position = position})
			actor:PCallAllClients("OnGroundExplode", position, result.Instance)
			local effect = actor.Config.Instances.SlamVFX:Clone()
			effect.Parent = workspace.Terrain
			effect.CFrame = CFrame.new(position, position + normal) * CFrame.Angles(math.pi / 2, 0, 0)
			Debris:AddItem(effect, 4)
			Util:EmitParticles(effect)

			local healthBefore = victimHumanoid.Health + (victimHumanoid:GetAttribute("Overheal") or 0)
			Util:ApplyDamage(victim, grab.Damage, nil, actor.Rig)
			local healthAfter = victimHumanoid.Health + (victimHumanoid:GetAttribute("Overheal") or 0)
			if healthBefore > healthAfter then
				__pcallMethod("sv_AddOblationProgress", actor, (healthBefore - healthAfter) * actor.Config.Oblation.BuildPerDamage)
			end
			Actors:IncrementActorStats(actor.Player, {Action = "Threw Survivor", RewardType = "EasyKillerAction"})
			local nearby = workspace.Players.Survivors:GetChildren()
			if workspace:GetAttribute("FriendlyFire") then
				for _, other in workspace.Players.Killers:GetChildren() do table.insert(nearby, other) end
			end
			for _, other in nearby do
				if other == victim or other == rig or not alive(other) then continue end
				local delta = other.PrimaryPart.Position - position
				if delta.Magnitude > grab.BlastRadius then continue end
				local horizontal = Vector3.new(delta.X, 0, delta.Z)
				local direction = horizontal.Magnitude > 0.001 and horizontal.Unit or Vector3.zero
				local knockback = (direction + Vector3.new(0, 0.6, 0)) * grab.KnockbackPower
				other.PrimaryPart.AssemblyLinearVelocity = knockback
				Ragdolls.AddProfile(other, {Velocity = knockback})
				Ragdolls.EnableRagdoll(other, grab.RagdollDuration)
				Actors:IncrementActorStats(actor.Player, {
					Action = tostring(other.Parent) == "Killers" and "Threw Survivor into Killer" or "Threw Survivor into Survivor",
					RewardType = "EasyKillerAction"
				})
			end
		end
		local ok, err = xpcall(function()
			__pcallMethod("sv_OnMeleeHit", actor, victim)
			if not valid() then return end
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {Slash = true, Sow = true, Blossom = true, Unravel = true}
			actor:PCallLocal("SetGrabAbilityLocks", true, true)
			actor:PCallLocal("SetGrabStaminaRegenReduction", true)
			actor:PCallLocal("SetGrabSprintDisabled", true)
			victimSpeed = speedLock(victim, "AzureGrab")
			Util:GiveStackableAttribute(victim, "Airborne", "AzureGrab")
			victim:SetAttribute("AzureGrabbed", true)
			victim:SetAttribute("IgnoreNoclip", true)
			victimHumanoid.PlatformStand = true
			if victimActor then victimActor:DisableAbilities("AzureGrabbing", true) end
			for _, part in victim:GetDescendants() do
				if part:IsA("BasePart") then
					physics[part] = {Massless = part.Massless, CanCollide = part.CanCollide}
					part.Massless = true
					part.CanCollide = false
				end
			end
			if not victimRoot.Anchored then victimRoot:SetNetworkOwner(nil) end
			attachment = own(Instance.new("Attachment", root))
			local victimAttachment = own(Instance.new("Attachment", victimRoot))
			local align = own(Instance.new("AlignPosition", victimRoot))
			align.Attachment0, align.Attachment1 = victimAttachment, attachment
			align.Responsiveness, align.RigidityEnabled = 200, true
			local orientation = own(Instance.new("AlignOrientation", victimRoot))
			orientation.Attachment0, orientation.Attachment1 = victimAttachment, attachment
			orientation.Responsiveness, orientation.RigidityEnabled = 200, true
			local initial = victimRoot.Position
			local reelDirection = root.CFrame.LookVector
			local victimRotation = victimRoot.CFrame.Rotation
			local offset = CFrame.new(0, 0, -3)
			attachment.CFrame = root.CFrame:ToObjectSpace(CFrame.new(initial))
			local function pull(elapsed)
				local targetPosition = root.Position + reelDirection * 3
				local alpha = TweenService:GetValue(math.clamp(elapsed / grab.PullTime, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
				local position = initial:Lerp(targetPosition, alpha)
				attachment.CFrame = root.CFrame:ToObjectSpace(CFrame.new(position) * victimRotation)
			end
			__playSound(actor, "Grabbed", {Parent = victimRoot})
			Sounds:Play(actor.Config.Sounds.Grab, {Parent = root, Volume = 0.35})
			actor:PlayVoiceline("GrabHit", {Priority = 2})
			load("GrabVictimHooked", victim):Play(0.025)
			load("GrabPullingLoop", rig):Play(0.025)
			local pullStart = os.clock()
			while valid() and os.clock() - pullStart < grab.PullTime do
				pull(os.clock() - pullStart)
				task.wait()
			end
			if not valid() then return end
			attachment.CFrame = offset
			tracks.GrabVictimHooked:Stop(0.05)
			tracks.GrabPullingLoop:Stop(0.05)
			phase = "success"
			actor:PCallLocal("SetGrabSprintDisabled", true)
			frozen = true
			freeze = speedLock(rig, "AzureGrabSuccess")
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.Anchored = true
			humanoid.AutoRotate = false
			Util:GiveInvincible(rig, invincibleKey)
			local success = load("GrabShootSuccess", rig)
			load("GrabVictimSuccess", victim):Play(0.025)
			if not waitTrack(success, grab.SuccessAnimationTimeout or 8) then return end
			tracks.GrabShootSuccess:Stop(0.05)
			tracks.GrabVictimSuccess:Stop(0.05)
			unfreeze()
			invincibleUntil = os.clock() + 0.5
			task.delay(0.5, function() safe(function() Util:RemoveInvincible(rig, invincibleKey) end) end)
			phase = "hold"
			actor.DisabledAbilities = {Sow = true, Blossom = true, Unravel = true}
			actor:PCallLocal("SetGrabAbilityLocks", true, false)
			actor:PCallLocal("SetGrabSprintDisabled", false)
			actor:SetCooldownOf("Slash", 0)
			actor:SetCooldownOf("Grab", 0)
			rig:SetAttribute("MoveAnimationOverwrite", "Grab")
			for _, name in {"GrabIdle", "GrabWalk", "GrabRun"} do load(name, rig) end
			for _, name in {"GrabVictimIdle", "GrabVictimWalk", "GrabVictimRun"} do load(name, victim) end
			Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT")
			actor:PCallAllClients("OnHomingStart")
			actor:PCallLocal("OnHomingStart")
			actor.State.ThrowRequest = false
			local holdStart, movement = os.clock(), nil
			while valid() and actor.State.ThrowRequest == false and os.clock() - holdStart < grab.HoldMaxDuration do
				local speed = root.AssemblyLinearVelocity.Magnitude
				local nextMovement = speed > 12 and "Run" or speed > 1 and "Walk" or "Idle"
				if nextMovement ~= movement then
					if movement then
						tracks["Grab" .. movement]:Stop(0.1)
						tracks["GrabVictim" .. movement]:Stop(0.1)
					end
					tracks["Grab" .. nextMovement]:Play(0.1)
					tracks["GrabVictim" .. nextMovement]:Play(0.1)
					movement = nextMovement
				end
				task.wait()
			end
			local cancelled = actor.State.ThrowRequest == "Cancel"
			actor.State.ThrowRequest = nil
			actor:PCallAllClients("OnHomingStopped")
			actor:PCallLocal("OnHomingStopped")
			if not valid() then return end
			if cancelled then

				phase = "cancelled"
				detach()
				victimRoot.AssemblyLinearVelocity = Vector3.zero
				victimRoot.AssemblyAngularVelocity = Vector3.zero
				actor:SetCooldownOf("Grab", grab.CooldownCancel or grab.CooldownMiss)
				cleanup()
				local helpless = Statuses:ApplyStatus(rig, "Helpless", {Level = 1, Duration = 2})
				if helpless then helpless.TimeRequired = 2 end
				return
			end
			phase = "release"
			actor.AbilitiesDisabled = true
			local throwTrack = load("GrabThrow", rig)
			local victimThrow = load("GrabVictimThrow", victim)
			for _, name in {"GrabIdle", "GrabWalk", "GrabRun", "GrabVictimIdle", "GrabVictimWalk", "GrabVictimRun"} do
				tracks[name]:Stop(0.05)
			end
			throwTrack:Play(0.025)
			if not waitTrack(victimThrow, grab.ThrowAnimationTimeout or 8, nil, "Throw") then return end

			if not valid() then return end
			local direction = actor.State.MousePosition
			if typeof(direction) ~= "Vector3" or direction.Magnitude < 0.001
				or direction.Magnitude ~= direction.Magnitude or direction.Magnitude == math.huge then
				direction = root.CFrame.LookVector
			end
			direction = direction.Unit
			Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT", direction)
			detach()
			phase = "flight"
			actor:PCallLocal("SetGrabStaminaRegenReduction", false)
			rig:SetAttribute("MoveAnimationOverwrite", nil)
			actor:PCallLocal("SetGrabAbilityLocks", false)
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {}
			actor:SetCooldownOf("Grab", grab.CooldownSuccess)
			local releasedAt = os.clock()
			local helpless = Statuses:ApplyStatus(rig, "Helpless", {Level = 1, Duration = grab.ThrowHelpless or 2})
			if helpless then helpless.TimeRequired = grab.ThrowHelpless or 2 end
			Ragdolls.EnableRagdoll(victim)
			ragdolled = true
			victimRoot:SetNetworkOwner(nil)
			local velocity = direction * grab.ThrowVelocity
			victimRoot.AssemblyLinearVelocity = velocity
			Sounds:Play(actor.Config.Sounds.GrabThrow, {Parent = root, Volume = 0.35})
			__playSound(actor, "GrabThrown", {Parent = victimRoot})
			actor:PlayVoiceline("GrabThrow", {Priority = 2})
			local trail = actor.Config.Instances.ThrowTrailVFX:Clone()
			for _, child in trail:GetChildren() do
				child.Parent = victim:FindFirstChild("Torso") or victimRoot
				own(child)
			end
			trail:Destroy()
			actor:PCallAllClients("OnThrown", victim)
			local params = RaycastParams.new()
			params.FilterDescendantsInstances = {workspace.Players}
			params.CollisionGroup = workspace:GetAttribute("FriendlyFire") and "Default" or "Survivors"
			params.RespectCanCollide = true
			local previousPosition = victimRoot.Position
			while valid() and os.clock() - releasedAt < 3 do
				local dt = task.wait()
				if not valid() then return end
				velocity -= Vector3.new(0, workspace.Gravity * grab.GravityCoefficient * dt, 0)
				local displacement = victimRoot.Position - previousPosition
				local result = displacement.Magnitude > 0.001 and workspace:Raycast(previousPosition, displacement, params)
				result = result or workspace:Raycast(victimRoot.Position, velocity * dt * 2, params)
				if not result and os.clock() - releasedAt > 0.2 then
					result = workspace:Raycast(victimRoot.Position, Vector3.new(0, -3.4, 0), params)
				end
				if result then applyImpact(result, velocity, releasedAt); return end
				previousPosition = victimRoot.Position
				victimRoot.AssemblyLinearVelocity = velocity
			end
			if valid() then
				phase = "impact"
				Ragdolls.EnableRagdoll(victim, grab.RagdollDuration)
			end
		end, debug.traceback)
		if phase == "pull" or phase == "success" or phase == "hold" or phase == "release" then
			safe(function() actor:SetCooldownOf("Grab", grab.CooldownMiss) end)
		end

		for _, object in objects do safe(function() object:Destroy() end) end
		cleanup()
		if not ok then warn("[Azure Enstrangle] " .. tostring(err)) end
	end;

	function u77.sv_MissGrab(p255, p256)

		p256:PCallLocal("SetGrabSprintDisabled", false);
		p256:PCallLocal("SetGrabStaminaRegenReduction", false);
		p256:PCallLocal("SetGrabAbilityLocks", false);
		p256.State.GrabWindingUp = false;
		p256.State.GrabReadyToFire = false;
		p256:SetCooldownOf("Grab", p256.Config.Grab.CooldownMiss);
		Util:CreateSpeedMultiplier(p256.Rig, p256.Config.Grab.MissSlowness, "AzureGrabMissed", p256.Config.Grab.MissSlownessDuration);
		p256.AbilitiesDisabled = false;
		p256.DisabledAbilities = {};
	end;

	function u77.sv_UpdateFlowers(p257, p258, p259, p260)
		p258:PCallAllClients("UpdateFlowers", p259, p260);
	end;
else
	local function getRandomRotationCF(p261)
		local Angles = CFrame.Angles;
		local v262 = Random.new():NextNumber(-p261, p261);
		local v263 = math.rad(v262);
		local v264 = Random.new():NextNumber(-p261, p261);
		local v265 = math.rad(v264);
		local v266 = Random.new():NextNumber(-p261, p261);

		return Angles(v263, v265, (math.rad(v266)));
	end;

	local function getRandomScaleVector(p267)
		local v268 = p267 or 0.25;
		local v269 = Random.new():NextNumber(1 - v268, v268 + 1);
		local v270 = Random.new():NextNumber(1 - v268, v268 + 1);
		local v271 = Random.new();

		return Vector3.new(v269, v270, v271:NextNumber(1 - v268, v268 + 1));
	end;

	local function getAbilityIcon(p272)

		local v273 = u4 and u4:FindFirstChild("PlayerGui");

		if v273 then
			v273 = v273:FindFirstChild("MainUI");
		end;

		if v273 then
			v273 = v273:FindFirstChild("AbilityContainer");
		end;

		if v273 then
			v273 = v273:FindFirstChild(p272);
		end;

		return v273;
	end;

	local function setAbilityCount(p274, p275, p276, p277)

		local v278 = u4 and u4:FindFirstChild("PlayerGui");

		if v278 then
			v278 = v278:FindFirstChild("MainUI");
		end;

		if v278 then
			v278 = v278:FindFirstChild("AbilityContainer");
		end;

		if v278 then
			v278 = v278:FindFirstChild(p275);
		end;

		if v278 then
			v278 = v278:FindFirstChild("Charges");
		end;

		if not v278 then
			return;
		end;

		p274.Cache.AbilityCountTextColors = p274.Cache.AbilityCountTextColors or {};

		if not p274.Cache.AbilityCountTextColors[p275] then
			p274.Cache.AbilityCountTextColors[p275] = v278.TextColor3;
		end;

		local v279 = math.min(p276, p277);
		v278.Text = v279 <= 0 and "" or tostring(v279);
		local v280;

		if p277 <= v279 then
			v280 = Color3.fromRGB(255, 70, 70);
		else
			v280 = p274.Cache.AbilityCountTextColors[p275];
		end;

		v278.TextColor3 = v280;
	end;

	local function setAbilityIconVisible(p281, p282, p283)

		local v284 = u4 and u4:FindFirstChild("PlayerGui");

		if v284 then
			v284 = v284:FindFirstChild("MainUI");
		end;

		if v284 then
			v284 = v284:FindFirstChild("AbilityContainer");
		end;

		if v284 then
			v284 = v284:FindFirstChild(p282);
		end;

		if not v284 then
			return;
		end;

		p281.Cache.HiddenAbilityIconSizes = p281.Cache.HiddenAbilityIconSizes or {};
		local HiddenAbilityIconSizes = p281.Cache.HiddenAbilityIconSizes;

		if p283 then
			if HiddenAbilityIconSizes[p282] then
				v284.Size = HiddenAbilityIconSizes[p282];
				HiddenAbilityIconSizes[p282] = nil;
			end;

			v284.Visible = true;

			return;
		end;

		if not HiddenAbilityIconSizes[p282] then
			HiddenAbilityIconSizes[p282] = v284.Size;
		end;

		v284.Visible = false;
		v284.Size = UDim2.fromScale(0, 0);
	end;

	local function updateConstructCounters(p285)

		local v286 = p285.State.ConstructCounts or {};
		setAbilityCount(p285, "Sow", v286.GroundBulb or 0, (getConstructLimit(p285, "GroundBulb")));
		setAbilityCount(p285, "Blossom", v286.Vine or 0, (getConstructLimit(p285, "Vine")));
	end;

	local function getGolemLifetimeBarData(p287)
		local Golems = p287.State.Golems;

		if not Golems then
			return nil;
		end;

		local v288 = p287.State.ControllingGolem or p287.State.SelectedGolem;

		if v288 then
			v288 = Golems[v288];
		end;

		return v288;
	end;

	local function updateGolemLifetimeBar(p289)
		local Unravel = p289.Behavior.Abilities.Unravel;
		local Golems = p289.State.Golems;
		local v290;

		if Golems then
			v290 = p289.State.ControllingGolem or p289.State.SelectedGolem;

			if v290 then
				v290 = Golems[v290];
			end;
		else
			v290 = nil;
		end;

		if not (v290 and (v290.Lifetime and v290.RemainingLifetime)) then
			Unravel.ChargeDuration = nil;
			Unravel.CurrentRecharge = nil;
			Unravel.RechargeInverted = nil;
			Unravel.RechargePaused = nil;

			return;
		end;

		local v291 = math.clamp(v290.RemainingLifetime, 0, v290.Lifetime);

		if p289.State.ControllingGolem and v290.LifetimeStartedAt then
			local v292 = v291 - (os.clock() - v290.LifetimeStartedAt);
			v291 = math.max(v292, 0);
		end;

		Unravel.ChargeDuration = v290.Lifetime;
		Unravel.CurrentRecharge = math.clamp(v290.Lifetime - v291, 0, v290.Lifetime);
		Unravel.RechargeInverted = true;
		Unravel.RechargePaused = not (p289.State.ControllingGolem and v290.LifetimeStartedAt);
	end;

	function u77.lcl_DenyBuild(p293, p294, p295, message)

		Util:CreateWarning("AzureBuildNo", message or "Move further away from your other plants.");
		__playSound(p294, "BuildDenied", {
			Parent = workspace
		});
	end;

	function u77.lcl_SetGolemSpawnAbilityLocks(p296, p297, u298)

		task.defer(function()

			for _, v in ipairs({ "Slash", "Sow", "Blossom", "Unravel" }) do
				Util:ToggleLockForAbilityIcon(v, "GolemSpawn", u298);
			end;
		end);
	end;

	function u77.lcl_ResetGrabVisuals(_, actor)
		if actor.State then
			actor.State.GrabAimingSequence = nil
			actor.State.GrabAimingBeam = nil
			actor.State.TrackingMousePosition = nil
			actor.State.GrabbedRoot = nil
		end
		actor.LookFlag = nil
		if actor.Cache then
			actor.Cache.AzureFacingToken = nil
			actor.Cache.AzureAimRenderToken = nil
			actor.Cache.AzureHoldRenderToken = nil
		end
		RunService:UnbindFromRenderStep("AzureCameraUpdate")
		RunService:UnbindFromRenderStep("AzureCameraUpdateHoming")
		RunService:UnbindFromRenderStep("MouseTracking")
		local rig = actor.Rig
		local hum = rig and rig:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		rig:SetAttribute("AzureGrabFacing", nil)
		rig:SetAttribute("DirectionalMovementDisabled", nil)
		rig:SetAttribute("MoveAnimationOverwrite", nil)
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			local ids = {}
			for name, id in actor.Config.Animations do
				if name:match("^Grab") and typeof(id) == "string" then ids[id] = true end
			end
			for _, track in animator:GetPlayingAnimationTracks() do
				if track.Animation and ids[track.Animation.AnimationId] then track:Stop(0) end
			end
		end
		if actor.Destroyed or hum.Health <= 0 or not rig:IsDescendantOf(workspace) then return end
		local shiftLock = require(ReplicatedStorage.Systems.Player.Game.SmoothShiftLock)
		hum.AutoRotate = not shiftLock:IsEnabled()
		actor.Moving = nil
		if actor.AnimationType == false or rig:GetAttribute("Ragdolling") then return end
		local prefix = actor.AnimationType or (hum.Health - (hum:GetAttribute("FakeDamage") or 0) <= hum.MaxHealth / 2 and "Injured" or "")
		local root = rig.PrimaryPart
		local moving = root and Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude > 0.5
		local name = moving and (Sprinting.IsSprinting and "Run" or "Walk") or "Idle"
		local track = actor.Animations and actor.Animations[prefix .. name]
		if track and not track.IsPlaying then track:Play(0.1) end
	end;

	function u77.lcl_SetGrabSprintDisabled(_, actor, disabled)
		actor.Cache = actor.Cache or {}
		if disabled then
			actor.Cache.AzureGrabResumeSprint = actor.Cache.AzureGrabResumeSprint or Sprinting.IsSprinting
		end
		Network:FireConnection("DisableSprinting", "AzureGrab", disabled)
		if disabled then

			if Sprinting.__speedMultiplier then
				TweenService:Create(Sprinting.__speedMultiplier, TweenInfo.new(0), {Value = 1}):Play()
			end
			if Sprinting.__FOVMultiplier then
				TweenService:Create(Sprinting.__FOVMultiplier, TweenInfo.new(0.1), {Value = 1}):Play()
			end
		end
		if not disabled then
			local resumeMobile = actor.Cache.AzureGrabResumeSprint
			actor.Cache.AzureGrabResumeSprint = nil
			if Sprinting.CanSprint and Sprinting.BindsEnabled then
				if Device:GetPlayerDevice() == "Mobile" then
					if resumeMobile and not Sprinting.IsSprinting and Sprinting.__sprintHandler then
						Sprinting.__sprintHandler("Sprinting", Enum.UserInputState.Begin)
					end
				else
					Sprinting:SyncHeldKey()
				end
			end
		end
	end;

	function u77.lcl_SetGrabAbilityLocks(p299, p300, u301, lockSlash)

		task.defer(function()

			for _, v in ipairs({ "Sow", "Blossom", "Unravel" }) do
				Util:ToggleLockForAbilityIcon(v, "AzureGrab", u301);
			end;
			Util:ToggleLockForAbilityIcon("Slash", "AzureGrab", u301 and lockSlash == true);
		end);
	end;

	function u77.lcl_SetGrabStaminaRegenReduction(p302, p303, p304)

		if p304 then
			if p303.Cache.AzureGrabStaminaGain == nil then
				p303.Cache.AzureGrabStaminaGain = Sprinting.StaminaGain or 20;
			end;

			Sprinting.StaminaGain = p303.Cache.AzureGrabStaminaGain * 0.25;
		elseif p303.Cache.AzureGrabStaminaGain ~= nil then
			Sprinting.StaminaGain = p303.Cache.AzureGrabStaminaGain;
			p303.Cache.AzureGrabStaminaGain = nil;
		end;

		if not p304 then
			p303.Cache.AzureGrabConnected = nil;
		end;
	end;

	function u77.lcl_RegisterSeeker(p305, p306, p307)

		p306.State.ActiveSeekers = p306.State.ActiveSeekers or {};
		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = true;
		Part.CanTouch = true;
		Part.Transparency = u3 and 0.9 or 1;
		Part.Size = Vector3.new(8, 8, 8);
		Part.Anchored = true;
		Part.Name = "SeekerHoverHitbox";
		Part.Parent = workspace.Map.Ingame;
		Part.Shape = Enum.PartType.Ball;
		Part.CFrame = p307.CFrame;
		Part:SetAttribute("UUID", p307.UUID);
		p306.State.ActiveSeekers[p307.UUID] = {
			Selectable = false,
			HoverHitbox = Part
		};
	end;

	function u77.lcl_UnregisterSeeker(p308, p309, p310)
		p309.State.ActiveSeekers = p309.State.ActiveSeekers or {};
		local v311 = p309.State.ActiveSeekers[p310.UUID];

		if v311 then
			v311.HoverHitbox:Destroy();
			table.clear(v311);
			p309.State.ActiveSeekers[p310.UUID] = nil;
		end;
	end;

	function u77.lcl_CreateGolemStatueHighlight(p312, p313, p314)
		local Highlight = Instance.new("Highlight");
		Highlight.FillTransparency = 0.9;
		Highlight.OutlineTransparency = 0.7;
		Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
		Highlight.FillColor = Color3.new(0.341176, 0.12549, 0.384314);
		Highlight.Parent = p314;

		return Highlight;
	end;

	function u77.lcl_ToggleStatueHighlight(p315, p316, p317, p318)
		p317.FillTransparency = p318 and 0.1 or 0.9;
		p317.OutlineTransparency = p318 and 0.1 or 0.7;
		local v319;

		if p318 then
			v319 = Color3.new(0.701961, 0, 1);
		else
			v319 = Color3.new(0.341176, 0.12549, 0.384314);
		end;

		p317.FillColor = v319;
	end;

	function u77.lcl_CreateGolem(p320, p321, p322)

		if not p321.State.Golems then
			return;
		end;

		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = true;
		Part.CanTouch = true;
		Part.Transparency = u3 and 0.9 or 1;
		Part.Size = Vector3.new(8, 8, 8);
		Part.Anchored = true;
		Part.Name = "GolemHoverHitbox";
		Part.Parent = workspace.Map.Ingame;
		Part.Shape = Enum.PartType.Ball;
		Part.CFrame = p322.CFrame;
		Part:SetAttribute("UUID", p322.UUID);
		p321.State.Golems[p322.UUID] = {
			Selectable = false,
			HoverHitbox = Part,
			Lifetime = p322.Lifetime,
			RemainingLifetime = p322.RemainingLifetime or p322.Lifetime
		};
		updateGolemLifetimeBar(p321);
		AnimationSupport.Track(p321, "GolemSpawn"):Play();
		Util:ApplyCameraShake(0.25, 4.8);
		p321.Behavior:EnableStomping(p321);
		local MassInfectionShockwaveVignette = p321.Config.Instances.MassInfectionShockwaveVignette;
		local u323;

		if MassInfectionShockwaveVignette then
			u323 = MassInfectionShockwaveVignette:Clone();
		else
			u323 = MassInfectionShockwaveVignette;
		end;

		u323.Name = "AZURELONGSHINE";
		u323.Parent = p321.Player.PlayerGui;
		local u324 = u323:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u324.ImageTransparency = 1;
			TweenService:Create(u324, TweenInfo.new(4.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(4.8, function()

				TweenService:Create(u324, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(5.8, function()

				u323:Destroy();
			end);
		end;
	end;

	function u77.lcl_UpdateGolemLifetime(p325, p326, p327, p328)

		local v329 = p326.State.Golems and p326.State.Golems[p327];

		if not v329 then
			return;
		end;

		v329.RemainingLifetime = p328;

		if p327 == p326.State.ControllingGolem then
			v329.LifetimeStartedAt = os.clock();
		else
			v329.LifetimeStartedAt = nil;
		end;

		updateGolemLifetimeBar(p326);
	end;

	function u77.lcl_DestroyGolem(p330, p331, p332)

		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p331, false);
		local v333 = p331.State.Golems[p332];

		if not v333 then
			return;
		end;

		if v333.HoverHitbox then
			v333.HoverHitbox:Destroy();
		end;

		if v333.Highlight then
			v333.Highlight:Destroy();
			v333.Highlight = nil;
		end;

		p331.State.Golems[p332] = nil;
		table.clear(v333);

		if not next(p331.State.Golems) then
			p331.Behavior.Abilities.Unravel.ChargeDuration = nil;
			p331.Behavior.Abilities.Unravel.CurrentRecharge = nil;
			p331.Behavior.Abilities.Unravel.RechargeInverted = nil;
			p331.Behavior.Abilities.Unravel.RechargePaused = nil;
		end;

		local MassInfectionShockwaveVignette = p331.Config.Instances.MassInfectionShockwaveVignette;
		local u334;

		if MassInfectionShockwaveVignette then
			u334 = MassInfectionShockwaveVignette:Clone();
		else
			u334 = MassInfectionShockwaveVignette;
		end;

		u334.Name = "AZUREQUICKSHINE";
		u334.Parent = p331.Player.PlayerGui;
		local u335 = u334:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u335.ImageTransparency = 1;
			TweenService:Create(u335, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u335, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u334:Destroy();
			end);
		end;
	end;

	function u77.lcl_ControlGolem(p336, u337, p338, p339, p340, p341, p342)

		local v343 = u337.State.Golems[p338];

		if not v343 then
			return;
		end;

		v343.RemainingLifetime = p340 or v343.RemainingLifetime;
		local v344;

		if p341 == false then
			v344 = nil;
		else
			v344 = os.clock();
		end;

		v343.LifetimeStartedAt = v344;
		v343.Statue = nil;

		if v343.Highlight then
			v343.Highlight:Destroy();
			v343.Highlight = nil;
		end;

		if p339 then
			Util:ToggleLockForAbilityIcon("Unravel", "PowerGolem", true);
		else
			u337.Behavior.Abilities.Unravel.Name = "Burrowing";
			u337.Behavior.Abilities.Unravel.Icon = "rbxassetid://118807424032527";
		end;

		u337.Behavior.Abilities.Slash.Name = "Pummeling";
		u337.Behavior.Abilities.Slash.Icon = "rbxassetid://140315649585204";
		u337.Behavior.Abilities.Sow.Name = "Blooming";
		u337.Behavior.Abilities.Sow.Icon = "rbxassetid://137117538410289";
		u337.Behavior.Abilities.Blossom.Name = "Unearthing";
		u337.Behavior.Abilities.Blossom.Icon = "rbxassetid://93057344813136";
		setAbilityIconVisible(u337, "Grab", false);
		Util:ToggleLockForAbilityIcon("Grab", "Golem", true);
		u337.Cache.CachedStaminaData = {
			Stamina = Sprinting.Stamina,
			MaxStamina = Sprinting.MaxStamina
		};
		u337.Cache.LastStamina = Sprinting.Stamina;
		local Stamina = u337.Config.Golem.Stamina;
		local v345 = v343.LastExited or 0;
		local v346 = (v343.LastStamina or 40) + (os.clock() - v345) * u337.Config.Golem.StaminaGainIdle;
		local v347 = math.clamp(v346, 0, Stamina);
		Sprinting.MaxStamina = Stamina;
		Sprinting.Stamina = v347;

		if p342 == nil then
			TweenService:Create(Util:CreateCameraOffset(u337.Rig, Vector3.new(0, 0, 0), "Golem"), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 4, 0)
			}):Play();
		else
			local u348 = p342.Position + Vector3.new(0, 1.5, 0);
			local u349 = Util:CreateCameraOffset(u337.Rig, Vector3.new(0, 0, 0), "Golem");
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play();
			local u350 = nil;
			u350 = RunService.RenderStepped:Connect(function(p351)

				local Value = NumberValue.Value;
				u349.Value = (u337.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(u348):Lerp(Vector3.new(0, 4, 0), NumberValue.Value);

				if Value >= 1 then
					u350:Disconnect();
				end;
			end);
		end;

		local MassInfectionShockwaveVignette = u337.Config.Instances.MassInfectionShockwaveVignette;
		local u352;

		if MassInfectionShockwaveVignette then
			u352 = MassInfectionShockwaveVignette:Clone();
		else
			u352 = MassInfectionShockwaveVignette;
		end;

		u352.Name = "AZUREQUICKSHINE";
		u352.Parent = u337.Player.PlayerGui;
		local u353 = u352:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u353.ImageTransparency = 1;
			TweenService:Create(u353, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u353, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u352:Destroy();
			end);
		end;

		u337.State.ControllingGolem = p338;
		u337.AnimationType = "Golem";
		updateGolemLifetimeBar(u337);
	end;

	function u77.lcl_ReleaseGolem(p354, u355, p356, p357, p358, p359, p360)

		local v361 = u355.State.Golems[p356];

		if not v361 then
			return;
		end;

		v361.HoverHitbox.CFrame = p358;
		v361.Statue = p357;
		v361.Highlight = __pcallMethod("lcl_CreateGolemStatueHighlight", u355, p357);
		v361.RemainingLifetime = p359 or v361.RemainingLifetime;
		v361.LifetimeStartedAt = nil;
		v361.LastExited = os.clock();
		v361.LastStamina = Sprinting.Stamina;
		u355.Behavior.Abilities.Unravel.Name = "Inflorescence";
		u355.Behavior.Abilities.Unravel.Icon = "rbxassetid://109425766636886";
		u355.Behavior.Abilities.Slash.Name = "Perforating";
		u355.Behavior.Abilities.Slash.Icon = "rbxassetid://123556520269026";
		u355.Behavior.Abilities.Sow.Name = "Seeker Bulb";
		u355.Behavior.Abilities.Sow.Icon = "rbxassetid://109787679155717";
		u355.Behavior.Abilities.Blossom.Name = "Stigmatize";
		u355.Behavior.Abilities.Blossom.Icon = "rbxassetid://117545955019424";
		local v362 = u355.Cache.CachedStaminaData or {};
		local v363 = v362.MaxStamina or u355.Config.MaxStamina;
		local v364 = math.clamp(v362.Stamina or (u355.Cache.LastStamina or v363), 0, v363);
		Sprinting.MaxStamina = v363;
		Sprinting.Stamina = v364;

		if p360 == nil then
			TweenService:Create(Util:CreateCameraOffset(u355.Rig, Vector3.new(0, 4, 0), "Golem", 0.75), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
		else
			local u365 = p360.Position + Vector3.new(0, 1.5, 0);
			local u366 = Util:CreateCameraOffset(u355.Rig, Vector3.new(0, 0, 0), "Golem");
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play();
			local u367 = nil;
			u367 = RunService.RenderStepped:Connect(function(p368)

				local Value = NumberValue.Value;
				u366.Value = (u355.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(u365 + Vector3.new(0, 4, 0)):Lerp(Vector3.new(0, 0, 0), NumberValue.Value);

				if Value >= 1 then
					u367:Disconnect();
				end;
			end);
		end;

		Util:ToggleLockForAbilityIcon("Grab", "Golem", false);
		setAbilityIconVisible(u355, "Grab", true);
		local v369 = u4 and u4:FindFirstChild("PlayerGui");

		if v369 then
			v369 = v369:FindFirstChild("MainUI");
		end;

		if v369 then
			v369 = v369:FindFirstChild("AbilityContainer");
		end;

		if v369 then
			v369 = v369:FindFirstChild("Grab");
		end;

		if v369 then
			u355.Cache.HiddenAbilityIconSizes = u355.Cache.HiddenAbilityIconSizes or {};
			local HiddenAbilityIconSizes = u355.Cache.HiddenAbilityIconSizes;

			if HiddenAbilityIconSizes.Grab then
				v369.Size = HiddenAbilityIconSizes.Grab;
				HiddenAbilityIconSizes.Grab = nil;
			end;

			v369.Visible = true;
		end;

		u355.State.ControllingGolem = nil;
		u355.AnimationType = nil;
		updateGolemLifetimeBar(u355);
		local MassInfectionShockwaveVignette = u355.Config.Instances.MassInfectionShockwaveVignette;
		local u370;

		if MassInfectionShockwaveVignette then
			u370 = MassInfectionShockwaveVignette:Clone();
		else
			u370 = MassInfectionShockwaveVignette;
		end;

		u370.Name = "AZUREQUICKSHINE";
		u370.Parent = u355.Player.PlayerGui;
		local u371 = u370:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u371.ImageTransparency = 1;
			TweenService:Create(u371, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u371, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u370:Destroy();
			end);
		end;
	end;

	function u77.lcl_OnHomingStopped(p372, p373)
		p373.LookFlag = nil;
		p373.Cache.HomingInstances = nil;
	end;

	function u77.lcl_OnHomingStart(p374, u375)

		local Attachment = Instance.new("Attachment", u375.Rig.PrimaryPart);
		local u376 = u375.Config.Instances.HomingLooker:Clone();
		u376.Attachment0 = Attachment;
		u376.CFrame = u375.Rig.PrimaryPart.CFrame;
		u376.Parent = u375.Rig.PrimaryPart;
		local u377 = Util:CreateFOVMultiplier(u375.Player, 1, "ScopeAzure");
		TweenService:Create(u377, TweenInfo.new(1.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play();
		u375.LookFlag = true;
		local facingToken = {};
		u375.Cache.AzureFacingToken = facingToken;
		u375.Rig:SetAttribute("AzureGrabFacing", true);
		u375.Rig.Humanoid.AutoRotate = false;
		u375.Rig:SetAttribute("DirectionalMovementDisabled", true);
		task.spawn(function()

			local u378 = Util:CreateCameraOffset(u375.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming");
			TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(-2.5, 1, 0)
			}):Play();
			u375.Cache.AzureHoldRenderToken = facingToken;
			RunService:BindToRenderStep("AzureCameraUpdateHoming", Enum.RenderPriority.Camera.Value + 2, function()
				if u375.Cache.AzureFacingToken ~= facingToken then return end;

				local LookVector = workspace.CurrentCamera.CFrame.LookVector;
				local v379 = Vector3.new(LookVector.X, 0, LookVector.Z);

				if v379.Magnitude < 0.001 or v379 ~= v379 then
					return;
				end;

				u376.CFrame = CFrame.new(u375.Rig.PrimaryPart.Position, u375.Rig.PrimaryPart.Position + v379);
			end);

			while u375.LookFlag and u375.Cache.AzureFacingToken == facingToken and u375.Rig:IsDescendantOf(workspace) do
				RunService.Heartbeat:Wait();
			end;

			if u375.Cache.AzureHoldRenderToken == facingToken then
				RunService:UnbindFromRenderStep("AzureCameraUpdateHoming");
				u375.Cache.AzureHoldRenderToken = nil;
			end;
			if u375.Cache.AzureFacingToken ~= facingToken then
				Attachment:Destroy(); u376:Destroy(); u378:Destroy(); u377:Destroy();
				return;
			end;
			u375.Cache.AzureFacingToken = nil;
			TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
			TweenService:Create(u377, TweenInfo.new(0.3), {
				Value = 1
			}):Play();
			task.delay(0.3, function()

				u378:Destroy();
				u377:Destroy();
			end);
			RunService:UnbindFromRenderStep("AzureCameraUpdateHoming");
			Attachment:Destroy();
			u376:Destroy();
			u375.Rig:SetAttribute("AzureGrabFacing", nil);
			local humanoid = u375.Rig:FindFirstChildOfClass("Humanoid");
			if humanoid then humanoid.AutoRotate = true end;
			u375.Rig:SetAttribute("DirectionalMovementDisabled", nil);
		end);
	end;

	function u77.lcl_InitHomingUI(p380, p381, p382)

		local v383 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

		for _, descendant in pairs(p382:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				local v384 = {
					ImageTransparency = descendant.ImageTransparency
				};
				descendant.ImageTransparency = 1;
				TweenService:Create(descendant, v383, v384):Play();
			elseif descendant:IsA("TextLabel") then
				local v385 = {
					TextTransparency = descendant.TextTransparency,
					TextStrokeTransparency = descendant.TextStrokeTransparency
				};
				descendant.TextTransparency = 1;
				descendant.TextStrokeTransparency = 1;
				TweenService:Create(descendant, v383, v385):Play();
			end;
		end;
	end;

	function u77.lcl_UpdateHomingUI(p386, p387, p388, p389)
		local v390 = math.clamp(p389, 0, 1);
		local RingFrame = p388.RingFrame;
		local LeftFill = RingFrame.LeftClip.LeftFill;
		local RightFill = RingFrame.RightClip.RightFill;
		local UIGradient = LeftFill.UIGradient;
		local UIGradient2 = RightFill.UIGradient;
		local v391 = v390 * 360;

		if v390 <= 0 then
			LeftFill.Visible = false;
			RightFill.Visible = false;

			return;
		end;

		RightFill.Visible = true;

		if v391 <= 180 then
			LeftFill.Visible = false;
			UIGradient2.Enabled = true;
			UIGradient2.Rotation = v391;

			return;
		end;

		UIGradient2.Enabled = true;
		UIGradient2.Rotation = 180;
		LeftFill.Visible = true;
		UIGradient.Enabled = true;
		UIGradient.Rotation = v391;
	end;

	function u77.lcl_DestroyHomingUI(p392, p393, p394)

		local v395 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In);

		for _, descendant in pairs(p394:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				TweenService:Create(descendant, v395, {
					ImageTransparency = 1
				}):Play();
			elseif descendant:IsA("TextLabel") then
				TweenService:Create(descendant, v395, {
					TextTransparency = 1,
					TextStrokeTransparency = 1
				}):Play();
			end;
		end;

		game.Debris:AddItem(p394, 0.6);
	end;

	function u77.lcl_StartMouseTracking(p396, p397)

		local Attachment = Instance.new("Attachment");
		local Attachment2 = Instance.new("Attachment");
		local v398 = p397.Config.Instances.TrajectoryBeam:Clone();
		local v399 = p397.Config.Instances.TrajectoryTarget:Clone();
		local Grab = resolveAzureGrabConfig(p397);
		local ThrowVelocity = Grab.ThrowVelocity;
		local v400 = workspace.Gravity * Grab.GravityCoefficient;
		local v401 = RaycastParams.new();
		v401.RespectCanCollide = true;
		v401.CollisionGroup = "Killers";
		v401.FilterType = Enum.RaycastFilterType.Exclude;
		v401.FilterDescendantsInstances = workspace.Players:GetDescendants();
		Attachment2.Parent = workspace.Terrain;
		v398.Parent = workspace.Map.Ingame;
		v399.Parent = workspace.Map.Ingame;
		v398.Attachment0 = Attachment;
		v398.Attachment1 = Attachment2;
		local v402 = {};
		local v403 = 0;

		for _, descendant in ipairs(p397.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") then
				table.insert(v402, descendant);
			end;
		end;

		local v404 = 0;

		while p397.State and p397.State.TrackingMousePosition do
			if p397.State.MousePosition then
				local v405 = p397.State.GrabbedRoot or p397.Rig.PrimaryPart;
				if not v405 or not v405.Parent then break end;
				local _, v406, v407, v408, v409 = getTrajectoryPoints(Vector3.new(0, 1, 0) * -v400, (p397.State.MousePosition or Vector3.new(0, 0, 1)).Unit * ThrowVelocity, v405.CFrame.Position, v401);
				local v410 = math.max(0, 0.75 - v404);
				v404 = v404 + math.clamp(v403 * 2, 0, v410);
				Attachment.Parent = v405;
				v398.CurveSize0 = v406;
				v398.CurveSize1 = v407;
				Attachment.CFrame = Attachment.Parent.CFrame:inverse() * v408;
				Attachment2.CFrame = Attachment2.Parent.CFrame:inverse() * v409;
				v399:PivotTo(v409);
				v403 = task.wait();
			else
				task.wait();
			end;
		end;

		spawn(function()
			for _ = 1, 16 do
				task.wait();
			end;
		end);
		Attachment:Destroy();
		Attachment2:Destroy();
		v398:Destroy();
		v399:Destroy();
	end;

	function u77.cl_UpdateFlowers(p411, u412, p413, p414)

		local function createOneFlower(p415)

			local u416 = u412.Config.Instances.InfectionFlower:Clone();
			local v417 = math.random(0, 1);
			local v418 = v417 == 0 and -1 or v417;
			local v419 = p415:FindFirstChild("Torso") or p415:FindFirstChild("UpperTorso");

			if v419 ~= nil then
				local v420 = CFrame.new((math.random() - 0.5) * v419.Size.X, (math.random() - 0.5) * v419.Size.Y, v418 * v419.Size.Z / 2) * CFrame.Angles(v418 == -1 and -1.5707963267948966 or 1.5707963267948966, 0, 0) * CFrame.Angles(0, math.random() * 2 * 3.141592653589793, 0);
				local NumberValue = Instance.new("NumberValue");
				NumberValue.Name = "SizeValue";
				NumberValue:GetPropertyChangedSignal("Value"):Connect(function()

					u416:ScaleTo((math.max(NumberValue.Value, 0.01)));
				end);
				NumberValue.Value = 0.01;
				NumberValue.Parent = u416;
				local Weld = Instance.new("Weld");
				Weld.C0 = v420;
				Weld.Part0 = v419;
				Weld.Part1 = u416.PrimaryPart;
				Weld.Parent = u416.PrimaryPart;

				for _, descendant in pairs(u416:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant ~= u416.PrimaryPart then
						local Weld2 = Instance.new("Weld");
						Weld2.C0 = u416.PrimaryPart.CFrame:ToObjectSpace(descendant.CFrame);
						Weld2.Part0 = u416.PrimaryPart;
						Weld2.Part1 = descendant;
						Weld2.Parent = descendant;
						descendant.Anchored = false;
					end;
				end;

				u416.PrimaryPart.Anchored = false;
				u416.Parent = p415;
				TweenService:Create(NumberValue, TweenInfo.new(0.5), {
					Value = 0.6
				}):Play();

				return {
					Character = p415,
					FlowerModel = u416,
					FlowerSize = NumberValue,
					FlowerWeld = Weld
				};
			end;
		end;

		local function deleteOneFlower(p421)

			local v422 = u412.State.FlowersGenerated[p421];

			if v422 == nil then
				return;
			end;

			local u423 = v422.Flowers[1];

			if u423 == nil then
				return;
			end;

			TweenService:Create(u423.FlowerSize, TweenInfo.new(1), {
				Value = 0
			}):Play();
			task.delay(1, function()

				u423.FlowerModel:Destroy();
			end);
			table.remove(v422.Flowers, 1);
			v422.Count = v422.Count - 1;
		end;

		local function deleteAllFlowers(p424)

			local v425 = u412.State.FlowersGenerated[p424];

			if v425 == nil then
				return;
			end;

			for _ = #v425.Flowers, 1, -1 do
				deleteOneFlower(p424);
			end;
		end;

		local v426 = u412.State.FlowersGenerated[p413];

		if v426 == nil then
			v426 = {
				Count = 0,
				Flowers = {}
			};
			u412.State.FlowersGenerated[p413] = v426;
		end;

		if p414 ~= v426.Count then
			if p414 < v426.Count then
				for _ = #v426.Flowers, p414 + 1, -1 do
					deleteOneFlower(p413);
				end;
			elseif v426.Count < p414 then
				for _ = 1, p414 - v426.Count do
					local v427 = createOneFlower(p413);
					table.insert(v426.Flowers, v427);
					v426.Count = v426.Count + 1;
				end;
			end;
		end;

		if v426.Count == 0 then
			u412.State.FlowersGenerated[p413] = nil;
		end;
	end;

	function u77.lcl_HighlightCharacterInReachForGrab(p428, p429, p430, p431)

		p429.State.HighlightedCharacters = p429.State.HighlightedCharacters or {};

		if p429.State.HighlightedCharacters[p430] then
			return;
		end;

		if p430:GetAttribute("Undetectable") == true then
			return;
		end;

		local Highlight = Instance.new("Highlight");
		Highlight.Name = "AzureReachHighlight";
		Highlight.FillTransparency = 1;
		Highlight.FillColor = Color3.fromRGB(255, 0, 251);
		Highlight.OutlineTransparency = 0.5;
		Highlight.OutlineColor = Color3.fromRGB(255, 0, 251);
		Highlight.DepthMode = Enum.HighlightDepthMode.Occluded;
		Highlight.Parent = p430;
		p429.State.HighlightedCharacters[p430] = Highlight;
		local v432 = TweenService:Create(Highlight, TweenInfo.new(0.2), {
			FillTransparency = 0,
			OutlineTransparency = 0
		});
		v432:Play();
		v432.Completed:Connect(function(p433)

			if p433 == Enum.PlaybackState.Completed then
				TweenService:Create(Highlight, TweenInfo.new(0.4), {
					FillColor = Color3.fromRGB(0, 0, 0)
				}):Play();
				TweenService:Create(Highlight, TweenInfo.new(0.8), {
					FillTransparency = 0.75,
					OutlineTransparency = 0.5
				}):Play();
			end;
		end);
	end;

	function u77.lcl_RemoveHighlightCharacterInReachForGrab(p434, p435, p436, p437)

		p435.State.HighlightedCharacters = p435.State.HighlightedCharacters or {};
		local u438 = p435.State.HighlightedCharacters[p436];

		if u438 == nil then
			return;
		end;

		TweenService:Create(u438, TweenInfo.new(0.4), {
			FillTransparency = 1,
			OutlineTransparency = 1
		}):Play();
		task.delay(0.4, function()

			u438:Destroy();
		end);
		p435.State.HighlightedCharacters[p436] = nil;
	end;

	function u77.lcl_StartGrabAiming(p439, u440)

		local Attachment = Instance.new("Attachment", u440.Rig.PrimaryPart);
		local u441 = u440.Config.Instances.HomingLooker:Clone();
		u441.PrimaryAxisOnly = false;
		u441.Responsiveness = 200;
		u441.Attachment0 = Attachment;
		u441.CFrame = u440.Rig.PrimaryPart.CFrame;
		u441.Parent = u440.Rig.PrimaryPart;
		u440.State.GrabAimingSequence = true;
		local facingToken = {};
		u440.Cache.AzureFacingToken = facingToken;
		u440.Rig:SetAttribute("AzureGrabFacing", true);
		local lastAimSent = -math.huge;
		u440.State.HighlightedCharacters = u440.State.HighlightedCharacters or {};
		local u442 = Util:CreateFOVMultiplier(u440.Player, 1, "AzureScopeGrab");
		TweenService:Create(u442, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play();
		u440.LookFlag = true;
		u440.Rig.Humanoid.AutoRotate = false;
		task.spawn(function()

			local u443 = Util:CreateCameraOffset(u440.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming");
			TweenService:Create(u443, TweenInfo.new(0.55, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Value = Vector3.new(2.5, 1, 0)
			}):Play();

			for _, child in pairs(workspace.Players.Survivors:GetChildren()) do
				if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
					__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child, true);
				else
					__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child, true);
				end;
			end;
			if workspace:GetAttribute("FriendlyFire") then
				for _, child in pairs(workspace.Players.Killers:GetChildren()) do
					if child == u440.Rig then continue end
					if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
						__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child, true);
					else
						__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child, true);
					end;
				end;
			end

			u440.Cache.AzureAimRenderToken = facingToken;
			RunService:BindToRenderStep("AzureCameraUpdate", Enum.RenderPriority.Camera.Value + 5, function()
				if u440.Cache.AzureFacingToken ~= facingToken then return end;

				if not (u440.Rig and u440.Rig.PrimaryPart) then
					return;
				end;

				local LookVector = workspace.CurrentCamera.CFrame.LookVector;
				if os.clock() - lastAimSent >= 0.05 then
					lastAimSent = os.clock();
					Network:FireServerConnection(`{u440.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", LookVector);
				end;
				local v444 = Vector3.new(LookVector.X, 0, LookVector.Z);

				if v444.Magnitude < 0.001 or v444 ~= v444 then
					return;
				end;



				u441.CFrame = CFrame.lookAt(u440.Rig.PrimaryPart.Position, u440.Rig.PrimaryPart.Position + v444);

				for _, child in pairs(workspace.Players.Survivors:GetChildren()) do
					if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
						__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child);
					else
						__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child);
					end;
				end;
				if workspace:GetAttribute("FriendlyFire") then
					for _, child in pairs(workspace.Players.Killers:GetChildren()) do
						if child == u440.Rig then continue end
						if (u440.Rig:GetPivot().Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
							__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child);
						else
							__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child);
						end;
					end;
				end
			end);

			while u440.State.GrabAimingSequence == true and u440.Cache.AzureFacingToken == facingToken and u440.Rig:IsDescendantOf(workspace) do
				RunService.Heartbeat:Wait();
			end;

			if u440.Cache.AzureAimRenderToken == facingToken then
				RunService:UnbindFromRenderStep("AzureCameraUpdate");
				u440.Cache.AzureAimRenderToken = nil;
			end;
			if u440.Cache.AzureFacingToken ~= facingToken then
				Attachment:Destroy(); u441:Destroy(); u443:Destroy(); u442:Destroy();
				return;
			end;
			u440.Cache.AzureFacingToken = nil;
			for i, _ in pairs(u440.State.HighlightedCharacters) do
				__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, i);
			end;

			TweenService:Create(u443, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
			TweenService:Create(u442, TweenInfo.new(0.3), {
				Value = 1
			}):Play();
			task.delay(0.5, function()

				u443:Destroy();
				u442:Destroy();
			end);
			RunService:UnbindFromRenderStep("AzureCameraUpdate");
			Attachment:Destroy();
			u441:Destroy();
			u440.Rig:SetAttribute("AzureGrabFacing", nil);
			local humanoid = u440.Rig:FindFirstChildOfClass("Humanoid");
			if humanoid then humanoid.AutoRotate = true end;
		end);
	end;

	function u77.lcl_EndGrabAiming(p445, u446)
		u446.State.GrabAimingSequence = nil;

	end;

	function u77.lcl_StartGrabAimingBeamEffect(p447, u448)
		u448.State.GrabAimingBeam = true;
		local Attachment = Instance.new("Attachment");
		local Attachment2 = Instance.new("Attachment");
		local u449 = u448.Config.Instances.TrajectoryBeam:Clone();
		local v450 = u448.Config.Instances.TargetParticle and u448.Config.Instances.TargetParticle:Clone();
		local u451 = u448.Config.Instances.TrajectoryTarget:Clone();
		local Grab = resolveAzureGrabConfig(u448);
		local u452 = RaycastParams.new();
		u452.RespectCanCollide = true;
		u452.CollisionGroup = "Killers";
		u452.FilterType = Enum.RaycastFilterType.Exclude;
		u452.FilterDescendantsInstances = workspace.Players:GetDescendants();
		Attachment2.Parent = workspace.Terrain;
		u449.Parent = workspace.Map.Ingame;

		if v450 then
			v450.Parent = Attachment2;
		end;

		u451.Parent = workspace.Map.Ingame;
		u449.Attachment0 = Attachment;
		u449.Attachment1 = Attachment2;
		local BillboardGui = Instance.new("BillboardGui");
		BillboardGui.Name = "HomingScopeBillboard";
		BillboardGui.Adornee = u451;
		BillboardGui.Size = UDim2.new(2, 0, 2, 0);
		BillboardGui.StudsOffset = Vector3.new(0, 0.5, 0);
		BillboardGui.AlwaysOnTop = true;
		BillboardGui.LightInfluence = 0;
		BillboardGui.Parent = u451;
		local v453 = u448.Config.Instances.HomingScopeEffect:Clone();
		v453.BackgroundTransparency = 1;
		v453.Size = UDim2.new(1, 0, 1, 0);
		v453.Parent = BillboardGui;
		task.spawn(function()

			while u448.State.GrabAimingBeam ~= nil do
				local v454 = u448.State.GrabbedRoot or u448.Rig.PrimaryPart;



				if not v454 or not v454.Parent then
					break;
				end;

				local Position = v454.CFrame.Position;
				local v455 = workspace.CurrentCamera.CFrame.LookVector * Grab.HookRange;
				local v456 = workspace:Raycast(Position, v455, u452);
				local v457;

				if v456 then
					v457 = v456.Position;
				else
					v457 = Position + v455;
				end;

				local Rotation = CFrame.lookAt(v457, Position).Rotation;
				Attachment.Parent = v454;
				Attachment.CFrame = CFrame.new(0, 0, 0);
				Attachment2.CFrame = CFrame.new(v457) * Rotation;
				u451:PivotTo(CFrame.new(v457) * Rotation);
				task.wait();
			end;

			Attachment:Destroy();
			Attachment2:Destroy();
			u449:Destroy();
			u451:Destroy();
		end);
	end;

	function u77.lcl_EndGrabAimingBeamEffect(p458, u459)
		u459.State.GrabAimingBeam = nil;
	end;

	function u77.lcl_ClearRemoveAllFlowers(p460, p461)

		local FlowersGenerated = p461.State.FlowersGenerated;

		if FlowersGenerated == nil then
			return;
		end;

		for i, _ in pairs(FlowersGenerated) do
			u77:cl_UpdateFlowers(p461, i, 0);
		end;
	end;

	function u77.cl_ListenForCrackRoots(p462, u463, u464)

		local CrackVisualiserOptions = u463.Config.CrackVisualiserOptions;
		local u465 = {};
		local u466 = {};
		local u467 = true;

		for i, v in pairs(u5) do
			if CrackVisualiserOptions[i] == nil then
				CrackVisualiserOptions[i] = v;
			end;
		end;

		local function onChildAdded(p468)

			if u465[p468] then
				return;
			end;

			u465[p468] = true;
			local DivotSize = CrackVisualiserOptions.DivotSize;

			for i = 0, p468.Size.Z, DivotSize / 2 do
				for i2 = -1, 1, 2 do
					local v469 = DivotSize * getRandomScaleVector(CrackVisualiserOptions.DivotSizeDeviance);
					local Part = Instance.new("Part");
					local v470 = p468.Size.X * CrackVisualiserOptions.WidthMultiplier;
					local v471 = v470 * i2 * 0.75 + Random.new():NextNumber(-v470 * CrackVisualiserOptions.WidthDeviance, v470 * CrackVisualiserOptions.WidthDeviance);
					local v472 = CFrame.new(v471, -CrackVisualiserOptions.DivotDepth, -i + p468.Size.Z / 2);
					local AwayRotation = CrackVisualiserOptions.AwayRotation;
					local AwayRotationDeviance = CrackVisualiserOptions.AwayRotationDeviance;
					local fromAxisAngle = CFrame.fromAxisAngle;
					local v473 = p468.CFrame.RightVector * i2;
					local v474 = Random.new():NextNumber(AwayRotation - AwayRotationDeviance, AwayRotation + AwayRotationDeviance);
					local v475 = fromAxisAngle(v473, (math.rad(v474))) * getRandomRotationCF(CrackVisualiserOptions.RandomRotation);

					if CrackVisualiserOptions.Tweens and CrackVisualiserOptions.TweenConfig then
						Part.CFrame = p468.CFrame * v472 * getRandomRotationCF(360) - p468.CFrame.YVector * 3;
						TweenService:Create(Part, CrackVisualiserOptions.TweenConfig, {
							Size = v469,
							CFrame = p468.CFrame * v472 * v475
						}):Play();
					else
						Part.CFrame = p468.CFrame * v472 * v475;
						Part.Size = v469;
					end;

					Part.CanCollide = false;
					Part.CanQuery = false;
					Part.CanTouch = false;
					Part.Material = p468.Material;
					Part.Color = p468.Color;
					Part.Anchored = true;
					Part.Parent = workspace.Map;
					table.insert(u466, Part);

					if CrackVisualiserOptions.TimeInterval > 0 then
						task.wait(CrackVisualiserOptions.TimeInterval);
					end;

					if not u464.Parent then
						break;
					end;
				end;
			end;
		end;

		u464.ChildAdded:Connect(onChildAdded);

		for _, child in u464:GetChildren() do
			onChildAdded(child);
		end;

		task.spawn(function()

			local v476 = tostring(u464) .. "SpeedMultiplier";

			while true do
				while true do
					if not u467 then
						return;
					end;

					local Character = u4.Character;

					if (tostring(Character.Parent) ~= "Survivors" and not workspace:GetAttribute("FriendlyFire")) or not Util:IsAlive(Character) then
						break;
					end;

					local SpeedMultipliers = Character:FindFirstChild("SpeedMultipliers");

					if SpeedMultipliers then
						local v477 = OverlapParams.new();
						v477.FilterType = Enum.RaycastFilterType.Include;
						v477.FilterDescendantsInstances = { Character.PrimaryPart };
						local v478 = false;

						for i, _ in pairs(u465) do
							if #workspace:GetPartsInPart(i, v477) > 0 then
								v478 = true;
								break;
							end;
						end;

						if v478 then
							if not SpeedMultipliers:FindFirstChild(v476) then
								Util:CreateSpeedMultiplier(Character, u463.Config.GolemFissure.VictimSpeedMult, v476);
							end;
						elseif SpeedMultipliers:FindFirstChild(v476) then
							SpeedMultipliers:FindFirstChild(v476):Destroy();
						end;

						task.wait(0.016666666666666666);

						if not u467 and SpeedMultipliers:FindFirstChild(v476) then
							SpeedMultipliers:FindFirstChild(v476):Destroy();
						end;
					else
						task.wait();
					end;
				end;

				task.wait();
			end;
		end);
		u464.AncestryChanged:Connect(function()

			u467 = nil;

			for _, v in ipairs(u466) do
				if CrackVisualiserOptions.Tweens and CrackVisualiserOptions.TweenConfig then
					TweenService:Create(v, CrackVisualiserOptions.TweenConfig, {
						Size = Vector3.new(0, 0, 0)
					}):Play();
					Debris:AddItem(v, 3);
				else
					v:Destroy();
				end;
			end;
		end);
	end;

	function u77.cl_OnHomingStart(p479, p480)

		if p480.Player == u4 then
			return;
		end;

		__playSound(p480, "GrabWarning", {
			RollOffMaxDistance = 100
		});
		local v481 = p480.Config.Instances.EyeGlintVFX:Clone();
		v481.Parent = p480.Rig.Head;
		v481.VFX:Emit(6);
		game.Debris:AddItem(v481, 2);
		local v482 = p480.Config.Instances.HomingSpotlightOthers:Clone();
		local v483 = {
			Angle = v482.Angle,
			Range = v482.Range,
			Color = v482.Color,
			Brightness = v482.Brightness
		};
		v482.Color = Color3.new(1, 1, 1);
		v482.Range = 0;
		v482.Angle = 0;
		v482.Brightness = 1;
		v482.Parent = p480.Rig.PrimaryPart;
		TweenService:Create(v482, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v483):Play();
		p480.Cache = p480.Cache or {};
		p480.Cache.HomeInstances = {
			SpotLight = v482
		};
	end;

	function u77.cl_OnHomingStopped(p484, p485)

		if p485.Player == u4 then
			return;
		end;

		local v486 = p485.Cache and p485.Cache.HomeInstances and p485.Cache.HomeInstances.SpotLight;

		if not v486 then
			return;
		end;

		TweenService:Create(v486, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Angle = 0,
			Brightness = 0,
			Range = 0
		}):Play();
		game.Debris:AddItem(v486, 0.9);
		table.clear(p485.Cache.HomeInstances);
		p485.Cache.HomeInstances = nil;
	end;

	function u77.cl_UpdateTentacleTrackingPart(p487, u488, u489)

		u488.State.GrabbedRoot = u489;
		local PreAnimation = RunService.PreAnimation;

		if u488.UpdateTentacleConnection then
			u488.UpdateTentacleConnection:Disconnect();
			u488.UpdateTentacleConnection = nil;
		end;

		if u488.BezierBoneTracker then
			u488.BezierBoneTracker:Destroy();
			u488.BezierBoneTracker = nil;
		end;

		local v490 = __pcallMethod("getTentacles", u488);

		if not v490 and u3 then
			warn("[Azure]: This Azure has no tentacles!");
		end;

		local v491 = __pcallMethod("getGrabbingTentacle", u488, v490);

		if v491 then
			local v492 = v491;

			while v491 do
				if v491:IsA("Bone") then
					v491.Transform = CFrame.identity;
				end;

				v491 = v491:FindFirstChildOfClass("Bone");
			end;

			v491 = v492;
		end;

		if not (u489 and v491) then
			if u3 then
				warn("[Azure]: Failed to get grabbing tentacle!");
			end;

			return;
		end;

		local Torso = u488.Rig:FindFirstChild("Torso");

		if not Torso then
			if u3 then
				warn("[Azure]: Failed to find Torso for tentacle tracking!");
			end;

			return;
		end;

		local CFrame2 = Torso.CFrame;
		local u493 = os.clock();
		local v494 = {};

		repeat
			table.insert(v494, v491);
			v491 = v491:FindFirstChildOfClass("Bone");
		until not v491;

		local u495 = Torso.Position - CFrame2.LookVector * 0.8 + CFrame2.UpVector * 0.4;
		local u496 = Torso.Position + CFrame2.RightVector * 1 * 7 + CFrame2.UpVector * 7 - CFrame2.LookVector * 4;
		local Position = u489.Position;
		u488.BezierBoneTracker = Util:BezierBoneTracking(v490, v494, u495, u496, Position, 1, 1);
		u488.UpdateTentacleConnection = PreAnimation:Connect(function(p497)

			if not u488.BezierBoneTracker then
				return;
			end;

			local CFrame3 = Torso.CFrame;
			u495 = Torso.Position - CFrame3.LookVector * 0.8 + CFrame3.UpVector * 0.4;
			u496 = Torso.Position + CFrame3.RightVector * 1 * 7 + CFrame3.UpVector * 7 - CFrame3.LookVector * 4;
			Position = u489.CFrame.Position;
			u488.BezierBoneTracker.StartPoint = u495;
			u488.BezierBoneTracker.ControlPoint = u496;
			u488.BezierBoneTracker.EndPoint = Position;
			local BezierBoneTracker = u488.BezierBoneTracker;
			local v498 = (os.clock() - u493) / 0.1;
			BezierBoneTracker.Time = math.clamp(v498, 0.1, 1);
		end);
		u488.Maid:Add(u488.UpdateTentacleConnection);
		u488.Maid:Add(u488.BezierBoneTracker);
	end;

	function u77.cl_OnThrown(p499, u500, u501)

		local PrimaryPart = u501.PrimaryPart;

		if not PrimaryPart then
			return;
		end;

		local u502 = u500.Config.Instances.ThrowWindVFX:Clone();
		u502.Parent = workspace.Terrain;
		u500.Cache = u500.Cache or {};
		u500.Cache.TrailVFXInstances = u500.Cache.TrailVFXInstances or {};
		u500.Cache.TrailVFXInstances[u501] = u502;
		u500.Maid:Add(u502);
		task.spawn(function()

			while u502.Parent and Util:IsAlive(u501) do
				local AssemblyLinearVelocity = PrimaryPart.AssemblyLinearVelocity;
				u502.WorldCFrame = CFrame.new(PrimaryPart.Position, PrimaryPart.Position - (AssemblyLinearVelocity.Magnitude <= 0.01 and Vector3.new(0, 1, 0) or AssemblyLinearVelocity));
				task.wait();
			end;

			if u500.Cache.TrailVFXInstances[u501] then
				local v503 = u500.Cache.TrailVFXInstances[u501];
				u500.Cache.TrailVFXInstances[u501] = nil;
				v503:Destroy();
			end;
		end);
	end;

	function u77.cl_OnThrowEnded(p504, p505, p506)
		if p505.Cache and (p505.Cache.TrailVFXInstances and p505.Cache.TrailVFXInstances[p506]) then
			local v507 = p505.Cache.TrailVFXInstances[p506];
			p505.Cache.TrailVFXInstances[p506] = nil;
			v507:Destroy();
		end;
	end;

	function u77.cl_CreateConstruct(p508, p509, p510)

		local _ = p509.Player == u4;
		local Type = p510.Type;

		if p510.UUID and clientDrawnConstructs[p510.UUID] then
			return;
		end;
		p510.Owner = p509.Player;
		local v511 = p509.Config.ClientConstructBehavior[Type];

		if not v511 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		local v512 = p509.Config.ConstructConfigs and p509.Config.ConstructConfigs[Type];

		if not v512 then
			warn((`[{script:GetFullName()}]: No server construct data for type: {Type}`));
		end;

		p510.Model = p509.Config.Instances[`{Type}Model`];

		for i, v in pairs(p509.Config.ClientConstructConfigs[Type]) do
			p510[i] = v;
		end;

		p510.Meta = v512 or {};
		v511.Create(p510);
		if p510.UUID then
			clientDrawnConstructs[p510.UUID] = true;

			local root = p510.Root;
			if typeof(root) == "Instance" then
				local uuid, constructType = p510.UUID, p510.Type;
				root.AncestryChanged:Connect(function(_, parent)
					if not parent and clientDrawnConstructs[uuid] then
						__pcallMethod("cl_DestroyConstruct", p509, { UUID = uuid, Type = constructType });
					end;
				end);
			end;
		end;

		if p509.Player == u4 and (p510.Type == "GroundBulb" or p510.Type == "Vine") then
			p509.State.ConstructCounts = p509.State.ConstructCounts or {};
			p509.State.ConstructCounts[p510.Type] = (p509.State.ConstructCounts[p510.Type] or 0) + 1;
			updateConstructCounters(p509);
		end;

		if p510.Type == "Seeker" and p509.Player == u4 then
			v511.CreateLocalUI(p510.UUID);
			__pcallMethod("lcl_RegisterSeeker", p509, p510);
		end;
	end;

	function u77.cl_ConstructEvent(p513, p514, p515, p516, ...)

		local Type = p515.Type;
		local v517 = p514.Config.ClientConstructBehavior[Type];

		if not v517 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		local v518 = v517[p516];

		if v518 then
			v518(p515.UUID, ...);
		else
			warn((`[{script:GetFullName()}]: No client construct event for {p516}`));
		end;

		local v519 = p514.Player == u4 and (p515.Type == "Seeker" and (p516 == "OnDetectedChanged" and p514.State.ActiveSeekers[p515.UUID]));

		if v519 then
			v519.Selectable = table.pack(...)[1] > 0;
		end;
	end;

	function u77.cl_DestroyConstruct(p520, p521, p522)

		local Type = p522.Type;
		local v523 = p521.Config.ClientConstructBehavior[Type];

		if not v523 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		v523.Destroy(p522.UUID);
		if p522.UUID then
			clientDrawnConstructs[p522.UUID] = nil;
		end;

		if p521.Player == u4 and (p522.Type == "GroundBulb" or p522.Type == "Vine") then
			p521.State.ConstructCounts = p521.State.ConstructCounts or {};
			p521.State.ConstructCounts[p522.Type] = math.max((p521.State.ConstructCounts[p522.Type] or 1) - 1, 0);
			updateConstructCounters(p521);
		end;

		if p522.Type == "Seeker" and p521.Player == u4 then
			__pcallMethod("lcl_UnregisterSeeker", p521, p522);
		end;
	end;

	function u77.cl_OnGroundExplode(p524, p525, p526, p527, p528)

		local v529 = p528 or 1;
		local SavedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel;
		local v530;

		if SavedQualityLevel == Enum.SavedQualitySetting.Automatic then
			v530 = 2;
		else
			local v531 = tonumber((3 + SavedQualityLevel.Value) / 13);
			v530 = math.floor(v531);
		end;

		for _ = 1, math.random(1, (math.floor((v530 or 0) / 2) + 1) * v529) do
			local Part = Instance.new("Part");
			local v532 = 2 + Random.new():NextNumber() * 1;
			local v533 = 1.5 + Random.new():NextNumber() * 1.5;
			local v534 = 2 + Random.new():NextNumber() * 1;
			Part.Size = Vector3.new(v532, v533, v534) * (v529 / 2 + 0.5);
			Part.CanCollide = false;
			Part.CanQuery = false;
			Part.CanTouch = false;
			Part.Color = p527.Color;
			Part.Material = p527.Material;
			Part.Transparency = p527.Transparency + 0.1;
			Part.CFrame = CFrame.new(p526);
			local v535 = math.random(-45, 45);
			local v536 = math.random(25, 75);
			Part.AssemblyLinearVelocity = Vector3.new(v535, v536, math.random(-45, 45)) * v529;
			local v537 = math.random(-45, 45);
			local v538 = math.random(-45, 45);
			Part.AssemblyAngularVelocity = Vector3.new(v537, v538, math.random(-45, 45)) * v529;
			Part.Parent = workspace;
			delay(1, function()

				TweenService:Create(Part, TweenInfo.new(0.5), {
					Transparency = 1
				}):Play();
			end);
			game:GetService("Debris"):AddItem(Part, 2);
		end;
	end;

	function u77.cl_StartRoots(p539, p540)
		p540.State.RootsFromGolem = {};
	end;

	function u77.cl_GREP(p541, p542, p543, p544, p545)

		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = false;
		Part.CanTouch = false;
		Part.AudioCanCollide = false;
		Part.Anchored = true;
		Part.Transparency = 1;
		Part.Size = p544;
		Part.CFrame = p543;
		local v546 = p542.Config.Instances.RootImages:GetChildren();
		local v547 = v546[math.random(1, #v546)]:Clone();
		v547.Transparency = 1;
		v547.Parent = Part;
		Part.Parent = workspace;
		TweenService:Create(v547, TweenInfo.new(0.3), {
			Transparency = 0
		}):Play();
		table.insert(p542.State.RootsFromGolem, p545 == true and 1 or #p542.State.RootsFromGolem + 1, Part);
	end;

	function u77.cl_HideAllRoots(p548, u549)

		task.spawn(function()

			local v550 = table.clone(u549.State.RootsFromGolem);
			u549.State.RootsFromGolem = nil;

			for i = #v550, 1, -1 do
				local v551 = v550[i];
				local v552 = v551 and v551:FindFirstChildOfClass("Decal");

				if v552 then
					TweenService:Create(v552, TweenInfo.new(0.3), {
						Transparency = 1
					}):Play();
				end;

				task.wait(0.016666666666666666);
				Debris:AddItem(v551, 1);
			end;
		end);
	end;

	function u77.cl_AnimateAzureStatue(p553, p554, u555, p556)

		local v557 = p556 == false and 1 or 0;
		local NumberValue = Instance.new("NumberValue");
		NumberValue.Value = p556 == false and 0 or 1;
		NumberValue:GetPropertyChangedSignal("Value"):Connect(function()

			u555:ScaleTo((math.max(NumberValue.Value, 0.01)));
		end);

		if p556 == true then
			TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = v557
			}):Play();

			return;
		end;

		TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Value = v557
		}):Play();
	end;

	function u77.EnableStomping(p558, p559)

		assert(p558, "must pass killerInfo as argument");
		local LocalPlayer = Players.LocalPlayer;

		if LocalPlayer ~= p559.Player then
			return;
		end;

		for i, v in pairs(p559.Animations) do
			if i:find("GolemWalk") then
				v.KeyframeReached:Connect(function(p560)

					if p560 == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.1, 0.2);
					end;
				end);
			elseif i:find("GolemRun") then
				v.KeyframeReached:Connect(function(p561)

					if p561 == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.2, 0.15);
					end;
				end);
			end;
		end;
	end;
end;

u77.Abilities = {
	Slash = {
		LayoutOrder = 1,
		Name = "Perforating",
		Icon = "rbxassetid://123556520269026",
		KeybindType = "MainAbility",
		Cooldown = 1.8,

		Callback = function(u562, p563)

			local Slash = u562.Config.Slash;
			("%*AzureCancel"):format(u562.Player.Name);

			if not RunService:IsServer() then
				if RunService:IsClient() then
					local v564 = p563 == nil and {
						IsGolem = false,
						IgnoreHit = false
					} or p563;

					if v564.IgnoreHit == true then
						return;
					end;

					if v564.IsGolem then
						AnimationSupport.Track(u562, "GolemSlash"):Play(nil, 0.8, nil);

						return;
					end;

					AnimationSupport.Track(u562, "Slash"):Play(0.2);
				end;

				return;
			end;

			if u562.State.GrabReadyToFire then
				u562.State.GrabFireRequested = true;

				return {
					IsGolem = false,
					IgnoreHit = true
				};
			end;

			if u562.State.GrabbingFlag == true then
				if u562.State.ThrowRequest == false then
					u562.State.ThrowRequest = true;
				end;

				return {
					IsGolem = false,
					IgnoreHit = true
				};
			end;

			if u562.State.ControllingGolem then
				if u562.State.GolemSpawnLocked then
					return nil;
				end;

				u562.AbilitiesDisabled = true;
				u562.State.ControllingGolem.Cooldowns.Slash = os.clock();
				local Empowered = u562.State.ControllingGolem.Empowered;
				local u565;

				if u562.State.ControllingGolem.Empowered then
					u565 = u562.Config.SmashPower;
				else
					u565 = u562.Config.Smash;
				end;

				local v566 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				});
				v566.Parent = u562.Rig.PrimaryPart;
				Sounds:Play(u562.Config.Sounds[Empowered and "SmashPowerWindup" or "SmashPower"], v566);
				u562:SetCooldownOf("Slash", u565.Cooldown or 2);
				task.delay(u565.Windup + u565.Linger + 0.25, function()

					u562.AbilitiesDisabled = false;
				end);
				spawn(function()

					local GolemTimeFlag = u562.Cache.GolemTimeFlag;

					if cWait(u565.Windup, function()

						return u562.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						u562.AbilitiesDisabled = false;

						return;
					end;

					local v567 = u562;
					local v568 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v568.Parent = v567.Rig.PrimaryPart;
					Sounds:Play(v567.Config.Sounds[Empowered and "SmashPower" or "Smash"], v568);
					Hitboxes:CreateMainAbilityHitbox(u562.Player, {
						Size = Vector3.new(8, 4, 10),
						Knockback = 2,
						HitMultiple = true,
						ExecuteOnKill = false,
						CFrameOffset = CFrame.new(0, 0, -3.5),

						Damage = function(p569)

							local v570 = Statuses:PlayerHasStatus(p569, "Atropa");
							local v571;

							if v570 then
								v571 = (v570.Level or 1) * u565.DamagePerAtropa;
								v570.Data = v570.Data or {};
								v570.Data.IsHit = true;
								Statuses:RemoveStatus(p569, "Atropa");
							else
								v571 = 0;
							end;

							return u565.Damage + v571;
						end,

						Time = u565.Linger,
						DeathProfile = {
							KillEffects = {
								Split = true
							}
						},
						AbilityType = u77.Abilities.Slash.KeybindType,
						Connections = {
							Hit = function(p572, p573)

								Util:CreateSpeedMultiplier(p572, 1.5, "HitSpeedBonus", 1.25);

								if p573 then
									u562:PlayVoiceline("SmashHit", {
										Priority = 2
									});
									local v574 = u562;
									local v575 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									});
									v575.Parent = v574.Rig.PrimaryPart;
									Sounds:Play(v574.Config.Sounds.SmashHit, v575);
								end;

								__pcallMethod("sv_OnMeleeHit", u562, p572);
							end
						}
					});
				end);

				return {
					IsGolem = true,
					IgnoreHit = false
				};
			end;

			u562.AbilitiesDisabled = true;
			local v576 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v576.Parent = u562.Rig.PrimaryPart;
			Sounds:Play(u562.Config.Sounds.SlashWindup, v576);
			spawn(function()

				local u577 = u562;

				if cWait(Slash.Windup, function()

					return (not Util:IsAlive(u577.Rig) or u577.Rig:GetAttribute("Stunned")) and true or false;
				end) then
					u562.AbilitiesDisabled = false;

					return;
				end;

				local v578 = u562;
				local v579 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				});
				v579.Parent = v578.Rig.PrimaryPart;
				Sounds:Play(v578.Config.Sounds.Slash, v579);
				os.clock();
				Hitboxes:CreateMainAbilityHitbox(u562.Player, {
					Size = Vector3.new(4.5, 6, 8.5),
					Knockback = 2,
					HitMultiple = false,
					ExecuteOnKill = true,

					CFrameOffset = function()
						return CFrame.new(0, 0, -2.25);
					end,

					Damage = function(p580)

						local v581 = Statuses:PlayerHasStatus(p580, "Atropa");
						local v582;

						if v581 then
							v582 = (v581.Level or 1) * Slash.DamagePerAtropa;
							v581.Data = v581.Data or {};
							v581.Data.IsHit = true;
							__pcallMethod("sv_IncreaseOblation", u562, (math.ceil(v581.Level or 1)));
							Statuses:RemoveStatus(p580, "Atropa");
						else
							v582 = 0;
						end;

						return Slash.Damage + v582;
					end,

					Time = Slash.Linger,
					AbilityType = u77.Abilities.Slash.KeybindType,
					Connections = {
						Hit = function(p583, p584)

							Util:CreateSpeedMultiplier(p583, 1.5, "HitSpeedBonus", 1.25);

							if p584 then
								u562:PlayVoiceline("StabHit", {
									Priority = 2
								});
								local v585 = u562;
								local v586 = Util:CopyTable({
									Volume = 0.35,
									PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
								});
								v586.Parent = v585.Rig.PrimaryPart;
								Sounds:Play(v585.Config.Sounds.SlashHit, v586);
							end;

							__pcallMethod("sv_OnMeleeHit", u562, p583);
						end
					}
				});
				task.delay(Slash.Endlag, function()

					u562.AbilitiesDisabled = false;
				end);
			end);
		end
	},
	Grab = {
		LayoutOrder = 4,
		Icon = "rbxassetid://115907381502841",
		KeybindType = "AltAbility3",
		Cooldown = 1,
		Name = "Enstrangle",

		Callback = function(u587, p588)

			local Grab = resolveAzureGrabConfig(u587);

			if not u2 then
				return;
			end;

			if u587.State.GrabbingFlag == true then
				if u587.State.ThrowRequest == false then
					u587.State.ThrowRequest = "Cancel";
				end;

				return;
			end;

			if u587.State.GrabWindingUp then
				u587.State.GrabCancelRequested = true;

				return;
			end;

			if u587.State.ControllingGolem then
				return nil;
			end;

			u587.AbilitiesDisabled = false;
			u587.DisabledAbilities = {
				Slash = true,
				Sow = true,
				Blossom = true,
				Unravel = true
			};
			u587.State.GrabWindingUp = true;
			u587.State.GrabCancelRequested = false;
			u587.State.GrabFireRequested = false;
			u587.State.GrabReadyToFire = false;
			u587.State.MousePosition = nil;
			u587.State.LastMouseUpdate = nil;
			u587:PCallLocal("SetGrabSprintDisabled", true);
			u587:PCallLocal("SetGrabStaminaRegenReduction", true);
			u587:PCallLocal("SetGrabAbilityLocks", true, true);

			local function setAzureWindupTransparency(p589)

				for _, descendant in ipairs(u587.Rig:GetDescendants()) do
					if descendant:IsA("BasePart") or descendant:IsA("Decal") then
						if p589 ~= 0 and descendant:GetAttribute("OGWindupTransparency") == nil then
							descendant:SetAttribute("OGWindupTransparency", descendant.Transparency);
						end;

						if p589 == 0 then
							local v590 = descendant:GetAttribute("OGWindupTransparency");

							if v590 ~= nil then
								descendant.Transparency = v590;
								descendant:SetAttribute("OGWindupTransparency", nil);
							end;
						else
							local v591 = descendant:GetAttribute("OGWindupTransparency") or 0;
							descendant.Transparency = math.max(v591, p589);
						end;
					end;
				end;
			end;

			setAzureWindupTransparency(0.5);
			u587:PCallLocal("StartGrabAiming");
			u587:PCallLocal("StartGrabAimingBeamEffect");
			local v592 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v592.Parent = u587.Rig.PrimaryPart;
			Sounds:Play(u587.Config.Sounds.SlashWindup, v592);
			local v593 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabWindup, false, "GrabWindup");
			local u594 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabShootFailed, false, "GrabShootFailed");
			local u595 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabShoot, false, "GrabShoot");
			v593:Play();

			local function grabInterrupted()

				return u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false);
			end;

			local v596 = os.clock();

			while os.clock() - v596 < Grab.Windup and (not u587.State.GrabCancelRequested and (Util:IsAlive(u587.Rig) and not u587.Rig:GetAttribute("Stunned"))) do
				task.wait();
			end;

			if u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false) then
				local GrabCancelRequested = u587.State.GrabCancelRequested;
				u587.AbilitiesDisabled = false;
				u587.DisabledAbilities = {};
				u587.State.GrabWindingUp = false;
				setAzureWindupTransparency(0);
				u587:PCallLocal("EndGrabAiming");
				u587:PCallLocal("EndGrabAimingBeamEffect");
				v593:Stop();
				u595:Stop();
				u594:Stop();

				u587:PCallLocal("SetGrabSprintDisabled", false);
				u587:PCallLocal("SetGrabStaminaRegenReduction", false);
				u587:PCallLocal("SetGrabAbilityLocks", false);
				if GrabCancelRequested then
					u587:SetCooldownOf("Grab", Grab.CooldownCancel or Grab.CooldownMiss);

					return;
				end;

				__pcallMethod("sv_MissGrab", u587);

				return;
			end;

			u587.State.GrabReadyToFire = true;
			u587:PCallLocal("SetGrabAbilityLocks", true, false);
			u587.DisabledAbilities = {
				Sow = true,
				Blossom = true,
				Unravel = true
			};
			local v597 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabWindupIdle, false, "GrabWindupIdle");
			v593:Stop();
			v597.Looped = true;
			v597:Play();

			while not u587.State.GrabFireRequested and (not u587.State.GrabCancelRequested and (Util:IsAlive(u587.Rig) and not u587.Rig:GetAttribute("Stunned"))) do
				local root = u587.Rig.PrimaryPart;
				if not root then break end;
				local velocity = root.AssemblyLinearVelocity;
				local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 0.5;
				v597:AdjustWeight(moving and 0 or 1, 0.1);
				task.wait();
			end;

			v597:Stop();
			u587.State.GrabReadyToFire = false;

			if u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false) then
				local GrabCancelRequested = u587.State.GrabCancelRequested;
				u587.AbilitiesDisabled = false;
				u587.DisabledAbilities = {};
				u587.State.GrabWindingUp = false;
				setAzureWindupTransparency(0);
				u587:PCallLocal("EndGrabAiming");
				u587:PCallLocal("EndGrabAimingBeamEffect");
				v593:Stop();
				v597:Stop();
				u595:Stop();
				u594:Stop();

				u587:PCallLocal("SetGrabSprintDisabled", false);
				u587:PCallLocal("SetGrabStaminaRegenReduction", false);
				u587:PCallLocal("SetGrabAbilityLocks", false);
				if GrabCancelRequested then
					u587:SetCooldownOf("Grab", Grab.CooldownCancel or Grab.CooldownMiss);

					return;
				end;

				__pcallMethod("sv_MissGrab", u587);

				return;
			end;

			u587.State.GrabWindingUp = false;
			u587.AbilitiesDisabled = true;
			setAzureWindupTransparency(0);
			u587:PCallLocal("EndGrabAiming");
			u587:PCallLocal("EndGrabAimingBeamEffect");
			v593:Stop();
			u595:Play();
			local v598 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v598.Parent = u587.Rig.PrimaryPart;
			Sounds:Play(u587.Config.Sounds.Slash, v598);
			local v599 = Grab.ProjectileLifetime or Grab.Linger;
			local v600 = Grab.ProjectileHitboxSize or Vector3.new(1.5, 1.5, 4);
			local v601 = Grab.ProjectileStartOffset or 2;
			local v602 = math.max((Grab.ProjectileRange or (Grab.HookRange or 15)) - v601 - v600.Z / 2, 0);
			local v603 = Grab.ProjectileSpeed or v602 / math.max(v599, 0.05);
			local v604 = ReplicatedStorage.Assets.Instances.Nothingburger:Clone();
			local u605 = false;
			local u606 = nil;

			for _, v in ipairs({ v604, table.unpack(v604:GetDescendants()) }) do
				if v:IsA("BasePart") then
					v.Transparency = 1;
					v.CanCollide = false;
					v.CanQuery = false;
					v.CanTouch = false;
				end;
			end;

			local v607 = RaycastParams.new();
			v607.RespectCanCollide = true;
			v607.CollisionGroup = "Killers";
			v607.FilterType = Enum.RaycastFilterType.Exclude;
			v607.FilterDescendantsInstances = { workspace.Players, v604 };
			local aimDirection = u587.State.MousePosition;
			if typeof(aimDirection) ~= "Vector3" or aimDirection.Magnitude < 0.001
				or aimDirection.Magnitude ~= aimDirection.Magnitude or aimDirection.Magnitude == math.huge then
				aimDirection = u587:GetPivot().LookVector;
			end;
			aimDirection = aimDirection.Unit;
			local launchPosition = u587:GetPivot().Position + aimDirection * v601;
			u606 = Projectiles.new({
				Owner = u587.Player,
				Lifetime = v599,
				InitialCFrame = CFrame.lookAt(launchPosition, launchPosition + aimDirection),
				InitialVelocity = aimDirection * v603,
				Model = v604,
				CastParams = v607,
				HitboxConfig = {
					Damage = Grab.HitDamage,
					Knockback = 0,
					HitMultiple = false,
					PredictVelocity = false,
					ExecuteOnKill = false,
					Size = v600,
					Time = v599,
					AbilityType = u77.Abilities.Grab.KeybindType,
					Connections = {
						Hit = function(p608, p609)

							if u605 or p608 == u587.Rig then
								return;
							end;

							u605 = true;

							if p609 then
								u587:PlayVoiceline("StabHit", {
									Priority = 2
								});
								local v610 = u587;
								local v611 = Util:CopyTable({
									Volume = 0.35,
									PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
								});
								v611.Parent = v610.Rig.PrimaryPart;
								Sounds:Play(v610.Config.Sounds.SlashHit, v611);
							end;

							u594:Destroy();
							u595:Stop();
							u606:Destroy();
							__pcallMethod("sv_GrabSurvivor", u587, p608);
						end
					}
				},
				Callbacks = {
					HitOther = function(p612)
						p612:Destroy();
					end,

					Ended = function()

						if u605 then
							return;
						end;

						u605 = true;
						u595:Stop();
						u594:Play();
						__pcallMethod("sv_MissGrab", u587);
						u587.AbilitiesDisabled = false;
					end
				}
			});
			u606:Launch();
		end
	},
	Sow = {
		LayoutOrder = 2,
		Name = "Seeker Bulb",
		Icon = "rbxassetid://109787679155717",
		KeybindType = "AltAbility1",
		Cooldown = 12,

		Callback = function(u613, p614)

			if u2 then
				local Sow = u613.Config.Sow;

				if not u613.State.ControllingGolem then
					u613:PlayVoiceline("Seeker", {
						Priority = 2
					});
					u613.AbilitiesDisabled = true;
					spawn(function()

						Util:CreateSpeedMultiplier(u613.Rig, 0.6, "PlacingBuilding", Sow.Windup + Sow.Endlag - 0.1, true);
						local u615 = u613;
						local v616 = cWait(Sow.Windup, function()

							return (not Util:IsAlive(u615.Rig) or u615.Rig:GetAttribute("Stunned")) and true or false;
						end);
						local v617 = u613;
						local v618 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						});
						v618.Parent = v617.Rig.PrimaryPart;
						Sounds:Play(v617.Config.Sounds.SowWindup, v618);

						if v616 then
							u613.AbilitiesDisabled = false;

							return;
						end;

						__pcallMethod("sv_DecreaseOblation", u613, 0);
						local v619 = u613;
						local v620 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						});
						v620.Parent = v619.Rig.PrimaryPart;
						Sounds:Play(v619.Config.Sounds.Sow, v620);
						local v621 = RaycastParams.new();
						v621.FilterType = Enum.RaycastFilterType.Exclude;
						v621.FilterDescendantsInstances = { workspace.Players };
						v621.CollisionGroup = "Killers";
						v621.RespectCanCollide = true;
						local v622 = u613:GetPivot();
						local Position = v622.Position;
						local LookVector = v622.LookVector;
						local v623 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * Sow.Range;
						local v624 = workspace:Raycast(Position, v623, v621) or workspace:Raycast(Position + v623, Vector3.new(-0, -20, -0), v621);

						if v624 then
							v622 = CFrame.new(v624.Position, v624.Position + v624.Normal);
						end;

						if __pcallMethod("sv_IsNearPlantSpawn", u613, v622.Position) then
							u613:PCallLocal("DenyBuild", nil, "Move away from spawn to put your traps.");
							u613:SetCooldownOf("Sow", 0);
							u613.AbilitiesDisabled = false;
							return;
						end;

						local v625 = __pcallMethod("sv_GetBlockingConstruct", u613, v622.Position);

						if v625 then
							v625:FireAllClients("DenyBuild");
							u613:PCallLocal("DenyBuild", v625.UUID);
							u613:SetCooldownOf("Sow", 0);
							u613.AbilitiesDisabled = false;
							__pcallMethod("sv_IncreaseOblation", u613, 0);

							return;
						end;

						__cullConstruct(u613, "GroundBulb", (getConstructLimit(u613, "GroundBulb")));
						local v626 = __pcallMethod("sv_CreateConstruct", u613, "GroundBulb", {
							CFrame = v622
						});

						local function createHitVFX(p627)

							local v628 = u613.Config.Instances.BulbHitVFX:Clone();
							v628.Parent = workspace.Terrain;
							v628.CFrame = p627;
							game.Debris:AddItem(v628, 1);
							Util:EmitParticles(v628);
						end;

						v626:AddCallback("OnSurfaceHit", function(p629)

							local v630 = CFrame.new(p629.Position);
							local v631 = u613.Config.Instances.BulbHitVFX:Clone();
							v631.Parent = workspace.Terrain;
							v631.CFrame = v630;
							game.Debris:AddItem(v631, 1);
							Util:EmitParticles(v631);
						end, "VFX");
						v626:AddCallback("OnCharacterHit", function(p632)

							local _ = tostring(p632.Parent) == "Survivors";
							local v633 = p632:GetPivot();
							local v634 = u613.Config.Instances.BulbHitVFX:Clone();
							v634.Parent = workspace.Terrain;
							v634.CFrame = v633;
							game.Debris:AddItem(v634, 1);
							Util:EmitParticles(v634);
						end, "VFX");
						local u635 = u613;
						cWait(Sow.Endlag, function()

							return (not Util:IsAlive(u635.Rig) or u635.Rig:GetAttribute("Stunned")) and true or false;
						end);
						u613.AbilitiesDisabled = false;
					end);

					return "Plant";
				end;

				if u613.State.GolemSpawnLocked then
					return "Cancel";
				end;

				u613.AbilitiesDisabled = true;
				local GolemTimeFlag = u613.Cache.GolemTimeFlag;
				local GolemShockwave = u613.Config.GolemShockwave;
				u613.State.ControllingGolem.Cooldowns.Sow = os.clock();
				u613:SetCooldownOf("Sow", GolemShockwave.Cooldown);
				spawn(function()

					u613:PlayVoiceline("ShockwaveGolem", {
						Priority = 2
					});
					local v636 = u613;
					local v637 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v637.Parent = v636.Rig.PrimaryPart;
					Sounds:Play(v636.Config.Sounds.ShockwaveWindup, v637);
					local v638 = Util:CreateSpeedMultiplier(u613.Player, GolemShockwave.Lunge, "GolemShockwaveLunge");
					TweenService:Create(v638, TweenInfo.new(GolemShockwave.Windup, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Value = 0.1
					}):Play();

					if cWait(GolemShockwave.Windup, function()

						return u613.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						TweenService:Create(v638, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							Value = 1
						}):Play();
						Debris:AddItem(v638, 0.2);
						u613.AbilitiesDisabled = false;

						return;
					end;

					TweenService:Create(v638, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Value = 1
					}):Play();
					Debris:AddItem(v638, 1);
					Hitboxes:CreateHitbox(u613.Player, {
						Time = 0.05,
						Knockback = false,
						HitMultiple = true,
						ExecuteOnKill = false,
						Size = Vector3.new(1, 1, 1) * GolemShockwave.Radius * 2,
						Shape = Enum.PartType.Ball,

						Damage = function(p639)

							local v640 = Util:GetActor(p639);
							local v641;

							if v640 and v640.GetPivot then
								v641 = v640:GetPivot();
							else
								v641 = p639:GetPivot();
							end;

							local v642 = 1 - (u613:GetPivot().Position - v641.Position).Magnitude / GolemShockwave.Radius;
							local v643 = TweenService:GetValue(math.clamp(v642, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out);

							return GolemShockwave.Damage * v643;
						end,

						CFrameOffset = CFrame.new(0, -2, 0),
						DeathProfile = {
							KillEffects = {
								Flatten = true
							}
						},
						Connections = {
							Hit = function(p644)

								local v645 = Util:GetActor(p644);
								local v646;

								if v645 and v645.GetPivot then
									v646 = v645:GetPivot();
								else
									v646 = p644:GetPivot();
								end;

								local Unit = (v646.Position - u613:GetPivot().Position).Unit;
								local v647 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6, 0)) * GolemShockwave.KnockbackPower;

								if tostring(p644.Parent) == "Survivors" then
									Actors:IncrementActorStats(u613.Player, {
										Action = "Hit Survivor with Shockwave",
										RewardType = "EasyKillerAction"
									});
								else
									Actors:IncrementActorStats(u613.Player, {
										Action = "Hit Killer with Shockwave",
										RewardType = "EasyKillerAction"
									});
								end;

								p644.PrimaryPart.AssemblyLinearVelocity = v647;
								Ragdolls.AddProfile(p644, {
									Velocity = v647
								});
								Ragdolls.EnableRagdoll(p644, 0.8);
							end
						}
					});
					local v648 = u613;
					local v649 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v649.Parent = v648.Rig.PrimaryPart;
					Sounds:Play(v648.Config.Sounds.Shockwave, v649);
					delay(GolemShockwave.Endlag, function()

						u613.AbilitiesDisabled = false;
					end);
				end);

				return "Golem";
			end;

			if p614 ~= "Golem" then
				if p614 == "Plant" then
					AnimationSupport.Track(u613, "Sow"):Play();
				end;

				return;
			end;

			AnimationSupport.Track(u613, "GolemShockwave"):Play(nil, nil, 1.5);
			local GolemShockwave = u613.Config.GolemShockwave;
			freezeStamina("GolemShockwave", GolemShockwave.Windup + 0.9);
			task.delay(GolemShockwave.Windup, function()

				Util:ApplyCameraShake(0.2, GolemShockwave.Endlag);
			end);
		end
	},
	Blossom = {
		LayoutOrder = 3,
		Name = "Stigmatize",
		Icon = "rbxassetid://117545955019424",
		KeybindType = "AltAbility2",
		Cooldown = 15,

		Callback = function(u650, p651)

			local Blossom = u650.Config.Blossom;

			if u2 then
				if not u650.State.ControllingGolem then
					u650:PlayVoiceline("Stigmatize", {
						Priority = 2
					});
					__pcallMethod("sv_DecreaseOblation", u650, 0);
					u650.AbilitiesDisabled = true;
					local v652 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v652.Parent = u650.Rig.PrimaryPart;
					Sounds:Play(u650.Config.Sounds.Blossom, v652);
					spawn(function()

						Util:CreateSpeedMultiplier(u650.Rig, 0.2, "PlacingBuilding", Blossom.Windup + Blossom.Endlag - 0.1, true);
						local u653 = u650;

						if cWait(Blossom.Windup, function()

							return (not Util:IsAlive(u653.Rig) or u653.Rig:GetAttribute("Stunned")) and true or false;
						end) then
							u650.AbilitiesDisabled = false;

							return;
						end;

						local v654 = RaycastParams.new();
						v654.FilterType = Enum.RaycastFilterType.Exclude;
						v654.FilterDescendantsInstances = { workspace.Players };
						v654.CollisionGroup = "Killers";
						v654.RespectCanCollide = true;
						local Position = u650:GetPivot().Position;
						local v655 = workspace:Raycast(u650:GetPivot().Position, Vector3.new(0, -9, 0), v654);
						local v656;

						if v655 then
							v656 = v655.Position;
						else
							v656 = Position + Vector3.new(-0, -20, -0);
						end;

						local v657 = CFrame.new(v656) * u650:GetPivot().Rotation;
						if __pcallMethod("sv_IsNearPlantSpawn", u650, v657.Position) then
							u650:PCallLocal("DenyBuild", nil, "Move away from spawn to put your traps.");
							u650:SetCooldownOf("Blossom", 0);
							u650.AbilitiesDisabled = false;
							return;
						end;

						local v658 = __pcallMethod("sv_GetBlockingConstruct", u650, v657.Position);

						if v658 then
							u650:PCallLocal("DenyBuild", v658.UUID);
							u650:SetCooldownOf("Blossom", 0);
							u650.AbilitiesDisabled = false;

							return;
						end;

						__cullConstruct(u650, "Vine", (getConstructLimit(u650, "Vine")));
						__pcallMethod("sv_CreateConstruct", u650, "Vine", {
							CFrame = v657
						}):AddCallback("OnCharacterHit", function(p659)

							if tostring(p659.Parent) == "Survivors" then
								Actors:IncrementActorStats(u650.Player, {
									Action = "Trapped Survivor with Vine",
									RewardType = "RegularKillerAction"
								});
								u650:PlayVoiceline("StigmatizeGrab", {
									Priority = 2
								});
							else
								Actors:IncrementActorStats(u650.Player, {
									Action = "Trapped Killer with Vine",
									RewardType = "RegularKillerAction"
								});
								u650:PlayVoiceline("StigmatizeGrab", {
									Priority = 2
								});
							end;
						end, "Reward");
						delay(Blossom.Endlag, function()

							u650.AbilitiesDisabled = false;
						end);
					end);

					return "Plant";
				end;

				if u650.State.GolemSpawnLocked then
					return "Cancel";
				end;

				u650.AbilitiesDisabled = true;
				local GolemTimeFlag = u650.Cache.GolemTimeFlag;
				local GolemFissure = u650.Config.GolemFissure;
				u650.State.ControllingGolem.Cooldowns.Blossom = os.clock();
				u650:SetCooldownOf("Blossom", GolemFissure.Cooldown);
				local fbmUnearthingNoSelfSlow = true
				u650:PlayVoiceline("StompGolem", {
					Priority = 2
				});
				spawn(function()

					__playSound(u650, "FissureWindup", {
						RollOffMaxDistance = 100
					});

					if cWait(GolemFissure.Windup, function()

						return u650.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						u650.AbilitiesDisabled = false;

						return;
					end;

					local u660 = RaycastParams.new();
					u660.FilterType = Enum.RaycastFilterType.Exclude;
					u660.FilterDescendantsInstances = { workspace.Players };
					u660.CollisionGroup = "Killers";
					u660.RespectCanCollide = true;
					local Model = Instance.new("Model", workspace.Map.Ingame);
					Model.Name = "GolemCracks" .. game.HttpService:GenerateGUID(false);
					u650.Maid:Add(Model);
					game.Debris:AddItem(Model, GolemFissure.CrackLifetime);
					u650:PCallAllClients("ListenForCrackRoots", Model);
					local u661 = 0;
					local LookVector = u650:GetPivot().LookVector;
					local u662 = Vector3.new(LookVector.X, 0, LookVector.Z);
					local Position = u650:GetPivot().Position;
					local u663 = Position;
					local u664 = GolemFissure.GroundProbeHeight or 6;
					local u665 = GolemFissure.GroundProbeDepth or 18;
					spawn(function()

						__playSound(u650, "FissureStomp", {
							RollOffMaxDistance = 250
						});
						local v666 = 0;
						local u667 = {};

						while u661 < GolemFissure.Distance do
							v666 = v666 + 1;
							local v668;

							if u661 <= 0 then
								v668 = Position;
							else
								v668 = u663 + u662 * GolemFissure.StudInterval;
							end;

							local v669 = v668 + Vector3.new(0, u664, 0);
							local v670 = workspace:Raycast(v669, Vector3.new(0, -(u664 + u665), 0), u660);

							if not v670 then
								return;
							end;

							__playSound(u650, "FissureExplosion", {
								Position = v670.Position,
								PlaybackSpeed = 0.9 + Random.new():NextNumber() * 0.20000000000000007
							});
							u650:PCallAllClients("OnGroundExplode", v670.Position, v670.Instance);
							Hitboxes:CreateHitbox(u650.Player, {
								Time = 0.04,
								Knockback = false,
								HitMultiple = true,
								ExecuteOnKill = false,
								Size = Vector3.new(1, 1, 1) * GolemFissure.HitboxSize,
								Shape = Enum.PartType.Ball,

								Damage = function(p671)

									if u667[p671] then
										return 0;
									end;

									u667[p671] = true;

									if tostring(p671.Parent) == "Survivors" then
										Actors:IncrementActorStats(u650.Player, {
											Action = "Hit Survivor with Fissure",
											RewardType = "EasyKillerAction"
										});
									else
										Actors:IncrementActorStats(u650.Player, {
											Action = "Hit Killer with Fissure",
											RewardType = "EasyKillerAction"
										});
									end;

									return GolemFissure.Damage;
								end,

								CFrame = CFrame.new(v670.Position),
								CastPoint = v670.Position + Vector3.new(0, 0.5, 0),
								Connections = {
									Hit = function(p672)

										local v673 = Util:GetActor(p672);
										local v674;

										if v673 and v673.GetPivot then
											v674 = v673:GetPivot();
										else
											v674 = p672:GetPivot();
										end;

										local Unit = (v674.Position - u650:GetPivot().Position).Unit;
										local v675 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6, 0)) * GolemFissure.KnockbackPower;
										p672.PrimaryPart.AssemblyLinearVelocity = v675;
										Ragdolls.AddProfile(p672, {
											Velocity = v675
										});
										Ragdolls.EnableRagdoll(p672, 1);
									end
								}
							});

							if u663 then
								local v676 = u663 - v670.Position;
								local Instance2 = v670.Instance;
								os.clock();
								local Part = Instance.new("Part");
								Part.CanCollide = false;
								Part.Anchored = true;
								Part.Transparency = u3 and 0.5 or 1;
								Part.CFrame = CFrame.lookAt(v670.Position + v676 / 2, v670.Position + v676);
								Part.Size = Vector3.new(GolemFissure.CrackWidth, GolemFissure.CrackHeight, v676.Magnitude);
								Part.CollisionGroup = "Killers";
								Part.Name = tostring(v666);
								Part.Color = Instance2.Color;
								Part.Material = Instance2.Material;
								Part.Parent = Model;
							end;

							u661 = u661 + GolemFissure.StudInterval;
							u663 = v670.Position;
							task.wait(GolemFissure.TimeInterval);
						end;
					end);
					delay(GolemFissure.Endlag, function()

						u650.AbilitiesDisabled = false;
					end);
				end);

				return "Golem";
			end;

			if p651 ~= "Plant" then
				if p651 == "Golem" then
					AnimationSupport.Track(u650, "GolemFissure"):Play(nil, nil, 0.8125);
					local GolemFissure = u650.Config.GolemFissure;
					task.delay(GolemFissure.Windup, function()

						Util:ApplyCameraShake(0.1, GolemFissure.Endlag);
					end);
				end;

				return;
			end;

			AnimationSupport.Track(u650, "Stigmatize"):Play(0.025, nil, 1.55);
			Util:ToggleSprinting("Blossom", false, Blossom.Windup + Blossom.Endlag);
		end
	},
	Unravel = {
		LayoutOrder = 5,
		Name = "Inflorescence",
		Icon = "rbxassetid://109425766636886",
		KeybindType = "AltAbility4",

		Callback = function(u677, p678)

			if not u2 then
				return;
			end;

			if u677.State.GolemSpawnLocked then
				return "Cancel";
			end;

			if u677.State.ControllingGolem then
				if u677.State.ControllingGolem.Empowered then
					return "Cancel";
				end;

				__pcallMethod("sv_ReleaseGolem", u677, u677.State.ControllingGolem);

				return "Release";
			end;

			local _, v679 = next(u677.State.Golems);

			if v679 then
				u677:PlayVoiceline("SwapGolem", {
					Priority = 2
				});
				__pcallMethod("sv_ControlGolem", u677, v679, "Control");

				return;
			end;

			if u677.Config.Oblation.Max > u677.State.Oblation then
				u677:SetCooldownOf("Unravel", 1);

				return "Cancel";
			end;

			Actors:IncrementActorStats(u677.Player, {
				Action = "Summoned a Golem",
				RewardType = "RegularKillerAction"
			});
			local v680 = u677:GetPivot();
			local v681 = u677.Config.Oblation.Max - u677.State.Oblation + 1;
			__pcallMethod("sv_DecreaseOblation", u677, u677.Config.Oblation.Max);
			__playSound(u677, "GolemSpawned", {
				Position = v680.Position
			});
			local v682 = u677.Config.Golem.BaseLifetime + u677.Config.Golem.LifetimePerOblation * v681;
			local u683 = sv_Golem.new(u677, v680, v682);
			local UUID = u683.UUID;
			u683.Lifetime = v682;
			u683.RemainingLifetime = v682;
			u683.LifetimeToken = 0;
			u677:PCallLocal("CreateGolem", {
				UUID = UUID,
				CFrame = v680,
				Lifetime = v682,
				RemainingLifetime = v682
			});
			u677:PCallAllClients("StartRoots");
			u677.Maid:Add(u683);
			u683.Empowered = false;
			u677.State.Golems[UUID] = u683;
			u683:AddCallback("OnDestroyed", function()

				__pcallMethod("sv_ReleaseGolem", u677, u683);

				if u683.Statue then
					__pcallMethod("sv_DestroyGolemStatue", u677, u683.Statue);
				end;

				u677.State.Golems[UUID] = nil;
				u677:PCallLocal("DestroyGolem", UUID);
				u677:PCallAllClients("HideAllRoots");
			end, "ServerOnDestroyed");
			__pcallMethod("sv_ControlGolem", u677, u683, "Newborn");
		end
	}
};

function u77.Created(p684, u685)
 resolveAzureGrabConfig(u685);
 AnimationSupport.Prepare(u685);

	local Config = u685.Config;
	u685.Maid = Maid.new();
	u685.Meta = {};
	u685.Instances = {};
	u685.State = {};
	u685.State.Oblation = Config.Oblation.Start;
	u685.State.OblationTickFlag = 0;
	u685.State.OblationProgress = 0;
	u685.State.KilledSurvivors = 0;
	u685.State.Constructs = {};
	u685.State.ConstructCreationIndex = 0;
	u685.State.Golems = {};
	u685.State.FlowersGenerated = {};
	u685.NetworkConnections = {};
	u685.ConnectionDictionary = {};
	u685.Rig:SetAttribute("Oblation", u685.State.Oblation);

	if not u2 then
		local v686 = u685.Player == u4;
		local u687 = nil;
		u685.NetworkConnections.PCallAllClients = { `{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT", function(p688, ...)

			__pcallMethod("cl_" .. p688, u685, ...);
		end);


		local function catchUpConstruct(model)
			if not (model and model:IsA("Model")) or model:GetAttribute("ConstructOwner") ~= u685.Player.UserId then
				return;
			end;
			local uuid, constructType = model:GetAttribute("ConstructUUID"), model:GetAttribute("ConstructType");
			local cframe = model:GetAttribute("ConstructCFrame");
			if not (uuid and constructType and typeof(cframe) == "CFrame") or clientDrawnConstructs[uuid] or model:GetAttribute("ConstructDead") then
				return;
			end;
			local data = { UUID = uuid, Type = constructType, Root = model.PrimaryPart, CFrame = cframe };
			__pcallMethod("cl_CreateConstruct", u685, data);
			local level = model:GetAttribute("ConstructPowerLevel");
			if clientDrawnConstructs[uuid] and level then
				__pcallMethod("cl_ConstructEvent", u685, { UUID = uuid, Type = constructType }, "SetPowerLevel", level, model:GetAttribute("ConstructSleepTimer") or 0);
			end;
		end;
		local ingame = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame");
		if ingame then
			task.defer(function()
				for _, child in ingame:GetChildren() do
					catchUpConstruct(child);
				end;
			end);

			local addedConnection = ingame.ChildAdded:Connect(function(child)
				if child:IsA("Model") then
					task.delay(1.5, function()
						if child.Parent then
							catchUpConstruct(child);
						end;
					end);
				end;
			end);
			u685.Rig.Destroying:Once(function()
				addedConnection:Disconnect();
			end);
		end;
		u685.NetworkConnections.BeginQTE = { `{u685.Player.Name}AzureBeginQTE`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureBeginQTE`, "REMOTE_EVENT", function(u689)

			local Behavior = require(u685.Config.Instances.ClientQTEModules.Behavior);
			local UI = require(u685.Config.Instances.ClientQTEModules.UI);
			u687 = Behavior.new(UI, u689);
			u687:AddCallback("OnDestroyed", function(p690)

				u687 = nil;
				Network:FireServerConnection(`{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT", u689, p690);
			end, "FireServer");
		end);
		u685.NetworkConnections.ServerForceEndQTE = { `{u685.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT", function(p691)

			if u687 and p691 == u687.WorkingOn then
				u687:Destroy();
			end;
		end);
		u685.NetworkConnections.awdangit = { `{u685.Player.Name}AzureQTEWarning`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureQTEWarning`, "REMOTE_EVENT", function(p692)

			Util:CreateWarning("son", p692);
		end);

		if v686 then
			u685.State.ActiveSeekers = {};
			u685.State.ConstructCounts = {
				GroundBulb = 0,
				Vine = 0
			};
			u685.NetworkConnections.PCallLocal = { `{u685.Player.Name}PCallLocal`, "REMOTE_EVENT" };
			Network:SetConnection(`{u685.Player.Name}PCallLocal`, "REMOTE_EVENT", function(p693, ...)

				__pcallMethod("lcl_" .. p693, u685, ...);
			end);
			u685.NetworkConnections.GetHover = { `{u685.Player.Name}AzureGetHover`, "REMOTE_FUNCTION" };
			Network:SetConnection(`{u685.Player.Name}AzureGetHover`, "REMOTE_FUNCTION", function()

				return u685.State.SelectedGolem and { u685.State.SelectedGolem, "Golem" } or (u685.State.SelectedSeeker and { u685.State.SelectedSeeker, "Seeker" } or nil);
			end);
			local u694 = u4:GetAttribute("Device") or "PC";
			local CurrentCamera = workspace.CurrentCamera;
			local u695 = u4:GetMouse();
			local u696 = u685.Config.Instances.OhMyGodBruh:Clone();
			u696.Parent = u4.PlayerGui.TemporaryUI;
			u685.Maid:Add(u696);

			if Device:GetPlayerDevice() == "Mobile" then
				u696.Position = UDim2.fromScale(0.9, 0.075);
			end;

			u685.Cache.OblationAbilityLocks = u685.Cache.OblationAbilityLocks or {};

			local function setOblationLock(p697, p698)

				if p698 == u685.Cache.OblationAbilityLocks[p697] then
					return;
				end;

				u685.Cache.OblationAbilityLocks[p697] = p698;
				Util:ToggleLockForAbilityIcon(p697, "Oblation", p698);
			end;

			local u699 = -1;
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			u685.ConnectionDictionary.LocalTick = RunService.Heartbeat:Connect(function(p700)

				local v701 = 1 - 0.95 ^ (p700 * 60);
				local v702 = u685.Rig:GetAttribute("Oblation") or 0;
				local Start = u685.Config.Oblation.Start;
				local v703 = math.clamp((v702 - Start) / (u685.Config.Oblation.Max - Start), 0, 1);

				if v702 ~= u699 then
					TweenService:Create(u696.Fill, TweenInfo.new(0.3), {
						Size = UDim2.fromScale(1.5, v703 * 0.9 + 0.35)
					}):Play();
					u699 = v702;
				end;

				if math.abs(v703 - 1) <= 0.001 then
					NumberValue.Value = math.lerp(NumberValue.Value, 90, v701);
				elseif math.abs(v703) <= 0.001 then
					NumberValue.Value = math.lerp(NumberValue.Value, 0, v701);
				end;

				local Spawn = u696.Spawn;
				Spawn.Rotation = Spawn.Rotation + NumberValue.Value * p700;
				local Spawn2 = u696.Spawn;
				Spawn2.Rotation = Spawn2.Rotation % 360;

				if u685.State.ControllingGolem then
					u685.State.LastCameraCFrame = CurrentCamera.CFrame;
					u685.State.LastCameraFocus = CurrentCamera.Focus;
				end;

				local v704;

				if u694 == "PC" then
					v704 = CurrentCamera:ScreenPointToRay(u695.X, u695.Y);
				else
					v704 = Ray.new(CurrentCamera.CFrame.Position, CurrentCamera.CFrame.LookVector);
				end;

				local v705 = Ray.new(v704.Origin, v704.Direction.Unit * 450);
				local v706 = RaycastParams.new();
				v706.CollisionGroup = "Killers";
				v706.FilterDescendantsInstances = {};
				v706.FilterType = Enum.RaycastFilterType.Include;

				if u685.State.ControllingGolem then
					u685.State.SelectedSeeker = nil;
					u685.State.SelectedGolem = nil;
				else
					for _, v in pairs(u685.State.ActiveSeekers) do
						if v.HoverHitbox and (v.HoverHitbox:GetAttribute("UUID") and v.Selectable) then
							v706:AddToFilter(v.HoverHitbox);
						end;
					end;

					local v707 = workspace:Spherecast(v705.Origin, 7, v705.Direction, v706);

					if v707 and v707.Instance then
						local v708 = v707.Instance:GetAttribute("UUID");
						u685.State.SelectedSeeker = v708;
						u685.State.SelectedGolem = nil;
					else
						u685.State.SelectedSeeker = nil;
						u685.State.SelectedGolem = nil;
					end;
				end;

				for i, _ in pairs(u685.State.ActiveSeekers) do
					__pcallMethod("cl_ConstructEvent", u685, {
						Type = "Seeker",
						UUID = i
					}, "UpdateSelectionStatus", i == u685.State.SelectedSeeker);
				end;

				for _, v in pairs(u685.State.Golems) do
					local Highlight = v.Highlight;

					if Highlight and v.Statue then
						__pcallMethod("lcl_ToggleStatueHighlight", u685, Highlight, false);
					end;
				end;

				local v709 = u685.State.ControllingGolem ~= nil;
				local v710 = next(u685.State.Golems) ~= nil;
				u685.Behavior.Abilities.Unravel.Name = v709 and "Burrowing" or (v710 and "Control" or (u685.State.SelectedSeeker and "Create" or "Inflorescence"));
				local v711 = not (v709 or v710) and v702 < 15;

				if v711 == u685.Cache.OblationAbilityLocks.Unravel then
					return;
				end;

				u685.Cache.OblationAbilityLocks.Unravel = v711;
				Util:ToggleLockForAbilityIcon("Unravel", "Oblation", v711);
			end);
			Network:SetConnection("SetTrackingMousePosition", "REMOTE_EVENT", function(p712)

				u685.State.TrackingMousePosition = not p712 or false;

				if p712 then
					TweenService:Create(Util:CreateFOVMultiplier(u4, 1.2, "AzureAiming", 0.7), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Value = 1
					}):Play();
					u685.State.MousePosition = p712;
					RunService:UnbindFromRenderStep("MouseTracking");

					return;
				end;

				spawn(function()

					__pcallMethod("lcl_StartMouseTracking", u685);
				end);
				RunService:BindToRenderStep("MouseTracking", 1, function()

					local CFrame2 = workspace.CurrentCamera.CFrame;
					local Unit = CFrame2.LookVector;
					u685.State.MousePosition = Unit;
					Network:FireServerConnection(`{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", Unit);
				end);
				TweenService:Create(Util:CreateFOVMultiplier(u4, 1, "AzureAiming"), TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Value = 1.2
				}):Play();
			end);
		end;

		return;
	end;

	task.spawn(function()















	end);

	function u685.PCallAllClients(p713, p714, ...)

		Network:FireAllClientConnection(`{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT", p714, ...);
	end;

	function u685.PCallLocal(p715, p716, ...)

		Network:FireClientConnection(u685.Player, `{u685.Player.Name}PCallLocal`, "REMOTE_EVENT", p716, ...);
	end;

	u685.NetworkConnections.EndAzureQTE = { `{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT" };
	Network:SetConnection(`{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT", function(p719, p720, p721)

		local v722;

		if p719 then
			v722 = p719.Character;
		else
			v722 = p719;
		end;

		if not v722 or (not Util:IsAlive(v722) or (tostring(v722.Parent) ~= "Survivors")) then
			return;
		end;

		local v723 = nil;

		for _, v in pairs(u685.State.Constructs) do
			if p720 == v.Root then
				v723 = v;
				break;
			end;
		end;

		if not v723 or p719 ~= v723.WorkedOnBy then
			return;
		end;

		if Util:GetActor(p719) and p721 then
			Actors:IncrementActorStats(p719, {
				Action = "Disarmed an Azure trap",
				Money = 5,
				EXP = 5,
				RewardType = nil
			});
		end;

		v723:GiveCharacterAtropa(p719.Character, u685.Config.AtropaOnDefuse);
		v723:EndQTE(p721);
	end);
	u685.NetworkConnections.UpdateMouse = { `{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT" };
	Network:SetConnection(`{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", function(p724, p725)

		if p724 ~= u685.Player then
			p724:Kick();

			return;
		end;

		if typeof(p725) ~= "Vector3" or p725.X ~= p725.X or p725.Y ~= p725.Y
			or p725.Z ~= p725.Z or p725.Magnitude == math.huge then
			return;
		end;

		local v726 = (p725.Magnitude <= 0.001 or math.isinf(p725.Magnitude)) and Vector3.new(0, 0, 1) or p725;
		u685.State.MousePosition = v726;
		u685.State.LastMouseUpdate = os.clock();
	end);
	u685.NetworkConnections.Grab = { `{u685.Player.Name}AzureRequestGrab`, "REMOTE_FUNCTION" };
	Network:SetConnection(`{u685.Player.Name}AzureRequestGrab`, "REMOTE_FUNCTION", function(p727, u728)

		if p727 ~= u685.Player then
			return false;
		end;

		if not u685.State.HomingActive then
			return false;
		end;

		if not Hitboxes:LineOfSight(u685.Rig, u728) then
			return false;
		end;

		u685.AbilitiesDisabled = true;
		u685.DisabledAbilities = {};
		spawn(function()

			u685.State.HomingActive = false;
			__pcallMethod("sv_GrabSurvivor", u685, u728);
		end);

		return true;
	end);
	u685.State.RootDistances = { {
			Distance = 0,
			Origin = nil
		}, {
			Distance = 3.3333333333333335,
			Origin = nil
		}, {
			Distance = 6.666666666666667,
			Origin = nil
		} };
	local u729 = Vector3.new(0, 0, 0);
	u685.Maid:Add(RunService.Heartbeat:Connect(function()

		local v730 = {};
		local v731 = u685.Rig.PrimaryPart.Position + Vector3.new(0, -u685.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		local Magnitude = (v731 - u729).Magnitude;

		if Magnitude <= 0.001 then
			return;
		end;

		for _, v in pairs(u685.State.RootDistances) do
			if v.Origin == nil then
				v.Origin = v731;
			end;

			local v732 = v.Distance + Magnitude;

			if v732 >= 10 then
				v730[#v730 + 1] = { v.Origin, v731 };
				v732 = v732 % 10;
				v.Origin = v731;
			end;

			v.Distance = v732;
		end;

		u729 = v731;

		if not u685.State.ControllingGolem then
			return;
		end;

		for _, v in pairs(v730) do
			local v733 = v[1] - v[2];
			u685:PCallAllClients("GREP", CFrame.new(v[2], v[2] + (v733.Magnitude <= 0.001 and Vector3.new(0, 0, 1) or v733.Unit)) * CFrame.new((math.random() - 0.5) / 0.5 * 5 / 4, 0, -5), Vector3.new(5, 0, 10), false);
		end;
	end));
end;

function u77.Destroyed(p734, p735)

	if p735.Destroyed then
		return;
	end;

	p735.Destroyed = true;
	if u2 and p735.State and p735.State.AzureGrabCleanup then
		p735.State.AzureGrabCleanup();
	end;

	if u1 then
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p735, false);
		__pcallMethod("lcl_ResetGrabVisuals", p735);
		__pcallMethod("lcl_SetGrabSprintDisabled", p735, false);
		p735.LookFlag = nil;
		if p735.State then p735.State.GrabAimingSequence = nil end;
		if p735.Rig then p735.Rig:SetAttribute("AzureGrabFacing", nil) end;
		__pcallMethod("lcl_SetGrabAbilityLocks", p735, false);
		__pcallMethod("lcl_SetGrabStaminaRegenReduction", p735, false);
		__pcallMethod("lcl_ClearRemoveAllFlowers", p735);
	end;

	p735.Maid:Destroy();

	for i, v in p735.ConnectionDictionary do
		v:Disconnect();
		p735.NetworkConnections[i] = nil;
	end;

	for i, v in p735.NetworkConnections do
		Network:RemoveConnection(v[1], v[2]);
		p735.NetworkConnections[i] = nil;
	end;

	for _, v in p735.Instances do
		if typeof(v) == "table" then
			for _, v2 in v do
				if v2 and v2.Parent then
					v2:Destroy();
				end;
			end;
		else
			v:Destroy();
		end;
	end;
end;

function u77.OnIntroduction(p736, u737, p738, u739)

	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 3);
	local CurrentCamera = workspace.CurrentCamera;

	local function __initialize()

		Lighting:SetCustomLighting(u737.Config.Instances.VictoryLighting);
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
		Util:PlayDummyCutsceneAnimations(u737, u739, "Introduction");

		if not CurrentCamera then
			return;
		end;

		CurrentCamera.FieldOfView = 18;
	end;

	workspace.Misc:WaitForChild(u737.Player.Name .. "CameraRig", 3);
	local v740 = u737.Config.Instances.Spawn:Clone();
	v740.PrimaryPart.Anchored = true;
	v740:PivotTo(KillerCutsceneBackground.PrimaryPart.CFrame);
	v740.Parent = KillerCutsceneBackground;
	game.Debris:AddItem(v740, 15);
	local v741 = AnimationSupport.Load(Util, v740, (u737.Config.Animations.Introduction or {}).SpawnRig, true);
	v741:Play(0);
	local v742 = os.clock();
	v741.TimePosition = os.clock() - v742;
	spawn(__initialize);
	task.delay(u739, function()

		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
		Lighting:SetAsCurrentLighting();
	end);
	task.wait(1.2666666666666666);
	local MassInfectionShockwaveVignette = u737.Config.Instances.MassInfectionShockwaveVignette;
	local u743;

	if MassInfectionShockwaveVignette then
		u743 = MassInfectionShockwaveVignette:Clone();
	else
		u743 = MassInfectionShockwaveVignette;
	end;

	u743.Name = "AZUREQUICKSHINE";
	u743.Parent = u737.Player.PlayerGui;
	local u744 = u743:FindFirstChildOfClass("ImageLabel");

	if MassInfectionShockwaveVignette then
		u744.ImageTransparency = 1;
		TweenService:Create(u744, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play();
		task.delay(0.2, function()

			TweenService:Create(u744, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play();
		end);
		task.delay(1, function()

			u743:Destroy();
		end);
	end;

	task.wait(1.5333333333333334);
	local MassInfectionShockwaveVignette2 = u737.Config.Instances.MassInfectionShockwaveVignette;
	local u745;

	if MassInfectionShockwaveVignette2 then
		u745 = MassInfectionShockwaveVignette2:Clone();
	else
		u745 = MassInfectionShockwaveVignette2;
	end;

	u745.Name = "AZUREQUICKSHINE";
	u745.Parent = u737.Player.PlayerGui;
	local u746 = u745:FindFirstChildOfClass("ImageLabel");

	if MassInfectionShockwaveVignette2 then
		u746.ImageTransparency = 1;
		TweenService:Create(u746, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play();
		task.delay(0.2, function()

			TweenService:Create(u746, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play();
		end);
		task.delay(1, function()

			u745:Destroy();
		end);
	end;
end;

function u77.OnVictory(p747, p748, u749, u750, u751)

	if p748 ~= "Start" then
		if p748 == "End" then
			Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
			Lighting:SetAsCurrentLighting();
			local AzureStabCC = u4.PlayerGui:FindFirstChild("AzureStabCC");

			if AzureStabCC then
				AzureStabCC:Destroy();
			end;

			local AzureStabCC2 = u4.PlayerGui:FindFirstChild("AzureStabCC2");

			if AzureStabCC2 then
				AzureStabCC2:Destroy();
			end;
		end;

		return;
	end;

	Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
	local CurrentCamera = workspace.CurrentCamera;
	CurrentCamera.FieldOfView = 40;
	Lighting:SetCustomLighting(u749.Config.Instances.VictoryLighting);
	task.spawn(function()

		local v752 = os.clock();
		local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
		local v753 = u749.Config.Instances.GhostKnife:Clone();
		v753.Parent = u750.PrimaryPart;
		v753.GhostWeld.Part0 = u750["Right Arm"];
		game.Debris:AddItem(v753, 15);
		local v754 = u749.Config.Instances.Golem:Clone();
		u749.Config.Instances.AnimController:Clone().Parent = v754;
		v754.PrimaryPart.Anchored = true;
		v754:PivotTo(KillerCutsceneBackground.PrimaryPart.CFrame);
		v754.Parent = KillerCutsceneBackground;
		v754:PivotTo(v754:GetPivot() * CFrame.new(0, -3, 0) * CFrame.Angles(0, 0, 0));
		game.Debris:AddItem(v754, 15);
		local v755 = AnimationSupport.Load(Util, v754, "rbxassetid://117770287268670", true);
		v755:Play(0);
		v755.TimePosition = os.clock() - v752;
		TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			FieldOfView = 55
		}):Play();
		task.wait(4.25);
		local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting);
		ColorCorrectionEffect.Name = "AzureStabCC";
		ColorCorrectionEffect.Contrast = 0;
		ColorCorrectionEffect.Brightness = 0;
		ColorCorrectionEffect.Saturation = 0;
		ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1);
		TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			Brightness = 0,
			Contrast = 1,
			Saturation = 4,
			TintColor = Color3.new(0.72549, 0, 0.92549)
		}):Play();
		game.Debris:AddItem(ColorCorrectionEffect, u751);
		TweenService:Create(CurrentCamera, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			FieldOfView = 65
		}):Play();
		task.wait(2.5833333333333335);
		local ColorCorrectionEffect2 = Instance.new("ColorCorrectionEffect", game.Lighting);
		ColorCorrectionEffect2.Name = "AzureStabCC2";
		ColorCorrectionEffect2.Contrast = 0;
		ColorCorrectionEffect2.Brightness = 0;
		ColorCorrectionEffect2.TintColor = Color3.new(1, 1, 1);
		game.Debris:AddItem(ColorCorrectionEffect2, u751);
		TweenService:Create(ColorCorrectionEffect2, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Brightness = -2,
			Contrast = 1,
			Saturation = 3,
			TintColor = Color3.new(0, 0, 0)
		}):Play();
	end);
end;

function u77.OnInflictedDamage(p756, p757, p758)

	__pcallMethod("sv_AddOblationProgress", p756, p758 * p756.Config.Oblation.BuildPerDamage);
end;

function u77.OnKill(p759, p760, p761)
	if p760.Parent == workspace.Players.Survivors or workspace:GetAttribute("FriendlyFire") then
		local State = p759.State;
		State.KilledSurvivors = State.KilledSurvivors + 1;
	end;
end;

function u77.OnExecution(_,actor,victim)
 return require(script.ExecutionCompatibility).Run(actor,victim)
end;


return u77;
