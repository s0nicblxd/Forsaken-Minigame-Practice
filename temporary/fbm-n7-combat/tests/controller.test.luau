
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
local script=Instance.new("ModuleScript");script.Rules=Instance.new("ModuleScript")
local function require(module)
 if module==script.Rules then return Rules end
 if module==ckConfig then return {PunchWindup=.1,Animations={Attack="rbxassetid://uploaded-punch"}}end
 local mapping={Actors=actors,Network=network,Util=util,SimplePath=simplePath,Statuses=statusModule,Hitboxes=hitboxes}
 return assert(mapping[module.Name],module.Name)
end
Enum.AnimationPriority={Action="Action",Idle="Idle",Movement="Movement"}
local warnings={}
local function warn(message)table.insert(warnings,message)end
local nextUser=100
local function makeRig(name,team,position)
 local rig=child(team,name,"Model");rig.Archivable=true
 local root=child(rig,"HumanoidRootPart","Part");root.Position=position;root.CFrame=CFrame.new(position);rig.PrimaryPart=root
 local hum=child(rig,"Humanoid","Humanoid")
 return rig,hum
end
local function makeActor()
 nextUser+=1
 local player=child(players,"Owner"..nextUser,"Player");player.UserId=nextUser
 local rig,hum=makeRig("007n7",survivors,vec(0,0,0));player.Character=rig
 local a={Rig=rig,Player=player,ActorName="007n7",Config={Animations={Idle="rbxassetid://idle",Run="rbxassetid://run"},InvisibilityTime=5,CloneAbilitiesDisabledTime=3}}
 actors.CurrentActors[player]=a
 return a,hum
end
local Controller=(function()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Rules = require(script.Rules)
local Network = require(ReplicatedStorage.Modules.Network)
local Controller = {}
local owners = setmetatable({}, {__mode = "k"})
local clients = setmetatable({}, {__mode = "k"})
local function living(rig)
    if not rig or not rig.Parent or rig:HasTag("Ghost") then return false end
    local humanoid = rig:FindFirstChildOfClass("Humanoid")
    return humanoid and humanoid.Health > 0 and rig.PrimaryPart and rig:IsDescendantOf(workspace)
end
local function playable(rig)
    local folder = workspace:FindFirstChild("Players")
    return living(rig) and folder and (rig.Parent == folder:FindFirstChild("Survivors") or rig.Parent == folder:FindFirstChild("Killers"))
end
local function candidates(owner)
    local result = {}
    local folder = workspace:FindFirstChild("Players")
    if folder then
        for _, role in ipairs({"Survivors", "Killers"}) do
            local team = folder:FindFirstChild(role)
            if team then
                for _, rig in ipairs(team:GetChildren()) do
                    if rig:IsA("Model") and playable(rig) and Rules.CanDamageTarget(owner, rig) and not rig:GetAttribute("N7CombatClone") then table.insert(result, rig) end
                end
            end
        end
    end
    return result
end
local function countN7(owner)
    local seen = {[owner] = true}
    local actors = require(ReplicatedStorage.Modules.Actors)
    for _, actor in pairs(actors.CurrentActors) do
        if actor.ActorName == "007n7" and playable(actor.Rig) then seen[actor.Rig] = true end
    end
    local folder = workspace:FindFirstChild("Players")
    local survivors = folder and folder:FindFirstChild("Survivors")
    if survivors then
        for _, rig in ipairs(survivors:GetChildren()) do
            if playable(rig) and (rig.Name == "007n7" or rig:GetAttribute("ActorDisplayName") == "007n7") then seen[rig] = true end
        end
    end
    local count = 0
    for _ in pairs(seen) do count += 1 end
    return count
end
local function connect(state, signal, callback)
    table.insert(state.connections, signal:Connect(callback))
end
local function disconnect(state)
    for _, link in ipairs(state.connections) do link:Disconnect() end
    table.clear(state.connections)
end
local function syncTimer(state)
    if state.closed or not state.ownerRig.Parent then return end
    local clone = state.clone
    state.ownerRig:SetAttribute("N7CloneEndsAt", clone and clone.deadline or nil)
    state.ownerRig:SetAttribute("N7CloneDuration", clone and clone.duration or nil)
end
local function stopPath(clone)
    if clone.pathRunning then pcall(function() clone.path:Stop() end);clone.pathRunning = false end
    if clone.rig.Parent then clone.humanoid:MoveTo(clone.rig.PrimaryPart.Position) end
end
local function removeClone(state, skipDestroy)
    local clone = state.clone
    if not clone then return end
    state.clone = nil
    clone.closed = true
    clone.generation += 1
    disconnect(clone)
    if clone.hitbox then clone.hitbox:Cancel();clone.hitbox = nil end
    if clone.path then pcall(function() clone.path:Destroy() end) end
    for _, track in pairs(clone.tracks) do pcall(function() track:Stop(0);track:Destroy() end) end
    if not skipDestroy and clone.rig.Parent then clone.rig:Destroy() end
    syncTimer(state)
end
local function cleanup(state)
    if state.closed then return end
    state.closed = true
    disconnect(state)
    removeClone(state)
    local rig = state.ownerRig
    if rig and rig.Parent then
        rig:SetAttribute("N7CloneEndsAt", nil)
        rig:SetAttribute("N7CloneDuration", nil)
        rig:SetAttribute("N7CloneMode", nil)
    end
    if state.targetValue and state.targetValue.Parent then state.targetValue:Destroy() end
    if owners[state.actor.Player] == state then owners[state.actor.Player] = nil end
end
local function setDeadline(state, deadline, duration)
    local clone = state.clone
    if not clone then return end
    if not clone.deadline or deadline < clone.deadline then
        clone.deadline = Rules.Deadline(clone.deadline, deadline)
        clone.duration = duration
        syncTimer(state)
    end
end
local function setMode(state, index)
    state.modeIndex = index
    state.mode = Rules.Modes[index]
    state.ownerRig:SetAttribute("N7CloneMode", state.mode)
    if state.clone then
        state.clone.target = nil
        if state.mode ~= "Custom" then
            local duration = Rules.Lifetime(state.clone.n7Count, false)
            setDeadline(state, state.clone.born + duration, duration)
        elseif state.clone.attemptedAt then
            local duration = Rules.Lifetime(state.clone.n7Count, true)
            setDeadline(state, state.clone.attemptedAt + duration, duration)
        end
    end
end
local function serverCreate(actor)
    local old = owners[actor.Player]
    if old then cleanup(old) end
    local state = {actor = actor, ownerRig = actor.Rig, connections = {}, closed = false, modeIndex = 1, mode = "Closest", lastSelection = -math.huge}
    owners[actor.Player] = state
    local oldTarget = actor.Rig:FindFirstChild("N7CombatTarget")
    if oldTarget then oldTarget:Destroy() end
    state.targetValue = Instance.new("ObjectValue")
    state.targetValue.Name = "N7CombatTarget"
    state.targetValue.Parent = actor.Rig
    setMode(state, 1)
    syncTimer(state)
    local function finish() cleanup(state) end
    connect(state, actor.Rig.Destroying, finish)
    connect(state, actor.Rig.AncestryChanged, function() if actor.Rig ~= state.ownerRig or not playable(state.ownerRig) then finish() end end)
    local humanoid = actor.Rig:FindFirstChildOfClass("Humanoid")
    if humanoid then connect(state, humanoid.Died, finish) end
    if actor.Player and actor.Player:IsA("Player") then
        connect(state, actor.Player.CharacterRemoving, function(rig) if rig == state.ownerRig then finish() end end)
        connect(state, Players.PlayerRemoving, function(player) if player == actor.Player then finish() end end)
    end
end
local function finiteVector(value)
    return typeof(value) == "Vector3" and value.X == value.X and value.Y == value.Y and value.Z == value.Z and math.abs(value.X) < 1e7 and math.abs(value.Y) < 1e7 and math.abs(value.Z) < 1e7
end
local function rayParameters(state)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = {state.actor.Rig}
    if state.clone then table.insert(exclude, state.clone.rig) end
    local hitboxes = workspace:FindFirstChild("Hitboxes")
    if hitboxes then table.insert(exclude, hitboxes) end
    params.FilterDescendantsInstances = exclude
    return params
end
if RunService:IsServer() then
    Network:SetConnection("N7CombatSelect", "REMOTE_EVENT", function(player, origin, direction)
        local state = owners[player]
        if not state or state.closed or state.mode ~= "Custom" or state.actor.Rig ~= state.ownerRig or not playable(state.ownerRig) or player.Character ~= state.actor.Rig then return end
        local now = os.clock()
        if now - state.lastSelection < .1 then return end
        state.lastSelection = now
        if not finiteVector(origin) or not finiteVector(direction) or direction.Magnitude < .01 or direction.Magnitude > 5001 then return end
        if (origin - state.actor.Rig.PrimaryPart.Position).Magnitude > 128 then return end
        local result = workspace:Raycast(origin, direction.Unit * 5000, rayParameters(state))
        local hit = result and result.Instance
        local target
        while hit and hit ~= workspace do
            if hit:IsA("Model") and playable(hit) then target = hit;break end
            hit = hit.Parent
        end
        if target and target ~= state.actor.Rig and not target:GetAttribute("N7CombatClone") then
            state.targetValue.Value = target
            if state.clone then state.clone.target = target end
        end
    end)
end
local function lineOfSight(clone, target)
    return require(ReplicatedStorage.Modules.Hitboxes):LineOfSight(clone.rig.PrimaryPart.Position, target)
end
local function blocked(clone)
    for _, name in ipairs({"Stunned", "AbilitiesDisabled", "Helpless", "HelplessLevel"}) do
        local value = clone.rig:GetAttribute(name)
        if value == true or (type(value) == "number" and value > 0) then return true end
    end
    return false
end
local function attack(state, target)
    local clone = state.clone
    if not clone or clone.closed or blocked(clone) then return end
    local now = workspace:GetServerTimeNow()
    if now < clone.nextAttack then return end
    clone.nextAttack = now + Rules.Cooldown
    clone.attacking = true
    clone.generation += 1
    local generation = clone.generation
    if not clone.attemptedAt then clone.attemptedAt = now end
    if state.mode == "Custom" then
        local duration = Rules.Lifetime(clone.n7Count, true)
        setDeadline(state, clone.attemptedAt + duration, duration)
    end
    stopPath(clone)
    local root = clone.rig.PrimaryPart
    local look = Vector3.new(target.PrimaryPart.Position.X, root.Position.Y, target.PrimaryPart.Position.Z)
    if (look - root.Position).Magnitude > .01 then root.CFrame = CFrame.lookAt(root.Position, look) end
    local track = clone.tracks.Attack
    if track then track:Play(.03, 1, clone.attackSpeed) end
    task.delay(Rules.Windup, function()
        if state.closed or clone.closed or state.clone ~= clone or generation ~= clone.generation or not living(clone.rig) then return end
        if not playable(target) or clone.target ~= target or blocked(clone) or not lineOfSight(clone, target) then clone.attacking = false;return end
        clone.hitbox = require(ReplicatedStorage.Modules.Hitboxes):CreateHitbox(clone.rig, {
            Size = Vector3.new(4, 5, 5), CFrameOffset = CFrame.new(0, 0, -2.5),
            Damage = Rules.Damage, Time = Rules.Linger, AbilityType = "MainAbility",
            FriendlyFire = true, HitMultiple = false, ExecuteOnKill = false,
            ExcludeChars = {state.actor.Rig}, Target = target,
            HitFilter = function(victim)
                return not clone.closed and not state.closed and playable(victim) and victim == target and victim ~= state.actor.Rig
            end,

        })
        task.delay(Rules.Linger, function()
            if clone.closed then return end
            clone.hitbox = nil
            clone.attacking = false
        end)
    end)
end
local function loadTrack(animator, id, looped, priority)
    if type(id) ~= "string" or id == "" then return end
    local animation = Instance.new("Animation")
    animation.AnimationId = id
    local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
    animation:Destroy()
    if ok then track.Looped = looped;track.Priority = priority;return track end
end
local function tickClone(state)
    local clone = state.clone
    if not clone or clone.closed then return end
    if state.closed then removeClone(state);return end
    if state.ownerRig ~= state.actor.Rig or not playable(state.ownerRig) then cleanup(state);return end
    if not living(clone.rig) or (clone.deadline and workspace:GetServerTimeNow() >= clone.deadline) then removeClone(state);return end
    local multiplier = 1
    local speeds = clone.rig:FindFirstChild("SpeedMultipliers")
    if speeds then
        for _, value in ipairs(speeds:GetChildren()) do
            if value:IsA("NumberValue") then multiplier *= math.max(0, value.Value) end
        end
    end
    clone.humanoid.WalkSpeed = blocked(clone) and 0 or Rules.Speed * multiplier
    if not playable(state.targetValue.Value) then state.targetValue.Value = nil end
    local ownerRoot = state.actor.Rig.PrimaryPart
    local target = Rules.Choose(state.mode, state.mode == "Custom" and state.targetValue.Value or clone.target, candidates(state.actor.Rig), ownerRoot.Position, clone.rig.PrimaryPart.Position)
    if state.mode == "Defend" and (clone.rig.PrimaryPart.Position - ownerRoot.Position).Magnitude > Rules.LeashRange then target = nil end
    clone.target = target
    if clone.attacking then return end
    if blocked(clone) then stopPath(clone);return end
    if target and (target.PrimaryPart.Position - clone.rig.PrimaryPart.Position).Magnitude <= Rules.AttackRange and lineOfSight(clone, target) then attack(state, target);return end
    local goal = target and target.PrimaryPart.Position or (state.mode == "Defend" and (ownerRoot.CFrame * CFrame.new(0, 0, 5)).Position or nil)
    if not goal or (goal - clone.rig.PrimaryPart.Position).Magnitude <= (target and 2 or 2.5) then stopPath(clone);return end
    if not clone.pathBusy and os.clock() >= clone.nextPath then
        clone.nextPath = os.clock() + .5
        clone.pathBusy = true
        task.spawn(function()
            if not clone.closed then
                clone.pathRunning = true
                pcall(function() clone.path:Run(goal) end)
            end
            clone.pathBusy = false
        end)
    end
end
local function serverClone(actor)
    local state = owners[actor.Player]
    if not state or state.closed or state.ownerRig ~= actor.Rig or not playable(actor.Rig) then return end
    removeClone(state)
    local util = require(ReplicatedStorage.Modules.Util)
    local originalArchivable = actor.Rig.Archivable
    actor.Rig.Archivable = true
    local ok, rig = pcall(function() return actor.Rig:Clone() end)
    actor.Rig.Archivable = originalArchivable
    if not ok or not rig then return end
    for _, tag in ipairs(rig:GetTags()) do rig:RemoveTag(tag) end
    for attribute in pairs(rig:GetAttributes()) do rig:SetAttribute(attribute, nil) end
    for _, item in ipairs(rig:GetDescendants()) do
        if item:IsA("Script") or item:IsA("LocalScript") or item:IsA("ForceField") or item:IsA("Highlight") or item.Name == "N7CombatTarget" or item:IsA("BillboardGui") then item:Destroy() end
    end
    for _, name in ipairs({"SpeedMultipliers", "ResistanceMultipliers"}) do
        local folder = rig:FindFirstChild(name)
        if folder then folder:ClearAllChildren() else folder = Instance.new("Folder");folder.Name = name;folder.Parent = rig end
    end
    local humanoid = rig:FindFirstChildOfClass("Humanoid")
    local root = rig.PrimaryPart or rig:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then rig:Destroy();return end
    rig.PrimaryPart = root
    rig.Name = "007n7Clone"
    rig:SetAttribute("N7CombatClone", true)
    rig:SetAttribute("N7CloneOwner", actor.Player.UserId)
    rig:SetAttribute("OwnerName", actor.Player.Name)
    rig:SetAttribute("Team", "Survivors")
    rig:SetAttribute("HitboxPriority", 1)
    rig:AddTag("SimulateSurvivor")
    humanoid.MaxHealth = Rules.Health
    humanoid.Health = Rules.Health
    humanoid.WalkSpeed = Rules.Speed
    humanoid.PlatformStand = false
    humanoid.AutoRotate = true
    humanoid.BreakJointsOnDeath = false
    humanoid:SetAttribute("Overheal", nil)
    util:FixCharacter(rig, "Survivors")
    util:AddHitboxes(rig, "Survivors")
    local map = workspace:FindFirstChild("Map")
    local ingame = map and map:FindFirstChild("Ingame")
    if not ingame then rig:Destroy();return end
    local ownerValue = Instance.new("ObjectValue")
    ownerValue.Name = "N7CombatOwner"
    ownerValue.Value = actor.Rig
    ownerValue.Parent = rig
    local noCollision = Instance.new("Folder")
    noCollision.Name = "N7OwnerNoCollision"
    noCollision.Parent = rig
    for _, part in ipairs(rig:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            for _, ownerPart in ipairs(actor.Rig:GetDescendants()) do
                if ownerPart:IsA("BasePart") and ownerPart.CanCollide then
                    local constraint = Instance.new("NoCollisionConstraint")
                    constraint.Part0, constraint.Part1 = part, ownerPart
                    constraint.Parent = noCollision
                end
            end
        end
    end
    rig.Parent = ingame
    rig:PivotTo(actor.Rig:GetPivot())
    for _, part in ipairs(rig:GetDescendants()) do
        if part:IsA("BasePart") and not part.Anchored then pcall(function() part:SetNetworkOwner(nil) end) end
    end
    local n7Count = countN7(actor.Rig)
    local duration = Rules.Lifetime(n7Count, state.mode == "Custom")
    local born = workspace:GetServerTimeNow()
    local clone = {rig = rig, humanoid = humanoid, connections = {}, closed = false, tracks = {}, generation = 0, born = born, n7Count = n7Count, duration = duration, nextAttack = born, nextPath = 0}
    state.clone = clone
    clone.path = require(ReplicatedStorage.Modules.SimplePath).new(rig, {AgentRadius = 2, AgentCanJump = true})
    if state.mode ~= "Custom" then clone.deadline = born + duration end
    local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) end
    local c00lkidd = require(ReplicatedStorage.Assets.Killers.c00lkidd.Config)
    clone.attackSpeed = Rules.AnimationSpeed(c00lkidd.PunchWindup)
    clone.tracks.Attack = loadTrack(animator, c00lkidd.Animations.Attack, false, Enum.AnimationPriority.Action)
    clone.tracks.Idle = loadTrack(animator, actor.Config.Animations.Idle, true, Enum.AnimationPriority.Idle)
    clone.tracks.Run = loadTrack(animator, actor.Config.Animations.Run or actor.Config.Animations.Walk, true, Enum.AnimationPriority.Movement)
    connect(clone, humanoid.Running, function(speed)
        local wanted = speed > .1 and "Run" or "Idle"
        for _, name in ipairs({"Run", "Idle"}) do
            local track = clone.tracks[name]
            if track then if name == wanted then if not track.IsPlaying then track:Play(.1) end else track:Stop(.1) end end
        end
    end)
    if clone.tracks.Idle then clone.tracks.Idle:Play(.1) end
    connect(clone, humanoid.Died, function() if state.clone == clone then removeClone(state) end end)
    connect(clone, rig.Destroying, function() if state.clone == clone then removeClone(state, true) end end)
    connect(clone, rig.AncestryChanged, function() if not rig:IsDescendantOf(workspace) and state.clone == clone then removeClone(state) end end)
    syncTimer(state)
    actor.AbilitiesDisabled = true
    for _, status in ipairs({"Invisibility", "Undetectable"}) do
        require(ReplicatedStorage.Modules.Statuses):ApplyStatus(actor.Rig, status, {Level = status == "Invisibility" and (actor.Config.InvisibilityLevel or 4) or 1, Duration = actor.Config.InvisibilityTime})
    end
    task.delay(actor.Config.CloneAbilitiesDisabledTime or 3, function()
        if not state.closed and owners[actor.Player] == state then actor.AbilitiesDisabled = false end
    end)
    task.spawn(function()
        while not clone.closed and not state.closed do
            local success, err = pcall(tickClone, state)
            if not success then warn("[N7 combat clone] " .. tostring(err));removeClone(state);break end
            task.wait(.1)
        end
    end)
end
local function clientCreate(actor)
    if actor.Player ~= Players.LocalPlayer then return end
    local prior = clients[actor.Rig]
    if prior then prior.cleanup() end
    local state = {connections = {}, closed = false}
    clients[actor.Rig] = state
    local highlight, icon
    local function clearMarker()
        if highlight then highlight:Destroy();highlight = nil end
        if icon then icon:Destroy();icon = nil end
    end
    function state.cleanup()
        if state.closed then return end
        state.closed = true
        disconnect(state)
        clearMarker()
        clients[actor.Rig] = nil
    end
    local function modeText()
        local mode = actor.Rig:GetAttribute("N7CloneMode") or "Closest"
        actor.Behavior.Abilities.Inject.FlavorText = "Mode: " .. mode
        clearMarker()
        local value = actor.Rig:FindFirstChild("N7CombatTarget")
        local target = value and value.Value
        if mode == "Custom" and playable(target) and target ~= actor.Rig then
            highlight = Instance.new("Highlight")
            highlight.Name = "N7SelectedTarget"
            highlight.Adornee = target
            highlight.FillColor = Color3.fromRGB(255, 30, 45)
            highlight.OutlineColor = Color3.fromRGB(255, 30, 45)
            highlight.FillTransparency = .85
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = Players.LocalPlayer.PlayerGui
            icon = Instance.new("BillboardGui")
            icon.Name = "N7SelectedTargetIcon"
            icon.Adornee = target:FindFirstChild("Head") or target.PrimaryPart
            icon.Size = UDim2.fromOffset(42, 42)
            icon.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
            icon.AlwaysOnTop = true
            local image = Instance.new("ImageLabel")
            image.Size = UDim2.fromScale(1, 1)
            image.BackgroundTransparency = 1
            image.Image = actor.Behavior.Abilities.Clone.Icon
            image.Parent = icon
            icon.Parent = Players.LocalPlayer.PlayerGui
        end
    end
    local watched
    local function bindTarget()
        local value = actor.Rig:FindFirstChild("N7CombatTarget")
        if value and value ~= watched then
            watched = value
            connect(state, value.Changed, modeText)
        end
        modeText()
    end
    connect(state, actor.Rig:GetAttributeChangedSignal("N7CloneMode"), modeText)
    connect(state, actor.Rig.ChildAdded, function(child) if child.Name == "N7CombatTarget" then bindTarget() end end)
    connect(state, actor.Rig.Destroying, state.cleanup)
    connect(state, actor.Rig.AncestryChanged, function() if not playable(actor.Rig) then state.cleanup() end end)
    local humanoid = actor.Rig:FindFirstChildOfClass("Humanoid")
    if humanoid then connect(state, humanoid.Died, state.cleanup) end
    connect(state, game:GetService("UserInputService").InputBegan, function(input, processed)
        if processed or state.closed or not playable(actor.Rig) or actor.Rig:GetAttribute("N7CloneMode") ~= "Custom" then return end
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local position = kind == Enum.UserInputType.Touch and Vector2.new(input.Position.X, input.Position.Y) or game:GetService("UserInputService"):GetMouseLocation()
        local inset = game:GetService("GuiService"):GetGuiInset()
        local ray = camera:ViewportPointToRay(position.X - inset.X, position.Y - inset.Y)
        Network:FireServerConnection("N7CombatSelect", "REMOTE_EVENT", ray.Origin, ray.Direction * 5000)
    end)
    local elapsed = 0
    connect(state, RunService.Heartbeat, function(dt)
        elapsed += dt
        if elapsed < .2 then return end
        elapsed = 0
        local value = watched and watched.Value
        if highlight and not playable(value) then clearMarker() end
    end)
    bindTarget()
end
function Controller.Install(behavior)
    if behavior.N7CombatInstalled then return end
    behavior.N7CombatInstalled = true
    local created, destroyed = behavior.Created, behavior.Destroyed
    behavior.Abilities.Clone.Callback = function(actor)
        if RunService:IsServer() then return serverClone(actor) end
    end
    behavior.Abilities.Inject.FlavorText = "Mode: Closest"
    behavior.Abilities.Inject.Callback = function(actor, index)
        if RunService:IsServer() then
            local state = owners[actor.Player]
            if not state or state.closed then return end
            setMode(state, state.modeIndex % #Rules.Modes + 1)
            return state.modeIndex
        elseif actor.Player == Players.LocalPlayer then
            local mode = Rules.Modes[index] or actor.Rig:GetAttribute("N7CloneMode") or "Closest"
            actor.Behavior.Abilities.Inject.FlavorText = "Mode: " .. mode
        end
    end
    behavior.Created = function(self, actor, ...)
        if created then created(self, actor, ...) end
        if RunService:IsServer() then serverCreate(actor) else clientCreate(actor) end
    end
    behavior.Destroyed = function(self, actor, ...)
        if RunService:IsServer() then
            local state = owners[actor.Player]
            if state and state.actor == actor then cleanup(state) end
        else
            local state = clients[actor.Rig]
            if state then state.cleanup() end
        end
        if destroyed then return destroyed(self, actor, ...) end
    end
end
return Controller

end)()
local function setupActor()
 local a,h=makeActor()
 local b={Abilities={Clone={Icon="clone-icon"},Inject={}},Created=function()end}
 a.Behavior=b;Controller.Install(b);b:Created(a)
 return a,h,b
end
local function move(rig,x)rig.PrimaryPart.Position=vec(x,0,0);rig.PrimaryPart.CFrame=CFrame.new(x,0,0)end
local function cloneRig()return ingame:FindFirstChild("007n7Clone")end
local a,hum,b=setupActor()
b.Abilities.Clone.Callback(a)
local clone=cloneRig()
assert(clone and clone.Humanoid.Health==30 and clone.Humanoid.MaxHealth==30 and clone.Humanoid.WalkSpeed==24)
assert(a.Rig:GetAttribute("N7CloneDuration")==10 and a.Rig:GetAttribute("N7CloneEndsAt")==now+10)
assert(paths[#paths].rig==clone and clone.PrimaryPart.Owner==nil)
advance(.2)
hum.Health=0;hum.Died:Fire()
assert(not clone.Parent and a.Rig:GetAttribute("N7CloneEndsAt")==nil)
assert(players.PlayerRemoving:Count()==0)
local a,hum,b=setupActor()
b.Abilities.Inject.Callback(a);b.Abilities.Inject.Callback(a)
assert(a.Rig:GetAttribute("N7CloneMode")=="Custom")
local target,th=makeRig("Target",killers,vec(100,0,0))
local nextTarget=makeRig("NextTarget",survivors,vec(4,0,0))
function workspace:Raycast()return self.RayTarget and {Instance=self.RayTarget.PrimaryPart}or nil end
workspace.RayTarget=target
remotes.N7CombatSelect(a.Player,vec(0,0,0),vec(1,0,0))
assert(a.Rig.N7CombatTarget.Value==target)
b.Abilities.Clone.Callback(a);clone=cloneRig()
advance(.4)
assert(a.Rig:GetAttribute("N7CloneEndsAt")==nil and clone.Parent)
local slow=child(clone.SpeedMultipliers,"GuestBlockedAttacker","NumberValue");slow.Value=.5
advance(.11);assert(clone.Humanoid.WalkSpeed==12)
slow:Destroy();advance(.11);assert(clone.Humanoid.WalkSpeed==24)
assert(#clone.N7OwnerNoCollision:GetChildren()>0)
move(target,4)
advance(.11)
local deadline=a.Rig:GetAttribute("N7CloneEndsAt")
assert(deadline and math.abs(deadline-now-5)<.12)
local attackTrack
for _,track in ipairs(tracks)do if track.id=="rbxassetid://uploaded-punch"and track.IsPlaying then attackTrack=track end end
assert(attackTrack and attackTrack.speed==.4)
local oldHits=#hits
advance(.15);assert(#hits==oldHits,"No contact before windup")
advance(.12);assert(#hits==oldHits+1)
local hit=hits[#hits]
assert(hit.params.Damage==10 and hit.params.Time==.3 and hit.params.AbilityType=="MainAbility" and hit.params.Target==target)
assert(hit.params.HitFilter(target) and not hit.params.HitFilter(a.Rig))
advance(.2)
workspace.RayTarget=nextTarget
remotes.N7CombatSelect(a.Player,vec(0,0,0),vec(1,0,0))
assert(a.Rig.N7CombatTarget.Value==nextTarget and a.Rig:GetAttribute("N7CloneEndsAt")==deadline)
advance(.1)
b.Abilities.Inject.Callback(a)
assert(a.Rig:GetAttribute("N7CloneEndsAt")<=deadline,"Mode switch must not extend lifetime")
advance(6)
assert(not clone.Parent and a.Rig:GetAttribute("N7CloneEndsAt")==nil)
hum.Died:Fire()
for _,rig in ipairs(survivors:GetChildren())do rig:Destroy()end
for _,rig in ipairs(killers:GetChildren())do rig:Destroy()end
actors.CurrentActors={}
local a,hum,b=setupActor()
for i=1,4 do makeActor()end
b.Abilities.Clone.Callback(a);clone=cloneRig()
assert(a.Rig:GetAttribute("N7CloneDuration")==6)
hum.Died:Fire()
local a,hum,b=setupActor()
b.Abilities.Inject.Callback(a);b.Abilities.Inject.Callback(a)
b.Abilities.Clone.Callback(a);clone=cloneRig()
assert(a.Rig:GetAttribute("N7CloneDuration")==3)
advance(.2)
remotes.N7CombatSelect(a.Player,vec(1000,0,0),vec(1,0,0));assert(a.Rig.N7CombatTarget.Value==nil)
workspace.RayTarget=nil;advance(.2);remotes.N7CombatSelect(a.Player,vec(0,0,0),vec(1,0,0));assert(a.Rig.N7CombatTarget.Value==nil)
clone.Humanoid.Died:Fire();assert(not clone.Parent and a.Rig:GetAttribute("N7CloneDuration")==nil)
b.Abilities.Clone.Callback(a);clone=cloneRig()
players.PlayerRemoving:Fire(a.Player);assert(not clone.Parent)
local a,hum,b=setupActor()
b.Abilities.Clone.Callback(a);clone=cloneRig()
local oldRig=a.Rig
local replacement=makeRig("Replacement",survivors,vec(0,0,0));a.Rig=replacement
replacement:SetAttribute("N7CloneEndsAt",999)
advance(.2)
assert(not clone.Parent and replacement:GetAttribute("N7CloneEndsAt")==999)
assert(oldRig:GetAttribute("N7CloneEndsAt")==nil)
assert(#warnings==0,table.concat(warnings,"\n"))
print("PASS actual controller: clone stats, runtime punch ID/speed, .25 windup/.3 linger, custom first-attempt timer, retarget/mode no reset, stacked 6s/3s, owner/clone death and disconnect, invalid selection")
