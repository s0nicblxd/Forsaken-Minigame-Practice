assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Killers/1x1x1x1/Config]========],edits={{[========[
Speed = 8,]========],[========[
Speed = 8.5,]========]},{[========[
SprintSpeed = 27,]========],[========[
SprintSpeed = 27.25,]========]},{[========[
MassInfectionCooldown = 15,]========],[========[
MassInfectionCooldown = 17,]========]},{[========[
MassInfectionSlashDamage = 25,]========],[========[
MassInfectionSlashDamage = 20,]========]},{[========[
MassInfectionShockwaveSpeed = 100,]========],[========[
MassInfectionShockwaveSpeed = 125,]========]},{[========[
MassInfectionShockwaveLifetime = 6,]========],[========[
MassInfectionShockwaveLifetime = 1.5,]========]},{[========[
MassInfectionShockwaveDamage = 30,]========],[========[
MassInfectionShockwaveDamage = 18,]========]},{[========[
EntanglementCooldown = 15,]========],[========[
EntanglementCooldown = 18,]========]},{[========[
EntanglementSpeed = 125,]========],[========[
EntanglementSpeed = 150,]========]},{[========[
EntanglementPullFactor = 40.92,]========],[========[
EntanglementPullFactor = 20.46,]========]},{[========[
EntanglementHelplessDuration = 6,]========],[========[
EntanglementHelplessDuration = 5,]========]},{[========[
ZombieTargetRange = 24,]========],[========[
ZombieTargetRange = 20,]========]},{[========[
ZombieLoseFocusRange = 40,]========],[========[
ZombieLoseFocusRange = 30,]========]},{[========[
ZombieKillSpeedDuration = 8,]========],[========[
ZombieKillSpeedDuration = 7,]========]},{[========[
MassInfectionSlashDamage = 20,]========],[========[
MassInfectionSlashDamage = 20,
    MassInfectionWindup = 1.5,
    MassInfectionWindupSoundRange = 240,
    MassInfectionHitEffects = {{"Speed", {Level = 2, Duration = 1.5}}},]========]},{[========[
EntanglementDamage = 10,]========],[========[
EntanglementDamage = 10,
    EntanglementMinStunDuration = 0.5,
    EntanglementMaxStunDuration = 0.75,
    EntanglementMaxStunDistance = 75,
    EntanglementGlitchedPullMultiplier = 1.75,]========]},{[========[
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }, 
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
]========],[========[
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 4
            }
        }, 
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
]========]},{[========[
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
]========],[========[
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
]========]},{[========[
    UnstableEyeEffects = {
        {
            "Speed", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
                Duration = 7
            }
        }
    }, 
]========],[========[
    UnstableEyeEffects = {
        {
            "Speed", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 1
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 7
            }
        }
    }, 
]========]},{[========[
completely unable to move for 1s]========],[========[
immobilized for 0.5s at point-blank range, scaling linearly to 0.75s at 75 studs or farther]========]},{[========[
for 6s.\n]========],[========[
for 5s.\n]========]},{[========[
increased by 50%]========],[========[
increased by 75%]========]},{[========[
<b>Speed II</b> for 1.25s and <b>Blindness III</b>]========],[========[
<b>Speed II</b> for 1s and <b>Blindness II</b>]========]},{[========[
However, <b>MASS INFECTION</b> will not kill them.]========],[========[
<b>MASS INFECTION</b> can also damage and kill them.]========]},{[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"]========],[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Projectile damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "After a 1.5s windup, slash nearby targets for 20 damage and release a shockwave travelling at 125 studs per second. The shockwave applies Poisoned I for 4s and Glitched I for 5s; hitting a target grants Speed II for 1.5s. Close-range hits apply Poisoned V for 3s and Glitched II for 6s. Targets already afflicted with Glitched take 10 bonus projectile damage. The windup can be heard within 240 studs.\n"]========]}}},
{path=[========[
ReplicatedStorage/Assets/Killers/1x1x1x1/Behavior]========],edits={{[========[
local v6 = {};]========],[========[
local v6 = {};
local OneXBalance = require(game.ReplicatedStorage.Modules.OneXBalance);]========]},{[========[
    if v55.Name == "1x1x1x1Zombie" then
        local _ =]========],[========[
    if v55.Name == "1x1x1x1Zombie" then
        local minionHumanoid = v55:FindFirstChildOfClass("Humanoid");
        if not minionHumanoid or minionHumanoid.Health > 0 then return; end;
        local _ =]========]},{[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
]========],[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            return v64.Config.MassInfectionSlashDamage;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    v57(v64, v68);
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                return v47(v64, v74);
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                    v57(v64, v75);
                                    return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        OneXBalance.ProjectileHit(v64);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = v64.Config.MassInfectionWindupSoundRange
                        });
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup - 0.05, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup + 0.1, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, 1.1333333333333333);
                    v8:ToggleSprinting("MassInfection", false, v64.Config.MassInfectionWindup);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89 and v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.08
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(v64.Config.MassInfectionWindup, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        -- Speed is awarded only on a successful projectile hit.
                    end);
                end;
                return;
            end;
        end
    },
]========]},{[========[
                    local function v124(v106)]========],[========[
                    local entangleLaunchCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6);
                    local entangleOrigin = entangleLaunchCFrame.Position;
                    local entangleProjectile;
                    local function v124(v106)]========]},{[========[
not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors)]========],[========[
not OneXBalance.IsCombatTarget(v106, v105.Rig)]========]},{[========[
local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;]========],[========[
local l_Unit_3 = OneXBalance.PullDirection(v116 - l_v106_Pivot_0.Position);]========]},{[========[
v119 = v119 * 1.3;]========],[========[
v119 = v119 * (v105.Config.EntanglementGlitchedPullMultiplier or 1.75);]========]},{[========[
v106:SetAttribute("Entangled", true);]========],[========[
local immobilizeTime = OneXBalance.EntangleDuration(v105.Config, OneXBalance.TravelDistance(entangleOrigin, entangleProjectile, v106));
                                OneXBalance.MarkEntangled(v106, immobilizeTime);]========]},{[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });]========],[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = immobilizeTime
                                });]========]},{[========[
v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");]========],[========[
local entangledPlayer = game.Players:GetPlayerFromCharacter(v106);
                                if entangledPlayer then v12:FireClientConnection(entangledPlayer, "Entangled", "REMOTE_EVENT"); end;]========]},{[========[
InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),]========],[========[
InitialCFrame = entangleLaunchCFrame,]========]},{[========[
v10.new(v127):Launch();]========],[========[
entangleProjectile = v10.new(v127);
                    entangleProjectile:Launch();]========]},{[========[
v167.Humanoid.Health = v161.Config.ZombieHealth;]========],[========[
OneXBalance.PrepareMinion(v167, v161.Config.ZombieHealth);]========]}}},
{path=[========[
ServerStorage/Assets/Killers/1x1x1x1/Config]========],edits={{[========[
Speed = 8,]========],[========[
Speed = 8.5,]========]},{[========[
SprintSpeed = 27,]========],[========[
SprintSpeed = 27.25,]========]},{[========[
MassInfectionCooldown = 15,]========],[========[
MassInfectionCooldown = 17,]========]},{[========[
MassInfectionSlashDamage = 25,]========],[========[
MassInfectionSlashDamage = 20,]========]},{[========[
MassInfectionShockwaveSpeed = 100,]========],[========[
MassInfectionShockwaveSpeed = 125,]========]},{[========[
MassInfectionShockwaveLifetime = 6,]========],[========[
MassInfectionShockwaveLifetime = 1.5,]========]},{[========[
MassInfectionShockwaveDamage = 30,]========],[========[
MassInfectionShockwaveDamage = 18,]========]},{[========[
EntanglementCooldown = 15,]========],[========[
EntanglementCooldown = 18,]========]},{[========[
EntanglementSpeed = 125,]========],[========[
EntanglementSpeed = 150,]========]},{[========[
EntanglementPullFactor = 40.92,]========],[========[
EntanglementPullFactor = 20.46,]========]},{[========[
EntanglementHelplessDuration = 6,]========],[========[
EntanglementHelplessDuration = 5,]========]},{[========[
ZombieTargetRange = 24,]========],[========[
ZombieTargetRange = 20,]========]},{[========[
ZombieLoseFocusRange = 40,]========],[========[
ZombieLoseFocusRange = 30,]========]},{[========[
ZombieKillSpeedDuration = 8,]========],[========[
ZombieKillSpeedDuration = 7,]========]},{[========[
MassInfectionSlashDamage = 20,]========],[========[
MassInfectionSlashDamage = 20,
    MassInfectionWindup = 1.5,
    MassInfectionWindupSoundRange = 240,
    MassInfectionHitEffects = {{"Speed", {Level = 2, Duration = 1.5}}},]========]},{[========[
EntanglementDamage = 10,]========],[========[
EntanglementDamage = 10,
    EntanglementMinStunDuration = 0.5,
    EntanglementMaxStunDuration = 0.75,
    EntanglementMaxStunDistance = 75,
    EntanglementGlitchedPullMultiplier = 1.75,]========]},{[========[
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }, 
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
]========],[========[
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 4
            }
        }, 
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
]========]},{[========[
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
]========],[========[
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
]========]},{[========[
    UnstableEyeEffects = {
        {
            "Speed", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
                Duration = 7
            }
        }
    }, 
]========],[========[
    UnstableEyeEffects = {
        {
            "Speed", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 1
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 7
            }
        }
    }, 
]========]},{[========[
completely unable to move for 1s]========],[========[
immobilized for 0.5s at point-blank range, scaling linearly to 0.75s at 75 studs or farther]========]},{[========[
for 6s.\n]========],[========[
for 5s.\n]========]},{[========[
increased by 50%]========],[========[
increased by 75%]========]},{[========[
<b>Speed II</b> for 1.25s and <b>Blindness III</b>]========],[========[
<b>Speed II</b> for 1s and <b>Blindness II</b>]========]},{[========[
However, <b>MASS INFECTION</b> will not kill them.]========],[========[
<b>MASS INFECTION</b> can also damage and kill them.]========]},{[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"]========],[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Projectile damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "After a 1.5s windup, slash nearby targets for 20 damage and release a shockwave travelling at 125 studs per second. The shockwave applies Poisoned I for 4s and Glitched I for 5s; hitting a target grants Speed II for 1.5s. Close-range hits apply Poisoned V for 3s and Glitched II for 6s. Targets already afflicted with Glitched take 10 bonus projectile damage. The windup can be heard within 240 studs.\n"]========]}}},
{path=[========[
ServerStorage/Assets/Killers/1x1x1x1/Behavior]========],edits={{[========[
local v6 = {};]========],[========[
local v6 = {};
local OneXBalance = require(game.ReplicatedStorage.Modules.OneXBalance);]========]},{[========[
    if v55.Name == "1x1x1x1Zombie" then
        local _ =]========],[========[
    if v55.Name == "1x1x1x1Zombie" then
        local minionHumanoid = v55:FindFirstChildOfClass("Humanoid");
        if not minionHumanoid or minionHumanoid.Health > 0 then return; end;
        local _ =]========]},{[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
]========],[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            return v64.Config.MassInfectionSlashDamage;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    v57(v64, v68);
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                return v47(v64, v74);
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                    v57(v64, v75);
                                    return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        OneXBalance.ProjectileHit(v64);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = v64.Config.MassInfectionWindupSoundRange
                        });
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup - 0.05, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup + 0.1, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, 1.1333333333333333);
                    v8:ToggleSprinting("MassInfection", false, v64.Config.MassInfectionWindup);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89 and v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.08
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(v64.Config.MassInfectionWindup, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        -- Speed is awarded only on a successful projectile hit.
                    end);
                end;
                return;
            end;
        end
    },
]========]},{[========[
                    local function v124(v106)]========],[========[
                    local entangleLaunchCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6);
                    local entangleOrigin = entangleLaunchCFrame.Position;
                    local entangleProjectile;
                    local function v124(v106)]========]},{[========[
not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors)]========],[========[
not OneXBalance.IsCombatTarget(v106, v105.Rig)]========]},{[========[
local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;]========],[========[
local l_Unit_3 = OneXBalance.PullDirection(v116 - l_v106_Pivot_0.Position);]========]},{[========[
v119 = v119 * 1.3;]========],[========[
v119 = v119 * (v105.Config.EntanglementGlitchedPullMultiplier or 1.75);]========]},{[========[
v106:SetAttribute("Entangled", true);]========],[========[
local immobilizeTime = OneXBalance.EntangleDuration(v105.Config, OneXBalance.TravelDistance(entangleOrigin, entangleProjectile, v106));
                                OneXBalance.MarkEntangled(v106, immobilizeTime);]========]},{[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });]========],[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = immobilizeTime
                                });]========]},{[========[
v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");]========],[========[
local entangledPlayer = game.Players:GetPlayerFromCharacter(v106);
                                if entangledPlayer then v12:FireClientConnection(entangledPlayer, "Entangled", "REMOTE_EVENT"); end;]========]},{[========[
InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),]========],[========[
InitialCFrame = entangleLaunchCFrame,]========]},{[========[
v10.new(v127):Launch();]========],[========[
entangleProjectile = v10.new(v127);
                    entangleProjectile:Launch();]========]},{[========[
v167.Humanoid.Health = v161.Config.ZombieHealth;]========],[========[
OneXBalance.PrepareMinion(v167, v161.Config.ZombieHealth);]========]}}}}
local helperSource=[========[
local Statuses=require(game.ReplicatedStorage.Modules.Statuses)
local Balance={}
function Balance.EntangleDuration(config,distance)
 local fraction=math.clamp(distance/(config.EntanglementMaxStunDistance or 75),0,1)
 return(config.EntanglementMinStunDuration or .5)+((config.EntanglementMaxStunDuration or .75)-(config.EntanglementMinStunDuration or .5))*fraction
end
function Balance.TravelDistance(origin,projectile,victim)
 local frame=projectile and(projectile.PreviousCFrame or projectile.InitialCFrame)
 local position=typeof(frame)=="CFrame"and frame.Position or victim and victim.PrimaryPart and victim.PrimaryPart.Position
 return position and(position-origin).Magnitude or 0
end
function Balance.IsCombatTarget(victim,owner)
 if not victim or victim==owner or not victim:IsA("Model")then return false end
 local hum=victim:FindFirstChildOfClass("Humanoid")
 local players=workspace:FindFirstChild("Players")
 local survivors=players and players:FindFirstChild("Survivors")
 local killers=players and players:FindFirstChild("Killers")
 return((survivors and victim:IsDescendantOf(survivors))or(killers and victim:IsDescendantOf(killers)))and hum and hum.Health>0 and victim.PrimaryPart~=nil
end
function Balance.PullDirection(delta)
 return delta.Magnitude>.001 and delta.Unit or Vector3.new(0,0,0)
end
function Balance.MarkEntangled(victim,duration)
 local serial=(victim:GetAttribute("OneXEntangleSerial")or 0)+1
 victim:SetAttribute("OneXEntangleSerial",serial);victim:SetAttribute("Entangled",true)
 task.delay(duration,function()
  if victim.Parent and victim:GetAttribute("OneXEntangleSerial")==serial then victim:SetAttribute("Entangled",nil)end
 end)
end
function Balance.ProjectileHit(actor)
 for _,effect in actor.Config.MassInfectionHitEffects or {}do Statuses:ApplyStatus(actor.Rig,effect[1],table.clone(effect[2]))end
end
function Balance.PrepareMinion(model,health)
 local hum=model:FindFirstChildOfClass("Humanoid")
 if not hum then return end
 hum.MaxHealth=health or 25;hum.Health=hum.MaxHealth
 model:SetAttribute("Invincible",nil)
 local dead=false
 local connections={}
 local function disconnect()for _,connection in connections do connection:Disconnect()end end
 local function died()
  if dead then return end
  dead=true;disconnect()
  hum.EvaluateStateMachine=true
  hum:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
  if model.PrimaryPart then model.PrimaryPart.Anchored=false end
  local animator=hum:FindFirstChildOfClass("Animator")
  if animator then for _,track in animator:GetPlayingAnimationTracks()do track:Stop(.05)end end
  hum:ChangeState(Enum.HumanoidStateType.Dead)
  game:GetService("Debris"):AddItem(model,3)
 end
 table.insert(connections,hum.Died:Connect(died))
 table.insert(connections,hum.HealthChanged:Connect(function(value)if value<=0 then died()end end))
 table.insert(connections,model.Destroying:Connect(disconnect))
 return died
end
return Balance
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("OneXBalance")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different OneXBalance helper exists. Nothing changed.")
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
if #planned==0 and existing then print("1x update already installed.");return end
local backup=Instance.new("Folder");backup.Name="OneXUpdateBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="OneXBalance";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("1x update 3 installed, including minion damage and distance-scaled Entanglement. Save and restart Play. Backup: "..backup:GetFullName())
