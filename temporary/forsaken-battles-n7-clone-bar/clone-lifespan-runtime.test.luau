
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



local originalNew=Instance.new
function Instance.new(class,parent)
 local object=originalNew(class,parent);object.Destroying=signal();object.Died=signal();object.AncestryChanged=signal();object.HealthChanged=signal()
 object.AbsolutePosition={X=0,Y=0};object.AbsoluteSize={X=1000,Y=800}
 return object
end
local attrSignals={}
function Methods:GetAttributeChangedSignal(key)
 attrSignals[self]=attrSignals[self]or {};attrSignals[self][key]=attrSignals[self][key]or signal();return attrSignals[self][key]
end
local originalSet=Methods.SetAttribute
function Methods:SetAttribute(key,value)
 local before=self:GetAttribute(key);originalSet(self,key,value)
 if before~=value and attrSignals[self]and attrSignals[self][key]then attrSignals[self][key]:Fire()end
end
local isBase=Methods.IsA
function Methods:IsA(name)if name=="GuiObject"then return self.ClassName=="Frame"or self.ClassName=="TextLabel"or self.ClassName=="ImageButton"end;return isBase(self,name)end
local oldDestroy=Methods.Destroy
function Methods:Destroy()if self.Destroying then self.Destroying:Fire()end;oldDestroy(self)end
local queue={};local task={delay=function(duration,callback)table.insert(queue,{duration=duration,callback=callback})end}
RunService.RenderStepped=signal();function RunService:IsClient()return true end
local ud=function(x,xo,y,yo)return {X={Scale=x,Offset=xo},Y={Scale=y,Offset=yo}}end
local UDim2={new=ud,fromScale=function(x,y)return ud(x,0,y,0)end}
local Vector2={new=function(x,y)return {X=x,Y=y}end}
Enum.Font={GothamBold=1};Color3.fromRGB=function()return {}end
local Support=(function()
local RunService=game:GetService("RunService")
local Support={}
function Support.CloneLifetime(config,mode)
 return mode=="cursor"and(config.CursorCloneLifetime or config.CloneLifetime*.5)or config.CloneLifetime
end
function Support.PulseReward(hits)
 local tier=math.clamp(math.floor(hits or 0),0,3)
 return tier*2,tier*13
end
function Support.SurvivorXP(amount,isSurvivor)return amount*(isSurvivor and 2 or 1)end
function Support.Remaining(endsAt,now)return type(endsAt)=="number"and math.max(0,endsAt-now)or 0 end
function Support.RecoveryFraction(remaining)return 1-(1-math.clamp(remaining,0,1))^2 end
function Support.TeleportReward(actor,oldPosition)
 local close=false
 local players=workspace:FindFirstChild("Players")
 local killers=players and players:FindFirstChild("Killers")
 if killers then
  for _,rig in killers:GetChildren()do
   local hum=rig:FindFirstChildOfClass("Humanoid")
   if hum and hum.Health>0 and rig.PrimaryPart and(rig.PrimaryPart.Position-oldPosition).Magnitude<=30 then close=true;break end
  end
 end
 require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(actor.Player,{Action=close and "Escaped from a Killer with c00lgui"or "Teleported with c00lgui",Money=3,EXP=30})
end
function Support.CloneTracker(actor,clone,duration)
 local rig=actor.Rig
 local serial=(rig:GetAttribute("N7CloneSerial")or 0)+1
 local deadline=workspace:GetServerTimeNow()+duration
 rig:SetAttribute("N7CloneSerial",serial)
 rig:SetAttribute("N7CloneDuration",duration)
 rig:SetAttribute("N7CloneEndsAt",deadline)
 local done=false
 local connections={}
 local function clear()
  if done then return end
  done=true
  for _,connection in connections do connection:Disconnect()end
  if rig.Parent and rig:GetAttribute("N7CloneSerial")==serial then
   rig:SetAttribute("N7CloneEndsAt",nil);rig:SetAttribute("N7CloneDuration",nil)
  end
 end
 local hum=clone:FindFirstChildOfClass("Humanoid")
 if hum then
  table.insert(connections,hum.Died:Connect(clear))
  table.insert(connections,hum.HealthChanged:Connect(function(health)if health<=0 then clear()end end))
 end
 table.insert(connections,clone.Destroying:Connect(clear))
 table.insert(connections,clone.AncestryChanged:Connect(function(_,parent)if not parent then clear()end end))
 table.insert(connections,rig.Destroying:Connect(clear))
 local ownerHum=rig:FindFirstChildOfClass("Humanoid")
 if ownerHum then table.insert(connections,ownerHum.Died:Connect(clear))end
 if not clone.Parent or(hum and hum.Health<=0)then clear()end
 task.delay(duration,clear)
 return clear
end
function Support.AttachHUD(character,ui,center,scriptRoot,sprinting)
 local connections={}
 local owned={center}
 local stamina=ui.Bars.Stamina
 local drain=stamina:FindFirstChild("Drain")
 local centralTemplate=scriptRoot:FindFirstChild("Drain")
 local central=centralTemplate and centralTemplate:Clone()
 if central then central.Name="StaminaRecoveryDrain";central.ZIndex=10000;central.Parent=center.Parent;table.insert(owned,central)end
 local smooth,previous,blend,phase=0,0,0,0
 local TweenService=game:GetService("TweenService")
 local function renderDrain(image,fraction,pulse)
  if not image then return end
  image.Visible=ui.Visible and sprinting.Stamina>(sprinting.MinStamina or 0)
  image.ImageTransparency=1-.65*pulse
  local base=image:FindFirstChildOfClass("UIGradient")
  local fill=image:FindFirstChild("Fill")
  local gradient=fill and fill:FindFirstChildOfClass("UIGradient")
  local edge=math.clamp(fraction,0,.999)
  local mask=fraction<=.001 and NumberSequence.new(1)or NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(edge,0),NumberSequenceKeypoint.new(edge,1),NumberSequenceKeypoint.new(1,1)})
  if base then base.Transparency=mask;base.Color=ColorSequence.new(Color3.new(1,1,1):Lerp(Color3.fromRGB(147,147,147),pulse))end
  if gradient then gradient.Transparency=mask;gradient.Color=ColorSequence.new(Color3.new(0,0,0):Lerp(Color3.new(1,1,1),pulse))end
 end
 local alive=true
 local function cleanup()
  if not alive then return end
  alive=false
  for _,connection in connections do connection:Disconnect()end
  for _,object in owned do object:Destroy()end
 end
 table.insert(connections,RunService.RenderStepped:Connect(function(dt)
  if not character.Parent or not ui.Parent then cleanup();return end
  local remaining=math.max(0,sprinting.timeUntilStaminaRecovers or 0)
  local increasing=remaining>0 and remaining>previous
  previous=remaining
  smooth+=(remaining-smooth)*math.min(dt*16,1)
  if increasing then phase+=dt;blend=(math.sin(phase*math.pi/.75-math.pi/2)+1)/2
  else blend=math.max(blend-dt/.75,0);phase=0 end
  local pulse=TweenService:GetValue(blend,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
  local fraction=Support.RecoveryFraction(smooth)
  if fraction<.01 then fraction=0 end
  renderDrain(drain,fraction,pulse)
  if central then
   central.Visible=ui.Visible and center.Visible and sprinting.Stamina>(sprinting.MinStamina or 0)
   central.Size=UDim2.fromScale(fraction/5,.005)
  end
  -- Clone lifespan is rendered independently by CloneLifetimeUI.
 end))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,ui.Destroying:Connect(cleanup))
 return cleanup
end
return Support

end)()
local UI=(function()
local RunService=game:GetService("RunService")
local UI={}
local attached=setmetatable({},{__mode="k"})
function UI.Attach(character)
 assert(RunService:IsClient(),"Clone lifespan UI is client-only")
 if attached[character]then return attached[character]end
 local player=game:GetService("Players").LocalPlayer
 local connections={}
 local alive=true
 local layer,bar,fill,label,screen
 local function destroyLayer()
  if layer then layer:Destroy()end
  layer,bar,fill,label,screen=nil,nil,nil,nil,nil
 end
 local function cleanup()
  if not alive then return end
  alive=false;attached[character]=nil
  for _,connection in connections do connection:Disconnect()end
  destroyLayer()
 end
 local function visible(object)
  while object and object~=player.PlayerGui do
   if object:IsA("GuiObject")and object.Visible==false then return false end
   if object:IsA("ScreenGui")and object.Enabled==false then return false end
   object=object.Parent
  end
  return object==player.PlayerGui
 end
 local function render()
  if not alive then return end
  if not character.Parent then cleanup();return end
  local deadline=character:GetAttribute("N7CloneEndsAt")
  local duration=character:GetAttribute("N7CloneDuration")
  local remaining=type(deadline)=="number"and math.max(0,deadline-workspace:GetServerTimeNow())or 0
  if remaining<=0 or type(duration)~="number"or duration<=0 then if bar then bar.Visible=false end;return end
  local gui=player:FindFirstChild("PlayerGui")
  local main=gui and gui:FindFirstChild("MainUI")
  local container=main and main:FindFirstChild("AbilityContainer",true)
  local button=container and container:FindFirstChild("Clone")
  local root=button
  while root and not root:IsA("ScreenGui")do root=root.Parent end
  if not button or not root or not visible(button)then if bar then bar.Visible=false end;return end
  if not layer or not layer.Parent or not bar or not bar.Parent or screen~=root then
   destroyLayer();screen=root
   layer=Instance.new("Frame");layer.Name="N7CloneLifetimeOverlay";layer.BackgroundTransparency=1;layer.BorderSizePixel=0;layer.Size=UDim2.fromScale(1,1);layer.Active=false;layer.ZIndex=10000;layer.Parent=root
   bar=Instance.new("Frame");bar.Name="CloneDurationTracker";bar.BackgroundTransparency=1;bar.AnchorPoint=Vector2.new(0,1);bar.ZIndex=10001;bar.Parent=layer
   local track=Instance.new("Frame");track.Name="LifespanBar";track.BorderSizePixel=0;track.BackgroundColor3=Color3.fromRGB(35,35,35);track.Position=UDim2.fromScale(0,.72);track.Size=UDim2.fromScale(1,.28);track.ZIndex=10001;track.Parent=bar
   fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(240,240,240);fill.Size=UDim2.fromScale(1,1);fill.ZIndex=10002;fill.Parent=track
   label=Instance.new("TextLabel");label.Name="Remaining";label.BackgroundTransparency=1;label.Size=UDim2.fromScale(1,.72);label.Font=Enum.Font.GothamBold;label.TextSize=13;label.TextColor3=Color3.new(1,1,1);label.TextStrokeTransparency=.2;label.ZIndex=10003;label.Parent=bar
  end
  local origin=layer.AbsolutePosition;local size=layer.AbsoluteSize
  local position=button.AbsolutePosition;local buttonSize=button.AbsoluteSize
  if size.X<=0 or size.Y<=0 or buttonSize.X<=0 then bar.Visible=false;return end
  bar.Position=UDim2.fromScale((position.X-origin.X)/size.X,(position.Y-origin.Y-4)/size.Y)
  bar.Size=UDim2.fromScale(buttonSize.X/size.X,22/size.Y)
  fill.Size=UDim2.fromScale(math.clamp(remaining/duration,0,1),1)
  label.Text=string.format("%.1fs",remaining);bar.Visible=true
 end
 attached[character]=cleanup
 table.insert(connections,RunService.RenderStepped:Connect(render))
 table.insert(connections,character:GetAttributeChangedSignal("N7CloneEndsAt"):Connect(render))
 table.insert(connections,character:GetAttributeChangedSignal("N7CloneDuration"):Connect(render))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,character.AncestryChanged:Connect(function(_,parent)if not parent then cleanup()end end))
 local hum=character:FindFirstChildOfClass("Humanoid")
 if hum then
  table.insert(connections,hum.Died:Connect(cleanup))
  table.insert(connections,hum.HealthChanged:Connect(function(health)if health<=0 then cleanup()end end))
  if hum.Health<=0 then cleanup();return cleanup end
 end
 render()
 return cleanup
end
return UI

end)()

local playerService={LocalPlayer=Instance.new("Player")}
local getter=game.GetService
function game:GetService(name)if name=="Players"then return playerService end;return getter(self,name)end
local player=playerService.LocalPlayer;local playerGui=child(player,"PlayerGui")
local main=child(playerGui,"MainUI","ScreenGui");main.Enabled=true
local container=child(main,"AbilityContainer","Frame");container.Visible=true;container.ClipsDescendants=true
local button=child(container,"Clone","ImageButton");button.Visible=true;button.ClipsDescendants=true
button.AbsolutePosition={X=850,Y=680};button.AbsoluteSize={X=70,Y=70}
local owner=child(survivors,"007n7","Model");local hum=child(owner,"Humanoid","Humanoid");hum.Health=100
local cleanup=UI.Attach(owner);assert(UI.Attach(owner)==cleanup and RunService.RenderStepped:Count()==1)
local function clone()
 local model=child(map,"Clone","Model");local h=child(model,"Humanoid","Humanoid");h.Health=100;return model,h
end
assert(Support.CloneLifetime({CloneLifetime=10,CursorCloneLifetime=5},"cursor")==5)
assert(Support.CloneLifetime({CloneLifetime=10},"aimless")==10)
local model,cloneHum=clone();local clear=Support.CloneTracker({Rig=owner},model,10)
RunService.RenderStepped:Fire(.016)
local layer=assert(main:FindFirstChild("N7CloneLifetimeOverlay"));local bar=layer.CloneDurationTracker
assert(layer.Parent==main and not container:FindFirstChild("CloneDurationTracker"),"bar remains inside clipped icon/container")
assert(bar.Visible and bar.Remaining.Text=="10.0s"and bar.LifespanBar.Fill.Size.X.Scale==1)
assert(bar.Position.X.Scale==.85 and math.abs(bar.Position.Y.Scale-.845)<1e-8 and bar.Size.X.Scale==.07)
now+=5;RunService.RenderStepped:Fire(.016);assert(bar.Remaining.Text=="5.0s"and bar.LifespanBar.Fill.Size.X.Scale==.5)
cloneHum.HealthChanged:Fire(0);assert(not bar.Visible and not owner:GetAttribute("N7CloneEndsAt"))
assert(cloneHum.Died:Count()==0 and cloneHum.HealthChanged:Count()==0 and model.AncestryChanged:Count()==0)
-- Cursor 5s, death before timeout, and a delayed old callback must not clear the replacement.
model,cloneHum=clone();Support.CloneTracker({Rig=owner},model,5);RunService.RenderStepped:Fire(.016)
assert(bar.Remaining.Text=="5.0s"and bar.LifespanBar.Fill.Size.X.Scale==1)
now+=2.5;RunService.RenderStepped:Fire(.016);assert(bar.Remaining.Text=="2.5s"and bar.LifespanBar.Fill.Size.X.Scale==.5)
local stale=queue[#queue].callback
local nextModel,nextHum=clone();Support.CloneTracker({Rig=owner},nextModel,5)
local serial=owner:GetAttribute("N7CloneSerial");cloneHum.Died:Fire();stale()
assert(owner:GetAttribute("N7CloneSerial")==serial and owner:GetAttribute("N7CloneEndsAt"))
nextHum.Died:Fire();assert(not bar.Visible)
-- Removal without Died, expiration, recreated button/container, screen resize and hidden UI.
model,cloneHum=clone();Support.CloneTracker({Rig=owner},model,10);model.Parent=nil;model.AncestryChanged:Fire(model,nil);assert(not bar.Visible)
model,cloneHum=clone();Support.CloneTracker({Rig=owner},model,10)
button.AbsolutePosition={X=400,Y=600};button.AbsoluteSize={X=100,Y=80};layer.AbsolutePosition={X=20,Y=30};layer.AbsoluteSize={X=800,Y=600}
RunService.RenderStepped:Fire(.016)
assert(math.abs(bar.Position.X.Scale-.475)<1e-8 and math.abs(bar.Position.Y.Scale-566/600)<1e-8 and bar.Size.X.Scale==.125)
main.Enabled=false;RunService.RenderStepped:Fire(.016);assert(not bar.Visible)
main.Enabled=true;button.Visible=false;RunService.RenderStepped:Fire(.016);assert(not bar.Visible)
button.Visible=true;container:Destroy();RunService.RenderStepped:Fire(.016);assert(not bar.Visible)
container=child(main,"AbilityContainer","Frame");button=child(container,"Clone","ImageButton");button.Visible=true
RunService.RenderStepped:Fire(.016);assert(bar.Visible)
now+=10;RunService.RenderStepped:Fire(.016);assert(not bar.Visible)
queue[#queue].callback();assert(not owner:GetAttribute("N7CloneEndsAt"))
-- Owner death removes bar/render hooks. Attaching a fresh HUD cannot duplicate handlers.
hum.HealthChanged:Fire(0);assert(not layer.Parent and RunService.RenderStepped:Count()==0)
cleanup();assert(RunService.RenderStepped:Count()==0)
print("PASS integrated tracker/UI: real MainUI path, unclipped overlay, 10s/5s full/half, zero-health/Died/removal/timeout, serial races, UI rebuild/visibility/layout and owner cleanup")
