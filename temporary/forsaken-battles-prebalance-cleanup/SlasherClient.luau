-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);
local CombatUIRepairs = require(l_ReplicatedStorage_0.Modules.CombatUIRepairs);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            SlasherSupport.EndRage(v54);
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
						v70.AbilityType = "MainAbility";
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
						v81.AbilityType = "AltAbility1";
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
									AbilityType = "AltAbility2",
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            local targetHumanoid = v101 and v101:FindFirstChildOfClass("Humanoid");
                                            local targetRoot = v101 and v101.PrimaryPart;
                                            if not v101 or not v101.Parent or not targetHumanoid or not targetRoot then return end;
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    if v98 then
                                                        v98:Play(0.05);
                                                        v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    end;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if targetHumanoid.Health <= 0 then
                                                        for _, v107 in ((workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame") and workspace.Map.Ingame:GetChildren()) or {}) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - targetRoot.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent and v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        SlasherSupport.StartRage(v116);
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local parent = workspace.CurrentCamera or game.Lighting;
                        local previous = parent:FindFirstChild("SlasherEvil");
                        if previous then previous:Destroy(); end;
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = workspace.CurrentCamera or game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            if not l_ColorCorrectionEffect_0.Parent then return end;
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            if not l_ColorCorrectionEffect_0.Parent then return end;
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    else
                        CombatUIRepairs.ReducedRageTint(v116);
                    end;
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};