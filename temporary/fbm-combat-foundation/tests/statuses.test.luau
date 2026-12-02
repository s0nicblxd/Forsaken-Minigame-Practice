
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

function Methods:IsDescendantOf(root)local p=self.Parent;while p do if p==root then return true end;p=p.Parent end;return false end
local service=game.GetService
local rs={IsServer=function()return true end,IsClient=function()return false end,Heartbeat=heartbeat}
function game:GetService(name)if name=="RunService"then return rs end;return service(self,name)end
local function prepare(p,role)
 p.CharacterRemoving=signal();p.Character.Destroying=signal();p.Character.Humanoid.PlatformStand=false;p.Character.Parent=put("Workspace/Players/"..role)
 return p.Character
end
local owner=prepare(player,"Killers")
local victimPlayer=child(players,"Victim","Player");victimPlayer.Character=rig("Victim",workspace.Players.Survivors)
local victim=prepare(victimPlayer,"Survivors")
workspace.Players.Survivors.ChildAdded=signal();workspace.Players.Killers.ChildAdded=signal()
local actor={Rig=owner,Player=player,Cache={PursuitCutscene={Stop=function(self)self.Stopped=true end}},State={},AbilitiesDisabled=true}
local actorMap={[owner]=actor}
local Util={GetActor=function(_,rig)return actorMap[rig]end}
modules[put("ReplicatedStorage/Modules/Util","ModuleScript")]=Util

game["Run Service"]=rs
game.Debris={AddItem=function()end}
local function deep(value)if type(value)~="table"then return value end;local result={};for k,v in value do result[k]=deep(v)end;return result end
function Util:CopyTable(value)return deep(value)end
function Util.OnCharacterAdded(callback)end
local Network={FireClientConnection=function()end}
modules[game.ReplicatedStorage.Modules.Network]=Network
modules[game.ReplicatedStorage.Modules.Sounds]={Play=function()end,PlayVoiceline=function()end}
modules[put("ReplicatedStorage/Modules/Misc/Signal","ModuleScript")]={new=signal}
actor.Config={};actor.Behavior={};Actors.CurrentActors[player]=actor
local definitions=put("ReplicatedStorage/Modules/StatusEffects")
local effect=child(definitions,"TestStatus","ModuleScript")
local applied,removed=0,0
modules[effect]={Data={Duration=2,MaxLevel=5},Applied=function()applied+=1 end,Removed=function()removed+=1 end}
local Statuses=(function()
local t1 = {
	CurrentStatuses = {},
	StatusCounts = {}
}
local ReplicatedStorage = game:GetService("ReplicatedStorage")

game:GetService("CollectionService")

local RunService = game:GetService("RunService")
local Network = require(game.ReplicatedStorage.Modules.Network)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Util = require(game.ReplicatedStorage.Modules.Util)
local Signal = require(game.ReplicatedStorage.Modules.Misc.Signal)
local StatusEffects = game.ReplicatedStorage.Modules.StatusEffects

local function statusClient(target, ...)
	if typeof(target) == "Instance" and target:IsA("Player") then
		Network:FireClientConnection(target, ...)
	end
end

function t1.ApplyStatus(_: {[any]: any}, p1, s1: string, t3: {[any]: any}) -- line: 18
	-- upvalues: RunService (copy), t1 (copy), StatusEffects (copy), Util (copy), ReplicatedStorage (copy), Sounds (copy), Network (copy)
	assert(RunService:IsServer(), "Can only apply statuses on server.")

	if typeof(p1) ~= "Instance" then return end
	t3 = t3 or {}
	local v13 = p1:IsA("Model") and (game.Players:GetPlayerFromCharacter(p1) or p1) or p1
	local v14 = v13:IsA("Model") and v13 or v13:IsA("Player") and v13.Character
    local statusHumanoid = v14 and v14:FindFirstChildOfClass("Humanoid")
    if not v14 or not v14.Parent or v14:HasTag("Ghost") or not statusHumanoid or statusHumanoid.Health <= 0 then return end

	t1.CurrentStatuses[v13] = t1.CurrentStatuses[v13] or {}

	local v15 = StatusEffects:FindFirstChild(tostring(s1), true)
	local v16 = v15 and require(v15)
	local v17 = t1.CurrentStatuses[v13][s1] ~= nil
	local v18 = t1.CurrentStatuses[v13][s1] or v16 and Util:CopyTable(v16)

	if v18 and v14 then
		local v19 = require(ReplicatedStorage.Modules.Actors).CurrentActors[v13]
        local incomingDurationScale=1
        if v19 and v19.Behavior and v19.Behavior.GetIncomingStatusDurationMultiplier then
            incomingDurationScale=v19.Behavior:GetIncomingStatusDurationMultiplier(v19,s1,v16 and v16.Data) or 1
            if incomingDurationScale~=1 or v18.JDIncomingScaled then
                t3=Util:CopyTable(t3 or {})
                t3.Duration=(tonumber(t3.Duration) or tonumber(v16 and v16.Data and v16.Data.Duration) or 10)*incomingDurationScale
            end
        end
		local v20 = v19 and v19.Config.StatusData

		if v20 and v20.ExcludeApplying and table.find(v20.ExcludeApplying, s1) then
			return
		end

		if v19 and v19.Behavior and v19.Behavior[`On{ s1 }Absolute`] then
			v19.Behavior[`On{ s1 }Absolute`](v19.Behavior, v19)
		end

		if v18.Level and t3 and t3.Level and t3.Level < v18.Level and not t3.Stackable then
			return
		end

		if v14:GetAttribute(`{ s1 }Disabled`) then
			return
		end

		for k, v in pairs(t3 or {}) do
			v18.Data[k] = v
		end

		if v19 then
			Sounds:PlayVoiceline(v19, `{ s1 }Status`, {
				Priority = 5
			})
		end


		if v17 then
			if v18.Data.TimeStackable == false then
				return
			end

			if t3.TimeStackable == false then
				return
			end

			v18.TimePast = 0
            if incomingDurationScale~=1 or v18.JDIncomingScaled then v18.TimeRequired=tonumber(v18.Data.Duration) or v18.TimeRequired end
            v18.JDIncomingScaled=incomingDurationScale~=1 or nil

			if v18.Data.Stackable then
				v18.Level = math.clamp(v18.Level + (t3 and t3.Level or 1), 1, v18.Data.MaxLevel or 99)
			elseif v18.Data.Level and v18.Data.Level > v18.Level then
				v18.Level = v18.Data.Level
			end

			if v18.Applied then
				v18:Applied()
			end

			statusClient(v13, "StatusUpdated", "REMOTE_EVENT", s1, {
				TimePast = 0,
				Level = v18.Level,
				Duration = v18.Data.Duration or v18.TimeRequired
			})

			if v19 and v19.Behavior and v19.Behavior[`On{ s1 }`] then
				v19.Behavior[`On{ s1 }`](v19.Behavior, v19)
			end

			return v18
		end

		v18.Player = v13
		v18.Character = v14
		v18.Level = v18.Data.Level or 1
		v18.AppliedFrom = t3.AppliedFrom or "None"
		v18.TimeRequired = tonumber(v18.Data.Duration) or 10
        v18.JDIncomingScaled=incomingDurationScale~=1 or nil
		v18.TimePast = 0

		local function __updateStatusData(t4: {[any]: any}) -- line: 128
			-- upvalues: v18 (copy), v19 (copy)
			if not t4 then
				return
			end

			if (t4.ExcludeIfAppliedFrom or "") == v18.AppliedFrom then
				return
			end

			local v62 = t4.TotalTimeMult or 0

			if v62 > 0 and v19 and v19.Hunting then
				v62 = if not v19.Hunting then v62 else 0.5
			end

			if v62 > 0 then
				local v63 = v18

				v63.TimeRequired = v63.TimeRequired * v62

				local Data = v18.Data

				Data.Duration = Data.Duration * v62
			end
		end

		if v20 and (v20.ExcludeIfAppliedFrom or "") ~= v18.AppliedFrom then
			local v27 = v20.TotalTimeMult or 0

			if v27 > 0 and v19 and v19.Hunting then
				v27 = if not v19.Hunting then v27 else 0.5
			end

			if v27 > 0 then
				v18.TimeRequired = v18.TimeRequired * v27

				local Data = v18.Data

				Data.Duration = Data.Duration * v27
			end
		end

		local PrimaryPart = v14.PrimaryPart

		if PrimaryPart and PrimaryPart.Parent then
			local v30 = Sounds:Play(v18.Data.SFX, {
				Looped = true,
				RollOffMinDistance = 16,
				RollOffMaxDistance = 48,
				Parent = PrimaryPart
			})

			if v30 then
				v30.Name = `{ s1 }StatusSFX`
				game.Debris:AddItem(v30, 30)
			end
		end

		t1.CurrentStatuses[v13][s1] = v18
		t1.StatusCounts[v13] = (t1.StatusCounts[v13] or 0) + 1
		if v18.Applied then v18:Applied() end
		if not t1.CurrentStatuses[v13] or t1.CurrentStatuses[v13][s1] ~= v18 then return end
		statusClient(v13, "StatusApplied", "REMOTE_EVENT", s1, v18, v18.Data)

		if v19 and v19.Behavior and v19.Behavior[`On{ s1 }`] then
			v19.Behavior[`On{ s1 }`](v19.Behavior, v19)
		end

		if t1:GetStatusCount(v13) >= 4 then
			require(ReplicatedStorage.Modules.AchievementUtil):IncrementAchievementProgress(v13, "LotsaStatuses")
		end

		t1.StatusApplied:Fire(v13, s1, v18, v17)

		return v18
	end
end
function t1.RemoveStatus(_, p3, p4) -- line: 186
	-- upvalues: t1 (copy), Network (copy), ReplicatedStorage (copy)
	if p3 and p3:IsA("Model") then
		p3 = game.Players:GetPlayerFromCharacter(p3) or p3
	end

	local v34 = t1.CurrentStatuses[p3] and t1.CurrentStatuses[p3][p4]

	if v34 then
		t1.CurrentStatuses[p3][p4] = nil
		t1.StatusCounts[p3] = math.max((t1.StatusCounts[p3] or 1) - 1, 0)
		if v34.Removed then
			v34:Removed()
		end

		statusClient(p3, "StatusRemoved", "REMOTE_EVENT", p4)

		local v35 = p3:IsA("Player") and p3.Character or p3
		local v36 = v35 and v35:FindFirstChild(`{ p4 }StatusSFX`, true)

		if v36 then
			game.Debris:AddItem(v36, 0.25)
			game.TweenService:Create(v36, TweenInfo.new(0.25), {
				Volume = 0
			}):Play()
		end

		local v37 = require(ReplicatedStorage.Modules.Actors).CurrentActors[p3]

		if v37 and v37.Behavior and v37.Behavior[`{ p4 }Ended`] then
			v37.Behavior[`{ p4 }Ended`](v37.Behavior, v37)
		end

	end

	if t1.CurrentStatuses[p3] and next(t1.CurrentStatuses[p3]) == nil then
		table.clear(t1.CurrentStatuses[p3])
		t1.CurrentStatuses[p3] = nil
		t1.StatusCounts[p3] = nil
	end
end
function t1.RemoveStatuses(_, p6, _) -- line: 230
	-- upvalues: t1 (copy)
	if p6 and p6:IsA("Model") then
		p6 = game.Players:GetPlayerFromCharacter(p6) or p6
	end

	for k, _ in pairs(t1.CurrentStatuses[p6] or {}) do
		t1:RemoveStatus(p6, k)
	end

	t1.CurrentStatuses[p6] = nil
	t1.StatusCounts[p6] = nil
end
function t1.GetStatusCount(_, p9) -- line: 246
	-- upvalues: t1 (copy)
	return t1.StatusCounts[p9] or -1
end
function t1.PlayerHasStatus(_, p11, p12) -- line: 250
	-- upvalues: t1 (copy)
	if typeof(p11) ~= "Instance" then return nil end
	local v48 = p11:IsA("Model") and (game.Players:GetPlayerFromCharacter(p11) or p11) or p11

	return t1.CurrentStatuses[v48] and t1.CurrentStatuses[v48][p12]
end
function t1.Start(_) -- line: 255
	-- upvalues: RunService (copy), Util (copy), t1 (copy), StatusEffects (copy), Network (copy)
	if RunService:IsServer() then
		Util.OnCharacterAdded(function(_, p15) -- line: 259
			-- upvalues: t1 (copy)
			t1:RemoveStatuses(p15)
		end)
		game.Players.PlayerRemoving:Connect(function(player) -- line: 264
			-- upvalues: t1 (copy)
			t1:RemoveStatuses(player)
		end)
		RunService.Heartbeat:Connect(function(dt: number) -- line: 268
			-- upvalues: t1 (copy)
			for v69, v70 in t1.CurrentStatuses do
				for v71, v72 in v70 do
					v72.TimePast = v72.TimePast + dt

                    local character = v72.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if not v69.Parent or not character or not character.Parent or character:HasTag("Ghost") or not humanoid or humanoid.Health <= 0 or (v69:IsA("Player") and v69.Character ~= character) or v72.TimePast >= v72.TimeRequired then
						t1:RemoveStatus(v69, v71)
					elseif v72.Heartbeat then
						v72:Heartbeat(dt)
					end
				end
			end
		end)
	elseif RunService:IsClient() then
		local LocalPlayer = game.Players.LocalPlayer
		local clone = script.StatusContainer:Clone()

		clone.Parent = LocalPlayer.PlayerGui.MainUI
		t1.CurrentStatuses[LocalPlayer] = {}

		local v52 = t1.CurrentStatuses[LocalPlayer]

		local function onStatusApplied(s2: string, t5: {[any]: any}, t6: {[any]: any}) -- line: 298
			-- upvalues: v52 (copy), LocalPlayer (copy), StatusEffects (copy), Util (copy), clone (copy), t1 (copy)
			local Level = t5.Level
			local Duration = t6.Duration
			local Icon = t6.Icon
			local Hidden = t6.Hidden

			if v52[s2] then
				local v80 = v52[s2]

				v80.TimePast = 0
				v80.TimeRequired = Duration
				v80.Level = Level
				v80.CurrentTimeDisplay = 123456789

				if v80.Info.Applied then
					v80.Info:Applied()
				end
			else
				local t7 = {
					TimePast = 0,
					TimeRequired = Duration,
					Level = Level,
					Player = LocalPlayer,
					Character = LocalPlayer.Character,
					Data = t6
				}
				local s2_2 = StatusEffects:FindFirstChild(s2, true)
				local v83 = Util:CopyTable(require(s2_2))

				v83.__index = v83
				t7.Info = setmetatable(t7, v83)

				if t7.Info.Applied then
					t7.Info:Applied()
				end

				t7.UI = script.StatusDisplay:Clone()
				t7.UI.Name = s2
				t7.UI.Timer.Text = Util:FormatTime(math.round(t7.TimeRequired - t7.TimePast), "Clock")
				t7.UI.Title.Text = `{ s2 } { Util:IntToRoman(t7.Level) }`
				t7.UI.IconHolder.Icon.Image = Icon or ""
				t7.UI.Visible = not Hidden
				t7.UI.Parent = clone
				v52[s2] = t7
			end

			t1.StatusApplied:FireDeferred(LocalPlayer, s2, t6, false)
		end
		local function onStatusUpdated(s3: string, t8: {[any]: any}) -- line: 345
			-- upvalues: v52 (copy), Util (copy), t1 (copy), LocalPlayer (copy)
			local v86 = v52[s3]

			if not v86 or not v86.UI then
				return
			end

			v86.TimePast = t8.TimePast or 0
			v86.TimeRequired = t8.Duration or v86.TimeRequired
			v86.Level = t8.Level or v86.Level
			v86.CurrentTimeDisplay = 123456789
			v86.UI.Timer.Text = Util:FormatTime(v86.CurrentTimeDisplay, "Clock")
			v86.UI.Title.Text = `{ s3 } { Util:IntToRoman(v86.Level) }`

			if v86.Info.Applied then
				v86.Info:Applied()
			end

			t1.StatusApplied:FireDeferred(LocalPlayer, s3, t8, true)
		end
		local function onStatusRemoved(s4: string) -- line: 368
			-- upvalues: v52 (copy)
			local v88 = v52[s4]

			if v88 then
				if v88.Info.Removed then
					v88.Info:Removed()
				end

				v88.UI:Destroy()
				v52[s4] = nil
			end
		end
		local function update(n1: number) -- line: 378
			-- upvalues: v52 (copy), Util (copy)
			for k, v in pairs(v52) do
				v.TimePast = v.TimePast + n1

				if v.Info.Heartbeat then
					v.Info:Heartbeat(n1)
				end

				local v92 = math.ceil(v.TimeRequired - v.TimePast)

				if v92 ~= v.CurrentTimeDisplay then
					v.CurrentTimeDisplay = v92
					task.defer(function() -- line: 388
						-- upvalues: v (copy), Util (copy), k (copy)
						if not v.UI or not v.UI.Parent then
							return
						end

						v.UI.Timer.Text = Util:FormatTime(v.CurrentTimeDisplay, "Clock")
						v.UI.Title.Text = `{ k } { Util:IntToRoman(v.Level) }`
					end)
				end

				if v.TimePast >= v.TimeRequired then
					if v.Info.Removed then
						v.Info:Removed()
					end

					if v.UI and v.UI.Parent then
						v.UI:Destroy()
					end

					v52[k] = nil
				end
			end
		end
		local function reset() -- line: 410
			-- upvalues: v52 (copy)
			for k, _ in pairs(v52) do
				local v95 = v52[k]

				if v95 then
					if v95.Info.Removed then
						v95.Info:Removed()
					end

					v95.UI:Destroy()
					v52[k] = nil
				end
			end
		end

		Network:SetConnection("StatusApplied", "REMOTE_EVENT", onStatusApplied)
		Network:SetConnection("StatusUpdated", "REMOTE_EVENT", onStatusUpdated)
		Network:SetConnection("StatusRemoved", "REMOTE_EVENT", onStatusRemoved)
		RunService.Heartbeat:Connect(update)
		LocalPlayer.CharacterAdded:Connect(reset)
	end

	for _, descendant in ipairs(StatusEffects:GetDescendants()) do
		if descendant:IsA("ModuleScript") and not descendant:HasTag("CannotInit") then
			local lib = require(descendant)

			if lib.Init then
				lib:Init()
			end
		end
	end
end

t1.StatusApplied = Signal.new()

return t1


end)()
Statuses.Start()
assert(Statuses:ApplyStatus(owner,"TestStatus",{Duration=2}))
assert(Statuses:ApplyStatus(victimPlayer,"TestStatus",{Duration=2}))
assert(applied==2 and Statuses:PlayerHasStatus(player,"TestStatus")and Statuses:PlayerHasStatus(victim,"TestStatus"))
Statuses:RemoveStatus(owner,"TestStatus");assert(removed==1)
victim:AddTag("Ghost");heartbeat:Fire(.1);assert(not Statuses:PlayerHasStatus(victim,"TestStatus"))
assert(not Statuses:ApplyStatus(victim,"TestStatus",{}));victim:RemoveTag("Ghost")
assert(Statuses:ApplyStatus(victim,"TestStatus",{Duration=.1}));heartbeat:Fire(.2);assert(not Statuses:PlayerHasStatus(victim,"TestStatus"))
owner.Humanoid.Health=0;assert(not Statuses:ApplyStatus(owner,"TestStatus",{}))
print("PASS shared statuses: player/model subjects on both roles, removal, ghost rejection/cleanup, expiry, dead rejection")
