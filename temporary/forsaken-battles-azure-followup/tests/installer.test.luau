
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

os.time=function()return 123456 end
local parentGetService=game.GetService
local rs={IsRunning=function()return false end}
function game:GetService(name)if name=="RunService"then return rs end;return parentGetService(self,name)end
local function module(path,source)
 local current=game
 local pieces=string.split(path,"/")
 for i,name in pieces do
  local child=current:FindFirstChild(name)
  if not child then child=Instance.new(i==#pieces and "ModuleScript"or "Folder",current);child.Name=name end
  current=child
 end
 current.ClassName="ModuleScript"
 current.Source=source
 return current
end
local targets={}
targets[ [==========[ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen]==========] ]=module([==========[ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen]==========],[==========[if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then Bypass = Instance.new("SoundGroup"); Bypass.Name = "Bypass"; Bypass.Parent = SoundService end
assert(Bypass:IsA("SoundGroup"), "SoundService.Bypass must be a SoundGroup")
local DataHandler = require(ReplicatedStorage.Modules.DataHandler)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Network = require(ReplicatedStorage.Modules.Network)
local screen = ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen
local Choice = require(screen.DeathChoice)
local player = Players.LocalPlayer
local Flow = {}
local watched
local deathConnection
local generation = 0
local black
local choice
local music
local vignette
local muted = {}
local ambientMuted = {}
local activeCharacter
local firstStarted = false
local handled = setmetatable({}, {__mode = "k"})
local pendingFirst = setmetatable({}, {__mode = "k"})

local function enabled()
    local settings = DataHandler:ReadPath("Settings")
    local value = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    return not (value and value:IsA("BoolValue") and value.Value == false)
end

local function removeBlack()
    if black then black:Destroy(); black = nil end
    if music then music:Destroy(); music = nil end
    if vignette then vignette:Destroy(); vignette = nil end
    for _, effect in muted do effect:Destroy() end
    table.clear(muted)
    for sound, volume in ambientMuted do if sound.Parent and sound.Volume == 0 then sound.Volume = volume end end
    table.clear(ambientMuted)
end

function Flow:Stop()
    generation += 1
    if choice then choice:Stop(); choice = nil end
    removeBlack()
    Choice.ReleaseHud()
    activeCharacter = nil
    firstStarted = false
end

local function openEyes()
    if not black then return end
    local gui = black
    black = nil
    local frame = gui:FindFirstChild("Frame")
    if frame then frame.Visible = false end
    for _, edge in {0, 1} do
        local eyelid = Instance.new("Frame")
        eyelid.BackgroundColor3 = Color3.new(0, 0, 0)
        eyelid.AnchorPoint = Vector2.new(.5, edge)
        eyelid.Position = UDim2.fromScale(.5, edge)
        eyelid.Size = UDim2.fromScale(1, .5)
        eyelid.Parent = gui
        TweenService:Create(eyelid, TweenInfo.new(.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 0)}):Play()
    end
    game:GetService("Debris"):AddItem(gui, .35)
end

function Flow:Finish()
    if not activeCharacter then self:Stop(); return end
    openEyes()
    local character = player.Character
    local ghost = character and character:HasTag("Ghost")
    if music then
        music:SetAttribute("DeloadOnDeath", false)
        if not ghost then
            music.TimePosition = 4.84
            music.SoundGroup = SoundService:FindFirstChild("Soundtrack")
        end
        music = nil
    end
    self:Stop()
    local settings = DataHandler:ReadPath("Settings")
    local epilepsy = settings and settings:FindFirstChild("EpilepsyMode", true)
    if not (epilepsy and epilepsy.Value == true) then
        local flash = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
        flash.TintColor = Color3.new(1, 1, 1)
        flash.Brightness = .5
        flash.Contrast = .1
        flash.Saturation = 0
        game:GetService("Debris"):AddItem(flash, 2)
        TweenService:Create(flash, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Brightness = 0, Contrast = 0}):Play()
        Sounds:Play("rbxassetid://87154692307900", {Volume = 1, Looped = false, Parent = player})
    end
end

function Flow:First(character)
    if firstStarted or activeCharacter ~= character or not enabled() then return end
    firstStarted = true
    local token = generation
    task.spawn(function()
        while generation == token and activeCharacter == character and not black do task.wait() end
        if generation ~= token or activeCharacter ~= character or player:GetAttribute("DeathChoice") ~= true then return end
        local ok, result = pcall(Choice.Start, character, music)
        if not ok then
            warn("[Death screen] Choice scene failed: " .. tostring(result))
            Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby")
            Flow:Stop()
            return
        end
        choice = result
        task.wait(choice.Quick and 0 or Choice.Config.ScreenTime)
        if generation ~= token or not choice then return end
        openEyes()
        choice:ShowScene()
    end)
end

function Flow:OnDeath(character)
    if handled[character] or character:HasTag("Ghost") then return end
    if character ~= watched and character ~= player.Character then return end
    handled[character] = true
    self:Stop()
    if not enabled() then return end
    activeCharacter = character
    if character.Parent and character.Parent.Name == "Survivors" then Choice.FreezeHud() end
    local token = generation
    task.spawn(function()
        task.wait(.25)
        if token ~= generation or activeCharacter ~= character then return end
        black = screen.Resources.DeathUI:Clone()
        black.ResetOnSpawn = false
        black.Enabled = true
        black.Parent = player.PlayerGui
        local image = black.Frame:FindFirstChild("DeathImage")
        local customImage = player:GetAttribute("DeathImage")
        if image and type(customImage) == "string" then image.Image = customImage; image.Visible = true end
        vignette = screen.Resources.DeathVignette:Clone()
        vignette.ResetOnSpawn = false
        vignette.Parent = player.PlayerGui
        local map = workspace:FindFirstChild("Map")
        local ingame = map and map:FindFirstChild("Ingame")
        if ingame then
            for _, sound in ingame:GetDescendants() do
                if sound:IsA("Sound") and not sound.SoundGroup and sound.Volume > 0 then ambientMuted[sound] = sound.Volume; sound.Volume = 0 end
            end
        end
        local sound = Sounds:PlayTheme("deathLobby", {Volume = .7, Priority = 1.2, Looped = true, SoundGroup = Bypass})
        if sound then
            music = sound
            sound:SetAttribute("DeloadOnDeath", true)
            sound:SetAttribute("FBDeathTheme", true)
        end
        for _, descendant in SoundService:GetDescendants() do
            if descendant:IsA("SoundGroup") and descendant.Name ~= "Bypass" then
                local effect = screen.Resources.SoundGroupMuter:Clone()
                effect.Parent = descendant
                table.insert(muted, effect)
            end
        end
        if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) else Choice.ReleaseHud() end
    end)
    if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) end
end

function Flow:Watch(character)
    if character == watched then return end
    if deathConnection then deathConnection:Disconnect(); deathConnection = nil end
    watched = character
    if activeCharacter and character ~= activeCharacter then
        local role = character and character.Parent and character.Parent.Name
        if character and firstStarted and (player:GetAttribute("DeathChoice") == true or choice) and role ~= "Survivors" and role ~= "Killers" and not character:HasTag("Ghost") then
        else
            self:Finish()
        end
    end
    if not character then return end
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        if not humanoid or character ~= watched then return end
        deathConnection = humanoid.Died:Connect(function() Flow:OnDeath(character) end)
        if humanoid.Health <= 0 then Flow:OnDeath(character) end
    end)
end

function Flow.Start()
    if Flow.started then return end
    Flow.started = true
    Network:SetConnection("FBFirstDeath", "REMOTE_EVENT", function(character)
        if typeof(character) ~= "Instance" or not character:IsA("Model") then return end
        pendingFirst[character] = true
        Flow:OnDeath(character)
        if activeCharacter == character then Flow:First(character) end
    end)
    Network:SetConnection("FBDeathChoiceResult", "REMOTE_EVENT", function() Flow:Finish() end)
    player:GetAttributeChangedSignal("DeathChoice"):Connect(function()
        if player:GetAttribute("DeathChoice") == true and activeCharacter then Flow:First(activeCharacter) end
    end)
    player.CharacterAdded:Connect(function(character) Flow:Watch(character) end)
    local settings = DataHandler:ReadPath("Settings")
    local toggle = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    if toggle and toggle:IsA("BoolValue") then
        toggle.Changed:Connect(function()
            if toggle.Value == false then
                if player:GetAttribute("DeathChoice") == true then Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby") end
                Flow:Stop()
            end
        end)
    end
    Flow:Watch(player.Character)
end

return Flow
]==========])
targets[ [==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========] ]=module([==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],[==========[




local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local TweenService = game:GetService("TweenService");
local Players = game:GetService("Players");
local Debris = game:GetService("Debris");
game:GetService("Lighting");
game:GetService("UserInputService");
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local Actors = require(ReplicatedStorage.Modules.Actors);
local Ragdolls = require(ReplicatedStorage.Modules.Ragdolls);
local Lighting = require(ReplicatedStorage.Modules.Schematics.Lighting);
local Util = require(ReplicatedStorage.Modules.Util);
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting);
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes);
local Maid = require(ReplicatedStorage.Modules.Misc.Maid);
local Statuses = require(ReplicatedStorage.Modules.Statuses);
local Network = require(ReplicatedStorage.Modules.Network);
require(ReplicatedStorage.Modules.AchievementUtil);
local Device = require(ReplicatedStorage.Modules.Device);
local Projectiles = require(ReplicatedStorage.Modules.Projectiles);
local sv_AzureConstruct = require(script.sv_AzureConstruct);
local sv_Golem = require(script.sv_Golem);
local resolveAzureGrabConfig = require(script.GrabConfigDefaults);
local AnimationSupport = require(script.OptionalAnimations);
local spawn = task.spawn;
local delay = task.delay;
local u1 = RunService:IsClient();
local u2 = RunService:IsServer();
local u3 = RunService:IsStudio();
TweenInfo.new(1);
Random.new();
TweenInfo.new(0.2);
local u4;

if u1 then
	u4 = Players.LocalPlayer;
else
	u4 = u1;
end;

local u5 = {
	DivotSize = 3,
	DivotSizeDeviance = 0.25,
	DivotDepth = 0,
	WidthDeviance = 0.12,
	Tweens = true,
	AwayRotation = -45,
	AwayRotationDeviance = 1,
	RandomRotation = 25,
	TimeInterval = 0.01,
	TweenConfig = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
};

local function changeProp(p6, p7, p8)
	if p8 ~= p6[p7] then
		p6[p7] = p8;
	end;
end;

local function reconcile(p9, p10)
	for i, v in pairs(p10) do
		if p9[i] == nil then
			p9[i] = v;
		end;
	end;

	return p9;
end;

local function cWait(p11, p12, ...)

	local v13 = os.clock();

	while os.clock() - v13 < p11 do
		if p12(...) then
			return true;
		end;

		RunService.PostSimulation:Wait();
	end;

	return p12(...) and true or false;
end;

local function checkForPathInDict(p14, p15)
	local v16 = string.split(p15, "/");

	for i = 1, #v16 do
		if not p14[v16[i]] then
			return false;
		end;

		p14 = p14[v16[i]];
	end;

	return true;
end;

local function flattenVector(p17)
	return Vector3.new(p17.X, 0, p17.Z);
end;

local function sv_reward(p18, p19, p20)

	Actors:IncrementActorStats(p18.Player, {
		Action = p20,
		RewardType = p19 .. "KillerAction"
	});
end;

local function flRandom(p21, p22)
	return p21 + Random.new():NextNumber() * (p22 - p21);
end;

local function __displayWarn(p23)
end;

local function __getStunValidator(u24)

	return function()

		return (not Util:IsAlive(u24.Rig) or u24.Rig:GetAttribute("Stunned")) and true or false;
	end;
end;

local u25 = {};

local function freezeStamina(u26, p27)

	local u28 = os.clock();
	u25[u26] = u28;
	Sprinting:SetStaminaFrozen(u26, true);
	task.delay(p27, function()

		if u25[u26] ~= u28 then
			return;
		end;

		u25[u26] = nil;
		Sprinting:SetStaminaFrozen(u26, false);
	end);
end;

local function beamProjectile(p29, p30, p31, p32)
	local v33 = p32 ^ 2;
	local v34 = p30 * p32;
	local v35 = 0.5 * p29 * v33 + v34 + p31;
	local v36 = v35 - (p29 * v33 + v34) / 3;
	local v37 = (0.125 * p29 * v33 + 0.5 * v34 + p31 - 0.125 * (p31 + v35)) / 0.375 - v36;
	local magnitude = (v37 - p31).magnitude;
	local magnitude2 = (v36 - v35).magnitude;
	local unit = (p31 - v35).unit;
	local unit2 = (v37 - p31).unit;
	local unit3 = unit2:Cross(unit).unit;
	local unit4 = (v36 - v35).unit;
	local unit5 = unit4:Cross(unit).unit;
	local unit6 = unit3:Cross(unit2).unit;
	local v38 = CFrame.new(p31.x, p31.y, p31.z, unit2.x, unit3.x, unit6.x, unit2.y, unit3.y, unit6.y, unit2.z, unit3.z, unit6.z);
	local v39 = CFrame.new(v35.x, v35.y, v35.z, unit4.x, unit5.x, unit6.x, unit4.y, unit5.y, unit6.y, unit4.z, unit5.z, unit6.z);

	return magnitude, -magnitude2, v38, v39;
end;

local function getTrajectoryPoints(p40, p41, p42, p43)

	local v44 = p42;
	local v45 = {};

	for i = 0.05, 5, 0.05 do
		local v46 = p40 * 0.5 * i ^ 2 + p41 * i + p42;
		local v47 = vector.create(v46.x, v46.y, v46.z);
		local v48 = v47 - v44;
		local v49 = workspace:Raycast(v44, v48, p43);

		if v49 then
			local v50 = i - 0.05 + (v49.Position - v44).Magnitude / v48.Magnitude * 0.05;
			table.insert(v45, v49.Position);

			return v45, beamProjectile(p40, p41, p42, v50);
		end;

		table.insert(v45, v47);
		v44 = v47;
	end;

	return v45, beamProjectile(p40, p41, p42, 5);
end;

local clientDrawnConstructs = {};

local function __pcallMethod(u51, u52, ...)
	local success, result = pcall(function(...)

		if u52.Behavior[u51] then
			return u52.Behavior[u51](u52.Behavior, u52, ...);
		end;
	end, ...);

	if success then
		return result;
	end;

	warn((`[Azure]: Failed to call .{u51}() due to: {result}, {debug.traceback()}`));
end;

local function __playSound(p53, p54, p55)

	local v56 = Util:CopyTable(p55 or {
		Volume = 0.35,
		PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
	});

	if not (p55 and (p55.Parent or p55.Position)) then
		v56.Parent = p53.Rig.PrimaryPart;
	end;

	return Sounds:Play(p53.Config.Sounds[p54], v56);
end;

local u57 = {
	GroundBulb = 3,
	Vine = 3
};

local function getConstructLimit(p58, p59)

	local v60 = p58.Config.ConstructLimits or (p58.Config.MaxConstructs or p58.Config.TrapLimits);

	if v60 then
		v60 = v60[p59];
	end;

	if typeof(v60) == "number" then
		return v60;
	end;

	local v61 = p58.Config.ConstructConfigs and p58.Config.ConstructConfigs[p59];

	if v61 then
		v61 = v61.Limit or (v61.MaxAmount or v61.MaxCount);
	end;

	return typeof(v61) ~= "number" and (u57[p59] or 3) or v61;
end;

local function __cullConstruct(p62, p63, p64)
	local v65 = {};

	for _, v in pairs(p62.State.Constructs) do
		if p63 == v.Type then
			table.insert(v65, v);
		end;
	end;

	if p64 <= #v65 then
		table.sort(v65, function(p66, p67)
			return (p66.CreationIndex or 0) < (p67.CreationIndex or 0);
		end);
		v65[1]:Destroy();
	end;

	table.clear(v65);
end;

local function hasActiveGolem(p68)
	local v69 = p68.State and p68.State.Golems and next(p68.State.Golems) ~= nil;

	return v69;
end;

local u77 = {
	getTentacles = function(p70, p71)
		return p71.Rig:FindFirstChild("AZURETENTACLESRIG"):FindFirstChild("Tentacles");
	end,

	getGrabbingTentacle = function(p72, p73, p74)
		return p74:FindFirstChild("Top.R");
	end,

	OnStunnedAbsolute = function(p75, p76)

		if p76 and (p76.State and p76.State.ControllingGolem) then
			Statuses:ApplyStatus(p76.Rig, "Slowness", {
				Level = 2,
				Duration = 2.5,
				AppliedFrom = "Azure"
			});
			Statuses:ApplyStatus(p76.Rig, "Helpless", {
				Level = 1,
				Duration = 2.5,
				AppliedFrom = "Azure"
			});
		end;
	end
};

if u2 then
	function u77.sv_IsNearPlantSpawn(_, actor, position)
		local radius = actor.Config.PlantSpawnExclusionRadius or 20

		for _, part in workspace:GetDescendants() do
			if not part:IsA("BasePart") then continue end
			local isSpawn = part:IsA("SpawnLocation")
			local ancestor = part.Parent
			while not isSpawn and ancestor and ancestor ~= workspace do
				isSpawn = ancestor.Name == "SpawnPoints" or ancestor.Name == "BotSpawns"
				ancestor = ancestor.Parent
			end
			if isSpawn and (part.Position - position).Magnitude <= radius then
				return true
			end
		end
		return false
	end;

	function u77.sv_GetBlockingConstruct(p78, p79, p80)
		local PlacementRadius = p79.Config.PlacementRadius;
		local PlacementYFactor = p79.Config.PlacementYFactor;

		for _, v in pairs(p79.State.Constructs) do
			local v81 = v.Root and v.Root.Position;

			if v81 and ((v81 - p80) * Vector3.new(1, PlacementYFactor, 1)).Magnitude <= PlacementRadius then
				return v;
			end;
		end;

		return nil;
	end;

	function u77.sv_AddOblationProgress(p82, p83, p84)

		if p83.State and (p83.State.Golems and next(p83.State.Golems) ~= nil) then
			return;
		end;

		local v85 = math.max(0, tonumber(p84) or 0);
		local v86 = p83.State.OblationProgress + v85;
		local v87 = math.floor(v86 / 100);

		if p83.State.Oblation >= p83.Config.Oblation.Max and v87 > 0 then
			p83.State.OblationProgress = 99;

			return;
		end;

		if v87 > 0 then
			__pcallMethod("sv_IncreaseOblation", p83, v87);
		end;

		p83.State.OblationProgress = v86 % 100;
	end;

	function u77.sv_IncreaseOblation(p88, p89, p90)
		if p89.State and (p89.State.Golems and next(p89.State.Golems) ~= nil) then
			return;
		end;

		p89.State.Oblation = math.clamp(p89.State.Oblation + (p90 or 1), 0, p89.Config.Oblation.Max);
		p89.Rig:SetAttribute("Oblation", p89.State.Oblation);
	end;

	function u77.sv_DecreaseOblation(p91, p92, p93)
		p92.State.Oblation = math.clamp(p92.State.Oblation - (p93 or 1), 0, p92.Config.Oblation.Max);
		p92.Rig:SetAttribute("Oblation", p92.State.Oblation);
	end;

	function u77.sv_CreateConstruct(p94, u95, p96, p97)

		local v98 = Util:CopyTable(p97 or {});
		v98.Meta = Util:CopyTable(u95.Config.ConstructConfigs[p96]);
		local u99 = sv_AzureConstruct.new(p96, u95, v98);
		u95.State.ConstructCreationIndex = (u95.State.ConstructCreationIndex or 0) + 1;
		u99.CreationIndex = u95.State.ConstructCreationIndex;
		local UUID = u99.UUID;
		local u100 = Util:CopyTable(p97 or {});
		u100.UUID = u99.UUID;
		u100.Type = p96;
		u100.Root = u99.Root;
		u95:PCallAllClients("CreateConstruct", u100);
		u99:AddCallback("PostNetwork", function(p101, ...)

			u95:PCallAllClients("ConstructEvent", u100, p101, ...);
		end, "FireAllClients");
		u95.State.Constructs[UUID] = u99;
		u99:AddCallback("OnDestroyed", function()

			u95:PCallAllClients("DestroyConstruct", u100);
			u95.State.Constructs[UUID] = nil;
		end, "RemoveFromActor");
		u99.Prompt.Triggered:Connect(function(u102)

			local Character = u102.Character;
			local v103 = not Util:IsAlive(Character) and "You\'re dead." or ((tostring(Character.Parent) ~= "Survivors" and not workspace:GetAttribute("FriendlyFire")) and "You\'re no survivor." or (Character:GetAttribute("AzureQTEActive") and "You\'re busy." or (vector.magnitude(Character.PrimaryPart.Position - u99.Root.Position) > 10 and "Move closer." or (u99.QTEActive and "Someone\'s already working on this." or ((Character.PrimaryPart.Anchored or checkForPathInDict(u99 or {}, "newConstruct/Callbacks/ServerQTEEnd/QTEEndedServer")) and "You can\'t do that right now." or (not u99.QTEEnabled and "It\'s angry." or (not u99:HasLOS(Character) and "You can\'t see it." or nil)))))));

			if v103 then
				Network:FireClientConnection(u102, `{u95.Player.Name}AzureQTEWarning`, "REMOTE_EVENT", v103);

				return;
			end;

			u99.QTETokenIndex = (u99.QTETokenIndex or 0) + 1;
			local QTETokenIndex = u99.QTETokenIndex;
			local u104 = Character:FindFirstChildOfClass("Humanoid");
			local u105 = Maid.new();
			local Health = u104.Health;
			u99:ToggleQTEEnabled("BeingWorkedOn", false);
			Character:SetAttribute("AzureQTEActive", true);
			u99:StartQTE(u102);
			Network:FireClientConnection(u102, `{u95.Player.Name}AzureBeginQTE`, "REMOTE_EVENT", u99.Root);
			u105:Add(Character.AncestryChanged:Connect(function()

				u99:EndQTE();
			end));
			u105:Add(u104.HealthChanged:Connect(function()

				if Health > u104.Health then
					u99:EndQTE();
				end;

				Health = u104.Health;
			end));
			u105:Add(Character.PrimaryPart:GetPropertyChangedSignal("Position"):Connect(function()

				if vector.magnitude(Character.PrimaryPart.Position - u99.Root.Position) > 7.5 then
					u99:EndQTE();
				end;
			end));
			u99:AddCallback("ServerQTEEnd", function()

				u99:ToggleQTEEnabled("BeingWorkedOn", true);
				Character:SetAttribute("AzureQTEActive", nil);

				if u102 then
					Network:FireClientConnection(u102, `{u95.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT", u99.Root, QTETokenIndex);
				end;

				u105:Destroy();
				u99:RemoveCallback("ServerQTEEnd", "QTEEndedServer");
			end, "QTEEndedServer");
		end);
		u95.Maid:Add(u99);

		return u99;
	end;

	function u77.sv_OnMeleeHit(p106, p107, p108)
		for _, v in pairs(p107.State.Constructs) do
			if v.Type == "Vine" and p108 == v.AttachedCharacter then
				v:FireConnection("Release", p108);
			end;
		end;
	end;

	function u77.sv_CreateGolemRig(p109, p110, p111)
		local v112 = p110.Config.Instances.Golem:Clone();

		for _, descendant in ipairs(v112:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false;
				descendant.Massless = true;
				descendant.RootPriority = -10;
			end;
		end;

		v112:PivotTo(p110:GetPivot());
		v112.Parent = p110.Rig;
		v112.PrimaryPart.RootJoint.Part0 = p110.Rig.PrimaryPart;
		v112.PrimaryPart.RootJoint.Parent = p110.Rig.PrimaryPart;
		v112.PrimaryPart:Destroy();

		return v112;
	end;

	function u77.sv_ToggleAzureVisible(p113, p114, p115)
		if p115 then
			for _, descendant in ipairs(p114.Rig:GetDescendants()) do
				if (descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant:GetAttribute("OGTransparency") then
					descendant.Transparency = descendant:GetAttribute("OGTransparency");
				elseif (descendant:IsA("ParticleEmitter") or (descendant:IsA("Beam") or (descendant:IsA("Trail") or descendant:IsA("BillboardGui")))) and descendant:GetAttribute("OGEnabled") then
					descendant.Enabled = descendant:GetAttribute("OGEnabled");
				end;
			end;

			return;
		end;

		for _, descendant in ipairs(p114.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				descendant:SetAttribute("OGTransparency", descendant.Transparency);
				descendant.Transparency = 1;
			elseif descendant:IsA("ParticleEmitter") or (descendant:IsA("Beam") or (descendant:IsA("Trail") or descendant:IsA("BillboardGui"))) then
				descendant:SetAttribute("OGEnabled", descendant.Enabled);
				descendant.Enabled = false;
			end;
		end;
	end;

	function u77.sv_CreateAzureStatue(p116, p117, p118)

		local v119 = p117.Config.Instances.KillerFlower:Clone();
		v119:PivotTo(p118);
		v119.Parent = workspace.Map;
		p117:PCallAllClients("AnimateAzureStatue", v119, false);
		local v120 = p117.Rig:Clone();

		for _, descendant in ipairs(v120:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true;
				descendant.CanCollide = false;
				descendant.CanQuery = false;
			end;
		end;

		v120.PrimaryPart.Anchored = true;
		v120.Parent = workspace.Map;
		local v121 = AnimationSupport.Load(Util, v120, p117.Config.Animations.GolemStateEnter, false, "GolemStateEnter");
		local u122 = AnimationSupport.Load(Util, v120, p117.Config.Animations.GolemStateIdle, false, "GolemStateIdle");
		v121.Stopped:Once(function()

			u122:Play();
		end);
		p117.State.FakeAzureStatue = v120;
		v121:Play();

		return v119;
	end;

	function u77.sv_CreateGolemStatue(p123, p124, p125)
		local v126 = p125:Clone();

		for _, descendant in ipairs(v126:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true;
				descendant.CanCollide = false;
				descendant.CanQuery = false;
				descendant.Material = Enum.Material.Slate;
				descendant.Color = Color3.new(0.2, 0.2, 0.2);
			elseif descendant:IsA("Decal") or (descendant:IsA("SurfaceAppearance") or descendant:IsA("JointInstance")) then
				descendant:Destroy();
			end;
		end;

		p124.Config.Instances.GolemStatue.SurfaceAppearance:Clone().Parent = v126["Cube.001"];
		v126.Parent = workspace.Map.Ingame;

		return v126;
	end;

	function u77.sv_DestroyAzureStatue(p127, u128, p129)

		Debris:AddItem(p129, 1);
		u128:PCallAllClients("AnimateAzureStatue", p129, true);
		u128.Rig:PivotTo(u128.State.FakeAzureStatue:GetPivot());
		u128.State.FakeAzureStatue:Destroy();
		u128.State.FakeAzureStatue = nil;
		local rig = u128.Rig
		local root = rig.PrimaryPart
		local humanoid = rig:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then return end
		local key = "AzureReturn_" .. tostring(os.clock())
		local finished, track, stopped, died = false, nil, nil, nil
		local function release()
			if finished then return end
			finished = true
			if stopped then stopped:Disconnect() end
			if died then died:Disconnect() end
			if track then track:Stop(0.1); track:Destroy() end

			Util:RemoveStackableProperty(root, "Anchored", key)
			if root.Parent and not root.Anchored then
				local ok, err = pcall(function()
					if u128.Player and u128.Player.Parent == game:GetService("Players") then
						root:SetNetworkOwner(u128.Player)
					else
						root:SetNetworkOwnershipAuto()
					end
				end)
				if not ok then warn("[Azure return] Physics handoff: " .. tostring(err)) end
			end
		end
		Util:GiveStackableProperty(root, "Anchored", key)

		task.delay(5, release)
		died = humanoid.Died:Connect(release)
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then release(); return end
		local ok, err = pcall(function()
			track = AnimationSupport.Load(Util, rig, u128.Config.Animations.GolemStateExit, false, "GolemStateExit")
			track.Looped = false
			stopped = track.Stopped:Connect(release)
			track:Play(0, 1, 1.5)
		end)
		if not ok then
			release()
			warn("[Azure return] Exit animation failed: " .. tostring(err))
		end
	end;

	function u77.sv_DestroyGolemStatue(p131, p132, p133)
		p133:Destroy();
	end;

	local function sv_getGolemTransferCooldown(p134)
		return p134.Config.Golem.TransferCooldown or (p134.Config.GolemTransferCooldown or 3);
	end;

	local u135 = nil;

	local function sv_clearGolemSpawnLock(p136, p137)
		if p137 and p137 ~= p136.Cache.GolemSpawnLockToken then
			return;
		end;

		if not p136.State.GolemSpawnLocked then
			return;
		end;

		p136.State.GolemSpawnLocked = nil;
		p136.Cache.GolemSpawnLockToken = nil;
		p136.AbilitiesDisabled = false;
		p136.DisabledAbilities = nil;
		p136:PCallLocal("SetGolemSpawnAbilityLocks", false);
	end;

	local function sv_startGolemSpawnLock(u138, u139, p140, u141)

		if p140 <= 0 then
			if u141 and u135 then
				u135(u138, u139);
			end;

			return;
		end;

		local u142 = os.clock();
		u138.State.GolemSpawnLocked = true;
		u138.Cache.GolemSpawnLockToken = u142;
		u138:PCallLocal("SetGolemSpawnAbilityLocks", true);
		u138.AbilitiesDisabled = true;
		u138.DisabledAbilities = {
			Slash = true,
			Sow = true,
			Blossom = true,
			Grab = true,
			Unravel = true
		};
		task.delay(p140, function()

			if not u138.State or u138.State.ControllingGolem ~= u139 then
				return;
			end;

			local v143 = u138;
			local v144 = u142;

			if (not v144 or v144 == v143.Cache.GolemSpawnLockToken) and v143.State.GolemSpawnLocked then
				v143.State.GolemSpawnLocked = nil;
				v143.Cache.GolemSpawnLockToken = nil;
				v143.AbilitiesDisabled = false;
				v143.DisabledAbilities = nil;
				v143:PCallLocal("SetGolemSpawnAbilityLocks", false);
			end;

			if u141 and (u138.State and (u138.State.ControllingGolem == u139 and u135)) then
				u135(u138, u139);
			end;
		end);
	end;

	local function sv_updateGolemLifetimeDisplay(p145, p146)
		if p146 and (p146.UUID and p146.RemainingLifetime) then
			p145:PCallLocal("UpdateGolemLifetime", p146.UUID, p146.RemainingLifetime);
		end;
	end;

	local function sv_pauseGolemLifetime(p147, p148)
		if not p148 then
			return;
		end;

		if p148.LifetimeStartedAt then
			local v149 = os.clock() - p148.LifetimeStartedAt;
			p148.RemainingLifetime = math.max((p148.RemainingLifetime or 0) - v149, 0);
			p148.LifetimeStartedAt = nil;
		end;

		p148.LifetimeToken = (p148.LifetimeToken or 0) + 1;

		if p148 and (p148.UUID and p148.RemainingLifetime) then
			p147:PCallLocal("UpdateGolemLifetime", p148.UUID, p148.RemainingLifetime);
		end;
	end;

	u135 = function(u150, u151)
		if not u151 then
			return false;
		end;

		local v152 = u151.RemainingLifetime or u151.Lifetime;

		if not v152 or v152 <= 0 then
			u151:Destroy();

			return false;
		end;

		u151.RemainingLifetime = v152;
		u151.LifetimeStartedAt = os.clock();
		u151.LifetimeToken = (u151.LifetimeToken or 0) + 1;
		local LifetimeToken = u151.LifetimeToken;

		if u151 and (u151.UUID and u151.RemainingLifetime) then
			u150:PCallLocal("UpdateGolemLifetime", u151.UUID, u151.RemainingLifetime);
		end;

		task.delay(v152, function()

			if u151.LifetimeToken ~= LifetimeToken then
				return;
			end;

			if u150.State and (u150.State.Golems and (u150.State.Golems[u151.UUID] == u151 and u151.BeingControlled)) then
				u151.RemainingLifetime = 0;
				u151:Destroy();
			end;
		end);

		return true;
	end;

	function u77.sv_ControlGolem(p153, p154, p155, p156)

		if p154.State.ControllingGolem then
			return;
		end;

		local v157 = p156 == "Newborn" and true or p156 == "EmpoweredNewborn";
		local v158 = p154.Config.GolemSpawn.Windup or 0;
		local v159;

		if v157 then
			v159 = v158 > 0;
		else
			v159 = v157;
		end;

		if v159 then
			local v160 = p155.RemainingLifetime or p155.Lifetime;

			if not v160 or v160 <= 0 then
				p155:Destroy();

				return;
			end;

			p155.RemainingLifetime = v160;
			p155.LifetimeStartedAt = nil;
			p155.LifetimeToken = (p155.LifetimeToken or 0) + 1;

			if p155 and (p155.UUID and p155.RemainingLifetime) then
				p154:PCallLocal("UpdateGolemLifetime", p155.UUID, p155.RemainingLifetime);
			end;
		elseif not u135(p154, p155) then
			return;
		end;

		if p155.Statue then
			__pcallMethod("sv_DestroyGolemStatue", p154, p155.Statue);
			p155.Statue = nil;
		end;



		Util:GiveInvincible(p154.Rig, "AzureInflorescence_" .. tostring(os.clock()), 5);
		p155.BeingControlled = true;
		Util:GiveStackableAttribute(p154.Rig, "StunnedDisabled", "Golem");
		p154.Config.StatusData = {
			TotalTimeMult = 0.75,
			ExcludeIfAppliedFrom = "Azure"
		};
		local v161 = p154.Rig.PrimaryPart.CFrame * CFrame.new(0, -p154.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		local v162 = __pcallMethod("sv_CreateAzureStatue", p154, v161);
		p154.State.GolemReturnDummy = {
			Rig = v162,
			CFrame = p154.Rig.PrimaryPart.CFrame
		};

		if v162 then
			p154.Maid:Add(v162);
		end;

		__playSound(p154, "GolemAzureLeave", {
			Position = v161.Position
		});
		local v163 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		});
		v163.Parent = p154.Rig.PrimaryPart;
		Sounds:Play(p154.Config.Sounds.GolemControlled, v163);
		p154.Maid:Add(v162);
		__pcallMethod("sv_ToggleAzureVisible", p154, false);
		local CFrame2 = p154.Rig.PrimaryPart.CFrame;
		p154:PivotTo(p155.CFrame);
		local Empowered = p155.Empowered;
		local v164 = __pcallMethod("sv_CreateGolemRig", p154, p156 == "EmpoweredNewborn");

		if v164 then
			p154.Maid:Add(v164);
		end;

		if Empowered then
			local v165 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v165.Parent = p154.Rig.PrimaryPart;
			Sounds:Play(p154.Config.Sounds.GolemEnragedSpawn, v165);
			local v166 = __playSound(p154, "GolemEnragedIdle", {
				Looped = true
			});
			game.Debris:AddItem(v166, p154.Config.Golem.EnragedLifetime);
		end;

		p154.State.CurrentGolemRig = v164;
		p154.State.ControllingGolem = p155;
		p154.Rig:SetAttribute("FootstepOverride", "GolemFootsteps");
		Util:CreateSpeedMultiplier(p154.Player, 0, "AzureGolemControl", p156 == "Control" and 0 or p154.Config.GolemSpawn.Windup, true);
		Util:CreateSpeedMultiplier(p154.Player, p154.Config.Golem.WalkspeedMultiplier, "GolemDefaultWalkspeed");
		Util:SetSpeedCap(p154.Rig, "GolemSpeedy", p154.Config.Golem.WalkspeedMultiplier * p154.Config.SprintSpeed + 5);
		local v167 = {
			Slash = p154.Config.Smash.Cooldown,
			Sow = p154.Config.GolemShockwave.Cooldown,
			Blossom = p154.Config.GolemFissure.Cooldown
		};
		p154.Cache.BaseCooldownTicks = {};
		p154.Cache.GolemTimeFlag = os.clock();

		for _, v in ipairs({ "Slash", "Sow", "Blossom" }) do
			p154.Cache.BaseCooldownTicks[v] = p154:IsOnCooldown(v);
			local v168 = p155.Cooldowns[v] or 0;
			local v169 = os.clock() - v168;
			p154:SetCooldownOf(v, (math.max(0, (v167[v] or 3) - v169)));
		end;

		p154:PCallLocal("ControlGolem", p155.UUID, p155.Empowered, p155.RemainingLifetime, not v159, CFrame2);

		if v157 then
			sv_startGolemSpawnLock(p154, p155, v158, v159);
			p154:PlayVoiceline("CreateGolem", {
				Priority = 2
			});
		else
			p154:SetCooldownOf("Unravel", p154.Config.Golem.TransferCooldown or (p154.Config.GolemTransferCooldown or 3));
		end;

		for _, v in pairs(p154.State.RootDistances) do
			v.Origin = p154.Rig.PrimaryPart.Position + Vector3.new(0, -p154.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		end;
	end;

	function u77.sv_ReleaseGolem(p170, p171, p172)

		if not p171.State.ControllingGolem or p172 ~= p171.State.ControllingGolem then
			return;
		end;

		p171.Config.StatusData = nil;
		Util:RemoveStackableAttribute(p171.Rig, "StunnedDisabled", "Golem");
		Util:GiveInvincible(p171.Rig, "GolemSwitch_" .. tostring(os.clock()), p171.Config.Golem.InvulnOnSwitch);
		local GolemReturnDummy = p171.State.GolemReturnDummy;

		if not GolemReturnDummy then
			return;
		end;

		p172.CFrame = p171:GetPivot();
		p172.BeingControlled = false;

		if p172 then
			if p172.LifetimeStartedAt then
				local v173 = os.clock() - p172.LifetimeStartedAt;
				p172.RemainingLifetime = math.max((p172.RemainingLifetime or 0) - v173, 0);
				p172.LifetimeStartedAt = nil;
			end;

			p172.LifetimeToken = (p172.LifetimeToken or 0) + 1;

			if p172 and (p172.UUID and p172.RemainingLifetime) then
				p171:PCallLocal("UpdateGolemLifetime", p172.UUID, p172.RemainingLifetime);
			end;
		end;

		Util:SetSpeedCap(p171.Rig, "GolemSpeedy", 223, 0);
		__playSound(p171, "GolemReleased", {
			Position = p172.CFrame.Position
		});
		p171:PlayVoiceline("ReleaseGolem", {
			Priority = 2
		});
		local v174 = __pcallMethod("sv_CreateGolemStatue", p171, p171.State.CurrentGolemRig);
		p171.State.CurrentGolemRig:Destroy();
		p171.State.CurrentGolemRig = nil;
		p172.Statue = v174;
		local CFrame2 = p171.Rig.PrimaryPart.CFrame;
		__pcallMethod("sv_DestroyAzureStatue", p171, GolemReturnDummy.Rig);
		p171.State.GolemReturnDummy = nil;
		p171.State.ControllingGolem = nil;
		p171.Rig:SetAttribute("FootstepOverride", nil);
		Util:CreateSpeedMultiplier(p171.Player, 1, "AzureGolemControl", 0);
		Util:CreateSpeedMultiplier(p171.Player, 1, "GolemDefaultWalkspeed", 0);

		for _, v in ipairs({ "Slash", "Sow", "Blossom" }) do
			local v175 = (p171.Cache.BaseCooldownTicks[v] or 0) - (os.clock() - p171.Cache.GolemTimeFlag);
			p171:SetCooldownOf(v, (math.max(v175, 0)));
			p171.Cache.BaseCooldownTicks[v] = p171:IsOnCooldown(v);
		end;

		p171.Cache.BaseCooldownTicks = nil;
		p171.Cache.GolemTimeFlag = nil;
		p171:PCallLocal("ReleaseGolem", p172.UUID, v174, p172.CFrame, p172.RemainingLifetime, CFrame2);

		if p171.State.GolemSpawnLocked then
			p171.State.GolemSpawnLocked = nil;
			p171.Cache.GolemSpawnLockToken = nil;
			p171.AbilitiesDisabled = false;
			p171.DisabledAbilities = nil;
			p171:PCallLocal("SetGolemSpawnAbilityLocks", false);
		end;

		p171:SetCooldownOf("Unravel", p171.Config.Golem.TransferCooldown or (p171.Config.GolemTransferCooldown or 3));
		__pcallMethod("sv_ToggleAzureVisible", p171, true);
		local v176 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		});
		v176.Parent = p171.Rig.PrimaryPart;
		Sounds:Play(p171.Config.Sounds.GolemAzureReturn, v176);

		for _, v in pairs(p171.State.RootDistances) do
			v.Origin = p171:GetPivot().Position;
		end;
	end;


	function u77.sv_GrabSurvivor(_, actor, victim)
		if actor.State.GrabbingFlag then return end
		local rig, grab = actor.Rig, resolveAzureGrabConfig(actor)
		local function alive(model)
			return model and model:IsDescendantOf(workspace) and model.PrimaryPart
				and model:FindFirstChildOfClass("Humanoid") and Util:IsAlive(model)
		end
		if not alive(rig) or not alive(victim) then
			u77:sv_MissGrab(actor)
			return
		end
		local root, humanoid = rig.PrimaryPart, rig:FindFirstChildOfClass("Humanoid")
		local victimRoot, victimHumanoid = victim.PrimaryPart, victim:FindFirstChildOfClass("Humanoid")
		local victimActor = Util:GetActor(victim)
		local tracks, connections, objects, physics = {}, {}, {}, {}
		local phase, cleaned, detached = "pull", false, false
		local ragdolled = false
		local oldAnchored, oldAutoRotate = root.Anchored, humanoid.AutoRotate
		local oldPlatformStand = victimHumanoid.PlatformStand
		local invincibleKey = "AzureGrab_" .. tostring(os.clock())
		local freeze, victimSpeed, attachment
		local frozen = false
		local invincibleUntil
		local function safe(fn)
			local ok, err = pcall(fn)
			if not ok then warn("[Azure Enstrangle] cleanup: " .. tostring(err)) end
		end
		local function valid()
			return not cleaned and not actor.Destroyed and alive(rig) and alive(victim)
				and rig.PrimaryPart == root and victim.PrimaryPart == victimRoot
				and (phase == "flight" or not rig:GetAttribute("Stunned"))
		end
		local function speedLock(model, name)
			assert(valid(), "Grab cancelled before applying movement lock")
			local folder = model:FindFirstChild("SpeedMultipliers")
			if not folder then
				folder = Instance.new("Folder")
				folder.Name = "SpeedMultipliers"
				folder.Parent = model
			end
			local previous = folder:FindFirstChild(name)
			if previous then previous:Destroy() end
			local value = Instance.new("NumberValue")
			value.Name = name
			value.Value = 0
			value.Parent = folder
			return value
		end
		local function own(object)
			table.insert(objects, object)
			return object
		end
		local function unfreeze()
			if not frozen then return end
			frozen = false
			if freeze then freeze:Destroy(); freeze = nil end
			if root.Parent then
				root.Anchored = oldAnchored
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero


				if not oldAnchored then
					safe(function()
						if actor.Player and actor.Player.Parent == game:GetService("Players") then
							root:SetNetworkOwner(actor.Player)
						else
							root:SetNetworkOwnershipAuto()
						end
					end)
				end
			end
			if humanoid.Parent then humanoid.AutoRotate = oldAutoRotate end
		end
		local function detach()
			if detached then return end
			detached = true
			for _, object in objects do safe(function() object:Destroy() end) end
			for part, props in physics do
				if part.Parent then
					part.Massless = props.Massless
					part.CanCollide = props.CanCollide
				end
			end
			for name, track in tracks do
				if name ~= "GrabThrow" and name ~= "GrabVictimThrow" then
					safe(function() track:Stop(0.05) end)
				end
			end
		end
		local function cleanup()
			if cleaned then return end
			cleaned = true
			for _, connection in connections do connection:Disconnect() end
			safe(detach)
			safe(unfreeze)
			for _, track in tracks do
				safe(function() track:Stop(0); track:Destroy() end)
			end
			if phase ~= "impact" or not invincibleUntil or os.clock() >= invincibleUntil then
				safe(function() Util:RemoveInvincible(rig, invincibleKey) end)
			end
			if victimSpeed then safe(function() victimSpeed:Destroy() end) end
			safe(function() Util:RemoveStackableAttribute(victim, "Airborne", "AzureGrab") end)
			safe(function()
				victim:SetAttribute("AzureGrabbed", nil)
				victim:SetAttribute("IgnoreNoclip", nil)
				if victimHumanoid.Parent and not ragdolled then victimHumanoid.PlatformStand = oldPlatformStand end
				if victimRoot.Parent and not victimRoot.Anchored then victimRoot:SetNetworkOwnershipAuto() end
			end)
			if victimActor then safe(function() victimActor:DisableAbilities("AzureGrabbing", false) end) end
			safe(function() rig:SetAttribute("MoveAnimationOverwrite", nil) end)
			actor.State.GrabbingFlag = nil
			actor.State.ThrowRequest = nil
			actor.State.AzureGrabCleanup = nil
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {}
			safe(function() actor:PCallLocal("SetGrabAbilityLocks", false) end)
			safe(function() actor:PCallLocal("SetGrabStaminaRegenReduction", false) end)
			safe(function() actor:PCallLocal("SetGrabSprintDisabled", false) end)
			safe(function() Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT", Vector3.new(0, 0, -1)) end)
			safe(function() actor:PCallAllClients("OnHomingStopped") end)
			safe(function() actor:PCallLocal("OnHomingStopped") end)
			safe(function() actor:PCallAllClients("OnThrowEnded", victim) end)
			safe(function() actor:PCallLocal("ResetGrabVisuals") end)
			if ragdolled and phase ~= "impact" and alive(victim) then
				safe(function() Ragdolls.DisableRagdoll(victim) end)
			end
		end
		actor.State.GrabbingFlag = true
		actor.State.ThrowRequest = nil
		actor.State.AzureGrabCleanup = cleanup

		for _, model in {rig, victim} do
			table.insert(connections, model.Destroying:Connect(cleanup))
			table.insert(connections, model.AncestryChanged:Connect(function()
				if not model:IsDescendantOf(workspace) then cleanup() end
			end))
			local hum = model:FindFirstChildOfClass("Humanoid")
			table.insert(connections, hum.Died:Connect(cleanup))
		end

		local function load(name, model)
			assert(valid(), "Grab cancelled before loading animation")
			local track = AnimationSupport.Load(Util, model, actor.Config.Animations[name], false, name)
			track.Looped = name:match("Idle$") ~= nil or name:match("Walk$") ~= nil
				or name:match("Run$") ~= nil or name == "GrabPullingLoop" or name == "GrabVictimHooked"
			track.Priority = Enum.AnimationPriority.Action
			tracks[name] = track
			return track
		end
		local function waitTrack(track, maxTime, update, marker)
			local began, stopped, reached = os.clock(), false, false
			local stoppedConnection = track.Stopped:Connect(function() stopped = true end)
			table.insert(connections, stoppedConnection)
			local markerConnection
			if marker then
				markerConnection = track:GetMarkerReachedSignal(marker):Connect(function() reached = true end)
				table.insert(connections, markerConnection)
			end
			track:Play(0.025)
			while valid() do
				local elapsed = os.clock() - began
				if update then update(elapsed) end

				local deadline = track.Length > 0 and math.min(track.Length + 0.25, maxTime) or maxTime
				if reached or stopped or elapsed >= deadline then break end
				task.wait()
			end
			stoppedConnection:Disconnect()
			if markerConnection then markerConnection:Disconnect() end
			return valid()
		end
		local function applyImpact(result, velocity, releasedAt)
			if not valid() then return end
			local position, normal = result.Position, result.Normal


			local hitboxFolder = workspace:FindFirstChild("Hitboxes")
			if hitboxFolder then
				local display = Instance.new("Part")
				display.Name = tostring(actor.Player) .. "Hitbox"
				display.Shape = Enum.PartType.Ball
				display.Size = Vector3.new(1, 1, 1) * grab.BlastRadius * 2
				display.CFrame = CFrame.new(position)
				display.Color = Color3.new(0.5, 1, 0.5)
				display.Transparency = 1
				display.Anchored = true
				display.CanCollide = false
				display.CanTouch = false
				display.CanQuery = false
				display.CastShadow = false
				display.Parent = hitboxFolder
				Debris:AddItem(display, 0.36)
			end
			phase = "impact"
			local close = (position - root.Position).Magnitude <= (grab.CloseThrowDistance or 20)
			if close then
				local helpless = Statuses:ApplyStatus(rig, "Helpless", {
					Level = 1, Duration = grab.CloseThrowHelpless or 4
				})

				if helpless then helpless.TimeRequired = grab.CloseThrowHelpless or 4 end
				local slowness = Statuses:ApplyStatus(rig, "Slowness", {Level = 2, Duration = 2})
				if slowness then slowness.TimeRequired = 2 end
			end
			victim:SetAttribute("AzureGrabbed", nil)

			victim:SetAttribute("AzureThrowLandedUntil", os.clock() + (grab.PlantTriggerDuration or 1.5))
			local bounce = (velocity - 2 * velocity:Dot(normal) * normal) / 4
			victim:PivotTo(CFrame.new(position + normal * 2))
			Ragdolls.AddProfile(victim, {Velocity = bounce})
			Ragdolls.EnableRagdoll(victim, grab.RagdollDuration)
			victimRoot.AssemblyLinearVelocity = bounce
			__playSound(actor, "GrabImpact", {RollOffMaxDistance = 300, Position = position})
			actor:PCallAllClients("OnGroundExplode", position, result.Instance)
			local effect = actor.Config.Instances.SlamVFX:Clone()
			effect.Parent = workspace.Terrain
			effect.CFrame = CFrame.new(position, position + normal) * CFrame.Angles(math.pi / 2, 0, 0)
			Debris:AddItem(effect, 4)
			Util:EmitParticles(effect)

			local healthBefore = victimHumanoid.Health + (victimHumanoid:GetAttribute("Overheal") or 0)
			Util:ApplyDamage(victim, grab.Damage, nil, actor.Rig)
			local healthAfter = victimHumanoid.Health + (victimHumanoid:GetAttribute("Overheal") or 0)
			if healthBefore > healthAfter then
				__pcallMethod("sv_AddOblationProgress", actor, (healthBefore - healthAfter) * actor.Config.Oblation.BuildPerDamage)
			end
			Actors:IncrementActorStats(actor.Player, {Action = "Threw Survivor", RewardType = "EasyKillerAction"})
			local nearby = workspace.Players.Survivors:GetChildren()
			if workspace:GetAttribute("FriendlyFire") then
				for _, other in workspace.Players.Killers:GetChildren() do table.insert(nearby, other) end
			end
			for _, other in nearby do
				if other == victim or other == rig or not alive(other) then continue end
				local delta = other.PrimaryPart.Position - position
				if delta.Magnitude > grab.BlastRadius then continue end
				local horizontal = Vector3.new(delta.X, 0, delta.Z)
				local direction = horizontal.Magnitude > 0.001 and horizontal.Unit or Vector3.zero
				local knockback = (direction + Vector3.new(0, 0.6, 0)) * grab.KnockbackPower
				other.PrimaryPart.AssemblyLinearVelocity = knockback
				Ragdolls.AddProfile(other, {Velocity = knockback})
				Ragdolls.EnableRagdoll(other, grab.RagdollDuration)
				Actors:IncrementActorStats(actor.Player, {
					Action = tostring(other.Parent) == "Killers" and "Threw Survivor into Killer" or "Threw Survivor into Survivor",
					RewardType = "EasyKillerAction"
				})
			end
		end
		local ok, err = xpcall(function()
			__pcallMethod("sv_OnMeleeHit", actor, victim)
			if not valid() then return end
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {Slash = true, Sow = true, Blossom = true, Unravel = true}
			actor:PCallLocal("SetGrabAbilityLocks", true, true)
			actor:PCallLocal("SetGrabStaminaRegenReduction", true)
			actor:PCallLocal("SetGrabSprintDisabled", true)
			victimSpeed = speedLock(victim, "AzureGrab")
			Util:GiveStackableAttribute(victim, "Airborne", "AzureGrab")
			victim:SetAttribute("AzureGrabbed", true)
			victim:SetAttribute("IgnoreNoclip", true)
			victimHumanoid.PlatformStand = true
			if victimActor then victimActor:DisableAbilities("AzureGrabbing", true) end
			for _, part in victim:GetDescendants() do
				if part:IsA("BasePart") then
					physics[part] = {Massless = part.Massless, CanCollide = part.CanCollide}
					part.Massless = true
					part.CanCollide = false
				end
			end
			if not victimRoot.Anchored then victimRoot:SetNetworkOwner(nil) end
			attachment = own(Instance.new("Attachment", root))
			local victimAttachment = own(Instance.new("Attachment", victimRoot))
			local align = own(Instance.new("AlignPosition", victimRoot))
			align.Attachment0, align.Attachment1 = victimAttachment, attachment
			align.Responsiveness, align.RigidityEnabled = 200, true
			local orientation = own(Instance.new("AlignOrientation", victimRoot))
			orientation.Attachment0, orientation.Attachment1 = victimAttachment, attachment
			orientation.Responsiveness, orientation.RigidityEnabled = 200, true
			local initial = victimRoot.Position
			local reelDirection = root.CFrame.LookVector
			local victimRotation = victimRoot.CFrame.Rotation
			local offset = CFrame.new(0, 0, -3)
			attachment.CFrame = root.CFrame:ToObjectSpace(CFrame.new(initial))
			local function pull(elapsed)
				local targetPosition = root.Position + reelDirection * 3
				local alpha = TweenService:GetValue(math.clamp(elapsed / grab.PullTime, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
				local position = initial:Lerp(targetPosition, alpha)
				attachment.CFrame = root.CFrame:ToObjectSpace(CFrame.new(position) * victimRotation)
			end
			__playSound(actor, "Grabbed", {Parent = victimRoot})
			Sounds:Play(actor.Config.Sounds.Grab, {Parent = root, Volume = 0.35})
			actor:PlayVoiceline("GrabHit", {Priority = 2})
			load("GrabVictimHooked", victim):Play(0.025)
			load("GrabPullingLoop", rig):Play(0.025)
			local pullStart = os.clock()
			while valid() and os.clock() - pullStart < grab.PullTime do
				pull(os.clock() - pullStart)
				task.wait()
			end
			if not valid() then return end
			attachment.CFrame = offset
			tracks.GrabVictimHooked:Stop(0.05)
			tracks.GrabPullingLoop:Stop(0.05)
			phase = "success"
			actor:PCallLocal("SetGrabSprintDisabled", true)
			frozen = true
			freeze = speedLock(rig, "AzureGrabSuccess")
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.Anchored = true
			humanoid.AutoRotate = false
			Util:GiveInvincible(rig, invincibleKey)
			local success = load("GrabShootSuccess", rig)
			load("GrabVictimSuccess", victim):Play(0.025)
			if not waitTrack(success, grab.SuccessAnimationTimeout or 8) then return end
			tracks.GrabShootSuccess:Stop(0.05)
			tracks.GrabVictimSuccess:Stop(0.05)
			unfreeze()
			invincibleUntil = os.clock() + 0.5
			task.delay(0.5, function() safe(function() Util:RemoveInvincible(rig, invincibleKey) end) end)
			phase = "hold"
			actor.DisabledAbilities = {Sow = true, Blossom = true, Unravel = true}
			actor:PCallLocal("SetGrabAbilityLocks", true, false)
			actor:PCallLocal("SetGrabSprintDisabled", false)
			actor:SetCooldownOf("Slash", 0)
			actor:SetCooldownOf("Grab", 0)
			rig:SetAttribute("MoveAnimationOverwrite", "Grab")
			for _, name in {"GrabIdle", "GrabWalk", "GrabRun"} do load(name, rig) end
			for _, name in {"GrabVictimIdle", "GrabVictimWalk", "GrabVictimRun"} do load(name, victim) end
			Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT")
			actor:PCallAllClients("OnHomingStart")
			actor:PCallLocal("OnHomingStart")
			actor.State.ThrowRequest = false
			local holdStart, movement = os.clock(), nil
			while valid() and actor.State.ThrowRequest == false and os.clock() - holdStart < grab.HoldMaxDuration do
				local speed = root.AssemblyLinearVelocity.Magnitude
				local nextMovement = speed > 12 and "Run" or speed > 1 and "Walk" or "Idle"
				if nextMovement ~= movement then
					if movement then
						tracks["Grab" .. movement]:Stop(0.1)
						tracks["GrabVictim" .. movement]:Stop(0.1)
					end
					tracks["Grab" .. nextMovement]:Play(0.1)
					tracks["GrabVictim" .. nextMovement]:Play(0.1)
					movement = nextMovement
				end
				task.wait()
			end
			local cancelled = actor.State.ThrowRequest == "Cancel"
			actor.State.ThrowRequest = nil
			actor:PCallAllClients("OnHomingStopped")
			actor:PCallLocal("OnHomingStopped")
			if not valid() then return end
			if cancelled then

				phase = "cancelled"
				detach()
				victimRoot.AssemblyLinearVelocity = Vector3.zero
				victimRoot.AssemblyAngularVelocity = Vector3.zero
				actor:SetCooldownOf("Grab", grab.CooldownCancel or grab.CooldownMiss)
				cleanup()
				local helpless = Statuses:ApplyStatus(rig, "Helpless", {Level = 1, Duration = 2})
				if helpless then helpless.TimeRequired = 2 end
				return
			end
			phase = "release"
			actor.AbilitiesDisabled = true
			local throwTrack = load("GrabThrow", rig)
			local victimThrow = load("GrabVictimThrow", victim)
			for _, name in {"GrabIdle", "GrabWalk", "GrabRun", "GrabVictimIdle", "GrabVictimWalk", "GrabVictimRun"} do
				tracks[name]:Stop(0.05)
			end
			throwTrack:Play(0.025)
			if not waitTrack(victimThrow, grab.ThrowAnimationTimeout or 8, nil, "Throw") then return end

			if not valid() then return end
			local direction = actor.State.MousePosition
			if typeof(direction) ~= "Vector3" or direction.Magnitude < 0.001
				or direction.Magnitude ~= direction.Magnitude or direction.Magnitude == math.huge then
				direction = root.CFrame.LookVector
			end
			direction = direction.Unit
			Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT", direction)
			detach()
			phase = "flight"
			actor:PCallLocal("SetGrabStaminaRegenReduction", false)
			rig:SetAttribute("MoveAnimationOverwrite", nil)
			actor:PCallLocal("SetGrabAbilityLocks", false)
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {}
			actor:SetCooldownOf("Grab", grab.CooldownSuccess)
			local releasedAt = os.clock()
			local helpless = Statuses:ApplyStatus(rig, "Helpless", {Level = 1, Duration = grab.ThrowHelpless or 2})
			if helpless then helpless.TimeRequired = grab.ThrowHelpless or 2 end
			Ragdolls.EnableRagdoll(victim)
			ragdolled = true
			victimRoot:SetNetworkOwner(nil)
			local velocity = direction * grab.ThrowVelocity
			victimRoot.AssemblyLinearVelocity = velocity
			Sounds:Play(actor.Config.Sounds.GrabThrow, {Parent = root, Volume = 0.35})
			__playSound(actor, "GrabThrown", {Parent = victimRoot})
			actor:PlayVoiceline("GrabThrow", {Priority = 2})
			local trail = actor.Config.Instances.ThrowTrailVFX:Clone()
			for _, child in trail:GetChildren() do
				child.Parent = victim:FindFirstChild("Torso") or victimRoot
				own(child)
			end
			trail:Destroy()
			actor:PCallAllClients("OnThrown", victim)
			local params = RaycastParams.new()
			params.FilterDescendantsInstances = {workspace.Players}
			params.CollisionGroup = workspace:GetAttribute("FriendlyFire") and "Default" or "Survivors"
			params.RespectCanCollide = true
			local previousPosition = victimRoot.Position
			while valid() and os.clock() - releasedAt < 3 do
				local dt = task.wait()
				if not valid() then return end
				velocity -= Vector3.new(0, workspace.Gravity * grab.GravityCoefficient * dt, 0)
				local displacement = victimRoot.Position - previousPosition
				local result = displacement.Magnitude > 0.001 and workspace:Raycast(previousPosition, displacement, params)
				result = result or workspace:Raycast(victimRoot.Position, velocity * dt * 2, params)
				if not result and os.clock() - releasedAt > 0.2 then
					result = workspace:Raycast(victimRoot.Position, Vector3.new(0, -3.4, 0), params)
				end
				if result then applyImpact(result, velocity, releasedAt); return end
				previousPosition = victimRoot.Position
				victimRoot.AssemblyLinearVelocity = velocity
			end
			if valid() then
				phase = "impact"
				Ragdolls.EnableRagdoll(victim, grab.RagdollDuration)
			end
		end, debug.traceback)
		if phase == "pull" or phase == "success" or phase == "hold" or phase == "release" then
			safe(function() actor:SetCooldownOf("Grab", grab.CooldownMiss) end)
		end

		for _, object in objects do safe(function() object:Destroy() end) end
		cleanup()
		if not ok then warn("[Azure Enstrangle] " .. tostring(err)) end
	end;

	function u77.sv_MissGrab(p255, p256)

		p256:PCallLocal("SetGrabSprintDisabled", false);
		p256:PCallLocal("SetGrabStaminaRegenReduction", false);
		p256:PCallLocal("SetGrabAbilityLocks", false);
		p256.State.GrabWindingUp = false;
		p256.State.GrabReadyToFire = false;
		p256:SetCooldownOf("Grab", p256.Config.Grab.CooldownMiss);
		Util:CreateSpeedMultiplier(p256.Rig, p256.Config.Grab.MissSlowness, "AzureGrabMissed", p256.Config.Grab.MissSlownessDuration);
		p256.AbilitiesDisabled = false;
		p256.DisabledAbilities = {};
	end;

	function u77.sv_UpdateFlowers(p257, p258, p259, p260)
		p258:PCallAllClients("UpdateFlowers", p259, p260);
	end;
else
	local function getRandomRotationCF(p261)
		local Angles = CFrame.Angles;
		local v262 = Random.new():NextNumber(-p261, p261);
		local v263 = math.rad(v262);
		local v264 = Random.new():NextNumber(-p261, p261);
		local v265 = math.rad(v264);
		local v266 = Random.new():NextNumber(-p261, p261);

		return Angles(v263, v265, (math.rad(v266)));
	end;

	local function getRandomScaleVector(p267)
		local v268 = p267 or 0.25;
		local v269 = Random.new():NextNumber(1 - v268, v268 + 1);
		local v270 = Random.new():NextNumber(1 - v268, v268 + 1);
		local v271 = Random.new();

		return Vector3.new(v269, v270, v271:NextNumber(1 - v268, v268 + 1));
	end;

	local function getAbilityIcon(p272)

		local v273 = u4 and u4:FindFirstChild("PlayerGui");

		if v273 then
			v273 = v273:FindFirstChild("MainUI");
		end;

		if v273 then
			v273 = v273:FindFirstChild("AbilityContainer");
		end;

		if v273 then
			v273 = v273:FindFirstChild(p272);
		end;

		return v273;
	end;

	local function setAbilityCount(p274, p275, p276, p277)

		local v278 = u4 and u4:FindFirstChild("PlayerGui");

		if v278 then
			v278 = v278:FindFirstChild("MainUI");
		end;

		if v278 then
			v278 = v278:FindFirstChild("AbilityContainer");
		end;

		if v278 then
			v278 = v278:FindFirstChild(p275);
		end;

		if v278 then
			v278 = v278:FindFirstChild("Charges");
		end;

		if not v278 then
			return;
		end;

		p274.Cache.AbilityCountTextColors = p274.Cache.AbilityCountTextColors or {};

		if not p274.Cache.AbilityCountTextColors[p275] then
			p274.Cache.AbilityCountTextColors[p275] = v278.TextColor3;
		end;

		local v279 = math.min(p276, p277);
		v278.Text = v279 <= 0 and "" or tostring(v279);
		local v280;

		if p277 <= v279 then
			v280 = Color3.fromRGB(255, 70, 70);
		else
			v280 = p274.Cache.AbilityCountTextColors[p275];
		end;

		v278.TextColor3 = v280;
	end;

	local function setAbilityIconVisible(p281, p282, p283)

		local v284 = u4 and u4:FindFirstChild("PlayerGui");

		if v284 then
			v284 = v284:FindFirstChild("MainUI");
		end;

		if v284 then
			v284 = v284:FindFirstChild("AbilityContainer");
		end;

		if v284 then
			v284 = v284:FindFirstChild(p282);
		end;

		if not v284 then
			return;
		end;

		p281.Cache.HiddenAbilityIconSizes = p281.Cache.HiddenAbilityIconSizes or {};
		local HiddenAbilityIconSizes = p281.Cache.HiddenAbilityIconSizes;

		if p283 then
			if HiddenAbilityIconSizes[p282] then
				v284.Size = HiddenAbilityIconSizes[p282];
				HiddenAbilityIconSizes[p282] = nil;
			end;

			v284.Visible = true;

			return;
		end;

		if not HiddenAbilityIconSizes[p282] then
			HiddenAbilityIconSizes[p282] = v284.Size;
		end;

		v284.Visible = false;
		v284.Size = UDim2.fromScale(0, 0);
	end;

	local function updateConstructCounters(p285)

		local v286 = p285.State.ConstructCounts or {};
		setAbilityCount(p285, "Sow", v286.GroundBulb or 0, (getConstructLimit(p285, "GroundBulb")));
		setAbilityCount(p285, "Blossom", v286.Vine or 0, (getConstructLimit(p285, "Vine")));
	end;

	local function getGolemLifetimeBarData(p287)
		local Golems = p287.State.Golems;

		if not Golems then
			return nil;
		end;

		local v288 = p287.State.ControllingGolem or p287.State.SelectedGolem;

		if v288 then
			v288 = Golems[v288];
		end;

		return v288;
	end;

	local function updateGolemLifetimeBar(p289)
		local Unravel = p289.Behavior.Abilities.Unravel;
		local Golems = p289.State.Golems;
		local v290;

		if Golems then
			v290 = p289.State.ControllingGolem or p289.State.SelectedGolem;

			if v290 then
				v290 = Golems[v290];
			end;
		else
			v290 = nil;
		end;

		if not (v290 and (v290.Lifetime and v290.RemainingLifetime)) then
			Unravel.ChargeDuration = nil;
			Unravel.CurrentRecharge = nil;
			Unravel.RechargeInverted = nil;
			Unravel.RechargePaused = nil;

			return;
		end;

		local v291 = math.clamp(v290.RemainingLifetime, 0, v290.Lifetime);

		if p289.State.ControllingGolem and v290.LifetimeStartedAt then
			local v292 = v291 - (os.clock() - v290.LifetimeStartedAt);
			v291 = math.max(v292, 0);
		end;

		Unravel.ChargeDuration = v290.Lifetime;
		Unravel.CurrentRecharge = math.clamp(v290.Lifetime - v291, 0, v290.Lifetime);
		Unravel.RechargeInverted = true;
		Unravel.RechargePaused = not (p289.State.ControllingGolem and v290.LifetimeStartedAt);
	end;

	function u77.lcl_DenyBuild(p293, p294, p295, message)

		Util:CreateWarning("AzureBuildNo", message or "Move further away from your other plants.");
		__playSound(p294, "BuildDenied", {
			Parent = workspace
		});
	end;

	function u77.lcl_SetGolemSpawnAbilityLocks(p296, p297, u298)

		task.defer(function()

			for _, v in ipairs({ "Slash", "Sow", "Blossom", "Unravel" }) do
				Util:ToggleLockForAbilityIcon(v, "GolemSpawn", u298);
			end;
		end);
	end;

	function u77.lcl_ResetGrabVisuals(_, actor)
		if actor.State then
			actor.State.GrabAimingSequence = nil
			actor.State.GrabAimingBeam = nil
			actor.State.TrackingMousePosition = nil
			actor.State.GrabbedRoot = nil
		end
		actor.LookFlag = nil
		if actor.Cache then
			actor.Cache.AzureFacingToken = nil
			actor.Cache.AzureAimRenderToken = nil
			actor.Cache.AzureHoldRenderToken = nil
		end
		RunService:UnbindFromRenderStep("AzureCameraUpdate")
		RunService:UnbindFromRenderStep("AzureCameraUpdateHoming")
		RunService:UnbindFromRenderStep("MouseTracking")
		local rig = actor.Rig
		local hum = rig and rig:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		rig:SetAttribute("AzureGrabFacing", nil)
		rig:SetAttribute("DirectionalMovementDisabled", nil)
		rig:SetAttribute("MoveAnimationOverwrite", nil)
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			local ids = {}
			for name, id in actor.Config.Animations do
				if name:match("^Grab") and typeof(id) == "string" then ids[id] = true end
			end
			for _, track in animator:GetPlayingAnimationTracks() do
				if track.Animation and ids[track.Animation.AnimationId] then track:Stop(0) end
			end
		end
		if actor.Destroyed or hum.Health <= 0 or not rig:IsDescendantOf(workspace) then return end
		local shiftLock = require(ReplicatedStorage.Systems.Player.Game.SmoothShiftLock)
		hum.AutoRotate = not shiftLock:IsEnabled()
		actor.Moving = nil
		if actor.AnimationType == false or rig:GetAttribute("Ragdolling") then return end
		local prefix = actor.AnimationType or (hum.Health - (hum:GetAttribute("FakeDamage") or 0) <= hum.MaxHealth / 2 and "Injured" or "")
		local root = rig.PrimaryPart
		local moving = root and Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude > 0.5
		local name = moving and (Sprinting.IsSprinting and "Run" or "Walk") or "Idle"
		local track = actor.Animations and actor.Animations[prefix .. name]
		if track and not track.IsPlaying then track:Play(0.1) end
	end;

	function u77.lcl_SetGrabSprintDisabled(_, actor, disabled)
		actor.Cache = actor.Cache or {}
		if disabled then
			actor.Cache.AzureGrabResumeSprint = actor.Cache.AzureGrabResumeSprint or Sprinting.IsSprinting
		end
		Network:FireConnection("DisableSprinting", "AzureGrab", disabled)
		if disabled then

			if Sprinting.__speedMultiplier then
				TweenService:Create(Sprinting.__speedMultiplier, TweenInfo.new(0), {Value = 1}):Play()
			end
			if Sprinting.__FOVMultiplier then
				TweenService:Create(Sprinting.__FOVMultiplier, TweenInfo.new(0.1), {Value = 1}):Play()
			end
		end
		if not disabled then
			local resumeMobile = actor.Cache.AzureGrabResumeSprint
			actor.Cache.AzureGrabResumeSprint = nil
			if Sprinting.CanSprint and Sprinting.BindsEnabled then
				if Device:GetPlayerDevice() == "Mobile" then
					if resumeMobile and not Sprinting.IsSprinting and Sprinting.__sprintHandler then
						Sprinting.__sprintHandler("Sprinting", Enum.UserInputState.Begin)
					end
				else
					Sprinting:SyncHeldKey()
				end
			end
		end
	end;

	function u77.lcl_SetGrabAbilityLocks(p299, p300, u301, lockSlash)

		task.defer(function()

			for _, v in ipairs({ "Sow", "Blossom", "Unravel" }) do
				Util:ToggleLockForAbilityIcon(v, "AzureGrab", u301);
			end;
			Util:ToggleLockForAbilityIcon("Slash", "AzureGrab", u301 and lockSlash == true);
		end);
	end;

	function u77.lcl_SetGrabStaminaRegenReduction(p302, p303, p304)

		if p304 then
			if p303.Cache.AzureGrabStaminaGain == nil then
				p303.Cache.AzureGrabStaminaGain = Sprinting.StaminaGain or 20;
			end;

			Sprinting.StaminaGain = p303.Cache.AzureGrabStaminaGain * 0.25;
		elseif p303.Cache.AzureGrabStaminaGain ~= nil then
			Sprinting.StaminaGain = p303.Cache.AzureGrabStaminaGain;
			p303.Cache.AzureGrabStaminaGain = nil;
		end;

		if not p304 then
			p303.Cache.AzureGrabConnected = nil;
		end;
	end;

	function u77.lcl_RegisterSeeker(p305, p306, p307)

		p306.State.ActiveSeekers = p306.State.ActiveSeekers or {};
		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = true;
		Part.CanTouch = true;
		Part.Transparency = u3 and 0.9 or 1;
		Part.Size = Vector3.new(8, 8, 8);
		Part.Anchored = true;
		Part.Name = "SeekerHoverHitbox";
		Part.Parent = workspace.Map.Ingame;
		Part.Shape = Enum.PartType.Ball;
		Part.CFrame = p307.CFrame;
		Part:SetAttribute("UUID", p307.UUID);
		p306.State.ActiveSeekers[p307.UUID] = {
			Selectable = false,
			HoverHitbox = Part
		};
	end;

	function u77.lcl_UnregisterSeeker(p308, p309, p310)
		p309.State.ActiveSeekers = p309.State.ActiveSeekers or {};
		local v311 = p309.State.ActiveSeekers[p310.UUID];

		if v311 then
			v311.HoverHitbox:Destroy();
			table.clear(v311);
			p309.State.ActiveSeekers[p310.UUID] = nil;
		end;
	end;

	function u77.lcl_CreateGolemStatueHighlight(p312, p313, p314)
		local Highlight = Instance.new("Highlight");
		Highlight.FillTransparency = 0.9;
		Highlight.OutlineTransparency = 0.7;
		Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
		Highlight.FillColor = Color3.new(0.341176, 0.12549, 0.384314);
		Highlight.Parent = p314;

		return Highlight;
	end;

	function u77.lcl_ToggleStatueHighlight(p315, p316, p317, p318)
		p317.FillTransparency = p318 and 0.1 or 0.9;
		p317.OutlineTransparency = p318 and 0.1 or 0.7;
		local v319;

		if p318 then
			v319 = Color3.new(0.701961, 0, 1);
		else
			v319 = Color3.new(0.341176, 0.12549, 0.384314);
		end;

		p317.FillColor = v319;
	end;

	function u77.lcl_CreateGolem(p320, p321, p322)

		if not p321.State.Golems then
			return;
		end;

		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = true;
		Part.CanTouch = true;
		Part.Transparency = u3 and 0.9 or 1;
		Part.Size = Vector3.new(8, 8, 8);
		Part.Anchored = true;
		Part.Name = "GolemHoverHitbox";
		Part.Parent = workspace.Map.Ingame;
		Part.Shape = Enum.PartType.Ball;
		Part.CFrame = p322.CFrame;
		Part:SetAttribute("UUID", p322.UUID);
		p321.State.Golems[p322.UUID] = {
			Selectable = false,
			HoverHitbox = Part,
			Lifetime = p322.Lifetime,
			RemainingLifetime = p322.RemainingLifetime or p322.Lifetime
		};
		updateGolemLifetimeBar(p321);
		AnimationSupport.Track(p321, "GolemSpawn"):Play();
		Util:ApplyCameraShake(0.25, 4.8);
		p321.Behavior:EnableStomping(p321);
		local MassInfectionShockwaveVignette = p321.Config.Instances.MassInfectionShockwaveVignette;
		local u323;

		if MassInfectionShockwaveVignette then
			u323 = MassInfectionShockwaveVignette:Clone();
		else
			u323 = MassInfectionShockwaveVignette;
		end;

		u323.Name = "AZURELONGSHINE";
		u323.Parent = p321.Player.PlayerGui;
		local u324 = u323:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u324.ImageTransparency = 1;
			TweenService:Create(u324, TweenInfo.new(4.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(4.8, function()

				TweenService:Create(u324, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(5.8, function()

				u323:Destroy();
			end);
		end;
	end;

	function u77.lcl_UpdateGolemLifetime(p325, p326, p327, p328)

		local v329 = p326.State.Golems and p326.State.Golems[p327];

		if not v329 then
			return;
		end;

		v329.RemainingLifetime = p328;

		if p327 == p326.State.ControllingGolem then
			v329.LifetimeStartedAt = os.clock();
		else
			v329.LifetimeStartedAt = nil;
		end;

		updateGolemLifetimeBar(p326);
	end;

	function u77.lcl_DestroyGolem(p330, p331, p332)

		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p331, false);
		local v333 = p331.State.Golems[p332];

		if not v333 then
			return;
		end;

		if v333.HoverHitbox then
			v333.HoverHitbox:Destroy();
		end;

		if v333.Highlight then
			v333.Highlight:Destroy();
			v333.Highlight = nil;
		end;

		p331.State.Golems[p332] = nil;
		table.clear(v333);

		if not next(p331.State.Golems) then
			p331.Behavior.Abilities.Unravel.ChargeDuration = nil;
			p331.Behavior.Abilities.Unravel.CurrentRecharge = nil;
			p331.Behavior.Abilities.Unravel.RechargeInverted = nil;
			p331.Behavior.Abilities.Unravel.RechargePaused = nil;
		end;

		local MassInfectionShockwaveVignette = p331.Config.Instances.MassInfectionShockwaveVignette;
		local u334;

		if MassInfectionShockwaveVignette then
			u334 = MassInfectionShockwaveVignette:Clone();
		else
			u334 = MassInfectionShockwaveVignette;
		end;

		u334.Name = "AZUREQUICKSHINE";
		u334.Parent = p331.Player.PlayerGui;
		local u335 = u334:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u335.ImageTransparency = 1;
			TweenService:Create(u335, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u335, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u334:Destroy();
			end);
		end;
	end;

	function u77.lcl_ControlGolem(p336, u337, p338, p339, p340, p341, p342)

		local v343 = u337.State.Golems[p338];

		if not v343 then
			return;
		end;

		v343.RemainingLifetime = p340 or v343.RemainingLifetime;
		local v344;

		if p341 == false then
			v344 = nil;
		else
			v344 = os.clock();
		end;

		v343.LifetimeStartedAt = v344;
		v343.Statue = nil;

		if v343.Highlight then
			v343.Highlight:Destroy();
			v343.Highlight = nil;
		end;

		if p339 then
			Util:ToggleLockForAbilityIcon("Unravel", "PowerGolem", true);
		else
			u337.Behavior.Abilities.Unravel.Name = "Burrowing";
			u337.Behavior.Abilities.Unravel.Icon = "rbxassetid://118807424032527";
		end;

		u337.Behavior.Abilities.Slash.Name = "Pummeling";
		u337.Behavior.Abilities.Slash.Icon = "rbxassetid://140315649585204";
		u337.Behavior.Abilities.Sow.Name = "Blooming";
		u337.Behavior.Abilities.Sow.Icon = "rbxassetid://137117538410289";
		u337.Behavior.Abilities.Blossom.Name = "Unearthing";
		u337.Behavior.Abilities.Blossom.Icon = "rbxassetid://93057344813136";
		setAbilityIconVisible(u337, "Grab", false);
		Util:ToggleLockForAbilityIcon("Grab", "Golem", true);
		u337.Cache.CachedStaminaData = {
			Stamina = Sprinting.Stamina,
			MaxStamina = Sprinting.MaxStamina
		};
		u337.Cache.LastStamina = Sprinting.Stamina;
		local Stamina = u337.Config.Golem.Stamina;
		local v345 = v343.LastExited or 0;
		local v346 = (v343.LastStamina or 40) + (os.clock() - v345) * u337.Config.Golem.StaminaGainIdle;
		local v347 = math.clamp(v346, 0, Stamina);
		Sprinting.MaxStamina = Stamina;
		Sprinting.Stamina = v347;

		if p342 == nil then
			TweenService:Create(Util:CreateCameraOffset(u337.Rig, Vector3.new(0, 0, 0), "Golem"), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 4, 0)
			}):Play();
		else
			local u348 = p342.Position + Vector3.new(0, 1.5, 0);
			local u349 = Util:CreateCameraOffset(u337.Rig, Vector3.new(0, 0, 0), "Golem");
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play();
			local u350 = nil;
			u350 = RunService.RenderStepped:Connect(function(p351)

				local Value = NumberValue.Value;
				u349.Value = (u337.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(u348):Lerp(Vector3.new(0, 4, 0), NumberValue.Value);

				if Value >= 1 then
					u350:Disconnect();
				end;
			end);
		end;

		local MassInfectionShockwaveVignette = u337.Config.Instances.MassInfectionShockwaveVignette;
		local u352;

		if MassInfectionShockwaveVignette then
			u352 = MassInfectionShockwaveVignette:Clone();
		else
			u352 = MassInfectionShockwaveVignette;
		end;

		u352.Name = "AZUREQUICKSHINE";
		u352.Parent = u337.Player.PlayerGui;
		local u353 = u352:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u353.ImageTransparency = 1;
			TweenService:Create(u353, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u353, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u352:Destroy();
			end);
		end;

		u337.State.ControllingGolem = p338;
		u337.AnimationType = "Golem";
		updateGolemLifetimeBar(u337);
	end;

	function u77.lcl_ReleaseGolem(p354, u355, p356, p357, p358, p359, p360)

		local v361 = u355.State.Golems[p356];

		if not v361 then
			return;
		end;

		v361.HoverHitbox.CFrame = p358;
		v361.Statue = p357;
		v361.Highlight = __pcallMethod("lcl_CreateGolemStatueHighlight", u355, p357);
		v361.RemainingLifetime = p359 or v361.RemainingLifetime;
		v361.LifetimeStartedAt = nil;
		v361.LastExited = os.clock();
		v361.LastStamina = Sprinting.Stamina;
		u355.Behavior.Abilities.Unravel.Name = "Inflorescence";
		u355.Behavior.Abilities.Unravel.Icon = "rbxassetid://109425766636886";
		u355.Behavior.Abilities.Slash.Name = "Perforating";
		u355.Behavior.Abilities.Slash.Icon = "rbxassetid://123556520269026";
		u355.Behavior.Abilities.Sow.Name = "Seeker Bulb";
		u355.Behavior.Abilities.Sow.Icon = "rbxassetid://109787679155717";
		u355.Behavior.Abilities.Blossom.Name = "Stigmatize";
		u355.Behavior.Abilities.Blossom.Icon = "rbxassetid://117545955019424";
		local v362 = u355.Cache.CachedStaminaData or {};
		local v363 = v362.MaxStamina or u355.Config.MaxStamina;
		local v364 = math.clamp(v362.Stamina or (u355.Cache.LastStamina or v363), 0, v363);
		Sprinting.MaxStamina = v363;
		Sprinting.Stamina = v364;

		if p360 == nil then
			TweenService:Create(Util:CreateCameraOffset(u355.Rig, Vector3.new(0, 4, 0), "Golem", 0.75), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
		else
			local u365 = p360.Position + Vector3.new(0, 1.5, 0);
			local u366 = Util:CreateCameraOffset(u355.Rig, Vector3.new(0, 0, 0), "Golem");
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play();
			local u367 = nil;
			u367 = RunService.RenderStepped:Connect(function(p368)

				local Value = NumberValue.Value;
				u366.Value = (u355.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(u365 + Vector3.new(0, 4, 0)):Lerp(Vector3.new(0, 0, 0), NumberValue.Value);

				if Value >= 1 then
					u367:Disconnect();
				end;
			end);
		end;

		Util:ToggleLockForAbilityIcon("Grab", "Golem", false);
		setAbilityIconVisible(u355, "Grab", true);
		local v369 = u4 and u4:FindFirstChild("PlayerGui");

		if v369 then
			v369 = v369:FindFirstChild("MainUI");
		end;

		if v369 then
			v369 = v369:FindFirstChild("AbilityContainer");
		end;

		if v369 then
			v369 = v369:FindFirstChild("Grab");
		end;

		if v369 then
			u355.Cache.HiddenAbilityIconSizes = u355.Cache.HiddenAbilityIconSizes or {};
			local HiddenAbilityIconSizes = u355.Cache.HiddenAbilityIconSizes;

			if HiddenAbilityIconSizes.Grab then
				v369.Size = HiddenAbilityIconSizes.Grab;
				HiddenAbilityIconSizes.Grab = nil;
			end;

			v369.Visible = true;
		end;

		u355.State.ControllingGolem = nil;
		u355.AnimationType = nil;
		updateGolemLifetimeBar(u355);
		local MassInfectionShockwaveVignette = u355.Config.Instances.MassInfectionShockwaveVignette;
		local u370;

		if MassInfectionShockwaveVignette then
			u370 = MassInfectionShockwaveVignette:Clone();
		else
			u370 = MassInfectionShockwaveVignette;
		end;

		u370.Name = "AZUREQUICKSHINE";
		u370.Parent = u355.Player.PlayerGui;
		local u371 = u370:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u371.ImageTransparency = 1;
			TweenService:Create(u371, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u371, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u370:Destroy();
			end);
		end;
	end;

	function u77.lcl_OnHomingStopped(p372, p373)
		p373.LookFlag = nil;
		p373.Cache.HomingInstances = nil;
	end;

	function u77.lcl_OnHomingStart(p374, u375)

		local Attachment = Instance.new("Attachment", u375.Rig.PrimaryPart);
		local u376 = u375.Config.Instances.HomingLooker:Clone();
		u376.Attachment0 = Attachment;
		u376.CFrame = u375.Rig.PrimaryPart.CFrame;
		u376.Parent = u375.Rig.PrimaryPart;
		local u377 = Util:CreateFOVMultiplier(u375.Player, 1, "ScopeAzure");
		TweenService:Create(u377, TweenInfo.new(1.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play();
		u375.LookFlag = true;
		local facingToken = {};
		u375.Cache.AzureFacingToken = facingToken;
		u375.Rig:SetAttribute("AzureGrabFacing", true);
		u375.Rig.Humanoid.AutoRotate = false;
		u375.Rig:SetAttribute("DirectionalMovementDisabled", true);
		task.spawn(function()

			local u378 = Util:CreateCameraOffset(u375.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming");
			TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(-2.5, 1, 0)
			}):Play();
			u375.Cache.AzureHoldRenderToken = facingToken;
			RunService:BindToRenderStep("AzureCameraUpdateHoming", Enum.RenderPriority.Camera.Value + 2, function()
				if u375.Cache.AzureFacingToken ~= facingToken then return end;

				local LookVector = workspace.CurrentCamera.CFrame.LookVector;
				local v379 = Vector3.new(LookVector.X, 0, LookVector.Z);

				if v379.Magnitude < 0.001 or v379 ~= v379 then
					return;
				end;

				u376.CFrame = CFrame.new(u375.Rig.PrimaryPart.Position, u375.Rig.PrimaryPart.Position + v379);
			end);

			while u375.LookFlag and u375.Cache.AzureFacingToken == facingToken and u375.Rig:IsDescendantOf(workspace) do
				RunService.Heartbeat:Wait();
			end;

			if u375.Cache.AzureHoldRenderToken == facingToken then
				RunService:UnbindFromRenderStep("AzureCameraUpdateHoming");
				u375.Cache.AzureHoldRenderToken = nil;
			end;
			if u375.Cache.AzureFacingToken ~= facingToken then
				Attachment:Destroy(); u376:Destroy(); u378:Destroy(); u377:Destroy();
				return;
			end;
			u375.Cache.AzureFacingToken = nil;
			TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
			TweenService:Create(u377, TweenInfo.new(0.3), {
				Value = 1
			}):Play();
			task.delay(0.3, function()

				u378:Destroy();
				u377:Destroy();
			end);
			RunService:UnbindFromRenderStep("AzureCameraUpdateHoming");
			Attachment:Destroy();
			u376:Destroy();
			u375.Rig:SetAttribute("AzureGrabFacing", nil);
			local humanoid = u375.Rig:FindFirstChildOfClass("Humanoid");
			if humanoid then humanoid.AutoRotate = true end;
			u375.Rig:SetAttribute("DirectionalMovementDisabled", nil);
		end);
	end;

	function u77.lcl_InitHomingUI(p380, p381, p382)

		local v383 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

		for _, descendant in pairs(p382:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				local v384 = {
					ImageTransparency = descendant.ImageTransparency
				};
				descendant.ImageTransparency = 1;
				TweenService:Create(descendant, v383, v384):Play();
			elseif descendant:IsA("TextLabel") then
				local v385 = {
					TextTransparency = descendant.TextTransparency,
					TextStrokeTransparency = descendant.TextStrokeTransparency
				};
				descendant.TextTransparency = 1;
				descendant.TextStrokeTransparency = 1;
				TweenService:Create(descendant, v383, v385):Play();
			end;
		end;
	end;

	function u77.lcl_UpdateHomingUI(p386, p387, p388, p389)
		local v390 = math.clamp(p389, 0, 1);
		local RingFrame = p388.RingFrame;
		local LeftFill = RingFrame.LeftClip.LeftFill;
		local RightFill = RingFrame.RightClip.RightFill;
		local UIGradient = LeftFill.UIGradient;
		local UIGradient2 = RightFill.UIGradient;
		local v391 = v390 * 360;

		if v390 <= 0 then
			LeftFill.Visible = false;
			RightFill.Visible = false;

			return;
		end;

		RightFill.Visible = true;

		if v391 <= 180 then
			LeftFill.Visible = false;
			UIGradient2.Enabled = true;
			UIGradient2.Rotation = v391;

			return;
		end;

		UIGradient2.Enabled = true;
		UIGradient2.Rotation = 180;
		LeftFill.Visible = true;
		UIGradient.Enabled = true;
		UIGradient.Rotation = v391;
	end;

	function u77.lcl_DestroyHomingUI(p392, p393, p394)

		local v395 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In);

		for _, descendant in pairs(p394:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				TweenService:Create(descendant, v395, {
					ImageTransparency = 1
				}):Play();
			elseif descendant:IsA("TextLabel") then
				TweenService:Create(descendant, v395, {
					TextTransparency = 1,
					TextStrokeTransparency = 1
				}):Play();
			end;
		end;

		game.Debris:AddItem(p394, 0.6);
	end;

	function u77.lcl_StartMouseTracking(p396, p397)

		local Attachment = Instance.new("Attachment");
		local Attachment2 = Instance.new("Attachment");
		local v398 = p397.Config.Instances.TrajectoryBeam:Clone();
		local v399 = p397.Config.Instances.TrajectoryTarget:Clone();
		local Grab = resolveAzureGrabConfig(p397);
		local ThrowVelocity = Grab.ThrowVelocity;
		local v400 = workspace.Gravity * Grab.GravityCoefficient;
		local v401 = RaycastParams.new();
		v401.RespectCanCollide = true;
		v401.CollisionGroup = "Killers";
		v401.FilterType = Enum.RaycastFilterType.Exclude;
		v401.FilterDescendantsInstances = workspace.Players:GetDescendants();
		Attachment2.Parent = workspace.Terrain;
		v398.Parent = workspace.Map.Ingame;
		v399.Parent = workspace.Map.Ingame;
		v398.Attachment0 = Attachment;
		v398.Attachment1 = Attachment2;
		local v402 = {};
		local v403 = 0;

		for _, descendant in ipairs(p397.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") then
				table.insert(v402, descendant);
			end;
		end;

		local v404 = 0;

		while p397.State and p397.State.TrackingMousePosition do
			if p397.State.MousePosition then
				local v405 = p397.State.GrabbedRoot or p397.Rig.PrimaryPart;
				if not v405 or not v405.Parent then break end;
				local _, v406, v407, v408, v409 = getTrajectoryPoints(Vector3.new(0, 1, 0) * -v400, (p397.State.MousePosition or Vector3.new(0, 0, 1)).Unit * ThrowVelocity, v405.CFrame.Position, v401);
				local v410 = math.max(0, 0.75 - v404);
				v404 = v404 + math.clamp(v403 * 2, 0, v410);
				Attachment.Parent = v405;
				v398.CurveSize0 = v406;
				v398.CurveSize1 = v407;
				Attachment.CFrame = Attachment.Parent.CFrame:inverse() * v408;
				Attachment2.CFrame = Attachment2.Parent.CFrame:inverse() * v409;
				v399:PivotTo(v409);
				v403 = task.wait();
			else
				task.wait();
			end;
		end;

		spawn(function()
			for _ = 1, 16 do
				task.wait();
			end;
		end);
		Attachment:Destroy();
		Attachment2:Destroy();
		v398:Destroy();
		v399:Destroy();
	end;

	function u77.cl_UpdateFlowers(p411, u412, p413, p414)

		local function createOneFlower(p415)

			local u416 = u412.Config.Instances.InfectionFlower:Clone();
			local v417 = math.random(0, 1);
			local v418 = v417 == 0 and -1 or v417;
			local v419 = p415:FindFirstChild("Torso") or p415:FindFirstChild("UpperTorso");

			if v419 ~= nil then
				local v420 = CFrame.new((math.random() - 0.5) * v419.Size.X, (math.random() - 0.5) * v419.Size.Y, v418 * v419.Size.Z / 2) * CFrame.Angles(v418 == -1 and -1.5707963267948966 or 1.5707963267948966, 0, 0) * CFrame.Angles(0, math.random() * 2 * 3.141592653589793, 0);
				local NumberValue = Instance.new("NumberValue");
				NumberValue.Name = "SizeValue";
				NumberValue:GetPropertyChangedSignal("Value"):Connect(function()

					u416:ScaleTo((math.max(NumberValue.Value, 0.01)));
				end);
				NumberValue.Value = 0.01;
				NumberValue.Parent = u416;
				local Weld = Instance.new("Weld");
				Weld.C0 = v420;
				Weld.Part0 = v419;
				Weld.Part1 = u416.PrimaryPart;
				Weld.Parent = u416.PrimaryPart;

				for _, descendant in pairs(u416:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant ~= u416.PrimaryPart then
						local Weld2 = Instance.new("Weld");
						Weld2.C0 = u416.PrimaryPart.CFrame:ToObjectSpace(descendant.CFrame);
						Weld2.Part0 = u416.PrimaryPart;
						Weld2.Part1 = descendant;
						Weld2.Parent = descendant;
						descendant.Anchored = false;
					end;
				end;

				u416.PrimaryPart.Anchored = false;
				u416.Parent = p415;
				TweenService:Create(NumberValue, TweenInfo.new(0.5), {
					Value = 0.6
				}):Play();

				return {
					Character = p415,
					FlowerModel = u416,
					FlowerSize = NumberValue,
					FlowerWeld = Weld
				};
			end;
		end;

		local function deleteOneFlower(p421)

			local v422 = u412.State.FlowersGenerated[p421];

			if v422 == nil then
				return;
			end;

			local u423 = v422.Flowers[1];

			if u423 == nil then
				return;
			end;

			TweenService:Create(u423.FlowerSize, TweenInfo.new(1), {
				Value = 0
			}):Play();
			task.delay(1, function()

				u423.FlowerModel:Destroy();
			end);
			table.remove(v422.Flowers, 1);
			v422.Count = v422.Count - 1;
		end;

		local function deleteAllFlowers(p424)

			local v425 = u412.State.FlowersGenerated[p424];

			if v425 == nil then
				return;
			end;

			for _ = #v425.Flowers, 1, -1 do
				deleteOneFlower(p424);
			end;
		end;

		local v426 = u412.State.FlowersGenerated[p413];

		if v426 == nil then
			v426 = {
				Count = 0,
				Flowers = {}
			};
			u412.State.FlowersGenerated[p413] = v426;
		end;

		if p414 ~= v426.Count then
			if p414 < v426.Count then
				for _ = #v426.Flowers, p414 + 1, -1 do
					deleteOneFlower(p413);
				end;
			elseif v426.Count < p414 then
				for _ = 1, p414 - v426.Count do
					local v427 = createOneFlower(p413);
					table.insert(v426.Flowers, v427);
					v426.Count = v426.Count + 1;
				end;
			end;
		end;

		if v426.Count == 0 then
			u412.State.FlowersGenerated[p413] = nil;
		end;
	end;

	function u77.lcl_HighlightCharacterInReachForGrab(p428, p429, p430, p431)

		p429.State.HighlightedCharacters = p429.State.HighlightedCharacters or {};

		if p429.State.HighlightedCharacters[p430] then
			return;
		end;

		if p430:GetAttribute("Undetectable") == true then
			return;
		end;

		local Highlight = Instance.new("Highlight");
		Highlight.Name = "AzureReachHighlight";
		Highlight.FillTransparency = 1;
		Highlight.FillColor = Color3.fromRGB(255, 0, 251);
		Highlight.OutlineTransparency = 0.5;
		Highlight.OutlineColor = Color3.fromRGB(255, 0, 251);
		Highlight.DepthMode = Enum.HighlightDepthMode.Occluded;
		Highlight.Parent = p430;
		p429.State.HighlightedCharacters[p430] = Highlight;
		local v432 = TweenService:Create(Highlight, TweenInfo.new(0.2), {
			FillTransparency = 0,
			OutlineTransparency = 0
		});
		v432:Play();
		v432.Completed:Connect(function(p433)

			if p433 == Enum.PlaybackState.Completed then
				TweenService:Create(Highlight, TweenInfo.new(0.4), {
					FillColor = Color3.fromRGB(0, 0, 0)
				}):Play();
				TweenService:Create(Highlight, TweenInfo.new(0.8), {
					FillTransparency = 0.75,
					OutlineTransparency = 0.5
				}):Play();
			end;
		end);
	end;

	function u77.lcl_RemoveHighlightCharacterInReachForGrab(p434, p435, p436, p437)

		p435.State.HighlightedCharacters = p435.State.HighlightedCharacters or {};
		local u438 = p435.State.HighlightedCharacters[p436];

		if u438 == nil then
			return;
		end;

		TweenService:Create(u438, TweenInfo.new(0.4), {
			FillTransparency = 1,
			OutlineTransparency = 1
		}):Play();
		task.delay(0.4, function()

			u438:Destroy();
		end);
		p435.State.HighlightedCharacters[p436] = nil;
	end;

	function u77.lcl_StartGrabAiming(p439, u440)

		local Attachment = Instance.new("Attachment", u440.Rig.PrimaryPart);
		local u441 = u440.Config.Instances.HomingLooker:Clone();
		u441.PrimaryAxisOnly = false;
		u441.Responsiveness = 200;
		u441.Attachment0 = Attachment;
		u441.CFrame = u440.Rig.PrimaryPart.CFrame;
		u441.Parent = u440.Rig.PrimaryPart;
		u440.State.GrabAimingSequence = true;
		local facingToken = {};
		u440.Cache.AzureFacingToken = facingToken;
		u440.Rig:SetAttribute("AzureGrabFacing", true);
		local lastAimSent = -math.huge;
		u440.State.HighlightedCharacters = u440.State.HighlightedCharacters or {};
		local u442 = Util:CreateFOVMultiplier(u440.Player, 1, "AzureScopeGrab");
		TweenService:Create(u442, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play();
		u440.LookFlag = true;
		u440.Rig.Humanoid.AutoRotate = false;
		task.spawn(function()

			local u443 = Util:CreateCameraOffset(u440.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming");
			TweenService:Create(u443, TweenInfo.new(0.55, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Value = Vector3.new(2.5, 1, 0)
			}):Play();

			for _, child in pairs(workspace.Players.Survivors:GetChildren()) do
				if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
					__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child, true);
				else
					__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child, true);
				end;
			end;
			if workspace:GetAttribute("FriendlyFire") then
				for _, child in pairs(workspace.Players.Killers:GetChildren()) do
					if child == u440.Rig then continue end
					if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
						__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child, true);
					else
						__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child, true);
					end;
				end;
			end

			u440.Cache.AzureAimRenderToken = facingToken;
			RunService:BindToRenderStep("AzureCameraUpdate", Enum.RenderPriority.Camera.Value + 5, function()
				if u440.Cache.AzureFacingToken ~= facingToken then return end;

				if not (u440.Rig and u440.Rig.PrimaryPart) then
					return;
				end;

				local LookVector = workspace.CurrentCamera.CFrame.LookVector;
				if os.clock() - lastAimSent >= 0.05 then
					lastAimSent = os.clock();
					Network:FireServerConnection(`{u440.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", LookVector);
				end;
				local v444 = Vector3.new(LookVector.X, 0, LookVector.Z);

				if v444.Magnitude < 0.001 or v444 ~= v444 then
					return;
				end;



				u441.CFrame = CFrame.lookAt(u440.Rig.PrimaryPart.Position, u440.Rig.PrimaryPart.Position + v444);

				for _, child in pairs(workspace.Players.Survivors:GetChildren()) do
					if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
						__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child);
					else
						__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child);
					end;
				end;
				if workspace:GetAttribute("FriendlyFire") then
					for _, child in pairs(workspace.Players.Killers:GetChildren()) do
						if child == u440.Rig then continue end
						if (u440.Rig:GetPivot().Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
							__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child);
						else
							__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child);
						end;
					end;
				end
			end);

			while u440.State.GrabAimingSequence == true and u440.Cache.AzureFacingToken == facingToken and u440.Rig:IsDescendantOf(workspace) do
				RunService.Heartbeat:Wait();
			end;

			if u440.Cache.AzureAimRenderToken == facingToken then
				RunService:UnbindFromRenderStep("AzureCameraUpdate");
				u440.Cache.AzureAimRenderToken = nil;
			end;
			if u440.Cache.AzureFacingToken ~= facingToken then
				Attachment:Destroy(); u441:Destroy(); u443:Destroy(); u442:Destroy();
				return;
			end;
			u440.Cache.AzureFacingToken = nil;
			for i, _ in pairs(u440.State.HighlightedCharacters) do
				__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, i);
			end;

			TweenService:Create(u443, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
			TweenService:Create(u442, TweenInfo.new(0.3), {
				Value = 1
			}):Play();
			task.delay(0.5, function()

				u443:Destroy();
				u442:Destroy();
			end);
			RunService:UnbindFromRenderStep("AzureCameraUpdate");
			Attachment:Destroy();
			u441:Destroy();
			u440.Rig:SetAttribute("AzureGrabFacing", nil);
			local humanoid = u440.Rig:FindFirstChildOfClass("Humanoid");
			if humanoid then humanoid.AutoRotate = true end;
		end);
	end;

	function u77.lcl_EndGrabAiming(p445, u446)
		u446.State.GrabAimingSequence = nil;

	end;

	function u77.lcl_StartGrabAimingBeamEffect(p447, u448)
		u448.State.GrabAimingBeam = true;
		local Attachment = Instance.new("Attachment");
		local Attachment2 = Instance.new("Attachment");
		local u449 = u448.Config.Instances.TrajectoryBeam:Clone();
		local v450 = u448.Config.Instances.TargetParticle and u448.Config.Instances.TargetParticle:Clone();
		local u451 = u448.Config.Instances.TrajectoryTarget:Clone();
		local Grab = resolveAzureGrabConfig(u448);
		local u452 = RaycastParams.new();
		u452.RespectCanCollide = true;
		u452.CollisionGroup = "Killers";
		u452.FilterType = Enum.RaycastFilterType.Exclude;
		u452.FilterDescendantsInstances = workspace.Players:GetDescendants();
		Attachment2.Parent = workspace.Terrain;
		u449.Parent = workspace.Map.Ingame;

		if v450 then
			v450.Parent = Attachment2;
		end;

		u451.Parent = workspace.Map.Ingame;
		u449.Attachment0 = Attachment;
		u449.Attachment1 = Attachment2;
		local BillboardGui = Instance.new("BillboardGui");
		BillboardGui.Name = "HomingScopeBillboard";
		BillboardGui.Adornee = u451;
		BillboardGui.Size = UDim2.new(2, 0, 2, 0);
		BillboardGui.StudsOffset = Vector3.new(0, 0.5, 0);
		BillboardGui.AlwaysOnTop = true;
		BillboardGui.LightInfluence = 0;
		BillboardGui.Parent = u451;
		local v453 = u448.Config.Instances.HomingScopeEffect:Clone();
		v453.BackgroundTransparency = 1;
		v453.Size = UDim2.new(1, 0, 1, 0);
		v453.Parent = BillboardGui;
		task.spawn(function()

			while u448.State.GrabAimingBeam ~= nil do
				local v454 = u448.State.GrabbedRoot or u448.Rig.PrimaryPart;



				if not v454 or not v454.Parent then
					break;
				end;

				local Position = v454.CFrame.Position;
				local v455 = workspace.CurrentCamera.CFrame.LookVector * Grab.HookRange;
				local v456 = workspace:Raycast(Position, v455, u452);
				local v457;

				if v456 then
					v457 = v456.Position;
				else
					v457 = Position + v455;
				end;

				local Rotation = CFrame.lookAt(v457, Position).Rotation;
				Attachment.Parent = v454;
				Attachment.CFrame = CFrame.new(0, 0, 0);
				Attachment2.CFrame = CFrame.new(v457) * Rotation;
				u451:PivotTo(CFrame.new(v457) * Rotation);
				task.wait();
			end;

			Attachment:Destroy();
			Attachment2:Destroy();
			u449:Destroy();
			u451:Destroy();
		end);
	end;

	function u77.lcl_EndGrabAimingBeamEffect(p458, u459)
		u459.State.GrabAimingBeam = nil;
	end;

	function u77.lcl_ClearRemoveAllFlowers(p460, p461)

		local FlowersGenerated = p461.State.FlowersGenerated;

		if FlowersGenerated == nil then
			return;
		end;

		for i, _ in pairs(FlowersGenerated) do
			u77:cl_UpdateFlowers(p461, i, 0);
		end;
	end;

	function u77.cl_ListenForCrackRoots(p462, u463, u464)

		local CrackVisualiserOptions = u463.Config.CrackVisualiserOptions;
		local u465 = {};
		local u466 = {};
		local u467 = true;

		for i, v in pairs(u5) do
			if CrackVisualiserOptions[i] == nil then
				CrackVisualiserOptions[i] = v;
			end;
		end;

		local function onChildAdded(p468)

			if u465[p468] then
				return;
			end;

			u465[p468] = true;
			local DivotSize = CrackVisualiserOptions.DivotSize;

			for i = 0, p468.Size.Z, DivotSize / 2 do
				for i2 = -1, 1, 2 do
					local v469 = DivotSize * getRandomScaleVector(CrackVisualiserOptions.DivotSizeDeviance);
					local Part = Instance.new("Part");
					local v470 = p468.Size.X * CrackVisualiserOptions.WidthMultiplier;
					local v471 = v470 * i2 * 0.75 + Random.new():NextNumber(-v470 * CrackVisualiserOptions.WidthDeviance, v470 * CrackVisualiserOptions.WidthDeviance);
					local v472 = CFrame.new(v471, -CrackVisualiserOptions.DivotDepth, -i + p468.Size.Z / 2);
					local AwayRotation = CrackVisualiserOptions.AwayRotation;
					local AwayRotationDeviance = CrackVisualiserOptions.AwayRotationDeviance;
					local fromAxisAngle = CFrame.fromAxisAngle;
					local v473 = p468.CFrame.RightVector * i2;
					local v474 = Random.new():NextNumber(AwayRotation - AwayRotationDeviance, AwayRotation + AwayRotationDeviance);
					local v475 = fromAxisAngle(v473, (math.rad(v474))) * getRandomRotationCF(CrackVisualiserOptions.RandomRotation);

					if CrackVisualiserOptions.Tweens and CrackVisualiserOptions.TweenConfig then
						Part.CFrame = p468.CFrame * v472 * getRandomRotationCF(360) - p468.CFrame.YVector * 3;
						TweenService:Create(Part, CrackVisualiserOptions.TweenConfig, {
							Size = v469,
							CFrame = p468.CFrame * v472 * v475
						}):Play();
					else
						Part.CFrame = p468.CFrame * v472 * v475;
						Part.Size = v469;
					end;

					Part.CanCollide = false;
					Part.CanQuery = false;
					Part.CanTouch = false;
					Part.Material = p468.Material;
					Part.Color = p468.Color;
					Part.Anchored = true;
					Part.Parent = workspace.Map;
					table.insert(u466, Part);

					if CrackVisualiserOptions.TimeInterval > 0 then
						task.wait(CrackVisualiserOptions.TimeInterval);
					end;

					if not u464.Parent then
						break;
					end;
				end;
			end;
		end;

		u464.ChildAdded:Connect(onChildAdded);

		for _, child in u464:GetChildren() do
			onChildAdded(child);
		end;

		task.spawn(function()

			local v476 = tostring(u464) .. "SpeedMultiplier";

			while true do
				while true do
					if not u467 then
						return;
					end;

					local Character = u4.Character;

					if (tostring(Character.Parent) ~= "Survivors" and not workspace:GetAttribute("FriendlyFire")) or not Util:IsAlive(Character) then
						break;
					end;

					local SpeedMultipliers = Character:FindFirstChild("SpeedMultipliers");

					if SpeedMultipliers then
						local v477 = OverlapParams.new();
						v477.FilterType = Enum.RaycastFilterType.Include;
						v477.FilterDescendantsInstances = { Character.PrimaryPart };
						local v478 = false;

						for i, _ in pairs(u465) do
							if #workspace:GetPartsInPart(i, v477) > 0 then
								v478 = true;
								break;
							end;
						end;

						if v478 then
							if not SpeedMultipliers:FindFirstChild(v476) then
								Util:CreateSpeedMultiplier(Character, u463.Config.GolemFissure.VictimSpeedMult, v476);
							end;
						elseif SpeedMultipliers:FindFirstChild(v476) then
							SpeedMultipliers:FindFirstChild(v476):Destroy();
						end;

						task.wait(0.016666666666666666);

						if not u467 and SpeedMultipliers:FindFirstChild(v476) then
							SpeedMultipliers:FindFirstChild(v476):Destroy();
						end;
					else
						task.wait();
					end;
				end;

				task.wait();
			end;
		end);
		u464.AncestryChanged:Connect(function()

			u467 = nil;

			for _, v in ipairs(u466) do
				if CrackVisualiserOptions.Tweens and CrackVisualiserOptions.TweenConfig then
					TweenService:Create(v, CrackVisualiserOptions.TweenConfig, {
						Size = Vector3.new(0, 0, 0)
					}):Play();
					Debris:AddItem(v, 3);
				else
					v:Destroy();
				end;
			end;
		end);
	end;

	function u77.cl_OnHomingStart(p479, p480)

		if p480.Player == u4 then
			return;
		end;

		__playSound(p480, "GrabWarning", {
			RollOffMaxDistance = 100
		});
		local v481 = p480.Config.Instances.EyeGlintVFX:Clone();
		v481.Parent = p480.Rig.Head;
		v481.VFX:Emit(6);
		game.Debris:AddItem(v481, 2);
		local v482 = p480.Config.Instances.HomingSpotlightOthers:Clone();
		local v483 = {
			Angle = v482.Angle,
			Range = v482.Range,
			Color = v482.Color,
			Brightness = v482.Brightness
		};
		v482.Color = Color3.new(1, 1, 1);
		v482.Range = 0;
		v482.Angle = 0;
		v482.Brightness = 1;
		v482.Parent = p480.Rig.PrimaryPart;
		TweenService:Create(v482, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v483):Play();
		p480.Cache = p480.Cache or {};
		p480.Cache.HomeInstances = {
			SpotLight = v482
		};
	end;

	function u77.cl_OnHomingStopped(p484, p485)

		if p485.Player == u4 then
			return;
		end;

		local v486 = p485.Cache and p485.Cache.HomeInstances and p485.Cache.HomeInstances.SpotLight;

		if not v486 then
			return;
		end;

		TweenService:Create(v486, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Angle = 0,
			Brightness = 0,
			Range = 0
		}):Play();
		game.Debris:AddItem(v486, 0.9);
		table.clear(p485.Cache.HomeInstances);
		p485.Cache.HomeInstances = nil;
	end;

	function u77.cl_UpdateTentacleTrackingPart(p487, u488, u489)

		u488.State.GrabbedRoot = u489;
		local PreAnimation = RunService.PreAnimation;

		if u488.UpdateTentacleConnection then
			u488.UpdateTentacleConnection:Disconnect();
			u488.UpdateTentacleConnection = nil;
		end;

		if u488.BezierBoneTracker then
			u488.BezierBoneTracker:Destroy();
			u488.BezierBoneTracker = nil;
		end;

		local v490 = __pcallMethod("getTentacles", u488);

		if not v490 and u3 then
			warn("[Azure]: This Azure has no tentacles!");
		end;

		local v491 = __pcallMethod("getGrabbingTentacle", u488, v490);

		if v491 then
			local v492 = v491;

			while v491 do
				if v491:IsA("Bone") then
					v491.Transform = CFrame.identity;
				end;

				v491 = v491:FindFirstChildOfClass("Bone");
			end;

			v491 = v492;
		end;

		if not (u489 and v491) then
			if u3 then
				warn("[Azure]: Failed to get grabbing tentacle!");
			end;

			return;
		end;

		local Torso = u488.Rig:FindFirstChild("Torso");

		if not Torso then
			if u3 then
				warn("[Azure]: Failed to find Torso for tentacle tracking!");
			end;

			return;
		end;

		local CFrame2 = Torso.CFrame;
		local u493 = os.clock();
		local v494 = {};

		repeat
			table.insert(v494, v491);
			v491 = v491:FindFirstChildOfClass("Bone");
		until not v491;

		local u495 = Torso.Position - CFrame2.LookVector * 0.8 + CFrame2.UpVector * 0.4;
		local u496 = Torso.Position + CFrame2.RightVector * 1 * 7 + CFrame2.UpVector * 7 - CFrame2.LookVector * 4;
		local Position = u489.Position;
		u488.BezierBoneTracker = Util:BezierBoneTracking(v490, v494, u495, u496, Position, 1, 1);
		u488.UpdateTentacleConnection = PreAnimation:Connect(function(p497)

			if not u488.BezierBoneTracker then
				return;
			end;

			local CFrame3 = Torso.CFrame;
			u495 = Torso.Position - CFrame3.LookVector * 0.8 + CFrame3.UpVector * 0.4;
			u496 = Torso.Position + CFrame3.RightVector * 1 * 7 + CFrame3.UpVector * 7 - CFrame3.LookVector * 4;
			Position = u489.CFrame.Position;
			u488.BezierBoneTracker.StartPoint = u495;
			u488.BezierBoneTracker.ControlPoint = u496;
			u488.BezierBoneTracker.EndPoint = Position;
			local BezierBoneTracker = u488.BezierBoneTracker;
			local v498 = (os.clock() - u493) / 0.1;
			BezierBoneTracker.Time = math.clamp(v498, 0.1, 1);
		end);
		u488.Maid:Add(u488.UpdateTentacleConnection);
		u488.Maid:Add(u488.BezierBoneTracker);
	end;

	function u77.cl_OnThrown(p499, u500, u501)

		local PrimaryPart = u501.PrimaryPart;

		if not PrimaryPart then
			return;
		end;

		local u502 = u500.Config.Instances.ThrowWindVFX:Clone();
		u502.Parent = workspace.Terrain;
		u500.Cache = u500.Cache or {};
		u500.Cache.TrailVFXInstances = u500.Cache.TrailVFXInstances or {};
		u500.Cache.TrailVFXInstances[u501] = u502;
		u500.Maid:Add(u502);
		task.spawn(function()

			while u502.Parent and Util:IsAlive(u501) do
				local AssemblyLinearVelocity = PrimaryPart.AssemblyLinearVelocity;
				u502.WorldCFrame = CFrame.new(PrimaryPart.Position, PrimaryPart.Position - (AssemblyLinearVelocity.Magnitude <= 0.01 and Vector3.new(0, 1, 0) or AssemblyLinearVelocity));
				task.wait();
			end;

			if u500.Cache.TrailVFXInstances[u501] then
				local v503 = u500.Cache.TrailVFXInstances[u501];
				u500.Cache.TrailVFXInstances[u501] = nil;
				v503:Destroy();
			end;
		end);
	end;

	function u77.cl_OnThrowEnded(p504, p505, p506)
		if p505.Cache and (p505.Cache.TrailVFXInstances and p505.Cache.TrailVFXInstances[p506]) then
			local v507 = p505.Cache.TrailVFXInstances[p506];
			p505.Cache.TrailVFXInstances[p506] = nil;
			v507:Destroy();
		end;
	end;

	function u77.cl_CreateConstruct(p508, p509, p510)

		local _ = p509.Player == u4;
		local Type = p510.Type;

		if p510.UUID and clientDrawnConstructs[p510.UUID] then
			return;
		end;
		p510.Owner = p509.Player;
		local v511 = p509.Config.ClientConstructBehavior[Type];

		if not v511 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		local v512 = p509.Config.ConstructConfigs and p509.Config.ConstructConfigs[Type];

		if not v512 then
			warn((`[{script:GetFullName()}]: No server construct data for type: {Type}`));
		end;

		p510.Model = p509.Config.Instances[`{Type}Model`];

		for i, v in pairs(p509.Config.ClientConstructConfigs[Type]) do
			p510[i] = v;
		end;

		p510.Meta = v512 or {};
		v511.Create(p510);
		if p510.UUID then
			clientDrawnConstructs[p510.UUID] = true;

			local root = p510.Root;
			if typeof(root) == "Instance" then
				local uuid, constructType = p510.UUID, p510.Type;
				root.AncestryChanged:Connect(function(_, parent)
					if not parent and clientDrawnConstructs[uuid] then
						__pcallMethod("cl_DestroyConstruct", p509, { UUID = uuid, Type = constructType });
					end;
				end);
			end;
		end;

		if p509.Player == u4 and (p510.Type == "GroundBulb" or p510.Type == "Vine") then
			p509.State.ConstructCounts = p509.State.ConstructCounts or {};
			p509.State.ConstructCounts[p510.Type] = (p509.State.ConstructCounts[p510.Type] or 0) + 1;
			updateConstructCounters(p509);
		end;

		if p510.Type == "Seeker" and p509.Player == u4 then
			v511.CreateLocalUI(p510.UUID);
			__pcallMethod("lcl_RegisterSeeker", p509, p510);
		end;
	end;

	function u77.cl_ConstructEvent(p513, p514, p515, p516, ...)

		local Type = p515.Type;
		local v517 = p514.Config.ClientConstructBehavior[Type];

		if not v517 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		local v518 = v517[p516];

		if v518 then
			v518(p515.UUID, ...);
		else
			warn((`[{script:GetFullName()}]: No client construct event for {p516}`));
		end;

		local v519 = p514.Player == u4 and (p515.Type == "Seeker" and (p516 == "OnDetectedChanged" and p514.State.ActiveSeekers[p515.UUID]));

		if v519 then
			v519.Selectable = table.pack(...)[1] > 0;
		end;
	end;

	function u77.cl_DestroyConstruct(p520, p521, p522)

		local Type = p522.Type;
		local v523 = p521.Config.ClientConstructBehavior[Type];

		if not v523 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		v523.Destroy(p522.UUID);
		if p522.UUID then
			clientDrawnConstructs[p522.UUID] = nil;
		end;

		if p521.Player == u4 and (p522.Type == "GroundBulb" or p522.Type == "Vine") then
			p521.State.ConstructCounts = p521.State.ConstructCounts or {};
			p521.State.ConstructCounts[p522.Type] = math.max((p521.State.ConstructCounts[p522.Type] or 1) - 1, 0);
			updateConstructCounters(p521);
		end;

		if p522.Type == "Seeker" and p521.Player == u4 then
			__pcallMethod("lcl_UnregisterSeeker", p521, p522);
		end;
	end;

	function u77.cl_OnGroundExplode(p524, p525, p526, p527, p528)

		local v529 = p528 or 1;
		local SavedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel;
		local v530;

		if SavedQualityLevel == Enum.SavedQualitySetting.Automatic then
			v530 = 2;
		else
			local v531 = tonumber((3 + SavedQualityLevel.Value) / 13);
			v530 = math.floor(v531);
		end;

		for _ = 1, math.random(1, (math.floor((v530 or 0) / 2) + 1) * v529) do
			local Part = Instance.new("Part");
			local v532 = 2 + Random.new():NextNumber() * 1;
			local v533 = 1.5 + Random.new():NextNumber() * 1.5;
			local v534 = 2 + Random.new():NextNumber() * 1;
			Part.Size = Vector3.new(v532, v533, v534) * (v529 / 2 + 0.5);
			Part.CanCollide = false;
			Part.CanQuery = false;
			Part.CanTouch = false;
			Part.Color = p527.Color;
			Part.Material = p527.Material;
			Part.Transparency = p527.Transparency + 0.1;
			Part.CFrame = CFrame.new(p526);
			local v535 = math.random(-45, 45);
			local v536 = math.random(25, 75);
			Part.AssemblyLinearVelocity = Vector3.new(v535, v536, math.random(-45, 45)) * v529;
			local v537 = math.random(-45, 45);
			local v538 = math.random(-45, 45);
			Part.AssemblyAngularVelocity = Vector3.new(v537, v538, math.random(-45, 45)) * v529;
			Part.Parent = workspace;
			delay(1, function()

				TweenService:Create(Part, TweenInfo.new(0.5), {
					Transparency = 1
				}):Play();
			end);
			game:GetService("Debris"):AddItem(Part, 2);
		end;
	end;

	function u77.cl_StartRoots(p539, p540)
		p540.State.RootsFromGolem = {};
	end;

	function u77.cl_GREP(p541, p542, p543, p544, p545)

		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = false;
		Part.CanTouch = false;
		Part.AudioCanCollide = false;
		Part.Anchored = true;
		Part.Transparency = 1;
		Part.Size = p544;
		Part.CFrame = p543;
		local v546 = p542.Config.Instances.RootImages:GetChildren();
		local v547 = v546[math.random(1, #v546)]:Clone();
		v547.Transparency = 1;
		v547.Parent = Part;
		Part.Parent = workspace;
		TweenService:Create(v547, TweenInfo.new(0.3), {
			Transparency = 0
		}):Play();
		table.insert(p542.State.RootsFromGolem, p545 == true and 1 or #p542.State.RootsFromGolem + 1, Part);
	end;

	function u77.cl_HideAllRoots(p548, u549)

		task.spawn(function()

			local v550 = table.clone(u549.State.RootsFromGolem);
			u549.State.RootsFromGolem = nil;

			for i = #v550, 1, -1 do
				local v551 = v550[i];
				local v552 = v551 and v551:FindFirstChildOfClass("Decal");

				if v552 then
					TweenService:Create(v552, TweenInfo.new(0.3), {
						Transparency = 1
					}):Play();
				end;

				task.wait(0.016666666666666666);
				Debris:AddItem(v551, 1);
			end;
		end);
	end;

	function u77.cl_AnimateAzureStatue(p553, p554, u555, p556)

		local v557 = p556 == false and 1 or 0;
		local NumberValue = Instance.new("NumberValue");
		NumberValue.Value = p556 == false and 0 or 1;
		NumberValue:GetPropertyChangedSignal("Value"):Connect(function()

			u555:ScaleTo((math.max(NumberValue.Value, 0.01)));
		end);

		if p556 == true then
			TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = v557
			}):Play();

			return;
		end;

		TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Value = v557
		}):Play();
	end;

	function u77.EnableStomping(p558, p559)

		assert(p558, "must pass killerInfo as argument");
		local LocalPlayer = Players.LocalPlayer;

		if LocalPlayer ~= p559.Player then
			return;
		end;

		for i, v in pairs(p559.Animations) do
			if i:find("GolemWalk") then
				v.KeyframeReached:Connect(function(p560)

					if p560 == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.1, 0.2);
					end;
				end);
			elseif i:find("GolemRun") then
				v.KeyframeReached:Connect(function(p561)

					if p561 == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.2, 0.15);
					end;
				end);
			end;
		end;
	end;
end;

u77.Abilities = {
	Slash = {
		LayoutOrder = 1,
		Name = "Perforating",
		Icon = "rbxassetid://123556520269026",
		KeybindType = "MainAbility",
		Cooldown = 1.8,

		Callback = function(u562, p563)

			local Slash = u562.Config.Slash;
			("%*AzureCancel"):format(u562.Player.Name);

			if not RunService:IsServer() then
				if RunService:IsClient() then
					local v564 = p563 == nil and {
						IsGolem = false,
						IgnoreHit = false
					} or p563;

					if v564.IgnoreHit == true then
						return;
					end;

					if v564.IsGolem then
						AnimationSupport.Track(u562, "GolemSlash"):Play(nil, 0.8, nil);

						return;
					end;

					AnimationSupport.Track(u562, "Slash"):Play(0.2);
				end;

				return;
			end;

			if u562.State.GrabReadyToFire then
				u562.State.GrabFireRequested = true;

				return {
					IsGolem = false,
					IgnoreHit = true
				};
			end;

			if u562.State.GrabbingFlag == true then
				if u562.State.ThrowRequest == false then
					u562.State.ThrowRequest = true;
				end;

				return {
					IsGolem = false,
					IgnoreHit = true
				};
			end;

			if u562.State.ControllingGolem then
				if u562.State.GolemSpawnLocked then
					return nil;
				end;

				u562.AbilitiesDisabled = true;
				u562.State.ControllingGolem.Cooldowns.Slash = os.clock();
				local Empowered = u562.State.ControllingGolem.Empowered;
				local u565;

				if u562.State.ControllingGolem.Empowered then
					u565 = u562.Config.SmashPower;
				else
					u565 = u562.Config.Smash;
				end;

				local v566 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				});
				v566.Parent = u562.Rig.PrimaryPart;
				Sounds:Play(u562.Config.Sounds[Empowered and "SmashPowerWindup" or "SmashPower"], v566);
				u562:SetCooldownOf("Slash", u565.Cooldown or 2);
				task.delay(u565.Windup + u565.Linger + 0.25, function()

					u562.AbilitiesDisabled = false;
				end);
				spawn(function()

					local GolemTimeFlag = u562.Cache.GolemTimeFlag;

					if cWait(u565.Windup, function()

						return u562.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						u562.AbilitiesDisabled = false;

						return;
					end;

					local v567 = u562;
					local v568 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v568.Parent = v567.Rig.PrimaryPart;
					Sounds:Play(v567.Config.Sounds[Empowered and "SmashPower" or "Smash"], v568);
					Hitboxes:CreateMainAbilityHitbox(u562.Player, {
						Size = Vector3.new(8, 4, 10),
						Knockback = 2,
						HitMultiple = true,
						ExecuteOnKill = false,
						CFrameOffset = CFrame.new(0, 0, -3.5),

						Damage = function(p569)

							local v570 = Statuses:PlayerHasStatus(p569, "Atropa");
							local v571;

							if v570 then
								v571 = (v570.Level or 1) * u565.DamagePerAtropa;
								v570.Data = v570.Data or {};
								v570.Data.IsHit = true;
								Statuses:RemoveStatus(p569, "Atropa");
							else
								v571 = 0;
							end;

							return u565.Damage + v571;
						end,

						Time = u565.Linger,
						DeathProfile = {
							KillEffects = {
								Split = true
							}
						},
						AbilityType = u77.Abilities.Slash.KeybindType,
						Connections = {
							Hit = function(p572, p573)

								Util:CreateSpeedMultiplier(p572, 1.5, "HitSpeedBonus", 1.25);

								if p573 then
									u562:PlayVoiceline("SmashHit", {
										Priority = 2
									});
									local v574 = u562;
									local v575 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									});
									v575.Parent = v574.Rig.PrimaryPart;
									Sounds:Play(v574.Config.Sounds.SmashHit, v575);
								end;

								__pcallMethod("sv_OnMeleeHit", u562, p572);
							end
						}
					});
				end);

				return {
					IsGolem = true,
					IgnoreHit = false
				};
			end;

			u562.AbilitiesDisabled = true;
			local v576 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v576.Parent = u562.Rig.PrimaryPart;
			Sounds:Play(u562.Config.Sounds.SlashWindup, v576);
			spawn(function()

				local u577 = u562;

				if cWait(Slash.Windup, function()

					return (not Util:IsAlive(u577.Rig) or u577.Rig:GetAttribute("Stunned")) and true or false;
				end) then
					u562.AbilitiesDisabled = false;

					return;
				end;

				local v578 = u562;
				local v579 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				});
				v579.Parent = v578.Rig.PrimaryPart;
				Sounds:Play(v578.Config.Sounds.Slash, v579);
				os.clock();
				Hitboxes:CreateMainAbilityHitbox(u562.Player, {
					Size = Vector3.new(4.5, 6, 8.5),
					Knockback = 2,
					HitMultiple = false,
					ExecuteOnKill = true,

					CFrameOffset = function()
						return CFrame.new(0, 0, -2.25);
					end,

					Damage = function(p580)

						local v581 = Statuses:PlayerHasStatus(p580, "Atropa");
						local v582;

						if v581 then
							v582 = (v581.Level or 1) * Slash.DamagePerAtropa;
							v581.Data = v581.Data or {};
							v581.Data.IsHit = true;
							__pcallMethod("sv_IncreaseOblation", u562, (math.ceil(v581.Level or 1)));
							Statuses:RemoveStatus(p580, "Atropa");
						else
							v582 = 0;
						end;

						return Slash.Damage + v582;
					end,

					Time = Slash.Linger,
					AbilityType = u77.Abilities.Slash.KeybindType,
					Connections = {
						Hit = function(p583, p584)

							Util:CreateSpeedMultiplier(p583, 1.5, "HitSpeedBonus", 1.25);

							if p584 then
								u562:PlayVoiceline("StabHit", {
									Priority = 2
								});
								local v585 = u562;
								local v586 = Util:CopyTable({
									Volume = 0.35,
									PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
								});
								v586.Parent = v585.Rig.PrimaryPart;
								Sounds:Play(v585.Config.Sounds.SlashHit, v586);
							end;

							__pcallMethod("sv_OnMeleeHit", u562, p583);
						end
					}
				});
				task.delay(Slash.Endlag, function()

					u562.AbilitiesDisabled = false;
				end);
			end);
		end
	},
	Grab = {
		LayoutOrder = 4,
		Icon = "rbxassetid://115907381502841",
		KeybindType = "AltAbility3",
		Cooldown = 1,
		Name = "Enstrangle",

		Callback = function(u587, p588)

			local Grab = resolveAzureGrabConfig(u587);

			if not u2 then
				return;
			end;

			if u587.State.GrabbingFlag == true then
				if u587.State.ThrowRequest == false then
					u587.State.ThrowRequest = "Cancel";
				end;

				return;
			end;

			if u587.State.GrabWindingUp then
				u587.State.GrabCancelRequested = true;

				return;
			end;

			if u587.State.ControllingGolem then
				return nil;
			end;

			u587.AbilitiesDisabled = false;
			u587.DisabledAbilities = {
				Slash = true,
				Sow = true,
				Blossom = true,
				Unravel = true
			};
			u587.State.GrabWindingUp = true;
			u587.State.GrabCancelRequested = false;
			u587.State.GrabFireRequested = false;
			u587.State.GrabReadyToFire = false;
			u587.State.MousePosition = nil;
			u587.State.LastMouseUpdate = nil;
			u587:PCallLocal("SetGrabSprintDisabled", true);
			u587:PCallLocal("SetGrabStaminaRegenReduction", true);
			u587:PCallLocal("SetGrabAbilityLocks", true, true);

			local function setAzureWindupTransparency(p589)

				for _, descendant in ipairs(u587.Rig:GetDescendants()) do
					if descendant:IsA("BasePart") or descendant:IsA("Decal") then
						if p589 ~= 0 and descendant:GetAttribute("OGWindupTransparency") == nil then
							descendant:SetAttribute("OGWindupTransparency", descendant.Transparency);
						end;

						if p589 == 0 then
							local v590 = descendant:GetAttribute("OGWindupTransparency");

							if v590 ~= nil then
								descendant.Transparency = v590;
								descendant:SetAttribute("OGWindupTransparency", nil);
							end;
						else
							local v591 = descendant:GetAttribute("OGWindupTransparency") or 0;
							descendant.Transparency = math.max(v591, p589);
						end;
					end;
				end;
			end;

			setAzureWindupTransparency(0.5);
			u587:PCallLocal("StartGrabAiming");
			u587:PCallLocal("StartGrabAimingBeamEffect");
			local v592 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v592.Parent = u587.Rig.PrimaryPart;
			Sounds:Play(u587.Config.Sounds.SlashWindup, v592);
			local v593 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabWindup, false, "GrabWindup");
			local u594 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabShootFailed, false, "GrabShootFailed");
			local u595 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabShoot, false, "GrabShoot");
			v593:Play();

			local function grabInterrupted()

				return u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false);
			end;

			local v596 = os.clock();

			while os.clock() - v596 < Grab.Windup and (not u587.State.GrabCancelRequested and (Util:IsAlive(u587.Rig) and not u587.Rig:GetAttribute("Stunned"))) do
				task.wait();
			end;

			if u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false) then
				local GrabCancelRequested = u587.State.GrabCancelRequested;
				u587.AbilitiesDisabled = false;
				u587.DisabledAbilities = {};
				u587.State.GrabWindingUp = false;
				setAzureWindupTransparency(0);
				u587:PCallLocal("EndGrabAiming");
				u587:PCallLocal("EndGrabAimingBeamEffect");
				v593:Stop();
				u595:Stop();
				u594:Stop();

				u587:PCallLocal("SetGrabSprintDisabled", false);
				u587:PCallLocal("SetGrabStaminaRegenReduction", false);
				u587:PCallLocal("SetGrabAbilityLocks", false);
				if GrabCancelRequested then
					u587:SetCooldownOf("Grab", Grab.CooldownCancel or Grab.CooldownMiss);

					return;
				end;

				__pcallMethod("sv_MissGrab", u587);

				return;
			end;

			u587.State.GrabReadyToFire = true;
			u587:PCallLocal("SetGrabAbilityLocks", true, false);
			u587.DisabledAbilities = {
				Sow = true,
				Blossom = true,
				Unravel = true
			};
			local v597 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabWindupIdle, false, "GrabWindupIdle");
			v593:Stop();
			v597.Looped = true;
			v597:Play();

			while not u587.State.GrabFireRequested and (not u587.State.GrabCancelRequested and (Util:IsAlive(u587.Rig) and not u587.Rig:GetAttribute("Stunned"))) do
				local root = u587.Rig.PrimaryPart;
				if not root then break end;
				local velocity = root.AssemblyLinearVelocity;
				local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 0.5;
				v597:AdjustWeight(moving and 0 or 1, 0.1);
				task.wait();
			end;

			v597:Stop();
			u587.State.GrabReadyToFire = false;

			if u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false) then
				local GrabCancelRequested = u587.State.GrabCancelRequested;
				u587.AbilitiesDisabled = false;
				u587.DisabledAbilities = {};
				u587.State.GrabWindingUp = false;
				setAzureWindupTransparency(0);
				u587:PCallLocal("EndGrabAiming");
				u587:PCallLocal("EndGrabAimingBeamEffect");
				v593:Stop();
				v597:Stop();
				u595:Stop();
				u594:Stop();

				u587:PCallLocal("SetGrabSprintDisabled", false);
				u587:PCallLocal("SetGrabStaminaRegenReduction", false);
				u587:PCallLocal("SetGrabAbilityLocks", false);
				if GrabCancelRequested then
					u587:SetCooldownOf("Grab", Grab.CooldownCancel or Grab.CooldownMiss);

					return;
				end;

				__pcallMethod("sv_MissGrab", u587);

				return;
			end;

			u587.State.GrabWindingUp = false;
			u587.AbilitiesDisabled = true;
			setAzureWindupTransparency(0);
			u587:PCallLocal("EndGrabAiming");
			u587:PCallLocal("EndGrabAimingBeamEffect");
			v593:Stop();
			u595:Play();
			local v598 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v598.Parent = u587.Rig.PrimaryPart;
			Sounds:Play(u587.Config.Sounds.Slash, v598);
			local v599 = Grab.ProjectileLifetime or Grab.Linger;
			local v600 = Grab.ProjectileHitboxSize or Vector3.new(1.5, 1.5, 4);
			local v601 = Grab.ProjectileStartOffset or 2;
			local v602 = math.max((Grab.ProjectileRange or (Grab.HookRange or 15)) - v601 - v600.Z / 2, 0);
			local v603 = Grab.ProjectileSpeed or v602 / math.max(v599, 0.05);
			local v604 = ReplicatedStorage.Assets.Instances.Nothingburger:Clone();
			local u605 = false;
			local u606 = nil;

			for _, v in ipairs({ v604, table.unpack(v604:GetDescendants()) }) do
				if v:IsA("BasePart") then
					v.Transparency = 1;
					v.CanCollide = false;
					v.CanQuery = false;
					v.CanTouch = false;
				end;
			end;

			local v607 = RaycastParams.new();
			v607.RespectCanCollide = true;
			v607.CollisionGroup = "Killers";
			v607.FilterType = Enum.RaycastFilterType.Exclude;
			v607.FilterDescendantsInstances = { workspace.Players, v604 };
			local aimDirection = u587.State.MousePosition;
			if typeof(aimDirection) ~= "Vector3" or aimDirection.Magnitude < 0.001
				or aimDirection.Magnitude ~= aimDirection.Magnitude or aimDirection.Magnitude == math.huge then
				aimDirection = u587:GetPivot().LookVector;
			end;
			aimDirection = aimDirection.Unit;
			local launchPosition = u587:GetPivot().Position + aimDirection * v601;
			u606 = Projectiles.new({
				Owner = u587.Player,
				Lifetime = v599,
				InitialCFrame = CFrame.lookAt(launchPosition, launchPosition + aimDirection),
				InitialVelocity = aimDirection * v603,
				Model = v604,
				CastParams = v607,
				HitboxConfig = {
					Damage = Grab.HitDamage,
					Knockback = 0,
					HitMultiple = false,
					PredictVelocity = false,
					ExecuteOnKill = false,
					Size = v600,
					Time = v599,
					AbilityType = u77.Abilities.Grab.KeybindType,
					Connections = {
						Hit = function(p608, p609)

							if u605 or p608 == u587.Rig then
								return;
							end;

							u605 = true;

							if p609 then
								u587:PlayVoiceline("StabHit", {
									Priority = 2
								});
								local v610 = u587;
								local v611 = Util:CopyTable({
									Volume = 0.35,
									PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
								});
								v611.Parent = v610.Rig.PrimaryPart;
								Sounds:Play(v610.Config.Sounds.SlashHit, v611);
							end;

							u594:Destroy();
							u595:Stop();
							u606:Destroy();
							__pcallMethod("sv_GrabSurvivor", u587, p608);
						end
					}
				},
				Callbacks = {
					HitOther = function(p612)
						p612:Destroy();
					end,

					Ended = function()

						if u605 then
							return;
						end;

						u605 = true;
						u595:Stop();
						u594:Play();
						__pcallMethod("sv_MissGrab", u587);
						u587.AbilitiesDisabled = false;
					end
				}
			});
			u606:Launch();
		end
	},
	Sow = {
		LayoutOrder = 2,
		Name = "Seeker Bulb",
		Icon = "rbxassetid://109787679155717",
		KeybindType = "AltAbility1",
		Cooldown = 12,

		Callback = function(u613, p614)

			if u2 then
				local Sow = u613.Config.Sow;

				if not u613.State.ControllingGolem then
					u613:PlayVoiceline("Seeker", {
						Priority = 2
					});
					u613.AbilitiesDisabled = true;
					spawn(function()

						Util:CreateSpeedMultiplier(u613.Rig, 0.6, "PlacingBuilding", Sow.Windup + Sow.Endlag - 0.1, true);
						local u615 = u613;
						local v616 = cWait(Sow.Windup, function()

							return (not Util:IsAlive(u615.Rig) or u615.Rig:GetAttribute("Stunned")) and true or false;
						end);
						local v617 = u613;
						local v618 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						});
						v618.Parent = v617.Rig.PrimaryPart;
						Sounds:Play(v617.Config.Sounds.SowWindup, v618);

						if v616 then
							u613.AbilitiesDisabled = false;

							return;
						end;

						__pcallMethod("sv_DecreaseOblation", u613, 0);
						local v619 = u613;
						local v620 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						});
						v620.Parent = v619.Rig.PrimaryPart;
						Sounds:Play(v619.Config.Sounds.Sow, v620);
						local v621 = RaycastParams.new();
						v621.FilterType = Enum.RaycastFilterType.Exclude;
						v621.FilterDescendantsInstances = { workspace.Players };
						v621.CollisionGroup = "Killers";
						v621.RespectCanCollide = true;
						local v622 = u613:GetPivot();
						local Position = v622.Position;
						local LookVector = v622.LookVector;
						local v623 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * Sow.Range;
						local v624 = workspace:Raycast(Position, v623, v621) or workspace:Raycast(Position + v623, Vector3.new(-0, -20, -0), v621);

						if v624 then
							v622 = CFrame.new(v624.Position, v624.Position + v624.Normal);
						end;

						if __pcallMethod("sv_IsNearPlantSpawn", u613, v622.Position) then
							u613:PCallLocal("DenyBuild", nil, "Move away from spawn to put your traps.");
							u613:SetCooldownOf("Sow", 0);
							u613.AbilitiesDisabled = false;
							return;
						end;

						local v625 = __pcallMethod("sv_GetBlockingConstruct", u613, v622.Position);

						if v625 then
							v625:FireAllClients("DenyBuild");
							u613:PCallLocal("DenyBuild", v625.UUID);
							u613:SetCooldownOf("Sow", 0);
							u613.AbilitiesDisabled = false;
							__pcallMethod("sv_IncreaseOblation", u613, 0);

							return;
						end;

						__cullConstruct(u613, "GroundBulb", (getConstructLimit(u613, "GroundBulb")));
						local v626 = __pcallMethod("sv_CreateConstruct", u613, "GroundBulb", {
							CFrame = v622
						});

						local function createHitVFX(p627)

							local v628 = u613.Config.Instances.BulbHitVFX:Clone();
							v628.Parent = workspace.Terrain;
							v628.CFrame = p627;
							game.Debris:AddItem(v628, 1);
							Util:EmitParticles(v628);
						end;

						v626:AddCallback("OnSurfaceHit", function(p629)

							local v630 = CFrame.new(p629.Position);
							local v631 = u613.Config.Instances.BulbHitVFX:Clone();
							v631.Parent = workspace.Terrain;
							v631.CFrame = v630;
							game.Debris:AddItem(v631, 1);
							Util:EmitParticles(v631);
						end, "VFX");
						v626:AddCallback("OnCharacterHit", function(p632)

							local _ = tostring(p632.Parent) == "Survivors";
							local v633 = p632:GetPivot();
							local v634 = u613.Config.Instances.BulbHitVFX:Clone();
							v634.Parent = workspace.Terrain;
							v634.CFrame = v633;
							game.Debris:AddItem(v634, 1);
							Util:EmitParticles(v634);
						end, "VFX");
						local u635 = u613;
						cWait(Sow.Endlag, function()

							return (not Util:IsAlive(u635.Rig) or u635.Rig:GetAttribute("Stunned")) and true or false;
						end);
						u613.AbilitiesDisabled = false;
					end);

					return "Plant";
				end;

				if u613.State.GolemSpawnLocked then
					return "Cancel";
				end;

				u613.AbilitiesDisabled = true;
				local GolemTimeFlag = u613.Cache.GolemTimeFlag;
				local GolemShockwave = u613.Config.GolemShockwave;
				u613.State.ControllingGolem.Cooldowns.Sow = os.clock();
				u613:SetCooldownOf("Sow", GolemShockwave.Cooldown);
				spawn(function()

					u613:PlayVoiceline("ShockwaveGolem", {
						Priority = 2
					});
					local v636 = u613;
					local v637 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v637.Parent = v636.Rig.PrimaryPart;
					Sounds:Play(v636.Config.Sounds.ShockwaveWindup, v637);
					local v638 = Util:CreateSpeedMultiplier(u613.Player, GolemShockwave.Lunge, "GolemShockwaveLunge");
					TweenService:Create(v638, TweenInfo.new(GolemShockwave.Windup, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Value = 0.1
					}):Play();

					if cWait(GolemShockwave.Windup, function()

						return u613.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						TweenService:Create(v638, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							Value = 1
						}):Play();
						Debris:AddItem(v638, 0.2);
						u613.AbilitiesDisabled = false;

						return;
					end;

					TweenService:Create(v638, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Value = 1
					}):Play();
					Debris:AddItem(v638, 1);
					Hitboxes:CreateHitbox(u613.Player, {
						Time = 0.05,
						Knockback = false,
						HitMultiple = true,
						ExecuteOnKill = false,
						Size = Vector3.new(1, 1, 1) * GolemShockwave.Radius * 2,
						Shape = Enum.PartType.Ball,

						Damage = function(p639)

							local v640 = Util:GetActor(p639);
							local v641;

							if v640 and v640.GetPivot then
								v641 = v640:GetPivot();
							else
								v641 = p639:GetPivot();
							end;

							local v642 = 1 - (u613:GetPivot().Position - v641.Position).Magnitude / GolemShockwave.Radius;
							local v643 = TweenService:GetValue(math.clamp(v642, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out);

							return GolemShockwave.Damage * v643;
						end,

						CFrameOffset = CFrame.new(0, -2, 0),
						DeathProfile = {
							KillEffects = {
								Flatten = true
							}
						},
						Connections = {
							Hit = function(p644)

								local v645 = Util:GetActor(p644);
								local v646;

								if v645 and v645.GetPivot then
									v646 = v645:GetPivot();
								else
									v646 = p644:GetPivot();
								end;

								local Unit = (v646.Position - u613:GetPivot().Position).Unit;
								local v647 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6, 0)) * GolemShockwave.KnockbackPower;

								if tostring(p644.Parent) == "Survivors" then
									Actors:IncrementActorStats(u613.Player, {
										Action = "Hit Survivor with Shockwave",
										RewardType = "EasyKillerAction"
									});
								else
									Actors:IncrementActorStats(u613.Player, {
										Action = "Hit Killer with Shockwave",
										RewardType = "EasyKillerAction"
									});
								end;

								p644.PrimaryPart.AssemblyLinearVelocity = v647;
								Ragdolls.AddProfile(p644, {
									Velocity = v647
								});
								Ragdolls.EnableRagdoll(p644, 0.8);
							end
						}
					});
					local v648 = u613;
					local v649 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v649.Parent = v648.Rig.PrimaryPart;
					Sounds:Play(v648.Config.Sounds.Shockwave, v649);
					delay(GolemShockwave.Endlag, function()

						u613.AbilitiesDisabled = false;
					end);
				end);

				return "Golem";
			end;

			if p614 ~= "Golem" then
				if p614 == "Plant" then
					AnimationSupport.Track(u613, "Sow"):Play();
				end;

				return;
			end;

			AnimationSupport.Track(u613, "GolemShockwave"):Play(nil, nil, 1.5);
			local GolemShockwave = u613.Config.GolemShockwave;
			freezeStamina("GolemShockwave", GolemShockwave.Windup + 0.9);
			task.delay(GolemShockwave.Windup, function()

				Util:ApplyCameraShake(0.2, GolemShockwave.Endlag);
			end);
		end
	},
	Blossom = {
		LayoutOrder = 3,
		Name = "Stigmatize",
		Icon = "rbxassetid://117545955019424",
		KeybindType = "AltAbility2",
		Cooldown = 15,

		Callback = function(u650, p651)

			local Blossom = u650.Config.Blossom;

			if u2 then
				if not u650.State.ControllingGolem then
					u650:PlayVoiceline("Stigmatize", {
						Priority = 2
					});
					__pcallMethod("sv_DecreaseOblation", u650, 0);
					u650.AbilitiesDisabled = true;
					local v652 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v652.Parent = u650.Rig.PrimaryPart;
					Sounds:Play(u650.Config.Sounds.Blossom, v652);
					spawn(function()

						Util:CreateSpeedMultiplier(u650.Rig, 0.2, "PlacingBuilding", Blossom.Windup + Blossom.Endlag - 0.1, true);
						local u653 = u650;

						if cWait(Blossom.Windup, function()

							return (not Util:IsAlive(u653.Rig) or u653.Rig:GetAttribute("Stunned")) and true or false;
						end) then
							u650.AbilitiesDisabled = false;

							return;
						end;

						local v654 = RaycastParams.new();
						v654.FilterType = Enum.RaycastFilterType.Exclude;
						v654.FilterDescendantsInstances = { workspace.Players };
						v654.CollisionGroup = "Killers";
						v654.RespectCanCollide = true;
						local Position = u650:GetPivot().Position;
						local v655 = workspace:Raycast(u650:GetPivot().Position, Vector3.new(0, -9, 0), v654);
						local v656;

						if v655 then
							v656 = v655.Position;
						else
							v656 = Position + Vector3.new(-0, -20, -0);
						end;

						local v657 = CFrame.new(v656) * u650:GetPivot().Rotation;
						if __pcallMethod("sv_IsNearPlantSpawn", u650, v657.Position) then
							u650:PCallLocal("DenyBuild", nil, "Move away from spawn to put your traps.");
							u650:SetCooldownOf("Blossom", 0);
							u650.AbilitiesDisabled = false;
							return;
						end;

						local v658 = __pcallMethod("sv_GetBlockingConstruct", u650, v657.Position);

						if v658 then
							u650:PCallLocal("DenyBuild", v658.UUID);
							u650:SetCooldownOf("Blossom", 0);
							u650.AbilitiesDisabled = false;

							return;
						end;

						__cullConstruct(u650, "Vine", (getConstructLimit(u650, "Vine")));
						__pcallMethod("sv_CreateConstruct", u650, "Vine", {
							CFrame = v657
						}):AddCallback("OnCharacterHit", function(p659)

							if tostring(p659.Parent) == "Survivors" then
								Actors:IncrementActorStats(u650.Player, {
									Action = "Trapped Survivor with Vine",
									RewardType = "RegularKillerAction"
								});
								u650:PlayVoiceline("StigmatizeGrab", {
									Priority = 2
								});
							else
								Actors:IncrementActorStats(u650.Player, {
									Action = "Trapped Killer with Vine",
									RewardType = "RegularKillerAction"
								});
								u650:PlayVoiceline("StigmatizeGrab", {
									Priority = 2
								});
							end;
						end, "Reward");
						delay(Blossom.Endlag, function()

							u650.AbilitiesDisabled = false;
						end);
					end);

					return "Plant";
				end;

				if u650.State.GolemSpawnLocked then
					return "Cancel";
				end;

				u650.AbilitiesDisabled = true;
				local GolemTimeFlag = u650.Cache.GolemTimeFlag;
				local GolemFissure = u650.Config.GolemFissure;
				u650.State.ControllingGolem.Cooldowns.Blossom = os.clock();
				u650:SetCooldownOf("Blossom", GolemFissure.Cooldown);
				Util:CreateSpeedMultiplier(u650.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true);
				u650:PlayVoiceline("StompGolem", {
					Priority = 2
				});
				spawn(function()

					__playSound(u650, "FissureWindup", {
						RollOffMaxDistance = 100
					});

					if cWait(GolemFissure.Windup, function()

						return u650.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						u650.AbilitiesDisabled = false;

						return;
					end;

					local u660 = RaycastParams.new();
					u660.FilterType = Enum.RaycastFilterType.Exclude;
					u660.FilterDescendantsInstances = { workspace.Players };
					u660.CollisionGroup = "Killers";
					u660.RespectCanCollide = true;
					local Model = Instance.new("Model", workspace.Map.Ingame);
					Model.Name = "GolemCracks" .. game.HttpService:GenerateGUID(false);
					u650.Maid:Add(Model);
					game.Debris:AddItem(Model, GolemFissure.CrackLifetime);
					u650:PCallAllClients("ListenForCrackRoots", Model);
					local u661 = 0;
					local LookVector = u650:GetPivot().LookVector;
					local u662 = Vector3.new(LookVector.X, 0, LookVector.Z);
					local Position = u650:GetPivot().Position;
					local u663 = Position;
					local u664 = GolemFissure.GroundProbeHeight or 6;
					local u665 = GolemFissure.GroundProbeDepth or 18;
					spawn(function()

						__playSound(u650, "FissureStomp", {
							RollOffMaxDistance = 250
						});
						local v666 = 0;
						local u667 = {};

						while u661 < GolemFissure.Distance do
							v666 = v666 + 1;
							local v668;

							if u661 <= 0 then
								v668 = Position;
							else
								v668 = u663 + u662 * GolemFissure.StudInterval;
							end;

							local v669 = v668 + Vector3.new(0, u664, 0);
							local v670 = workspace:Raycast(v669, Vector3.new(0, -(u664 + u665), 0), u660);

							if not v670 then
								return;
							end;

							__playSound(u650, "FissureExplosion", {
								Position = v670.Position,
								PlaybackSpeed = 0.9 + Random.new():NextNumber() * 0.20000000000000007
							});
							u650:PCallAllClients("OnGroundExplode", v670.Position, v670.Instance);
							Hitboxes:CreateHitbox(u650.Player, {
								Time = 0.04,
								Knockback = false,
								HitMultiple = true,
								ExecuteOnKill = false,
								Size = Vector3.new(1, 1, 1) * GolemFissure.HitboxSize,
								Shape = Enum.PartType.Ball,

								Damage = function(p671)

									if u667[p671] then
										return 0;
									end;

									u667[p671] = true;

									if tostring(p671.Parent) == "Survivors" then
										Actors:IncrementActorStats(u650.Player, {
											Action = "Hit Survivor with Fissure",
											RewardType = "EasyKillerAction"
										});
									else
										Actors:IncrementActorStats(u650.Player, {
											Action = "Hit Killer with Fissure",
											RewardType = "EasyKillerAction"
										});
									end;

									return GolemFissure.Damage;
								end,

								CFrame = CFrame.new(v670.Position),
								CastPoint = v670.Position + Vector3.new(0, 0.5, 0),
								Connections = {
									Hit = function(p672)

										local v673 = Util:GetActor(p672);
										local v674;

										if v673 and v673.GetPivot then
											v674 = v673:GetPivot();
										else
											v674 = p672:GetPivot();
										end;

										local Unit = (v674.Position - u650:GetPivot().Position).Unit;
										local v675 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6, 0)) * GolemFissure.KnockbackPower;
										p672.PrimaryPart.AssemblyLinearVelocity = v675;
										Ragdolls.AddProfile(p672, {
											Velocity = v675
										});
										Ragdolls.EnableRagdoll(p672, 1);
									end
								}
							});

							if u663 then
								local v676 = u663 - v670.Position;
								local Instance2 = v670.Instance;
								os.clock();
								local Part = Instance.new("Part");
								Part.CanCollide = false;
								Part.Anchored = true;
								Part.Transparency = u3 and 0.5 or 1;
								Part.CFrame = CFrame.lookAt(v670.Position + v676 / 2, v670.Position + v676);
								Part.Size = Vector3.new(GolemFissure.CrackWidth, GolemFissure.CrackHeight, v676.Magnitude);
								Part.CollisionGroup = "Killers";
								Part.Name = tostring(v666);
								Part.Color = Instance2.Color;
								Part.Material = Instance2.Material;
								Part.Parent = Model;
							end;

							u661 = u661 + GolemFissure.StudInterval;
							u663 = v670.Position;
							task.wait(GolemFissure.TimeInterval);
						end;
					end);
					delay(GolemFissure.Endlag, function()

						u650.AbilitiesDisabled = false;
					end);
				end);

				return "Golem";
			end;

			if p651 ~= "Plant" then
				if p651 == "Golem" then
					AnimationSupport.Track(u650, "GolemFissure"):Play(nil, nil, 0.8125);
					local GolemFissure = u650.Config.GolemFissure;
					task.delay(GolemFissure.Windup, function()

						Util:ApplyCameraShake(0.1, GolemFissure.Endlag);
					end);
				end;

				return;
			end;

			AnimationSupport.Track(u650, "Stigmatize"):Play(0.025, nil, 1.55);
			Util:ToggleSprinting("Blossom", false, Blossom.Windup + Blossom.Endlag);
		end
	},
	Unravel = {
		LayoutOrder = 5,
		Name = "Inflorescence",
		Icon = "rbxassetid://109425766636886",
		KeybindType = "AltAbility4",

		Callback = function(u677, p678)

			if not u2 then
				return;
			end;

			if u677.State.GolemSpawnLocked then
				return "Cancel";
			end;

			if u677.State.ControllingGolem then
				if u677.State.ControllingGolem.Empowered then
					return "Cancel";
				end;

				__pcallMethod("sv_ReleaseGolem", u677, u677.State.ControllingGolem);

				return "Release";
			end;

			local _, v679 = next(u677.State.Golems);

			if v679 then
				u677:PlayVoiceline("SwapGolem", {
					Priority = 2
				});
				__pcallMethod("sv_ControlGolem", u677, v679, "Control");

				return;
			end;

			if u677.Config.Oblation.Max > u677.State.Oblation then
				u677:SetCooldownOf("Unravel", 1);

				return "Cancel";
			end;

			Actors:IncrementActorStats(u677.Player, {
				Action = "Summoned a Golem",
				RewardType = "RegularKillerAction"
			});
			local v680 = u677:GetPivot();
			local v681 = u677.Config.Oblation.Max - u677.State.Oblation + 1;
			__pcallMethod("sv_DecreaseOblation", u677, u677.Config.Oblation.Max);
			__playSound(u677, "GolemSpawned", {
				Position = v680.Position
			});
			local v682 = u677.Config.Golem.BaseLifetime + u677.Config.Golem.LifetimePerOblation * v681;
			local u683 = sv_Golem.new(u677, v680, v682);
			local UUID = u683.UUID;
			u683.Lifetime = v682;
			u683.RemainingLifetime = v682;
			u683.LifetimeToken = 0;
			u677:PCallLocal("CreateGolem", {
				UUID = UUID,
				CFrame = v680,
				Lifetime = v682,
				RemainingLifetime = v682
			});
			u677:PCallAllClients("StartRoots");
			u677.Maid:Add(u683);
			u683.Empowered = false;
			u677.State.Golems[UUID] = u683;
			u683:AddCallback("OnDestroyed", function()

				__pcallMethod("sv_ReleaseGolem", u677, u683);

				if u683.Statue then
					__pcallMethod("sv_DestroyGolemStatue", u677, u683.Statue);
				end;

				u677.State.Golems[UUID] = nil;
				u677:PCallLocal("DestroyGolem", UUID);
				u677:PCallAllClients("HideAllRoots");
			end, "ServerOnDestroyed");
			__pcallMethod("sv_ControlGolem", u677, u683, "Newborn");
		end
	}
};

function u77.Created(p684, u685)
 resolveAzureGrabConfig(u685);
 AnimationSupport.Prepare(u685);

	local Config = u685.Config;
	u685.Maid = Maid.new();
	u685.Meta = {};
	u685.Instances = {};
	u685.State = {};
	u685.State.Oblation = Config.Oblation.Start;
	u685.State.OblationTickFlag = 0;
	u685.State.OblationProgress = 0;
	u685.State.KilledSurvivors = 0;
	u685.State.Constructs = {};
	u685.State.ConstructCreationIndex = 0;
	u685.State.Golems = {};
	u685.State.FlowersGenerated = {};
	u685.NetworkConnections = {};
	u685.ConnectionDictionary = {};
	u685.Rig:SetAttribute("Oblation", u685.State.Oblation);

	if not u2 then
		local v686 = u685.Player == u4;
		local u687 = nil;
		u685.NetworkConnections.PCallAllClients = { `{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT", function(p688, ...)

			__pcallMethod("cl_" .. p688, u685, ...);
		end);


		local function catchUpConstruct(model)
			if not (model and model:IsA("Model")) or model:GetAttribute("ConstructOwner") ~= u685.Player.UserId then
				return;
			end;
			local uuid, constructType = model:GetAttribute("ConstructUUID"), model:GetAttribute("ConstructType");
			local cframe = model:GetAttribute("ConstructCFrame");
			if not (uuid and constructType and typeof(cframe) == "CFrame") or clientDrawnConstructs[uuid] or model:GetAttribute("ConstructDead") then
				return;
			end;
			local data = { UUID = uuid, Type = constructType, Root = model.PrimaryPart, CFrame = cframe };
			__pcallMethod("cl_CreateConstruct", u685, data);
			local level = model:GetAttribute("ConstructPowerLevel");
			if clientDrawnConstructs[uuid] and level then
				__pcallMethod("cl_ConstructEvent", u685, { UUID = uuid, Type = constructType }, "SetPowerLevel", level, model:GetAttribute("ConstructSleepTimer") or 0);
			end;
		end;
		local ingame = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame");
		if ingame then
			task.defer(function()
				for _, child in ingame:GetChildren() do
					catchUpConstruct(child);
				end;
			end);

			local addedConnection = ingame.ChildAdded:Connect(function(child)
				if child:IsA("Model") then
					task.delay(1.5, function()
						if child.Parent then
							catchUpConstruct(child);
						end;
					end);
				end;
			end);
			u685.Rig.Destroying:Once(function()
				addedConnection:Disconnect();
			end);
		end;
		u685.NetworkConnections.BeginQTE = { `{u685.Player.Name}AzureBeginQTE`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureBeginQTE`, "REMOTE_EVENT", function(u689)

			local Behavior = require(u685.Config.Instances.ClientQTEModules.Behavior);
			local UI = require(u685.Config.Instances.ClientQTEModules.UI);
			u687 = Behavior.new(UI, u689);
			u687:AddCallback("OnDestroyed", function(p690)

				u687 = nil;
				Network:FireServerConnection(`{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT", u689, p690);
			end, "FireServer");
		end);
		u685.NetworkConnections.ServerForceEndQTE = { `{u685.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT", function(p691)

			if u687 and p691 == u687.WorkingOn then
				u687:Destroy();
			end;
		end);
		u685.NetworkConnections.awdangit = { `{u685.Player.Name}AzureQTEWarning`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureQTEWarning`, "REMOTE_EVENT", function(p692)

			Util:CreateWarning("son", p692);
		end);

		if v686 then
			u685.State.ActiveSeekers = {};
			u685.State.ConstructCounts = {
				GroundBulb = 0,
				Vine = 0
			};
			u685.NetworkConnections.PCallLocal = { `{u685.Player.Name}PCallLocal`, "REMOTE_EVENT" };
			Network:SetConnection(`{u685.Player.Name}PCallLocal`, "REMOTE_EVENT", function(p693, ...)

				__pcallMethod("lcl_" .. p693, u685, ...);
			end);
			u685.NetworkConnections.GetHover = { `{u685.Player.Name}AzureGetHover`, "REMOTE_FUNCTION" };
			Network:SetConnection(`{u685.Player.Name}AzureGetHover`, "REMOTE_FUNCTION", function()

				return u685.State.SelectedGolem and { u685.State.SelectedGolem, "Golem" } or (u685.State.SelectedSeeker and { u685.State.SelectedSeeker, "Seeker" } or nil);
			end);
			local u694 = u4:GetAttribute("Device") or "PC";
			local CurrentCamera = workspace.CurrentCamera;
			local u695 = u4:GetMouse();
			local u696 = u685.Config.Instances.OhMyGodBruh:Clone();
			u696.Parent = u4.PlayerGui.TemporaryUI;
			u685.Maid:Add(u696);

			if Device:GetPlayerDevice() == "Mobile" then
				u696.Position = UDim2.fromScale(0.9, 0.075);
			end;

			u685.Cache.OblationAbilityLocks = u685.Cache.OblationAbilityLocks or {};

			local function setOblationLock(p697, p698)

				if p698 == u685.Cache.OblationAbilityLocks[p697] then
					return;
				end;

				u685.Cache.OblationAbilityLocks[p697] = p698;
				Util:ToggleLockForAbilityIcon(p697, "Oblation", p698);
			end;

			local u699 = -1;
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			u685.ConnectionDictionary.LocalTick = RunService.Heartbeat:Connect(function(p700)

				local v701 = 1 - 0.95 ^ (p700 * 60);
				local v702 = u685.Rig:GetAttribute("Oblation") or 0;
				local Start = u685.Config.Oblation.Start;
				local v703 = math.clamp((v702 - Start) / (u685.Config.Oblation.Max - Start), 0, 1);

				if v702 ~= u699 then
					TweenService:Create(u696.Fill, TweenInfo.new(0.3), {
						Size = UDim2.fromScale(1.5, v703 * 0.9 + 0.35)
					}):Play();
					u699 = v702;
				end;

				if math.abs(v703 - 1) <= 0.001 then
					NumberValue.Value = math.lerp(NumberValue.Value, 90, v701);
				elseif math.abs(v703) <= 0.001 then
					NumberValue.Value = math.lerp(NumberValue.Value, 0, v701);
				end;

				local Spawn = u696.Spawn;
				Spawn.Rotation = Spawn.Rotation + NumberValue.Value * p700;
				local Spawn2 = u696.Spawn;
				Spawn2.Rotation = Spawn2.Rotation % 360;

				if u685.State.ControllingGolem then
					u685.State.LastCameraCFrame = CurrentCamera.CFrame;
					u685.State.LastCameraFocus = CurrentCamera.Focus;
				end;

				local v704;

				if u694 == "PC" then
					v704 = CurrentCamera:ScreenPointToRay(u695.X, u695.Y);
				else
					v704 = Ray.new(CurrentCamera.CFrame.Position, CurrentCamera.CFrame.LookVector);
				end;

				local v705 = Ray.new(v704.Origin, v704.Direction.Unit * 450);
				local v706 = RaycastParams.new();
				v706.CollisionGroup = "Killers";
				v706.FilterDescendantsInstances = {};
				v706.FilterType = Enum.RaycastFilterType.Include;

				if u685.State.ControllingGolem then
					u685.State.SelectedSeeker = nil;
					u685.State.SelectedGolem = nil;
				else
					for _, v in pairs(u685.State.ActiveSeekers) do
						if v.HoverHitbox and (v.HoverHitbox:GetAttribute("UUID") and v.Selectable) then
							v706:AddToFilter(v.HoverHitbox);
						end;
					end;

					local v707 = workspace:Spherecast(v705.Origin, 7, v705.Direction, v706);

					if v707 and v707.Instance then
						local v708 = v707.Instance:GetAttribute("UUID");
						u685.State.SelectedSeeker = v708;
						u685.State.SelectedGolem = nil;
					else
						u685.State.SelectedSeeker = nil;
						u685.State.SelectedGolem = nil;
					end;
				end;

				for i, _ in pairs(u685.State.ActiveSeekers) do
					__pcallMethod("cl_ConstructEvent", u685, {
						Type = "Seeker",
						UUID = i
					}, "UpdateSelectionStatus", i == u685.State.SelectedSeeker);
				end;

				for _, v in pairs(u685.State.Golems) do
					local Highlight = v.Highlight;

					if Highlight and v.Statue then
						__pcallMethod("lcl_ToggleStatueHighlight", u685, Highlight, false);
					end;
				end;

				local v709 = u685.State.ControllingGolem ~= nil;
				local v710 = next(u685.State.Golems) ~= nil;
				u685.Behavior.Abilities.Unravel.Name = v709 and "Burrowing" or (v710 and "Control" or (u685.State.SelectedSeeker and "Create" or "Inflorescence"));
				local v711 = not (v709 or v710) and v702 < 15;

				if v711 == u685.Cache.OblationAbilityLocks.Unravel then
					return;
				end;

				u685.Cache.OblationAbilityLocks.Unravel = v711;
				Util:ToggleLockForAbilityIcon("Unravel", "Oblation", v711);
			end);
			Network:SetConnection("SetTrackingMousePosition", "REMOTE_EVENT", function(p712)

				u685.State.TrackingMousePosition = not p712 or false;

				if p712 then
					TweenService:Create(Util:CreateFOVMultiplier(u4, 1.2, "AzureAiming", 0.7), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Value = 1
					}):Play();
					u685.State.MousePosition = p712;
					RunService:UnbindFromRenderStep("MouseTracking");

					return;
				end;

				spawn(function()

					__pcallMethod("lcl_StartMouseTracking", u685);
				end);
				RunService:BindToRenderStep("MouseTracking", 1, function()

					local CFrame2 = workspace.CurrentCamera.CFrame;
					local Unit = CFrame2.LookVector;
					u685.State.MousePosition = Unit;
					Network:FireServerConnection(`{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", Unit);
				end);
				TweenService:Create(Util:CreateFOVMultiplier(u4, 1, "AzureAiming"), TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Value = 1.2
				}):Play();
			end);
		end;

		return;
	end;

	task.spawn(function()















	end);

	function u685.PCallAllClients(p713, p714, ...)

		Network:FireAllClientConnection(`{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT", p714, ...);
	end;

	function u685.PCallLocal(p715, p716, ...)

		Network:FireClientConnection(u685.Player, `{u685.Player.Name}PCallLocal`, "REMOTE_EVENT", p716, ...);
	end;

	u685.NetworkConnections.EndAzureQTE = { `{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT" };
	Network:SetConnection(`{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT", function(p719, p720, p721)

		local v722;

		if p719 then
			v722 = p719.Character;
		else
			v722 = p719;
		end;

		if not v722 or (not Util:IsAlive(v722) or (tostring(v722.Parent) ~= "Survivors")) then
			return;
		end;

		local v723 = nil;

		for _, v in pairs(u685.State.Constructs) do
			if p720 == v.Root then
				v723 = v;
				break;
			end;
		end;

		if not v723 or p719 ~= v723.WorkedOnBy then
			return;
		end;

		if Util:GetActor(p719) and p721 then
			Actors:IncrementActorStats(p719, {
				Action = "Disarmed an Azure trap",
				Money = 5,
				EXP = 5,
				RewardType = nil
			});
		end;

		v723:GiveCharacterAtropa(p719.Character, u685.Config.AtropaOnDefuse);
		v723:EndQTE(p721);
	end);
	u685.NetworkConnections.UpdateMouse = { `{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT" };
	Network:SetConnection(`{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", function(p724, p725)

		if p724 ~= u685.Player then
			p724:Kick();

			return;
		end;

		if typeof(p725) ~= "Vector3" or p725.X ~= p725.X or p725.Y ~= p725.Y
			or p725.Z ~= p725.Z or p725.Magnitude == math.huge then
			return;
		end;

		local v726 = (p725.Magnitude <= 0.001 or math.isinf(p725.Magnitude)) and Vector3.new(0, 0, 1) or p725;
		u685.State.MousePosition = v726;
		u685.State.LastMouseUpdate = os.clock();
	end);
	u685.NetworkConnections.Grab = { `{u685.Player.Name}AzureRequestGrab`, "REMOTE_FUNCTION" };
	Network:SetConnection(`{u685.Player.Name}AzureRequestGrab`, "REMOTE_FUNCTION", function(p727, u728)

		if p727 ~= u685.Player then
			return false;
		end;

		if not u685.State.HomingActive then
			return false;
		end;

		if not Hitboxes:LineOfSight(u685.Rig, u728) then
			return false;
		end;

		u685.AbilitiesDisabled = true;
		u685.DisabledAbilities = {};
		spawn(function()

			u685.State.HomingActive = false;
			__pcallMethod("sv_GrabSurvivor", u685, u728);
		end);

		return true;
	end);
	u685.State.RootDistances = { {
			Distance = 0,
			Origin = nil
		}, {
			Distance = 3.3333333333333335,
			Origin = nil
		}, {
			Distance = 6.666666666666667,
			Origin = nil
		} };
	local u729 = Vector3.new(0, 0, 0);
	u685.Maid:Add(RunService.Heartbeat:Connect(function()

		local v730 = {};
		local v731 = u685.Rig.PrimaryPart.Position + Vector3.new(0, -u685.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		local Magnitude = (v731 - u729).Magnitude;

		if Magnitude <= 0.001 then
			return;
		end;

		for _, v in pairs(u685.State.RootDistances) do
			if v.Origin == nil then
				v.Origin = v731;
			end;

			local v732 = v.Distance + Magnitude;

			if v732 >= 10 then
				v730[#v730 + 1] = { v.Origin, v731 };
				v732 = v732 % 10;
				v.Origin = v731;
			end;

			v.Distance = v732;
		end;

		u729 = v731;

		if not u685.State.ControllingGolem then
			return;
		end;

		for _, v in pairs(v730) do
			local v733 = v[1] - v[2];
			u685:PCallAllClients("GREP", CFrame.new(v[2], v[2] + (v733.Magnitude <= 0.001 and Vector3.new(0, 0, 1) or v733.Unit)) * CFrame.new((math.random() - 0.5) / 0.5 * 5 / 4, 0, -5), Vector3.new(5, 0, 10), false);
		end;
	end));
end;

function u77.Destroyed(p734, p735)

	if p735.Destroyed then
		return;
	end;

	p735.Destroyed = true;
	if u2 and p735.State and p735.State.AzureGrabCleanup then
		p735.State.AzureGrabCleanup();
	end;

	if u1 then
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p735, false);
		__pcallMethod("lcl_ResetGrabVisuals", p735);
		__pcallMethod("lcl_SetGrabSprintDisabled", p735, false);
		p735.LookFlag = nil;
		if p735.State then p735.State.GrabAimingSequence = nil end;
		if p735.Rig then p735.Rig:SetAttribute("AzureGrabFacing", nil) end;
		__pcallMethod("lcl_SetGrabAbilityLocks", p735, false);
		__pcallMethod("lcl_SetGrabStaminaRegenReduction", p735, false);
		__pcallMethod("lcl_ClearRemoveAllFlowers", p735);
	end;

	p735.Maid:Destroy();

	for i, v in p735.ConnectionDictionary do
		v:Disconnect();
		p735.NetworkConnections[i] = nil;
	end;

	for i, v in p735.NetworkConnections do
		Network:RemoveConnection(v[1], v[2]);
		p735.NetworkConnections[i] = nil;
	end;

	for _, v in p735.Instances do
		if typeof(v) == "table" then
			for _, v2 in v do
				if v2 and v2.Parent then
					v2:Destroy();
				end;
			end;
		else
			v:Destroy();
		end;
	end;
end;

function u77.OnIntroduction(p736, u737, p738, u739)

	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 3);
	local CurrentCamera = workspace.CurrentCamera;

	local function __initialize()

		Lighting:SetCustomLighting(u737.Config.Instances.VictoryLighting);
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
		Util:PlayDummyCutsceneAnimations(u737, u739, "Introduction");

		if not CurrentCamera then
			return;
		end;

		CurrentCamera.FieldOfView = 18;
	end;

	workspace.Misc:WaitForChild(u737.Player.Name .. "CameraRig", 3);
	local v740 = u737.Config.Instances.Spawn:Clone();
	v740.PrimaryPart.Anchored = true;
	v740:PivotTo(KillerCutsceneBackground.PrimaryPart.CFrame);
	v740.Parent = KillerCutsceneBackground;
	game.Debris:AddItem(v740, 15);
	local v741 = AnimationSupport.Load(Util, v740, (u737.Config.Animations.Introduction or {}).SpawnRig, true);
	v741:Play(0);
	local v742 = os.clock();
	v741.TimePosition = os.clock() - v742;
	spawn(__initialize);
	task.delay(u739, function()

		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
		Lighting:SetAsCurrentLighting();
	end);
	task.wait(1.2666666666666666);
	local MassInfectionShockwaveVignette = u737.Config.Instances.MassInfectionShockwaveVignette;
	local u743;

	if MassInfectionShockwaveVignette then
		u743 = MassInfectionShockwaveVignette:Clone();
	else
		u743 = MassInfectionShockwaveVignette;
	end;

	u743.Name = "AZUREQUICKSHINE";
	u743.Parent = u737.Player.PlayerGui;
	local u744 = u743:FindFirstChildOfClass("ImageLabel");

	if MassInfectionShockwaveVignette then
		u744.ImageTransparency = 1;
		TweenService:Create(u744, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play();
		task.delay(0.2, function()

			TweenService:Create(u744, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play();
		end);
		task.delay(1, function()

			u743:Destroy();
		end);
	end;

	task.wait(1.5333333333333334);
	local MassInfectionShockwaveVignette2 = u737.Config.Instances.MassInfectionShockwaveVignette;
	local u745;

	if MassInfectionShockwaveVignette2 then
		u745 = MassInfectionShockwaveVignette2:Clone();
	else
		u745 = MassInfectionShockwaveVignette2;
	end;

	u745.Name = "AZUREQUICKSHINE";
	u745.Parent = u737.Player.PlayerGui;
	local u746 = u745:FindFirstChildOfClass("ImageLabel");

	if MassInfectionShockwaveVignette2 then
		u746.ImageTransparency = 1;
		TweenService:Create(u746, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play();
		task.delay(0.2, function()

			TweenService:Create(u746, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play();
		end);
		task.delay(1, function()

			u745:Destroy();
		end);
	end;
end;

function u77.OnVictory(p747, p748, u749, u750, u751)

	if p748 ~= "Start" then
		if p748 == "End" then
			Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
			Lighting:SetAsCurrentLighting();
			local AzureStabCC = u4.PlayerGui:FindFirstChild("AzureStabCC");

			if AzureStabCC then
				AzureStabCC:Destroy();
			end;

			local AzureStabCC2 = u4.PlayerGui:FindFirstChild("AzureStabCC2");

			if AzureStabCC2 then
				AzureStabCC2:Destroy();
			end;
		end;

		return;
	end;

	Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
	local CurrentCamera = workspace.CurrentCamera;
	CurrentCamera.FieldOfView = 40;
	Lighting:SetCustomLighting(u749.Config.Instances.VictoryLighting);
	task.spawn(function()

		local v752 = os.clock();
		local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
		local v753 = u749.Config.Instances.GhostKnife:Clone();
		v753.Parent = u750.PrimaryPart;
		v753.GhostWeld.Part0 = u750["Right Arm"];
		game.Debris:AddItem(v753, 15);
		local v754 = u749.Config.Instances.Golem:Clone();
		u749.Config.Instances.AnimController:Clone().Parent = v754;
		v754.PrimaryPart.Anchored = true;
		v754:PivotTo(KillerCutsceneBackground.PrimaryPart.CFrame);
		v754.Parent = KillerCutsceneBackground;
		v754:PivotTo(v754:GetPivot() * CFrame.new(0, -3, 0) * CFrame.Angles(0, 0, 0));
		game.Debris:AddItem(v754, 15);
		local v755 = AnimationSupport.Load(Util, v754, "rbxassetid://117770287268670", true);
		v755:Play(0);
		v755.TimePosition = os.clock() - v752;
		TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			FieldOfView = 55
		}):Play();
		task.wait(4.25);
		local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting);
		ColorCorrectionEffect.Name = "AzureStabCC";
		ColorCorrectionEffect.Contrast = 0;
		ColorCorrectionEffect.Brightness = 0;
		ColorCorrectionEffect.Saturation = 0;
		ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1);
		TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			Brightness = 0,
			Contrast = 1,
			Saturation = 4,
			TintColor = Color3.new(0.72549, 0, 0.92549)
		}):Play();
		game.Debris:AddItem(ColorCorrectionEffect, u751);
		TweenService:Create(CurrentCamera, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			FieldOfView = 65
		}):Play();
		task.wait(2.5833333333333335);
		local ColorCorrectionEffect2 = Instance.new("ColorCorrectionEffect", game.Lighting);
		ColorCorrectionEffect2.Name = "AzureStabCC2";
		ColorCorrectionEffect2.Contrast = 0;
		ColorCorrectionEffect2.Brightness = 0;
		ColorCorrectionEffect2.TintColor = Color3.new(1, 1, 1);
		game.Debris:AddItem(ColorCorrectionEffect2, u751);
		TweenService:Create(ColorCorrectionEffect2, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Brightness = -2,
			Contrast = 1,
			Saturation = 3,
			TintColor = Color3.new(0, 0, 0)
		}):Play();
	end);
end;

function u77.OnInflictedDamage(p756, p757, p758)

	__pcallMethod("sv_AddOblationProgress", p756, p758 * p756.Config.Oblation.BuildPerDamage);
end;

function u77.OnKill(p759, p760, p761)
	if p760.Parent == workspace.Players.Survivors or workspace:GetAttribute("FriendlyFire") then
		local State = p759.State;
		State.KilledSurvivors = State.KilledSurvivors + 1;
	end;
end;

function u77.OnExecution(_,actor,victim)
 return require(script.ExecutionCompatibility).Run(actor,victim)
end;


return u77;
]==========])
targets[ [==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========] ]=module([==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],[==========[-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- Bytecode (Base64):
-- DgPTAQ9nZXRBY3RpdmVPYmplY3QJSXNQbGF5aW5nBFN0b3ANc3RvcEFuaW1hdGlvbg5HZXREZXNjZW5kYW50cwtCbG9vbWluZ1ZGWAxHZXRBdHRyaWJ1dGUPUGFydGljbGVFbWl0dGVyA0lzQQRCZWFtBVRyYWlsB0VuYWJsZWQKUG9pbnRMaWdodAlTcG90TGlnaHQMU3VyZmFjZUxpZ2h0DnNldEJsb29taW5nVkZYFVdpdGhlclRpbWVyQ29ubmVjdGlvbgpEaXNjb25uZWN0DldpdGhlclRpbWVyR3VpB0Rlc3Ryb3kQY2xlYXJXaXRoZXJUaW1lcgpBbmltYXRpb25zDENvb2xkb3duTG9vcAZMb29wZWQEUGxheQhjb29sZG93bgZ0eXBlb2YGbnVtYmVyBE1ldGEMU2xlZXBpbmdUaW1lBXRhYmxlE2dldFNsZWVwaW5nRHVyYXRpb24EVGltZQ5GaW5kRmlyc3RDaGlsZAdEaXNwbGF5CVRleHRMYWJlbA9nZXRUaW1lckRpc3BsYXkGUGFyZW50Am9zBWNsb2NrBG1hdGgDbWF4AyUqcwtSb3VuZE51bWJlcgZmb3JtYXQEVGV4dAVNb2RlbAtQcmltYXJ5UGFydA9UaW1lR3VpVGVtcGxhdGUFQ2xvbmUMQmlsbGJvYXJkR3VpB0Fkb3JuZWUVU3R1ZHNPZmZzZXRXb3JsZFNwYWNlCUhlYXJ0YmVhdAdDb25uZWN0EHN0YXJ0V2l0aGVyVGltZXIFT3duZXILTG9jYWxQbGF5ZXIISW5zdGFuY2UDbmV3CUhpZ2hsaWdodBdBenVyZVRyYXBPd25lckhpZ2hsaWdodAROYW1lBEVudW0SSGlnaGxpZ2h0RGVwdGhNb2RlC0Fsd2F5c09uVG9wCURlcHRoTW9kZQZDb2xvcjMHZnJvbVJHQglGaWxsQ29sb3IMT3V0bGluZUNvbG9yEEZpbGxUcmFuc3BhcmVuY3kTT3V0bGluZVRyYW5zcGFyZW5jeRFhZGRPd25lckhpZ2hsaWdodBJSb2xsT2ZmTWF4RGlzdGFuY2USUm9sbE9mZk1pbkRpc3RhbmNlBlZvbHVtZRdUcmFja2luZ0NoYXJhY3RlckFjdGl2ZQZpcGFpcnMJd29ya3NwYWNlB1BsYXllcnMJU3Vydml2b3JzC0dldENoaWxkcmVuB0lzQWxpdmUMVW5kZXRlY3RhYmxlCFBvc2l0aW9uBkNGcmFtZQlNYWduaXR1ZGUIRmFjZVJvb3QOQmV6aWVyRW5kcG9pbnQBWAFZAVoHVmVjdG9yMwZBbmdsZXMDZXhwBExlcnAHUGl2b3RUbwhFbmRQb2ludApTdGFydFBvaW50DENvbnRyb2xQb2ludAVBbHBoYQpJc1dpdGhlcmVkCkxvb2tWZWN0b3IDRG90BWNsYW1wBGFjb3MNRmFjZVR1cm5TcGVlZANtaW4LRWFzaW5nU3R5bGUFQ3ViaWMPRWFzaW5nRGlyZWN0aW9uA091dAhHZXRWYWx1ZQdTY2FsZVRvCEFuY2hvcmVkA01hcAZJbmdhbWUOTG9jYWxIaWdobGlnaHQccmJ4YXNzZXRpZDovLzEwNDc5Mjc2OTAyMTU5MgdDaGFuZ2VkA0FkZAhSb290UGFydARCb25lFUZpbmRGaXJzdENoaWxkT2ZDbGFzcwZpbnNlcnQIR2V0UGl2b3QTQW5pbWF0aW9uQ29udHJvbGxlcghBbmltYXRvcgVwYWlycwlBbmltYXRpb24LQW5pbWF0aW9uSWQNTG9hZEFuaW1hdGlvbgpXaXRoZXJMb29wBE1haWQHSXNMb2NhbAdJc0F3YWtlB1RpbWVHdWkLRGVmdXNlU291bmQGU291bmRzDFdhcm5pbmdTb3VuZAdTcGF3bkluBElkbGUSQmV6aWVyQm9uZVRyYWNraW5nDVJlbmRlclN0ZXBwZWQEVVVJRAZDcmVhdGULV2l0aGVyVG9rZW4GV2FrZXVwBEdyYWIIR3JhYklkbGUFTGV0R28MV2l0aGVyV2FrZXVwDVdpdGhlclN0YXJ0dXAHU3RvcHBlZAZXaXRoZXINU2V0UG93ZXJMZXZlbARIZWFkDk9uQ2hhcmFjdGVySGl0Ck9uUmVsZWFzZWQEUGFydAR0YXNrBHdhaXQNTGluZVRoaWNrbmVzcwRnYW1lDFR3ZWVuU2VydmljZQlUd2VlbkluZm8EUXVhZAJJbgxFcGlsZXBzeU1vZGUPR2V0U2V0dGluZ1ZhbHVlBXNwYXduBWRlbGF5CE9uQXR0YWNrC0Nvb2xkb3duRW5kB09uUmVhZHkGT25NaXNzAVIBRwFCBWFsdGVyC1dhcm5pbmdGbGFnC09HQ29sb3JGbGFnCURlbnlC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

-- decompilation:
local t1 = {}
local t2 = {
	Wakeup = "rbxassetid://139720883651202",
	Die = "rbxassetid://118195533623397",
	Grab = "rbxassetid://87758029542301",
	LetGo = "rbxassetid://136119703850698",
	Idle = "rbxassetid://98311198007192",
	SpawnIn = "rbxassetid://86350197579971",
	GrabIdle = "rbxassetid://96227619760024"
}
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

game:GetService("Debris")
require(ReplicatedStorage.Modules.PredictProjectile)

local Util = require(ReplicatedStorage.Modules.Util)
local AnimationSupport = require(ReplicatedStorage.Assets.Killers.Azure.Behavior.OptionalAnimations)
local Maid = require(ReplicatedStorage.Modules.Misc.Maid)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local t3 = {}

local function getActiveObject(s1: string) -- line: 34
	-- upvalues: t3 (copy)
	return t3[s1]
end
local function stopAnimation(p1) -- line: 38
	if p1 and p1.IsPlaying then
		p1:Stop()
	end
end
local function setBloomingVFX(p2, b1: boolean) -- line: 44
	for _, descendant in p2:GetDescendants() do
		if descendant:GetAttribute("BloomingVFX") == true then
			if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") then
				descendant.Enabled = b1
			elseif descendant:IsA("PointLight") or descendant:IsA("SpotLight") or descendant:IsA("SurfaceLight") then
				descendant.Enabled = b1
			end
		end
	end
end
local function clearWitherTimer(p3) -- line: 58
	if p3.WitherTimerConnection then
		p3.WitherTimerConnection:Disconnect()
		p3.WitherTimerConnection = nil
	end

	if p3.WitherTimerGui then
		p3.WitherTimerGui:Destroy()
		p3.WitherTimerGui = nil
	end
end
local function cooldown(p4) -- line: 70
	p4.Animations.CooldownLoop.Looped = true
	p4.Animations.CooldownLoop:Play(0.5, 0.9)
end
local function getSleepingDuration(p5, n1: number?) -- line: 75
	if typeof(n1) == "number" then
		return n1
	end

	local v30 = p5.Meta and p5.Meta.SleepingTime

	if typeof(v30) == "number" then
		return v30
	end

	if typeof(v30) == "table" then
		return v30[1] or (v30[2] or (v30[3] or 0))
	end

	return 0
end
local function getTimerDisplay(p6) -- line: 90
	local Time = p6:FindFirstChild("Time")

	if not Time then
		return nil
	end

	local Display = Time:FindFirstChild("Display")

	if Display and Display:IsA("TextLabel") then
		return Display
	end

	return nil
end
local function startWitherTimer(p7, n2: number?) -- line: 104
	-- upvalues: Util (copy), RunService (copy)
	local Model = p7.Model

	if not Model or (not Model.PrimaryPart or not p7.TimeGuiTemplate) then
		return
	end

	if p7.WitherTimerConnection then
		p7.WitherTimerConnection:Disconnect()
		p7.WitherTimerConnection = nil
	end

	if p7.WitherTimerGui then
		p7.WitherTimerGui:Destroy()
		p7.WitherTimerGui = nil
	end

	if typeof(n2) == "number" then
	else
		local v37 = p7.Meta and p7.Meta.SleepingTime

		n2 = if typeof(v37) ~= "number" then typeof(v37) ~= "table" and 0 or (v37[1] or (v37[2] or (v37[3] or 0))) else v37
	end

	local v38 = n2

	if v38 <= 0 then
		return
	end

	local clone = p7.TimeGuiTemplate:Clone()

	clone.Parent = Model.PrimaryPart

	if clone:IsA("BillboardGui") then
		clone.Adornee = Model.PrimaryPart
		clone.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
	end

	local Time = clone:FindFirstChild("Time")
	local v41

	if not Time then
		v41 = nil
	else
		local Display = Time:FindFirstChild("Display")

		v41 = if not Display or not Display:IsA("TextLabel") then nil else Display
	end

	local v43 = v41

	if v43 then
		v43.Text = `{ Util:RoundNumber(v38, 1) }s`
	end

	p7.WitherTimerGui = clone

	local elapsed = os.clock()

	p7.WitherTimerConnection = RunService.Heartbeat:Connect(function() -- line: 132
		-- upvalues: clone (copy), p7 (copy), v38 (copy), elapsed (copy), v43 (copy), Util (copy)
		if not clone or not clone.Parent then
			local v126 = p7

			if v126.WitherTimerConnection then
				v126.WitherTimerConnection:Disconnect()
				v126.WitherTimerConnection = nil
			end

			if v126.WitherTimerGui then
				v126.WitherTimerGui:Destroy()
				v126.WitherTimerGui = nil
			end

			return
		end

		local v127 = math.max(v38 - (os.clock() - elapsed), 0)

		if v43 then
			v43.Text = `{ Util:RoundNumber(v127, 1) }s`
		end

		if v127 <= 0 then
			local v128 = p7

			if v128.WitherTimerConnection then
				v128.WitherTimerConnection:Disconnect()
				v128.WitherTimerConnection = nil
			end

			if v128.WitherTimerGui then
				v128.WitherTimerGui:Destroy()
				v128.WitherTimerGui = nil
			end
		end
	end)
end
local function addOwnerHighlight(t4: {[any]: any}, p8, _) -- line: 149
	-- upvalues: Players (copy)
	if t4.Owner ~= Players.LocalPlayer then
		return
	end

	local Highlight = Instance.new("Highlight")

	Highlight.Name = "AzureTrapOwnerHighlight"
	Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	Highlight.FillColor = Color3.fromRGB(58, 32, 80)
	Highlight.OutlineColor = Color3.fromRGB(187, 98, 255)
	Highlight.FillTransparency = 0.45
	Highlight.OutlineTransparency = 0
	Highlight.Parent = p8

	return Highlight
end

function t1.Create(t5: {[any]: any}, actor) -- line: 166
	-- upvalues: Maid (copy), setBloomingVFX (copy), addOwnerHighlight (copy), Sounds (copy), t2 (copy), Players (copy), Util (copy), RunService (copy), TweenService (copy), t3 (copy)
	local t6 = {}
	local clone = t5.Model:Clone()
	local v52 = Maid.new()

	clone.PrimaryPart.Anchored = true
	clone:ScaleTo(0.01)
	clone:PivotTo(t5.CFrame)
	clone.Parent = workspace.Map.Ingame
	setBloomingVFX(clone, true)
	t6.LocalHighlight = addOwnerHighlight(t5, clone)

	local v53 = Sounds:Play("rbxassetid://104792769021592", {
		Looped = true,
		Parent = clone.PrimaryPart
	})

	v53.Changed:Connect(function(property: string) -- line: 184
		-- upvalues: v53 (copy)
		if property == "RollOffMaxDistance" then
			v53[property] = 90

			return
		end

		if property == "RollOffMinDistance" then
			v53[property] = 10

			return
		end

		if property == "Volume" then
			v53[property] = 0.7
		end
	end)
	v53.RollOffMaxDistance = 90
	v53.RollOffMinDistance = 10
	v53.Volume = 0.7
	v52:Add(v53)

	local t7 = {}
	local Bone = clone.RootPart.Bone

	for _ = 1, 8 do
		Bone = Bone:FindFirstChildOfClass("Bone")
		table.insert(t7, Bone)
	end

	clone:GetPivot()

	local t8 = {}
	local Animator = clone.AnimationController.Animator
	local t9 = {}

	for k, v in pairs(t2) do
		t9[k] = v
	end

	for k, v in pairs(t5.Animations or {}) do
		t9[k] = v
	end

	for k, v in pairs(t9) do
		t8[k] = AnimationSupport.LoadAnimator(Animator, v, k)
		v52:Add(t8[k])
	end

	if t8.WitherLoop then
		t8.WitherLoop.Looped = true
	end

	t6.Maid = v52
	t6.Model = clone
	t6.IsLocal = Players.LocalPlayer == t5.Owner
	t6.BezierEndpoint = nil
	t6.IsAwake = false
	t6.Animations = AnimationSupport.Table(t8)
	t6.Meta = t5.Meta
	t6.TimeGuiTemplate = t5.TimeGui
	t6.WarningSound = t5.DefuseSound or t5.Meta.Sounds and t5.Meta.Sounds.DefuseSound
	t6.FaceRoot = nil
	t6.Animations.SpawnIn:Play()
	t6.Animations.Idle:Play()

	local v67 = Util:BezierBoneTracking(clone.PrimaryPart, t7, clone.PrimaryPart.CFrame.Position + Vector3.new(0, 4, 0), clone.PrimaryPart.CFrame.Position, clone.PrimaryPart.CFrame.Position, 0, 1)
	local elapsed = os.clock()
	local n3 = 0
	local connection = RunService.RenderStepped:Connect(function(dt: number) -- line: 248
		-- upvalues: t6 (copy), n3 (ref), Util (copy), t5 (copy), clone (copy), v67 (copy), elapsed (copy), TweenService (copy)
		if not t6.TrackingCharacterActive and os.clock() - n3 > 0.25 then
			n3 = os.clock()

			local v131 = nil
			local n4 = 1e999

			for _, child in ipairs(workspace.Players.Survivors:GetChildren()) do
				if Util:IsAlive(child) and not child:GetAttribute("Undetectable") then
					local PrimaryPart = child.PrimaryPart

					if PrimaryPart then
						local Magnitude = (PrimaryPart.Position - t5.CFrame.Position).Magnitude

						if Magnitude < n4 then
							n4 = Magnitude
							v131 = PrimaryPart
						end
					end
				end
			end
			
			if workspace:GetAttribute("FriendlyFire") then
				
				for _, child in ipairs(workspace.Players.Killers:GetChildren()) do
					if t5.Owner and child == t5.Owner.Character then continue end
				if Util:IsAlive(child) and not child:GetAttribute("Undetectable") then
					local PrimaryPart = child.PrimaryPart

					if PrimaryPart then
						local Magnitude = (PrimaryPart.Position - t5.CFrame.Position).Magnitude

						if Magnitude < n4 then
							n4 = Magnitude
							v131 = PrimaryPart
						end
					end
				end
			end
			end
			
			

			t6.FaceRoot = v131
		end

		if t6.BezierEndpoint then
			local BezierEndpointPosition = t6.BezierEndpoint.Position
			local vector3 = Vector3.new(BezierEndpointPosition.X, clone.PrimaryPart.Position.Y, BezierEndpointPosition.Z)

			if (vector3 - clone.PrimaryPart.Position).Magnitude > 1.5 then
				local v139 = CFrame.new(clone.PrimaryPart.Position, vector3) * CFrame.Angles(0, 3.141592653589793, 0)

				clone:PivotTo(clone.PrimaryPart.CFrame:Lerp(v139, 1 - math.exp(dt * -15)))
			end

			v67.EndPoint = t6.BezierEndpoint.Position
			v67.StartPoint = clone.PrimaryPart.CFrame.Position + Vector3.new(0, 4, 0)

			local v140 = t6.BezierEndpoint.Position - clone.PrimaryPart.Position

			v67.ControlPoint = clone.PrimaryPart.Position + v140 * 0.2 + Vector3.new(0, 8, 0)
			v67.Alpha = 1
		elseif not t6.IsWithered then
			v67.Alpha = 0

			if t6.FaceRoot then
				local vector3 = Vector3.new(t6.FaceRoot.Position.X, clone.PrimaryPart.Position.Y, t6.FaceRoot.Position.Z)
				local v142 = CFrame.new(clone.PrimaryPart.Position, vector3) * CFrame.Angles(0, 3.141592653589793, 0)
				local v143 = math.clamp(math.acos((math.clamp(clone.PrimaryPart.CFrame.LookVector:Dot(v142.LookVector), -1, 1))) * 10, 1.5, 12)

				t6.FaceTurnSpeed = t6.FaceTurnSpeed or 0

				local v144 = not (v143 > t6.FaceTurnSpeed) and 6 or 10
				local v145 = t6

				v145.FaceTurnSpeed = v145.FaceTurnSpeed + (v143 - t6.FaceTurnSpeed) * (1 - math.exp(-v144 * dt))

				local v146 = clone.PrimaryPart.CFrame:Lerp(v142, 1 - math.exp(-t6.FaceTurnSpeed * dt))

				clone:PivotTo(v146)
			end
		end

		local v147 = os.clock() - elapsed

		if v147 <= 1.4 then
			local Value = TweenService:GetValue(math.min(v147 / 1.3, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

			clone:ScaleTo(Value * 3.12)
		end
	end)

	v52:Add(v67)
	v52:Add(connection)
	t3[t5.UUID] = t6
end
function t1.Wither(s2: string) -- line: 325
	-- upvalues: t3 (copy)
	local v72 = t3[s2]

	if not v72 then
		return
	end

	if v72.IsWithered then
		return
	end

	v72.IsWithered = true
	v72.BezierEndpoint = nil
	v72.TrackingCharacterActive = nil

	local Idle = v72.Animations.Idle

	if Idle and Idle.IsPlaying then
		Idle:Stop()
	end

	local Wakeup = v72.Animations.Wakeup

	if Wakeup and Wakeup.IsPlaying then
		Wakeup:Stop()
	end

	local Grab = v72.Animations.Grab

	if Grab and Grab.IsPlaying then
		Grab:Stop()
	end

	local GrabIdle = v72.Animations.GrabIdle

	if GrabIdle and GrabIdle.IsPlaying then
		GrabIdle:Stop()
	end

	local LetGo = v72.Animations.LetGo

	if LetGo and LetGo.IsPlaying then
		LetGo:Stop()
	end

	local WitherWakeup = v72.Animations.WitherWakeup

	if WitherWakeup and WitherWakeup.IsPlaying then
		WitherWakeup:Stop()
	end

	local WitherStartup = v72.Animations.WitherStartup
	local WitherLoop = v72.Animations.WitherLoop

	if WitherStartup then
		WitherStartup:Play()

		if WitherLoop then
			local elapsed = os.clock()

			v72.WitherToken = elapsed

			local u82 = nil

			u82 = WitherStartup.Stopped:Connect(function() -- line: 349
				-- upvalues: u82 (ref), t3 (copy), s2 (copy), v72 (copy), elapsed (copy), WitherLoop (copy)
				if u82 then
					u82:Disconnect()
					u82 = nil
				end

				if t3[s2] == v72 and v72.WitherToken == elapsed then
					WitherLoop:Play()
				end
			end)
			v72.Maid:Add(u82)

			return
		end
	elseif WitherLoop then
		WitherLoop:Play()
	end
end
function t1.SetPowerLevel(s3: string, n5: number, n6: number?) -- line: 365
	-- upvalues: t3 (copy), setBloomingVFX (copy), t1 (copy), startWitherTimer (copy)
	local v86 = t3[s3]

	if not v86 then
		return
	end

	setBloomingVFX(v86.Model, n5 == 3)

	if n5 == 1 then
		t1.Wither(s3)
		startWitherTimer(v86, n6)

		return
	end

	if v86.WitherTimerConnection then
		v86.WitherTimerConnection:Disconnect()
		v86.WitherTimerConnection = nil
	end

	if v86.WitherTimerGui then
		v86.WitherTimerGui:Destroy()
		v86.WitherTimerGui = nil
	end

	if not v86.IsWithered then
		return
	end

	v86.IsWithered = false
	v86.WitherToken = nil

	local WitherStartup = v86.Animations.WitherStartup

	if WitherStartup and WitherStartup.IsPlaying then
		WitherStartup:Stop()
	end

	local WitherLoop = v86.Animations.WitherLoop

	if WitherLoop and WitherLoop.IsPlaying then
		WitherLoop:Stop()
	end

	local Idle = v86.Animations.Idle

	if Idle and Idle.IsPlaying then
		Idle:Stop()
	end

	local GrabIdle = v86.Animations.GrabIdle

	if GrabIdle and GrabIdle.IsPlaying then
		GrabIdle:Stop()
	end

	if v86.Animations.WitherWakeup then
		v86.Animations.WitherWakeup:Play()
	else
		v86.Animations.Wakeup:Play()
	end

	v86.Animations.Idle:Play()
end
function t1.OnCharacterHit(s4: string, p10) -- line: 399
	-- upvalues: t3 (copy)
	local v93 = t3[s4]

	if not v93 then
		return
	end

	v93.IsWithered = false
	v93.WitherToken = nil

	if v93.WitherTimerConnection then
		v93.WitherTimerConnection:Disconnect()
		v93.WitherTimerConnection = nil
	end

	if v93.WitherTimerGui then
		v93.WitherTimerGui:Destroy()
		v93.WitherTimerGui = nil
	end

	local WitherStartup = v93.Animations.WitherStartup

	if WitherStartup and WitherStartup.IsPlaying then
		WitherStartup:Stop()
	end

	local WitherLoop = v93.Animations.WitherLoop

	if WitherLoop and WitherLoop.IsPlaying then
		WitherLoop:Stop()
	end

	v93.Animations.Idle:Stop()
	v93.Animations.GrabIdle:Play(0.05, 0.65, nil)
	v93.BezierEndpoint = p10:FindFirstChild("Head") or p10.PrimaryPart
end
function t1.OnReleased(s5: string, _) -- line: 413
	-- upvalues: t3 (copy)
	local v98 = t3[s5]

	if not v98 then
		return
	end

	if not v98.IsWithered then
		v98.Animations.Idle:Play()
	end

	v98.Animations.LetGo:Play()
	v98.Animations.GrabIdle:Stop(nil, 0.8, nil)
	v98.Animations.CooldownLoop.Looped = true
	v98.Animations.CooldownLoop:Play(0.5, 0.9)
	v98.BezierEndpoint = nil
end
function t1.OnAttack(s6: string, p12, t10: {[any]: any}, n7: number) -- line: 427
	-- upvalues: t3 (copy), Util (copy)
	local v103 = t3[s6]

	if not v103 then
		return
	end

	local Highlight = t10.Highlight

	Highlight.LineThickness = Highlight.LineThickness * 2
	game.TweenService:Create(t10.Highlight, TweenInfo.new(n7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		LineThickness = 0.001
	}):Play()

	if not Util:GetSettingValue("EpilepsyMode") then
		task.spawn(function() -- line: 436
			-- upvalues: t10 (copy)
			while t10.Part and t10.Part.Parent do
				t10.Highlight.Color3 = if t10.Highlight.Color3 ~= Color3.new(0.4, 0.025, 1) then Color3.new(0.4, 0.025, 1) else Color3.new(1, 0, 0.564706)
				task.wait(0.035)
			end
		end)
	end

	delay(n7 - 0.6, function() -- line: 444
		-- upvalues: v103 (copy)
		if v103.Model then
			if v103.IsWithered then
				v103.IsWithered = false
				v103.WitherToken = nil

				local v149 = v103

				if v149.WitherTimerConnection then
					v149.WitherTimerConnection:Disconnect()
					v149.WitherTimerConnection = nil
				end

				if v149.WitherTimerGui then
					v149.WitherTimerGui:Destroy()
					v149.WitherTimerGui = nil
				end

				local WitherStartup = v103.Animations.WitherStartup

				if WitherStartup and WitherStartup.IsPlaying then
					WitherStartup:Stop()
				end

				local WitherLoop = v103.Animations.WitherLoop

				if WitherLoop and WitherLoop.IsPlaying then
					WitherLoop:Stop()
				end

				if v103.Animations.WitherWakeup then
					v103.Animations.WitherWakeup:Play()
				else
					v103.Animations.Wakeup:Play()
				end
			else
				v103.Animations.Wakeup:Play()
			end

			task.wait(0.33)

			if not v103.Model then
				return
			end

			v103.Animations.Grab:Play(nil, 0.9, nil)
		end
	end)
	v103.TrackingCharacterActive = true
	v103.FaceRoot = p12.PrimaryPart
end
function t1.OnReady(s7: string, _: {[any]: any}, _: number) -- line: 475
	-- upvalues: t3 (copy)
	local v108 = t3[s7]

	if not v108 then
		return
	end

	v108.Animations.CooldownEnd:Play()
	v108.Animations.CooldownLoop:Stop()
end
function t1.OnMiss(s8: string, _: {[any]: any}, _: number) -- line: 483
	-- upvalues: t3 (copy)
	local v112 = t3[s8]

	if not v112 then
		return
	end

	v112.TrackingCharacterActive = nil
	v112.Animations.CooldownLoop.Looped = true
	v112.Animations.CooldownLoop:Play(0.5, 0.9)
end
function t1.DenyBuild(s9: string) -- line: 491
	-- upvalues: t3 (copy), TweenService (copy)
	local v114 = t3[s9]

	if not v114 then
		return
	end

	if v114.LocalHighlight and not v114.WarningFlag then
		v114.WarningFlag = true
		v114.OGColorFlag = v114.OGColorFlag or v114.LocalHighlight.FillColor

		local function alter(color3: Color3) -- line: 499
			return Color3.new(math.clamp(color3.R * 1.9, 0, 1), math.clamp(color3.G * 1.9, 0, 1), (math.clamp(color3.B * 1.9, 0, 1)))
		end

		local OGColorFlag = v114.OGColorFlag
		local color3 = Color3.new(math.clamp(OGColorFlag.R * 1.9, 0, 1), math.clamp(OGColorFlag.G * 1.9, 0, 1), (math.clamp(OGColorFlag.B * 1.9, 0, 1)))

		task.spawn(function() -- line: 504
			-- upvalues: v114 (copy), color3 (copy), TweenService (copy), OGColorFlag (copy)
			v114.LocalHighlight.FillColor = color3
			TweenService:Create(v114.LocalHighlight, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				FillColor = OGColorFlag
			}):Play()
			task.wait(0.6)

			if not v114.LocalHighlight then
				return
			end

			v114.WarningFlag = nil
		end)
	end
end
function t1.QTEBegan(s10: string, _) -- line: 515
	-- upvalues: t3 (copy), Sounds (copy), TweenService (copy)
	local v120 = t3[s10]

	if not v120 then
		return
	end

	warn("qte sequence activeated")

	if v120.IsLocal then
		warn("qte sequence playing 2")

		if v120.WarningSound then
			Sounds:Play(v120.WarningSound, {
				Volume = 1.1,
				RollOffMaxDistance = 10000,
				Position = v120.Model:GetPivot().Position
			})
		end

		if v120.LocalHighlight and not v120.WarningFlag then
			v120.WarningFlag = true
			v120.OGColorFlag = v120.OGColorFlag or v120.LocalHighlight.FillColor

			local function alter(color3: Color3) -- line: 529
				return Color3.new(math.clamp(color3.R * 1.9, 0, 1), math.clamp(color3.G * 1.9, 0, 1), (math.clamp(color3.B * 1.9, 0, 1)))
			end

			local OGColorFlag = v120.OGColorFlag
			local color3 = Color3.new(math.clamp(OGColorFlag.R * 1.9, 0, 1), math.clamp(OGColorFlag.G * 1.9, 0, 1), (math.clamp(OGColorFlag.B * 1.9, 0, 1)))

			task.spawn(function() -- line: 534
				-- upvalues: v120 (copy), color3 (copy), TweenService (copy), OGColorFlag (copy)
				for _ = 1, 2 do
					v120.LocalHighlight.FillColor = color3
					TweenService:Create(v120.LocalHighlight, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						FillColor = OGColorFlag
					}):Play()
					task.wait(0.6)

					if not v120.LocalHighlight then
						return
					end
				end

				v120.WarningFlag = nil
			end)
		end
	end
end
function t1.Destroy(s11: string) -- line: 548
	-- upvalues: t3 (copy), RunService (copy), TweenService (copy)
	local v125 = t3[s11]

	if not v125 then
		return
	end

	if v125.WitherTimerConnection then
		v125.WitherTimerConnection:Disconnect()
		v125.WitherTimerConnection = nil
	end

	if v125.WitherTimerGui then
		v125.WitherTimerGui:Destroy()
		v125.WitherTimerGui = nil
	end

	pcall(function() -- line: 553
		-- upvalues: v125 (copy), RunService (copy), TweenService (copy)
		v125.Animations.Die:Play()

		local elapsed = os.clock()
		local Model = v125.Model
		local u157 = nil

		u157 = RunService.RenderStepped:Connect(function() -- line: 558
			-- upvalues: elapsed (copy), u157 (ref), TweenService (copy), Model (copy)
			local v158 = os.clock() - elapsed

			if v158 >= 0.8 then
				if u157 then
					u157:Disconnect()
					u157 = nil
				end

				return
			end

			local Value = TweenService:GetValue(math.min(v158 / 0.7, 1), Enum.EasingStyle.Quart, Enum.EasingDirection.In)

			Model:ScaleTo((math.max((1 - Value) * 3.12, 0.01)))
		end)
		game.Debris:AddItem(Model, 0.9)
	end)

	if v125.Maid then
		v125.Maid:Destroy()
	end

	table.clear(v125)
	t3[s11] = nil
end

return t1
]==========])
targets[ [==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========] ]=module([==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],[==========[                                                                                       

                                          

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
targets[ [==========[ServerStorage/Assets/Killers/Azure/Behavior]==========] ]=module([==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],[==========[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

game:GetService("Lighting")
game:GetService("UserInputService")

local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Actors = require(ReplicatedStorage.Modules.Actors)
local Ragdolls = require(ReplicatedStorage.Modules.Ragdolls)
local Lighting = require(ReplicatedStorage.Modules.Schematics.Lighting)
local Util = require(ReplicatedStorage.Modules.Util)
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting)
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes)
local Maid = require(ReplicatedStorage.Modules.Misc.Maid)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Network = require(ReplicatedStorage.Modules.Network)

require(ReplicatedStorage.Modules.AchievementUtil)

local Device = require(ReplicatedStorage.Modules.Device)
local Projectiles = require(ReplicatedStorage.Modules.Projectiles)
local sv_AzureConstruct = require(script.sv_AzureConstruct)
local sv_Golem = require(script.sv_Golem)
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local spawn = task.spawn
local delay = task.delay
local _ = coroutine.close
local v27 = RunService:IsClient()
local v28 = RunService:IsServer()
local v29 = RunService:IsStudio()

TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)

local v30 = v27 and Players.LocalPlayer

if v27 then
	local _ = workspace.CurrentCamera
end

local t1 = {
	DivotSize = 3,
	DivotSizeDeviance = 0.25,
	DivotDepth = 0,
	WidthDeviance = 0.12,
	Tweens = true,
	AwayRotation = -45,
	AwayRotationDeviance = 1,
	RandomRotation = 25,
	TimeInterval = 0.01,
	TweenConfig = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
}

local function changeProp(p1, p2, p3) -- line: 64
	if p3 ~= p1[p2] then
		p1[p2] = p3
	end
end
local function reconcile(p4, p5) -- line: 70
	for k, v in pairs(p5) do
		if p4[k] == nil then
			p4[k] = v
		end
	end

	return p4
end
local function cWait(n1: number, p6: ((...any) -> ...any)?, ...) -- line: 82
	-- upvalues: RunService (copy)
	local elapsed = os.clock()

	while n1 > os.clock() - elapsed do
		if p6(...) then
			return true
		end

		RunService.PostSimulation:Wait()
	end

	if p6(...) then
		return true
	end

	return false
end
local function checkForPathInDict(t2: {[any]: any}, s1: string) -- line: 96
	local parts = string.split(s1, "/")

	for i = 1, #parts do
		if not t2[parts[i]] then
			return false
		end

		t2 = t2[parts[i]]
	end

	return true
end
local function flattenVector(vector3: Vector3) -- line: 109
	return (Vector3.new(vector3.X, 0, vector3.Z))
end
local function sv_reward(p7, s2: string, p8) -- line: 113
	-- upvalues: Actors (copy)
	Actors:IncrementActorStats(p7.Player, {
		Action = p8,
		RewardType = s2 .. "KillerAction"
	})
end
local function flRandom(p9, p10) -- line: 123
	return p9 + Random.new():NextNumber() * (p10 - p9)
end
local function __displayWarn(s3: string) -- line: 130
	-- upvalues: v29 (copy)
	if v29 then
		warn(`[Azure]: { s3 }`)
	end
end
local function __getStunValidator(p11) -- line: 139
	-- upvalues: Util (copy)
	return function() -- line: 140
		-- upvalues: Util (copy), p11 (copy)
		if Util:IsAlive(p11.Rig) and not p11.Rig:GetAttribute("Stunned") then
			return false
		end

		return true
	end
end

local t3 = {}

local function freezeStamina(s4: string, n2: number) -- line: 146
	-- upvalues: t3 (copy), Sprinting (copy)
	local elapsed = os.clock()

	t3[s4] = elapsed
	Sprinting:SetStaminaFrozen(s4, true)
	task.delay(n2, function() -- line: 151
		-- upvalues: t3 (copy), s4 (copy), elapsed (copy), Sprinting (copy)
		if t3[s4] ~= elapsed then
			return
		end

		t3[s4] = nil
		Sprinting:SetStaminaFrozen(s4, false)
	end)
end
local function beamProjectile(p12, p13, p14, p15) -- line: 161
	local v96 = p15 ^ 2
	local v97 = p13 * p15
	local v98 = 0.5 * p12 * v96 + v97 + p14
	local v99 = v98 - (p12 * v96 + v97) / 3
	local v100 = (0.125 * p12 * v96 + 0.5 * v97 + p14 - 0.125 * (p14 + v98)) / 0.375 - v99
	local magnitude = (v100 - p14).magnitude
	local magnitude2 = (v99 - v98).magnitude
	local unit = (p14 - v98).unit
	local unit2 = (v100 - p14).unit
	local unit3 = unit2:Cross(unit).unit
	local unit4 = (v99 - v98).unit
	local unit5 = unit4:Cross(unit).unit
	local unit6 = unit3:Cross(unit2).unit
	local cFrame = CFrame.new(p14.x, p14.y, p14.z, unit2.x, unit3.x, unit6.x, unit2.y, unit3.y, unit6.y, unit2.z, unit3.z, unit6.z)
	local cFrame2 = CFrame.new(v98.x, v98.y, v98.z, unit4.x, unit5.x, unit6.x, unit4.y, unit5.y, unit6.y, unit4.z, unit5.z, unit6.z)

	return magnitude, -magnitude2, cFrame, cFrame2
end
local function getTrajectoryPoints(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p16) -- line: 193
	-- upvalues: beamProjectile (copy)
	local t4 = {}
	local v116 = vector3_3
	local n3 = 5

	for i = 0.05, 5, 0.05 do
		local v119 = i ^ 2
		local v120 = vector3_2 * i
		local v121 = vector3 * 0.5 * v119 + v120 + vector3_3
		local v122 = vector.create(v121.x, v121.y, v121.z)
		local v123 = v122 - v116
		local raycastResult = workspace:Raycast(v116, v123, p16)

		if raycastResult then
			n3 = i - 0.05 + (raycastResult.Position - v116).Magnitude / v123.Magnitude * 0.05
			table.insert(t4, raycastResult.Position)

			return t4, beamProjectile(vector3, vector3_2, vector3_3, n3)
		end

		table.insert(t4, v122)
		v116 = v122
	end

	return t4, beamProjectile(vector3, vector3_2, vector3_3, n3)
end
local function __pcallMethod(s5: string, p17, ...) -- line: 236
	local ok, result = pcall(function(...) -- line: 238
		-- upvalues: p17 (copy), s5 (copy)
		if p17.Behavior[s5] then
			return p17.Behavior[s5](p17.Behavior, p17, ...)
		end
	end, ...)

	if not ok then
		warn(`[Azure]: Failed to call .{ s5 }() due to: { result }, { debug.traceback() }`)

		return
	end

	return result
end
local function __playSound(t5: {[any]: any}, s6: string, t6: {[any]: any}?) -- line: 256
	-- upvalues: Util (copy), Sounds (copy)
	local v132 = Util:CopyTable(t6 or {
		Volume = 0.35,
		PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
	})

	if not t6 or (not t6.Parent or not true) and not t6.Position then
		v132.Parent = t5.Rig.PrimaryPart
	end

	return Sounds:Play(t5.Config.Sounds[s6], v132)
end

local t7 = {
	GroundBulb = 3,
	Vine = 3
}

local function getConstructLimit(p18, s7: string) -- line: 272
	-- upvalues: t7 (copy)
	local v135 = p18.Config.ConstructLimits or (p18.Config.MaxConstructs or p18.Config.TrapLimits)
	local v136 = v135 and v135[s7]

	if typeof(v136) == "number" then
		return v136
	end

	local v137 = p18.Config.ConstructConfigs and p18.Config.ConstructConfigs[s7]
	local v138 = v137 and (v137.Limit or (v137.MaxAmount or v137.MaxCount))

	if typeof(v138) == "number" then
		return v138
	end

	return t7[s7] or 3
end
local function __cullConstruct(p19, s8: string, n4: number) -- line: 292
	local t8 = {}

	for _, v in pairs(p19.State.Constructs) do
		if s8 == v.Type then
			table.insert(t8, v)
		end
	end

	if n4 <= #t8 then
		table.sort(t8, function(p20, p21) -- line: 301
			return (p20.CreationIndex or 0) < (p21.CreationIndex or 0)
		end)
		t8[1]:Destroy()
	end

	table.clear(t8)
end
local function hasActiveGolem(p22) -- line: 309
	return p22.State and (p22.State.Golems and next(p22.State.Golems) ~= nil)
end

local t9 = {
	getTentacles = function(_, p24) -- line: 324
		return p24.Rig:FindFirstChild("AZURETENTACLESRIG"):FindFirstChild("Tentacles")
	end,
	getGrabbingTentacle = function(_, _, p27) -- line: 328
		return p27:FindFirstChild("Top.R")
	end,
	OnStunnedAbsolute = function(_, p29) -- line: 332
		-- upvalues: Statuses (copy)
		if p29 and (p29.State and p29.State.ControllingGolem) then
			Statuses:ApplyStatus(p29.Rig, "Slowness", {
				Level = 2,
				Duration = 2.5,
				AppliedFrom = "Azure"
			})
			Statuses:ApplyStatus(p29.Rig, "Helpless", {
				Level = 1,
				Duration = 2.5,
				AppliedFrom = "Azure"
			})
		end
	end
}

if v28 then
	function t9.sv_GetBlockingConstruct(_: {[any]: any}, p30, vector3: Vector3) -- line: 340
		local PlacementRadius = p30.Config.PlacementRadius
		local PlacementYFactor = p30.Config.PlacementYFactor

		for _, v in pairs(p30.State.Constructs) do
			local v160 = v.Root and v.Root.Position

			if v160 then
				if not (PlacementRadius >= ((v160 - vector3) * Vector3.new(1, PlacementYFactor, 1)).Magnitude) then
					continue
				end

				return v
			end

			warn("idk what happened here tbh")
		end

		return nil
	end
	function t9.sv_AddOblationProgress(_: {[any]: any}, p31, n5: number) -- line: 362
		-- upvalues: __pcallMethod (copy)
		if p31.State and (p31.State.Golems and next(p31.State.Golems) ~= nil) then
			return
		end

		if workspace:GetAttribute("CooldownsDisabled") then
			n5 = 22222
		end

		local v164 = p31.State.OblationProgress + n5
		local v165 = math.floor(v164 / 100)
		local v166 = v164 % 100

		if p31.State.Oblation > p31.Config.Oblation.Max and v165 > 0 then
			p31.State.OblationProgress = 99

			return
		end

		if v165 > 0 then
			__pcallMethod("sv_IncreaseOblation", p31, v165)
		end

		p31.State.OblationProgress = v166
	end
	function t9.sv_IncreaseOblation(_: {[any]: any}, p32, n6: number) -- line: 387
		if p32.State and (p32.State.Golems and next(p32.State.Golems) ~= nil) then
			return
		end

		p32.State.Oblation = math.clamp(p32.State.Oblation + (n6 or 1), 0, p32.Config.Oblation.Max)
		p32.Rig:SetAttribute("Oblation", p32.State.Oblation)
	end
	function t9.sv_DecreaseOblation(_: {[any]: any}, p33, n7: number) -- line: 396
		p33.State.Oblation = math.clamp(p33.State.Oblation - (n7 or 1), 0, p33.Config.Oblation.Max)
		p33.Rig:SetAttribute("Oblation", p33.State.Oblation)
	end
	function t9.sv_CreateConstruct(_: {[any]: any}, p34, s9: string, t15: {[any]: any}) -- line: 401
		-- upvalues: Util (copy), sv_AzureConstruct (copy), checkForPathInDict (copy), Maid (copy), Network (copy)
		local v177 = Util:CopyTable(t15 or {})

		v177.Meta = Util:CopyTable(p34.Config.ConstructConfigs[s9])

		local v178 = sv_AzureConstruct.new(s9, p34, v177)

		p34.State.ConstructCreationIndex = (p34.State.ConstructCreationIndex or 0) + 1
		v178.CreationIndex = p34.State.ConstructCreationIndex

		local UUID = v178.UUID
		local v180 = Util:CopyTable(t15 or {})

		v180.UUID = v178.UUID
		v180.Type = s9
		v180.Root = v178.Root
		p34:PCallAllClients("CreateConstruct", v180)
		v178:AddCallback("PostNetwork", function(p35, ...) -- line: 417
			-- upvalues: p34 (copy), v180 (copy)
			p34:PCallAllClients("ConstructEvent", v180, p35, ...)
		end, "FireAllClients")
		p34.State.Constructs[UUID] = v178
		v178:AddCallback("OnDestroyed", function() -- line: 423
			-- upvalues: p34 (copy), v180 (copy), UUID (copy)
			p34:PCallAllClients("DestroyConstruct", v180)
			p34.State.Constructs[UUID] = nil
		end, "RemoveFromActor")
		v178.Prompt.Triggered:Connect(function(p36) -- line: 428
			-- upvalues: Util (copy), v178 (copy), checkForPathInDict (copy), Maid (copy), Network (copy), p34 (copy)
			local s10 = nil
			local Character = p36.Character

			if not Util:IsAlive(Character) then
				s10 = "You're dead."
			elseif tostring(Character.Parent) ~= "Survivors" then
				s10 = "You're no survivor."
			elseif Character:GetAttribute("AzureQTEActive") then
				s10 = "You're busy."
			elseif vector.magnitude(Character.PrimaryPart.Position - v178.Root.Position) > 10 then
				s10 = "Move closer."
			elseif v178.QTEActive then
				s10 = "Someone's already working on this."
			elseif Character.PrimaryPart.Anchored or checkForPathInDict(v178 or {}, "newConstruct/Callbacks/ServerQTEEnd/QTEEndedServer") then
				s10 = "You can't do that right now."
			elseif not v178.QTEEnabled then
				s10 = "It's angry."
			elseif not v178:HasLOS(Character) then
				s10 = "You can't see it."
			end

			if not s10 then
				v178.QTETokenIndex = (v178.QTETokenIndex or 0) + 1

				local QTETokenIndex = v178.QTETokenIndex
				local Humanoid = Character:FindFirstChildOfClass("Humanoid")
				local v735 = Maid.new()
				local Health = Humanoid.Health

				warn("server began qte")
				warn("server firing start to client")
				v178:ToggleQTEEnabled("BeingWorkedOn", false)
				Character:SetAttribute("AzureQTEActive", true)
				v178:StartQTE(p36)
				Network:FireClientConnection(p36, `{ p34.Player.Name }AzureBeginQTE`, "REMOTE_EVENT", v178.Root)
				v735:Add(Character.AncestryChanged:Connect(function() -- line: 466
					-- upvalues: v178 (copy)
					warn("server automatically ended qte")
					v178:EndQTE()
				end))
				v735:Add(Humanoid.HealthChanged:Connect(function() -- line: 471
					-- upvalues: Health (ref), Humanoid (copy), v178 (copy)
					if Health > Humanoid.Health then
						warn("server automatically ended qte")
						v178:EndQTE()
					end

					Health = Humanoid.Health
				end))
				v735:Add(Character.PrimaryPart:GetPropertyChangedSignal("Position"):Connect(function() -- line: 479
					-- upvalues: Character (copy), v178 (copy)
					if vector.magnitude(Character.PrimaryPart.Position - v178.Root.Position) > 7.5 then
						warn("server automatically ended qte")
						v178:EndQTE()
					end
				end))
				v178:AddCallback("ServerQTEEnd", function() -- line: 486
					-- upvalues: v178 (copy), Character (copy), p36 (copy), Network (copy), p34 (copy), QTETokenIndex (copy), v735 (copy)
					warn("server qteend called by callback function")
					v178:ToggleQTEEnabled("BeingWorkedOn", true)
					Character:SetAttribute("AzureQTEActive", nil)

					if p36 then
						warn("server firing to original player")
						Network:FireClientConnection(p36, `{ p34.Player.Name }AzureForceQTEStop`, "REMOTE_EVENT", v178.Root, QTETokenIndex)
					end

					v735:Destroy()
					v178:RemoveCallback("ServerQTEEnd", "QTEEndedServer")
				end, "QTEEndedServer")

				return
			end

			Network:FireClientConnection(p36, `{ p34.Player.Name }AzureQTEWarning`, "REMOTE_EVENT", s10)
		end)
		p34.Maid:Add(v178)

		return v178
	end
	function t9.sv_OnMeleeHit(_: {[any]: any}, p37, p38) -- line: 510
		for _, v in pairs(p37.State.Constructs) do
			if v.Type == "Vine" and p38 == v.AttachedCharacter then
				v:FireConnection("Release", p38)
			end
		end
	end
	function t9.sv_CreateGolemRig(_: {[any]: any}, p39, _: boolean) -- line: 521
		-- upvalues: Util (copy)
		if not Util:IsAlive(p39 and p39.Rig) then
			warn("he dead")
		end

		local clone = p39.Config.Instances.Golem:Clone()

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false
				descendant.Massless = true
				descendant.RootPriority = -10
			end
		end

		clone:PivotTo(p39:GetPivot())
		clone.Parent = p39.Rig
		clone.PrimaryPart.RootJoint.Part0 = p39.Rig.PrimaryPart
		clone.PrimaryPart.RootJoint.Parent = p39.Rig.PrimaryPart
		clone.PrimaryPart:Destroy()

		return clone
	end
	function t9.sv_ToggleAzureVisible(_: {[any]: any}, p40, b2: boolean) -- line: 542
		if not b2 then
			for _, descendant in ipairs(p40.Rig:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					descendant:SetAttribute("OGTransparency", descendant.Transparency)
					descendant.Transparency = 1
				elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("BillboardGui") then
					descendant:SetAttribute("OGEnabled", descendant.Enabled)
					descendant.Enabled = false
				end
			end

			return
		end

		for _, descendant in ipairs(p40.Rig:GetDescendants()) do
			if (descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant:GetAttribute("OGTransparency") then
				descendant.Transparency = descendant:GetAttribute("OGTransparency")
			elseif (descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("BillboardGui")) and descendant:GetAttribute("OGEnabled") then
				descendant.Enabled = descendant:GetAttribute("OGEnabled")
			end
		end
	end
	function t9.sv_CreateAzureStatue(_: {[any]: any}, p41, cFrame: CFrame) -- line: 567
		-- upvalues: Util (copy)
		local clone = p41.Config.Instances.KillerFlower:Clone()

		clone:PivotTo(cFrame)
		clone.Parent = workspace.Map
		p41:PCallAllClients("AnimateAzureStatue", clone, false)

		local clone2 = p41.Rig:Clone()

		for _, descendant in ipairs(clone2:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true
				descendant.CanCollide = false
				descendant.CanQuery = false
			end
		end

		clone2.PrimaryPart.Anchored = true
		clone2.Parent = workspace.Map

		local v206 = Util:LoadAnimationFromID(clone2, p41.Config.Animations.GolemStateEnter)
		local v207 = Util:LoadAnimationFromID(clone2, p41.Config.Animations.GolemStateIdle)

		v206.Stopped:Once(function() -- line: 587
			-- upvalues: v207 (copy)
			v207:Play()
		end)
		p41.State.FakeAzureStatue = clone2
		v206:Play()

		return clone
	end
	function t9.sv_CreateGolemStatue(_: {[any]: any}, p42, p43) -- line: 596
		local clone = p43:Clone()

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.Material = Enum.Material.Slate
				descendant.Color = Color3.new(0.2, 0.2, 0.2)
			elseif descendant:IsA("Decal") or descendant:IsA("SurfaceAppearance") or descendant:IsA("JointInstance") then
				descendant:Destroy()
			end
		end

		p42.Config.Instances.GolemStatue.SurfaceAppearance:Clone().Parent = clone["Cube.001"]
		clone.Parent = workspace.Map.Ingame

		return clone
	end
	function t9.sv_DestroyAzureStatue(_: {[any]: any}, p44, p45) -- line: 617
		-- upvalues: Debris (copy), Util (copy)
		Debris:AddItem(p45, 1)
		p44:PCallAllClients("AnimateAzureStatue", p45, true)
		p44.Rig:PivotTo(p44.State.FakeAzureStatue:GetPivot())
		p44.State.FakeAzureStatue:Destroy()
		p44.State.FakeAzureStatue = nil

		local v217 = Util:LoadAnimationFromID(p44.Rig, p44.Config.Animations.GolemStateExit)

		v217:Play(0)
		v217.Stopped:Once(function() -- line: 627
			-- upvalues: Util (copy), p44 (copy)
			Util:ToggleAnchored(p44.Rig, "AzureReturn", false)
		end)
		Util:ToggleAnchored(p44.Rig, "AzureReturn", true)
	end
	function t9.sv_DestroyGolemStatue(_: {[any]: any}, _, p47) -- line: 633
		p47:Destroy()
	end

	local function sv_getGolemTransferCooldown(p48) -- line: 637
		return p48.Config.Golem.TransferCooldown or (p48.Config.GolemTransferCooldown or 3)
	end

	local u54 = nil

	local function sv_clearGolemSpawnLock(p49, p50) -- line: 643
		if p50 and p50 ~= p49.Cache.GolemSpawnLockToken then
			return
		end

		if not p49.State.GolemSpawnLocked then
			return
		end

		p49.State.GolemSpawnLocked = nil
		p49.Cache.GolemSpawnLockToken = nil
		p49.AbilitiesDisabled = false
		p49.DisabledAbilities = nil
		p49:PCallLocal("SetGolemSpawnAbilityLocks", false)
	end
	local function sv_startGolemSpawnLock(p51, p52, n8: number, b3: boolean?) -- line: 659
		-- upvalues: u54 (ref)
		if n8 <= 0 then
			if b3 and u54 then
				u54(p51, p52)
			end

			return
		end

		local elapsed = os.clock()

		p51.State.GolemSpawnLocked = true
		p51.Cache.GolemSpawnLockToken = elapsed
		p51:PCallLocal("SetGolemSpawnAbilityLocks", true)
		p51.AbilitiesDisabled = true
		p51.DisabledAbilities = {
			Slash = true,
			Sow = true,
			Blossom = true,
			Grab = true,
			Unravel = true
		}
		task.delay(n8, function() -- line: 680
			-- upvalues: p51 (copy), p52 (copy), elapsed (copy), b3 (copy), u54 (ref)
			if not p51.State or p51.State.ControllingGolem ~= p52 then
				return
			end

			local v737 = p51
			local v738 = elapsed

			if (not v738 or v738 == v737.Cache.GolemSpawnLockToken) and v737.State.GolemSpawnLocked then
				v737.State.GolemSpawnLocked = nil
				v737.Cache.GolemSpawnLockToken = nil
				v737.AbilitiesDisabled = false
				v737.DisabledAbilities = nil
				v737:PCallLocal("SetGolemSpawnAbilityLocks", false)
			end

			if b3 and p51.State and p51.State.ControllingGolem == p52 and u54 then
				u54(p51, p52)
			end
		end)
	end
	local function sv_updateGolemLifetimeDisplay(p53, p54) -- line: 692
		if p54 and (p54.UUID and p54.RemainingLifetime) then
			p53:PCallLocal("UpdateGolemLifetime", p54.UUID, p54.RemainingLifetime)
		end
	end
	local function sv_pauseGolemLifetime(p55, p56) -- line: 698
		if not p56 then
			return
		end

		if p56.LifetimeStartedAt then
			local v233 = os.clock() - p56.LifetimeStartedAt

			p56.RemainingLifetime = math.max((p56.RemainingLifetime or 0) - v233, 0)
			p56.LifetimeStartedAt = nil
		end

		p56.LifetimeToken = (p56.LifetimeToken or 0) + 1

		if p56 and p56.UUID and p56.RemainingLifetime then
			p55:PCallLocal("UpdateGolemLifetime", p56.UUID, p56.RemainingLifetime)
		end
	end

	function u54(p57, p58) -- line: 713
		if not p58 then
			return false
		end

		local v236 = p58.RemainingLifetime or p58.Lifetime

		if not v236 or v236 <= 0 then
			p58:Destroy()

			return false
		end

		p58.RemainingLifetime = v236
		p58.LifetimeStartedAt = os.clock()
		p58.LifetimeToken = (p58.LifetimeToken or 0) + 1

		local LifetimeToken = p58.LifetimeToken

		if p58 and p58.UUID and p58.RemainingLifetime then
			p57:PCallLocal("UpdateGolemLifetime", p58.UUID, p58.RemainingLifetime)
		end

		task.delay(v236, function() -- line: 730
			-- upvalues: p58 (copy), LifetimeToken (copy), p57 (copy)
			if p58.LifetimeToken ~= LifetimeToken then
				return
			end

			if p57.State and p57.State.Golems and p57.State.Golems[p58.UUID] == p58 and p58.BeingControlled then
				p58.RemainingLifetime = 0
				p58:Destroy()
			end
		end)

		return true
	end
	function t9.sv_ControlGolem(_: {[any]: any}, p59, p60, s11: string) -- line: 743
		-- upvalues: u54 (ref), __pcallMethod (copy), Util (copy), __playSound (copy), Sounds (copy), sv_startGolemSpawnLock (copy)
		if p59.State.ControllingGolem then
			return
		end

		local v242 = s11 == "Newborn" or s11 == "EmpoweredNewborn"
		local v243 = p59.Config.GolemSpawn.Windup or 0
		local v244 = v242 and v243 > 0

		if v244 then
			local v245 = p60.RemainingLifetime or p60.Lifetime

			if not v245 or v245 <= 0 then
				p60:Destroy()

				return
			end

			p60.RemainingLifetime = v245
			p60.LifetimeStartedAt = nil
			p60.LifetimeToken = (p60.LifetimeToken or 0) + 1

			if p60 and p60.UUID and p60.RemainingLifetime then
				p59:PCallLocal("UpdateGolemLifetime", p60.UUID, p60.RemainingLifetime)
			end
		elseif not u54(p59, p60) then
			return
		end

		if p60.Statue then
			__pcallMethod("sv_DestroyGolemStatue", p59, p60.Statue)
			p60.Statue = nil
		end

		p60.BeingControlled = true
		Util:GiveStackableAttribute(p59.Rig, "StunnedDisabled", "Golem")
		p59.Config.StatusData = {
			TotalTimeMult = 0.75,
			ExcludeIfAppliedFrom = "Azure"
		}

		local v246 = p59.Rig.PrimaryPart.CFrame * CFrame.new(0, -p59.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
		local v247 = __pcallMethod("sv_CreateAzureStatue", p59, v246)

		p59.State.GolemReturnDummy = {
			Rig = v247,
			CFrame = p59.Rig.PrimaryPart.CFrame
		}

		if v247 then
			p59.Maid:Add(v247)
		end

		__playSound(p59, "GolemAzureLeave", {
			Position = v246.Position
		})

		local v248 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v248.Parent = p59.Rig.PrimaryPart
		Sounds:Play(p59.Config.Sounds.GolemControlled, v248)
		p59.Maid:Add(v247)
		__pcallMethod("sv_ToggleAzureVisible", p59, false)

		local PrimaryPartCFrame = p59.Rig.PrimaryPart.CFrame

		p59:PivotTo(p60.CFrame)

		local Empowered = p60.Empowered
		local v251 = __pcallMethod("sv_CreateGolemRig", p59, s11 == "EmpoweredNewborn")

		if v251 then
			p59.Maid:Add(v251)
		end

		if Empowered then
			local v252 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			})

			v252.Parent = p59.Rig.PrimaryPart
			Sounds:Play(p59.Config.Sounds.GolemEnragedSpawn, v252)

			local v253 = __playSound(p59, "GolemEnragedIdle", {
				Looped = true
			})

			game.Debris:AddItem(v253, p59.Config.Golem.EnragedLifetime)
		end

		p59.State.CurrentGolemRig = v251
		p59.State.ControllingGolem = p60
		p59.Rig:SetAttribute("FootstepOverride", "GolemFootsteps")
		Util:CreateSpeedMultiplier(p59.Player, 0, "AzureGolemControl", if s11 ~= "Control" then p59.Config.GolemSpawn.Windup else 0, true)
		Util:CreateSpeedMultiplier(p59.Player, p59.Config.Golem.WalkspeedMultiplier, "GolemDefaultWalkspeed")
		Util:SetSpeedCap(p59.Rig, "GolemSpeedy", p59.Config.Golem.WalkspeedMultiplier * p59.Config.SprintSpeed + 5)

		local t24 = {
			Slash = p59.Config.Smash.Cooldown,
			Sow = p59.Config.GolemShockwave.Cooldown,
			Blossom = p59.Config.GolemFissure.Cooldown
		}

		p59.Cache.BaseCooldownTicks = {}
		p59.Cache.GolemTimeFlag = os.clock()

		for _, v in ipairs({
			"Slash",
			"Sow",
			"Blossom"
		}) do
			p59.Cache.BaseCooldownTicks[v] = p59:IsOnCooldown(v)

			local v257 = p60.Cooldowns[v] or 0
			local v258 = os.clock() - v257

			p59:SetCooldownOf(v, (math.max(0, (t24[v] or 3) - v258)))
		end

		p59:PCallLocal("ControlGolem", p60.UUID, p60.Empowered, p60.RemainingLifetime, not v244, PrimaryPartCFrame)

		if v242 then
			sv_startGolemSpawnLock(p59, p60, v243, v244)
			p59:PlayVoiceline("CreateGolem", {
				Priority = 2
			})
		else
			p59:SetCooldownOf("Unravel", p59.Config.Golem.TransferCooldown or (p59.Config.GolemTransferCooldown or 3))
		end

		for _, v in pairs(p59.State.RootDistances) do
			v.Origin = p59.Rig.PrimaryPart.Position + Vector3.new(0, -p59.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
		end
	end
	function t9.sv_ReleaseGolem(_, p62, p63) -- line: 854
		-- upvalues: Util (copy), __playSound (copy), __pcallMethod (copy), Sounds (copy)
		if not p62.State.ControllingGolem or p63 ~= p62.State.ControllingGolem then
			return
		end

		p62.Config.StatusData = nil
		Util:RemoveStackableAttribute(p62.Rig, "StunnedDisabled", "Golem")
		Util:GiveInvincible(p62.Rig, "GolemSwitch", p62.Config.Golem.InvulnOnSwitch)

		local GolemReturnDummy = p62.State.GolemReturnDummy

		if not GolemReturnDummy then
			warn("oh thats not good")

			return
		end

		p63.CFrame = p62:GetPivot()
		p63.BeingControlled = false

		if p63 then
			if p63.LifetimeStartedAt then
				local v265 = os.clock() - p63.LifetimeStartedAt

				p63.RemainingLifetime = math.max((p63.RemainingLifetime or 0) - v265, 0)
				p63.LifetimeStartedAt = nil
			end

			p63.LifetimeToken = (p63.LifetimeToken or 0) + 1

			if p63 and p63.UUID and p63.RemainingLifetime then
				p62:PCallLocal("UpdateGolemLifetime", p63.UUID, p63.RemainingLifetime)
			end
		end

		Util:SetSpeedCap(p62.Rig, "GolemSpeedy", 223, 0)
		__playSound(p62, "GolemReleased", {
			Position = p63.CFrame.Position
		})
		p62:PlayVoiceline("ReleaseGolem", {
			Priority = 2
		})

		local v266 = __pcallMethod("sv_CreateGolemStatue", p62, p62.State.CurrentGolemRig)

		p62.State.CurrentGolemRig:Destroy()
		p62.State.CurrentGolemRig = nil
		p63.Statue = v266

		local PrimaryPartCFrame = p62.Rig.PrimaryPart.CFrame

		__pcallMethod("sv_DestroyAzureStatue", p62, GolemReturnDummy.Rig)
		p62.State.GolemReturnDummy = nil
		p62.State.ControllingGolem = nil
		p62.Rig:SetAttribute("FootstepOverride", nil)
		Util:CreateSpeedMultiplier(p62.Player, 1, "AzureGolemControl", 0)
		Util:CreateSpeedMultiplier(p62.Player, 1, "GolemDefaultWalkspeed", 0)

		for _, v in ipairs({
			"Slash",
			"Sow",
			"Blossom"
		}) do
			p62:SetCooldownOf(v, (math.max((p62.Cache.BaseCooldownTicks[v] or 0) - (os.clock() - p62.Cache.GolemTimeFlag), 0)))
			p62.Cache.BaseCooldownTicks[v] = p62:IsOnCooldown(v)
		end

		p62.Cache.BaseCooldownTicks = nil
		p62.Cache.GolemTimeFlag = nil
		p62:PCallLocal("ReleaseGolem", p63.UUID, v266, p63.CFrame, p63.RemainingLifetime, PrimaryPartCFrame)

		if p62.State.GolemSpawnLocked then
			p62.State.GolemSpawnLocked = nil
			p62.Cache.GolemSpawnLockToken = nil
			p62.AbilitiesDisabled = false
			p62.DisabledAbilities = nil
			p62:PCallLocal("SetGolemSpawnAbilityLocks", false)
		end

		p62:SetCooldownOf("Unravel", p62.Config.Golem.TransferCooldown or (p62.Config.GolemTransferCooldown or 3))
		__pcallMethod("sv_ToggleAzureVisible", p62, true)

		local v270 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v270.Parent = p62.Rig.PrimaryPart
		Sounds:Play(p62.Config.Sounds.GolemAzureReturn, v270)

		for _, v in pairs(p62.State.RootDistances) do
			v.Origin = p62:GetPivot().Position
		end
	end
	function t9.sv_GrabSurvivor(_: {[any]: any}, p64, p65) -- line: 917
		-- upvalues: Util (copy), __pcallMethod (copy), __playSound (copy), Sounds (copy), Network (copy), RunService (copy), Ragdolls (copy), Statuses (copy), Hitboxes (copy), Actors (copy), TweenService (copy), spawn (copy)
		if p64.State.GrabbingFlag then
			return
		end

		p64.State.GrabbingFlag = true

		local Grab = p64.Config.Grab
		local Actor = Util:GetActor(p65)

		if Actor and Actor.GetPivot then
			Actor:GetPivot()
		else
			p65:GetPivot()
		end

		__pcallMethod("sv_OnMeleeHit", p64, p65)
		Util:CreateSpeedMultiplier(p65, 0, "AzureGrab")
		Util:GiveStackableAttribute(p65, "Airborne", "AzureGrab")
		p65:SetAttribute("AzureGrabbed", true)

		if Actor then
			Actor:DisableAbilities("AzureGrabbing", true)
		end

		local n9 = 0

		for _, child in p65:GetChildren() do
			if child:IsA("BasePart") then
				n9 += child:GetMass()
			end
		end

		__playSound(p64, "Grabbed", {
			Parent = p65.PrimaryPart
		})

		local v281 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v281.Parent = p64.Rig.PrimaryPart
		Sounds:Play(p64.Config.Sounds.Grab, v281)
		p64:PlayVoiceline("GrabHit", {
			Priority = 2
		})
		Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", true)

		local v282 = Util:LoadAnimationFromID(p64.Rig, p64.Config.Animations.GrabThrow, false)
		local v283 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimThrow, false)
		local v284 = Util:LoadAnimationFromID(p64.Rig, p64.Config.Animations.GrabShootSuccess, false)
		local v285 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimSuccess, false)
		local v286 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimIdle, false)
		local v287 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimWalk, false)

		v284:Play(0.025)
		v285:Play(0.025)
		p65.Humanoid.PlatformStand = true

		for _, descendant in pairs(p65:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true
			end
		end

		p65.PrimaryPart.Massless = true
		Util:ToggleAnchored(p64.Rig, "AzureGrab", true)

		local Weld = Instance.new("Weld")

		Weld.Part0 = p64.Rig.PrimaryPart
		Weld.Part1 = p65.PrimaryPart
		Weld.C0 = CFrame.new(0, 0, 0)
		Weld.Parent = p65.PrimaryPart

		local u291 = false

		v284.Stopped:Once(function() -- line: 979
			-- upvalues: u291 (ref)
			u291 = true
		end)

		while u291 == false and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false and (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() ~= true do
			task.wait()
		end

		Util:ToggleAnchored(p64.Rig, "AzureGrab", false)

		if (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
			p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
			p64.State.GrabbingFlag = false
			Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
			Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

			if Actor then
				Actor:DisableAbilities("AzureGrabbing", false)
			end

			v284:Stop()
			v285:Stop()
			Weld:Destroy()
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			pcall(function() -- line: 1021
				-- upvalues: p65 (copy)
				p65:SetAttribute("AzureGrabbed", nil)
				p65.PrimaryPart.Massless = false
				p65.Humanoid.PlatformStand = false
			end)

			return
		end

		p64.AbilitiesDisabled = false
		p64.DisabledAbilities = {
			Sow = true,
			Blossom = true,
			Unravel = true
		}
		p64.Rig:SetAttribute("MoveAnimationOverwrite", "Grab")
		v286:Play()

		local function u292() -- line: 1040
		end

		local connection = RunService.Heartbeat:Connect(function() -- line: 1041
			-- upvalues: p64 (copy), v286 (copy), v287 (copy)
			local n10 = 0

			pcall(function() -- line: 1042
				-- upvalues: n10 (ref), p64 (copy)
				n10 = p64.Rig.PrimaryPart.AssemblyLinearVelocity.Magnitude
			end)

			if n10 > 0.03 then
				if v286.IsPlaying == true then
					v286:Stop()
				end

				if v287.IsPlaying == false then
					v287:Play()
				end
			else
				if v286.IsPlaying == false then
					v286:Play()
				end

				if v287.IsPlaying == true then
					v287:Stop()
				end
			end
		end)
		local connection2 = RunService.Heartbeat:Connect(function() -- line: 1062
			-- upvalues: Util (copy), p65 (copy), u292 (ref), p64 (copy)
			if Util:IsAlive(p65) ~= true then
				u292()
			end

			if Util:IsAlive(p64.Rig) ~= true then
				u292()
			end
		end)

		function u292() -- line: 1071
			-- upvalues: connection (copy), connection2 (copy), Weld (copy), v286 (copy), v287 (copy), p65 (copy), p64 (copy)
			connection:Disconnect()
			connection2:Disconnect()
			Weld:Destroy()
			v286:Stop()
			v287:Stop()

			if p65 then
				if p65:FindFirstChild("Humanoid") then
					p65.Humanoid.PlatformStand = false
				end

				if p65.PrimaryPart then
					p65.PrimaryPart.Massless = false
				end
			end

			if p64 and p64.Rig then
				p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
			end

			if p64 and p64.DisabledAbilities then
				p64.DisabledAbilities.Sow = nil
				p64.DisabledAbilities.Blossom = nil
				p64.DisabledAbilities.Unravel = nil
			end
		end

		v283:GetMarkerReachedSignal("Throw"):Once(function() -- line: 1091
			-- upvalues: u292 (ref), Ragdolls (copy), p65 (copy), v283 (copy)
			u292()
			Ragdolls.EnableRagdoll(p65)
			v283:Stop()
		end)

		local v295 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v295.Parent = p64.Rig.PrimaryPart
		Sounds:Play(p64.Config.Sounds.GrabThrow, v295)
		Network:FireClientConnection(p64.Player, "SetTrackingMousePosition", "REMOTE_EVENT")
		p64:PCallAllClients("OnHomingStart")
		p64:PCallLocal("OnHomingStart")
		p64.State.ThrowRequest = false

		local elapsed = os.clock()

		while os.clock() - elapsed <= p64.Config.Grab.HoldMaxDuration and p64.State.ThrowRequest ~= true and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false and (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() ~= true do
			task.wait()
		end

		p64.State.ThrowRequest = nil
		p64:PCallAllClients("OnHomingStopped")
		p64:PCallLocal("OnHomingStopped")

		if (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
			p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
			p64.State.GrabbingFlag = false
			Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
			Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

			if Actor then
				Actor:DisableAbilities("AzureGrabbing", false)
			end

			connection:Disconnect()
			connection2:Disconnect()
			Weld:Destroy()
			v286:Stop()
			v287:Stop()
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			pcall(function() -- line: 1149
				-- upvalues: p65 (copy)
				p65:SetAttribute("AzureGrabbed", nil)
				p65.PrimaryPart.Massless = false
				p65.Humanoid.PlatformStand = false
			end)
			pcall(function() -- line: 1154
				-- upvalues: p64 (copy)
				p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
			end)

			return
		end

		local function throw(vector3: Vector3) -- line: 1161
			-- upvalues: p65 (copy), Grab (copy), n9 (ref), p64 (copy), Util (copy), Sounds (copy), __playSound (copy), Statuses (copy), Actor (copy), Ragdolls (copy), Hitboxes (copy), Actors (copy), TweenService (copy), RunService (copy)
			local PrimaryPart = p65.PrimaryPart
			local t26 = {}
			local u743 = vector3 * Grab.ThrowVelocity

			PrimaryPart.AssemblyLinearVelocity = u743

			local elapsed2 = os.clock()
			local connection3 = nil
			local raycastParams = RaycastParams.new()

			raycastParams.FilterDescendantsInstances = { workspace.Players }
			raycastParams.CollisionGroup = "Survivors"
			raycastParams.RespectCanCollide = true

			local BodyVelocity = Instance.new("BodyVelocity", PrimaryPart)

			BodyVelocity.MaxForce = Vector3.new(1, 1, 1) * n9 * 70000
			BodyVelocity.Velocity = u743
			BodyVelocity.P = 10000000000

			local v748 = p64
			local v749 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			})

			v749.Parent = v748.Rig.PrimaryPart
			Sounds:Play(v748.Config.Sounds.GrabThrow, v749)
			__playSound(p64, "GrabThrown", {
				Parent = p65.PrimaryPart
			})
			p64:PlayVoiceline("GrabThrow", {
				Priority = 2
			})

			local clone = p64.Config.Instances.ThrowTrailVFX:Clone()

			for _, child in ipairs(clone:GetChildren()) do
				child.Parent = p65:FindFirstChild("Torso") or p65.PrimaryPart
				table.insert(t26, child)
			end

			p64:PCallAllClients("OnThrown", p65)

			local function endThrow(vector3_4: Vector3, raycastResult: RaycastResult?) -- line: 1192
				-- upvalues: t26 (copy), p64 (copy), p65 (copy), Grab (copy), Statuses (copy), connection3 (ref), BodyVelocity (copy), Util (copy), Actor (copy), __playSound (copy), Ragdolls (copy), Hitboxes (copy), Actors (copy), TweenService (copy)
				for _, v in ipairs(t26 or {}) do
					v:Destroy()
				end

				p64.State.GrabbingFlag = nil

				if p65 then
					p65:SetAttribute("AzureGrabbed", nil)
				end

				local v960 = Grab.CloseThrowDistance or 20
				local v961 = false

				if raycastResult and p64.Rig and p64.Rig.PrimaryPart then
					v961 = v960 >= (raycastResult.Position - p64.Rig.PrimaryPart.Position).Magnitude
				end

				local v962 = not v961 and 2 or 4

				if v961 then
					Statuses:ApplyStatus(p64.Rig, "Slowness", {
						Level = 2,
						Duration = 2
					})
				end

				Statuses:ApplyStatus(p64.Rig, "Helpless", {
					Level = 1,
					Duration = v962
				})
				task.delay(0.65, function() -- line: 1214
					-- upvalues: p64 (copy)
					p64.AbilitiesDisabled = false
					p64.DisabledAbilities = {}
				end)
				task.delay(v962, function() -- line: 1219
					-- upvalues: p64 (copy)
					p64:PCallLocal("SetGrabAbilityLocks", false)
				end)
				p64:PCallLocal("SetGrabStaminaRegenReduction", false)

				if connection3 then
					connection3:Disconnect()
				end

				if BodyVelocity then
					BodyVelocity:Destroy()
				end

				if Util:IsAlive(p65) then
					Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
					Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

					if Actor then
						Actor:DisableAbilities("AzureGrabbing", false)
					end

					if raycastResult then
						local raycastResultPosition = raycastResult.Position
						local Normal = raycastResult.Normal
						local Instance2 = raycastResult.Instance
						local Unit = vector3_4.Unit
						local Unit2 = Normal.Unit
						local v968 = (Unit - 2 * Unit:Dot(Unit2) * Unit2) / 4

						__playSound(p64, "GrabImpact", {
							RollOffMaxDistance = 300,
							Position = raycastResultPosition
						})

						local clone3 = p64.Config.Instances.SlamVFX:Clone()

						clone3.Parent = workspace.Terrain
						clone3.CFrame = CFrame.new(raycastResultPosition, raycastResultPosition + Normal) * CFrame.Angles(1.5707963267948966, 0, 0)
						game.Debris:AddItem(clone3, 4)
						Util:EmitParticles(clone3)

						local cFrame = CFrame.new(raycastResultPosition + Normal * 2)

						if Actor then
							Actor:PivotTo(cFrame)
						else
							p65:PivotTo(cFrame)
						end

						Ragdolls.AddProfile(p65, {
							Velocity = v968
						})
						Ragdolls.EnableRagdoll(p65, p64.Config.Grab.RagdollDuration)
						p65.PrimaryPart.AssemblyLinearVelocity = v968
						p64:PCallAllClients("OnGroundExplode", raycastResultPosition, Instance2)
						Hitboxes:CreateHitbox(p64.Player, {
							Time = 0.05,
							Knockback = false,
							HitMultiple = true,
							ExecuteOnKill = false,
							Size = Vector3.new(1, 1, 1) * Grab.BlastRadius * 2,
							Shape = Enum.PartType.Ball,
							Damage = function(p66) -- line: 1270
								-- upvalues: p65 (copy), p64 (copy), Actors (copy), Grab (copy), Util (copy), TweenService (copy)
								if p66 == p65 then
									local v1023 = p64

									Actors:IncrementActorStats(v1023.Player, {
										Action = "Threw Survivor",
										RewardType = "EasyKillerAction"
									})

									return Grab.Damage
								end

								if tostring(p66.Parent) == "Survivors" then
									local v1024 = p64

									Actors:IncrementActorStats(v1024.Player, {
										Action = "Threw Survivor into Survivor",
										RewardType = "EasyKillerAction"
									})
								end

								local Actor2 = Util:GetActor(p66)
								local v1026 = if not Actor2 or not Actor2.GetPivot then p66:GetPivot() else Actor2:GetPivot()
								local Magnitude = (p64:GetPivot().Position - v1026.Position).Magnitude
								local Value = TweenService:GetValue(math.clamp(1 - Magnitude / Grab.BlastRadius, 0, 1), Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

								return Grab.Damage * Value
							end,
							CFrame = CFrame.new(raycastResultPosition),
							Connections = {
								Hit = function(p67) -- line: 1292
									-- upvalues: p65 (copy), Util (copy), p64 (copy), Grab (copy), Ragdolls (copy)
									if p67 == p65 then
										return
									end

									local Actor3 = Util:GetActor(p67)
									local Unit3 = (((if not Actor3 or not Actor3.GetPivot then p67:GetPivot() else Actor3:GetPivot())).Position - p64:GetPivot().Position).Unit
									local v1032 = (Vector3.new(Unit3.X, 0, Unit3.Z) + Vector3.new(0, 0.6000000238418579, 0)) * Grab.KnockbackPower

									p67.PrimaryPart.AssemblyLinearVelocity = v1032
									Ragdolls.AddProfile(p67, {
										Velocity = v1032
									})
									Ragdolls.EnableRagdoll(p67, p64.Config.Grab.RagdollDuration)
								end
							}
						})
					end
				end

				p64:PCallAllClients("OnThrowEnded", p65)
			end

			local elapsed3 = os.clock()

			connection3 = RunService.Heartbeat:Connect(function(dt) -- line: 1319
				-- upvalues: Util (copy), p65 (copy), p64 (copy), elapsed2 (copy), endThrow (copy), u743 (ref), Grab (copy), PrimaryPart (copy), elapsed3 (copy), raycastParams (copy), BodyVelocity (copy)
				if not Util:IsAlive(p65) or (not Util:IsAlive(p64.Rig) or not (os.clock() - elapsed2 < 3)) then
					endThrow(u743)

					return
				end

				u743 -= Vector3.new(0, 1, 0) * workspace.Gravity * Grab.GravityCoefficient * dt

				local v972 = u743 * dt * 2

				if v972.Magnitude < 2 then
					v972 = u743.Unit * 5

					if v972 ~= v972 then
						endThrow(u743)

						return
					end
				end

				local _ = PrimaryPart.Position + v972
				local v974 = os.clock() - elapsed3
				local raycastResult = workspace:Raycast(PrimaryPart.Position, v972, raycastParams)

				if v974 > 0.2 and not raycastResult then
					raycastResult = workspace:Raycast(PrimaryPart.Position, Vector3.new(-0, -3.4000000953674316, -0), raycastParams)
				end

				if raycastResult then
					endThrow(u743, raycastResult)

					return
				end

				BodyVelocity.Velocity = u743
			end)
		end

		spawn(function() -- line: 1349
			-- upvalues: v282 (copy), v283 (copy), Util (copy), p64 (copy), p65 (copy), Actor (copy), connection (copy), connection2 (copy), Weld (copy), v286 (copy), v287 (copy), Network (copy), throw (copy)
			v282:Play()
			v283:Play()

			local u755 = false

			v283:GetMarkerReachedSignal("Throw"):Once(function() -- line: 1354
				-- upvalues: u755 (ref)
				u755 = true
			end)

			while u755 == false and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false do
				local v756 = p64

				if (function() -- line: 140
					-- upvalues: Util (copy), v756 (copy)
					if Util:IsAlive(v756.Rig) and not v756.Rig:GetAttribute("Stunned") then
						return false
					end

					return true
				end)() == true then
					break
				end

				task.wait()
			end

			local v757 = p64

			if (function() -- line: 140
				-- upvalues: Util (copy), v757 (copy)
				if Util:IsAlive(v757.Rig) and not v757.Rig:GetAttribute("Stunned") then
					return false
				end

				return true
			end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
				p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
				p64.State.GrabbingFlag = false
				Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
				Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

				if Actor then
					Actor:DisableAbilities("AzureGrabbing", false)
				end

				connection:Disconnect()
				connection2:Disconnect()
				Weld:Destroy()
				v286:Stop()
				v287:Stop()
				v282:Stop()
				v283:Stop()
				Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
				p64.AbilitiesDisabled = false
				p64.DisabledAbilities = {}
				pcall(function() -- line: 1399
					-- upvalues: p65 (copy)
					p65:SetAttribute("AzureGrabbed", nil)
					p65.PrimaryPart.Massless = false
					p65.Humanoid.PlatformStand = false
				end)
				pcall(function() -- line: 1404
					-- upvalues: p64 (copy)
					p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
				end)

				return
			end

			local v758 = p64.State.MousePosition or p64:GetPivot().LookVector

			Network:FireClientConnection(p64.Player, "SetTrackingMousePosition", "REMOTE_EVENT", v758)
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			p64:PCallLocal("SetGrabAbilityLocks", false)
			p64:PCallLocal("SetGrabStaminaRegenReduction", false)
			p64.State.GrabbingFlag = nil
			task.defer(function() -- line: 1442
				-- upvalues: p64 (copy), throw (copy), v758 (copy)
				p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownSuccess)
				throw(v758)
			end)
		end)
	end
	function t9.sv_MissGrab(_, p69) -- line: 1449
		-- upvalues: Util (copy)
		p69:SetCooldownOf("Grab", p69.Config.Grab.CooldownMiss)
		Util:CreateSpeedMultiplier(p69.Rig, p69.Config.Grab.MissSlowness, "AzureGrabMissed", p69.Config.Grab.MissSlownessDuration)
	end
	function t9.sv_UpdateFlowers(_: {[any]: any}, p70, p71, n11: number) -- line: 1455
		p70:PCallAllClients("UpdateFlowers", p71, n11)
	end
else
	local function getRandomRotationCF(n12: number) -- line: 1460
		return CFrame.Angles(math.rad((Random.new():NextNumber(-n12, n12))), math.rad((Random.new():NextNumber(-n12, n12))), (math.rad((Random.new():NextNumber(-n12, n12)))))
	end
	local function getRandomScaleVector(n13: number) -- line: 1464
		local v306 = n13 or 0.25

		return (Vector3.new(Random.new():NextNumber(1 - v306, v306 + 1), Random.new():NextNumber(1 - v306, v306 + 1), Random.new():NextNumber(1 - v306, v306 + 1)))
	end
	local function getAbilityIcon(s12: string) -- line: 1469
		-- upvalues: v30 (copy)
		local v308 = v30 and v30:FindFirstChild("PlayerGui")
		local v309 = v308 and v308:FindFirstChild("MainUI")
		local v310 = v309 and v309:FindFirstChild("AbilityContainer")

		return v310 and v310:FindFirstChild(s12)
	end
	local function setAbilityCount(p72, s13: string, n14: number, n15: number) -- line: 1477
		-- upvalues: v30 (copy)
		local v315 = v30 and v30:FindFirstChild("PlayerGui")
		local v316 = v315 and v315:FindFirstChild("MainUI")
		local v317 = v316 and v316:FindFirstChild("AbilityContainer")
		local v318 = v317 and v317:FindFirstChild(s13)
		local v319 = v318 and v318:FindFirstChild("Charges")

		if not v319 then
			return
		end

		p72.Cache.AbilityCountTextColors = p72.Cache.AbilityCountTextColors or {}

		if not p72.Cache.AbilityCountTextColors[s13] then
			p72.Cache.AbilityCountTextColors[s13] = v319.TextColor3
		end

		local v320 = math.min(n14, n15)

		v319.Text = not (v320 > 0) and "" or tostring(v320)
		v319.TextColor3 = if not (n15 <= v320) then p72.Cache.AbilityCountTextColors[s13] else Color3.fromRGB(255, 70, 70)
	end
	local function setAbilityIconVisible(p73, s14: string, b4: boolean) -- line: 1494
		-- upvalues: v30 (copy)
		local v324 = v30 and v30:FindFirstChild("PlayerGui")
		local v325 = v324 and v324:FindFirstChild("MainUI")
		local v326 = v325 and v325:FindFirstChild("AbilityContainer")
		local v327 = v326 and v326:FindFirstChild(s14)

		if not v327 then
			return
		end

		p73.Cache.HiddenAbilityIconSizes = p73.Cache.HiddenAbilityIconSizes or {}

		local HiddenAbilityIconSizes = p73.Cache.HiddenAbilityIconSizes

		if b4 then
			if HiddenAbilityIconSizes[s14] then
				v327.Size = HiddenAbilityIconSizes[s14]
				HiddenAbilityIconSizes[s14] = nil
			end

			v327.Visible = true

			return
		end

		if not HiddenAbilityIconSizes[s14] then
			HiddenAbilityIconSizes[s14] = v327.Size
		end

		v327.Visible = false
		v327.Size = UDim2.fromScale(0, 0)
	end
	local function updateConstructCounters(p74) -- line: 1518
		-- upvalues: setAbilityCount (copy), getConstructLimit (copy)
		local v330 = p74.State.ConstructCounts or {}

		setAbilityCount(p74, "Sow", v330.GroundBulb or 0, (getConstructLimit(p74, "GroundBulb")))
		setAbilityCount(p74, "Blossom", v330.Vine or 0, (getConstructLimit(p74, "Vine")))
	end
	local function getGolemLifetimeBarData(p75) -- line: 1525
		local Golems = p75.State.Golems

		if not Golems then
			return nil
		end

		local v333 = p75.State.ControllingGolem or p75.State.SelectedGolem
		local v334 = v333 and Golems[v333]

		if v334 then
			return v334
		end

		for _, v in pairs(Golems) do
			return v
		end

		return nil
	end
	local function updateGolemLifetimeBar(p76) -- line: 1544
		local Unravel = p76.Behavior.Abilities.Unravel
		local Golems = p76.State.Golems
		local v340, g344

		if not Golems then
			v340 = nil
		else
			local v341 = p76.State.ControllingGolem or p76.State.SelectedGolem

			v340 = v341 and Golems[v341]

			if v340 then
			else
				g344 = nil

				for _, v in pairs(Golems) do
					v340 = v
					g344 = true

					if g344 then
						break
					end
				end

				if not g344 then
					v340 = nil
				end
			end
		end

		g344 = false

		if not v340 or not v340.Lifetime or not v340.RemainingLifetime then
			Unravel.ChargeDuration = nil
			Unravel.CurrentRecharge = nil
			Unravel.RechargeInverted = nil
			Unravel.RechargePaused = nil

			return
		end

		local v345 = math.clamp(v340.RemainingLifetime, 0, v340.Lifetime)

		if p76.State.ControllingGolem and v340.LifetimeStartedAt then
			v345 = math.max(v345 - (os.clock() - v340.LifetimeStartedAt), 0)
		end

		Unravel.ChargeDuration = v340.Lifetime
		Unravel.CurrentRecharge = math.clamp(v340.Lifetime - v345, 0, v340.Lifetime)
		Unravel.RechargeInverted = true
		Unravel.RechargePaused = not p76.State.ControllingGolem or not v340.LifetimeStartedAt
	end

	function t9.lcl_DenyBuild(_: {[any]: any}, p77, _: string) -- line: 1566
		-- upvalues: Util (copy), __playSound (copy)
		Util:CreateWarning("AzureBuildNo", "Move further away from your other plants.")
		__playSound(p77, "BuildDenied", {
			Parent = workspace
		})
	end
	function t9.lcl_SetGolemSpawnAbilityLocks(_: {[any]: any}, _, b5: boolean) -- line: 1571
		-- upvalues: Util (copy)
		task.defer(function() -- line: 1572
			-- upvalues: Util (copy), b5 (copy)
			for _, v in ipairs({
				"Slash",
				"Sow",
				"Blossom",
				"Unravel"
			}) do
				Util:ToggleLockForAbilityIcon(v, "GolemSpawn", b5)
			end
		end)
	end
	function t9.lcl_SetGrabAbilityLocks(_: {[any]: any}, _, b6: boolean) -- line: 1579
		-- upvalues: Util (copy)
		task.defer(function() -- line: 1580
			-- upvalues: Util (copy), b6 (copy)
			for _, v in ipairs({
				"Slash",
				"Sow",
				"Blossom",
				"Unravel"
			}) do
				Util:ToggleLockForAbilityIcon(v, "AzureGrab", b6)
			end
		end)
	end
	function t9.lcl_SetGrabStaminaRegenReduction(_: {[any]: any}, p80, b7: boolean) -- line: 1588
		-- upvalues: Sprinting (copy)
		if b7 then
			if p80.Cache.AzureGrabStaminaGain == nil then
				p80.Cache.AzureGrabStaminaGain = Sprinting.StaminaGain or 20
			end

			Sprinting.StaminaGain = p80.Cache.AzureGrabStaminaGain * 0.25
		elseif p80.Cache.AzureGrabStaminaGain ~= nil then
			Sprinting.StaminaGain = p80.Cache.AzureGrabStaminaGain
			p80.Cache.AzureGrabStaminaGain = nil
		end

		if not b7 then
			p80.Cache.AzureGrabConnected = nil
		end
	end
	function t9.lcl_RegisterSeeker(_: {[any]: any}, p81, t33: {[any]: any}) -- line: 1603
		-- upvalues: v29 (copy)
		p81.State.ActiveSeekers = p81.State.ActiveSeekers or {}

		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = true
		Part.CanTouch = true
		Part.Transparency = not v29 and 1 or 0.9
		Part.Size = Vector3.new(8, 8, 8)
		Part.Anchored = true
		Part.Name = "SeekerHoverHitbox"
		Part.Parent = workspace.Map.Ingame
		Part.Shape = Enum.PartType.Ball
		Part.CFrame = t33.CFrame
		Part:SetAttribute("UUID", t33.UUID)
		p81.State.ActiveSeekers[t33.UUID] = {
			Selectable = false,
			HoverHitbox = Part
		}
	end
	function t9.lcl_UnregisterSeeker(_: {[any]: any}, p82, t35: {[any]: any}) -- line: 1622
		p82.State.ActiveSeekers = p82.State.ActiveSeekers or {}

		local v365 = p82.State.ActiveSeekers[t35.UUID]

		if v365 then
			v365.HoverHitbox:Destroy()
			table.clear(v365)
			p82.State.ActiveSeekers[t35.UUID] = nil
		end
	end
	function t9.lcl_CreateGolemStatueHighlight(_: {[any]: any}, _, p84) -- line: 1632
		local Highlight = Instance.new("Highlight")

		Highlight.FillTransparency = 0.9
		Highlight.OutlineTransparency = 0.7
		Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		Highlight.FillColor = Color3.new(0.341176, 0.12549, 0.384314)
		Highlight.Parent = p84

		return Highlight
	end
	function t9.lcl_ToggleStatueHighlight(_: {[any]: any}, _, p86, b8: boolean) -- line: 1643
		p86.FillTransparency = not b8 and 0.9 or 0.1
		p86.OutlineTransparency = not b8 and 0.7 or 0.1
		p86.FillColor = if not b8 then Color3.new(0.341176, 0.12549, 0.384314) else Color3.new(0.701961, 0, 1)
	end
	function t9.lcl_CreateGolem(_: {[any]: any}, p87, t39: {[any]: any}) -- line: 1649
		-- upvalues: v29 (copy), updateGolemLifetimeBar (copy), Util (copy), TweenService (copy)
		if not p87.State.Golems then
			return
		end

		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = true
		Part.CanTouch = true
		Part.Transparency = not v29 and 1 or 0.9
		Part.Size = Vector3.new(8, 8, 8)
		Part.Anchored = true
		Part.Name = "GolemHoverHitbox"
		Part.Parent = workspace.Map.Ingame
		Part.Shape = Enum.PartType.Ball
		Part.CFrame = t39.CFrame
		Part:SetAttribute("UUID", t39.UUID)
		p87.State.Golems[t39.UUID] = {
			Selectable = false,
			HoverHitbox = Part,
			Lifetime = t39.Lifetime,
			RemainingLifetime = t39.RemainingLifetime or t39.Lifetime
		}
		updateGolemLifetimeBar(p87)
		p87.Animations.GolemSpawn:Play()
		Util:ApplyCameraShake(0.25, 4.8)
		p87.Behavior:EnableStomping(p87)

		local MassInfectionShockwaveVignette = p87.Config.Instances.MassInfectionShockwaveVignette
		local v379 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v379.Name = "AZURELONGSHINE"
		v379.Parent = p87.Player.PlayerGui

		local ImageLabel = v379:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(4.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(4.8, function() -- line: 1691
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(5.8, function() -- line: 1698
				-- upvalues: v379 (copy)
				v379:Destroy()
			end)
		end
	end
	function t9.lcl_UpdateGolemLifetime(_: {[any]: any}, p88, p89, n16: number?) -- line: 1704
		-- upvalues: updateGolemLifetimeBar (copy)
		local v385 = p88.State.Golems and p88.State.Golems[p89]

		if not v385 then
			return
		end

		v385.RemainingLifetime = n16

		if p89 == p88.State.ControllingGolem then
			v385.LifetimeStartedAt = os.clock()
		else
			v385.LifetimeStartedAt = nil
		end

		updateGolemLifetimeBar(p88)
	end
	function t9.lcl_DestroyGolem(_, p91, p92) -- line: 1717
		-- upvalues: __pcallMethod (copy), TweenService (copy)
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p91, false)

		local v389 = p91.State.Golems[p92]

		if not v389 then
			return
		end

		if v389.HoverHitbox then
			v389.HoverHitbox:Destroy()
		end

		if v389.Highlight then
			v389.Highlight:Destroy()
			v389.Highlight = nil
		end

		p91.State.Golems[p92] = nil
		table.clear(v389)

		if not next(p91.State.Golems) then
			p91.Behavior.Abilities.Unravel.ChargeDuration = nil
			p91.Behavior.Abilities.Unravel.CurrentRecharge = nil
			p91.Behavior.Abilities.Unravel.RechargeInverted = nil
			p91.Behavior.Abilities.Unravel.RechargePaused = nil
		end

		local MassInfectionShockwaveVignette = p91.Config.Instances.MassInfectionShockwaveVignette
		local v391 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v391.Name = "AZUREQUICKSHINE"
		v391.Parent = p91.Player.PlayerGui

		local ImageLabel = v391:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1754
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1761
				-- upvalues: v391 (copy)
				v391:Destroy()
			end)
		end
	end
	function t9.lcl_ControlGolem(_: {[any]: any}, p93, p94, p95, n17: number?, b9: boolean?, cFrame: CFrame?) -- line: 1768
		-- upvalues: Util (copy), setAbilityIconVisible (copy), Sprinting (copy), TweenService (copy), RunService (copy), updateGolemLifetimeBar (copy)
		local v400 = p93.State.Golems[p94]

		if not v400 then
			return
		end

		v400.RemainingLifetime = n17 or v400.RemainingLifetime
		v400.LifetimeStartedAt = if b9 ~= false then os.clock() else nil
		v400.Statue = nil

		if v400.Highlight then
			v400.Highlight:Destroy()
			v400.Highlight = nil
		end

		if not p95 then
			p93.Behavior.Abilities.Unravel.Name = "Burrowing"
		else
			Util:ToggleLockForAbilityIcon("Unravel", "PowerGolem", true)
		end

		p93.Behavior.Abilities.Slash.Name = "Pummeling"
		p93.Behavior.Abilities.Sow.Name = "Blooming"
		p93.Behavior.Abilities.Blossom.Name = "Unearthing"
		setAbilityIconVisible(p93, "Grab", false)
		Util:ToggleLockForAbilityIcon("Grab", "Golem", true)
		p93.Cache.CachedStaminaData = {
			Stamina = Sprinting.Stamina,
			MaxStamina = Sprinting.MaxStamina
		}
		p93.Cache.LastStamina = Sprinting.Stamina

		local Stamina = p93.Config.Golem.Stamina
		local v402 = v400.LastStamina or 40
		local v403 = v400.LastExited or 0
		local v404 = math.clamp(v402 + (os.clock() - v403) * p93.Config.Golem.StaminaGainIdle, 0, Stamina)

		Sprinting.MaxStamina = Stamina
		Sprinting.Stamina = v404

		if cFrame == nil then
			local v405 = Util:CreateCameraOffset(p93.Rig, Vector3.new(0, 0, 0), "Golem")

			TweenService:Create(v405, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 4, 0)
			}):Play()
		else
			local v406 = cFrame.Position + Vector3.new(0, 1.5, 0)
			local v407 = Util:CreateCameraOffset(p93.Rig, Vector3.new(0, 0, 0), "Golem")
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Value = 0
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play()

			local connection = nil

			connection = RunService.RenderStepped:Connect(function(_: number) -- line: 1820
				-- upvalues: NumberValue (copy), v406 (copy), p93 (copy), v407 (copy), connection (ref)
				local NumberValueValue = NumberValue.Value
				local v765 = v406

				v407.Value = (p93.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(v765):Lerp(Vector3.new(0, 4, 0), NumberValue.Value)

				if NumberValueValue >= 1 then
					connection:Disconnect()
				end
			end)
		end

		local MassInfectionShockwaveVignette = p93.Config.Instances.MassInfectionShockwaveVignette
		local v411 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v411.Name = "AZUREQUICKSHINE"
		v411.Parent = p93.Player.PlayerGui

		local ImageLabel = v411:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1847
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1854
				-- upvalues: v411 (copy)
				v411:Destroy()
			end)
		end

		p93.State.ControllingGolem = p94
		p93.AnimationType = "Golem"
		updateGolemLifetimeBar(p93)
	end
	function t9.lcl_ReleaseGolem(_: {[any]: any}, p96, p97, p98, p99, n19: number?, cFrame: CFrame?) -- line: 1864
		-- upvalues: __pcallMethod (copy), Sprinting (copy), Util (copy), TweenService (copy), RunService (copy), v30 (copy), updateGolemLifetimeBar (copy)
		local v420 = p96.State.Golems[p97]

		if not v420 then
			return
		end

		v420.HoverHitbox.CFrame = p99
		v420.Statue = p98
		v420.Highlight = __pcallMethod("lcl_CreateGolemStatueHighlight", p96, p98)
		v420.RemainingLifetime = n19 or v420.RemainingLifetime
		v420.LifetimeStartedAt = nil
		v420.LastExited = os.clock()
		v420.LastStamina = Sprinting.Stamina
		p96.Behavior.Abilities.Unravel.Name = "Inflorescence"
		p96.Behavior.Abilities.Slash.Name = "Perforating"
		p96.Behavior.Abilities.Sow.Name = "Seeker Bulb"
		p96.Behavior.Abilities.Blossom.Name = "Stigmatize"

		local v421 = p96.Cache.CachedStaminaData or {}
		local v422 = v421.MaxStamina or p96.Config.MaxStamina
		local v423 = math.clamp(v421.Stamina or (p96.Cache.LastStamina or v422), 0, v422)

		Sprinting.MaxStamina = v422
		Sprinting.Stamina = v423

		if cFrame == nil then
			local v424 = Util:CreateCameraOffset(p96.Rig, Vector3.new(0, 4, 0), "Golem", 0.75)

			TweenService:Create(v424, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Value = Vector3.new(0, 0, 0)
			}):Play()
		else
			local v425 = cFrame.Position + Vector3.new(0, 1.5, 0)
			local v426 = Util:CreateCameraOffset(p96.Rig, Vector3.new(0, 0, 0), "Golem")
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Value = 0
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play()

			local connection = nil

			connection = RunService.RenderStepped:Connect(function(_: number) -- line: 1901
				-- upvalues: NumberValue (copy), v425 (copy), p96 (copy), v426 (copy), connection (ref)
				local NumberValueValue = NumberValue.Value
				local v768 = v425 + Vector3.new(0, 4, 0)

				v426.Value = (p96.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(v768):Lerp(Vector3.new(0, 0, 0), NumberValue.Value)

				if NumberValueValue >= 1 then
					connection:Disconnect()
				end
			end)
		end

		Util:ToggleLockForAbilityIcon("Grab", "Golem", false)

		local v429 = v30 and v30:FindFirstChild("PlayerGui")
		local v430 = v429 and v429:FindFirstChild("MainUI")
		local v431 = v430 and v430:FindFirstChild("AbilityContainer")
		local v432 = v431 and v431:FindFirstChild("Grab")

		if v432 then
			p96.Cache.HiddenAbilityIconSizes = p96.Cache.HiddenAbilityIconSizes or {}

			local HiddenAbilityIconSizes = p96.Cache.HiddenAbilityIconSizes

			if HiddenAbilityIconSizes.Grab then
				v432.Size = HiddenAbilityIconSizes.Grab
				HiddenAbilityIconSizes.Grab = nil
			end

			v432.Visible = true
		end

		p96.State.ControllingGolem = nil
		p96.AnimationType = nil
		updateGolemLifetimeBar(p96)

		local MassInfectionShockwaveVignette = p96.Config.Instances.MassInfectionShockwaveVignette
		local v435 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v435.Name = "AZUREQUICKSHINE"
		v435.Parent = p96.Player.PlayerGui

		local ImageLabel = v435:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1938
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1945
				-- upvalues: v435 (copy)
				v435:Destroy()
			end)
		end
	end
	function t9.lcl_OnHomingStopped(_, p101) -- line: 1951
		p101.LookFlag = nil
		p101.Cache.HomingInstances = nil
	end
	function t9.lcl_OnHomingStart(_, p103) -- line: 1964
		-- upvalues: Util (copy), TweenService (copy), RunService (copy)
		local Attachment = Instance.new("Attachment", p103.Rig.PrimaryPart)
		local clone = p103.Config.Instances.HomingLooker:Clone()

		clone.Attachment0 = Attachment
		clone.CFrame = p103.Rig.PrimaryPart.CFrame
		clone.Parent = p103.Rig.PrimaryPart

		local v443 = Util:CreateFOVMultiplier(p103.Player, 1, "ScopeAzure")

		TweenService:Create(v443, TweenInfo.new(1.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play()
		p103.LookFlag = true
		p103.Rig.Humanoid.AutoRotate = false
		p103.Rig:SetAttribute("DirectionalMovementDisabled", true)
		task.spawn(function() -- line: 1976
			-- upvalues: Util (copy), p103 (copy), TweenService (copy), RunService (copy), clone (copy), v443 (copy), Attachment (copy)
			local v769 = Util:CreateCameraOffset(p103.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming")

			TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(-2.5, 1, 0)
			}):Play()
			RunService:BindToRenderStep("AzureCameraUpdate", Enum.RenderPriority.Camera.Value + 2, function() -- line: 1980
				-- upvalues: clone (copy), p103 (copy)
				local LookVector = workspace.CurrentCamera.CFrame.LookVector
				local vector3 = Vector3.new(LookVector.X, 0, LookVector.Z)

				if vector3 ~= vector3 then
					return
				end

				clone.CFrame = CFrame.new(p103.Rig.PrimaryPart.Position, p103.Rig.PrimaryPart.Position + vector3)
			end)

			while p103.LookFlag do
				RunService.Heartbeat:Wait()
			end

			TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(0, 0, 0)
			}):Play()
			TweenService:Create(v443, TweenInfo.new(0.3), {
				Value = 1
			}):Play()
			task.delay(0.3, function() -- line: 1997
				-- upvalues: v769 (copy), v443 (copy)
				v769:Destroy()
				v443:Destroy()
			end)
			RunService:UnbindFromRenderStep("AzureCameraUpdate")
			Attachment:Destroy()
			clone:Destroy()
			p103.Rig.Humanoid.AutoRotate = true
			p103.Rig:SetAttribute("DirectionalMovementDisabled", nil)
		end)
	end
	function t9.lcl_InitHomingUI(_: {[any]: any}, _, p105) -- line: 2009
		-- upvalues: TweenService (copy)
		local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		for _, descendant in pairs(p105:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				local t44 = {
					ImageTransparency = descendant.ImageTransparency
				}

				descendant.ImageTransparency = 1
				TweenService:Create(descendant, tweenInfo, t44):Play()
			elseif descendant:IsA("TextLabel") then
				local t45 = {
					TextTransparency = descendant.TextTransparency,
					TextStrokeTransparency = descendant.TextStrokeTransparency
				}

				descendant.TextTransparency = 1
				descendant.TextStrokeTransparency = 1
				TweenService:Create(descendant, tweenInfo, t45):Play()
			end
		end
	end
	function t9.lcl_UpdateHomingUI(_: {[any]: any}, _, p107, p108) -- line: 2032
		local v456 = math.clamp(p108, 0, 1)
		local RingFrame = p107.RingFrame
		local LeftFill = RingFrame.LeftClip.LeftFill
		local RightFill = RingFrame.RightClip.RightFill
		local UIGradient = LeftFill.UIGradient
		local UIGradient2 = RightFill.UIGradient
		local v462 = v456 * 360

		if v456 <= 0 then
			LeftFill.Visible = false
			RightFill.Visible = false

			return
		end

		RightFill.Visible = true

		if v462 <= 180 then
			LeftFill.Visible = false
			UIGradient2.Enabled = true
			UIGradient2.Rotation = v462

			return
		end

		UIGradient2.Enabled = true
		UIGradient2.Rotation = 180
		LeftFill.Visible = true
		UIGradient.Enabled = true
		UIGradient.Rotation = v462
	end
	function t9.lcl_DestroyHomingUI(_: {[any]: any}, _, p110) -- line: 2065
		-- upvalues: TweenService (copy)
		local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		for _, descendant in pairs(p110:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				TweenService:Create(descendant, tweenInfo, {
					ImageTransparency = 1
				}):Play()
			elseif descendant:IsA("TextLabel") then
				TweenService:Create(descendant, tweenInfo, {
					TextTransparency = 1,
					TextStrokeTransparency = 1
				}):Play()
			end
		end

		game.Debris:AddItem(p110, 0.6)
	end
	function t9.lcl_StartMouseTracking(_, p112) -- line: 2077
		-- upvalues: getTrajectoryPoints (copy), spawn (copy)
		local Attachment = Instance.new("Attachment")
		local Attachment2 = Instance.new("Attachment")
		local clone = p112.Config.Instances.TrajectoryBeam:Clone()
		local clone4 = p112.Config.Instances.TrajectoryTarget:Clone()
		local Grab = p112.Config.Grab
		local ThrowVelocity = Grab.ThrowVelocity
		local v477 = workspace.Gravity * Grab.GravityCoefficient
		local raycastParams = RaycastParams.new()

		raycastParams.RespectCanCollide = true
		raycastParams.CollisionGroup = "Killers"
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = workspace.Players:GetDescendants()
		Attachment2.Parent = workspace.Terrain
		clone.Parent = workspace.Map.Ingame
		clone4.Parent = workspace.Map.Ingame
		clone.Attachment0 = Attachment
		clone.Attachment1 = Attachment2

		local n21 = 0
		local t48 = {}

		for _, descendant in ipairs(p112.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") then
				table.insert(t48, descendant)
			end
		end

		local n22 = 0

		while p112.State and p112.State.TrackingMousePosition do
			if not p112.State.MousePosition then
				task.wait()
			else
				local v484 = p112.State.GrabbedRoot or p112.Rig.PrimaryPart
				local CFrame2 = v484.CFrame
				local v486 = (p112.State.MousePosition or Vector3.new(0, 0, 1)).Unit * ThrowVelocity
				local _, v488, v489, v490, v491 = getTrajectoryPoints(Vector3.new(0, 1, 0) * -v477, v486, CFrame2.Position, raycastParams)
				local v492 = math.clamp(n21 * 2, 0, (math.max(0, 0.75 - n22)))

				if v492 > 0 then
					for _, _ in t48 do
					end
				end

				n22 += v492
				Attachment.Parent = v484
				clone.CurveSize0 = v488
				clone.CurveSize1 = v489
				Attachment.CFrame = Attachment.Parent.CFrame:inverse() * v490
				Attachment2.CFrame = Attachment2.Parent.CFrame:inverse() * v491
				clone4:PivotTo(v491)
				n21 = task.wait()
			end
		end

		spawn(function() -- line: 2141
			-- upvalues: t48 (copy)
			for _ = 1, 16 do
				for _, _ in t48 do
				end

				task.wait()
			end
		end)
		Attachment:Destroy()
		Attachment2:Destroy()
		clone:Destroy()
		clone4:Destroy()
	end
	function t9.cl_UpdateFlowers(_: {[any]: any}, p113, p114, n23: number) -- line: 2156
		-- upvalues: TweenService (copy)
		local function createOneFlower(p115) -- line: 2157
			-- upvalues: p113 (copy), TweenService (copy)
			local clone = p113.Config.Instances.InfectionFlower:Clone()
			local v775 = math.random(0, 1)

			if v775 == 0 then
				v775 = -1
			end

			local v776 = p115:FindFirstChild("Torso") or p115:FindFirstChild("UpperTorso")

			if v776 == nil then
				return
			end

			local v777 = CFrame.new((math.random() - 0.5) * v776.Size.X, (math.random() - 0.5) * v776.Size.Y, v775 * v776.Size.Z / 2) * CFrame.Angles(v775 ~= -1 and 1.5707963267948966 or -1.5707963267948966, 0, 0) * CFrame.Angles(0, math.random() * 2 * 3.141592653589793, 0)
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Name = "SizeValue"
			NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 2175
				-- upvalues: clone (copy), NumberValue (copy)
				clone:ScaleTo((math.max(NumberValue.Value, 0.01)))
			end)
			NumberValue.Value = 0.01
			NumberValue.Parent = clone

			local Weld = Instance.new("Weld")

			Weld.C0 = v777
			Weld.Part0 = v776
			Weld.Part1 = clone.PrimaryPart
			Weld.Parent = clone.PrimaryPart

			for _, descendant in pairs(clone:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant ~= clone.PrimaryPart then
					local Weld2 = Instance.new("Weld")

					Weld2.C0 = clone.PrimaryPart.CFrame:ToObjectSpace(descendant.CFrame)
					Weld2.Part0 = clone.PrimaryPart
					Weld2.Part1 = descendant
					Weld2.Parent = descendant
					descendant.Anchored = false
				end
			end

			clone.PrimaryPart.Anchored = false
			clone.Parent = p115
			TweenService:Create(NumberValue, TweenInfo.new(0.5), {
				Value = 0.6
			}):Play()

			return {
				Character = p115,
				FlowerModel = clone,
				FlowerSize = NumberValue,
				FlowerWeld = Weld
			}
		end
		local function deleteOneFlower(p116) -- line: 2209
			-- upvalues: p113 (copy), TweenService (copy)
			local v784 = p113.State.FlowersGenerated[p116]

			if v784 == nil then
				return
			end

			local v785 = v784.Flowers[1]

			if v785 == nil then
				return
			end

			TweenService:Create(v785.FlowerSize, TweenInfo.new(1), {
				Value = 0
			}):Play()
			task.delay(1, function() -- line: 2222
				-- upvalues: v785 (copy)
				v785.FlowerModel:Destroy()
			end)
			table.remove(v784.Flowers, 1)
			v784.Count = v784.Count - 1
		end
		local function deleteAllFlowers(p117) -- line: 2229
			-- upvalues: p113 (copy), deleteOneFlower (copy)
			local v787 = p113.State.FlowersGeneratedDatat[p117]

			if v787 == nil then
				return
			end

			for _ = #v787.Flowers, 1, -1 do
				deleteOneFlower(p117)
			end
		end

		local v502 = p113.State.FlowersGenerated[p114]

		if v502 == nil then
			v502 = {
				Count = 0,
				Flowers = {}
			}
			p113.State.FlowersGenerated[p114] = v502
		end

		if n23 ~= v502.Count then
			if n23 < v502.Count then
				for _ = #v502.Flowers, n23 + 1, -1 do
					deleteOneFlower(p114)
				end
			elseif n23 > v502.Count then
				for _ = 1, n23 - v502.Count do
					local v505 = createOneFlower(p114)

					table.insert(v502.Flowers, v505)
					v502.Count = v502.Count + 1
				end
			end
		end

		if v502.Count == 0 then
			p113.State.FlowersGenerated[p114] = nil
		end
	end
	function t9.lcl_ClearRemoveAllFlowers(_, p119) -- line: 2270
		-- upvalues: t9 (copy)
		local FlowersGenerated = p119.State.FlowersGenerated

		if FlowersGenerated == nil then
			return
		end

		for k, _ in pairs(FlowersGenerated) do
			t9:cl_UpdateFlowers(p119, k, 0)
		end
	end
	function t9.cl_ListenForCrackRoots(_: {[any]: any}, p120, p121) -- line: 2281
		-- upvalues: t1 (copy), getRandomScaleVector (copy), getRandomRotationCF (copy), TweenService (copy), v30 (copy), Util (copy), Debris (copy)
		local u514 = true
		local t51 = {}
		local t52 = {}
		local CrackVisualiserOptions = p120.Config.CrackVisualiserOptions
		local v518 = t1

		for k, v in pairs(v518) do
			if CrackVisualiserOptions[k] == nil then
				CrackVisualiserOptions[k] = v
			end
		end

		local v521 = CrackVisualiserOptions

		local function onChildAdded(p122) -- line: 2287
			-- upvalues: t51 (copy), v521 (copy), getRandomScaleVector (copy), getRandomRotationCF (copy), TweenService (copy), t52 (copy), p121 (copy)
			if t51[p122] then
				return
			end

			t51[p122] = true

			local DivotSize = v521.DivotSize

			for i = 0, p122.Size.Z, DivotSize / 2 do
				for j = -1, 1, 2 do
					local v793 = DivotSize * getRandomScaleVector(v521.DivotSizeDeviance)
					local Part = Instance.new("Part")
					local v795 = p122.Size.X * v521.WidthMultiplier
					local v796 = v795 * j * 0.75 + Random.new():NextNumber(-v795 * v521.WidthDeviance, v795 * v521.WidthDeviance)
					local cFrame = CFrame.new(v796, -v521.DivotDepth, -i + p122.Size.Z / 2)
					local AwayRotation = v521.AwayRotation
					local AwayRotationDeviance = v521.AwayRotationDeviance
					local v800 = CFrame.fromAxisAngle(p122.CFrame.RightVector * j, (math.rad((Random.new():NextNumber(AwayRotation - AwayRotationDeviance, AwayRotation + AwayRotationDeviance))))) * getRandomRotationCF(v521.RandomRotation)

					if v521.Tweens and v521.TweenConfig then
						Part.CFrame = p122.CFrame * cFrame * getRandomRotationCF(360) - p122.CFrame.YVector * 3
						TweenService:Create(Part, v521.TweenConfig, {
							Size = v793,
							CFrame = p122.CFrame * cFrame * v800
						}):Play()
					else
						Part.CFrame = p122.CFrame * cFrame * v800
						Part.Size = v793
					end

					Part.CanCollide = false
					Part.CanQuery = false
					Part.CanTouch = false
					Part.Material = p122.Material
					Part.Color = p122.Color
					Part.Anchored = true
					Part.Parent = workspace.Map
					table.insert(t52, Part)

					if v521.TimeInterval > 0 then
						task.wait(v521.TimeInterval)
					end

					if not p121.Parent then
						break
					end
				end
			end
		end

		p121.ChildAdded:Connect(onChildAdded)

		for _, child in p121:GetChildren() do
			onChildAdded(child)
		end

		task.spawn(function() -- line: 2340
			-- upvalues: p121 (copy), u514 (ref), v30 (copy), Util (copy), t51 (copy), p120 (copy)
			local v801 = tostring(p121) .. "SpeedMultiplier"

			while u514 do
				local Character = v30.Character

				if tostring(Character.Parent) ~= "Survivors" or not Util:IsAlive(Character) then
					task.wait()
				else
					local SpeedMultipliers = Character:FindFirstChild("SpeedMultipliers")

					if not SpeedMultipliers then
						task.wait()
					else
						local overlapParams = OverlapParams.new()

						overlapParams.FilterType = Enum.RaycastFilterType.Include
						overlapParams.FilterDescendantsInstances = { Character.PrimaryPart }

						local v805 = false

						for k, _ in pairs(t51) do
							if #workspace:GetPartsInPart(k, overlapParams) > 0 then
								v805 = true

								break
							end
						end

						if v805 then
							if not SpeedMultipliers:FindFirstChild(v801) then
								Util:CreateSpeedMultiplier(Character, p120.Config.GolemFissure.VictimSpeedMult, v801)
							end
						elseif SpeedMultipliers:FindFirstChild(v801) then
							SpeedMultipliers:FindFirstChild(v801):Destroy()
						end

						task.wait(0.016666666666666666)

						if not u514 and SpeedMultipliers:FindFirstChild(v801) then
							SpeedMultipliers:FindFirstChild(v801):Destroy()
						end
					end
				end
			end
		end)
		p121.AncestryChanged:Connect(function() -- line: 2388
			-- upvalues: u514 (ref), t52 (copy), v521 (copy), TweenService (copy), Debris (copy)
			u514 = nil

			for _, v in ipairs(t52) do
				if v521.Tweens and v521.TweenConfig then
					TweenService:Create(v, v521.TweenConfig, {
						Size = Vector3.new(0, 0, 0)
					}):Play()
					Debris:AddItem(v, 3)
				else
					v:Destroy()
				end
			end
		end)
	end
	function t9.cl_OnHomingStart(_, p124) -- line: 2402
		-- upvalues: v30 (copy), __playSound (copy), TweenService (copy)
		if p124.Player == v30 then
			return
		end

		__playSound(p124, "GrabWarning", {
			RollOffMaxDistance = 100
		})

		local clone = p124.Config.Instances.EyeGlintVFX:Clone()

		clone.Parent = p124.Rig.Head
		clone.VFX:Emit(6)
		game.Debris:AddItem(clone, 2)

		local clone5 = p124.Config.Instances.HomingSpotlightOthers:Clone()
		local t53 = {
			Angle = clone5.Angle,
			Range = clone5.Range,
			Color = clone5.Color,
			Brightness = clone5.Brightness
		}

		clone5.Color = Color3.new(1, 1, 1)
		clone5.Range = 0
		clone5.Angle = 0
		clone5.Brightness = 1
		clone5.Parent = p124.Rig.PrimaryPart
		TweenService:Create(clone5, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), t53):Play()
		p124.Cache = p124.Cache or {}
		p124.Cache.HomeInstances = {
			SpotLight = clone5
		}
	end
	function t9.cl_OnHomingStopped(_, p126) -- line: 2426
		-- upvalues: v30 (copy), TweenService (copy)
		if p126.Player == v30 then
			return
		end

		local v532 = p126.Cache and (p126.Cache.HomeInstances and p126.Cache.HomeInstances.SpotLight)

		if not v532 then
			warn("theres nothing")

			return
		end

		TweenService:Create(v532, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Angle = 0,
			Brightness = 0,
			Range = 0
		}):Play()
		game.Debris:AddItem(v532, 0.9)
		table.clear(p126.Cache.HomeInstances)
		p126.Cache.HomeInstances = nil
	end
	function t9.cl_UpdateTentacleTrackingPart(_, p128, p129) -- line: 2439
		-- upvalues: RunService (copy), __pcallMethod (copy), v29 (copy), Util (copy)
		p128.State.GrabbedRoot = p129

		local PreAnimation = RunService.PreAnimation

		if p128.UpdateTentacleConnection then
			p128.UpdateTentacleConnection:Disconnect()
			p128.UpdateTentacleConnection = nil
		end

		if p128.BezierBoneTracker then
			p128.BezierBoneTracker:Destroy()
			p128.BezierBoneTracker = nil
		end

		local v537 = __pcallMethod("getTentacles", p128)

		if not v537 and v29 then
			warn("[Azure]: This Azure has no tentacles!")
		end

		local v538 = __pcallMethod("getGrabbingTentacle", p128, v537)

		if not p129 or not v538 then
			if v29 then
				warn("[Azure]: Failed to get grabbing tentacle!")
			end

			return
		end

		v538.Transform = CFrame.identity

		local Torso = p128.Rig:FindFirstChild("Torso")
		local TorsoCFrame = Torso.CFrame
		local elapsed = os.clock()
		local t54 = {}

		repeat
			table.insert(t54, v538)
			v538 = v538:FindFirstChildOfClass("Bone")
		until not v538

		local u543 = Torso.Position - TorsoCFrame.LookVector * 0.8 + TorsoCFrame.UpVector * 0.4
		local u544 = Torso.Position + TorsoCFrame.RightVector * 1 * 7 + TorsoCFrame.UpVector * 7 - TorsoCFrame.LookVector * 4
		local p129Position = p129.Position

		p128.BezierBoneTracker = Util:BezierBoneTracking(v537, t54, u543, u544, p129Position, 1, 1)
		p128.UpdateTentacleConnection = PreAnimation:Connect(function(_) -- line: 2490
			-- upvalues: p128 (copy), Torso (copy), p129 (copy), u543 (ref), u544 (ref), p129Position (ref), elapsed (copy)
			if not p128.BezierBoneTracker then
				return
			end

			local TorsoCFrame2 = Torso.CFrame
			local p129CFrame = p129.CFrame

			u543 = Torso.Position - TorsoCFrame2.LookVector * 0.8 + TorsoCFrame2.UpVector * 0.4
			u544 = Torso.Position + TorsoCFrame2.RightVector * 1 * 7 + TorsoCFrame2.UpVector * 7 - TorsoCFrame2.LookVector * 4
			p129Position = p129CFrame.Position
			p128.BezierBoneTracker.StartPoint = u543
			p128.BezierBoneTracker.ControlPoint = u544
			p128.BezierBoneTracker.EndPoint = p129Position
			p128.BezierBoneTracker.Time = math.clamp((os.clock() - elapsed) / 0.1, 0.1, 1)
		end)
		p128.Maid:Add(p128.UpdateTentacleConnection)
		p128.Maid:Add(p128.BezierBoneTracker)
	end
	function t9.cl_OnThrown(_, p132, p133) -- line: 2519
		-- upvalues: Util (copy)
		local PrimaryPart = p133.PrimaryPart

		if not PrimaryPart then
			return
		end

		local clone = p132.Config.Instances.ThrowWindVFX:Clone()

		clone.Parent = workspace.Terrain
		p132.Cache = p132.Cache or {}
		p132.Cache.TrailVFXInstances = p132.Cache.TrailVFXInstances or {}
		p132.Cache.TrailVFXInstances[p133] = clone
		p132.Maid:Add(clone)
		task.spawn(function() -- line: 2532
			-- upvalues: clone (copy), Util (copy), p133 (copy), PrimaryPart (copy), p132 (copy)
			while clone.Parent and Util:IsAlive(p133) do
				local AssemblyLinearVelocity = PrimaryPart.AssemblyLinearVelocity

				if AssemblyLinearVelocity.Magnitude <= 0.01 then
					AssemblyLinearVelocity = Vector3.new(0, 1, 0)
				end

				clone.WorldCFrame = CFrame.new(PrimaryPart.Position, PrimaryPart.Position - AssemblyLinearVelocity)
				task.wait()
			end

			if p132.Cache.TrailVFXInstances[p133] then
				local v814 = p132.Cache.TrailVFXInstances[p133]

				p132.Cache.TrailVFXInstances[p133] = nil
				v814:Destroy()
			end
		end)
	end
	function t9.cl_OnThrowEnded(_, p135, p136) -- line: 2550
		if p135.Cache and (p135.Cache.TrailVFXInstances and p135.Cache.TrailVFXInstances[p136]) then
			local v554 = p135.Cache.TrailVFXInstances[p136]

			p135.Cache.TrailVFXInstances[p136] = nil
			v554:Destroy()
		end
	end
	function t9.cl_CreateConstruct(_: {[any]: any}, p137, t56: {[any]: any}) -- line: 2558
		-- upvalues: v30 (copy), updateConstructCounters (copy), __pcallMethod (copy)
		if p137.Player ~= v30 then
		end

		local t56Type = t56.Type

		t56.Owner = p137.Player

		local v559 = p137.Config.ClientConstructBehavior[t56Type]

		if not v559 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { t56Type }`)

			return
		end

		local v560 = p137.Config.ConstructConfigs and p137.Config.ConstructConfigs[t56Type]

		if not v560 then
			warn(`[{ script:GetFullName() }]: No server construct data for type: { t56Type }`)
		end

		t56.Model = p137.Config.Instances[`{ t56Type }Model`]

		for k, v in pairs(p137.Config.ClientConstructConfigs[t56Type]) do
			t56[k] = v
		end

		t56.Meta = v560 or {}
		v559.Create(t56)

		if p137.Player == v30 and (t56.Type == "GroundBulb" or t56.Type == "Vine") then
			p137.State.ConstructCounts = p137.State.ConstructCounts or {}
			p137.State.ConstructCounts[t56.Type] = (p137.State.ConstructCounts[t56.Type] or 0) + 1
			updateConstructCounters(p137)
		end

		if t56.Type == "Seeker" and p137.Player == v30 then
			v559.CreateLocalUI(t56.UUID)
			__pcallMethod("lcl_RegisterSeeker", p137, t56)
		end
	end
	function t9.cl_ConstructEvent(_, p139, p140, p141, ...) -- line: 2606
		-- upvalues: v30 (copy)
		local p140Type = p140.Type
		local v568 = p139.Config.ClientConstructBehavior[p140Type]

		if not v568 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { p140Type }`)

			return
		end

		local v569 = v568[p141]

		if v569 then
			v569(p140.UUID, ...)
		else
			warn(`[{ script:GetFullName() }]: No client construct event for { p141 }`)
		end

		if p139.Player == v30 and p140.Type == "Seeker" and p141 == "OnDetectedChanged" then
			local v570 = p139.State.ActiveSeekers[p140.UUID]

			if v570 then
				warn("event thing", p140, p141, ...)
				v570.Selectable = table.pack(...)[1] > 0
			end
		end
	end
	function t9.cl_DestroyConstruct(_, p143, p144) -- line: 2630
		-- upvalues: v30 (copy), updateConstructCounters (copy), __pcallMethod (copy)
		local p144Type = p144.Type
		local v575 = p143.Config.ClientConstructBehavior[p144Type]

		if not v575 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { p144Type }`)

			return
		end

		v575.Destroy(p144.UUID)

		if p143.Player == v30 and (p144.Type == "GroundBulb" or p144.Type == "Vine") then
			p143.State.ConstructCounts = p143.State.ConstructCounts or {}
			p143.State.ConstructCounts[p144.Type] = math.max((p143.State.ConstructCounts[p144.Type] or 1) - 1, 0)
			updateConstructCounters(p143)
		end

		if p144.Type == "Seeker" and p143.Player == v30 then
			__pcallMethod("lcl_UnregisterSeeker", p143, p144)
		end
	end
	function t9.cl_OnGroundExplode(_: {[any]: any}, _, vector3: Vector3, p146, n24: number) -- line: 2651
		-- upvalues: delay (copy), TweenService (copy)
		local v581 = n24 or 1
		local SavedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel
		local v583 = ((if SavedQualityLevel ~= Enum.SavedQualitySetting.Automatic then math.floor((tonumber((3 + SavedQualityLevel.Value) / 13))) else 2)) or 0

		for _ = 1, math.random(1, (math.floor(v583 / 2) + 1) * v581) do
			local Part = Instance.new("Part")

			Part.Size = Vector3.new(2 + Random.new():NextNumber() * 1, 1.5 + Random.new():NextNumber() * 1.5, 2 + Random.new():NextNumber() * 1) * (v581 / 2 + 0.5)
			Part.CanCollide = false
			Part.CanQuery = false
			Part.CanTouch = false
			Part.Color = p146.Color
			Part.Material = p146.Material
			Part.Transparency = p146.Transparency + 0.1
			Part.CFrame = CFrame.new(vector3)
			Part.AssemblyLinearVelocity = Vector3.new(math.random(-45, 45), math.random(25, 75), math.random(-45, 45)) * v581
			Part.AssemblyAngularVelocity = Vector3.new(math.random(-45, 45), math.random(-45, 45), math.random(-45, 45)) * v581
			Part.Parent = workspace
			delay(1, function() -- line: 2671
				-- upvalues: TweenService (copy), Part (copy)
				TweenService:Create(Part, TweenInfo.new(0.5), {
					Transparency = 1
				}):Play()
			end)
			game:GetService("Debris"):AddItem(Part, 2)
		end
	end
	function t9.cl_StartRoots(_, p148) -- line: 2678
		p148.State.RootsFromGolem = {}
	end
	function t9.cl_GREP(_: {[any]: any}, p149, cFrame: CFrame, vector3: Vector3, b10: boolean) -- line: 2682
		-- upvalues: TweenService (copy)
		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = false
		Part.CanTouch = false
		Part.AudioCanCollide = false
		Part.Anchored = true
		Part.Transparency = 1
		Part.Size = vector3
		Part.CFrame = cFrame

		local children = p149.Config.Instances.RootImages:GetChildren()
		local clone = children[math.random(1, #children)]:Clone()

		clone.Transparency = 1
		clone.Parent = Part
		Part.Parent = workspace
		TweenService:Create(clone, TweenInfo.new(0.3), {
			Transparency = 0
		}):Play()

		local n25 = 1

		if b10 ~= true then
			n25 = #p149.State.RootsFromGolem + 1
		end

		table.insert(p149.State.RootsFromGolem, n25, Part)
	end
	function t9.cl_HideAllRoots(_, p151) -- line: 2709
		-- upvalues: TweenService (copy), Debris (copy)
		task.spawn(function() -- line: 2710
			-- upvalues: p151 (copy), TweenService (copy), Debris (copy)
			local v815 = table.clone(p151.State.RootsFromGolem)

			p151.State.RootsFromGolem = nil

			for i = #v815, 1, -1 do
				local v817 = v815[i]

				if v817 then
					local Decal = v817:FindFirstChildOfClass("Decal")

					if Decal then
						TweenService:Create(Decal, TweenInfo.new(0.3), {
							Transparency = 1
						}):Play()
					end
				end

				task.wait(0.016666666666666666)
				Debris:AddItem(v817, 1)
			end
		end)
	end
	function t9.cl_AnimateAzureStatue(_: {[any]: any}, _, p153, b11: boolean?) -- line: 2727
		-- upvalues: TweenService (copy)
		local v603 = b11 ~= false and 1 or 0
		local v604 = b11 ~= false and 0 or 1
		local NumberValue = Instance.new("NumberValue")

		NumberValue.Value = v603
		NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 2732
			-- upvalues: NumberValue (copy), p153 (copy)
			local NumberValueValue = NumberValue.Value

			p153:ScaleTo((math.max(NumberValueValue, 0.01)))
		end)

		if b11 == true then
			TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = v604
			}):Play()

			return
		end

		TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Value = v604
		}):Play()
	end
	function t9.EnableStomping(p154, p155) -- line: 2744
		-- upvalues: Players (copy), Util (copy)
		assert(p154, "must pass killerInfo as argument")

		local LocalPlayer = Players.LocalPlayer

		if LocalPlayer ~= p155.Player then
			return
		end

		for k, v in pairs(p155.Animations) do
			if k:find("GolemWalk") then
				v.KeyframeReached:Connect(function(keyframe) -- line: 2751
					-- upvalues: LocalPlayer (copy), Util (copy)
					if keyframe == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.1, 0.2)
					end
				end)
			elseif k:find("GolemRun") then
				v.KeyframeReached:Connect(function(keyframe) -- line: 2757
					-- upvalues: LocalPlayer (copy), Util (copy)
					if keyframe == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.2, 0.15)
					end
				end)
			end
		end
	end
end

t9.Abilities = {
	Slash = {
		LayoutOrder = 1,
		Name = "Perforating",
		Icon = "rbxassetid://123556520269026",
		KeybindType = "MainAbility",
		Cooldown = 1.8,
		Callback = function(p156, p157) -- line: 2774
			-- upvalues: RunService (copy), Util (copy), Sounds (copy), spawn (copy), cWait (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
			local Slash = p156.Config.Slash;

			("%*AzureCancel"):format(p156.Player.Name)

			if RunService:IsServer() then
				if p156.State.GrabbingFlag == true then
					if p156.State.ThrowRequest == false then
						p156.State.ThrowRequest = true
					end

					return {
						IsGolem = false,
						IgnoreHit = true
					}
				end

				if p156.State.ControllingGolem then
					if p156.State.GolemSpawnLocked then
						return nil
					end

					p156.AbilitiesDisabled = true
					p156.State.ControllingGolem.Cooldowns.Slash = os.clock()

					local Empowered = p156.State.ControllingGolem.Empowered
					local v615 = if not p156.State.ControllingGolem.Empowered then p156.Config.Smash else p156.Config.SmashPower
					local v616 = not Empowered and "SmashPower" or "SmashPowerWindup"
					local v617 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v617.Parent = p156.Rig.PrimaryPart
					Sounds:Play(p156.Config.Sounds[v616], v617)
					p156:SetCooldownOf("Slash", v615.Cooldown or 2)
					task.delay(v615.Windup + v615.Linger + 0.25, function() -- line: 2802
						-- upvalues: p156 (copy)
						p156.AbilitiesDisabled = false
					end)
					spawn(function() -- line: 2806
						-- upvalues: p156 (copy), cWait (copy), v615 (copy), Empowered (copy), Util (copy), Sounds (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
						local GolemTimeFlag = p156.Cache.GolemTimeFlag

						if cWait(v615.Windup, function() -- line: 2808
							-- upvalues: p156 (copy), GolemTimeFlag (copy)
							if p156.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							p156.AbilitiesDisabled = false

							return
						end

						local v823 = p156
						local v824 = not Empowered and "Smash" or "SmashPower"
						local v825 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v825.Parent = v823.Rig.PrimaryPart
						Sounds:Play(v823.Config.Sounds[v824], v825)
						Hitboxes:CreateHitbox(p156.Player, {
							Size = Vector3.new(8, 4, 10),
							Knockback = 2,
							HitMultiple = true,
							ExecuteOnKill = false,
							CFrameOffset = CFrame.new(0, 0, -3.5),
							Damage = function(p158) -- line: 2820
								-- upvalues: Statuses (copy), v615 (copy), __pcallMethod (copy), p156 (copy)
								local n26 = 0
								local v980 = Statuses:PlayerHasStatus(p158, "Atropa")

								if v980 then
									n26 = (v980.Level or 1) * v615.DamagePerAtropa
									v980.Data = v980.Data or {}
									v980.Data.IsHit = true
									__pcallMethod("sv_IncreaseOblation", p156, (math.ceil(v980.Level or 1)))
									Statuses:RemoveStatus(p158, "Atropa")
								end

								return v615.Damage + n26
							end,
							Time = v615.Linger,
							DeathProfile = {
								KillEffects = {
									Split = true
								}
							},
							AbilityType = t9.Abilities.Slash.KeybindType,
							Connections = {
								Hit = function(p159, p160) -- line: 2843
									-- upvalues: Util (copy), p156 (copy), Sounds (copy), __pcallMethod (copy)
									Util:CreateSpeedMultiplier(p159, 1.5, "HitSpeedBonus", 1.25)

									if p160 then
										p156:PlayVoiceline("SmashHit", {
											Priority = 2
										})

										local v983 = p156
										local v984 = Util:CopyTable({
											Volume = 0.35,
											PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
										})

										v984.Parent = v983.Rig.PrimaryPart
										Sounds:Play(v983.Config.Sounds.SmashHit, v984)
									end

									__pcallMethod("sv_OnMeleeHit", p156, p159)
								end
							}
						})
					end)

					return {
						IsGolem = true,
						IgnoreHit = false
					}
				end

				p156.AbilitiesDisabled = true

				local v618 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v618.Parent = p156.Rig.PrimaryPart
				Sounds:Play(p156.Config.Sounds.SlashWindup, v618)
				spawn(function() -- line: 2864
					-- upvalues: cWait (copy), Slash (copy), p156 (copy), Util (copy), Sounds (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
					local v826 = cWait
					local Windup = Slash.Windup
					local v828 = p156

					if v826(Windup, function() -- line: 140
						-- upvalues: Util (copy), v828 (copy)
						if Util:IsAlive(v828.Rig) and not v828.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end) then
						p156.AbilitiesDisabled = false

						return
					end

					local v829 = p156
					local v830 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v830.Parent = v829.Rig.PrimaryPart
					Sounds:Play(v829.Config.Sounds.Slash, v830)
					os.clock()
					Hitboxes:CreateHitbox(p156.Player, {
						Size = Vector3.new(4.5, 6, 8.5),
						Knockback = 2,
						HitMultiple = false,
						ExecuteOnKill = true,
						CFrameOffset = function() -- line: 2879
							return CFrame.new(0, 0, -2.25)
						end,
						Damage = function(p161) -- line: 2880
							-- upvalues: Statuses (copy), Slash (copy), __pcallMethod (copy), p156 (copy)
							local n27 = 0
							local v987 = Statuses:PlayerHasStatus(p161, "Atropa")

							if v987 then
								n27 = (v987.Level or 1) * Slash.DamagePerAtropa
								v987.Data = v987.Data or {}
								v987.Data.IsHit = true
								__pcallMethod("sv_IncreaseOblation", p156, (math.ceil(v987.Level or 1)))
								Statuses:RemoveStatus(p161, "Atropa")
							end

							return Slash.Damage + n27
						end,
						Time = Slash.Linger,
						AbilityType = t9.Abilities.Slash.KeybindType,
						Connections = {
							Hit = function(p162, p163) -- line: 2903
								-- upvalues: Util (copy), p156 (copy), Sounds (copy), __pcallMethod (copy)
								Util:CreateSpeedMultiplier(p162, 1.5, "HitSpeedBonus", 1.25)

								if p163 then
									p156:PlayVoiceline("StabHit", {
										Priority = 2
									})

									local v990 = p156
									local v991 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									})

									v991.Parent = v990.Rig.PrimaryPart
									Sounds:Play(v990.Config.Sounds.SlashHit, v991)
								end

								__pcallMethod("sv_OnMeleeHit", p156, p162)
							end
						}
					})
					task.delay(Slash.Endlag, function() -- line: 2915
						-- upvalues: p156 (copy)
						p156.AbilitiesDisabled = false
					end)
				end)

				return
			end

			if RunService:IsClient() then
				if p157 == nil then
					p157 = {
						IsGolem = false,
						IgnoreHit = false
					}
				end

				if p157.IgnoreHit == true then
					return
				end

				if p157.IsGolem then
					p156.Animations.GolemSlash:Play(nil, 0.8, nil)

					return
				end

				p156.Animations.Slash:Play(0.2)
			end
		end
	},
	Grab = {
		LayoutOrder = 4,
		Icon = "rbxassetid://115907381502841",
		KeybindType = "AltAbility3",
		Cooldown = 1,
		Name = "Enstrangle",
		Callback = function(p164, _: boolean?) -- line: 2946
			-- upvalues: v28 (copy), Util (copy), Sounds (copy), __pcallMethod (copy), ReplicatedStorage (copy), Projectiles (copy), t9 (copy)
			local Grab = p164.Config.Grab

			if v28 then
				if p164.State.GrabbingFlag == true then
					if p164.State.ThrowRequest == false then
						p164.State.ThrowRequest = true
					end

					return
				end

				if p164.State.ControllingGolem then
					return nil
				end

				p164.AbilitiesDisabled = true

				local v622 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v622.Parent = p164.Rig.PrimaryPart
				Sounds:Play(p164.Config.Sounds.SlashWindup, v622)

				local v623 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabWindup, true)
				local v624 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabShootFailed, true)
				local v625 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabShoot, true)

				v623:Play()
				v623.Stopped:Wait()

				if (function() -- line: 140
					-- upvalues: Util (copy), p164 (copy)
					if Util:IsAlive(p164.Rig) and not p164.Rig:GetAttribute("Stunned") then
						return false
					end

					return true
				end)() == true then
					p164.AbilitiesDisabled = false
					v625:Stop()
					v624:Stop()
					__pcallMethod("sv_MissGrab", p164)

					return
				end

				v625:Play()

				local v626 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v626.Parent = p164.Rig.PrimaryPart
				Sounds:Play(p164.Config.Sounds.Slash, v626)

				local v627 = Grab.ProjectileLifetime or Grab.Linger
				local v628 = Grab.ProjectileHitboxSize or Vector3.new(4.5, 6, 4)
				local v629 = Grab.ProjectileStartOffset or 2
				local v630 = math.max((Grab.ProjectileRange or 15) - v629 - v628.Z / 2, 0)
				local v631 = Grab.ProjectileSpeed or v630 / math.max(v627, 0.05)
				local u632 = false
				local u633 = nil
				local clone = ReplicatedStorage.Assets.Instances.Nothingburger:Clone()

				for _, v in ipairs({
					clone,
					table.unpack(clone:GetDescendants())
				}) do
					if v:IsA("BasePart") then
						v.Transparency = 1
						v.CanCollide = false
						v.CanQuery = false
						v.CanTouch = false
					end
				end

				local raycastParams = RaycastParams.new()

				raycastParams.RespectCanCollide = true
				raycastParams.CollisionGroup = "Killers"
				raycastParams.FilterType = Enum.RaycastFilterType.Exclude
				raycastParams.FilterDescendantsInstances = {
					workspace.Players,
					clone
				}
				u633 = Projectiles.new({
					Owner = p164.Player,
					Lifetime = v627,
					InitialCFrame = p164:GetPivot() * CFrame.new(0, 0, -v629),
					InitialVelocity = p164:GetPivot().LookVector * v631,
					Model = clone,
					CastParams = raycastParams,
					HitboxConfig = {
						Damage = 0,
						Knockback = 0,
						HitMultiple = false,
						PredictVelocity = false,
						ExecuteOnKill = false,
						Size = v628,
						Time = v627,
						AbilityType = t9.Abilities.Grab.KeybindType,
						Connections = {
							Hit = function(p165, p166) -- line: 3018
								-- upvalues: u632 (ref), p164 (copy), Util (copy), Sounds (copy), v624 (copy), v625 (copy), u633 (ref), __pcallMethod (copy)
								if u632 or p165 == p164.Rig then
									return
								end

								u632 = true

								if p166 then
									p164:PlayVoiceline("StabHit", {
										Priority = 2
									})

									local v833 = p164
									local v834 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									})

									v834.Parent = v833.Rig.PrimaryPart
									Sounds:Play(v833.Config.Sounds.SlashHit, v834)
								end

								v624:Destroy()
								v625:Stop()
								u633:Destroy()
								__pcallMethod("sv_GrabSurvivor", p164, p165)
							end
						}
					},
					Callbacks = {
						HitOther = function(p167) -- line: 3038
							p167:Destroy()
						end,
						Ended = function() -- line: 3041
							-- upvalues: u632 (ref), v625 (copy), v624 (copy), __pcallMethod (copy), p164 (copy)
							if u632 then
								return
							end

							u632 = true
							v625:Stop()
							v624:Play()
							__pcallMethod("sv_MissGrab", p164)
							p164.AbilitiesDisabled = false
						end
					}
				})
				u633:Launch()

				return
			end
		end
	},
	Sow = {
		LayoutOrder = 2,
		Name = "Seeker Bulb",
		Icon = "rbxassetid://109787679155717",
		KeybindType = "AltAbility1",
		Cooldown = 12,
		Callback = function(p168, s16: string) -- line: 3072
			-- upvalues: v28 (copy), spawn (copy), Util (copy), Sounds (copy), TweenService (copy), cWait (copy), Debris (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), delay (copy), __cullConstruct (copy), getConstructLimit (copy), __pcallMethod (copy), freezeStamina (copy)
			if v28 then
				local Sow = p168.Config.Sow

				if p168.State.ControllingGolem then
					if p168.State.GolemSpawnLocked then
						return "Cancel"
					end

					p168.AbilitiesDisabled = true

					local GolemTimeFlag = p168.Cache.GolemTimeFlag
					local GolemShockwave = p168.Config.GolemShockwave

					p168.State.ControllingGolem.Cooldowns.Sow = os.clock()
					p168:SetCooldownOf("Sow", GolemShockwave.Cooldown)
					spawn(function() -- line: 3089
						-- upvalues: p168 (copy), Util (copy), Sounds (copy), GolemShockwave (copy), TweenService (copy), cWait (copy), GolemTimeFlag (copy), Debris (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), delay (copy)
						p168:PlayVoiceline("ShockwaveGolem", {
							Priority = 2
						})

						local v836 = p168
						local v837 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v837.Parent = v836.Rig.PrimaryPart
						Sounds:Play(v836.Config.Sounds.ShockwaveWindup, v837)

						local v838 = Util:CreateSpeedMultiplier(p168.Player, GolemShockwave.Lunge, "GolemShockwaveLunge")

						TweenService:Create(v838, TweenInfo.new(GolemShockwave.Windup, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Value = 0.1
						}):Play()

						if cWait(GolemShockwave.Windup, function() -- line: 3095
							-- upvalues: p168 (copy), GolemTimeFlag (copy)
							if p168.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							TweenService:Create(v838, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
								Value = 1
							}):Play()
							Debris:AddItem(v838, 0.2)
							p168.AbilitiesDisabled = false

							return
						end

						TweenService:Create(v838, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							Value = 1
						}):Play()
						Debris:AddItem(v838, 1)
						Hitboxes:CreateHitbox(p168.Player, {
							Time = 0.05,
							Knockback = false,
							HitMultiple = true,
							ExecuteOnKill = false,
							Size = Vector3.new(1, 1, 1) * GolemShockwave.Radius * 2,
							Shape = Enum.PartType.Ball,
							Damage = function(p169) -- line: 3110
								-- upvalues: Util (copy), p168 (copy), TweenService (copy), GolemShockwave (copy)
								local Actor = Util:GetActor(p169)
								local v994 = if not Actor or not Actor.GetPivot then p169:GetPivot() else Actor:GetPivot()
								local Magnitude = (p168:GetPivot().Position - v994.Position).Magnitude
								local Value = TweenService:GetValue(math.clamp(1 - Magnitude / GolemShockwave.Radius, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

								return GolemShockwave.Damage * Value
							end,
							CFrameOffset = CFrame.new(0, -2, 0),
							DeathProfile = {
								KillEffects = {
									Flatten = true
								}
							},
							Connections = {
								Hit = function(p170) -- line: 3126
									-- upvalues: Util (copy), p168 (copy), GolemShockwave (copy), Actors (copy), Ragdolls (copy)
									local Actor = Util:GetActor(p170)
									local Unit = (((if not Actor or not Actor.GetPivot then p170:GetPivot() else Actor:GetPivot())).Position - p168:GetPivot().Position).Unit
									local v1000 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6000000238418579, 0)) * GolemShockwave.KnockbackPower

									if tostring(p170.Parent) == "Survivors" then
										local v1001 = p168

										Actors:IncrementActorStats(v1001.Player, {
											Action = "Hit Survivor with Shockwave",
											RewardType = "EasyKillerAction"
										})
									end

									p170.PrimaryPart.AssemblyLinearVelocity = v1000
									Ragdolls.AddProfile(p170, {
										Velocity = v1000
									})
									Ragdolls.EnableRagdoll(p170, 0.8)
								end
							}
						})

						local v839 = p168
						local v840 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v840.Parent = v839.Rig.PrimaryPart
						Sounds:Play(v839.Config.Sounds.Shockwave, v840)
						delay(GolemShockwave.Endlag, function() -- line: 3148
							-- upvalues: p168 (copy)
							p168.AbilitiesDisabled = false
						end)
					end)

					return "Golem"
				end

				if p168.State.Oblation < 0 then
					p168:SetCooldownOf("Sow", 1)

					return "Cancel"
				end

				p168:PlayVoiceline("Seeker", {
					Priority = 2
				})
				p168.AbilitiesDisabled = true
				spawn(function() -- line: 3164
					-- upvalues: Util (copy), p168 (copy), Sow (copy), cWait (copy), Sounds (copy), __cullConstruct (copy), getConstructLimit (copy), __pcallMethod (copy)
					Util:CreateSpeedMultiplier(p168.Rig, 0.6, "PlacingBuilding", Sow.Windup + Sow.Endlag - 0.1, true)

					local v841 = cWait
					local Windup = Sow.Windup
					local v843 = p168
					local v844 = v841(Windup, function() -- line: 140
						-- upvalues: Util (copy), v843 (copy)
						if Util:IsAlive(v843.Rig) and not v843.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end)
					local v845 = p168
					local v846 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v846.Parent = v845.Rig.PrimaryPart
					Sounds:Play(v845.Config.Sounds.SowWindup, v846)

					if v844 then
						p168.AbilitiesDisabled = false

						return
					end

					__cullConstruct(p168, "GroundBulb", (getConstructLimit(p168, "GroundBulb")))
					__pcallMethod("sv_DecreaseOblation", p168, 0)

					local v847 = p168
					local v848 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v848.Parent = v847.Rig.PrimaryPart
					Sounds:Play(v847.Config.Sounds.Sow, v848)

					local raycastParams = RaycastParams.new()

					raycastParams.FilterType = Enum.RaycastFilterType.Exclude
					raycastParams.FilterDescendantsInstances = { workspace.Players }
					raycastParams.CollisionGroup = "Killers"
					raycastParams.RespectCanCollide = true

					local Pivot = p168:GetPivot()
					local PivotPosition = Pivot.Position
					local LookVector = Pivot.LookVector
					local v853 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * Sow.Range
					local v854 = workspace:Raycast(PivotPosition, v853, raycastParams) or workspace:Raycast(PivotPosition + v853, Vector3.new(-0, -20, -0), raycastParams)
					local v855 = if not v854 then Pivot else CFrame.new(v854.Position, v854.Position + v854.Normal)
					local v856 = __pcallMethod("sv_GetBlockingConstruct", p168, v855.Position)

					if v856 then
						v856:FireAllClients("DenyBuild")
						p168:PCallLocal("DenyBuild", v856.UUID)
						p168:SetCooldownOf("Sow", 0)
						p168.AbilitiesDisabled = false
						__pcallMethod("sv_IncreaseOblation", p168, 0)

						return
					end

					local v857 = __pcallMethod("sv_CreateConstruct", p168, "GroundBulb", {
						CFrame = v855
					})

					local function createHitVFX(cFrame: CFrame) -- line: 3206
						-- upvalues: p168 (copy), Util (copy)
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = cFrame
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end

					v857:AddCallback("OnSurfaceHit", function(p171) -- line: 3214
						-- upvalues: p168 (copy), Util (copy)
						local cFrame = CFrame.new(p171.Position)
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = cFrame
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end, "VFX")
					v857:AddCallback("OnCharacterHit", function(p172) -- line: 3217
						-- upvalues: p168 (copy), Util (copy)
						if tostring(p172.Parent) ~= "Survivors" then
						end

						local Pivot2 = p172:GetPivot()
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = Pivot2
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end, "VFX")

					local v859 = cWait
					local Endlag = Sow.Endlag
					local v861 = p168

					v859(Endlag, function() -- line: 140
						-- upvalues: Util (copy), v861 (copy)
						if Util:IsAlive(v861.Rig) and not v861.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end)
					p168.AbilitiesDisabled = false
				end)

				return "Plant"
			end

			if s16 == "Golem" then
				p168.Animations.GolemShockwave:Play(nil, nil, 1.5)

				local GolemShockwave = p168.Config.GolemShockwave

				freezeStamina("GolemShockwave", GolemShockwave.Windup + 0.9)
				task.delay(GolemShockwave.Windup, function() -- line: 3237
					-- upvalues: Util (copy), GolemShockwave (copy)
					Util:ApplyCameraShake(0.2, GolemShockwave.Endlag)
				end)

				return
			end

			if s16 == "Plant" then
				p168.Animations.Sow:Play()
			end
		end
	},
	Blossom = {
		LayoutOrder = 3,
		Name = "Stigmatize",
		Icon = "rbxassetid://117545955019424",
		KeybindType = "AltAbility2",
		Cooldown = 15,
		Callback = function(p173, s17: string) -- line: 3253
			-- upvalues: v28 (copy), Util (copy), spawn (copy), __playSound (copy), cWait (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), v29 (copy), delay (copy), __pcallMethod (copy), Sounds (copy), __cullConstruct (copy), getConstructLimit (copy)
			local Blossom = p173.Config.Blossom

			if v28 then
				if p173.State.ControllingGolem then
					if p173.State.GolemSpawnLocked then
						return "Cancel"
					end

					p173.AbilitiesDisabled = true

					local GolemTimeFlag = p173.Cache.GolemTimeFlag
					local GolemFissure = p173.Config.GolemFissure

					p173.State.ControllingGolem.Cooldowns.Blossom = os.clock()
					p173:SetCooldownOf("Blossom", GolemFissure.Cooldown)
					Util:CreateSpeedMultiplier(p173.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true)
					p173:PlayVoiceline("StompGolem", {
						Priority = 2
					})
					spawn(function() -- line: 3272
						-- upvalues: __playSound (copy), p173 (copy), cWait (copy), GolemFissure (copy), GolemTimeFlag (copy), spawn (copy), Hitboxes (copy), Actors (copy), Util (copy), Ragdolls (copy), v29 (copy), delay (copy)
						__playSound(p173, "FissureWindup", {
							RollOffMaxDistance = 100
						})

						if cWait(GolemFissure.Windup, function() -- line: 3274
							-- upvalues: p173 (copy), GolemTimeFlag (copy)
							if p173.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							p173.AbilitiesDisabled = false

							return
						end

						local raycastParams = RaycastParams.new()

						raycastParams.FilterType = Enum.RaycastFilterType.Exclude
						raycastParams.FilterDescendantsInstances = { workspace.Players }
						raycastParams.CollisionGroup = "Killers"
						raycastParams.RespectCanCollide = true

						local Model = Instance.new("Model", workspace.Map.Ingame)

						Model.Name = "GolemCracks" .. game.HttpService:GenerateGUID(false)
						p173.Maid:Add(Model)
						game.Debris:AddItem(Model, GolemFissure.CrackLifetime)
						p173:PCallAllClients("ListenForCrackRoots", Model)

						local n28 = 0
						local LookVector = p173:GetPivot().LookVector
						local vector3 = Vector3.new(LookVector.X, 0, LookVector.Z)
						local Position = p173:GetPivot().Position
						local u868 = Position
						local v869 = GolemFissure.GroundProbeHeight or 6
						local v870 = GolemFissure.GroundProbeDepth or 18

						spawn(function() -- line: 3301
							-- upvalues: __playSound (copy), p173 (copy), n28 (ref), GolemFissure (copy), Position (copy), u868 (ref), vector3 (copy), v869 (copy), v870 (copy), raycastParams (copy), Hitboxes (copy), Actors (copy), Util (copy), Ragdolls (copy), v29 (copy), Model (copy)
							local t60 = {}
							local n29 = 0

							__playSound(p173, "FissureStomp", {
								RollOffMaxDistance = 250
							})

							while n28 < GolemFissure.Distance do
								n29 += 1

								local v1012 = ((if not (n28 <= 0) then u868 + vector3 * GolemFissure.StudInterval else Position)) + Vector3.new(0, v869, 0)
								local raycastResult = workspace:Raycast(v1012, Vector3.new(0, -(v869 + v870), 0), raycastParams)

								if not raycastResult then
									return
								end

								__playSound(p173, "FissureExplosion", {
									Position = raycastResult.Position,
									PlaybackSpeed = 0.9 + Random.new():NextNumber() * 0.20000000000000007
								})
								p173:PCallAllClients("OnGroundExplode", raycastResult.Position, raycastResult.Instance)
								Hitboxes:CreateHitbox(p173.Player, {
									Time = 0.04,
									Knockback = false,
									HitMultiple = true,
									ExecuteOnKill = false,
									Size = Vector3.new(1, 1, 1) * GolemFissure.HitboxSize,
									Shape = Enum.PartType.Ball,
									Damage = function(p174) -- line: 3323
										-- upvalues: t60 (copy), p173 (copy), Actors (copy), GolemFissure (copy)
										if t60[p174] then
											return 0
										end

										t60[p174] = true

										if tostring(p174.Parent) == "Survivors" then
											local v1034 = p173

											Actors:IncrementActorStats(v1034.Player, {
												Action = "Hit Survivor with Fissure",
												RewardType = "EasyKillerAction"
											})
										end

										return GolemFissure.Damage
									end,
									CFrame = CFrame.new(raycastResult.Position),
									CastPoint = raycastResult.Position + Vector3.new(0, 0.5, 0),
									Connections = {
										Hit = function(p175) -- line: 3341
											-- upvalues: Util (copy), p173 (copy), GolemFissure (copy), Ragdolls (copy)
											local Actor = Util:GetActor(p175)
											local Unit = (((if not Actor or not Actor.GetPivot then p175:GetPivot() else Actor:GetPivot())).Position - p173:GetPivot().Position).Unit
											local v1038 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6000000238418579, 0)) * GolemFissure.KnockbackPower

											p175.PrimaryPart.AssemblyLinearVelocity = v1038
											Ragdolls.AddProfile(p175, {
												Velocity = v1038
											})
											Ragdolls.EnableRagdoll(p175, 1)
										end
									}
								})

								if u868 then
									local v1014 = u868 - raycastResult.Position
									local Instance3 = raycastResult.Instance

									os.clock()

									local Part = Instance.new("Part")

									Part.CanCollide = false
									Part.Anchored = true
									Part.Transparency = not v29 and 1 or 0.5
									Part.CFrame = CFrame.lookAt(raycastResult.Position + v1014 / 2, raycastResult.Position + v1014)
									Part.Size = Vector3.new(GolemFissure.CrackWidth, GolemFissure.CrackHeight, v1014.Magnitude)
									Part.CollisionGroup = "Killers"
									Part.Name = tostring(n29)
									Part.Color = Instance3.Color
									Part.Material = Instance3.Material
									Part.Parent = Model
								end

								n28 += GolemFissure.StudInterval
								u868 = raycastResult.Position
								task.wait(GolemFissure.TimeInterval)
							end
						end)
						delay(GolemFissure.Endlag, function() -- line: 3428
							-- upvalues: p173 (copy)
							p173.AbilitiesDisabled = false
						end)
					end)

					return "Golem"
				end

				if p173.State.Oblation < 0 then
					p173:SetCooldownOf("Blossom", 1)

					return "Cancel"
				end

				p173:PlayVoiceline("Stigmatize", {
					Priority = 2
				})
				__pcallMethod("sv_DecreaseOblation", p173, 0)
				p173.AbilitiesDisabled = true

				local v649 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v649.Parent = p173.Rig.PrimaryPart
				Sounds:Play(p173.Config.Sounds.Blossom, v649)
				spawn(function() -- line: 3447
					-- upvalues: Util (copy), p173 (copy), Blossom (copy), cWait (copy), __pcallMethod (copy), __cullConstruct (copy), getConstructLimit (copy), Actors (copy), delay (copy)
					Util:CreateSpeedMultiplier(p173.Rig, 0.2, "PlacingBuilding", Blossom.Windup + Blossom.Endlag - 0.1, true)

					local v871 = cWait
					local Windup = Blossom.Windup
					local v873 = p173

					if v871(Windup, function() -- line: 140
						-- upvalues: Util (copy), v873 (copy)
						if Util:IsAlive(v873.Rig) and not v873.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end) then
						p173.AbilitiesDisabled = false

						return
					end

					local raycastParams = RaycastParams.new()

					raycastParams.FilterType = Enum.RaycastFilterType.Exclude
					raycastParams.FilterDescendantsInstances = { workspace.Players }
					raycastParams.CollisionGroup = "Killers"
					raycastParams.RespectCanCollide = true

					local Position = p173:GetPivot().Position
					local raycastResult = workspace:Raycast(p173:GetPivot().Position, Vector3.new(0, -9, 0), raycastParams)
					local v877 = CFrame.new((if not raycastResult then Position + Vector3.new(-0, -20, -0) else raycastResult.Position)) * p173:GetPivot().Rotation
					local v878 = __pcallMethod("sv_GetBlockingConstruct", p173, v877.Position)

					if v878 then
						p173:PCallLocal("DenyBuild", v878.UUID)
						p173:SetCooldownOf("Blossom", 0)
						p173.AbilitiesDisabled = false

						return
					end

					__cullConstruct(p173, "Vine", (getConstructLimit(p173, "Vine")))
					__pcallMethod("sv_CreateConstruct", p173, "Vine", {
						CFrame = v877
					}):AddCallback("OnCharacterHit", function(p176) -- line: 3479
						-- upvalues: p173 (copy), Actors (copy)
						if tostring(p176.Parent) == "Survivors" then
							local v1018 = p173

							Actors:IncrementActorStats(v1018.Player, {
								Action = "Trapped Survivor with Vine",
								RewardType = "RegularKillerAction"
							})
							p173:PlayVoiceline("StigmatizeGrab", {
								Priority = 2
							})
						end
					end, "Reward")
					delay(Blossom.Endlag, function() -- line: 3486
						-- upvalues: p173 (copy)
						p173.AbilitiesDisabled = false
					end)
				end)

				return "Plant"
			end

			if s17 == "Plant" then
				p173.Animations.Stigmatize:Play(0.025, nil, 1.55)
				Util:ToggleSprinting("Blossom", false, Blossom.Windup + Blossom.Endlag)

				return
			end

			if s17 == "Golem" then
				p173.Animations.GolemFissure:Play(nil, nil, 0.8125)

				local GolemFissure = p173.Config.GolemFissure

				task.delay(GolemFissure.Windup, function() -- line: 3502
					-- upvalues: Util (copy), GolemFissure (copy)
					Util:ApplyCameraShake(0.1, GolemFissure.Endlag)
				end)
			end
		end
	},
	Unravel = {
		LayoutOrder = 5,
		Name = "Inflorescence",
		Icon = "rbxassetid://109425766636886",
		KeybindType = "AltAbility4",
		Callback = function(p177, _: string) -- line: 3516
			-- upvalues: v28 (copy), __pcallMethod (copy), Actors (copy), __playSound (copy), sv_Golem (copy)
			local _ = p177.Config.Unravel

			if v28 then
				if p177.State.GolemSpawnLocked then
					return "Cancel"
				end

				if p177.State.ControllingGolem then
					if p177.State.ControllingGolem.Empowered then
						return "Cancel"
					end

					__pcallMethod("sv_ReleaseGolem", p177, p177.State.ControllingGolem)

					return "Release"
				end

				local _, v655 = next(p177.State.Golems)

				if v655 then
					p177:PlayVoiceline("SwapGolem", {
						Priority = 2
					})
					__pcallMethod("sv_ControlGolem", p177, v655, "Control")

					return
				end

				if p177.Config.Oblation.Max > p177.State.Oblation then
					p177:SetCooldownOf("Unravel", 1)

					return "Cancel"
				end

				Actors:IncrementActorStats(p177.Player, {
					Action = "Summoned a Golem",
					RewardType = "RegularKillerAction"
				})

				local Pivot = p177:GetPivot()
				local v657 = p177.Config.Oblation.Max - p177.State.Oblation + 1

				__pcallMethod("sv_DecreaseOblation", p177, p177.Config.Oblation.Max)
				__playSound(p177, "GolemSpawned", {
					Position = Pivot.Position
				})

				local v658 = p177.Config.Golem.BaseLifetime + p177.Config.Golem.LifetimePerOblation * v657
				local v659 = sv_Golem.new(p177, Pivot, v658)
				local UUID = v659.UUID

				v659.Lifetime = v658
				v659.RemainingLifetime = v658
				v659.LifetimeToken = 0
				p177:PCallLocal("CreateGolem", {
					UUID = UUID,
					CFrame = Pivot,
					Lifetime = v658,
					RemainingLifetime = v658
				})
				p177:PCallAllClients("StartRoots")
				p177.Maid:Add(v659)
				v659.Empowered = false
				p177.State.Golems[UUID] = v659
				v659:AddCallback("OnDestroyed", function() -- line: 3565
					-- upvalues: __pcallMethod (copy), p177 (copy), v659 (copy), UUID (copy)
					__pcallMethod("sv_ReleaseGolem", p177, v659)

					if v659.Statue then
						__pcallMethod("sv_DestroyGolemStatue", p177, v659.Statue)
					end

					p177.State.Golems[UUID] = nil
					p177:PCallLocal("DestroyGolem", UUID)
					p177:PCallAllClients("HideAllRoots")
				end, "ServerOnDestroyed")
				__pcallMethod("sv_ControlGolem", p177, v659, "Newborn")

				return
			end
		end
	}
}

function t9.Created(_, p179) -- line: 3592
	-- upvalues: Maid (copy), v28 (copy), Util (copy), Network (copy), RunService (copy), __pcallMethod (copy), Actors (copy), Hitboxes (copy), spawn (copy), v30 (copy), Device (copy), TweenService (copy)
	local Config = p179.Config

	p179.Maid = Maid.new()
	p179.Meta = {}
	p179.Instances = {}
	p179.State = {}
	p179.State.Oblation = Config.Oblation.Start
	p179.State.OblationTickFlag = 0
	p179.State.OblationProgress = 0
	p179.State.KilledSurvivors = 0
	p179.State.Constructs = {}
	p179.State.ConstructCreationIndex = 0
	p179.State.Golems = {}
	p179.State.FlowersGenerated = {}
	p179.NetworkConnections = {}
	p179.ConnectionDictionary = {}
	p179.Rig:SetAttribute("Oblation", p179.State.Oblation)

	if v28 then
		task.spawn(function() -- line: 3616
			-- upvalues: Util (copy), p179 (copy)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabWindup, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShoot, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShootFailed, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShootSuccess, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabWalk, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabThrow, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimSuccess, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimWalk, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimThrow, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateEnter, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateExit, true)
		end)

		function p179.PCallAllClients(_: {[any]: any}, s19: string, ...) -- line: 3635
			-- upvalues: Network (copy), p179 (copy)
			warn("calling function", s19)
			Network:FireAllClientConnection(`{ p179.Player.Name }PCallAllClients`, "REMOTE_EVENT", s19, ...)
		end
		function p179.PCallLocal(_: {[any]: any}, s20: string, ...) -- line: 3640
			-- upvalues: Network (copy), p179 (copy)
			Network:FireClientConnection(p179.Player, `{ p179.Player.Name }PCallLocal`, "REMOTE_EVENT", s20, ...)
		end

		local t63 = {}

		p179.Maid:Add(RunService.Heartbeat:Connect(function(_: number) -- line: 3652
			-- upvalues: t63 (copy), Util (copy), __pcallMethod (copy), p179 (copy), Config (copy)
			for _, child in ipairs(workspace.Players.Survivors:GetChildren()) do
				if not t63[child] and Util:IsAlive(child) and child.Humanoid.Health <= child.Humanoid.MaxHealth / 2 then
					__pcallMethod("sv_AddOblationCharge", p179, Config.Oblation.BuildPerInjured)
					t63[child] = true
					child.AncestryChanged:Once(function() -- line: 3664
						-- upvalues: t63 (copy), child (copy)
						t63[child] = nil
					end)
				end
			end
		end))
		p179.NetworkConnections.EndAzureQTE = {
			`{ p179.Player.Name }EndAzureQTE`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }EndAzureQTE`, "REMOTE_EVENT", function(p180, p181, b13: boolean) -- line: 3673
			-- upvalues: Util (copy), p179 (copy), Actors (copy)
			if not Util:IsAlive(p180 and p180.Character) and p180.Character.Parent.Name == "Survivors" then
				return
			end

			local v889 = nil

			for _, v in pairs(p179.State.Constructs) do
				if p181 == v.Root then
					v889 = v

					break
				end
			end

			if not v889 or p180 ~= v889.WorkedOnBy then
				return
			end

			if Util:GetActor(p180) and b13 then
				Actors:IncrementActorStats(p180, {
					Action = "Disarmed an Azure trap",
					Money = 5,
					EXP = 5,
					RewardType = nil
				})
			end

			v889:GiveCharacterAtropa(p180.Character, p179.Config.AtropaOnDefuse)
			v889:EndQTE(b13)
		end)
		p179.NetworkConnections.UpdateMouse = {
			`{ p179.Player.Name }AzureUpdateMouse`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureUpdateMouse`, "UREMOTE_EVENT", function(p182, vector3: Vector3) -- line: 3705
			-- upvalues: p179 (copy)
			if p182 ~= p179.Player then
				p182:Kick()

				return
			end

			if vector3.X ~= vector3.X or vector3.Y ~= vector3.Y or vector3.Z ~= vector3.Z then
				p182:Kick()
			end

			if vector3.Magnitude <= 0.001 or math.isinf(vector3.Magnitude) then
				vector3 = Vector3.new(0, 0, 1)
			end

			p179.State.MousePosition = vector3
			p179.State.LastMouseUpdate = os.clock()
		end)
		p179.NetworkConnections.Grab = {
			`{ p179.Player.Name }AzureRequestGrab`,
			"REMOTE_FUNCTION"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureRequestGrab`, "REMOTE_FUNCTION", function(p183, p184) -- line: 3718
			-- upvalues: p179 (copy), Hitboxes (copy), spawn (copy), __pcallMethod (copy)
			if p183 ~= p179.Player then
				return false
			end

			if not p179.State.HomingActive then
				return false
			end

			if not Hitboxes:LineOfSight(p179.Rig, p184) then
				return false
			end

			p179.AbilitiesDisabled = true
			p179.DisabledAbilities = {}
			spawn(function() -- line: 3734
				-- upvalues: p179 (copy), __pcallMethod (copy), p184 (copy)
				p179.State.HomingActive = false
				__pcallMethod("sv_GrabSurvivor", p179, p184)
			end)

			return true
		end)
		p179.State.RootDistances = {
			[1] = {
				Distance = 0,
				Origin = nil
			},
			[2] = {
				Distance = 3.3333333333333335,
				Origin = nil
			},
			[3] = {
				Distance = 6.666666666666667,
				Origin = nil
			}
		}

		local vector3 = Vector3.new(0, 0, 0)

		p179.Maid:Add(RunService.Heartbeat:Connect(function() -- line: 3759
			-- upvalues: p179 (copy), vector3 (ref)
			local t64 = {}
			local v897 = p179.Rig.PrimaryPart.Position + Vector3.new(0, -p179.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
			local Magnitude = (v897 - vector3).Magnitude

			if Magnitude <= 0.001 then
				return
			end

			for _, v in pairs(p179.State.RootDistances) do
				if v.Origin == nil then
					v.Origin = v897
				end

				local v901 = v.Distance + Magnitude

				if v901 >= 10 then
					t64[#t64 + 1] = {
						v.Origin,
						v897
					}
					v901 %= 10
					v.Origin = v897
				end

				v.Distance = v901
			end

			vector3 = v897

			local _, v903 = next(p179.State.Golems)

			if v903 == nil then
				return
			end

			local v904 = p179.State.ControllingGolem ~= nil

			for _, v in pairs(t64) do
				local v907 = v[1] - v[2]
				local v908 = if not (v907.Magnitude <= 0.001) then v907.Unit else Vector3.new(0, 0, 1)
				local v909 = CFrame.new(v[2], v[2] + v908) * CFrame.new((math.random() - 0.5) / 0.5 * 5 / 4, 0, -5)

				p179:PCallAllClients("GREP", v909, Vector3.new(5, 0, 10), not v904)
			end
		end))

		return
	end

	local v666 = p179.Player == v30
	local u667 = nil

	p179.NetworkConnections.PCallAllClients = {
		`{ p179.Player.Name }PCallAllClients`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }PCallAllClients`, "REMOTE_EVENT", function(p185, ...) -- line: 3814
		-- upvalues: __pcallMethod (copy), p179 (copy)
		__pcallMethod("cl_" .. p185, p179, ...)
	end)
	p179.NetworkConnections.BeginQTE = {
		`{ p179.Player.Name }AzureBeginQTE`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureBeginQTE`, "REMOTE_EVENT", function(p186) -- line: 3819
		-- upvalues: p179 (copy), u667 (ref), Network (copy)
		warn("client received message to begin qte")

		local Behavior = require(p179.Config.Instances.ClientQTEModules.Behavior)
		local UI = require(p179.Config.Instances.ClientQTEModules.UI)

		u667 = Behavior.new(UI, p186)
		u667:AddCallback("OnDestroyed", function(b14: boolean) -- line: 3827
			-- upvalues: u667 (ref), Network (copy), p179 (copy), p186 (copy)
			warn("client ondestroyed callback called")
			u667 = nil
			Network:FireServerConnection(`{ p179.Player.Name }EndAzureQTE`, "REMOTE_EVENT", p186, b14)
		end, "FireServer")
	end)
	p179.NetworkConnections.ServerForceEndQTE = {
		`{ p179.Player.Name }AzureForceQTEStop`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureForceQTEStop`, "REMOTE_EVENT", function(p187) -- line: 3836
		-- upvalues: u667 (ref)
		warn("client received message to end qte")

		if u667 and p187 == u667.WorkingOn then
			warn("client destroying qte object from server request")
			u667:Destroy()
		end
	end)
	p179.NetworkConnections.awdangit = {
		`{ p179.Player.Name }AzureQTEWarning`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureQTEWarning`, "REMOTE_EVENT", function(s21: string) -- line: 3845
		-- upvalues: Util (copy)
		Util:CreateWarning("son", s21)
	end)

	if v666 then
		p179.State.ActiveSeekers = {}
		p179.State.ConstructCounts = {
			GroundBulb = 0,
			Vine = 0
		}
		p179.NetworkConnections.PCallLocal = {
			`{ p179.Player.Name }PCallLocal`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }PCallLocal`, "REMOTE_EVENT", function(p188, ...) -- line: 3853
			-- upvalues: __pcallMethod (copy), p179 (copy)
			__pcallMethod("lcl_" .. p188, p179, ...)
		end)
		p179.NetworkConnections.GetHover = {
			`{ p179.Player.Name }AzureGetHover`,
			"REMOTE_FUNCTION"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureGetHover`, "REMOTE_FUNCTION", function() -- line: 3858
			-- upvalues: p179 (copy)
			if p179.State.SelectedGolem then
				return {
					p179.State.SelectedGolem,
					"Golem"
				}
			end

			if p179.State.SelectedSeeker then
				return {
					p179.State.SelectedSeeker,
					"Seeker"
				}
			end

			return nil
		end)

		local v668 = v30:GetAttribute("Device") or "PC"
		local CurrentCamera = workspace.CurrentCamera
		local Mouse = v30:GetMouse()
		local clone = p179.Config.Instances.OhMyGodBruh:Clone()

		clone.Parent = v30.PlayerGui.TemporaryUI
		p179.Maid:Add(clone)

		if Device:GetPlayerDevice() == "Mobile" then
			clone.Position = UDim2.fromScale(0.9, 0.075)
		end

		p179.Cache.OblationAbilityLocks = p179.Cache.OblationAbilityLocks or {}

		local function setOblationLock(s22: string, b15: boolean) -- line: 3881
			-- upvalues: p179 (copy), Util (copy)
			if b15 == p179.Cache.OblationAbilityLocks[s22] then
				return
			end

			p179.Cache.OblationAbilityLocks[s22] = b15
			Util:ToggleLockForAbilityIcon(s22, "Oblation", b15)
		end

		local n31 = -1
		local NumberValue = Instance.new("NumberValue")

		NumberValue.Value = 0
		p179.ConnectionDictionary.LocalTick = RunService.Heartbeat:Connect(function(dt: number) -- line: 3893
			-- upvalues: p179 (copy), n31 (ref), TweenService (copy), clone (copy), NumberValue (copy), CurrentCamera (copy), v668 (copy), Mouse (copy), __pcallMethod (copy), Util (copy)
			local v920 = 1 - 0.95 ^ (dt * 60)
			local v921 = p179.Rig:GetAttribute("Oblation") or 0
			local Start = p179.Config.Oblation.Start
			local Max = p179.Config.Oblation.Max
			local v924 = math.clamp((v921 - Start) / (Max - Start), 0, 1)

			if v921 ~= n31 then
				TweenService:Create(clone.Fill, TweenInfo.new(0.3), {
					Size = UDim2.fromScale(1.5, v924 * 0.9 + 0.35)
				}):Play()
				n31 = v921
			end

			if math.abs(v924 - 1) <= 0.001 then
				NumberValue.Value = math.lerp(NumberValue.Value, 90, v920)
			elseif math.abs(v924) <= 0.001 then
				NumberValue.Value = math.lerp(NumberValue.Value, 0, v920)
			end

			local Spawn = clone.Spawn

			Spawn.Rotation = Spawn.Rotation + NumberValue.Value * dt

			local Spawn2 = clone.Spawn

			Spawn2.Rotation = Spawn2.Rotation % 360

			if p179.State.ControllingGolem then
				p179.State.LastCameraCFrame = CurrentCamera.CFrame
				p179.State.LastCameraFocus = CurrentCamera.Focus
			end

			local v927 = if v668 ~= "PC" then Ray.new(CurrentCamera.CFrame.Position, CurrentCamera.CFrame.LookVector) else CurrentCamera:ScreenPointToRay(Mouse.X, Mouse.Y)
			local ray = Ray.new(v927.Origin, v927.Direction.Unit * 450)
			local raycastParams = RaycastParams.new()

			raycastParams.CollisionGroup = "Killers"
			raycastParams.FilterDescendantsInstances = {}
			raycastParams.FilterType = Enum.RaycastFilterType.Include

			if not p179.State.ControllingGolem then
				for _, v in pairs(p179.State.ActiveSeekers) do
					if v.HoverHitbox and v.HoverHitbox:GetAttribute("UUID") and v.Selectable then
						raycastParams:AddToFilter(v.HoverHitbox)
					end
				end

				local v932 = workspace:Spherecast(ray.Origin, 7, ray.Direction, raycastParams)

				if v932 and v932.Instance then
					local UUID = v932.Instance:GetAttribute("UUID")

					p179.State.SelectedSeeker = UUID
					p179.State.SelectedGolem = nil
				else
					p179.State.SelectedSeeker = nil
					p179.State.SelectedGolem = nil
				end
			else
				p179.State.SelectedSeeker = nil
				p179.State.SelectedGolem = nil
			end

			for k, _ in pairs(p179.State.ActiveSeekers) do
				__pcallMethod("cl_ConstructEvent", p179, {
					Type = "Seeker",
					UUID = k
				}, "UpdateSelectionStatus", k == p179.State.SelectedSeeker)
			end

			for _, v in pairs(p179.State.Golems) do
				local Highlight = v.Highlight
				local Statue = v.Statue

				if Highlight and Statue then
					__pcallMethod("lcl_ToggleStatueHighlight", p179, Highlight, false)
				end
			end

			local v940 = p179.State.ControllingGolem ~= nil
			local v941 = next(p179.State.Golems) ~= nil

			p179.Behavior.Abilities.Unravel.Name = if not v940 then if not v941 then not p179.State.SelectedSeeker and "Inflorescence" or "Create" else "Control" else "Burrowing"

			local v942 = not v940 and (not v941 and v921 < 15)

			if v942 == p179.Cache.OblationAbilityLocks.Unravel then
				return
			end

			p179.Cache.OblationAbilityLocks.Unravel = v942
			Util:ToggleLockForAbilityIcon("Unravel", "Oblation", v942)
		end)
		Network:SetConnection("SetTrackingMousePosition", "REMOTE_EVENT", function(vector3: Vector3) -- line: 3980
			-- upvalues: p179 (copy), spawn (copy), __pcallMethod (copy), RunService (copy), Network (copy), Util (copy), v30 (copy), TweenService (copy)
			p179.State.TrackingMousePosition = not vector3 or false

			if not vector3 then
				spawn(function() -- line: 3984
					-- upvalues: __pcallMethod (copy), p179 (copy)
					__pcallMethod("lcl_StartMouseTracking", p179)
				end)
				RunService:BindToRenderStep("MouseTracking", 1, function() -- line: 3988
					-- upvalues: p179 (copy), Network (copy)
					local CurrentCameraCFrame = workspace.CurrentCamera.CFrame
					local Unit = (CurrentCameraCFrame.LookVector - CurrentCameraCFrame.RightVector * 0.1 + CurrentCameraCFrame.UpVector * 0.2).Unit

					p179.State.MousePosition = Unit
					Network:FireServerConnection(`{ p179.Player.Name }AzureUpdateMouse`, "UREMOTE_EVENT", Unit)
				end)

				local v944 = Util:CreateFOVMultiplier(v30, 1, "AzureAiming")

				TweenService:Create(v944, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Value = 1.2
				}):Play()

				return
			end

			local v945 = Util:CreateFOVMultiplier(v30, 1.2, "AzureAiming", 0.7)

			TweenService:Create(v945, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 1
			}):Play()
			p179.State.MousePosition = vector3
			RunService:UnbindFromRenderStep("MouseTracking")
		end)
	end
end
function t9.Destroyed(_, p190) -- line: 4018
	-- upvalues: v27 (copy), __pcallMethod (copy), v28 (copy), v29 (copy), Network (copy)
	warn("actorInfo destroyed called", debug.traceback())

	if p190.Destroyed then
		warn("nononono")

		return
	end

	p190.Destroyed = true

	if v27 then
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p190, false)
		__pcallMethod("lcl_SetGrabAbilityLocks", p190, false)
		__pcallMethod("lcl_SetGrabStaminaRegenReduction", p190, false)
		__pcallMethod("lcl_ClearRemoveAllFlowers", p190)
	end

	warn("Destroying maid......")
	p190.Maid:Destroy()

	local v677 = `{ not v28 and "CLIENT" or "SERVER" } | Destroyed Maid!`

	if v29 then
		warn(`[Azure]: { v677 }`)
	end

	for v678, v679 in p190.ConnectionDictionary do
		local v680 = `{ not v28 and "CLIENT" or "SERVER" } | Disconnected connection: { v679 }`

		if v29 then
			warn(`[Azure]: { v680 }`)
		end

		v679:Disconnect()
		p190.NetworkConnections[v678] = nil
	end

	for v681, v682 in p190.NetworkConnections do
		local v683 = `{ not v28 and "CLIENT" or "SERVER" } | Disconnected network connection: { v682[2] }/{ v682[1] }`

		if v29 then
			warn(`[Azure]: { v683 }`)
		end

		Network:RemoveConnection(v682[1], v682[2])
		p190.NetworkConnections[v681] = nil
	end

	for _, v685 in p190.Instances do
		if typeof(v685) == "table" then
			for _, v687 in v685 do
				if v687 and v687.Parent then
					local v688 = `{ not v28 and "CLIENT" or "SERVER" } | Removed instance reference: { v687 }`

					if v29 then
						warn(`[Azure]: { v688 }`)
					end

					v687:Destroy()
				end
			end
		else
			v685:Destroy()
		end
	end

	warn("actorInfo destroyed finished", debug.traceback())
end
function t9.OnIntroduction(_, p192, _, p194) -- line: 4070
	-- upvalues: Lighting (copy), Players (copy), Util (copy), spawn (copy), TweenService (copy)
	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 3)
	local CurrentCamera = workspace.CurrentCamera

	local function __initialize() -- line: 4073
		-- upvalues: Lighting (copy), p192 (copy), Players (copy), Util (copy), p194 (copy), CurrentCamera (copy)
		Lighting:SetCustomLighting(p192.Config.Instances.VictoryLighting)
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true)
		Util:PlayDummyCutsceneAnimations(p192, p194, "Introduction")

		if not CurrentCamera then
			return
		end

		CurrentCamera.FieldOfView = 18
	end

	workspace.Misc:WaitForChild(p192.Player.Name .. "CameraRig", 3)

	local clone = p192.Config.Instances.Spawn:Clone()

	clone.PrimaryPart.Anchored = true
	clone:SetPrimaryPartCFrame(KillerCutsceneBackground.PrimaryPart.CFrame)
	clone.Parent = KillerCutsceneBackground
	game.Debris:AddItem(clone, 15)

	local v697 = Util:LoadAnimationFromID(clone, p192.Config.Animations.Introduction.SpawnRig, true)

	v697:Play(0)

	local timestamp = tick()

	v697.TimePosition = tick() - timestamp
	spawn(__initialize)
	task.delay(p194, function() -- line: 4098
		-- upvalues: Players (copy), Lighting (copy)
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil)
		Lighting:SetAsCurrentLighting()
	end)
	task.wait(1.2666666666666666)

	local MassInfectionShockwaveVignette = p192.Config.Instances.MassInfectionShockwaveVignette
	local v700 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

	v700.Name = "AZUREQUICKSHINE"
	v700.Parent = p192.Player.PlayerGui

	local ImageLabel = v700:FindFirstChildOfClass("ImageLabel")

	if MassInfectionShockwaveVignette then
		ImageLabel.ImageTransparency = 1
		TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play()
		task.delay(0.2, function() -- line: 4117
			-- upvalues: TweenService (copy), ImageLabel (copy)
			TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play()
		end)
		task.delay(1, function() -- line: 4124
			-- upvalues: v700 (copy)
			v700:Destroy()
		end)
	end

	task.wait(1.5333333333333334)

	local MassInfectionShockwaveVignette2 = p192.Config.Instances.MassInfectionShockwaveVignette
	local v703 = MassInfectionShockwaveVignette2 and MassInfectionShockwaveVignette2:Clone()

	v703.Name = "AZUREQUICKSHINE"
	v703.Parent = p192.Player.PlayerGui

	local ImageLabel2 = v703:FindFirstChildOfClass("ImageLabel")

	if MassInfectionShockwaveVignette2 then
		ImageLabel2.ImageTransparency = 1
		TweenService:Create(ImageLabel2, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play()
		task.delay(0.2, function() -- line: 4144
			-- upvalues: TweenService (copy), ImageLabel2 (copy)
			TweenService:Create(ImageLabel2, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play()
		end)
		task.delay(1, function() -- line: 4151
			-- upvalues: v703 (copy)
			v703:Destroy()
		end)
	end
end
function t9.OnVictory(_: {[any]: any}, p195, p196, p197, p198) -- line: 4158
	-- upvalues: Players (copy), Lighting (copy), Util (copy), TweenService (copy), v30 (copy)
	if p195 == "Start" then
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true)

		local CurrentCamera = workspace.CurrentCamera

		CurrentCamera.FieldOfView = 40
		Lighting:SetCustomLighting(p196.Config.Instances.VictoryLighting)
		task.spawn(function() -- line: 4167
			-- upvalues: p196 (copy), p197 (copy), Util (copy), TweenService (copy), CurrentCamera (copy), p198 (copy)
			local timestamp = tick()
			local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5)
			local clone = p196.Config.Instances.GhostKnife:Clone()

			clone.Parent = p197.PrimaryPart
			clone.GhostWeld.Part0 = p197["Right Arm"]
			game.Debris:AddItem(clone, 15)

			local clone6 = p196.Config.Instances.Golem:Clone()

			p196.Config.Instances.AnimController:Clone().Parent = clone6
			clone6.PrimaryPart.Anchored = true
			clone6:SetPrimaryPartCFrame(KillerCutsceneBackground.PrimaryPart.CFrame)
			clone6.Parent = KillerCutsceneBackground
			clone6:PivotTo(clone6:GetPrimaryPartCFrame() * CFrame.new(0, -3, 0) * CFrame.Angles(0, 0, 0))
			game.Debris:AddItem(clone6, 15)

			local v950 = Util:LoadAnimationFromID(clone6, "rbxassetid://106484303976581", true)

			v950:Play(0)
			v950.TimePosition = tick() - timestamp
			TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				FieldOfView = 55
			}):Play()
			task.wait(4.25)

			local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)

			ColorCorrectionEffect.Name = "AzureStabCC"
			ColorCorrectionEffect.Contrast = 0
			ColorCorrectionEffect.Brightness = 0
			ColorCorrectionEffect.Saturation = 0
			ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
			TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				Brightness = 0,
				Contrast = 1,
				Saturation = 4,
				TintColor = Color3.new(0.72549, 0, 0.92549)
			}):Play()
			game.Debris:AddItem(ColorCorrectionEffect, p198)
			TweenService:Create(CurrentCamera, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				FieldOfView = 65
			}):Play()
			task.wait(2.5833333333333335)

			local ColorCorrectionEffect2 = Instance.new("ColorCorrectionEffect", game.Lighting)

			ColorCorrectionEffect2.Name = "AzureStabCC2"
			ColorCorrectionEffect2.Contrast = 0
			ColorCorrectionEffect2.Brightness = 0
			ColorCorrectionEffect2.TintColor = Color3.new(1, 1, 1)
			game.Debris:AddItem(ColorCorrectionEffect2, p198)
			TweenService:Create(ColorCorrectionEffect2, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Brightness = -2,
				Contrast = 1,
				Saturation = 3,
				TintColor = Color3.new(0, 0, 0)
			}):Play()
		end)

		return
	end

	if p195 == "End" then
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil)
		Lighting:SetAsCurrentLighting()

		local AzureStabCC = v30.PlayerGui:FindFirstChild("AzureStabCC")

		if AzureStabCC then
			AzureStabCC:Destroy()
		end

		local AzureStabCC2 = v30.PlayerGui:FindFirstChild("AzureStabCC2")

		if AzureStabCC2 then
			AzureStabCC2:Destroy()
		end
	end
end
function t9.OnInflictedDamage(p199, _, n32: number) -- line: 4246
	-- upvalues: __pcallMethod (copy)
	__pcallMethod("sv_AddOblationProgress", p199, n32 * p199.Config.Oblation.BuildPerDamage)
end
function t9.OnKill(p201, p202, _: number) -- line: 4250
	if p202.Parent == workspace.Players.Survivors then
		local State = p201.State

		State.KilledSurvivors = State.KilledSurvivors + 1
	end
end
function t9.OnExecution(_,actor,victim)
 return require(script.ExecutionCompatibility).Run(actor,victim)
end;


return t9

]==========])
targets[ [==========[ServerStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========] ]=module([==========[ServerStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],[==========[-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- Bytecode (Base64):
-- CQPDAQ9nZXRBY3RpdmVPYmplY3QJSXNQbGF5aW5nBFN0b3ANc3RvcEFuaW1hdGlvbg5HZXREZXNjZW5kYW50cwtCbG9vbWluZ1ZGWAxHZXRBdHRyaWJ1dGUPUGFydGljbGVFbWl0dGVyA0lzQQRCZWFtBVRyYWlsB0VuYWJsZWQKUG9pbnRMaWdodAlTcG90TGlnaHQMU3VyZmFjZUxpZ2h0DnNldEJsb29taW5nVkZYFVdpdGhlclRpbWVyQ29ubmVjdGlvbgpEaXNjb25uZWN0DldpdGhlclRpbWVyR3VpB0Rlc3Ryb3kQY2xlYXJXaXRoZXJUaW1lcgpBbmltYXRpb25zDENvb2xkb3duTG9vcAZMb29wZWQEUGxheQhjb29sZG93bgZ0eXBlb2YGbnVtYmVyBE1ldGEMU2xlZXBpbmdUaW1lBXRhYmxlE2dldFNsZWVwaW5nRHVyYXRpb24EVGltZQ5GaW5kRmlyc3RDaGlsZAdEaXNwbGF5CVRleHRMYWJlbA9nZXRUaW1lckRpc3BsYXkGUGFyZW50Am9zBWNsb2NrBG1hdGgDbWF4AyUqcwtSb3VuZE51bWJlcgZmb3JtYXQEVGV4dAVNb2RlbAtQcmltYXJ5UGFydA9UaW1lR3VpVGVtcGxhdGUFQ2xvbmUMQmlsbGJvYXJkR3VpB0Fkb3JuZWUVU3R1ZHNPZmZzZXRXb3JsZFNwYWNlCUhlYXJ0YmVhdAdDb25uZWN0EHN0YXJ0V2l0aGVyVGltZXIFT3duZXILTG9jYWxQbGF5ZXIISW5zdGFuY2UDbmV3CUhpZ2hsaWdodBdBenVyZVRyYXBPd25lckhpZ2hsaWdodAROYW1lBEVudW0SSGlnaGxpZ2h0RGVwdGhNb2RlC0Fsd2F5c09uVG9wCURlcHRoTW9kZQZDb2xvcjMHZnJvbVJHQglGaWxsQ29sb3IMT3V0bGluZUNvbG9yEEZpbGxUcmFuc3BhcmVuY3kTT3V0bGluZVRyYW5zcGFyZW5jeRFhZGRPd25lckhpZ2hsaWdodAZUYXJnZXQIUG9zaXRpb24BWAFZAVoHVmVjdG9yMwZDRnJhbWUGQW5nbGVzB1Bpdm90VG8IRW5kUG9pbnQKU3RhcnRQb2ludAxDb250cm9sUG9pbnQFQWxwaGEDbWluC0Vhc2luZ1N0eWxlBUN1YmljD0Vhc2luZ0RpcmVjdGlvbgNPdXQIR2V0VmFsdWUHU2NhbGVUbwhBbmNob3JlZAl3b3Jrc3BhY2UDTWFwBkluZ2FtZQ5Mb2NhbEhpZ2hsaWdodAhSb290UGFydARCb25lFUZpbmRGaXJzdENoaWxkT2ZDbGFzcwZpbnNlcnQIR2V0UGl2b3QTQW5pbWF0aW9uQ29udHJvbGxlcghBbmltYXRvcgVwYWlycwlBbmltYXRpb24LQW5pbWF0aW9uSWQNTG9hZEFuaW1hdGlvbgNBZGQKV2l0aGVyTG9vcARNYWlkB0lzTG9jYWwHSXNBd2FrZQdUaW1lR3VpC0RlZnVzZVNvdW5kBlNvdW5kcwxXYXJuaW5nU291bmQHU3Bhd25JbgRJZGxlEkJlemllckJvbmVUcmFja2luZw1SZW5kZXJTdGVwcGVkBFVVSUQGQ3JlYXRlC1dpdGhlclRva2VuCklzV2l0aGVyZWQXVHJhY2tpbmdDaGFyYWN0ZXJBY3RpdmUGV2FrZXVwBEdyYWIIR3JhYklkbGUFTGV0R28MV2l0aGVyV2FrZXVwDVdpdGhlclN0YXJ0dXAHU3RvcHBlZAZXaXRoZXINU2V0UG93ZXJMZXZlbARIZWFkDk9uQ2hhcmFjdGVySGl0Ck9uUmVsZWFzZWQEUGFydAR0YXNrBHdhaXQEZ2FtZQxUd2VlblNlcnZpY2UJVHdlZW5JbmZvBVF1YXJ0DUxpbmVUaGlja25lc3MEUXVhZAJJbgxFcGlsZXBzeU1vZGUPR2V0U2V0dGluZ1ZhbHVlBXNwYXduBWRlbGF5CE9uQXR0YWNrC0Nvb2xkb3duRW5kB09uUmVhZHkGT25NaXNzAVIFY2xhbXABRwFCBWFsdGVyC1dhcm5pbmdGbGFnC09HQ29sb3JGbGFnCURlbnlCdWlsZAR3YXJuF3F0ZSBzZXF1ZW5jZSBhY3RpdmVhdGVkFnF0ZSBzZXF1ZW5jZSBwbGF5aW5nIDIGVm9sdW1lElJvbGxPZmZNYXhEaXN0YW5jZQhRVEVCZWdhbgNEaWUGRGVicmlzB0FkZEl0ZW0FcGNhbGwFY2xlYXIccmJ4YXNzZXRpZDovLzEzMTc4MDkzNDk4NDkxMhxyYnhhc3NldGlkOi8vMTM0MTg2Mjk2Mzc5MDkwHHJieGFzc2V0aWQ6Ly8xMjYyNDg1MTM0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

-- decompilation:
local t1 = {}
local t2 = {
	Wakeup = "rbxassetid://113873566864554",
	Die = "rbxassetid://137475575935770",
	Grab = "rbxassetid://98120428400622",
	LetGo = "rbxassetid://96839901431013",
	Idle = "rbxassetid://122738761145246",
	SpawnIn = "rbxassetid://94562840665276",
	GrabIdle = "rbxassetid://119929553277691"
}
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

game:GetService("Debris")
require(ReplicatedStorage.Modules.PredictProjectile)

local Util = require(ReplicatedStorage.Modules.Util)
local Maid = require(ReplicatedStorage.Modules.Misc.Maid)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local t3 = {}

local function getActiveObject(s1: string) -- line: 29
	-- upvalues: t3 (copy)
	return t3[s1]
end
local function stopAnimation(p1) -- line: 33
	if p1 and p1.IsPlaying then
		p1:Stop()
	end
end
local function setBloomingVFX(p2, b1: boolean) -- line: 39
	for _, descendant in p2:GetDescendants() do
		if descendant:GetAttribute("BloomingVFX") == true then
			if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") then
				descendant.Enabled = b1
			elseif descendant:IsA("PointLight") or descendant:IsA("SpotLight") or descendant:IsA("SurfaceLight") then
				descendant.Enabled = b1
			end
		end
	end
end
local function clearWitherTimer(p3) -- line: 53
	if p3.WitherTimerConnection then
		p3.WitherTimerConnection:Disconnect()
		p3.WitherTimerConnection = nil
	end

	if p3.WitherTimerGui then
		p3.WitherTimerGui:Destroy()
		p3.WitherTimerGui = nil
	end
end
local function cooldown(p4) -- line: 65
	p4.Animations.CooldownLoop.Looped = true
	p4.Animations.CooldownLoop:Play(0.5, 0.9)
end
local function getSleepingDuration(p5, n1: number?) -- line: 70
	if typeof(n1) == "number" then
		return n1
	end

	local v30 = p5.Meta and p5.Meta.SleepingTime

	if typeof(v30) == "number" then
		return v30
	end

	if typeof(v30) == "table" then
		return v30[1] or (v30[2] or (v30[3] or 0))
	end

	return 0
end
local function getTimerDisplay(p6) -- line: 85
	local Time = p6:FindFirstChild("Time")

	if not Time then
		return nil
	end

	local Display = Time:FindFirstChild("Display")

	if Display and Display:IsA("TextLabel") then
		return Display
	end

	return nil
end
local function startWitherTimer(p7, n2: number?) -- line: 99
	-- upvalues: Util (copy), RunService (copy)
	local Model = p7.Model

	if not Model or (not Model.PrimaryPart or not p7.TimeGuiTemplate) then
		return
	end

	if p7.WitherTimerConnection then
		p7.WitherTimerConnection:Disconnect()
		p7.WitherTimerConnection = nil
	end

	if p7.WitherTimerGui then
		p7.WitherTimerGui:Destroy()
		p7.WitherTimerGui = nil
	end

	if typeof(n2) == "number" then
	else
		local v37 = p7.Meta and p7.Meta.SleepingTime

		n2 = if typeof(v37) ~= "number" then typeof(v37) ~= "table" and 0 or (v37[1] or (v37[2] or (v37[3] or 0))) else v37
	end

	local v38 = n2

	if v38 <= 0 then
		return
	end

	local clone = p7.TimeGuiTemplate:Clone()

	clone.Parent = Model.PrimaryPart

	if clone:IsA("BillboardGui") then
		clone.Adornee = Model.PrimaryPart
		clone.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
	end

	local Time = clone:FindFirstChild("Time")
	local v41

	if not Time then
		v41 = nil
	else
		local Display = Time:FindFirstChild("Display")

		v41 = if not Display or not Display:IsA("TextLabel") then nil else Display
	end

	local v43 = v41

	if v43 then
		v43.Text = `{ Util:RoundNumber(v38, 1) }s`
	end

	p7.WitherTimerGui = clone

	local elapsed = os.clock()

	p7.WitherTimerConnection = RunService.Heartbeat:Connect(function() -- line: 127
		-- upvalues: clone (copy), p7 (copy), v38 (copy), elapsed (copy), v43 (copy), Util (copy)
		if not clone or not clone.Parent then
			local v124 = p7

			if v124.WitherTimerConnection then
				v124.WitherTimerConnection:Disconnect()
				v124.WitherTimerConnection = nil
			end

			if v124.WitherTimerGui then
				v124.WitherTimerGui:Destroy()
				v124.WitherTimerGui = nil
			end

			return
		end

		local v125 = math.max(v38 - (os.clock() - elapsed), 0)

		if v43 then
			v43.Text = `{ Util:RoundNumber(v125, 1) }s`
		end

		if v125 <= 0 then
			local v126 = p7

			if v126.WitherTimerConnection then
				v126.WitherTimerConnection:Disconnect()
				v126.WitherTimerConnection = nil
			end

			if v126.WitherTimerGui then
				v126.WitherTimerGui:Destroy()
				v126.WitherTimerGui = nil
			end
		end
	end)
end
local function addOwnerHighlight(t4: {[any]: any}, p8, _) -- line: 144
	-- upvalues: Players (copy)
	if t4.Owner ~= Players.LocalPlayer then
		return
	end

	local Highlight = Instance.new("Highlight")

	Highlight.Name = "AzureTrapOwnerHighlight"
	Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	Highlight.FillColor = Color3.fromRGB(58, 32, 80)
	Highlight.OutlineColor = Color3.fromRGB(187, 98, 255)
	Highlight.FillTransparency = 0.45
	Highlight.OutlineTransparency = 0
	Highlight.Parent = p8

	return Highlight
end

function t1.Create(t5: {[any]: any}) -- line: 161
	-- upvalues: Maid (copy), setBloomingVFX (copy), addOwnerHighlight (copy), t2 (copy), Players (copy), Util (copy), RunService (copy), TweenService (copy), t3 (copy)
	local t6 = {}
	local clone = t5.Model:Clone()
	local v52 = Maid.new()

	clone.PrimaryPart.Anchored = true
	clone:ScaleTo(0.01)
	clone:PivotTo(t5.CFrame)
	clone.Parent = workspace.Map.Ingame
	setBloomingVFX(clone, true)
	t6.LocalHighlight = addOwnerHighlight(t5, clone)

	local t7 = {}
	local Bone = clone.RootPart.Bone

	for _ = 1, 8 do
		Bone = Bone:FindFirstChildOfClass("Bone")
		table.insert(t7, Bone)
	end

	clone:GetPivot()

	local t8 = {}
	local Animator = clone.AnimationController.Animator
	local t9 = {}

	for k, v in pairs(t2) do
		t9[k] = v
	end

	for k, v in pairs(t5.Animations or {}) do
		t9[k] = v
	end

	for k, v in pairs(t9) do
		local Animation = Instance.new("Animation")

		Animation.AnimationId = v
		Animation.Name = k
		Animation.Parent = Animator
		t8[k] = Animator:LoadAnimation(Animation)
		v52:Add(t8[k])
	end

	if t8.WitherLoop then
		t8.WitherLoop.Looped = true
	end

	t6.Maid = v52
	t6.Model = clone
	t6.IsLocal = Players.LocalPlayer == t5.Owner
	t6.Target = nil
	t6.IsAwake = false
	t6.Animations = t8
	t6.Meta = t5.Meta
	t6.TimeGuiTemplate = t5.TimeGui
	t6.WarningSound = t5.DefuseSound or t5.Meta.Sounds and t5.Meta.Sounds.DefuseSound
	t6.Animations.SpawnIn:Play()
	t6.Animations.Idle:Play()

	local v66 = Util:BezierBoneTracking(clone.PrimaryPart, t7, clone.PrimaryPart.CFrame.Position + Vector3.new(0, 4, 0), clone.PrimaryPart.CFrame.Position, clone.PrimaryPart.CFrame.Position, 0, 1)
	local elapsed = os.clock()
	local connection = RunService.RenderStepped:Connect(function() -- line: 218
		-- upvalues: t6 (copy), clone (copy), v66 (copy), elapsed (copy), TweenService (copy)
		if t6.Target then
			local TargetPosition = t6.Target.Position
			local vector3 = Vector3.new(TargetPosition.X, clone.PrimaryPart.Position.Y, TargetPosition.Z)
			local v129 = CFrame.new(clone.PrimaryPart.Position, vector3) * CFrame.Angles(0, 3.141592653589793, 0)

			clone:PivotTo(v129)
			v66.EndPoint = t6.Target.Position
			v66.StartPoint = clone.PrimaryPart.CFrame.Position + Vector3.new(0, 4, 0)

			local v130 = t6.Target.Position - clone.PrimaryPart.Position

			v66.ControlPoint = clone.PrimaryPart.Position + v130 * 0.2 + Vector3.new(0, 8, 0)
			v66.Alpha = 1
		else
			v66.Alpha = 0
		end

		local v131 = os.clock() - elapsed

		if v131 <= 1.4 then
			local Value = TweenService:GetValue(math.min(v131 / 1.3, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

			clone:ScaleTo(Value * 3.12)
		end
	end)

	v52:Add(v66)
	v52:Add(connection)
	t3[t5.UUID] = t6
end
function t1.Wither(s2: string) -- line: 248
	-- upvalues: t3 (copy)
	local v70 = t3[s2]

	if not v70 then
		return
	end

	if v70.IsWithered then
		return
	end

	v70.IsWithered = true
	v70.Target = nil
	v70.TrackingCharacterActive = nil

	local Idle = v70.Animations.Idle

	if Idle and Idle.IsPlaying then
		Idle:Stop()
	end

	local Wakeup = v70.Animations.Wakeup

	if Wakeup and Wakeup.IsPlaying then
		Wakeup:Stop()
	end

	local Grab = v70.Animations.Grab

	if Grab and Grab.IsPlaying then
		Grab:Stop()
	end

	local GrabIdle = v70.Animations.GrabIdle

	if GrabIdle and GrabIdle.IsPlaying then
		GrabIdle:Stop()
	end

	local LetGo = v70.Animations.LetGo

	if LetGo and LetGo.IsPlaying then
		LetGo:Stop()
	end

	local WitherWakeup = v70.Animations.WitherWakeup

	if WitherWakeup and WitherWakeup.IsPlaying then
		WitherWakeup:Stop()
	end

	local WitherStartup = v70.Animations.WitherStartup
	local WitherLoop = v70.Animations.WitherLoop

	if WitherStartup then
		WitherStartup:Play()

		if WitherLoop then
			local elapsed = os.clock()

			v70.WitherToken = elapsed

			local u80 = nil

			u80 = WitherStartup.Stopped:Connect(function() -- line: 272
				-- upvalues: u80 (ref), t3 (copy), s2 (copy), v70 (copy), elapsed (copy), WitherLoop (copy)
				if u80 then
					u80:Disconnect()
					u80 = nil
				end

				if t3[s2] == v70 and v70.WitherToken == elapsed then
					WitherLoop:Play()
				end
			end)
			v70.Maid:Add(u80)

			return
		end
	elseif WitherLoop then
		WitherLoop:Play()
	end
end
function t1.SetPowerLevel(s3: string, n3: number, n4: number?) -- line: 288
	-- upvalues: t3 (copy), setBloomingVFX (copy), t1 (copy), startWitherTimer (copy)
	local v84 = t3[s3]

	if not v84 then
		return
	end

	setBloomingVFX(v84.Model, n3 == 3)

	if n3 == 1 then
		t1.Wither(s3)
		startWitherTimer(v84, n4)

		return
	end

	if v84.WitherTimerConnection then
		v84.WitherTimerConnection:Disconnect()
		v84.WitherTimerConnection = nil
	end

	if v84.WitherTimerGui then
		v84.WitherTimerGui:Destroy()
		v84.WitherTimerGui = nil
	end

	if not v84.IsWithered then
		return
	end

	v84.IsWithered = false
	v84.WitherToken = nil

	local WitherStartup = v84.Animations.WitherStartup

	if WitherStartup and WitherStartup.IsPlaying then
		WitherStartup:Stop()
	end

	local WitherLoop = v84.Animations.WitherLoop

	if WitherLoop and WitherLoop.IsPlaying then
		WitherLoop:Stop()
	end

	local Idle = v84.Animations.Idle

	if Idle and Idle.IsPlaying then
		Idle:Stop()
	end

	local GrabIdle = v84.Animations.GrabIdle

	if GrabIdle and GrabIdle.IsPlaying then
		GrabIdle:Stop()
	end

	if v84.Animations.WitherWakeup then
		v84.Animations.WitherWakeup:Play()
	else
		v84.Animations.Wakeup:Play()
	end

	v84.Animations.Idle:Play()
end
function t1.OnCharacterHit(s4: string, p10) -- line: 322
	-- upvalues: t3 (copy)
	local v91 = t3[s4]

	if not v91 then
		return
	end

	v91.TrackingCharacterActive = nil
	v91.IsWithered = false
	v91.WitherToken = nil

	if v91.WitherTimerConnection then
		v91.WitherTimerConnection:Disconnect()
		v91.WitherTimerConnection = nil
	end

	if v91.WitherTimerGui then
		v91.WitherTimerGui:Destroy()
		v91.WitherTimerGui = nil
	end

	local WitherStartup = v91.Animations.WitherStartup

	if WitherStartup and WitherStartup.IsPlaying then
		WitherStartup:Stop()
	end

	local WitherLoop = v91.Animations.WitherLoop

	if WitherLoop and WitherLoop.IsPlaying then
		WitherLoop:Stop()
	end

	v91.Animations.Idle:Stop()
	v91.Animations.GrabIdle:Play(0.05, 0.65, nil)
	v91.Target = p10:FindFirstChild("Head") or p10.PrimaryPart
end
function t1.OnReleased(s5: string, _) -- line: 337
	-- upvalues: t3 (copy)
	local v96 = t3[s5]

	if not v96 then
		return
	end

	if not v96.IsWithered then
		v96.Animations.Idle:Play()
	end

	v96.Animations.LetGo:Play()
	v96.Animations.GrabIdle:Stop(nil, 0.8, nil)
	v96.Animations.CooldownLoop.Looped = true
	v96.Animations.CooldownLoop:Play(0.5, 0.9)
	v96.Target = nil
end
function t1.OnAttack(s6: string, p12, t10: {[any]: any}, n5: number) -- line: 351
	-- upvalues: t3 (copy), Util (copy)
	local v101 = t3[s6]

	if not v101 then
		return
	end

	local Highlight = t10.Highlight

	Highlight.LineThickness = Highlight.LineThickness * 2
	game.TweenService:Create(t10.Highlight, TweenInfo.new(n5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		LineThickness = 0.001
	}):Play()

	if not Util:GetSettingValue("EpilepsyMode") then
		task.spawn(function() -- line: 360
			-- upvalues: t10 (copy)
			while t10.Part and t10.Part.Parent do
				t10.Highlight.Color3 = if t10.Highlight.Color3 ~= Color3.new(0.4, 0.025, 1) then Color3.new(0.4, 0.025, 1) else Color3.new(1, 0, 0.564706)
				task.wait(0.035)
			end
		end)
	end

	delay(n5 - 0.6, function() -- line: 368
		-- upvalues: v101 (copy)
		if v101.Model then
			if v101.IsWithered then
				v101.IsWithered = false
				v101.WitherToken = nil

				local v133 = v101

				if v133.WitherTimerConnection then
					v133.WitherTimerConnection:Disconnect()
					v133.WitherTimerConnection = nil
				end

				if v133.WitherTimerGui then
					v133.WitherTimerGui:Destroy()
					v133.WitherTimerGui = nil
				end

				local WitherStartup = v101.Animations.WitherStartup

				if WitherStartup and WitherStartup.IsPlaying then
					WitherStartup:Stop()
				end

				local WitherLoop = v101.Animations.WitherLoop

				if WitherLoop and WitherLoop.IsPlaying then
					WitherLoop:Stop()
				end

				if v101.Animations.WitherWakeup then
					v101.Animations.WitherWakeup:Play()
				else
					v101.Animations.Wakeup:Play()
				end
			else
				v101.Animations.Wakeup:Play()
			end

			task.wait(0.33)

			if not v101.Model then
				return
			end

			v101.Animations.Grab:Play(nil, 0.9, nil)
		end
	end)
	v101.TrackingCharacterActive = true
	spawn(function() -- line: 396
		-- upvalues: p12 (copy), v101 (copy)
		local PrimaryPart = p12.PrimaryPart

		while v101.TrackingCharacterActive and PrimaryPart.Parent do
			local PrimaryPartPosition = PrimaryPart.Position
			local vector3 = Vector3.new(PrimaryPartPosition.X, v101.Model.PrimaryPart.Position.Y, PrimaryPartPosition.Z)
			local v139 = CFrame.new(v101.Model.PrimaryPart.Position, vector3) * CFrame.Angles(0, 3.141592653589793, 0)

			game.TweenService:Create(v101.Model.PrimaryPart, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				CFrame = v139
			}):Play()
			task.wait()
		end
	end)
end
function t1.OnReady(s7: string, _: {[any]: any}, _: number) -- line: 409
	-- upvalues: t3 (copy)
	local v106 = t3[s7]

	if not v106 then
		return
	end

	v106.Animations.CooldownEnd:Play()
	v106.Animations.CooldownLoop:Stop()
end
function t1.OnMiss(s8: string, _: {[any]: any}, _: number) -- line: 417
	-- upvalues: t3 (copy)
	local v110 = t3[s8]

	if not v110 then
		return
	end

	v110.TrackingCharacterActive = nil
	v110.Animations.CooldownLoop.Looped = true
	v110.Animations.CooldownLoop:Play(0.5, 0.9)
end
function t1.DenyBuild(s9: string) -- line: 425
	-- upvalues: t3 (copy), TweenService (copy)
	local v112 = t3[s9]

	if not v112 then
		return
	end

	if v112.LocalHighlight and not v112.WarningFlag then
		v112.WarningFlag = true
		v112.OGColorFlag = v112.OGColorFlag or v112.LocalHighlight.FillColor

		local function alter(color3: Color3) -- line: 433
			return Color3.new(math.clamp(color3.R * 1.9, 0, 1), math.clamp(color3.G * 1.9, 0, 1), (math.clamp(color3.B * 1.9, 0, 1)))
		end

		local OGColorFlag = v112.OGColorFlag
		local color3 = Color3.new(math.clamp(OGColorFlag.R * 1.9, 0, 1), math.clamp(OGColorFlag.G * 1.9, 0, 1), (math.clamp(OGColorFlag.B * 1.9, 0, 1)))

		task.spawn(function() -- line: 438
			-- upvalues: v112 (copy), color3 (copy), TweenService (copy), OGColorFlag (copy)
			v112.LocalHighlight.FillColor = color3
			TweenService:Create(v112.LocalHighlight, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				FillColor = OGColorFlag
			}):Play()
			task.wait(0.6)

			if not v112.LocalHighlight then
				return
			end

			v112.WarningFlag = nil
		end)
	end
end
function t1.QTEBegan(s10: string, _) -- line: 449
	-- upvalues: t3 (copy), Sounds (copy), TweenService (copy)
	local v118 = t3[s10]

	if not v118 then
		return
	end

	warn("qte sequence activeated")

	if v118.IsLocal then
		warn("qte sequence playing 2")

		if v118.WarningSound then
			Sounds:Play(v118.WarningSound, {
				Volume = 1.1,
				RollOffMaxDistance = 10000,
				Position = v118.Model:GetPivot().Position
			})
		end

		if v118.LocalHighlight and not v118.WarningFlag then
			v118.WarningFlag = true
			v118.OGColorFlag = v118.OGColorFlag or v118.LocalHighlight.FillColor

			local function alter(color3: Color3) -- line: 463
				return Color3.new(math.clamp(color3.R * 1.9, 0, 1), math.clamp(color3.G * 1.9, 0, 1), (math.clamp(color3.B * 1.9, 0, 1)))
			end

			local OGColorFlag = v118.OGColorFlag
			local color3 = Color3.new(math.clamp(OGColorFlag.R * 1.9, 0, 1), math.clamp(OGColorFlag.G * 1.9, 0, 1), (math.clamp(OGColorFlag.B * 1.9, 0, 1)))

			task.spawn(function() -- line: 468
				-- upvalues: v118 (copy), color3 (copy), TweenService (copy), OGColorFlag (copy)
				for _ = 1, 2 do
					v118.LocalHighlight.FillColor = color3
					TweenService:Create(v118.LocalHighlight, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						FillColor = OGColorFlag
					}):Play()
					task.wait(0.6)

					if not v118.LocalHighlight then
						return
					end
				end

				v118.WarningFlag = nil
			end)
		end
	end
end
function t1.Destroy(s11: string) -- line: 482
	-- upvalues: t3 (copy), RunService (copy), TweenService (copy)
	local v123 = t3[s11]

	if not v123 then
		return
	end

	if v123.WitherTimerConnection then
		v123.WitherTimerConnection:Disconnect()
		v123.WitherTimerConnection = nil
	end

	if v123.WitherTimerGui then
		v123.WitherTimerGui:Destroy()
		v123.WitherTimerGui = nil
	end

	pcall(function() -- line: 487
		-- upvalues: v123 (copy), RunService (copy), TweenService (copy)
		v123.Animations.Die:Play()

		local elapsed = os.clock()
		local Model = v123.Model
		local u145 = nil

		u145 = RunService.RenderStepped:Connect(function() -- line: 492
			-- upvalues: elapsed (copy), u145 (ref), TweenService (copy), Model (copy)
			local v146 = os.clock() - elapsed

			if v146 >= 0.8 then
				if u145 then
					u145:Disconnect()
					u145 = nil
				end

				return
			end

			local Value = TweenService:GetValue(math.min(v146 / 0.7, 1), Enum.EasingStyle.Quart, Enum.EasingDirection.In)

			Model:ScaleTo((math.max((1 - Value) * 3.12, 0.01)))
		end)
		game.Debris:AddItem(Model, 0.9)
	end)

	if v123.Maid then
		v123.Maid:Destroy()
	end

	table.clear(v123)
	t3[s11] = nil
end

return t1

]==========])
module("ReplicatedStorage/Systems/Character/Game/AzureCameraOffsets", "return {}")
local function apply()
local RunService = game:GetService("RunService")
assert(not RunService:IsRunning(), "Stop Play before applying the Azure fixes.")
local ServerStorage = game:GetService("ServerStorage")
local function find(path)
    local value = game
    for segment in path:gmatch("[^/]+") do value = value and value:FindFirstChild(segment) end
    return value
end
local edits = {
{path=[==========[ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen]==========],old=[==========[if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then Bypass = Instance.new("SoundGroup"); Bypass.Name = "Bypass"; Bypass.Parent = SoundService end
assert(Bypass:IsA("SoundGroup"), "SoundService.Bypass must be a SoundGroup")
local DataHandler = require(ReplicatedStorage.Modules.DataHandler)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Network = require(ReplicatedStorage.Modules.Network)
local screen = ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen
local Choice = require(screen.DeathChoice)
local player = Players.LocalPlayer
local Flow = {}
local watched
local deathConnection
local generation = 0
local black
local choice
local music
local vignette
local muted = {}
local ambientMuted = {}
local activeCharacter
local firstStarted = false
local handled = setmetatable({}, {__mode = "k"})
local pendingFirst = setmetatable({}, {__mode = "k"})

local function enabled()
    local settings = DataHandler:ReadPath("Settings")
    local value = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    return not (value and value:IsA("BoolValue") and value.Value == false)
end

local function removeBlack()
    if black then black:Destroy(); black = nil end
    if music then music:Destroy(); music = nil end
    if vignette then vignette:Destroy(); vignette = nil end
    for _, effect in muted do effect:Destroy() end
    table.clear(muted)
    for sound, volume in ambientMuted do if sound.Parent and sound.Volume == 0 then sound.Volume = volume end end
    table.clear(ambientMuted)
end

function Flow:Stop()
    generation += 1
    if choice then choice:Stop(); choice = nil end
    removeBlack()
    Choice.ReleaseHud()
    activeCharacter = nil
    firstStarted = false
end

local function openEyes()
    if not black then return end
    local gui = black
    black = nil
    local frame = gui:FindFirstChild("Frame")
    if frame then frame.Visible = false end
    for _, edge in {0, 1} do
        local eyelid = Instance.new("Frame")
        eyelid.BackgroundColor3 = Color3.new(0, 0, 0)
        eyelid.AnchorPoint = Vector2.new(.5, edge)
        eyelid.Position = UDim2.fromScale(.5, edge)
        eyelid.Size = UDim2.fromScale(1, .5)
        eyelid.Parent = gui
        TweenService:Create(eyelid, TweenInfo.new(.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 0)}):Play()
    end
    game:GetService("Debris"):AddItem(gui, .35)
end

function Flow:Finish()
    if not activeCharacter then self:Stop(); return end
    openEyes()
    local character = player.Character
    local ghost = character and character:HasTag("Ghost")
    if music then
        music:SetAttribute("DeloadOnDeath", false)
        if not ghost then
            music.TimePosition = 4.84
            music.SoundGroup = SoundService:FindFirstChild("Soundtrack")
        end
        music = nil
    end
    self:Stop()
    local settings = DataHandler:ReadPath("Settings")
    local epilepsy = settings and settings:FindFirstChild("EpilepsyMode", true)
    if not (epilepsy and epilepsy.Value == true) then
        local flash = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
        flash.TintColor = Color3.new(1, 1, 1)
        flash.Brightness = .5
        flash.Contrast = .1
        flash.Saturation = 0
        game:GetService("Debris"):AddItem(flash, 2)
        TweenService:Create(flash, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Brightness = 0, Contrast = 0}):Play()
        Sounds:Play("rbxassetid://87154692307900", {Volume = 1, Looped = false, Parent = player})
    end
end

function Flow:First(character)
    if firstStarted or activeCharacter ~= character or not enabled() then return end
    firstStarted = true
    local token = generation
    task.spawn(function()
        while generation == token and activeCharacter == character and not black do task.wait() end
        if generation ~= token or activeCharacter ~= character or player:GetAttribute("DeathChoice") ~= true then return end
        local ok, result = pcall(Choice.Start, character, music)
        if not ok then
            warn("[Death screen] Choice scene failed: " .. tostring(result))
            Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby")
            Flow:Stop()
            return
        end
        choice = result
        task.wait(choice.Quick and 0 or Choice.Config.ScreenTime)
        if generation ~= token or not choice then return end
        openEyes()
        choice:ShowScene()
    end)
end

function Flow:OnDeath(character)
    if handled[character] or character:HasTag("Ghost") then return end
    if character ~= watched and character ~= player.Character then return end
    handled[character] = true
    self:Stop()
    if not enabled() then return end
    activeCharacter = character
    if character.Parent and character.Parent.Name == "Survivors" then Choice.FreezeHud() end
    local token = generation
    task.spawn(function()
        task.wait(.25)
        if token ~= generation or activeCharacter ~= character then return end
        black = screen.Resources.DeathUI:Clone()
        black.ResetOnSpawn = false
        black.Enabled = true
        black.Parent = player.PlayerGui
        local image = black.Frame:FindFirstChild("DeathImage")
        local customImage = player:GetAttribute("DeathImage")
        if image and type(customImage) == "string" then image.Image = customImage; image.Visible = true end
        vignette = screen.Resources.DeathVignette:Clone()
        vignette.ResetOnSpawn = false
        vignette.Parent = player.PlayerGui
        local map = workspace:FindFirstChild("Map")
        local ingame = map and map:FindFirstChild("Ingame")
        if ingame then
            for _, sound in ingame:GetDescendants() do
                if sound:IsA("Sound") and not sound.SoundGroup and sound.Volume > 0 then ambientMuted[sound] = sound.Volume; sound.Volume = 0 end
            end
        end
        local sound = Sounds:PlayTheme("deathLobby", {Volume = .7, Priority = 1.2, Looped = true, SoundGroup = Bypass})
        if sound then
            music = sound
            sound:SetAttribute("DeloadOnDeath", true)
            sound:SetAttribute("FBDeathTheme", true)
        end
        for _, descendant in SoundService:GetDescendants() do
            if descendant:IsA("SoundGroup") and descendant.Name ~= "Bypass" then
                local effect = screen.Resources.SoundGroupMuter:Clone()
                effect.Parent = descendant
                table.insert(muted, effect)
            end
        end
        if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) else Choice.ReleaseHud() end
    end)
    if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) end
end

function Flow:Watch(character)
    if character == watched then return end
    if deathConnection then deathConnection:Disconnect(); deathConnection = nil end
    watched = character
    if activeCharacter and character ~= activeCharacter then
        local role = character and character.Parent and character.Parent.Name
        if character and firstStarted and (player:GetAttribute("DeathChoice") == true or choice) and role ~= "Survivors" and role ~= "Killers" and not character:HasTag("Ghost") then
        else
            self:Finish()
        end
    end
    if not character then return end
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        if not humanoid or character ~= watched then return end
        deathConnection = humanoid.Died:Connect(function() Flow:OnDeath(character) end)
        if humanoid.Health <= 0 then Flow:OnDeath(character) end
    end)
end

function Flow.Start()
    if Flow.started then return end
    Flow.started = true
    Network:SetConnection("FBFirstDeath", "REMOTE_EVENT", function(character)
        if typeof(character) ~= "Instance" or not character:IsA("Model") then return end
        pendingFirst[character] = true
        Flow:OnDeath(character)
        if activeCharacter == character then Flow:First(character) end
    end)
    Network:SetConnection("FBDeathChoiceResult", "REMOTE_EVENT", function() Flow:Finish() end)
    player:GetAttributeChangedSignal("DeathChoice"):Connect(function()
        if player:GetAttribute("DeathChoice") == true and activeCharacter then Flow:First(activeCharacter) end
    end)
    player.CharacterAdded:Connect(function(character) Flow:Watch(character) end)
    local settings = DataHandler:ReadPath("Settings")
    local toggle = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    if toggle and toggle:IsA("BoolValue") then
        toggle.Changed:Connect(function()
            if toggle.Value == false then
                if player:GetAttribute("DeathChoice") == true then Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby") end
                Flow:Stop()
            end
        end)
    end
    Flow:Watch(player.Character)
end

return Flow
]==========],new=[==========[if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then Bypass = Instance.new("SoundGroup"); Bypass.Name = "Bypass"; Bypass.Parent = SoundService end
assert(Bypass:IsA("SoundGroup"), "SoundService.Bypass must be a SoundGroup")
local DataHandler = require(ReplicatedStorage.Modules.DataHandler)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Network = require(ReplicatedStorage.Modules.Network)
local screen = ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen
local Choice = require(screen.DeathChoice)
local player = Players.LocalPlayer
local Flow = {}
local watched
local deathConnection
local generation = 0
local black
local choice
local music
local vignette
local muted = {}
local ambientMuted = {}
local activeCharacter
local firstStarted = false
local handled = setmetatable({}, {__mode = "k"})
local pendingFirst = setmetatable({}, {__mode = "k"})

local function enabled()
    local settings = DataHandler:ReadPath("Settings")
    local value = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    return not (value and value:IsA("BoolValue") and value.Value == false)
end

local function removeBlack()
    if black then black:Destroy(); black = nil end
    if music then music:Destroy(); music = nil end
    if vignette then vignette:Destroy(); vignette = nil end
    for _, effect in muted do effect:Destroy() end
    table.clear(muted)
    for sound, volume in ambientMuted do if sound.Parent and sound.Volume == 0 then sound.Volume = volume end end
    table.clear(ambientMuted)
end

function Flow:Stop()
    generation += 1
    if choice then choice:Stop(); choice = nil end
    removeBlack()
    Choice.ReleaseHud()
    activeCharacter = nil
    firstStarted = false
end

local function openEyes()
    if not black then return end
    local gui = black
    black = nil
    local frame = gui:FindFirstChild("Frame")
    if frame then frame.Visible = false end
    for _, edge in {0, 1} do
        local eyelid = Instance.new("Frame")
        eyelid.BackgroundColor3 = Color3.new(0, 0, 0)
        eyelid.AnchorPoint = Vector2.new(.5, edge)
        eyelid.Position = UDim2.fromScale(.5, edge)
        eyelid.Size = UDim2.fromScale(1, .5)
        eyelid.Parent = gui
        TweenService:Create(eyelid, TweenInfo.new(.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 0)}):Play()
    end
    game:GetService("Debris"):AddItem(gui, .35)
end

function Flow:Finish()
    if not activeCharacter then self:Stop(); return end
    openEyes()
    local character = player.Character
    local ghost = character and character:HasTag("Ghost")
    if music then
        music:SetAttribute("DeloadOnDeath", false)
        if not ghost then
            music.TimePosition = 4.84
            music.SoundGroup = SoundService:FindFirstChild("Soundtrack")
        end
        music = nil
    end
    self:Stop()
    local settings = DataHandler:ReadPath("Settings")
    local epilepsy = settings and settings:FindFirstChild("EpilepsyMode", true)
    if not (epilepsy and epilepsy.Value == true) then
        local flash = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
        flash.TintColor = Color3.new(1, 1, 1)
        flash.Brightness = .5
        flash.Contrast = .1
        flash.Saturation = 0
        game:GetService("Debris"):AddItem(flash, 2)
        TweenService:Create(flash, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Brightness = 0, Contrast = 0}):Play()
        Sounds:Play("rbxassetid://87154692307900", {Volume = 1, Looped = false, Parent = player})
    end
end

function Flow:First(character)
    if firstStarted or activeCharacter ~= character or not enabled() then return end
    firstStarted = true
    local token = generation
    task.spawn(function()
        while generation == token and activeCharacter == character and not black do task.wait() end
        if generation ~= token or activeCharacter ~= character or player:GetAttribute("DeathChoice") ~= true then return end
        local ok, result = pcall(Choice.Start, character, music)
        if not ok then
            warn("[Death screen] Choice scene failed: " .. tostring(result))
            Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby")
            Flow:Stop()
            return
        end
        choice = result
        task.wait(choice.Quick and 0 or Choice.Config.ScreenTime)
        if generation ~= token or not choice then return end
        openEyes()
        choice:ShowScene()
    end)
end

function Flow:OnDeath(character)
    if handled[character] or character:HasTag("Ghost") then return end
    if character ~= watched and character ~= player.Character then return end
    handled[character] = true
    self:Stop()
    if not enabled() then return end
    activeCharacter = character
    black = screen.Resources.DeathUI:Clone()
    black.ResetOnSpawn = false
    black.Enabled = true
    black.Parent = player.PlayerGui
    if character.Parent and character.Parent.Name == "Survivors" then Choice.FreezeHud() end
    local token = generation
    task.spawn(function()
        task.wait(.25)
        if token ~= generation or activeCharacter ~= character then return end
        local image = black.Frame:FindFirstChild("DeathImage")
        local customImage = player:GetAttribute("DeathImage")
        if image and type(customImage) == "string" then image.Image = customImage; image.Visible = true end
        vignette = screen.Resources.DeathVignette:Clone()
        vignette.ResetOnSpawn = false
        vignette.Parent = player.PlayerGui
        local map = workspace:FindFirstChild("Map")
        local ingame = map and map:FindFirstChild("Ingame")
        if ingame then
            for _, sound in ingame:GetDescendants() do
                if sound:IsA("Sound") and not sound.SoundGroup and sound.Volume > 0 then ambientMuted[sound] = sound.Volume; sound.Volume = 0 end
            end
        end
        local sound = Sounds:PlayTheme("deathLobby", {Volume = .7, Priority = 1.2, Looped = true, SoundGroup = Bypass})
        if sound then
            music = sound
            sound:SetAttribute("DeloadOnDeath", true)
            sound:SetAttribute("FBDeathTheme", true)
        end
        for _, descendant in SoundService:GetDescendants() do
            if descendant:IsA("SoundGroup") and descendant.Name ~= "Bypass" then
                local effect = screen.Resources.SoundGroupMuter:Clone()
                effect.Parent = descendant
                table.insert(muted, effect)
            end
        end
        if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) else Choice.ReleaseHud() end
    end)
    if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) end
end

function Flow:Watch(character)
    if character == watched then return end
    if deathConnection then deathConnection:Disconnect(); deathConnection = nil end
    watched = character
    if activeCharacter and character ~= activeCharacter then
        local role = character and character.Parent and character.Parent.Name
        if character and firstStarted and (player:GetAttribute("DeathChoice") == true or choice) and role ~= "Survivors" and role ~= "Killers" and not character:HasTag("Ghost") then
        else
            self:Finish()
        end
    end
    if not character then return end
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        if not humanoid or character ~= watched then return end
        deathConnection = humanoid.Died:Connect(function() Flow:OnDeath(character) end)
        if humanoid.Health <= 0 then Flow:OnDeath(character) end
    end)
end

function Flow.Start()
    if Flow.started then return end
    Flow.started = true
    Network:SetConnection("FBFirstDeath", "REMOTE_EVENT", function(character)
        if typeof(character) ~= "Instance" or not character:IsA("Model") then return end
        pendingFirst[character] = true
        Flow:OnDeath(character)
        if activeCharacter == character then Flow:First(character) end
    end)
    Network:SetConnection("FBDeathChoiceResult", "REMOTE_EVENT", function() Flow:Finish() end)
    player:GetAttributeChangedSignal("DeathChoice"):Connect(function()
        if player:GetAttribute("DeathChoice") == true and activeCharacter then Flow:First(activeCharacter) end
    end)
    player.CharacterAdded:Connect(function(character) Flow:Watch(character) end)
    local settings = DataHandler:ReadPath("Settings")
    local toggle = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    if toggle and toggle:IsA("BoolValue") then
        toggle.Changed:Connect(function()
            if toggle.Value == false then
                if player:GetAttribute("DeathChoice") == true then Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby") end
                Flow:Stop()
            end
        end)
    end
    Flow:Watch(player.Character)
end

return Flow
]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		p154.State.ControllingGolem = p155;]==========],new=[==========[		p154.State.ControllingGolem = p155;
        p154.Rig:SetAttribute("FBAzureGolemActive", true)
        p154.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p154.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p154.State.GolemShieldConnection then p154.State.GolemShieldConnection:Disconnect() end
        p154.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p154.Maid:Add(p154.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		Util:GiveInvincible(p171.Rig, "GolemSwitch_" .. tostring(os.clock()), p171.Config.Golem.InvulnOnSwitch);]==========],new=[==========[		Util:GiveInvincible(p171.Rig, "GolemSwitch_" .. tostring(os.clock()), p171.Config.Golem.InvulnOnSwitch);
        p171.Rig:SetAttribute("FBAzureTransitionToken", (p171.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p171.Rig:SetAttribute("FBAzureGolemTransition", true)
        p171.Rig:SetAttribute("FBAzureGolemActive", false)
        if p171.State.GolemShieldConnection then p171.State.GolemShieldConnection:Disconnect(); p171.State.GolemShieldConnection = nil end
        for _, effect in p171.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	local Highlight = t10.Highlight

	Highlight.LineThickness = Highlight.LineThickness * 2
	game.TweenService:Create(t10.Highlight, TweenInfo.new(n7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		LineThickness = 0.001
	}):Play()]==========],new=[==========[    t10 = t10 or {}
    local Highlight = t10.Highlight
    if Highlight and Highlight.Parent then
        Highlight.LineThickness *= 2
        game.TweenService:Create(Highlight, TweenInfo.new(n7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {LineThickness = 0.001}):Play()
    end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[while t10.Part and t10.Part.Parent do]==========],new=[==========[while t10.Part and t10.Part.Parent and t10.Highlight and t10.Highlight.Parent do]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	v53.Changed:Connect(function(property: string)]==========],new=[==========[	if v53 then
	v53.Changed:Connect(function(property: string)]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	v52:Add(v53)
]==========],new=[==========[	v52:Add(v53)
	end
]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[            if not u17 then]==========],new=[==========[            if not u17 or not u17.Parent or not u17.PrimaryPart or not u5.Root or not u5.Root.Parent then]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[if not u5 or (not u5.Owner or u5.IsHolding) then]==========],new=[==========[if not u5 or not u5.Root or not u5.Root.Parent or (not u5.Owner or u5.IsHolding) then]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[                            u5:GiveCharacterAtropa(u25, u6.AtropaOnHit or 1);]==========],new=[==========[                            local victimHumanoid = u25 and u25:FindFirstChildOfClass("Humanoid")
                            if not victimHumanoid or victimHumanoid.Health <= 0 or not u25.PrimaryPart then return end
                            u5:GiveCharacterAtropa(u25, u6.AtropaOnHit or 1);]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[while task.wait() and (u11 and (u11.Parent and Util:IsAlive(u25))) do]==========],new=[==========[while task.wait() and u11 and u11.Parent and u25.PrimaryPart and u5.Root and u5.Root.Parent and Util:IsAlive(u25) do]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[local Health = u25.Humanoid.Health;]==========],new=[==========[local Health = victimHumanoid.Health;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[u14 = u25.Humanoid.HealthChanged:Connect(function()]==========],new=[==========[u14 = victimHumanoid.HealthChanged:Connect(function()]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[if u25.Humanoid.Health <= Health - u6.DamageToRelease then]==========],new=[==========[if victimHumanoid.Health <= Health - u6.DamageToRelease then]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		p59.State.ControllingGolem = p60]==========],new=[==========[		p59.State.ControllingGolem = p60
        p59.Rig:SetAttribute("FBAzureGolemActive", true)
        p59.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p59.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p59.State.GolemShieldConnection then p59.State.GolemShieldConnection:Disconnect() end
        p59.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p59.Maid:Add(p59.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		Util:GiveInvincible(p62.Rig, "GolemSwitch", p62.Config.Golem.InvulnOnSwitch)]==========],new=[==========[		Util:GiveInvincible(p62.Rig, "GolemSwitch", p62.Config.Golem.InvulnOnSwitch)
        p62.Rig:SetAttribute("FBAzureTransitionToken", (p62.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p62.Rig:SetAttribute("FBAzureGolemTransition", true)
        p62.Rig:SetAttribute("FBAzureGolemActive", false)
        if p62.State.GolemShieldConnection then p62.State.GolemShieldConnection:Disconnect(); p62.State.GolemShieldConnection = nil end
        for _, effect in p62.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	local Highlight = t10.Highlight

	Highlight.LineThickness = Highlight.LineThickness * 2
	game.TweenService:Create(t10.Highlight, TweenInfo.new(n5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		LineThickness = 0.001
	}):Play()]==========],new=[==========[    t10 = t10 or {}
    local Highlight = t10.Highlight
    if Highlight and Highlight.Parent then
        Highlight.LineThickness *= 2
        game.TweenService:Create(Highlight, TweenInfo.new(n5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {LineThickness = 0.001}):Play()
    end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[while t10.Part and t10.Part.Parent do]==========],new=[==========[while t10.Part and t10.Part.Parent and t10.Highlight and t10.Highlight.Parent do]==========]}
}
local CAMERA_SOURCE = [==========[if not game:GetService("RunService"):IsClient() then return {} end
local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local Offsets = {}
local connection
local humanoid
local active = false
local bound = false
local binding = "FBAzureCameraOffsets"
local function reset()
    if active and humanoid and humanoid.Parent then humanoid.CameraOffset = Vector3.zero end
    humanoid = nil
    active = false
end
function Offsets.Destroy()
    if bound then RunService:UnbindFromRenderStep(binding); bound = false end
    if connection then connection:Disconnect(); connection = nil end
    reset()
end
function Offsets.Start()
    Offsets.Destroy()
    connection = player.CharacterAdded:Connect(reset)
    bound = true
    RunService:BindToRenderStep(binding, Enum.RenderPriority.Camera.Value - 1, function()
        local character = player.Character
        local current = character and character.Parent and character:FindFirstChildOfClass("Humanoid")
        if current ~= humanoid then reset(); humanoid = current end
        if not humanoid then return end
        local folder = character:FindFirstChild("CameraOffsetMultipliers")
        local total = Vector3.zero
        local any = false
        local golemOffset = false
        for _, value in folder and folder:GetChildren() or {} do
            if value:IsA("Vector3Value") then
                total += value.Value
                any = true
                if value.Name == "Golem" then golemOffset = true end
            end
        end
        if character:GetAttribute("FBAzureGolemActive") and not golemOffset then
            total += Vector3.new(0, 4, 0)
            any = true
        end
        if any then active = true; humanoid.CameraOffset = total
        elseif active then active = false; humanoid.CameraOffset = Vector3.zero end
    end)
end
return Offsets
]==========]
local pending = {}
local originals = {}
for _, edit in edits do
    local object = find(edit.path)
    assert(object and object:IsA("ModuleScript"), "Missing " .. edit.path .. ". Nothing changed.")
    local source = pending[object] or object.Source
    originals[object] = originals[object] or object.Source
    local start, finish = source:find(edit.old, 1, true)
    if source:find(edit.new, 1, true) then
    elseif start then
        assert(not source:find(edit.old, finish + 1, true), "Ambiguous patch: " .. edit.path .. ". Nothing changed.")
        pending[object] = source:sub(1, start - 1) .. edit.new .. source:sub(finish + 1)
    else
        assert(source:find(edit.new, 1, true), "Unrecognized source: " .. edit.path .. ". Nothing changed.")
    end
end
local camera = find("ReplicatedStorage/Systems/Character/Game/AzureCameraOffsets")
assert(camera and camera:IsA("ModuleScript"), "Apply Prebalance Cleanup first. Nothing changed.")
originals[camera] = camera.Source
pending[camera] = CAMERA_SOURCE
local changed = false
for object, source in pending do if object.Source ~= source then changed = true; break end end
if not changed then print("Azure follow-up is already applied."); return end
local backup = Instance.new("Folder")
backup.Name = "AzureFollowupBackup_" .. tostring(os.time())
for object, source in originals do
    local entry = Instance.new("StringValue")
    entry.Name = object:GetFullName()
    entry.Value = source
    local target = Instance.new("ObjectValue")
    target.Name = "Target"
    target.Value = object
    target.Parent = entry
    entry.Parent = backup
end
backup.Parent = ServerStorage
local ok, err = pcall(function()
    for object, source in pending do object.Source = source end
end)
if not ok then
    for object, source in originals do pcall(function() object.Source = source end) end
    error("Rolled back Azure fixes: " .. tostring(err))
end
print("Azure follow-up applied. Original sources saved in ServerStorage/" .. backup.Name .. ". Start a fresh Play session.")

end
apply()
local first={};for path,object in targets do first[path]=object.Source end
apply();for path,object in targets do assert(object.Source==first[path],"Installer must be idempotent")end
local object=targets["ReplicatedStorage/Assets/Killers/Azure/Behavior"]
object.Source="incompatible"
local before=writes
local ok=pcall(apply);assert(not ok and writes==before,"Preflight must not write on incompatible source")
print("PASS installer: complete application, idempotence, incompatible-source preflight without writes")
