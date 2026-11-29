assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Killers/Sixer/Config]========],edits={{[========[
SprintSpeed = 27,]========],[========[
SprintSpeed = 27.5,]========]},{[========[
ManicSpeed = 1.15,]========],[========[
ManicSpeed = 1.12,]========]},{[========[
ManicChaseSpeed = 1.1,]========],[========[
ManicChaseSpeed = 1.07,]========]},{[========[
ManicBuildRate = 0.1,]========],[========[
ManicBuildRate = 0.12,]========]},{[========[
ManicDecayRate = 0.1,]========],[========[
ManicDecayRate = 0.12,]========]},{[========[
PursuitHardDamageBonus = 0.4,]========],[========[
PursuitHardDamageBonus = 0.15,]========]},{[========[
PursuitEndlag = 1.25,]========],[========[
PursuitEndlag = 1.4,]========]},{[========[
CryHighlightDuration = 12,]========],[========[
CryHighlightDuration = 11,]========]},{[========[
CryHuntingSize = 0.9,]========],[========[
CryHuntingSize = 1,]========]},{[========[
BloodOrbLifespan = 60,]========],[========[
BloodOrbLifespan = 90,]========]},{[========[
PursuitHold = NumberRange.new(0.5, 1.25),]========],[========[
PursuitHold = NumberRange.new(0.75, 1.25),
    PursuitDamageTiers = {{0.75, 30}, {1, 35}, {1.25, 40}},
    PursuitHuntBonusDamage = 5,]========]},{[========[
CryShockwaveSize = NumberRange.new(6.6, 6.9),]========],[========[
CryShockwaveSize = NumberRange.new(6.07, 6.35),]========]},{[========[
EcholocationDuration = NumberRange.new(5, 20),]========],[========[
EcholocationDuration = NumberRange.new(5, 15),]========]},{[========[
EcholocationDistance = NumberRange.new(15, 200),]========],[========[
EcholocationDistance = NumberRange.new(15, 150),]========]},{[========[
CryWindup = 0.7,]========],[========[
CryWindup = 0.7,
    CryCastSlowness = 0.75,]========]},{[========[
BloodOrbLifespan = 90,]========],[========[
BloodOrbLifespan = 90,
    BloodOrbAttractionSpeed = 70,
    HemorrhageDuration = 100,]========]},{[========[
    EviscerateSlowness = {
        Level = 1, 
        Duration = 2, 
        AppliedFrom = "Guest666"
    }, 
]========],[========[
    EviscerateSlowness = {
        Level = 1, 
        Duration = 2.5, 
        AppliedFrom = "Guest666"
    }, 
]========]},{[========[
    CryHuntSelfStatuses = {
        Speed = {
            Duration = 3, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }, 
        Strength = {
            Duration = 8, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }
    }, 
]========],[========[
    CryHuntSelfStatuses = {
        Speed = {
            Duration = 2, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }, 
        Strength = {
            Duration = 6, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }
    }, 
]========]},{[========[
    ManicColorCorrectionProperties = {
        Saturation = 0.35, 
        Contrast = 0.2, 
        TintColor = Color3.new(1, 0.9, 0.9)
    }, 
]========],[========[
    ManicColorCorrectionProperties = {
        Saturation = 0.3, 
        Contrast = 0.1,
        Brightness = 0.03, 
        TintColor = Color3.new(0.941176, 0.498039, 0.498039)
    }, 
]========]},{[========[
Missing this attack will inflict]========],[========[
Using this attack will inflict]========]},{[========[
for %*s.\n"):format(v1.EviscerateSlowness.Duration)]========],[========[
for %*s on a miss, or half that duration on a hit.\n"):format(v1.EviscerateSlowness.Duration)]========]},{[========[
Damage: 26 - %*]========],[========[
Damage: 30 - %*]========]},{[========[
cooldowns by %*s for each Blood Orb]========],[========[
cooldowns except Carving Slash by %*s for each Blood Orb]========]},{[========[
However, the shockwave has it's size reduced by 10%.]========],[========[
The cast slows Guest 666 by 25%. Blood Hunt does not reduce the shockwave size.]========]},{[========[
(+%* for every unhealable health point)]========],[========[
(+5 base damage and +%* per unhealable health point, capped at the target maximum health)]========]}}},
{path=[========[
ReplicatedStorage/Assets/Killers/Sixer/Behavior]========],edits={{[========[
local v1 = {};]========],[========[
local v1 = {};
local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);]========]},{[========[
Duration = 120]========],[========[
Duration = v81.Config.HemorrhageDuration or 100]========]},{[========[
v109.Rig.PrimaryPart.Size = Vector3.new(2.5, 3.700000047683716, 2, 0);]========],[========[
v109.Rig.PrimaryPart.Size = Vector3.new(2.5, 3.700000047683716, 2, 0);
    SixerBalance.NormalizeCollision(v109.Rig);]========]},{[========[
math.clamp((l_BloodOrbAttractRange_0 - l_Magnitude_1) / l_BloodOrbAttractRange_0 * 35, 0, 35)]========],[========[
SixerBalance.OrbSpeed(v109.Config, l_Magnitude_1)]========]},{[========[
v1.OnStunnedAbsolute = function(_, v281) --[[ Line: 1026 ]] --[[ Name: OnStunnedAbsolute ]]
    -- upvalues: l_RunService_0 (copy), v12 (copy)
    if l_RunService_0:IsClient() then
        return;
    else
        if v281.Hunting then
            v281.HeartbeatBlock = os.clock();
            v12:ApplyStatus(v281.Rig, "Slowness", {
                Level = 2, 
                Duration = 3, 
                AppliedFrom = "Guest666"
            });
            v12:ApplyStatus(v281.Rig, "Helpless", {
                Level = 1, 
                Duration = 1.5, 
                AppliedFrom = "Guest666"
            });
        end;
        return;
    end;
end;
]========],[========[
v1.OnStunnedAbsolute = function(_, _) end;
]========]},{[========[
if v300 == 0 then
                                                v12:ApplyStatus(v282.Rig, "Slowness", v282.Config.EviscerateSlowness);
                                            end;]========],[========[
SixerBalance.EviscerateRecovery(v282, v300 > 0);]========]},{[========[
local v329 = math.min(math.ceil(math.clamp(os.clock() - v317, l_PursuitHold_0.Min, l_PursuitHold_0.Max) / 0.25) * 0.25, l_PursuitHold_0.Max);]========],[========[
local v329 = math.clamp(os.clock() - v317, l_PursuitHold_0.Min, l_PursuitHold_0.Max);]========]},{[========[
local v330 = v310.Config.PursuitBaseDamage + (v310.Config.PursuitMaxDamage - v310.Config.PursuitBaseDamage) * (v329 / l_PursuitHold_0.Max);]========],[========[
local v330 = SixerBalance.PursuitDamage(v310.Config, v329);]========]},{[========[
                                        if v310.Hunting then
                                            local l_Humanoid_4 = v333:FindFirstChild("Humanoid");
                                            if l_Humanoid_4 then
                                                local v340 = l_Humanoid_4:GetAttribute("HardDamage") or 0;
                                                v330 = v330 + math.floor(v340 * v310.Config.PursuitHardDamageBonus);
                                            else
                                                local v341 = tostring(v333) .. " had no Humanoid??";
                                                warn("[G666]:", v341);
                                            end;
                                        end;
]========],[========[
                                        v330 = SixerBalance.PursuitDamage(v310.Config, v329, v310.Hunting, v333:FindFirstChildOfClass("Humanoid"));
]========]},{[========[
local v321 = nil;]========],[========[
local v321 = nil;
                    local pursuitMissStarted;]========]},{[========[
v326 = true;]========],[========[
v326 = true;
                            pursuitMissStarted = os.clock();]========]},{[========[
local v356 = v310.Config[("Pursuit%*Endlag"):format(v321)] or v310.Config.PursuitEndlag;]========],[========[
local v356 = v310.Config[("Pursuit%*Endlag"):format(v321)] or v310.Config.PursuitEndlag;
                            if v321 ~= "Hit" then v356 = SixerBalance.RemainingEndlag(v356, pursuitMissStarted, os.clock()); end;]========]},{[========[
v356 - 0.2, true]========],[========[
math.max(0, v356 - 0.2), true]========]},{[========[
local v407 = false;]========],[========[
local v407 = false;
                            local pursuitClientMissStarted;]========]},{[========[
v407 = true;
                                            v13:FireServerConnection]========],[========[
v407 = true;
                                            pursuitClientMissStarted = os.clock();
                                            v13:FireServerConnection]========]},{[========[
v407 = true;
                                        v13:FireServerConnection]========],[========[
v407 = true;
                                        pursuitClientMissStarted = os.clock();
                                        v13:FireServerConnection]========]},{[========[
local _ = v10:CreateSpeedMultiplier(v310.Player, 0.01, "666PursuitEndlag", v310.Config.PursuitEndlag, true);]========],[========[
v310.HeldAbilities.DemonicPursuit = nil;
                            local _ = v10:CreateSpeedMultiplier(v310.Player, 0.01, "666PursuitEndlag", SixerBalance.RemainingEndlag(v310.Config.PursuitEndlag, pursuitClientMissStarted, os.clock()), true);]========]},{[========[
local l_Humanoid_6 = v412.Rig.Humanoid;]========],[========[
local l_Humanoid_6 = v412.Rig.Humanoid;
                v10:CreateSpeedMultiplier(v412.Rig, l_Config_1.CryCastSlowness, "666CryCast", l_CryWindup_0 + l_CryEndlag_0, true);]========]},{[========[
v9:Play(v440.Config.Sounds.Echolocation, {
                    Parent = v440.Rig.PrimaryPart, 
                    Volume = 0.56, 
                    RollOffMaxDistance = 100
                });]========],[========[
v9:Play(v440.Config.Sounds.Echolocation, {
                    Parent = workspace.Sounds,
                    Volume = 0.56
                });]========]},{[========[
if v536 ~= 1 and v543:IsDescendantOf(workspace.Players.Survivors) then]========],[========[
if v530.Hunting and v543:IsDescendantOf(workspace.Players.Survivors) then]========]},{[========[
game.Debris:AddItem(v552, 60);]========],[========[
game.Debris:AddItem(v552, v549.Config.BloodOrbLifespan);]========]},{[========[
if v570 then]========],[========[
if v568 ~= "Carving Slash" and v570 then]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Sixer/Config]========],edits={{[========[
SprintSpeed = 27,]========],[========[
SprintSpeed = 27.5,]========]},{[========[
ManicSpeed = 1.15,]========],[========[
ManicSpeed = 1.12,]========]},{[========[
ManicChaseSpeed = 1.1,]========],[========[
ManicChaseSpeed = 1.07,]========]},{[========[
ManicBuildRate = 0.1,]========],[========[
ManicBuildRate = 0.12,]========]},{[========[
ManicDecayRate = 0.1,]========],[========[
ManicDecayRate = 0.12,]========]},{[========[
PursuitHardDamageBonus = 0.4,]========],[========[
PursuitHardDamageBonus = 0.15,]========]},{[========[
PursuitEndlag = 1.25,]========],[========[
PursuitEndlag = 1.4,]========]},{[========[
CryHighlightDuration = 12,]========],[========[
CryHighlightDuration = 11,]========]},{[========[
CryHuntingSize = 0.9,]========],[========[
CryHuntingSize = 1,]========]},{[========[
BloodOrbLifespan = 60,]========],[========[
BloodOrbLifespan = 90,]========]},{[========[
PursuitHold = NumberRange.new(0.5, 1.25),]========],[========[
PursuitHold = NumberRange.new(0.75, 1.25),
    PursuitDamageTiers = {{0.75, 30}, {1, 35}, {1.25, 40}},
    PursuitHuntBonusDamage = 5,]========]},{[========[
CryShockwaveSize = NumberRange.new(6.6, 6.9),]========],[========[
CryShockwaveSize = NumberRange.new(6.07, 6.35),]========]},{[========[
EcholocationDuration = NumberRange.new(5, 20),]========],[========[
EcholocationDuration = NumberRange.new(5, 15),]========]},{[========[
EcholocationDistance = NumberRange.new(15, 200),]========],[========[
EcholocationDistance = NumberRange.new(15, 150),]========]},{[========[
CryWindup = 0.7,]========],[========[
CryWindup = 0.7,
    CryCastSlowness = 0.75,]========]},{[========[
BloodOrbLifespan = 90,]========],[========[
BloodOrbLifespan = 90,
    BloodOrbAttractionSpeed = 70,
    HemorrhageDuration = 100,]========]},{[========[
    EviscerateSlowness = {
        Level = 1, 
        Duration = 2, 
        AppliedFrom = "Guest666"
    }, 
]========],[========[
    EviscerateSlowness = {
        Level = 1, 
        Duration = 2.5, 
        AppliedFrom = "Guest666"
    }, 
]========]},{[========[
    CryHuntSelfStatuses = {
        Speed = {
            Duration = 3, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }, 
        Strength = {
            Duration = 8, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }
    }, 
]========],[========[
    CryHuntSelfStatuses = {
        Speed = {
            Duration = 2, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }, 
        Strength = {
            Duration = 6, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }
    }, 
]========]},{[========[
    ManicColorCorrectionProperties = {
        Saturation = 0.35, 
        Contrast = 0.2, 
        TintColor = Color3.new(1, 0.9, 0.9)
    }, 
]========],[========[
    ManicColorCorrectionProperties = {
        Saturation = 0.3, 
        Contrast = 0.1,
        Brightness = 0.03, 
        TintColor = Color3.new(0.941176, 0.498039, 0.498039)
    }, 
]========]},{[========[
Missing this attack will inflict]========],[========[
Using this attack will inflict]========]},{[========[
for %*s.\n"):format(v1.EviscerateSlowness.Duration)]========],[========[
for %*s on a miss, or half that duration on a hit.\n"):format(v1.EviscerateSlowness.Duration)]========]},{[========[
Damage: 26 - %*]========],[========[
Damage: 30 - %*]========]},{[========[
cooldowns by %*s for each Blood Orb]========],[========[
cooldowns except Carving Slash by %*s for each Blood Orb]========]},{[========[
However, the shockwave has it's size reduced by 10%.]========],[========[
The cast slows Guest 666 by 25%. Blood Hunt does not reduce the shockwave size.]========]},{[========[
(+%* for every unhealable health point)]========],[========[
(+5 base damage and +%* per unhealable health point, capped at the target maximum health)]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Sixer/Behavior]========],edits={{[========[
local v1 = {};]========],[========[
local v1 = {};
local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);]========]},{[========[
Duration = 120]========],[========[
Duration = v81.Config.HemorrhageDuration or 100]========]},{[========[
v109.Rig.PrimaryPart.Size = Vector3.new(2.5, 3.700000047683716, 2, 0);]========],[========[
v109.Rig.PrimaryPart.Size = Vector3.new(2.5, 3.700000047683716, 2, 0);
    SixerBalance.NormalizeCollision(v109.Rig);]========]},{[========[
math.clamp((l_BloodOrbAttractRange_0 - l_Magnitude_1) / l_BloodOrbAttractRange_0 * 35, 0, 35)]========],[========[
SixerBalance.OrbSpeed(v109.Config, l_Magnitude_1)]========]},{[========[
v1.OnStunnedAbsolute = function(_, v281) --[[ Line: 1026 ]] --[[ Name: OnStunnedAbsolute ]]
    -- upvalues: l_RunService_0 (copy), v12 (copy)
    if l_RunService_0:IsClient() then
        return;
    else
        if v281.Hunting then
            v281.HeartbeatBlock = os.clock();
            v12:ApplyStatus(v281.Rig, "Slowness", {
                Level = 2, 
                Duration = 3, 
                AppliedFrom = "Guest666"
            });
            v12:ApplyStatus(v281.Rig, "Helpless", {
                Level = 1, 
                Duration = 1.5, 
                AppliedFrom = "Guest666"
            });
        end;
        return;
    end;
end;
]========],[========[
v1.OnStunnedAbsolute = function(_, _) end;
]========]},{[========[
if v300 == 0 then
                                                v12:ApplyStatus(v282.Rig, "Slowness", v282.Config.EviscerateSlowness);
                                            end;]========],[========[
SixerBalance.EviscerateRecovery(v282, v300 > 0);]========]},{[========[
local v329 = math.min(math.ceil(math.clamp(os.clock() - v317, l_PursuitHold_0.Min, l_PursuitHold_0.Max) / 0.25) * 0.25, l_PursuitHold_0.Max);]========],[========[
local v329 = math.clamp(os.clock() - v317, l_PursuitHold_0.Min, l_PursuitHold_0.Max);]========]},{[========[
local v330 = v310.Config.PursuitBaseDamage + (v310.Config.PursuitMaxDamage - v310.Config.PursuitBaseDamage) * (v329 / l_PursuitHold_0.Max);]========],[========[
local v330 = SixerBalance.PursuitDamage(v310.Config, v329);]========]},{[========[
                                        if v310.Hunting then
                                            local l_Humanoid_4 = v333:FindFirstChild("Humanoid");
                                            if l_Humanoid_4 then
                                                local v340 = l_Humanoid_4:GetAttribute("HardDamage") or 0;
                                                v330 = v330 + math.floor(v340 * v310.Config.PursuitHardDamageBonus);
                                            else
                                                local v341 = tostring(v333) .. " had no Humanoid??";
                                                warn("[G666]:", v341);
                                            end;
                                        end;
]========],[========[
                                        v330 = SixerBalance.PursuitDamage(v310.Config, v329, v310.Hunting, v333:FindFirstChildOfClass("Humanoid"));
]========]},{[========[
local v321 = nil;]========],[========[
local v321 = nil;
                    local pursuitMissStarted;]========]},{[========[
v326 = true;]========],[========[
v326 = true;
                            pursuitMissStarted = os.clock();]========]},{[========[
local v356 = v310.Config[("Pursuit%*Endlag"):format(v321)] or v310.Config.PursuitEndlag;]========],[========[
local v356 = v310.Config[("Pursuit%*Endlag"):format(v321)] or v310.Config.PursuitEndlag;
                            if v321 ~= "Hit" then v356 = SixerBalance.RemainingEndlag(v356, pursuitMissStarted, os.clock()); end;]========]},{[========[
v356 - 0.2, true]========],[========[
math.max(0, v356 - 0.2), true]========]},{[========[
local v407 = false;]========],[========[
local v407 = false;
                            local pursuitClientMissStarted;]========]},{[========[
v407 = true;
                                            v13:FireServerConnection]========],[========[
v407 = true;
                                            pursuitClientMissStarted = os.clock();
                                            v13:FireServerConnection]========]},{[========[
v407 = true;
                                        v13:FireServerConnection]========],[========[
v407 = true;
                                        pursuitClientMissStarted = os.clock();
                                        v13:FireServerConnection]========]},{[========[
local _ = v10:CreateSpeedMultiplier(v310.Player, 0.01, "666PursuitEndlag", v310.Config.PursuitEndlag, true);]========],[========[
v310.HeldAbilities.DemonicPursuit = nil;
                            local _ = v10:CreateSpeedMultiplier(v310.Player, 0.01, "666PursuitEndlag", SixerBalance.RemainingEndlag(v310.Config.PursuitEndlag, pursuitClientMissStarted, os.clock()), true);]========]},{[========[
local l_Humanoid_6 = v412.Rig.Humanoid;]========],[========[
local l_Humanoid_6 = v412.Rig.Humanoid;
                v10:CreateSpeedMultiplier(v412.Rig, l_Config_1.CryCastSlowness, "666CryCast", l_CryWindup_0 + l_CryEndlag_0, true);]========]},{[========[
v9:Play(v440.Config.Sounds.Echolocation, {
                    Parent = v440.Rig.PrimaryPart, 
                    Volume = 0.56, 
                    RollOffMaxDistance = 100
                });]========],[========[
v9:Play(v440.Config.Sounds.Echolocation, {
                    Parent = workspace.Sounds,
                    Volume = 0.56
                });]========]},{[========[
if v536 ~= 1 and v543:IsDescendantOf(workspace.Players.Survivors) then]========],[========[
if v530.Hunting and v543:IsDescendantOf(workspace.Players.Survivors) then]========]},{[========[
game.Debris:AddItem(v552, 60);]========],[========[
game.Debris:AddItem(v552, v549.Config.BloodOrbLifespan);]========]},{[========[
if v570 then]========],[========[
if v568 ~= "Carving Slash" and v570 then]========]}}}}
local helperSource=[========[
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)
local Balance = {}
function Balance.PursuitDamage(config, heldTime, hunting, humanoid)
    local damage = 30
    for _, tier in config.PursuitDamageTiers or {{0.75, 30}, {1, 35}, {1.25, 40}} do
        if heldTime >= tier[1] then damage = tier[2] end
    end
    if hunting then
        damage += config.PursuitHuntBonusDamage or 5
        if humanoid then
            local hardDamage = math.clamp(humanoid:GetAttribute("HardDamage") or 0, 0, humanoid.MaxHealth)
            damage += math.floor(hardDamage * (config.PursuitHardDamageBonus or 0.15))
        end
    end
    return damage
end
function Balance.EviscerateRecovery(actor, hit)
    local status = table.clone(actor.Config.EviscerateSlowness)
    if hit then status.Duration *= 0.5 end
    Statuses:ApplyStatus(actor.Rig, "Slowness", status)
end
function Balance.OrbSpeed(config, distance)
    local speed = config.BloodOrbAttractionSpeed or 70
    return math.clamp((config.BloodOrbAttractRange - distance) / config.BloodOrbAttractRange * speed, 0, speed)
end
function Balance.RemainingEndlag(duration, started, now)
    return math.max(0, duration - (started and math.max(0, now - started) or 0))
end
function Balance.NormalizeCollision(rig)
    local function resize(part)
        if part.Name == "CollisionHitbox" and part:IsA("BasePart") then
            part.Size = Vector3.new(2.5, part.Size.Y, 2.5)
        end
    end
    local part = rig:FindFirstChild("CollisionHitbox")
    if part then resize(part); return end
    local added, destroying
    added = rig.ChildAdded:Connect(function(child)
        if child.Name == "CollisionHitbox" then
            resize(child)
            added:Disconnect()
            destroying:Disconnect()
        end
    end)
    destroying = rig.Destroying:Connect(function() added:Disconnect(); destroying:Disconnect() end)
end
return Balance
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("SixerBalance")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different SixerBalance helper exists. Nothing changed.")
local planned={}
for _,change in changes do
 change.object=find(change.path);change.before=change.object.Source
 local source=change.before
 for _,edit in change.edits do
  if not source:find(edit[2],1,true)then
   local first,last=source:find(edit[1],1,true)
   assert(first and not source:find(edit[1],last+1,true),"Unsupported or ambiguous Source: "..change.path..". Nothing changed; send its current Source.")
   source=source:sub(1,first-1)..edit[2]..source:sub(last+1)
  end
 end
 change.after=source
 if source~=change.before then table.insert(planned,change)end
end
if #planned==0 and existing then print("Sixer update already installed.");return end
local backup=Instance.new("Folder");backup.Name="SixerUpdateBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="SixerBalance";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Sixer updates installed. Save and restart Play. Backup: "..backup:GetFullName())
