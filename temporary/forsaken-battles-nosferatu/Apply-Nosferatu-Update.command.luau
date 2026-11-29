assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Killers/Nosferatu/Config]========],edits={{[========[
KickDamage = 20,]========],[========[
KickDamage = 25,]========]},{[========[
BasePullSpeed = 13.8,]========],[========[
BasePullSpeed = 16,]========]},{[========[
FailPullSpeed = 36.8,]========],[========[
FailPullSpeed = 40,]========]},{[========[
    Uppercut = {
        Windup = 0.8333333333333334, 
        InitialDamage = 15, 
        KickDamage = 25, 
        ProjectileSpeed = 330, 
        ProjectileLifetime = 0.3333333333333333, 
        WeakDamage = 3, 
        WeakDistance = 24, 
        PullWindup = 1, 
        Endlag = 0.5, 
        LingeringInvincibility = 1.5, 
        BasePullSpeed = 16, 
        FailPullSpeed = 40, 
        KickKnockback = 90, 
        QTEFrame = script.QTE, 
        CutsceneSelfStatuses = {
            Helpless = {
                Duration = 2
            }, 
            Slowness = {
                Level = 2, 
                Duration = 1
            }
        }
    }]========],[========[
    Uppercut = {
        Windup = 0.8333333333333334, 
        InitialDamage = 15, 
        KickDamage = 25, 
        ProjectileSpeed = 330, 
        ProjectileLifetime = 0.3333333333333333, 
        WeakDamage = 3, 
        WeakDistance = 24, 
        PullWindup = 1, 
        Endlag = 0.5, 
        LingeringInvincibility = 1.5, 
        BasePullSpeed = 16, 
        FailPullSpeed = 40, 
        KickKnockback = 90, 
        QTEFrame = script.QTE, 
        CutsceneSelfStatuses = {
            Helpless = {
                Duration = 2, BypassInvincibility = true
            }, 
            Slowness = {
                Level = 2, 
                Duration = 1, BypassInvincibility = true
            }
        }
    }]========]},{[========[
PuddleLifetime = 12,]========],[========[
PuddleLifetime = 12,
        PuddleStatusDuration = 7.5,]========]},{[========[
    AscentFlight = {
        Speed = 6.5, 
        Force = 100000, 
        FlapForce = 30, 
        Acceleration = 1600, 
        AuraDuration = 10, 
        Duration = 10, 
        Endlag = 1, 
        GroundSlowness = 0.35
    }]========],[========[
    AscentFlight = {
        Speed = 6.5, 
        Force = 100000, 
        FlapForce = 30, 
        Acceleration = 1600, 
        AuraDuration = 10, 
        Duration = 10, 
        Endlag = 1, 
        GroundSlowness = 0.35,
        ExitStatuses = {
            Slowness = {Level = 3, Duration = 4, BypassInvincibility = true},
            Helpless = {Level = 1, Duration = 4, BypassInvincibility = true}
        }
    }]========]},{[========[
    AscentBite = {
        MinDamage = 10, 
        MaxDamage = 35, 
        RampupTime = 0.55, 
        Windup = 0.7, 
        Speed = 100, 
        TurnSpeed = 4, 
        EndlagMiss = 1, 
        EndlagHit = 2, 
        Knockback = 100, 
        MissedStatuses = {
            Slowness = {
                Level = 3, 
                Duration = 2.5
            }, 
            Helpless = {
                Level = 1, 
                Duration = 2.5
            }
        }
    }]========],[========[
    AscentBite = {
        MinDamage = 10, 
        MaxDamage = 35, 
        RampupTime = 0.55, 
        Windup = 0.6, 
        Speed = 100, 
        TurnSpeed = 4, 
        EndlagMiss = 1, 
        EndlagHit = 2, 
        Knockback = 100, 
        MissedStatuses = {
            Slowness = {
                Level = 3, 
                Duration = 3, BypassInvincibility = true
            }, 
            Helpless = {
                Level = 1, 
                Duration = 3, BypassInvincibility = true
            }
        }
    }]========]},{[========[
    Bats = {
        Damage = 5, 
        Windup = 0.23, 
        Endlag = 0.5, 
        Statuses = {
            Creatures = {
                Duration = 10, 
                Level = 1
            }, 
            Oblivious = {
                Duration = 10, 
                Level = 1
            }
        }, 
        SelfStatuses = {
            Undetectable = {
                Duration = 10
            }, 
            Invisibility = {
                Level = 5, 
                Duration = 10
            }
        }, 
        AuraDuration = 10, 
        HitboxScalar = 5.75, 
        ProjectileSpeed = 60, 
        ProjectileTemplate = script.Bats
    }]========],[========[
    Bats = {
        Damage = 5, 
        Windup = 0.23, 
        Endlag = 0.4,
        RedirectSpeedMultiplier = 4,
        ThrowAnimationSpeed = 1.52, 
        Statuses = {
            Creatures = {
                Duration = 10, 
                Level = 1
            }, 
            Oblivious = {
                Duration = 10, 
                Level = 1
            }
        }, 
        SelfStatuses = {
            Undetectable = {
                Duration = 10
            }, 
            Invisibility = {
                Level = 5, 
                Duration = 10
            }
        }, 
        AuraDuration = 10, 
        HitboxScalar = 5.75, 
        ProjectileSpeed = 30, 
        ProjectileTemplate = script.Bats
    }]========]},{[========[
Cooldown: 30s \n]========],[========[
Cooldown: 24s \n]========]},{[========[
for 5s if entered.]========],[========[
for 7.5s if entered.]========]},{[========[
misses the dive attack or exits without using it, he will be inflicted with <b>Slowness III</b> and <b>Helpless I</b> for 2.5s.]========],[========[
misses the dive attack, he will be inflicted with <b>Slowness III</b> and <b>Helpless I</b> for 3s. Exiting without using Dive applies these statuses for 4s.]========]},{[========[
throwing the survivor for 5-25 damage]========],[========[
throwing the survivor for 5-30 damage]========]}}},
{path=[========[
ReplicatedStorage/Assets/Killers/Nosferatu/Behavior]========],edits={{[========[
local v1 = {};]========],[========[
local v1 = {};
local NosBalance = require(game.ReplicatedStorage.Modules.NosBalance);]========]},{[========[
Cooldown = 30,]========],[========[
Cooldown = 24,]========]},{[========[
                        local v566 = v561.Player:GetAttribute("Device") == "Mobile";
                        local l_v14_PlayerMousePosition_0 = v14:GetPlayerMousePosition(v561.Player, v566, true);
                        local v568 = l_ActiveBats_0.PreviousCFrame or l_ActiveBats_0.InitialCFrame;
                        local v569 = (l_v14_PlayerMousePosition_0 - v568.Position).Unit * l_Bats_0.ProjectileSpeed * 1.5;
                        l_ActiveBats_0.InitialTick = os.clock();
                        l_ActiveBats_0.InitialCFrame = v568;
                        l_ActiveBats_0.PreviousCFrame = v568;
                        l_ActiveBats_0.InitialVelocity = v569;
                        l_ActiveBats_0:ClientCallback("RedirectEvent", {
                            newCFrame = v568, 
                            newVelocity = v569
                        });
]========],[========[
                        NosBalance.Redirect(v561, l_ActiveBats_0);
]========]},{[========[
                                        v10:Play(v561.Config.Sounds.BatsBatHit, {
                                            Position = v581.PreviousCFrame.Position
                                        });
                                        v581:Destroy();]========],[========[
                                        local position = NosBalance.ImpactPosition(v581, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatHit, {Position = position}); end;
                                        if v581.State and v581.State ~= "Dead" then v581:Destroy(); end;]========]},{[========[
                                        v10:Play(v561.Config.Sounds.BatsBatMiss, {
                                            Position = v583.PreviousCFrame.Position
                                        });
                                        v583:Destroy();]========],[========[
                                        local position = NosBalance.ImpactPosition(v583, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatMiss, {Position = position}); end;
                                        if v583.State and v583.State ~= "Dead" then v583:Destroy(); end;]========]},{[========[
v561.Animations.BatsThrow:Play(0.025);]========],[========[
v561.Animations.BatsThrow:Play(0.025);
                    v561.Animations.BatsThrow:AdjustSpeed(l_Bats_0.ThrowAnimationSpeed or 1.52);]========]},{[========[
v76(v322.Rig, v322.Config.AscentBite.MissedStatuses);]========],[========[
v76(v322.Rig, v322.Config.AscentFlight.ExitStatuses or v322.Config.AscentBite.MissedStatuses);]========]},{[========[
                        if l_v516_0 then
                            l_v516_0:Destroy();]========],[========[
                        NosBalance.AppendTrailEnd(v516, v522, l_Spire_0, v525);
                        if l_v516_0 then
                            l_v516_0:Destroy();]========]},{[========[
if v550 % 3 == 1 then]========],[========[
if v550 % 3 == 1 or v550 == v549 then]========]}}},
{path=[========[
ReplicatedStorage/Assets/Killers/Nosferatu/Behavior/sv_Puddle]========],edits={{[========[
v13.Player = v11.Player;]========],[========[
v13.Player = v11.Player;
    v13.StatusDuration = v11.Config.Spire.PuddleStatusDuration or 7.5;]========]},{[========[
            v7:ApplyStatus(v20, "Bleeding", {
                Duration = 5, 
                Level = 2, 
                Stackable = false
            });
            v8:RevealPlayerAuraTo(v19.Player, v20, 5);
            local v22 = v7:PlayerHasStatus(v20, "Slowness");
            if not v22 or v22.Level <= 1 then
                v7:ApplyStatus(v20, "Slowness", {
                    Duration = 5, 
                    Level = 2
                });
            end;
]========],[========[
            v7:ApplyStatus(v20, "Bleeding", {
                Duration = v19.StatusDuration or 7.5, 
                Level = 2, 
                Stackable = false
            });
            v8:RevealPlayerAuraTo(v19.Player, v20, v19.StatusDuration or 7.5);
            local v22 = v7:PlayerHasStatus(v20, "Slowness");
            if not v22 or v22.Level <= 1 then
                v7:ApplyStatus(v20, "Slowness", {
                    Duration = v19.StatusDuration or 7.5, 
                    Level = 2
                });
            end;
]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Nosferatu/Config]========],edits={{[========[
KickDamage = 20,]========],[========[
KickDamage = 25,]========]},{[========[
BasePullSpeed = 13.8,]========],[========[
BasePullSpeed = 16,]========]},{[========[
FailPullSpeed = 36.8,]========],[========[
FailPullSpeed = 40,]========]},{[========[
    Uppercut = {
        Windup = 0.8333333333333334, 
        InitialDamage = 15, 
        KickDamage = 25, 
        ProjectileSpeed = 330, 
        ProjectileLifetime = 0.3333333333333333, 
        WeakDamage = 3, 
        WeakDistance = 24, 
        PullWindup = 1, 
        Endlag = 0.5, 
        LingeringInvincibility = 1.5, 
        BasePullSpeed = 16, 
        FailPullSpeed = 40, 
        KickKnockback = 90, 
        QTEFrame = script.QTE, 
        CutsceneSelfStatuses = {
            Helpless = {
                Duration = 2
            }, 
            Slowness = {
                Level = 2, 
                Duration = 1
            }
        }
    }]========],[========[
    Uppercut = {
        Windup = 0.8333333333333334, 
        InitialDamage = 15, 
        KickDamage = 25, 
        ProjectileSpeed = 330, 
        ProjectileLifetime = 0.3333333333333333, 
        WeakDamage = 3, 
        WeakDistance = 24, 
        PullWindup = 1, 
        Endlag = 0.5, 
        LingeringInvincibility = 1.5, 
        BasePullSpeed = 16, 
        FailPullSpeed = 40, 
        KickKnockback = 90, 
        QTEFrame = script.QTE, 
        CutsceneSelfStatuses = {
            Helpless = {
                Duration = 2, BypassInvincibility = true
            }, 
            Slowness = {
                Level = 2, 
                Duration = 1, BypassInvincibility = true
            }
        }
    }]========]},{[========[
PuddleLifetime = 12,]========],[========[
PuddleLifetime = 12,
        PuddleStatusDuration = 7.5,]========]},{[========[
    AscentFlight = {
        Speed = 6.5, 
        Force = 100000, 
        FlapForce = 30, 
        Acceleration = 1600, 
        AuraDuration = 10, 
        Duration = 10, 
        Endlag = 1, 
        GroundSlowness = 0.35
    }]========],[========[
    AscentFlight = {
        Speed = 6.5, 
        Force = 100000, 
        FlapForce = 30, 
        Acceleration = 1600, 
        AuraDuration = 10, 
        Duration = 10, 
        Endlag = 1, 
        GroundSlowness = 0.35,
        ExitStatuses = {
            Slowness = {Level = 3, Duration = 4, BypassInvincibility = true},
            Helpless = {Level = 1, Duration = 4, BypassInvincibility = true}
        }
    }]========]},{[========[
    AscentBite = {
        MinDamage = 10, 
        MaxDamage = 35, 
        RampupTime = 0.55, 
        Windup = 0.7, 
        Speed = 100, 
        TurnSpeed = 4, 
        EndlagMiss = 1, 
        EndlagHit = 2, 
        Knockback = 100, 
        MissedStatuses = {
            Slowness = {
                Level = 3, 
                Duration = 2.5
            }, 
            Helpless = {
                Level = 1, 
                Duration = 2.5
            }
        }
    }]========],[========[
    AscentBite = {
        MinDamage = 10, 
        MaxDamage = 35, 
        RampupTime = 0.55, 
        Windup = 0.6, 
        Speed = 100, 
        TurnSpeed = 4, 
        EndlagMiss = 1, 
        EndlagHit = 2, 
        Knockback = 100, 
        MissedStatuses = {
            Slowness = {
                Level = 3, 
                Duration = 3, BypassInvincibility = true
            }, 
            Helpless = {
                Level = 1, 
                Duration = 3, BypassInvincibility = true
            }
        }
    }]========]},{[========[
    Bats = {
        Damage = 5, 
        Windup = 0.23, 
        Endlag = 0.5, 
        Statuses = {
            Creatures = {
                Duration = 10, 
                Level = 1
            }, 
            Oblivious = {
                Duration = 10, 
                Level = 1
            }
        }, 
        SelfStatuses = {
            Undetectable = {
                Duration = 10
            }, 
            Invisibility = {
                Level = 5, 
                Duration = 10
            }
        }, 
        AuraDuration = 10, 
        HitboxScalar = 5.75, 
        ProjectileSpeed = 60, 
        ProjectileTemplate = script.Bats
    }]========],[========[
    Bats = {
        Damage = 5, 
        Windup = 0.23, 
        Endlag = 0.4,
        RedirectSpeedMultiplier = 4,
        ThrowAnimationSpeed = 1.52, 
        Statuses = {
            Creatures = {
                Duration = 10, 
                Level = 1
            }, 
            Oblivious = {
                Duration = 10, 
                Level = 1
            }
        }, 
        SelfStatuses = {
            Undetectable = {
                Duration = 10
            }, 
            Invisibility = {
                Level = 5, 
                Duration = 10
            }
        }, 
        AuraDuration = 10, 
        HitboxScalar = 5.75, 
        ProjectileSpeed = 30, 
        ProjectileTemplate = script.Bats
    }]========]},{[========[
Cooldown: 30s \n]========],[========[
Cooldown: 24s \n]========]},{[========[
for 5s if entered.]========],[========[
for 7.5s if entered.]========]},{[========[
misses the dive attack or exits without using it, he will be inflicted with <b>Slowness III</b> and <b>Helpless I</b> for 2.5s.]========],[========[
misses the dive attack, he will be inflicted with <b>Slowness III</b> and <b>Helpless I</b> for 3s. Exiting without using Dive applies these statuses for 4s.]========]},{[========[
throwing the survivor for 5-25 damage]========],[========[
throwing the survivor for 5-30 damage]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Nosferatu/Behavior]========],edits={{[========[
local v1 = {};]========],[========[
local v1 = {};
local NosBalance = require(game.ReplicatedStorage.Modules.NosBalance);]========]},{[========[
Cooldown = 30,]========],[========[
Cooldown = 24,]========]},{[========[
                        local v566 = v561.Player:GetAttribute("Device") == "Mobile";
                        local l_v14_PlayerMousePosition_0 = v14:GetPlayerMousePosition(v561.Player, v566, true);
                        local v568 = l_ActiveBats_0.PreviousCFrame or l_ActiveBats_0.InitialCFrame;
                        local v569 = (l_v14_PlayerMousePosition_0 - v568.Position).Unit * l_Bats_0.ProjectileSpeed * 1.5;
                        l_ActiveBats_0.InitialTick = os.clock();
                        l_ActiveBats_0.InitialCFrame = v568;
                        l_ActiveBats_0.PreviousCFrame = v568;
                        l_ActiveBats_0.InitialVelocity = v569;
                        l_ActiveBats_0:ClientCallback("RedirectEvent", {
                            newCFrame = v568, 
                            newVelocity = v569
                        });
]========],[========[
                        NosBalance.Redirect(v561, l_ActiveBats_0);
]========]},{[========[
                                        v10:Play(v561.Config.Sounds.BatsBatHit, {
                                            Position = v581.PreviousCFrame.Position
                                        });
                                        v581:Destroy();]========],[========[
                                        local position = NosBalance.ImpactPosition(v581, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatHit, {Position = position}); end;
                                        if v581.State and v581.State ~= "Dead" then v581:Destroy(); end;]========]},{[========[
                                        v10:Play(v561.Config.Sounds.BatsBatMiss, {
                                            Position = v583.PreviousCFrame.Position
                                        });
                                        v583:Destroy();]========],[========[
                                        local position = NosBalance.ImpactPosition(v583, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatMiss, {Position = position}); end;
                                        if v583.State and v583.State ~= "Dead" then v583:Destroy(); end;]========]},{[========[
v561.Animations.BatsThrow:Play(0.025);]========],[========[
v561.Animations.BatsThrow:Play(0.025);
                    v561.Animations.BatsThrow:AdjustSpeed(l_Bats_0.ThrowAnimationSpeed or 1.52);]========]},{[========[
v76(v322.Rig, v322.Config.AscentBite.MissedStatuses);]========],[========[
v76(v322.Rig, v322.Config.AscentFlight.ExitStatuses or v322.Config.AscentBite.MissedStatuses);]========]},{[========[
                        if l_v516_0 then
                            l_v516_0:Destroy();]========],[========[
                        NosBalance.AppendTrailEnd(v516, v522, l_Spire_0, v525);
                        if l_v516_0 then
                            l_v516_0:Destroy();]========]},{[========[
if v550 % 3 == 1 then]========],[========[
if v550 % 3 == 1 or v550 == v549 then]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Nosferatu/Behavior/sv_Puddle]========],edits={{[========[
v13.Player = v11.Player;]========],[========[
v13.Player = v11.Player;
    v13.StatusDuration = v11.Config.Spire.PuddleStatusDuration or 7.5;]========]},{[========[
            v7:ApplyStatus(v20, "Bleeding", {
                Duration = 5, 
                Level = 2, 
                Stackable = false
            });
            v8:RevealPlayerAuraTo(v19.Player, v20, 5);
            local v22 = v7:PlayerHasStatus(v20, "Slowness");
            if not v22 or v22.Level <= 1 then
                v7:ApplyStatus(v20, "Slowness", {
                    Duration = 5, 
                    Level = 2
                });
            end;
]========],[========[
            v7:ApplyStatus(v20, "Bleeding", {
                Duration = v19.StatusDuration or 7.5, 
                Level = 2, 
                Stackable = false
            });
            v8:RevealPlayerAuraTo(v19.Player, v20, v19.StatusDuration or 7.5);
            local v22 = v7:PlayerHasStatus(v20, "Slowness");
            if not v22 or v22.Level <= 1 then
                v7:ApplyStatus(v20, "Slowness", {
                    Duration = v19.StatusDuration or 7.5, 
                    Level = 2
                });
            end;
]========]}}}}
local helperSource=[========[
local Util=require(game.ReplicatedStorage.Modules.Util)
local Balance={}
function Balance.ProjectileFrame(projectile)
 local frame=projectile and(projectile.PreviousCFrame or projectile.InitialCFrame)
 if typeof(frame)=="CFrame"then return frame end
 local model=projectile and projectile.Model
 if model and model.Parent then
  if model:IsA("BasePart")then return model.CFrame end
  if model:IsA("Model")then return model:GetPivot()end
 end
end
function Balance.Redirect(actor,projectile)
 if not projectile or projectile.State~="Running"then return false end
 local mobile=actor.Player:GetAttribute("Device")=="Mobile"
 local aim=Util:GetPlayerMousePosition(actor.Player,mobile,true)
 -- Cursor retrieval may yield while collision/expiry clears the projectile table.
 if projectile.State~="Running"then return false end
 local frame=Balance.ProjectileFrame(projectile)
 if not frame then return false end
 local delta=typeof(aim)=="Vector3"and aim-frame.Position or frame.LookVector
 local magnitude=delta.Magnitude
 local direction=magnitude>.001 and magnitude<math.huge and delta.Unit or frame.LookVector
 local config=actor.Config.Bats
 local velocity=direction*config.ProjectileSpeed*(config.RedirectSpeedMultiplier or 4)
 projectile.InitialTick=os.clock();projectile.InitialCFrame=frame;projectile.PreviousCFrame=frame;projectile.InitialVelocity=velocity
 projectile:ClientCallback("RedirectEvent",{newCFrame=frame,newVelocity=velocity})
 return true
end
function Balance.ImpactPosition(projectile,actor)
 local frame=Balance.ProjectileFrame(projectile)
 if frame then return frame.Position end
 local root=actor and actor.Rig and actor.Rig.PrimaryPart
 return root and root.Position
end
function Balance.AppendTrailEnd(actor,points,config,params)
 if not actor.Rig or not actor.Rig.Parent or not actor.Rig.PrimaryPart then return end
 local position=actor:GetPivot().Position
 local hit=workspace:Raycast(position,Vector3.new(0,-30,0),params)
 local ground=hit and hit.Position or position+Vector3.new(0,-30,0)
 local normal=hit and hit.Normal or Vector3.new(0,1,0)
 local frame=CFrame.new(ground,ground+normal)+Vector3.new(0,.15,0)
 local previous=points[#points]
 if previous and(previous.CFrame.Position-frame.Position).Magnitude<=.05 then return end
 local endpoint=Instance.new("Attachment");endpoint.CFrame=frame;endpoint.Parent=workspace.Terrain
 if previous then local beam=config.BeamTemplate:Clone();beam.Attachment0=previous;beam.Attachment1=endpoint;beam.Parent=endpoint end
 table.insert(points,endpoint)
 return endpoint
end
return Balance
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("NosBalance")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different NosBalance helper exists. Nothing changed.")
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
if #planned==0 and existing then print("Nosferatu update already installed.");return end
local backup=Instance.new("Folder");backup.Name="NosferatuUpdateBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="NosBalance";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Nosferatu balance, Cataclysm pools, and bat redirect race repaired. Save and restart Play. Backup: "..backup:GetFullName())
