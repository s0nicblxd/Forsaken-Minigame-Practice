local Statuses=require(game.ReplicatedStorage.Modules.Statuses)
local Balance={}
function Balance.EntangleDuration(config,distance)
 local fraction=math.clamp(distance/(config.EntanglementMaxStunDistance or 75),0,1)
 return(config.EntanglementMinStunDuration or .5)+((config.EntanglementMaxStunDuration or .75)-(config.EntanglementMinStunDuration or .5))*fraction
end
function Balance.TravelDistance(origin,projectile,victim)
 local frame=projectile and(projectile.PreviousCFrame or projectile.InitialCFrame)
 local position=typeof(frame)=="CFrame"and frame.Position or victim and victim.PrimaryPart and victim.PrimaryPart.Position
 return position and(position-origin).Magnitude or 0
end
function Balance.IsCombatTarget(victim,owner)
 if not victim or victim==owner or not victim:IsA("Model")then return false end
 local hum=victim:FindFirstChildOfClass("Humanoid")
 local players=workspace:FindFirstChild("Players")
 local survivors=players and players:FindFirstChild("Survivors")
 local killers=players and players:FindFirstChild("Killers")
 return((survivors and victim:IsDescendantOf(survivors))or(killers and victim:IsDescendantOf(killers)))and hum and hum.Health>0 and victim.PrimaryPart~=nil
end
function Balance.PullDirection(delta)
 return delta.Magnitude>.001 and delta.Unit or Vector3.new(0,0,0)
end
function Balance.MarkEntangled(victim,duration)
 local serial=(victim:GetAttribute("OneXEntangleSerial")or 0)+1
 victim:SetAttribute("OneXEntangleSerial",serial);victim:SetAttribute("Entangled",true)
 task.delay(duration,function()
  if victim.Parent and victim:GetAttribute("OneXEntangleSerial")==serial then victim:SetAttribute("Entangled",nil)end
 end)
end
function Balance.ProjectileHit(actor)
 for _,effect in actor.Config.MassInfectionHitEffects or {}do Statuses:ApplyStatus(actor.Rig,effect[1],table.clone(effect[2]))end
end
function Balance.PrepareMinion(model,health)
 local hum=model:FindFirstChildOfClass("Humanoid")
 if not hum then return end
 hum.MaxHealth=health or 25;hum.Health=hum.MaxHealth
 model:SetAttribute("Invincible",nil)
 local dead=false
 local connections={}
 local function disconnect()for _,connection in connections do connection:Disconnect()end end
 local function died()
  if dead then return end
  dead=true;disconnect()
  hum.EvaluateStateMachine=true
  hum:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
  if model.PrimaryPart then model.PrimaryPart.Anchored=false end
  local animator=hum:FindFirstChildOfClass("Animator")
  if animator then for _,track in animator:GetPlayingAnimationTracks()do track:Stop(.05)end end
  hum:ChangeState(Enum.HumanoidStateType.Dead)
  game:GetService("Debris"):AddItem(model,3)
 end
 table.insert(connections,hum.Died:Connect(died))
 table.insert(connections,hum.HealthChanged:Connect(function(value)if value<=0 then died()end end))
 table.insert(connections,model.Destroying:Connect(disconnect))
 return died
end
return Balance
