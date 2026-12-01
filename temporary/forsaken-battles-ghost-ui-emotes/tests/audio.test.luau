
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
function Methods:GetPropertyChangedSignal(key)
 self._propertySignals=self._propertySignals or {}
 if not self._propertySignals[key]then self._propertySignals[key]=signal()end
 return self._propertySignals[key]
end
local oldNew=Instance.new
function Instance.new(class,parent)
 local object=oldNew(class,parent)
 if class=="Sound"then object.PlaybackSpeed=1;object.Volume=.5;object.Ended=signal();object.Stopped=signal()end
 return object
end
function Methods:Play()self.IsPlaying=true end
local collectionSignals={added=signal(),removed=signal()}
local service=game.GetService
function game:GetService(name)
 if name=="CollectionService"then return {GetInstanceAddedSignal=function()return collectionSignals.added end,GetInstanceRemovedSignal=function()return collectionSignals.removed end}end
 return service(self,name)
end
local function makePlayer(name,isGhost)
 local p=child(players,name,"Player")
 p.CharacterRemoving=signal()
 local data=child(p,"PlayerData");local settings=child(data,"Settings");child(settings,"EmoteSyncing","BoolValue").Value=false
 p.Character=child(workspace,name,"Model")
 p.Character.PrimaryPart=child(p.Character,"HumanoidRootPart","Part")
 local hum=child(p.Character,"Humanoid","Humanoid");hum.Jump=false
 child(hum,"Animator","Animator")
 if isGhost then p.Character:AddTag("Ghost")end
 return p
end
local ghostB=makePlayer("Ghost B",true)
local living=makePlayer("Survivor",false)
local killer=makePlayer("Killer",false)
player.Character:AddTag("Ghost")
player.CharacterRemoving=signal()
local events={}
local Network={
 SetConnection=function(_,name,kind,callback)callbacks[name]=callback end,
 FireClientConnection=function(_,recipient,name,kind,...)table.insert(events,{recipient=recipient,name=name,args={...}})end,
 FireAllClientConnection=function(_,name,kind,...)table.insert(events,{broadcast=true,name=name,args={...}})end,
}
modules[game.ReplicatedStorage.Modules.Network]=Network

local emoteGroup=child(soundService,"Emotes","SoundGroup");emoteGroup.Volume=.3
local Audio=(function()
if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local Network = require(game.ReplicatedStorage.Modules.Network)
local Audio = {}
local sounds = {}
local links = {}
local group
local function ghost(character)
    return character and character:HasTag("Ghost")
end
local function stop(character)
    local record = sounds[character]
    sounds[character] = nil
    if record then
        record.connection:Disconnect()
        record.sound:Destroy()
    end
end
local function clear()
    local characters = {}
    for character in sounds do table.insert(characters, character) end
    for _, character in characters do stop(character) end
end
function Audio.Handle(action, character, id, properties, position, started)
    if action == "Stop" then stop(character); return end
    if action ~= "Play" or not ghost(Players.LocalPlayer.Character) or not ghost(character) or not character.PrimaryPart then return end
    stop(character)
    if type(id) ~= "string" or id == "" or id == "rbxassetid://0" then return end
    local sound = Instance.new("Sound")
    sound.Name = "GhostEmoteSFX"
    sound.SoundId = id
    for _, key in {"Volume", "PlaybackSpeed", "Looped", "RollOffMode", "RollOffMaxDistance", "RollOffMinDistance", "SoundGroup"} do
        if properties and properties[key] ~= nil then sound[key] = properties[key] end
    end
    sound.SoundGroup = group or sound.SoundGroup
    sound.Parent = character.PrimaryPart
    local record = {sound = sound}
    record.connection = character.AncestryChanged:Connect(function()
        if not character.Parent then stop(character) end
    end)
    sounds[character] = record
    sound.Ended:Connect(function() if sounds[character] == record then stop(character) end end)
    local elapsed = type(started) == "number" and math.max(0, workspace:GetServerTimeNow() - started) or 0
    sound.TimePosition = (position or 0) + elapsed * sound.PlaybackSpeed
    sound:Play()
end
function Audio.Start()
    Audio.Destroy()
    local service = game:GetService("SoundService")
    group = Instance.new("SoundGroup")
    group.Name = "FBGhostEmotes"
    group.Parent = service
    local source = service:FindFirstChild("Emotes") or service:FindFirstChild("Soundtrack")
    local function volume() if group then group.Volume = source and source.Volume or 1 end end
    volume()
    if source then table.insert(links, source:GetPropertyChangedSignal("Volume"):Connect(volume)) end
    Network:SetConnection("GhostEmoteAudio", "REMOTE_EVENT", Audio.Handle)
    table.insert(links, Players.LocalPlayer.CharacterAdded:Connect(clear))
    table.insert(links, game:GetService("CollectionService"):GetInstanceRemovedSignal("Ghost"):Connect(function(character)
        if character == Players.LocalPlayer.Character then clear() else stop(character) end
    end))
end
function Audio.Destroy()
    for _, connection in links do connection:Disconnect() end
    table.clear(links)
    clear()
    if group then group:Destroy(); group = nil end
end
return Audio

end)()
Audio.Start()
local source=ghostB.Character
Audio.Handle("Play",source,"rbxassetid://456",{Volume=.4,PlaybackSpeed=1,Looped=true},2,workspace:GetServerTimeNow()-1)
local sound=source.PrimaryPart:FindFirstChild("GhostEmoteSFX")
assert(sound and sound.IsPlaying and sound.Volume==.4 and math.abs(sound.TimePosition-3)<.05)
assert(sound.SoundGroup.Volume==.3)
Audio.Handle("Stop",source);assert(not source.PrimaryPart:FindFirstChild("GhostEmoteSFX"))
player.Character:RemoveTag("Ghost")
Audio.Handle("Play",source,"rbxassetid://456",{},0,0)
assert(not source.PrimaryPart:FindFirstChild("GhostEmoteSFX"),"Living listener must never create ghost emote sound")
player.Character:AddTag("Ghost")
Audio.Handle("Play",source,"rbxassetid://456",{PlaybackSpeed=1},0,workspace:GetServerTimeNow())
assert(source.PrimaryPart:FindFirstChild("GhostEmoteSFX"))
player.CharacterAdded:Fire(player.Character)
assert(not source.PrimaryPart:FindFirstChild("GhostEmoteSFX"))
Audio.Handle("Play",source,"rbxassetid://456",{PlaybackSpeed=1},0,workspace:GetServerTimeNow())
collectionSignals.removed:Fire(source)
assert(not source.PrimaryPart:FindFirstChild("GhostEmoteSFX"))
Audio.Destroy();assert(not soundService:FindFirstChild("FBGhostEmotes"))
print("PASS private audio: ghost viewer gating, spatial source, sync time, volume group, stop, respawn/tag cleanup")
