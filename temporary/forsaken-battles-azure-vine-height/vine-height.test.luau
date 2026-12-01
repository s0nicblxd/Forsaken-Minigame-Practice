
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



local game=Instance.new("DataModel")
local workspace
local function child(parent,name,class)local object=Instance.new(class or "Folder");object.Name=name;object.Parent=parent;return object end
local function put(path,class)
 local parent=game;local pieces=string.split(path,"/")
 for i,name in pieces do parent=parent:FindFirstChild(name)or child(parent,name,i==#pieces and(class or "Folder")or "Folder")end
 return parent
end
local oldNew=Instance.new
function Instance.new(class,parent)
 local object=oldNew(class)
 object.AncestryChanged=signal();object.DescendantAdded=signal();object.HealthChanged=signal();object.CharacterAdded=signal()
 object._tags={}
 if class=="Humanoid"then object.Health=100;object.MaxHealth=100;object.WalkSpeed=16;object.HipHeight=0;object.DisplayDistanceType="Viewer"end
 if class=="Part"then object.Size={Y=2};object.Position={Y=0};object.CanCollide=true;object.CanTouch=true;object.CanQuery=true;object.CollisionGroup="Players";object.Anchored=false end
 if parent then object.Parent=parent end
 return object
end
local oldSet=mt.__newindex
function mt.__newindex(self,k,v)
 oldSet(self,k,v)
 if k=="Parent"then
  if self.AncestryChanged then self.AncestryChanged:Fire(self,v)end
  local parent=v
  while parent do if parent.DescendantAdded then parent.DescendantAdded:Fire(self)end;parent=parent.Parent end
 elseif k=="Character"and self.CharacterAdded then self.CharacterAdded:Fire(v)
 elseif k=="Health"and self.HealthChanged then self.HealthChanged:Fire(v)end
end
function Methods:GetTags()local tags={};for tag in self._tags do table.insert(tags,tag)end;return tags end
function Methods:HasTag(tag)return self._tags[tag]==true end
function Methods:AddTag(tag)self._tags[tag]=true end
function Methods:RemoveTag(tag)self._tags[tag]=nil end
function Methods:ClearAllChildren()for _,object in self:GetChildren()do object:Destroy()end end
function Methods:PivotTo(cf)self.LastPivot=cf;if self.PrimaryPart then self.PrimaryPart.Position=cf.Position end end
function Methods:SetNetworkOwner(player)self.Owner=player end
function Methods:GetServerTimeNow()return os.clock()end
local vmt={}
local function vec(x,y,z)return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},vmt)end
function vmt.__sub(a,b)return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
function vmt.__add(a,b)return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
local Vector3={new=vec,zero=vec(0,0,0)}
local CFrame={new=function(v)return {Position=v,Rotation={}}end}
local Enum={HumanoidRigType={R6="R6"},HumanoidDisplayDistanceType={None="None"},RaycastFilterType={Exclude="Exclude"}}
local RaycastParams={new=function()return {}end}
function Methods:Clone()
 local remap={}
 local function clone(object)
  local new=Instance.new(object.ClassName);remap[object]=new
  for k,v in object._props do
   if k~="AncestryChanged"and k~="DescendantAdded"and k~="HealthChanged"and k~="CharacterAdded"then new[k]=v end
  end
  new._attrs=copy(object._attrs);new._tags=copy(object._tags)
  for _,c in object:GetChildren()do clone(c).Parent=new end
  return new
 end
 local result=clone(self)
 for old,new in remap do if old.PrimaryPart then new.PrimaryPart=remap[old.PrimaryPart]end end
 return result
end
workspace=child(game,"Workspace","Workspace");workspace.FallenPartsDestroyHeight=-500
local players=child(game,"Players");players.PlayerAdded=signal();players.PlayerRemoving=signal()
function players:GetPlayers()return self:GetChildren()end
function players:GetPlayerFromCharacter(character)for _,player in self:GetPlayers()do if player.Character==character then return player end end end
local heartbeat=signal()
local groups={Default=true,Players=true,Survivors=true,Killers=true,InvisibleWalls=true}
local collisions={}
local physics={
 IsCollisionGroupRegistered=function(_,name)return groups[name]==true end,
 RegisterCollisionGroup=function(_,name)groups[name]=true end,
 GetRegisteredCollisionGroups=function()local result={};for name in groups do table.insert(result,{name=name})end;return result end,
 CollisionGroupSetCollidable=function(_,a,b,value)collisions[b]=value end,
}
function game:GetService(name)
 if name=="RunService"then return {IsServer=function()return true end,Heartbeat=heartbeat}end
 if name=="PhysicsService"then return physics end
 return self:FindFirstChild(name)
end
local modules={}
local function require(module)return modules[module]end
local warnings={}
local function warn(message)table.insert(warnings,message)end
local now=100
local realClock=os.clock
local os={clock=function()return now end}
local function rig(name,parent)
 local model=child(parent,name,"Model");model.Archivable=false
 local root=child(model,"HumanoidRootPart","Part");root.Position=vec(0,0,0);root.CanCollide=false
 local torso=child(model,"Torso","Part");torso.Position=vec(0,0,0)
 local hum=child(model,"Humanoid","Humanoid");hum.RigType="R6";hum:SetAttribute("BaseSpeed",16)
 model.PrimaryPart=root
 return model
end
local function player(name)
 local p=child(players,name,"Player");p:SetAttribute("Loaded",true)
 p.Character=rig(name,workspace.Players.Spectating)
 return p
end
function Methods:LoadCharacterAsync()
 local old=self.Character
 self.Character=rig(self.Name,workspace.Players.Spectating)
 if old then old:Destroy()end
end
local rep=put("ReplicatedStorage")
local core=put("ServerScriptService/Server/Systems/Core")
put("Workspace/Players/Spectating");put("Workspace/Players/Survivors");put("Workspace/Players/Killers")
local config=put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/DeathChoice/Config","ModuleScript")
local Config={GhostTag="Ghost",Attribute="DeathChoice",SwitchAttribute="GhostSwitchReadyAt",SwitchCooldown=2,
 HauntRange=60,CheerRange=120,HauntCooldown=30,CheerCooldown=30,CheerLines={{},{},{},{},{}},
 HauntRemote="GhostHaunt",CheerRemote="GhostCheer",Remote="DeathChoice",AbilityRemote="GhostAbility",JoinAttribute="GhostJoinOpen",VoidMargin=50}
modules[config]=Config
local callbacks={};local sent={}
local Network={SetConnection=function(_,name,kind,fn)callbacks[name]=fn end,RemoveConnection=function(_,name)callbacks[name]=nil end,
 FireClientConnection=function(_,recipient,name,kind,...)table.insert(sent,{player=recipient,name=name,args={...}})end}
modules[put("ReplicatedStorage/Modules/Network","ModuleScript")]=Network
local creates=0
local Actors={CurrentActors={}}
function Actors.CreateActor(_,p,role)
 creates+=1
 assert(not p.Character:HasTag("Ghost"));assert(p.Character:FindFirstChildOfClass("Humanoid").MaxHealth==100)
 return {Player=p,ActorType=role}
end
modules[put("ReplicatedStorage/Modules/Actors","ModuleScript")]=Actors
local applied=0
local Statuses={ApplyStatus=function()applied+=1;return "applied"end}
modules[put("ReplicatedStorage/Modules/Statuses","ModuleScript")]=Statuses
local spawnCalls=0
local controller={TrySpawn=function()spawnCalls+=1;return true end}
local originalSpawn=controller.TrySpawn
modules[put("ServerScriptService/CombatSpawnPads/Controller","ModuleScript")]=controller

function Methods:WaitForChild(name)return self:FindFirstChild(name)end
function Methods:GetAttributeChangedSignal(name)
 self._signals=self._signals or {};if not self._signals[name]then self._signals[name]=signal()end;return self._signals[name]
end
local oldSetAttribute=Methods.SetAttribute
function Methods:SetAttribute(name,value)oldSetAttribute(self,name,value);if self._signals and self._signals[name]then self._signals[name]:Fire()end end
local make=Instance.new
function Instance.new(class,parent)local object=make(class,parent);object.Died=signal();object.Changed=signal();object.Activated=signal();return object end
local pending={}
local function resume(thread,...)
 local ok,delay=coroutine.resume(thread,...);assert(ok,delay)
 if coroutine.status(thread)~="dead"then table.insert(pending,{thread=thread,time=now+(tonumber(delay)or 0)})end
 return thread
end
local task={spawn=function(fn,...)return resume(coroutine.create(fn),...)end,wait=function(delay)return coroutine.yield(delay or .01)end,
 defer=function(fn)table.insert(pending,{thread=coroutine.create(fn),time=now})end,
 delay=function(delay,fn)local thread=coroutine.create(fn);table.insert(pending,{thread=thread,time=now+delay});return thread end,
 cancel=function(thread)for _,job in pending do if job.thread==thread then job.cancelled=true end end end}
local function advance(delta)
 now+=delta
 local repeatWork=true
 while repeatWork do
  repeatWork=false
  for i=#pending,1,-1 do if pending[i].time<=now then local job=table.remove(pending,i);if not job.cancelled then resume(job.thread)end;repeatWork=true end end
 end
end
local service=game.GetService
local soundService=child(game,"SoundService");child(soundService,"Soundtrack","SoundGroup")
child(game,"Lighting")
local tween={Create=function()return {Play=function()end}end}
function game:GetService(name)
 if name=="RunService"then return {IsClient=function()return true end,Heartbeat=heartbeat}end
 if name=="TweenService"then return tween end
 if name=="Debris"then return {AddItem=function(_,item,delay)task.delay(delay,function()item:Destroy()end)end}end
 return service(self,name)
end
local Color3={new=function()return {}end}
local Vector2={new=function()return {}end}
local UDim2={fromScale=function()return {}end}
local TweenInfo={new=function()return {}end}
Enum.EasingStyle={Sine="Sine",Back="Back"};Enum.EasingDirection={Out="Out"}
local player=player("Local");players.LocalPlayer=player
local pg=child(player,"PlayerGui","PlayerGui")
local settings=child(child(player,"PlayerData"),"Settings")
local toggle=child(settings,"DeathScreenEnabled","BoolValue");toggle.Value=true
modules[put("ReplicatedStorage/Modules/DataHandler","ModuleScript")]={ReadPath=function()return settings end}
modules[put("ReplicatedStorage/Modules/Sounds","ModuleScript")]={PlayTheme=function()local old=soundService:FindFirstChild("deathLobby");if old then return old end;return child(soundService,"deathLobby","Sound")end,Play=function()end}
local resources=put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/Resources")
local template=child(resources,"DeathUI","ScreenGui");template.DisplayOrder=12;child(child(template,"Frame","Frame"),"DeathImage","ImageLabel")
child(resources,"DeathVignette","ScreenGui")
child(resources,"SoundGroupMuter","EqualizerSoundEffect")
local starts,shows,stops,releases=0,0,0,0
modules[put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/DeathChoice","ModuleScript")]={
 ReleaseHud=function()releases+=1 end,
 FreezeHud=function()end,Config={ScreenTime=3.5},
 Start=function()starts+=1;return {ShowScene=function()shows+=1 end,Stop=function()stops+=1 end}end,
}

os.time=function()return 999 end
local services=game.GetService
function game:GetService(name)if name=="RunService"then return {IsRunning=function()return false end}end;return services(self,name)end
local function module(path,source)
 local value=game
 local parts=string.split(path,"/")
 for i,name in parts do
  local child=value:FindFirstChild(name)
  if not child then child=Instance.new(i==#parts and "ModuleScript"or "Folder",value);child.Name=name end
  value=child
 end
 value.Source=source
 return value
end
local client=module([==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],[==========[                                                                                       

                                          

local ReplicatedStorage = game:GetService("ReplicatedStorage");
game:GetService("TweenService");
game:GetService("Debris");
local RunService = game:GetService("RunService");
require(ReplicatedStorage.GlobalTypes);
require(ReplicatedStorage.Modules.Misc.Signal);
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes);
local Util = require(ReplicatedStorage.Modules.Util);
require(ReplicatedStorage.Modules.PredictProjectile);
local Statuses = require(ReplicatedStorage.Modules.Statuses);

local function reconcileDict(p1, p2)            
    local v3 = table.clone(p2);

    for i, v in pairs(p1) do
        if v3[i] ~= nil then
            v3[i] = v;
        end;
    end;

    return v3;
end;

local v4 = {};
v4.__index = v4;

function v4.Init(u5, u6)            
                                                                                                           
    local _ = u6.Radius;
    local _ = u6.ProjectileSpeed;
    local u7 = false;
    local u8 = 0;
    local u9 = 0;
    local u10 = 0;
    os.clock();
    local u11 = nil;
    local u12 = nil;
    local HitboxLength = u6.HitboxLength;
    local u13 = nil;
    u5:ToggleQTEEnabled("WindupComplete", true);
    u5.IsHolding = false;
    local u14 = nil;

    local function letGo()            
                                                                                                                           
        if not u5.AttachedCharacter then
            return;
        end;

        if u14 then
            u14:Disconnect();
        end;

        u5:ToggleQTEEnabled("IsHolding", true);
        u5:ToggleQTEEnabled("IsAttacking", true);
        u5:PlaySound("Escape");
        u5:FireConnection("OnReleased", u5.AttachedCharacter);
        u5:FireAllClients("OnReleased", u5.AttachedCharacter);
        local StatusesOnRelease = u5.Meta.StatusesOnRelease;

        if StatusesOnRelease and Util:IsAlive(u5.AttachedCharacter) then
            for i, v in pairs(StatusesOnRelease) do
                Statuses:ApplyStatus(u5.AttachedCharacter, i, v);
            end;
        end;

        u5.AttachedCharacter = nil;

        if u11 then
            u11:Destroy();
            u11 = nil;
        end;

        if u12 then
            u12:Destroy();
            u12 = nil;
        end;

        if u13 then
            pcall(task.cancel, u13);
            u13 = nil;
        end;

		u13 = task.delay(u5:GetConfigValueForPowerLevel("EscapeCooldown"), function()            
                                            
            u13 = nil;

            if not (u5 and u5.Owner) then
                return;
            end;

            u5:FireAllClients("OnReady");
            u5:PlaySound("Ready");
        end);
        u9 = os.clock();
        u5.IsHolding = false;
    end;

    u5.AttachedCharacter = nil;
    u5:AddCallback("OnPowerLevelChanged", function()             
                                            
        if u5.PowerLevel < 2 then
            letGo();
            u5:ToggleQTEEnabled("IsAttacking", true);
        end;
    end, "LetGo");
    u5:AddCallback("OnQTEFailed", function()             
                                                             
        if u13 then
            pcall(task.cancel, u13);
            u13 = nil;
        end;

        u5:PlaySound("Ready");
        u5:FireAllClients("OnReady");
        u9 = 0;
        u8 = 0;
    end, "AllowAttack");
    u5:PlaySound("Spawn");
    local u15 = os.clock();
    local v28 = RunService.Heartbeat:Connect(function()             
                                                                                                                                                                                                                                                    
        if u5.QTEActive then
            return;
        end;

        if u7 then
            return;
        end;

        if u5.PowerLevel < 2 then
            return;
        end;

		local v16 = (os.clock() - u8) > u5:GetConfigValueForPowerLevel("MissAttackCooldown")
		

		if (os.clock() - u9) > u5:GetConfigValueForPowerLevel("EscapeCooldown") and ((os.clock() - u15) > u6.PlaceWindup and (v16 and (not u5.IsHolding and u5.PowerLevel > 1))) then
            local u17;

                                                                             
                                                                                          
            u17 = u5:GetLoudSurvivorsInRange(u5.Owner and u5.Owner.Character, u6.Radius, true);

            if u17 then
                u17 = u17[1];
            end;

            if not u17 then
                return;
            end;

            u5:IncreaseBloomTimer();
            u5:ToggleQTEEnabled("IsAttacking", false);

            local function getProjectedCFrame()             
                                                                                          
                local v18 = Util:GetActor(u17);
                local v19;

                if v18 and v18.GetPivot then
                    v19 = v18:GetPivot();
                else
                    v19 = u17.PrimaryPart.CFrame;
                end;

                local Position = v19.Position;

                if not u17:GetAttribute("Ragdolling") then
					Position = Position + u17.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1) * u5:GetConfigValueForPowerLevel("Windup");
                end;

                local v20 = Vector3.new(Position.X, u5.Root.Position.Y, Position.Z) + Vector3.new(0, u6.HitboxHeight / 2, 0);

                return CFrame.lookAt(u5.Root.Position + Vector3.new(0, u6.HitboxHeight / 2, 0), v20) * CFrame.new(0, 0, -HitboxLength / 2);
            end;

            local u21 = getProjectedCFrame();
            local u22 = ReplicatedStorage.Assets.Instances.Nothingburger:Clone();
            u22.Transparency = 0.9;
            u22.Size = Vector3.new(u6.HitboxWidth, u6.HitboxHeight, HitboxLength);
            u22.CFrame = u21;
            u22.Color = Color3.new(0.384314, 0.027451, 1);
            local SelectionBox = Instance.new("SelectionBox");
            SelectionBox.LineThickness = 0.05;
            SelectionBox.Adornee = u22;
            SelectionBox.Parent = u22;
            SelectionBox.Color3 = Color3.new(0.4, 0.025, 1);
            SelectionBox.Transparency = 0.5;
            u22.Parent = workspace.Map.Ingame;
            u8 = os.clock();
            u7 = true;
            local u23 = nil;
            u23 = RunService.Heartbeat:Connect(function()             
                                                                                                   
                if not (u22 and (u22.Parent and (u17 and (u17.Parent and u17.PrimaryPart)))) then
                    if u23 then
                        u23:Disconnect();
                        u23 = nil;
                    end;

                    return;
                end;

                u21 = getProjectedCFrame();
                u22.CFrame = u21;
			end);
			local windup = u5:GetConfigValueForPowerLevel("Windup")
            u5:ActivationHighlight(u17);
            u5:FireConnection("OnAttack", u17);
            u5:FireAllClients("OnAttack", u17, {
                Part = u22,
                Highlight = SelectionBox
			}, windup);
            u5:PlaySound("PrepareAttack");
			task.delay(windup, function()             
                                                                                                                                                                                                                                                     
                if u23 then
                    u23:Disconnect();
                    u23 = nil;
                end;

                if u17 and (u17.Parent and (u17.PrimaryPart and u17:GetAttribute("Ragdolling"))) then
                    u21 = getProjectedCFrame();
                end;

                if u22 then
                    u22:Destroy();
                end;

                if not u5 or (not u5.Owner or u5.IsHolding) then
                    return;
                end;

                u5:PlaySound("Attack");
                local u24 = true;
                Hitboxes:CreateHitbox(u5.Owner, {
                    Time = 0.1,
                    Knockback = false,
                    HitMultiple = false,
                    BypassChecks = true,
                    Size = Vector3.new(u6.HitboxWidth, u6.HitboxHeight, HitboxLength),
                    Damage = u6.Damage,
                    CFrame = u21,
                    CastPoint = u5.Root.Position + Vector3.new(0, 0.5, 0),
                    Connections = {
                        Hit = function(u25)                        
                                                                                                                                           
                            u5:GiveCharacterAtropa(u25, u6.AtropaOnHit or 1);
                            local v26 = Util:GetEntityType(u25);

                            if u5.IsHolding or (not v26 or (not Util:IsAlive(u25) or u25:GetAttribute("AzureGrabbed"))) then
                                return;
                            end;

                            u24 = false;
                            u5:ToggleQTEEnabled("IsHolding", false);
                            u5.AttachedCharacter = u25;
                            u10 = os.clock();
                            u5.IsHolding = true;
                            u12 = Util:CreateSpeedMultiplier(u25, 0.8, "AzureGrabbed", u5:GetConfigValueForPowerLevel("TrapLength"), true);
                            u11 = Instance.new("BodyPosition");
                            u11.Position = u5.Root.Position;
                            u11.MaxForce = Vector3.new(0, 0, 0);
                            u11.P = 0;
                            u11.Parent = u25.PrimaryPart;
                            task.spawn(function()             
                                                                                                     
                                while task.wait() and (u11 and (u11.Parent and Util:IsAlive(u25))) do
                                    local v27 = (u25.PrimaryPart.Position - u5.Root.Position).Magnitude / 2;
                                    u11.P = v27 * 1250;
                                    u11.MaxForce = Vector3.new(1, 1, 1) * v27 * 900;
                                end;

                                letGo();
                            end);
                            Util:GiveStackableAttribute(u25, "Airborne", "AzureGrab", u5:GetConfigValueForPowerLevel("TrapLength"));
                            Util:GiveStackableAttribute(u25, "AzureGrabbed", u5.Owner.Name, u5:GetConfigValueForPowerLevel("TrapLength"));
                            u5:AddToMaid(u11);
                            u5:AddToMaid(u12);
                            u5:PlaySound("Hit", {
                                Parent = u25.PrimaryPart
                            });
                            u5:FireConnection("OnCharacterHit", u25);
                            u5:FireAllClients("OnCharacterHit", u25);
                            local Health = u25.Humanoid.Health;
                            u14 = u25.Humanoid.HealthChanged:Connect(function()             
                                                                                             
                                if u25.Humanoid.Health <= Health - u6.DamageToRelease then
                                    letGo();
                                end;
                            end);
                        end,

                        Ended = function()                          
                                                                                           
                            u7 = false;

                            if u24 then
                                u5:FireConnection("OnMiss");
                                u5:FireAllClients("OnMiss");
                                u5:ToggleQTEEnabled("IsAttacking", true);

                                if u13 then
                                    pcall(task.cancel, u13);
                                    u13 = nil;
                                end;

								u13 = task.delay(math.max(0, u5:GetConfigValueForPowerLevel("MissAttackCooldown") - windup - 0.1), function()             
                                                                    
                                    u13 = nil;

                                    if not (u5 and u5.Owner) then
                                        return;
                                    end;

                                    u5:PlaySound("Ready");
                                    u5:FireAllClients("OnReady");
                                end);
                            end;
                        end
                    }
                });
            end);
        end;

        if os.clock() - u10 >= u5:GetConfigValueForPowerLevel("TrapLength") and u5.IsHolding then
            letGo();
        end;
    end);
    u5:AddCallback("Release", letGo, "EscapeConnection");
    u5:AddToMaid(v28);
end;

function v4.OnDestroyed(p29)             
    p29:PlaySound("Death");
end;

return v4;]==========])
local server=module([==========[ServerStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],[==========[-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- Bytecode (Base64):
-- CQOWAQV0YWJsZQVjbG9uZQVwYWlycw1yZWNvbmNpbGVEaWN0BU93bmVyB09uUmVhZHkORmlyZUFsbENsaWVudHMFUmVhZHkJUGxheVNvdW5kEUF0dGFjaGVkQ2hhcmFjdGVyCkRpc2Nvbm5lY3QJSXNIb2xkaW5nEFRvZ2dsZVFURUVuYWJsZWQLSXNBdHRhY2tpbmcGRXNjYXBlCk9uUmVsZWFzZWQORmlyZUNvbm5lY3Rpb24ETWV0YRFTdGF0dXNlc09uUmVsZWFzZQdJc0FsaXZlC0FwcGx5U3RhdHVzB0Rlc3Ryb3kFcGNhbGwEdGFzawZjYW5jZWwFZGVsYXkORXNjYXBlQ29vbGRvd24Cb3MFY2xvY2sFbGV0R28KUG93ZXJMZXZlbAhHZXRBY3RvcghHZXRQaXZvdAtQcmltYXJ5UGFydAZDRnJhbWUIUG9zaXRpb24KUmFnZG9sbGluZwxHZXRBdHRyaWJ1dGUWQXNzZW1ibHlMaW5lYXJWZWxvY2l0eQZXaW5kdXABWARSb290AVkBWgdWZWN0b3IzA25ldwZsb29rQXQSZ2V0UHJvamVjdGVkQ0ZyYW1lBlBhcmVudAR3YWl0CU1hZ25pdHVkZQFQCE1heEZvcmNlCEh1bWFub2lkBkhlYWx0aA9EYW1hZ2VUb1JlbGVhc2ULQXRyb3BhT25IaXQTR2l2ZUNoYXJhY3RlckF0cm9wYQ1HZXRFbnRpdHlUeXBlDEF6dXJlR3JhYmJlZApUcmFwTGVuZ3RoG0dldENvbmZpZ1ZhbHVlRm9yUG93ZXJMZXZlbBVDcmVhdGVTcGVlZE11bHRpcGxpZXIISW5zdGFuY2UMQm9keVBvc2l0aW9uBXNwYXduCEFpcmJvcm5lCUF6dXJlR3JhYhZHaXZlU3RhY2thYmxlQXR0cmlidXRlBE5hbWUJQWRkVG9NYWlkA0hpdA5PbkNoYXJhY3RlckhpdA1IZWFsdGhDaGFuZ2VkB0Nvbm5lY3QGT25NaXNzEk1pc3NBdHRhY2tDb29sZG93bgVFbmRlZAZBdHRhY2sEU2l6ZQZEYW1hZ2UEVGltZQlLbm9ja2JhY2sLSGl0TXVsdGlwbGUJQ2FzdFBvaW50DEJ5cGFzc0NoZWNrcwtDb25uZWN0aW9ucwtIaXRib3hXaWR0aAxDcmVhdGVIaXRib3gJUVRFQWN0aXZlC1BsYWNlV2luZHVwBmlwYWlycwl3b3Jrc3BhY2UHUGxheWVycwlTdXJ2aXZvcnMLR2V0Q2hpbGRyZW4GUmFkaXVzBkhhc0xPUwZpbnNlcnQXR2V0TG91ZFN1cnZpdm9yc0luUmFuZ2USSW5jcmVhc2VCbG9vbVRpbWVyBkFzc2V0cwlJbnN0YW5jZXMNTm90aGluZ2J1cmdlcgVDbG9uZQxUcmFuc3BhcmVuY3kGQ29sb3IzBUNvbG9yDFNlbGVjdGlvbkJveA1MaW5lVGhpY2tuZXNzB0Fkb3JuZWUDTWFwBkluZ2FtZQlIZWFydGJlYXQTQWN0aXZhdGlvbkhpZ2hsaWdodAhPbkF0dGFjawRQYXJ0CUhpZ2hsaWdodA1QcmVwYXJlQXR0YWNrD1Byb2plY3RpbGVTcGVlZAxIaXRib3hMZW5ndGgOV2luZHVwQ29tcGxldGUTT25Qb3dlckxldmVsQ2hhbmdlZAVMZXRHbwtBZGRDYWxsYmFjawtPblFURUZhaWxlZAtBbGxvd0F0dGFjawVTcGF3bgdSZWxlYXNlEEVzY2FwZUNvbm5lY3Rpb24ESW5pdAVEZWF0aAtPbkRlc3Ryb3llZARnYW1lEVJlcGxpY2F0ZWRTdG9yYWdlCkdldFNlcnZpY2UMVHdlZW5TZXJ2aWNlBkRlYnJpcwpSdW5TZXJ2aWNlB3JlcXVpcmULR2xvYmFsVHlwZXMHTW9kdWxlcwlVdGlsaXRpZXMGU2lnbmFsCEdhbWVwbGF5CEhpdGJveGVzBFV0aWwRUHJlZGljdFByb2plY3RpbGUIU3RhdHVzZXMHX19pbmRleAARCQIAAAAAEKQCAgAABACAUgMBAJ8CAgKkAwQAAAAwQFIEAACfAwIEFwMEAIcIAgZHCAIAAAAAAGoHAgZuA/v/AgAAAIICAgAFAwEDAgQABACAAwMEAAAwQAAPBAEYAAAAAAEAAAAAAQAAAf4ABhAAAAAAAwACAAAAFMYAAADeAAAA+wABAA4ABAD7AAEATQAA1QAAAAArAAEAggABAPsAAQBvAgEAvAAA9QIAAACfAAMB+wABAG8CAwC8AAD3BAAAAJ8AAwGCAAEABQMFAwYDBwMIAwkAUgABGAAAAQAAAAAAAAIAAAAAAQAAAAABUwAAAAALAAkAAAB7+wAAAE0AAKcAAAAAKwAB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

-- decompilation:
local ReplicatedStorage = game:GetService("ReplicatedStorage")

game:GetService("TweenService")
game:GetService("Debris")

local RunService = game:GetService("RunService")

require(ReplicatedStorage.GlobalTypes)
require(ReplicatedStorage.Modules.Misc.Signal)

local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes)
local Util = require(ReplicatedStorage.Modules.Util)

require(ReplicatedStorage.Modules.PredictProjectile)

local Statuses = require(ReplicatedStorage.Modules.Statuses)

local function reconcileDict(p1, p2) -- line: 15
	local v10 = table.clone(p2)

	for k, v in pairs(p1) do
		if v10[k] ~= nil then
			v10[k] = v
		end
	end

	return v10
end

local t1 = {}

t1.__index = t1

function t1.Init(p3, p4) -- line: 29
	-- upvalues: Util (copy), Statuses (copy), RunService (copy), ReplicatedStorage (copy), Hitboxes (copy)
	local _ = p4.Radius
	local _ = p4.ProjectileSpeed
	local u17 = false
	local n1 = 0
	local n2 = 0
	local n3 = 0

	os.clock()

	local u21 = nil
	local u22 = nil
	local HitboxLength = p4.HitboxLength
	local u24 = nil

	p3:ToggleQTEEnabled("WindupComplete", true)
	p3.IsHolding = false

	local connection = nil

	local function letGo() -- line: 48
		-- upvalues: p3 (copy), connection (ref), Util (copy), Statuses (copy), u21 (ref), u22 (ref), u24 (ref), p4 (copy), n2 (ref)
		if not p3.AttachedCharacter then
			return
		end

		if connection then
			connection:Disconnect()
		end

		p3:ToggleQTEEnabled("IsHolding", true)
		p3:ToggleQTEEnabled("IsAttacking", true)
		p3:PlaySound("Escape")
		p3:FireConnection("OnReleased", p3.AttachedCharacter)
		p3:FireAllClients("OnReleased", p3.AttachedCharacter)

		local StatusesOnRelease = p3.Meta.StatusesOnRelease

		if StatusesOnRelease and Util:IsAlive(p3.AttachedCharacter) then
			for k, v in pairs(StatusesOnRelease) do
				Statuses:ApplyStatus(p3.AttachedCharacter, k, v)
			end
		end

		p3.AttachedCharacter = nil

		if u21 then
			u21:Destroy()
			u21 = nil
		end

		if u22 then
			u22:Destroy()
			u22 = nil
		end

		if u24 then
			pcall(task.cancel, u24)
			u24 = nil
		end

		u24 = task.delay(p4.EscapeCooldown, function() -- line: 82
			-- upvalues: u24 (ref), p3 (copy)
			u24 = nil

			if not p3 or not p3.Owner then
				return
			end

			p3:FireAllClients("OnReady")
			p3:PlaySound("Ready")
		end)
		n2 = os.clock()
		p3.IsHolding = false
	end

	p3.AttachedCharacter = nil
	p3:AddCallback("OnPowerLevelChanged", function() -- line: 97
		-- upvalues: p3 (copy), letGo (copy)
		if p3.PowerLevel < 2 then
			letGo()
			p3:ToggleQTEEnabled("IsAttacking", true)
		end
	end, "LetGo")
	p3:AddCallback("OnQTEFailed", function() -- line: 103
		-- upvalues: u24 (ref), p3 (copy), n2 (ref), n1 (ref)
		if u24 then
			pcall(task.cancel, u24)
			u24 = nil
		end

		p3:PlaySound("Ready")
		p3:FireAllClients("OnReady")
		n2 = 0
		n1 = 0
	end, "AllowAttack")
	p3:PlaySound("Spawn")

	local elapsed = os.clock()
	local connection2 = RunService.Heartbeat:Connect(function() -- line: 115
		-- upvalues: p3 (copy), u17 (ref), n1 (ref), p4 (copy), n2 (ref), elapsed (copy), Util (copy), HitboxLength (copy), ReplicatedStorage (copy), RunService (copy), Hitboxes (copy), n3 (ref), u22 (ref), u21 (ref), letGo (copy), connection (ref), u24 (ref)
		if p3.QTEActive then
			return
		end

		if u17 then
			return
		end

		if p3.PowerLevel < 2 then
			return
		end

		local v33 = os.clock() - n1 > p4.MissAttackCooldown
		local v34 = os.clock() - n2 > p4.EscapeCooldown
		local v35 = os.clock() - elapsed > p4.PlaceWindup

		if v34 and v35 and v33 and not p3.IsHolding and p3.PowerLevel > 1 then
			local t2

			if p3.PowerLevel == 3 then
				t2 = {}

				for _, child in ipairs(workspace.Players.Survivors:GetChildren()) do
					if Util:IsAlive(child) and not ((child:GetPivot().Position - p3.Root.Position).Magnitude > p4.Radius) and p3:HasLOS(child) then
						table.insert(t2, child)
					end
				end
			else
				t2 = p3:GetLoudSurvivorsInRange(p4.Radius, true)
			end

			local v39 = t2 and t2[1]

			if not v39 then
				return
			end

			p3:IncreaseBloomTimer()
			p3:ToggleQTEEnabled("IsAttacking", false)

			local function getProjectedCFrame() -- line: 154
				-- upvalues: Util (copy), v39 (copy), p4 (copy), p3 (copy), HitboxLength (copy)
				local Actor = Util:GetActor(v39)
				local Position = ((if not Actor or not Actor.GetPivot then v39.PrimaryPart.CFrame else Actor:GetPivot())).Position

				if not v39:GetAttribute("Ragdolling") then
					Position += v39.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1) * p4.Windup
				end

				local v47 = Vector3.new(Position.X, p3.Root.Position.Y, Position.Z) + Vector3.new(0, 1, 0)

				return CFrame.lookAt(p3.Root.Position + Vector3.new(0, 1, 0), v47) * CFrame.new(0, 0, -HitboxLength / 2)
			end

			local u41 = getProjectedCFrame()
			local clone = ReplicatedStorage.Assets.Instances.Nothingburger:Clone()

			clone.Transparency = 0.9
			clone.Size = Vector3.new(p4.HitboxWidth, 2, HitboxLength)
			clone.CFrame = u41
			clone.Color = Color3.new(0.384314, 0.027451, 1)

			local SelectionBox = Instance.new("SelectionBox")

			SelectionBox.LineThickness = 0.05
			SelectionBox.Adornee = clone
			SelectionBox.Parent = clone
			SelectionBox.Color3 = Color3.new(0.4, 0.025, 1)
			SelectionBox.Transparency = 0.5
			clone.Parent = workspace.Map.Ingame
			n1 = os.clock()
			u17 = true

			local u44 = nil

			u44 = RunService.Heartbeat:Connect(function() -- line: 190
				-- upvalues: clone (copy), v39 (copy), u44 (ref), u41 (ref), getProjectedCFrame (copy)
				if not clone or (not clone.Parent or not v39 or not v39.Parent or not v39.PrimaryPart) then
					if u44 then
						u44:Disconnect()
						u44 = nil
					end

					return
				end

				u41 = getProjectedCFrame()
				clone.CFrame = u41
			end)
			p3:ActivationHighlight(v39)
			p3:FireConnection("OnAttack", v39)
			p3:FireAllClients("OnAttack", v39, {
				Part = clone,
				Highlight = SelectionBox
			}, p4.Windup)
			p3:PlaySound("PrepareAttack")
			task.delay(p4.Windup, function() -- line: 209
				-- upvalues: u44 (ref), v39 (copy), u41 (ref), getProjectedCFrame (copy), clone (copy), p3 (copy), Hitboxes (copy), p4 (copy), HitboxLength (copy), Util (copy), n3 (ref), u22 (ref), u21 (ref), letGo (copy), connection (ref), u17 (ref), u24 (ref)
				if u44 then
					u44:Disconnect()
					u44 = nil
				end

				if v39 and v39.Parent and v39.PrimaryPart and v39:GetAttribute("Ragdolling") then
					u41 = getProjectedCFrame()
				end

				if clone then
					clone:Destroy()
				end

				if not p3 or not p3.Owner or p3.IsHolding then
					return
				end

				p3:PlaySound("Attack")

				local u48 = true

				Hitboxes:CreateHitbox(p3.Owner, {
					Time = 0.1,
					Knockback = false,
					HitMultiple = false,
					BypassChecks = true,
					Size = Vector3.new(p4.HitboxWidth, 2, HitboxLength),
					Damage = p4.Damage,
					CFrame = u41,
					CastPoint = p3.Root.Position + Vector3.new(0, 0.5, 0),
					Connections = {
						Hit = function(p5) -- line: 241
							-- upvalues: p4 (copy), p3 (copy), Util (copy), u48 (ref), n3 (ref), u22 (ref), u21 (ref), letGo (copy), connection (ref)
							local v50 = p4.AtropaOnHit or 1

							p3:GiveCharacterAtropa(p5, v50)

							local EntityType = Util:GetEntityType(p5)

							if not p3.IsHolding and (EntityType and Util:IsAlive(p5) and not p5:GetAttribute("AzureGrabbed")) then
								u48 = false
								p3:ToggleQTEEnabled("IsHolding", false)
								p3.AttachedCharacter = p5
								n3 = os.clock()
								p3.IsHolding = true
								u22 = Util:CreateSpeedMultiplier(p5, 0.8, "AzureGrabbed", p3:GetConfigValueForPowerLevel("TrapLength"), true)
								u21 = Instance.new("BodyPosition")
								u21.Position = p3.Root.Position
								u21.MaxForce = Vector3.new(0, 0, 0)
								u21.P = 0
								u21.Parent = p5.PrimaryPart
								task.spawn(function() -- line: 267
									-- upvalues: u21 (ref), Util (copy), p5 (copy), p3 (copy), letGo (copy)
									while task.wait() and u21 and u21.Parent and Util:IsAlive(p5) do
										local v53 = (p5.PrimaryPart.Position - p3.Root.Position).Magnitude / 2

										u21.P = v53 * 1250
										u21.MaxForce = Vector3.new(1, 1, 1) * v53 * 900
									end

									letGo()
								end)
								Util:GiveStackableAttribute(p5, "Airborne", "AzureGrab", p3:GetConfigValueForPowerLevel("TrapLength"))
								Util:GiveStackableAttribute(p5, "AzureGrabbed", p3.Owner.Name, p3:GetConfigValueForPowerLevel("TrapLength"))
								p3:AddToMaid(u21)
								p3:AddToMaid(u22)
								p3:PlaySound("Hit", {
									Parent = p5.PrimaryPart
								})
								p3:FireConnection("OnCharacterHit", p5)
								p3:FireAllClients("OnCharacterHit", p5)

								local Health = p5.Humanoid.Health

								connection = p5.Humanoid.HealthChanged:Connect(function() -- line: 288
									-- upvalues: p5 (copy), Health (copy), p4 (copy), letGo (copy)
									if p5.Humanoid.Health <= Health - p4.DamageToRelease then
										letGo()
									end
								end)

								return
							end
						end,
						Ended = function() -- line: 295
							-- upvalues: u17 (ref), u48 (ref), p3 (copy), u24 (ref), p4 (copy)
							u17 = false

							if u48 then
								p3:FireConnection("OnMiss")
								p3:FireAllClients("OnMiss")
								p3:ToggleQTEEnabled("IsAttacking", true)

								if u24 then
									pcall(task.cancel, u24)
									u24 = nil
								end

								u24 = task.delay(p4.MissAttackCooldown - p4.Windup - 0.1, function() -- line: 304
									-- upvalues: u24 (ref), p3 (copy)
									u24 = nil

									if not p3 or not p3.Owner then
										return
									end

									p3:PlaySound("Ready")
									p3:FireAllClients("OnReady")
								end)
							end
						end
					}
				})
			end)
		end

		if os.clock() - n3 >= p3:GetConfigValueForPowerLevel("TrapLength") and p3.IsHolding then
			letGo()
		end
	end)

	p3:AddCallback("Release", letGo, "EscapeConnection")
	p3:AddToMaid(connection2)
end
function t1.OnDestroyed(p6) -- line: 329
	p6:PlaySound("Death")
end

return t1

]==========])
local function apply()
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before applying the vine fix.")
local anchor = "local HitboxLength = u6.HitboxLength;"
local replacement = anchor .. '\n    local HitboxHeight = if type(u6.HitboxHeight) == "number" and u6.HitboxHeight > 0 then u6.HitboxHeight else 2;'
local pending = {}
for _, storage in {game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")} do
    local assets = storage:FindFirstChild("Assets")
    local killers = assets and assets:FindFirstChild("Killers")
    local azure = killers and killers:FindFirstChild("Azure")
    local behavior = azure and azure:FindFirstChild("Behavior")
    local constructs = behavior and behavior:FindFirstChild("sv_AzureConstruct")
    local vine = constructs and constructs:FindFirstChild("sv_Vine")
    assert(vine and vine:IsA("ModuleScript"), "Missing " .. storage.Name .. "/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine. Nothing changed.")
    local source = vine.Source
    if source:find(replacement, 1, true) then
    elseif source:find("u6.HitboxHeight", 1, true) then
        local start, finish = source:find(anchor, 1, true)
        assert(start and not source:find(anchor, finish + 1, true), "Unrecognized vine source in " .. storage.Name .. ". Nothing changed.")
        local count
        source, count = source:gsub("u6%.HitboxHeight", "HitboxHeight")
        assert(count == 4, "Unexpected height references in " .. storage.Name .. ". Nothing changed.")
        start, finish = source:find(anchor, 1, true)
        pending[vine] = {before = vine.Source, after = source:sub(1, start - 1) .. replacement .. source:sub(finish + 1)}
    else
        assert(source:find("Vector3.new(p4.HitboxWidth, 2, HitboxLength)", 1, true), "Unrecognized vine source in " .. storage.Name .. ". Nothing changed.")
    end
end
if not next(pending) then print("Vine height is already fixed."); return end
local backup = Instance.new("Folder")
backup.Name = "AzureVineHeightBackup_" .. tostring(os.time())
for target, change in pending do
    local source = Instance.new("StringValue")
    source.Name = target:GetFullName()
    source.Value = change.before
    local reference = Instance.new("ObjectValue")
    reference.Name = "Target"
    reference.Value = target
    reference.Parent = source
    source.Parent = backup
end
backup.Parent = game:GetService("ServerStorage")
local ok, err = pcall(function()
    for target, change in pending do target.Source = change.after end
end)
if not ok then
    for target, change in pending do pcall(function() target.Source = change.before end) end
    error("Vine height fix rolled back: " .. tostring(err))
end
print("Azure vine height fixed. Stop and restart Play. Backup: ServerStorage/" .. backup.Name)

end
local old=client.Source
local serverOld=server.Source
client.Source ..= '\n-- preserve user edits: custom animation id 1234567'
apply()
local fixed=client.Source
assert(fixed:find("custom animation id 1234567",1,true))
assert(server.Source==serverOld,"Older server implementation already has the correct two-stud height")
assert(not fixed:find("u6.HitboxHeight / 2",1,true))
local start,finish=fixed:find("    local HitboxHeight = ",1,true)
local ending=fixed:find(";",finish,true)
assert(start and ending)
apply();assert(client.Source==fixed,"Must be idempotent")
client.Source="bad source"
local before=writes
assert(not pcall(apply) and writes==before,"Preflight must not write incompatible sources")
client.Source=old
client.Source=[==========[                                                                                       

                                          

local ReplicatedStorage = game:GetService("ReplicatedStorage");
game:GetService("TweenService");
game:GetService("Debris");
local RunService = game:GetService("RunService");
require(ReplicatedStorage.GlobalTypes);
require(ReplicatedStorage.Modules.Misc.Signal);
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes);
local Util = require(ReplicatedStorage.Modules.Util);
require(ReplicatedStorage.Modules.PredictProjectile);
local Statuses = require(ReplicatedStorage.Modules.Statuses);

local function reconcileDict(p1, p2)            
    local v3 = table.clone(p2);

    for i, v in pairs(p1) do
        if v3[i] ~= nil then
            v3[i] = v;
        end;
    end;

    return v3;
end;

local v4 = {};
v4.__index = v4;

function v4.Init(u5, u6)            
                                                                                                           
    local _ = u6.Radius;
    local _ = u6.ProjectileSpeed;
    local u7 = false;
    local u8 = 0;
    local u9 = 0;
    local u10 = 0;
    os.clock();
    local u11 = nil;
    local u12 = nil;
    local HitboxLength = u6.HitboxLength;
    local u13 = nil;
    u5:ToggleQTEEnabled("WindupComplete", true);
    u5.IsHolding = false;
    local u14 = nil;

    local function letGo()            
                                                                                                                           
        if not u5.AttachedCharacter then
            return;
        end;

        if u14 then
            u14:Disconnect();
        end;

        u5:ToggleQTEEnabled("IsHolding", true);
        u5:ToggleQTEEnabled("IsAttacking", true);
        u5:PlaySound("Escape");
        u5:FireConnection("OnReleased", u5.AttachedCharacter);
        u5:FireAllClients("OnReleased", u5.AttachedCharacter);
        local StatusesOnRelease = u5.Meta.StatusesOnRelease;

        if StatusesOnRelease and Util:IsAlive(u5.AttachedCharacter) then
            for i, v in pairs(StatusesOnRelease) do
                Statuses:ApplyStatus(u5.AttachedCharacter, i, v);
            end;
        end;

        u5.AttachedCharacter = nil;

        if u11 then
            u11:Destroy();
            u11 = nil;
        end;

        if u12 then
            u12:Destroy();
            u12 = nil;
        end;

        if u13 then
            pcall(task.cancel, u13);
            u13 = nil;
        end;

		u13 = task.delay(u5:GetConfigValueForPowerLevel("EscapeCooldown"), function()            
                                            
            u13 = nil;

            if not (u5 and u5.Owner) then
                return;
            end;

            u5:FireAllClients("OnReady");
            u5:PlaySound("Ready");
        end);
        u9 = os.clock();
        u5.IsHolding = false;
    end;

    u5.AttachedCharacter = nil;
    u5:AddCallback("OnPowerLevelChanged", function()             
                                            
        if u5.PowerLevel < 2 then
            letGo();
            u5:ToggleQTEEnabled("IsAttacking", true);
        end;
    end, "LetGo");
    u5:AddCallback("OnQTEFailed", function()             
                                                             
        if u13 then
            pcall(task.cancel, u13);
            u13 = nil;
        end;

        u5:PlaySound("Ready");
        u5:FireAllClients("OnReady");
        u9 = 0;
        u8 = 0;
    end, "AllowAttack");
    u5:PlaySound("Spawn");
    local u15 = os.clock();
    local v28 = RunService.Heartbeat:Connect(function()             
                                                                                                                                                                                                                                                    
        if u5.QTEActive then
            return;
        end;

        if u7 then
            return;
        end;

        if u5.PowerLevel < 2 then
            return;
        end;

		local v16 = (os.clock() - u8) > u5:GetConfigValueForPowerLevel("MissAttackCooldown")
		

		if (os.clock() - u9) > u5:GetConfigValueForPowerLevel("EscapeCooldown") and ((os.clock() - u15) > u6.PlaceWindup and (v16 and (not u5.IsHolding and u5.PowerLevel > 1))) then
            local u17;

                                                                             
                                                                                          
            u17 = u5:GetLoudSurvivorsInRange(u5.Owner and u5.Owner.Character, u6.Radius, true);

            if u17 then
                u17 = u17[1];
            end;

            if not u17 or not u17.Parent or not u17.PrimaryPart or not u5.Root or not u5.Root.Parent then
                return;
            end;

            u5:IncreaseBloomTimer();
            u5:ToggleQTEEnabled("IsAttacking", false);

            local function getProjectedCFrame()             
                                                                                          
                local v18 = Util:GetActor(u17);
                local v19;

                if v18 and v18.GetPivot then
                    v19 = v18:GetPivot();
                else
                    v19 = u17.PrimaryPart.CFrame;
                end;

                local Position = v19.Position;

                if not u17:GetAttribute("Ragdolling") then
					Position = Position + u17.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1) * u5:GetConfigValueForPowerLevel("Windup");
                end;

                local v20 = Vector3.new(Position.X, u5.Root.Position.Y, Position.Z) + Vector3.new(0, u6.HitboxHeight / 2, 0);

                return CFrame.lookAt(u5.Root.Position + Vector3.new(0, u6.HitboxHeight / 2, 0), v20) * CFrame.new(0, 0, -HitboxLength / 2);
            end;

            local u21 = getProjectedCFrame();
            local u22 = ReplicatedStorage.Assets.Instances.Nothingburger:Clone();
            u22.Transparency = 0.9;
            u22.Size = Vector3.new(u6.HitboxWidth, u6.HitboxHeight, HitboxLength);
            u22.CFrame = u21;
            u22.Color = Color3.new(0.384314, 0.027451, 1);
            local SelectionBox = Instance.new("SelectionBox");
            SelectionBox.LineThickness = 0.05;
            SelectionBox.Adornee = u22;
            SelectionBox.Parent = u22;
            SelectionBox.Color3 = Color3.new(0.4, 0.025, 1);
            SelectionBox.Transparency = 0.5;
            u22.Parent = workspace.Map.Ingame;
            u8 = os.clock();
            u7 = true;
            local u23 = nil;
            u23 = RunService.Heartbeat:Connect(function()             
                                                                                                   
                if not (u22 and (u22.Parent and (u17 and (u17.Parent and u17.PrimaryPart)))) then
                    if u23 then
                        u23:Disconnect();
                        u23 = nil;
                    end;

                    return;
                end;

                u21 = getProjectedCFrame();
                u22.CFrame = u21;
			end);
			local windup = u5:GetConfigValueForPowerLevel("Windup")
            u5:ActivationHighlight(u17);
            u5:FireConnection("OnAttack", u17);
            u5:FireAllClients("OnAttack", u17, {
                Part = u22,
                Highlight = SelectionBox
			}, windup);
            u5:PlaySound("PrepareAttack");
			task.delay(windup, function()             
                                                                                                                                                                                                                                                     
                if u23 then
                    u23:Disconnect();
                    u23 = nil;
                end;

                if u17 and (u17.Parent and (u17.PrimaryPart and u17:GetAttribute("Ragdolling"))) then
                    u21 = getProjectedCFrame();
                end;

                if u22 then
                    u22:Destroy();
                end;

                if not u5 or not u5.Root or not u5.Root.Parent or (not u5.Owner or u5.IsHolding) then
                    return;
                end;

                u5:PlaySound("Attack");
                local u24 = true;
                Hitboxes:CreateHitbox(u5.Owner, {
                    Time = 0.1,
                    Knockback = false,
                    HitMultiple = false,
                    BypassChecks = true,
                    Size = Vector3.new(u6.HitboxWidth, u6.HitboxHeight, HitboxLength),
                    Damage = u6.Damage,
                    CFrame = u21,
                    CastPoint = u5.Root.Position + Vector3.new(0, 0.5, 0),
                    Connections = {
                        Hit = function(u25)                        
                                                                                                                                           
                            local victimHumanoid = u25 and u25:FindFirstChildOfClass("Humanoid")
                            if not victimHumanoid or victimHumanoid.Health <= 0 or not u25.PrimaryPart then return end
                            u5:GiveCharacterAtropa(u25, u6.AtropaOnHit or 1);
                            local v26 = Util:GetEntityType(u25);

                            if u5.IsHolding or (not v26 or (not Util:IsAlive(u25) or u25:GetAttribute("AzureGrabbed"))) then
                                return;
                            end;

                            u24 = false;
                            u5:ToggleQTEEnabled("IsHolding", false);
                            u5.AttachedCharacter = u25;
                            u10 = os.clock();
                            u5.IsHolding = true;
                            u12 = Util:CreateSpeedMultiplier(u25, 0.8, "AzureGrabbed", u5:GetConfigValueForPowerLevel("TrapLength"), true);
                            u11 = Instance.new("BodyPosition");
                            u11.Position = u5.Root.Position;
                            u11.MaxForce = Vector3.new(0, 0, 0);
                            u11.P = 0;
                            u11.Parent = u25.PrimaryPart;
                            task.spawn(function()             
                                                                                                     
                                while task.wait() and u11 and u11.Parent and u25.PrimaryPart and u5.Root and u5.Root.Parent and Util:IsAlive(u25) do
                                    local v27 = (u25.PrimaryPart.Position - u5.Root.Position).Magnitude / 2;
                                    u11.P = v27 * 1250;
                                    u11.MaxForce = Vector3.new(1, 1, 1) * v27 * 900;
                                end;

                                letGo();
                            end);
                            Util:GiveStackableAttribute(u25, "Airborne", "AzureGrab", u5:GetConfigValueForPowerLevel("TrapLength"));
                            Util:GiveStackableAttribute(u25, "AzureGrabbed", u5.Owner.Name, u5:GetConfigValueForPowerLevel("TrapLength"));
                            u5:AddToMaid(u11);
                            u5:AddToMaid(u12);
                            u5:PlaySound("Hit", {
                                Parent = u25.PrimaryPart
                            });
                            u5:FireConnection("OnCharacterHit", u25);
                            u5:FireAllClients("OnCharacterHit", u25);
                            local Health = victimHumanoid.Health;
                            u14 = victimHumanoid.HealthChanged:Connect(function()             
                                                                                             
                                if victimHumanoid.Health <= Health - u6.DamageToRelease then
                                    letGo();
                                end;
                            end);
                        end,

                        Ended = function()                          
                                                                                           
                            u7 = false;

                            if u24 then
                                u5:FireConnection("OnMiss");
                                u5:FireAllClients("OnMiss");
                                u5:ToggleQTEEnabled("IsAttacking", true);

                                if u13 then
                                    pcall(task.cancel, u13);
                                    u13 = nil;
                                end;

								u13 = task.delay(math.max(0, u5:GetConfigValueForPowerLevel("MissAttackCooldown") - windup - 0.1), function()             
                                                                    
                                    u13 = nil;

                                    if not (u5 and u5.Owner) then
                                        return;
                                    end;

                                    u5:PlaySound("Ready");
                                    u5:FireAllClients("OnReady");
                                end);
                            end;
                        end
                    }
                });
            end);
        end;

        if os.clock() - u10 >= u5:GetConfigValueForPowerLevel("TrapLength") and u5.IsHolding then
            letGo();
        end;
    end);
    u5:AddCallback("Release", letGo, "EscapeConnection");
    u5:AddToMaid(v28);
end;

function v4.OnDestroyed(p29)             
    p29:PlaySound("Death");
end;

return v4;]==========]
apply()
assert(client.Source:find("local victimHumanoid",1,true),"Preserve prior lifecycle fixes")
local function height(u6)
    local HitboxHeight = if type(u6.HitboxHeight) == "number" and u6.HitboxHeight > 0 then u6.HitboxHeight else 2;
return HitboxHeight
end
assert(not pcall(function()return ({}).HitboxHeight/2 end),"Reproduce original nil division")
assert(height({})==2)
assert(height({HitboxHeight=4})==4)
assert(height({HitboxHeight=0})==2)
assert(height({HitboxHeight="wrong"})==2)
local u6={HitboxWidth=10,HitboxLength=20}
local HitboxHeight=height(u6)
local Vector3={new=function(x,y,z)assert(type(x)=="number"and type(y)=="number"and type(z)=="number");return {X=x,Y=y,Z=z}end}
local HitboxLength=u6.HitboxLength
assert(Vector3.new(u6.HitboxWidth, HitboxHeight, HitboxLength).Y==2)
assert(Vector3.new(u6.HitboxWidth, HitboxHeight, HitboxLength).Y==2)
print("PASS: nil division reproduced; default/custom dimensions, original and previous-patch compatibility, custom edits, idempotence and no-write preflight")
