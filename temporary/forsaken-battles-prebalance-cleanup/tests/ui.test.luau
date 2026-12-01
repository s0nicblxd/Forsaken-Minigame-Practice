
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

local script=put("ReplicatedStorage/Systems/Player/UI/Menus/ModPanel","ModuleScript")
Color3.fromRGB=function(r,g,b)return {R=r,G=g,B=b}end
local moduleRegistry=modules
Enum.CreatorType={User="User",Group="Group"};game.CreatorType="User";game.CreatorId=1
local service=game.GetService
function game:GetService(name)if name=="RunService"then return {IsClient=function()return true end,IsStudio=function()return true end}end;return service(self,name)end
local input={InputBegan=signal()}
game.UserInputService=input
local oldService=game.GetService
function game:GetService(name)if name=="UserInputService"then return input end;return oldService(self,name)end
Enum.KeyCode={M="M",ButtonStart="ButtonStart"}
local makeInstance=Instance.new
function Instance.new(class,parent)local object=makeInstance(class,parent);object.MouseEnter=signal();object.MouseLeave=signal();return object end
local oldClone=Methods.Clone
function Methods:Clone()local result=oldClone(self);result.Activated=signal();for _,object in result:GetDescendants()do object.Activated=signal();object.MouseEnter=signal();object.MouseLeave=signal()end;return result end
local menu=child(pg,"ModScreen","Frame");local contents=child(child(menu,"ModContainer","Frame"),"Contents","Frame")
local templates=child(script,"Templates")
local command=child(templates,"Command","Frame")
child(command,"Title","TextLabel");local button=child(command,"Execute","TextButton");child(button,"Title","TextLabel")
put("ReplicatedStorage/Systems/Player/UI/Menus/Settings/Templates")
local rows={}
for _,name in {"ForceNextMap","ForceNextGamemode","ForceNextKiller","ForceRoundEnd","ForceIntermissionEnd","ToggleMapVoting","MaxKillerCap","ToggleTimer","ToggleFriendlyFire","ToggleCooldowns"}do
 table.insert(rows,{Name=name,Title=name,Executable=true,Parameters={},DisplayedAttribute="test",AllowedInVIP=true})
end
local executed=0
moduleRegistry[put("ReplicatedStorage/Modules/Network","ModuleScript")]={FireServerConnection=function(_,name)if name=="GetCommandData"then return rows else executed+=1 end end}
moduleRegistry[put("ReplicatedStorage/Modules/Sounds","ModuleScript")]={Play=function()end}
moduleRegistry[put("ReplicatedStorage/Modules/Schematics/GroupRankTranslations","ModuleScript")]={Moderator=200}
moduleRegistry[put("ReplicatedStorage/Modules/CombatUIRepairs","ModuleScript")]={CommandButton=function()end}
local sidebar={CreateSidebarMenu=function()return {Menu=menu,ToggleMenu=function()end}end}
moduleRegistry[put("ReplicatedStorage/Initializer","ModuleScript")]={PlayerSystems={SidebarHandler=sidebar}}
local Panel=(function()
local t1 = {}
local hiddenCommands = {ForceNextMap=true,ForceNextGamemode=true,ForceNextKiller=true,ForceRoundEnd=true,ForceIntermissionEnd=true,ToggleMapVoting=true,MaxKillerCap=true}
local lockedCommands = {ToggleTimer=true,ToggleFriendlyFire=true}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getGroupRank()

	local LocalPlayer = Players.LocalPlayer

	if game:GetService("RunService"):IsStudio() then
		return 255
	end

	if workspace:GetAttribute("Testing") then
		return 255
	end

	if LocalPlayer.UserId <= 0 then
		return 255
	end

	if game.CreatorType == Enum.CreatorType.User and LocalPlayer.UserId == game.CreatorId then
		return 255
	end

	local rank = LocalPlayer:GetAttribute("Rank")
    if type(rank) == "number" then return rank end
    local n1 = 0

	if game.CreatorType == Enum.CreatorType.Group then
		pcall(function()

			n1 = LocalPlayer:GetRankInGroup(game.CreatorId)
		end)
	end

	return n1
end
local function checkVIPOwner()

	local LocalPlayer = Players.LocalPlayer

	return workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
end

function t1.Start(_)

	local Initializer = require(ReplicatedStorage.Initializer)
	local Network = require(ReplicatedStorage.Modules.Network)

	t1.ModMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("ModPanel", script.ModScreen)

	local Contents = t1.ModMenu.Menu.ModContainer.Contents
	local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations)
	local Templates = ReplicatedStorage.Systems.Player.UI.Menus.Settings.Templates
	local Templates2 = script.Templates

	task.spawn(function()

		local LocalPlayer = Players.LocalPlayer
		local v18 = workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
		local v19 = getGroupRank()

		local function createCommandUI(p2)

			if hiddenCommands[p2.Name] then return end
			if p2.RequiredRank and ((not v18 or not p2.AllowedInVIP) and (GroupRankTranslations[p2.RequiredRank] or (tonumber(p2.RequiredRank) or 255)) > v19) then
				return
			end

			local clone = Templates2.Command:Clone()

			clone.Title.Visible = p2.Title ~= nil and p2.Title ~= false
			clone.Title.Text = tostring(p2.Title)
			clone.LayoutOrder = tonumber(p2.LayoutOrder) or 0
			clone.ZIndex = 1
			clone.Parent = Contents

            clone.Name = p2.Name or "Command"
            if lockedCommands[p2.Name] then
                clone.Title.Text = p2.Name == "ToggleTimer" and "Disable Timer" or "Friendly Fire"
                clone.Execute.Visible = true
                clone.Execute.Active = false
                clone.Execute.Selectable = false
                clone.Execute.AutoButtonColor = false
                clone.Execute.Title.Text = "Not your decision."
                clone.Execute.Title.TextColor3 = Color3.fromRGB(255, 70, 70)
                return
            end
			if p2.DisplayedAttribute then
				clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				workspace:GetAttributeChangedSignal((tostring(p2.DisplayedAttribute))):Connect(function()

					clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				end)
			end

			local t2 = {}
			local t3 = {}

			local function resetParamsToDefault()

				for k, v in pairs(p2.Parameters or {}) do
					t2[k] = v.DefaultValue
				end

				for _, v in pairs(t3) do
					v.Value = v.DefaultValue
					v:OnUpdate()
				end
			end

			resetParamsToDefault()

			for k, v in pairs(p2.Parameters or {}) do
				local v33 = Templates2:FindFirstChild(`{ tostring(v.Type) }Parameter`)

				if v33 then
					local clone2 = v33:Clone()

					clone2.LayoutOrder = k + 10
					clone2.Title.Visible = v.Title ~= nil and v.Title ~= false
					clone2.Title.Text = tostring(v.Title)
					clone2.Parent = clone

					local v35 = ({
						Textbox = "String"
					})[v.Type] or v.Type

					if v35 then
						local v36 = Instance.new(`{ v35 }Value`)

						v36.Value = v.DefaultValue or v36.Value
						v36.Parent = clone2

						for k2, v2 in pairs(v.Metadata or {}) do
							local v39 = v2
							local SharedModeratorCommands = require(ReplicatedStorage.Modules.Misc.SharedModeratorCommands)

							v36:SetAttribute(k2, typeof(v39) == "function" and v39() or (typeof(v39) == "string" and (not not SharedModeratorCommands[v39] and SharedModeratorCommands[v39]()) or v39))
						end

						if tostring(v.Title):find("Player") then
							local function updateOptions()

								local v51 = v.Metadata and (not not v.Metadata.AllPlayersOptionDisabled and {}) or { "All" }

								for _, player in pairs(Players:GetPlayers()) do
									table.insert(v51, player.Name)
								end

								local v54 = table.concat(v51, "|")

								v36:SetAttribute("Options", v54)
							end

							updateOptions()
							Players.PlayerAdded:Connect(updateOptions)
							Players.PlayerRemoving:Connect(updateOptions)
						end

						local v42 = Templates:FindFirstChild((tostring(v.Type)))

						if v42 then
							local v43 = require(v42):CreateSettingUI(v36, clone2, function(p3)

								t2[k] = p3

								if not p2.Executable then
									require(ReplicatedStorage.Modules.Network):FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))

									if p2.ResetOnExecution then
										resetParamsToDefault()
									end
								end
							end)

							v43:OnUpdate()
							v43.DefaultValue = v.DefaultValue
							table.insert(t3, v43)
						end
					end
				end
			end

			local Sounds = require(ReplicatedStorage.Modules.Sounds)

			clone.Execute.Visible = p2.Executable == true
			clone.Execute.Title.Text = p2.ExecuteTitle or "Execute"
			clone.Execute.Activated:Connect(function()

				Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))
				Sounds:Play("switch")

				if p2.ResetOnExecution then
					resetParamsToDefault()
				end
			end)
			clone.Execute.MouseEnter:Connect(function()

				Sounds:Play("hover")
			end)
			clone.Execute.MouseLeave:Connect(function()

				Sounds:Play("hoverEnd")
			end)
		end

		local v21 = Network:FireServerConnection("GetCommandData", "REMOTE_FUNCTION")

		for _, v in pairs(type(v21) == "table" and v21 or {}) do
            local ok, err = pcall(createCommandUI, v)
            if not ok then warn("Command panel row failed: " .. tostring(err)) end
        end

		if v18 or v19 >= (GroupRankTranslations.Moderator or 200) then
			require(ReplicatedStorage.Modules.CombatUIRepairs).CommandButton(t1.ModMenu)
			UserInputService.InputBegan:Connect(function(input, gameProcessed)

				if gameProcessed then
					return
				end

				if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonStart then
					t1.ModMenu:ToggleMenu()
				end
			end)
		end
	end)
end

return t1


end)()
Panel:Start()
assert(#contents:GetChildren()==3)
for _,name in {"ToggleTimer","ToggleFriendlyFire"}do
 local row=contents:FindFirstChild(name)
 assert(row and not row.Title.Text:find("Currently",1,true))
 assert(row.Execute.Title.Text=="Not your decision."and row.Execute.Active==false and row.Execute.Selectable==false)
 assert(row.Execute.Title.TextColor3~=nil)
 assert(row.Execute.Title.TextColor3.R==255 and row.Execute.Title.TextColor3.G==70)
 row.Execute.Activated:Fire();assert(executed==0)
end
contents.ToggleCooldowns.Execute.Activated:Fire();assert(executed==1)
local script=put("ReplicatedStorage/Systems/Player/UI/Menus/Achievements","ModuleScript")
local screen=child(script,"AchievementsScreen","Frame")
local container=child(screen,"AchievementsContainer","Frame")
child(child(container,"MainTitle","Frame"),"Title","TextLabel")
child(container,"Contents","ScrollingFrame");child(container,"Tabs","Frame")
local originalIsA=Methods.IsA
function Methods:IsA(class)return class=="GuiObject"and table.find({"Frame","TextLabel","ScrollingFrame"},self.ClassName)~=nil or originalIsA(self,class)end
sidebar.CreateSidebarMenu=function(_,name,template)assert(name=="Achievements");return {Menu=template:Clone()}end
local Achievements=(function()
if not game:GetService("RunService"):IsClient() then return {} end
local Achievements = {}
function Achievements.Start()
    if Achievements.AchievementsMenu then return end
    local template = script.AchievementsScreen:Clone()
    local container = template.AchievementsContainer
    for _, object in container:GetChildren() do
        if object:IsA("GuiObject") then object.Visible = object.Name == "MainTitle" end
    end
    local header = container:FindFirstChild("MainTitle")
    local title = header and header:FindFirstChild("Title")
    if title then title.Text = "Achievements" end
    local placeholder = Instance.new("Frame")
    placeholder.Name = "ComingSoon"
    placeholder.BackgroundTransparency = 1
    placeholder.Size = UDim2.fromScale(1, .75)
    placeholder.Position = UDim2.fromScale(0, .2)
    placeholder.Parent = container
    local text = Instance.new("TextLabel")
    text.Name = "Title"
    text.BackgroundTransparency = 1
    text.AnchorPoint = Vector2.new(.5, .5)
    text.Position = UDim2.fromScale(.5, .42)
    text.Size = UDim2.fromScale(.85, .2)
    text.Text = "COMING SOON"
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextScaled = true
    text.TextWrapped = true
    if title then text.FontFace = title.FontFace else text.Font = Enum.Font.SourceSans end
    text.Parent = placeholder
    local limit = Instance.new("UITextSizeConstraint")
    limit.MinTextSize = 18
    limit.MaxTextSize = 40
    limit.Parent = text
    local description = text:Clone()
    description.Name = "Description"
    description.Text = "Achievements are coming soon."
    description.TextColor3 = Color3.fromRGB(185, 185, 185)
    description.Position = UDim2.fromScale(.5, .59)
    description.Size = UDim2.fromScale(.85, .1)
    description.UITextSizeConstraint.MaxTextSize = 22
    description.Parent = placeholder
    Achievements.AchievementsMenu = require(game.ReplicatedStorage.Initializer).PlayerSystems.SidebarHandler:CreateSidebarMenu("Achievements", template)
    template:Destroy()
end
return Achievements

end)()
Achievements:Start();Achievements:Start()
local view=Achievements.AchievementsMenu.Menu.AchievementsContainer
assert(view.ComingSoon.Title.Text=="COMING SOON"and not view.Contents.Visible and not view.Tabs.Visible)
local Quests=(function()
local Quests = {__isHidden = true, __questsButton = nil, __basementState = false}
function Quests:__clearQuestsButton()
    if self.__questsButton then self.__questsButton:destroy(); self.__questsButton = nil end
end
function Quests:__generateQuestsButton() self:__clearQuestsButton() end
function Quests:__updateQuestsButtonVisibility() self:__clearQuestsButton() end
function Quests:SetHideState() self.__isHidden = true; self:__clearQuestsButton() end
function Quests:Start() self:__clearQuestsButton() end
function Quests:Destroy() self:__clearQuestsButton() end
return Quests

end)()
Quests:Start();Quests:SetHideState(false);Quests:__generateQuestsButton()
assert(Quests.__questsButton==nil and Quests.__isHidden==true)
print("PASS UI: seven command rows hidden, locked red status rows cannot execute, ordinary commands work, Achievements placeholder, quest callbacks remain inert")
