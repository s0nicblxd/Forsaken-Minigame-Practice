
local writes=0
local failAt=nil
local function copy(t)local out={};for k,v in pairs(t)do out[k]=v end;return out end
local Methods={}
local mt={}
function mt.__index(self,k)
 if Methods[k]then return Methods[k] end
 if k=="Parent"then return self._parent end
 local value=self._props[k]
 if value~=nil then return value end
 return self:FindFirstChild(k)
end
function mt.__newindex(self,k,v)
 if k=="Parent"then
  if self._parent then local old=self._parent._children;local i=table.find(old,self);if i then table.remove(old,i)end end
  rawset(self,"_parent",v);if v then table.insert(v._children,self)end
 else
  if k=="Source"then writes+=1;if failAt==writes then error("Injected Source write failure")end end
  self._props[k]=v
 end
end
local Instance={}
function Instance.new(class,parent)
 local self=setmetatable({_props={ClassName=class,Name=class},_children={},_attrs={}},mt)
 if parent then self.Parent=parent end
 return self
end
function Methods:IsA(class)
 return self.ClassName==class or class=="LuaSourceContainer"and(self.ClassName=="Script"or self.ClassName=="ModuleScript"or self.ClassName=="LocalScript")or class=="BasePart"and(self.ClassName=="Part"or self.ClassName=="MeshPart")
end
function Methods:FindFirstChild(name,recursive)
 for _,child in ipairs(self._children)do if child.Name==name then return child end end
 if recursive then for _,child in ipairs(self._children)do local found=child:FindFirstChild(name,true);if found then return found end end end
end
function Methods:FindFirstChildOfClass(class)for _,child in ipairs(self._children)do if child:IsA(class)then return child end end end
function Methods:GetChildren()return table.clone(self._children)end
function Methods:GetDescendants()local out={};for _,child in ipairs(self._children)do table.insert(out,child);for _,desc in ipairs(child:GetDescendants())do table.insert(out,desc)end end;return out end
function Methods:SetAttribute(k,v)self._attrs[k]=v end
function Methods:GetAttribute(k)return self._attrs[k]end
function Methods:Clone()
 local object=Instance.new(self.ClassName);object._props=copy(self._props);object._attrs=copy(self._attrs)
 for _,child in ipairs(self._children)do child:Clone().Parent=object end
 return object
end
function Methods:Destroy()self.Parent=nil;self.Destroyed=true;for _,child in ipairs(self:GetChildren())do child:Destroy()end end
function Methods:GetFullName()return (self.Parent and self.Parent:GetFullName().."."or "")..self.Name end
local game,workspace
local function child(parent,name,class)local o=Instance.new(class or "Folder");o.Name=name;o.Parent=parent;return o end
local function fresh()
 writes=0;failAt=nil
 game=Instance.new("DataModel");workspace=child(game,"Workspace","Workspace")
 local rep=child(game,"ReplicatedStorage");local assets=child(rep,"Assets");local survivors=child(assets,"Survivors")
 local modules=child(rep,"Modules");local statuses=child(modules,"StatusEffects");local misc=child(modules,"Misc")
 for _,name in {"Actors","Util","Statuses","Network","Sounds"}do child(modules,name,"ModuleScript")end
 for _,name in {"Maid","Trove"}do child(misc,name,"ModuleScript")end
 child(game,"ServerStorage")
 function game:GetService(name)
  if name=="RunService"then return {IsStudio=function()return true end,IsRunning=function()return false end}end
  if name=="ChangeHistoryService"then return {SetWaypoint=function()end}end
  return self:FindFirstChild(name)
 end
 return survivors,statuses
end

local nativeTypeof=typeof
local function typeof(value)if type(value)=="table"and value._cf then return "CFrame"end;if type(value)=="table"and value._props then return "Instance"end;return nativeTypeof(value)end
local function signal()
 local entries={}
 return {Connect=function(_,callback)
  local object={Active=true};function object:Disconnect()self.Active=false end
  table.insert(entries,{object,callback});return object
 end,Fire=function(_,...)
  for _,entry in table.clone(entries)do if entry[1].Active then entry[2](...)end end
 end,Count=function()local n=0;for _,entry in entries do if entry[1].Active then n+=1 end end;return n end}
end

fresh()
local now=100
local os={clock=function()return now end}
function workspace:GetServerTimeNow()return now end
local vmt={}
local function v(x,y,z)return setmetatable({X=x,Y=y,Z=z},vmt)end
function vmt.__index(a,key)if key=="Magnitude"then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end end
function vmt.__add(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
function vmt.__sub(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
function vmt.__mul(a,b)return v(a.X*b,a.Y*b,a.Z*b)end
local cfm={}
local function cf(pos)return setmetatable({_cf=true,Position=pos,RightVector=v(1,0,0),UpVector=v(0,1,0),LookVector=v(0,0,-1)},cfm)end
function cfm.__index(a,key)
 if key=="GetComponents"then return function(self)return self.Position.X,self.Position.Y,self.Position.Z,1,0,0,0,1,0,0,0,1 end end
 if key=="Rotation"then local result=cf(v(0,0,0));result.LookVector=a.LookVector;return result end
 if key=="ToObjectSpace"then return function(self,other)return cf(other.Position-self.Position)end end
end
function cfm.__mul(a,b)
 local look=a.LookVector
 local pos=v(-look.Z*b.Position.X-look.X*b.Position.Z,b.Position.Y,look.X*b.Position.X-look.Z*b.Position.Z)
 local result=cf(a.Position+pos);result.LookVector=b.LookVector;return result
end
local Vector3={new=v}
local CFrame={new=function(x,y,z)return cf(type(x)=="table"and x or v(x or 0,y or 0,z or 0))end,lookAt=function(position,target)local result=cf(position);result.LookVector=target-position;return result end}
local RaycastParams={new=function()return {}end};local OverlapParams={new=function()return {}end}
local Enum={RaycastFilterType={Exclude=1},BulkMoveMode={FireCFrameChanged=1}}
function workspace:BulkMoveTo(parts,frames)for i,part in parts do part.CFrame=frames[i];part.Position=frames[i].Position end end
local Color3={new=function()return {}end}
function Methods:AddTag(name)self:SetAttribute("Tag_"..name,true)end
function Methods:IsDescendantOf(parent)local object=self.Parent;while object do if object==parent then return true end;object=object.Parent end;return false end
local cloneBase=Methods.Clone
function Methods:Clone()
 local result=cloneBase(self)
 if self.PrimaryPart then result.PrimaryPart=result:FindFirstChild(self.PrimaryPart.Name,true)end
 return result
end
function Methods:PivotTo(frame)
 self.PivotCalls=(self.PivotCalls or 0)+1
 local delta=frame.Position-self.PrimaryPart.CFrame.Position
 for _,part in self:GetDescendants()do if part:IsA("BasePart")then part.CFrame=CFrame.new(part.CFrame.Position+delta);part.Position=part.CFrame.Position end end
end
local players=child(workspace,"Players");local survivors=child(players,"Survivors");local killers=child(players,"Killers")
local map=child(workspace,"Map");child(map,"Ingame")
local floor=child(map,"Floor","Part");floor.Transparency=0
local blocked=false;local wall=false;local grounded=true
function workspace:Raycast(origin,direction)
 if direction.Y<0 then return grounded and {Position=v(origin.X,0,origin.Z),Normal=v(0,1,0),Instance=floor}or nil end
 return wall and {Instance=floor}or nil
end
function workspace:GetPartBoundsInBox()
 if blocked then local block=child(map,"Block","Part");block.Transparency=0;return {floor,block}end
 return {}
end
local heartbeat=signal()
local RunService={Heartbeat=heartbeat}
local Debris={AddItem=function()end}
local Actors={CurrentActors={},rewards={}}
function Actors:IncrementActorStats(player,data)table.insert(self.rewards,data)end
local Network={events={}}
function Network:FireClientConnection(player,name,kind,...)table.insert(self.events,{name=name,args={...}})end
function Network:FireAllClientConnection(name,kind,...)table.insert(self.events,{name=name,args={...}})end
local Util={}
function Util:CreateSpeedMultiplier(rig,value,name)local number=child(rig,name,"NumberValue");number.Value=value;return number end
function Util:LoadAnimationFromID()return nil end
function Util:RevealPlayerAuraTo()end
function Util:Heal(hum,value)hum.Health=math.min(hum.MaxHealth,hum.Health+value)end
local Statuses={calls={}}
function Statuses:ApplyStatus(rig,name,data)table.insert(self.calls,{rig=rig,name=name,data=data})end
local Sounds={Play=function()end}
local Rules=(function()
local Rules={}
function Rules.ActivityRemaining(last,now)return type(last)=="number"and math.max(0,10-(now-last))or 0 end
function Rules.EffectRadius(config,kind,count)
 local radius=config[kind=="Sentry"and "SentryDamageRadius"or "DispenserHealingRadius"]/2
 if kind=="Sentry"then radius=math.clamp(radius*(1-math.max(0,count-1)*config.SentryRangeReductionPercentage/100),config.SentryMinimumRange,radius)end
 return radius
end
function Rules.SlowLevel(config,builders)return builders>1 and config.SentryStackedSlownessLevel or config.SentrySlownessLevel end
function Rules.Points(kind,value)
 return math.ceil(math.clamp(kind=="Sentry"and value^.5*1.2 or value^.95*.35,0,20))
end
return Rules

end)()
local modules=game.ReplicatedStorage.Modules
modules.Actors=Actors;modules.Network=Network;modules.Util=Util;modules.Statuses=Statuses;modules.Sounds=Sounds
local getter=game.GetService
function game:GetService(name)if name=="RunService"then return RunService elseif name=="Debris"then return Debris end;return getter(self,name)end
local script={Parent={Rules=Rules}}
local function require(value)return value end
local TweenInfo={new=function()return {}end}
Enum.ExplosionType={NoCraters=1}
local TweenService={Create=function(_,object,info,props)return {Play=function()for key,value in props do object[key]=value end end}end}
local serviceGetter=game.GetService
function game:GetService(name)if name=="TweenService"then return TweenService elseif name=="Players"then return {GetPlayers=function()return {}end}end;return serviceGetter(self,name)end
local ss=child(game,"ServerScriptService");local server=child(ss,"Server");local systems=child(server,"Systems");local data=child(systems,"Data")
local tracker=child(data,"CombatStatistics","ModuleScript");function tracker:RecordDamage()end
function Methods:GetPlayingAnimationTracks()return {}end



local queue={};local task={delay=function(duration,callback)table.insert(queue,{duration,callback})end}
local isV=vmt.__index
function vmt.__index(a,key)if key=="Unit"then local m=math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z);return v(a.X/m,a.Y/m,a.Z/m)end;return isV(a,key)end
function cfm.__add(a,b)return cf(a.Position+b)end
CFrame.Angles=function()return CFrame.new()end
function Methods:GetPivot()return self.PrimaryPart and self.PrimaryPart.CFrame or self.CFrame end
local aim=v(0,0,-10)
local query
function Util:GetPlayerMousePosition()if query then return query()end;return aim end
local modules=game.ReplicatedStorage.Modules;modules.Util=Util;modules.Statuses=Statuses;modules.Sounds=Sounds;modules.Actors=Actors
local Balance=(function()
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

end)()
local script={FindFirstChild=function()end}
local function config()
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {
    DisplayName = "Nosferatu", 
    Quote = "Who was flickering the lights bruhhhh", 
	Description = "Tonight, bare witness to the greatest feast of all!", 
	RenderImage = "rbxassetid://124318768452444", 
    Price = 1922, 
    Health = 150, 
    Speed = 7.5, 
    SprintSpeed = 27.5, 
    StaminaLoss = 9.5, 
    StaminaGain = 21, 
    MaxStamina = 110, 
    Slash = {
        Damage = 24, 
        Windup = 0.3, 
        Linger = 0.3, 
        Endlag = 0.5
    }, 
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
    }, 
    Spire = {
        Windup = 0.75, 
        Duration = 1.25, 
        Speed = 15, 
        Delay = 0.55, 
        TurnControl = 10, 
        ExplosionGap = 3.3, 
        ExplosionDamage = 10, 
        ExplosionRadius = 17.5, 
        Endlag = 0.8, 
        PuddleLifetime = 12,
        PuddleStatusDuration = 7.5, 
        BeamTemplate = script.Beam
    }, 
    Ascent = {
        InitialCooldown = 10, 
        Windup = 0.65, 
        Length = 0.35, 
        Speed = 45, 
        Force = 100000, 
        Gravity = 0.8, 
        CanTurn = false, 
        Endlag = 0.2
    }, 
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
    }, 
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
    }, 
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
    }, 
    DiveWarningLight = script.WarningLight, 
    DiveIndicatorVFX = script.DiveIndicator, 
    FlightUI = script.FlightTimeRemaining, 
    OutroDummy = script.OutroDummy, 
    CustomBatRig = nil, 
    CustomBatRigAnimations = nil, 
    CataclysmTrailFolder = script:FindFirstChild("CataclysmTrail"), 
    CataclysmExplode = script:FindFirstChild("CataclysmExplode"), 
    BatTransform = script.BatTransform, 
    PuddleRootTemplate = script.PuddleRootTemplate, 
}
return v0

end
local config=config()

local actor={Rig=child(killers,"Nos","Model"),Player=Instance.new("Player"),Config=config,State={}}
actor.Rig.PrimaryPart=child(actor.Rig,"Root","Part");actor.Rig.PrimaryPart.Position=v(0,1,0);actor.Rig.PrimaryPart.CFrame=CFrame.new(0,1,0)
local function projectile()
 local p={State="Running",PreviousCFrame=CFrame.new(0,0,0)}
 function p:ClientCallback(name,data)self.event=name;self.data=data end
 return p
end
local p=projectile();assert(Balance.Redirect(actor,p)and math.abs(p.InitialVelocity.Magnitude-120)<1e-6 and p.event=="RedirectEvent")
p=projectile();query=function()table.clear(p);return v(0,0,-20)end
assert(not Balance.Redirect(actor,p)and next(p)==nil,"redirect resurrected a projectile destroyed during the cursor request")
p=projectile();p.PreviousCFrame=nil;query=nil;assert(not Balance.Redirect(actor,p))
p=projectile();aim=v(0,0,0);assert(Balance.Redirect(actor,p)and p.InitialVelocity.Z==-120,"zero aim generated invalid direction")
p=projectile();query=function()p.PreviousCFrame=CFrame.new(5,0,0);return v(5,0,-10)end
assert(Balance.Redirect(actor,p)and p.InitialCFrame.Position.X==5,"redirect used a stale pre-request location")
query=nil;p=projectile();p.PreviousCFrame=nil;p.Model=child(map,"Bat","Part");p.Model.CFrame=CFrame.new(3,2,1)
assert(Balance.ProjectileFrame(p).Position.X==3)
assert(Balance.ImpactPosition({},actor).Y==1)
assert(Balance.ImpactPosition({},{Rig={}})==nil)
-- Execute the actual ability's redirect branch.
local v30,v29=true,false
local v18=Statuses;function Statuses:RemoveStatus()end
local l_delay_0=task.delay;local NosBalance=Balance
local body=
function(v561, v562) --[[ Line: 2272 ]] --[[ Name: Callback ]]
            -- upvalues: v30 (copy), v18 (copy), l_delay_0 (copy), v14 (copy), v81 (copy), v19 (copy), l_spawn_0 (copy), v71 (copy), v10 (copy), v11 (copy), v76 (copy), v21 (copy), v29 (copy)
            local l_Bats_0 = v561.Config.Bats;
            if v30 then
                local l_Rig_4 = v561.Rig;
                v561.AbilitiesDisabled = true;
                v18:RemoveStatus(v561.Rig, "Invisibility");
                local l_ActiveBats_0 = v561.State.ActiveBats;
                v561.State.ActiveBats = nil;
                if l_ActiveBats_0 and l_ActiveBats_0.State == "Running" then
                    v561:SetCooldownOf("Bats", v561.Behavior.Abilities.Bats.Cooldown);
                    l_delay_0(0.25, function() --[[ Line: 2288 ]]
                        -- upvalues: v561 (copy)
                        v561.AbilitiesDisabled = false;
                    end);
                    if not l_ActiveBats_0 or l_ActiveBats_0.State == "Dead" then
                        return;
                    else
                        NosBalance.Redirect(v561, l_ActiveBats_0);
                        return "GroundedAlt";
                    end;
                else
                    v81(v561, "BatsGround");
                    v561:SetCooldownOf("Bats", l_Bats_0.Windup);
                    v19:FireClientConnection(v561.Player, "SetAbilityName", "REMOTE_EVENT", "Bats", "Redirect");
                    l_spawn_0(function() --[[ Line: 2315 ]]
                        -- upvalues: v71 (ref), l_Bats_0 (copy), v561 (copy), v14 (ref), v10 (ref), v11 (ref), v76 (ref), l_Rig_4 (copy), v19 (ref), v21 (ref), l_delay_0 (ref)
                        local l_v71_2 = v71;
                        local l_Windup_2 = l_Bats_0.Windup;
                        local l_v561_0 = v561;
                        if l_v71_2(l_Windup_2, function(v573) --[[ Line: 192 ]]
                            -- upvalues: v14 (ref)
                            if v14:IsAlive(v573.Rig) and not v573.Rig:GetAttribute("Stunned") then
                                return false;
                            else
                                return true;
                            end;
                        end, v561) then
                            v561.AbilitiesDisabled = false;
                            return;
                        else
                            l_Windup_2 = nil;
                            l_Windup_2 = if v561.Player:GetAttribute("Device") == "Mobile" then v14:GetPlayerMousePosition(v561.Player, true) else v14:GetPlayerMousePosition(v561.Player);
                            local v574 = CFrame.lookAt(v561.Rig.PrimaryPart.Position, l_Windup_2) * CFrame.new(0, 0, -500);
                            l_v561_0 = l_Bats_0.ProjectileTemplate:Clone();
                            local l_v561_Pivot_0 = v561:GetPivot();
                            local v576 = RaycastParams.new();
                            v576.RespectCanCollide = true;
                            v576.CollisionGroup = "Killers";
                            v576.FilterType = Enum.RaycastFilterType.Exclude;
                            v576.FilterDescendantsInstances = {
                                workspace.Players, 
                                l_v561_0
                            };
                            v10:Play(v561.Config.Sounds.BatsBatsIdle, {
                                Parent = l_v561_0, 
                                Looped = true
                            });
                            for _, v578 in (l_v561_0:GetDescendants()) do
                                if v578:IsA("ParticleEmitter") then
                                    v578.Enabled = true;
                                end;
                            end;
                            local v580 = {
                                Size = Vector3.new(1, 1, 1, 0) * l_Bats_0.HitboxScalar, 
                                Damage = l_Bats_0.Damage, 
                                Time = 10, 
                                Knockback = 0.5, 
                                HitMultiple = false, 
                                PredictVelocity = false, 
                                Connections = {
                                    Hit = function(v579) --[[ Line: 2359 ]] --[[ Name: Hit ]]
                                        -- upvalues: v561 (ref), v11 (ref), v14 (ref), l_Bats_0 (ref), v76 (ref), l_Rig_4 (ref)
                                        if tostring(v579.Parent) == "Survivors" then
                                            v11:IncrementActorStats(v561.Player, {
                                                Action = "Hit Survivor with Hunter's Feast", 
                                                RewardType = "EasyKillerAction"
                                            });
                                            v14:RevealPlayerAuraTo(v561.Player, v579, l_Bats_0.AuraDuration);
                                            v76(v579, l_Bats_0.Statuses);
                                            v76(l_Rig_4, l_Bats_0.SelfStatuses);
                                        end;
                                    end
                                }
                            };
                            local v586 = {
                                Owner = v561.Player, 
                                HitboxConfig = v580, 
                                Lifetime = 10, 
                                InitialCFrame = l_v561_Pivot_0, 
                                InitialVelocity = (v574.Position - l_v561_Pivot_0.Position).Unit * l_Bats_0.ProjectileSpeed, 
                                Model = l_v561_0, 
                                CastParams = v576, 
                                Callbacks = {
                                    HitHuman = function(v581, _) --[[ Line: 2382 ]] --[[ Name: HitHuman ]]
                                        -- upvalues: v10 (ref), v561 (ref)
                                        local position = NosBalance.ImpactPosition(v581, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatHit, {Position = position}); end;
                                        if v581.State and v581.State ~= "Dead" then v581:Destroy(); end;
                                    end, 
                                    HitOther = function(v583, _) --[[ Line: 2386 ]] --[[ Name: HitOther ]]
                                        -- upvalues: v10 (ref), v561 (ref)
                                        local position = NosBalance.ImpactPosition(v583, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatMiss, {Position = position}); end;
                                        if v583.State and v583.State ~= "Dead" then v583:Destroy(); end;
                                    end, 
                                    Ended = function(_) --[[ Line: 2390 ]] --[[ Name: Ended ]]
                                        -- upvalues: v561 (ref), v19 (ref)
                                        v561:SetCooldownOf("Bats", v561.Behavior.Abilities.Bats.Cooldown);
                                        v561.State.ActiveBats = nil;
                                        v19:FireClientConnection(v561.Player, "SetAbilityName", "REMOTE_EVENT", "Bats", "Hunter's Feast");
                                    end
                                }, 
                                ClientCallbackData = {
                                    RedirectEvent = {
                                        Redirect = {}
                                    }
                                }
                            };
                            local v587 = v21.new(v586);
                            v587:Launch();
                            v561.State.ActiveBats = v587;
                            l_delay_0(l_Bats_0.Endlag, function() --[[ Line: 2411 ]]
                                -- upvalues: v561 (ref)
                                v561.AbilitiesDisabled = false;
                            end);
                            return;
                        end;
                    end);
                    return "Grounded";
                end;
            else
                if v29 and v562 == "Grounded" then
                    v561.Animations.BatsThrow:Play(0.025);
                    v561.Animations.BatsThrow:AdjustSpeed(l_Bats_0.ThrowAnimationSpeed or 1.52);
                    local v588 = l_Bats_0.Endlag + l_Bats_0.Windup;
                    v14:ToggleSprinting("BatsDuration", false, v588);
                    v14:CreateSpeedMultiplier(v561.Rig, l_Bats_0.Walkspeed, "Bats", v588, true);
                end;
                return;
            end;
        end
actor.Behavior={Abilities={Bats={Cooldown=16}}};function actor:SetCooldownOf(name,value)self.cooldown=value end
p=projectile();actor.State.ActiveBats=p;query=function()table.clear(p);return v(0,0,1)end
assert(body(actor)=="GroundedAlt"and actor.cooldown==16 and next(p)==nil)
assert(config.Health==150 and config.Uppercut.KickDamage==25 and config.Uppercut.BasePullSpeed==16 and config.Uppercut.FailPullSpeed==40)
assert(config.Bats.Windup==.23 and config.Bats.Endlag==.4 and config.Bats.ProjectileSpeed==30 and config.Bats.RedirectSpeedMultiplier==4)
assert(config.AscentBite.Windup==.6 and config.AscentBite.MissedStatuses.Slowness.Duration==3 and config.AscentFlight.ExitStatuses.Helpless.Duration==4)
print("PASS actual redirect callback/helper: cursor-request destruction race, nil frame, fresh frame, model fallback, zero aim, 120 speed and final config including 150 HP")
