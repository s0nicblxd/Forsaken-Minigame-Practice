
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


os.time=function()return 1234 end
local service=game.GetService
function game:GetService(name)if name=="RunService"then return {IsRunning=function()return false end}end;return service(self,name)end
put("ServerStorage")
local targets={}
targets[ [==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========] ]=put([==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========] ].Source=[==========[local GroupRankTranslations = require(game.ReplicatedStorage.Modules.Schematics.GroupRankTranslations)

game:GetService("MarketplaceService")

local t1 = {}
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Network = require(game.ReplicatedStorage.Modules.Network)
local ControlModule = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))

function t1.__createDeferedEmoteLoadTask(t2: {[any]: any}, s1: string, s2: string) -- line: 20
	-- upvalues: t1 (copy)
	t2:__stopDeferedEmoteLoadTasks()
	t1.__emoteDeferedTask = task.delay(0.175, function() -- line: 22
		-- upvalues: t1 (copy), s1 (copy), s2 (copy)
		t1:ToggleEmoteMenu()
		t1.CurrentEmoteIndex = {
			s1,
			s2
		}

		if s1 and s2 then
			if t1.EmoteIcon then
				t1.EmoteIcon:setLabel("Stop Emote")
			end

			require(game.ReplicatedStorage.Modules.Network):FireServerConnection("PlayEmote", "REMOTE_EVENT", s1, s2)
			t1.__emoteDeferedTask = nil
		end
	end)
end
function t1.__stopDeferedEmoteLoadTasks(_) -- line: 38
	-- upvalues: t1 (copy)
	if t1.__emoteDeferedTask ~= nil then
		task.cancel(t1.__emoteDeferedTask)
		t1.__emoteDeferedTask = nil
		t1.CurrentEmoteIndex = nil
	end
end
function t1.ToggleEmoteMenu(_) -- line: 47
	-- upvalues: t1 (copy)
	if t1.EmoteMenu and t1.EmoteMenu.FrameHolder:FindFirstChild("RadialMenu") then
		t1.EmoteMenu.CurrentlyVisible = not t1.EmoteMenu.CurrentlyVisible

		if t1.EmoteMenu.TogglingThread then
			task.cancel(t1.EmoteMenu.TogglingThread)
		end

		if t1.EmoteMenu.CurrentlyVisible then
			game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
				Size = UDim2.fromScale(0.5, 0.5)
			}):Play()
			game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
				Size = 12
			}):Play()
			t1.EmoteMenu.FrameHolder.Visible = true

			return
		end

		game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
			Size = UDim2.fromScale()
		}):Play()
		game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
			Size = 0
		}):Play()
		t1.EmoteMenu.TogglingThread = task.delay(0.15, function() -- line: 61
			-- upvalues: t1 (copy)
			t1.EmoteMenu.FrameHolder.Visible = false
		end)
	end
end
function t1.GetPlayerEmotes(_) -- line: 68
	-- upvalues: DataHandler (copy), GroupRankTranslations (copy)
	local Util = require(game.ReplicatedStorage.Modules.Util)
	local LocalPlayer = game.Players.LocalPlayer
	local v15 = DataHandler:Get()
	local parts = string.split(v15.Equipped.Emotes.Value, "|")
	local parts2 = string.split(v15.Equipped.ExtraEmotes.Value, "|")

	local function getLengthOfDict(p4) -- line: 76
		local n1 = 0

		for _, _ in pairs(p4) do
			n1 += 1
		end

		return n1
	end

	local t3 = {
		Animations = {},
		AnimationsExtra = {},
		Voicelines = {}
	}
	local ok, result = pcall(function() -- line: 91
		-- upvalues: LocalPlayer (copy)
		return LocalPlayer:GetRankInGroup(33548380)
	end)
	local v22 = ok and result or 0

	if not LocalPlayer.Character:GetAttribute("CustomRig") and (LocalPlayer.Character.Parent ~= workspace.Players.Killers or workspace:GetAttribute("ServerType") == "VIP" or v22 >= GroupRankTranslations.Tester) then
		local Emotes = game.ReplicatedStorage.Assets.Emotes

		for _, v in pairs(parts) do
			local v2 = Emotes:FindFirstChild(v)
			local v27 = v2 and Util:CopyTable(require(v2))

			if v27 and (v27.AssetID or v27.AssetIDs) then
				v27.RealAssetName = v2.Name
				table.insert(t3.Animations, v27)
			else
				table.insert(t3.Animations, "nil")
			end
		end

		if LocalPlayer:GetAttribute("ExtraEmotes") then
			for _, v in pairs(parts2) do
				local v3 = Emotes:FindFirstChild(v)
				local v31 = v3 and Util:CopyTable(require(v3))

				if v31 and (v31.AssetID or v31.AssetIDs) then
					v31.RealAssetName = v3.Name
					table.insert(t3.AnimationsExtra, v31)
				else
					table.insert(t3.AnimationsExtra, "nil")
				end
			end
		end
	end

	if LocalPlayer.Character.Parent ~= workspace.Players.Spectating then
		local timestamp = os.clock()
		local Actors = require(game.ReplicatedStorage.Modules.Actors)

		if not Actors.CurrentActors[LocalPlayer] then
			repeat
				task.wait()
			until Actors.CurrentActors[LocalPlayer] or os.clock() >= timestamp + 5
		end

		if Actors.CurrentActors[LocalPlayer] then
			local Emotes = Actors.CurrentActors[LocalPlayer].Config.Emotes

			if Emotes then
				for k, v in pairs(Emotes) do
					for k2, v4 in pairs(v) do
						if t3[k] then
							v4.RealAssetName = k2
							table.insert(t3[k], v4)
						else
							warn(debug.traceback(`emote type of { k } doesn't exist`))
						end
					end
				end
			end
		end
	end

	local Animations = t3.Animations
	local n2 = 0

	for _, _ in pairs(Animations) do
		n2 += 1
	end

	local v47

	if not (n2 > 0) then
		local AnimationsExtra = t3.AnimationsExtra
		local n3 = 0

		for _, _ in pairs(AnimationsExtra) do
			n3 += 1
		end

		if not (n3 > 0) then
			v47 = false

			local Voicelines = t3.Voicelines
			local n4 = 0

			for _, _ in pairs(Voicelines) do
				n4 += 1
			end

			if not (n4 > 0) then
				return v47
			end
		end
	end

	v47 = t3

	return v47
end
function t1.BuildMenu(p5) -- line: 150
	-- upvalues: t1 (copy), Sounds (copy)
	local RadialMenu = require(script.RadialMenu)
	local LocalPlayer = game.Players.LocalPlayer
	local v55 = LocalPlayer:GetAttribute("ExtraEmotes") == true
	local TemporaryUI = LocalPlayer.PlayerGui:WaitForChild("TemporaryUI", 15)

	if not TemporaryUI then
		return
	end

	local PlayerEmotes = t1:GetPlayerEmotes()

	if not PlayerEmotes then
		return
	end

	local EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")

	while EmoteMenuHolder do
		EmoteMenuHolder.Name = "byebye"
		EmoteMenuHolder:Destroy()
		EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")
	end

	local clone = script.EmoteMenuHolder:Clone()

	clone.Visible = false
	clone.Size = UDim2.fromScale(0, 0)
	clone.Parent = TemporaryUI

	local t4 = {}

	for _, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseEnter:Connect(function() -- line: 179
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hover")
			t4[v.Name] = true
		end)
		v.MouseLeave:Connect(function() -- line: 183
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hoverEnd")
			t4[v.Name] = nil
		end)
	end

	local function isOnButton() -- line: 190
		-- upvalues: clone (copy), t4 (copy)
		for _, v in pairs({
			clone.Last,
			clone.Next
		}) do
			if v == game.GuiService.SelectedObject then
				return true
			end
		end

		return t4.Last or t4.Next
	end

	local n5 = 0
	local t5 = {}
	local t6 = {
		Animations = 1,
		AnimationsExtra = 2,
		Voicelines = 3
	}
	local t7 = {
		AnimationsExtra = "Emotes 2",
		Animations = not v55 and "Emotes" or "Emotes 1"
	}
	local n6 = 1

	for k, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseButton1Click:Connect(function() -- line: 217
			-- upvalues: Sounds (copy), n6 (ref), k (copy), n5 (ref), t6 (copy), t5 (copy), clone (copy), t7 (copy)
			Sounds:Play("switch")
			n6 += k ~= 1 and 1 or -1

			local v92 = n6 % n5 + 1

			for k3, v5 in pairs(t6) do
				if t5[k3] then
					if v92 == v5 then
						clone.EmoteType.Text = t7[k3] or k3
						t5[k3].Frame.Visible = true
					else
						t5[k3].Frame.Visible = false
					end
				end
			end
		end)
	end

	for k, v in pairs(PlayerEmotes) do
		if not (#v <= 0) then
			local v73 = RadialMenu.new(#v, 0.5, 0)

			v73.Frame.Name = "RadialMenu"
			v73.Frame.Visible = false
			v73.Frame.Parent = clone
			v73.FrameHolder = clone
			t5[k] = v73
			v73:SetDialProps({
				ImageTransparency = 0,
				ImageColor3 = Color3.new(1, 1, 1)
			})

			for k4, v6 in pairs(v) do
				if v6.RenderImage then
					local clone2 = script.Templates.RenderHolder:Clone()

					clone2.Asset.Image = v6.RenderImage
					clone2.Parent = v73:GetAttachment(k4)
				elseif v6.DisplayName then
					local clone3 = script.Templates.TitleHolder:Clone()

					clone3.Text = v6.DisplayName
					clone3.Parent = v73:GetAttachment(k4)
				end
			end

			v73.Clicked:Connect(function(p6) -- line: 268
				-- upvalues: v73 (copy), clone (copy), t1 (copy), isOnButton (copy), Sounds (copy), v (copy), p5 (copy), k (copy)
				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and t1.EmoteMenu.CurrentlyVisible and not isOnButton()) then
					Sounds:Play("select")

					local v96 = v[p6].RealAssetName or v[p6].DisplayName

					p5:__createDeferedEmoteLoadTask(k, v96)
				end
			end)
			v73.Hover:Connect(function(p7, p8) -- line: 277
				-- upvalues: v (copy), v73 (copy), clone (copy), Sounds (copy)
				local _ = v[p7]
				local v100 = v[p8]

				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and v100) then
					Sounds:Play("hover")

					local v101 = not v100.RenderImage and (not not v100.DisplayName and v100.Description) or (v100.DisplayName or "")

					if v101 ~= "" then
						clone.EmoteDescription.Title.Text = v101

						if clone.EmoteDescription.ImageTransparency >= 0.5 then
							game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
								ImageTransparency = 0
							}):Play()
							game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
								TextTransparency = 0
							}):Play()

							return
						end
					elseif clone.EmoteDescription.ImageTransparency <= 0.5 then
						game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
							ImageTransparency = 1
						}):Play()
						game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
							TextTransparency = 1
						}):Play()

						return
					end
				else
					local v102 = if not v100 or v100.RenderImage then nil else v100.Description or v100.DisplayName

					clone.EmoteDescription.Title.Text = tostring(v102)
					clone.EmoteDescription.ImageTransparency = not v102 and 1 or 0
					clone.EmoteDescription.Title.TextTransparency = not v102 and 1 or 0
				end
			end)
			clone.AncestryChanged:Connect(function(_, parent) -- line: 304
				-- upvalues: v73 (copy)
				if not parent then
					v73:Destroy()
				end
			end)
		end
	end

	for i, v in ipairs({
		"Animations",
		"AnimationsExtra",
		"Voicelines"
	}) do
		if t5[v] then
			clone.EmoteType.Text = t7[v] or v
			t5[v].Frame.Visible = true
			n6 = i - 1

			break
		end
	end

	for _, _ in pairs(t5) do
		n5 += 1
	end

	if n5 <= 1 then
		clone.Last.Visible = false
		clone.Next.Visible = false
	end

	t1.EmoteMenu = {
		FrameHolder = clone,
		RadialDials = t5
	}
end
function t1.Start(p10) -- line: 340
	-- upvalues: t1 (copy), Network (copy), DataHandler (copy), ControlModule (copy)
	t1.__emoteDeferedTask = nil
	Network:SetConnection("SetEmoteProximityStateAsync", "UREMOTE_EVENT", function(p11, b1: boolean) -- line: 343
		if p11 and typeof(p11) == "Instance" then
			p11.Enabled = b1
		end
	end)
	Network:SetConnection("ReplicateEmoteData", "REMOTE_EVENT", function(b2: boolean, s3: string, t8: {[any]: any}) -- line: 349
		local s3_2 = game.ReplicatedStorage.Assets.Emotes:FindFirstChild(s3)
		local ok, result = pcall(function() -- line: 351
			-- upvalues: s3_2 (copy)
			return s3_2 and require(s3_2)
		end)

		if not ok or not result then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to get emote module: { s3 }`)

			return
		end

		if t8 then
			local Humanoid = t8.Character:FindFirstChildOfClass("Humanoid")
			local v114 = Humanoid and Humanoid:FindFirstChild("Animator")

			if v114 then
				for _, v116 in (v114:GetPlayingAnimationTracks()) do
					if v116.Animation.AnimationId == result.AssetID then
						t8.Emote = v116

						break
					end
				end
			end
		end

		local ok2, result2 = pcall(function() -- line: 373
			-- upvalues: result (copy), b2 (copy), t8 (copy)
			local v129 = result[not b2 and "Destroyed" or "Created"]

			if v129 then
				return v129(t8)
			end
		end)

		if not ok2 then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to call .{ not b2 and "Destroyed" or "Created" }() on emote module: { s3 } due to: { result2 }`)
		end
	end)

	if not t1.Blur then
		t1.Blur = Instance.new("BlurEffect")
		t1.Blur.Name = "EmoteBlur"
		t1.Blur.Size = 0
		t1.Blur.Parent = game.Lighting
	end

	game.TweenService:Create(t1.Blur, TweenInfo.new(0.3), {
		Size = 0
	}):Play()

	if t1.KeybindConnection then
		t1.KeybindConnection:Disconnect()
		t1.KeybindConnection = nil
	end

	local Device = require(game.ReplicatedStorage.Modules.Device)

	local function setupEmoteButton() -- line: 403
		-- upvalues: t1 (copy), Device (copy), p10 (copy)
		if t1.EmoteIcon then
			t1.EmoteIcon:Destroy()
		end

		if Device:GetPlayerDevice() == "Mobile" then
			t1.EmoteIcon = require(game.ReplicatedStorage.Modules.Icon).new()
			t1.EmoteIcon:setOrder(10)
			t1.EmoteIcon:oneClick(true)
			t1.EmoteIcon:setLabel("Emote")
			t1.EmoteIcon:bindEvent("deselected", function() -- line: 414
				-- upvalues: t1 (copy), p10 (copy)
				local Character = t1.Character
				local Humanoid = Character:FindFirstChild("Humanoid")

				p10:__stopDeferedEmoteLoadTasks()

				if Character:GetAttribute("UsingAnimations") and Humanoid then
					if t1.CurrentEmoteIndex then
						require(game.ReplicatedStorage.Modules.Network):FireServerConnection("StopEmote", "REMOTE_EVENT", t1.CurrentEmoteIndex[1], t1.CurrentEmoteIndex[2])
						t1.EmoteIcon:setLabel("Emote")
						t1.CurrentEmoteIndex = nil

						return
					end
				else
					t1:ToggleEmoteMenu()
				end
			end)
		end
	end

	t1.DeviceConnection = Device.Changed:Connect(setupEmoteButton)
	setupEmoteButton()
	t1:BuildMenu()

	if not t1.EmoteMenu then
		return
	end

	t1.KeybindConnection = game.UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 440
		-- upvalues: DataHandler (copy), t1 (copy)
		if workspace:GetAttribute("GamepadDisabled") then
			return
		end

		if gameProcessed then
			return
		end

		local _ = game.Players.LocalPlayer
		local Keybinds = DataHandler:Get().Settings.Keybinds
		local t9 = {
			Keybinds.Emote.Value,
			Keybinds["Emote~Console"].Value
		}

		if table.find(t9, input.KeyCode.Name) or table.find(t9, input.UserInputType.Name) then
            if t1.CurrentEmoteIndex and t1.CurrentEmoteIndex[1]then
                Network:FireServerConnection("StopEmote","REMOTE_EVENT",t1.CurrentEmoteIndex[1],t1.CurrentEmoteIndex[2])
            else t1:ToggleEmoteMenu()end
		end
	end)
	Network:SetConnection("EmoteAutoWalk", "REMOTE_EVENT", function(p12) -- line: 457
		-- upvalues: ControlModule (copy)
		if p12 then
			local Character = game.Players.LocalPlayer.Character
			local v126 = Character and Character:WaitForChild("Humanoid", 1)
			local v127 = Character and Character:FindFirstChild("HumanoidRootPart")
			local u128 = v127 and (v127.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit

			if v126 then
				game["Run Service"]:BindToRenderStep("EmoteAutoWalk", Enum.RenderPriority.Character.Value + 1, function(_) -- line: 469
					-- upvalues: v127 (copy), v126 (copy), ControlModule (copy), u128 (ref)
					if not v127 or (not v126 or v126:GetState() == Enum.HumanoidStateType.Dead) then
						game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
					end

					local v133 = workspace.CurrentCamera.CFrame:VectorToWorldSpace(ControlModule:GetMoveVector())

					if (v133 - u128).Magnitude > 0 and v133 ~= Vector3.new(0, 0, 0) then
						u128 = Vector3.new(v133.X, 0, v133.Z).Unit
					end

					v126:Move(u128)
				end)
			end

			return
		end

		game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
	end)
	t1.Character = game.Players.LocalPlayer.Character
	t1.EmoteMenu.CurrentlyVisible = false
end
function t1.Destroy(_) -- line: 497
	-- upvalues: t1 (copy)
	if t1.DeviceConnection then
		t1.DeviceConnection:Disconnect()
	end
end

return t1

]==========]
targets[ [==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========] ]=put([==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],"ModuleScript");targets[ [==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========] ].Source=[==========[local module = {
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

return module]==========]
targets[ [==========[ReplicatedStorage/Systems/Player/UI/SidebarHandler]==========] ]=put([==========[ReplicatedStorage/Systems/Player/UI/SidebarHandler]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Systems/Player/UI/SidebarHandler]==========] ].Source=[==========[require(game.ReplicatedStorage.GlobalTypes)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Signal = require(game.ReplicatedStorage.Modules.Misc.Signal)
local EventHandlerClient = require(game.ReplicatedStorage.Modules.EventHandlerClient)

require(game.ReplicatedStorage.Modules.CombatMenuCompat.Device)

local CurrencyDisplay = require(script.Classes.CurrencyDisplay)
local Button = require(script.Classes.Button)
local LocalPlayer = Players.LocalPlayer
local tweenInfo = TweenInfo.new(0.25)
local _ = ReplicatedStorage.Assets.Sounds.SFX.Menu
local t1 = {}

t1.__index = t1

function t1.new(s1: string, p1) -- line: 26
	-- upvalues: t1 (copy), Signal (copy), LocalPlayer (copy)
	local self = setmetatable({}, t1)

	self.Menu = p1:Clone()
	self.Toggled = Signal.new()
	self.Button = nil
	self.MenuName = s1
	self.Menu.Visible = false
	self.Menu.Size = UDim2.fromScale(0,0)
	self.Menu.Parent = LocalPlayer.PlayerGui.MainUI

	for _, descendant in self.Menu:GetDescendants() do
		if descendant:IsA("ScrollingFrame") then
			descendant:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() -- line: 40
				-- upvalues: descendant (copy)
				descendant.ScrollBarThickness = descendant.AbsoluteSize.X / 44
			end)
		end
	end

	return self
end
function t1.ToggleMenu(t2: {[any]: any}, b1: boolean) -- line: 48
	-- upvalues: Sounds (copy), TweenService (copy), tweenInfo (copy)
	local _sidebar = t2._sidebar

	if _sidebar.TogglingMenus then
		return
	end

	if _sidebar.MenusHidden and t2.SidebarButton then
		return
	end

	if b1 and t2.Menu.Visible then
		return
	end

	_sidebar.TogglingMenus = true

	local MenuVisible = t2.Menu.Visible
	local v26 = nil

	Sounds:Play("select")

	for _, v28 in _sidebar.SidebarMenus do
		if v28.Menu ~= t2.Menu or MenuVisible then
			if v28.Menu ~= t2.Menu and v28.Menu.Visible then
				v26 = v28
			end

			if v28.Menu.Visible then
				v28.Toggled:Fire(false)

				local MenuName = script.Parent.Menus:FindFirstChild(v28.MenuName)
				local ok, result = pcall(require, MenuName)

				if ok and result and result.OnTransitionState then
					result.OnTransitionState(false)
				else
					TweenService:Create(v28.Menu, tweenInfo, {
						Size = UDim2.new(1, -20, 0, 0)
					}):Play()
					task.delay(0.25, function() -- line: 87
						-- upvalues: v28 (copy)
						v28.Menu.Visible = false
					end)
				end

				if v28.Button then
					v28.Button:SetAppearanceState(false)
				end
			end
		end
	end

	task.delay(0.3 + (not v26 and 0 or 0.125), function() -- line: 97
		-- upvalues: _sidebar (copy)
		_sidebar.TogglingMenus = nil
	end)

	if v26 then
		task.wait(0.125)

		if _sidebar.MenusHidden then
			_sidebar.TogglingMenus = nil

			return
		end
	end

	if not MenuVisible then
		t2.Toggled:Fire(true)

		local t2MenuName = script.Parent.Menus:FindFirstChild(t2.MenuName)
		local ok, result = pcall(require, t2MenuName)

		if ok and result and result.OnTransitionState then
			result.OnTransitionState(true)
		else
			t2.Menu.Visible = true
			TweenService:Create(t2.Menu, tweenInfo, {
				Size = UDim2.new(1, -20, 1, -20)
			}):Play()
		end

		if t2.Button then
			t2.Button:SetAppearanceState(true)
		end
	end
end

local t3 = {
	SidebarMenus = {},
	SidebarButtons = {},
	PendingSidebarMenus = {},
	onTransitionState = Signal.new(),
	onMenuSwitched = Signal.new(),
	CashDisplay = script.CashDisplay,
	Sidebar = script.Sidebar
}

t3.__index = t3

local function constructEventUI()end
local function registerSidebarMenuButton(s2: string, p2) -- line: 157
	-- upvalues: t3 (copy)
	local v40 = t3.SidebarButtons[s2]

	if not v40 then
		t3.PendingSidebarMenus[s2] = p2

		return false
	end

	v40.onClick:Connect(function() -- line: 164
		-- upvalues: t3 (copy), s2 (copy)
		t3.onMenuSwitched:Fire(s2)
	end)

	local ok, result = pcall(function() -- line: 168
		-- upvalues: v40 (copy), p2 (copy)
		v40:RegisterMenu(p2)
	end)

	if not ok then
		warn(`[{ script }]: Failed to register sidebar menu '{ s2 }' to its button: { result }`)

		return false
	end

	p2.Button = v40
	t3.PendingSidebarMenus[s2] = nil

	return true
end

function t3.CreateSidebarMenu(t5: {[any]: any}, s3: string, p3) -- line: 181
	-- upvalues: t1 (copy), t3 (copy), registerSidebarMenuButton (copy)
	local v46 = t1.new(s3, p3)

	v46._sidebar = t5
	v46.SidebarButton = t3.Sidebar:FindFirstChild(s3, true)
	t3.SidebarMenus[s3] = v46
	registerSidebarMenuButton(s3, v46)

	return v46
end
function t3.ToggleButtons(_: {[any]: any}, b2: boolean) -- line: 192
	-- upvalues: t3 (copy), TweenService (copy), tweenInfo (copy)
	t3.onTransitionState:Fire(b2)

	for _, v50 in t3.SidebarMenus do
		local MenuName = script.Parent.Menus:FindFirstChild(v50.MenuName)
		local _, result = pcall(require, MenuName)

		if result and result.OnTransitionState then
			result.OnTransitionState(false)
		else
			TweenService:Create(v50.Menu, tweenInfo, {
				Size = UDim2.new(1, -20, 0, 0)
			}):Play()
			task.delay(0.25, function() -- line: 206
				-- upvalues: v50 (copy)
				v50.Menu.Visible = false
			end)
		end

		if v50.Button then
			v50.Button:SetAppearanceState(false)
		end

		task.delay(0.25, function() -- line: 215
			-- upvalues: v50 (copy)
			v50.Menu.Visible = false
		end)
	end
end
function t3.ToggleSidebarButtons(_: {[any]: any}, b3: boolean) -- line: 221
	-- upvalues: t3 (copy)
	t3.MenusHidden = not b3
	t3.Sidebar.Visible = b3

	if b3 then
		return
	end

	t3:ToggleButtons(b3)
end
function t3.Start(_) -- line: 232
	-- upvalues: DataHandler (copy), LocalPlayer (copy), t3 (copy), EventHandlerClient (copy), constructEventUI (copy), Button (copy), registerSidebarMenuButton (copy)
	if not DataHandler:Get() then
		warn(`[{ script }]: No player data found, returning...`)

		return
	end

	local MainUI = LocalPlayer.PlayerGui:WaitForChild("MainUI")

	t3.Sidebar.Parent = MainUI
	t3.CashDisplay.Parent = MainUI

	local Sidebar = t3.Sidebar
	local _ = {
		Sidebar.Middle.Shop,
		Sidebar.Middle.Inventory,
		Sidebar.Middle.Achievements,
		Sidebar.Middle.Spectate,
		Sidebar.Middle.Stats,
		Sidebar.Bottom.Settings,
		Sidebar.Bottom.Rules
	}
	local Info = EventHandlerClient:GetInfo()

	if Info then
		constructEventUI(Info)
	else
		EventHandlerClient.onEventInfoGiven:Connect(constructEventUI)
	end

	for _, child in t3.Sidebar:GetChildren() do
		for _, child2 in child:GetChildren() do
			if child2:IsA("Frame") then
				t3.SidebarButtons[child2.Name] = Button.new(child2, child.Name)

				local v65 = t3.PendingSidebarMenus[child2.Name]

				if v65 then
					registerSidebarMenuButton(child2.Name, v65)
				end
			end
		end
	end

	for v66, _ in t3.PendingSidebarMenus do
		if t3.SidebarButtons[v66] then
		end
	end
end

return t3
]==========]
targets[ [==========[ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]==========] ]=put([==========[ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]==========] ].Source=[==========[-- Decompiled with Potassium's decompiler.

local RunService = game:GetService("RunService");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local CollectionService = game:GetService("CollectionService");
local TweenService = game:GetService("TweenService");
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local trove = require(ReplicatedStorage.Modules.Misc.Trove);
local Spring = require(ReplicatedStorage.Modules.Misc.Spring);
require(ReplicatedStorage.Modules.Misc.Thread);
require(ReplicatedStorage.Modules.Statuses);
local Color3_fromRGB_ret = Color3.fromRGB(140, 210, 255);
local Color3_fromRGB_ret2 = Color3.fromRGB(255, 160, 60);
local Color3_fromRGB_ret3 = Color3.fromRGB(255, 70, 70);
local GhostTag = "Ghost";
local u1 = {};
local u2 = 0;

function u1.Show(p3) -- Line: 32
    -- upvalues: u1 (copy)
    if u1.UI and u1.UI.Parent then
        u1.UI.Visible = true;
    end;
end;

local u4 = {
    Side = {
        FillDirectionMaxCells = 1,
        NamesVisible = true,
        CellPadding = UDim2.new(0, 0, 0.15, 0),
        CellSize = UDim2.new(0.1, 0, 0.49, 0)
    },
    Stacked = {
        FillDirectionMaxCells = 2,
        NamesVisible = true,
        CellPadding = UDim2.new(0.375, 0, 0.15, 0),
        CellSize = UDim2.new(0.125, 0, 0.54, 0)
    },
    Icons = {
        FillDirectionMaxCells = 4,
        NamesVisible = false,
        CellPadding = UDim2.new(0.01, 0, 0.25, 0),
        CellSize = UDim2.new(0.2, 0, 1, 0)
    }
};

function u1.Start(p5) -- Line: 62
    -- upvalues: DataHandler (copy), u1 (copy), trove (copy), Spring (copy), RunService (copy), Color3_fromRGB_ret2 (copy), Color3_fromRGB_ret (copy), Color3_fromRGB_ret3 (copy), u2 (ref), TweenService (copy), GhostTag (copy), u4 (copy), CollectionService (copy)
    local LocalPlayer = game.Players.LocalPlayer;
    LocalPlayer:GetMouse();
    local Character = LocalPlayer.Character;
    local Humanoid = Character:WaitForChild("Humanoid");
    local TemporaryUI = LocalPlayer.PlayerGui:WaitForChild("TemporaryUI");
    local u6 = DataHandler:ReadPath("Settings");
    local TweenService2 = game:GetService("TweenService");
    local Sprinting = require(game.ReplicatedStorage.Systems.Character.Game.Sprinting);
    local Util = require(game.ReplicatedStorage.Modules.Util);
    local u7 = script.PlayerInfo:Clone();
    local PlayerIcon = u7.PlayerIcon;
    u7.Visible = false;
    u7.Parent = TemporaryUI;
    u1.UI = u7;
    local u8 = trove.new();
    u1._trove = u8;
    local u9 = script.CenterStaminaCounter:Clone();
    u9.Visible = false;
    u9.ZIndex = 9999;
    u9.Parent = TemporaryUI;
    local u10 = script.Drain:Clone();
    u10.Visible = false;
    u10.ZIndex = 9999;
    u10.Parent = TemporaryUI;
    local u11 = script.CenterHealthCounter:Clone();
    u11.Visible = false;
    u11.ZIndex = 9999;
    u11.Size = UDim2.fromScale(0.025, 0.025);
    u11.Parent = TemporaryUI;
    u8:Add(u11);
    local u12 = Spring.new(0.025, 0.05);
    local u13 = nil;
    local CenterHealthCounter = u6.Customization:FindFirstChild("CenterHealthCounter");
    local HealthCenterSize = u6.Customization:FindFirstChild("HealthCenterSize");
    u8:Connect(RunService.RenderStepped, function(p14: number) -- Line: 108
        -- upvalues: CenterHealthCounter (copy), u7 (copy), Humanoid (copy), u11 (copy), u13 (ref), u12 (copy), Color3_fromRGB_ret2 (ref), Color3_fromRGB_ret (ref), Color3_fromRGB_ret3 (ref), HealthCenterSize (copy), Character (copy)
        local v15 = CenterHealthCounter;

        if v15 then
            if CenterHealthCounter.Value == true then
                v15 = u7.Visible and Humanoid.Parent ~= nil;
            else
                v15 = false;
            end;
        end;

        u11.Visible = v15 == true;

        if not v15 then
            u13 = nil;

            return;
        end;

        local v16 = Humanoid:GetAttribute("FakeDamage") or 0;
        local v17;

        if Humanoid.Health <= 0 then
            v17 = 0;
        else
            local v18 = Humanoid.Health - v16;
            local math_max_ret = math.max(Humanoid.MaxHealth, 1);
            v17 = math.clamp(v18, 1, math_max_ret);
        end;

        local math_round_ret = math.round(v17);
        local v19 = tostring(math_round_ret);

        if v19 ~= u13 then
            u13 = v19;
            u11.Text = v19;
            u12.Current = 0.03375;
            u12.Target = 0.025;
            local v20 = v17 / math.max(Humanoid.MaxHealth, 1);
            local math_clamp_ret = math.clamp(v20, 0, 1);
            local v21;

            if math_clamp_ret >= 0.5 then
                v21 = Color3_fromRGB_ret2:Lerp(Color3_fromRGB_ret, (math_clamp_ret - 0.5) * 2);
            else
                v21 = Color3_fromRGB_ret3:Lerp(Color3_fromRGB_ret2, math_clamp_ret * 2);
            end;

            u11.TextColor3 = v21;
        end;

        local v22 = tonumber(HealthCenterSize and HealthCenterSize.Value) or 100;
        local v23 = u12:Update(p14) * v22 / 100;
        u11.Size = UDim2.fromScale(v23, v23);
        u11.TextTransparency = Character:GetAttribute("Glitching") and 1 or 0;
    end);
    local u24 = trove.new();
    u2 = u2 + 1;
    local u25 = `SpringCenterStaminaCounter{u2}`;
    local u26 = Spring.new(0.025, 0.05);
    local u27 = false;
    local u28 = false;
    u8:Add(function() -- Line: 147, Name: __uninitializeCenterStaminaCounter
        -- upvalues: u27 (ref), u24 (copy), RunService (ref), u25 (copy)
        if not u27 then
            return;
        end;

        u27 = false;
        u24:Clean();
        RunService:UnbindFromRenderStep(u25);
    end);

    local function __initializeCenterStaminaCounter() -- Line: 159
        -- upvalues: u27 (ref), u6 (copy), u26 (copy), RunService (ref), u9 (copy), Character (copy), TweenService (ref), u24 (copy), u25 (copy), GhostTag (ref), u10 (copy), u28 (ref), u8 (copy), __initializeCenterStaminaCounter (copy)
        if u27 then
            return;
        end;

        u27 = true;
        local StaminaCenterSize = u6:FindFirstChild("StaminaCenterSize", true);

        local function __bindToRenderStepMove() -- Line: 169
            -- upvalues: StaminaCenterSize (copy), u26 (ref), RunService (ref), u9 (ref)
            local v29 = StaminaCenterSize and StaminaCenterSize.Value or 100;
            local v30 = u26:Update(RunService.Heartbeat:Wait()) * v29 / 100;
            u9.Size = UDim2.fromScale(v30, v30);
        end;

        local function __onGlitch() -- Line: 175
            -- upvalues: Character (ref), TweenService (ref), u9 (ref)
            if Character:GetAttribute("Glitching") then
                TweenService:Create(u9, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    TextTransparency = 1
                }):Play();

                return;
            end;

            TweenService:Create(u9, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                TextTransparency = 0
            }):Play();
        end;

        local function __initializeConnections() -- Line: 195
            -- upvalues: u24 (ref), Character (ref), __onGlitch (copy), RunService (ref), u25 (ref), __bindToRenderStepMove (copy)
            u24:Connect(Character:GetAttributeChangedSignal("Glitching"), __onGlitch);
            RunService:BindToRenderStep(u25, Enum.RenderPriority.Camera.Value, __bindToRenderStepMove);
        end;

        u9.Position = UDim2.fromScale(0.5, 0.525);
        u24:Connect(Character:GetAttributeChangedSignal("Glitching"), __onGlitch);
        RunService:BindToRenderStep(u25, Enum.RenderPriority.Camera.Value, __bindToRenderStepMove);
        local CenterStaminaCounter = u6.Customization:FindFirstChild("CenterStaminaCounter");

        if CenterStaminaCounter then
            local v31 = CenterStaminaCounter.Value or Character:HasTag(GhostTag);
            u9.Visible = v31;
            u10.Visible = v31;

            if not u28 then
                u28 = true;
                u8:Connect(CenterStaminaCounter:GetPropertyChangedSignal("Value"), function() -- Line: 213
                    -- upvalues: CenterStaminaCounter (copy), Character (ref), GhostTag (ref), u9 (ref), u10 (ref), __initializeCenterStaminaCounter (ref), u27 (ref), u24 (ref), RunService (ref), u25 (ref)
                    local v32 = CenterStaminaCounter.Value or Character:HasTag(GhostTag);
                    u9.Visible = v32;
                    u10.Visible = v32;

                    if v32 then
                        __initializeCenterStaminaCounter();

                        return;
                    end;

                    if not u27 then
                        return;
                    end;

                    u27 = false;
                    u24:Clean();
                    RunService:UnbindFromRenderStep(u25);
                end);
            end;
        end;
    end;

    task.spawn(function() -- Line: 228
        -- upvalues: LocalPlayer (copy), PlayerIcon (copy)
        PlayerIcon.Image = game.Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420);
    end);
    local Stamina = u7.Bars.Stamina;
    local Health = u7.Bars.Health;

    local function updateBar(p33, p34, p35, p36) -- Line: 239
        -- upvalues: TweenService2 (copy), Character (copy)
        if not p33.Parent then
            return;
        end;

        local math_clamp_ret = math.clamp(p34 / p35, 0, 1);
        local v37 = math_clamp_ret == 0 and 0 or 1 / math_clamp_ret;

        if p36 then
            p33.Bar.Clipping.Size = UDim2.fromScale(math_clamp_ret, 1);
            p33.Bar.Clipping.Top.Size = UDim2.fromScale(v37, 1);
        else
            TweenService2:Create(p33.Bar.Clipping, TweenInfo.new(1), {
                Size = UDim2.fromScale(math_clamp_ret, 1)
            }):Play();
            TweenService2:Create(p33.Bar.Clipping.Top, TweenInfo.new(1), {
                Size = UDim2.fromScale(v37, 1)
            }):Play();
        end;

        if not Character:GetAttribute("CustomHealthDisplay") or p33.Name ~= "Health" then
            p33.Amount.Text = `{math.round(p34)}/{math.round(p35)}`;
        end;
    end;

    local Icon = Stamina.Icon;
    local UIGradient = Icon.UIGradient;
    local Color = UIGradient.Color;
    local u38 = false;
    local Color3_fromRGB_ret4 = Color3.fromRGB(255, 67, 67);
    local Color3_fromRGB_ret5 = Color3.fromRGB(127, 107, 107);
    local Amount = Stamina.Amount;
    local TextColor3 = Amount.TextColor3;
    local staminaTop = Stamina.Bar.Clipping.Top;
    local originalStaminaColor = staminaTop.ImageColor3;
    local wasExhausted = false;
    u8:BindToRenderStep("FBExhaustedHUD", Enum.RenderPriority.Last.Value, function()
        local exhausted = (tonumber(Character:GetAttribute("ExhaustedLevel")) or 0) > 0;
        if exhausted then
            staminaTop.ImageColor3 = Color3.fromRGB(255, 70, 70);
            UIGradient.Color = ColorSequence.new(Color3.fromRGB(255, 70, 70));
            Amount.TextColor3 = Color3.fromRGB(255, 70, 70);
            u9.TextColor3 = Color3.fromRGB(255, 70, 70);
        elseif wasExhausted then
            staminaTop.ImageColor3 = originalStaminaColor;
            UIGradient.Color = Color;
            Amount.TextColor3 = TextColor3;
            u9.TextColor3 = Color3.fromHSV(Sprinting.Stamina / math.max(1, Sprinting.MaxStamina) / 3, 0.6, 1);
        end;
        wasExhausted = exhausted;
    end);

    local Health2 = Humanoid.Health;
    local Icon2 = Health.Icon;
    local u39 = game.TweenService:Create(Icon2, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = Icon2.Position,
        Size = Icon2.Size,
        Rotation = Icon2.Rotation
    });

    local function addDamageEffect() -- Line: 285
        -- upvalues: Humanoid (copy), Health2 (ref), Util (copy), Icon2 (copy), u39 (copy)
        local v40 = tonumber(Humanoid:GetAttribute("Overheal")) or 0;
        local v41 = v40 < 0 and 0 or v40;
        local v42 = Humanoid:GetAttribute("FakeDamage") or 0;
        local v43 = Humanoid.MaxHealth + v41;
        local math_clamp_ret = math.clamp(Humanoid.Health + v41 - v42, 0, v43);

        if math_clamp_ret < Health2 then
            local v44 = Health2 - math_clamp_ret;

            if v41 == 0 or v44 >= 0.2 then
                local math_clamp_ret2 = math.clamp(v44 / (v43 / 2), 0.1, 1);
                local math_clamp_ret3 = math.clamp(v44 / (v43 / 2), 0.1, 0.75);
                local math_clamp_ret4 = math.clamp(1 - math_clamp_ret2 / 2, 0, 1);
                Util:ApplyCameraShake(math_clamp_ret2, math_clamp_ret3);
                Icon2.Rotation = math.random(-25, 25) * math_clamp_ret2;
                Icon2.Size = UDim2.fromScale(Icon2.Size.X.Scale * math_clamp_ret4, Icon2.Size.Y.Scale * math_clamp_ret4);
                u39:Play();
            end;
        end;

        Health2 = math_clamp_ret;
    end;

    local function updateHealthBar() -- Line: 310
        -- upvalues: Humanoid (copy), updateBar (copy), Health (copy), addDamageEffect (copy)
        local v45 = Humanoid:GetAttribute("FakeDamage") or 0;
        updateBar(Health, Humanoid.Health <= 0 and 0 or math.clamp(Humanoid.Health - v45, 1, Humanoid.MaxHealth), Humanoid.MaxHealth);
        addDamageEffect();
    end;

    local u46 = nil;

    local function updateStaminaBar() -- Line: 319
        -- upvalues: Sprinting (copy), Stamina (copy), Character (copy), u9 (copy), u46 (ref), Util (copy), u26 (copy), u38 (ref), UIGradient (copy), Color3_fromRGB_ret5 (copy), Icon (copy), Amount (copy), TextColor3 (copy), RunService (ref), Color3_fromRGB_ret4 (copy), Color (copy)
        local Stamina2 = Sprinting.Stamina;
        local v47;

        if Stamina2 <= 0 then
            v47 = Sprinting.MinStamina;
        else
            v47 = math.clamp(Stamina2, Sprinting.MinStamina + 1, Sprinting.MaxStamina);
        end;

        local v48 = Stamina;
        local MaxStamina = Sprinting.MaxStamina;

        if v48.Parent then
            local math_clamp_ret = math.clamp(v47 / MaxStamina, 0, 1);
            v48.Bar.Clipping.Size = UDim2.fromScale(math_clamp_ret, 1);
            v48.Bar.Clipping.Top.Size = UDim2.fromScale(math_clamp_ret == 0 and 0 or 1 / math_clamp_ret, 1);

            if not Character:GetAttribute("CustomHealthDisplay") or v48.Name ~= "Health" then
                v48.Amount.Text = `{math.round(v47)}/{math.round(MaxStamina)}`;
            end;
        end;

        local math_round_ret = math.round(Sprinting.Stamina);
        local v49 = tostring(math_round_ret);

        if u9 and u46 ~= v49 then
            local v50 = (tonumber(u46) or 0) < math_round_ret;

            if Util:GetSettingValue("StaminaCountByOne") ~= true and not (v50 or (math_round_ret <= 50 or math_round_ret % 3 == 1)) then
                return;
            end;

            u46 = v49;
            u9.Text = v49;
            u26.Current = 0.03375;
            u26.Target = 0.025;
            u9.TextColor3 = Color3.fromHSV(Sprinting.Stamina / Sprinting.MaxStamina / 3, 0.6, 1);
        end;

        if Sprinting.Stamina <= Sprinting.MinStamina then
            if not u38 then
                require(game.ReplicatedStorage.Modules.Sounds):Play("staminaEmpty");
                u38 = os.clock();
                UIGradient.Color = ColorSequence.new(Color3_fromRGB_ret5);
                UIGradient.Rotation = 90;
                local v51 = Icon:Clone();
                v51.Position = UDim2.fromScale(0.5, 0.5);
                v51.AnchorPoint = Vector2.new(0.5, 0.5);
                v51.ImageTransparency = 0.3;
                v51.Size = UDim2.fromScale(1, 1);
                v51.Parent = Icon;
                game.Debris:AddItem(v51, 0.75);
                task.spawn(function() -- Line: 365
                    -- upvalues: Amount (ref), TextColor3 (ref)
                    for i = 1, 6 do
                        local v52;

                        if i % 2 == 1 then
                            v52 = Color3.new(1, 0.2, 0.2);
                        else
                            v52 = TextColor3;
                        end;

                        Amount.TextColor3 = v52;
                        task.wait(0.08);
                        local _ = i;
                    end;
                end);
                game.TweenService:Create(v51, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    ImageTransparency = 1,
                    Size = UDim2.fromScale(1.5, 1.5)
                }):Play();
                RunService:BindToRenderStep("StaminaOutSequence", 1, function() -- Line: 375
                    -- upvalues: Stamina (ref), RunService (ref), u38 (ref), Color3_fromRGB_ret4 (ref), Color3_fromRGB_ret5 (ref), UIGradient (ref)
                    if not (Stamina and Stamina.Parent) then
                        RunService:UnbindFromRenderStep("StaminaOutSequence");

                        return;
                    end;

                    local v53 = os.clock() - u38;
                    local v54 = math.clamp(v53, 0, 2) / 2;
                    local v55;

                    if v54 > 0.995 then
                        v55 = ColorSequence.new(Color3_fromRGB_ret4);
                    else
                        v55 = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3_fromRGB_ret5),
                            ColorSequenceKeypoint.new(v54 * 0.85 + 0.001, Color3_fromRGB_ret5),
                            ColorSequenceKeypoint.new(v54 * 0.85 + 0.002, Color3_fromRGB_ret4),
                            ColorSequenceKeypoint.new(1, Color3_fromRGB_ret4)
                        });
                    end;

                    UIGradient.Color = v55;
                end);
            end;
        elseif u38 then
            u38 = false;
            RunService:UnbindFromRenderStep("StaminaOutSequence");
            UIGradient.Rotation = 90;
            UIGradient.Color = Color;
        end;
    end;

    local u56 = 0;
    local u57 = 0;
    local u58 = false;
    local u59 = 0;
    local u60 = 0;
    local u61 = {
        Running = {
            Background = {
                Transparency = 0.35,
                Color3 = ColorSequence.new(Color3.fromRGB(147, 147, 147))
            },
            DrainImage = {
                Transparency = 0,
                Color3 = ColorSequence.new(Color3.fromRGB(255, 255, 255))
            }
        },
        Idle = {
            Background = {
                Transparency = 1,
                Color3 = ColorSequence.new(Color3.fromRGB(255, 255, 255))
            },
            DrainImage = {
                Transparency = 0,
                Color3 = ColorSequence.new(Color3.fromRGB(0, 0, 0))
            }
        }
    };

    local function updateStaminaRecovery() -- Line: 443
        -- upvalues: Stamina (copy), Sprinting (copy), u58 (ref), u59 (ref), u56 (ref)
        if not (Stamina and Stamina.Parent) then
            return;
        end;

        local Drain = Stamina:FindFirstChild("Drain");

        if not Drain then
            return;
        end;

        Drain.Visible = Sprinting.Stamina > Sprinting.MinStamina;

        if not Drain.Visible then
            return;
        end;

        local timeUntilStaminaRecovers = Sprinting.timeUntilStaminaRecovers;
        local v62;

        if timeUntilStaminaRecovers > 0 then
            v62 = u59 < timeUntilStaminaRecovers;
        else
            v62 = false;
        end;

        u58 = v62;
        u59 = timeUntilStaminaRecovers;
        u56 = timeUntilStaminaRecovers;
    end;

    local function __blendColorSequence(p63: userdata, p64: userdata, p65: number) -- Line: 465
        return ColorSequence.new(p63.Keypoints[1].Value:Lerp(p64.Keypoints[1].Value, p65));
    end;

    local u66 = 0;

    local function renderStaminaRecovery(p67: number) -- Line: 472
        -- upvalues: Stamina (copy), RunService (ref), u10 (copy), u57 (ref), u56 (ref), u58 (ref), u66 (ref), u60 (ref), TweenService (ref), u61 (copy)
        if not (Stamina and Stamina.Parent) then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed stamina bar.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local Drain = Stamina:FindFirstChild("Drain");

        if not Drain then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed background.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local Fill = Drain:FindFirstChild("Fill");

        if not Fill then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed drain image.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        if not u10 then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed center drain image.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local v68 = Fill:FindFirstChildOfClass("UIGradient");

        if not v68 then
            v68 = Instance.new("UIGradient");
            v68.Name = "TransparencyGradient";
            v68.Parent = Fill;
        end;

        local v69 = Drain:FindFirstChildOfClass("UIGradient");

        if not v69 then
            v69 = Instance.new("UIGradient");
            v69.Name = "BackgroundGradient";
            v69.Parent = Drain;
        end;

        u57 = u57 + (u56 - u57) * math.min(p67 * 16, 1);

        if u57 <= 0.001 then
            v68.Transparency = NumberSequence.new(1);

            return;
        end;

        if u58 then
            u66 = u66 + p67;
            u60 = (math.sin(u66 * 3.141592653589793 / 0.75 - 1.5707963267948966) + 1) / 2;
        else
            u60 = math.max(u60 - p67 / 0.75, 0);
            u66 = 0;
        end;

        local Value = TweenService:GetValue(u60, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
        local Idle = u61.Idle;
        local Running = u61.Running;
        v68.Color = ColorSequence.new(Idle.DrainImage.Color3.Keypoints[1].Value:Lerp(Running.DrainImage.Color3.Keypoints[1].Value, Value));
        v69.Color = ColorSequence.new(Idle.Background.Color3.Keypoints[1].Value:Lerp(Running.Background.Color3.Keypoints[1].Value, Value));
        Drain.ImageTransparency = math.lerp(Idle.Background.Transparency, Running.Background.Transparency, Value);
        local Value2 = TweenService:GetValue(math.clamp(u57 / 1, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
        local v70 = Value2 < 0.01 and 0 or Value2;
        local math_clamp_ret = math.clamp(v70, 0, 0.999);
        u10.Size = UDim2.fromScale(v70 / 5, 0.005);
        local NumberSequence_new_ret = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(math_clamp_ret, 0),
            NumberSequenceKeypoint.new(math_clamp_ret, 1),
            NumberSequenceKeypoint.new(1, 1)
        });
        v68.Transparency = NumberSequence_new_ret;
        v69.Transparency = NumberSequence_new_ret;
    end;

    local function updateOverheal() -- Line: 580
        -- upvalues: Humanoid (copy), Health (copy), addDamageEffect (copy), TweenService2 (copy), Health2 (ref)
        local v71 = tonumber(Humanoid:GetAttribute("Overheal"));

        if v71 and v71 <= 0 then
            v71 = nil;
        end;

        if v71 then
            Health.Overheal.Text = v71 and `+ {math.round(v71)}` or "";
            addDamageEffect();

            if not Health.Overheal.Visible then
                Health.Overheal.Visible = true;
                TweenService2:Create(Health.Icon, TweenInfo.new(0.2), {
                    ImageColor3 = Color3.fromRGB(155, 155, 255)
                }):Play();
                TweenService2:Create(Health.Amount, TweenInfo.new(0.2), {
                    TextColor3 = Color3.fromRGB(155, 155, 255)
                }):Play();
                TweenService2:Create(Health.Bar, TweenInfo.new(0.2), {
                    ImageColor3 = Color3.fromRGB(63, 63, 145)
                }):Play();
                TweenService2:Create(Health.Bar.Clipping.Top, TweenInfo.new(0.2), {
                    ImageColor3 = Color3.fromRGB(155, 155, 255)
                }):Play();
            end;
        elseif not v71 then
            if Health.Overheal.Visible then
                Health.Overheal.Visible = false;
                TweenService2:Create(Health.Icon, TweenInfo.new(0.2), {
                    ImageColor3 = script.PlayerInfo.Bars.Health.Icon.ImageColor3
                }):Play();
                TweenService2:Create(Health.Amount, TweenInfo.new(0.2), {
                    TextColor3 = script.PlayerInfo.Bars.Health.Amount.TextColor3
                }):Play();
                TweenService2:Create(Health.Bar, TweenInfo.new(0.2), {
                    ImageColor3 = script.PlayerInfo.Bars.Health.Bar.ImageColor3
                }):Play();
                TweenService2:Create(Health.Bar.Clipping.Top, TweenInfo.new(0.2), {
                    ImageColor3 = script.PlayerInfo.Bars.Health.Bar.Clipping.Top.ImageColor3
                }):Play();
            end;

            task.defer(function() -- Line: 602
                -- upvalues: Humanoid (ref), Health2 (ref)
                if Humanoid.Parent then
                    local v72 = Humanoid.Health - (Humanoid:GetAttribute("FakeDamage") or 0);
                    Health2 = math.clamp(v72, 0, Humanoid.MaxHealth);
                end;
            end);
        end;
    end;

    local u73 = nil;
    local UDim2_fromScale_ret = UDim2.fromScale(1.449, 0.5);
    local UDim2_fromScale_ret2 = UDim2.fromScale(1.449, 0.3);
    local TweenInfo_new_ret = TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
    (function() -- Line: 620, Name: createGearItemIndicatior
        -- upvalues: UDim2_fromScale_ret2 (copy), u7 (copy), TweenService (ref), TweenInfo_new_ret (copy), UDim2_fromScale_ret (copy), u73 (ref), LocalPlayer (copy)
        local u74 = script.HeldItemIndicator:Clone();
        u74.Icon.ImageTransparency = 1;
        u74.Amount.Position = UDim2_fromScale_ret2;
        u74.Amount.TextTransparency = 1;
        u74.Amount.UIStroke.Transparency = 1;
        u74.Parent = u7;

        local function __setIndicator(p75: boolean) -- Line: 628
            -- upvalues: TweenService (ref), u74 (copy), TweenInfo_new_ret (ref), UDim2_fromScale_ret (ref), UDim2_fromScale_ret2 (ref)
            TweenService:Create(u74.Icon, TweenInfo_new_ret, {
                ImageTransparency = p75 and 0 or 1,
                Rotation = p75 and 180 or 0
            }):Play();
            TweenService:Create(u74.Amount, TweenInfo_new_ret, {
                Position = p75 and UDim2_fromScale_ret or UDim2_fromScale_ret2,
                TextTransparency = p75 and 0 or 1
            }):Play();
            TweenService:Create(u74.Amount.UIStroke, TweenInfo_new_ret, {
                Transparency = p75 and 0 or 1
            }):Play();
        end;

        u73 = LocalPlayer:GetAttributeChangedSignal("Gears"):Connect(function() -- Line: 657
            -- upvalues: u7 (ref), LocalPlayer (ref), __setIndicator (copy), u74 (copy)
            if not u7.Parent then
                return;
            end;

            local v76 = LocalPlayer:GetAttribute("Gears") or 0;

            if v76 > 0 then
                __setIndicator(true);
            elseif v76 <= 0 then
                __setIndicator(false);
            end;

            u74.Amount.Text = v76;
        end);
        local function refreshHeldItems()
            local count = LocalPlayer:GetAttribute("Gears");
            if type(count) ~= "number" then
                count = 0;
                for _, container in {LocalPlayer:FindFirstChildOfClass("Backpack"), Character} do
                    if container then for _, tool in container:GetChildren() do if tool:IsA("Tool") then count += 1; end; end; end;
                end;
            end;
            __setIndicator(count > 0);
            u74.Amount.Text = tostring(math.max(0, math.floor(count)));
        end;
        for _, container in {LocalPlayer:FindFirstChildOfClass("Backpack"), Character} do
            if container then
                u8:Connect(container.ChildAdded, refreshHeldItems);
                u8:Connect(container.ChildRemoved, refreshHeldItems);
            end;
        end;
        refreshHeldItems();
    end)();
    u8:Connect(Sprinting.StaminaChanged, updateStaminaBar);
    if Sprinting.TimeUntilStaminaRecoversChange then u8:Connect(Sprinting.TimeUntilStaminaRecoversChange, updateStaminaRecovery); else u8:Connect(RunService.RenderStepped, updateStaminaRecovery); end;
    u8:BindToRenderStep("renderStaminaRecovery", Enum.RenderPriority.First.Value, renderStaminaRecovery);
    u8:Connect(u7.Destroying, function() -- Line: 681
        -- upvalues: u8 (copy), u73 (ref)
        u8:Destroy();

        if u73 then
            u73:Disconnect();
            u73 = nil;
        end;
    end);
    u8:Connect(Humanoid:GetPropertyChangedSignal("Health"), updateHealthBar);
    u8:Connect(Humanoid:GetPropertyChangedSignal("MaxHealth"), updateHealthBar);
    u8:Connect(Humanoid:GetAttributeChangedSignal("FakeDamage"), updateHealthBar);
    u8:Connect(Humanoid:GetAttributeChangedSignal("HardDamage"), function() -- Line: 570, Name: updateHardDamage
        -- upvalues: Humanoid (copy), TweenService2 (copy), Health (copy)
        local v77 = Humanoid:GetAttribute("HardDamage") or 0;

        if v77 > 0 then
            TweenService2:Create(Health.HardDamage.Clipping.Top, TweenInfo.new(1), {
                ImageTransparency = 0.3,
                Size = UDim2.fromScale(v77 / Humanoid.MaxHealth, 1)
            }):Play();

            return;
        end;

        TweenService2:Create(Health.HardDamage.Clipping.Top, TweenInfo.new(1), {
            ImageTransparency = 1,
            Size = UDim2.fromScale(0, 1)
        }):Play();
    end);
    u8:Connect(Humanoid:GetAttributeChangedSignal("Overheal"), updateOverheal);

    for i, v in pairs(u4[u6.Customization.SurvivorInfoDisplayType.Value] or u4.Side) do
        if i == "NamesVisible" then
            u7.CurrentSurvivors:SetAttribute("NamesVisible", v);
        else
            u7.CurrentSurvivors.UIGridLayout[i] = v;
        end;
    end;

    local u78 = nil;

    local function addSurvivor(u79) -- Line: 709
        -- upvalues: u7 (copy), u78 (ref), Character (copy), LocalPlayer (copy), Util (copy)
        if not u79:IsA("Model") then
            return;
        end;

        if not u79:FindFirstChild("Humanoid") then
            return;
        end;

        if not u7.Parent then
            u78:Disconnect();
            u78 = nil;

            return;
        end;

        if not u7:FindFirstChild("CurrentSurvivors") then
            return;
        end;

        local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(u79);

        if PlayerFromCharacter then
            PlayerFromCharacter = PlayerFromCharacter.Name;
        end;

        local u80 = script.SurvivorFrame:Clone();
        u80.Name = u79.Name;
        u80.SurvivorName.Text = u79.Name;
        u80.Username.Text = u79:GetAttribute("Username") or "";
        u80.Parent = u7.CurrentSurvivors;

        if not u7.CurrentSurvivors:GetAttribute("NamesVisible") then
            u80.SurvivorName.Visible = false;
            u80.Username.Visible = false;
        end;

        if Character == u79 then
            u80.Username.Text = `{LocalPlayer.Name} (You)`;
            u80.SurvivorName.TextColor3 = Color3.new(1, 1, 0.75);
            u80.Outline.ImageColor3 = Color3.new(1, 1, 0.25);
            u80.Health.Visible = false;
        end;

        local v81 = game.ReplicatedStorage.Assets.Survivors:FindFirstChild(u79.Name);

        if v81 then
            v81 = require(v81.Config);
        end;

        if v81 and v81.RenderImage then
            u80.SurvivorName.Text = v81.DisplayName or u80.SurvivorName.Text;
            u80.Icon.Image = v81.RenderImage;
        end;

        local v82 = game.ReplicatedStorage.Assets.Skins.Survivors:FindFirstChild(u79.Name);

        if v82 then
            v82 = v82:FindFirstChild((tostring(u79:GetAttribute("SkinName"))));
        end;

        if v82 then
            v82 = require(v82.Config);
        end;

        if v82 and v82.RenderImage then
            u80.Icon.Image = v82.RenderImage;
        end;

        local u83 = {};
        local u84 = false;

        local function trackSurvivorConnection(p85: userdata) -- Line: 759
            -- upvalues: u84 (ref), u83 (copy)
            if u84 then
                p85:Disconnect();

                return;
            end;

            table.insert(u83, p85);
        end;

        u80.Destroying:Once(function() -- Line: 766, Name: cleanSurvivor
            -- upvalues: u84 (ref), u83 (copy)
            u84 = true;

            for _, v in u83 do
                v:Disconnect();
            end;

            table.clear(u83);
        end);
        local u86 = false;

        local function kill() -- Line: 777
            -- upvalues: u86 (ref), u80 (copy), PlayerFromCharacter (copy), u84 (ref), u83 (copy)
            if not u86 and u80.Parent then
                u86 = true;

                if PlayerFromCharacter and not game.Players:FindFirstChild(PlayerFromCharacter) then
                    u80.Health.Text = "LOST";
                    u80.Health.Position = UDim2.fromScale(0.469, 0.735);
                    u80.Health.TextColor3 = Color3.new(0.5, 0.5, 0.5);
                    u80.Outline.ImageColor3 = Color3.new(0.439216, 0.439216, 0.439216);
                    u80.Icon.ImageColor3 = Color3.new(0.2, 0.2, 0.2);
                    u80.Username.TextColor3 = Color3.new(0.2, 0.2, 0.2);
                    u80.SurvivorName.TextColor3 = Color3.new(0.760784, 0.760784, 0.760784);
                else
                    u80.Health.Text = "DEAD";
                    u80.Health.Position = UDim2.fromScale(0.465, 0.735);
                    u80.Outline.ImageColor3 = Color3.new(0.75, 0, 0);
                    u80.Icon.ImageColor3 = Color3.new(1, 0, 0);
                    u80.Username.TextColor3 = Color3.new(1, 0, 0);
                    u80.SurvivorName.TextColor3 = Color3.new(1, 0.5, 0);
                end;
            end;

            u84 = true;

            for _, v in u83 do
                v:Disconnect();
            end;

            table.clear(u83);
        end;

        local Humanoid2 = u79:WaitForChild("Humanoid", 5);

        if Humanoid2 then
            local function updateHP() -- Line: 805
                -- upvalues: Humanoid2 (copy), kill (copy), u80 (copy), u79 (copy), Util (ref)
                if not (Humanoid2 and Humanoid2.Parent) then
                    return kill();
                end;

                local Health3 = u80:FindFirstChild("Health");

                if Health3 then
                    local v87 = Humanoid2.Health / Humanoid2.MaxHealth;
                    local Color3_fromHSV_ret = Color3.fromHSV(v87 / 3, 0.4, 1);
                    local v88 = tonumber(Humanoid2:GetAttribute("Overheal"));

                    if v88 and v88 <= 0 then
                        v88 = nil;
                    else
                        v87 = v87 + (v88 or 0) / Humanoid2.MaxHealth;
                    end;

                    local Attribute = u79:GetAttribute("ShatterpointHP");

                    if Attribute and Attribute <= 0 then
                        Attribute = nil;
                    else
                        v87 = v87 + (Attribute or 0) / Humanoid2.MaxHealth;
                    end;

                    if Util:GetSettingValue("NametagHealthType", game.Players.LocalPlayer) == "Percentage" then
                        Health3.Text = `{math.ceil(v87 * 100)}%`;
                    else
                        Health3.Text = `{math.ceil(Humanoid2.Health + (v88 or 0) + (Attribute or 0))}HP`;
                    end;

                    if v88 then
                        Health3.TextColor3 = Color3.fromRGB(155, 155, 255);
                    elseif Attribute then
                        Health3.TextColor3 = Color3.fromRGB(221, 49, 172);
                    else
                        Health3.TextColor3 = Color3_fromHSV_ret;
                    end;

                    if Humanoid2.Health <= 0 then
                        kill();
                    end;
                end;
            end;

            updateHP();
            local v89 = Humanoid2:GetPropertyChangedSignal("Health"):Connect(updateHP);

            if u84 then
                v89:Disconnect();
            else
                table.insert(u83, v89);
            end;

            local v90 = Humanoid2:GetAttributeChangedSignal("Overheal"):Connect(updateHP);

            if u84 then
                v90:Disconnect();
            else
                table.insert(u83, v90);
            end;

            local v91 = u79:GetAttributeChangedSignal("ShatterpointHP"):Connect(updateHP);

            if u84 then
                v91:Disconnect();
            else
                table.insert(u83, v91);
            end;
        end;

        local v94 = u79.AncestryChanged:Connect(function(p92, p93) -- Line: 856
            -- upvalues: kill (copy)
            if not p93 then
                kill();
            end;
        end);

        if u84 then
            v94:Disconnect();
        else
            table.insert(u83, v94);
        end;

        local Humanoid3 = u79:WaitForChild("Humanoid", 15);

        if Humanoid3 then
            local v95 = Humanoid3.Died:Once(kill);

            if u84 then
                v95:Disconnect();
            else
                table.insert(u83, v95);
            end;
        end;
    end;

    u78 = u8:Connect(workspace.Players.Survivors.ChildAdded, addSurvivor);

    for _, child in workspace.Players.Survivors:GetChildren() do
        addSurvivor(child);
    end;

    local function toggleInfo(p96) -- Line: 871
        -- upvalues: LocalPlayer (copy), Character (copy), GhostTag (ref), __initializeCenterStaminaCounter (copy), u7 (copy), u9 (copy), u10 (copy), Util (copy), u27 (ref), u24 (copy), RunService (ref), u25 (copy), u6 (copy)
        local Initializer = require(game.ReplicatedStorage.Initializer);
        local SidebarHandler = Initializer.PlayerSystems.SidebarHandler;
        local PlayerList = Initializer.Modules.PlayerList;
        local ServerList = Initializer.PlayerSystems.ServerList;
        local EventBar = LocalPlayer.PlayerGui.MainUI:FindFirstChild("EventBar");
        local v97 = p96 or Character.Parent;
        local v98 = Character:HasTag(GhostTag);

        if v97 == workspace.Players.Spectating and not v98 then
            if u27 then
                u27 = false;
                u24:Clean();
                RunService:UnbindFromRenderStep(u25);
            end;

            u7.Visible = false;
            if EventBar then EventBar.Visible = true; end;
            if ServerList then ServerList:__reinstateState(); end;
            SidebarHandler:ToggleSidebarButtons(true);
            PlayerList:TogglePlayerList(true, true);
        else
            __initializeCenterStaminaCounter();
            u7.Visible = not v98;

            if v98 then
                u9.Visible = true;
                u10.Visible = true;
            end;

            if EventBar then EventBar.Visible = false; end;
            Util:CreateTooltip();
            require(game.ReplicatedStorage.Modules.PlayerList.Profile):ShowTooltip();
            if ServerList then ServerList:__resetAllState(); end;
            SidebarHandler:ToggleSidebarButtons(v98);
            PlayerList:TogglePlayerList(v98, true);
        end;

        local CurrentSurvivors = u7.CurrentSurvivors;
        local v99 = u6.Customization.SurvivorInfoEnabled.Value and not Character:HasTag(GhostTag);
        CurrentSurvivors.Visible = v99;
    end;

    toggleInfo();
    u8:Connect(Character.AncestryChanged, function(p100, p101) -- Line: 911
        -- upvalues: toggleInfo (copy)
        toggleInfo(p101);
    end);
    u8:Connect(CollectionService:GetInstanceAddedSignal(GhostTag), function(p102: userdata) -- Line: 916
        -- upvalues: Character (copy), toggleInfo (copy)
        if p102 == Character then
            toggleInfo();
        end;
    end);
    task.spawn(function() -- Line: 923
        -- upvalues: Humanoid (copy), updateBar (copy), Health (copy), addDamageEffect (copy), updateStaminaBar (copy)
        local v103 = Humanoid:GetAttribute("FakeDamage") or 0;
        updateBar(Health, Humanoid.Health <= 0 and 0 or math.clamp(Humanoid.Health - v103, 1, Humanoid.MaxHealth), Humanoid.MaxHealth);
        addDamageEffect();
        updateStaminaBar();
    end);
end;

function u1.Destroy(p104) -- Line: 931
    -- upvalues: u1 (copy)
    if u1._trove then
        u1._trove:Clean();
        u1._trove = nil;
    end;

    if u1.UI then
        u1.UI:Destroy();
    end;
end;

return u1;]==========]
targets[ [==========[ReplicatedStorage/Systems/Player/UI/Menus/Inventory]==========] ]=put([==========[ReplicatedStorage/Systems/Player/UI/Menus/Inventory]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Systems/Player/UI/Menus/Inventory]==========] ].Source=[==========[local t1 = {}
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Gradients = require(game.ReplicatedStorage.Assets.Meta.Gradients)
local ShopSale = require(game.ReplicatedStorage.Modules.CombatMenuCompat.ShopSale)
local TweenService = game:GetService("TweenService")
local t2 = {
	"Dev",
	"BLUU",
	"Halloween",
	"Christmas",
	"ExclusiveText",
	"Exclusive",
	"SpecialText",
	"Special",
	"Uncommon",
	"Epic",
	"Legendary"
}

function t1.SwitchTab(_, p2, p3) -- line: 38
	-- upvalues: t1 (copy)
	if p2 == t1.LastTab and not p3 then
		return
	end

	local Menu = t1.InventoryMenu.Menu
	local InfoContainer = Menu.InventoryRoot.InfoContainer
	local SideContainer = Menu.InventoryRoot.SideContainer
	local InventoryContainer = Menu.InventoryRoot.InventoryContainer
	local Topbar = InventoryContainer.Topbar
	local Searchbar = Topbar.Searchbar

	if t1.InventoryMenu.Menu.Visible and not p3 then
		require(game.ReplicatedStorage.Modules.Sounds):Play("select")
	end

	game.TweenService:Create(SideContainer, TweenInfo.new(0.4), {
		Size = UDim2.fromScale(0, 1)
	}):Play()
	game.TweenService:Create(InfoContainer, TweenInfo.new(0.4), {
		Size = UDim2.fromScale(0, 1)
	}):Play()
	game.TweenService:Create(InventoryContainer, TweenInfo.new(0.4), {
		Size = UDim2.fromScale(0.7, 1)
	}):Play()
	InventoryContainer.Contents.UIPadding.PaddingTop = UDim.new(0, workspace.CurrentCamera.ViewportSize.Y / 40)

	for _, child in pairs(Topbar:GetChildren()) do
		if child:IsA("ImageButton") then
			game.TweenService:Create(child, TweenInfo.new(0.25), {
				ImageColor3 = p2 == child.Name and Color3.new(1, 1, 1) or Color3.new()
			}):Play()
			game.TweenService:Create(child.Title, TweenInfo.new(0.25), {
				TextColor3 = p2 == child.Name and Color3.new() or Color3.new(1, 1, 1)
			}):Play()
		end
	end

	for _, child in pairs(InventoryContainer.Contents:GetChildren()) do
		if child:IsA("GuiObject") or child:IsA("Folder") then
			child.Parent = nil
		end
	end

	local v20 = (workspace:GetAttribute("ForcedServerGamemode") == "Randomizer" and script.RandomizerTabs or script.Tabs):FindFirstChild((tostring(t1.LastTab)))
	local v21 = v20 and require(v20)

	if v21 and v21.Selected then
		v21:Deselected(Menu)
	end

	local v22 = t1.__tabsData[p2]

	if v22 then
		for _, v in pairs(v22) do
			local Container = v:FindFirstChild("Container")
			local v26 = Container and Container:FindFirstChild("Title")

			if v:IsA("GuiObject") then
				v.Visible = not v26 or (Searchbar.TextBox.Text == "" or string.find(v26.Text:lower(), Searchbar.TextBox.Text:lower()))
			end

			v.Parent = InventoryContainer.Contents
		end
	end

	local p2_2 = (workspace:GetAttribute("ForcedServerGamemode") == "Randomizer" and script.RandomizerTabs or script.Tabs):FindFirstChild(p2)
	local v28 = p2_2 and require(p2_2)

	if v28 and v28.Selected then
		v28:Selected(Menu)
	end

	t1.LastTab = p2
end
function t1.SetupFavoriteStar(_: {[any]: any}, p4, b1: boolean, n1: number, p5: ((...any) -> ...any)) -- line: 110
	-- upvalues: TweenService (copy)
	local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
	local Favorite = p4.Container.Favorite
 t1.__favoriteConnections=t1.__favoriteConnections or setmetatable({},{__mode="k"})
 local previous=t1.__favoriteConnections[Favorite]
 if previous then previous:Disconnect()end
	local v37 = math.clamp(n1, -499999999, 499999999)

	local function refresh() -- line: 115
		-- upvalues: Favorite (copy), b1 (ref), p4 (copy), v37 (copy)
		Favorite.Image = not b1 and "rbxassetid://124616983330179" or "rbxassetid://109991111422732"
		p4.LayoutOrder = if not b1 then v37 else v37 - 1000000000
	end

	t1.__favoriteConnections[Favorite]=Favorite.MouseButton1Click:Connect(function() -- line: 120
		-- upvalues: b1 (ref), Favorite (copy), p4 (copy), v37 (copy), TweenService (copy), Sounds (copy), p5 (copy)
		b1 = not b1
		Favorite.Image = not b1 and "rbxassetid://124616983330179" or "rbxassetid://109991111422732"
		p4.LayoutOrder = if not b1 then v37 else v37 - 1000000000

		local v102 = not b1 and 0 or 360
		local v103 = math.abs(v102 - Favorite.Rotation) * 0.5 / 360

		TweenService:Create(Favorite, TweenInfo.new(v103, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Rotation = v102
		}):Play()

		local v104 = not b1 and "rbxassetid://123918163549718" or "rbxassetid://72021954943640"

		if v104 ~= "" then
			Sounds:Play(v104)
		end

		p5(b1)
	end)
	Favorite.Active = true
	Favorite.Visible = true
	Favorite.Rotation = not b1 and 0 or 360
	Favorite.Image = not b1 and "rbxassetid://124616983330179" or "rbxassetid://109991111422732"
	p4.LayoutOrder = if not b1 then v37 else v37 - 1000000000
end
function t1.GetCardOrder(_: {[any]: any}, t5: {[any]: any}) -- line: 143
	local t6 = {}

	for _, v43 in t5 do
		local ok, result = pcall(require, v43:FindFirstChild("Config"))
		local v46 = if not ok or typeof(result) ~= "table" then {} else result

		table.insert(t6, {
			Folder = v43,
			Price = tonumber(v46.Price) or 1000,
			DisplayName = string.lower((tostring(v46.DisplayName or v43.Name))),
			Name = v43.Name
		})
	end

	table.sort(t6, function(p6, p7) -- line: 158
		if p6.Price ~= p7.Price then
			return p6.Price < p7.Price
		end

		if p6.DisplayName ~= p7.DisplayName then
			return p6.DisplayName < p7.DisplayName
		end

		return p6.Name < p7.Name
	end)

	local t7 = {}

	for v48, v49 in t6 do
		t7[v49.Folder] = v48
	end

	return function(p8) -- line: 173
		-- upvalues: t7 (copy), t6 (copy)
		return t7[p8] or #t6 + 1
	end
end
function t1.Start(_) -- line: 178
	-- upvalues: DataHandler (copy), t1 (copy), ShopSale (copy), Gradients (copy), t2 (copy)
	local EventHandlerClient = require(game.ReplicatedStorage.Modules.EventHandlerClient)
	local Info = EventHandlerClient:GetInfo()

	if not Info then
		EventHandlerClient.onEventInfoGiven:Wait()
		Info = EventHandlerClient:GetInfo()
	end

	local LocalPlayer = game.Players.LocalPlayer
	local v54 = DataHandler:ReadPath("Equipped")
	local v55 = DataHandler:ReadPath("Purchased")
	local Initializer = require(game.ReplicatedStorage.Initializer)
	local Network = require(game.ReplicatedStorage.Modules.Network)
	local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
	local TextService = game:GetService("TextService")
	local UserInputService = game:GetService("UserInputService")

	t1.InventoryMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("Inventory", script.InventoryScreen)

	local Menu = t1.InventoryMenu.Menu
	local SideContainer = Menu.InventoryRoot.SideContainer
	local InfoContainer = Menu.InventoryRoot.InfoContainer
	local SkinsContainer = Menu.InventoryRoot.SkinsContainer
	local InventoryContainer = Menu.InventoryRoot.InventoryContainer
	local EquipContainer = SideContainer.EquipContainer
	local Topbar = InventoryContainer.Topbar
	local Searchbar = Topbar.Searchbar

	local function updateCanvasSize(p10) -- line: 209
		p10.CanvasSize = UDim2.fromScale(1, 0)

		if p10.AbsoluteCanvasSize.Y > p10.AbsoluteWindowSize.Y then
			p10.CanvasSize = UDim2.new(1, 0, 0, p10.AbsoluteCanvasSize.Y * 1.05)
		end
	end

	InventoryContainer.Contents.ChildAdded:Connect(function() -- line: 218
		-- upvalues: InventoryContainer (copy)
		local Contents = InventoryContainer.Contents

		Contents.CanvasSize = UDim2.fromScale(1, 0)

		if Contents.AbsoluteCanvasSize.Y > Contents.AbsoluteWindowSize.Y then
			Contents.CanvasSize = UDim2.new(1, 0, 0, Contents.AbsoluteCanvasSize.Y * 1.05)
		end
	end)
	InventoryContainer.Contents.ChildRemoved:Connect(function() -- line: 219
		-- upvalues: InventoryContainer (copy)
		local Contents = InventoryContainer.Contents

		Contents.CanvasSize = UDim2.fromScale(1, 0)

		if Contents.AbsoluteCanvasSize.Y > Contents.AbsoluteWindowSize.Y then
			Contents.CanvasSize = UDim2.new(1, 0, 0, Contents.AbsoluteCanvasSize.Y * 1.05)
		end
	end)
	InventoryContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() -- line: 220
		-- upvalues: InventoryContainer (copy)
		local Contents = InventoryContainer.Contents

		Contents.CanvasSize = UDim2.fromScale(1, 0)

		if Contents.AbsoluteCanvasSize.Y > Contents.AbsoluteWindowSize.Y then
			Contents.CanvasSize = UDim2.new(1, 0, 0, Contents.AbsoluteCanvasSize.Y * 1.05)
		end
	end)
	SkinsContainer.Contents.ChildAdded:Connect(function() -- line: 221
		-- upvalues: SkinsContainer (copy)
		local Contents = SkinsContainer.Contents

		Contents.CanvasSize = UDim2.fromScale(1, 0)

		if Contents.AbsoluteCanvasSize.Y > Contents.AbsoluteWindowSize.Y then
			Contents.CanvasSize = UDim2.new(1, 0, 0, Contents.AbsoluteCanvasSize.Y * 1.05)
		end
	end)
	SkinsContainer.Contents.ChildRemoved:Connect(function() -- line: 222
		-- upvalues: SkinsContainer (copy)
		local Contents = SkinsContainer.Contents

		Contents.CanvasSize = UDim2.fromScale(1, 0)

		if Contents.AbsoluteCanvasSize.Y > Contents.AbsoluteWindowSize.Y then
			Contents.CanvasSize = UDim2.new(1, 0, 0, Contents.AbsoluteCanvasSize.Y * 1.05)
		end
	end)
	SideContainer.Size = UDim2.fromScale(0, 1)
	SideContainer.Visible = false
	t1.InventoryMenu.Toggled:Connect(function(_) -- line: 231
		-- upvalues: t1 (copy), EquipContainer (copy), SideContainer (copy), InfoContainer (copy), SkinsContainer (copy), InventoryContainer (copy)
		t1:SwitchTab(t1.LastTab or "Killers", true)
		game.TweenService:Create(EquipContainer.Buttons.ViewSkins.Inverted, TweenInfo.new(0.25), {
			ImageTransparency = 1
		}):Play()
		game.TweenService:Create(EquipContainer.Buttons.ViewInfo.Inverted, TweenInfo.new(0.25), {
			ImageTransparency = 1
		}):Play()
		game.TweenService:Create(SideContainer, TweenInfo.new(0.4), {
			Size = UDim2.fromScale(0, 1)
		}):Play()
		game.TweenService:Create(InfoContainer, TweenInfo.new(0.4), {
			Size = UDim2.fromScale(0, 1)
		}):Play()
		game.TweenService:Create(SkinsContainer, TweenInfo.new(0.4), {
			Size = UDim2.fromScale(0, 1)
		}):Play()
		game.TweenService:Create(InventoryContainer, TweenInfo.new(0.4), {
			Size = UDim2.fromScale(0.7, 1)
		}):Play()
		task.delay(0.25, function() -- line: 239
			-- upvalues: InventoryContainer (copy)
			InventoryContainer.Visible = true
		end)
	end)

	local function giveDevKillers() -- line: 245
		-- upvalues: LocalPlayer (copy), DataHandler (copy)
		if workspace:GetAttribute("ServerType") == "VIP" and LocalPlayer:GetAttribute("VIP") then
			local v115 = DataHandler:Get(LocalPlayer, 1)

			if not v115 then
				return
			end

			for _, v in ipairs(require(game.ReplicatedStorage.Modules.Schematics.VIPKillersSchematic)) do
				if v.Type and v.Name then
					local vType = v115.Purchased:FindFirstChild(v.Type)
					local vType2 = game.ReplicatedStorage.Assets:FindFirstChild(v.Type)

					if not vType2 or not vType then
						warn(`[{ script }]: Could not find folder for item type { v.Type } in { (if vType2 then `{ LocalPlayer.Name }'s PlayerData` else "Assets") }`)
					elseif not vType2:FindFirstChild(v.Name, true) then
						warn(`[{ script }]: Could not find folder for item { v.Name }`)
					elseif not vType:FindFirstChild(v.Name) then
						local NumberValue = Instance.new("NumberValue")

						NumberValue:SetAttribute("Temp", true)
						NumberValue.Name = v.Name
						NumberValue.Parent = vType
					end
				end
			end
		end
	end
	local function addUIThingies(p12) -- line: 278
		-- upvalues: Sounds (copy)
		if (p12:IsA("TextButton") or p12:IsA("ImageButton")) and not p12:GetAttribute("SFXImplemented") then
			p12:SetAttribute("SFXImplemented", true)
			p12.MouseEnter:Connect(function() -- line: 282
				-- upvalues: Sounds (copy)
				Sounds:Play("hover")
			end)
			p12.MouseLeave:Connect(function() -- line: 286
				-- upvalues: Sounds (copy)
				Sounds:Play("hoverEnd")
			end)

			if p12.Parent.Name ~= "Topbar" then
				p12.MouseButton1Click:Connect(function() -- line: 291
					-- upvalues: Sounds (copy)
					Sounds:Play("select")
				end)
			end
		end
	end

	for _, descendant in pairs(Menu:GetDescendants()) do
		addUIThingies(descendant)
	end

	Menu.DescendantAdded:Connect(addUIThingies)

	local Util = require(game.ReplicatedStorage.Modules.Util)

	Util:CreateMoneyDisplay(InventoryContainer.Money)

	local u75 = nil
	local v76 = DataHandler:ReadPath("Equipped")

	for _, v78 in {
		"Survivor",
		"Killer"
	} do
		v76[v78].Changed:Connect(function(property: string) -- line: 308
			-- upvalues: u75 (ref)
			if property ~= u75 then
				u75 = nil
			end
		end)
	end

	local v79 = workspace:GetAttribute("ForcedServerGamemode") == "Randomizer"

	EquipContainer.Equip.MouseButton1Click:Connect(function() -- line: 315
		-- upvalues: v79 (copy), t1 (copy), u75 (ref), Network (copy)
		if v79 then
			return
		end

		if not t1.CurrentlySelected or u75 == t1.CurrentlySelected.Name then
			return
		end

		u75 = t1.CurrentlySelected.Name
		Network:FireServerConnection("EquipState", "REMOTE_EVENT", t1.CurrentlySelected, true)
	end)

	local function promptPurchaseConfirmation(p13) -- line: 328
		-- upvalues: t1 (copy), Menu (copy), Info (ref), ShopSale (copy), v55 (copy), Network (copy)
		local v124 = p13 and p13:FindFirstChild("Config") or t1.CurrentlySelected and (t1.CurrentlySelected:FindFirstChild("Config") or t1.CurrentlySelected:IsA("ModuleScript") and t1.CurrentlySelected)
		local v125 = v124 and require(v124)

		if v125 and not Menu:FindFirstChild("ConfirmPurchase") then
			local v126 = Info[`{ v125.CurrencyType }_Server`]
			local FinalPrice = ShopSale.GetAssetPrice(p13 or t1.CurrentlySelected, v125, workspace:GetServerTimeNow()).FinalPrice
			local clone = script.Templates.ConfirmPurchase:Clone()

			clone.Size = UDim2.fromScale(0.3, 0)

			local function updateTitleText() -- line: 337
				-- upvalues: v126 (copy), FinalPrice (ref), clone (copy), v125 (copy)
				local v200 = v126 and `{ tostring(FinalPrice) } { v126.CurrencyName }` or if not (FinalPrice <= 0) then `{ tostring(FinalPrice) }$` else "FREE"

				clone.Title.Text = `Are you sure you would like to purchase <b><font color="rgb(255,255,255)">{ tostring(v125.DisplayName) }</font></b> for <b><font color="rgb(255,255,255)">{ v200 }</font></b>?`
			end

			local v130 = v126 and `{ tostring(FinalPrice) } { v126.CurrencyName }` or if not (FinalPrice <= 0) then `{ tostring(FinalPrice) }$` else "FREE"

			clone.Title.Text = `Are you sure you would like to purchase <b><font color="rgb(255,255,255)">{ tostring(v125.DisplayName) }</font></b> for <b><font color="rgb(255,255,255)">{ v130 }</font></b>?`
			clone.Parent = Menu
			game.TweenService:Create(clone, TweenInfo.new(0.3), {
				Size = UDim2.fromScale(0.3, 0.3)
			}):Play()

			if p13 and not v55.Killers:FindFirstChild((tostring(t1.CurrentlySelected))) and not v55.Survivors:FindFirstChild((tostring(t1.CurrentlySelected))) then
				clone.Disclaimer.Text = "DISCLAIMER:\nYou don't own this character yet.\nWhatever you're trying to do right now is dumb."
			elseif v125.DisclaimerText then
				clone.Disclaimer.Text = `DISCLAIMER:\n{ tostring(v125.DisclaimerText) }`
			end

			local u131 = false
			local u132 = false
			local YesTitle = clone.Buttons.Yes.Title
			local v134 = p13 or t1.CurrentlySelected

			clone.Buttons.Yes.MouseButton1Click:Connect(function() -- line: 358
				-- upvalues: u131 (ref), YesTitle (copy), Network (copy), v134 (copy), FinalPrice (ref), u132 (ref), clone (copy), v126 (copy), v125 (copy)
				if not u131 then
					u131 = true
					YesTitle.Text = "..."

					local v201 = Network:FireServerConnection("PurchaseContent", "REMOTE_FUNCTION", v134, FinalPrice)

					if v201.Status == "success" then
						YesTitle.Text = "Bought!"
						task.wait(0.5)

						if not u132 then
							u132 = true
							game.TweenService:Create(clone, TweenInfo.new(0.3), {
								Size = UDim2.fromScale(0.3, 0)
							}):Play()
							game.Debris:AddItem(clone, 0.3)
						end

						return
					end

					if v201.Status == "poor" then
						YesTitle.Text = "Insufficient funds!"
					elseif v201.Status == "alreadyBought" then
						YesTitle.Text = "Already owned! (You were not charged)"
					elseif v201.Status == "rateLimited" then
						YesTitle.Text = "Ratelimited! (You were not charged)"
					elseif v201.Status == "failed" then
						YesTitle.Text = "Something went wrong... (You were not charged)"
					elseif v201.Status == "priceChanged" then
						YesTitle.Text = "Price changed! (You were not charged)"
						FinalPrice = v201.Price

						local v202 = v126 and `{ tostring(FinalPrice) } { v126.CurrencyName }` or if not (FinalPrice <= 0) then `{ tostring(FinalPrice) }$` else "FREE"

						clone.Title.Text = `Are you sure you would like to purchase <b><font color="rgb(255,255,255)">{ tostring(v125.DisplayName) }</font></b> for <b><font color="rgb(255,255,255)">{ v202 }</font></b>?`
					end

					task.delay(0.5, function() -- line: 392
						-- upvalues: u131 (ref), YesTitle (copy)
						u131 = false
						YesTitle.Text = "Yes"
					end)
				end
			end)
			clone.Buttons.No.MouseButton1Click:Connect(function() -- line: 400
				-- upvalues: u132 (ref), clone (copy)
				if not u132 then
					u132 = true
					game.TweenService:Create(clone, TweenInfo.new(0.3), {
						Size = UDim2.fromScale(0.3, 0)
					}):Play()
					game.Debris:AddItem(clone, 0.3)
				end
			end)
		end
	end

	EquipContainer.Purchase.MouseButton1Click:Connect(promptPurchaseConfirmation)

	local function updateEquips(p14) -- line: 413
		-- upvalues: InventoryContainer (copy), SkinsContainer (copy), v54 (copy), t1 (copy)
		for _, v in pairs({
			InventoryContainer.Contents,
			SkinsContainer.Contents
		}) do
			for _, child in pairs(v:GetChildren()) do
				if child:IsA("GuiObject") and not child:GetAttribute("IgnoreEquipUpdate") then
					local v140 = false

					for _, descendant in pairs(v54:GetDescendants()) do
						if not descendant:IsA("ValueBase") or descendant.Value ~= child.Name then
							continue
						end

						local v143 = t1.CurrentlySelected and t1.CurrentlySelected.Name or "NONE"

						if (descendant.Parent.Name ~= "Skins" or v143 == descendant.Name) and descendant.Parent.Name == "Skins" == (v == SkinsContainer.Contents) then
							local EquipSlot = child:GetAttribute("EquipSlot")

							if EquipSlot and EquipSlot ~= descendant.Name then
								continue
							end

							v140 = true

							break
						end
					end

					if v140 and child.Container.Equipped.ImageTransparency ~= 0 then
						if p14 then
							child.Container.Equipped.ImageTransparency = 0
						else
							game.TweenService:Create(child.Container.Equipped, TweenInfo.new(0.125), {
								ImageTransparency = 0
							}):Play()
						end
					elseif not v140 and child.Container.Equipped.ImageTransparency ~= 1 then
						game.TweenService:Create(child.Container.Equipped, TweenInfo.new(0.125), {
							ImageTransparency = 1
						}):Play()
					end
				end
			end
		end
	end

	local u82 = nil

	local function loadActorInfo(p15) -- line: 458
		-- upvalues: u82 (ref), InfoContainer (copy), Menu (copy), LocalPlayer (copy), UserInputService (copy), TextService (copy), Util (copy)
		if p15 ~= u82 then
			u82 = p15

			local Templates = script.Templates
			local t8 = {}

			for _, child in pairs(InfoContainer.Contents:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end

			for k, v in pairs(p15 or {}) do
				local Frame = Instance.new("Frame")

				Frame.Name = "Content"
				Frame.BackgroundTransparency = 1
				Frame.Size = UDim2.fromScale(1, 0)
				Frame.AutomaticSize = Enum.AutomaticSize.Y
				Frame.LayoutOrder = k
				Frame.Parent = InfoContainer.Contents

				local UIListLayout = Instance.new("UIListLayout")

				UIListLayout.Padding = UDim.new(0, 10)
				UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				UIListLayout.Parent = Frame

				local _ = workspace.CurrentCamera.ViewportSize.Y

				for k2, v2 in pairs(v) do
					if k2 == "Separator" then
						local clone = Templates.Seperator:Clone()

						clone.Title.Text = tostring(v2)
						clone.Parent = Frame
					elseif k2 == "Header" then
						local clone = Templates.Header:Clone()

						clone.Text = tostring(v2)
						clone.Parent = Frame
					elseif k2 == "Quote" then
						local clone = Templates.Quote:Clone()

						clone.Text = tostring(v2)
						clone.Parent = Frame
					elseif k2 == "Text" then
						local clone = Templates.TextContainer:Clone()

						clone.Title.MaxVisibleGraphemes = 0
						clone.Title.Text = tostring(v2)
						clone.Image.Image = tostring(v.Image)
						clone.Image.Visible = v.Image
						clone.Parent = Frame
						table.insert(t8, clone.Title)
						game.TweenService:Create(clone.Title, TweenInfo.new(5, Enum.EasingStyle.Quint), {
							MaxVisibleGraphemes = #clone.Title.Text + 10
						}):Play()
					end
				end
			end

			task.spawn(function() -- line: 526
				-- upvalues: p15 (copy), u82 (ref), Menu (copy), InfoContainer (copy), LocalPlayer (copy), UserInputService (copy), t8 (copy), TextService (copy), Util (copy)
				local t9 = {}

				local function addStatus(p16) -- line: 529
					-- upvalues: addStatus (copy), t9 (copy)
					if p16:IsA("Folder") then
						for _, child in pairs(p16:GetChildren()) do
							addStatus(child)
						end

						return
					end

					if p16:IsA("ModuleScript") then
                        local ok, lib = pcall(require, p16)
                        if ok and type(lib) == "table" and type(lib.Data) == "table" then
                            t9[p16.Name] = lib.Data.Description or "???"
                        elseif not ok then
                            warn("[Inventory status tooltip] " .. p16:GetFullName() .. ": " .. tostring(lib))
                        end
					end
				end

				addStatus(game.ReplicatedStorage.Modules.StatusEffects)

				local v205 = nil
				local g241 = nil

				while task.wait() and p15 and u82 == p15 do
					if Menu.Visible and InfoContainer.Size.X.Scale >= 0.5 and LocalPlayer.Character and tostring(LocalPlayer.Character.Parent) == "Spectating" then
						local v206 = UserInputService:GetMouseLocation() - game.GuiService:GetGuiInset()
						local v207 = false

						for _, v in pairs(t8) do
							if v207 then
								break
							end

							local AbsolutePosition = v.AbsolutePosition
							local AbsoluteSize = v.AbsoluteSize

							if v206.X >= AbsolutePosition.X and v206.X <= AbsolutePosition.X + AbsoluteSize.X and v206.Y >= AbsolutePosition.Y and v206.Y <= AbsolutePosition.Y + AbsoluteSize.Y then
								local v212 = v.Text:gsub("<.->", "")
								local vFont = v.Font
								local vTextSize = v.TextSize
								local AbsoluteSizeX = AbsoluteSize.X
								local parts = v212:split("\n")
								local t10 = {}

								for _, v3 in ipairs(parts) do
									local parts2 = v3:split(" ")
									local t11 = {}
									local n2 = 0

									for _, v4 in ipairs(parts2) do
										local TextSize = TextService:GetTextSize(v4, vTextSize, vFont, Vector2.new(AbsoluteSizeX, 1e999))
										local X = TextService:GetTextSize(" ", vTextSize, vFont, Vector2.new(AbsoluteSizeX, 1e999)).X

										if AbsoluteSizeX < n2 + TextSize.X then
											table.insert(t10, t11)
											t11 = {}
											n2 = 0
										end

										table.insert(t11, v4)
										n2 = n2 + TextSize.X + X
									end

									if #t11 > 0 then
										table.insert(t10, t11)
									end
								end

								local Y = TextService:GetTextSize("Test", vTextSize, vFont, Vector2.new(AbsoluteSizeX, 1e999)).Y
								local n3 = 0

								for _, v5 in ipairs(t10) do
									if v207 then
										break
									end

									local v231 = AbsolutePosition.Y + n3
									local v232 = v231 + Y

									if v231 <= v206.Y and v232 >= v206.Y then
										local n4 = 0

										for _, v6 in ipairs(v5) do
											local TextSize = TextService:GetTextSize(v6, vTextSize, vFont, Vector2.new(AbsoluteSizeX, 1e999))
											local v237 = AbsolutePosition.X + n4
											local v238 = v237 + TextSize.X

											if v237 <= v206.X and v238 >= v206.X then
												local _ = game.ReplicatedStorage.Modules.StatusEffects
												local v240 = t9[v6]

												if not v240 then
													g241 = true
												end

												if not g241 then
													v207 = true
													v205 = Util:CreateTooltip(v240)
													g241 = true
												end
											end

											if g241 then
												break
											end

											if g241 then
												break
											end

											local X = TextService:GetTextSize(" ", vTextSize, vFont, Vector2.new(AbsoluteSizeX, 1e999)).X

											n4 = n4 + TextSize.X + X
										end

										if not g241 then
											if not g241 then
												break
											end
										end
									end

									if g241 then
										break
									end

									if g241 then
										break
									end

									n3 += Y
								end
							end

							g241 = false
						end

						if not v207 then
							v205 = Util:CreateTooltip()
						end
					elseif v205 then
						v205 = Util:CreateTooltip()
					end
				end
			end)
		end
	end
	local function loadActorSkins(p17) -- line: 651
		-- upvalues: SkinsContainer (copy), t1 (copy), Network (copy), updateEquips (copy), DataHandler (copy), Gradients (copy), t2 (copy), Util (copy), Sounds (copy)
		if p17 then
			for _, child in pairs(SkinsContainer.Contents:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end

			local v164 = t1.CurrentlySelected and t1.CurrentlySelected:FindFirstChild("Config")
			local v165 = v164 and require(v164)

			SkinsContainer.TitleDisplay.Title.Text = `{ v165.DisplayName or tostring(p17.Name) } Skins`

			local clone = script.Templates.CardTemplate:Clone()
			local Container = clone.Container

			clone.Name = "Randomized"
			clone.LayoutOrder = -2147483648
			clone.Parent = SkinsContainer.Contents

			local v168 = p17.Parent.Name ~= "Killers" and "rbxassetid://71383130474277" or "rbxassetid://87788475665792"

			Container.CharacterRender.Image = v168
			Container.CharacterRender.BackgroundTransparency = 0
			Container.CharacterRender.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			Container.CharacterRender.ImageColor3 = Color3.fromRGB(255, 255, 255)
			Container.Title.Text = "Randomized"
			Container.MouseEnter:Connect(function() -- line: 678
				-- upvalues: Container (copy)
				game.TweenService:Create(Container, TweenInfo.new(0.25), {
					Size = UDim2.fromScale(1.05, 1.05)
				}):Play()
			end)
			Container.MouseLeave:Connect(function() -- line: 682
				-- upvalues: Container (copy)
				game.TweenService:Create(Container, TweenInfo.new(0.25), {
					Size = UDim2.fromScale(1, 1)
				}):Play()
			end)
			Container.Interact.MouseButton1Click:Connect(function() -- line: 686
				-- upvalues: Network (copy), p17 (copy), Container (copy)
				Network:FireServerConnection("EquipState", "REMOTE_EVENT", `RandomizedSkin/{ p17.Name }`, Container.Equipped.ImageTransparency > 0.5)
			end)
			updateEquips(true)

			local p17Name = DataHandler:ReadPath("Favorites/Skins"):FindFirstChild(p17.Name)
			local t12 = {}
			local Skins = DataHandler:ReadPath("Purchased").Skins

			for _, child in p17:GetChildren() do
				if Skins:FindFirstChild(child.Name, true) then
					table.insert(t12, child)
				end
			end

			local CardOrder = t1:GetCardOrder(t12)

			for _, child in pairs(p17:GetChildren()) do
				if DataHandler:ReadPath("Purchased").Skins:FindFirstChild(child.Name, true) then
					local Config = require(child.Config)
					local clone2 = script.Templates.CardTemplate:Clone()
					local Container2 = clone2.Container

					clone2.Name = child.Name

					local v180 = CardOrder(child)

					clone2.Parent = SkinsContainer.Contents
					Container2.CharacterRender.Image = Config.RenderImage or "rbxassetid://13373279056"
					Container2.Title.Text = tostring(Config.DisplayName)

					local Rarity = Config.Rarity

					if Rarity then
						local ok, result = pcall(Gradients[Rarity], Container2)

						if not ok then
							warn(`[{ script:GetFullName() }]: Failed to apply gradient for skin: { child.Name }/{ Rarity }, got: { result }`)
						end
					else
						for _, v185 in t2 do
							local v186 = Gradients[v185]

							if Config[v185] and v186 then
								local ok, result = pcall(Gradients[v185], Container2)

								if ok then
									break
								end

								warn(`[{ script:GetFullName() }]: Failed to apply gradient for skin: { child.Name }/{ v185 }, got: { result }`)
							end
						end
					end

					local v189 = require(game.ReplicatedStorage.Modules.Schematics.IngameCollabs)[Config.CollabInfo] or Config.CollabInfo

					if typeof(v189) == "table" then
						local clone3 = game.ReplicatedStorage.Assets.UI.ShopCardIcon:Clone()

						clone3.Image = v189.Icon or "rbxassetid://9011713759"
						clone3.Parent = Container2.CardIcons
						clone3.MouseEnter:Connect(function() -- line: 751
							-- upvalues: Util (copy), v189 (copy)
							Util:CreateTooltip(v189.Description)
						end)
						clone3.MouseLeave:Connect(function() -- line: 756
							-- upvalues: Util (copy)
							Util:CreateTooltip()
						end)
					end

					local ParentName = p17.Parent.Name

					if ParentName == "Survivors" then
						Container2.Title.TextColor3 = Color3.fromRGB(200, 200, 255)
					elseif ParentName == "Killers" then
						Container2.Title.TextColor3 = Color3.fromRGB(255, 200, 200)
					end

					Container2.MouseEnter:Connect(function() -- line: 771
						-- upvalues: Container2 (copy)
						game.TweenService:Create(Container2, TweenInfo.new(0.25), {
							Size = UDim2.fromScale(1.05, 1.05)
						}):Play()
					end)
					Container2.MouseLeave:Connect(function() -- line: 775
						-- upvalues: Container2 (copy)
						game.TweenService:Create(Container2, TweenInfo.new(0.25), {
							Size = UDim2.fromScale(1, 1)
						}):Play()
					end)
					Container2.Interact.MouseButton1Click:Connect(function() -- line: 779
						-- upvalues: Sounds (copy), Container2 (copy), Network (copy), child (copy)
						Sounds:Play(not (Container2.Equipped.ImageTransparency > 0.5) and "rbxassetid://102724453594558" or "rbxassetid://94806415814248")
						Network:FireServerConnection("EquipState", "REMOTE_EVENT", child, Container2.Equipped.ImageTransparency > 0.5)
					end)

					local v192 = p17Name ~= nil and p17Name:FindFirstChild(child.Name) ~= nil

					t1:SetupFavoriteStar(clone2, v192, v180, function(p18) -- line: 785
						-- upvalues: Network (copy), p17 (copy), child (copy)
						Network:FireServerConnection("FavoriteSkin", "REMOTE_EVENT", p17.Name, child.Name, p18)
					end)
					updateEquips(true)
				end
			end
		end
	end

	local thread = nil
	local u86 = false

	EquipContainer.Buttons.ViewInfo.MouseButton1Click:Connect(function() -- line: 799
		-- upvalues: u86 (ref), t1 (copy), loadActorInfo (copy), thread (ref), InfoContainer (copy), EquipContainer (copy), SkinsContainer (copy), InventoryContainer (copy)
		if u86 then
			return
		end

		u86 = true

		local v193 = t1.CurrentlySelected and t1.CurrentlySelected:FindFirstChild("Config")
		local v194 = v193 and require(v193)

		if not v194 or not v194.Information then
			u86 = false

			return
		end

		loadActorInfo(v194.Information)

		if thread then
			task.cancel(thread)
		end

		if InfoContainer.Size.X.Scale >= 0.35 then
			game.TweenService:Create(EquipContainer.Buttons.ViewSkins.Inverted, TweenInfo.new(0.25), {
				ImageTransparency = 1
			}):Play()
			game.TweenService:Create(EquipContainer.Buttons.ViewInfo.Inverted, TweenInfo.new(0.25), {
				ImageTransparency = 1
			}):Play()
			game.TweenService:Create(SkinsContainer, TweenInfo.new(0.25), {
				Size = UDim2.fromScale(0, 1)
			}):Play()
			game.TweenService:Create(InfoContainer, TweenInfo.new(0.25), {
				Size = UDim2.fromScale(0, 1)
			}):Play()
			game.TweenService:Create(InventoryContainer, TweenInfo.new(0.25), {
				Size = UDim2.fromScale(0.7, 1)
			}):Play()
			thread = task.delay(0.25, function() -- line: 819
				-- upvalues: SkinsContainer (copy), InfoContainer (copy)
				SkinsContainer.Visible = false
				InfoContainer.Visible = false
			end)
			task.delay(0.175, function() -- line: 820
				-- upvalues: u86 (ref)
				u86 = false
			end)
			InventoryContainer.Visible = true

			return
		end

		game.TweenService:Create(EquipContainer.Buttons.ViewSkins.Inverted, TweenInfo.new(0.25), {
			ImageTransparency = 1
		}):Play()
		game.TweenService:Create(EquipContainer.Buttons.ViewInfo.Inverted, TweenInfo.new(0.25), {
			ImageTransparency = 0
		}):Play()
		game.TweenService:Create(SkinsContainer, TweenInfo.new(0.25), {
			Size = UDim2.fromScale(0, 1)
		}):Play()
		game.TweenService:Create(InfoContainer, TweenInfo.new(0.25), {
			Size = UDim2.fromScale(0.7, 1)
		}):Play()
		game.TweenService:Create(InventoryContainer, TweenInfo.new(0.25), {
			Size = UDim2.fromScale(0, 1)
		}):Play()
		thread = task.delay(0.25, function() -- line: 828
			-- upvalues: SkinsContainer (copy), InventoryContainer (copy)
			SkinsContainer.Visible = false
			InventoryContainer.Visible = false
		end)
		task.delay(0.175, function() -- line: 829
			-- upvalues: u86 (ref)
			u86 = false
		end)
		InfoContainer.Visible = true
	end)

	local u87 = nil
	local Searchbar2 = SkinsContainer.Topbar.Searchbar

	EquipContainer.Buttons.ViewSkins.MouseButton1Click:Connect(function() -- line: 838
		-- upvalues: u86 (ref), t1 (copy), u87 (ref), Searchbar2 (copy), SkinsContainer (copy), loadActorSkins (copy), thread (ref), EquipContainer (copy), InfoContainer (copy), InventoryContainer (copy)
		if u86 then
			return
		end

		u86 = true

		if not t1.CurrentlySelected then
			return
		end

		local v195 = game.ReplicatedStorage.Assets.Skins:FindFirstChild((tostring(t1.CurrentlySelected.Parent)))
		local v196 = v195 and v195:FindFirstChild((tostring(t1.CurrentlySelected)))

		if not v196 then
			u86 = false

			return
		end

		if u87 then
			u87:Disconnect()
			u87 = nil
		end

		u87 = Searchbar2.TextBox:GetPropertyChangedSignal("Text"):Connect(function() -- line: 855
			-- upvalues: SkinsContainer (copy), Searchbar2 (copy)
			for _, child in pairs(SkinsContainer.Contents:GetChildren()) do
				if child:IsA("Frame") then
					local ContainerTitle = child.Container.Title

					pcall(function() -- line: 859
						-- upvalues: child (copy), Searchbar2 (copy), ContainerTitle (copy)
						child.Visible = Searchbar2.TextBox.Text == "" or string.find(ContainerTitle.Text:lower(), Searchbar2.TextBox.Text:lower())
					end)
				end
			end
		end)
		loadActorSkins(v196)

		if thread then
			task.cancel(thread)
		end

		if SkinsContainer.Size.X.Scale >= 0.35 then
			game.TweenService:Create(EquipContainer.Buttons.ViewSkins.Inverted, TweenInfo.new(0.25), {
				ImageTransparency = 1
			}):Play()
			game.TweenService:Create(EquipContainer.Buttons.ViewInfo.Inverted, TweenInfo.new(0.25), {
				ImageTransparency = 1
			}):Play()
			game.TweenService:Create(SkinsContainer, TweenInfo.new(0.25), {
				Size = UDim2.fromScale(0, 1)
			}):Play()
			game.TweenService:Create(InfoContainer, TweenInfo.new(0.25), {
				Size = UDim2.fromScale(0, 1)
			}):Play()
			game.TweenService:Create(InventoryContainer, TweenInfo.new(0.25), {
				Size = UDim2.fromScale(0.7, 1)
			}):Play()
			thread = task.delay(0.25, function() -- line: 875
				-- upvalues: InfoContainer (copy), SkinsContainer (copy)
				InfoContainer.Visible = false
				SkinsContainer.Visible = false
			end)
			task.delay(0.175, function() -- line: 876
				-- upvalues: u86 (ref)
				u86 = false
			end)
			InventoryContainer.Visible = true

			return
		end

		game.TweenService:Create(EquipContainer.Buttons.ViewSkins.Inverted, TweenInfo.new(0.25), {
			ImageTransparency = 0
		}):Play()
		game.TweenService:Create(EquipContainer.Buttons.ViewInfo.Inverted, TweenInfo.new(0.25), {
			ImageTransparency = 1
		}):Play()
		game.TweenService:Create(SkinsContainer, TweenInfo.new(0.25), {
			Size = UDim2.fromScale(0.7, 1)
		}):Play()
		game.TweenService:Create(InfoContainer, TweenInfo.new(0.25), {
			Size = UDim2.fromScale(0, 1)
		}):Play()
		game.TweenService:Create(InventoryContainer, TweenInfo.new(0.25), {
			Size = UDim2.fromScale(0, 1)
		}):Play()
		thread = task.delay(0.25, function() -- line: 884
			-- upvalues: InfoContainer (copy), InventoryContainer (copy)
			InfoContainer.Visible = false
			InventoryContainer.Visible = false
		end)
		task.delay(0.175, function() -- line: 885
			-- upvalues: u86 (ref)
			u86 = false
		end)
		SkinsContainer.Visible = true
	end)

	for _, child in pairs(EquipContainer.Buttons:GetChildren()) do
		local Description = child:GetAttribute("Description")

		if Description then
			child.Title.TextTransparency = 0
			child.Title.Text = Description
		end
	end

	t1.__tabsData = {}

	local v92 = workspace:GetAttribute("ForcedServerGamemode") == "Randomizer" and script.RandomizerTabs or script.Tabs

	for _, child in pairs(v92:GetChildren()) do
		local lib = require(child)

		lib.Inventory = t1

		local v96 = lib:CreateTab(Menu)

		t1.__tabsData[child.Name] = v96
	end

	t1:SwitchTab("Killers")
	updateEquips()

	local v97 = workspace:GetAttribute("ForcedServerGamemode") == "Randomizer"

	for _, descendant in pairs(v54:GetDescendants()) do
		if descendant:IsA("ValueBase") then
			descendant:GetPropertyChangedSignal("Value"):Connect(function() -- line: 919
				-- upvalues: SideContainer (copy), v97 (copy), updateEquips (copy)
				SideContainer.EquipContainer.Equip.Title.Text = not v97 and "Equipped" or "Not your decision."
				updateEquips()
			end)
		end
	end

	for _, child in pairs(Topbar:GetChildren()) do
		if child:IsA("ImageButton") then
			child.MouseButton1Click:Connect(function() -- line: 929
				-- upvalues: t1 (copy), child (copy), updateEquips (copy)
				t1:SwitchTab(child.Name)
				updateEquips(true)
			end)
		end
	end

	Searchbar.TextBox:GetPropertyChangedSignal("Text"):Connect(function() -- line: 937
		-- upvalues: InventoryContainer (copy), Searchbar (copy)
		for _, child in pairs(InventoryContainer.Contents:GetChildren()) do
			if child:IsA("Frame") then
				local ContainerTitle = child.Container.Title

				child.Visible = Searchbar.TextBox.Text == "" or string.find(ContainerTitle.Text:lower(), Searchbar.TextBox.Text:lower())
			end
		end
	end)
	workspace:GetAttributeChangedSignal("ServerType"):Connect(giveDevKillers)
	LocalPlayer:GetAttributeChangedSignal("VIP"):Connect(giveDevKillers)
	giveDevKillers()
end

return t1
]==========]
targets[ [==========[ServerScriptService/Server/Systems/Core/GhostSupport]==========] ]=put([==========[ServerScriptService/Server/Systems/Core/GhostSupport]==========],"ModuleScript");targets[ [==========[ServerScriptService/Server/Systems/Core/GhostSupport]==========] ].Source=[==========[local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local Network = require(ReplicatedStorage.Modules.Network)
local Actors = require(ReplicatedStorage.Modules.Actors)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Config = require(ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice.Config)
local Policy = require(ReplicatedStorage.Modules.GhostPolicy)
local Support = {Version = 1}
local states = {}
local switching = {}
local readyAt = {}
local connections = {}
local playerConnections = {}
local ghostFolder
local running = false
local GROUP = "FBGhosts"
local GHOST_HEALTH = 1000000
local originalCreateActor
local createActorWrapper
local originalApplyStatus
local applyStatusWrapper
local spawnController
local originalTrySpawn
local trySpawnWrapper

local function disconnect(list)
    for _, connection in list do connection:Disconnect() end
    table.clear(list)
end

local function folders()
    local root = workspace:FindFirstChild("Players")
    return root, root and root:FindFirstChild("Spectating")
end

local function syncGroups()
    if not PhysicsService:IsCollisionGroupRegistered(GROUP) then PhysicsService:RegisterCollisionGroup(GROUP) end
    for _, group in PhysicsService:GetRegisteredCollisionGroups() do
        local name = group.name
        local actorGroup = name == GROUP or name == "Players" or name == "Survivors" or name == "Killers"
            or name == "Ragdolls" or name == "Ragdoll" or name == "Hitboxes" or name == "Projectiles"
        PhysicsService:CollisionGroupSetCollidable(GROUP, name, not actorGroup)
    end
end

local function rootHeight(rig)
    local humanoid = rig:FindFirstChildOfClass("Humanoid")
    local root = rig.PrimaryPart
    local height = humanoid.HipHeight + root.Size.Y * .5
    local leg = rig:FindFirstChild("Left Leg")
    if humanoid.RigType == Enum.HumanoidRigType.R6 and leg and leg:IsA("BasePart") then height += leg.Size.Y end
    return height + .2
end

function Support:Destination(rig)
    local driver = ServerScriptService:FindFirstChild("CombatSpawnPads")
    local controller = driver and driver:FindFirstChild("Controller")
    if controller then
        local destination = require(controller).Destination("Survivor")
        if destination then return CFrame.new(destination.position + Vector3.new(0, rootHeight(rig), 0)) * destination.rotation end
    end
    local map = workspace:FindFirstChild("Map")
    local ingame = map and map:FindFirstChild("Ingame")
    local arena = ingame and ingame:FindFirstChild("Map")
    local spawns = arena and arena:FindFirstChild("SpawnPoints")
    local survivors = spawns and spawns:FindFirstChild("Survivors")
    if not survivors then return nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {workspace.Players, spawns}
    params.RespectCanCollide = true
    params.CollisionGroup = GROUP
    local candidates = {}
    for _, marker in survivors:GetDescendants() do
        if marker:IsA("BasePart") then table.insert(candidates, marker) end
    end
    while #candidates > 0 do
        local marker = table.remove(candidates, math.random(#candidates))
        local floor = workspace:Raycast(marker.Position + Vector3.new(0, 3, 0), Vector3.new(0, -512, 0), params)
        if floor and floor.Normal.Y > .5 then
            return CFrame.new(floor.Position + Vector3.new(0, rootHeight(rig), 0)) * marker.CFrame.Rotation
        end
    end
    return nil
end

local function clearState(player, restore)
    local state = states[player]
    if not state then return end
    states[player] = nil
    disconnect(state.connections)
    local rig = state.rig
    if restore and rig.Parent then
        for part, saved in state.parts do
            if part.Parent then
                part.CanCollide = saved.CanCollide
                part.CanTouch = saved.CanTouch
                part.CanQuery = saved.CanQuery
                part.CollisionGroup = saved.CollisionGroup
            end
        end
        local humanoid = rig:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.MaxHealth = state.maxHealth
            humanoid.Health = math.min(state.maxHealth, state.health)
            humanoid.WalkSpeed = state.walkSpeed
            humanoid:SetAttribute("BaseSpeed", state.baseSpeed)
            humanoid.DisplayDistanceType = state.displayDistanceType
        end
        rig:SetAttribute("Invincible", state.invincible)
        rig:SetAttribute("FootstepsMuted", state.footstepsMuted)
        rig:SetAttribute("Team", state.team)
    end
    if state.forceField then state.forceField:Destroy() end
    rig:SetAttribute("FBGhost", nil)
    rig:SetAttribute("GhostHauntReadyAt", nil)
    rig:SetAttribute("GhostCheerReadyAt", nil)
    rig:RemoveTag(Config.GhostTag)
    player:SetAttribute("FBGhost", nil)
    player:SetAttribute(Config.Attribute, nil)
end

function Support:PrepareCharacterSwitch(player)
    local state = states[player]
    if not state then return end
    local rig = state.rig
    clearState(player, true)
    local _, spectating = folders()
    if player.Character == rig and rig.Parent == ghostFolder and spectating then rig.Parent = spectating end
end

local function cooldown(player)
    readyAt[player] = os.clock() + Config.SwitchCooldown
    player:SetAttribute(Config.SwitchAttribute, workspace:GetServerTimeNow() + Config.SwitchCooldown)
end

function Support:Join(player)
    local _, spectating = folders()
    if switching[player] or os.clock() < (readyAt[player] or 0) or states[player]
        or not Policy.CanJoin(player, Actors.CurrentActors, spectating) then return false end
    switching[player] = true
    local old = player.Character
    local oldArchivable = old.Archivable
    local ghost
    local ok, result = xpcall(function()
        old.Archivable = true
        ghost = old:Clone()
        old.Archivable = oldArchivable
        assert(ghost, "Could not clone the lobby avatar")
        ghost.Name = player.Name
        for _, item in ghost:GetDescendants() do
            if item:IsA("LuaSourceContainer") or item:IsA("Tool") or item:IsA("ForceField") then item:Destroy() end
        end
        for _, tag in ghost:GetTags() do ghost:RemoveTag(tag) end
        ghost.PrimaryPart = ghost:FindFirstChild("HumanoidRootPart") or ghost.PrimaryPart
        local humanoid = assert(ghost:FindFirstChildOfClass("Humanoid"), "Avatar has no Humanoid")
        assert(ghost.PrimaryPart, "Avatar has no root")
        local destination = self:Destination(ghost)
        assert(destination, "No usable survivor spawn. Check Map/Ingame/Map/SpawnPoints/Survivors.")
        local state = {
            rig = ghost, connections = {}, parts = {}, safe = destination,
            maxHealth = humanoid.MaxHealth, health = humanoid.Health, walkSpeed = humanoid.WalkSpeed,
            baseSpeed = humanoid:GetAttribute("BaseSpeed"), displayDistanceType = humanoid.DisplayDistanceType,
            invincible = ghost:GetAttribute("Invincible"), footstepsMuted = ghost:GetAttribute("FootstepsMuted"), team = ghost:GetAttribute("Team"),
        }
        local function partAdded(part)
            if not part:IsA("BasePart") or state.parts[part] then return end
            state.parts[part] = {CanCollide = part.CanCollide, CanTouch = part.CanTouch, CanQuery = part.CanQuery, CollisionGroup = part.CollisionGroup}
            part.CollisionGroup = GROUP
            part.CanCollide = part.Name == "Torso" or part.Name == "UpperTorso"
            part.CanTouch = false
            part.CanQuery = false
            part.Anchored = false
        end
        for _, part in ghost:GetDescendants() do partAdded(part) end
        for _, name in {"SpeedMultipliers", "FOVMultipliers", "ResistanceMultipliers", "SpeedCapMultipliers"} do
            local folder = ghost:FindFirstChild(name)
            if not folder then folder = Instance.new("Folder"); folder.Name = name; folder.Parent = ghost end
            folder:ClearAllChildren()
        end
        if not humanoid:FindFirstChildOfClass("Animator") then Instance.new("Animator", humanoid) end
        humanoid.MaxHealth = GHOST_HEALTH
        humanoid.Health = GHOST_HEALTH
        humanoid:SetAttribute("BaseSpeed", 16)
        humanoid.WalkSpeed = 16
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        ghost:SetAttribute("Team", "Ghosts")
        ghost:SetAttribute("Invincible", true)
        ghost:SetAttribute("FootstepsMuted", true)
        ghost:SetAttribute("FBGhost", true)
        local forceField = Instance.new("ForceField")
        forceField.Name = "FBGhostProtection"
        forceField.Visible = false
        forceField.Parent = ghost
        state.forceField = forceField
        ghost:PivotTo(destination)
        ghost:AddTag(Config.GhostTag)
        states[player] = state
        table.insert(state.connections, ghost.DescendantAdded:Connect(partAdded))
        table.insert(state.connections, ghost.AncestryChanged:Connect(function()
            if states[player] == state and ghost.Parent ~= ghostFolder then
                self:PrepareCharacterSwitch(player)
            end
        end))
        table.insert(state.connections, humanoid.HealthChanged:Connect(function(health)
            if states[player] == state and health < GHOST_HEALTH then humanoid.Health = GHOST_HEALTH end
        end))
        if player.Parent ~= Players or player.Character ~= old or Actors.CurrentActors[player] then error("Character changed during Ghost join") end
        ghost.Parent = ghostFolder
        player:SetAttribute("FBGhost", true)
        player.Character = ghost
        ghost.PrimaryPart:SetNetworkOwner(player)
        old:Destroy()
        cooldown(player)
        return true
    end, debug.traceback)
    switching[player] = nil
    if not ok then
        if old.Parent then old.Archivable = oldArchivable end
        clearState(player, true)
        if ghost then
            if player.Character == ghost and old.Parent then player.Character = old end
            ghost:Destroy()
        end
        warn("[Ghosts] Join failed: " .. tostring(result))
        return false
    end
    return result
end

function Support:Leave(player)
    if switching[player] or not states[player] or os.clock() < (readyAt[player] or 0) then return false end
    switching[player] = true
    local old = states[player].rig
    local ok, err = pcall(function() player:LoadCharacterAsync() end)
    if ok then
        clearState(player, true)
        if old.Parent then old:Destroy() end
        cooldown(player)
    else
        warn("[Ghosts] Return to Lobby failed: " .. tostring(err))
    end
    switching[player] = nil
    return ok
end

function Support:Ability(player, action, target, line)
    if action == "Leave" then return self:Leave(player) end
    local state = states[player]
    local root = folders()
    if not state or switching[player] or player.Character ~= state.rig or not root
        or state.rig.Parent ~= ghostFolder or not Policy.IsGhost(state.rig) then return false end
    local now = os.clock()
    if not Policy.Ready(state, action, now, Config) or not Policy.ValidTarget(state.rig, target, action, Config, root) then return false end
    local recipient = Players:GetPlayerFromCharacter(target)
    if not recipient then return false end
    if action == "Cheer" and (type(line) ~= "number" or line ~= line or line % 1 ~= 0 or not Config.CheerLines[line]) then return false end
    state[action] = now
    state.rig:SetAttribute("Ghost" .. action .. "ReadyAt", workspace:GetServerTimeNow() + Config[action .. "Cooldown"])
    if action == "Haunt" then
        Network:FireClientConnection(recipient, Config.HauntRemote, "REMOTE_EVENT", state.rig)
    else
        Network:FireClientConnection(recipient, Config.CheerRemote, "REMOTE_EVENT", player.Name, line)
    end
    return true
end

local function bindPlayer(player)
    if playerConnections[player] then return end
    local list = {}
    playerConnections[player] = list
    table.insert(list, player.CharacterAdded:Connect(function(character)
        local state = states[player]
        if state and state.rig ~= character then
            local previous = state.rig
            clearState(player, true)
            if previous.Parent then previous:Destroy() end
        end
    end))
end

function Support.Start()
    if running or not RunService:IsServer() then return end
    local root = assert(folders(), "Workspace.Players is missing")
    ghostFolder = root:FindFirstChild("Ghosts")
    if not ghostFolder then ghostFolder = Instance.new("Folder"); ghostFolder.Name = "Ghosts"; ghostFolder.Parent = root end
    syncGroups()
    running = true
    originalCreateActor = Actors.CreateActor
    createActorWrapper = function(self, player, ...)
        if states[player] then Support:PrepareCharacterSwitch(player) end
        return originalCreateActor(self, player, ...)
    end
    Actors.CreateActor = createActorWrapper
    originalApplyStatus = Statuses.ApplyStatus
    applyStatusWrapper = function(self, subject, ...)
        local character = typeof(subject) == "Instance" and subject:IsA("Player") and subject.Character or subject
        if Policy.IsGhost(character) then return end
        return originalApplyStatus(self, subject, ...)
    end
    Statuses.ApplyStatus = applyStatusWrapper
    local pads = ServerScriptService:FindFirstChild("CombatSpawnPads")
    local controllerModule = pads and pads:FindFirstChild("Controller")
    if controllerModule then
        spawnController = require(controllerModule)
        originalTrySpawn = spawnController.TrySpawn
        trySpawnWrapper = function(player, ...)
            if Policy.IsGhost(player.Character) then return false end
            return originalTrySpawn(player, ...)
        end
        spawnController.TrySpawn = trySpawnWrapper
    end
    Network:SetConnection(Config.Remote, "REMOTE_EVENT", function(player, action)
        if action == "Join" then
            Support:Join(player)
        elseif action == "Ghost" or action == "Lobby" then
            local lifecycle = script.Parent:FindFirstChild("DeathLifecycle")
            if lifecycle then require(lifecycle):Choose(player, action) end
        end
    end)
    Network:SetConnection(Config.AbilityRemote, "REMOTE_EVENT", function(player, action, target, line)
        Support:Ability(player, action, target, line)
    end)
    table.insert(connections, Players.PlayerAdded:Connect(bindPlayer))
    table.insert(connections, Players.PlayerRemoving:Connect(function(player)
        local state = states[player]
        clearState(player, false)
        if state and state.rig.Parent then state.rig:Destroy() end
        if playerConnections[player] then disconnect(playerConnections[player]); playerConnections[player] = nil end
        readyAt[player] = nil
        switching[player] = nil
    end))
    for _, player in Players:GetPlayers() do bindPlayer(player) end
    local elapsed = 0
    local groupElapsed = 0
    table.insert(connections, RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        groupElapsed += dt
        if groupElapsed >= 5 then groupElapsed = 0; syncGroups() end
        if elapsed < .25 then return end
        elapsed = 0
        for player, state in states do
            local rig = state.rig
            if player.Character ~= rig or rig.Parent ~= ghostFolder or Actors.CurrentActors[player] or not Policy.IsGhost(rig) then
                Support:PrepareCharacterSwitch(player)
                continue
            end
            local rootPart = rig.PrimaryPart
            if rootPart and rootPart.Position.Y < workspace.FallenPartsDestroyHeight + Config.VoidMargin then
                local destination = Support:Destination(rig)
                if destination then
                    rig:PivotTo(destination)
                    rootPart.AssemblyLinearVelocity = Vector3.zero
                    rootPart.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end
    end))
    workspace:SetAttribute(Config.JoinAttribute, true)
end

function Support.Destroy()
    running = false
    workspace:SetAttribute(Config.JoinAttribute, false)
    disconnect(connections)
    for player, list in playerConnections do disconnect(list); playerConnections[player] = nil end
    local players = {}
    for player in states do table.insert(players, player) end
    for _, player in players do Support:PrepareCharacterSwitch(player) end
    Network:RemoveConnection(Config.Remote, "REMOTE_EVENT")
    Network:RemoveConnection(Config.AbilityRemote, "REMOTE_EVENT")
    if Actors.CreateActor == createActorWrapper then Actors.CreateActor = originalCreateActor end
    if Statuses.ApplyStatus == applyStatusWrapper then Statuses.ApplyStatus = originalApplyStatus end
    if spawnController and spawnController.TrySpawn == trySpawnWrapper then spawnController.TrySpawn = originalTrySpawn end
    table.clear(readyAt)
    table.clear(switching)
end

return Support
]==========]
targets[ [==========[ReplicatedStorage/Systems/Player/Game/Ghosts]==========] ]=put([==========[ReplicatedStorage/Systems/Player/Game/Ghosts]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Systems/Player/Game/Ghosts]==========] ].Source=[==========[if not game:GetService("RunService"):IsClient() then return {} end


local Players = game:GetService("Players");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local CollectionService = game:GetService("CollectionService");
local SoundService = game:GetService("SoundService");
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then
    Bypass = Instance.new("SoundGroup")
    Bypass.Name = "Bypass"
    Bypass.Parent = SoundService
end
assert(Bypass:IsA("SoundGroup"), "Bypass must be a SoundGroup")

local Lighting = game:GetService("Lighting");
local UserInputService = game:GetService("UserInputService");
local TweenService = game:GetService("TweenService");
local StarterGui = game:GetService("StarterGui");
local ProximityPromptService = game:GetService("ProximityPromptService");
local Config = require(ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice.Config);
local RippleMesh = ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice.RippleMesh;
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local Util = require(ReplicatedStorage.Modules.Util);
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local Network = require(ReplicatedStorage.Modules.Network);
local Device = require(ReplicatedStorage.Modules.Device);
local DeathChoice = require(ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice);
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting);
local ChaseThemes = require(ReplicatedStorage.Systems.Character.Game.ChaseThemes);
local function ghostLayerAt(position)
    if ChaseThemes.GetLayerAt then return ChaseThemes:GetLayerAt(position) end
    local nearest, distance = nil, math.huge
    local players = workspace:FindFirstChild("Players")
    local killers = players and players:FindFirstChild("Killers")
    if not killers then return 0 end
    for _, killer in killers:GetChildren() do
        if killer.PrimaryPart and not killer:GetAttribute("Undetectable") then
            local delta = (killer.PrimaryPart.Position - position) * (Util.KillerDistanceVector or Vector3.new(1, 1, 1))
            if delta.Magnitude < distance then nearest = killer; distance = delta.Magnitude end
        end
    end
    local themes = nearest and ChaseThemes.KillerThemes and ChaseThemes.KillerThemes[nearest]
    if not themes then return 0 end
    local sorted = {}
    for key, theme in themes do
        local range = tonumber(theme.Distance) or tonumber(key)
        if range then table.insert(sorted, range) end
    end
    table.sort(sorted)
    distance /= (tonumber(nearest:GetAttribute("TerrorMultiplier")) or 1) * 1.25
    for index, range in sorted do
        if distance <= range then return math.clamp(5 - index, 1, 4) end
    end
    return 0
end
local u1 = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" };
local u2 = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" };
local u3 = {
    Bypass = true,
    GhostMusic = true,
    GhostAmbience = true
};
local UDim2_new_ret = UDim2.new(1, -160, 1, -170);
local UDim2_fromOffset_ret = UDim2.fromOffset(125, 125);
local u4 = {
    Sound = "PlaybackSpeed",
    ParticleEmitter = "TimeScale"
};
local u5 = { {
        Class = "BasePart",
        Property = "Transparency",
        Value = 1
    }, {
        Class = "Decal",
        Property = "Transparency",
        Value = 1
    }, {
        Class = "Sound",
        Property = "Volume",
        Value = 0
    }, {
        Class = "ParticleEmitter",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Beam",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Trail",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Light",
        Property = "Enabled",
        Value = false
    }, {
        Class = "BillboardGui",
        Property = "Enabled",
        Value = false
    }, {
        Class = "SurfaceGui",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Highlight",
        Property = "Enabled",
        Value = false
    }, {
        Class = "ProximityPrompt",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Fire",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Smoke",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Sparkles",
        Property = "Enabled",
        Value = false
    }, {
        Class = "GuiBase3d",
        Property = "Visible",
        Value = false
    }, {
        Class = "AudioEmitter",
        Property = "AudioInteractionGroup",
        Value = "GhostVoice"
    } };
local LocalPlayer = Players.LocalPlayer;
local u6 = {};
local u7 = {};
local u8 = {};
local u9 = {};
local u10 = {};
local u11 = 0;
local u12 = {};
local u13 = nil;
local u14 = 0;
local u15 = 0;
local u16 = {};
local u17 = {};
local u18 = { { "MouseButton1", "LMB" }, { "MouseButton2", "RMB" }, { "MouseButton3", "MMB" }, { "Button", "" } };
local Random_new_ret = Random.new();
local u19 = nil;
local u20 = nil;
local u21 = nil;
local v22 = {};

local function heldValue(p23: table, p24: userdata, p25: table)
    local v26 = p23.Originals[p24];

    if p25.Class == "BasePart" and (p23.Haunt > 0 and (typeof(v26) == "number" and v26 < 1)) then
        return 1 - (1 - v26) * p23.Haunt;
    end;

    return p25.Value;
end;

local function isHeld(p27, p28)
    if typeof(p27) == "number" and typeof(p28) == "number" then
        return math.abs(p27 - p28) < 0.001;
    end;

    return p27 == p28;
end;

local function hideItem(u29: table, u30: userdata)

    for _, v in u5 do
        if u30:IsA(v.Class) then
            if u29.Originals[u30] == nil then
                u29.Originals[u30] = u30[v.Property];
            end;

            local Property = v.Property;
            local v31 = u29.Originals[u30];
            local v32;

            if v.Class == "BasePart" and (u29.Haunt > 0 and (typeof(v31) == "number" and v31 < 1)) then
                v32 = 1 - (1 - v31) * u29.Haunt;
            else
                v32 = v.Value;
            end;

            u30[Property] = v32;
            local Connections = u29.Connections;
            local PropertyChangedSignal = u30:GetPropertyChangedSignal(v.Property);
            table.insert(Connections, PropertyChangedSignal:Connect(function()

                local v33 = u30[v.Property];
                local v34 = u29;
                local v35 = v;
                local v36 = v34.Originals[u30];
                local v37;

                if v35.Class == "BasePart" and (v34.Haunt > 0 and (typeof(v36) == "number" and v36 < 1)) then
                    v37 = 1 - (1 - v36) * v34.Haunt;
                else
                    v37 = v35.Value;
                end;

                local v38;

                if typeof(v33) == "number" and typeof(v37) == "number" then
                    v38 = math.abs(v33 - v37) < 0.001;
                else
                    v38 = v33 == v37;
                end;

                if not v38 then
                    u29.Originals[u30] = u30[v.Property];
                    local Property2 = v.Property;
                    local v39 = u29;
                    local v40 = v;
                    local v41 = v39.Originals[u30];
                    local v42;

                    if v40.Class == "BasePart" and (v39.Haunt > 0 and (typeof(v41) == "number" and v41 < 1)) then
                        v42 = 1 - (1 - v41) * v39.Haunt;
                    else
                        v42 = v40.Value;
                    end;

                    u30[Property2] = v42;
                end;
            end));

            return;
        end;
    end;
end;

local function hideGhost(p43: userdata)

    if u6[p43] then
        return;
    end;

    local u44 = {
        Haunt = 0,
        Originals = {},
        Connections = {}
    };
    u6[p43] = u44;

    for _, descendant in p43:GetDescendants() do
        hideItem(u44, descendant);
    end;

    table.insert(u44.Connections, p43.DescendantAdded:Connect(function(p45: userdata)

        hideItem(u44, p45);
    end));
end;

local function showGhost(p46: userdata)

    local v47 = u6[p46];

    if not v47 then
        return;
    end;

    u6[p46] = nil;

    for _, v in v47.Connections do
        v:Disconnect();
    end;

    for i, v in v47.Originals do
        local u48 = v;
        local u49 = i;

        for _, v2 in u5 do
            if u49:IsA(v2.Class) then
                pcall(function()

                    u49[v2.Property] = u48;
                end);
                break;
            end;
        end;
    end;
end;

local function stepHaunt()

    local os_clock_ret = os.clock();

    for i, v in u16 do
        if v + 1 <= os_clock_ret or not i.Parent then
            u16[i] = nil;
        end;
    end;

    for i, v in u6 do
        local v50 = 0;
        local v51 = u16[i];

        if v51 and os_clock_ret < v51 then
            local math_min_ret = math.min((os_clock_ret - (v51 - Config.HauntTime)) / Config.HauntFadeTime, (v51 - os_clock_ret) / Config.HauntFadeTime, 1);
            v50 = Config.HauntOpacity * math.max(math_min_ret, 0);
        elseif v51 then
            u16[i] = nil;
        end;

        if math.abs(v50 - v.Haunt) >= 0.01 or v50 <= 0 and v.Haunt ~= 0 then
            v.Haunt = v50;
            local v52 = v;

            for i2 in v.Originals do
                if i2:IsA("BasePart") and i2.Parent then
                    local v53 = u5[1];
                    local v54 = v52.Originals[i2];
                    local v55;

                    if v53.Class == "BasePart" and (v52.Haunt > 0 and (typeof(v54) == "number" and v54 < 1)) then
                        v55 = 1 - (1 - v54) * v52.Haunt;
                    else
                        v55 = v53.Value;
                    end;

                    i2.Transparency = v55;
                end;
            end;
        end;
    end;
end;

local function stash(p56: table, p57: userdata)
    if p57:IsA("Clothing") or (p57:IsA("ShirtGraphic") or p57:IsA("SurfaceAppearance")) then
        p56[p57] = p57.Parent;
        p57.Parent = nil;
    end;
end;

local function addPulse(p58: table, p59: table, p60: userdata)

    if p60:IsA("Clothing") or (p60:IsA("ShirtGraphic") or p60:IsA("SurfaceAppearance")) then
        p59[p60] = p60.Parent;
        p60.Parent = nil;
    end;

    if not p60:IsA("BasePart") or p60.Transparency >= 1 then
        return;
    end;

    local v61 = {
        Part = p60,
        Speed = Random_new_ret:NextNumber(Config.PulseSpeed.Min, Config.PulseSpeed.Max),
        Phase = Random_new_ret:NextNumber(0, 6.283185307179586),
        Color = p60.Color
    };
    p60.Color = Config.GhostColor;

    if p60:IsA("MeshPart") then
        v61.Texture = p60.TextureID;
        p60.TextureID = "";
    end;

    table.insert(p58, v61);
end;

local function makeMarker(p62: userdata)

    local BillboardGui = Instance.new("BillboardGui");
    BillboardGui.Name = "GhostMarker";
    BillboardGui.AlwaysOnTop = true;
    BillboardGui.LightInfluence = 0;
    BillboardGui.MaxDistance = (1 / 0);
    BillboardGui.ResetOnSpawn = false;
    BillboardGui.Size = UDim2.fromOffset(Config.GhostMarkerSize, Config.GhostMarkerSize);
    BillboardGui.StudsOffsetWorldSpace = Vector3.new(0, Config.GhostMarkerHeight, 0);
    local Head = p62:FindFirstChild("Head");

    if not (Head and Head:IsA("BasePart")) then
        Head = p62.PrimaryPart or p62;
    end;

    BillboardGui.Adornee = Head;
    BillboardGui.Enabled = false;
    local ImageLabel = Instance.new("ImageLabel");
    ImageLabel.BackgroundTransparency = 1;
    ImageLabel.Size = UDim2.fromScale(1, 1);
    ImageLabel.Image = Config.GhostMarkerIcon;
    ImageLabel.ImageColor3 = Config.GhostColor;
    ImageLabel.Parent = BillboardGui;
    BillboardGui.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    return BillboardGui;
end;

local function startPulse(p63: userdata)

    if u7[p63] then
        return;
    end;

    local u64 = {};
    local u65 = {};

    for _, descendant in p63:GetDescendants() do
        addPulse(u64, u65, descendant);
    end;

    local v66 = script.GhostGlow:Clone();
    v66.Adornee = p63;
    v66.Parent = p63;
    local v68 = {
        WasNear = true,
        Parts = u64,
        Added = p63.DescendantAdded:Connect(function(p67: userdata)

            addPulse(u64, u65, p67);
        end),
        Glow = v66
    };
    local v69;

    if p63 == LocalPlayer.Character then
        v69 = nil;
    else
        v69 = makeMarker(p63);
    end;

    v68.Marker = v69;
    v68.Stashed = u65;
    u7[p63] = v68;
end;

local function stopPulse(p70: userdata)

    local v71 = u7[p70];

    if not v71 then
        return;
    end;

    u7[p70] = nil;
    v71.Added:Disconnect();
    v71.Glow:Destroy();

    if v71.Marker then
        v71.Marker:Destroy();
    end;

    for _, v in v71.Parts do
        local v72 = u10[v.Part];
        u10[v.Part] = nil;
        local v73;

        if v72 then
            v73 = v;

            for _, v2 in v72 do
                v2:Destroy();
            end;
        else
            v73 = v;
        end;

        v73.Part.Transparency = Config.GhostTransparency;
        v73.Part.Color = v73.Color;

        if v73.Texture and v73.Part:IsA("MeshPart") then
            v73.Part.TextureID = v73.Texture;
        end;
    end;

    for i, v in v71.Stashed do
        if v and v.Parent then
            i.Parent = v;
        end;
    end;
end;

local function hauntSolid(p74: number)

    if u14 <= p74 then
        return 0;
    end;

    local math_min_ret = math.min((p74 - (u14 - Config.HauntTime)) / Config.HauntFadeTime, (u14 - p74) / Config.HauntFadeTime);

    return math.clamp(math_min_ret, 0, 1);
end;

local function stepPulse()

    local os_clock_ret = os.clock();

    if os_clock_ret - u11 < Config.PulseGap and u14 <= os_clock_ret then
        return;
    end;

    u11 = os_clock_ret;
    local workspace_CurrentCamera = workspace.CurrentCamera;

    for i, v in u7 do
        local v75 = i == LocalPlayer.Character;
        local v76 = v75 or (not workspace_CurrentCamera and 0 or (i:GetPivot().Position - workspace_CurrentCamera.CFrame.Position).Magnitude) <= Config.EchoRange;
        local v77;

        if u15 > 0 then
            v77 = v75;
        else
            v77 = false;
        end;

        local v78;

        if v76 then
            v78 = not v77;
        else
            v78 = v76;
        end;

        if v.Glow.Enabled ~= v78 then
            v.Glow.Enabled = v78;
        end;

        if v.Marker and v.Marker.Enabled == v76 then
            v.Marker.Enabled = not v76;
        end;

        if v76 then
            v.WasNear = true;
            local v79;

            if v75 and u14 > os_clock_ret then
                local math_min_ret = math.min((os_clock_ret - (u14 - Config.HauntTime)) / Config.HauntFadeTime, (u14 - os_clock_ret) / Config.HauntFadeTime);
                v79 = math.clamp(math_min_ret, 0, 1);
            else
                v79 = 0;
            end;

            for _, v2 in v.Parts do
                local math_sin_ret = math.sin(os_clock_ret * v2.Speed + v2.Phase);
                local math_clamp_ret = math.clamp(Config.GhostTransparency + math_sin_ret * Config.PulseAmount, 0, 0.95);
                local v80 = math_clamp_ret + (1 - Config.HauntSelfOpacity - math_clamp_ret) * v79;

                if v77 then
                    v80 = 1 - Config.AimOpacity;
                end;

                v2.Part.Transparency = v80;
            end;
        elseif v.WasNear then
            v.WasNear = false;

            for _, v2 in v.Parts do
                v2.Part.Transparency = Config.GhostTransparency;
            end;
        end;
    end;
end;

local function takeEchoPart(p81: userdata)

    local v82 = u10[p81];

    if v82 and #v82 > 0 then
        return table.remove(v82);
    end;

    local v83 = p81:Clone();

    for _, child in v83:GetChildren() do
        if not child:IsA("DataModelMesh") then
            child:Destroy();
        end;
    end;

    v83.Anchored = true;
    v83.CanCollide = false;
    v83.CanQuery = false;
    v83.CanTouch = false;

    return v83;
end;

local function giveEchoPart(p84: userdata, p85: userdata)

    p85.Parent = nil;
    local v86 = u10[p84];

    if v86 and p84.Parent then
        table.insert(v86, p85);

        return;
    end;

    p85:Destroy();
end;

local function makeEcho(p87: userdata, p88: number)

    local v89 = u7[p87];

    if not v89 then
        return;
    end;

    local v90 = {};
    local v91 = {};

    for _, v in v89.Parts do
        local Part = v.Part;

        if Part.Parent and Part.Transparency < 1 then
            u10[Part] = u10[Part] or {};
            local v92 = takeEchoPart(Part);
            v92.Transparency = Config.EchoStart;
            v92.CFrame = Part.CFrame;
            v92.Parent = workspace.CurrentCamera;
            table.insert(v90, v92);
            table.insert(v91, Part);
        end;
    end;

    table.insert(u9, {
        Parts = v90,
        From = v91,
        Born = p88
    });
end;

local function skipsEchoes(p93: userdata)

    local workspace_CurrentCamera = workspace.CurrentCamera;

    if p93 ~= LocalPlayer.Character then
        local v94;

        if workspace_CurrentCamera == nil then
            v94 = false;
        else
            v94 = (p93:GetPivot().Position - workspace_CurrentCamera.CFrame.Position).Magnitude > Config.EchoRange;
        end;

        return v94;
    end;

    if u15 > 0 then
        return true;
    end;

    local Head = p93:FindFirstChild("Head");
    local v95;

    if Head == nil then
        v95 = false;
    else
        v95 = Head:IsA("BasePart");

        if v95 then
            if workspace_CurrentCamera == nil then
                v95 = false;
            else
                v95 = (workspace_CurrentCamera.CFrame.Position - Head.Position).Magnitude < Config.EchoFirstPerson;
            end;
        end;
    end;

    return v95;
end;

local function stepEchoes()

    local os_clock_ret = os.clock();

    for i in u7 do
        if not skipsEchoes(i) then
            local PrimaryPart = i.PrimaryPart;
            local v96;

            if PrimaryPart == nil then
                v96 = false;
            else
                v96 = (PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude >= Config.EchoMinSpeed;
            end;

            if v96 and os_clock_ret - (u12[i] or 0) >= Config.EchoGap then
                u12[i] = os_clock_ret;
                makeEcho(i, os_clock_ret);
            end;
        end;
    end;

    for i = #u9, 1, -1 do
        local v97 = u9[i];
        local v98 = (os_clock_ret - v97.Born) / Config.EchoTime;
        local v99;

        if v98 >= 1 then
            v99 = i;

            for i2, v in v97.Parts do
                local v100 = v97.From[i2];
                v.Parent = nil;
                local v101 = u10[v100];

                if v101 and v100.Parent then
                    table.insert(v101, v);
                else
                    v:Destroy();
                end;
            end;

            table.remove(u9, v99);
        else
            v99 = i;

            for _, v in v97.Parts do
                v.Transparency = Config.EchoStart + (1 - Config.EchoStart) * v98;
            end;
        end;
    end;
end;

local function refresh()

    local Character = LocalPlayer.Character;
    local v102;

    if Character == nil then
        v102 = false;
    else
        v102 = Character:HasTag(Config.GhostTag);
    end;

    for _, v in CollectionService:GetTagged(Config.GhostTag) do
        if v:IsA("Model") then
            if v102 or v == Character then
                showGhost(v);
                startPulse(v);
            else
                stopPulse(v);
                hideGhost(v);
            end;
        end;
    end;
end;

local function refreshGenerator(p103: userdata)

    local Character = LocalPlayer.Character;
    local v104;

    if Character == nil or Character.Parent == nil then
        v104 = false;
    else
        v104 = Character.Parent.Name == "Killers";
    end;

    local v105;

    if p103:GetAttribute(Config.GhostFixing) == true then
        v105 = not v104 and p103.Parent ~= nil;
    else
        v105 = false;
    end;

    local v106 = u8[p103];

    if not v105 or v106 then
        if not v105 and v106 then
            u8[p103] = nil;
            v106:Destroy();
        end;

        return;
    end;

    local v107 = script.GeneratorHighlight:Clone();
    v107.Adornee = p103;
    v107.Parent = p103;
    u8[p103] = v107;
end;

local function watchGenerator(u108: userdata)

    refreshGenerator(u108);
    u108:GetAttributeChangedSignal(Config.GhostFixing):Connect(function()

        refreshGenerator(u108);
    end);
end;

local function refreshGenerators()

    for i in u8 do
        refreshGenerator(i);
    end;

    for _, v in CollectionService:GetTagged("GeneratorEntity") do
        refreshGenerator(v);
    end;
end;

local function animate(p109: userdata)

    if u19 then
        u19();
        u19 = nil;
    end;

    local Humanoid = p109:WaitForChild("Humanoid", 5);
    local v110;

    if Humanoid then
        v110 = Humanoid:WaitForChild("Animator", 5);
    else
        v110 = Humanoid;
    end;

    local PrimaryPart = p109.PrimaryPart;

    if not (Humanoid and (v110 and (v110:IsA("Animator") and (PrimaryPart and LocalPlayer.Character == p109)))) then
        return;
    end;

    local script_Animations = script.Animations;
    local u111 = v110:LoadAnimation(script_Animations.Rise);
    u111.Priority = Enum.AnimationPriority.Action;
    u111.Looped = false;
    u111:Play();
    local u112 = {};

    for _, v in { "Idle", "Walk", "Run" } do
        local v113 = v110:LoadAnimation((script_Animations:FindFirstChild(v)));
        local v114;

        if v == "Idle" then
            v114 = Enum.AnimationPriority.Idle;
        else
            v114 = Enum.AnimationPriority.Movement;
        end;

        v113.Priority = v114;
        v113.Looped = true;
        u112[v] = v113;
    end;

    local u115 = "";
    local u117 = RunService.Heartbeat:Connect(function()

        local Magnitude = (PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude;
        local v116 = Magnitude < 0.5 and "Idle" or (Magnitude < Config.RunSpeed and "Walk" or "Run");

        if v116 == u115 then
            return;
        end;

        if u112[u115] then
            u112[u115]:Stop(Config.AnimationFade);
        end;

        u112[v116]:Play(Config.AnimationFade);
        u115 = v116;
    end);

    u19 = function()

        u117:Disconnect();
        u111:Stop();

        for _, v in u112 do
            v:Stop();
        end;
    end;
end;

local function isOnOther(p118: userdata, p119: userdata)

    local v120 = p118:FindFirstAncestorWhichIsA("Model");

    while v120 and (v120.Parent and v120.Parent.Parent ~= p119) do
        v120 = v120:FindFirstAncestorWhichIsA("Model");
    end;

    local v121;

    if v120 == nil or v120 == LocalPlayer.Character then
        v121 = false;
    else
        v121 = not v120:HasTag(Config.GhostTag);
    end;

    return v121;
end;

local function slowedValue(p122: table?, p123: number)

    if p122 and math.abs(p123 - p122.Last) <= 0.001 then
        return p122, false;
    end;

    return {
        Base = p123,
        Last = p123 * Config.OthersSpeed
    }, true;
end;

local function startSlow(u124: boolean)

    local Players2 = workspace:FindFirstChild("Players");

    if not Players2 then
        return function()
        end;
    end;

    local u125 = {};
    local u126 = {};
    local u127 = setmetatable({}, {
        __mode = "k"
    });

    local function watch(p128: userdata)

        if p128:IsA("Animator") and isOnOther(p128, Players2) then
            u126[p128] = true;

            return;
        end;

        if u4[p128.ClassName] and (u124 or not p128:IsA("Sound")) and isOnOther(p128, Players2) then
            u125[p128] = false;
        end;
    end;

    for _, descendant in Players2:GetDescendants() do
        watch(descendant);
    end;

    local u129 = Players2.DescendantAdded:Connect(watch);
    local u130 = 0;
    local u137 = RunService.Heartbeat:Connect(function()

        local os_clock_ret = os.clock();

        if os_clock_ret - u130 < Config.SlowCheckGap then
            return;
        end;

        u130 = os_clock_ret;

        for i, v in u125 do
            if i.Parent then
                local v131 = u4[i.ClassName];
                local v132 = v or nil;
                local v133 = i[v131];
                local v134;

                if v132 and math.abs(v133 - v132.Last) <= 0.001 then
                    v134 = false;
                else
                    v132 = {
                        Base = v133,
                        Last = v133 * Config.OthersSpeed
                    };
                    v134 = true;
                end;

                if v134 then
                    u125[i] = v132;
                    i[v131] = v132.Last;
                end;
            else
                u125[i] = nil;
            end;
        end;

        for i in u126 do
            if i.Parent then
                for _, v in i:GetPlayingAnimationTracks() do
                    local v135 = u127[v];
                    local Speed = v.Speed;
                    local v136;

                    if v135 and math.abs(Speed - v135.Last) <= 0.001 then
                        v136 = false;
                    else
                        v135 = {
                            Base = Speed,
                            Last = Speed * Config.OthersSpeed
                        };
                        v136 = true;
                    end;

                    if v136 then
                        u127[v] = v135;
                        v:AdjustSpeed(v135.Last);
                    end;
                end;
            else
                u126[i] = nil;
            end;
        end;
    end);

    return function()

        u129:Disconnect();
        u137:Disconnect();

        for i, v in u125 do
            local v138 = u4[i.ClassName];

            if v and (i.Parent and math.abs(i[v138] - v.Last) <= 0.001) then
                i[v138] = v.Base;
            end;
        end;

        for i, v in u127 do
            if i.IsPlaying and math.abs(i.Speed - v.Last) <= 0.001 then
                i:AdjustSpeed(v.Base);
            end;
        end;
    end;
end;

local function noStart()
    return function()
    end;
end;

local function startMuffle()

    local u139 = {};

    for _, descendant in SoundService:GetDescendants() do
        if descendant:IsA("SoundGroup") and not u3[descendant.Name] then
            local v140 = descendant;

            for _, v in { script.GhostMuffle, script.GhostPitch } do
                local v141 = v:Clone();
                v141.Parent = v140;
                table.insert(u139, v141);
            end;
        end;
    end;

    return function()

        for _, v in u139 do
            v:Destroy();
        end;
    end;
end;

local function startSoundGroups()

    local Soundtrack = SoundService:FindFirstChild("Soundtrack");
    local u142;

    if Soundtrack then
        u142 = Soundtrack:FindFirstChild("Ambience");
    else
        u142 = Soundtrack;
    end;

    local SoundGroup = Instance.new("SoundGroup");
    SoundGroup.Name = "GhostMusic";
    SoundGroup.Parent = SoundService;
    local SoundGroup2 = Instance.new("SoundGroup");
    SoundGroup2.Name = "GhostAmbience";
    SoundGroup2.Parent = SoundService;
    local v143 = not (Soundtrack and Soundtrack:IsA("SoundGroup")) and 1 or Soundtrack.Volume;
    SoundGroup.Volume = v143;
    SoundGroup2.Volume = v143 * (not (u142 and u142:IsA("SoundGroup")) and 1 or u142.Volume);
    local u144 = {};

    local function follow()

        local v145 = not (Soundtrack and Soundtrack:IsA("SoundGroup")) and 1 or Soundtrack.Volume;
        SoundGroup.Volume = v145;
        SoundGroup2.Volume = v145 * (not (u142 and u142:IsA("SoundGroup")) and 1 or u142.Volume);
    end;

    for _, v in { Soundtrack, u142 } do
        if v and v:IsA("SoundGroup") then
            local PropertyChangedSignal = v:GetPropertyChangedSignal("Volume");
            table.insert(u144, PropertyChangedSignal:Connect(follow));
        end;
    end;

    local u146 = {};

    local function take(p147: userdata)

        if p147:IsA("Sound") and (p147.Name == "deathLobby" and not u146[p147]) then
            u146[p147] = true;
            p147.SoundGroup = SoundGroup;
        end;
    end;

    local Themes = workspace:FindFirstChild("Themes");

    if Themes then
        for _, child in Themes:GetChildren() do
            if child:IsA("Sound") and (child.Name == "deathLobby" and not u146[child]) then
                u146[child] = true;
                child.SoundGroup = SoundGroup;
            end;
        end;

        table.insert(u144, Themes.ChildAdded:Connect(take));
    end;

    return {
        Music = SoundGroup,
        Ambience = SoundGroup2
    }, function()

        for _, v in u144 do
            v:Disconnect();
        end;

        for i in u146 do
            if i.Parent and i.SoundGroup == SoundGroup then
                local v148;

                if Soundtrack and Soundtrack:IsA("SoundGroup") then
                    v148 = Soundtrack;
                else
                    v148 = nil;
                end;

                i.SoundGroup = v148;
            end;
        end;

        SoundGroup:Destroy();
        SoundGroup2:Destroy();
    end;
end;

local function clearDarken(p149: userdata?)
    local workspace_CurrentCamera = workspace.CurrentCamera;

    if not workspace_CurrentCamera then
        return;
    end;

    for _, child in workspace_CurrentCamera:GetChildren() do
        if child ~= p149 and (child.Name == script.GhostDarken.Name and child:IsA("ColorCorrectionEffect")) then
            child:Destroy();
        end;
    end;
end;

local function startDarken()

    local u150 = script.GhostDarken:Clone();
    local GhostBrightness = Config.GhostBrightness;

    if typeof(GhostBrightness) ~= "number" then
        GhostBrightness = u150.Brightness;
    end;

    u150.Brightness = GhostBrightness;

    local function attach()

        local workspace_CurrentCamera = workspace.CurrentCamera;

        if workspace_CurrentCamera and u150.Parent ~= workspace_CurrentCamera then
            clearDarken(u150);
            u150.Parent = workspace_CurrentCamera;
        end;
    end;

    local workspace_CurrentCamera = workspace.CurrentCamera;

    if workspace_CurrentCamera and u150.Parent ~= workspace_CurrentCamera then
        clearDarken(u150);
        u150.Parent = workspace_CurrentCamera;
    end;

    local u151 = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(attach);

    return function()

        u151:Disconnect();
        u150:Destroy();
    end;
end;

local function startVignette(p152)

    local u153 = script.GhostVignette:Clone();
    local v154 = u153:FindFirstChildOfClass("ImageLabel");

    if v154 and p152 then
        v154.ImageColor3 = p152;
    end;

    u153.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    return function()

        u153:Destroy();
    end;
end;

local function setProperty(p155: userdata, p156: string, p157: any)
    p155[p156] = p157;
end;

local function addFov(u158: userdata, p159: number, p160: string)

    local u161 = Util:CreateFOVMultiplier(LocalPlayer, p159, p160);

    if u161 and not u161.Parent then
        task.spawn(function()

            local FOVMultipliers = u158:WaitForChild("FOVMultipliers", 10);

            if FOVMultipliers and u161 then
                pcall(setProperty, u161, "Parent", FOVMultipliers);
            end;
        end);
    end;

    return u161;
end;

local function startWarp(u162: userdata)

    local u163 = Util:CreateFOVMultiplier(LocalPlayer, 1, "GhostWarp");

    if u163 and not u163.Parent then
        task.spawn(function()

            local FOVMultipliers = u162:WaitForChild("FOVMultipliers", 10);

            if FOVMultipliers and u163 then
                pcall(setProperty, u163, "Parent", FOVMultipliers);
            end;
        end);
    end;

    local os_clock_ret = os.clock();
    RunService:BindToRenderStep("GhostWarp", Enum.RenderPriority.Camera.Value + 2, function()

        local v164 = os.clock() - os_clock_ret;
        local workspace_CurrentCamera = workspace.CurrentCamera;

        if workspace_CurrentCamera.CameraType ~= Enum.CameraType.Custom then
            return;
        end;

        workspace_CurrentCamera.CFrame = workspace_CurrentCamera.CFrame * CFrame.Angles(0, 0, math.rad(Config.WarpRoll) * math.sin(v164 * Config.WarpSpeed));

        if u163 and u163.Parent then
            u163.Value = 1 + Config.WarpFov * math.sin(v164 * Config.WarpSpeed * 0.7 + 1);
        end;
    end);

    return function()

        RunService:UnbindFromRenderStep("GhostWarp");

        if u163 then
            u163:Destroy();
        end;
    end;
end;

local function getLiving(p165: table, p166: boolean)

    local Players2 = workspace:FindFirstChild("Players");
    local u167 = {};
    local u168 = {};

    local function add(p169: userdata)

        if not (p169:IsA("Model") and (p169 ~= LocalPlayer.Character and not (u168[p169] or p169:HasTag(Config.GhostTag)))) then
            return;
        end;

        local v170 = p169:FindFirstChildOfClass("Humanoid");

        if v170 and v170.Health > 0 then
            u168[p169] = true;
            table.insert(u167, p169);
        end;
    end;

    for _, v in p165 do
        local v171;

        if Players2 then
            v171 = Players2:FindFirstChild(v);
        else
            v171 = Players2;
        end;

        if v171 then
            for _, child in v171:GetChildren() do
                add(child);
            end;
        end;
    end;

    if p166 then
        local Map = workspace:FindFirstChild("Map");

        if Map then
            Map = Map:FindFirstChild("Ingame");
        end;

        local Ragdolls = workspace:FindFirstChild("Ragdolls");
        local workspace_CurrentCamera = workspace.CurrentCamera;

        for _, v in CollectionService:GetTagged(Config.DummyTag) do
            local v172 = Ragdolls ~= nil and v:IsDescendantOf(Ragdolls);

            if not v172 then
                if workspace_CurrentCamera == nil then
                    v172 = false;
                else
                    v172 = v:IsDescendantOf(workspace_CurrentCamera);
                end;
            end;

            if not (v172 or (Players:GetPlayerFromCharacter(v) or Map and v:IsDescendantOf(Map))) and v:IsDescendantOf(workspace) then
                add(v);
            end;
        end;
    end;

    return u167;
end;

local function startHeld(u173: userdata, u174: table, u175: string)

    local u176 = {};
    local u177 = nil;
    local u178 = nil;
    local u179 = {};

    local function hold(p180: userdata)

        if not u176[p180] then
            local v181 = {};

            for _, v in u174 do
                v181[v] = p180:GetAttribute(v) or p180[v];
            end;

            u176[p180] = v181;
        end;

        for _, v in u174 do
            local v182 = u173[v];

            if p180[v] ~= v182 then
                p180[v] = v182;
            end;
        end;
    end;

    local function find()

        u178 = nil;

        for _, child in Lighting:GetChildren() do
            if child.ClassName == u173.ClassName and child ~= u177 then
                u178 = child;
                break;
            end;
        end;

        for _, v in u179 do
            v:Disconnect();
        end;

        table.clear(u179);
        local u183 = u178;

        if u183 then
            for _, v in u174 do
                local PropertyChangedSignal = u183:GetPropertyChangedSignal(v);
                table.insert(u179, PropertyChangedSignal:Connect(function()

                    hold(u183);
                end));
            end;
        end;
    end;

    find();
    local u184 = Lighting.ChildAdded:Connect(find);
    local u185 = Lighting.ChildRemoved:Connect(find);
    RunService:BindToRenderStep(u175, Enum.RenderPriority.Last.Value, function()

        local v186 = u178;

        if u177 and not u177.Parent then
            u177 = nil;
        end;

        if v186 and u177 then
            u177:Destroy();
            u177 = nil;
        end;

        if v186 then
            hold(v186);

            return;
        end;

        if not u177 then
            local v187 = u173:Clone();
            u177 = v187;
            v187.Parent = Lighting;
        end;
    end);

    return function()

        RunService:UnbindFromRenderStep(u175);
        u184:Disconnect();
        u185:Disconnect();

        for _, v in u179 do
            v:Disconnect();
        end;

        if u177 then
            u177:Destroy();
        end;

        for i, v in u176 do
            if i.Parent then
                local v188 = i;

                for i2, v2 in v do
                    v188[i2] = v2;
                end;
            end;
        end;
    end;
end;

local function startFog()

    return startHeld(script.GhostFog, u2, "GhostFog");
end;

local function startSky()

    return startHeld(script.GhostSky, u1, "GhostSky");
end;

local function startRain(p189: userdata)

    local u190 = script.GhostRain:Clone();
    local workspace_CurrentCamera = workspace.CurrentCamera;

    for _, descendant in u190:GetDescendants() do
        if descendant:IsA("Sound") then
            descendant.SoundGroup = p189;
        end;
    end;

    local u191 = RippleMesh:Clone();
    local u192 = nil;

    for _, child in u191:GetChildren() do
        if not child:IsA("SurfaceAppearance") then
            child:Destroy();
        end;
    end;

    local u193 = 1 - u191.Transparency;
    local u194 = {};
    local u195 = 0;
    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.FilterDescendantsInstances = { workspace:FindFirstChild("Players") or workspace_CurrentCamera, workspace_CurrentCamera };

    local function _()

        local Position = workspace_CurrentCamera.CFrame.Position;

        if not u192 or (Position - u192).Magnitude > Config.RainMove then
            u192 = Position;
            u190.CFrame = CFrame.new(Position + Vector3.new(0, Config.RainHeight, 0));
        end;
    end;

    local function splash()

        local v196 = math.random() * 3.141592653589793 * 2;
        local math_random_ret = math.random();
        local v197 = math.sqrt(math_random_ret) * Config.SplashRange;
        local Position = workspace_CurrentCamera.CFrame.Position;
        local v198 = math.cos(v196) * v197;
        local RainHeight = Config.RainHeight;
        local v199 = math.sin(v196) * v197;
        local v200 = Position + Vector3.new(v198, RainHeight, v199);
        local v201 = workspace:Raycast(v200, Vector3.new(0, -Config.RainHeight * 3, 0), RaycastParams_new_ret);

        if not v201 then
            return;
        end;

        local v202 = u191:Clone();
        local CFrame_new_ret = CFrame.new(v201.Position + Vector3.new(0, 1, 0) * Config.RippleLift);
        v202.Size = Vector3.new(0.05, Config.SplashHeight, 0.05);
        v202.CFrame = CFrame_new_ret;
        v202.Parent = workspace_CurrentCamera;
        local v203 = {
            Ring = v202,
            Born = os.clock(),
            At = CFrame_new_ret
        };
        table.insert(u194, v203);
    end;

    local function step()

        local Position = workspace_CurrentCamera.CFrame.Position;

        if not u192 or (Position - u192).Magnitude > Config.RainMove then
            u192 = Position;
            u190.CFrame = CFrame.new(Position + Vector3.new(0, Config.RainHeight, 0));
        end;

        local os_clock_ret = os.clock();

        if u195 <= os_clock_ret then
            u195 = os_clock_ret + 1 / Config.SplashRate;
            splash();
        end;

        for i = #u194, 1, -1 do
            local v204 = u194[i];
            local v205 = (os_clock_ret - v204.Born) / Config.SplashTime;
            local v206;

            if v205 >= 1 then
                v204.Ring:Destroy();
                table.remove(u194, i);
                v206 = i;
            else
                local math_max_ret = math.max((1 - (1 - v205) ^ 3) * Config.SplashSize, 0.05);
                v204.Ring.Size = Vector3.new(math_max_ret, Config.SplashHeight, math_max_ret);
                v204.Ring.CFrame = v204.At;
                v204.Ring.Transparency = 1 - u193 * (1 - v205);
                v206 = i;
            end;
        end;
    end;

    local Position = workspace_CurrentCamera.CFrame.Position;

    if not u192 or (Position - u192).Magnitude > Config.RainMove then
        u192 = Position;
        u190.CFrame = CFrame.new(Position + Vector3.new(0, Config.RainHeight, 0));
    end;

    u190.Parent = workspace_CurrentCamera;
    local u207 = RunService.Heartbeat:Connect(step);

    return function()

        u207:Disconnect();
        u190:Destroy();

        for _, v in u194 do
            v.Ring:Destroy();
        end;

        table.clear(u194);
        u191:Destroy();
    end;
end;

local function toGray(p208)
    local v209 = p208.R * 0.299 + p208.G * 0.587 + p208.B * 0.114;

    return Color3.new(v209, v209, v209);
end;

local function grayLight(p210)
    local v211;

    if math.abs(p210.R - p210.G) < 0.001 then
        v211 = math.abs(p210.G - p210.B) < 0.001;
    else
        v211 = false;
    end;

    return v211;
end;

local function sameColor(p212, p213)
    local v214;

    if math.abs(p212.R - p213.R) < 0.001 and math.abs(p212.G - p213.G) < 0.001 then
        v214 = math.abs(p212.B - p213.B) < 0.001;
    else
        v214 = false;
    end;

    return v214;
end;

local u215 = nil;

local function startGray()

    if u215 then
        u215();
    end;

    local Map = workspace:FindFirstChild("Map");

    if Map then
        Map = Map:FindFirstChild("Ingame");
    end;

    local workspace_Terrain = workspace.Terrain;
    local u216 = not Map and {} or Map:GetDescendants();
    local u217 = {};
    local u218 = {};
    local u219 = 1;

    for _, v in CollectionService:GetTagged(Config.DummyTag) do
        if Map and v:IsDescendantOf(Map) then
            table.insert(u217, v);
        end;
    end;

    local function isDummy(p220: userdata)

        for _, v in u217 do
            if p220:IsDescendantOf(v) then
                return true;
            end;
        end;

        return false;
    end;

    local function remember(p221: userdata, p222: string, p223: any)

        local v224 = u218[p221] or {};
        v224[p222] = p223;
        u218[p221] = v224;
    end;

    local function gray(p225: userdata)

        if u218[p225] or not p225.Parent then
            return;
        end;

        if p225:IsA("BasePart") then
            local v226 = false;

            for _, v in u217 do
                if p225:IsDescendantOf(v) then
                    v226 = true;
                    break;
                end;
            end;

            if v226 then
                return;
            end;

            local v227 = u218[p225] or {};
            v227.Color = p225.Color;
            u218[p225] = v227;
            local v228 = u218[p225] or {};
            v228.Material = p225.Material;
            u218[p225] = v228;
            local v229 = u218[p225] or {};
            v229.MaterialVariant = p225.MaterialVariant;
            u218[p225] = v229;
            local Color = p225.Color;
            local v230 = Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114;
            local v231 = Color3.new(v230, v230, v230).R + Random_new_ret:NextNumber(-Config.GrayVary, Config.GrayVary);
            local math_clamp_ret = math.clamp(v231, Config.GrayRange.Min, Config.GrayRange.Max);
            p225.Color = Color3.new(math_clamp_ret, math_clamp_ret, math_clamp_ret);
            p225.Material = Config.GrayMaterial;
            p225.MaterialVariant = "";

            if p225:IsA("MeshPart") and p225.TextureID ~= "" then
                local v232 = u218[p225] or {};
                v232.TextureID = p225.TextureID;
                u218[p225] = v232;
                p225.TextureID = "";
            end;
        else
            if p225:IsA("SurfaceAppearance") or p225:IsA("Decal") then
                local v233 = u218[p225] or {};
                v233.Parent = p225.Parent;
                u218[p225] = v233;
                p225.Parent = nil;

                return;
            end;

            if p225:IsA("SpecialMesh") and p225.TextureId ~= "" then
                local v234 = u218[p225] or {};
                v234.TextureId = p225.TextureId;
                u218[p225] = v234;
                p225.TextureId = "";

                return;
            end;

            if p225:IsA("ParticleEmitter") or (p225:IsA("Beam") or p225:IsA("Trail")) then
                local v235 = {};

                for _, v in p225.Color.Keypoints do
                    table.insert(v235, ColorSequenceKeypoint.new(v.Time, toGray(v.Value)));
                end;

                local v236 = u218[p225] or {};
                v236.Color = p225.Color;
                u218[p225] = v236;
                p225.Color = ColorSequence.new(v235);

                return;
            end;

            if p225:IsA("Light") then
                local v237 = u218[p225] or {};
                v237.Color = p225.Color;
                u218[p225] = v237;
                local Color = p225.Color;
                local v238 = Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114;
                p225.Color = Color3.new(v238, v238, v238);
            end;
        end;
    end;

    local u239 = {};

    for _, v in Enum.Material:GetEnumItems() do
        local success, result = pcall(workspace_Terrain.GetMaterialColor, workspace_Terrain, v);

        if success then
            u239[v] = result;
            pcall(workspace_Terrain.SetMaterialColor, workspace_Terrain, v, toGray(result));
        end;
    end;

    local WaterColor = workspace_Terrain.WaterColor;
    local v240 = WaterColor.R * 0.299 + WaterColor.G * 0.587 + WaterColor.B * 0.114;
    workspace_Terrain.WaterColor = Color3.new(v240, v240, v240);
    local u241 = {};
    local u242 = {};

    local function grayTint(p243: string)

        local v244 = Lighting[p243];
        local v245 = u242[p243];

        if v245 then
            local v246;

            if math.abs(v244.R - v245.R) < 0.001 and math.abs(v244.G - v245.G) < 0.001 then
                v246 = math.abs(v244.B - v245.B) < 0.001;
            else
                v246 = false;
            end;

            if v246 then
                return;
            end;
        end;

        u241[p243] = v244;
        local v247;

        if math.abs(v244.R - v244.G) < 0.001 then
            v247 = math.abs(v244.G - v244.B) < 0.001;
        else
            v247 = false;
        end;

        if v247 then
            u242[p243] = nil;

            return;
        end;

        local v248 = v244.R * 0.299 + v244.G * 0.587 + v244.B * 0.114;
        local Color3_new_ret = Color3.new(v248, v248, v248);
        u242[p243] = Color3_new_ret;
        Lighting[p243] = Color3_new_ret;
    end;

    local u249 = {};

    for _, v in { "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "FogColor" } do
        local v250 = Lighting[v];
        local v251 = u242[v];
        local v252, v253, v254;

        if v251 then
            local v255;

            if math.abs(v250.R - v251.R) < 0.001 and math.abs(v250.G - v251.G) < 0.001 then
                v255 = math.abs(v250.B - v251.B) < 0.001;
            else
                v255 = false;
            end;

            if not v255 then
                u241[v] = v250;

                if math.abs(v250.R - v250.G) < 0.001 then
                    v252 = math.abs(v250.G - v250.B) < 0.001;
                else
                    v252 = false;
                end;

                if v252 then
                    u242[v] = nil;
                else
                    v253 = v250.R * 0.299 + v250.G * 0.587 + v250.B * 0.114;
                    v254 = Color3.new(v253, v253, v253);
                    u242[v] = v254;
                    Lighting[v] = v254;
                end;
            end;
        else
            u241[v] = v250;

            if math.abs(v250.R - v250.G) < 0.001 then
                v252 = math.abs(v250.G - v250.B) < 0.001;
            else
                v252 = false;
            end;

            if v252 then
                u242[v] = nil;
            else
                v253 = v250.R * 0.299 + v250.G * 0.587 + v250.B * 0.114;
                v254 = Color3.new(v253, v253, v253);
                u242[v] = v254;
                Lighting[v] = v254;
            end;
        end;

        local PropertyChangedSignal = Lighting:GetPropertyChangedSignal(v);
        table.insert(u249, PropertyChangedSignal:Connect(function()

            local v256 = v;
            local v257 = Lighting[v256];
            local v258 = u242[v256];

            if v258 then
                local v259;

                if math.abs(v257.R - v258.R) < 0.001 and math.abs(v257.G - v258.G) < 0.001 then
                    v259 = math.abs(v257.B - v258.B) < 0.001;
                else
                    v259 = false;
                end;

                if v259 then
                    return;
                end;
            end;

            u241[v256] = v257;
            local v260;

            if math.abs(v257.R - v257.G) < 0.001 then
                v260 = math.abs(v257.G - v257.B) < 0.001;
            else
                v260 = false;
            end;

            if v260 then
                u242[v256] = nil;

                return;
            end;

            local v261 = v257.R * 0.299 + v257.G * 0.587 + v257.B * 0.114;
            local Color3_new_ret = Color3.new(v261, v261, v261);
            u242[v256] = Color3_new_ret;
            Lighting[v256] = Color3_new_ret;
        end));
    end;

    local u262;

    if Map then
        u262 = Map.DescendantAdded:Connect(function(p263: userdata)

            table.insert(u216, p263);
        end);
    else
        u262 = nil;
    end;

    local u264 = RunService.Heartbeat:Connect(function()

        local math_min_ret = math.min(u219 + Config.GrayBatch - 1, #u216);

        for i = u219, math_min_ret do
            gray(u216[i]);
            local _ = i;
        end;

        u219 = math_min_ret + 1;

        if u219 > #u216 then
            table.clear(u216);
            u219 = 1;
        end;
    end);

    return function()

        u264:Disconnect();

        if u262 then
            u262:Disconnect();
        end;

        for _, v in u249 do
            v:Disconnect();
        end;

        for i, v in u242 do
            local v265 = Lighting[i];
            local v266;

            if math.abs(v265.R - v.R) < 0.001 and math.abs(v265.G - v.G) < 0.001 then
                v266 = math.abs(v265.B - v.B) < 0.001;
            else
                v266 = false;
            end;

            if v266 then
                Lighting[i] = u241[i];
            end;
        end;

        for i, v in u239 do
            pcall(workspace_Terrain.SetMaterialColor, workspace_Terrain, i, v);
        end;

        workspace_Terrain.WaterColor = WaterColor;
        local u267 = {};

        for i in u218 do
            table.insert(u267, i);
        end;

        local u268 = 0;

        local function restoreNext()

            u268 = u268 + 1;
            local v269 = u267[u268];

            if not v269 then
                return false;
            end;

            for i, v in u218[v269] do
                if i == "Parent" then
                    if v.Parent then
                        pcall(setProperty, v269, i, v);
                    end;
                elseif v269.Parent then
                    pcall(setProperty, v269, i, v);
                end;
            end;

            return true;
        end;

        local function finish()

            if u215 == finish then
                u215 = nil;
            end;

            while restoreNext() do

            end;
        end;

        u215 = finish;
        task.spawn(function()

            while u215 == finish do
                for i = 1, Config.GrayBatch do
                    if not restoreNext() then
                        if u215 == finish then
                            u215 = nil;
                        end;

                        while restoreNext() do

                        end;

                        return;
                    end;

                    local _ = i;
                end;

                RunService.Heartbeat:Wait();
            end;
        end);
    end;
end;

local function startHearts()

    local u270 = LocalPlayer:FindFirstChildOfClass("PlayerGui");
    local u271 = {};

    local function pump(p272: table, p273: number)

        TweenService:Create(p272.Gui.HeartbeatFrame.UIScale, TweenInfo.new(60 / p273 * 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), {
            Scale = Config.HeartPump
        }):Play();
    end;

    local u274 = 0;
    local u281 = RunService.Heartbeat:Connect(function()

        local os_clock_ret = os.clock();

        for _, v in u271 do
            local v275 = v.Stage and Config.HeartBPM[v.Stage];

            if v275 and v.Next <= os_clock_ret then
                v.Next = os_clock_ret + 60 / v275;
                pump(v, v275);
            end;
        end;

        if os_clock_ret - u274 < Config.HeartCheckGap then
            return;
        end;

        u274 = os_clock_ret;
        local v276 = {};

        for _, v in getLiving({ "Survivors" }, false) do
            local v277 = v:FindFirstChild("Torso") or v.PrimaryPart;

            if v277 and v277:IsA("BasePart") then
                v276[v] = true;
                local LayerAt = ghostLayerAt(v277.Position);
                local v278;

                if LayerAt > 0 then
                    v278 = `stage{LayerAt}`;
                else
                    v278 = nil;
                end;

                local v279 = u271[v];

                if v279 and not v279.Gui.Parent then
                    u271[v] = nil;
                    v279 = nil;
                end;

                if not v279 then
                    local v280 = script.GhostHeart:Clone();
                    v280.Enabled = false;
                    v280.Parent = u270;
                    v279 = {
                        Next = 0,
                        Gui = v280
                    };
                    u271[v] = v279;
                end;

                if v279.Torso ~= v277 then
                    v279.Torso = v277;
                    v279.Gui.Adornee = v277;
                end;

                if v279.Stage ~= v278 then
                    v279.Stage = v278;
                    v279.Gui.Enabled = v278 ~= nil;

                    for _, child in v279.Gui.HeartbeatFrame.HeartbeatImages:GetChildren() do
                        if child:IsA("ImageLabel") then
                            child.ImageTransparency = child.Name == v278 and 0 or 1;
                        end;
                    end;
                end;
            end;
        end;

        for i, v in u271 do
            if not v276[i] then
                v.Gui:Destroy();
                u271[i] = nil;
            end;
        end;
    end);

    return function()

        u281:Disconnect();

        for _, v in u271 do
            v.Gui:Destroy();
        end;

        table.clear(u271);
    end;
end;

local function startEsp()

    local u282 = {};

    local function getOrigin()

        local Character = LocalPlayer.Character;

        if Character and Character.Parent then
            return Character:GetPivot().Position;
        end;

        local workspace_CurrentCamera = workspace.CurrentCamera;

        return not workspace_CurrentCamera and Vector3.new(0, 0, 0) or workspace_CurrentCamera.CFrame.Position;
    end;

    local function pickHighlighted(p283: vector)

        local v284 = getLiving({ "Survivors", "Killers" }, false);
        local u285 = {};

        for _, v in v284 do
            u285[v] = (v:GetPivot().Position - p283).Magnitude;
        end;

        table.sort(v284, function(p286: userdata, p287: userdata)

            return u285[p286] < u285[p287];
        end);
        local v288 = {};

        for i = 1, math.min(#v284, Config.EspLimit) do
            local v289 = v284[i];
            v288[v289] = true;
            local v290 = u282[v289];

            if not (v290 and v290.Parent) then
                v290 = Instance.new("Highlight");
                v290.Name = "GhostEsp";
                v290.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                v290.Enabled = false;
                v290.FillTransparency = 1;
                v290.OutlineTransparency = 1;
                v290.Adornee = v289;
                v290.Parent = v289;
                u282[v289] = v290;
            end;

            local v291 = Config.EspColors[not v289.Parent and "" or v289.Parent.Name] or Config.EspColors.Survivors;
            local v292;

            if v290 and v290.FillColor ~= v291 then
                v290.FillColor = v291;
                v290.OutlineColor = v291;
                v292 = i;
            else
                v292 = i;
            end;
        end;

        for i, v in u282 do
            if not v288[i] then
                v:Destroy();
                u282[i] = nil;
            end;
        end;
    end;

    local function fadeHighlights(p293: vector)

        for i, v in u282 do
            if v.Parent then
                local v294 = ((i:GetPivot().Position - p293).Magnitude - Config.EspFadeNear) / math.max(Config.EspFadeFar - Config.EspFadeNear, 1);
                local math_clamp_ret = math.clamp(v294, 0, 1);
                local v295 = 1 - (1 - Config.EspFillTransparency) * math_clamp_ret;
                local v296 = 1 - math_clamp_ret;

                if math.abs(v.FillTransparency - v295) > 0.005 or v295 == 1 ~= (v.FillTransparency == 1) then
                    v.FillTransparency = v295;
                end;

                if math.abs(v.OutlineTransparency - v296) > 0.005 or v296 == 1 ~= (v.OutlineTransparency == 1) then
                    v.OutlineTransparency = v296;
                end;

                if v.Enabled ~= (math_clamp_ret > 0) then
                    v.Enabled = math_clamp_ret > 0;
                end;
            end;
        end;
    end;

    local u297 = 0;
    local u299 = RunService.Heartbeat:Connect(function()

        local Character = LocalPlayer.Character;
        local v298;

        if Character and Character.Parent then
            v298 = Character:GetPivot().Position;
        else
            local workspace_CurrentCamera = workspace.CurrentCamera;
            v298 = not workspace_CurrentCamera and Vector3.new(0, 0, 0) or workspace_CurrentCamera.CFrame.Position;
        end;

        local os_clock_ret = os.clock();

        if os_clock_ret - u297 >= Config.HeartCheckGap then
            u297 = os_clock_ret;
            pickHighlighted(v298);
        end;

        fadeHighlights(v298);
    end);

    return function()

        u299:Disconnect();

        for _, v in u282 do
            v:Destroy();
        end;

        table.clear(u282);
    end;
end;

local function startPrompt(p300: string, u301: (...any) -> ...any)

    local u302 = script.ItemOffer:Clone();
    local Holder = u302.Holder;
    Holder.Label.Text = p300;
    Holder.Price.Visible = false;
    Holder.Icon.Visible = false;
    u302.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui");
    local Label = Holder.Label;
    local Key = Holder.KeyFrame.Key;
    local u303 = {
        Label = Label.TextSize,
        Key = Key.TextSize,
        Size = Holder.Size,
        Position = Holder.Position
    };

    local function fit()

        if Device:GetPlayerDevice() ~= "Mobile" then
            Label.TextSize = u303.Label;
            Key.TextSize = u303.Key;
            Holder.Size = u303.Size;
            Holder.Position = u303.Position;

            return;
        end;

        local math_round_ret = math.round(u302.AbsoluteSize.Y * 0.05);
        local math_min_ret = math.min(math_round_ret, u303.Label);
        Label.TextSize = math_min_ret;
        Key.TextSize = math.round(u303.Key * math_min_ret / u303.Label);
        Holder.Size = UDim2.new(u303.Size.X.Scale, u303.Size.X.Offset, 0, math_min_ret);
        Holder.Position = UDim2.new(u303.Position.X.Scale, u303.Position.X.Offset, 0.84, 0);
    end;

    fit();
    local u304 = u302:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit);
    local Ring = Holder.KeyFrame.Ring;
    local Progress = Ring.Progress;
    local UIGradient = Ring.LeftGradient.ProgressBarImage.UIGradient;
    local UIGradient2 = Ring.RightGradient.ProgressBarImage.UIGradient;
    local u305 = nil;
    Progress.Value = 0;
    Progress.Changed:Connect(function(p306: number)

        local math_clamp_ret = math.clamp(p306 * 360, 0, 360);
        UIGradient.Rotation = math.clamp(math_clamp_ret, 180, 360);
        UIGradient2.Rotation = math.clamp(math_clamp_ret, 0, 180);
    end);

    local function stopHold()

        if u305 then
            u305:Cancel();
            u305 = nil;
        end;

        Progress.Value = 0;
    end;

    local u307 = (-1 / 0);

    local function isReady()

        local Attribute = LocalPlayer:GetAttribute(Config.SwitchAttribute);
        local v308;

        if os.clock() - u307 >= Config.SwitchWait then
            v308 = typeof(Attribute) ~= "number" and true or Attribute <= workspace:GetServerTimeNow();
        else
            v308 = false;
        end;

        return v308;
    end;

    local function startHold()

        if not u305 then
            local Attribute = LocalPlayer:GetAttribute(Config.SwitchAttribute);
            local v309;

            if os.clock() - u307 >= Config.SwitchWait then
                v309 = typeof(Attribute) ~= "number" and true or Attribute <= workspace:GetServerTimeNow();
            else
                v309 = false;
            end;

            if v309 then
                local u310 = TweenService:Create(Progress, TweenInfo.new(Config.OfferHoldTime, Enum.EasingStyle.Linear), {
                    Value = 1
                });
                u310.Completed:Once(function(p311)

                    if u305 == u310 and p311 == Enum.PlaybackState.Completed then
                        u305 = nil;
                        Progress.Value = 0;
                        u307 = os.clock();
                        u301();
                    end;
                end);
                u305 = u310;
                u310:Play();
            end;
        end;
    end;

    local Attribute = LocalPlayer:GetAttribute(Config.SwitchAttribute);
    local v312;

    if os.clock() - u307 >= Config.SwitchWait then
        v312 = typeof(Attribute) ~= "number" and true or Attribute <= workspace:GetServerTimeNow();
    else
        v312 = false;
    end;

    u302.Enabled = v312;
    local u314 = RunService.Heartbeat:Connect(function()

        local Attribute2 = LocalPlayer:GetAttribute(Config.SwitchAttribute);
        local v313;

        if os.clock() - u307 >= Config.SwitchWait then
            v313 = typeof(Attribute2) ~= "number" and true or Attribute2 <= workspace:GetServerTimeNow();
        else
            v313 = false;
        end;

        if u302.Enabled ~= v313 then
            u302.Enabled = v313;
        end;
    end);
    local u315 = {};
    local u317 = ProximityPromptService.PromptShown:Connect(function(p316: userdata)

        u315[p316] = true;
    end);
    local u319 = ProximityPromptService.PromptHidden:Connect(function(p318: userdata)

        u315[p318] = nil;
    end);

    local function isPromptUp()

        for i in u315 do
            if i.Parent and i.Enabled then
                return true;
            end;

            u315[i] = nil;
        end;

        return false;
    end;

    local function isPromptKey(p320: userdata)

        return p320.KeyCode == Config.ItemKey and true or p320.KeyCode == Config.ItemKeyConsole;
    end;

    local u324 = UserInputService.InputBegan:Connect(function(p321: userdata, p322: boolean)

        if not (p322 or p321.KeyCode ~= Config.ItemKey and p321.KeyCode ~= Config.ItemKeyConsole) then
            local v323 = false;

            for i in u315 do
                if i.Parent and i.Enabled then
                    v323 = true;
                    break;
                end;

                u315[i] = nil;
            end;

            if not v323 then
                startHold();
            end;
        end;
    end);
    local u326 = UserInputService.InputEnded:Connect(function(p325: userdata)

        if p325.KeyCode == Config.ItemKey and true or p325.KeyCode == Config.ItemKeyConsole then
            if u305 then
                u305:Cancel();
                u305 = nil;
            end;

            Progress.Value = 0;
        end;
    end);
    local u327 = Holder.MouseButton1Down:Connect(startHold);
    local u328 = Holder.MouseButton1Up:Connect(stopHold);
    local u329 = Holder.MouseLeave:Connect(stopHold);
    local Frame = Instance.new("Frame");
    Frame.Name = "TouchDot";
    Frame.AnchorPoint = Vector2.new(0.5, 0.5);
    Frame.Position = UDim2.fromScale(0.5, 0.5);
    Frame.Size = UDim2.fromScale(0.5, 0.5);
    Frame.BackgroundColor3 = Key.TextColor3;
    Frame.BorderSizePixel = 0;
    Frame.ZIndex = Key.ZIndex;
    Frame.Visible = false;
    local UICorner = Instance.new("UICorner");
    UICorner.CornerRadius = UDim.new(0.5, 0);
    UICorner.Parent = Frame;
    Frame.Parent = Holder.KeyFrame;

    local function showKey()

        local PlayerDevice = Device:GetPlayerDevice();
        Key.Text = PlayerDevice == "Console" and "X" or (PlayerDevice == "Mobile" and "" or Config.ItemKey.Name);
        Frame.Visible = PlayerDevice == "Mobile";
    end;

    local PlayerDevice = Device:GetPlayerDevice();
    Key.Text = PlayerDevice == "Console" and "X" or (PlayerDevice == "Mobile" and "" or Config.ItemKey.Name);
    Frame.Visible = PlayerDevice == "Mobile";
    local u330 = Device.Changed:Connect(function()

        local PlayerDevice2 = Device:GetPlayerDevice();
        Key.Text = PlayerDevice2 == "Console" and "X" or (PlayerDevice2 == "Mobile" and "" or Config.ItemKey.Name);
        Frame.Visible = PlayerDevice2 == "Mobile";
        fit();
    end);

    return function()

        for _, v in {
            u324,
            u326,
            u327,
            u328,
            u329,
            u330,
            u317,
            u319,
            u314,
            u304
        } do
            v:Disconnect();
        end;

        if u305 then
            u305:Cancel();
            u305 = nil;
        end;

        Progress.Value = 0;
        u302:Destroy();
    end;
end;

local function startLeavePrompt()

    return startPrompt(Config.LeaveText, function()

        Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", "Leave");
    end);
end;

local u331 = nil;

local function refreshJoin()

    local Character = LocalPlayer.Character;
    local Players2 = workspace:FindFirstChild("Players");

    if Players2 then
        Players2 = Players2:FindFirstChild("Spectating");
    end;

    local v332;

    if LocalPlayer:GetAttribute("FBTitleActive") ~= true and workspace:GetAttribute(Config.JoinAttribute) == true and (Character ~= nil and (Players2 ~= nil and Character.Parent == Players2)) then
        v332 = not Character:HasTag(Config.GhostTag) and LocalPlayer:GetAttribute(Config.Attribute) ~= true;
    else
        v332 = false;
    end;

    if v332 and not u331 then
        u331 = startPrompt(Config.JoinText, function()

            Network:FireServerConnection(Config.Remote, "REMOTE_EVENT", "Join");
        end);

        return;
    end;

    if not v332 and u331 then
        u331();
        u331 = nil;
    end;
end;

local function setResetButton(u333)

    task.spawn(function()

        for i = 1, 10 do
            if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u333) then
                return;
            end;

            task.wait(0.5);
            local _ = i;
        end;
    end);
end;

local function startResetButton()

    local u334 = script.ResetBind:Clone();
    u334.Event:Connect(function()

        Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", "Leave");
    end);
    task.spawn(function()

        for i = 1, 10 do
            if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u334) then
                return;
            end;

            task.wait(0.5);
            local _ = i;
        end;
    end);
    local u335 = true;
    task.spawn(function()

        while u335 do
            task.wait(0.5);

            if u335 then
                pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u334);
            end;
        end;
    end);

    return function()

        u335 = false;
        local u336 = true;
        task.spawn(function()

            for i = 1, 10 do
                if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u336) then
                    return;
                end;

                task.wait(0.5);
                local _ = i;
            end;
        end);
        u334:Destroy();
    end;
end;

local function startSprintBoost(character)
    local savedSpeed = Sprinting.SprintSpeed
    local savedDisabled = Sprinting.StaminaLossDisabled
    local savedMobile
    local button = Sprinting.MobileButton
    if button then savedMobile = {button.AnchorPoint, button.Position, button.Size} end
    local timeMoving = 0
    local boosted = false
    Sprinting.StaminaLossDisabled = true
    Sprinting.SprintSpeed = Config.FlySpeed
    if Sprinting.Resync then Sprinting:Resync() end
    local connection = RunService.Heartbeat:Connect(function(dt)
        if LocalPlayer.Character ~= character then return end
        local root = character.PrimaryPart
        local moving = root and (root.AssemblyLinearVelocity * Vector3.new(1,0,1)).Magnitude > .5
        timeMoving = Sprinting.IsSprinting and moving and timeMoving + dt or 0
        local nextBoost = timeMoving > Config.SprintBoostAfter
        if nextBoost ~= boosted then
            boosted = nextBoost
            Sprinting.SprintSpeed = Config.FlySpeed * (boosted and Config.SprintBoost or 1)
            if Sprinting.Resync then Sprinting:Resync() end
        end
    end)
    return function()
        connection:Disconnect()
        if button and button.Parent and savedMobile then
            button.AnchorPoint = savedMobile[1]; button.Position = savedMobile[2]; button.Size = savedMobile[3]
        end
        if LocalPlayer.Character == character then
            Sprinting.SprintSpeed = savedSpeed
            Sprinting.StaminaLossDisabled = savedDisabled
            if Sprinting.Resync then Sprinting:Resync() end
        end
    end
end

local function startFly(p345: userdata)

    local PrimaryPart = p345.PrimaryPart;
    local u346 = p345:FindFirstChildOfClass("Humanoid");

    if not (PrimaryPart and u346) then
        return function()
        end;
    end;

    local u347 = script.FlyAttachment:Clone();
    u347.Parent = PrimaryPart;
    local u348 = script.FlyVelocity:Clone();
    u348.Attachment0 = u347;
    u348.Parent = PrimaryPart;
    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.RespectCanCollide = true;
    RaycastParams_new_ret.CollisionGroup = "FBGhosts";
    RaycastParams_new_ret.FilterDescendantsInstances = { p345, workspace:FindFirstChild("Players") or p345, workspace.CurrentCamera };
    local u353 = RunService.Heartbeat:Connect(function(dt)

        local LookVector = workspace.CurrentCamera.CFrame.LookVector;
        local Vector3_new_ret = Vector3.new(LookVector.X, 0, LookVector.Z);
        local MoveDirection = u346.MoveDirection;
        local v349 = Vector3_new_ret.Magnitude <= 0.01 and 0 or MoveDirection:Dot(Vector3_new_ret.Unit);
        local v350 = u346.Jump or (UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA));
        local math_clamp_ret = math.clamp(LookVector.Y * v349 + (v350 and 1 or 0), -1, 1);
        local v351 = MoveDirection + Vector3.new(0, math_clamp_ret, 0);

        if v351.Magnitude > 1 then
            v351 = v351.Unit;
        end;

        local v352 = v351 * (Sprinting.IsSprinting and Sprinting.SprintSpeed or Config.FlySpeed) * (os.clock() >= u14 and 1 or Config.HauntSlow);

        if v352.Y > 0 and not workspace:Raycast(PrimaryPart.Position, Vector3.new(0, -Config.FlyMaxHeight, 0), RaycastParams_new_ret) then
            v352 = Vector3.new(v352.X, 0, v352.Z);
        elseif v352.Y < 0 and workspace:Raycast(PrimaryPart.Position, Vector3.new(0, -(u346.HipHeight + PrimaryPart.Size.Y / 2 + 1), 0), RaycastParams_new_ret) then
            v352 = Vector3.new(v352.X, 0, v352.Z);
        end;

        if v352.Magnitude > .01 then
            local wall = workspace:Spherecast(PrimaryPart.Position, .8, v352 * math.min(dt, .1), RaycastParams_new_ret)
            if wall then
                local toward = v352:Dot(wall.Normal)
                if toward < 0 then v352 -= wall.Normal * toward end
            end
        end
        u348.VectorVelocity = v352;
    end);

    return function()

        u353:Disconnect();
        u348:Destroy();
        u347:Destroy();
    end;
end;

local function startPicking(p354: userdata, u355: table, u356: number, p357)

    local PrimaryPart = p354.PrimaryPart;
    local u358 = script.FlyAttachment:Clone();
    u358.Parent = PrimaryPart;
    local u359 = script.FlyAttachment:Clone();
    u359.Parent = workspace.Terrain;
    local u360 = script.AimBeam:Clone();
    u360.Attachment0 = u358;
    u360.Attachment1 = u359;
    u360.Color = ColorSequence.new(p357);
    u360.Parent = u359;
    local u361 = script.AimParticle:Clone();
    u361.Color = ColorSequence.new(p357);
    u361.Parent = u359;
    local u362 = script.AimTarget:Clone();
    u362.Color = p357;
    local u363 = nil;
    local u371 = RunService.RenderStepped:Connect(function()

        local workspace_CurrentCamera = workspace.CurrentCamera;
        local math_rad_ret = math.rad(Config.CheerAngle);
        local v364 = nil;

        for _, v in getLiving(u355, false) do
            local v365 = v:IsA("Model") and v.PrimaryPart;

            if v365 and Players:GetPlayerFromCharacter(v) and (v ~= LocalPlayer.Character and not (v:HasTag(Config.GhostTag) or PrimaryPart and u356 < (v365.Position - PrimaryPart.Position).Magnitude)) then
                local v366 = (v365.Position - workspace_CurrentCamera.CFrame.Position).Unit:Dot(workspace_CurrentCamera.CFrame.LookVector);
                local math_clamp_ret = math.clamp(v366, -1, 1);
                local math_acos_ret = math.acos(math_clamp_ret);

                if math_acos_ret < math_rad_ret then
                    v364 = v365;
                    math_rad_ret = math_acos_ret;
                end;
            end;
        end;

        local v367;

        if v364 then
            v367 = v364.Parent;
        else
            v367 = v364;
        end;

        if not (v367 and v367:IsA("Model")) then
            v367 = nil;
        end;

        u363 = v367;
        local v368;

        if u363 == nil then
            v368 = false;
        else
            v368 = v364 ~= nil;
        end;

        u360.Enabled = v368;
        u361.Enabled = v368;

        if not (v368 and v364) then
            u362.Parent = nil;

            return;
        end;

        local v369 = u358.WorldPosition - v364.Position;
        local v370;

        if v369.Magnitude > 0.01 then
            v370 = v364.Position + v369.Unit * 1.5;
        else
            v370 = v364.Position;
        end;

        u359.WorldPosition = v370;
        u362:PivotTo(CFrame.lookAt(v370, u358.WorldPosition));
        u362.Parent = workspace.Terrain;
    end);

    return function()

        u371:Disconnect();
        u358:Destroy();
        u359:Destroy();
        u362:Destroy();

        return u363;
    end;
end;

local function showLine(p372: userdata, u373: string, p374: boolean, u375: number?)

    local u376 = p372:FindFirstChild("Head") or p372.PrimaryPart;
    local v377 = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if not (u376 and (u376:IsA("BasePart") and v377)) then
        return;
    end;

    if u13 then
        u13();
    end;

    local u378;

    if p374 then
        u378 = script.CheerHighlight:Clone();
    else
        u378 = nil;
    end;

    if u378 then
        u378.Adornee = p372;
        u378.Parent = p372;
    end;

    local u379 = script.CheerGui:Clone();
    u379.Parent = v377;
    local u380 = u379:FindFirstChildOfClass("TextLabel");
    local u383 = RunService.RenderStepped:Connect(function()

        if not u380 then
            return;
        end;

        local v381, v382 = workspace.CurrentCamera:WorldToViewportPoint(u376.Position + Vector3.new(0, u376.Size.Y + 1, 0));
        u380.Visible = v382;
        u380.Position = UDim2.fromOffset(v381.X, v381.Y);
    end);

    local function stop()

        u383:Disconnect();

        if u378 then
            u378:Destroy();
        end;

        u379:Destroy();

        if u13 == stop then
            u13 = nil;
        end;
    end;

    u13 = stop;
    task.spawn(function()

        RunService.RenderStepped:Wait();
        local v384 = not u380 and {} or DeathChoice.TypeOut(u380, u373, function()

            return u379.Parent == nil;
        end, Config.CheerColor);
        task.wait(u375 or Config.CheerTime);

        if u13 ~= stop then
            return;
        end;

        local TweenInfo_new_ret = TweenInfo.new(Config.CheerFadeTime);

        for _, v in v384 do
            if v.Parent then
                TweenService:Create(v, TweenInfo_new_ret, {
                    TextTransparency = 1,
                    TextStrokeTransparency = 1
                }):Play();
            end;
        end;

        if u378 then
            TweenService:Create(u378, TweenInfo_new_ret, {
                FillTransparency = 1,
                OutlineTransparency = 1
            }):Play();
        end;

        task.wait(Config.CheerFadeTime);

        if u13 == stop then
            u383:Disconnect();

            if u378 then
                u378:Destroy();
            end;

            u379:Destroy();

            if u13 == stop then
                u13 = nil;
            end;
        end;
    end);
end;

local function showCheer(p385, p386)

    local Character = LocalPlayer.Character;
    local v387 = Config.CheerLines[typeof(p386) ~= "number" and 1 or p386] or Config.CheerLines[1];

    if typeof(p385) == "string" and Character then
        showLine(Character, string.gsub(v387.Got, "%[USERNAME%]", p385), true);
    end;
end;

local function showHaunt(p388)

    if typeof(p388) == "Instance" and p388:IsA("Model") then
        u16[p388] = os.clock() + Config.HauntTime;
    end;
end;

local function playAnim(p389: userdata, p390: string, p391: boolean)
    local v392 = p389:FindFirstChildOfClass("Humanoid");

    if v392 then
        v392 = v392:FindFirstChildOfClass("Animator");
    end;

    local v393 = script.Animations:FindFirstChild(p390);

    if not (v392 and (v393 and v393:IsA("Animation"))) then
        return nil;
    end;

    local v394 = v392:LoadAnimation(v393);
    v394.Priority = Enum.AnimationPriority.Action2;
    v394.Looped = p391;
    v394:Play();

    return v394;
end;

local function playHaunt(p395: userdata)

    Sounds:Play(Config.HauntSound, {
        SoundGroup = Bypass
    });
    local u396 = playAnim(p395, "Haunt", false);
    u14 = os.clock() + Config.HauntTime;
    Util:CreateSpeedMultiplier(p395, Config.HauntSlow, "GhostHaunt", Config.HauntTime);
    task.delay(Config.HauntTime, function()

        if u396 then
            u396:Stop(0.2);
        end;
    end);
end;

local function startAbilities(u397: userdata, u398: table)

    local v399 = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if v399 then
        v399 = v399:FindFirstChild("MainUI");
    end;

    if not v399 then
        return function()
        end;
    end;

    local AbilityIcon = ReplicatedStorage.Assets.UI.AbilityIcon;
    local u400 = ReplicatedStorage.Systems.Player.UI.CustomBackpack.Backpack:Clone();
    local AnchorPoint = u400.AnchorPoint;
    local UIListLayout = u400.UIListLayout;
    u400.Name = "GhostAbilities";
    u400.Size = Config.AbilityBarSize;
    u400.Position = Config.AbilityBarPosition;
    UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right;
    u400.Parent = v399;
    local u401 = ReplicatedStorage.Systems.Player.Networks.ActorNetwork.ButtonPath:Clone();
    local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint");
    local u402 = false;
    local u403 = DataHandler:ReadPath("Settings");
    local u404 = {};

    local function keyOf(p405: table)

        local v406 = Device:GetPlayerDevice() == "Console";
        local v407 = u403;

        if v407 then
            local v408;

            if v406 then
                v408 = `{p405.Key}~Console`;
            else
                v408 = p405.Key;
            end;

            v407 = u403:FindFirstChild(v408, true);
        end;

        if not (v407 and v407:IsA("StringValue")) then
            return "";
        end;

        local Value = v407.Value;

        for _, v in u18 do
            Value = string.gsub(Value, v[1], v[2]);
        end;

        return Value;
    end;

    local function show(p409: table)

        local v410 = u404[p409];
        local Top = v410.Clipping.Top;
        local v411;

        if p409.On then
            v411 = Config.AbilityOnColor;
        else
            v411 = Color3.new(1, 1, 1);
        end;

        Top.ImageColor3 = v411;
        v410.KeybindName.Text = keyOf(p409);
    end;

    local function press(p412: table, p413: userdata)

        local os_clock_ret = os.clock();

        if os_clock_ret - p412.Last < p412.Gap or p412.Hold and p412.On then
            return;
        end;

        if p412.Hold then
            p412.Input = p413;
        else
            p412.Last = os_clock_ret;
        end;

        p412.On = not p412.On;
        p412.Use(p412.On);
        local v414 = u404[p412];
        local Top = v414.Clipping.Top;
        local v415;

        if p412.On then
            v415 = Config.AbilityOnColor;
        else
            v415 = Color3.new(1, 1, 1);
        end;

        Top.ImageColor3 = v415;
        v414.KeybindName.Text = keyOf(p412);
    end;

    local function release(p416: table, p417: userdata)

        if p416.Hold and (p416.On and p416.Input == p417) then
            p416.Input = nil;
            p416.On = false;
            p416.Use(false);
            local v418 = u404[p416];
            local Top = v418.Clipping.Top;
            local v419;

            if p416.On then
                v419 = Config.AbilityOnColor;
            else
                v419 = Color3.new(1, 1, 1);
            end;

            Top.ImageColor3 = v419;
            v418.KeybindName.Text = keyOf(p416);
        end;
    end;

    local function placeMobile()

        if not u402 or LocalPlayer.Character ~= u397 then
            return;
        end;

        local MobileButton = Sprinting.MobileButton;

        if MobileButton then
            MobileButton.AnchorPoint = Vector2.zero;
            MobileButton.Size = UDim2_fromOffset_ret;
            MobileButton.Position = UDim2_new_ret;
        end;

        u400.AnchorPoint = Vector2.zero;
        u400.Position = UDim2_new_ret;
        u400.Size = UDim2_fromOffset_ret + UDim2.fromScale(0.075, 0.075);
    end;

    local function arrange()

        u401.Thickness = u401.Thickness == 2 and 1 or 2;

        for i, v in u398 do
            u404[v].Position = u401:GetPositionOnCurveArcLength(i / (#u398 + 1));
        end;
    end;

    local u420 = {};

    local function layout()

        u402 = Device:GetPlayerDevice() == "Mobile";
        local v421;

        if u402 then
            v421 = nil;
        else
            v421 = u400;
        end;

        UIListLayout.Parent = v421;
        local v422;

        if u402 then
            v422 = u400;
        else
            v422 = nil;
        end;

        u401.Parent = v422;
        local v423;

        if u402 then
            v423 = u400;
        else
            v423 = nil;
        end;

        UIAspectRatioConstraint.Parent = v423;

        for _, v in u404 do
            v.KeybindName.Visible = not u402;
            local v424;

            if u402 then
                v424 = Vector2.new(0.5, 0.5);
            else
                v424 = AbilityIcon.AnchorPoint;
            end;

            v.AnchorPoint = v424;
            local v425;

            if u402 then
                v425 = UDim2.fromScale(0.45, 0.45);
            else
                v425 = AbilityIcon.Size;
            end;

            v.Size = v425;
        end;

        if u402 then
            if u402 and LocalPlayer.Character == u397 then
                local MobileButton = Sprinting.MobileButton;

                if MobileButton then
                    MobileButton.AnchorPoint = Vector2.zero;
                    MobileButton.Size = UDim2_fromOffset_ret;
                    MobileButton.Position = UDim2_new_ret;
                end;

                u400.AnchorPoint = Vector2.zero;
                u400.Position = UDim2_new_ret;
                u400.Size = UDim2_fromOffset_ret + UDim2.fromScale(0.075, 0.075);
            end;

            arrange();

            return;
        end;

        u400.AnchorPoint = AnchorPoint;
        u400.Size = Config.AbilityBarSize;
        u400.Position = Config.AbilityBarPosition;
    end;

    local u426 = {};

    local function drawCooldowns()

        local os_clock_ret = os.clock();

        for _, v in u398 do
            local v427 = os_clock_ret - v.Last >= v.Gap;

            if v.Gap >= 1 and (not v427 or u420[v]) then
                u420[v] = not v427;
                local v428 = u404[v];
                local math_clamp_ret = math.clamp((os_clock_ret - v.Last) / v.Gap, 0, 1);
                local v429 = v.Gap - (os_clock_ret - v.Last);
                v428.Clipping.Size = UDim2.fromScale(1, math_clamp_ret);
                v428.Clipping.Top.Size = UDim2.fromScale(1, math_clamp_ret == 0 and 0 or 1 / math_clamp_ret);
                local CooldownTime = v428.CooldownTime;
                local v430;

                if v427 then
                    v430 = "";
                elseif v429 < 10 then
                    v430 = string.format("%.1f", v429);
                else
                    local math_round_ret = math.round(v429);
                    v430 = tostring(math_round_ret);
                end;

                CooldownTime.Text = v430;
            end;
        end;
    end;

    local function isPressed(p431: table, p432: userdata)

        for _, v in { p431.Key, (`{p431.Key}~Console`) } do
            local v433 = u403 and u403:FindFirstChild(v, true);

            if v433 and (v433:IsA("StringValue") and (p432.KeyCode.Name == v433.Value or p432.UserInputType.Name == v433.Value)) then
                return true;
            end;
        end;

        return false;
    end;

    for i, v in u398 do
        local v434 = AbilityIcon:Clone();
        v434.Name = v.Name;
        v434.Image = v.Icon;
        v434.Clipping.Top.Image = v.Icon;
        v434.AbilityName.Text = v.Name;
        v434.FlavorText.Visible = false;
        v434.CooldownTime.Text = "";
        v434.Charges.Text = "";
        v434.LayoutOrder = i;
        v434.Parent = u400;
        u404[v] = v434;
        local v435 = u404[v];
        local Top = v435.Clipping.Top;
        local v436;

        if v.On then
            v436 = Config.AbilityOnColor;
        else
            v436 = Color3.new(1, 1, 1);
        end;

        Top.ImageColor3 = v436;
        v435.KeybindName.Text = keyOf(v);
        table.insert(u426, v434.InputBegan:Connect(function(p437: userdata)

            if p437.UserInputType == Enum.UserInputType.MouseButton1 or p437.UserInputType == Enum.UserInputType.Touch then
                press(v, p437);
            end;
        end));
    end;

    table.insert(u426, UserInputService.InputBegan:Connect(function(p438: userdata, p439: boolean)

        if p439 then
            return;
        end;

        for _, v in u398 do
            if isPressed(v, p438) then
                press(v, p438);
            end;
        end;
    end));
    table.insert(u426, UserInputService.InputEnded:Connect(function(p440: userdata)

        for _, v in u398 do
            if v.Hold and (v.On and v.Input == p440) then
                v.Input = nil;
                v.On = false;
                v.Use(false);
                local v441 = u404[v];
                local Top = v441.Clipping.Top;
                local v442;

                if v.On then
                    v442 = Config.AbilityOnColor;
                else
                    v442 = Color3.new(1, 1, 1);
                end;

                Top.ImageColor3 = v442;
                v441.KeybindName.Text = keyOf(v);
            end;
        end;
    end));
    table.insert(u426, Device.Changed:Connect(function()

        for _, v in u398 do
            local v443 = u404[v];
            local Top = v443.Clipping.Top;
            local v444;

            if v.On then
                v444 = Config.AbilityOnColor;
            else
                v444 = Color3.new(1, 1, 1);
            end;

            Top.ImageColor3 = v444;
            v443.KeybindName.Text = keyOf(v);
        end;

        layout();
    end));
    table.insert(u426, RunService.RenderStepped:Connect(drawCooldowns));
    layout();
    local MobileButton = Sprinting.MobileButton;

    if MobileButton then
        local PropertyChangedSignal = MobileButton:GetPropertyChangedSignal("Position");
        table.insert(u426, PropertyChangedSignal:Connect(placeMobile));
    end;

    local task_delay_ret = task.delay(0.25, function()

        while true do
            if u402 then
                if u402 and LocalPlayer.Character == u397 then
                    local MobileButton2 = Sprinting.MobileButton;

                    if MobileButton2 then
                        MobileButton2.AnchorPoint = Vector2.zero;
                        MobileButton2.Size = UDim2_fromOffset_ret;
                        MobileButton2.Position = UDim2_new_ret;
                    end;

                    u400.AnchorPoint = Vector2.zero;
                    u400.Position = UDim2_new_ret;
                    u400.Size = UDim2_fromOffset_ret + UDim2.fromScale(0.075, 0.075);
                end;

                arrange();
            end;

            task.wait(1);
        end;
    end);

    return function()

        task.cancel(task_delay_ret);

        for _, v in u426 do
            v:Disconnect();
        end;

        for _, v in u398 do
            if v.On then
                v.On = false;
                v.Use(false, true);
            end;
        end;

        u400:Destroy();
        UIListLayout:Destroy();
        u401:Destroy();
        UIAspectRatioConstraint:Destroy();
    end;
end;

local function startFollow(u445: userdata)

    local workspace_CurrentCamera = workspace.CurrentCamera;

    if not workspace_CurrentCamera then
        return function()
        end;
    end;

    local function _(p446: boolean)

        local v447 = u445:FindFirstChildOfClass("Humanoid");
        local CameraSubject = workspace_CurrentCamera.CameraSubject;

        if not (v447 and (LocalPlayer.Character == u445 and workspace_CurrentCamera.CameraType ~= Enum.CameraType.Scriptable)) then
            return;
        end;

        local v448 = CameraSubject == nil and true or not CameraSubject:IsDescendantOf(workspace);

        if p446 then
            if CameraSubject == nil then
                p446 = false;
            else
                p446 = not CameraSubject:IsDescendantOf(u445);
            end;
        end;

        if v448 or p446 then
            workspace_CurrentCamera.CameraSubject = v447;
        end;
    end;

    local v449 = u445:FindFirstChildOfClass("Humanoid");
    local CameraSubject = workspace_CurrentCamera.CameraSubject;

    if v449 and (LocalPlayer.Character == u445 and workspace_CurrentCamera.CameraType ~= Enum.CameraType.Scriptable) then
        local v450 = CameraSubject == nil and true or not CameraSubject:IsDescendantOf(workspace);
        local v451;

        if CameraSubject == nil then
            v451 = false;
        else
            v451 = not CameraSubject:IsDescendantOf(u445);
        end;

        if v450 or v451 then
            workspace_CurrentCamera.CameraSubject = v449;
        end;
    end;

    local u453 = workspace_CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()

        local v452 = u445:FindFirstChildOfClass("Humanoid");
        local CameraSubject2 = workspace_CurrentCamera.CameraSubject;

        if v452 and LocalPlayer.Character == u445 then
            if workspace_CurrentCamera.CameraType == Enum.CameraType.Scriptable then
                return;
            end;

            if CameraSubject2 ~= nil and CameraSubject2:IsDescendantOf(workspace) then
                return;
            end;

            workspace_CurrentCamera.CameraSubject = v452;
        end;
    end);
    local u455 = workspace_CurrentCamera:GetPropertyChangedSignal("CameraType"):Connect(function()

        local v454 = u445:FindFirstChildOfClass("Humanoid");
        local CameraSubject2 = workspace_CurrentCamera.CameraSubject;

        if v454 and LocalPlayer.Character == u445 then
            if workspace_CurrentCamera.CameraType == Enum.CameraType.Scriptable then
                return;
            end;

            if CameraSubject2 ~= nil and CameraSubject2:IsDescendantOf(workspace) then
                return;
            end;

            workspace_CurrentCamera.CameraSubject = v454;
        end;
    end);

    return function()

        u453:Disconnect();
        u455:Disconnect();
    end;
end;

local function startView(u456: userdata)

    Sounds:Play(Config.GhostSpawnSound, {
        PlaybackSpeed = Config.GhostSpawnPitch,
        Volume = Config.GhostSpawnVolume,
        SoundGroup = Bypass
    });
    pcall(function()

        local Spectating = require(ReplicatedStorage.Modules.Spectating);

        if Spectating.Spectating then
            Spectating:Toggle(false);
        end;
    end);
    local u457 = startFollow(u456);
    local u458, u459 = startSoundGroups();
    local u466 = startSprintBoost(u456);
    local u467 = startResetButton();
    local v468 = u456:FindFirstChildOfClass("Humanoid");
    local deadWasEnabled = v468 and v468:GetStateEnabled(Enum.HumanoidStateType.Dead);

    if v468 then
        v468:SetStateEnabled(Enum.HumanoidStateType.Dead, false);
    end;

    local v469 = DataHandler:ReadPath("Settings");
    local v470;

    if v469 then
        v470 = v469:FindFirstChild("FieldOfView", true);
    else
        v470 = v469;
    end;

    local v471 = not (v470 and (v470:IsA("NumberValue") and v470.Value > 0)) and 70 or v470.Value;
    local u472 = Util:CreateFOVMultiplier(LocalPlayer, (v471 + Config.GhostFov) / v471, "GhostFov");

    if u472 and not u472.Parent then
        task.spawn(function()

            local FOVMultipliers = u456:WaitForChild("FOVMultipliers", 10);

            if FOVMultipliers and u472 then
                pcall(setProperty, u472, "Parent", FOVMultipliers);
            end;
        end);
    end;

    local u473 = {};
    local u474 = false;

    local function setPiece(p475: string, p476: boolean, p477: (...any) -> ...any)

        if p476 and not u473[p475] then
            u473[p475] = p477();

            return;
        end;

        if not p476 and u473[p475] then
            u473[p475]();
            u473[p475] = nil;
        end;
    end;

    local function startZoom(p478: string, p479: number)

        local u480 = u456;
        local u481 = Util:CreateFOVMultiplier(LocalPlayer, 1, p478);

        if u481 and not u481.Parent then
            task.spawn(function()

                local FOVMultipliers = u480:WaitForChild("FOVMultipliers", 10);

                if FOVMultipliers and u481 then
                    pcall(setProperty, u481, "Parent", FOVMultipliers);
                end;
            end);
        end;

        local TweenInfo_new_ret = TweenInfo.new(Config.ListenZoomTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut);

        if u481 then
            TweenService:Create(u481, TweenInfo_new_ret, {
                Value = p479
            }):Play();
        end;

        return function()

            if u481 then
                TweenService:Create(u481, TweenInfo_new_ret, {
                    Value = 1
                }):Play();
                task.delay(Config.ListenZoomTime, function()

                    u481:Destroy();
                end);
            end;
        end;
    end;

    local function startListenView()

        local u482 = startVignette(Color3.new(0, 0, 0));
        local u483 = startZoom("GhostListen", Config.ListenZoom);
        local u484 = playAnim(u456, "Listen", false);

        return function()

            u482();
            u483();

            if u484 then
                u484:Stop(Config.AnimationFade);
            end;
        end;
    end;

    local function refreshEffects()

        local v485 = DeathChoice.IsSettingOn(Config.EffectsSetting);
        local v486 = startDarken;

        if v485 and not u473.Darken then
            u473.Darken = v486();
        elseif not v485 and u473.Darken then
            u473.Darken();
            u473.Darken = nil;
        end;

        local v487;

        if v485 then
            v487 = not u474;
        else
            v487 = v485;
        end;

        local function _()

            return startVignette(nil);
        end;

        if v487 and not u473.Vignette then
            u473.Vignette = startVignette(nil);
        elseif not v487 and u473.Vignette then
            u473.Vignette();
            u473.Vignette = nil;
        end;

        local v488 = u474;
        local v489 = startListenView;

        if v488 and not u473.Listen then
            u473.Listen = v489();
        elseif not v488 and u473.Listen then
            u473.Listen();
            u473.Listen = nil;
        end;

        local function _()

            return startWarp(u456);
        end;

        if v485 and not u473.Warp then
            u473.Warp = startWarp(u456);
        elseif not v485 and u473.Warp then
            u473.Warp();
            u473.Warp = nil;
        end;

        local v490;

        if v485 then
            v490 = not u474;
        else
            v490 = v485;
        end;

        local v491 = startMuffle;

        if v490 and not u473.Muffle then
            u473.Muffle = v491();
        elseif not v490 and u473.Muffle then
            u473.Muffle();
            u473.Muffle = nil;
        end;

        if v485 and not u473.Fog then
            u473.Fog = startHeld(script.GhostFog, u2, "GhostFog");
        elseif not v485 and u473.Fog then
            u473.Fog();
            u473.Fog = nil;
        end;

        local v492 = startGray;

        if not u473.Gray then
            u473.Gray = v492();
        end;

        if not u473.Sky then
            u473.Sky = startHeld(script.GhostSky, u1, "GhostSky");
        end;

        local function _()

            return startRain(u458.Ambience);
        end;

        if not u473.Rain then
            u473.Rain = startRain(u458.Ambience);
        end;

        if not u473.Leave then
            u473.Leave = startPrompt(Config.LeaveText, function()

                Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", "Leave");
            end);
        end;

        local v493 = startHearts;

        if not u473.Hearts then
            u473.Hearts = v493();
        end;

        local v494 = startEsp;

        if not u473.Esp then
            u473.Esp = v494();
        end;

        if v485 then
            v485 = not u474;
        end;

        local function _()

            return startSlow(true);
        end;

        if v485 and not u473.Slow then
            u473.Slow = startSlow(true);

            return;
        end;

        if not v485 and u473.Slow then
            u473.Slow();
            u473.Slow = nil;
        end;
    end;

    refreshEffects();

    if v469 then
        v469 = v469:FindFirstChild(Config.EffectsSetting, true);
    end;

    local u495;

    if v469 and v469:IsA("BoolValue") then
        u495 = v469.Changed:Connect(refreshEffects);
    else
        u495 = nil;
    end;

    local u496 = nil;

    local function aimed(u497: string, p498: string, p499: string, p500: number, u501: table, u502: number, u503, u504: (...any) -> ...any)

        local u505 = nil;
        local u506 = nil;
        local u507 = nil;
        local u508 = {
            On = false,
            Hold = true,
            Name = u497,
            Key = p498,
            Icon = p499,
            Last = u17[u497] or (-1 / 0),
            Gap = p500,

            Use = function()
            end
        };

        function u508.Use(p509: boolean, p510: boolean?)

            if not p509 or u505 then
                if not p509 and u505 then
                    local v511 = u505();
                    u505 = nil;

                    if u506 then
                        u506();
                        u506 = nil;
                    end;

                    if u507 then
                        u507();
                        u507 = nil;
                    end;

                    u15 = math.max(u15 - 1, 0);

                    if v511 and not p510 then
                        local v512 = Random_new_ret:NextInteger(1, #Config.CheerLines);
                        u508.Last = os.clock();
                        u17[u497] = u508.Last;
                        Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", u497, v511, v512);
                        u504(v511, v512);
                    end;
                end;

                return;
            end;

            u505 = startPicking(u456, u501, u502, u503);
            u506 = startZoom(`GhostAim{u497}`, Config.AimZoom);
            u507 = startVignette(Color3.new(0, 0, 0));
            u15 = u15 + 1;
        end;

        return u508;
    end;

    local v513 = aimed("Haunt", "AltAbility3", Config.HauntIcon, Config.HauntCooldown, { "Survivors", "Killers" }, Config.HauntRange, Config.AimColor, function()

        playHaunt(u456);
    end);
    local v517 = aimed("Cheer", "AltAbility4", Config.CheerIcon, Config.CheerCooldown, { "Survivors" }, Config.CheerRange, Config.CheerColor, function(p514: userdata, p515: number)

        Sounds:Play(Config.CheerSound, {
            SoundGroup = Bypass
        });
        playAnim(u456, "Cheer", false);
        local PlayerFromCharacter = Players:GetPlayerFromCharacter(p514);
        local v516;

        if PlayerFromCharacter then
            v516 = PlayerFromCharacter.Name;
        else
            v516 = p514.Name;
        end;

        showLine(p514, string.gsub(Config.CheerLines[p515].Sent, "%[USERNAME%]", v516), false);
    end);
    local u520 = startAbilities(u456, {
        {
            Name = "Fly",
            Key = "AltAbility1",
            On = false,
            Last = 0,
            Hold = false,
            Icon = Config.FlyIcon,
            Gap = Config.HauntToggleGap,

            Use = function(p518: boolean)

                if p518 and not u496 then
                    u496 = startFly(u456);

                    return;
                end;

                if not p518 and u496 then
                    u496();
                    u496 = nil;
                end;
            end
        },
        {
            Name = "Listen In",
            Key = "AltAbility2",
            On = false,
            Last = 0,
            Hold = false,
            Icon = Config.ListenIcon,
            Gap = Config.HauntToggleGap,

            Use = function(p519: boolean)

                u474 = p519;
                refreshEffects();
            end
        },
        v513,
        v517
    });

    return function()

        u466();
        u467();
        if v468 and v468.Parent then v468:SetStateEnabled(Enum.HumanoidStateType.Dead, deadWasEnabled); end;
        u520();

        if u495 then
            u495:Disconnect();
        end;

        for i in u473 do
            if u473[i] then
                u473[i]();
                u473[i] = nil;
            end;
        end;

        u459();
        u457();

        if u472 then
            u472:Destroy();
        end;

        u14 = 0;
    end;
end;

local characterGeneration = 0
local function clearLocalView()
    characterGeneration += 1
    if u19 then u19(); u19 = nil end
    if u20 then u20(); u20 = nil end
    u21 = nil
    if u13 then u13(); u13 = nil end
    u14 = 0
    u15 = 0
    clearDarken()
end

local function characterAdded(character)
    if character ~= LocalPlayer.Character then return end
    clearLocalView()
    refresh()
    if not character:HasTag(Config.GhostTag) then return end
    local generation = characterGeneration
    task.spawn(function()
        local deadline = os.clock() + 10
        repeat
            RunService.Heartbeat:Wait()
            if generation ~= characterGeneration or character ~= LocalPlayer.Character or not character:HasTag(Config.GhostTag) then return end
        until (Sprinting.__speedMultiplier and Sprinting.__speedMultiplier.Parent == character:FindFirstChild("SpeedMultipliers")) or os.clock() >= deadline
        if generation ~= characterGeneration or not character.Parent then return end
        u21 = character
        u20 = startView(character)
        task.spawn(animate, character)
    end)
end

function v22.Start(p522)

    if v22._started then return end
    v22._started = true
    CollectionService:GetInstanceAddedSignal(Config.GhostTag):Connect(function(character)
        refresh()
        if character == LocalPlayer.Character then characterAdded(character) end
    end)
    CollectionService:GetInstanceRemovedSignal(Config.GhostTag):Connect(function(character)
        if character:IsA("Model") then
            u12[character] = nil
            stopPulse(character)
            showGhost(character)
            if character == u21 or character == LocalPlayer.Character then clearLocalView() end
            refresh()
        end
    end)
    LocalPlayer.CharacterRemoving:Connect(function(character)
        if character == u21 or character == LocalPlayer.Character then clearLocalView() end
    end)
    RunService.Heartbeat:Connect(stepPulse);
    RunService.Heartbeat:Connect(stepEchoes);
    RunService.Heartbeat:Connect(stepHaunt);
    local u525 = 0;
    RunService.Heartbeat:Connect(function()

        local os_clock_ret = os.clock();

        if os_clock_ret - u525 >= Config.HeartCheckGap then
            u525 = os_clock_ret;
            refreshJoin();
        end;
    end);
    Network:SetConnection(Config.CheerRemote, "REMOTE_EVENT", showCheer);
    Network:SetConnection(Config.HauntRemote, "REMOTE_EVENT", showHaunt);
    workspace:GetAttributeChangedSignal(Config.JoinAttribute):Connect(function()

        if workspace:GetAttribute(Config.JoinAttribute) ~= true then
            table.clear(u17);
        end;
    end);

    LocalPlayer.CharacterAdded:Connect(characterAdded);

    if LocalPlayer.Character then
        characterAdded(LocalPlayer.Character);
    else
        refresh();
    end;
end;

return v22;
]==========]
local function apply()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object and object:FindFirstChild(name)end;return object end
local edits={
{path=[==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],old=[==========[local GroupRankTranslations = require(game.ReplicatedStorage.Modules.Schematics.GroupRankTranslations)

game:GetService("MarketplaceService")

local t1 = {}
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Network = require(game.ReplicatedStorage.Modules.Network)
local ControlModule = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))

function t1.__createDeferedEmoteLoadTask(t2: {[any]: any}, s1: string, s2: string) -- line: 20
	-- upvalues: t1 (copy)
	t2:__stopDeferedEmoteLoadTasks()
	t1.__emoteDeferedTask = task.delay(0.175, function() -- line: 22
		-- upvalues: t1 (copy), s1 (copy), s2 (copy)
		t1:ToggleEmoteMenu()
		t1.CurrentEmoteIndex = {
			s1,
			s2
		}

		if s1 and s2 then
			if t1.EmoteIcon then
				t1.EmoteIcon:setLabel("Stop Emote")
			end

			require(game.ReplicatedStorage.Modules.Network):FireServerConnection("PlayEmote", "REMOTE_EVENT", s1, s2)
			t1.__emoteDeferedTask = nil
		end
	end)
end
function t1.__stopDeferedEmoteLoadTasks(_) -- line: 38
	-- upvalues: t1 (copy)
	if t1.__emoteDeferedTask ~= nil then
		task.cancel(t1.__emoteDeferedTask)
		t1.__emoteDeferedTask = nil
		t1.CurrentEmoteIndex = nil
	end
end
function t1.ToggleEmoteMenu(_) -- line: 47
	-- upvalues: t1 (copy)
	if t1.EmoteMenu and t1.EmoteMenu.FrameHolder:FindFirstChild("RadialMenu") then
		t1.EmoteMenu.CurrentlyVisible = not t1.EmoteMenu.CurrentlyVisible

		if t1.EmoteMenu.TogglingThread then
			task.cancel(t1.EmoteMenu.TogglingThread)
		end

		if t1.EmoteMenu.CurrentlyVisible then
			game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
				Size = UDim2.fromScale(0.5, 0.5)
			}):Play()
			game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
				Size = 12
			}):Play()
			t1.EmoteMenu.FrameHolder.Visible = true

			return
		end

		game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
			Size = UDim2.fromScale()
		}):Play()
		game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
			Size = 0
		}):Play()
		t1.EmoteMenu.TogglingThread = task.delay(0.15, function() -- line: 61
			-- upvalues: t1 (copy)
			t1.EmoteMenu.FrameHolder.Visible = false
		end)
	end
end
function t1.GetPlayerEmotes(_) -- line: 68
	-- upvalues: DataHandler (copy), GroupRankTranslations (copy)
	local Util = require(game.ReplicatedStorage.Modules.Util)
	local LocalPlayer = game.Players.LocalPlayer
	local v15 = DataHandler:Get()
	local parts = string.split(v15.Equipped.Emotes.Value, "|")
	local parts2 = string.split(v15.Equipped.ExtraEmotes.Value, "|")

	local function getLengthOfDict(p4) -- line: 76
		local n1 = 0

		for _, _ in pairs(p4) do
			n1 += 1
		end

		return n1
	end

	local t3 = {
		Animations = {},
		AnimationsExtra = {},
		Voicelines = {}
	}
	local ok, result = pcall(function() -- line: 91
		-- upvalues: LocalPlayer (copy)
		return LocalPlayer:GetRankInGroup(33548380)
	end)
	local v22 = ok and result or 0

	if not LocalPlayer.Character:GetAttribute("CustomRig") and (LocalPlayer.Character.Parent ~= workspace.Players.Killers or workspace:GetAttribute("ServerType") == "VIP" or v22 >= GroupRankTranslations.Tester) then
		local Emotes = game.ReplicatedStorage.Assets.Emotes

		for _, v in pairs(parts) do
			local v2 = Emotes:FindFirstChild(v)
			local v27 = v2 and Util:CopyTable(require(v2))

			if v27 and (v27.AssetID or v27.AssetIDs) then
				v27.RealAssetName = v2.Name
				table.insert(t3.Animations, v27)
			else
				table.insert(t3.Animations, "nil")
			end
		end

		if LocalPlayer:GetAttribute("ExtraEmotes") then
			for _, v in pairs(parts2) do
				local v3 = Emotes:FindFirstChild(v)
				local v31 = v3 and Util:CopyTable(require(v3))

				if v31 and (v31.AssetID or v31.AssetIDs) then
					v31.RealAssetName = v3.Name
					table.insert(t3.AnimationsExtra, v31)
				else
					table.insert(t3.AnimationsExtra, "nil")
				end
			end
		end
	end

	if LocalPlayer.Character.Parent ~= workspace.Players.Spectating then
		local timestamp = os.clock()
		local Actors = require(game.ReplicatedStorage.Modules.Actors)

		if not Actors.CurrentActors[LocalPlayer] then
			repeat
				task.wait()
			until Actors.CurrentActors[LocalPlayer] or os.clock() >= timestamp + 5
		end

		if Actors.CurrentActors[LocalPlayer] then
			local Emotes = Actors.CurrentActors[LocalPlayer].Config.Emotes

			if Emotes then
				for k, v in pairs(Emotes) do
					for k2, v4 in pairs(v) do
						if t3[k] then
							v4.RealAssetName = k2
							table.insert(t3[k], v4)
						else
							warn(debug.traceback(`emote type of { k } doesn't exist`))
						end
					end
				end
			end
		end
	end

	local Animations = t3.Animations
	local n2 = 0

	for _, _ in pairs(Animations) do
		n2 += 1
	end

	local v47

	if not (n2 > 0) then
		local AnimationsExtra = t3.AnimationsExtra
		local n3 = 0

		for _, _ in pairs(AnimationsExtra) do
			n3 += 1
		end

		if not (n3 > 0) then
			v47 = false

			local Voicelines = t3.Voicelines
			local n4 = 0

			for _, _ in pairs(Voicelines) do
				n4 += 1
			end

			if not (n4 > 0) then
				return v47
			end
		end
	end

	v47 = t3

	return v47
end
function t1.BuildMenu(p5) -- line: 150
	-- upvalues: t1 (copy), Sounds (copy)
	local RadialMenu = require(script.RadialMenu)
	local LocalPlayer = game.Players.LocalPlayer
	local v55 = LocalPlayer:GetAttribute("ExtraEmotes") == true
	local TemporaryUI = LocalPlayer.PlayerGui:WaitForChild("TemporaryUI", 15)

	if not TemporaryUI then
		return
	end

	local PlayerEmotes = t1:GetPlayerEmotes()

	if not PlayerEmotes then
		return
	end

	local EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")

	while EmoteMenuHolder do
		EmoteMenuHolder.Name = "byebye"
		EmoteMenuHolder:Destroy()
		EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")
	end

	local clone = script.EmoteMenuHolder:Clone()

	clone.Visible = false
	clone.Size = UDim2.fromScale(0, 0)
	clone.Parent = TemporaryUI

	local t4 = {}

	for _, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseEnter:Connect(function() -- line: 179
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hover")
			t4[v.Name] = true
		end)
		v.MouseLeave:Connect(function() -- line: 183
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hoverEnd")
			t4[v.Name] = nil
		end)
	end

	local function isOnButton() -- line: 190
		-- upvalues: clone (copy), t4 (copy)
		for _, v in pairs({
			clone.Last,
			clone.Next
		}) do
			if v == game.GuiService.SelectedObject then
				return true
			end
		end

		return t4.Last or t4.Next
	end

	local n5 = 0
	local t5 = {}
	local t6 = {
		Animations = 1,
		AnimationsExtra = 2,
		Voicelines = 3
	}
	local t7 = {
		AnimationsExtra = "Emotes 2",
		Animations = not v55 and "Emotes" or "Emotes 1"
	}
	local n6 = 1

	for k, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseButton1Click:Connect(function() -- line: 217
			-- upvalues: Sounds (copy), n6 (ref), k (copy), n5 (ref), t6 (copy), t5 (copy), clone (copy), t7 (copy)
			Sounds:Play("switch")
			n6 += k ~= 1 and 1 or -1

			local v92 = n6 % n5 + 1

			for k3, v5 in pairs(t6) do
				if t5[k3] then
					if v92 == v5 then
						clone.EmoteType.Text = t7[k3] or k3
						t5[k3].Frame.Visible = true
					else
						t5[k3].Frame.Visible = false
					end
				end
			end
		end)
	end

	for k, v in pairs(PlayerEmotes) do
		if not (#v <= 0) then
			local v73 = RadialMenu.new(#v, 0.5, 0)

			v73.Frame.Name = "RadialMenu"
			v73.Frame.Visible = false
			v73.Frame.Parent = clone
			v73.FrameHolder = clone
			t5[k] = v73
			v73:SetDialProps({
				ImageTransparency = 0,
				ImageColor3 = Color3.new(1, 1, 1)
			})

			for k4, v6 in pairs(v) do
				if v6.RenderImage then
					local clone2 = script.Templates.RenderHolder:Clone()

					clone2.Asset.Image = v6.RenderImage
					clone2.Parent = v73:GetAttachment(k4)
				elseif v6.DisplayName then
					local clone3 = script.Templates.TitleHolder:Clone()

					clone3.Text = v6.DisplayName
					clone3.Parent = v73:GetAttachment(k4)
				end
			end

			v73.Clicked:Connect(function(p6) -- line: 268
				-- upvalues: v73 (copy), clone (copy), t1 (copy), isOnButton (copy), Sounds (copy), v (copy), p5 (copy), k (copy)
				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and t1.EmoteMenu.CurrentlyVisible and not isOnButton()) then
					Sounds:Play("select")

					local v96 = v[p6].RealAssetName or v[p6].DisplayName

					p5:__createDeferedEmoteLoadTask(k, v96)
				end
			end)
			v73.Hover:Connect(function(p7, p8) -- line: 277
				-- upvalues: v (copy), v73 (copy), clone (copy), Sounds (copy)
				local _ = v[p7]
				local v100 = v[p8]

				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and v100) then
					Sounds:Play("hover")

					local v101 = not v100.RenderImage and (not not v100.DisplayName and v100.Description) or (v100.DisplayName or "")

					if v101 ~= "" then
						clone.EmoteDescription.Title.Text = v101

						if clone.EmoteDescription.ImageTransparency >= 0.5 then
							game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
								ImageTransparency = 0
							}):Play()
							game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
								TextTransparency = 0
							}):Play()

							return
						end
					elseif clone.EmoteDescription.ImageTransparency <= 0.5 then
						game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
							ImageTransparency = 1
						}):Play()
						game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
							TextTransparency = 1
						}):Play()

						return
					end
				else
					local v102 = if not v100 or v100.RenderImage then nil else v100.Description or v100.DisplayName

					clone.EmoteDescription.Title.Text = tostring(v102)
					clone.EmoteDescription.ImageTransparency = not v102 and 1 or 0
					clone.EmoteDescription.Title.TextTransparency = not v102 and 1 or 0
				end
			end)
			clone.AncestryChanged:Connect(function(_, parent) -- line: 304
				-- upvalues: v73 (copy)
				if not parent then
					v73:Destroy()
				end
			end)
		end
	end

	for i, v in ipairs({
		"Animations",
		"AnimationsExtra",
		"Voicelines"
	}) do
		if t5[v] then
			clone.EmoteType.Text = t7[v] or v
			t5[v].Frame.Visible = true
			n6 = i - 1

			break
		end
	end

	for _, _ in pairs(t5) do
		n5 += 1
	end

	if n5 <= 1 then
		clone.Last.Visible = false
		clone.Next.Visible = false
	end

	t1.EmoteMenu = {
		FrameHolder = clone,
		RadialDials = t5
	}
end
function t1.Start(p10) -- line: 340
	-- upvalues: t1 (copy), Network (copy), DataHandler (copy), ControlModule (copy)
	t1.__emoteDeferedTask = nil
	Network:SetConnection("SetEmoteProximityStateAsync", "UREMOTE_EVENT", function(p11, b1: boolean) -- line: 343
		if p11 and typeof(p11) == "Instance" then
			p11.Enabled = b1
		end
	end)
	Network:SetConnection("ReplicateEmoteData", "REMOTE_EVENT", function(b2: boolean, s3: string, t8: {[any]: any}) -- line: 349
		local s3_2 = game.ReplicatedStorage.Assets.Emotes:FindFirstChild(s3)
		local ok, result = pcall(function() -- line: 351
			-- upvalues: s3_2 (copy)
			return s3_2 and require(s3_2)
		end)

		if not ok or not result then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to get emote module: { s3 }`)

			return
		end

		if t8 then
			local Humanoid = t8.Character:FindFirstChildOfClass("Humanoid")
			local v114 = Humanoid and Humanoid:FindFirstChild("Animator")

			if v114 then
				for _, v116 in (v114:GetPlayingAnimationTracks()) do
					if v116.Animation.AnimationId == result.AssetID then
						t8.Emote = v116

						break
					end
				end
			end
		end

		local ok2, result2 = pcall(function() -- line: 373
			-- upvalues: result (copy), b2 (copy), t8 (copy)
			local v129 = result[not b2 and "Destroyed" or "Created"]

			if v129 then
				return v129(t8)
			end
		end)

		if not ok2 then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to call .{ not b2 and "Destroyed" or "Created" }() on emote module: { s3 } due to: { result2 }`)
		end
	end)

	if not t1.Blur then
		t1.Blur = Instance.new("BlurEffect")
		t1.Blur.Name = "EmoteBlur"
		t1.Blur.Size = 0
		t1.Blur.Parent = game.Lighting
	end

	game.TweenService:Create(t1.Blur, TweenInfo.new(0.3), {
		Size = 0
	}):Play()

	if t1.KeybindConnection then
		t1.KeybindConnection:Disconnect()
		t1.KeybindConnection = nil
	end

	local Device = require(game.ReplicatedStorage.Modules.Device)

	local function setupEmoteButton() -- line: 403
		-- upvalues: t1 (copy), Device (copy), p10 (copy)
		if t1.EmoteIcon then
			t1.EmoteIcon:Destroy()
		end

		if Device:GetPlayerDevice() == "Mobile" then
			t1.EmoteIcon = require(game.ReplicatedStorage.Modules.Icon).new()
			t1.EmoteIcon:setOrder(10)
			t1.EmoteIcon:oneClick(true)
			t1.EmoteIcon:setLabel("Emote")
			t1.EmoteIcon:bindEvent("deselected", function() -- line: 414
				-- upvalues: t1 (copy), p10 (copy)
				local Character = t1.Character
				local Humanoid = Character:FindFirstChild("Humanoid")

				p10:__stopDeferedEmoteLoadTasks()

				if Character:GetAttribute("UsingAnimations") and Humanoid then
					if t1.CurrentEmoteIndex then
						require(game.ReplicatedStorage.Modules.Network):FireServerConnection("StopEmote", "REMOTE_EVENT", t1.CurrentEmoteIndex[1], t1.CurrentEmoteIndex[2])
						t1.EmoteIcon:setLabel("Emote")
						t1.CurrentEmoteIndex = nil

						return
					end
				else
					t1:ToggleEmoteMenu()
				end
			end)
		end
	end

	t1.DeviceConnection = Device.Changed:Connect(setupEmoteButton)
	setupEmoteButton()
	t1:BuildMenu()

	if not t1.EmoteMenu then
		return
	end

	t1.KeybindConnection = game.UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 440
		-- upvalues: DataHandler (copy), t1 (copy)
		if workspace:GetAttribute("GamepadDisabled") then
			return
		end

		if gameProcessed then
			return
		end

		local _ = game.Players.LocalPlayer
		local Keybinds = DataHandler:Get().Settings.Keybinds
		local t9 = {
			Keybinds.Emote.Value,
			Keybinds["Emote~Console"].Value
		}

		if table.find(t9, input.KeyCode.Name) or table.find(t9, input.UserInputType.Name) then
            if t1.CurrentEmoteIndex and t1.CurrentEmoteIndex[1]then
                Network:FireServerConnection("StopEmote","REMOTE_EVENT",t1.CurrentEmoteIndex[1],t1.CurrentEmoteIndex[2])
            else t1:ToggleEmoteMenu()end
		end
	end)
	Network:SetConnection("EmoteAutoWalk", "REMOTE_EVENT", function(p12) -- line: 457
		-- upvalues: ControlModule (copy)
		if p12 then
			local Character = game.Players.LocalPlayer.Character
			local v126 = Character and Character:WaitForChild("Humanoid", 1)
			local v127 = Character and Character:FindFirstChild("HumanoidRootPart")
			local u128 = v127 and (v127.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit

			if v126 then
				game["Run Service"]:BindToRenderStep("EmoteAutoWalk", Enum.RenderPriority.Character.Value + 1, function(_) -- line: 469
					-- upvalues: v127 (copy), v126 (copy), ControlModule (copy), u128 (ref)
					if not v127 or (not v126 or v126:GetState() == Enum.HumanoidStateType.Dead) then
						game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
					end

					local v133 = workspace.CurrentCamera.CFrame:VectorToWorldSpace(ControlModule:GetMoveVector())

					if (v133 - u128).Magnitude > 0 and v133 ~= Vector3.new(0, 0, 0) then
						u128 = Vector3.new(v133.X, 0, v133.Z).Unit
					end

					v126:Move(u128)
				end)
			end

			return
		end

		game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
	end)
	t1.Character = game.Players.LocalPlayer.Character
	t1.EmoteMenu.CurrentlyVisible = false
end
function t1.Destroy(_) -- line: 497
	-- upvalues: t1 (copy)
	if t1.DeviceConnection then
		t1.DeviceConnection:Disconnect()
	end
end

return t1

]==========],new=[==========[local GroupRankTranslations = require(game.ReplicatedStorage.Modules.Schematics.GroupRankTranslations)

game:GetService("MarketplaceService")

local t1 = {}
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Network = require(game.ReplicatedStorage.Modules.Network)
local ControlModule = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))

function t1.__createDeferedEmoteLoadTask(t2: {[any]: any}, s1: string, s2: string) -- line: 20
	-- upvalues: t1 (copy)
	t2:__stopDeferedEmoteLoadTasks()
	t1.__emoteDeferedTask = task.delay(0.175, function() -- line: 22
		-- upvalues: t1 (copy), s1 (copy), s2 (copy)
		t1:ToggleEmoteMenu()
		t1.CurrentEmoteIndex = {
			s1,
			s2
		}

		if s1 and s2 then
			if t1.EmoteIcon then
				t1.EmoteIcon:setLabel("Stop Emote")
			end

			require(game.ReplicatedStorage.Modules.Network):FireServerConnection("PlayEmote", "REMOTE_EVENT", s1, s2)
			t1.__emoteDeferedTask = nil
		end
	end)
end
function t1.__stopDeferedEmoteLoadTasks(_) -- line: 38
	-- upvalues: t1 (copy)
	if t1.__emoteDeferedTask ~= nil then
		task.cancel(t1.__emoteDeferedTask)
		t1.__emoteDeferedTask = nil
		t1.CurrentEmoteIndex = nil
	end
end
function t1.ToggleEmoteMenu(_) -- line: 47
	-- upvalues: t1 (copy)
	if t1.EmoteMenu and t1.EmoteMenu.FrameHolder:FindFirstChild("RadialMenu") then
		t1.EmoteMenu.CurrentlyVisible = not t1.EmoteMenu.CurrentlyVisible

		if t1.EmoteMenu.TogglingThread then
			task.cancel(t1.EmoteMenu.TogglingThread)
		end

		if t1.EmoteMenu.CurrentlyVisible then
			game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
				Size = UDim2.fromScale(0.5, 0.5)
			}):Play()
			game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
				Size = 12
			}):Play()
			t1.EmoteMenu.FrameHolder.Visible = true

			return
		end

		game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
			Size = UDim2.fromScale()
		}):Play()
		game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
			Size = 0
		}):Play()
		t1.EmoteMenu.TogglingThread = task.delay(0.15, function() -- line: 61
			-- upvalues: t1 (copy)
			t1.EmoteMenu.FrameHolder.Visible = false
		end)
	end
end
function t1.GetPlayerEmotes(_) -- line: 68
	-- upvalues: DataHandler (copy), GroupRankTranslations (copy)
	local Util = require(game.ReplicatedStorage.Modules.Util)
	local LocalPlayer = game.Players.LocalPlayer
	local v15 = DataHandler:Get()
	local parts = string.split(v15.Equipped.Emotes.Value, "|")
	local parts2 = string.split(v15.Equipped.ExtraEmotes.Value, "|")

	local function getLengthOfDict(p4) -- line: 76
		local n1 = 0

		for _, _ in pairs(p4) do
			n1 += 1
		end

		return n1
	end

	local t3 = {
		Animations = {},
		AnimationsExtra = {},
		Voicelines = {}
	}
	local ok, result = pcall(function() -- line: 91
		-- upvalues: LocalPlayer (copy)
		return LocalPlayer:GetRankInGroup(33548380)
	end)
	local v22 = ok and result or 0

	if (not LocalPlayer.Character:GetAttribute("CustomRig") or LocalPlayer.Character:HasTag("Ghost")) and (LocalPlayer.Character.Parent ~= workspace.Players.Killers or workspace:GetAttribute("ServerType") == "VIP" or v22 >= GroupRankTranslations.Tester) then
		local Emotes = game.ReplicatedStorage.Assets.Emotes

		for _, v in pairs(parts) do
			local v2 = Emotes:FindFirstChild(v)
			local v27 = v2 and Util:CopyTable(require(v2))

			if v27 and (v27.AssetID or v27.AssetIDs) then
				v27.RealAssetName = v2.Name
				table.insert(t3.Animations, v27)
			else
				table.insert(t3.Animations, "nil")
			end
		end

		if LocalPlayer:GetAttribute("ExtraEmotes") then
			for _, v in pairs(parts2) do
				local v3 = Emotes:FindFirstChild(v)
				local v31 = v3 and Util:CopyTable(require(v3))

				if v31 and (v31.AssetID or v31.AssetIDs) then
					v31.RealAssetName = v3.Name
					table.insert(t3.AnimationsExtra, v31)
				else
					table.insert(t3.AnimationsExtra, "nil")
				end
			end
		end
	end

	if LocalPlayer.Character.Parent ~= workspace.Players.Spectating and not LocalPlayer.Character:HasTag("Ghost") then
		local timestamp = os.clock()
		local Actors = require(game.ReplicatedStorage.Modules.Actors)

		if not Actors.CurrentActors[LocalPlayer] then
			repeat
				task.wait()
			until Actors.CurrentActors[LocalPlayer] or os.clock() >= timestamp + 5
		end

		if Actors.CurrentActors[LocalPlayer] then
			local Emotes = Actors.CurrentActors[LocalPlayer].Config.Emotes

			if Emotes then
				for k, v in pairs(Emotes) do
					for k2, v4 in pairs(v) do
						if t3[k] then
							v4.RealAssetName = k2
							table.insert(t3[k], v4)
						else
							warn(debug.traceback(`emote type of { k } doesn't exist`))
						end
					end
				end
			end
		end
	end

	local Animations = t3.Animations
	local n2 = 0

	for _, _ in pairs(Animations) do
		n2 += 1
	end

	local v47

	if not (n2 > 0) then
		local AnimationsExtra = t3.AnimationsExtra
		local n3 = 0

		for _, _ in pairs(AnimationsExtra) do
			n3 += 1
		end

		if not (n3 > 0) then
			v47 = false

			local Voicelines = t3.Voicelines
			local n4 = 0

			for _, _ in pairs(Voicelines) do
				n4 += 1
			end

			if not (n4 > 0) then
				return v47
			end
		end
	end

	v47 = t3

	return v47
end
function t1.BuildMenu(p5) -- line: 150
	-- upvalues: t1 (copy), Sounds (copy)
	local RadialMenu = require(script.RadialMenu)
	local LocalPlayer = game.Players.LocalPlayer
	local v55 = LocalPlayer:GetAttribute("ExtraEmotes") == true
	local TemporaryUI = LocalPlayer.PlayerGui:WaitForChild("TemporaryUI", 15)

	if not TemporaryUI then
		return
	end

	local PlayerEmotes = t1:GetPlayerEmotes()

	if not PlayerEmotes then
		return
	end

	local EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")

	while EmoteMenuHolder do
		EmoteMenuHolder.Name = "byebye"
		EmoteMenuHolder:Destroy()
		EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")
	end

	local clone = script.EmoteMenuHolder:Clone()

	clone.Visible = false
	clone.Size = UDim2.fromScale(0, 0)
	clone.Parent = TemporaryUI

	local t4 = {}

	for _, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseEnter:Connect(function() -- line: 179
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hover")
			t4[v.Name] = true
		end)
		v.MouseLeave:Connect(function() -- line: 183
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hoverEnd")
			t4[v.Name] = nil
		end)
	end

	local function isOnButton() -- line: 190
		-- upvalues: clone (copy), t4 (copy)
		for _, v in pairs({
			clone.Last,
			clone.Next
		}) do
			if v == game.GuiService.SelectedObject then
				return true
			end
		end

		return t4.Last or t4.Next
	end

	local n5 = 0
	local t5 = {}
	local t6 = {
		Animations = 1,
		AnimationsExtra = 2,
		Voicelines = 3
	}
	local t7 = {
		AnimationsExtra = "Emotes 2",
		Animations = not v55 and "Emotes" or "Emotes 1"
	}
	local n6 = 1

	for k, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseButton1Click:Connect(function() -- line: 217
			-- upvalues: Sounds (copy), n6 (ref), k (copy), n5 (ref), t6 (copy), t5 (copy), clone (copy), t7 (copy)
			Sounds:Play("switch")
			n6 += k ~= 1 and 1 or -1

			local v92 = n6 % n5 + 1

			for k3, v5 in pairs(t6) do
				if t5[k3] then
					if v92 == v5 then
						clone.EmoteType.Text = t7[k3] or k3
						t5[k3].Frame.Visible = true
					else
						t5[k3].Frame.Visible = false
					end
				end
			end
		end)
	end

	for k, v in pairs(PlayerEmotes) do
		if not (#v <= 0) then
			local v73 = RadialMenu.new(#v, 0.5, 0)

			v73.Frame.Name = "RadialMenu"
			v73.Frame.Visible = false
			v73.Frame.Parent = clone
			v73.FrameHolder = clone
			t5[k] = v73
			v73:SetDialProps({
				ImageTransparency = 0,
				ImageColor3 = Color3.new(1, 1, 1)
			})

			for k4, v6 in pairs(v) do
				if v6.RenderImage then
					local clone2 = script.Templates.RenderHolder:Clone()

					clone2.Asset.Image = v6.RenderImage
					clone2.Parent = v73:GetAttachment(k4)
				elseif v6.DisplayName then
					local clone3 = script.Templates.TitleHolder:Clone()

					clone3.Text = v6.DisplayName
					clone3.Parent = v73:GetAttachment(k4)
				end
			end

			v73.Clicked:Connect(function(p6) -- line: 268
				-- upvalues: v73 (copy), clone (copy), t1 (copy), isOnButton (copy), Sounds (copy), v (copy), p5 (copy), k (copy)
				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and t1.EmoteMenu.CurrentlyVisible and not isOnButton()) then
					Sounds:Play("select")

					local v96 = v[p6].RealAssetName or v[p6].DisplayName

					p5:__createDeferedEmoteLoadTask(k, v96)
				end
			end)
			v73.Hover:Connect(function(p7, p8) -- line: 277
				-- upvalues: v (copy), v73 (copy), clone (copy), Sounds (copy)
				local _ = v[p7]
				local v100 = v[p8]

				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and v100) then
					Sounds:Play("hover")

					local v101 = not v100.RenderImage and (not not v100.DisplayName and v100.Description) or (v100.DisplayName or "")

					if v101 ~= "" then
						clone.EmoteDescription.Title.Text = v101

						if clone.EmoteDescription.ImageTransparency >= 0.5 then
							game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
								ImageTransparency = 0
							}):Play()
							game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
								TextTransparency = 0
							}):Play()

							return
						end
					elseif clone.EmoteDescription.ImageTransparency <= 0.5 then
						game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
							ImageTransparency = 1
						}):Play()
						game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
							TextTransparency = 1
						}):Play()

						return
					end
				else
					local v102 = if not v100 or v100.RenderImage then nil else v100.Description or v100.DisplayName

					clone.EmoteDescription.Title.Text = tostring(v102)
					clone.EmoteDescription.ImageTransparency = not v102 and 1 or 0
					clone.EmoteDescription.Title.TextTransparency = not v102 and 1 or 0
				end
			end)
			clone.AncestryChanged:Connect(function(_, parent) -- line: 304
				-- upvalues: v73 (copy)
				if not parent then
					v73:Destroy()
				end
			end)
		end
	end

	for i, v in ipairs({
		"Animations",
		"AnimationsExtra",
		"Voicelines"
	}) do
		if t5[v] then
			clone.EmoteType.Text = t7[v] or v
			t5[v].Frame.Visible = true
			n6 = i - 1

			break
		end
	end

	for _, _ in pairs(t5) do
		n5 += 1
	end

	if n5 <= 1 then
		clone.Last.Visible = false
		clone.Next.Visible = false
	end

	t1.EmoteMenu = {
		FrameHolder = clone,
		RadialDials = t5
	}
end
function t1.Start(p10) -- line: 340
	-- upvalues: t1 (copy), Network (copy), DataHandler (copy), ControlModule (copy)
    t1:__stopDeferedEmoteLoadTasks()
    t1.CurrentEmoteIndex = nil
    t1.Character = game.Players.LocalPlayer.Character
	t1.__emoteDeferedTask = nil
	Network:SetConnection("SetEmoteProximityStateAsync", "UREMOTE_EVENT", function(p11, b1: boolean) -- line: 343
		if p11 and typeof(p11) == "Instance" then
			p11.Enabled = b1
		end
	end)
	Network:SetConnection("ReplicateEmoteData", "REMOTE_EVENT", function(b2: boolean, s3: string, t8: {[any]: any}) -- line: 349
        if not b2 and t8 and t8.Player == game.Players.LocalPlayer then
            t1.CurrentEmoteIndex = nil
            if t1.EmoteIcon then t1.EmoteIcon:setLabel("Emote") end
        end
		local s3_2 = game.ReplicatedStorage.Assets.Emotes:FindFirstChild(s3)
		local ok, result = pcall(function() -- line: 351
			-- upvalues: s3_2 (copy)
			return s3_2 and require(s3_2)
		end)

		if not ok or not result then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to get emote module: { s3 }`)

			return
		end

		if t8 and t8.Character then
			local Humanoid = t8.Character:FindFirstChildOfClass("Humanoid")
			local v114 = Humanoid and Humanoid:FindFirstChild("Animator")

			if v114 then
				for _, v116 in (v114:GetPlayingAnimationTracks()) do
					if v116.Animation.AnimationId == result.AssetID then
						t8.Emote = v116

						break
					end
				end
			end
		end

		local ok2, result2 = pcall(function() -- line: 373
			-- upvalues: result (copy), b2 (copy), t8 (copy)
			local v129 = result[not b2 and "Destroyed" or "Created"]

			if v129 then
				return v129(t8)
			end
		end)

		if not ok2 then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to call .{ not b2 and "Destroyed" or "Created" }() on emote module: { s3 } due to: { result2 }`)
		end
	end)

	if not t1.Blur then
		t1.Blur = Instance.new("BlurEffect")
		t1.Blur.Name = "EmoteBlur"
		t1.Blur.Size = 0
		t1.Blur.Parent = game.Lighting
	end

	game.TweenService:Create(t1.Blur, TweenInfo.new(0.3), {
		Size = 0
	}):Play()

	if t1.KeybindConnection then
		t1.KeybindConnection:Disconnect()
		t1.KeybindConnection = nil
	end

	local Device = require(game.ReplicatedStorage.Modules.Device)

	local function setupEmoteButton() -- line: 403
		-- upvalues: t1 (copy), Device (copy), p10 (copy)
		if t1.EmoteIcon then
			t1.EmoteIcon:Destroy()
		end

		if Device:GetPlayerDevice() == "Mobile" then
			t1.EmoteIcon = require(game.ReplicatedStorage.Modules.Icon).new()
			t1.EmoteIcon:setOrder(10)
			t1.EmoteIcon:oneClick(true)
			t1.EmoteIcon:setLabel("Emote")
			t1.EmoteIcon:bindEvent("deselected", function() -- line: 414
				-- upvalues: t1 (copy), p10 (copy)
                local Character = game.Players.LocalPlayer.Character
                local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

				p10:__stopDeferedEmoteLoadTasks()

                if Character and Character:GetAttribute("UsingAnimations") and Humanoid then
                    Network:FireServerConnection("StopEmote", "REMOTE_EVENT")
                    t1.EmoteIcon:setLabel("Emote")
                    t1.CurrentEmoteIndex = nil
                else
                    t1.CurrentEmoteIndex = nil
                    if not t1.EmoteMenu or not t1.EmoteMenu.FrameHolder.Parent then t1:BuildMenu() end
                    t1:ToggleEmoteMenu()
                end
			end)
		end
	end

	t1.DeviceConnection = Device.Changed:Connect(setupEmoteButton)
	setupEmoteButton()
	t1:BuildMenu()

	t1.KeybindConnection = game.UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 440
		-- upvalues: DataHandler (copy), t1 (copy)
		if workspace:GetAttribute("GamepadDisabled") then
			return
		end

		if gameProcessed then
			return
		end

		local _ = game.Players.LocalPlayer
		local Keybinds = DataHandler:Get().Settings.Keybinds
		local t9 = {
			Keybinds.Emote.Value,
			Keybinds["Emote~Console"].Value
		}

		if table.find(t9, input.KeyCode.Name) or table.find(t9, input.UserInputType.Name) then
            local character = game.Players.LocalPlayer.Character
            if character and character:GetAttribute("UsingAnimations") then
                Network:FireServerConnection("StopEmote", "REMOTE_EVENT")
                t1.CurrentEmoteIndex = nil
                if t1.EmoteIcon then t1.EmoteIcon:setLabel("Emote") end
            else
                t1.CurrentEmoteIndex = nil
                if not t1.EmoteMenu or not t1.EmoteMenu.FrameHolder.Parent then t1:BuildMenu() end
                t1:ToggleEmoteMenu()
            end
		end
	end)
	Network:SetConnection("EmoteAutoWalk", "REMOTE_EVENT", function(p12) -- line: 457
		-- upvalues: ControlModule (copy)
		if p12 then
			local Character = game.Players.LocalPlayer.Character
			local v126 = Character and Character:WaitForChild("Humanoid", 1)
			local v127 = Character and Character:FindFirstChild("HumanoidRootPart")
			local u128 = v127 and (v127.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit

			if v126 then
				game["Run Service"]:BindToRenderStep("EmoteAutoWalk", Enum.RenderPriority.Character.Value + 1, function(_) -- line: 469
					-- upvalues: v127 (copy), v126 (copy), ControlModule (copy), u128 (ref)
					if not v127 or (not v126 or v126:GetState() == Enum.HumanoidStateType.Dead) then
						game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
					end

					local v133 = workspace.CurrentCamera.CFrame:VectorToWorldSpace(ControlModule:GetMoveVector())

					if (v133 - u128).Magnitude > 0 and v133 ~= Vector3.new(0, 0, 0) then
						u128 = Vector3.new(v133.X, 0, v133.Z).Unit
					end

					v126:Move(u128)
				end)
			end

			return
		end

		game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
	end)
	t1.Character = game.Players.LocalPlayer.Character
	if t1.EmoteMenu then t1.EmoteMenu.CurrentlyVisible = false end
end
function t1.Destroy(_) -- line: 497
	-- upvalues: t1 (copy)
    t1:__stopDeferedEmoteLoadTasks()
    t1.CurrentEmoteIndex = nil
    if t1.KeybindConnection then t1.KeybindConnection:Disconnect(); t1.KeybindConnection = nil end
	if t1.DeviceConnection then
		t1.DeviceConnection:Disconnect()
	end
end

return t1

]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)]==========],new=[==========[module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)
    if Player.Character and Player.Character:HasTag("Ghost") then return require(script.Parent.GhostEmoteHandler).PlayEmote(Player, EmoteType, EmoteName) end]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[module.StopEmote = function(Player: Player, ForceStop)]==========],new=[==========[module.StopEmote = function(Player: Player, ForceStop)
    if Player.Character and Player.Character:HasTag("Ghost") then return require(script.Parent.GhostEmoteHandler).StopEmote(Player, ForceStop) end]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/UI/SidebarHandler]==========],old=[==========[	t3.MenusHidden = not b3]==========],new=[==========[    local character = game.Players.LocalPlayer.Character
    if character and character:HasTag("Ghost") then b3 = true end
	t3.MenusHidden = not b3]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]==========],old=[==========[if v97 == workspace.Players.Spectating and not v98 then]==========],new=[==========[if v97 == workspace.Players.Spectating or v98 then]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/UI/Menus/Inventory]==========],old=[==========[tostring(LocalPlayer.Character.Parent) == "Spectating"]==========],new=[==========[(tostring(LocalPlayer.Character.Parent) == "Spectating" or LocalPlayer.Character:HasTag("Ghost"))]==========]},
{path=[==========[ServerScriptService/Server/Systems/Core/GhostSupport]==========],old=[==========[        old.Archivable = true
        ghost = old:Clone()]==========],new=[==========[        require(ServerScriptService.Server.Miscellaneous.Other.EmoteHandler).StopEmote(player, true)
        old:SetAttribute("UsingAnimations", nil)
        old.Archivable = true
        ghost = old:Clone()
        ghost:SetAttribute("UsingAnimations", nil)]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/Game/Ghosts]==========],old=[==========[    GhostAmbience = true]==========],new=[==========[    GhostAmbience = true,
    FBGhostEmotes = true]==========]}
}
local modules={
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/GhostEmoteHandler]==========],source=[==========[local module = {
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

return module]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/Game/GhostEmoteAudio]==========],source=[==========[if not game:GetService("RunService"):IsClient() then return {} end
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
]==========]}
}
local sources,originals={},{}
for _,edit in edits do
 local object=find(edit.path)
 assert(object and object:IsA("ModuleScript"),"Missing "..edit.path..". Nothing changed.")
 originals[object]=originals[object]or object.Source
 local source=sources[object]or object.Source:gsub("\r\n","\n")
 if not source:find(edit.new,1,true)then
  local a,b=source:find(edit.old,1,true)
  assert(a and not source:find(edit.old,b+1,true),"Source differs from FBMprebalancing: "..edit.path..". Nothing changed. Restore the older Ghost UI/Emotes patch first.")
  source=source:sub(1,a-1)..edit.new..source:sub(b+1)
 end
 sources[object]=source
end
local changed=false
for object,source in sources do if object.Source~=source then changed=true end end
for _,entry in modules do
 local parentPath,name=entry.path:match("^(.*)/([^/]+)$")
 entry.parent=find(parentPath);entry.name=name;entry.object=find(entry.path)
 assert(entry.parent,"Missing "..parentPath..". Nothing changed.")
 if entry.object then
  assert(entry.object:IsA("ModuleScript"),"Expected module at "..entry.path)
  originals[entry.object]=entry.object.Source;sources[entry.object]=entry.source
  if entry.object.Source~=entry.source then changed=true end
 else changed=true end
end
if not changed then print("Ghost emote repair V2 already installed.");return end
local backup=Instance.new("Folder");backup.Name="GhostEmoteV2Backup_"..os.time()
for object,source in originals do
 local record=Instance.new("StringValue");record.Name=object:GetFullName();record.Value=source;record.Parent=backup
 local ref=Instance.new("ObjectValue");ref.Name="Target";ref.Value=object;ref.Parent=record
 local after=Instance.new("StringValue");after.Name="Installed";after.Value=sources[object];after.Parent=record
end
local created={}
local ok,err=pcall(function()
 for _,entry in modules do if not entry.object then
  local object=Instance.new("ModuleScript");object.Name=entry.name;table.insert(created,object);object.Source=entry.source;object.Parent=entry.parent
  local ref=Instance.new("ObjectValue");ref.Name="Created";ref.Value=object;ref.Parent=backup
 end end
 for object,source in sources do object.Source=source end
end)
if not ok then
 for object,source in originals do pcall(function()object.Source=source end)end
 for _,object in created do object:Destroy()end
 backup:Destroy();error("Rolled back: "..tostring(err))
end
backup.Parent=game:GetService("ServerStorage")
print("Ghost emote repair V2 installed. Restart Play. Backup: ServerStorage/"..backup.Name)

end
local originals={};for path,object in targets do originals[path]=object.Source end
failAt=writes+2;assert(not pcall(apply));failAt=nil
for path,object in targets do assert(object.Source==originals[path])end
apply();local installed={};for path,object in targets do installed[path]=object.Source end
apply();for path,object in targets do assert(object.Source==installed[path])end
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local latest
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^GhostEmoteV2Backup_")and(not latest or item.Name>latest.Name)then latest=item end end
assert(latest,"No V2 backup found.")
for _,record in latest:GetChildren()do if record:IsA("StringValue")then assert(record.Target.Value and record.Target.Value.Source==record.Installed.Value,"A source changed after installation; restore manually to preserve newer edits.")end end
for _,record in latest:GetChildren()do
 if record:IsA("StringValue")then record.Target.Value.Source=record.Value
 elseif record:IsA("ObjectValue")and record.Value then record.Value:Destroy()end
end
latest:Destroy();print("Ghost emote repair V2 restored.")

for path,object in targets do assert(object.Source==originals[path])end
local object=targets["ReplicatedStorage/Systems/Character/Game/Emotes"];object.Source="unsupported"
local before=writes;assert(not pcall(apply)and writes==before)
print("PASS uploaded-build installer: rollback, application, idempotence, restore and no-write preflight")
