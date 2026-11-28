assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Survivors/JaneDoe/Config]========],edits={{[========[
["Start"] = 20,]========],[========[
["Start"] = 20,
        ["StackPenalty"] = 0.1,]========]},{[========[
["DissonanceDuration"] = 10,]========],[========[
["DissonanceDuration"] = 12,]========]},{[========[
["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		}]========],[========[
["HitRechargeLevels"] = {
            5,10,15,20
        }]========]},{[========[
["StunStackPenalty"] = 0.125]========],[========[
["StunStackPenalty"] = 0.3,
        ["StunDurations"] = {2.25,3.25,4.25}]========]},{[========[
For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.]========],[========[
Starting Shatterpoint HP and Shatterpoint HP restored by abilities are reduced by 10% for each additional living Jane Doe.]========]},{[========[
stunned, stun immune, or have had]========],[========[
actively stunned or have had]========]},{[========[
format(v1.DissonanceDuration)]========],[========[
format(v1.Crystal.DissonanceDuration) .. "Fully stunning the Killer also starts or refreshes this global cooldown. Failed Resonance applications grant no Shatterpoint HP.\n"]========]},{[========[
Stunned for 2.5s]========],[========[
Stunned for 2.25s]========]},{[========[
Stunned for 3.5s, and Jane Doe will gain 20]========],[========[
Stunned for 3.25s, and Jane Doe will gain 15]========]},{[========[
Stunned for 4.5s, and Jane Doe will gain 30]========],[========[
Stunned for 4.25s, and Jane Doe will gain 20]========]},{[========[
The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.]========],[========[
Hatchet stun duration is reduced by %*%% for every additional living Jane Doe.]========]},{[========[
format(v1.Axe.StunStackPenalty)]========],[========[
format(v1.Axe.StunStackPenalty*100)]========]}}},
{path=[========[
ReplicatedStorage/Assets/Survivors/JaneDoe/Behavior]========],edits={{[========[
local v1 = {}]========],[========[
local JaneBalance=require(game.ReplicatedStorage.Modules.JaneBalance)
local v1 = {}]========]},{[========[
p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)]========],[========[
if v_u_21 or p_u_90.Rig:GetAttribute("ShatterpointHP")==nil then
        p_u_90.Rig:SetAttribute("ShatterpointHP",JaneBalance.Gain(p_u_90.Config.Shatterpoint.Start,JaneBalance.Count(p_u_90),p_u_90.Config.Shatterpoint.StackPenalty))
    end]========]},{[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end]========],[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("Stunned")then
                            v185=true
                        end]========]},{[========[
v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========],[========[
local crystalHitEligible=not v185]========]},{[========[
if v185 then]========],[========[
if not crystalHitEligible then]========]},{[========[
if p_u_176 and v186 >= 110 then]========],[========[
if not v185 and p_u_176 and v186 >= 110 then]========]},{[========[
v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})]========],[========[
local applied=v_u_13:ApplyStatus(p183,"Resonance",{Level=v187,Duration=v188,Applier=p_u_173.Player})
                            if applied then
                                JaneBalance.Cooldown(p183,v190)
                                v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========]},{[========[
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========],[========[
                            else
                                v_u_89(p_u_173,"Survivalist",{},"Crystal failed to apply Resonance")
                            end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========]},{[========[
end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))]========],[========[
end,
                ["Ended"]=function()
                    local maximum=v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
                    v_u_68("sv_RestoreCrystalHP","crystal",p_u_173,math.clamp(v_u_179,0,maximum))
                end
            }
        })]========]},{[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
]========],[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
        if not p265.Rig or not p265.Rig.Parent then return end
        p266=JaneBalance.Gain(p266,JaneBalance.Count(p265),p265.Config.Shatterpoint.StackPenalty)
]========]},{[========[
elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then]========],[========[
elseif (p265.Rig:GetAttribute("ShatterpointHP")or 0) <= 0 then]========]},{[========[
local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358]========],[========[
local v359 = JaneBalance.Stun(v_u_350,v358,JaneBalance.Count(p_u_349))]========]},{[========[
v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})]========],[========[
if v359>0 then v_u_13:ApplyStatus(p356,"Stunned",{Duration=v359})end]========]},{[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))]========],[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361)]========]},{[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value,]========],[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value+1,]========]},{[========[
v_u_314 = v_u_299.CFrame
						local v317]========],[========[
if workspace.CurrentCamera~=v_u_299 then return end
                        v_u_314 = v_u_299.CFrame
						local v317]========]},{[========[
local v321 = v_u_314]========],[========[
local function restoreCrystalCamera()
                        if workspace.CurrentCamera==v_u_299 then v_u_299.CFrame=v_u_314 end
                    end]========]},{[========[
v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321]========],[========[
v303 = v_u_3.Heartbeat:Wait()
                        restoreCrystalCamera()]========]},{[========[
v310:Destroy()
						v_u_299.CFrame = v321]========],[========[
v310:Destroy()
                        restoreCrystalCamera()]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/JaneDoe/Config]========],edits={{[========[
["Start"] = 20,]========],[========[
["Start"] = 20,
        ["StackPenalty"] = 0.1,]========]},{[========[
["DissonanceDuration"] = 10,]========],[========[
["DissonanceDuration"] = 12,]========]},{[========[
["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		}]========],[========[
["HitRechargeLevels"] = {
            5,10,15,20
        }]========]},{[========[
["StunStackPenalty"] = 0.125]========],[========[
["StunStackPenalty"] = 0.3,
        ["StunDurations"] = {2.25,3.25,4.25}]========]},{[========[
For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.]========],[========[
Starting Shatterpoint HP and Shatterpoint HP restored by abilities are reduced by 10% for each additional living Jane Doe.]========]},{[========[
stunned, stun immune, or have had]========],[========[
actively stunned or have had]========]},{[========[
format(v1.DissonanceDuration)]========],[========[
format(v1.Crystal.DissonanceDuration) .. "Fully stunning the Killer also starts or refreshes this global cooldown. Failed Resonance applications grant no Shatterpoint HP.\n"]========]},{[========[
Stunned for 2.5s]========],[========[
Stunned for 2.25s]========]},{[========[
Stunned for 3.5s, and Jane Doe will gain 20]========],[========[
Stunned for 3.25s, and Jane Doe will gain 15]========]},{[========[
Stunned for 4.5s, and Jane Doe will gain 30]========],[========[
Stunned for 4.25s, and Jane Doe will gain 20]========]},{[========[
The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.]========],[========[
Hatchet stun duration is reduced by %*%% for every additional living Jane Doe.]========]},{[========[
format(v1.Axe.StunStackPenalty)]========],[========[
format(v1.Axe.StunStackPenalty*100)]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/JaneDoe/Behavior]========],edits={{[========[
local v1 = {}]========],[========[
local JaneBalance=require(game.ReplicatedStorage.Modules.JaneBalance)
local v1 = {}]========]},{[========[
p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)]========],[========[
if v_u_21 or p_u_90.Rig:GetAttribute("ShatterpointHP")==nil then
        p_u_90.Rig:SetAttribute("ShatterpointHP",JaneBalance.Gain(p_u_90.Config.Shatterpoint.Start,JaneBalance.Count(p_u_90),p_u_90.Config.Shatterpoint.StackPenalty))
    end]========]},{[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end]========],[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("Stunned")then
                            v185=true
                        end]========]},{[========[
v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========],[========[
local crystalHitEligible=not v185]========]},{[========[
if v185 then]========],[========[
if not crystalHitEligible then]========]},{[========[
if p_u_176 and v186 >= 110 then]========],[========[
if not v185 and p_u_176 and v186 >= 110 then]========]},{[========[
v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})]========],[========[
local applied=v_u_13:ApplyStatus(p183,"Resonance",{Level=v187,Duration=v188,Applier=p_u_173.Player})
                            if applied then
                                JaneBalance.Cooldown(p183,v190)
                                v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========]},{[========[
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========],[========[
                            else
                                v_u_89(p_u_173,"Survivalist",{},"Crystal failed to apply Resonance")
                            end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========]},{[========[
end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))]========],[========[
end,
                ["Ended"]=function()
                    local maximum=v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
                    v_u_68("sv_RestoreCrystalHP","crystal",p_u_173,math.clamp(v_u_179,0,maximum))
                end
            }
        })]========]},{[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
]========],[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
        if not p265.Rig or not p265.Rig.Parent then return end
        p266=JaneBalance.Gain(p266,JaneBalance.Count(p265),p265.Config.Shatterpoint.StackPenalty)
]========]},{[========[
elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then]========],[========[
elseif (p265.Rig:GetAttribute("ShatterpointHP")or 0) <= 0 then]========]},{[========[
local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358]========],[========[
local v359 = JaneBalance.Stun(v_u_350,v358,JaneBalance.Count(p_u_349))]========]},{[========[
v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})]========],[========[
if v359>0 then v_u_13:ApplyStatus(p356,"Stunned",{Duration=v359})end]========]},{[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))]========],[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361)]========]},{[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value,]========],[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value+1,]========]},{[========[
v_u_314 = v_u_299.CFrame
						local v317]========],[========[
if workspace.CurrentCamera~=v_u_299 then return end
                        v_u_314 = v_u_299.CFrame
						local v317]========]},{[========[
local v321 = v_u_314]========],[========[
local function restoreCrystalCamera()
                        if workspace.CurrentCamera==v_u_299 then v_u_299.CFrame=v_u_314 end
                    end]========]},{[========[
v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321]========],[========[
v303 = v_u_3.Heartbeat:Wait()
                        restoreCrystalCamera()]========]},{[========[
v310:Destroy()
						v_u_299.CFrame = v321]========],[========[
v310:Destroy()
                        restoreCrystalCamera()]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/KillerExclusive/Resonance]========],edits={{[========[
[1] = 2.5,
			[2] = 3.5,
			[3] = 4.5]========],[========[
[1] = 2.25,
            [2] = 3.25,
            [3] = 4.25]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/Stunned]========],edits={{[========[
character:SetAttribute("Stunned",true)]========],[========[
character:SetAttribute("Stunned",true)
 require(Modules.JaneBalance).OnKillerStunned(character)]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/SurvivorExclusive/Subspaced]========],edits={{[========[
TintColor = SettingValue and Color3.new(1, 1, 1) or Color3.new(1, 0.6, 1)]========],[========[
TintColor = Color3.new(1, 0.6, 1)]========]}}},
{path=[========[
ReplicatedStorage/Modules/GameplayPolish]========],edits={{[========[
rig:SetAttribute("N7CloneEndsAt",deadline)]========],[========[
rig:SetAttribute("N7CloneDuration",duration)
 rig:SetAttribute("N7CloneEndsAt",deadline)]========]},{[========[
if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil)end]========],[========[
if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil);rig:SetAttribute("N7CloneDuration",nil)end]========]},{[========[
cloneLabel.AnchorPoint=Vector2.new(.5,1);]========],[========[
cloneLabel.ZIndex=20
    local bar=Instance.new("Frame");bar.Name="LifespanBar";bar.BorderSizePixel=0;bar.BackgroundColor3=Color3.fromRGB(35,35,35);bar.Size=UDim2.new(1,0,0,4);bar.Position=UDim2.fromScale(0,1);bar.ZIndex=21;bar.Parent=cloneLabel
    local fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(125,235,255);fill.Size=UDim2.fromScale(1,1);fill.ZIndex=22;fill.Parent=bar
    cloneLabel.AnchorPoint=Vector2.new(.5,1);]========]},{[========[
cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)]========],[========[
cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)
   local total=character:GetAttribute("N7CloneDuration")or 10
   cloneLabel.LifespanBar.Fill.Size=UDim2.fromScale(math.clamp(left/math.max(.01,total),0,1),1)]========]}}}}
local helperSource=[========[
local Modules=game.ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Util=require(Modules.Util)
local Network=require(Modules.Network)
local Balance={}
local function alive(rig)
 local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 return rig and rig.Parent and hum and hum.Health>0
end
function Balance.Count(actor)
 local seen={}
 local count=0
 if actor.Rig and alive(actor.Rig)then seen[actor.Rig]=true;count=1 end
 for _,other in Actors.CurrentActors do
  if other.ActorName==actor.ActorName and alive(other.Rig)and not seen[other.Rig]then seen[other.Rig]=true;count+=1 end
 end
 return math.max(1,count)
end
function Balance.Gain(amount,count,penalty)
 return math.max(0,tonumber(amount)or 0)*math.max(0,1-math.max(0,count-1)*(penalty or .1))
end
function Balance.Stun(config,level,count)
 local durations=config.StunDurations or {2.25,3.25,4.25}
 local base=durations[math.clamp(level,1,3)]
 return base*math.max(0,1-math.max(0,count-1)*(config.StunStackPenalty or .3))
end
function Balance.Cooldown(target,duration)
 if not target or not target.Parent then return end
 duration=tonumber(duration)or 12
 Util:GiveStackableAttribute(target,"Dissonant","JaneCrystal",duration)
 Network:FireAllClientConnection("JaneDoeResonanceCooldown","REMOTE_EVENT",duration)
end
function Balance.OnKillerStunned(target)
 if not target or not target.Parent or target.Parent.Name~="Killers"then return end
 for _,actor in Actors.CurrentActors do
  if actor.ActorName=="JaneDoe"and alive(actor.Rig)then
   local duration=actor.Config and actor.Config.Crystal and actor.Config.Crystal.DissonanceDuration or 12
   Balance.Cooldown(target,duration)
   return
  end
 end
end
return Balance
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("JaneBalance")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different JaneBalance helper exists. Nothing changed.")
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
if #planned==0 and existing then print("Jane, pink Subspaced and clone lifespan bar update already installed.");return end
local backup=Instance.new("Folder");backup.Name="JaneSubspaceBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="JaneBalance";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Jane updated, Crystal Pitch camera corrected, Subspaced tinted pink in both effect modes, and n7 clone lifespan bar added. Save and restart Play. Backup: "..backup:GetFullName())
