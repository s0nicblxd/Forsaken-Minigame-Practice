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
