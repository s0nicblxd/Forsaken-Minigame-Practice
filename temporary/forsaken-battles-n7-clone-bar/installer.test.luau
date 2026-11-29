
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

local function setup()
 fresh()
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Modules]========])or child(object,[========[
Modules]========],"ModuleScript")
object=object:FindFirstChild([========[
GameplayPolish]========])or child(object,[========[
GameplayPolish]========],"ModuleScript")
object.Source=[========[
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
 local deadline=workspace:GetServerTimeNow()+duration
 rig:SetAttribute("N7CloneDuration",duration)
 rig:SetAttribute("N7CloneEndsAt",deadline)
 local done=false
 local connections={}
 local function clear()
  if done then return end
  done=true
  for _,connection in connections do connection:Disconnect()end
  if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil);rig:SetAttribute("N7CloneDuration",nil)end
 end
 local hum=clone:FindFirstChildOfClass("Humanoid")
 if hum then table.insert(connections,hum.Died:Connect(clear))end
 table.insert(connections,clone.Destroying:Connect(clear))
 table.insert(connections,rig.Destroying:Connect(clear))
 task.delay(duration,clear)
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
 local cloneLabel=nil
 local alive=true
 local function cleanup()
  if not alive then return end
  alive=false
  for _,connection in connections do connection:Disconnect()end
  for _,object in owned do object:Destroy()end
  if cloneLabel then cloneLabel:Destroy();cloneLabel=nil end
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
  local deadline=character:GetAttribute("N7CloneEndsAt")
  local left=Support.Remaining(deadline,workspace:GetServerTimeNow())
  local player=game.Players.LocalPlayer
  local temporary=player.PlayerGui:FindFirstChild("TemporaryUI")
  local abilities=temporary and temporary:FindFirstChild("AbilityContainer")
  local button=abilities and abilities:FindFirstChild("Clone")
  if left>0 and button then
   if not cloneLabel or cloneLabel.Parent~=button then
    if cloneLabel then cloneLabel:Destroy()end
    cloneLabel=Instance.new("TextLabel");cloneLabel.Name="CloneDurationTracker";cloneLabel.BackgroundColor3=Color3.new(0,0,0);cloneLabel.BackgroundTransparency=.25
    cloneLabel.TextColor3=Color3.new(1,1,1);cloneLabel.Font=Enum.Font.GothamBold;cloneLabel.TextSize=13
    cloneLabel.ZIndex=20
    local bar=Instance.new("Frame");bar.Name="LifespanBar";bar.BorderSizePixel=0;bar.BackgroundColor3=Color3.fromRGB(35,35,35);bar.Size=UDim2.new(1,0,0,4);bar.Position=UDim2.fromScale(0,1);bar.ZIndex=21;bar.Parent=cloneLabel
    local fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(125,235,255);fill.Size=UDim2.fromScale(1,1);fill.ZIndex=22;fill.Parent=bar
    cloneLabel.AnchorPoint=Vector2.new(.5,1);cloneLabel.Position=UDim2.fromScale(.5,-.05);cloneLabel.Size=UDim2.new(1,0,0,18);cloneLabel.Parent=button
   end
   cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)
   local total=character:GetAttribute("N7CloneDuration")or 10
   cloneLabel.LifespanBar.Fill.Size=UDim2.fromScale(math.clamp(left/math.max(.01,total),0,1),1)
  elseif cloneLabel then cloneLabel.Visible=false end
 end))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,ui.Destroying:Connect(cleanup))
 return cleanup
end
return Support
]========]
end
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Assets]========])or child(object,[========[
Assets]========],"ModuleScript")
object=object:FindFirstChild([========[
Survivors]========])or child(object,[========[
Survivors]========],"ModuleScript")
object=object:FindFirstChild([========[
007n7]========])or child(object,[========[
007n7]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
return v0;]========]
end
do local object=game
object=object:FindFirstChild([========[
ServerStorage]========])or child(object,[========[
ServerStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Assets]========])or child(object,[========[
Assets]========],"ModuleScript")
object=object:FindFirstChild([========[
Survivors]========])or child(object,[========[
Survivors]========],"ModuleScript")
object=object:FindFirstChild([========[
007n7]========])or child(object,[========[
007n7]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
return v0;]========]
end
end
local function install()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Modules/GameplayPolish]========],edits={{[========[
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
 local deadline=workspace:GetServerTimeNow()+duration
 rig:SetAttribute("N7CloneDuration",duration)
 rig:SetAttribute("N7CloneEndsAt",deadline)
 local done=false
 local connections={}
 local function clear()
  if done then return end
  done=true
  for _,connection in connections do connection:Disconnect()end
  if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil);rig:SetAttribute("N7CloneDuration",nil)end
 end
 local hum=clone:FindFirstChildOfClass("Humanoid")
 if hum then table.insert(connections,hum.Died:Connect(clear))end
 table.insert(connections,clone.Destroying:Connect(clear))
 table.insert(connections,rig.Destroying:Connect(clear))
 task.delay(duration,clear)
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
 local cloneLabel=nil
 local alive=true
 local function cleanup()
  if not alive then return end
  alive=false
  for _,connection in connections do connection:Disconnect()end
  for _,object in owned do object:Destroy()end
  if cloneLabel then cloneLabel:Destroy();cloneLabel=nil end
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
  local deadline=character:GetAttribute("N7CloneEndsAt")
  local left=Support.Remaining(deadline,workspace:GetServerTimeNow())
  local player=game.Players.LocalPlayer
  local temporary=player.PlayerGui:FindFirstChild("TemporaryUI")
  local abilities=temporary and temporary:FindFirstChild("AbilityContainer")
  local button=abilities and abilities:FindFirstChild("Clone")
  if left>0 and button then
   if not cloneLabel or cloneLabel.Parent~=button then
    if cloneLabel then cloneLabel:Destroy()end
    cloneLabel=Instance.new("TextLabel");cloneLabel.Name="CloneDurationTracker";cloneLabel.BackgroundColor3=Color3.new(0,0,0);cloneLabel.BackgroundTransparency=.25
    cloneLabel.TextColor3=Color3.new(1,1,1);cloneLabel.Font=Enum.Font.GothamBold;cloneLabel.TextSize=13
    cloneLabel.ZIndex=20
    local bar=Instance.new("Frame");bar.Name="LifespanBar";bar.BorderSizePixel=0;bar.BackgroundColor3=Color3.fromRGB(35,35,35);bar.Size=UDim2.new(1,0,0,4);bar.Position=UDim2.fromScale(0,1);bar.ZIndex=21;bar.Parent=cloneLabel
    local fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(125,235,255);fill.Size=UDim2.fromScale(1,1);fill.ZIndex=22;fill.Parent=bar
    cloneLabel.AnchorPoint=Vector2.new(.5,1);cloneLabel.Position=UDim2.fromScale(.5,-.05);cloneLabel.Size=UDim2.new(1,0,0,18);cloneLabel.Parent=button
   end
   cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)
   local total=character:GetAttribute("N7CloneDuration")or 10
   cloneLabel.LifespanBar.Fill.Size=UDim2.fromScale(math.clamp(left/math.max(.01,total),0,1),1)
  elseif cloneLabel then cloneLabel.Visible=false end
 end))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,ui.Destroying:Connect(cleanup))
 return cleanup
end
return Support
]========],[========[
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
]========]}}},
{path=[========[
ReplicatedStorage/Assets/Survivors/007n7/Behavior]========],edits={{[========[
if game["Run Service"]:IsClient() and v104.Player == game.Players.LocalPlayer then]========],[========[
if game["Run Service"]:IsClient() and v104.Player == game.Players.LocalPlayer then
            require(game.ReplicatedStorage.Modules.CloneLifetimeUI).Attach(v104.Rig);]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/007n7/Behavior]========],edits={{[========[
if game["Run Service"]:IsClient() and v104.Player == game.Players.LocalPlayer then]========],[========[
if game["Run Service"]:IsClient() and v104.Player == game.Players.LocalPlayer then
            require(game.ReplicatedStorage.Modules.CloneLifetimeUI).Attach(v104.Rig);]========]}}}}
local helperSource=[========[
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
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("CloneLifetimeUI")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different CloneLifetimeUI helper exists. Nothing changed.")
local planned={}
for _,change in changes do
 change.object=find(change.path);change.before=change.object.Source
 local source=change.before
 for _,edit in change.edits do
  if not source:find(edit[2],1,true)then
   local first,last=source:find(edit[1],1,true)
   assert(first and not source:find(edit[1],last+1,true),"Unsupported or ambiguous Source: "..change.path..". Nothing changed; send its current Source.")
   source=source:sub(1,first-1)..edit[2]..source:sub(last+1)
  end
 end
 change.after=source
 if source~=change.before then table.insert(planned,change)end
end
if #planned==0 and existing then print("007n7 clone bar repair already installed.");return end
local backup=Instance.new("Folder");backup.Name="N7CloneBarBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="CloneLifetimeUI";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("007n7 lifespan bar repaired, with clone death/removal cleanup. Save and restart Play. Backup: "..backup:GetFullName())

end
setup();install();install()
assert(game.ReplicatedStorage.Modules.GameplayPolish.Source==[========[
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
]========])
assert(game.ReplicatedStorage.Assets.Survivors["007n7"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
            require(game.ReplicatedStorage.Modules.CloneLifetimeUI).Attach(v104.Rig);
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
return v0;]========])
assert(game.ServerStorage.Assets.Survivors["007n7"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
            require(game.ReplicatedStorage.Modules.CloneLifetimeUI).Attach(v104.Rig);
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
return v0;]========])
setup();failAt=writes+3;assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.CloneLifetimeUI)
assert(game.ReplicatedStorage.Modules.GameplayPolish.Source==[========[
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
 local deadline=workspace:GetServerTimeNow()+duration
 rig:SetAttribute("N7CloneDuration",duration)
 rig:SetAttribute("N7CloneEndsAt",deadline)
 local done=false
 local connections={}
 local function clear()
  if done then return end
  done=true
  for _,connection in connections do connection:Disconnect()end
  if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil);rig:SetAttribute("N7CloneDuration",nil)end
 end
 local hum=clone:FindFirstChildOfClass("Humanoid")
 if hum then table.insert(connections,hum.Died:Connect(clear))end
 table.insert(connections,clone.Destroying:Connect(clear))
 table.insert(connections,rig.Destroying:Connect(clear))
 task.delay(duration,clear)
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
 local cloneLabel=nil
 local alive=true
 local function cleanup()
  if not alive then return end
  alive=false
  for _,connection in connections do connection:Disconnect()end
  for _,object in owned do object:Destroy()end
  if cloneLabel then cloneLabel:Destroy();cloneLabel=nil end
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
  local deadline=character:GetAttribute("N7CloneEndsAt")
  local left=Support.Remaining(deadline,workspace:GetServerTimeNow())
  local player=game.Players.LocalPlayer
  local temporary=player.PlayerGui:FindFirstChild("TemporaryUI")
  local abilities=temporary and temporary:FindFirstChild("AbilityContainer")
  local button=abilities and abilities:FindFirstChild("Clone")
  if left>0 and button then
   if not cloneLabel or cloneLabel.Parent~=button then
    if cloneLabel then cloneLabel:Destroy()end
    cloneLabel=Instance.new("TextLabel");cloneLabel.Name="CloneDurationTracker";cloneLabel.BackgroundColor3=Color3.new(0,0,0);cloneLabel.BackgroundTransparency=.25
    cloneLabel.TextColor3=Color3.new(1,1,1);cloneLabel.Font=Enum.Font.GothamBold;cloneLabel.TextSize=13
    cloneLabel.ZIndex=20
    local bar=Instance.new("Frame");bar.Name="LifespanBar";bar.BorderSizePixel=0;bar.BackgroundColor3=Color3.fromRGB(35,35,35);bar.Size=UDim2.new(1,0,0,4);bar.Position=UDim2.fromScale(0,1);bar.ZIndex=21;bar.Parent=cloneLabel
    local fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(125,235,255);fill.Size=UDim2.fromScale(1,1);fill.ZIndex=22;fill.Parent=bar
    cloneLabel.AnchorPoint=Vector2.new(.5,1);cloneLabel.Position=UDim2.fromScale(.5,-.05);cloneLabel.Size=UDim2.new(1,0,0,18);cloneLabel.Parent=button
   end
   cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)
   local total=character:GetAttribute("N7CloneDuration")or 10
   cloneLabel.LifespanBar.Fill.Size=UDim2.fromScale(math.clamp(left/math.max(.01,total),0,1),1)
  elseif cloneLabel then cloneLabel.Visible=false end
 end))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,ui.Destroying:Connect(cleanup))
 return cleanup
end
return Support
]========])
assert(game.ReplicatedStorage.Assets.Survivors["007n7"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
return v0;]========])
assert(game.ServerStorage.Assets.Survivors["007n7"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
return v0;]========])
setup();game.ServerStorage.Assets.Survivors["007n7"].Behavior.Source="changed";assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.CloneLifetimeUI)
print("PASS installer: three actual Source targets, idempotence, mismatch rejection, write rollback")
