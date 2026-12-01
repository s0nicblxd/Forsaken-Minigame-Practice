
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

os.time=function()return 1234 end
local service=game.GetService
function game:GetService(name)if name=="RunService"then return {IsRunning=function()return false end}end;return service(self,name)end
put("ReplicatedStorage/Modules/StatusEffects")
put("ServerStorage")
local inventory=put("ReplicatedStorage/Systems/Player/UI/Menus/Inventory","ModuleScript")
inventory.Source=[==========[local t1 = {}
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
						local lib = require(p16)

						t9[p16.Name] = lib.Data.Description or "???"
					end
				end

				addStatus(game.ReplicatedStorage.Modules.Schematics.StatusEffects)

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
												local _ = game.ReplicatedStorage.Modules.Schematics.StatusEffects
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

-- preserve custom edit]==========]
local original=inventory.Source
local function apply()
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before applying the Inventory fix.")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local inventory = ReplicatedStorage.Systems.Player.UI.Menus:FindFirstChild("Inventory")
assert(inventory and inventory:IsA("ModuleScript"), "Inventory module missing. Nothing changed.")
assert(ReplicatedStorage.Modules:FindFirstChild("StatusEffects"), "Modules/StatusEffects is missing. Nothing changed.")
local original = inventory.Source
local source = original:gsub("\r\n", "\n")
local wrong = "game.ReplicatedStorage.Modules.Schematics.StatusEffects"
local right = "game.ReplicatedStorage.Modules.StatusEffects"
local before = [==========[						local lib = require(p16)

						t9[p16.Name] = lib.Data.Description or "???"]==========]
local after = [==========[                        local ok, lib = pcall(require, p16)
                        if ok and type(lib) == "table" and type(lib.Data) == "table" then
                            t9[p16.Name] = lib.Data.Description or "???"
                        elseif not ok then
                            warn("[Inventory status tooltip] " .. p16:GetFullName() .. ": " .. tostring(lib))
                        end]==========]
local first, last = source:find(before, 1, true)
if source:find(after, 1, true) then
elseif first then
    assert(not source:find(before, last + 1, true), "Ambiguous Inventory tooltip loader. Nothing changed.")
    source = source:sub(1, first - 1) .. after .. source:sub(last + 1)
else
    error("Inventory tooltip loader differs from the supplied build. Nothing changed; send its current source.")
end
local count = 0
while true do
    local start, finish = source:find(wrong, 1, true)
    if not start then break end
    source = source:sub(1, start - 1) .. right .. source:sub(finish + 1)
    count += 1
end
if source == original then print("Inventory status tooltip fix is already applied."); return end
local backup = Instance.new("StringValue")
backup.Name = "InventoryStatusBackup_" .. tostring(os.time())
backup.Value = original
local target = Instance.new("ObjectValue")
target.Name = "Target"
target.Value = inventory
target.Parent = backup
local installed = Instance.new("StringValue")
installed.Name = "Installed"
installed.Value = source
installed.Parent = backup
backup.Parent = game:GetService("ServerStorage")
local ok, err = pcall(function() inventory.Source = source end)
if not ok then
    pcall(function() inventory.Source = original end)
    backup:Destroy()
    error("Inventory fix rolled back: " .. tostring(err))
end
print("Inventory status tooltip fix applied; corrected " .. count .. " folder references. Restart Play.")

end
apply()
local fixed=inventory.Source
assert(not fixed:find("Modules.Schematics.StatusEffects",1,true))
assert(fixed:find("preserve custom edit",1,true))
apply();assert(inventory.Source==fixed)
assert(not game:GetService("RunService"):IsRunning(), "Stop Play first.")
local latest
for _, object in game.ServerStorage:GetChildren() do
    if object.Name:match("^InventoryStatusBackup_") and (not latest or object.Name > latest.Name) then latest = object end
end
assert(latest, "No Inventory status backup found.")
local target = latest.Target.Value
assert(target and target.Source == latest.Installed.Value, "Inventory changed after this repair; restore the tooltip changes manually to preserve newer edits.")
target.Source = latest.Value
latest:Destroy()
print("Inventory status fix restored.")

assert(inventory.Source==original)
inventory.Source="unsupported"
local before=writes
assert(not pcall(apply)and writes==before)
print("PASS installer: both folder references, custom edit preservation, repeat application, restore, no-write preflight")
