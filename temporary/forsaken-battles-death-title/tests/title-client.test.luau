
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
 defer=function(fn)table.insert(pending,{thread=coroutine.create(fn),time=now})end}
local function advance(delta)
 now+=delta
 local repeatWork=true
 while repeatWork do
  repeatWork=false
  for i=#pending,1,-1 do if pending[i].time<=now then local job=table.remove(pending,i);resume(job.thread);repeatWork=true end end
 end
end
local service=game.GetService
local soundService=child(game,"SoundService");child(soundService,"Bypass","SoundGroup");child(soundService,"Soundtrack","SoundGroup")
local tween={Create=function()return {Play=function()end}end}
function game:GetService(name)
 if name=="RunService"then return {IsClient=function()return true end,Heartbeat=heartbeat}end
 if name=="TweenService"then return tween end
 if name=="Debris"then return {AddItem=function(_,item)task.defer(function()item:Destroy()end)end}end
 return service(self,name)
end
local Color3={new=function()return {}end}
local Vector2={new=function()return {}end}
local UDim2={fromScale=function()return {}end}
local TweenInfo={new=function()return {}end}
Enum.EasingStyle={Sine="Sine"}
local player=player("Local");players.LocalPlayer=player
local pg=child(player,"PlayerGui","PlayerGui")
local settings=child(child(player,"PlayerData"),"Settings")
local toggle=child(settings,"DeathScreenEnabled","BoolValue");toggle.Value=true
modules[put("ReplicatedStorage/Modules/DataHandler","ModuleScript")]={ReadPath=function()return settings end}
modules[put("ReplicatedStorage/Modules/Sounds","ModuleScript")]={PlayTheme=function()return child(soundService,"deathLobby","Sound")end}
local resources=put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/Resources")
local template=child(resources,"DeathUI","ScreenGui");child(child(template,"Frame","Frame"),"DeathImage","ImageLabel")
child(resources,"SoundGroupMuter","EqualizerSoundEffect")
local starts,shows,stops,releases=0,0,0,0
modules[put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/DeathChoice","ModuleScript")]={
 ReleaseHud=function()releases+=1 end,
 Start=function()starts+=1;return {ShowScene=function()shows+=1 end,Stop=function()stops+=1 end}end,
}

local script=put("ReplicatedFirst/Loading/TitleScreen","ModuleScript")
local titleGui=child(script,"TitleUI","ScreenGui")
local frame=child(titleGui,"TitleScreen","Frame")
child(frame,"Title","ImageLabel");child(frame,"PressToContinue","TextLabel")
local map=put("Workspace/Map/Ingame/Map","Model")
function map:GetBoundingBox()return {Position=vec(0,5,0)},vec(100,30,100)end
function workspace:Raycast()return nil end
CFrame.lookAt=function(position,center)return {Position=position,Target=center}end
local camera=child(workspace,"Camera","Camera");camera.FieldOfView=80;camera.CameraType="Custom";camera.CameraSubject=player.Character.Humanoid
workspace.CurrentCamera=camera
local main=child(pg,"MainUI","ScreenGui");main.Enabled=true
local temp=child(pg,"TemporaryUI","ScreenGui");temp.Enabled=true
local controls={controlsEnabled=true,Disable=function(self)self.controlsEnabled=false end,Enable=function(self)self.controlsEnabled=true end}
modules[child(child(player,"PlayerScripts"),"PlayerModule","ModuleScript")]={GetControls=function()return controls end}
local skip=child(settings,"SkipTitle","BoolValue");skip.Value=false
local input={InputBegan=signal(),MouseBehavior="Locked",MouseIconEnabled=false,GetFocusedTextBox=function()return nil end}
local bindings={}
local runningService={IsClient=function()return true end,Heartbeat={Wait=function()coroutine.yield(.01)end},
 BindToRenderStep=function(_,name,priority,fn)bindings[name]=fn end,
 UnbindFromRenderStep=function(_,name)bindings[name]=nil end}
local oldService=game.GetService
function game:GetService(name)
 if name=="RunService"then return runningService end
 if name=="UserInputService"then return input end
 return oldService(self,name)
end
Enum.CameraType={Scriptable="Scriptable",Custom="Custom"}
Enum.MouseBehavior={Default="Default"}
Enum.RenderPriority={Camera={Value=200}}
Enum.UserInputType={Keyboard="Keyboard",MouseButton1="MouseButton1",Touch="Touch",Gamepad1="Gamepad1"}
local function newTitle()
 return (function()
if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Title = {IsFinished = false}
local cleanup

local function skip()
    local settings = DataHandler:ReadPath("Settings")
    local option = settings and settings:FindFirstChild("SkipTitle", true)
    return option and option:IsA("BoolValue") and option.Value == true
end

function Title:Stop()
    if cleanup then local finish = cleanup; cleanup = nil; finish() end
    self.IsFinished = true
end

function Title:Init()
    if self.started then return end
    self.started = true
    if skip() then self.IsFinished = true; return end
    local player = Players.LocalPlayer
    local character = player.Character
    if character and character.Parent and (character.Parent.Name == "Survivors" or character.Parent.Name == "Killers" or character:HasTag("Ghost")) then self.IsFinished = true; return end
    local mapRoot = workspace:FindFirstChild("Map")
    local ingame = mapRoot and mapRoot:FindFirstChild("Ingame")
    local map = ingame and ingame:FindFirstChild("Map")
    if not map or not map:IsA("Model") then warn("[Title screen] Arena model missing; continuing to lobby."); self.IsFinished = true; return end
    local bounds, size = map:GetBoundingBox()
    local focus = map:FindFirstChild("FBTitleFocus", true)
    local center = focus and focus:IsA("BasePart") and focus.Position or bounds.Position
    local radius = math.clamp(math.max(size.X, size.Z) * .45, 30, 180)
    local height = math.clamp(size.Y * .25 + 12, 18, 60)
    local camera = workspace.CurrentCamera
    if not camera then self.IsFinished = true; return end
    local savedCamera = {Type = camera.CameraType, Subject = camera.CameraSubject, Fov = camera.FieldOfView}
    local savedMouse = {Behavior = UserInputService.MouseBehavior, Icon = UserInputService.MouseIconEnabled}
    local gui = script.TitleUI:Clone()
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 2000
    gui.Enabled = true
    gui.Parent = player:WaitForChild("PlayerGui")
    local frame = gui.TitleScreen
    local image = frame.Title
    local prompt = frame.PressToContinue
    local clickable = Instance.new("TextButton")
    clickable.Name = "Continue"
    clickable.Text = ""
    clickable.BackgroundTransparency = 1
    clickable.Size = UDim2.fromScale(1, 1)
    clickable.ZIndex = 50
    clickable.Parent = frame
    prompt.Visible = true
    image.Visible = true
    prompt.TextTransparency = 1
    image.ImageTransparency = 1
    local hidden = {}
    local links = {}
    local controls
    local controlsWereEnabled
    local ok, result = pcall(function() return require(player.PlayerScripts:WaitForChild("PlayerModule", 2)):GetControls() end)
    if ok then controls = result; controlsWereEnabled = controls.controlsEnabled ~= false; controls:Disable() end
    for _, name in {"MainUI", "TemporaryUI"} do
        local object = player.PlayerGui:FindFirstChild(name)
        if object and object:IsA("ScreenGui") then hidden[object] = object.Enabled; object.Enabled = false end
    end
    player:SetAttribute("FBTitleActive", true)
    local started = os.clock()
    local finished = false
    cleanup = function()
        if finished then return end
        finished = true
        RunService:UnbindFromRenderStep("FBTitleOrbit")
        for _, connection in links do connection:Disconnect() end
        for object, wasEnabled in hidden do if object.Parent then object.Enabled = wasEnabled end end
        player:SetAttribute("FBTitleActive", nil)
        if controls and controlsWereEnabled then controls:Enable() end
        UserInputService.MouseBehavior = savedMouse.Behavior
        UserInputService.MouseIconEnabled = savedMouse.Icon
        local currentCamera = workspace.CurrentCamera
        if currentCamera then
            currentCamera.CameraType = savedCamera.Type
            currentCamera.FieldOfView = savedCamera.Fov
            local current = player.Character
            currentCamera.CameraSubject = current and current:FindFirstChildOfClass("Humanoid") or savedCamera.Subject
        end
        gui:Destroy()
    end
    local function finish()
        if os.clock() - started < .5 then return end
        Title:Stop()
    end
    table.insert(links, clickable.Activated:Connect(finish))
    table.insert(links, player.CharacterAdded:Connect(function() Title:Stop() end))
    table.insert(links, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then return end
        if input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.Gamepad1 then finish() end
    end))
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {workspace:FindFirstChild("Players") or map, camera}
    params.RespectCanCollide = true
    RunService:BindToRenderStep("FBTitleOrbit", Enum.RenderPriority.Camera.Value + 10, function()
        local current = workspace.CurrentCamera
        if not current or finished then return end
        local angle = (os.clock() - started) * .035
        local position = center + Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
        local ray = workspace:Raycast(center, position - center, params)
        if ray then position = ray.Position + ray.Normal * 2 end
        if (position - center).Magnitude < 1 then position = center + Vector3.new(0, 20, 5) end
        current.CameraType = Enum.CameraType.Scriptable
        current.CFrame = CFrame.lookAt(position, center)
        current.FieldOfView = 70
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end)
    TweenService:Create(image, TweenInfo.new(1.2), {ImageTransparency = 0}):Play()
    TweenService:Create(prompt, TweenInfo.new(1.2), {TextTransparency = 0}):Play()
    while not self.IsFinished do RunService.Heartbeat:Wait() end
end

return Title

end)()
end
local Title=newTitle()
task.spawn(function()Title:Init()end)
assert(player:GetAttribute("FBTitleActive")and not main.Enabled and not temp.Enabled and not controls.controlsEnabled)
assert(bindings.FBTitleOrbit);bindings.FBTitleOrbit();local first=camera.CFrame.Position
advance(.2);bindings.FBTitleOrbit();local second=camera.CFrame.Position
assert((second-first).Magnitude>0 and camera.CameraType=="Scriptable"and camera.FieldOfView==70)
input.InputBegan:Fire({UserInputType="Keyboard"},false);assert(not Title.IsFinished)
advance(.4);input.InputBegan:Fire({UserInputType="Keyboard"},false);advance(.1)
assert(Title.IsFinished and not bindings.FBTitleOrbit and not player:GetAttribute("FBTitleActive"))
assert(main.Enabled and temp.Enabled and controls.controlsEnabled and camera.CameraType=="Custom"and camera.FieldOfView==80)
assert(input.MouseBehavior=="Locked"and input.MouseIconEnabled==false and not pg:FindFirstChild("TitleUI"))
skip.Value=true;local Skipped=newTitle();Skipped:Init();assert(Skipped.IsFinished and not bindings.FBTitleOrbit)
skip.Value=false;local Forced=newTitle();task.spawn(function()Forced:Init()end);assert(bindings.FBTitleOrbit)
player:LoadCharacterAsync();advance(.1);assert(Forced.IsFinished and not bindings.FBTitleOrbit and main.Enabled)
print("PASS title: arena orbit changes camera, startup input guard, continue, camera/UI/mouse/controls restoration, skip setting and character-switch interruption")
