assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Survivors/Noob/Config]========],edits={{[========[
BloxyColaSpeedTime = 10]========],[========[
BloxyColaSpeedTime = 7]========]},{[========[
SlateskinPotionCooldown = 55]========],[========[
SlateskinPotionCooldown = 44]========]},{[========[
SlateskinSpeedDuration = 2]========],[========[
SlateskinSpeedDuration = 2.5]========]},{[========[
GhostburgerCooldown = 45]========],[========[
GhostburgerCooldown = 40]========]},{[========[
GhostburgerUndetectableTime = 10]========],[========[
GhostburgerUndetectableTime = 7]========]},{[========[
GhostburgerInvisibilityTime = 10]========],[========[
GhostburgerInvisibilityTime = 7]========]},{[========[
    EatingSpeedMultiplier = 0.8,]========],[========[
    EatingSpeedMultiplier = 0.8,
    GhostburgerHealingPercent = 25,
    GhostburgerHealingMinimum = 6,
    GhostburgerHealingDuration = 7,
    SlateskinCancelSpeedDuration = 2.5,
    SlateskinShatterKnockback = 6,
    SlateskinShatterSize = 14,
    SlateskinHitSoundThreshold = 6,]========]},{[========[
    Sounds = {]========],[========[
    Sounds = {
        GhostburgerWindup = "rbxassetid://113525575193366",
        SlateskinActiveLoop = "rbxassetid://83151166587315",
        SlateskinEnd = "rbxassetid://75649380602073",
        BloxyColaWindup = {"rbxassetid://84344207851772","rbxassetid://88464995038897","rbxassetid://82878515473340"},
        GhostburgerEnd = {"rbxassetid://77760651094884","rbxassetid://122237979129223","rbxassetid://95741853261629"},
        SlateskinHit = {"rbxassetid://131853012520936","rbxassetid://80279367077659","rbxassetid://107845540138182","rbxassetid://126645405281636","rbxassetid://113742925052473"},
        SlateskinFootsteps = {"rbxassetid://86881527750058","rbxassetid://79474747445732","rbxassetid://101620947524081","rbxassetid://90316205955629"},
        SlateskinWindup = {"rbxassetid://138546408169272","rbxassetid://108460419648806","rbxassetid://99561387151942"},
        SlateskinManualCancel = {"rbxassetid://98299529792147","rbxassetid://100161749342866","rbxassetid://76509870750986"},]========]},{[========[
20% less speed & cannot sprint while eating.\n]========],[========[
Restores 25% of missing HP (minimum 6, capped at missing HP) over 7s.\n20% less speed & cannot sprint while eating.\n]========]},{[========[
20% less speed & cannot sprint while drinking.\n]========],[========[
Slateskin adds +1 hitbox priority. Cancelling shatters the stone and knocks nearby Killers back.\n20% less speed & cannot sprint while drinking.\n]========]}}},
{path=[========[
ReplicatedStorage/Assets/Survivors/Noob/Behavior]========],edits={{[========[
local v0 = {};]========],[========[
local v0 = {};
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport);]========]},{[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);]========],[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                NoobSupport.Sound(v12, "BloxyColaWindup");]========]},{[========[
if not v12.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v12) then]========]},{[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);]========],[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                NoobSupport.Sound(v21, "SlateskinWindup");]========]},{[========[
if not v21.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v21) then]========]},{[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);]========],[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                NoobSupport.Sound(v24, "GhostburgerWindup");]========]},{[========[
if not v24.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v24) then]========]},{[========[
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });]========],[========[
                    NoobSupport.CancelSlate(v21);]========]},{[========[
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========],[========[
                            local appliedSlate = v21.SlateskinEffect;
                            NoobSupport.SlateApplied(v21, appliedSlate);
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========]},{[========[
if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then]========],[========[
if appliedSlate and v21.SlateskinEffect == appliedSlate then
                                    if NoobSupport.NaturalSlate(v21, appliedSlate) then]========]},{[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);]========],[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        NoobSupport.GhostHeal(v24);
                        task.delay(v24.Config.GhostburgerInvisibilityTime, function() NoobSupport.Sound(v24, "GhostburgerEnd") end);]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/Slateskin]========],edits={{[========[
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)]========],[========[
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport)]========]},{[========[
if game["Run Service"]:IsServer() and not p1.LimbData then]========],[========[
if game["Run Service"]:IsServer() and not p1.LimbData then
        NoobSupport.PriorityOn(p1)]========]},{[========[
p1.Cancelled = true]========],[========[
p1.NoobBroken = true
                    p1.Cancelled = true]========]},{[========[
		Util:ApplyOverheal(p2.Player, 0)]========],[========[
        NoobSupport.SlateRemoved(p2)
		Util:ApplyOverheal(p2.Player, 0)]========]},{[========[
			p1.OverhealConnection =]========],[========[
            p1.NoobLastOverheal = Humanoid:GetAttribute("Overheal") or 0
			p1.OverhealConnection =]========]},{[========[
local Overheal = Humanoid:GetAttribute("Overheal")]========],[========[
local Overheal = Humanoid:GetAttribute("Overheal")
                local lost = (p1.NoobLastOverheal or 0) - (Overheal or 0)
                p1.NoobLastOverheal = Overheal or 0
                if p1.NoobActor and lost >= (p1.NoobActor.Config.SlateskinHitSoundThreshold or 6) then NoobSupport.Sound(p1.NoobActor, "SlateskinHit") end]========]}}},
{path=[========[
ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]========],edits={{[========[
local n1 = 0]========],[========[
local rank = LocalPlayer:GetAttribute("Rank")
    if type(rank) == "number" then return rank end
    local n1 = 0]========]},{[========[
clone.Title.Visible = p2.Title]========],[========[
clone.Title.Visible = p2.Title ~= nil and p2.Title ~= false]========]},{[========[
clone2.Title.Visible = v.Title]========],[========[
clone2.Title.Visible = v.Title ~= nil and v.Title ~= false]========]},{[========[
clone.LayoutOrder = tonumber(p2.LayoutOrder)]========],[========[
clone.LayoutOrder = tonumber(p2.LayoutOrder) or 0]========]},{[========[
clone.ZIndex = -clone.LayoutOrder]========],[========[
clone.ZIndex = 1]========]},{[========[
clone.Execute.Visible = p2.Executable]========],[========[
clone.Execute.Visible = p2.Executable == true]========]},{[========[
clone.Execute.MouseButton1Click:Connect]========],[========[
clone.Execute.Activated:Connect]========]},{[========[
for _, v in pairs(v21) do
			createCommandUI(v)
		end]========],[========[
for _, v in pairs(type(v21) == "table" and v21 or {}) do
            local ok, err = pcall(createCommandUI, v)
            if not ok then warn("Command panel row failed: " .. tostring(err)) end
        end]========]}}},
{path=[========[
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
function Support.RecoveryFraction(remaining)return math.clamp(remaining/3,0,1)end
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
 local label=Instance.new("TextLabel")
 label.Name="StaminaRecoveryTime";label.BackgroundTransparency=1;label.TextColor3=Color3.fromRGB(255,210,120);label.TextStrokeTransparency=.3
 label.Font=Enum.Font.GothamMedium;label.TextSize=12;label.Size=UDim2.new(1,0,0,16);label.Position=UDim2.new(0,0,1,3);label.Parent=center;table.insert(owned,label)
 local cloneLabel=nil
 local alive=true
 local elapsed=0
 local function cleanup()
  if not alive then return end
  alive=false
  for _,connection in connections do connection:Disconnect()end
  for _,object in owned do object:Destroy()end
  if cloneLabel then cloneLabel:Destroy();cloneLabel=nil end
 end
 table.insert(connections,RunService.RenderStepped:Connect(function(dt)
  if not character.Parent or not ui.Parent then cleanup();return end
  elapsed+=dt;if elapsed<.05 then return end;elapsed=0
  local remaining=math.max(0,sprinting.timeUntilStaminaRecovers or 0)
  local visible=remaining>0 and ui.Visible and sprinting.Stamina<(sprinting.StaminaCap or sprinting.MaxStamina)
  if drain then
   drain.Visible=visible
   local fill=drain:FindFirstChild("Fill")
   if fill then fill.Size=UDim2.fromScale(Support.RecoveryFraction(remaining),1)end
  end
  label.Visible=visible and center.Visible
  label.Text=string.format("Regen %.1fs",remaining)
  if central then
   central.Visible=label.Visible
   central.AnchorPoint=center.AnchorPoint
   central.Position=center.Position+UDim2.fromOffset(0,center.AbsoluteSize.Y*.6)
   central.Size=UDim2.fromOffset(math.max(30,center.AbsoluteSize.X)*Support.RecoveryFraction(remaining),3)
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
]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/Noob/Config]========],edits={{[========[
BloxyColaSpeedTime = 10]========],[========[
BloxyColaSpeedTime = 7]========]},{[========[
SlateskinPotionCooldown = 55]========],[========[
SlateskinPotionCooldown = 44]========]},{[========[
SlateskinSpeedDuration = 2]========],[========[
SlateskinSpeedDuration = 2.5]========]},{[========[
GhostburgerCooldown = 45]========],[========[
GhostburgerCooldown = 40]========]},{[========[
GhostburgerUndetectableTime = 10]========],[========[
GhostburgerUndetectableTime = 7]========]},{[========[
GhostburgerInvisibilityTime = 10]========],[========[
GhostburgerInvisibilityTime = 7]========]},{[========[
    EatingSpeedMultiplier = 0.8,]========],[========[
    EatingSpeedMultiplier = 0.8,
    GhostburgerHealingPercent = 25,
    GhostburgerHealingMinimum = 6,
    GhostburgerHealingDuration = 7,
    SlateskinCancelSpeedDuration = 2.5,
    SlateskinShatterKnockback = 6,
    SlateskinShatterSize = 14,
    SlateskinHitSoundThreshold = 6,]========]},{[========[
    Sounds = {]========],[========[
    Sounds = {
        GhostburgerWindup = "rbxassetid://113525575193366",
        SlateskinActiveLoop = "rbxassetid://83151166587315",
        SlateskinEnd = "rbxassetid://75649380602073",
        BloxyColaWindup = {"rbxassetid://84344207851772","rbxassetid://88464995038897","rbxassetid://82878515473340"},
        GhostburgerEnd = {"rbxassetid://77760651094884","rbxassetid://122237979129223","rbxassetid://95741853261629"},
        SlateskinHit = {"rbxassetid://131853012520936","rbxassetid://80279367077659","rbxassetid://107845540138182","rbxassetid://126645405281636","rbxassetid://113742925052473"},
        SlateskinFootsteps = {"rbxassetid://86881527750058","rbxassetid://79474747445732","rbxassetid://101620947524081","rbxassetid://90316205955629"},
        SlateskinWindup = {"rbxassetid://138546408169272","rbxassetid://108460419648806","rbxassetid://99561387151942"},
        SlateskinManualCancel = {"rbxassetid://98299529792147","rbxassetid://100161749342866","rbxassetid://76509870750986"},]========]},{[========[
20% less speed & cannot sprint while eating.\n]========],[========[
Restores 25% of missing HP (minimum 6, capped at missing HP) over 7s.\n20% less speed & cannot sprint while eating.\n]========]},{[========[
20% less speed & cannot sprint while drinking.\n]========],[========[
Slateskin adds +1 hitbox priority. Cancelling shatters the stone and knocks nearby Killers back.\n20% less speed & cannot sprint while drinking.\n]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/Noob/Behavior]========],edits={{[========[
local v0 = {};]========],[========[
local v0 = {};
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport);]========]},{[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);]========],[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                NoobSupport.Sound(v12, "BloxyColaWindup");]========]},{[========[
if not v12.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v12) then]========]},{[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);]========],[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                NoobSupport.Sound(v21, "SlateskinWindup");]========]},{[========[
if not v21.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v21) then]========]},{[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);]========],[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                NoobSupport.Sound(v24, "GhostburgerWindup");]========]},{[========[
if not v24.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v24) then]========]},{[========[
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });]========],[========[
                    NoobSupport.CancelSlate(v21);]========]},{[========[
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========],[========[
                            local appliedSlate = v21.SlateskinEffect;
                            NoobSupport.SlateApplied(v21, appliedSlate);
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========]},{[========[
if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then]========],[========[
if appliedSlate and v21.SlateskinEffect == appliedSlate then
                                    if NoobSupport.NaturalSlate(v21, appliedSlate) then]========]},{[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);]========],[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        NoobSupport.GhostHeal(v24);
                        task.delay(v24.Config.GhostburgerInvisibilityTime, function() NoobSupport.Sound(v24, "GhostburgerEnd") end);]========]}}}}
local helperSource=[========[
local Modules=game.ReplicatedStorage.Modules
local Util=require(Modules.Util)
local Sounds=require(Modules.Sounds)
local Statuses=require(Modules.Statuses)
local Hitboxes=require(Modules.Hitboxes)
local RunService=game:GetService("RunService")
local Support={}
function Support.Alive(actor)
 local rig=actor and actor.Rig
 local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 return rig and rig.Parent and hum and hum.Health>0
end
function Support.Sound(actor,key,options)
 if not Support.Alive(actor)then return end
 local id=actor.Config.Sounds and actor.Config.Sounds[key]
 if not id then return end
 options=options or {};options.Parent=options.Parent or actor.Rig.PrimaryPart
 local ok,result=pcall(Sounds.Play,Sounds,id,options)
 return ok and result or nil
end
function Support.HealBudget(health,maximum,percent,minimum)
 local missing=math.max(0,maximum-health)
 return math.min(missing,math.max(missing*math.max(0,percent)/100,math.max(0,minimum)))
end
function Support.GhostHeal(actor)
 if not Support.Alive(actor)then return end
 local rig=actor.Rig;local hum=rig:FindFirstChildOfClass("Humanoid");local config=actor.Config
 local budget=Support.HealBudget(hum.Health,hum.MaxHealth,config.GhostburgerHealingPercent or 25,config.GhostburgerHealingMinimum or 6)
 if budget<=0 then return end
 local duration=config.GhostburgerHealingDuration or 7
 if duration<=0 then Util:Heal(hum,budget,actor.Player);return end
 task.spawn(function()
  local elapsed=0
  while elapsed<duration do
   local dt=RunService.Heartbeat:Wait()
   if not Support.Alive(actor)or hum.Parent~=rig or hum.Health>=hum.MaxHealth then return end
   local step=math.min(dt,duration-elapsed);elapsed+=step
   Util:Heal(hum,math.min(budget*step/duration,hum.MaxHealth-hum.Health),actor.Player)
  end
 end)
end
function Support.SlateApplied(actor,effect)
 if not effect then actor:SetCooldownOf("SlateskinPotion",actor.Config.SlateskinPotionCooldown);return end
 effect.NoobActor=actor
 effect.NoobLoopSound=Support.Sound(actor,"SlateskinActiveLoop",{Looped=true})
 local rig=actor.Rig
 effect.NoobPriorFootstep=rig:GetAttribute("FootstepOverride")
 rig:SetAttribute("FootstepOverride","SlateskinFootsteps")
end
function Support.Shockwave(actor)
 if not Support.Alive(actor)or not actor.Rig.PrimaryPart then return end
 local root=actor.Rig.PrimaryPart;local origin=root.Position;local config=actor.Config
 Hitboxes:CreateHitbox(actor.Player,{Damage=0,Time=.1,HitMultiple=true,Team="Killers",PredictVelocity=false,Size=Vector3.new(1,1,1)*(config.SlateskinShatterSize or 14),Shape=Enum.PartType.Ball,Knockback=function(target)
  local delta=(target:GetPivot().Position-origin)*Vector3.new(1,0,1)
  return(delta.Magnitude>.1 and delta.Unit or root.CFrame.LookVector)*(config.SlateskinShatterKnockback or 6)
 end})
 local ring=Instance.new("Part");ring.Name="NoobSlateskinShockwave";ring.Shape=Enum.PartType.Cylinder
 ring.Size=Vector3.new(.12,.2,.2);ring.CFrame=CFrame.new(origin)*CFrame.Angles(0,0,math.pi/2)
 ring.Anchored=true;ring.CanCollide=false;ring.CanTouch=false;ring.CanQuery=false;ring.Material=Enum.Material.Neon;ring.Color=Color3.fromRGB(160,185,220);ring.Transparency=.55;ring.Parent=workspace:FindFirstChild("Map")or workspace
 local size=config.SlateskinShatterSize or 14
 game:GetService("TweenService"):Create(ring,TweenInfo.new(.35),{Size=Vector3.new(.12,size,size),Transparency=1}):Play()
 game:GetService("Debris"):AddItem(ring,.4)
 for i=1,8 do
  local angle=i*math.pi/4
  local shard=Instance.new("Part");shard.Name="NoobSlateShard";shard.Size=Vector3.new(.3,.35,.3)
  shard.Anchored=true;shard.CanCollide=false;shard.CanTouch=false;shard.CanQuery=false;shard.Material=Enum.Material.Slate;shard.Color=Color3.fromRGB(99,95,98)
  shard.CFrame=CFrame.new(origin+Vector3.new(math.cos(angle),0,math.sin(angle)));shard.Parent=ring.Parent
  game:GetService("TweenService"):Create(shard,TweenInfo.new(.35),{CFrame=shard.CFrame*CFrame.new(math.cos(angle)*2,-1,math.sin(angle)*2),Transparency=1}):Play()
  game:GetService("Debris"):AddItem(shard,.4)
 end
end
function Support.CancelSlate(actor)
 local effect=actor.SlateskinEffect
 if not effect then return end
 local active=not effect.Cancelled
 effect.NoobManualCancelled=true;actor.SlateskinEffect=nil
 Statuses:RemoveStatus(actor.Player,"Slateskin")
 actor:SetCooldownOf("SlateskinPotion",actor.Config.SlateskinPotionCooldown)
 if active and Support.Alive(actor)then
  Statuses:ApplyStatus(actor.Player,"Speed",{Level=1,Duration=actor.Config.SlateskinCancelSpeedDuration or 2.5})
  Support.Sound(actor,"SlateskinManualCancel");Support.Shockwave(actor)
 end
end
function Support.NaturalSlate(actor,effect)
 return effect and Support.Alive(actor)and not effect.NoobManualCancelled and not effect.NoobBroken and(not effect.Cancelled or effect.NoobEndedNaturally)
end
function Support.PriorityOn(effect)
 if effect.NoobPriorityActive then return end
 local rig=effect.Character
 effect.NoobPriorityBefore=rig:GetAttribute("HitboxPriority")
 effect.NoobPriorityApplied=(tonumber(effect.NoobPriorityBefore)or 1)+1
 effect.NoobPriorityActive=true;rig:SetAttribute("HitboxPriority",effect.NoobPriorityApplied)
end
function Support.PriorityOff(effect)
 if not effect.NoobPriorityActive then return end
 effect.NoobPriorityActive=nil
 local rig=effect.Character;local current=rig:GetAttribute("HitboxPriority")
 if current==effect.NoobPriorityApplied then rig:SetAttribute("HitboxPriority",effect.NoobPriorityBefore)
 elseif type(current)=="number"then rig:SetAttribute("HitboxPriority",current-1)end
end
function Support.SlateRemoved(effect)
 Support.PriorityOff(effect)
 effect.NoobEndedNaturally=not effect.NoobBroken and not effect.NoobManualCancelled and(effect.TimePast or 0)>=(effect.TimeRequired or (effect.Data and effect.Data.Duration) or 6)-.05
 if effect.NoobLoopSound then effect.NoobLoopSound:Destroy();effect.NoobLoopSound=nil end
 local actor=effect.NoobActor
 if actor then
  if actor.Rig:GetAttribute("FootstepOverride")=="SlateskinFootsteps"then actor.Rig:SetAttribute("FootstepOverride",effect.NoobPriorFootstep)end
  if not effect.NoobManualCancelled then Support.Sound(actor,"SlateskinEnd")end
 end
end
return Support
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("NoobSupport")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different NoobSupport helper exists. Nothing changed.")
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
if #planned==0 and existing then print("Noob and HUD update already installed.");return end
local backup=Instance.new("Folder");backup.Name="NoobHUDBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="NoobSupport";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Noob kit, command panel and stamina recovery visuals updated. Save and restart Play. Backup: "..backup:GetFullName())
