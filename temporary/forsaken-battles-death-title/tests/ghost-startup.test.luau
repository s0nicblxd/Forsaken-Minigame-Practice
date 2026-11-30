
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

local SoundService=soundService
local TweenService=tween
local ReplicatedStorage=game.ReplicatedStorage
local LocalPlayer=player
local Players=players
local Enum=Enum
Enum.HumanoidStateType={Dead="Dead"}
Enum.HorizontalAlignment={Right="Right"}
Enum.EasingStyle.Sine="Sine";Enum.EasingDirection.InOut="InOut"
Enum.Material={SmoothPlastic="SmoothPlastic",Sand="Sand"}
Enum.EasingStyle.Quint="Quint"
Enum.KeyCode={F={Name="F"},ButtonX={Name="ButtonX"}}
Enum.UserInputType={MouseButton1={Name="MouseButton1"},Touch={Name="Touch"}}
Color3.fromRGB=function()return {}end
UDim2.new=function(...)return {...}end
UDim2.fromOffset=function(...)return {...}end
Vector2.zero={}
local NumberRange={new=function(...)return {...}end}
local Config=(function()


return {
    Attribute = "DeathChoice",
    DeadlineAttribute = "DeathChoiceDeadline",
    Remote = "DeathChoice",
    AbilityRemote = "GhostAbility",
    SequenceSetting = "DeathScreenEnabled",
    EffectsSetting = "GhostEffects",
    GhostTag = "Ghost",
    StudioAnyTime = true,
    CutsceneDelay = 2.5,
    ScreenTime = 3.5,
    TitleDelay = 0.6,
    ButtonPause = 1,
    ButtonTime = 0.8,
    ButtonStagger = 0.25,
    ChoiceTime = 30,
    TimerShowAt = 10,
    PickText = "Very well.",
    TitleSwapTime = 0.4,
    PickHold = 0.8,
    FlashInTime = 0.6,
    FlashOutTime = 1,
    ServerSlack = 8,
    TitleText = "You\'ve been met with a terrible fate, haven\'t you?",
    TypeGap = 0.04,
    GlyphTime = 0.5,
    GlyphSpin = 35,
    GlyphRise = 0.6,
    CameraHeight = 14,
    CameraDistance = 12,
    CameraSpin = 0.12,
    PanTime = 3.5,
    HudFadeTime = 2.5,
    HudPieceShare = 0.5,
    HudReturnDelay = 1,
    HudFadeLimit = 600,
    VignetteTime = 1.2,
    ButtonSlide = 0.04,
    FadeTime = 0.6,
    HoverScale = 1.08,
    HoverSound = "hover",
    PickSound = "select",
    HoverTime = 0.12,
    MusicSpeed = 0.85,
    DeathMusicVolume = 1.2,
    MapFadeRadius = 150,
    MapFadeSpan = 4,
    MapPieceTime = 1.2,
    RiseHold = 2,
    FadeBackSpan = 2,
    SphereRadius = 140,
    DarkBrightness = -0.05,
    DarkContrast = 0.1,
    RippleGap = 6,
    RippleTime = 10,
    RippleStyle = Enum.EasingStyle.Quint,
    RippleRange = 35,
    RippleWidth = 1.5,
    RippleThinTo = 0.1,
    RippleOpacity = 0.4,
    RippleFadeFrom = 0,
    RippleLift = 0.15,
    GhostColor = Color3.fromRGB(215, 230, 255),
    GhostTransparency = 0.72,
    GhostMaterial = Enum.Material.SmoothPlastic,
    FloatHeight = 0.4,
    PulseAmount = 0.2,
    PulseSpeed = NumberRange.new(1.5, 3.5),
    RunSpeed = 20,
    AnimationFade = 0.2,
    GhostsFixGenerators = false,
    GhostFixing = "GhostFixing",
    GhostActor = "GhostActor",
    GhostPuzzlesPerStep = 2,
    GhostRewardScale = 0.5,
    GhostGridBonus = 1,
    GhostLockSteps = 4,
    GhostSpawnSound = "rbxassetid://77944375052598",
    GhostSpawnPitch = 1.25,
    GhostSpawnVolume = 0.35,
    WarpSpeed = 0.35,
    WarpRoll = 1.2,
    WarpFov = 0.03,
    OthersSpeed = 0.5,
    PulseGap = 0.05,
    HeartCheckGap = 0.1,
    SlowCheckGap = 0.1,
    EchoRange = 80,
    RainHeight = 40,
    RainMove = 20,
    SplashRate = 8,
    SplashRange = 35,
    SplashSize = 3,
    SplashHeight = 0.1,
    SplashTime = 0.8,
    GrayBatch = 2000,
    GrayMaterial = Enum.Material.Sand,
    GrayVary = 0.12,
    GrayRange = NumberRange.new(0.25, 0.85),
    GhostBrightness = 0.04,
    HeartPump = 1.2,
    HeartBPM = {
        stage1 = 80,
        stage2 = 120,
        stage3 = 180,
        stage4 = 240
    },
    EspColors = {
        Survivors = Color3.fromRGB(120, 255, 150),
        Killers = Color3.fromRGB(255, 70, 70)
    },
    EspFillTransparency = 0.8,
    EspLimit = 16,
    EspFadeNear = 12,
    EspFadeFar = 40,
    GhostMarkerIcon = "rbxassetid://111321299733412",
    GhostMarkerSize = 28,
    GhostMarkerHeight = 3,
    EchoGap = 0.2,
    EchoTime = 0.3,
    EchoStart = 0.88,
    EchoFirstPerson = 1.5,
    EchoMinSpeed = 2,
    GhostFov = 10,
    FlyIcon = "rbxassetid://81564174338571",
    ListenIcon = "rbxassetid://136579155355156",
    HauntIcon = "rbxassetid://111321299733412",
    AbilityOnColor = Color3.fromRGB(110, 110, 110),
    FlySpeed = 30,
    FlyMaxHeight = 60,
    HauntToggleGap = 0.3,
    SprintBoostAfter = 6,
    SprintBoost = 2,
    DummyTag = "Ragdoll",
    HauntRemote = "GhostHaunt",
    HauntRange = 60,
    HauntCooldown = 30,
    HauntTime = 2.5,
    HauntSlow = 0.3,
    HauntOpacity = 0.6,
    HauntSelfOpacity = 0.75,
    HauntFadeTime = 0.3,
    HauntSound = "rbxassetid://125610525645835",
    CheerSound = "rbxassetid://79907067904397",
    AimZoom = 0.55,
    AimColor = Color3.fromRGB(205, 225, 255),
    ListenZoom = 0.8,
    AimOpacity = 0.1,
    ListenZoomTime = 0.5,
    CheerIcon = "rbxassetid://76947001536401",
    CheerRemote = "GhostCheer",
    CheerLines = { {
            Sent = "You gave [USERNAME] hope.",
            Got = "[USERNAME] gave you hope."
        }, {
            Sent = "You made [USERNAME] believe they can keep going.",
            Got = "[USERNAME] made you believe you can keep going."
        }, {
            Sent = "You gave [USERNAME] a sense there will be a light at the end of it.",
            Got = "[USERNAME] gave you a sense there will be a light at the end of it."
        }, {
            Sent = "You gave [USERNAME] confidence.",
            Got = "[USERNAME] gave you confidence."
        }, {
            Sent = "You gave [USERNAME] strength.",
            Got = "[USERNAME] gave you strength."
        } },
    CheerColor = Color3.fromRGB(225, 236, 255),
    CheerRange = 120,
    CheerAngle = 30,
    CheerCooldown = 30,
    CheerTime = 4,
    CheerFadeTime = 0.8,
    OfferHoldTime = 0.6,
    ItemKey = Enum.KeyCode.F,
    ItemKeyConsole = Enum.KeyCode.ButtonX,
    LeaveText = "Return to Lobby",
    JoinText = "Become a Ghost",
    JoinAttribute = "GhostJoinOpen",
    SwitchCooldown = 2,
    SwitchAttribute = "GhostSwitchReadyAt",
    SwitchWait = 1,
    VoidMargin = 50,
    OffMapMargin = 80,
    RiseEdgeSlack = 5,
    AbilityBarSize = UDim2.new(0.65, 0, 0.09, 35),
    AbilityBarPosition = UDim2.new(0.9, 0, 1, -20)
};

end)()
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then
    Bypass = Instance.new("SoundGroup")
    Bypass.Name = "Bypass"
    Bypass.Parent = SoundService
end
assert(Bypass:IsA("SoundGroup"), "Bypass must be a SoundGroup")


assert(Bypass:IsA("SoundGroup")and Bypass.Parent==SoundService)
local ghost=player.Character;ghost:AddTag("Ghost")
local script={}
local fovs=child(ghost,"FOVMultipliers")
local states={Dead=true}
function Methods:GetStateEnabled(name)return states[name]end
function Methods:SetStateEnabled(name,value)states[name]=value end
local info=child(settings,"GhostEffects","BoolValue");info.Value=false
for i,key in {"Q","E","R","T"}do local value=child(settings,"AltAbility"..i,"StringValue");value.Value=key end
local main=child(pg,"MainUI","ScreenGui")
local backpack=put("ReplicatedStorage/Systems/Player/UI/CustomBackpack/Backpack","Frame")
backpack.AnchorPoint={};child(backpack,"UIListLayout","UIListLayout")
local prototype=put("ReplicatedStorage/Assets/UI/AbilityIcon","ImageButton")
prototype.Size={};prototype.AnchorPoint={}
child(child(prototype,"Clipping","Frame"),"Top","ImageLabel")
for _,name in {"AbilityName","KeybindName","FlavorText","Charges","CooldownTime"}do child(prototype,name,"TextLabel")end
put("ReplicatedStorage/Systems/Player/Networks/ActorNetwork/ButtonPath","Path2D")
local newer=Instance.new
function Instance.new(class,parent)local object=newer(class,parent);object.InputBegan=signal();return object end
local clone=Methods.Clone
function Methods:Clone()local result=clone(self);result.InputBegan=signal();for _,object in result:GetDescendants()do object.InputBegan=signal()end;return result end
local Device={GetPlayerDevice=function()return "PC"end,Changed=signal()}
local RunService={RenderStepped=signal()}
local UserInputService={InputBegan=signal(),InputEnded=signal()}
local Sprinting={}
local SoundCount=0
local Sounds={Play=function(_,id,props)assert(props.SoundGroup:IsA("SoundGroup"));SoundCount+=1 end}
local Util={CreateFOVMultiplier=function(_,_,value,name)local v=child(fovs,name,"NumberValue");v.Value=value;return v end}
local DataHandler={ReadPath=function()return settings end}
local function setProperty(object,name,value)object[name]=value end
local function noStart()return function()end end
local startFollow,startSprintBoost,startResetButton,startVignette,startDarken,startWarp,startMuffle,startHeld,startGray,startSky,startRain,startPrompt,startHearts,startEsp,startSlow=noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart,noStart
local function startSoundGroups()return {Ambience={},Music={}},noStart()end
local usedFly=0
local function startFly()usedFly+=1;return noStart()end
local targetPlayer=child(players,"Target","Player");targetPlayer.Character=rig("TargetRig",workspace.Players.Survivors)
local function startPicking()return function()return targetPlayer.Character end end
local function playAnim()return {Stop=function()end}end
local haunts=0
local function playHaunt()haunts+=1 end
local function showLine()end
local u14,u15=0,0
local u17={}
local u18={}
local u1,u2={},{}
local Random_new_ret={NextInteger=function()return 1 end}
local UDim2_fromOffset_ret={}
local UDim2_new_ret={}
local requests={}
local Network={FireServerConnection=function(_,name,kind,...)table.insert(requests,{...})end}
modules[put("ReplicatedStorage/Modules/Spectating","ModuleScript")]={Spectating=false}
local DeathChoice={IsSettingOn=function()return false end}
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


local stop=startView(ghost)
local bar=main:FindFirstChild("GhostAbilities")
assert(bar and SoundCount==1 and states.Dead==false)
for _,name in {"Fly","Listen In","Haunt","Cheer"}do assert(bar:FindFirstChild(name),"Missing Ghost icon: "..name)end
local function press(key)
 local input={KeyCode={Name=key},UserInputType={Name="Keyboard"}}
 UserInputService.InputBegan:Fire(input,false)
 UserInputService.InputEnded:Fire(input)
end
press("Q");assert(usedFly==1)
press("E")
press("R");assert(haunts==1 and requests[#requests][1]=="Haunt")
press("T");assert(requests[#requests][1]=="Cheer")
RunService.RenderStepped:Fire()
stop();assert(not bar.Parent and states.Dead==true)
print("PASS native Ghost startup with missing Bypass: creates sound group, builds all four native icons, Fly/Listen/Haunt/Cheer inputs execute, cleanup restores state")
