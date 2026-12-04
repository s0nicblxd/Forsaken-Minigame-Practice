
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

local now=0
local queue={}
local task={}
local function schedule(delay,thread,args)table.insert(queue,{at=now+delay,thread=thread,args=args or {}})end
function task.spawn(fn,...)local thread=type(fn)=="thread"and fn or coroutine.create(fn);schedule(0,thread,table.pack(...));return thread end
function task.delay(delay,fn,...)local thread=coroutine.create(fn);schedule(delay,thread,table.pack(...));return thread end
function task.wait(delay)return coroutine.yield(delay or .03)end
local function advance(duration)
 local finish=now+duration
 local count=0
 while true do
  local selected,index
  for i,item in ipairs(queue)do if item.at<=finish and(not selected or item.at<selected.at)then selected,index=item,i end end
  if not selected then break end
  table.remove(queue,index);now=selected.at;count+=1;assert(count<10000,"Scheduler overflow")
  local ok,delay=coroutine.resume(selected.thread,table.unpack(selected.args,1,selected.args.n or #selected.args))
  assert(ok,tostring(delay))
  if coroutine.status(selected.thread)~="dead"then schedule(delay,selected.thread)end
 end
 now=finish
end
function Methods:GetServerTimeNow()return now end
local os={clock=function()return now end,time=function()return 1234 end}
function vmt.__mul(a,b)if type(a)=="number"then return vec(a*b.X,a*b.Y,a*b.Z)end;return vec(a.X*b,a.Y*b,a.Z*b)end
function vmt.__index(a,k)if k=="Unit"then return vec(a.X/a.Magnitude,a.Y/a.Magnitude,a.Z/a.Magnitude)end end
local previousTypeof=typeof
typeof=function(value)if type(value)=="table"and getmetatable(value)==vmt then return "Vector3"end;return previousTypeof(value)end
local cfmt={}
function CFrame.new(x,y,z)local position=type(x)=="table"and x or vec(x or 0,y or 0,z or 0);return setmetatable({Position=position},cfmt)end
function CFrame.lookAt(position,_)return CFrame.new(position)end
function cfmt.__mul(a,b)return CFrame.new(a.Position+b.Position)end
local oldNew=Instance.new
function Instance.new(class,parent)
 local object=oldNew(class)
 for _,key in ipairs({"Destroying","Died","Running","ChildAdded","Changed","CharacterRemoving"})do object[key]=signal()end
 if class=="Part"then object.Position=vec(0,0,0);object.CFrame=CFrame.new(0,0,0)end
 if parent then object.Parent=parent end
 return object
end
function Methods:IsDescendantOf(other)local node=self.Parent;while node do if node==other then return true end;node=node.Parent end;return false end
function Methods:GetAttributes()return table.clone(self._attrs)end
function Methods:GetPivot()return self.PrimaryPart.CFrame end
function Methods:MoveTo(position)self.MoveTarget=position end
function Methods:SetStateEnabled()end
function Methods:Destroy()
 if self.Destroyed or self.DestroyingNow then return end
 self.DestroyingNow=true
 self.Destroying:Fire()
 self.Parent=nil;self.Destroyed=true
 for _,child in ipairs(self:GetChildren())do child:Destroy()end
end
function Methods:Clone()
 local remap={}
 local function copyObject(old)
  local new=Instance.new(old.ClassName);remap[old]=new
  for key,value in pairs(old._props)do if not(type(value)=="table"and value.Connect)and key~="PrimaryPart"then new[key]=value end end
  new._attrs=copy(old._attrs);new._tags=copy(old._tags)
  for _,child in ipairs(old:GetChildren())do copyObject(child).Parent=new end
  return new
 end
 local result=copyObject(self)
 for old,new in pairs(remap)do if old.PrimaryPart then new.PrimaryPart=remap[old.PrimaryPart]end end
 return result
end
local tracks={}
function Methods:GetPlayingAnimationTracks()return {}end
function Methods:LoadAnimation(animation)
 local track={Looped=false,IsPlaying=false,id=animation.AnimationId}
 function track:Play(_,_,speed)self.IsPlaying=true;self.speed=speed end
 function track:Stop()self.IsPlaying=false end
 function track:Destroy()self.destroyed=true end
 table.insert(tracks,track);return track
end
local roleFolder=put("Workspace/Players")
local survivors=put("Workspace/Players/Survivors")
local killers=put("Workspace/Players/Killers")
local ingame=put("Workspace/Map/Ingame")
local rep=put("ReplicatedStorage")
for _,name in ipairs({"Network","Actors","Util","SimplePath","Statuses","Hitboxes"})do put("ReplicatedStorage/Modules/"..name,"ModuleScript")end
local ckConfig=put("ReplicatedStorage/Assets/Killers/c00lkidd/Config","ModuleScript")
local heartbeat=signal()
local run={IsServer=function()return true end,IsClient=function()return false end,Heartbeat=heartbeat}
function game:GetService(name)if name=="RunService"then return run end;return self:FindFirstChild(name)end
local actors={CurrentActors={}}
local remotes={}
local network={SetConnection=function(_,name,_,fn)remotes[name]=fn end}
local statuses={}
local statusModule={ApplyStatus=function(_,rig,name,data)table.insert(statuses,{rig=rig,name=name,data=data})end}
local util={FixCharacter=function()end,AddHitboxes=function()end}
local paths={}
local simplePath={new=function(rig)
 local path={rig=rig}
 function path:Run(goal)self.goal=goal end
 function path:Stop()self.stopped=true end
 function path:Destroy()self.destroyed=true end
 table.insert(paths,path);return path
end}
local hits={}
local lineClear=true
local hitboxes={LineOfSight=function()return lineClear end,CreateHitbox=function(_,rig,params)
 local h={rig=rig,params=params};function h:Cancel()self.cancelled=true end;table.insert(hits,h);return h
end}
local clockNative=os.clock
local Rules=(function()
local Rules = {}
Rules.Modes = {"Closest", "Defend", "Custom"}
Rules.Health = 30
Rules.Speed = 24
Rules.Damage = 10
Rules.Cooldown = 1.8
Rules.Windup = .25
Rules.Linger = .3
Rules.AttackRange = 5
Rules.EngageRange = 16
Rules.LeashRange = 24
function Rules.Lifetime(count, custom)
    local penalty = math.min(.4, math.max(0, count - 1) * .1)
    return (custom and 5 or 10) * (1 - penalty)
end
function Rules.Deadline(previous, proposed)
    return previous and math.min(previous, proposed) or proposed
end
function Rules.CanDamageTarget(owner, victim)
    return victim ~= owner and victim ~= nil
end
function Rules.AnimationSpeed(nativeWindup)
    return math.max(.01, tonumber(nativeWindup) or .1) / Rules.Windup
end
function Rules.Choose(mode, current, candidates, ownerPosition, clonePosition)
    if mode == "Custom" then
        for _, rig in ipairs(candidates) do if rig == current then return rig end end
        return nil
    end
    if mode == "Defend" and current then
        for _, rig in ipairs(candidates) do
            if rig == current and (rig.PrimaryPart.Position - ownerPosition).Magnitude <= Rules.LeashRange then return rig end
        end
    end
    local nearest, distance
    for _, rig in ipairs(candidates) do
        local ownerDistance = (rig.PrimaryPart.Position - ownerPosition).Magnitude
        local targetDistance = (rig.PrimaryPart.Position - clonePosition).Magnitude
        if (mode ~= "Defend" or ownerDistance <= Rules.EngageRange) and (not distance or targetDistance < distance) then
            nearest, distance = rig, targetDistance
        end
    end
    return nearest
end
return Rules

end)()

assert(Rules.Lifetime(1,false)==10 and Rules.Lifetime(1,true)==5)
for count=2,10 do assert(math.abs(Rules.Lifetime(count,false)-10*(1-math.min(.4,(count-1)*.1)))<1e-8)end
assert(Rules.Deadline(5,10)==5 and Rules.Deadline(nil,10)==10 and Rules.AnimationSpeed(.1)==.4)
local owner=vec(0,0,0)
local function target(x)return {PrimaryPart={Position=vec(x,0,0)}}end
local close,far=target(10),target(40)
assert(Rules.Choose("Closest",nil,{far,close},owner,owner)==close)
assert(Rules.Choose("Custom",far,{far,close},owner,owner)==far)
assert(Rules.Choose("Defend",nil,{far},owner,owner)==nil)
move=nil
local current=target(23)
assert(Rules.Choose("Defend",current,{current,close},owner,owner)==current)
current.PrimaryPart.Position=vec(25,0,0)
assert(Rules.Choose("Defend",current,{current,close},owner,owner)==close)
local survivorFolder=put("Workspace/Players/Survivors")
local killerFolder=put("Workspace/Players/Killers")
local survivor=child(survivorFolder,"Survivor","Model")
local killer=child(killerFolder,"Killer","Model")
local clone=child(workspace,"Clone","Model");clone:SetAttribute("N7CombatClone",true)
local other=child(workspace,"Other","Model")
local damageRules=(function()
-- Both damage routes call this once, before victim resistance is applied.
local DamageRules={}
function DamageRules.ScaleDamage(source,damage)
 if not source then return damage end
 if source:IsA("Player") then source=source.Character end
 if not source then return damage end
 local reduction=tonumber(source:GetAttribute("WeaknessNerf")) or 0
 return damage*math.clamp(1-reduction/100,0,1)
end
local fbmN7ScaleDamage = DamageRules.ScaleDamage
function DamageRules.ScaleDamage(source, damage, target)
    local result = fbmN7ScaleDamage(source, damage)
    if source and source:IsA("Player") then source = source.Character end
    if target and target:IsA("Humanoid") then target = target.Parent end
    local players = workspace:FindFirstChild("Players")
    local survivors = players and players:FindFirstChild("Survivors")
    if target and target:GetAttribute("N7CombatClone") and survivors and source and source.Parent == survivors then return result * 2 end
    return result
end
return DamageRules

end)()
assert(damageRules.ScaleDamage(survivor,10,clone)==20)
assert(damageRules.ScaleDamage(killer,10,clone)==10)
assert(damageRules.ScaleDamage(survivor,10,other)==10)
survivor:SetAttribute("WeaknessNerf",20)
assert(damageRules.ScaleDamage(survivor,10,clone)==16)
local player=child(game,"Player","Player");player.Character=survivor
assert(damageRules.ScaleDamage(player,10,clone)==16)
print("PASS rules/damage: stack cap, deadlines, .4x animation, closest/custom/defend leash, only survivor-to-clone damage doubled, Weakness preserved")
