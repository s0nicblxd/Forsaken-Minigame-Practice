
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

local services=game.GetService
local input=child(game,"UserInputService");input.InputBegan=signal()
local gui=child(game,"GuiService")
function game:GetService(name)if name=="UserInputService"then return input end;return services(self,name)end
local UDim2={new=function(x,xo,y,yo)return {X={Scale=x or 0},Y={Scale=y or 0}}end,fromScale=function(x,y)return {X={Scale=x or 0},Y={Scale=y or 0}}end}
local tweens={Create=function(_,object,info,values)return {Play=function()for k,v in values do object[k]=v end end}end}
game.TweenService=tweens
local keybinds=child(settings,"Keybinds");child(keybinds,"Emote","StringValue").Value="G";child(keybinds,"Emote~Console","StringValue").Value="DPadDown"
local equipped=child(player.PlayerData,"Equipped");child(equipped,"Emotes","StringValue").Value="Wave";child(equipped,"ExtraEmotes","StringValue").Value=""
function player:GetRankInGroup()return 0 end
local animator=child(player.Character.Humanoid,"Animator","Animator");function animator:GetPlayingAnimationTracks()return {}end
local sent={}
local Network={SetConnection=function(_,name,kind,fn)callbacks[name]=fn end,FireServerConnection=function(_,name,kind,...)table.insert(sent,{name=name,args={...}})end}
modules[game.ReplicatedStorage.Modules.Network]=Network
modules[game.ReplicatedStorage.Modules.DataHandler]={Get=function()return player.PlayerData end}
modules[game.ReplicatedStorage.Modules.Sounds]={Play=function()end}
modules[put("ReplicatedStorage/Modules/Util","ModuleScript")]={CopyTable=function(_,x)return table.clone(x)end}
modules[put("ReplicatedStorage/Modules/Schematics/GroupRankTranslations","ModuleScript")]={Tester=100}
modules[put("ReplicatedStorage/Modules/Device","ModuleScript")]={Changed=signal(),GetPlayerDevice=function()return "PC"end}
modules[put("Players/Local/PlayerScripts/PlayerModule/ControlModule","ModuleScript")]={}
local wave=put("ReplicatedStorage/Assets/Emotes/Wave","ModuleScript");modules[wave]={AssetID="rbxassetid://123",DisplayName="Wave"}
local script=put("ReplicatedStorage/Systems/Character/Game/Emotes","ModuleScript")
local holder=child(script,"EmoteMenuHolder","Frame")
for _,name in {"Last","Next"}do local button=child(holder,name,"ImageButton");button.MouseEnter=signal();button.MouseLeave=signal();button.MouseButton1Click=signal()end
local desc=child(holder,"EmoteDescription","ImageLabel");child(desc,"Title","TextLabel");desc.ImageTransparency=1
child(holder,"EmoteType","TextLabel")
local templates=child(script,"Templates");child(templates,"TitleHolder","TextLabel")
local temporary=child(pg,"TemporaryUI","ScreenGui")
modules[child(script,"RadialMenu","ModuleScript")]={new=function()
 local frame=Instance.new("Frame");local attachment=child(frame,"Attachment","Frame")
 return {Frame=frame,Clicked=signal(),Hover=signal(),SetDialProps=function()end,SetRadialProps=function()end,GetAttachment=function()return attachment end,Destroy=function()frame:Destroy()end}
end}
local Emotes=(function()
local GroupRankTranslations = require(game.ReplicatedStorage.Modules.Schematics.GroupRankTranslations)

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


end)()
Emotes:Start()
assert(Emotes.KeybindConnection,"Start must bind input")
local key={KeyCode={Name="G"},UserInputType={Name="Keyboard"}}
input.InputBegan:Fire(key,false)
assert(Emotes.EmoteMenu.CurrentlyVisible,"Initial key opens wheel")
Emotes.EmoteMenu.RadialDials.Animations.Clicked:Fire(1)
advance(.3)
assert(sent[#sent].name=="PlayEmote")
callbacks.ReplicateEmoteData(false,"Wave",{Character=player.Character,Player=player})
player.Character:SetAttribute("UsingAnimations",nil)
input.InputBegan:Fire(key,false)
assert(Emotes.EmoteMenu.CurrentlyVisible,"Wheel must reopen after natural stop, not keep issuing StopEmote")

Emotes:Destroy()
player.Character:AddTag("Ghost");player.Character.Parent=put("Workspace/Players/Ghosts")
Emotes:Start();assert(Emotes.KeybindConnection)
input.InputBegan:Fire(key,false);assert(Emotes.EmoteMenu.CurrentlyVisible,"Ghost wheel opens without waiting for a combat actor")
Emotes:Destroy()
player.Character:RemoveTag("Ghost");player.Character.Parent=put("Workspace/Players/Survivors")
Actors.CurrentActors[player]={Config={}}
Emotes:Start();input.InputBegan:Fire(key,false)
assert(Emotes.EmoteMenu.CurrentlyVisible,"Survivor wheel survives return from ghost mode")
local normal=Emotes.GetPlayerEmotes
Emotes:Destroy();Emotes.GetPlayerEmotes=function()return false end;Emotes.EmoteMenu=nil
Emotes:Start();assert(Emotes.KeybindConnection,"No equipped emotes must not silently remove the key listener")
Emotes.GetPlayerEmotes=normal
input.InputBegan:Fire(key,false);assert(Emotes.EmoteMenu.CurrentlyVisible,"Wheel can build later when emotes become available")
print("PASS full client: startup, native menu build, key, select, natural stop/reopen, ghost/survivor switching, empty-to-available recovery")

