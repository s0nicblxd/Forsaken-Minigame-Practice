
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
local game,workspace
local function child(parent,name,class)local o=Instance.new(class or "Folder");o.Name=name;o.Parent=parent;return o end
local function fresh()
 writes=0;failAt=nil
 game=Instance.new("DataModel");workspace=child(game,"Workspace","Workspace")
 local rep=child(game,"ReplicatedStorage");local assets=child(rep,"Assets");local survivors=child(assets,"Survivors")
 local modules=child(rep,"Modules");local statuses=child(modules,"StatusEffects");local misc=child(modules,"Misc")
 for _,name in {"Actors","Util","Statuses","Network","Sounds"}do child(modules,name,"ModuleScript")end
 for _,name in {"Maid","Trove"}do child(misc,name,"ModuleScript")end
 child(game,"ServerStorage")
 function game:GetService(name)
  if name=="RunService"then return {IsStudio=function()return true end,IsRunning=function()return false end}end
  if name=="ChangeHistoryService"then return {SetWaypoint=function()end}end
  return self:FindFirstChild(name)
 end
 return survivors,statuses
end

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

fresh()
local now=100
local os={clock=function()return now end}
function workspace:GetServerTimeNow()return now end
local vmt={}
local function v(x,y,z)return setmetatable({X=x,Y=y,Z=z},vmt)end
function vmt.__index(a,key)if key=="Magnitude"then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end end
function vmt.__add(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
function vmt.__sub(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
function vmt.__mul(a,b)return v(a.X*b,a.Y*b,a.Z*b)end
local cfm={}
local function cf(pos)return setmetatable({_cf=true,Position=pos,RightVector=v(1,0,0),UpVector=v(0,1,0),LookVector=v(0,0,-1)},cfm)end
function cfm.__index(a,key)
 if key=="GetComponents"then return function(self)return self.Position.X,self.Position.Y,self.Position.Z,1,0,0,0,1,0,0,0,1 end end
 if key=="Rotation"then local result=cf(v(0,0,0));result.LookVector=a.LookVector;return result end
 if key=="ToObjectSpace"then return function(self,other)return cf(other.Position-self.Position)end end
end
function cfm.__mul(a,b)
 local look=a.LookVector
 local pos=v(-look.Z*b.Position.X-look.X*b.Position.Z,b.Position.Y,look.X*b.Position.X-look.Z*b.Position.Z)
 local result=cf(a.Position+pos);result.LookVector=b.LookVector;return result
end
local Vector3={new=v}
local CFrame={new=function(x,y,z)return cf(type(x)=="table"and x or v(x or 0,y or 0,z or 0))end,lookAt=function(position,target)local result=cf(position);result.LookVector=target-position;return result end}
local RaycastParams={new=function()return {}end};local OverlapParams={new=function()return {}end}
local Enum={RaycastFilterType={Exclude=1},BulkMoveMode={FireCFrameChanged=1}}
function workspace:BulkMoveTo(parts,frames)for i,part in parts do part.CFrame=frames[i];part.Position=frames[i].Position end end
local Color3={new=function()return {}end}
function Methods:AddTag(name)self:SetAttribute("Tag_"..name,true)end
function Methods:IsDescendantOf(parent)local object=self.Parent;while object do if object==parent then return true end;object=object.Parent end;return false end
local cloneBase=Methods.Clone
function Methods:Clone()
 local result=cloneBase(self)
 if self.PrimaryPart then result.PrimaryPart=result:FindFirstChild(self.PrimaryPart.Name,true)end
 return result
end
function Methods:PivotTo(frame)
 self.PivotCalls=(self.PivotCalls or 0)+1
 local delta=frame.Position-self.PrimaryPart.CFrame.Position
 for _,part in self:GetDescendants()do if part:IsA("BasePart")then part.CFrame=CFrame.new(part.CFrame.Position+delta);part.Position=part.CFrame.Position end end
end
local players=child(workspace,"Players");local survivors=child(players,"Survivors");local killers=child(players,"Killers")
local map=child(workspace,"Map");child(map,"Ingame")
local floor=child(map,"Floor","Part");floor.Transparency=0
local blocked=false;local wall=false;local grounded=true
function workspace:Raycast(origin,direction)
 if direction.Y<0 then return grounded and {Position=v(origin.X,0,origin.Z),Normal=v(0,1,0),Instance=floor}or nil end
 return wall and {Instance=floor}or nil
end
function workspace:GetPartBoundsInBox()
 if blocked then local block=child(map,"Block","Part");block.Transparency=0;return {floor,block}end
 return {}
end
local heartbeat=signal()
local RunService={Heartbeat=heartbeat}
local Debris={AddItem=function()end}
local Actors={CurrentActors={},rewards={}}
function Actors:IncrementActorStats(player,data)table.insert(self.rewards,data)end
local Network={events={}}
function Network:FireClientConnection(player,name,kind,...)table.insert(self.events,{name=name,args={...}})end
function Network:FireAllClientConnection(name,kind,...)table.insert(self.events,{name=name,args={...}})end
local Util={}
function Util:CreateSpeedMultiplier(rig,value,name)local number=child(rig,name,"NumberValue");number.Value=value;return number end
function Util:LoadAnimationFromID()return nil end
function Util:RevealPlayerAuraTo()end
function Util:Heal(hum,value)hum.Health=math.min(hum.MaxHealth,hum.Health+value)end
local Statuses={calls={}}
function Statuses:ApplyStatus(rig,name,data)table.insert(self.calls,{rig=rig,name=name,data=data})end
local Sounds={Play=function()end}
local Rules=(function()
local Rules={}
function Rules.ActivityRemaining(last,now)return type(last)=="number"and math.max(0,10-(now-last))or 0 end
function Rules.EffectRadius(config,kind,count)
 local radius=config[kind=="Sentry"and "SentryDamageRadius"or "DispenserHealingRadius"]/2
 if kind=="Sentry"then radius=math.clamp(radius*(1-math.max(0,count-1)*config.SentryRangeReductionPercentage/100),config.SentryMinimumRange,radius)end
 return radius
end
function Rules.SlowLevel(config,builders)return builders>1 and config.SentryStackedSlownessLevel or config.SentrySlownessLevel end
function Rules.Points(kind,value)
 return math.ceil(math.clamp(kind=="Sentry"and value^.5*1.2 or value^.95*.35,0,20))
end
return Rules

end)()
local modules=game.ReplicatedStorage.Modules
modules.Actors=Actors;modules.Network=Network;modules.Util=Util;modules.Statuses=Statuses;modules.Sounds=Sounds
local getter=game.GetService
function game:GetService(name)if name=="RunService"then return RunService elseif name=="Debris"then return Debris end;return getter(self,name)end
local script={Parent={Rules=Rules}}
local function require(value)return value end
local TweenInfo={new=function()return {}end}
Enum.ExplosionType={NoCraters=1}
local TweenService={Create=function(_,object,info,props)return {Play=function()for key,value in props do object[key]=value end end}end}
local serviceGetter=game.GetService
function game:GetService(name)if name=="TweenService"then return TweenService elseif name=="Players"then return {GetPlayers=function()return {}end}end;return serviceGetter(self,name)end
local ss=child(game,"ServerScriptService");local server=child(ss,"Server");local systems=child(server,"Systems");local data=child(systems,"Data")
local tracker=child(data,"CombatStatistics","ModuleScript");function tracker:RecordDamage()end
function Methods:GetPlayingAnimationTracks()return {}end



local client=true
function RunService:IsClient()return client end
local originalNew=Instance.new
function Instance.new(class,parent)local object=originalNew(class,parent);object.Activated=signal();return object end
function Methods:WaitForChild(name)return assert(self:FindFirstChild(name))end
local player=Instance.new("Player");local gui=child(player,"PlayerGui")
local oldGetService=game.GetService
function game:GetService(name)if name=="Players"then return {LocalPlayer=player}end;return oldGetService(self,name)end
Enum.ZIndexBehavior={Sibling=1};Enum.Font={GothamBold=1};Enum.EasingStyle={Quad=1};Enum.EasingDirection={Out=1}
local UDim={new=function(scale,offset)return {Scale=scale,Offset=offset}end}
local UDim2={fromOffset=function(x,y)return {X=x,Y=y}end}
Color3.new=function(r,g,b)return {R=r,G=g,B=b}end
Color3.fromRGB=function(r,g,b)return Color3.new(r/255,g/255,b/255)end
local queue={};local task={delay=function(time,callback)table.insert(queue,{time,callback})end}
local debris={};function Debris:AddItem(object,time)table.insert(debris,{object,time})end
workspace.CurrentCamera=child(workspace,"Camera","Camera")
local Repair=(function()
local RunService=game:GetService("RunService")
local Repair={}
function Repair.CommandButton(menu)
 assert(RunService:IsClient(),"Command button is client-only")
 local player=game:GetService("Players").LocalPlayer
 local parent=player:WaitForChild("PlayerGui")
 local old=parent:FindFirstChild("FBCommandPanelButton")
 if old then old:Destroy()end
 local gui=Instance.new("ScreenGui")
 gui.Name="FBCommandPanelButton";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=10010;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local button=Instance.new("TextButton")
 button.Name="CommandPanel";button.Position=UDim2.fromOffset(166,8);button.Size=UDim2.fromOffset(142,44)
 button.BackgroundColor3=Color3.fromRGB(28,28,28);button.BorderSizePixel=0;button.Text="Command Panel";button.TextColor3=Color3.new(1,1,1)
 button.TextSize=14;button.Font=Enum.Font.GothamBold;button.AutoButtonColor=true;button.Active=true;button.Selectable=true
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,22);corner.Parent=button
 button.Parent=gui
 button.Activated:Connect(function()menu:ToggleMenu()end)
 gui.Parent=parent
 return gui
end
function Repair.ReducedRageTint(actor)
 if not RunService:IsClient()then return end
 local instances=actor.Instances
 local old=instances.ReducedRageTint
 if old then old:Destroy()end
 local effect=Instance.new("ColorCorrectionEffect")
 effect.Name="SlasherReducedRageTint";effect.TintColor=Color3.new(1,1,1);effect.Contrast=0;effect.Saturation=0;effect.Brightness=0;effect.Enabled=true
 effect.Parent=workspace.CurrentCamera or game:GetService("Lighting");instances.ReducedRageTint=effect
 local tween=game:GetService("TweenService")
 tween:Create(effect,TweenInfo.new(.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TintColor=Color3.fromRGB(255,220,220)}):Play()
 task.delay(1.25,function()
  if effect.Parent then tween:Create(effect,TweenInfo.new(.75,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TintColor=Color3.new(1,1,1)}):Play()end
 end)
 game:GetService("Debris"):AddItem(effect,2.1)
 return effect
end
return Repair

end)()
local menu={count=0};function menu:ToggleMenu()self.count+=1 end
local screen=Repair.CommandButton(menu);assert(screen.DisplayOrder==10010 and screen.ResetOnSpawn==false)
local button=screen.CommandPanel;assert(button.Active and button.Selectable)
button.Activated:Fire();button.Activated:Fire();assert(menu.count==2)
local nextScreen=Repair.CommandButton(menu);assert(not screen.Parent and nextScreen.Parent==gui)
local actor={Instances={}}
local effect=Repair.ReducedRageTint(actor)
assert(effect.Parent==workspace.CurrentCamera and effect.Enabled and effect.TintColor.R==1 and effect.TintColor.G<1)
assert(effect.Saturation==0 and effect.Brightness==0 and effect.Contrast==0)
assert(debris[1][1]==effect and debris[1][2]==2.1)
queue[1][2]();assert(effect.TintColor.G==1)
local second=Repair.ReducedRageTint(actor);assert(not effect.Parent and second.Parent)
second:Destroy();queue[#queue][2]()
client=false;assert(not pcall(Repair.CommandButton,menu))
print("PASS client UI helper: direct native Activated routing, reattachment, gentle camera tint/fade, removed effect and server guard")
