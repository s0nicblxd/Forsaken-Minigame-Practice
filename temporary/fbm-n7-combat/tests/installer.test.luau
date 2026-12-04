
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
local run={IsRunning=function()return false end}
function game:GetService(name)if name=="RunService"then return run end;return self:FindFirstChild(name)end
local originals={}
do local target=put([==========[ReplicatedStorage/Assets/Survivors/007n7/Behavior]==========],"ModuleScript");target.Source=[==========[-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local GameplayPolish=require(game.ReplicatedStorage.Modules.GameplayPolish)
local v0 = {};
local v1 = require(game.ReplicatedStorage.Modules.Sounds);
local v2 = require(game.ReplicatedStorage.Modules.Util);
local _ = require(game.ReplicatedStorage.Modules.Hitboxes);
local v4 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local v5 = require(game.ReplicatedStorage.Modules.Statuses);
local function v17(v6) --[[ Line: 10 ]] --[[ Name: getFurthestSpawn ]]
    local _ = nil;
    local l_FirstChild_0 = workspace.Map.Ingame:FindFirstChild("SpawnPoints", true);
    if not l_FirstChild_0 then
        return;
    else
        local v9 = nil;
        local v10 = nil;
        for _, v12 in pairs({
            "Survivors", 
            "Killers"
        }) do
            local l_l_FirstChild_0_FirstChild_0 = l_FirstChild_0:FindFirstChild(v12);
            if l_l_FirstChild_0_FirstChild_0 then
                for _, v15 in ipairs(l_l_FirstChild_0_FirstChild_0:GetChildren()) do
                    if v15:IsA("BasePart") then
                        local l_Magnitude_0 = (v6.Rig.PrimaryPart.Position - v15.Position).Magnitude;
                        if not v9 or v10 and v10 <= l_Magnitude_0 then
                            v9 = v15;
                            v10 = l_Magnitude_0;
                        end;
                    end;
                end;
            end;
        end;
        return v9;
    end;
end;
local function v24(v18, v19) --[[ Line: 41 ]] --[[ Name: updHitPriority ]]
    local l_Player_0 = v18.Player;
    local v21 = l_Player_0 and l_Player_0.Character;
    local v22 = v21 and v21:FindFirstChild("Humanoid");
    if not v22 then
        warn((("[updHitPriority]: No Humanoid found for %*"):format(v18.Player.Name)));
        return;
    else
        local l_Humanoid_0 = v19:FindFirstChildOfClass("Humanoid");
        if not l_Humanoid_0 then
            warn("[updHitPriority]: No Humanoid found for clone");
            return;
        else
            v19:SetAttribute("HitboxPriority", l_Humanoid_0.Health >= v22.Health and 2 or 0);
            return;
        end;
    end;
end;
local v41 = {
    {
        Type = "aimless", 
        Callback = function(_, v26, _) --[[ Line: 66 ]] --[[ Name: Callback ]]
            local l_Humanoid_1 = v26:FindFirstChild("Humanoid");
            if not l_Humanoid_1 then
                return;
            else
                task.spawn(function() --[[ Line: 71 ]]
                    -- upvalues: v26 (copy), l_Humanoid_1 (copy)
                    while task.wait(math.random(2, 4)) and v26.Parent and v26.PrimaryPart do
                        l_Humanoid_1:MoveTo(v26.PrimaryPart.Position + Vector3.new(math.random(-100, 100) * 100, 0, math.random(-100, 100) * 100));
                    end;
                end);
                return;
            end;
        end
    }, 
    {
        Type = "pathfind", 
        SpawnRequired = true, 
        Callback = function(v29, v30, v31) --[[ Line: 82 ]] --[[ Name: Callback ]]
            local l_Humanoid_2 = v30:FindFirstChild("Humanoid");
            if not l_Humanoid_2 then
                return;
            else
                task.spawn(function() --[[ Line: 87 ]]
                    -- upvalues: v30 (copy), l_Humanoid_2 (copy), v31 (copy)
                    local v33 = require(game.ReplicatedStorage.Modules.SimplePath).new(v30, {
                        AgentRadius = 5
                    });
                    while v30.Parent and v30.PrimaryPart and l_Humanoid_2.Health > 0 do
                        v33:Run(v31.Position);
                        task.wait(0.12);
                    end;
                    v33:Destroy();
                end);
                task.spawn(function() --[[ Line: 97 ]]
                    -- upvalues: v29 (copy), v30 (copy), l_Humanoid_2 (copy)
                    local v34 = 0;
                    while v34 <= v29.Config.CloneControlWindup and v30.Parent and v30.PrimaryPart and l_Humanoid_2.Health > 0 do
                        l_Humanoid_2:MoveTo((v30.PrimaryPart.CFrame * CFrame.new(0, 0, -100)).Position);
                        v34 = v34 + task.wait();
                    end;
                end);
                return;
            end;
        end
    }, 
    {
        Type = "cursor", 
        Callback = function(v35, v36, _) --[[ Line: 109 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy)
            local l_Humanoid_3 = v36:FindFirstChild("Humanoid");
            if not l_Humanoid_3 then
                return;
            else
                task.delay(v35.Config.CloneControlWindup, function() --[[ Line: 114 ]]
                    -- upvalues: v36 (copy), v35 (copy), v2 (ref), l_Humanoid_3 (copy)
                    local v39 = os.clock();
                    while task.wait() and v36.Parent and v36.PrimaryPart and v35.Player.Parent do
                        local l_v2_PlayerMousePosition_0 = v2:GetPlayerMousePosition(v35.Player);
                        if l_v2_PlayerMousePosition_0 then
                            l_Humanoid_3:MoveTo(l_v2_PlayerMousePosition_0);
                            v39 = os.clock();
                        end;
                    end;
                end);
                return;
            end;
        end
    }
};
v0.Abilities = {
    Clone = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://83534637834767", 
        Callback = function(v42, _) --[[ Line: 134 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v24 (copy), v41 (copy), v17 (copy), v1 (copy), v4 (copy), v5 (copy)
            if game["Run Service"]:IsServer() then
                v42.AbilitiesDisabled = true;
                local lifetime=GameplayPolish.CloneLifetime(v42.Config,(v41[v42.PathfindType]or v41[1]).Type);
                for v44 = 1, v42.Config.CloneAmount do
                    local v45 = true;
                    local v46 = v42.Rig:Clone();
                    v2:AddHitboxes(v46, "Survivors");
                    game.Debris:AddItem(v46, lifetime + 1);
                    local l_Humanoid_4 = v46.Humanoid;
                    local _ = v46.PrimaryPart;
                    v46:SetAttribute("Team", "Survivors");
                    v46:AddTag("SimulateSurvivor");
                    v46.Parent = workspace.Map.Ingame;
                    GameplayPolish.CloneTracker(v42,v46,lifetime);
                    l_Humanoid_4.WalkSpeed = v42.Config.CloneSpeed;
                    l_Humanoid_4:MoveTo((v46.PrimaryPart.CFrame * CFrame.new(0, 0, -100)).Position);
                    l_Humanoid_4:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                    l_Humanoid_4:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                    l_Humanoid_4:SetStateEnabled(Enum.HumanoidStateType.Physics, false);
                    local v49 = v42.Player.Character.Humanoid.HealthChanged:Connect(function() --[[ Line: 162 ]]
                        -- upvalues: v24 (ref), v42 (copy), v46 (copy)
                        v24(v42, v46);
                    end);
                    v24(v42, v46);
                    local v50 = false;
                    do
                        local l_v45_0, l_v50_0 = v45, v50;
                        task.spawn(function() --[[ Line: 173 ]]
                            -- upvalues: l_Humanoid_4 (copy), v42 (copy), v2 (ref), v46 (copy), l_v50_0 (ref)
                            local v53 = l_Humanoid_4.Health <= l_Humanoid_4.MaxHealth / 2 and "Injured" or "";
                            local v54 = {
                                Run = true, 
                                Idle = true
                            };
                            for v55, _ in pairs(v54) do
                                local v57 = v42.Config.Animations[("%*%*"):format(v53, v55)] or v42.Config.Animations[v55];
                                v54[v55] = v2:LoadAnimationFromID(v46, v57);
                                v54[v55].Looped = true;
                            end;
                            l_Humanoid_4.Running:Connect(function(v58) --[[ Line: 182 ]]
                                -- upvalues: l_v50_0 (ref), v54 (copy)
                                if v58 <= 0.05 and l_v50_0 then
                                    l_v50_0 = false;
                                    v54.Run:Stop(0.01);
                                    v54.Idle:Play(0.01);
                                    return;
                                else
                                    if v58 > 0.05 and not l_v50_0 then
                                        l_v50_0 = true;
                                        v54.Run:Play(0.01);
                                        v54.Idle:Stop(0.01);
                                    end;
                                    return;
                                end;
                            end);
                        end);
                        task.spawn(function() --[[ Line: 196 ]]
                            -- upvalues: v41 (ref), v42 (copy), v2 (ref), v46 (copy), v17 (ref), l_Humanoid_4 (copy), l_v50_0 (ref), v1 (ref)
                            local v59 = v41[v42.PathfindType] or v41[1];
                            local l_v2_ClosestPlayerFromPosition_0 = v2:GetClosestPlayerFromPosition(v42:GetPivot().Position, {
                                MaxDistance = 100, 
                                PlayerSelection = "Killers", 
                                OverrideUndetectable = true
                            });
                            local v61 = l_v2_ClosestPlayerFromPosition_0 and game.Players:GetPlayerFromCharacter(l_v2_ClosestPlayerFromPosition_0);
                            for _, v63 in ipairs(v46:GetDescendants()) do
                                if v63:IsA("BasePart") and v63:CanSetNetworkOwnership() then
                                    v63:SetNetworkOwner(v61);
                                end;
                            end;
                            local v64 = v17(v42);
                            if v59.SpawnRequired and not v64 then
                                v59 = v41[1];
                            end;
                            if v59 then
                                v59.Callback(v42, v46, v64);
                            end;
                            task.spawn(function() --[[ Line: 218 ]]
                                -- upvalues: v46 (ref), l_Humanoid_4 (ref), l_v50_0 (ref), v1 (ref)
                                local v65 = 0;
                                local v66 = 0;
                                while v46.Parent and v46.PrimaryPart and l_Humanoid_4.Health > 0 do
                                    if v65 >= 0.35 and l_v50_0 then
                                        local v67 = ("footstep%*"):format(require(game.ServerScriptService.Server.Miscellaneous.Replication.FootstepReplication).FootstepRenaming[l_Humanoid_4.FloorMaterial] or "Cement");
                                        if v46.PrimaryPart and v46.PrimaryPart.Parent then
                                            v1:Play(v67, {
                                                Parent = v46.PrimaryPart, 
                                                PlaybackSpeed = Random.new():NextNumber(0.9, 1.1), 
                                                Volume = 0.25
                                            });
                                        end;
                                        v66 = v66 + 1;
                                        v65 = 0;
                                    end;
                                    v65 = v65 + task.wait();
                                end;
                            end);
                        end);
                        v2:FixCharacter(v46, "Survivors");
                        v2:RevealPlayerAuraTo(v42.Player, v46, lifetime - 0.2, Color3.new(1, 1, 1));
                        task.delay(lifetime, function() --[[ Line: 260 ]]
                            -- upvalues: l_v45_0 (ref), l_Humanoid_4 (copy)
                            l_v45_0 = false;
                            l_Humanoid_4.Health = 0;
                        end);
                        local l_Health_0 = l_Humanoid_4.Health;
                        l_Humanoid_4.HealthChanged:Connect(function(v69) --[[ Line: 267 ]]
                            -- upvalues: v24 (ref), v42 (copy), v46 (copy), l_Health_0 (ref), l_v45_0 (ref)
                            v24(v42, v46);
                            if v69 < l_Health_0 - 10 and l_v45_0 then
                                require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v42.Player, {
                                    Action = "Tricked the Killer", 
                                    RewardType = "Survivalist"
                                });
                            end;
                            l_Health_0 = v69;
                        end);
                        l_Humanoid_4.Died:Once(function() --[[ Line: 282 ]]
                            -- upvalues: l_v45_0 (ref), v4 (ref), v42 (copy), v49 (copy)
                            if l_v45_0 then
                                v4:IncrementAchievementProgress(v42.Player, "007n7Clone");
                            end;
                            v49:Disconnect();
                        end);
                        if v44 ~= v42.Config.CloneAmount then
                            task.wait();
                        end;
                    end;
                end;
                v5:ApplyStatus(v42.Rig, "Invisibility", {
                    Level = v42.Config.InvisibilityLevel or 4, 
                    Duration = v42.Config.InvisibilityTime
                });
                v5:ApplyStatus(v42.Rig, "Undetectable", {
                    Level = 1, 
                    Duration = v42.Config.InvisibilityTime
                });
                task.delay(v42.Config.CloneAbilitiesDisabledTime, function() --[[ Line: 300 ]]
                    -- upvalues: v42 (copy)
                    v42.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then

                end;
                return;
            end;
        end
    }, 
    c00lgui = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://89910721511648", 
        Callback = function(v70, _) --[[ Line: 314 ]] --[[ Name: Callback ]]
            -- upvalues: v1 (copy), v17 (copy), v2 (copy), v4 (copy)
            if game["Run Service"]:IsServer() then
                v70.AbilitiesDisabled = true;
                v70:ChangeExpression("Concentrating");
                local v72 = v70.Config.c00lguiTemplate:Clone();
                local v73 = v72:FindFirstChild("Label", true) or {
                    Text = "idk"
                };
                v72.CFrame = CFrame.lookAt((v70.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -2.125)).Position, v70.Rig.PrimaryPart.Position + Vector3.new(0, 1.125, 0, 0));
                v73.Text = "click 2 h4x!!1!";
                local l_WeldConstraint_0 = Instance.new("WeldConstraint");
                l_WeldConstraint_0.Parent = v72;
                l_WeldConstraint_0.Part1 = v72;
                l_WeldConstraint_0.Part0 = v70.Rig.PrimaryPart;
                local l_Size_0 = v72.Size;
                v72.Anchored = false;
                v72.CanCollide = false;
                v72.Massless = true;
                v72.Size = Vector3.new();
                v72.Parent = v70.Rig;
                if v70.Behavior.ToggleGUI then
                    v70.Behavior:ToggleGUI(v72, true);
                else
                    game.TweenService:Create(v72, TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {
                        Size = l_Size_0
                    }):Play();
                end;
                local v76 = v1:Play(v70.Config.Sounds.c00lguiActivated, {
                    Parent = v70.Rig.PrimaryPart
                });
                local v77 = nil;
                local l_Health_1 = v70.Rig.Humanoid.Health;
                local v79 = nil;
                v79 = v70.Rig.Humanoid.HealthChanged:Connect(function(v80) --[[ Line: 354 ]]
                    -- upvalues: l_Health_1 (ref), v77 (ref)
                    if v80 < l_Health_1 then
                        v77 = "failed";
                    end;
                    l_Health_1 = v80;
                end);
                local v81 = nil;
                v81 = v70.Rig.PrimaryPart:GetPropertyChangedSignal("Anchored"):Connect(function() --[[ Line: 362 ]]
                    -- upvalues: v77 (ref)
                    v77 = "failed";
                end);
                local v82 = nil;
                local l_SpeedMultipliers_0 = v70.Rig:FindFirstChild("SpeedMultipliers");
                if l_SpeedMultipliers_0 then
                    v82 = l_SpeedMultipliers_0.ChildAdded:Connect(function(v84) --[[ Line: 370 ]]
                        -- upvalues: v77 (ref)
                        if v84.Value <= 0 and v84.Name ~= "Emoting" then
                            v77 = "failed";
                        end;
                    end);
                end;
                local v85 = v70 and v70.Rig;
                if v85 then
                    v85:SetAttribute("AnimationsDisabled", true);
                    v85:SetAttribute("AnimationsExtraDisabled", true);
                    v85:SetAttribute("UsingItemsDisabled", true);
                end;
                task.delay(2.3, function() --[[ Line: 384 ]]
                    -- upvalues: v77 (ref), v73 (copy)
                    if not v77 then
                        v73.Text = "h4xxing in pr0gr3ss...!!1!";
                    end;
                end);
                task.delay(v70.Config.c00lguiWindupTime, function() --[[ Line: 391 ]]
                    -- upvalues: v77 (ref)
                    if not v77 then
                        v77 = "teleported";
                    end;
                end);
                task.spawn(function() --[[ Line: 398 ]]
                    -- upvalues: v77 (ref), v70 (copy), v73 (copy), v76 (copy), v72 (copy), v17 (ref), v2 (ref), v4 (ref), v79 (ref), v81 (ref), v82 (ref)
                    repeat
                        task.wait();
                    until v77;
                    v70:ChangeExpression("Default");
                    local v86 = v70 and v70.Rig;
                    if v86 then
                        v86:SetAttribute("AnimationsDisabled", nil);
                        v86:SetAttribute("AnimationsExtraDisabled", nil);
                        v86:SetAttribute("UsingItemsDisabled", nil);
                    end;
                    task.spawn(function() --[[ Line: 411 ]]
                        -- upvalues: v77 (ref), v73 (ref), v76 (ref), v70 (ref), v72 (ref)
                        if v77 == "teleported" then
                            v73.Text = "H4XX3D!!1!1";
                        else
                            v73.Text = "o noes D:";
                            if v76 then
                                game.Debris:AddItem(v76, 1);
                                game.TweenService:Create(v76, TweenInfo.new(1), {
                                    PlaybackSpeed = 0
                                }):Play();
                            end;
                        end;
                        task.wait(1);
                        if v70.Behavior.ToggleGUI then
                            v70.Behavior:ToggleGUI(v72, false);
                            return;
                        else
                            game.Debris:AddItem(v72, 0.2);
                            game.TweenService:Create(v72, TweenInfo.new(0.2), {
                                Size = Vector3.new()
                            }):Play();
                            return;
                        end;
                    end);
                    if v77 == "teleported" and v70 and v70.Rig and v70.Rig.Parent then
                        local v87 = v17(v70);
                        if v87 then
                            local v88 = CFrame.new(v87.Position + Vector3.new(0, 2, 0, 0)) * v70.Rig.PrimaryPart.CFrame.Rotation;
                            for _, v90 in ipairs(workspace.Players.Killers:GetChildren()) do
                                if v2:IsAlive(v90) then
                                    local l_Magnitude_1 = (v90.PrimaryPart.Position - v88.Position).Magnitude;
                                    if (v90.PrimaryPart.Position - v70.Rig.PrimaryPart.Position).Magnitude < 12 then
                                        v4:IncrementAchievementProgress(v70.Player, "007n7Close");
                                    end;
                                    if l_Magnitude_1 < 8 then
                                        v4:IncrementAchievementProgress(v70.Player, "007n7Oops");
                                    end;
                                end;
                            end;
                            local completedFrom=v70.Rig.PrimaryPart.Position;
                            v70:PivotTo(v88);
                            GameplayPolish.TeleportReward(v70,completedFrom);
                        end;
                    end;
                    v79:Disconnect();
                    v79 = nil;
                    v81:Disconnect();
                    v81 = nil;
                    v82:Disconnect();
                    v82 = nil;
                    local l_StringValue_0 = Instance.new("StringValue");
                    l_StringValue_0.Value = tostring(v77);
                    l_StringValue_0.Name = "Result";
                    l_StringValue_0.Parent = v70.Rig;
                    game.Debris:AddItem(l_StringValue_0, 2);
                    task.delay(2, function() --[[ Line: 472 ]]
                        -- upvalues: v70 (ref)
                        v70.AbilitiesDisabled = false;
                    end);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    if v70.Animations.c00lguiStart then
                        v70.Animations.c00lguiStart:Play();
                    end;
                    if v70.Animations.c00lguiLoop then
                        v70.Animations.c00lguiLoop:Play();
                    end;
                    local v93 = require(game.ReplicatedStorage.Modules.Network);
                    v93:FireConnection("DisableSprinting", "c00lgui", true);
                    local l_v2_SpeedMultiplier_0 = v2:CreateSpeedMultiplier(v70.Rig, 0.1, "c00lgui");
                    local l_v2_ProgressBar_0 = v2:CreateProgressBar("Using c00lgui", v70.Config.c00lguiWindupTime);
                    local v96 = os.clock();
                    repeat
                        task.wait();
                    until v70.Rig:FindFirstChild("Result") or os.clock() >= v96 + v70.Config.c00lguiWindupTime + 1;
                    if v70.Animations.c00lguiStart then
                        v70.Animations.c00lguiStart:Stop();
                    end;
                    if v70.Animations.c00lguiLoop then
                        v70.Animations.c00lguiLoop:Stop();
                    end;
                    if v70.Animations.c00lguiEnd then
                        v70.Animations.c00lguiEnd:Play(0);
                    end;
                    v93:FireConnection("DisableSprinting", "c00lgui", false);
                    l_v2_SpeedMultiplier_0:Destroy();
                    l_v2_ProgressBar_0:Destroy();
                end;
                return;
            end;
        end
    }, 
    Inject = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://79352712393168", 
        pathfindIcon = "rbxassetid://106052937163461", 
        cursorIcon = "rbxassetid://124419040716623", 
        aimlessIcon = "rbxassetid://79352712393168", 
        FlavorText = "[Aimless]", 
        Callback = function(v97, v98) --[[ Line: 518 ]] --[[ Name: Callback ]]
            -- upvalues: v41 (copy)
            if game["Run Service"]:IsServer() then
                v97.PathfindType = v97.PathfindType % #v41 + 1;
                return v97.PathfindType;
            else
                if game["Run Service"]:IsClient() then
                    local v99 = v41[v98];
                    if v99 then
                        local l_InjectUI_0 = v97.Player.PlayerGui.TemporaryUI:FindFirstChild("InjectUI");
                        if l_InjectUI_0 then
                            l_InjectUI_0:Destroy();
                        end;
                        local v101 = v97.Config.InjectTemplate:Clone();
                        v101.Label.Text = ("clone movement type: %*"):format((tostring(v99.Type)));
                        v101.Name = "InjectUI";
                        v101.Parent = v97.Player.PlayerGui.TemporaryUI;
                        game.Debris:AddItem(v101, 2);
                        game.TweenService:Create(v101, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                            BackgroundTransparency = 1
                        }):Play();
                        game.TweenService:Create(v101.Label, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                            TextTransparency = 1
                        }):Play();
                        game.TweenService:Create(v101.UIStroke, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                            Transparency = 1
                        }):Play();
                        local l_Inject_0 = v97.Behavior.Abilities.Inject;
                        l_Inject_0.Icon = l_Inject_0[("%*Icon"):format(v99.Type)] or l_Inject_0.Icon;
                        v97.Behavior.Abilities.Inject.FlavorText = ("[%*]"):format((v99.Type:gsub("^%l", string.upper)));
                    end;
                end;
                return;
            end;
        end
    }
};
v0.Created = function(_, v104) --[[ Line: 549 ]] --[[ Name: Created ]]
    -- upvalues: v17 (copy)
    if game["Run Service"]:IsServer() then
        v104.PathfindType = 1;
        return;
    else
        if game["Run Service"]:IsClient() and v104.Player == game.Players.LocalPlayer then
            require(game.ReplicatedStorage.Modules.CloneLifetimeUI).Attach(v104.Rig, v104);
            task.spawn(function() --[[ Line: 554 ]]
                -- upvalues: v104 (copy), v17 (ref)
                local v105 = v104.Config.DexTemplate:Clone();
                v105.Parent = v104.Player.PlayerGui:FindFirstChild("TemporaryUI");
                v104.Rig.Humanoid.HealthChanged:Connect(function(v106) --[[ Line: 560 ]]
                    -- upvalues: v105 (copy)
                    if v106 <= 0 then
                        v105:Destroy();
                    end;
                end);
                v104.Rig.AncestryChanged:Connect(function(_, v108) --[[ Line: 561 ]]
                    -- upvalues: v105 (copy)
                    if not v108 then
                        v105:Destroy();
                    end;
                end);
                while task.wait(0.1) and v104.Rig.Parent do
                    local v109 = v17(v104);
                    if v109 and v105.Adornee ~= v109 then
                        v105.Adornee = v109;
                    end;
                end;
            end);
        end;
        return;
    end;
end;
return v0;
-- unrelated custom edit
]==========];originals[target]=target.Source end
do local target=put([==========[ServerStorage/Assets/Survivors/007n7/Behavior]==========],"ModuleScript");target.Source=[==========[-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local GameplayPolish=require(game.ReplicatedStorage.Modules.GameplayPolish)
local v0 = {};
local v1 = require(game.ReplicatedStorage.Modules.Sounds);
local v2 = require(game.ReplicatedStorage.Modules.Util);
local _ = require(game.ReplicatedStorage.Modules.Hitboxes);
local v4 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local v5 = require(game.ReplicatedStorage.Modules.Statuses);
local function v17(v6) --[[ Line: 10 ]] --[[ Name: getFurthestSpawn ]]
    local _ = nil;
    local l_FirstChild_0 = workspace.Map.Ingame:FindFirstChild("SpawnPoints", true);
    if not l_FirstChild_0 then
        return;
    else
        local v9 = nil;
        local v10 = nil;
        for _, v12 in pairs({
            "Survivors", 
            "Killers"
        }) do
            local l_l_FirstChild_0_FirstChild_0 = l_FirstChild_0:FindFirstChild(v12);
            if l_l_FirstChild_0_FirstChild_0 then
                for _, v15 in ipairs(l_l_FirstChild_0_FirstChild_0:GetChildren()) do
                    if v15:IsA("BasePart") then
                        local l_Magnitude_0 = (v6.Rig.PrimaryPart.Position - v15.Position).Magnitude;
                        if not v9 or v10 and v10 <= l_Magnitude_0 then
                            v9 = v15;
                            v10 = l_Magnitude_0;
                        end;
                    end;
                end;
            end;
        end;
        return v9;
    end;
end;
local function v24(v18, v19) --[[ Line: 41 ]] --[[ Name: updHitPriority ]]
    local l_Player_0 = v18.Player;
    local v21 = l_Player_0 and l_Player_0.Character;
    local v22 = v21 and v21:FindFirstChild("Humanoid");
    if not v22 then
        warn((("[updHitPriority]: No Humanoid found for %*"):format(v18.Player.Name)));
        return;
    else
        local l_Humanoid_0 = v19:FindFirstChildOfClass("Humanoid");
        if not l_Humanoid_0 then
            warn("[updHitPriority]: No Humanoid found for clone");
            return;
        else
            v19:SetAttribute("HitboxPriority", l_Humanoid_0.Health >= v22.Health and 2 or 0);
            return;
        end;
    end;
end;
local v41 = {
    {
        Type = "aimless", 
        Callback = function(_, v26, _) --[[ Line: 66 ]] --[[ Name: Callback ]]
            local l_Humanoid_1 = v26:FindFirstChild("Humanoid");
            if not l_Humanoid_1 then
                return;
            else
                task.spawn(function() --[[ Line: 71 ]]
                    -- upvalues: v26 (copy), l_Humanoid_1 (copy)
                    while task.wait(math.random(2, 4)) and v26.Parent and v26.PrimaryPart do
                        l_Humanoid_1:MoveTo(v26.PrimaryPart.Position + Vector3.new(math.random(-100, 100) * 100, 0, math.random(-100, 100) * 100));
                    end;
                end);
                return;
            end;
        end
    }, 
    {
        Type = "pathfind", 
        SpawnRequired = true, 
        Callback = function(v29, v30, v31) --[[ Line: 82 ]] --[[ Name: Callback ]]
            local l_Humanoid_2 = v30:FindFirstChild("Humanoid");
            if not l_Humanoid_2 then
                return;
            else
                task.spawn(function() --[[ Line: 87 ]]
                    -- upvalues: v30 (copy), l_Humanoid_2 (copy), v31 (copy)
                    local v33 = require(game.ReplicatedStorage.Modules.SimplePath).new(v30, {
                        AgentRadius = 5
                    });
                    while v30.Parent and v30.PrimaryPart and l_Humanoid_2.Health > 0 do
                        v33:Run(v31.Position);
                        task.wait(0.12);
                    end;
                    v33:Destroy();
                end);
                task.spawn(function() --[[ Line: 97 ]]
                    -- upvalues: v29 (copy), v30 (copy), l_Humanoid_2 (copy)
                    local v34 = 0;
                    while v34 <= v29.Config.CloneControlWindup and v30.Parent and v30.PrimaryPart and l_Humanoid_2.Health > 0 do
                        l_Humanoid_2:MoveTo((v30.PrimaryPart.CFrame * CFrame.new(0, 0, -100)).Position);
                        v34 = v34 + task.wait();
                    end;
                end);
                return;
            end;
        end
    }, 
    {
        Type = "cursor", 
        Callback = function(v35, v36, _) --[[ Line: 109 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy)
            local l_Humanoid_3 = v36:FindFirstChild("Humanoid");
            if not l_Humanoid_3 then
                return;
            else
                task.delay(v35.Config.CloneControlWindup, function() --[[ Line: 114 ]]
                    -- upvalues: v36 (copy), v35 (copy), v2 (ref), l_Humanoid_3 (copy)
                    local v39 = os.clock();
                    while task.wait() and v36.Parent and v36.PrimaryPart and v35.Player.Parent do
                        local l_v2_PlayerMousePosition_0 = v2:GetPlayerMousePosition(v35.Player);
                        if l_v2_PlayerMousePosition_0 then
                            l_Humanoid_3:MoveTo(l_v2_PlayerMousePosition_0);
                            v39 = os.clock();
                        end;
                    end;
                end);
                return;
            end;
        end
    }
};
v0.Abilities = {
    Clone = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://83534637834767", 
        Callback = function(v42, _) --[[ Line: 134 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v24 (copy), v41 (copy), v17 (copy), v1 (copy), v4 (copy), v5 (copy)
            if game["Run Service"]:IsServer() then
                v42.AbilitiesDisabled = true;
                local lifetime=GameplayPolish.CloneLifetime(v42.Config,(v41[v42.PathfindType]or v41[1]).Type);
                for v44 = 1, v42.Config.CloneAmount do
                    local v45 = true;
                    local v46 = v42.Rig:Clone();
                    v2:AddHitboxes(v46, "Survivors");
                    game.Debris:AddItem(v46, lifetime + 1);
                    local l_Humanoid_4 = v46.Humanoid;
                    local _ = v46.PrimaryPart;
                    v46:SetAttribute("Team", "Survivors");
                    v46:AddTag("SimulateSurvivor");
                    v46.Parent = workspace.Map.Ingame;
                    GameplayPolish.CloneTracker(v42,v46,lifetime);
                    l_Humanoid_4.WalkSpeed = v42.Config.CloneSpeed;
                    l_Humanoid_4:MoveTo((v46.PrimaryPart.CFrame * CFrame.new(0, 0, -100)).Position);
                    l_Humanoid_4:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                    l_Humanoid_4:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                    l_Humanoid_4:SetStateEnabled(Enum.HumanoidStateType.Physics, false);
                    local v49 = v42.Player.Character.Humanoid.HealthChanged:Connect(function() --[[ Line: 162 ]]
                        -- upvalues: v24 (ref), v42 (copy), v46 (copy)
                        v24(v42, v46);
                    end);
                    v24(v42, v46);
                    local v50 = false;
                    do
                        local l_v45_0, l_v50_0 = v45, v50;
                        task.spawn(function() --[[ Line: 173 ]]
                            -- upvalues: l_Humanoid_4 (copy), v42 (copy), v2 (ref), v46 (copy), l_v50_0 (ref)
                            local v53 = l_Humanoid_4.Health <= l_Humanoid_4.MaxHealth / 2 and "Injured" or "";
                            local v54 = {
                                Run = true, 
                                Idle = true
                            };
                            for v55, _ in pairs(v54) do
                                local v57 = v42.Config.Animations[("%*%*"):format(v53, v55)] or v42.Config.Animations[v55];
                                v54[v55] = v2:LoadAnimationFromID(v46, v57);
                                v54[v55].Looped = true;
                            end;
                            l_Humanoid_4.Running:Connect(function(v58) --[[ Line: 182 ]]
                                -- upvalues: l_v50_0 (ref), v54 (copy)
                                if v58 <= 0.05 and l_v50_0 then
                                    l_v50_0 = false;
                                    v54.Run:Stop(0.01);
                                    v54.Idle:Play(0.01);
                                    return;
                                else
                                    if v58 > 0.05 and not l_v50_0 then
                                        l_v50_0 = true;
                                        v54.Run:Play(0.01);
                                        v54.Idle:Stop(0.01);
                                    end;
                                    return;
                                end;
                            end);
                        end);
                        task.spawn(function() --[[ Line: 196 ]]
                            -- upvalues: v41 (ref), v42 (copy), v2 (ref), v46 (copy), v17 (ref), l_Humanoid_4 (copy), l_v50_0 (ref), v1 (ref)
                            local v59 = v41[v42.PathfindType] or v41[1];
                            local l_v2_ClosestPlayerFromPosition_0 = v2:GetClosestPlayerFromPosition(v42:GetPivot().Position, {
                                MaxDistance = 100, 
                                PlayerSelection = "Killers", 
                                OverrideUndetectable = true
                            });
                            local v61 = l_v2_ClosestPlayerFromPosition_0 and game.Players:GetPlayerFromCharacter(l_v2_ClosestPlayerFromPosition_0);
                            for _, v63 in ipairs(v46:GetDescendants()) do
                                if v63:IsA("BasePart") and v63:CanSetNetworkOwnership() then
                                    v63:SetNetworkOwner(v61);
                                end;
                            end;
                            local v64 = v17(v42);
                            if v59.SpawnRequired and not v64 then
                                v59 = v41[1];
                            end;
                            if v59 then
                                v59.Callback(v42, v46, v64);
                            end;
                            task.spawn(function() --[[ Line: 218 ]]
                                -- upvalues: v46 (ref), l_Humanoid_4 (ref), l_v50_0 (ref), v1 (ref)
                                local v65 = 0;
                                local v66 = 0;
                                while v46.Parent and v46.PrimaryPart and l_Humanoid_4.Health > 0 do
                                    if v65 >= 0.35 and l_v50_0 then
                                        local v67 = ("footstep%*"):format(require(game.ServerScriptService.Server.Miscellaneous.Replication.FootstepReplication).FootstepRenaming[l_Humanoid_4.FloorMaterial] or "Cement");
                                        if v46.PrimaryPart and v46.PrimaryPart.Parent then
                                            v1:Play(v67, {
                                                Parent = v46.PrimaryPart, 
                                                PlaybackSpeed = Random.new():NextNumber(0.9, 1.1), 
                                                Volume = 0.25
                                            });
                                        end;
                                        v66 = v66 + 1;
                                        v65 = 0;
                                    end;
                                    v65 = v65 + task.wait();
                                end;
                            end);
                        end);
                        v2:FixCharacter(v46, "Survivors");
                        v2:RevealPlayerAuraTo(v42.Player, v46, lifetime - 0.2, Color3.new(1, 1, 1));
                        task.delay(lifetime, function() --[[ Line: 260 ]]
                            -- upvalues: l_v45_0 (ref), l_Humanoid_4 (copy)
                            l_v45_0 = false;
                            l_Humanoid_4.Health = 0;
                        end);
                        local l_Health_0 = l_Humanoid_4.Health;
                        l_Humanoid_4.HealthChanged:Connect(function(v69) --[[ Line: 267 ]]
                            -- upvalues: v24 (ref), v42 (copy), v46 (copy), l_Health_0 (ref), l_v45_0 (ref)
                            v24(v42, v46);
                            if v69 < l_Health_0 - 10 and l_v45_0 then
                                require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v42.Player, {
                                    Action = "Tricked the Killer", 
                                    RewardType = "Survivalist"
                                });
                            end;
                            l_Health_0 = v69;
                        end);
                        l_Humanoid_4.Died:Once(function() --[[ Line: 282 ]]
                            -- upvalues: l_v45_0 (ref), v4 (ref), v42 (copy), v49 (copy)
                            if l_v45_0 then
                                v4:IncrementAchievementProgress(v42.Player, "007n7Clone");
                            end;
                            v49:Disconnect();
                        end);
                        if v44 ~= v42.Config.CloneAmount then
                            task.wait();
                        end;
                    end;
                end;
                v5:ApplyStatus(v42.Rig, "Invisibility", {
                    Level = v42.Config.InvisibilityLevel or 4, 
                    Duration = v42.Config.InvisibilityTime
                });
                v5:ApplyStatus(v42.Rig, "Undetectable", {
                    Level = 1, 
                    Duration = v42.Config.InvisibilityTime
                });
                task.delay(v42.Config.CloneAbilitiesDisabledTime, function() --[[ Line: 300 ]]
                    -- upvalues: v42 (copy)
                    v42.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then

                end;
                return;
            end;
        end
    }, 
    c00lgui = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://89910721511648", 
        Callback = function(v70, _) --[[ Line: 314 ]] --[[ Name: Callback ]]
            -- upvalues: v1 (copy), v17 (copy), v2 (copy), v4 (copy)
            if game["Run Service"]:IsServer() then
                v70.AbilitiesDisabled = true;
                v70:ChangeExpression("Concentrating");
                local v72 = v70.Config.c00lguiTemplate:Clone();
                local v73 = v72:FindFirstChild("Label", true) or {
                    Text = "idk"
                };
                v72.CFrame = CFrame.lookAt((v70.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -2.125)).Position, v70.Rig.PrimaryPart.Position + Vector3.new(0, 1.125, 0, 0));
                v73.Text = "click 2 h4x!!1!";
                local l_WeldConstraint_0 = Instance.new("WeldConstraint");
                l_WeldConstraint_0.Parent = v72;
                l_WeldConstraint_0.Part1 = v72;
                l_WeldConstraint_0.Part0 = v70.Rig.PrimaryPart;
                local l_Size_0 = v72.Size;
                v72.Anchored = false;
                v72.CanCollide = false;
                v72.Massless = true;
                v72.Size = Vector3.new();
                v72.Parent = v70.Rig;
                if v70.Behavior.ToggleGUI then
                    v70.Behavior:ToggleGUI(v72, true);
                else
                    game.TweenService:Create(v72, TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {
                        Size = l_Size_0
                    }):Play();
                end;
                local v76 = v1:Play(v70.Config.Sounds.c00lguiActivated, {
                    Parent = v70.Rig.PrimaryPart
                });
                local v77 = nil;
                local l_Health_1 = v70.Rig.Humanoid.Health;
                local v79 = nil;
                v79 = v70.Rig.Humanoid.HealthChanged:Connect(function(v80) --[[ Line: 354 ]]
                    -- upvalues: l_Health_1 (ref), v77 (ref)
                    if v80 < l_Health_1 then
                        v77 = "failed";
                    end;
                    l_Health_1 = v80;
                end);
                local v81 = nil;
                v81 = v70.Rig.PrimaryPart:GetPropertyChangedSignal("Anchored"):Connect(function() --[[ Line: 362 ]]
                    -- upvalues: v77 (ref)
                    v77 = "failed";
                end);
                local v82 = nil;
                local l_SpeedMultipliers_0 = v70.Rig:FindFirstChild("SpeedMultipliers");
                if l_SpeedMultipliers_0 then
                    v82 = l_SpeedMultipliers_0.ChildAdded:Connect(function(v84) --[[ Line: 370 ]]
                        -- upvalues: v77 (ref)
                        if v84.Value <= 0 and v84.Name ~= "Emoting" then
                            v77 = "failed";
                        end;
                    end);
                end;
                local v85 = v70 and v70.Rig;
                if v85 then
                    v85:SetAttribute("AnimationsDisabled", true);
                    v85:SetAttribute("AnimationsExtraDisabled", true);
                    v85:SetAttribute("UsingItemsDisabled", true);
                end;
                task.delay(2.3, function() --[[ Line: 384 ]]
                    -- upvalues: v77 (ref), v73 (copy)
                    if not v77 then
                        v73.Text = "h4xxing in pr0gr3ss...!!1!";
                    end;
                end);
                task.delay(v70.Config.c00lguiWindupTime, function() --[[ Line: 391 ]]
                    -- upvalues: v77 (ref)
                    if not v77 then
                        v77 = "teleported";
                    end;
                end);
                task.spawn(function() --[[ Line: 398 ]]
                    -- upvalues: v77 (ref), v70 (copy), v73 (copy), v76 (copy), v72 (copy), v17 (ref), v2 (ref), v4 (ref), v79 (ref), v81 (ref), v82 (ref)
                    repeat
                        task.wait();
                    until v77;
                    v70:ChangeExpression("Default");
                    local v86 = v70 and v70.Rig;
                    if v86 then
                        v86:SetAttribute("AnimationsDisabled", nil);
                        v86:SetAttribute("AnimationsExtraDisabled", nil);
                        v86:SetAttribute("UsingItemsDisabled", nil);
                    end;
                    task.spawn(function() --[[ Line: 411 ]]
                        -- upvalues: v77 (ref), v73 (ref), v76 (ref), v70 (ref), v72 (ref)
                        if v77 == "teleported" then
                            v73.Text = "H4XX3D!!1!1";
                        else
                            v73.Text = "o noes D:";
                            if v76 then
                                game.Debris:AddItem(v76, 1);
                                game.TweenService:Create(v76, TweenInfo.new(1), {
                                    PlaybackSpeed = 0
                                }):Play();
                            end;
                        end;
                        task.wait(1);
                        if v70.Behavior.ToggleGUI then
                            v70.Behavior:ToggleGUI(v72, false);
                            return;
                        else
                            game.Debris:AddItem(v72, 0.2);
                            game.TweenService:Create(v72, TweenInfo.new(0.2), {
                                Size = Vector3.new()
                            }):Play();
                            return;
                        end;
                    end);
                    if v77 == "teleported" and v70 and v70.Rig and v70.Rig.Parent then
                        local v87 = v17(v70);
                        if v87 then
                            local v88 = CFrame.new(v87.Position + Vector3.new(0, 2, 0, 0)) * v70.Rig.PrimaryPart.CFrame.Rotation;
                            for _, v90 in ipairs(workspace.Players.Killers:GetChildren()) do
                                if v2:IsAlive(v90) then
                                    local l_Magnitude_1 = (v90.PrimaryPart.Position - v88.Position).Magnitude;
                                    if (v90.PrimaryPart.Position - v70.Rig.PrimaryPart.Position).Magnitude < 12 then
                                        v4:IncrementAchievementProgress(v70.Player, "007n7Close");
                                    end;
                                    if l_Magnitude_1 < 8 then
                                        v4:IncrementAchievementProgress(v70.Player, "007n7Oops");
                                    end;
                                end;
                            end;
                            local completedFrom=v70.Rig.PrimaryPart.Position;
                            v70:PivotTo(v88);
                            GameplayPolish.TeleportReward(v70,completedFrom);
                        end;
                    end;
                    v79:Disconnect();
                    v79 = nil;
                    v81:Disconnect();
                    v81 = nil;
                    v82:Disconnect();
                    v82 = nil;
                    local l_StringValue_0 = Instance.new("StringValue");
                    l_StringValue_0.Value = tostring(v77);
                    l_StringValue_0.Name = "Result";
                    l_StringValue_0.Parent = v70.Rig;
                    game.Debris:AddItem(l_StringValue_0, 2);
                    task.delay(2, function() --[[ Line: 472 ]]
                        -- upvalues: v70 (ref)
                        v70.AbilitiesDisabled = false;
                    end);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    if v70.Animations.c00lguiStart then
                        v70.Animations.c00lguiStart:Play();
                    end;
                    if v70.Animations.c00lguiLoop then
                        v70.Animations.c00lguiLoop:Play();
                    end;
                    local v93 = require(game.ReplicatedStorage.Modules.Network);
                    v93:FireConnection("DisableSprinting", "c00lgui", true);
                    local l_v2_SpeedMultiplier_0 = v2:CreateSpeedMultiplier(v70.Rig, 0.1, "c00lgui");
                    local l_v2_ProgressBar_0 = v2:CreateProgressBar("Using c00lgui", v70.Config.c00lguiWindupTime);
                    local v96 = os.clock();
                    repeat
                        task.wait();
                    until v70.Rig:FindFirstChild("Result") or os.clock() >= v96 + v70.Config.c00lguiWindupTime + 1;
                    if v70.Animations.c00lguiStart then
                        v70.Animations.c00lguiStart:Stop();
                    end;
                    if v70.Animations.c00lguiLoop then
                        v70.Animations.c00lguiLoop:Stop();
                    end;
                    if v70.Animations.c00lguiEnd then
                        v70.Animations.c00lguiEnd:Play(0);
                    end;
                    v93:FireConnection("DisableSprinting", "c00lgui", false);
                    l_v2_SpeedMultiplier_0:Destroy();
                    l_v2_ProgressBar_0:Destroy();
                end;
                return;
            end;
        end
    }, 
    Inject = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://79352712393168", 
        pathfindIcon = "rbxassetid://106052937163461", 
        cursorIcon = "rbxassetid://124419040716623", 
        aimlessIcon = "rbxassetid://79352712393168", 
        FlavorText = "[Aimless]", 
        Callback = function(v97, v98) --[[ Line: 518 ]] --[[ Name: Callback ]]
            -- upvalues: v41 (copy)
            if game["Run Service"]:IsServer() then
                v97.PathfindType = v97.PathfindType % #v41 + 1;
                return v97.PathfindType;
            else
                if game["Run Service"]:IsClient() then
                    local v99 = v41[v98];
                    if v99 then
                        local l_InjectUI_0 = v97.Player.PlayerGui.TemporaryUI:FindFirstChild("InjectUI");
                        if l_InjectUI_0 then
                            l_InjectUI_0:Destroy();
                        end;
                        local v101 = v97.Config.InjectTemplate:Clone();
                        v101.Label.Text = ("clone movement type: %*"):format((tostring(v99.Type)));
                        v101.Name = "InjectUI";
                        v101.Parent = v97.Player.PlayerGui.TemporaryUI;
                        game.Debris:AddItem(v101, 2);
                        game.TweenService:Create(v101, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                            BackgroundTransparency = 1
                        }):Play();
                        game.TweenService:Create(v101.Label, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                            TextTransparency = 1
                        }):Play();
                        game.TweenService:Create(v101.UIStroke, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                            Transparency = 1
                        }):Play();
                        local l_Inject_0 = v97.Behavior.Abilities.Inject;
                        l_Inject_0.Icon = l_Inject_0[("%*Icon"):format(v99.Type)] or l_Inject_0.Icon;
                        v97.Behavior.Abilities.Inject.FlavorText = ("[%*]"):format((v99.Type:gsub("^%l", string.upper)));
                    end;
                end;
                return;
            end;
        end
    }
};
v0.Created = function(_, v104) --[[ Line: 549 ]] --[[ Name: Created ]]
    -- upvalues: v17 (copy)
    if game["Run Service"]:IsServer() then
        v104.PathfindType = 1;
        return;
    else
        if game["Run Service"]:IsClient() and v104.Player == game.Players.LocalPlayer then
            require(game.ReplicatedStorage.Modules.CloneLifetimeUI).Attach(v104.Rig, v104);
            task.spawn(function() --[[ Line: 554 ]]
                -- upvalues: v104 (copy), v17 (ref)
                local v105 = v104.Config.DexTemplate:Clone();
                v105.Parent = v104.Player.PlayerGui:FindFirstChild("TemporaryUI");
                v104.Rig.Humanoid.HealthChanged:Connect(function(v106) --[[ Line: 560 ]]
                    -- upvalues: v105 (copy)
                    if v106 <= 0 then
                        v105:Destroy();
                    end;
                end);
                v104.Rig.AncestryChanged:Connect(function(_, v108) --[[ Line: 561 ]]
                    -- upvalues: v105 (copy)
                    if not v108 then
                        v105:Destroy();
                    end;
                end);
                while task.wait(0.1) and v104.Rig.Parent do
                    local v109 = v17(v104);
                    if v109 and v105.Adornee ~= v109 then
                        v105.Adornee = v109;
                    end;
                end;
            end);
        end;
        return;
    end;
end;
return v0;
-- unrelated custom edit
]==========];originals[target]=target.Source end
do local target=put([==========[ReplicatedStorage/Assets/Survivors/007n7/Config]==========],"ModuleScript");target.Source=[==========[local v0 = {
    DisplayName = "007n7", 
    Quote = "\"all your base are belong 2 me\"", 
    Credits = "", 
    Class = "Survivalist", 
    RenderImage = "rbxassetid://97831052846546", 
    Price = 500, 
    Speed = 12, 
    CloneCooldown = 27, 
    CloneAmount = 1, 
    CloneLifetime = 10,
    CursorCloneLifetime = 5, 
    CloneSpeed = 26, 
    CloneControlWindup = 0.1, 
    CloneAbilitiesDisabledTime = 3, 
    InvisibilityTime = 5, 
    SlownessTime = 10, 
    c00lguiCooldown = 50, 
    c00lguiWindupTime = 5.5, 
    c00lguiTemplate = script.c00lgui, 
    InjectCooldown = 0, 
    InjectTemplate = script.InjectUI, 
    DexTemplate = script.DexUI, 
    Expressions = {
        Happy = "rbxassetid://73681026143116", 
        Default = "rbxassetid://113636964019707", 
        Hurt = "rbxassetid://120964970637371", 
        Injured = "rbxassetid://90397620676516", 
        Dead = "rbxassetid://135205642944949", 
        Drinking = "rbxassetid://136500513030872", 
        Concentrating = "rbxassetid://92883468581918"
    }, 
    Animations = {
		c00lguiStart = "rbxassetid://777777777777777"
    }, 
    Sounds = {
		c00lguiActivated = "rbxassetid://95706213284527"
    }, 
    TextInteractions = {
        Requests = {
            ElliotPizza = {
                "I know you aren\226\128\153t too pleased to see me, I can tell. But can we put our differences aside for once?", 
                "You have all the right to deny me service, but I\226\128\153ll still ask for a pizza slice, if that\226\128\153s okay..", 
                "I hate to ask, but I really need something to keep me going..", 
                "My family hasn\226\128\153t been the best to you and your work, but I\226\128\153d be thankful for a slice of pizza..", 
                "Can I ask for something? It\226\128\153s okay if you refuse, I can understand.."
            }, 
            BuildermanSentry = {
                "A sentry here should be good..", 
                "One sentry over here would be a good spot, I think..", 
                "A sentry over here should work..", 
                "Can you put down a sentry over here?", 
                "Are you able to put a sentry down over this spot?"
            }, 
            BuildermanDispenser = {
                "Are you able to put down a dispenser over here?", 
                "I won\226\128\153t do anything funny. I just think a dispenser would be a good spot here..", 
                "Can you put a dispenser here?", 
                "A dispenser could be of use over in this spot..", 
                "Could you put a dispenser here? If that\226\128\153s okay."
            }, 
            DusekkarProtection = {
                "A little protection over here..!", 
                "Could I have some of your magic to protect me?", 
                "Your skill is useful, reminds me a lot of... nevermind. Can I have a little protection..?", 
                "Quick, use your magic..!", 
                "Could you use your spell to shield me from their attack?"
            }, 
            HemmorhageAsk = {
                "I.. I don't mean to be trouble, just... I'm bleeding.", 
                "I'm er.. bleeding, quite a bit... I need to ask for your help.", 
                "Please... I won't bother you with anything, just.. just something to help with this bleeding...", 
                "D-Don't misunderstand! I just... need help with this deep wound I got..", 
                "I'll be out of your hair..! I just.. need some quick help with this bleeding problem..."
            }
        }, 
        Thanks = {
            Regular = {
                "I... don\226\128\153t deserve this.. Thank you.", 
                "Thank you for trusting me..", 
                "Thank you very much.", 
                "I wasn\226\128\153t.. expecting this, thank you.", 
                "Thank you. I\226\128\153m glad you trust me.", 
                "Thank you so much. I\226\128\153ll try to pay it forward."
            }, 
            ElliotPizza = {
                {
                    "007n7: ...Uh.. T-Thank you...", 
                    "Elliot: ...", 
                    "Elliot: Just get going."
                }, 
                {
                    "007n7: Thank you.. a lot for this.", 
                    "Elliot: ...", 
                    "007n7: ..."
                }
            }
        }
    }
};
v0.Information = {
    {
        Separator = "GENERAL INFO"
    }, 
    {
        Header = "007N7", 
        Text = "Previously infamous for their exploits, he had a change of heart after gaining a son, only to then lose him after a series of unfortunate events. With a smaller copy of the c00lgui on him, he's able to teleport far in the map, as well as create a duplicate of himself if need be.\n"
    }, 
    {
        Header = "STATS", 
        Text = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\133\226\152\134\n" .. ("Health: %*\n"):format(v0.Health or 100) .. ("Regular Speed: %*\n"):format(v0.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v0.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v0.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v0.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v0.StaminaGain or 20)
    }, 
    {
        Separator = "PASSIVES"
    }, 
    {
        Image = nil, 
        Header = "DEX", 
        Quote = "\"get saveinstance()'d skrub\" - loser #4854", 
        Text = "007n7 will always be able to see the location of the furthest survivor spawn from him.\n"
    }, 
    {
        Separator = "ABILITIES"
    }, 
    {
        Image = "rbxassetid://83534637834767", 
        Header = "CLONE", 
        Quote = "\"YOUTUBE THIS IS NOT FUN\" - victim", 
        Text = ("Cooldown: %*s\n"):format(v0.CloneCooldown) .. ("When activated, 007n7 taps into his exploits to create a clone of himself that lives for %*s before dying.\n"):format(v0.CloneLifetime) .. ("Upon creating a clone, 007n7 is given <b>Invisibility IV</b> and <b>Undetectable I</b> for %*s.\n"):format(v0.InvisibilityTime) .. "The clone, by default, will wander aimlessly, but this can be changed through using the <b>Inject</b> ability (see below).\n"
    }, 
    {
        Image = "rbxassetid://89910721511648", 
        Header = "C00LGUI", 
        Quote = "\"where's my house\" - victim", 
        Text = ("Cooldown: %*s\n"):format(v0.c00lguiCooldown) .. ("007n7 stands in place for %*s before teleporting away to the furthest survivor spawn location from him.\n"):format(v0.c00lguiWindupTime) .. "Being hit during this ability cancels it immediately.\n"
    }, 
    {
        Image = "rbxassetid://85844834952266", 
        Header = "INJECT", 
        Quote = "\"dude stop hacking kid\" - victim", 
        Text = ("Cooldown: %*s\n"):format(v0.InjectCooldown) .. "Upon activation, the clones created using 007n7's Clone ability will have their movement type switched.\n" .. "1. Aimless Wandering\n" .. "\tThe clone wanders around randomly & aimlessly\n" .. "2. Pathfinding\n" .. "\tThe clone pathfinds to the furthest survivor spawn\n" .. "3. Cursor\n" .. "\tThe clone moves towards the player's cursor\n"
    }
};
return v0;
-- unrelated custom edit
]==========];originals[target]=target.Source end
do local target=put([==========[ServerStorage/Assets/Survivors/007n7/Config]==========],"ModuleScript");target.Source=[==========[local v0 = {
    DisplayName = "007n7", 
    Quote = "\"all your base are belong 2 me\"", 
    Credits = "", 
    Class = "Survivalist", 
    RenderImage = "rbxassetid://97831052846546", 
    Price = 500, 
    Speed = 12, 
    CloneCooldown = 27, 
    CloneAmount = 1, 
    CloneLifetime = 10,
    CursorCloneLifetime = 5, 
    CloneSpeed = 26, 
    CloneControlWindup = 0.1, 
    CloneAbilitiesDisabledTime = 3, 
    InvisibilityTime = 5, 
    SlownessTime = 10, 
    c00lguiCooldown = 50, 
    c00lguiWindupTime = 5.5, 
    c00lguiTemplate = script.c00lgui, 
    InjectCooldown = 0, 
    InjectTemplate = script.InjectUI, 
    DexTemplate = script.DexUI, 
    Expressions = {
        Happy = "rbxassetid://73681026143116", 
        Default = "rbxassetid://113636964019707", 
        Hurt = "rbxassetid://120964970637371", 
        Injured = "rbxassetid://90397620676516", 
        Dead = "rbxassetid://135205642944949", 
        Drinking = "rbxassetid://136500513030872", 
        Concentrating = "rbxassetid://92883468581918"
    }, 
    Animations = {
        c00lguiStart = "rbxassetid://71164389345759"
    }, 
    Sounds = {
        c00lguiActivated = "rbxassetid://88730833027112"
    }, 
    TextInteractions = {
        Requests = {
            ElliotPizza = {
                "I know you aren\226\128\153t too pleased to see me, I can tell. But can we put our differences aside for once?", 
                "You have all the right to deny me service, but I\226\128\153ll still ask for a pizza slice, if that\226\128\153s okay..", 
                "I hate to ask, but I really need something to keep me going..", 
                "My family hasn\226\128\153t been the best to you and your work, but I\226\128\153d be thankful for a slice of pizza..", 
                "Can I ask for something? It\226\128\153s okay if you refuse, I can understand.."
            }, 
            BuildermanSentry = {
                "A sentry here should be good..", 
                "One sentry over here would be a good spot, I think..", 
                "A sentry over here should work..", 
                "Can you put down a sentry over here?", 
                "Are you able to put a sentry down over this spot?"
            }, 
            BuildermanDispenser = {
                "Are you able to put down a dispenser over here?", 
                "I won\226\128\153t do anything funny. I just think a dispenser would be a good spot here..", 
                "Can you put a dispenser here?", 
                "A dispenser could be of use over in this spot..", 
                "Could you put a dispenser here? If that\226\128\153s okay."
            }, 
            DusekkarProtection = {
                "A little protection over here..!", 
                "Could I have some of your magic to protect me?", 
                "Your skill is useful, reminds me a lot of... nevermind. Can I have a little protection..?", 
                "Quick, use your magic..!", 
                "Could you use your spell to shield me from their attack?"
            }, 
            HemmorhageAsk = {
                "I.. I don't mean to be trouble, just... I'm bleeding.", 
                "I'm er.. bleeding, quite a bit... I need to ask for your help.", 
                "Please... I won't bother you with anything, just.. just something to help with this bleeding...", 
                "D-Don't misunderstand! I just... need help with this deep wound I got..", 
                "I'll be out of your hair..! I just.. need some quick help with this bleeding problem..."
            }
        }, 
        Thanks = {
            Regular = {
                "I... don\226\128\153t deserve this.. Thank you.", 
                "Thank you for trusting me..", 
                "Thank you very much.", 
                "I wasn\226\128\153t.. expecting this, thank you.", 
                "Thank you. I\226\128\153m glad you trust me.", 
                "Thank you so much. I\226\128\153ll try to pay it forward."
            }, 
            ElliotPizza = {
                {
                    "007n7: ...Uh.. T-Thank you...", 
                    "Elliot: ...", 
                    "Elliot: Just get going."
                }, 
                {
                    "007n7: Thank you.. a lot for this.", 
                    "Elliot: ...", 
                    "007n7: ..."
                }
            }
        }
    }
};
v0.Information = {
    {
        Separator = "GENERAL INFO"
    }, 
    {
        Header = "007N7", 
        Text = "Previously infamous for their exploits, he had a change of heart after gaining a son, only to then lose him after a series of unfortunate events. With a smaller copy of the c00lgui on him, he's able to teleport far in the map, as well as create a duplicate of himself if need be.\n"
    }, 
    {
        Header = "STATS", 
        Text = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\133\226\152\134\n" .. ("Health: %*\n"):format(v0.Health or 100) .. ("Regular Speed: %*\n"):format(v0.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v0.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v0.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v0.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v0.StaminaGain or 20)
    }, 
    {
        Separator = "PASSIVES"
    }, 
    {
        Image = nil, 
        Header = "DEX", 
        Quote = "\"get saveinstance()'d skrub\" - loser #4854", 
        Text = "007n7 will always be able to see the location of the furthest survivor spawn from him.\n"
    }, 
    {
        Separator = "ABILITIES"
    }, 
    {
        Image = "rbxassetid://83534637834767", 
        Header = "CLONE", 
        Quote = "\"YOUTUBE THIS IS NOT FUN\" - victim", 
        Text = ("Cooldown: %*s\n"):format(v0.CloneCooldown) .. ("When activated, 007n7 taps into his exploits to create a clone of himself that lives for %*s before dying.\n"):format(v0.CloneLifetime) .. ("Upon creating a clone, 007n7 is given <b>Invisibility IV</b> and <b>Undetectable I</b> for %*s.\n"):format(v0.InvisibilityTime) .. "The clone, by default, will wander aimlessly, but this can be changed through using the <b>Inject</b> ability (see below).\n"
    }, 
    {
        Image = "rbxassetid://89910721511648", 
        Header = "C00LGUI", 
        Quote = "\"where's my house\" - victim", 
        Text = ("Cooldown: %*s\n"):format(v0.c00lguiCooldown) .. ("007n7 stands in place for %*s before teleporting away to the furthest survivor spawn location from him.\n"):format(v0.c00lguiWindupTime) .. "Being hit during this ability cancels it immediately.\n"
    }, 
    {
        Image = "rbxassetid://85844834952266", 
        Header = "INJECT", 
        Quote = "\"dude stop hacking kid\" - victim", 
        Text = ("Cooldown: %*s\n"):format(v0.InjectCooldown) .. "Upon activation, the clones created using 007n7's Clone ability will have their movement type switched.\n" .. "1. Aimless Wandering\n" .. "\tThe clone wanders around randomly & aimlessly\n" .. "2. Pathfinding\n" .. "\tThe clone pathfinds to the furthest survivor spawn\n" .. "3. Cursor\n" .. "\tThe clone moves towards the player's cursor\n"
    }
};
return v0;
-- unrelated custom edit
]==========];originals[target]=target.Source end
do local target=put([==========[ReplicatedStorage/Modules/DamageRules]==========],"ModuleScript");target.Source=[==========[-- Both damage routes call this once, before victim resistance is applied.
local DamageRules={}
function DamageRules.ScaleDamage(source,damage)
 if not source then return damage end
 if source:IsA("Player") then source=source.Character end
 if not source then return damage end
 local reduction=tonumber(source:GetAttribute("WeaknessNerf")) or 0
 return damage*math.clamp(1-reduction/100,0,1)
end
return DamageRules

-- unrelated custom edit
]==========];originals[target]=target.Source end
do local target=put([==========[ReplicatedStorage/Modules/Hitboxes]==========],"ModuleScript");target.Source=[==========[local FBGhostHitboxFilterV1 = true
-- So, I've been trying to improve the engine recently and I just though: WHY NOT JUST RECODE EVERYTHING?????????????????
-- also improving my comments!
-- skiddy katamari will say this is trash because her engine needs to be better than anything

-- // services:
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local AnalyticsService = game:GetService("AnalyticsService")
local isStudio = RunService:IsStudio()
local isServer = RunService:IsServer()

-- // modules:
local Ragdolls = require(ReplicatedStorage.Modules.Ragdolls)
local Util = require(ReplicatedStorage.Modules.Util)
local AchievementUtil = require(ReplicatedStorage.Modules.AchievementUtil)
local Actors = require(ReplicatedStorage.Modules.Actors)
local Network = require(ReplicatedStorage.Modules.Network)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Stats = require(ReplicatedStorage.Modules.Stats)
local Statuses = require(ReplicatedStorage.Modules.Statuses)

-- // new modules (these were originally not on forsaken neither on aeternus)
local Janitor = require(ReplicatedStorage.Modules.Misc.Janitor) -- expect to see this alot (maid will still be here to keep compatibility)
local CoreLoader = require(ReplicatedStorage.CoreLoader)
local Signal = require(ReplicatedStorage.Modules.Misc.Signal) -- why doesn't forsaken use this module

local SlasherSupport = require(ReplicatedStorage.Modules.SlasherSupport)
local Hitboxes = {}


-- new function to prevent wall clipping (aka. hitting someone if they are behind an wall)
local function PreventWallClip(pOrigin, pTargetPos, pExcludeChar)
	local diff = pTargetPos - pOrigin
	local dist = diff.Magnitude
	if dist > 10 then
		pTargetPos = pOrigin + diff.Unit * 10
		dist = 10
	end
	if dist < 0.1 then
		return pTargetPos
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { workspace.Players, pExcludeChar, workspace:FindFirstChild("Hitboxes") }

	local raycastResult = workspace:Raycast(pOrigin, diff, rayParams)
	if not raycastResult then
		return pTargetPos
	end

	local safeDist = math.max(raycastResult.Distance - 0.5, 0)
	return pOrigin + diff.Unit * safeDist
end


local function GetDictionaryLength(dict)
	local count = 0
	for _, _ in pairs(dict) do
		count += 1
	end
	return count
end


function Hitboxes.LineOfSight(_, origin, targetChar)
	local player = Players:GetPlayerFromCharacter(targetChar)

	if player then
		local _ = Actors.CurrentActors[player]
	end

	targetChar:FindFirstChild("Humanoid")

	local hasReplicating = targetChar:FindFirstChild("QueryHitbox") and (player and targetChar:HasTag("Replicating"))
	local raycastParams = RaycastParams.new()

	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = if not typeof(origin == "Vector3") then {
		workspace.Players,
		targetChar,
		origin
	} else {
			workspace.Players,
			targetChar
		}
	raycastParams.CollisionGroup = tostring(typeof(origin) ~= "Vector3" and (not not origin.PrimaryPart and origin.PrimaryPart.CollisionGroup) or "Killers")

	local function partCanBlock(hitPart)
		local isHitbox = hitPart:GetAttribute("Hitbox") or (hitPart.CanCollide or hitPart.Transparency < 1)
		local hitHumanoid = hitPart.Parent:FindFirstChild("Humanoid")

		if isHitbox and not hitHumanoid then
			return true
		end

		raycastParams:AddToFilter(hitPart)

		if hitHumanoid then
			raycastParams:AddToFilter(hitHumanoid.Parent)
		end

		return false
	end

	if typeof(origin) == "Vector3" then
	else
		local originPlayer = Players:GetPlayerFromCharacter(origin)
		local originActor = originPlayer and Actors.CurrentActors[originPlayer]

		origin = originActor and originActor:GetPivot(false).Position or origin.PrimaryPart.Position
	end

	for _, child in ipairs(targetChar:GetChildren()) do
		if not child:IsA("BasePart") or not child.CanQuery or child:GetAttribute("Hitbox") then
			continue
		end

		local objectSpace = targetChar.PrimaryPart.CFrame:ToObjectSpace(child.CFrame)
		local targetPos = hasReplicating and targetChar.QueryHitbox.CFrame:ToWorldSpace(objectSpace).Position or child.Position
		local attempts = 0
		local raycastResult

		repeat
			raycastResult = workspace:Raycast(origin, targetPos - origin, raycastParams)
			attempts += 1
		until not raycastResult or partCanBlock(raycastResult.Instance) or attempts > 15

		if not raycastResult and attempts <= 15 then
			return true
		end
	end

	return false
end


local function guestHitClient(target, ...)
	if typeof(target) == "Instance" and target:IsA("Player") then
		Network:FireClientConnection(target, ...)
	end
end
local function guestIsPlayer(target)
	return typeof(target) == "Instance" and target:IsA("Player")
end
local function guestCharacter(subject)
	if typeof(subject) == "Instance" then
		if subject:IsA("Player") then return subject.Character end
		if subject:IsA("Model") then return subject end
	elseif typeof(subject) == "table" then
		return subject.Rig or subject.Character
	end
end
local function guestActor(subject, rig)
	local player = rig and Players:GetPlayerFromCharacter(rig)
	local actor = subject and Actors.CurrentActors[subject] or player and Actors.CurrentActors[player] or rig and Actors.CurrentActors[rig]
	if actor and actor.Rig == rig then return actor end
	for _, candidate in pairs(Actors.CurrentActors) do
		if candidate.Rig == rig then return candidate end
	end
end

function Hitboxes.CreateHitbox(_, creator, hitboxParams)
	local creatorChar = guestCharacter(creator)

	if not creatorChar or not creatorChar.PrimaryPart then
		return
	end

	local params = hitboxParams or {}
	local config = {
		Size = params.Size or Vector3.new(4, 7, 4),
		CFrameOffset = params.CFrameOffset or CFrame.new(0, 0, 0),
		CFrame = params.CFrame or nil,
		CastPoint = if params.CastPoint ~= nil then params.CastPoint else nil,
		Damage = params.Damage or 15,
		AbilityType = params.AbilityType or nil,
        BypassRagingPaceLinger = params.BypassRagingPaceLinger == true,
		Time = params.Time or 0.125,
		Knockback = params.Knockback or 0,
		HitMultiple = params.HitMultiple or false,
		PredictVelocity = params.PredictVelocity == nil or params.PredictVelocity,
		ExecuteOnKill = params.ExecuteOnKill or false,
		FriendlyFire = params.FriendlyFire or false,
		Team = params.Team,
		Target = params.Target,
		OnlyHitPlayers = params.OnlyHitPlayers or false,
		RagdollOnHit = params.RagdollOnHit or false,
		Hide = params.Hide or false,
		DeathProfile = params.DeathProfile or {},
		Shape = params.Shape or Enum.PartType.Block,
		ExcludeChars = params.ExcludeChars or {},
        HitFilter = params.HitFilter,
		Connections = params.Connections or {}
	}
	local overlapParams = OverlapParams.new()

	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = { creatorChar }

	local hitboxState = {
		TimePast = 0,
		HumanoidsDamaged = {},
		InvincibleProcs = {},
		Creator = creator,
		AbilityType = config.AbilityType,
		Damage = config.Damage,
		IsProjectile = if params.IsProjectile ~= nil then params.IsProjectile else config.CFrame ~= nil,

		OnHit = Signal.new(),
		OnEnded = Signal.new()
	}

	local hitboxJanitor = Janitor.new()
	hitboxJanitor:Add(hitboxState.OnHit, "Destroy")
	hitboxJanitor:Add(hitboxState.OnEnded, "Destroy")

	local function runCallback(callbackName, ...)
		if config.Connections[callbackName] then
			config.Connections[callbackName](...)
		end
	end

	function hitboxState.Cancel(_)
		hitboxState.Cancelled = true
		hitboxJanitor:Cleanup()
	end

	task.spawn(function()
		local creatorActor = guestActor(creator, creatorChar)

		while creatorChar.Parent and creatorChar.PrimaryPart and hitboxState.TimePast < config.Time and not hitboxState.Cancelled do
			local humanoidsDamaged = hitboxState.HumanoidsDamaged
			local hitCount = 0

			for _, _ in pairs(humanoidsDamaged) do
				hitCount += 1
			end

			if hitCount > 0 and not config.HitMultiple or creatorChar:GetAttribute("Stunned") or not Util:IsAlive(creatorChar) and not hitboxState.IsProjectile then
				break
			end

			local pivotCF = creatorActor and creatorActor:GetPivot(not not config.PredictVelocity) or creatorChar.PrimaryPart.CFrame
			local hitboxPart = Instance.new("Part")

			hitboxPart.Name = tostring(creator) .. "Hitbox"
			hitboxPart.Transparency = 1
			hitboxPart.CanCollide = false
			hitboxPart.CanTouch = false
			hitboxPart.CanQuery = false
			hitboxPart.CastShadow = false
			hitboxPart.Anchored = true
			hitboxPart.Shape = config.Shape
			hitboxPart.Size = typeof(config.Size) == "function" and config.Size() or config.Size
			hitboxPart.CFrame = typeof(config.CFrame) == "function" and config.CFrame() or (config.CFrame or pivotCF * if typeof(config.CFrameOffset) ~= "function" then config.CFrameOffset else config.CFrameOffset())
			hitboxPart.Parent = workspace:FindFirstChild("Hitboxes")
			hitboxState.Instance = hitboxPart

			task.delay(0.36, function()
				if hitboxPart and hitboxPart.Parent then hitboxPart:Destroy() end
			end)

			if config.Hide then
				hitboxPart:SetAttribute("Hidden", true)
			end

			if config.PredictVelocity then
				if typeof(creator) ~= "Instance" or not creator:IsA("Player") then
				end
			end

			local partsFound = workspace:GetPartsInPart(hitboxPart, overlapParams)

			table.sort(partsFound, function(partA, partB)
				local parentA = partA.Parent
				local parentB = partB.Parent
				local priorityA = parentA:GetAttribute("HitboxPriority") or 1
				local priorityB = parentB:GetAttribute("HitboxPriority") or 1

				if priorityA == priorityB then
					priorityA = (creatorChar.PrimaryPart.Position - partB.Position).Magnitude
					priorityB = (creatorChar.PrimaryPart.Position - partA.Position).Magnitude
				end

				return priorityB < priorityA
			end)

			local targetsHit = {}

			for _, hitPart in ipairs(partsFound) do
				local victimHumanoid = hitPart.Parent:FindFirstChildOfClass("Humanoid")

				if victimHumanoid and not victimHumanoid.Parent:HasTag("Ghost") and not (victimHumanoid.Health <= 0) and (not victimHumanoid.Parent:HasTag("Replicating") or not Players:GetPlayerFromCharacter(victimHumanoid.Parent) or hitPart.Name == "QueryHitbox") and ((not victimHumanoid.Parent:HasTag("SurvivorConstruct") or not config.OnlyHitPlayers) and not hitboxState.HumanoidsDamaged[victimHumanoid]) and (not config.Team or tostring(hitPart.Parent.Parent) == config.Team or tostring(hitPart.Parent:GetAttribute("Team")) == config.Team) and ((workspace:GetAttribute("FriendlyFire") or config.FriendlyFire or config.Team and config.Team == tostring(creatorChar.Parent) or tostring(hitPart.Parent:GetAttribute("Team")) ~= tostring(creatorChar.Parent) and tostring(hitPart.Parent.Parent) ~= tostring(creatorChar.Parent)) and (not config.Target or config.Target == victimHumanoid.Parent)) then
					local castOrigin = if not config.CastPoint then if config.CFrame then hitboxPart.CFrame.Position else creatorChar else if typeof(config.CastPoint) ~= "function" then config.CastPoint else config.CastPoint()

							if (config.CastPoint == false or Hitboxes:LineOfSight(castOrigin, victimHumanoid.Parent)) and not table.find(config.ExcludeChars, victimHumanoid.Parent) and not table.find(config.ExcludeChars, victimHumanoid) then
								if SlasherSupport.IsProtected(victimHumanoid.Parent, config.BypassRagingPaceLinger) then
									if not hitboxState.InvincibleProcs[victimHumanoid] then
										local victimPrimaryPart = victimHumanoid.Parent.PrimaryPart
										local invincibleFX = victimPrimaryPart and victimPrimaryPart:FindFirstChild("InvincibleFX")

										if invincibleFX and invincibleFX:FindFirstChild("Deflect") then
											Sounds:Play("invincibleDeflect", {
												Parent = victimPrimaryPart
											})
											invincibleFX.Deflect:Emit(1)
										end
									end

									hitboxState.InvincibleProcs[victimHumanoid] = true
								else
									local hitPriority = victimHumanoid.Parent:GetAttribute("HitboxPriority") or 1

									hitboxState.HumanoidsDamaged[victimHumanoid] = true
									table.insert(targetsHit, victimHumanoid)

									if not config.HitMultiple and hitPriority >= 0 then
										break
									end
								end
							end
						end
					end

					hitboxPart.Color = #targetsHit > 0 and Color3.new(0.5, 1, 0.5) or Color3.new(1, 0.25, 0.25)

					for i, victimHumanoid in ipairs(targetsHit) do
						local victimChar = victimHumanoid.Parent
                        -- Optional per-hitbox predicate, before damage and all victim hit reactions.
                        if config.HitFilter and not config.HitFilter(victimChar,hitboxState) then continue end
						local victimPrimaryPart = victimChar and (victimChar:IsA("Model") and victimChar.PrimaryPart)
						local rawDamage = typeof(config.Damage) == "number" and config.Damage or config.Damage(victimChar)
						local resistanceSum = 0
						local resistanceFolder = victimChar and victimChar:FindFirstChild("ResistanceMultipliers")

						for _, resistanceValue in pairs(resistanceFolder and resistanceFolder:GetChildren() or {}) do
							resistanceSum += resistanceValue.Value
						end

						local weakenedDamage = require(game.ReplicatedStorage.Modules.DamageRules).ScaleDamage(creatorChar, rawDamage)
						local finalDamage = weakenedDamage * (1 - math.min(resistanceSum - (creatorChar:GetAttribute("StrengthBuff") or 0), 100) / 100)

						if not victimPrimaryPart then
							continue
						end

						victimChar:SetAttribute("TimesHit", (victimChar:GetAttribute("TimesHit") or 0) + 1)
						runCallback("HitAbsolute", victimChar, i == 1)

						local victimPlayer = Players:GetPlayerFromCharacter(victimChar)
						local victimActor = guestActor(victimPlayer, victimChar)

						if victimActor and victimActor.Behavior and victimActor.Behavior.OnHit then
							local hitResponse = victimActor.Behavior:OnHit(
								victimActor,
								hitboxState,
								finalDamage
							)

							if hitResponse == "Ignored" then
								continue
							end

							if typeof(hitResponse) == "table"
								and typeof(hitResponse.DamageOverride) == "number" then

								finalDamage = math.max(0, hitResponse.DamageOverride)
							end

							if hitboxState.TimePast > config.Time then
								break
							end
						end

						local knockbackVal = not (typeof(config.Knockback) ~= "number" and typeof(config.Knockback) ~= "Vector3") and config.Knockback or config.Knockback(victimChar)
						local isKbVector = typeof(knockbackVal) == "Vector3"
						local kbDir = isKbVector and knockbackVal or hitboxPart.CFrame.LookVector

						if isKbVector or knockbackVal > 0 then
							local kbForce = (typeof(knockbackVal) == "Vector3" and knockbackVal or kbDir * knockbackVal) * 10

							if victimPlayer then
								guestHitClient(victimPlayer, "KB", "REMOTE_EVENT", Util:SerializeVector(kbForce))
							else
								victimPrimaryPart.AssemblyLinearVelocity = kbForce + victimPrimaryPart.AssemblyLinearVelocity / 2
							end
						end

						local deathProfile = Util:CopyTable(config.DeathProfile)

						if not deathProfile.Velocity then
							if isKbVector then
								deathProfile = {
									Velocity = kbDir * 10
								}
							elseif knockbackVal > 0 then
								deathProfile = {
									Velocity = kbDir * knockbackVal * 10
								}
							end
						end

						Ragdolls.AddProfile(victimChar, deathProfile)

						local damageDealt = finalDamage
						local overhealVal = victimHumanoid:GetAttribute("Overheal") or 0
						local shatterpointHP = victimChar:GetAttribute("ShatterpointHP") or 0
						local _ = victimHumanoid.Health + overhealVal + shatterpointHP
						local isVictimAlive = victimHumanoid.Health > 0
						local remainingOverheal = math.max(0, overhealVal - finalDamage)

						if remainingOverheal < (victimHumanoid:GetAttribute("OverhealDecayMin") or 0) then
							victimHumanoid:SetAttribute("OverhealDecayMin", remainingOverheal > 0 and remainingOverheal or nil)
						end

						local damageToApply = finalDamage - overhealVal

						if damageToApply > 0 and shatterpointHP > 0 then
							local shatterDamage = damageToApply * (victimChar:GetAttribute("ShatterpointResistance") or 1)

							if shatterDamage > 0 then
								local victimBehaviorActor = guestActor(victimPlayer, victimChar)

								if victimBehaviorActor and victimBehaviorActor.Behavior and victimBehaviorActor.Behavior.sv_DamageCrystalHP then
									victimBehaviorActor.Behavior:sv_DamageCrystalHP(victimBehaviorActor, shatterDamage)
								else
									victimChar:SetAttribute("ShatterpointHP", (math.max(0, shatterpointHP - shatterDamage)))
								end

								local shatterRemainder = shatterDamage - shatterpointHP

								damageDealt = shatterDamage + overhealVal
								damageToApply = not (shatterRemainder > 0) and 0 or shatterRemainder
							end
						end

						local finalDeductibleDamage = math.max(0, damageToApply)
						local victimPosInt16 = Vector3int16.new(victimPrimaryPart.Position.X, victimPrimaryPart.Position.Y, victimPrimaryPart.Position.Z)
						local isKilled = victimHumanoid.Health - finalDeductibleDamage <= 0
						local creatorBehaviorActor = guestActor(creator, creatorChar)

						if creatorBehaviorActor then
							local _, _ = pcall(function()
								return creatorBehaviorActor.Behavior.OnInflictedDamage(creatorBehaviorActor, victimChar, (math.min(victimHumanoid.Health, damageDealt)))
							end)
						end

						if isVictimAlive and isKilled then
							local protectionPlayerName = victimChar:GetAttribute("DusekkarProtected")
							local protectionPlayer = protectionPlayerName and Players:FindFirstChild(protectionPlayerName)

							if protectionPlayer then
								local protectorChar = protectionPlayer.Character

								print(`dusekkar moment ({ victimChar } protected by { protectionPlayer })`)
								Actors:IncrementActorStats(protectionPlayer, {
									Action = "Prevented the death of a Survivor",
									Money = 10,
									EXP = 30
								})
								victimChar:SetAttribute("DusekkarProtected", nil)
								protectorChar:SetAttribute("Protecting", nil)
								AchievementUtil:IncrementAchievementProgress(protectionPlayer, "DusekkarUbercharge")

								return
							end

							if tostring(victimChar.Parent) == "Survivors" then
								if guestIsPlayer(creator) then
									Stats:UpdatePlayerStat(creator, "Kills", "Add", 1)
								end

								if creatorBehaviorActor then
									creatorBehaviorActor.TotalKills =
										(creatorBehaviorActor.TotalKills or 0) + 1

									local ok, result = pcall(function()
										AnalyticsService:LogCustomEvent(creator, "TotalKills", 1, {
											[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = `Character - { creatorBehaviorActor.ActorName }`
										})
									end)

									if not ok then
										warn(`[AnalyticsService]: Failed to log custom event: TotalKills due to: { result }`)
									end
								end
							end

							local creatorVoicelines = creatorBehaviorActor and creatorBehaviorActor.Config.Voicelines

							if creatorVoicelines and not victimChar:GetAttribute("ExecutionsDisabled") then
								local killType = "Kill"

								if isServer then
									local RoundManager = require(game.ServerScriptService.Server.Systems.Core.RoundManager)

									if RoundManager and RoundManager.CurrentSession and RoundManager.CurrentSession.LastSurvivorAlive then
										killType = "LastKill"
									end
								end

								for _, actionName in ipairs({
									killType,
									"Kill"
									}) do
									if creatorVoicelines[`{ actionName }{ tostring(victimChar:GetAttribute("SkinName")) }`] then
										Sounds:PlayVoiceline(creatorBehaviorActor, `Kill{ tostring(victimChar:GetAttribute("SkinName")) }`)

										break
									end

									if creatorVoicelines[`{ actionName }{ victimChar.Name }`] then
										Sounds:PlayVoiceline(creatorBehaviorActor, `Kill{ victimChar.Name }`)

										break
									end

									if creatorVoicelines[`{ actionName }`] then
										Sounds:PlayVoiceline(creatorBehaviorActor, "Kill")

										break
									end
								end
							end

							local RoundManager = game.ServerScriptService.Server.Systems.Core.RoundManager
							local lib = require(RoundManager)

							if tostring(victimChar.Parent) == "Survivors" and (lib.CurrentSession and lib.CurrentSession.TimePast or isStudio or workspace:GetAttribute("Testing")) then
								lib:AddTime(nil, victimActor and victimActor.TimeAddMultiplier or 1, true)

								if creatorBehaviorActor and creatorBehaviorActor.Behavior and creatorBehaviorActor.Behavior.OnKill then
									local ok, result = pcall(function()
										return creatorBehaviorActor.Behavior.OnKill(creatorBehaviorActor, victimChar)
									end)

									if not ok then
										warn(`[{ script }/CreateHitbox]: Failed to call .OnKill() due to: { result }`)
									end
								end

								require(game.ServerScriptService.Server.Systems.Core.EventHandlerServer):CallMethod("OnPlayerKilled", creator, victimPlayer)
								if guestIsPlayer(creator) then
									Actors:IncrementActorStats(creator, {
										Action = "Killed a Survivor", Money = 15, EXP = 45
									})
								end
							end

							require(game.ServerScriptService.Server.Systems.Data.CombatStatistics):RecordDamage(creator,creatorChar,victimChar)
							if config.ExecuteOnKill and guestIsPlayer(creator) and creatorBehaviorActor and not victimChar:GetAttribute("ExecutionsDisabled") and not (creatorBehaviorActor.AbilityDisablers or {}).Execution then
								local skinName = victimChar:GetAttribute("SkinName")
								local executionAnimName = nil

								if not creatorBehaviorActor then
									warn("Hitboxes: Non-Actor attempted to Execute!")
								else
									executionAnimName = if not skinName or (skinName == "" or not creatorBehaviorActor.Config.Animations[`Execution{ skinName }`]) then not creatorBehaviorActor.Config.Animations[`Execution{ victimChar.Name }`] and "Execution" or `Execution{ victimChar.Name }` else `Execution{ skinName }`
								end

								local executionAnimConfig = creatorBehaviorActor and creatorBehaviorActor.Config.Animations[executionAnimName]

								if executionAnimConfig and executionAnimConfig.KillerRig and executionAnimConfig.PlayerRig then
									task.spawn(function()
										Statuses:RemoveStatuses(victimChar, true)
										Util:GiveStackableAttribute(victimChar, "BeingExecuted", `{ creatorBehaviorActor.Player.Name }Execution`, 10)

										local killerTrack = creatorBehaviorActor.Cache[`{ executionAnimName }Anim`]

										if not killerTrack then
											killerTrack = Util:LoadAnimationFromID(creatorBehaviorActor.Rig, executionAnimConfig.KillerRig, false)
											creatorBehaviorActor.Cache[`{ executionAnimName }Anim`] = killerTrack
										end

										local killerPrimaryPart = creatorBehaviorActor.Rig.PrimaryPart
										local victimTrack = Util:LoadAnimationFromID(victimChar, executionAnimConfig.PlayerRig, false)
										local isExecutionFinished = false
										local stateConn = nil

										stateConn = victimHumanoid.StateChanged:Connect(function(_, newState)
											if newState == Enum.HumanoidStateType.Dead then
												isExecutionFinished = true

												if stateConn then
													stateConn:Disconnect()
													hitboxJanitor:Remove("Execution_" .. victimHumanoid.Name)
												end

												guestHitClient(creator, "Hit", "UREMOTE_EVENT", damageDealt, victimPosInt16, nil, true)
											end
										end)

										hitboxJanitor:Add(stateConn, "Disconnect", "Execution_" .. victimHumanoid.Name)

										Util:GiveInvincible(creatorChar, "Executing")
										Util:SetUpCutscene(creatorBehaviorActor.Rig, victimChar, executionAnimConfig.PlayerCFrameOffset, "Execution")
										task.delay(killerTrack.Length + 1.5, function()
											Util:RemoveInvincible(creatorChar, "Executing")
										end)
										creatorBehaviorActor:DisableAbilities("Execution", true)
										task.delay(killerTrack.Length, function()
											if stateConn then
												stateConn:Disconnect()
												hitboxJanitor:Remove("Execution_" .. victimHumanoid.Name)
											end

											if not isExecutionFinished then
												isExecutionFinished = true
												guestHitClient(creator, "Hit", "UREMOTE_EVENT", damageDealt, victimPosInt16, nil, true)
											end

											creatorBehaviorActor:DisableAbilities("Execution", false)
											Util:ToggleAnchored(creatorBehaviorActor.Rig, "Execution", false)
											Util:ToggleAnchored(victimChar, "Execution", false)
											Util:RemoveStackableAttribute(victimChar, "NoItems", "Execution")
											victimHumanoid.Health = 0
											victimHumanoid:ChangeState(Enum.HumanoidStateType.Dead)
										end)
										killerTrack:Play(0)
										victimTrack:Play(0)

										local executionSound = creatorBehaviorActor.Config.Sounds[executionAnimName]

										Sounds:Play(executionSound, {
											Parent = killerPrimaryPart
										})

										if creatorBehaviorActor.Behavior.OnExecution then
											creatorBehaviorActor.Behavior:OnExecution(creatorBehaviorActor, victimChar, {
												victimInfo = victimActor,
												Tracks = {
													Killer = killerTrack,
													Victim = victimTrack
												}
											})
										end

										if creatorBehaviorActor.Behavior.OnExecutionClient then
											guestHitClient(creatorBehaviorActor.Player, "OnExecutionClientAsync", "REMOTE_EVENT", victimChar)
										end
									end)

									return
								end
							end
						end

						if config.RagdollOnHit then
							local ragdollTime = typeof(config.RagdollOnHit) == "number" and config.RagdollOnHit or 2

							Ragdolls.EnableRagdoll(victimChar, ragdollTime)
						end

						victimChar:SetAttribute("RecentAttacker", (tostring(creator)))
						victimChar:SetAttribute("RecentAttackerTime", os.clock())

						if victimHumanoid:GetAttribute("Overheal") then
							victimHumanoid:SetAttribute("Overheal", remainingOverheal > 0 and remainingOverheal or nil)
						end

						if finalDeductibleDamage>0 then require(game.ServerScriptService.Server.Systems.Data.CombatStatistics):RecordDamage(creator,creatorChar,victimChar)end
						victimHumanoid.Health = victimHumanoid.Health - finalDeductibleDamage

						if victimHumanoid.Health <= 0 then
							victimHumanoid:SetAttribute("Overheal", nil)
							victimHumanoid:ChangeState(Enum.HumanoidStateType.Dead)
						end

						runCallback("Hit", victimChar, i == 1)
						hitboxState.OnHit:Fire(victimChar, i == 1)

						guestHitClient(creator, "Hit", "UREMOTE_EVENT", damageDealt, victimPosInt16, nil, victimHumanoid.Health <= 0)
					end

					local stateRef = hitboxState

					stateRef.TimePast = stateRef.TimePast + RunService.Heartbeat:Wait()
				end

				runCallback("Ended")
				hitboxState.OnEnded:Fire()
			end)

	task.delay(config.Time + 1, function()
		hitboxJanitor:Cleanup()
	end)

	return hitboxState
end


function Hitboxes.Start(_)
	if isServer then
		local Folder = Instance.new("Folder")

		Folder.Name = "Hitboxes"
		Folder.Parent = workspace
	end
end


function Hitboxes.CreateMainAbilityHitbox(self, creator, options)
	local params = table.clone(options or {})
	if params.AbilityType == nil then params.AbilityType = "MainAbility" end
	if params.IsProjectile == nil then params.IsProjectile = false end
	return self:CreateHitbox(creator, params)
end

return Hitboxes

-- unrelated custom edit
]==========];originals[target]=target.Source end
do local target=put([==========[ReplicatedStorage/Modules/Util]==========],"ModuleScript");target.Source=[==========[local t1 = {}
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Janitor = require(game.ReplicatedStorage.Modules.Misc.Janitor) -- maid sucks
local v11 = RunService:IsClient()
local v12 = RunService:IsServer()
local Initializer = require(game.ReplicatedStorage.Initializer)
local Network = require(game.ReplicatedStorage.Modules.Network)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local spawn = task.spawn
local floor = math.floor
local sqrt = math.sqrt
local t2 = {
	Head = true,
	Torso = true,
	["Left Arm"] = true,
	["Left Leg"] = true,
	["Right Arm"] = true,
	["Right Leg"] = true
}

PhysicalProperties.new(0.01, 0, 0, 0, 0)

local physicalProperties = PhysicalProperties.new(0.7, 0.15, 0, 2, 2)

t1.KillerDistanceVector = Vector3.new(1, 4, 1)

function t1.RecursiveDestroy(_: {[any]: any}, t4: {[any]: any}) -- line: 43
	-- upvalues: t1 (copy)
	for _, v in pairs(t4) do
		if typeof(v) == "table" then
			t1:RecursiveDestroy(v)
		elseif typeof(v) == "Instance" then
			v:Destroy()
		end
	end
end
function t1.Lerp(_, p2, p3, p4) -- line: 53
	return p2 + (p3 - p2) * p4
end
function t1.SerializeVector(_: {[any]: any}, vector3: Vector3) -- line: 57
	local buf = buffer.create(12)
	local t6 = {
		vector3.X,
		vector3.Y,
		vector3.Z
	}

	for i, v in ipairs(t6) do
		buffer.writef32(buf, 4 * (i - 1), v)
	end

	return buf
end
function t1.DeserializeVector(_: {[any]: any}, p5: buffer) -- line: 70
	local function get(p6) -- line: 71
		-- upvalues: p5 (copy)
		return (buffer.readf32(p5, 4 * (p6 - 1)))
	end

	return (vector.create(buffer.readf32(p5, 0), buffer.readf32(p5, 4), (buffer.readf32(p5, 8))))
end
function t1.GetLocalTranslator(_) -- line: 78
	-- upvalues: Players (copy), LocalizationService (copy)
	local LocalPlayer = Players.LocalPlayer

	if not LocalPlayer then
		warn(`[{ script:GetFullName() }]: No local player found, returning...`)

		return
	end

	local ok, result = pcall(function() -- line: 85
		-- upvalues: LocalizationService (copy), LocalPlayer (copy)
		return LocalizationService:GetTranslatorForPlayer(LocalPlayer)
	end)

	if not ok then
		warn(`[{ script:GetFullName() }]: Failed to get translator for player: { LocalPlayer }, got: { result }`)

		return
	end

	return result
end
function t1.AddHitboxes(_: {[any]: any}, p8, s1: string) -- line: 97
	-- upvalues: physicalProperties (copy)
	local v55 = typeof(p8) == "table" and p8.Config or {}
	local v56 = typeof(p8) == "table" and p8.Rig or p8
	local t9 = {}

	assert(v56 and v56:IsA("Model"), "character must be a model")

	for _, v in ipairs({
		"CollisionHitbox",
		"QueryHitbox"
	}) do
		while v56:FindFirstChild(v) do
			v56[v]:Destroy()
		end
	end

	local clone = (((if not v55 then nil else (if not v55.Instances then v55.CollisionHitbox else v55.Instances.CollisionHitbox))) or game.ReplicatedStorage.Assets.Instances.CollisionHitbox):Clone()
	local v61 = clone:GetAttribute("CFrameOffset") or CFrame.new(0, 0.5, 0)

	clone.CFrame = v56.PrimaryPart.CFrame * v61
	clone.Name = "CollisionHitbox"

	local clone2 = (((if not v55 then nil else (if not v55.Instances then v55.QueryHitbox else v55.Instances.QueryHitbox))) or game.ReplicatedStorage.Assets.Instances.QueryHitbox):Clone()
	local v63 = clone:GetAttribute("CFrameOffset") or CFrame.new(0, -0.25, 0)

	clone2.CFrame = v56.PrimaryPart.CFrame * v63
	clone2.Name = "QueryHitbox"
	clone2.CanQuery = true
	clone2:SetAttribute("CFOffset", v63)

	local v64 = v56:HasTag("Replicating") and game.Players:GetPlayerFromCharacter(v56)

	for _, v in pairs({
		clone,
		clone2
	}) do
		local v67 = v == clone2 and v64
		local WeldConstraint = Instance.new("WeldConstraint")

		WeldConstraint.Enabled = not v67
		WeldConstraint.Name = "CollisionConnector"
		WeldConstraint.Parent = v
		WeldConstraint.Part1 = v
		WeldConstraint.Part0 = v56.PrimaryPart
		v.CollisionGroup = s1
		v.CustomPhysicalProperties = physicalProperties
		v.Anchored = v67
		v.Parent = v56
		t9[v.Name] = v
	end

	return t9
end
function t1.FixCharacter(_: {[any]: any}, p9, s2: string) -- line: 149
	-- upvalues: t2 (copy), physicalProperties (copy)
	local v72 = s2 or "Survivors"
	local t11 = {}

	for _, descendant in ipairs(p9:GetDescendants()) do
		if not descendant:GetAttribute("Hitbox") and descendant:IsA("BasePart") and descendant.CollisionGroup ~= "Ragdolls" then
			local v76 = (t2[descendant.Name] or p9:GetAttribute("CustomRig")) and p9 == descendant.Parent

			if v76 then
				table.insert(t11, descendant)
			end

			descendant.Anchored = false
			descendant.Massless = not v76 and descendant ~= p9.PrimaryPart

			if descendant ~= p9.PrimaryPart then
				descendant.CanCollide = false
				descendant.CanQuery = v76 or false
				descendant.CanTouch = v76 or false
				descendant.CollisionGroup = "None"

				if p9 ~= descendant.Parent then
					descendant.RootPriority = -2
				end
			else
				descendant.CanCollide = true
				descendant.CanQuery = true
				descendant.CanTouch = true
				descendant.CustomPhysicalProperties = physicalProperties
				descendant.CollisionGroup = v72
			end
		end
	end

	local v77 = 3.5 / #t11

	for _, v in ipairs(t11) do
		v.CustomPhysicalProperties = PhysicalProperties.new(v77, physicalProperties.Friction, physicalProperties.Elasticity, physicalProperties.FrictionWeight, physicalProperties.ElasticityWeight)
	end
end
function t1.GetEntityType(_: {[any]: any}, p10) -- line: 201
	local EntityType = p10:GetAttribute("EntityType")

	if EntityType then
		return EntityType == "Humanoid", EntityType
	end

	if p10:IsDescendantOf(workspace.Players) or p10:HasTag("SimulateSurvivor") then
		return true, "Humanoid"
	end

	if p10:GetAttribute("OwnerName") then
		return false, "Building"
	end

	return false, "Entity"
end
function t1.SnapToAxis(_: {[any]: any}, vector3: Vector3) -- line: 218
	local v85 = math.abs(vector3.X)
	local v86 = math.abs(vector3.Y)
	local v87 = math.abs(vector3.Z)

	if v86 < v85 and v87 < v85 then
		return (Vector3.new(math.sign(vector3.X), 0, 0))
	end

	if v85 < v86 and v87 < v86 then
		return (Vector3.new(0, math.sign(vector3.Y), 0))
	end

	return (Vector3.new(0, 0, (math.sign(vector3.Z))))
end
function t1.IsPlayerKiller(_: {[any]: any}, p11) -- line: 232
	local Character = p11.Character

	return Character and (Character.Parent and Character.Parent.Name == "Killers")
end
function t1.GetDistanceFromGround(_: {[any]: any}, p12) -- line: 237
	local Humanoid = p12:FindFirstChildOfClass("Humanoid")
	local v94 = p12 and p12.PrimaryPart
	local v95 = Humanoid and Humanoid.HipHeight or 2

	local function absVector(p13, p14, p15) -- line: 243
		return (Vector3.new(math.abs(p13), math.abs(p14), (math.abs(p15))))
	end

	for _, v98 in {
		p12:FindFirstChild("Left Leg"),
		p12:FindFirstChild("Right Leg")
	} do
		if v98:IsA("Model") then
			v95 = math.max(v98:GetExtentsSize().Y, v95)
		elseif v98:IsA("BasePart") then
			local v99 = v98.CFrame:VectorToWorldSpace(v98.Size)
			local Z = v99.Z
			local Y = v99.Y
			local X = v99.X
			local vector3 = Vector3.new(math.abs(Z), math.abs(Y), (math.abs(X)))
			local v104 = v98.CFrame:VectorToObjectSpace(vector3)
			local X2 = v104.X
			local Y2 = v104.Y
			local Z2 = v104.Z

			v95 = math.max(Vector3.new(math.abs(X2), math.abs(Y2), (math.abs(Z2))).Y, v95)
		end
	end

	if v94 then
		v95 += v94.Size.Y / 2
	end

	return (math.clamp(v95, 2, 10))
end
function t1.IsAlive(_, p17) -- line: 268
	return p17 and (typeof(p17) == "Instance" and (p17.Parent and (p17.PrimaryPart and (p17:FindFirstChild("Humanoid") and p17.Humanoid.Health > 0))))
end
function t1.EmitParticlesFromAttachment(_: {[any]: any}, p18) -- line: 273
	for _, child in pairs(p18:GetChildren()) do
		if child:IsA("ParticleEmitter") then
			child:Emit(child:GetAttribute("EmitCount") or 1)
		end
	end
end
function t1.RemoveInstancesFromTableOfInstances(_: {[any]: any}, t18: {[any]: any}, t19: {[any]: any}) -- line: 281
	for k, v in pairs(t18) do
		if t19[v.Name] or t19[v.ClassName] then
			table.remove(t18, k)
		end
	end

	return t18
end
function t1.DoFOVBop(_: {[any]: any}, p19, n1: number, n2: number, p20) -- line: 291
	-- upvalues: t1 (copy), HttpService (copy), TweenService (copy)
	local v124 = t1:CreateFOVMultiplier(p19, n1, HttpService:GenerateGUID(false))
	local tween = TweenService:Create(v124, p20, {
		Value = n2
	})

	tween:Play()
	tween.Completed:Once(function(_) -- line: 297
		-- upvalues: v124 (copy)
		v124:Destroy()
	end)
end
function t1.LoadAnimationFromID(_: {[any]: any}, p22, s3: string, b1: boolean) -- line: 303
	if not p22 then
		warn(debug.traceback("no rig found while loading animation from ID!"))

		return
	end

	if not s3 then
		warn(debug.traceback("no ID found while loading animation onto rig!"))

		return
	end

	if typeof(s3) ~= "string" then
		return
	end

	if s3 == "rbxassetid://0" then
		warn(`[Util :: LoadAnimationFromID]: Invalid ID { s3 } for rig { p22.Name }!`)

		return
	end

	local Animator = p22:FindFirstChild("Animator", true)

	while not Animator do
		task.wait()
		Animator = p22:FindFirstChild("Animator", true)
	end

	local s3_2 = p22:FindFirstChild(s3)

	if s3_2 then
		return Animator:LoadAnimation(s3_2)
	end

	local Animation = Instance.new("Animation")

	Animation.Name = s3
	Animation.AnimationId = s3
	Animation.Parent = p22

	local track = Animator:LoadAnimation(Animation)
	local n3 = 0

	if b1 and track.Length <= 0 then
		repeat
			n3 += task.wait()
		until track.Length > 0 or n3 >= 25
	end

	return track
end
function t1.PlayDummyCutsceneAnimations(_: {[any]: any}, p23, p24, s4: string) -- line: 341
	-- upvalues: t1 (copy)
	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5)
	local t23 = {}

	if KillerCutsceneBackground then
		local Dummies = KillerCutsceneBackground:FindFirstChild("Dummies")

		if not Dummies then
			return
		end

		for _, child in ipairs(Dummies:GetChildren()) do
			if p23.Config.Animations[s4][child.Name .. "Rig"] then
				local v144 = t1:LoadAnimationFromID(child, p23.Config.Animations[s4][child.Name .. "Rig"])

				v144.Looped = false
				v144:Play()
				v144.Stopped:Once(function() -- line: 354
					-- upvalues: child (copy), v144 (copy)
					for _, child2 in ipairs(child:GetChildren()) do
						if child2:IsA("BasePart") then
							child2.Anchored = true
						end
					end

					v144:Play()
					v144.TimePosition = v144.Length
					v144:AdjustSpeed(0)
				end)
				game.Debris:AddItem(v144, p24 + 3)
				t23[child] = v144
			end
		end
	end

	return t23
end
function t1.GetRandomFriendLocal(_) -- line: 374
	-- upvalues: Players (copy)
	assert(game:GetService("RunService"):IsClient(), "GetRandomFriendLocal() can only be called on the client context!")

	local ok, result = pcall(function() -- line: 377
		-- upvalues: Players (copy)
		return Players:GetFriendsAsync(Players.LocalPlayer.UserId)
	end)

	if not ok then
		warn(`[{ script.Name }:GetFirstFriendLocal()]: Failed to get friends list for local player: { result }`)

		return nil
	end

	local CurrentPage = result:GetCurrentPage()

	return CurrentPage and CurrentPage[math.random(#CurrentPage)]
end
function t1.ApplyDamage(_: {[any]: any}, p26, n4: number, n5: number?, damageSource: Instance?) -- line: 391
	-- upvalues: t1 (copy)
	local AchievementUtil = require(game.ReplicatedStorage.Modules.AchievementUtil)
	local Actors = require(game.ReplicatedStorage.Modules.Actors)
	local Humanoid = p26:FindFirstChild("Humanoid")
	local num = tonumber(n4)
	if num and damageSource then num = require(game.ReplicatedStorage.Modules.DamageRules).ScaleDamage(damageSource, num) end

	if not num or (not Humanoid or not (Humanoid.Health > 0)) then
		return
	end

	if p26:GetAttribute("Invincible") then
		return
	end

	local ResistanceMultipliers = p26:FindFirstChild("ResistanceMultipliers")
	local n6 = 0

	for _, v in pairs(ResistanceMultipliers and ResistanceMultipliers:GetChildren() or {}) do
		n6 += v.Value
	end

	local v161 = num * (1 - math.min(n6, 100) / 100)
	local v162 = Actors.CurrentActors[game.Players:GetPlayerFromCharacter(p26)]

	if v162 and v162.Behavior and v162.Behavior.OnHit then
		local t25 = {
			TimePast = 0
		}

		v162.Behavior:OnHit(v162, t25, v161)

		if t25.TimePast ~= 0 then
			return
		end
	end

	local v164 = Humanoid:GetAttribute("Overheal") or 0
	local v165 = p26:GetAttribute("ShatterpointHP") or 0
	local _ = Humanoid.Health + v164 + v165
	local v167 = if Humanoid.Health > 0 then p26:GetAttribute("DusekkarProtected") and game.Players:FindFirstChild(p26:GetAttribute("DusekkarProtected")) else p26:GetAttribute("DusekkarProtected") and game.Players:FindFirstChild(p26:GetAttribute("DusekkarProtected"))
	local v168 = math.max(0, v164 - v161)

	if v168 < (Humanoid:GetAttribute("OverhealDecayMin") or 0) then
		Humanoid:SetAttribute("OverhealDecayMin", v168 > 0 and v168 or nil)
	end

	local v169 = v161 - v164

	if v169 > 0 and v165 > 0 then
		local v170 = v169 * (p26:GetAttribute("ShatterpointResistance") or 1)

		if v170 > 0 then
			local Actor = t1:GetActor(p26)

			if Actor and Actor.Behavior and Actor.Behavior.sv_DamageCrystalHP then
				Actor.Behavior:sv_DamageCrystalHP(Actor, v170)
			else
				p26:SetAttribute("ShatterpointHP", (math.max(0, v165 - v170)))
			end

			local v172 = v170 - v165

			v169 = not (v172 > 0) and 0 or v172
		end
	end

	local v173 = math.clamp(v169, 0, Humanoid.Health - (n5 or 0))

	if Humanoid.Health - v173 <= 0 and v167 then
		local Character = v167.Character

		Actors:IncrementActorStats(v167, {
			Action = "Prevented the death of a Survivor",
			Money = 10,
			EXP = 30,
			KillerChance = 1
		})
		p26:SetAttribute("DusekkarProtected", nil)
		Character:SetAttribute("Protecting", nil)
		AchievementUtil:IncrementAchievementProgress(v167, "DusekkarUbercharge")

		return
	end

	if Humanoid:GetAttribute("Overheal") then
		Humanoid:SetAttribute("Overheal", v168 > 0 and v168 or nil)
	end

	Humanoid.Health = Humanoid.Health - v173

	if Humanoid.Health <= 0 then
		Humanoid:SetAttribute("Overheal", nil)
		Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
	end

	if Humanoid.Health <= 0 and tostring(p26.Parent) == "Survivors" then
		local RoundManager = game.ServerScriptService.Server.Systems.Core.RoundManager
		local lib = require(RoundManager)

		require(RoundManager.Configuration)

		if lib.CurrentSession and lib.CurrentSession.TimePast then
			local CurrentSession = lib.CurrentSession

			CurrentSession.TimePast = CurrentSession.TimePast - (tonumber(lib.CurrentSession.Gamemode and lib.CurrentSession.Gamemode.TimeAddedOnKill) or 20)
		end

		local str = tostring(p26:GetAttribute("RecentAttacker"))
		local v179 = tonumber(p26:GetAttribute("RecentAttackerTime")) or 0
		local str2 = game.Players:FindFirstChild(str)

		if str2 and v179 + 12.5 >= os.clock() then
			require(game.ReplicatedStorage.Modules.Stats):UpdatePlayerStat(str2, "Kills", "Add", 1)

			local Actor = t1:GetActor(str2)

			if Actor and Actor.Behavior and Actor.Behavior.OnKill then
				local ok, result = pcall(function() -- line: 514
					-- upvalues: Actor (copy), p26 (copy)
					return Actor.Behavior.OnKill(Actor, p26)
				end)

				if not ok then
					warn(`[{ script }/CreateHitbox]: Failed to call .OnKill() due to: { result }`)
				end
			end

			Actors:IncrementActorStats(str2, {
				Action = "Killed a Survivor through damage over time",
				Money = 15,
				EXP = 45
			})
		end
	end
end
function t1.Heal(_: {[any]: any}, p27, n7: number, _) -- line: 540
	local v188 = p27:GetAttribute("HardDamage") or 0

	if p27.Health > p27.MaxHealth - v188 then
		return false
	end

	p27.Health = math.clamp(p27.Health + n7, 0, p27.MaxHealth - v188)

	return true
end

t1.SpeedCaps = {}

function t1.SetSpeedCap(_: {[any]: any}, p29, s5: string, n8: number?, n9: number?) -- line: 553
	-- upvalues: t1 (copy)
	if game["Run Service"]:IsClient() then
		return
	end

	if not s5 then
		return
	end

	local v194 = p29 and (p29:IsA("Model") and p29 or p29.Character)

	if not v194 then
		return
	end

	if n8 then
		if not t1.SpeedCaps[v194] then
			t1.SpeedCaps[v194] = {}
		end

		t1.SpeedCaps[v194][s5] = {
			Value = n8,
			ID = math.random(0, 1000000)
		}

		return
	end

	if t1.SpeedCaps[v194] then
		if tonumber(n9) then
			local ID = t1.SpeedCaps[v194].ID

			task.delay(n9, function() -- line: 572
				-- upvalues: t1 (copy), v194 (copy), ID (copy), s5 (copy)
				if t1.SpeedCaps[v194] and t1.SpeedCaps[v194].ID == ID then
					t1.SpeedCaps[v194][s5] = nil
				end
			end)

			return
		end

		t1.SpeedCaps[v194][s5] = nil
	end
end

local t28 = {}
local t29 = {}

function t1.GiveStackableAttribute(_: {[any]: any}, p30, s6: string, s7: string, n10: number?) -- line: 589
	-- upvalues: t1 (copy), t28 (copy)
	if not p30 then
		return
	end

	if typeof(p30) == "Model" and (not p30 or not t1:IsAlive(p30)) then
		return
	end

	local v201 = s7 or "Default"
	local v202 = t28[p30]

	if not v202 then
		v202 = {}
		t28[p30] = v202
		p30.Destroying:Once(function() -- line: 601
			-- upvalues: t28 (copy), p30 (copy)
			table.clear(t28[p30] or {})
			t28[p30] = nil
		end)
	end

	local u203 = v202[s6]

	if not u203 then
		u203 = {}
		v202[s6] = u203
	end

	local v204 = not p30:GetAttribute(s6) and 0 or (typeof(p30:GetAttribute(s6)) ~= "number" and 1 or p30:GetAttribute(s6))
	local v205 = u203[v201]

	if v205 then
		if typeof(v205) == "thread" then
			pcall(task.cancel, v205)
		end

		v204 -= 1
	end

	u203[v201] = nil
	p30:SetAttribute(s6, v204 + 1)

	if n10 then
		u203[v201] = task.delay(n10, function() -- line: 633
			-- upvalues: t1 (copy), p30 (copy), t28 (copy), u203 (ref), v201 (copy), s6 (copy)
			if not t1:IsAlive(p30) then
				return
			end

			if not t28[p30] then
				return
			end

			u203[v201] = nil

			if not next(u203) then
				p30:SetAttribute(s6, nil)

				return
			end

			local v650 = not p30:GetAttribute(s6) and 0 or (typeof(p30:GetAttribute(s6)) ~= "number" and 1 or p30:GetAttribute(s6))

			p30:SetAttribute(s6, v650 - 1)
		end)
	else
		u203[v201] = true
	end
end
function t1.RemoveStackableAttribute(_: {[any]: any}, p31, s8: string, s9: string?) -- line: 651
	-- upvalues: t1 (copy), t28 (copy)
	if not p31 then
		return
	end

	if typeof(p31) == "Model" and (not p31 or not t1:IsAlive(p31)) then
		return
	end

	local v210 = t28[p31]

	if not v210 then
		return
	end

	local v211 = v210[s8]

	if not v211 then
		return
	end

	if not s9 then
		for k, v in pairs(v211) do
			if typeof(v) == "thread" then
				pcall(task.cancel, v)
			end

			v211[k] = nil
		end

		table.clear(v211 or {})
		p31:SetAttribute(s8, nil)

		return
	end

	local v214 = v211[s9]

	if not v214 then
		return
	end

	if typeof(v214) == "thread" then
		pcall(task.cancel, v214)
	end

	v211[s9] = nil

	if not next(v211) then
		p31:SetAttribute(s8, nil)

		return
	end

	p31:SetAttribute(s8, (not p31:GetAttribute(s8) and 0 or (typeof(p31:GetAttribute(s8)) ~= "number" and 1 or p31:GetAttribute(s8))) - 1)
end
function t1.GiveStackableProperty(_: {[any]: any}, p32, s10: string, s11: string) -- line: 695
	-- upvalues: t29 (copy)
	local v219 = s11 or "Default"
	local v220 = t29[p32]

	if not v220 then
		v220 = {}
		t29[p32] = v220
		p32.Destroying:Once(function() -- line: 704
			-- upvalues: t29 (copy), p32 (copy)
			table.clear(t29[p32] or {})
			t29[p32] = nil
		end)
	end

	local v221 = v220[s10]

	if not v221 then
		v221 = {}
		v220[s10] = v221
	end

	p32[s10] = true
	v221[v219] = true
end
function t1.RemoveStackableProperty(_: {[any]: any}, p33, s12: string, s13: string?) -- line: 723
	-- upvalues: t29 (copy)
	if not p33 then
		warn("no instance")

		return
	end

	local v226 = t29[p33]

	if not v226 then
		warn(`[{ script }]: property cache was never created for character { p33 } (caller: { debug.info(2, "s") }:{ debug.info(2, "l") })`)

		return
	end

	local v227 = v226[s12]

	if not v227 then
		warn(`[{ script }]: '{ s12 }' property cache was never created for { p33 } (caller: { debug.info(2, "s") }:{ debug.info(2, "l") })`)

		return
	end

	if not s13 then
		for k, _ in pairs(v227) do
			v227[k] = nil
		end

		table.clear(v227 or {})
		p33[s12] = false

		return
	end

	if not v227[s13] then
		warn(s12, "not applied with reason", s13)

		return
	end

	v227[s13] = nil

	if not next(v227) then
		p33[s12] = false

		return
	end

	warn("reasons for property", s12, "still present, not removing", v227)
end
function t1.GiveInvincible(_: {[any]: any}, p34, s14: string, n11: number?) -- line: 774
	-- upvalues: t1 (copy)
	if typeof(p34) ~= "Instance" then
		warn("Attempted to make a non-instance invincible")

		return
	end

	local v234 = p34:IsA("Model") and p34.PrimaryPart

	if v234 and not v234:FindFirstChild("InvincibleFX") then
		game.ReplicatedStorage.Assets.UI.InvincibleVFX.InvincibleFX:Clone().Parent = v234
	end

	t1:GiveStackableAttribute(p34, "Invincible", s14)

	if n11 then
		task.delay(n11, function() -- line: 790
			-- upvalues: t1 (copy), p34 (copy), s14 (copy)
			t1:RemoveInvincible(p34, s14)
		end)
	end
end
function t1.RemoveInvincible(_: {[any]: any}, p35, s15: string) -- line: 796
	-- upvalues: t1 (copy)
	if typeof(p35) ~= "Instance" then
		warn("Attempted to make a non-instance not invincible")

		return
	end

	t1:RemoveStackableAttribute(p35, "Invincible", s15)

	if not p35:GetAttribute("Invincible") then
		local v238 = p35:IsA("Model") and p35.PrimaryPart

		if v238 then
			local InvincibleFX = v238:FindFirstChild("InvincibleFX")

			if InvincibleFX then
				InvincibleFX.Name = "Destroying"
				InvincibleFX.Main.Enabled = false
				game.Debris:AddItem(InvincibleFX, 0.6)
			end
		end
	end
end
function t1.ToggleAnchored(_: {[any]: any}, p36, s16: string?, b2: boolean) -- line: 818
	-- upvalues: t1 (copy)
	local v244 = p36 and (p36:IsA("Model") and p36.PrimaryPart)

	if not v244 then
		return
	end

	if b2 then
		t1:GiveStackableProperty(v244, "Anchored", s16)

		return
	end

	t1:RemoveStackableProperty(v244, "Anchored", s16)
end
function t1.CreateValueMultiplier(_: {[any]: any}, p37, s17: string, n12: number, s18: string, n13: number?, b3: boolean?) -- line: 831
	-- upvalues: TweenService (copy), Debris (copy)
	local v252 = p37 and (p37:IsA("Model") and p37 or p37.Character)
	local v253 = v252 and v252:FindFirstChild(`{ s17 }Multipliers`)
	local v254 = v253 and v253:FindFirstChild((tostring(s18)))
	local NumberValue = Instance.new("NumberValue")

	NumberValue.Value = n12 or 1
	NumberValue.Name = s18 or `{ s17 }Multiplier`
	NumberValue:SetAttribute("Tick", os.clock())
	NumberValue:SetAttribute("Duration", n13)
	NumberValue.Parent = v253

	if n13 then
		if b3 then
			task.delay(n13 - 0.3, function() -- line: 841
				-- upvalues: TweenService (copy), NumberValue (copy)
				TweenService:Create(NumberValue, TweenInfo.new(0.3), {
					Value = 1
				}):Play()
			end)
		end

		Debris:AddItem(NumberValue, n13)
	end

	if v254 then
		v254:Destroy()
	end

	return NumberValue
end
function t1.CreateSpeedMultiplier(_: {[any]: any}, p38, n14: number, s19: string, n15: number?, b4: boolean?) -- line: 855
	-- upvalues: t1 (copy)
	return t1:CreateValueMultiplier(p38, "Speed", n14, s19, n15, b4)
end
function t1.CreateFOVMultiplier(_: {[any]: any}, p39, n16: number, s20: string, n17: number, b5: boolean) -- line: 860
	-- upvalues: t1 (copy)
	return t1:CreateValueMultiplier(p39, "FOV", n16, s20, n17, b5)
end
function t1.CreateResistanceMultiplier(_: {[any]: any}, p40, n18: number, s21: string, n19: number, b6: boolean) -- line: 865
	-- upvalues: t1 (copy)
	return t1:CreateValueMultiplier(p40, "Resistance", n18, s21, n19, b6)
end
function t1.GetSettingValue(_, p42, p43) -- line: 870
	-- upvalues: v11 (copy), DataHandler (copy)
	if v11 then
		local v277 = if not p43 then DataHandler:ReadPath("Settings"):FindFirstChild(p42, true) else DataHandler:ReadPathFrom(p43, "Settings"):FindFirstChild(p42, true)

		return v277 and v277.Value or nil
	end

	local p42_2 = DataHandler:ReadPathFrom(p43, "Settings"):FindFirstChild(p42, true)

	return p42_2 and p42_2.Value or nil
end
function t1.ApplyOverheal(_: {[any]: any}, p44, n20: number, b7: boolean?) -- line: 886
	local v283 = p44 and (p44:IsA("Model") and p44 or p44.Character)
	local v284 = v283 and v283:FindFirstChild("Humanoid")

	if not v284 then
		return
	end

	if not tonumber(n20) then
		return
	end

	if n20 <= 0 then
		v284:SetAttribute("Overheal", nil)
		v284:SetAttribute("DrainingID", nil)

		return
	end

	if b7 then
		v284:SetAttribute("Overheal", (v284:GetAttribute("Overheal") or 0) + n20)
	else
		v284:SetAttribute("Overheal", n20)
	end

	if b7 then
		local v285 = math.random(-10000000, 10000000)

		v284:SetAttribute("DrainingID", v285)
		task.spawn(function() -- line: 912
			-- upvalues: v284 (copy), v285 (copy)
			while v284.Parent and v284.Health > 0 and v285 == v284:GetAttribute("DrainingID") do
				local v651 = v284:GetAttribute("OverhealDecayMin") or 0
				local elapsed = task.wait()
				local Overheal = v284:GetAttribute("Overheal")

				if not Overheal then
					break
				end

				local v654 = math.clamp(Overheal - 2 * elapsed, v651, 1e999)

				if v654 <= v651 then
					v284:SetAttribute("Overheal", v651 > 0 and v651 or nil)

					break
				end

				v284:SetAttribute("Overheal", v654)
			end

			if v285 == v284:GetAttribute("DrainingID") then
				local v655 = v284:GetAttribute("OverhealDecayMin") or 0

				v284:SetAttribute("Overheal", v655 > 0 and v655 or nil)
				v284:SetAttribute("DrainingID", nil)
			end
		end)
	end
end
function t1.GetPlayerMousePosition(_: {[any]: any}, p45, ...) -- line: 942
	-- upvalues: v12 (copy), Network (copy), v11 (copy)
	if v12 then
		return (Network:FireClientConnection(p45, "GetMousePosition", "REMOTE_FUNCTION", ...))
	end

	if v11 then
		return require(game.ReplicatedStorage.Systems.Player.Miscellaneous.GetPlayerMousePosition):GetMousePos(...)
	end
end
function t1.GetPlayerCameraCFrame(_: {[any]: any}, p46, ...) -- line: 953
	-- upvalues: v12 (copy), Network (copy), v11 (copy)
	if v12 then
		return (Network:FireClientConnection(p46, "GetCameraCFrame", "REMOTE_FUNCTION", ...))
	end

	if v11 then
		return require(game.ReplicatedStorage.Systems.Player.Miscellaneous.GetPlayerMousePosition):GetCameraCFrame(...)
	end
end
function t1.GetActor(_: {[any]: any}, p47) -- line: 963
	if typeof(p47) ~= "Instance" then return nil end
	local actors = require(game.ReplicatedStorage.Modules.Actors).CurrentActors
	local rig = p47:IsA("Model") and p47 or p47:IsA("Player") and p47.Character
	if not rig then return nil end
	local key = p47:IsA("Model") and (game.Players:GetPlayerFromCharacter(p47) or p47) or p47
	local actor = actors[key]
	if actor then return actor end
	for _, candidate in pairs(actors) do
		if candidate.Rig == rig then return candidate end
	end
end
function t1.SetUpCutscene(_: {[any]: any}, p48, p49, cFrame: CFrame?, s22: string) -- line: 973
	-- upvalues: t1 (copy)
	local v297 = t1:GetActor(p48) or p48
	local v298 = t1:GetActor(p49) or p49
	local v299 = s22 or "Cutscene"
	local PrimaryPart = p49.PrimaryPart
	local PrimaryPart2 = p48.PrimaryPart
	local v302 = typeof(v297) == "table" and v297:GetPivot().Position or PrimaryPart2.Position
	local v303 = typeof(v298) == "table" and v298:GetPivot().Position or PrimaryPart.Position
	local cFrame2 = CFrame.new(v302, (Vector3.new(v303.X, v302.Y, v303.Z)))

	if cFrame2 ~= cFrame2 then
		cFrame2 = PrimaryPart2.CFrame
	end

	v297:PivotTo(cFrame2)
	v298:PivotTo(PrimaryPart2.CFrame * (cFrame or CFrame.new()))
	p48.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	p49.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	t1:ToggleAnchored(p48, v299, true)
	t1:ToggleAnchored(p49, v299, true)
	t1:GiveStackableAttribute(p49, "NoItems", v299, 7)
end
function t1.RagdollLaunch(_: {[any]: any}, p50, p51, vector3: Vector3, n21: number) -- line: 1001
	local raycastParams = RaycastParams.new()

	raycastParams.FilterDescendantsInstances = workspace.Players:GetDescendants()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local v311 = p50.Rig.PrimaryPart.Size.X / 2
	local v312 = typeof(p50) == "table" and p50:GetPivot().Position or p50.PrimaryPart.Position
	local Magnitude = vector3.Magnitude
	local v314 = Magnitude / 10
	local raycastResult = workspace:Raycast(p51.PrimaryPart.Position, vector3.Unit * v314, raycastParams)
	local v316 = raycastResult and raycastResult.Distance or v314
	local v317 = vector3 * game.TweenService:GetValue(v316 / v314, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	p51:SetPrimaryPartCFrame(CFrame.new(v312 + vector3.Unit * v311))
	p51.PrimaryPart.AssemblyLinearVelocity = v317

	local Ragdolls = require(game.ReplicatedStorage.Modules.Ragdolls)

	Ragdolls.AddProfile(p51, {
		Velocity = v317
	})
	Ragdolls.EnableRagdoll(p51, n21 or math.clamp(Magnitude / 80, 0.5, 5))
end
function t1.SelectRandomKillers(_: {[any]: any}, t48: {[any]: any}, p52) -- line: 1027
	-- upvalues: t1 (copy)
	local t49 = {}
	local t50 = {}

	for _, v in pairs(t48) do
		local v326 = v.Instance and v.Instance:FindFirstChild("PlayerData")
		local v327 = v326 and v326:FindFirstChild("Stats")
		local v328 = v327 and v327:FindFirstChild("KillerChance", true)

		if v328 then
			v.KillerChance = v328
			table.insert(t50, v)
		end
	end

	local v331 = workspace:GetAttribute("ServerType") == "VIP"

	if v331 then
		t1:ShuffleTable(t50)
	else
		table.sort(t50, function(p53, p54) -- line: 1054
			return p53.KillerChance.Value > p54.KillerChance.Value
		end)
	end

	local v332 = math.clamp(#t48 - 1, not workspace:GetAttribute("ForcedKiller") and 0 or 1, 1e999)

	if v332 >= 1 then
		for _ = 1, math.clamp(p52, 1, v332) do
			local v334 = nil
			local v335 = nil
			local ForcedKiller = workspace:GetAttribute("ForcedKiller")

			workspace:SetAttribute("ForcedKiller", nil)

			if ForcedKiller then
				for k, v in pairs(t50) do
					if ForcedKiller == tostring(v.Instance) then
						v334 = v
						v335 = k
					end
				end
			end

			if not v334 then
				v334 = t50[1]
				v335 = 1
			end

			if v334 and v335 then
				if not v331 then
					v334.KillerChance.Value = 1
				end

				table.insert(t49, v334)
				table.remove(t50, v335)
			end
		end
	end

	if not v331 then
		for _, v in pairs(t50) do
			t1:AddToPlayerStat(v.Instance, "KillerChance", 1)
		end
	end

	return t49, t50
end
function t1.PreloadAssets(_: {[any]: any}, t52: {[any]: any}, p55: ((...any) -> ...any)?) -- line: 1129
	-- upvalues: v11 (copy)
	task.spawn(function() -- line: 1133
		-- upvalues: v11 (copy), t52 (copy), p55 (copy)
		local t53 = {}

		local function fetchAssets(p56) -- line: 1135
			-- upvalues: fetchAssets (copy), v11 (copy), t53 (ref)
			for k, v in pairs(p56) do
				if typeof(v) == "table" then
					fetchAssets(v)
				elseif typeof(v) == "string" and v:find("rbxassetid://") then
					if k == "Sounds" and v11 then
						local Sound = Instance.new("Sound")

						Sound.Parent = workspace:FindFirstChild("Sounds")
						Sound.SoundId = v
						Sound.Volume = 0
						Sound:Play()
						game.Debris:AddItem(Sound, 1)
					end

					table.insert(t53, v)
				end
			end
		end

		fetchAssets(t52)
		game.ContentProvider:PreloadAsync(t53, p55)
		table.clear(t53)
		t53 = nil
	end)
end
function t1.ToggleLockForAbilityIcon(_, p58, p59, p60) -- line: 1161
	local AbilityContainer = game.Players.LocalPlayer.PlayerGui.MainUI:FindFirstChild("AbilityContainer")
	local v349 = AbilityContainer and AbilityContainer:FindFirstChild((tostring(p58)))

	if not v349 then
		return
	end

	local function setAbilityIconTitleTransparencies(p61) -- line: 1169
		-- upvalues: v349 (copy)
		local Clipping = v349:FindFirstChild("Clipping")
		local CooldownTime = v349:FindFirstChild("CooldownTime")

		if Clipping then
			Clipping.Visible = p61
		end

		if CooldownTime then
			CooldownTime.Visible = p61
		end
	end

	if p60 and not v349:FindFirstChild(p59) then
		local clone = script.AbilityLock:Clone()

		clone.Name = p59
		clone.Parent = v349

		local Clipping = v349:FindFirstChild("Clipping")
		local CooldownTime = v349:FindFirstChild("CooldownTime")

		if Clipping then
			Clipping.Visible = false
		end

		if CooldownTime then
			CooldownTime.Visible = false

			return
		end
	elseif not p60 then
		local Clipping = v349:FindFirstChild("Clipping")
		local CooldownTime = v349:FindFirstChild("CooldownTime")

		if Clipping then
			Clipping.Visible = true
		end

		if CooldownTime then
			CooldownTime.Visible = true
		end

		local p59_2 = v349:FindFirstChild(p59)

		if p59_2 then
			p59_2:Destroy()
		end
	end
end
function t1.ToggleLocksForAbilityIcons(_, p63, p64) -- line: 1196
	-- upvalues: t1 (copy)
	local AbilityContainer = game.Players.LocalPlayer.PlayerGui.MainUI:FindFirstChild("AbilityContainer")
	local v361 = AbilityContainer and AbilityContainer:GetChildren() or {}

	for _, v in pairs(v361) do
		if v:IsA("GuiObject") then
			t1:ToggleLockForAbilityIcon(v.Name, p63, p64)
		end
	end
end

local ScreenGui = nil

function t1.CreateDisplayUI(_: {[any]: any}, t55: {[any]: any}) -- line: 1210
	-- upvalues: ScreenGui (ref), TweenService (copy), Debris (copy)
	if not ScreenGui then
		ScreenGui = Instance.new("ScreenGui")
		ScreenGui.Name = "KillerIntroUI"
		ScreenGui.DisplayOrder = 10
		ScreenGui.ResetOnSpawn = false
		ScreenGui.Parent = game.Players.LocalPlayer.PlayerGui
	end

	local t56 = {}
	local KillerDisplays = game.ReplicatedStorage.Assets.UI.KillerDisplays
	local clone = KillerDisplays.KillerDisplayBackground:Clone()

	clone.Parent = ScreenGui
	clone.ImageTransparency = 1
	clone.Title.TextTransparency = 1
	clone.Title.Text = not (#t55 > 1) and "This round's killer is..." or "This round's killers are..."
	TweenService:Create(clone, TweenInfo.new(0.2), {
		ImageTransparency = 0
	}):Play()
	TweenService:Create(clone.Title, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {
		TextTransparency = 0
	}):Play()
	table.insert(t56, clone)
	table.insert(t56, clone.Title)
	task.delay(0.65, function() -- line: 1233
		-- upvalues: t55 (copy), KillerDisplays (copy), clone (copy), TweenService (copy), t56 (copy)
		for k, v in pairs(t55) do
			local clone3 = KillerDisplays.Display:Clone()

			clone3.Parent = clone.Displays
			clone3.LayoutOrder = k
			clone3.KillerName.Text = v.KillerName
			clone3.PlayerName.Text = `({ v.PlayerName })`
			clone3.KillerName.TextTransparency = 1
			clone3.PlayerName.TextTransparency = 1
			TweenService:Create(clone3.KillerName, TweenInfo.new(0.2), {
				TextTransparency = 0
			}):Play()
			TweenService:Create(clone3.PlayerName, TweenInfo.new(0.2), {
				TextTransparency = 0.6
			}):Play()
			table.insert(t56, clone3.KillerName)
			table.insert(t56, clone3.PlayerName)

			if k ~= #t55 then
				local clone4 = KillerDisplays.Separator:Clone()

				clone4.Parent = clone.Displays
				clone4.LayoutOrder = k
				clone4.TextTransparency = 1
				TweenService:Create(clone4, TweenInfo.new(0.2), {
					TextTransparency = 0
				}):Play()
				table.insert(t56, clone4)
			end
		end
	end)
	task.delay(5, function() -- line: 1259
		-- upvalues: t56 (copy), Debris (copy), TweenService (copy)
		for _, v in pairs(t56) do
			Debris:AddItem(v, 0.5)

			if v:IsA("TextLabel") then
				TweenService:Create(v, TweenInfo.new(0.5), {
					TextTransparency = 1
				}):Play()
			elseif v:IsA("ImageLabel") then
				TweenService:Create(v, TweenInfo.new(0.5), {
					ImageTransparency = 1
				}):Play()
			end
		end
	end)
end

local u24 = nil

function t1.CreateTooltip(_, p66) -- line: 1274
	-- upvalues: u24 (ref), Sounds (copy), UserInputService (copy)
	local LocalPlayer = game.Players.LocalPlayer

	if u24 and (u24.Title.Text ~= tostring(p66) or not u24.Parent) then
		if u24.Parent then
			game.TweenService:Create(u24.Title, TweenInfo.new(0.15), {
				TextSize = 0,
				TextTransparency = 1
			}):Play()
			game.TweenService:Create(u24.Background, TweenInfo.new(0.15), {
				ImageTransparency = 1,
				Size = UDim2.fromScale()
			}):Play()
			game.Debris:AddItem(u24, 0.15)
			Sounds:Play("hoverEnd")
		end

		u24 = nil
	elseif not u24 and p66 then
		local v372 = UserInputService:GetMouseLocation() - game.GuiService:GetGuiInset()

		u24 = script.Tooltip:Clone()
		u24.Title.Text = p66
		u24.Title.Position = UDim2.fromOffset(v372.X, v372.Y + -28)
		u24.Background.Position = UDim2.fromOffset(v372.X, v372.Y + -28 - u24.Title.AbsoluteSize.Y / 2)
		u24.Background.Size = UDim2.fromOffset(u24.Title.AbsoluteSize.X + 64, u24.Title.AbsoluteSize.Y + 50)
		u24.Parent = LocalPlayer.PlayerGui:FindFirstChild("MainUI")
		Sounds:Play("hover")
		task.spawn(function() -- line: 1297
			-- upvalues: u24 (ref), UserInputService (copy)
			while u24 and u24.Parent do
				local v669 = UserInputService:GetMouseLocation() - game.GuiService:GetGuiInset()

				u24.Title.Position = UDim2.fromOffset(v669.X, v669.Y + -28)
				u24.Background.Position = UDim2.fromOffset(v669.X, v669.Y + -28 - u24.Title.AbsoluteSize.Y / 2)
				u24.Background.Size = UDim2.fromOffset(u24.Title.AbsoluteSize.X + 64, u24.Title.AbsoluteSize.Y + 50)
				task.wait()
			end
		end)
	end

	return u24
end
function t1.AddToPlayerStat(_: {[any]: any}, p67, s23: string, n22: number, b8: boolean?) -- line: 1311
    if s23 == "KillerChance" then return end
	-- upvalues: DataHandler (copy), t1 (copy)
	if workspace:GetAttribute("ServerType") == "VIP" and b8 ~= true then
		return
	end

	local v378 = typeof(p67) == "Instance" and DataHandler:Get(p67, 1)
	local v379 = v378 and v378.Stats:FindFirstChild(tostring(s23), true)

	if v379 and v379:IsA("NumberValue") then
		if s23 == "KillerChance" and not b8 and v378.Settings.Game.MaliceDisabled.Value then
			return
		end

		if s23 == "Money" or s23 == "KillerChance" or s23 == "EXPBoostTime" then
			if typeof(p67) == "Instance" and p67:IsA("Player") then
				game.AnalyticsService:LogEconomyEvent(p67, Enum.AnalyticsEconomyFlowType.Source, s23, tonumber(n22) or 0, v379.Value + (tonumber(n22) or 0), Enum.AnalyticsEconomyTransactionType.Gameplay.Name)
			end
		end

		v379.Value = v379.Value + (tonumber(n22) or 0)

		if s23 == "Money" then
			t1:AddToPlayerStat(p67, "NetWorth", n22)
		end
	end
end
function t1.CopyTable(_: {[any]: any}, p68, t59: {[any]: any}?) -- line: 1356
	-- upvalues: t1 (copy)
	if typeof(p68) ~= "table" then
		return p68
	end

	local v383 = t59 or {}
	local v384 = v383[p68]

	if v384 then
		return v384
	end

	local t60 = {}

	v383[p68] = t60

	for k, v in next, p68 do
		t60[k] = t1:CopyTable(v, v383)
	end

	return t60
end
function t1.JoinTables(_, ...) -- line: 1379
	local t61 = {}

	for _, v in ipairs(table.pack(...)) do
		for _, v2 in pairs(v) do
			table.insert(t61, v2)
		end
	end

	return t61
end
function t1.MergeTables(_: {[any]: any}, t63: {[any]: any}, t64: {[any]: any}, t65: {[any]: any}) -- line: 1392
	-- upvalues: t1 (copy)
	if not t64 then
		return t63
	end

	local t66 = {
		Voicelines = true,
		Emotes = true,
		TerrorRadiusThemes = true
	}
	local t67 = {}

	for k, v in pairs(t63 or {}) do
		if typeof(v) == "table" and typeof(t64[k]) == "table" then
			t67[k] = t1:MergeTables(v, t64[k], t65)
		else
			t67[k] = v
		end
	end

	for k, v in pairs(t64 or {}) do
		if typeof(v) == "table" and typeof(t63[k]) == "table" and not t66[k] then
			t67[k] = t1:MergeTables(t63[k], v, t65)
		elseif not table.find(t65 or {}, k) then
			t67[k] = v
		end
	end

	return t67
end
function t1.ShuffleTable(_: {[any]: any}, t69: {[any]: any}) -- line: 1425
	for i = #t69, 1, -1 do
		local v407 = math.random(i)
		local v408 = t69[i]

		t69[i] = t69[v407]
		t69[v407] = v408
	end

	return t69
end
function t1.ToCommas(_: {[any]: any}, n23: number) -- line: 1437
	return tostring(n23):reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
end
function t1.ConvertToAbbreviation(_, p71) -- line: 1447
	local function formatNumber(p72) -- line: 1448
		if p72 % 1 == 0 then
			return string.format("%.0f", p72)
		end

		if p72 * 10 % 1 == 0 then
			return string.format("%.1f", p72)
		end

		return string.format("%.2f", p72)
	end

	if p71 >= 1000000000000000 then
		return formatNumber(p71 / 1000000000000000) .. "Q+"
	end

	if p71 >= 1000000000000 then
		return formatNumber(p71 / 1000000000000) .. "T+"
	end

	if p71 >= 1000000000 then
		return formatNumber(p71 / 1000000000) .. "B+"
	end

	if p71 >= 1000000 then
		return formatNumber(p71 / 1000000) .. "M+"
	end

	if p71 >= 1000 then
		return formatNumber(p71 / 1000) .. "K+"
	end

	return formatNumber(p71)
end
function t1.CalculateLevelFromEXP(_: {[any]: any}, n24: number) -- line: 1474
	-- upvalues: sqrt (copy), floor (copy)
	local v416 = floor((sqrt(n24 * 20 + 11225) + -95) / 10)

	if v416 == 1 then
		return v416, n24, 100
	end

	return v416, n24 - (v416 * 5 * v416 + v416 * 95 - 110), v416 * 10 + 100
end
function t1.FormatTime(_: {[any]: any}, n25: number, s24: string) -- line: 1490
	-- upvalues: Initializer (copy)
	if not n25 then
		Initializer.Debug("can't format time due to seconds being nil!")

		return ""
	end

	if not s24 then
		Initializer.Debug("can't format time due to formatType being nil!")

		return ""
	end

	local v420 = math.floor(n25 / 86400)
	local v421 = math.floor(n25 % 86400 / 3600)
	local v422 = math.floor(n25 % 3600 / 60)
	local v423 = math.floor(n25 % 60)
	local s25 = ""

	if s24 == "Clock" then
		if v420 > 0 then
			return (string.format("%d:%02d:%02d:%02d", v420, v421, v422, v423))
		end

		if v421 > 0 then
			return (string.format("%02d:%02d:%02d", v421, v422, v423))
		end

		return (string.format("%02d:%02d", v422, v423))
	end

	if s24 == "String" then
		if v420 > 0 then
			s25 = `{ s25 }{ v420 }{ v420 ~= 1 and " days" or " day" }`
		end

		if v421 > 0 then
			if s25 ~= "" then
				s25 = `{ s25 }{ not (v420 > 0 and v422 > 0) and not (v423 > 0) and " and " or ", " }`
			end

			s25 = `{ s25 }{ v421 }{ v421 ~= 1 and " hours" or " hour" }`
		end

		if v422 > 0 then
			if s25 ~= "" then
				s25 = `{ s25 }{ (not (v420 > 0) and not (v421 > 0) or not (v423 > 0)) and " and " or ", " }`
			end

			s25 = `{ s25 }{ v422 }{ v422 ~= 1 and " minutes" or " minute" }`
		end

		if v423 > 0 then
			if s25 ~= "" then
				s25 = `{ s25 }{ not (v420 > 0) and (not (v421 > 0) and not (v422 > 0)) and "" or " and " }`
			end

			s25 = `{ s25 }{ v423 }{ v423 ~= 1 and " seconds" or " second" }`
		end
	end

	return s25
end
function t1.IntToRoman(_: {[any]: any}, n26: number) -- line: 1541
	if not tonumber(n26) then
		return "IDK"
	end

	local v427 = math.round((tonumber(n26)))
	local s26 = ""

	for _, v in pairs({
		{
			1000,
			"M"
		},
		{
			900,
			"CM"
		},
		{
			500,
			"D"
		},
		{
			400,
			"CD"
		},
		{
			100,
			"C"
		},
		{
			90,
			"XC"
		},
		{
			50,
			"L"
		},
		{
			40,
			"XL"
		},
		{
			10,
			"X"
		},
		{
			9,
			"IX"
		},
		{
			5,
			"V"
		},
		{
			4,
			"IV"
		},
		{
			1,
			"I"
		}
	}) do
		while v427 >= v[1] do
			s26 ..= v[2]
			v427 -= v[1]
		end
	end

	return s26
end
function t1.ApplyCameraShake(_: {[any]: any}, n27: number, n28: number) -- line: 1574
	-- upvalues: DataHandler (copy)
	local _ = game.Players.LocalPlayer

	if not DataHandler:Get().Settings.Customization.ScreenShakeEnabled.Value then
		return
	end

	local timestamp = os.clock()
	local u436 = nil

	u436 = game:GetService("RunService").RenderStepped:Connect(function() -- line: 1584
		-- upvalues: timestamp (copy), n28 (copy), n27 (copy), u436 (ref)
		local v671 = math.clamp((os.clock() - timestamp) / n28, 0, 1)
		local v672 = n27 * (1 - v671)
		local vector3 = Vector3.new((math.random() - 0.5) * 2 * v672, (math.random() - 0.5) * 2 * v672, (math.random() - 0.5) * 2 * v672)
		local CurrentCamera = workspace.CurrentCamera

		CurrentCamera.CFrame = CurrentCamera.CFrame * CFrame.new(vector3)

		if v671 >= 1 then
			u436:Disconnect()
			u436 = nil

			return
		end
	end)
end
function t1.ApplyCameraShakeTo(_: {[any]: any}, p73, n29: number, n30: number) -- line: 1612
	-- upvalues: v12 (copy), Network (copy)
	if not v12 then
		return
	end

	Network:FireClientConnection(p73, "ShakeCamera", "REMOTE_EVENT", n29, n30)
end
function t1.RemoveCyclicReferences(_, p75, p76) -- line: 1617
	-- upvalues: t1 (copy)
	local v444 = p76 or {}
	local t76 = {}

	for k in pairs(p75) do
		if not table.find(v444, p75[k]) then
			if typeof(p75[k]) ~= "table" then
				t76[k] = p75[k]
			else
				table.insert(v444, p75[k])
				t76[k] = p75[k]

				local v447 = t1:RemoveCyclicReferences(p75[k], v444)

				for k2 in pairs(t76[k]) do
					if not v447[k2] then
						t76[k][k2] = nil
					end
				end
			end
		end
	end

	return t76
end
function t1.IsOnScreen(_: {[any]: any}, p77, b9: boolean) -- line: 1641
	-- upvalues: t2 (copy)
	if typeof(p77) ~= "Instance" then
		return
	end

	os.clock()

	local Character = game.Players.LocalPlayer.Character
	local v453 = false
	local GetPlayerMousePosition = require(game.ReplicatedStorage.Systems.Player.Miscellaneous.GetPlayerMousePosition)
	local t78 = {}

	table.insert(t78, p77)
	table.insert(t78, Character)
	table.insert(t78, workspace.CurrentCamera)

	for k, _ in pairs(GetPlayerMousePosition.TransparentParts) do
		table.insert(t78, k)
	end

	local function checkForVisibility(p78) -- line: 1662
		-- upvalues: t78 (copy)
		local _, v677 = workspace.CurrentCamera:WorldToViewportPoint(p78.Position)

		if v677 and #workspace.CurrentCamera:GetPartsObscuringTarget({
			workspace.CurrentCamera.CFrame.Position,
			p78.Position
		}, t78) == 0 then
			return true
		end
	end

	if p77:IsA("Model") then
		local Humanoid = p77:FindFirstChild("Humanoid")

		for _, child in pairs(p77:GetChildren()) do
			if child:IsA("BasePart") and (Humanoid and (p77 == child.Parent and t2[child.Name]) or child.Transparency ~= 1 or b9) then
				v453 = checkForVisibility(child)

				if v453 then
					return v453
				end
			end
		end

		return v453
	end

	if p77:IsA("BasePart") and (p77.Transparency ~= 1 or b9) then
		v453 = checkForVisibility(p77)
	end

	return v453
end
function t1.CreateProgressBar(_: {[any]: any}, s27: string, n31: number) -- line: 1693
	local u465 = s27 or "Performing Action"
	local u466 = tonumber(n31) or 5
	local LocalPlayer = game.Players.LocalPlayer
	local clone = game.ReplicatedStorage.Assets.UI.ProgressBar:Clone()

	clone.Title.Text = `{ u465 }.`
	clone.Parent = LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI")
	game.Debris:AddItem(clone, u466)
	task.spawn(function() -- line: 1703
		-- upvalues: clone (copy), u466 (ref), u465 (ref)
		local n32 = 0
		local n33 = 0
		local n34 = 0

		while clone.Parent do
			local v681 = n32 / u466
			local v682 = if v681 ~= 0 then 1 / v681 else 0

			clone.Bar.Clipping.Size = UDim2.fromScale(v681, 1)
			clone.Bar.Clipping.Top.Size = UDim2.fromScale(v682, 1)

			if n33 >= 0.3 then
				n33 = 0
				n34 += 1
				clone.Title.Text = `{ u465 }{ string.rep(".", n34 % 3 + 1) }`
			end

			local dt = game["Run Service"].Heartbeat:Wait()

			n32 = math.clamp(n32 + dt, 0, u466)
			n33 += dt
		end
	end)

	return clone
end

local ScreenGui2 = nil
local Frame = nil

function t1.FadeIn(_: {[any]: any}, t81: {[any]: any}) -- line: 1736
	-- upvalues: Frame (ref), Initializer (copy), ScreenGui2 (ref), TweenService (copy)
	if not t81 then
		t81 = {}
	end

	if Frame and Frame.Parent then
		Initializer.Debug("FadeIn cancelled b/c there's already a fade that exists!")

		return
	end

	if not ScreenGui2 then
		ScreenGui2 = Instance.new("ScreenGui")
		ScreenGui2.Name = "FadeUI"
		ScreenGui2.IgnoreGuiInset = true
		ScreenGui2.ResetOnSpawn = false
		ScreenGui2.DisplayOrder = 10
		ScreenGui2.Parent = Initializer.Player.PlayerGui
	end

	Frame = Instance.new("Frame")
	Frame.Name = "Fade"
	Frame.BackgroundTransparency = t81.StartTransparency or 1
	Frame.BackgroundColor3 = t81.Color or Color3.new()
	Frame.Size = UDim2.fromScale(1, 1)
	Frame.Parent = ScreenGui2

	if t81.InstantTween then
		Frame.BackgroundTransparency = t81.EndTransparency or 0

		return
	end

	local tween = TweenService:Create(Frame, t81.TweenInfo or TweenInfo.new(t81.Time or 0.325, Enum.EasingStyle.Linear), {
		BackgroundTransparency = t81.EndTransparency or 0
	})

	tween:Play()

	if t81.Yield then
		tween.Completed:Wait()
	end
end
function t1.FadeOut(_: {[any]: any}, t83: {[any]: any}) -- line: 1774
	-- upvalues: Frame (ref), Initializer (copy), ScreenGui2 (ref), TweenService (copy), Debris (copy)
	if not t83 then
		t83 = {}
	end

	if not Frame then
		Initializer.Debug("FadeOut cancelled b/c there's no fade that exists!")

		return
	end

	if not ScreenGui2 then
		Initializer.Debug("FadeOut called before ever calling FadeIn!")

		return
	end

	local tween = TweenService:Create(Frame, t83.TweenInfo or TweenInfo.new(t83.Time or 0.325, Enum.EasingStyle.Linear), {
		BackgroundTransparency = t83.Transparency or 1
	})

	tween:Play()
	Debris:AddItem(Frame, tween.TweenInfo.Time)

	if t83.Yield then
		tween.Completed:Wait()
	end

	Frame = nil
end
function t1.CreateWarning(_: {[any]: any}, s28: string, s29: string, p79) -- line: 1796
	local LocalPlayer = game.Players.LocalPlayer
	local s28_2 = LocalPlayer.PlayerGui.TemporaryUI:FindFirstChild(s28)

	if s28_2 then
		s28_2:Destroy()
	end

	local clone = (p79 or game.ReplicatedStorage.Assets.UI.Warning):Clone()

	clone.Name = s28
	clone.Title.Text = tostring(s29)
	clone.Parent = LocalPlayer.PlayerGui.TemporaryUI
	task.delay(3, function() -- line: 1809
		-- upvalues: clone (copy)
		if clone.Parent then
			if clone:GetAttribute("InstantDeletion") then
				clone:Destroy()

				return
			end

			game.Debris:AddItem(clone, 1)
			game.TweenService:Create(clone, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				BackgroundTransparency = 1
			}):Play()
			game.TweenService:Create(clone.Title, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				TextTransparency = 1,
				TextStrokeTransparency = 1,
				BackgroundTransparency = 1
			}):Play()
		end
	end)
end
function t1.DisplayBubble(_: {[any]: any}, p80, s30: string) -- line: 1823
	-- upvalues: Network (copy)
	if not p80 then
		return
	end

	if game["Run Service"]:IsServer() then
		Network:FireAllClientConnection("DisplayBubble", "REMOTE_EVENT", p80, s30)

		return
	end

	game.TextChatService:DisplayBubble(p80, s30)
end
function t1.ToggleControls(_: {[any]: any}, b10: boolean) -- line: 1833
	-- upvalues: Initializer (copy)
	local Controls = require(Initializer.Player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()

	if not b10 then
		Controls:Disable()

		return
	end

	Controls:Enable()
end
function t1.ToggleResetButton(_, p82) -- line: 1845
	task.spawn(function() -- line: 1846
		-- upvalues: p82 (copy)
		game:GetService("StarterGui"):SetCore("ResetButtonCallback", p82)
	end)
end
function t1.ToggleSprinting(_, p84, p85, p86) -- line: 1853
	-- upvalues: Network (copy)
	Network:FireConnection("DisableSprinting", p84, not p85)

	if p86 then
		task.delay(p86, function() -- line: 1856
			-- upvalues: Network (copy), p84 (copy), p85 (copy)
			Network:FireConnection("DisableSprinting", p84, p85)
		end)
	end
end
function t1.CreateMoneyDisplay(_, p88) -- line: 1863
	-- upvalues: t1 (copy), DataHandler (copy), Sounds (copy), Initializer (copy)
	local NumberValue = Instance.new("NumberValue")

	NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 1866
		-- upvalues: NumberValue (copy), t1 (copy), p88 (copy)
		local v684 = math.round(NumberValue.Value)
		local v685 = t1:ToCommas(v684)

		p88.CurrentBalance.Text = `{ v685 }$ `
	end)

	local Money = DataHandler:Get():WaitForChild("Stats"):FindFirstChild("Money", true)

	Money:GetPropertyChangedSignal("Value"):Connect(function() -- line: 1875
		-- upvalues: NumberValue (copy), Money (copy), p88 (copy)
		game.TweenService:Create(NumberValue, TweenInfo.new(1), {
			Value = Money.Value
		}):Play()
		p88.CurrentBalance.TextSize = p88.CurrentBalance.AbsoluteSize.Y
	end)
	NumberValue.Value = Money.Value
	p88.CurrentBalance.Text = `{ t1:ToCommas((math.round(NumberValue.Value))) }$ `
	p88.CurrentBalance.TextSize = p88.CurrentBalance.AbsoluteSize.Y
	p88.BuyMore.MouseEnter:Connect(function() -- line: 1886
		-- upvalues: Sounds (copy)
		Sounds:Play("hover")
	end)
	p88.BuyMore.MouseLeave:Connect(function() -- line: 1887
		-- upvalues: Sounds (copy)
		Sounds:Play("hoverEnd")
	end)
	p88.BuyMore.MouseButton1Click:Connect(function() -- line: 1888
		-- upvalues: Initializer (copy)
		local Shop = Initializer.PlayerSystems.Shop

		Initializer.PlayerSystems.SidebarHandler.SidebarMenus.Shop:ToggleMenu(true)
		Shop:SwitchTab("Robux")
	end)
end
function t1.ApplyVelocity(_: {[any]: any}, p89, n35: number, b11: boolean, n36: number?) -- line: 1897
	-- upvalues: Players (copy), Maid (copy), RunService (copy)
	if p89 and p89:IsA("Model") then
		p89 = p89.PrimaryPart
	end

	if not p89 then
		return nil
	end

	local AssemblyMass = p89.AssemblyMass

	for _, descendant in (p89.Parent:GetDescendants()) do
		if descendant:IsA("BasePart") and not descendant.Massless and descendant ~= p89 then
			AssemblyMass += descendant.AssemblyMass
		end
	end

	local Actors = require(game.ReplicatedStorage.Modules.Actors)
	local player = Players:GetPlayerFromCharacter(p89.Parent)
	local v509 = player and Actors.CurrentActors[player]
	local u510 = v509 and (not not v509.GetPivot and v509:GetPivot()) or p89.CFrame
	local LinearVelocity = Instance.new("LinearVelocity")

	LinearVelocity.MaxForce = AssemblyMass * 350
	LinearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
	LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	LinearVelocity.LineDirection = Vector3.new(u510.LookVector.X, 0, u510.LookVector.Z)
	LinearVelocity.LineVelocity = n35 or 0
	LinearVelocity.Attachment0 = p89:FindFirstChild("RootAttachment") or p89:FindFirstChildOfClass("Attachment")
	LinearVelocity.Parent = p89

	local v512 = Janitor.new()

	if b11 then
		task.spawn(function() -- line: 1924
			-- upvalues: v512 (copy), RunService (copy), LinearVelocity (copy), p89 (ref), u510 (ref), v509 (copy), n36 (copy)
			v512:Add(RunService.Heartbeat:Connect(function(_: number) -- line: 1925
				-- upvalues: LinearVelocity (copy), p89 (ref), v512 (copy), u510 (ref), v509 (copy), n36 (copy)
				if not LinearVelocity.Active or not p89.Parent then
					v512:Destroy()
				end

				u510 = v509 and (not not v509.GetPivot and v509:GetPivot()) or p89.CFrame
				LinearVelocity.LineDirection = LinearVelocity.LineDirection:Lerp(Vector3.new(u510.LookVector.X, 0, u510.LookVector.Z), n36 or 0)
			end))
		end)
	end

	return LinearVelocity, v512
end

local tweenInfo = TweenInfo.new(0.25)
local t88 = {}
local t89 = {}

function t1.RevealPlayerAura(_: {[any]: any}, p90, n38: number, color3: Color3, n39: number?, t91: {[any]: any}) -- line: 1944
	-- upvalues: t1 (copy), t88 (copy), DataHandler (copy), Network (copy), Debris (copy), TweenService (copy), tweenInfo (copy), t89 (copy)
	local v519 = n39 or -1
	local v520 = nil
	if typeof(p90) == "Instance" then
		v520 = (p90:IsA("Player") and p90.Character or p90)
	end
	local v521 = v520 and game.Players:GetPlayerFromCharacter(v520)
	local LocalPlayer = game.Players.LocalPlayer
	local Character = LocalPlayer.Character

	if v520 and Character and (not v520:GetAttribute("Undetectable") or tostring(v520.Parent) == tostring(Character.Parent) or #t1:GetAliveSurvivorCharacters() <= 1) then
		local t92 = {
			Killers = Color3.new(1, 0, 0),
			Survivors = Color3.new(1, 0.75, 0),
			Spectating = Color3.new(1, 1, 1)
		}
		local v525 = v520:FindFirstChild("PlayerAura") or t88[v520]

		if v525 then
			return
		end

		local v526 = color3 or (t92[tostring(v520.Parent)] or (t92[tostring(v520)] or t92.Spectating))
		local AltHighlightsValue = DataHandler:Get().Settings.Game.AltHighlights.Value

		if v521 then
			Network:FireServerConnection("RevealedAura", "REMOTE_EVENT", v521, n38)
		end

		local clone

		if AltHighlightsValue then
			if v520:IsA("Model") and not v520.PrimaryPart then
				return
			end

			clone = game.ReplicatedStorage.Assets.UI.Highlight:Clone()
			clone.Name = "PlayerAura"
			clone.Adornee = v520:FindFirstChild("Head") or (v520:IsA("Model") and v520.PrimaryPart or v520)
			clone.Container.ImageColor3 = v526
			clone.Parent = LocalPlayer.PlayerGui.TemporaryUI
			t88[v520] = clone

			local ViewportFrame = clone.Container.ViewportFrame
			local v530 = if not v520:IsA("Model") then ViewportFrame.PartCenter.CFrame else ViewportFrame.ModelCenter.CFrame
			local Archivable = v520.Archivable

			v520.Archivable = true

			local clone5 = v520:Clone()

			v520.Archivable = Archivable

			if not clone5 then
				warn("i don't even know how this happens dude")

				return
			end

			if v520:IsA("Model") then
				clone5:SetPrimaryPartCFrame(v530)
			else
				clone5.CFrame = v530
			end

			clone5.Parent = ViewportFrame

			local t93 = {
				ViewportFrame,
				ViewportFrame.Parent
			}

			Debris:AddItem(clone, tonumber(n38) or 10)

			if not v525 then
				for _, v in pairs(t93) do
					TweenService:Create(v, TweenInfo.new(1), {
						ImageTransparency = 0
					}):Play()
				end
			else
				for _, v in pairs(t93) do
					v.ImageTransparency = 0
				end
			end

			if n38 ~= "inf" then
				local v538 = tonumber(n38) or 10

				task.delay(v538 - 1, function() -- line: 2044
					-- upvalues: clone (ref), t88 (copy), v520 (copy), t93 (copy), TweenService (copy)
					if not clone or not clone.Parent then
						return
					end

					clone.Name = "goodbai"

					if t88[v520] == clone then
						t88[v520] = nil
					end

					for _, v in pairs(t93) do
						TweenService:Create(v, TweenInfo.new(1), {
							ImageTransparency = 1
						}):Play()
					end
				end)
			end

			local v539 = clone.Adornee and (clone.Adornee:IsA("Model") and clone.Adornee.PrimaryPart or clone.Adornee:IsA("BasePart") and clone.Adornee)

			if v539 and v519 > 0 then
				if v519 < (v539.Position - Character.PrimaryPart.Position).Magnitude then
					for _, v in pairs(t93) do
						v.ImageTransparency = 1
					end
				end

				local v542 = nil

				while task.wait(0.5) and clone and clone.Parent do
					local v543 = v519 < (v539.Position - Character.PrimaryPart.Position).Magnitude

					if v542 ~= v543 then
						v542 = v543

						for _, v in pairs(t93) do
							game.TweenService:Create(v, tweenInfo, {
								ImageTransparency = not v543 and 0 or 1
							}):Play()
						end
					end
				end
			end
		else
			local t94 = {}

			if v525 and t89[v525] then
				t94 = t1:CopyTable(t89[v525])
				table.clear(t89[v525])
				t89[v525] = nil
			end

			for _, child in ipairs(v520:GetChildren()) do
				if child:IsA("Highlight") and child.Name ~= "PlayerAura" then
					child.Parent = nil
					table.insert(t94, child)
				end
			end

			clone = Instance.new("Highlight")
			clone.Name = "PlayerAura"
			clone.FillColor = v526
			clone.OutlineColor = v526
			clone.Parent = v520

			for v549, v550 in t91 or {} do
				clone[v549] = v550
			end

			if n38 ~= "inf" then
				local num = tonumber(n38)

				Debris:AddItem(clone, num or 10)
			end

			t89[clone] = t94

			local connection = v520.ChildAdded:Connect(function(child) -- line: 2122
				-- upvalues: clone (ref), t94 (ref)
				if not clone or not clone.Parent then
					return
				end

				if child.ClassName == "Highlight" and child.Name ~= "PlayerAura" then
					table.insert(t94, child)
				end
			end)

			if not v525 then
				local FillTransparency = clone.FillTransparency
				local OutlineTransparency = clone.OutlineTransparency

				clone.FillTransparency = 1
				clone.OutlineTransparency = 1
				TweenService:Create(clone, TweenInfo.new(1), {
					FillTransparency = FillTransparency,
					OutlineTransparency = OutlineTransparency
				}):Play()
			end

			if n38 ~= "inf" then
				local v555 = tonumber(n38) or 10

				task.delay(v555 - 1, function() -- line: 2143
					-- upvalues: connection (copy), clone (ref), v520 (copy), t94 (ref), t89 (copy), TweenService (copy)
					connection:Disconnect()

					if clone and clone.Parent then
						if v520 and v520.Parent then
							for _, v in pairs(t94) do
								if (v or v.Parent) and v.Name == "PlayerAura" then
									v.Parent = v520
								end
							end
						else
							for _, v in pairs(t94) do
								v:Destroy()
							end
						end

						table.clear(t94)
						t89[clone] = nil
						clone.Name = "goodbai"
						TweenService:Create(clone, TweenInfo.new(1), {
							FillTransparency = 1,
							OutlineTransparency = 1
						}):Play()
					end
				end)
			end

			local v556 = clone.Parent and (clone.Parent:IsA("Model") and clone.Parent.PrimaryPart or clone.Parent:IsA("BasePart") and clone.Parent)

			if v556 and v519 > 0 then
				if v519 < (v556.Position - Character.PrimaryPart.Position).Magnitude then
					clone.FillTransparency = 1
					clone.OutlineTransparency = 1
				end

				local v557 = nil

				while task.wait(0.5) and clone and clone.Parent do
					local v558 = v519 < (v556.Position - Character.PrimaryPart.Position).Magnitude

					if v557 ~= v558 then
						v557 = v558
						game.TweenService:Create(clone, tweenInfo, {
							FillTransparency = not v558 and 0.5 or 1,
							OutlineTransparency = not v558 and 0 or 1
						}):Play()
					end
				end
			end
		end
	end
end
function t1.BezierBoneTracking(_: {[any]: any}, rootPart, bones: {any}, startPoint: Vector3, controlPoint: Vector3, endPoint: Vector3, initialAlpha: number?, duration: number?)
	local self = {}
	self.StartPoint = startPoint
	self.ControlPoint = controlPoint
	self.EndPoint = endPoint
	self.Alpha = initialAlpha or 0
	self.Time = initialAlpha or 0
	self.Duration = duration or 1
	self._destroyed = false

	local numBones = #bones

	local function bezierPoint(t: number, p0: Vector3, p1: Vector3, p2: Vector3)
		local a = p0:Lerp(p1, t)
		local b = p1:Lerp(p2, t)
		return a:Lerp(b, t)
	end

	self._connection = RunService.Heartbeat:Connect(function()
		if self._destroyed then
			return
		end

		local alpha = self.Alpha or self.Time or 0
		if alpha <= 0 or numBones == 0 then
			return
		end

		for i, bone in ipairs(bones) do
			if bone and bone.Parent then
				local t = (i / numBones) * alpha
				local worldPos = bezierPoint(t, self.StartPoint, self.ControlPoint, self.EndPoint)

				local parent = bone.Parent
				local parentCFrame = (parent:IsA("Bone") and parent.TransformedWorldCFrame) or parent.CFrame
				local localCFrame = parentCFrame:ToObjectSpace(CFrame.new(worldPos))

				bone.Transform = localCFrame
			end
		end
	end)

	function self.Destroy(s)
		s._destroyed = true
		if s._connection then
			s._connection:Disconnect()
			s._connection = nil
		end
	end

	return self
end
function t1.CreateCameraOffset(_, subject, offset, tag, duration)
    local character = subject and (subject:IsA("Model") and subject or subject.Character)
    local folder = character and character:FindFirstChild("CameraOffsetMultipliers")
    if character and not folder then folder=Instance.new("Folder");folder.Name="CameraOffsetMultipliers";folder.Parent=character end
    local name = tostring(tag or "Untagged")
    local previous = folder and folder:FindFirstChild(name)
    if previous then previous:Destroy() end
    local value = Instance.new("Vector3Value")
    value.Name = name
    value.Value = offset or Vector3.zero
    value.Parent = folder
    if duration then game:GetService("Debris"):AddItem(value, duration) end
    return value
end
function t1.ApplyUnsafeTouched(_: {[any]: any}, p91, b12: boolean?, p92: ((...any) -> ...any), n40: number) -- line: 2194
	assert(typeof(p91) == "Instance", "Bad instance, must be BasePart.")
	assert(type(p92) == "function", "Bad callback, must be function.")

	local _ = b12 or false
	local u565 = n40 or p91.Size.Magnitude * 2
	local u566 = nil
	local t96 = {
		Disconnect = function() -- line: 2203
			-- upvalues: u566 (ref)
			if u566 then
				u566:Disconnect()
				u566 = nil
			end
		end
	}

	p91.CanTouch = true
	u566 = p91.Touched:Connect(function(part) -- line: 2212
		-- upvalues: p91 (copy), u565 (ref), p92 (copy), t96 (copy)
		if (part.Position - p91.Position).Magnitude > u565 then
			return
		end

		p92(t96, part)
	end)

	return t96
end
function t1.GetAliveSurvivorCharacters(_) -- line: 2227
	-- upvalues: t1 (copy)
	local t97 = {}

	for _, child in workspace.Players.Survivors:GetChildren() do
		if t1:IsAlive(child) then
			table.insert(t97, child)
		end
	end

	return t97
end
function t1.ApplyOnTouched(_: {[any]: any}, p94, b13: boolean?, p95: ((...any) -> ...any)) -- line: 2242
	assert(typeof(p94) == "Instance", "Bad instance, must be BasePart.")
	assert(type(p95) == "function", "Bad callback, must be function.")

	local u576 = b13 or false
	local connection = nil

	connection = p94.Touched:Connect(function(part) -- line: 2248
		-- upvalues: p94 (copy), connection (ref), p95 (copy), u576 (ref)
		if not p94 or not p94.Parent then
			connection:Disconnect()

			return
		end

		p95(connection, part)

		if u576 and connection then
			connection:Disconnect()
		end
	end)

	return connection
end
function t1.RevealPlayerAuraTo(_: {[any]: any}, p96, p97, n41: number, color3: Color3?, n42: number?) -- line: 2298
	-- upvalues: Network (copy)
	if p96 and p96:IsA("Model") then
		p96 = game.Players:GetPlayerFromCharacter(p96)
	end

	Network:FireClientConnection(p96, "RevealPlayerAura", "REMOTE_EVENT", p97, n41, color3, n42)
end
function t1.RemovePlayerAuraFrom(_: {[any]: any}, p98, p99) -- line: 2309
	-- upvalues: v12 (copy), Network (copy), v11 (copy), t89 (copy), Debris (copy), TweenService (copy), t88 (copy)
	if not p98 then
		return
	end

	if v12 then
		if p99 then
			Network:FireClientConnection(p99, "RemovePlayerAura", "REMOTE_EVENT", p98)

			return
		end

		Network:FireAllClientConnection("RemovePlayerAura", "REMOTE_EVENT", p98)

		return
	end

	if v11 then
		local v587 = p98:IsA("Player") and p98.Character or p98
		local Character = game.Players.LocalPlayer.Character

		if v587 then
			local PlayerAura = v587:FindFirstChild("PlayerAura")

			if PlayerAura and tostring(Character.Parent) ~= tostring(v587.Parent) then
				local t101 = {}

				if t89[PlayerAura] then
					if v587 and v587.Parent then
						for _, v in pairs(t101) do
							if v or v.Parent then
								v.Parent = v587
							end
						end
					else
						for _, v in pairs(t101) do
							v:Destroy()
						end
					end

					table.clear(t89[PlayerAura])
					t89[PlayerAura] = nil
				end

				PlayerAura.Name = "goodbai"
				Debris:AddItem(PlayerAura, 1)
				TweenService:Create(PlayerAura, TweenInfo.new(1), {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()

				return
			end

			if t88[v587] then
				t88[v587]:Destroy()
				t88[v587] = nil
			end
		end
	end
end
function t1.GetClosestPlayerFromPosition(_: {[any]: any}, vector3: Vector3, t103: {[any]: any}) -- line: 2358
	-- upvalues: t1 (copy)
	local v598 = t103 or {}

	v598.MaxDistance = v598.MaxDistance or 9999
	v598.PlayerSelection = v598.PlayerSelection or "Survivors"
	v598.VerticalMultiplier = v598.VerticalMultiplier or 1

	local v599 = v598.IncludedSelection or {}

	for _, child in pairs(workspace.Players:GetChildren()) do
		if (v598.PlayerSelection == "All" or child.Name == v598.PlayerSelection) and child.Name ~= "Spectating" then
			for _, child3 in pairs(child:GetChildren()) do
				if not child3:GetAttribute("Undetectable") or v598.OverrideUndetectable or #t1:GetAliveSurvivorCharacters() <= 1 then
					table.insert(v599, child3)
				end
			end
		end
	end

	local t104 = {}

	for _, v in pairs(v599) do
		if t1:IsAlive(v) then
			local Actor = t1:GetActor(v)
			local Magnitude = (((Actor and (not not Actor.GetPivot and Actor:GetPivot()) or v.PrimaryPart.CFrame).Position - vector3) * Vector3.new(1, v598.VerticalMultiplier, 1)).Magnitude

			if Magnitude and not (Magnitude > (tonumber(v598.MaxDistance) or 999)) then
				table.insert(t104, {
					Player = v,
					Distance = Magnitude
				})
			end
		end
	end

	table.sort(t104, function(p100, p101) -- line: 2390
		return p100.Distance < p101.Distance
	end)

	if v598.ReturnTable then
		return t104
	end

	local v609 = t104[1]

	if v609 then
		return v609.Player, v609.Distance
	end
end
function t1.GetPlayerRootLookVector(_: {[any]: any}, p102) -- line: 2404
	-- upvalues: v11 (copy), Network (copy)
	if v11 or not p102 then
		return
	end

	os.clock()

	local t106 = {}
	local v613 = Network:FireClientConnection(p102, "GetLocalPosData", "REMOTE_FUNCTION")

	if v613 then
		v613:gsub("[%d%.%-e]+", function(p103) -- line: 2412
			-- upvalues: t106 (copy)
			table.insert(t106, (tonumber(p103)))
		end)
		v613 = Vector3.new(t106[4], t106[5], t106[6])
	end

	return v613 or p102.Character and (p102.Character.PrimaryPart and p102.Character.PrimaryPart.CFrame.LookVector)
end
function t1.OnPlayingStateChanged(p104: ((...any) -> ...any)) -- line: 2422
	local LocalPlayer = game.Players.LocalPlayer
	local v616 = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

	task.spawn(p104, (tostring(v616.Parent)))
	v616:GetPropertyChangedSignal("Parent"):Connect(function() -- line: 2426
		-- upvalues: p104 (copy), v616 (copy)
		p104((tostring(v616.Parent)))
	end)
end

local t107 = {}

function t1.OnPlayerAdded(p105: ((...any) -> ...any)) -- line: 2433
	-- upvalues: Players (copy), spawn (copy), t107 (copy)
	for _, player in (Players:GetPlayers()) do
		spawn(p105, player)
	end

	table.insert(t107, p105)
end

Players.PlayerAdded:Connect(function(player) -- line: 2441
	-- upvalues: t107 (copy), spawn (copy)
	for _, v622 in t107 do
		spawn(v622, player)
	end
end)

function t1.OnCharacterAdded(p106: ((...any) -> ...any)) -- line: 2447
	-- upvalues: t1 (copy)
	t1.OnPlayerAdded(function(p107) -- line: 2448
		-- upvalues: p106 (copy)
		if p107.Character then
			p106(p107.Character, p107)
		end

		p107.CharacterAdded:Connect(function() -- line: 2452
			-- upvalues: p106 (copy), p107 (copy)
			p106(p107.Character, p107)
		end)
	end)
end
function t1.ValueBaseToTable(_: {[any]: any}, p108) -- line: 2458
	local t109 = {}

	local function recurse(p109, p110) -- line: 2461
		-- upvalues: recurse (copy)
		for _, child in pairs(p109:GetChildren()) do
			local childName = child.Name

			if child:IsA("Folder") then
				p110[childName] = {}
				recurse(child, p110[childName])
			else
				p110[childName] = child.Value
			end
		end
	end

	recurse(p108, t109)

	return t109
end
function t1.ValueTableToBase(_: {[any]: any}, t111: {[any]: any}, p111, b14: boolean?) -- line: 2477
	local t112 = {
		number = "IntValue",
		boolean = "BoolValue",
		string = "StringValue"
	}
	local n43 = 0

	local function recurse(p112, p113) -- line: 2486
		-- upvalues: recurse (copy), t112 (copy), b14 (copy), n43 (ref)
		local t113 = {}

		for _, child in (p113:GetChildren()) do
			t113[child.Name] = child
		end

		for k, v in pairs(p112) do
			if k == "NonInstanced" then
				continue
			end

			if typeof(v) == "table" then
				local v712 = t113[k]

				if not v712 then
					v712 = Instance.new("Folder")
					v712.Name = k
					v712.Parent = p113
				end

				recurse(v, v712)

				continue
			end

			local v713 = t113[k]

			if not v713 then
				local v714 = t112[typeof(v)]

				if not v714 then
					warn(`[Util:ValueTableToBase | LOG]: { v714 } is not a valid datatype for { v }`)

					continue
				end

				v713 = Instance.new(v714)
				v713.Name = k
			end

			v713.Value = v
			v713.Parent = p113

			if b14 then
				n43 += 1

				if n43 >= 3 then
					n43 = 0
					task.wait()
				end
			end
		end
	end

	recurse(t111, p111)
end
function t1.EmitParticles(_, p115) -- line: 2534
	if typeof(p115) == "Instance" then
		p115 = p115:GetDescendants()
	end

	for _, v in ipairs(p115) do
		if v:IsA("ParticleEmitter") then
			local EmitCount = v:GetAttribute("EmitCount")
			local EmitDelay = v:GetAttribute("EmitDelay")
			local v641 = v:GetAttribute("EmitDuration") or (v:GetAttribute("Toggle") or not EmitCount)

			local function f() -- line: 2544
				-- upvalues: v641 (copy), v (copy), EmitCount (copy)
				if v641 then
					v.Enabled = true

					if typeof(v641) == "number" then
						task.delay(v641, function() -- line: 2549
							-- upvalues: v (copy)
							if v then
								v.Enabled = false
							end
						end)

						return
					end
				else
					v:Emit(EmitCount)
				end
			end

			if EmitDelay then
				task.delay(EmitDelay, f)
			else
				f()
			end
		end
	end
end

function t1.RoundNumber(_, value, places)
 local scale = 10 ^ (places or 0)
 return math.round(value * scale) / scale
end

return table.freeze(t1)


-- unrelated custom edit
]==========];originals[target]=target.Source end
do local target=put([==========[ServerScriptService/Server/Systems/Data/CombatStatistics]==========],"ModuleScript");target.Source=[==========[local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Actors=require(game.ReplicatedStorage.Modules.Actors)
local Schema=require(script.Schema)
local Stats={}
local sessions={}
local rigs=setmetatable({},{__mode="k"})
local damage=setmetatable({},{__mode="k"})
local nextSession=0
local function folder(parent,name)
 local object=parent:FindFirstChild(name)
 if not object then object=Instance.new("Folder");object.Name=name;object.Parent=parent end
 return object
end
function Stats:EnsureData(data)
 local root=folder(data,"Stats")
 for index,section in Schema do
  local group=folder(root,section[1]);group:SetAttribute("DisplayTitle",section[2]);group:SetAttribute("LayoutOrder",index)
  for order,field in section[3]do
   local value=group:FindFirstChild(field[1])
   if not value then value=Instance.new("NumberValue");value.Name=field[1];value.Value=0;value.Parent=group end
   value:SetAttribute("CombatStat",true);value:SetAttribute("DisplayTitle",field[2]);value:SetAttribute("LayoutOrder",order)
   if field[3]then value:SetAttribute("PostDisplayTitle","Time")end
  end
 end
 return root
end
local function dataFor(player)
 local data=player and player:FindFirstChild("PlayerData")
 return data and Stats:EnsureData(data)
end
local function add(root,section,name,delta)
 local value=root[section][name];value.Value+=delta
end
local function best(root,section,name,value)
 local stat=root[section][name];stat.Value=math.max(stat.Value,value)
end
local function account(state)
 if state.ended then return end
 local now=state.stoppedAt or os.clock();local elapsed=math.max(0,now-state.accounted)
 local root=dataFor(state.player)
 if root then
  add(root,"General","InGameTime",elapsed)
  best(root,state.role.."Stats","Best"..state.role.."Time",math.max(0,now-state.started))
 end
 state.accounted=now
end
local function death(state)
 if state.dead or state.ended then return end
 state.dead=true;state.stoppedAt=os.clock()
 account(state)
 local root=dataFor(state.player)
 if root then add(root,"General","TotalDeaths",1);add(root,state.role.."Stats",state.role.."Deaths",1)end
 local hit=damage[state.rig]
 if not hit or os.clock()-hit.time>10 then
  local name=state.rig:GetAttribute("RecentAttacker")
  local stamp=state.rig:GetAttribute("RecentAttackerTime")
  local player=type(name)=="string"and Players:FindFirstChild(name)
  local source=player and sessions[player]
  if source and type(stamp)=="number"and os.clock()-stamp<=10 then hit={state=source,time=stamp}end
 end
 if hit and os.clock()-hit.time<=10 then
  local killer=hit.state
  if killer.player~=state.player and killer.player.Parent==Players then
   local killerData=dataFor(killer.player)
   if killerData then
    add(killerData,"General","TotalKills",1)
    add(killerData,killer.role.."Stats",killer.role.."Kills",1)
    if sessions[killer.player]==killer and not killer.dead and not killer.ended then
     killer.streak+=1
     best(killerData,killer.role.."Stats","Best"..killer.role.."Killstreak",killer.streak)
    end
   end
  end
 end
 damage[state.rig]=nil
end
local function finish(state)
 if state.ended then return end
 if state.hum.Health<=0 then death(state)end
 account(state);state.ended=true
 for _,connection in state.connections do connection:Disconnect()end
 if sessions[state.player]==state then sessions[state.player]=nil end
end
function Stats:Observe(actor)
 local player=actor.Player
 if typeof(player)~="Instance"or not player:IsA("Player")then return end
 local rig=actor.Rig;local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 local role=actor.ActorType
 if role~="Survivor"and role~="Killer"then return end
 if not hum or not rig.Parent or hum.Health<=0 then return end
 local old=sessions[player]
 if old and old.rig==rig then return end
 if old then finish(old)end
 nextSession+=1
 local now=os.clock()
 local state={player=player,rig=rig,hum=hum,role=role,started=now,accounted=now,streak=0,connections={},id=nextSession}
 sessions[player]=state;rigs[rig]=state
 rig:SetAttribute("CombatSessionId",nextSession)
 dataFor(player)
 table.insert(state.connections,hum.HealthChanged:Connect(function(value)if value<=0 then death(state)end end))
 table.insert(state.connections,hum.Died:Connect(function()death(state)end))
end
function Stats:RecordDamage(creator,creatorRig,victimRig)
 local victim=rigs[victimRig]
 if not victim or victim.ended then return end
 local attacker=rigs[creatorRig]
 if attacker and attacker.player==creator and creator~=victim.player then damage[victimRig]={state=attacker,time=os.clock()}
 else damage[victimRig]=nil end
end
function Stats:FlushPlayer(player)
 local state=sessions[player]
 if state then finish(state)end
end
function Stats.Start()
 if not RunService:IsServer()then return end
 local function forceFriendlyFire()if workspace:GetAttribute("FriendlyFire")~=true then workspace:SetAttribute("FriendlyFire",true)end end
 forceFriendlyFire();workspace:GetAttributeChangedSignal("FriendlyFire"):Connect(forceFriendlyFire)
 Actors.ActorAdded:Connect(function(actor)Stats:Observe(actor)end)
 Actors.ActorRemoved:Connect(function(actor)
  local state=sessions[actor.Player]
  if state and state.rig==actor.Rig then finish(state)end
 end)
 for _,actor in Actors.CurrentActors do Stats:Observe(actor)end
 local function loaded(player)
  task.spawn(function()
   local data=player:WaitForChild("PlayerData",60)
   if data and player.Parent==Players then Stats:EnsureData(data)end
  end)
 end
 Players.PlayerAdded:Connect(loaded)
 for _,player in Players:GetPlayers()do loaded(player)end
 local elapsed=0
 RunService.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<1 then return end;elapsed=0
  for _,state in sessions do
   if state.hum.Health<=0 then death(state)else account(state)end
  end
 end)
 game:BindToClose(function()for player in sessions do Stats:FlushPlayer(player)end end)
end
return Stats

-- unrelated custom edit
]==========];originals[target]=target.Source end
local install=function()
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing the n7 combat patch.")
local changes = {}
local function find(path)
 local result=game
 for name in path:gmatch("[^/]+") do result=result and result:FindFirstChild(name) end
 return result
end
local entries={
{[==========[ReplicatedStorage/Assets/Survivors/007n7/Behavior]==========],[==========[return v0;]==========],[==========[require(game.ReplicatedStorage.Modules.N7CombatClones).Install(v0)
return v0;]==========]},
{[==========[ServerStorage/Assets/Survivors/007n7/Behavior]==========],[==========[return v0;]==========],[==========[require(game.ReplicatedStorage.Modules.N7CombatClones).Install(v0)
return v0;]==========]},
{[==========[ReplicatedStorage/Assets/Survivors/007n7/Config]==========],[==========[return v0;]==========],[==========[v0.CloneSpeed = 24
v0.CloneHealth = 30
for _, entry in ipairs(v0.Information or {}) do
 if entry.Header == "CLONE" then
  entry.Text = "Cooldown: " .. tostring(v0.CloneCooldown) .. "s. Creates one combat clone with 30 HP and 24 movement speed. It attacks for 10 damage every 1.8s, with a 0.25s windup and 0.3s hit window. Survivors deal double damage to clones. Closest and Defend last 10s from spawn; Custom lasts 5s from its first attack attempt. Each additional living 007n7 reduces lifetime by 10%, capped at 40%. The clone disappears when its owner dies or leaves. Casting grants Invisibility IV and Undetectable I for " .. tostring(v0.InvisibilityTime) .. "s."
 elseif entry.Header == "INJECT" then
  entry.Text = "Cycle Mode: Closest / Defend / Custom. Closest attacks the nearest survivor or killer. Defend follows behind 007n7, engages within 16 studs of its owner and disengages beyond 24. Custom attacks the player you click or tap; the red target and Clone icon are visible only to you. Retargeting or changing modes never extends an active lifetime timer."
 end
end
return v0;]==========]},
{[==========[ServerStorage/Assets/Survivors/007n7/Config]==========],[==========[return v0;]==========],[==========[v0.CloneSpeed = 24
v0.CloneHealth = 30
for _, entry in ipairs(v0.Information or {}) do
 if entry.Header == "CLONE" then
  entry.Text = "Cooldown: " .. tostring(v0.CloneCooldown) .. "s. Creates one combat clone with 30 HP and 24 movement speed. It attacks for 10 damage every 1.8s, with a 0.25s windup and 0.3s hit window. Survivors deal double damage to clones. Closest and Defend last 10s from spawn; Custom lasts 5s from its first attack attempt. Each additional living 007n7 reduces lifetime by 10%, capped at 40%. The clone disappears when its owner dies or leaves. Casting grants Invisibility IV and Undetectable I for " .. tostring(v0.InvisibilityTime) .. "s."
 elseif entry.Header == "INJECT" then
  entry.Text = "Cycle Mode: Closest / Defend / Custom. Closest attacks the nearest survivor or killer. Defend follows behind 007n7, engages within 16 studs of its owner and disengages beyond 24. Custom attacks the player you click or tap; the red target and Clone icon are visible only to you. Retargeting or changing modes never extends an active lifetime timer."
 end
end
return v0;]==========]},
{[==========[ReplicatedStorage/Modules/DamageRules]==========],[==========[return DamageRules]==========],[==========[local fbmN7ScaleDamage = DamageRules.ScaleDamage
function DamageRules.ScaleDamage(source, damage, target)
    local result = fbmN7ScaleDamage(source, damage)
    if source and source:IsA("Player") then source = source.Character end
    if target and target:IsA("Humanoid") then target = target.Parent end
    local players = workspace:FindFirstChild("Players")
    local survivors = players and players:FindFirstChild("Survivors")
    if target and target:GetAttribute("N7CombatClone") and survivors and source and source.Parent == survivors then return result * 2 end
    return result
end
return DamageRules]==========]},
{[==========[ReplicatedStorage/Modules/Hitboxes]==========],[==========[.ScaleDamage(creatorChar, rawDamage)]==========],[==========[.ScaleDamage(creatorChar, rawDamage, victimChar)]==========]},
{[==========[ReplicatedStorage/Modules/Util]==========],[==========[.ScaleDamage(damageSource, num)]==========],[==========[.ScaleDamage(damageSource, num, p26)]==========]},
{[==========[ServerScriptService/Server/Systems/Data/CombatStatistics]==========],[==========[ local attacker=rigs[creatorRig]]==========],[==========[ if creatorRig and creatorRig:GetAttribute("N7CombatClone") then
  local reference=creatorRig:FindFirstChild("N7CombatOwner")
  local owner=reference and rigs[reference.Value]
  if owner and not owner.ended and owner.player.UserId==creatorRig:GetAttribute("N7CloneOwner") then
   creator,creatorRig=owner.player,owner.rig
  end
 end
 local attacker=rigs[creatorRig]]==========]},
}
for _,entry in ipairs(entries) do
 local target=find(entry[1])
 assert(target and target:IsA("ModuleScript"), "Missing "..entry[1]..". Nothing changed.")
 local original=target.Source
 local source=original:gsub("\r\n","\n")
 if not source:find(entry[3],1,true) then
  local first,last=source:find(entry[2],1,true)
  assert(first and not source:find(entry[2],last+1,true), "Unrecognized source: "..entry[1]..". Nothing changed.")
  table.insert(changes,{target=target,before=original,after=source:sub(1,first-1)..entry[3]..source:sub(last+1)})
 end
end
local helperParent=assert(find("ReplicatedStorage/Modules"))
local existing=helperParent:FindFirstChild("N7CombatClones")
local helperSource=[==========[local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
]==========]
local rulesSource=[==========[local Rules = {}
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
]==========]
if existing then
 local rules=existing:FindFirstChild("Rules")
 assert(existing:IsA("ModuleScript") and existing.Source==helperSource and rules and rules:IsA("ModuleScript") and rules.Source==rulesSource,"N7CombatClones already exists with different code. Nothing changed.")
end
if #changes==0 and existing then print("n7 combat patch already installed.");return end
local backup=Instance.new("Folder")
backup.Name="N7CombatBackup_"..tostring(os.time())
backup.Parent=game:GetService("ServerStorage")
local created
local ok,err=pcall(function()
 if not existing then
  created=Instance.new("ModuleScript");created.Name="N7CombatClones";created.Source=helperSource
  local rules=Instance.new("ModuleScript");rules.Name="Rules";rules.Source=rulesSource;rules.Parent=created
  created.Parent=helperParent
  local added=Instance.new("ObjectValue");added.Name="CreatedHelper";added.Value=created;added.Parent=backup
  local installedHelper=Instance.new("StringValue");installedHelper.Name="InstalledHelper";installedHelper.Value=helperSource;installedHelper.Parent=added
  local installedRules=Instance.new("StringValue");installedRules.Name="InstalledRules";installedRules.Value=rulesSource;installedRules.Parent=added
 end
 for index,change in ipairs(changes) do
  local saved=Instance.new("ModuleScript");saved.Name="Source"..index;saved.Source=change.before;saved.Parent=backup
  local installed=Instance.new("StringValue");installed.Name="InstalledSource";installed.Value=change.after;installed.Parent=saved
  local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.target;target.Parent=saved
  change.target.Source=change.after
 end
end)
if not ok then
 for _,change in ipairs(changes) do pcall(function()change.target.Source=change.before end)end
 if created then created:Destroy()end
 backup:Destroy()
 error("Installation rolled back: "..tostring(err))
end
print("n7 combat clones installed. Restart Play. Backup: "..backup:GetFullName())

end
local restore=function()
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before restoring.")
local backup
for _,folder in ipairs(game:GetService("ServerStorage"):GetChildren()) do
 if folder.Name:match("^N7CombatBackup_") and (not backup or folder.Name>backup.Name) then backup=folder end
end
assert(backup,"No n7 combat backup found.")
local added=backup:FindFirstChild("CreatedHelper")
if added and added.Value then
 local helper=added.Value
 local rules=helper:FindFirstChild("Rules")
 assert(added:FindFirstChild("InstalledHelper") and added:FindFirstChild("InstalledRules") and helper.Source==added.InstalledHelper.Value and rules and rules.Source==added.InstalledRules.Value,"Clone helper changed after installation. Nothing restored.")
end
local changes={}
for _,saved in ipairs(backup:GetChildren()) do
 if saved:IsA("ModuleScript") then
  local target=saved:FindFirstChild("Target")
  local installed=saved:FindFirstChild("InstalledSource")
  assert(target and target.Value and installed and target.Value.Source==installed.Value,"Sources changed after installation. Restore stopped without changes.")
  table.insert(changes,{target=target.Value,source=saved.Source,current=installed.Value})
 end
end
local ok,err=pcall(function()for _,change in ipairs(changes)do change.target.Source=change.source end end)
if not ok then
 for _,change in ipairs(changes)do pcall(function()change.target.Source=change.current end)end
 error("Restore rolled back: "..tostring(err))
end
local added=backup:FindFirstChild("CreatedHelper")
if added and added.Value then added.Value:Destroy()end
backup.Name="Restored_"..backup.Name
print("n7 combat patch restored. Restart Play.")

end

local modules=game.ReplicatedStorage.Modules
local first=game.ReplicatedStorage.Assets.Survivors["007n7"].Behavior
local original=first.Source
first.Source="return {}"
local beforeWrites=writes
assert(not pcall(install))
assert(writes==beforeWrites and not modules:FindFirstChild("N7CombatClones"))
first.Source=original
failAt=writes+5
assert(not pcall(install))
failAt=nil
for target,source in pairs(originals)do assert(target.Source==source)end
assert(not modules:FindFirstChild("N7CombatClones"))
for _,folder in ipairs(game.ServerStorage:GetChildren())do assert(not folder.Name:match("^N7CombatBackup_"))end
install()
assert(modules.N7CombatClones and modules.N7CombatClones.Rules)
for target in pairs(originals)do assert(target.Source:find("unrelated custom edit",1,true))end
assert(game.ReplicatedStorage.Assets.Survivors["007n7"].Config.Source:find("rbxassetid://777777777777777",1,true))
local beforeWrites=writes
install();assert(writes==beforeWrites)
local installed=first.Source
first.Source=installed.."\n-- later edit"
assert(not pcall(restore))
assert(modules.N7CombatClones)
first.Source=installed
local helper=modules.N7CombatClones
local helperSource=helper.Source
helper.Source=helperSource.."\n-- later helper edit"
assert(not pcall(restore))
helper.Source=helperSource
restore()
for target,source in pairs(originals)do assert(target.Source==source)end
assert(not modules:FindFirstChild("N7CombatClones"))
print("PASS installer: changed-source preflight writes nothing, atomic rollback, no failed-backup leak, idempotence, custom animation/source preservation, guarded restore including helper edits")
