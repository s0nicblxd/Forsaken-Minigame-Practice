assert(not game:GetService("RunService"):IsRunning(),"Stop Play before installing the combined FBM fix.")
local function find(path)local object=game;for segment in path:gmatch("[^/]+")do object=object and object:FindFirstChild(segment)end;return object end
local changes={
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);]==========],after=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);
local GrabOwnership = require(game.ReplicatedStorage.Modules.GrabOwnership);]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                    if v332 then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========],after=[==========[                                    if v332 then
                                        return;
                                    elseif not GrabOwnership.CanEnter(v310.Rig, v333, "DemonicPursuit") then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========],after=[==========[                                        local pursuitLease = GrabOwnership.BeginPursuit(v310, v333)
                                        if not pursuitLease then return end
                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        v346:Play(0.05);]==========],after=[==========[                                        pursuitLease.VictimTrack = v346
                                        v346:Play(0.05);]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            for v352, v353 in pairs(v347) do]==========],after=[==========[                                            if not pursuitLease.Active then
                                                if v351 then v351:Disconnect(); v351 = nil end
                                                return
                                            end
                                            for v352, v353 in pairs(v347) do]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========],after=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                if next(v347) then pursuitLease:Release("Interrupted") else pursuitLease:MarkComplete() end
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            task.delay(5, function() --[[ Line: 1489 ]]
                                                -- upvalues: v351 (ref)
                                                if v351 then
                                                    v351:Disconnect();
                                                    v351 = nil;
                                                end;
                                            end);]==========],after=[==========[                                            if not next(v347) then pursuitLease:MarkComplete(); if v351 then v351:Disconnect(); v351 = nil end end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");]==========],after=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");
                                local pursuitLease = v310.Cache and v310.Cache.FBMPursuitLease
                                if pursuitLease then pursuitLease:Release("Completed") end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                            task.wait(v356);
                            v310.AbilitiesDisabled = false;]==========],after=[==========[                            task.wait(v356);
                            if not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then
                                local lease = v310.Cache and v310.Cache.FBMPursuitLease
                                if lease then lease:Release("Interrupted") end
                                return
                            end
                            v310.AbilitiesDisabled = false;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========],after=[==========[                                            if not pursuitLease.Active or not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then return end
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[Util:CreateSpeedMultiplier(u650.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true);]==========],after=[==========[local fbmUnearthingNoSelfSlow = true]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[		local root, humanoid = rig.PrimaryPart, rig:FindFirstChildOfClass("Humanoid")]==========],after=[==========[        local grabLease = require(game.ReplicatedStorage.Modules.GrabOwnership).Acquire(rig, victim, "Azure", 45)
        if not grabLease then u77:sv_MissGrab(actor); return end
		local root, humanoid = rig.PrimaryPart, rig:FindFirstChildOfClass("Humanoid")]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[return not cleaned and not actor.Destroyed and alive(rig) and alive(victim)]==========],after=[==========[return not cleaned and grabLease.Active and not actor.Destroyed and alive(rig) and alive(victim)]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[			cleaned = true
			for _, connection in connections do connection:Disconnect() end]==========],after=[==========[			cleaned = true
            grabLease:Release("Completed")
			for _, connection in connections do connection:Disconnect() end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[		actor.State.GrabbingFlag = true
		actor.State.ThrowRequest = nil]==========],after=[==========[        grabLease:OnRelease(cleanup)
		actor.State.GrabbingFlag = true
		actor.State.ThrowRequest = nil]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);]==========],after=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);
local GrabOwnership = require(game.ReplicatedStorage.Modules.GrabOwnership);]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                    if v332 then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========],after=[==========[                                    if v332 then
                                        return;
                                    elseif not GrabOwnership.CanEnter(v310.Rig, v333, "DemonicPursuit") then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========],after=[==========[                                        local pursuitLease = GrabOwnership.BeginPursuit(v310, v333)
                                        if not pursuitLease then return end
                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        v346:Play(0.05);]==========],after=[==========[                                        pursuitLease.VictimTrack = v346
                                        v346:Play(0.05);]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            for v352, v353 in pairs(v347) do]==========],after=[==========[                                            if not pursuitLease.Active then
                                                if v351 then v351:Disconnect(); v351 = nil end
                                                return
                                            end
                                            for v352, v353 in pairs(v347) do]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========],after=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                if next(v347) then pursuitLease:Release("Interrupted") else pursuitLease:MarkComplete() end
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            task.delay(5, function() --[[ Line: 1489 ]]
                                                -- upvalues: v351 (ref)
                                                if v351 then
                                                    v351:Disconnect();
                                                    v351 = nil;
                                                end;
                                            end);]==========],after=[==========[                                            if not next(v347) then pursuitLease:MarkComplete(); if v351 then v351:Disconnect(); v351 = nil end end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");]==========],after=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");
                                local pursuitLease = v310.Cache and v310.Cache.FBMPursuitLease
                                if pursuitLease then pursuitLease:Release("Completed") end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                            task.wait(v356);
                            v310.AbilitiesDisabled = false;]==========],after=[==========[                            task.wait(v356);
                            if not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then
                                local lease = v310.Cache and v310.Cache.FBMPursuitLease
                                if lease then lease:Release("Interrupted") end
                                return
                            end
                            v310.AbilitiesDisabled = false;]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========],after=[==========[                                            if not pursuitLease.Active or not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then return end
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[Util:CreateSpeedMultiplier(p173.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true)]==========],after=[==========[local fbmUnearthingNoSelfSlow = true]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[		p64.State.GrabbingFlag = true

		local Grab = p64.Config.Grab]==========],after=[==========[        if not require(game.ReplicatedStorage.Modules.GrabOwnership).CanEnter(p64.Rig, p65, "Azure") then return end
		p64.State.GrabbingFlag = true

		local Grab = p64.Config.Grab]==========]},
{path=[==========[ReplicatedStorage/Modules/Statuses]==========],before=[==========[	if not v14 or not v14.Parent then return end]==========],after=[==========[    local statusHumanoid = v14 and v14:FindFirstChildOfClass("Humanoid")
    if not v14 or not v14.Parent or v14:HasTag("Ghost") or not statusHumanoid or statusHumanoid.Health <= 0 then return end]==========]},
{path=[==========[ReplicatedStorage/Modules/Statuses]==========],before=[==========[					if not v69.Parent or not v72.Character.Parent or v72.TimePast >= v72.TimeRequired then]==========],after=[==========[                    local character = v72.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if not v69.Parent or not character or not character.Parent or character:HasTag("Ghost") or not humanoid or humanoid.Health <= 0 or (v69:IsA("Player") and v69.Character ~= character) or v72.TimePast >= v72.TimeRequired then]==========]},
{path=[==========[ReplicatedStorage/Modules/StatusEffects/Resistance]==========],before=[==========[			require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p2.Character, 1, "ResistanceStatus", 0)]==========],after=[==========[            local folder = p2.Character:FindFirstChild("ResistanceMultipliers")
            local multiplier = folder and folder:FindFirstChild("ResistanceStatus")
            if multiplier then multiplier:Destroy() end]==========]},
{path=[==========[ReplicatedStorage/Modules/StatusEffects/Vulnerable]==========],before=[==========[			require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p2.Character, 1, "VulnerableStatus", 0)]==========],after=[==========[            local folder = p2.Character:FindFirstChild("ResistanceMultipliers")
            local multiplier = folder and folder:FindFirstChild("VulnerableStatus")
            if multiplier then multiplier:Destroy() end]==========]},
{path=[==========[ReplicatedStorage/Modules/StatusEffects/Hemmorhage]==========],before=[==========[not Util:IsAlive(p5.Character) or not p5.Character:IsDescendantOf(workspace.Players.Survivors)]==========],after=[==========[not Util:IsAlive(p5.Character) or p5.Character:HasTag("Ghost") or (p5.Character.Parent ~= workspace.Players.Survivors and p5.Character.Parent ~= workspace.Players.Killers)]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]==========],before=[==========[                clone.Execute.Title.TextColor3 = Color3.fromRGB(255, 70, 70)]==========],after=[==========[                clone.Execute.ImageTransparency = 1
                clone.Execute.BackgroundTransparency = 1
                clone.Execute.BorderSizePixel = 0
                clone.Execute.Title.TextColor3 = Color3.fromRGB(255, 48, 60)
                if clone.Execute.Title.TextScaled then
                    local size = clone.Execute.Title.Size
                    clone.Execute.Title.Size = UDim2.new(size.X.Scale * 1.12, size.X.Offset * 1.12, size.Y.Scale * 1.12, size.Y.Offset * 1.12)
                else clone.Execute.Title.TextSize += 2 end]==========]}
}
local modules={
{path=[==========[ReplicatedStorage/Modules/GrabOwnership]==========],source=[==========[if not game:GetService("RunService"):IsServer() then return {} end
local Players = game:GetService("Players")
local Util = require(game.ReplicatedStorage.Modules.Util)
local Guard = {}
local busy = setmetatable({}, {__mode = "k"})
local serial = 0
local function alive(rig)
    local humanoid = rig and rig:FindFirstChildOfClass("Humanoid")
    return rig and rig:IsDescendantOf(workspace) and rig.PrimaryPart and humanoid and humanoid.Health > 0 and not rig:HasTag("Ghost")
end
local function reserved(rig, ownPursuit)
    if not alive(rig) or rig.PrimaryPart.Anchored or busy[rig] or rig:GetAttribute("AzureGrabbed") or rig:GetAttribute("BeingExecuted") then return true end
    if not ownPursuit and rig:GetAttribute("PursuitState") then return true end
    local actor = Util:GetActor(rig)
    return actor and actor.State and actor.State.GrabbingFlag == true or false
end
function Guard.CanEnter(owner, victim, kind)
    return owner ~= victim and not reserved(owner, kind == "DemonicPursuit") and not reserved(victim, false)
end
function Guard.Acquire(owner, victim, kind, timeout)
    if not Guard.CanEnter(owner, victim, kind) then return nil end
    serial += 1
    local token = tostring(serial)
    local lease = {Active = true, Owner = owner, Victim = victim, Kind = kind, Connections = {}}
    busy[owner], busy[victim] = lease, lease
    owner:SetAttribute("FBMGrabToken", token)
    victim:SetAttribute("FBMGrabToken", token)
    function lease:Release(reason)
        if not self.Active then return end
        self.Active = false
        self.Reason = reason
        for _, link in self.Connections do link:Disconnect() end
        table.clear(self.Connections)
        for _, rig in {owner, victim} do
            if busy[rig] == self then busy[rig] = nil end
            if rig:GetAttribute("FBMGrabToken") == token then rig:SetAttribute("FBMGrabToken", nil) end
        end
        if self.Callback then
            local ok, err = pcall(self.Callback, reason)
            if not ok then warn("[Grab cleanup] " .. tostring(err)) end
        end
    end
    function lease:MarkComplete()
        if not self.Active or self.VictimReleased then return end
        self.VictimReleased = true
        if busy[victim] == self then busy[victim] = nil end
        if victim:GetAttribute("FBMGrabToken") == token then victim:SetAttribute("FBMGrabToken", nil) end
    end
    function lease:OnRelease(callback)
        self.Callback = callback
        if not self.Active then callback(self.Reason) end
    end
    for _, rig in {owner, victim} do
        local function abort(reason) if rig == owner or not lease.VictimReleased then lease:Release(reason) end end
        table.insert(lease.Connections, rig.Destroying:Connect(function() abort("Removed") end))
        table.insert(lease.Connections, rig.AncestryChanged:Connect(function() if not rig:IsDescendantOf(workspace) then abort("Removed") end end))
        table.insert(lease.Connections, rig:FindFirstChildOfClass("Humanoid").Died:Connect(function() abort("Died") end))
        local player = Players:GetPlayerFromCharacter(rig)
        if player then
            table.insert(lease.Connections, player.CharacterRemoving:Connect(function(character) if character == rig then abort("Character changed") end end))
            table.insert(lease.Connections, Players.PlayerRemoving:Connect(function(departing) if departing == player then abort("Disconnected") end end))
        end
    end
    task.delay(timeout or 30, function() lease:Release("Timed out") end)
    return lease
end
function Guard.BeginPursuit(actor, victim)
    local rig = actor.Rig
    local lease = Guard.Acquire(rig, victim, "DemonicPursuit", 8)
    if not lease then return nil end
    local humanoid = victim:FindFirstChildOfClass("Humanoid")
    local platformStand = humanoid.PlatformStand
    actor.Cache = actor.Cache or {}
    actor.Cache.FBMPursuitLease = lease
    lease:OnRelease(function(reason)
        if actor.Cache and actor.Cache.FBMPursuitLease == lease then actor.Cache.FBMPursuitLease = nil end
        local function attempt(fn) local ok, err = pcall(fn);if not ok then warn("[Pursuit cleanup] " .. tostring(err)) end end
        if reason ~= "Completed" then
            if not lease.VictimReleased then
                attempt(function() Util:ToggleAnchored(victim, "DemonicPursuit", false) end)
                attempt(function() Util:RemoveStackableAttribute(victim, "NoItems", "DemonicPursuit") end)
                if humanoid.Parent and not victim:GetAttribute("Ragdolling") then humanoid.PlatformStand = platformStand end
            end
            attempt(function() Util:ToggleAnchored(rig, "DemonicPursuit", false) end)
            attempt(function() Util:RemoveInvincible(rig, "DemonicPursuit") end)
            if rig.Parent then rig:SetAttribute("PursuitState", nil) end
            if actor.Cache and actor.Cache.PursuitCutscene then attempt(function() actor.Cache.PursuitCutscene:Stop(0) end) end
            actor.AbilitiesDisabled = false
            local multipliers = rig:FindFirstChild("SpeedMultipliers")
            if multipliers then
                for _, name in {"666Pursuit", "666PursuitStart"} do local value = multipliers:FindFirstChild(name);if value then value:Destroy() end end
            end
            if not lease.VictimReleased and lease.VictimTrack then attempt(function() lease.VictimTrack:Stop(0) end) end
        end
    end)
    return lease
end
return Guard
]==========]},
{path=[==========[ServerScriptService/Server/Systems/Core/CombatCollisions]==========],source=[==========[local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local Util = require(game.ReplicatedStorage.Modules.Util)
local Collisions = {}
local links = {}
local rigs = {}
local function disconnect(list) for _, link in list do link:Disconnect() end end
function Collisions.Destroy()
    disconnect(links);table.clear(links)
    for _, state in rigs do disconnect(state.links) end
    table.clear(rigs)
end
local function bind(rig, role)
    if not rig:IsA("Model") or rigs[rig] or rig:HasTag("Ghost") then return end
    local state = {links = {}, parent = rig.Parent, configured = setmetatable({}, {__mode = "k"})}
    rigs[rig] = state
    local function part(part)
        if not part:IsA("BasePart") or state.configured[part] or rig:HasTag("Ghost") then return end
        if part.Parent ~= rig and part ~= rig.PrimaryPart then return end
        if part.Name == "CollisionHitbox" then
            part.CollisionGroup = role
            part.CanCollide = true
            part.CanQuery = true
        elseif part.Name == "QueryHitbox" then
            part.CollisionGroup = role
            part.CanCollide = false
            part.CanQuery = true
        elseif part == rig.PrimaryPart then part.CollisionGroup = role
        else return end
        state.configured[part] = true
    end
    table.insert(state.links, rig.DescendantAdded:Connect(part))
    table.insert(state.links, rig.AncestryChanged:Connect(function()
        if rig.Parent ~= state.parent then disconnect(state.links);rigs[rig] = nil end
    end))
    task.spawn(function()
        local root = rig.PrimaryPart or rig:FindFirstChild("HumanoidRootPart") or rig:WaitForChild("HumanoidRootPart", 10)
        local humanoid = rig:WaitForChild("Humanoid", 10)
        if not root or not humanoid or not rigs[rig] or rig:HasTag("Ghost") then return end
        if not rig.PrimaryPart then rig.PrimaryPart = root end
        if not rig:FindFirstChild("CollisionHitbox") or not rig:FindFirstChild("QueryHitbox") then
            local actor = Util:GetActor(rig)
            Util:AddHitboxes(actor or rig, role)
        end
        for _, item in rig:GetDescendants() do part(item) end
    end)
end
function Collisions.Start()
    if not RunService:IsServer() then return end
    Collisions.Destroy()
    for _, role in {"Survivors", "Killers"} do
        if not PhysicsService:IsCollisionGroupRegistered(role) then PhysicsService:RegisterCollisionGroup(role) end
    end
    for _, first in {"Survivors", "Killers"} do
        for _, second in {"Survivors", "Killers"} do PhysicsService:CollisionGroupSetCollidable(first, second, true) end
    end
    local folder = workspace:WaitForChild("Players")
    for _, role in {"Survivors", "Killers"} do
        local group = folder:WaitForChild(role)
        table.insert(links, group.ChildAdded:Connect(function(rig) bind(rig, role) end))
        for _, rig in group:GetChildren() do bind(rig, role) end
    end
end
return Collisions
]==========]}
}
local original,pending={},{}
for _,change in changes do
 local object=find(change.path)
 assert(object and object:IsA("ModuleScript"),"Missing "..change.path..". Nothing changed.")
 original[object]=original[object]or object.Source
 local source=pending[object]or object.Source:gsub("\r\n","\n")
 if not source:find(change.after,1,true)then
  local a,b=source:find(change.before,1,true)
  assert(a and not source:find(change.before,b+1,true),"Unsupported source block: "..change.path..". Nothing changed; send that module source.")
  source=source:sub(1,a-1)..change.after..source:sub(b+1)
 end
 pending[object]=source
end
local changed=false
for object,source in pending do if object.Source~=source then changed=true end end
for _,entry in modules do
 local parentPath,name=entry.path:match("^(.*)/([^/]+)$")
 entry.parent=find(parentPath);entry.name=name;entry.object=find(entry.path)
 assert(entry.parent,"Missing "..parentPath..". Nothing changed.")
 if entry.object then
  assert(entry.object:IsA("ModuleScript"),"Expected module: "..entry.path)
  original[entry.object]=entry.object.Source;pending[entry.object]=entry.source
  if entry.object.Source~=entry.source then changed=true end
 else changed=true end
end
if not changed then print("Combined FBM fix is already installed.");return end
local backup=Instance.new("Folder");backup.Name="FBMCombatFoundationBackup_"..os.time()
for object,source in original do
 local record=Instance.new("StringValue");record.Name=object:GetFullName();record.Value=source;record.Parent=backup
 local ref=Instance.new("ObjectValue");ref.Name="Target";ref.Value=object;ref.Parent=record
 local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=pending[object];installed.Parent=record
end
local created={}
local ok,err=pcall(function()
 for _,entry in modules do if not entry.object then
  local object=Instance.new("ModuleScript");object.Name=entry.name;table.insert(created,object);object.Source=entry.source;object.Parent=entry.parent
  local ref=Instance.new("ObjectValue");ref.Name="Created";ref.Value=object;ref.Parent=backup
 end end
 for object,source in pending do object.Source=source end
end)
if not ok then
 for object,source in original do pcall(function()object.Source=source end)end
 for _,object in created do object:Destroy()end
 backup:Destroy();error("Combined fix rolled back: "..tostring(err))
end
backup.Parent=game:GetService("ServerStorage")
print("Combined FBM fix installed. Start a fresh Play session. Backup: ServerStorage/"..backup.Name)
