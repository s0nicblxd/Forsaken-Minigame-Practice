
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

local script=put("ReplicatedFirst/Loading/TitleScreen","ModuleScript")
local titleGui=child(script,"TitleUI","ScreenGui")
local frame=child(titleGui,"TitleScreen","Frame")
local art=child(frame,"Title","ImageLabel");art.Position={X={Scale=.5,Offset=0},Y={Scale=.3,Offset=0}}
child(child(frame,"PressToContinue","TextLabel"),"UIStroke","UIStroke")
child(frame,"NoiseRed","ImageLabel");child(frame,"NoiseBlack","ImageLabel")
child(script,"SoundGroupMuter","EqualizerSoundEffect")
local map=put("Workspace/Map/Ingame/Map","Model")
function map:GetBoundingBox()return {Position=vec(0,5,0)},vec(100,30,100)end
function workspace:Raycast()return nil end
local cfmt={}
local function cf(position)return setmetatable({Position=position},cfmt)end
CFrame.lookAt=function(position,center)return cf(position)end
CFrame.Angles=function()return cf(vec(0,0,0))end
function cfmt.__mul(a,b)return cf(a.Position)end
function cfmt.__add(a,b)return cf(a.Position+b)end
UDim2.new=function(xs,xo,ys,yo)return {X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}}end
UDim2.fromScale=function(x,y)return UDim2.new(x,0,y,0)end
Vector2.new=function(x,y)return {X=x,Y=y}end
Color3.fromRGB=function()return {}end
local Random={new=function()return {NextNumber=function(_,a,b)return (a+b)/2 end}end}
function Methods:GetMouse()return {}end
function Methods:Play()self.Played=true end
local newer=Instance.new
function Instance.new(class,parent)local object=newer(class,parent);object.Ended=signal();function object.Ended:Once(fn)return self:Connect(fn)end;return object end
local transitions={}
TweenInfo.new=function(time)return {Time=time}end
tween.Create=function(_,object,info,goals)table.insert(transitions,{object=object,info=info,goals=goals});return {Play=function()for k,v in goals do object[k]=v end end}end
tween.GetValue=function(_,value)return value end
game.TweenService=tween;game.Debris=game:GetService("Debris")
modules[put("ReplicatedStorage/Modules/Util","ModuleScript")]={GetSettingValue=function(_,name)local value=settings:FindFirstChild(name,true);return value and value.Value or false end}
local camera=child(workspace,"Camera","Camera");camera.FieldOfView=80;camera.CameraType="Custom";camera.CameraSubject=player.Character.Humanoid
workspace.CurrentCamera=camera
camera.ViewportSize=vec(1920,1080,0)
local main=child(pg,"MainUI","ScreenGui");main.Enabled=true
local temp=child(pg,"TemporaryUI","ScreenGui");temp.Enabled=true
local controls={controlsEnabled=true,Disable=function(self)self.controlsEnabled=false end,Enable=function(self)self.controlsEnabled=true end}
modules[child(child(player,"PlayerScripts"),"PlayerModule","ModuleScript")]={GetControls=function()return controls end}
local skip=child(settings,"SkipTitle","BoolValue");skip.Value=false
local input={InputBegan=signal(),MouseBehavior="Locked",MouseIconEnabled=false,GetFocusedTextBox=function()return nil end,GetMouseLocation=function()return vec(960,540,0)end}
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
Enum.EasingStyle.Cubic="Cubic";Enum.EasingStyle.Quad="Quad";Enum.EasingDirection.In="In";Enum.EasingDirection.InOut="InOut"
Enum.UserInputType={Keyboard="Keyboard",MouseButton1="MouseButton1",Touch="Touch",Gamepad1="Gamepad1"}
local function newTitle()
 return (function()


local u1 = {
    IsFinished = false
};
local TweenService = game:GetService("TweenService");
local RunService = game:GetService("RunService");
local UserInputService = game:GetService("UserInputService");
local LocalPlayer = game.Players.LocalPlayer;
local orbitCenter, orbitHeight, orbitRadius
local function orbitFrame(elapsed)
    if not orbitCenter then
    local mapRoot = workspace:FindFirstChild("Map")
    local ingame = mapRoot and mapRoot:FindFirstChild("Ingame")
    local map = ingame and ingame:FindFirstChild("Map")
    assert(map and map:IsA("Model"), "Title orbit requires Workspace.Map.Ingame.Map")
    local bounds, size = map:GetBoundingBox()
    local focus = map:FindFirstChild("FBTitleFocus", true)
    local center = focus and focus:IsA("BasePart") and focus.Position or bounds.Position
    local elevation = math.max(210, math.max(size.X, size.Z) * .3 + 10)
    local height = bounds.Position.Y + size.Y * .5 + elevation
    local radius = math.max(100, math.max(size.X, size.Z) * .55)
    orbitCenter, orbitHeight, orbitRadius = center, height, radius
    end
    local angle = elapsed * .035
    local position = Vector3.new(orbitCenter.X + math.cos(angle) * orbitRadius, orbitHeight, orbitCenter.Z + math.sin(angle) * orbitRadius)
    return CFrame.lookAt(position, orbitCenter)
end
u1.GetOrbitFrame = orbitFrame
local CFrame2
local function lerp(a,b,t) return a+(b-a)*t end
local restore
function u1.Stop(_, preserveOutro)
    u1.IsFinished = true
    if restore then local finish=restore;restore=nil;finish(preserveOutro) end
end

local Util = require(game.ReplicatedStorage.Modules.Util);

function u1.Init(p2)

    if u1.Started then return end
    u1.Started = true
    if Util:GetSettingValue("SkipTitle") then u1.IsFinished=true;return end
    local character = LocalPlayer.Character
    local role = character and character.Parent and character.Parent.Name
    if character and (character:HasTag("Ghost") or role=="Survivors" or role=="Killers") then u1.IsFinished=true;return end
    CFrame2 = orbitFrame(0)
    local camera = workspace.CurrentCamera
    local savedCamera = {Type=camera.CameraType,Fov=camera.FieldOfView,Subject=camera.CameraSubject}
    local savedMouse = {Behavior=UserInputService.MouseBehavior,Icon=UserInputService.MouseIconEnabled}
    local savedUI = {}
    local links = {}
    local controls
    local wasEnabled
    local ok,result = pcall(function()return require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule",2)):GetControls()end)
    if ok then controls=result;wasEnabled=controls.controlsEnabled~=false;controls:Disable()end
    LocalPlayer:SetAttribute("FBTitleActive",true)
    local SettingValue = Util:GetSettingValue("EpilepsyMode");
    game.Players.LocalPlayer:GetMouse();
    local u3 = script.TitleUI:Clone();
    u3.Parent = LocalPlayer:WaitForChild("PlayerGui");
    u3.ResetOnSpawn=false
    local muters={}
    restore=function(preserveOutro)
        for _,name in {"TitleNoise","MoveCameraTitle","MoveTitleImage"}do RunService:UnbindFromRenderStep(name)end
        for _,link in links do link:Disconnect()end
        for _,effect in muters do effect:Destroy()end
        for gui,enabled in savedUI do if gui.Parent then gui.Enabled=enabled end end
        if controls and wasEnabled then controls:Enable()end
        UserInputService.MouseBehavior=savedMouse.Behavior
        UserInputService.MouseIconEnabled=savedMouse.Icon
        LocalPlayer:SetAttribute("FBTitleActive",nil)
        local current=workspace.CurrentCamera
        if current then
            current.CameraType=savedCamera.Type
            current.FieldOfView=savedCamera.Fov
            current.CameraSubject=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")or savedCamera.Subject
        end
        if not preserveOutro then u3:Destroy()end
    end
    table.insert(links,LocalPlayer.CharacterAdded:Connect(function()u1:Stop()end))
    for _,name in {"MainUI","TemporaryUI"}do local gui=LocalPlayer.PlayerGui:FindFirstChild(name);if gui then savedUI[gui]=gui.Enabled end end
    local TitleScreen = u3.TitleScreen;
    local Title = TitleScreen.Title;
    local PressToContinue = TitleScreen.PressToContinue;
    local u4 = { TitleScreen.NoiseRed, TitleScreen.NoiseBlack };
    local Frame = Instance.new("Frame");
    Frame.Size = UDim2.new(2, 0, 2, 0);
    Frame.Position = UDim2.new(0.5, 0, 0.5, 0);
    Frame.AnchorPoint = Vector2.new(0.5, 0.5);
    Frame.BackgroundColor3 = Color3.new(0, 0, 0);
    Frame.ZIndex = 2;
    Frame.Parent = TitleScreen;
    u1.CoverReady = true
    if u1.OnCoverReady then u1.OnCoverReady() end

    local function getMouseCoords()

        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();

        return MouseLocation.X / ViewportSize.X, MouseLocation.Y / ViewportSize.Y;
    end;

    local function enableNoise()

        local Random_new_ret = Random.new();
        local u5 = 0;
        RunService:BindToRenderStep("TitleNoise", 1, function()

            if (SettingValue and 0.5 or 0.008333333333333333) < os.clock() - u5 then
                for _, v in u4 do
                    v.Position = UDim2.fromScale(Random_new_ret:NextNumber(-0.5, 0.5), Random_new_ret:NextNumber(-0.5, 0.5));
                end;

                u5 = os.clock();
            end;
        end);
    end;

    local function fadeInTitle()

        local Position = Title.Position;
        PressToContinue.TextTransparency = 1;
        PressToContinue.Visible = true;
        Title.ImageTransparency = 1;
        Title.Visible = true;
        TweenService:Create(Title, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            ImageTransparency = 0
        }):Play();
        TweenService:Create(PressToContinue, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            TextTransparency = 0
        }):Play();
        TweenService:Create(PressToContinue.UIStroke, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            Transparency = 0.625
        }):Play();
        local Random_new_ret = Random.new();
        local os_clock_ret = os.clock();
        local u6 = Random_new_ret:NextNumber(2.8, 6.6);
        local u7 = Random_new_ret:NextNumber(2.8, 6.6);
        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();
        local u8 = MouseLocation.X / ViewportSize.X;
        local u9 = MouseLocation.Y / ViewportSize.Y;
        RunService:BindToRenderStep("MoveTitleImage", 1, function(p10)

            local v11 = (os.clock() - os_clock_ret) / 1.5;
            local v12 = 1 - TweenService:GetValue(math.clamp(v11, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
            local v13 = Position.Y.Scale + v12 * 0.1;
            local ViewportSize2 = workspace.CurrentCamera.ViewportSize;
            local MouseLocation2 = UserInputService:GetMouseLocation();
            local v14 = MouseLocation2.Y / ViewportSize2.Y;
            local v15 = 1 - 0.09999999999999998 ^ p10;
            local math_lerp_ret = lerp(u8, MouseLocation2.X / ViewportSize2.X, v15);
            local math_lerp_ret2 = lerp(u9, v14, v15);
            local v16 = os.clock() / u6;
            local v17 = math.sin(v16) / 205;
            local v18 = os.clock() / u7;
            local v19 = math.cos(v18) / 205;
            Title.Position = UDim2.new(Position.X.Scale + v17 + math_lerp_ret / 99, Position.X.Offset, v13 + v19 + math_lerp_ret2 / 99, Position.Y.Offset);
            u8 = math_lerp_ret;
            u9 = math_lerp_ret2;
        end);
    end;

    local function fadeFromBlack()

        local v20 = TweenService:Create(Frame, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            BackgroundColor3 = Color3.new(1, 1, 1)
        });
        local u21 = TweenService:Create(Frame, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1
        });

        if not SettingValue then
            v20:Play();
        end;

        task.delay(0.12, function()

            u21:Play();
        end);
    end;

    local function bindCamera()

        local u22 = CFrame2;
        local workspace_CurrentCamera = workspace.CurrentCamera;
        workspace_CurrentCamera.CameraType = Enum.CameraType.Scriptable;
        local os_clock_ret = os.clock();
        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();
        local u23 = MouseLocation.X / ViewportSize.X;
        local u24 = MouseLocation.Y / ViewportSize.Y;
        RunService:BindToRenderStep("MoveCameraTitle", Enum.RenderPriority.Camera.Value + 10, function(p25)

            local v26 = os.clock() - os_clock_ret;
            u22 = orbitFrame(v26);
            local v27 = 1 - 0.09999999999999998 ^ p25;
            local ViewportSize2 = workspace.CurrentCamera.ViewportSize;
            local MouseLocation2 = UserInputService:GetMouseLocation();
            local v28 = MouseLocation2.Y / ViewportSize2.Y;
            local math_lerp_ret = lerp(u23, MouseLocation2.X / ViewportSize2.X, v27);
            local math_lerp_ret2 = lerp(u24, v28, v27);
            local v29 = math_lerp_ret / 17;
            local v30 = TweenService:GetValue(math.clamp(1 - v26 / 4, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 9;
            workspace_CurrentCamera.CFrame = u22 * CFrame.Angles(-(math_lerp_ret2 / 17), -v29, v29 / 3) + Vector3.new(0, -v30, 0);
            u23 = math_lerp_ret;
            u24 = math_lerp_ret2;
        end);
    end;

    local function enterTheThing()

        local workspace_CurrentCamera = workspace.CurrentCamera;
        local TweenInfo_new_ret = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
        local Sound = Instance.new("Sound", Frame);
        Sound.SoundId = "rbxassetid://8028069841";
        Sound.Looped = true;
        Sound:Play();
        Sound.Volume = 0;
        game.Debris:AddItem(Sound, 1.2);
        game.TweenService:Create(Sound, TweenInfo_new_ret, {
            Volume = SettingValue and 0.1 or 0.2
        }):Play();

        for _, v in u4 do
            game.TweenService:Create(v, TweenInfo_new_ret, {
                ImageTransparency = SettingValue and 0.8 or 0.1
            }):Play();
        end;

        task.wait(1.2);
        if u1.IsFinished then return end;
        local v31 = muters;

        for _, descendant in game.SoundService:GetDescendants() do
            if descendant:IsA("SoundGroup") then
                local v32 = script.SoundGroupMuter:Clone();
                v32.Parent = descendant;
                table.insert(v31, v32);
            end;
        end;

        Frame.BackgroundTransparency = 0;
        Frame.BackgroundColor3 = Color3.new(0, 0, 0);
        RunService:UnbindFromRenderStep("TitleNoise");
        RunService:UnbindFromRenderStep("MoveCameraTitle");
        RunService:UnbindFromRenderStep("MoveTitleImage");

        for _, v in u4 do
            v:Destroy();
        end;

        Title:Destroy();
        PressToContinue:Destroy();
        LocalPlayer.PlayerGui.MainUI.Enabled = true;
        LocalPlayer.PlayerGui.TemporaryUI.Enabled = true;
        task.wait(1.9);
        if u1.IsFinished then return end;
        task.wait(0.1);

        if not SettingValue then
            local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting);
            ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1);
            ColorCorrectionEffect.Brightness = 0.5;
            ColorCorrectionEffect.Contrast = 0.1;
            ColorCorrectionEffect.Saturation = 0;
            game.Debris:AddItem(ColorCorrectionEffect, 2);
            TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Brightness = 0,
                Contrast = 0
            }):Play();
            local Sound2 = Instance.new("Sound", LocalPlayer);
            Sound2.SoundId = "rbxassetid://87154692307900";
            Sound2.Looped = false;
            Sound2.Volume = 1;
            Sound2:Play();
            Sound2.Ended:Once(function()

                Sound2:Destroy();
            end);
        end;

        for _, v in v31 do
            v:Destroy();
        end;

        workspace_CurrentCamera.CameraType = Enum.CameraType.Custom;
        local v33 = SettingValue and 0.75 or 0.35;
        local TweenInfo_new_ret2 = TweenInfo.new(v33, Enum.EasingStyle.Sine, Enum.EasingDirection.Out);

        if SettingValue then
            TweenService:Create(Frame, TweenInfo_new_ret2, {
                BackgroundTransparency = 1
            }):Play();
        else
            Frame.Visible = false;

            for _, v in { 0, 1 } do
                local Frame2 = Instance.new("Frame");
                Frame2.BackgroundColor3 = Color3.fromRGB(0, 0, 0);
                Frame2.AnchorPoint = Vector2.new(0.5, v);
                Frame2.Position = UDim2.fromScale(0.5, v);
                Frame2.Size = UDim2.fromScale(1, 0.5);
                Frame2.Parent = u3;
                TweenService:Create(Frame2, TweenInfo_new_ret2, {
                    Size = UDim2.fromScale(1, 0)
                }):Play();
            end;
        end;

        game.Debris:AddItem(u3, v33);
        u1.IsFinished = true;
        u1:Stop(true);
    end;

    LocalPlayer.PlayerGui.MainUI.Enabled = false;
    LocalPlayer.PlayerGui.TemporaryUI.Enabled = false;
    local Random_new_ret = Random.new();
    local u34 = 0;
    RunService:BindToRenderStep("TitleNoise", 1, function()

        if (SettingValue and 0.5 or 0.008333333333333333) < os.clock() - u34 then
            for _, v in u4 do
                v.Position = UDim2.fromScale(Random_new_ret:NextNumber(-0.5, 0.5), Random_new_ret:NextNumber(-0.5, 0.5));
            end;

            u34 = os.clock();
        end;
    end);
    bindCamera();
    task.wait(0.5);
    if u1.IsFinished then return end;
    fadeFromBlack();
    task.wait(1.5);
    if u1.IsFinished then return end;
    fadeInTitle();
    task.wait(1);
    if u1.IsFinished then return end;
    local u35 = true;
    local u36 = nil;
    u36 = UserInputService.InputBegan:Connect(function()

        if u35 then
            u36:Disconnect();
            u35 = false;
            enterTheThing();
        end;
    end);
    table.insert(links,u36);
end;

return u1;

end)()
end
local Title=newTitle()
local loader=child(pg,"LoadingGui","ScreenGui");loader.Enabled=true
local setter=mt.__newindex
function mt.__newindex(self,key,value)
 if self==loader and key=="Enabled"and value==false then
  local gui=pg:FindFirstChild("TitleUI")
  assert(gui and gui.TitleScreen:FindFirstChild("Frame"),"Loader hidden before native black title cover")
  assert(gui.TitleScreen.Frame.Size.X.Scale==2)
 end
 setter(self,key,value)
end
local played={}
local play=Methods.Play
function Methods:Play()if self:IsA("Sound")then played[self.SoundId]=true end;return play(self)end
local function handoff()
 local script=script.Parent
 local RunService=runningService
 local TweenService=tween
 modules[script.TitleScreen]=Title
 local loadingGui=loader
local title
local titleOk, titleError = pcall(function()
    title = require(script.TitleScreen)
    title.OnCoverReady = function() loadingGui.Enabled = false end
    title:Init()
    while not title.IsFinished do RunService.Heartbeat:Wait() end
end)
if not titleOk then
    if title then pcall(function() title:Stop() end) end
    warn("[Title screen] " .. tostring(titleError))
end
if title then title.OnCoverReady = nil end
if loadingGui.Enabled then
    TweenService:Create(background, outroTweenInfo, {ImageTransparency = 1}):Play()
    local finalTween = TweenService:Create(mainFrame, TweenInfo.new(.75), {BackgroundTransparency = 1})
    finalTween:Play()
    finalTween.Completed:Wait()
end

end

task.spawn(handoff)
assert(player:GetAttribute("FBTitleActive")and not main.Enabled and not temp.Enabled and not controls.controlsEnabled)
assert(not loader.Enabled and Title.CoverReady);assert(bindings.MoveCameraTitle and bindings.TitleNoise);bindings.MoveCameraTitle(.016);local first=camera.CFrame.Position
advance(.2);bindings.MoveCameraTitle(.016);local second=camera.CFrame.Position
assert((second-first).Magnitude>0 and camera.CameraType=="Scriptable"and camera.CFrame.Position.Y>=211)
input.InputBegan:Fire({UserInputType="Keyboard"},false);assert(not Title.IsFinished)
advance(.4);advance(1.5);advance(1)
assert(bindings.MoveTitleImage);bindings.MoveTitleImage(.016)
local nativeFade=false
for _,entry in transitions do if entry.object.Name=="Title"and entry.info.Time==2 then nativeFade=true end end
assert(nativeFade)
task.spawn(function()input.InputBegan:Fire({UserInputType="Keyboard"},false)end)
advance(1.2);advance(1.9);advance(.1);advance(.4)
assert(Title.IsFinished and not bindings.MoveCameraTitle and not bindings.TitleNoise and not bindings.MoveTitleImage and not player:GetAttribute("FBTitleActive"))
assert(main.Enabled and temp.Enabled and controls.controlsEnabled and camera.CameraType=="Custom"and camera.FieldOfView==80)
assert(input.MouseBehavior=="Locked"and input.MouseIconEnabled==false and not pg:FindFirstChild("TitleUI"))
assert(played["rbxassetid://8028069841"]and played["rbxassetid://87154692307900"],"Native title SFX missing")
skip.Value=true;local Skipped=newTitle();Skipped:Init();assert(Skipped.IsFinished and not bindings.MoveCameraTitle)
skip.Value=false;local Forced=newTitle();task.spawn(function()Forced:Init()end);assert(bindings.MoveCameraTitle)
player:LoadCharacterAsync();advance(.6);assert(Forced.IsFinished and not bindings.MoveCameraTitle and main.Enabled)
print("PASS title: arena orbit changes camera, startup input guard, continue, camera/UI/mouse/controls restoration, skip setting and character-switch interruption")
