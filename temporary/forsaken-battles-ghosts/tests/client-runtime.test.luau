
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

put("Workspace/Players/Spectating");put("Workspace/Players/Survivors");put("Workspace/Players/Killers")

local Config={FlySpeed=30,FlyMaxHeight=60,SprintBoost=2,SprintBoostAfter=6,HauntSlow=.3}
local LocalPlayer={}
local Sprinting={SprintSpeed=26,StaminaLossDisabled=false,IsSprinting=false,Resync=function(self)self.synced=(self.synced or 0)+1 end}
local RunService={Heartbeat=heartbeat}
local deviceHeld=false
local UserInputService={IsKeyDown=function()return deviceHeld end,IsGamepadButtonDown=function()return false end}
Enum.KeyCode={Space="Space",ButtonA="ButtonA"};Enum.UserInputType={Gamepad1="Gamepad1"}
local latestVelocity
local function resource()
 return {Destroy=function(self)self.Destroyed=true end}
end
local script={FlyAttachment={Clone=resource},FlyVelocity={Clone=function()latestVelocity=resource();return latestVelocity end}}
function vmt.__mul(a,b)
 if type(a)=="number"then return vec(a*b.X,a*b.Y,a*b.Z)end
 if type(b)=="number"then return vec(a.X*b,a.Y*b,a.Z*b)end
 return vec(a.X*b.X,a.Y*b.Y,a.Z*b.Z)
end
function vmt.__index(a,key)
 if key=="Unit"then return vec(a.X/a.Magnitude,a.Y/a.Magnitude,a.Z/a.Magnitude)end
 if key=="Dot"then return function(self,b)return self.X*b.X+self.Y*b.Y+self.Z*b.Z end end
end
workspace.CurrentCamera={CFrame={LookVector=vec(0,0,-1)}}
local wall
local onFloor=false
local overGround=true
function workspace:Raycast(origin,direction,params)
 assert(params.RespectCanCollide and params.CollisionGroup=="FBGhosts")
 return direction.Y < -10 and overGround and {} or direction.Y >= -10 and onFloor and {} or nil
end
function workspace:Spherecast(origin,radius,direction,params)
 assert(radius==.8 and params.RespectCanCollide and params.FilterDescendantsInstances[2]==workspace.Players)
 return wall
end
local u14=0
local function startSprintBoost(character)
    local savedSpeed = Sprinting.SprintSpeed
    local savedDisabled = Sprinting.StaminaLossDisabled
    local savedMobile
    local button = Sprinting.MobileButton
    if button then savedMobile = {button.AnchorPoint, button.Position, button.Size} end
    local timeMoving = 0
    local boosted = false
    Sprinting.StaminaLossDisabled = true
    Sprinting.SprintSpeed = Config.FlySpeed
    if Sprinting.Resync then Sprinting:Resync() end
    local connection = RunService.Heartbeat:Connect(function(dt)
        if LocalPlayer.Character ~= character then return end
        local root = character.PrimaryPart
        local moving = root and (root.AssemblyLinearVelocity * Vector3.new(1,0,1)).Magnitude > .5
        timeMoving = Sprinting.IsSprinting and moving and timeMoving + dt or 0
        local nextBoost = timeMoving > Config.SprintBoostAfter
        if nextBoost ~= boosted then
            boosted = nextBoost
            Sprinting.SprintSpeed = Config.FlySpeed * (boosted and Config.SprintBoost or 1)
            if Sprinting.Resync then Sprinting:Resync() end
        end
    end)
    return function()
        connection:Disconnect()
        if button and button.Parent and savedMobile then
            button.AnchorPoint = savedMobile[1]; button.Position = savedMobile[2]; button.Size = savedMobile[3]
        end
        if LocalPlayer.Character == character then
            Sprinting.SprintSpeed = savedSpeed
            Sprinting.StaminaLossDisabled = savedDisabled
            if Sprinting.Resync then Sprinting:Resync() end
        end
    end
end

local function startFly(p345: userdata)

    local PrimaryPart = p345.PrimaryPart;
    local u346 = p345:FindFirstChildOfClass("Humanoid");

    if not (PrimaryPart and u346) then
        return function()
        end;
    end;

    local u347 = script.FlyAttachment:Clone();
    u347.Parent = PrimaryPart;
    local u348 = script.FlyVelocity:Clone();
    u348.Attachment0 = u347;
    u348.Parent = PrimaryPart;
    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.RespectCanCollide = true;
    RaycastParams_new_ret.CollisionGroup = "FBGhosts";
    RaycastParams_new_ret.FilterDescendantsInstances = { p345, workspace:FindFirstChild("Players") or p345, workspace.CurrentCamera };
    local u353 = RunService.Heartbeat:Connect(function(dt)

        local LookVector = workspace.CurrentCamera.CFrame.LookVector;
        local Vector3_new_ret = Vector3.new(LookVector.X, 0, LookVector.Z);
        local MoveDirection = u346.MoveDirection;
        local v349 = Vector3_new_ret.Magnitude <= 0.01 and 0 or MoveDirection:Dot(Vector3_new_ret.Unit);
        local v350 = u346.Jump or (UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA));
        local math_clamp_ret = math.clamp(LookVector.Y * v349 + (v350 and 1 or 0), -1, 1);
        local v351 = MoveDirection + Vector3.new(0, math_clamp_ret, 0);

        if v351.Magnitude > 1 then
            v351 = v351.Unit;
        end;

        local v352 = v351 * (Sprinting.IsSprinting and Sprinting.SprintSpeed or Config.FlySpeed) * (os.clock() >= u14 and 1 or Config.HauntSlow);

        if v352.Y > 0 and not workspace:Raycast(PrimaryPart.Position, Vector3.new(0, -Config.FlyMaxHeight, 0), RaycastParams_new_ret) then
            v352 = Vector3.new(v352.X, 0, v352.Z);
        elseif v352.Y < 0 and workspace:Raycast(PrimaryPart.Position, Vector3.new(0, -(u346.HipHeight + PrimaryPart.Size.Y / 2 + 1), 0), RaycastParams_new_ret) then
            v352 = Vector3.new(v352.X, 0, v352.Z);
        end;

        if v352.Magnitude > .01 then
            local wall = workspace:Spherecast(PrimaryPart.Position, .8, v352 * math.min(dt, .1), RaycastParams_new_ret)
            if wall then
                local toward = v352:Dot(wall.Normal)
                if toward < 0 then v352 -= wall.Normal * toward end
            end
        end
        u348.VectorVelocity = v352;
    end);

    return function()

        u353:Disconnect();
        u348:Destroy();
        u347:Destroy();
    end;
end;


local character=rig("Ghost",workspace.Players)
LocalPlayer.Character=character
local root=character.PrimaryPart
root.Position=vec(0,10,0);root.AssemblyLinearVelocity=vec(0,0,-10)
local hum=character.Humanoid;hum.MoveDirection=vec(0,0,-1)
local stopSprint=startSprintBoost(character)
assert(Sprinting.StaminaLossDisabled and Sprinting.SprintSpeed==30)
Sprinting.IsSprinting=true;heartbeat:Fire(6.1);assert(Sprinting.SprintSpeed==60)
Sprinting.IsSprinting=false;heartbeat:Fire(.1);assert(Sprinting.SprintSpeed==30)
stopSprint();assert(Sprinting.SprintSpeed==26 and not Sprinting.StaminaLossDisabled and heartbeat:Count()==0)
local stopFly=startFly(character)
heartbeat:Fire(1/60);assert(latestVelocity.VectorVelocity.Z==-30)
wall={Normal=vec(0,0,1)};heartbeat:Fire(1/60);assert(latestVelocity.VectorVelocity.Magnitude==0)
wall=nil;hum.MoveDirection=vec(1,0,-1);heartbeat:Fire(1/60);assert(math.abs(latestVelocity.VectorVelocity.Magnitude-30)<.001)
hum.MoveDirection=vec(0,0,0);deviceHeld=true;heartbeat:Fire(1/60);assert(latestVelocity.VectorVelocity.Y==30)
overGround=false;heartbeat:Fire(1/60);assert(latestVelocity.VectorVelocity.Y==0)
deviceHeld=false;hum.MoveDirection=vec(0,0,-1);u14=math.huge;heartbeat:Fire(1/60);assert(latestVelocity.VectorVelocity.Z==-9)
assert(character.Torso.CanCollide)
stopFly();assert(latestVelocity.Destroyed and heartbeat:Count()==0)
local ChaseThemes={KillerThemes={}}
local Util={KillerDistanceVector=vec(1,1,1)}
local function ghostLayerAt(position)
    if ChaseThemes.GetLayerAt then return ChaseThemes:GetLayerAt(position) end
    local nearest, distance = nil, math.huge
    local players = workspace:FindFirstChild("Players")
    local killers = players and players:FindFirstChild("Killers")
    if not killers then return 0 end
    for _, killer in killers:GetChildren() do
        if killer.PrimaryPart and not killer:GetAttribute("Undetectable") then
            local delta = (killer.PrimaryPart.Position - position) * (Util.KillerDistanceVector or Vector3.new(1, 1, 1))
            if delta.Magnitude < distance then nearest = killer; distance = delta.Magnitude end
        end
    end
    local themes = nearest and ChaseThemes.KillerThemes and ChaseThemes.KillerThemes[nearest]
    if not themes then return 0 end
    local sorted = {}
    for key, theme in themes do
        local range = tonumber(theme.Distance) or tonumber(key)
        if range then table.insert(sorted, range) end
    end
    table.sort(sorted)
    distance /= (tonumber(nearest:GetAttribute("TerrorMultiplier")) or 1) * 1.25
    for index, range in sorted do
        if distance <= range then return math.clamp(5 - index, 1, 4) end
    end
    return 0
end

local killer=rig("Killer",workspace.Players.Killers);killer.PrimaryPart.Position=vec(0,0,0)
ChaseThemes.KillerThemes[killer]={[12]={Distance=12},[22]={Distance=22},[30]={Distance=30},[45]={Distance=45}}
assert(ghostLayerAt(vec(10,0,0))==4)
assert(ghostLayerAt(vec(20,0,0))==3)
assert(ghostLayerAt(vec(35,0,0))==2)
assert(ghostLayerAt(vec(50,0,0))==1)
assert(ghostLayerAt(vec(80,0,0))==0)
killer:SetAttribute("Undetectable",true);assert(ghostLayerAt(vec(1,0,0))==0)
ChaseThemes.GetLayerAt=function()return 2 end;assert(ghostLayerAt(vec(1,0,0))==2)
print("PASS client: old Sprinting bridge/boost/restoration, native flight speed/normalization/ceiling, wall sweep, Haunt self slowdown, constraint cleanup and legacy heartbeat-layer compatibility")
