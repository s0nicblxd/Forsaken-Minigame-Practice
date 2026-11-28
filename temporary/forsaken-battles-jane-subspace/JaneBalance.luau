local Modules=game.ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Util=require(Modules.Util)
local Network=require(Modules.Network)
local Balance={}
local function alive(rig)
 local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 return rig and rig.Parent and hum and hum.Health>0
end
function Balance.Count(actor)
 local seen={}
 local count=0
 if actor.Rig and alive(actor.Rig)then seen[actor.Rig]=true;count=1 end
 for _,other in Actors.CurrentActors do
  if other.ActorName==actor.ActorName and alive(other.Rig)and not seen[other.Rig]then seen[other.Rig]=true;count+=1 end
 end
 return math.max(1,count)
end
function Balance.Gain(amount,count,penalty)
 return math.max(0,tonumber(amount)or 0)*math.max(0,1-math.max(0,count-1)*(penalty or .1))
end
function Balance.Stun(config,level,count)
 local durations=config.StunDurations or {2.25,3.25,4.25}
 local base=durations[math.clamp(level,1,3)]
 return base*math.max(0,1-math.max(0,count-1)*(config.StunStackPenalty or .3))
end
function Balance.Cooldown(target,duration)
 if not target or not target.Parent then return end
 duration=tonumber(duration)or 12
 Util:GiveStackableAttribute(target,"Dissonant","JaneCrystal",duration)
 Network:FireAllClientConnection("JaneDoeResonanceCooldown","REMOTE_EVENT",duration)
end
function Balance.OnKillerStunned(target)
 if not target or not target.Parent or target.Parent.Name~="Killers"then return end
 for _,actor in Actors.CurrentActors do
  if actor.ActorName=="JaneDoe"and alive(actor.Rig)then
   local duration=actor.Config and actor.Config.Crystal and actor.Config.Crystal.DissonanceDuration or 12
   Balance.Cooldown(target,duration)
   return
  end
 end
end
return Balance
