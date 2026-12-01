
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

local emotes=put("ReplicatedStorage/Assets/Emotes")
local wave=child(emotes,"Wave","ModuleScript")
local created,destroyed=0,0
modules[wave]={AssetID="rbxassetid://123",SFX="rbxassetid://456",CreatedServer=function()created+=1 end,DestroyedServer=function()destroyed+=1 end}
modules[put("ReplicatedStorage/GlobalTypes","ModuleScript")]={}
local multipliers={}
local tracks={}
local Util={CreateSpeedMultiplier=function(_,p,speed,name)local object=child(p.Character,name,"NumberValue");table.insert(multipliers,object);return object end,
 LoadAnimationFromID=function()
  local track={Stopped=signal(),Priority="",IsPlaying=false}
  function track:Play()self.IsPlaying=true end
  function track:Stop()self.IsPlaying=false;self.Stopped:Fire()end
  table.insert(tracks,track);return track
 end}
modules[put("ReplicatedStorage/Modules/Util","ModuleScript")]=Util
modules[game.ReplicatedStorage.Modules.Actors]={CurrentActors={}}
local soundCalls=0
modules[game.ReplicatedStorage.Modules.Sounds]={Play=function()soundCalls+=1;return child(workspace,"Public Emote","Sound")end}
modules[put("ReplicatedStorage/Modules/Misc/Janitor","ModuleScript")]={new=function()
 local entries={}
 return {Add=function(_,entry)table.insert(entries,entry)end,Destroy=function()for _,entry in entries do entry:Disconnect()end end}
end}
Enum.AnimationPriority={Action4="Action4"}
local GhostHandler=(function()
local module = {
	CurrentEmotes = {}
}

local Network = require(game:GetService("ReplicatedStorage").Modules.Network)
local Util = require(game.ReplicatedStorage.Modules.Util)
local Actors = require(game.ReplicatedStorage.Modules.Actors)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Types = require(game.ReplicatedStorage.GlobalTypes)
local Janitor = require(game.ReplicatedStorage.Modules.Misc.Janitor)

local Emotes = game.ReplicatedStorage.Assets:FindFirstChild('Emotes');
local EmoteSyncRadius = 10
local defaultEmote = {
	DisplayName = "Wave",
	Description = "haiii :D :D",
	Credits = "Made By: ROBLOX",
	RenderImage = "rbxassetid://132063131763271",
	Price = 50,
	AssetID = "rbxassetid://128777973",
	SFX = "rbxassetid://154865749"
}

local Players = game:GetService("Players")
local function ghost(character) return character and character:HasTag("Ghost") end
local function recipients(action, character, id, properties, position, started)
    for _, recipient in Players:GetPlayers() do
        if ghost(recipient.Character) then
            Network:FireClientConnection(recipient, "GhostEmoteAudio", "REMOTE_EVENT", action, character, id, properties, position, started)
        end
    end
end
local function replicate(started, name, data)
    if data and data.FBGhostEmote then
        for _, recipient in Players:GetPlayers() do
            if ghost(recipient.Character) then Network:FireClientConnection(recipient, "ReplicateEmoteData", "REMOTE_EVENT", started, name, data) end
        end
    else Network:FireAllClientConnection("ReplicateEmoteData", "REMOTE_EVENT", started, name, data) end
end

local function stopCharacterEmote(Player: Player, Character, ForceStop)
	if not Character then 
		return
	end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid then
		return
	end
	local Emote = module.CurrentEmotes[Character]
	if not Emote then
		return
	end
	if Emote.Config and Emote.Config.Uncancellable and (not ForceStop) then
		return
	end
	module.CurrentEmotes[Character] = nil
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	Character:SetAttribute("UsingAnimations", nil)
	if Actor then
		Actor:ChangeExpression("Happy", 0)
		Actor:DisableAbilities("Emoting", false)
	end

	if Character:FindFirstChild("SpeedMultipliers") and Character.SpeedMultipliers:FindFirstChild("Emoting") then
		Character.SpeedMultipliers.Emoting:Destroy()
	end
	if Emote.Janitor then Emote.Janitor:Destroy() end
	task.spawn(function()
		repeat task.wait() until Humanoid.Parent == nil or Humanoid.Jump == false
		if Emote.JumpPower then
			Humanoid.JumpPower = Emote.JumpPower
		end
		if Emote.JumpHeight then
			Humanoid.JumpHeight = Emote.JumpHeight
		end
	end)
	if Emote.Config and Emote.Config.AutoWalk then
		Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", false)
	end
	if Emote.Config then
		if Emote.Config.DestroyedServer and not (Emote.Data and Emote.Data.FBGhostEmote) then
			Emote.Config.DestroyedServer(Emote.Data)
		end
	end
    replicate(false, Emote.Name, Emote.Data)
    if Emote.Data and Emote.Data.FBGhostEmote then recipients("Stop", Character) end
	
	if Emote.Animation then Emote.Animation:Stop(0) end
	if Emote.Sound then Emote.Sound:Destroy() end
	
	module.CurrentEmotes[Character] = nil
end

module.StopEmote = function(Player, ForceStop) return stopCharacterEmote(Player, Player.Character, ForceStop) end

module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	if not EmoteName then
		return
	end
	local Class = Actor and Actor.Config and Actor.Config.Class or "Survivalist"
	
	local FoundEmote = Emotes:FindFirstChild(EmoteName)
	local RequiredEmote
	if Actor and Actor.Config and Actor.Config.Emotes then
		RequiredEmote = EmoteType == "Voicelines" and Actor.Config.Emotes.Voicelines and Actor.Config.Emotes.Voicelines[EmoteName] or Actor.Config.Emotes.Animations and Actor.Config.Emotes.Animations[EmoteName] or Actor.Config.Emotes[EmoteName] or game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName) and require(game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName)) or defaultEmote
	end
	
	if not RequiredEmote then
		if not FoundEmote then
			return
		end
		RequiredEmote = require(FoundEmote);
	end
	
	if not RequiredEmote then
		return
	end
	
	local Character : Model = Actor and Actor.Rig or Player.Character 
	if not Character then 
		return
	end
	
	if module.CurrentEmotes[Character] then return end
	
	local Humanoid = Character:FindFirstChildOfClass('Humanoid')
	if not Humanoid then 
		return
	end
	
	local CreatedFunction = RequiredEmote.CreatedServer
	if EmoteType == "Animations" then
		local timePositionAudio
		local timePositionAnim
		module.StopEmote(Player, true)
		task.wait()
		
		local SFX = typeof(RequiredEmote.SFX) == 'table' and (RequiredEmote.SFX[1] and RequiredEmote.SFX[math.random(1, #RequiredEmote.SFX)] or RequiredEmote.SFX[Class]) or RequiredEmote.SFX or ""
		local AnimID = typeof(RequiredEmote.AssetID) == 'table' and (RequiredEmote.AssetID[1] and RequiredEmote.AssetID[math.random(1, #RequiredEmote.AssetID)] or RequiredEmote.AssetID[Class]) or RequiredEmote.AssetID or ""
		
		local SoundProperties = {
			SoundGroup = game.SoundService.Soundtrack,
			RollOffMaxDistance = 18,
			Volume = 0.5,
			Parent = Character.PrimaryPart,
			Name = "PlayerEmoteSFX",
			RollOffMinDistance = 12
		}
		if RequiredEmote.SFXProperties then 
			for Index, Value in RequiredEmote.SFXProperties do 
				SoundProperties[Index] = Value
			end
		end
		
		local walkSpeed = Actor and Actor.Speed or 12
		local Speed = RequiredEmote.Speed and RequiredEmote.Speed/walkSpeed or 0
		
        local isGhost = ghost(Character)
        if isGhost then SoundProperties.Parent = Character.PrimaryPart end
		local emoteData = {Character = Character, Player = Player, SFXProperties = SoundProperties, FBGhostEmote = isGhost}
		if CreatedFunction and not isGhost then
			CreatedFunction(emoteData)
		end
		replicate(true, EmoteName, emoteData)
		
		local multiplier = Util:CreateSpeedMultiplier(Player, Speed, "Emoting")
		if (not Player:FindFirstChild("PlayerData")) or (Player.PlayerData:FindFirstChild("Settings") and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == true and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic)) then
			local closeCharacters = {}
			for _, p in pairs(game.Players:GetPlayers()) do local v = p.Character and p.Character:FindFirstChildOfClass('Humanoid') if not v then continue end
				if v:IsA("Humanoid") and v.Health > 0 and v.Parent:IsA("Model") and v.Parent.PrimaryPart and (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude <= EmoteSyncRadius then
					table.insert(closeCharacters, {Player = v.Parent, Distance = (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude})
				end
			end
			table.sort(closeCharacters, function(a, b)
				return a.Distance <= b.Distance
			end)
			if closeCharacters then
				for _, plr in ipairs(closeCharacters) do
					local char : Model = plr.Player
					if char == Character then
						continue
					end
					if not char then
						continue
					end
					local targetPlayer = game.Players:GetPlayerFromCharacter(char)
					if targetPlayer and targetPlayer:FindFirstChild("PlayerData") and targetPlayer.PlayerData:FindFirstChild("Settings") and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == false then
						continue
					end
					if ghost(char) ~= isGhost then continue end
					local otherEmote = module.CurrentEmotes[char]
					if otherEmote and otherEmote.Name == EmoteName then
						if otherEmote.Animation and RequiredEmote.SyncAnim then
							timePositionAnim = otherEmote.Animation.TimePosition
						end
						if otherEmote.Sound and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic) then
							timePositionAudio = otherEmote.Sound.TimePosition
						end
						break
					end
				end
			end
		end
		
		local NewSound = not isGhost and Sounds:Play(SFX, SoundProperties) or nil
		local NewAnim : AnimationTrack = Util:LoadAnimationFromID(Character:FindFirstChildOfClass("Humanoid"), AnimID)
        if not NewAnim then
            if multiplier then multiplier:Destroy() end
            replicate(false, EmoteName, emoteData)
            return
        end
		NewAnim.Priority = Enum.AnimationPriority.Action4
		NewAnim:Play(0)
		
		if timePositionAnim then
			NewAnim.TimePosition = timePositionAnim
		end
		if timePositionAudio and NewSound then
			NewSound.TimePosition = timePositionAudio
		end
		
		if Actor then
			Actor:ChangeExpression("Happy")
		end
		
		local _janitor = Janitor.new()
		local stoppedConnection
		_janitor:Add(NewAnim.Stopped:Connect(function()
			task.wait()
			if module.CurrentEmotes[Character] and module.CurrentEmotes[Character].Data == emoteData then
                stopCharacterEmote(Player, Character, true)
			end
		end))
		
		Humanoid.Parent:SetAttribute("UsingAnimations", true)
		if Actor then
			Actor:DisableAbilities("Emoting", true)
		end
		
		task.wait()
		
		local oldJumpPower = Humanoid.JumpPower
		local oldJumpHeight = Humanoid.JumpHeight
		Humanoid.JumpPower = 0
		Humanoid.JumpHeight = 0
		
		local jumpConnection
		_janitor:Add(Humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
			if true then
				module.StopEmote(Player)
			end
		end))
		
		local previousHealth = Humanoid.Health
		local healthConnection
		_janitor:Add(Humanoid.HealthChanged:Connect(function(health)
			if health < previousHealth then
				module.StopEmote(Player, true)
			else
				previousHealth = health
			end
		end))
		
		if NewSound then
			NewSound.Stopped:Connect(function()
				NewSound:Destroy()
			end)
		end

		if RequiredEmote.AutoWalk then
			Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", true)
		end

		module.CurrentEmotes[Character] = {
			Name = EmoteName,
			Config = RequiredEmote,
			Data = emoteData,
			JumpPower = oldJumpPower,
			JumpHeight = oldJumpHeight,
			Animation = NewAnim,
			Sound = NewSound,
            Janitor = _janitor,
            GhostAudio = isGhost and {id = SFX, properties = SoundProperties, position = timePositionAudio or 0, started = workspace:GetServerTimeNow()} or nil
		}
        if isGhost then
            local audio = module.CurrentEmotes[Character].GhostAudio
            recipients("Play", Character, audio.id, audio.properties, audio.position, audio.started)
        end
		
	elseif EmoteType == "Voicelines" then
        if ghost(Character) then return end
		local Voiceline = RequiredEmote.Voiceline
		require(game.ReplicatedStorage.Modules.Sounds):PlayVoiceline(Actor, Voiceline, {
			Priority = 50
		})

		if CreatedFunction then
			CreatedFunction({Character = Character})
		end
	else
		warn("[EMOTEHANDLER] "..tostring(EmoteType).." is not a valid emote type.")
	end
end

module.Start = function()
    local function bind(player)
        player.CharacterRemoving:Connect(function(character) stopCharacterEmote(player, character, true) end)
    end
    Players.PlayerAdded:Connect(bind)
    for _, player in Players:GetPlayers() do bind(player) end
    game:GetService("CollectionService"):GetInstanceAddedSignal("Ghost"):Connect(function(character)
        task.delay(.25, function()
            local player = Players:GetPlayerFromCharacter(character)
            if not player or not ghost(player.Character) then return end
            for rig, emote in module.CurrentEmotes do
                local audio = emote.GhostAudio
                if ghost(rig) and audio then
                    Network:FireClientConnection(player, "GhostEmoteAudio", "REMOTE_EVENT", "Play", rig, audio.id, audio.properties, audio.position, audio.started)
                end
            end
        end)
    end)
end

return module
end)()
local script=put("ServerScriptService/Server/Miscellaneous/Other/EmoteHandler","ModuleScript")
modules[put("ServerScriptService/Server/Miscellaneous/Other/GhostEmoteHandler","ModuleScript")]=GhostHandler
local Handler=(function()
local module = {
	CurrentEmotes = {}
}

local Network = require(game:GetService("ReplicatedStorage").Modules.Network)
local Util = require(game.ReplicatedStorage.Modules.Util)
local Actors = require(game.ReplicatedStorage.Modules.Actors)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Types = require(game.ReplicatedStorage.GlobalTypes)
local Janitor = require(game.ReplicatedStorage.Modules.Misc.Janitor)

local Emotes = game.ReplicatedStorage.Assets:FindFirstChild('Emotes');
local EmoteSyncRadius = 10
local defaultEmote = {
	DisplayName = "Wave",
	Description = "haiii :D :D",
	Credits = "Made By: ROBLOX",
	RenderImage = "rbxassetid://132063131763271",
	Price = 50,
	AssetID = "rbxassetid://128777973",
	SFX = "rbxassetid://154865749"
}

module.StopEmote = function(Player: Player, ForceStop)
    if Player.Character and Player.Character:HasTag("Ghost") then return require(script.Parent.GhostEmoteHandler).StopEmote(Player, ForceStop) end
	local Character = Player.Character 
	if not Character then 
		return
	end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid then
		return
	end
	local Emote = module.CurrentEmotes[Character]
	if not Emote then
		return
	end
	if Emote.Config and Emote.Config.Uncancellable and (not ForceStop) then
		return
	end
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	Character:SetAttribute("UsingAnimations", nil)
	if Actor then
		Actor:ChangeExpression("Happy", 0)
		Actor:DisableAbilities("Emoting", false)
	end

	if Character:FindFirstChild("SpeedMultipliers") and Character.SpeedMultipliers:FindFirstChild("Emoting") then
		Character.SpeedMultipliers.Emoting:Destroy()
	end
	if Emote.Janitor then Emote.Janitor:Destroy() end
	task.spawn(function()
		repeat task.wait() until Humanoid.Parent == nil or Humanoid.Jump == false
		if Emote.JumpPower then
			Humanoid.JumpPower = Emote.JumpPower
		end
		if Emote.JumpHeight then
			Humanoid.JumpHeight = Emote.JumpHeight
		end
	end)
	if Emote.Config and Emote.Config.AutoWalk then
		Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", false)
	end
	if Emote.Config then
		if Emote.Config.DestroyedServer then
			Emote.Config.DestroyedServer(Emote.Data)
		end
	end
	Network:FireAllClientConnection("ReplicateEmoteData", "REMOTE_EVENT", false, Emote.Name, Emote.Data)
	
	if Emote.Animation then Emote.Animation:Stop(0) end
	if Emote.Sound then Emote.Sound:Destroy() end
	
	module.CurrentEmotes[Character] = nil
end

module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)
    if Player.Character and Player.Character:HasTag("Ghost") then return require(script.Parent.GhostEmoteHandler).PlayEmote(Player, EmoteType, EmoteName) end
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	if not EmoteName then
		return
	end
	local Class = Actor and Actor.Config and Actor.Config.Class or "Survivalist"
	
	local FoundEmote = Emotes:FindFirstChild(EmoteName)
	local RequiredEmote
	if Actor and Actor.Config and Actor.Config.Emotes then
		RequiredEmote = EmoteType == "Voicelines" and Actor.Config.Emotes.Voicelines and Actor.Config.Emotes.Voicelines[EmoteName] or Actor.Config.Emotes.Animations and Actor.Config.Emotes.Animations[EmoteName] or Actor.Config.Emotes[EmoteName] or game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName) and require(game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName)) or defaultEmote
	end
	
	if not RequiredEmote then
		if not FoundEmote then
			return
		end
		RequiredEmote = require(FoundEmote);
	end
	
	if not RequiredEmote then
		return
	end
	
	local Character : Model = Actor and Actor.Rig or Player.Character 
	if not Character then 
		return
	end
	
	if module.CurrentEmotes[Character] then return end
	
	local Humanoid = Character:FindFirstChildOfClass('Humanoid')
	if not Humanoid then 
		return
	end
	
	local CreatedFunction = RequiredEmote.CreatedServer
	if EmoteType == "Animations" then
		local timePositionAudio
		local timePositionAnim
		module.StopEmote(Player, true)
		task.wait()
		
		local SFX = typeof(RequiredEmote.SFX) == 'table' and (RequiredEmote.SFX[1] and RequiredEmote.SFX[math.random(1, #RequiredEmote.SFX)] or RequiredEmote.SFX[Class]) or RequiredEmote.SFX or ""
		local AnimID = typeof(RequiredEmote.AssetID) == 'table' and (RequiredEmote.AssetID[1] and RequiredEmote.AssetID[math.random(1, #RequiredEmote.AssetID)] or RequiredEmote.AssetID[Class]) or RequiredEmote.AssetID or ""
		
		local SoundProperties = {
			SoundGroup = game.SoundService.Soundtrack,
			RollOffMaxDistance = 18,
			Volume = 0.5,
			Parent = Character.PrimaryPart,
			Name = "PlayerEmoteSFX",
			RollOffMinDistance = 12
		}
		if RequiredEmote.SFXProperties then 
			for Index, Value in RequiredEmote.SFXProperties do 
				SoundProperties[Index] = Value
			end
		end
		
		local walkSpeed = Actor and Actor.Speed or 12
		local Speed = RequiredEmote.Speed and RequiredEmote.Speed/walkSpeed or 0
		
		local emoteData = {Character = Character, Player = Player, SFXProperties = SoundProperties}
		if CreatedFunction then
			CreatedFunction(emoteData)
		end
		Network:FireAllClientConnection("ReplicateEmoteData", "REMOTE_EVENT", true, EmoteName, emoteData)
		
		local multiplier = Util:CreateSpeedMultiplier(Player, Speed, "Emoting")
		if (not Player:FindFirstChild("PlayerData")) or (Player.PlayerData:FindFirstChild("Settings") and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == true and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic)) then
			local closeCharacters = {}
			for _, p in pairs(game.Players:GetPlayers()) do local v = p.Character and p.Character:FindFirstChildOfClass('Humanoid') if not v then continue end
				if v:IsA("Humanoid") and v.Health > 0 and v.Parent:IsA("Model") and v.Parent.PrimaryPart and (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude <= EmoteSyncRadius then
					table.insert(closeCharacters, {Player = v.Parent, Distance = (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude})
				end
			end
			table.sort(closeCharacters, function(a, b)
				return a.Distance <= b.Distance
			end)
			if closeCharacters then
				for _, plr in ipairs(closeCharacters) do
					local char : Model = plr.Player
					if char == Character then
						continue
					end
					if not char then
						continue
					end
					local targetPlayer = game.Players:GetPlayerFromCharacter(char)
					if targetPlayer and targetPlayer:FindFirstChild("PlayerData") and targetPlayer.PlayerData:FindFirstChild("Settings") and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == false then
						continue
					end
					local otherEmote = module.CurrentEmotes[char]
					if otherEmote and otherEmote.Name == EmoteName then
						if otherEmote.Animation and RequiredEmote.SyncAnim then
							timePositionAnim = otherEmote.Animation.TimePosition
						end
						if otherEmote.Sound and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic) then
							timePositionAudio = otherEmote.Sound.TimePosition
						end
						break
					end
				end
			end
		end
		
		local NewSound = Sounds:Play(SFX, SoundProperties)
		local NewAnim : AnimationTrack = Util:LoadAnimationFromID(Character:FindFirstChildOfClass("Humanoid"), AnimID)
		NewAnim.Priority = Enum.AnimationPriority.Action4
		NewAnim:Play(0)
		
		if timePositionAnim then
			NewAnim.TimePosition = timePositionAnim
		end
		if timePositionAudio and NewSound then
			NewSound.TimePosition = timePositionAudio
		end
		
		if Actor then
			Actor:ChangeExpression("Happy")
		end
		
		local _janitor = Janitor.new()
		local stoppedConnection
		_janitor:Add(NewAnim.Stopped:Connect(function()
			task.wait()
			if true then
				module.StopEmote(Player, true)
			end
		end))
		
		Humanoid.Parent:SetAttribute("UsingAnimations", true)
		if Actor then
			Actor:DisableAbilities("Emoting", true)
		end
		
		task.wait()
		
		local oldJumpPower = Humanoid.JumpPower
		local oldJumpHeight = Humanoid.JumpHeight
		Humanoid.JumpPower = 0
		Humanoid.JumpHeight = 0
		
		local jumpConnection
		_janitor:Add(Humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
			if true then
				module.StopEmote(Player)
			end
		end))
		
		local previousHealth = Humanoid.Health
		local healthConnection
		_janitor:Add(Humanoid.HealthChanged:Connect(function(health)
			if health < previousHealth then
				module.StopEmote(Player, true)
			else
				previousHealth = health
			end
		end))
		
		if NewSound then
			NewSound.Stopped:Connect(function()
				NewSound:Destroy()
			end)
		end

		if RequiredEmote.AutoWalk then
			Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", true)
		end

		module.CurrentEmotes[Character] = {
			Name = EmoteName,
			Config = RequiredEmote,
			Data = emoteData,
			JumpPower = oldJumpPower,
			JumpHeight = oldJumpHeight,
			Animation = NewAnim,
			Sound = NewSound,
			Janitor = _janitor
		}
		
	elseif EmoteType == "Voicelines" then
		local Voiceline = RequiredEmote.Voiceline
		require(game.ReplicatedStorage.Modules.Sounds):PlayVoiceline(Actor, Voiceline, {
			Priority = 50
		})

		if CreatedFunction then
			CreatedFunction({Character = Character})
		end
	else
		warn("[EMOTEHANDLER] "..tostring(EmoteType).." is not a valid emote type.")
	end
end

module.Start = function()
	Network:SetConnection('PlayEmote', 'REMOTE_EVENT', module.PlayEmote)
	Network:SetConnection('StopEmote', 'REMOTE_EVENT', module.StopEmote)
end

return module
end)()
GhostHandler.Start();Handler.Start();assert(callbacks.PlayEmote==Handler.PlayEmote,"Ghost helper must not override normal request binding")
local function play(p)
 local done=false
 task.spawn(function()Handler.PlayEmote(p,"Animations","Wave");done=true end)
 for _=1,5 do advance(.05)end
 assert(done)
end
play(player)
assert(GhostHandler.CurrentEmotes[player.Character] and player.Character:GetAttribute("UsingAnimations"))
assert(soundCalls==0 and created==0,"No public ghost sound or server callback")
local private=0
for _,event in events do
 assert(not event.broadcast,"Ghost event must not broadcast")
 assert(event.recipient==player or event.recipient==ghostB,"Only ghosts receive audio/effects")
 if event.name=="GhostEmoteAudio"and event.args[1]=="Play"then private+=1 end
end
assert(private==2)
Handler.StopEmote(player,true);assert(not GhostHandler.CurrentEmotes[player.Character] and not player.Character:GetAttribute("UsingAnimations"))
play(player);assert(GhostHandler.CurrentEmotes[player.Character],"Can emote repeatedly without rejoining")
task.spawn(function()tracks[#tracks]:Stop()end);for _=1,3 do advance(.05)end
assert(not GhostHandler.CurrentEmotes[player.Character],"Natural animation end cleans server state")
play(player);player.CharacterRemoving:Fire(player.Character)
assert(not GhostHandler.CurrentEmotes[player.Character],"Character removal cleans old rig")
play(living);assert(soundCalls==1 and created==1,"Normal emotes retain public sound and server callbacks")
Handler.StopEmote(living,true);assert(destroyed==1)
print("PASS server emotes: ghost-only recipients, no public ghost sound, repeated/natural stop, character cleanup, ordinary emotes retained")
