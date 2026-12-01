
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

local oldIsA=Methods.IsA
function Methods:IsA(class)if class=="ValueBase"and self.ClassName:match("Value$")then return true end;return oldIsA(self,class)end
function Methods:IsDescendantOf(ancestor)local p=self.Parent;while p do if p==ancestor then return true end;p=p.Parent end;return false end
local misc=child(player.PlayerData,"Misc")
local flag=child(misc,"HasDoneWarning","BoolValue");flag.Value=false
local accessibility=child(settings,"Accessibility")
for _,key in {"EpilepsyMode","SensitiveMusicMode","SensitiveSFXMode"}do child(accessibility,key,"BoolValue").Value=false end
local remote=child(game.ReplicatedStorage,"FBSensitivityWarning","RemoteFunction")

local service=game.GetService
local tween={Create=function(_,object,info,goals)return {Play=function()for k,v in goals do object[k]=v end end,Completed={Wait=function()end}}end}
local guiService={}
function game:GetService(name)
 if name=="TweenService"then return tween end
 if name=="GuiService"then return guiService end
 if name=="UserInputService"then return {GamepadEnabled=true}end
 return service(self,name)
end
Enum.EasingStyle.Quad="Quad";Enum.EasingDirection.InOut="InOut"
task.wait=function(delay)coroutine.yield(delay or .01);return delay or .01 end
modules[game.ReplicatedStorage.Modules.DataHandler]={Get=function()return player.PlayerData end}
local acknowledged=0
function remote:InvokeServer(action,key,value)
 if action=="Setting"then accessibility[key].Value=value;return true end
 if action=="Acknowledge"then flag.Value=true;acknowledged+=1;return true end
 return false
end
local script=child(game.ReplicatedStorage,"WarningScreenClient","ModuleScript")
do
local object=child(script,[==========[PhotosensitivityWarning]==========],[==========[ScreenGui]==========])
object[ [==========[ClipToDeviceSafeArea]==========] ]=false
object[ [==========[DisplayOrder]==========] ]=1000
object[ [==========[Name]==========] ]=[==========[PhotosensitivityWarning]==========]
object[ [==========[ResetOnSpawn]==========] ]=false
object[ [==========[SafeAreaCompatibility]==========] ]=0
object[ [==========[ScreenInsets]==========] ]=0
object[ [==========[ZIndexBehavior]==========] ]=1
do
local object=child(object,[==========[Holder]==========],[==========[Frame]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Holder]==========]
do
local object=child(object,[==========[WarningImage]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[WarningImage]==========]
object[ [==========[ScaleType]==========] ]=3
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
do
local object=child(object,[==========[Text1]==========],[==========[TextLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[LocalizedText]==========] ]=[==========[<u>Photosensitivity & Sound Warning</u>]==========]
object[ [==========[Name]==========] ]=[==========[Text1]==========]
object[ [==========[RichText]==========] ]=true
object[ [==========[Text]==========] ]=[==========[<u>Photosensitivity & Sound Warning</u>]==========]
object[ [==========[TextScaled]==========] ]=true
object[ [==========[TextSize]==========] ]=14.000000000000
object[ [==========[TextWrapped]==========] ]=true
object.TextTransparency=object.TextTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
do
local object=child(object,[==========[Text2]==========],[==========[TextLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[LocalizedText]==========] ]=[==========[Forsaken contains flashing lights, sudden loud sounds, and intense audio effects. These may affect players with photosensitive epilepsy or sound sensitivity.

Before playing, we strongly recommend adjusting the settings below to reduce flashing effects and audio intensity.

If you have a history of seizures or severe reactions to flashing lights or loud sounds, please consider not playing, or consult a doctor first. If you experience dizziness, disorientation, eye twitching, or nausea while playing, stop immediately.

Play at your own discretion.]==========]
object[ [==========[Name]==========] ]=[==========[Text2]==========]
object[ [==========[Text]==========] ]=[==========[Forsaken contains flashing lights, sudden loud sounds, and intense audio effects. These may affect players with photosensitive epilepsy or sound sensitivity.

Before playing, we strongly recommend adjusting the settings below to reduce flashing effects and audio intensity.

If you have a history of seizures or severe reactions to flashing lights or loud sounds, please consider not playing, or consult a doctor first. If you experience dizziness, disorientation, eye twitching, or nausea while playing, stop immediately.

Play at your own discretion.]==========]
object[ [==========[TextScaled]==========] ]=true
object[ [==========[TextSize]==========] ]=14.000000000000
object[ [==========[TextWrapped]==========] ]=true
object.TextTransparency=object.TextTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
do
local object=child(object,[==========[Options]==========],[==========[Frame]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Options]==========]
do
local object=child(object,[==========[EpilepsyMode]==========],[==========[Frame]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[EpilepsyMode]==========]
do
local object=child(object,[==========[CheckboxButton]==========],[==========[ImageButton]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[CheckboxButton]==========]
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[UIAspectRatioConstraint]==========],[==========[UIAspectRatioConstraint]==========])
end
do
local object=child(object,[==========[Checked]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Checked]==========]
object[ [==========[ScaleType]==========] ]=3
object[ [==========[ZIndex]==========] ]=2
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
end
do
local object=child(object,[==========[SettingName]==========],[==========[TextLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[LocalizedText]==========] ]=[==========[<u>Epilepsy Mode</u>]==========]
object[ [==========[Name]==========] ]=[==========[SettingName]==========]
object[ [==========[RichText]==========] ]=true
object[ [==========[Text]==========] ]=[==========[<u>Epilepsy Mode</u>]==========]
object[ [==========[TextScaled]==========] ]=true
object[ [==========[TextSize]==========] ]=14.000000000000
object[ [==========[TextWrapped]==========] ]=true
object[ [==========[TextXAlignment]==========] ]=0
object.TextTransparency=object.TextTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
end
do
local object=child(object,[==========[UIListLayout]==========],[==========[UIListLayout]==========])
object[ [==========[FillDirection]==========] ]=0
object[ [==========[HorizontalAlignment]==========] ]=0
object[ [==========[SortOrder]==========] ]=2
object[ [==========[VerticalAlignment]==========] ]=0
end
do
local object=child(object,[==========[SensitiveMusicMode]==========],[==========[Frame]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[SensitiveMusicMode]==========]
do
local object=child(object,[==========[CheckboxButton]==========],[==========[ImageButton]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[CheckboxButton]==========]
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[UIAspectRatioConstraint]==========],[==========[UIAspectRatioConstraint]==========])
end
do
local object=child(object,[==========[Checked]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Checked]==========]
object[ [==========[ScaleType]==========] ]=3
object[ [==========[ZIndex]==========] ]=2
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
end
do
local object=child(object,[==========[SettingName]==========],[==========[TextLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[LocalizedText]==========] ]=[==========[<u>Sensitive Music Mode</u>]==========]
object[ [==========[Name]==========] ]=[==========[SettingName]==========]
object[ [==========[RichText]==========] ]=true
object[ [==========[Text]==========] ]=[==========[<u>Sensitive Music Mode</u>]==========]
object[ [==========[TextScaled]==========] ]=true
object[ [==========[TextSize]==========] ]=14.000000000000
object[ [==========[TextWrapped]==========] ]=true
object[ [==========[TextXAlignment]==========] ]=0
object.TextTransparency=object.TextTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
end
do
local object=child(object,[==========[SensitiveSFXMode]==========],[==========[Frame]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[SensitiveSFXMode]==========]
do
local object=child(object,[==========[CheckboxButton]==========],[==========[ImageButton]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[CheckboxButton]==========]
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[UIAspectRatioConstraint]==========],[==========[UIAspectRatioConstraint]==========])
end
do
local object=child(object,[==========[Checked]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Checked]==========]
object[ [==========[ScaleType]==========] ]=3
object[ [==========[ZIndex]==========] ]=2
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
end
do
local object=child(object,[==========[SettingName]==========],[==========[TextLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[LocalizedText]==========] ]=[==========[<u>Sensitive SFX Mode</u>]==========]
object[ [==========[Name]==========] ]=[==========[SettingName]==========]
object[ [==========[RichText]==========] ]=true
object[ [==========[Text]==========] ]=[==========[<u>Sensitive SFX Mode</u>]==========]
object[ [==========[TextScaled]==========] ]=true
object[ [==========[TextSize]==========] ]=14.000000000000
object[ [==========[TextWrapped]==========] ]=true
object[ [==========[TextXAlignment]==========] ]=0
object.TextTransparency=object.TextTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
end
end
do
local object=child(object,[==========[Continue]==========],[==========[TextButton]==========])
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[LayoutOrder]==========] ]=2
object[ [==========[LocalizedText]==========] ]=[==========[ ]==========]
object[ [==========[Name]==========] ]=[==========[Continue]==========]
object[ [==========[Text]==========] ]=[==========[ ]==========]
object[ [==========[ZIndex]==========] ]=5
object.TextTransparency=object.TextTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[Text]==========],[==========[TextLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[LocalizedText]==========] ]=[==========[Continue (5)]==========]
object[ [==========[Name]==========] ]=[==========[Text]==========]
object[ [==========[Text]==========] ]=[==========[Continue (5)]==========]
object[ [==========[TextScaled]==========] ]=true
object[ [==========[TextSize]==========] ]=14.000000000000
object[ [==========[TextWrapped]==========] ]=true
object[ [==========[ZIndex]==========] ]=25
object.TextTransparency=object.TextTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[UIPadding]==========],[==========[UIPadding]==========])
end
end
do
local object=child(object,[==========[BG]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[BG]==========]
object[ [==========[ScaleType]==========] ]=1
object[ [==========[SliceScale]==========] ]=0.200000002980
object[ [==========[ZIndex]==========] ]=-5
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[UIGradient]==========],[==========[UIGradient]==========])
object[ [==========[Rotation]==========] ]=90.000000000000
end
end
do
local object=child(object,[==========[Grunge]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[ImageTransparency]==========] ]=0.560000002384
object[ [==========[Name]==========] ]=[==========[Grunge]==========]
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
do
local object=child(object,[==========[Outline]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Outline]==========]
object[ [==========[ScaleType]==========] ]=1
object[ [==========[SliceScale]==========] ]=0.067000001669
object[ [==========[ZIndex]==========] ]=15
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[UIGradient]==========],[==========[UIGradient]==========])
object[ [==========[Rotation]==========] ]=90.000000000000
end
end
do
local object=child(object,[==========[Texture]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[ImageTransparency]==========] ]=0.769999980927
object[ [==========[Name]==========] ]=[==========[Texture]==========]
object[ [==========[ScaleType]==========] ]=4
object[ [==========[SliceScale]==========] ]=0.400000005960
object[ [==========[ZIndex]==========] ]=-1
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
do
local object=child(object,[==========[Shadow]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[ImageTransparency]==========] ]=0.209999993443
object[ [==========[Name]==========] ]=[==========[Shadow]==========]
object[ [==========[ScaleType]==========] ]=1
object[ [==========[Selectable]==========] ]=true
object[ [==========[SliceScale]==========] ]=0.400000005960
object[ [==========[ZIndex]==========] ]=-15
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
do
local object=child(object,[==========[Vignette]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[ImageTransparency]==========] ]=0.310000002384
object[ [==========[Name]==========] ]=[==========[Vignette]==========]
object[ [==========[SliceScale]==========] ]=3.000000000000
object[ [==========[ZIndex]==========] ]=20
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
end
do
local object=child(object,[==========[Highlight]==========],[==========[ImageLabel]==========])
object[ [==========[BackgroundTransparency]==========] ]=1.000000000000
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Highlight]==========]
object[ [==========[ZIndex]==========] ]=20
object.ImageTransparency=object.ImageTransparency or 0
object.BackgroundTransparency=object.BackgroundTransparency or 0
do
local object=child(object,[==========[UIGradient]==========],[==========[UIGradient]==========])
end
end
end
do
local object=child(object,[==========[UIAspectRatioConstraint]==========],[==========[UIAspectRatioConstraint]==========])
object[ [==========[AspectRatio]==========] ]=1.667000055313
end
end
do
local object=child(object,[==========[Background]==========],[==========[Frame]==========])
object[ [==========[BorderSizePixel]==========] ]=0
object[ [==========[Name]==========] ]=[==========[Background]==========]
object[ [==========[ZIndex]==========] ]=-1
end
end

local Controller=(function()


if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players");
local TweenService = game:GetService("TweenService");
local u1 = require(game.ReplicatedStorage.Modules.Sounds);
local u2 = require(game.ReplicatedStorage.Modules.DataHandler);
local remote = game.ReplicatedStorage:WaitForChild("FBSensitivityWarning")
local function request(...)
    local ok, result = pcall(remote.InvokeServer, remote, ...)
    if not ok then warn("[Warning screen] Could not save selection: " .. tostring(result)) end
    return ok and result == true
end
local LocalPlayer = Players.LocalPlayer;

return {
    CreateRoot = function(p4)

        local data = u2:Get()
        local misc = data:WaitForChild("Misc")
        local acknowledged = misc:WaitForChild("HasDoneWarning")
        if acknowledged.Value == true then return end
        local v5 = script.PhotosensitivityWarning:Clone();
        local v6 = {};

        for _, descendant in v5.Holder:GetDescendants() do
            if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
                descendant:SetAttribute("Transparency", descendant.TextTransparency);
                descendant:SetAttribute("BackgroundTransparency", descendant.BackgroundTransparency);
                descendant.TextTransparency = 1;
                descendant.BackgroundTransparency = 1;
                table.insert(v6, descendant);
            elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
                descendant:SetAttribute("Transparency", descendant.ImageTransparency);
                descendant:SetAttribute("BackgroundTransparency", descendant.BackgroundTransparency);
                descendant.ImageTransparency = 1;
                descendant.BackgroundTransparency = 1;
                table.insert(v6, descendant);
            end;
        end;

        v5.Holder.WarningImage.Position = UDim2.fromScale(0.5, 0.25);
        local u7 = u2:Get();

        for _, child in v5.Holder.Options:GetChildren() do
            if child:IsA("Frame") then
                local u8 = u7.Settings.Accessibility:FindFirstChild(child.Name);
                local v9;

                if u8 then
                    v9 = u8.Value;
                else
                    v9 = u8;
                end;

                if v9 == nil then
                    warn((`Invalid checkbox setting key: {child.Name}.`));
                    child.Visible = false;
                else
                    child.CheckboxButton.Checked.Visible = v9;
                    local u10 = false;
                    child.CheckboxButton.Activated:Connect(function()

                        if u10 then
                            return;
                        end;

                        u10 = true;
                        task.delay(0.25, function()

                            u10 = false;
                        end);
                        local selected = not child.CheckboxButton.Checked.Visible
                        if request("Setting", u8.Name, selected) then
                            child.CheckboxButton.Checked.Visible = selected
                            u1:Play("rbxassetid://76998209669370");
                        end
                    end);
                end;
            end;
        end;

        v5.Background.BackgroundTransparency = 1;
        v5.Parent = LocalPlayer.PlayerGui;
        local v11 = TweenService:Create(v5.Background, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            BackgroundTransparency = 0.15
        });
        v11:Play();
        v11.Completed:Wait();
        TweenService:Create(v5.Holder.WarningImage, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            ImageTransparency = 0,
            Position = UDim2.fromScale(0.5, 0.184)
        }):Play();
        u1:Play("rbxassetid://116919106028774", {
            Volume = 1
        });
        task.wait(0.85);

        for _, v in v6 do
            local v12 = (v:IsA("TextLabel") or v:IsA("TextButton")) and "TextTransparency" or "ImageTransparency";
            TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                [v12] = v:GetAttribute("Transparency"),
                BackgroundTransparency = v:GetAttribute("BackgroundTransparency")
            }):Play();
        end;

        local Text = v5.Holder.Continue:FindFirstChild("Text");
        v5.Holder.Continue.Active = false
        v5.Holder.Continue.Selectable = false
        local v13 = 0;

        while true do
            v13 = v13 + task.wait(0.05);
            local v14 = `Continue ({math.ceil(5 - v13)})`;

            if Text.Text ~= v14 then
                Text.Text = v14;
            end;

            if v13 >= 5 then
                Text.Text = "Continue";
                v5.Holder.Continue.Active = true
                v5.Holder.Continue.Selectable = true
                if game:GetService("UserInputService").GamepadEnabled then game:GetService("GuiService").SelectedObject = v5.Holder.Continue end
                local u15 = false;
                v5.Holder.Continue.Activated:Connect(function()

                    if u15 then
                        return;
                    end;

                    if not request("Acknowledge") then return end
                    u15 = true;
                    u1:Play("rbxassetid://136544434036028");
                end);

                while u15 == false do
                    task.wait(0.05);
                end;

                for _, v in v6 do
                    local v16 = (v:IsA("TextLabel") or v:IsA("TextButton")) and "TextTransparency" or "ImageTransparency";
                    TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                        [v16] = 1,
                        BackgroundTransparency = 1
                    }):Play();
                end;

                local v17 = TweenService:Create(v5.Background, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    BackgroundTransparency = 1
                });
                v17:Play();
                v17.Completed:Wait();
                local selected = game:GetService("GuiService").SelectedObject
                if selected and selected:IsDescendantOf(v5) then game:GetService("GuiService").SelectedObject = nil end
                v5:Destroy();

                return;
            end;
        end;
    end
};

end)()

local finished=false
task.spawn(function()Controller:CreateRoot();finished=true end)
local screen=pg:FindFirstChild("PhotosensitivityWarning")
assert(screen and not finished)
assert(screen.DisplayOrder==1000 and screen.ResetOnSpawn==false)
screen.Holder.Continue.Activated:Fire();assert(not flag.Value,"Early Continue must not acknowledge")
for _=1,125 do advance(.05)end
assert(screen.Holder.Continue.Active and screen.Holder.Continue:FindFirstChild("Text").Text=="Continue")
assert(guiService.SelectedObject==screen.Holder.Continue)
screen.Holder.Options.EpilepsyMode.CheckboxButton.Activated:Fire()
assert(accessibility.EpilepsyMode.Value and screen.Holder.Options.EpilepsyMode.CheckboxButton.Checked.Visible)
screen.Holder.Options.SensitiveSFXMode.CheckboxButton.Activated:Fire()
assert(accessibility.SensitiveSFXMode.Value)
screen.Holder.Continue.Activated:Fire()
for _=1,5 do advance(.05)end
assert(finished and flag.Value and acknowledged==1 and not pg:FindFirstChild("PhotosensitivityWarning"))
assert(guiService.SelectedObject==nil)
Controller:CreateRoot();assert(not pg:FindFirstChild("PhotosensitivityWarning"),"Returning profile must skip screen")
print("PASS client: native GUI, five-second gate, accessible checkboxes, acknowledgement, close/selection cleanup and returning-player skip")
