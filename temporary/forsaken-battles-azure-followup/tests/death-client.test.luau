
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
local Flow=(function()
if not game:GetService("RunService"):IsClient() then return {} end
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
        if not black then return end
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

end)()
Flow.Start();Flow.Start()
assert(soundService:FindFirstChild("Bypass"):IsA("SoundGroup"))
player.Character.Humanoid.Health=0;player.Character.Humanoid.Died:Fire();assert(pg:FindFirstChild("DeathUI"),"Black screen must exist before scheduler advances");advance(.3)
assert(pg:FindFirstChild("DeathUI")and pg.DeathUI.DisplayOrder==12 and starts==0)
player:LoadCharacterAsync();advance(.4);assert(not pg:FindFirstChild("DeathUI"))
player.Character.Parent=workspace.Players.Survivors
local dead=player.Character
dead.Humanoid.Health=0;dead.Humanoid.Died:Fire();assert(pg:FindFirstChild("DeathUI"),"Playable death must cover immediately");advance(.3)
assert(pg:FindFirstChild("DeathUI")and starts==0)
assert(soundService:FindFirstChild("deathLobby"):GetAttribute("DeloadOnDeath"))
player:SetAttribute("DeathChoice",true);callbacks.FBFirstDeath(dead)
advance(2.6);assert(starts==1)
player:LoadCharacterAsync();assert(stops==0 and pg:FindFirstChild("DeathUI"))
advance(1.1);assert(shows==1);advance(.4)
callbacks.FBDeathChoiceResult("Lobby");player:SetAttribute("DeathChoice",nil)
assert(stops==1 and not pg:FindFirstChild("DeathUI"))
player.Character.Parent=workspace.Players.Killers;player.Character.Humanoid.Health=0;player.Character.Humanoid.Died:Fire();assert(pg:FindFirstChild("DeathUI"),"Black screen must exist before scheduler advances");advance(.3)
assert(pg:FindFirstChild("DeathUI"));advance(5);assert(starts==1)
player:LoadCharacterAsync();advance(.4);assert(not pg:FindFirstChild("DeathUI"))
toggle.Value=false;toggle.Changed:Fire()
player.Character.Parent=workspace.Players.Survivors;player.Character.Humanoid.Health=0;player.Character.Humanoid.Died:Fire()
assert(not pg:FindFirstChild("DeathUI"))
player:LoadCharacterAsync();toggle.Value=true
player.Character.Parent=workspace.Players.Survivors;player.Character.Humanoid.Died:Fire()
advance(.3)
assert(pg:FindFirstChild("DeathUI"));toggle.Value=false;toggle.Changed:Fire();assert(not pg:FindFirstChild("DeathUI"))
print("PASS client death flow: black screen on each role death, first choice survives lobby respawn, one scene, later-death cleanup, disabled/live setting and audio retention")
