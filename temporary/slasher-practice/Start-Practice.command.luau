local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play and use the SERVER Command Bar.")
local ServerScriptService=game:GetService("ServerScriptService")
local previous=ServerScriptService:FindFirstChild("FBSlasherTrainingBot")
if previous then previous:Destroy()end
local controller=workspace:FindFirstChild("SlasherTrainingController")
if controller then controller:Destroy()end
local host=Instance.new("Script")
host.Name="FBSlasherTrainingBot"
host.RunContext=Enum.RunContext.Server
host.Disabled=false
host.Source=[========[
local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play and run this in the SERVER Command Bar.")
assert(script and script:IsA("Script"),"Use Spawn-Slasher-Training-Bot.command.luau; this body must execute as a real server Script.")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local Modules=ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Hitboxes=require(Modules.Hitboxes)
local Statuses=require(Modules.Statuses)
local Util=require(Modules.Util)
local Sounds=require(Modules.Sounds)
local Rage=require(Modules.SlasherSupport)
local config=require(ReplicatedStorage.Assets.Killers.Slasher.Config)
local AI=(function()
local AI={}
AI.levels={
 Easy={.65,60,3,0},
 Normal={.40,90,5,.35},
 Hard={.25,120,8,.7},
 Nightmare={.15,150,12,1},
}
function AI.estimate(old,dt,speed,max,loss,gain,delay)
 if speed>17 then return math.max(0,old-loss*dt) end
 return math.min(max,old+gain*math.max(0,dt-delay))
end
function AI.choose(s)
 if s.block then return "Wait","Block spotted" end
 if s.danger and s.rageReady then return "RagingPace","Anticipated stun" end
 if s.danger then return "Back","Dodge windup" end
 if s.behead and s.lethal then return "Behead","Lethal opportunity" end
 if s.behead and s.tired and s.low then return "Behead","Both winded" end
 if s.gash and (s.recovery or s.juke or s.stationary) then
  return "GashingWound",s.recovery and "Punish recovery" or s.juke and "Predict crossover" or "Stationary target"
 end
 if s.bait and s.slash and not s.low then return "Bait","Testing early block" end
 if s.slash then return "Slash",s.low and "Estimated exhaustion" or "Target committed" end
 if s.rageReady and s.tired and s.distance>7 and s.distance<38 then return "RagingPace","Recover stamina" end
 return "Pursue","Closing distance"
end
return AI
end)()
local prior=workspace:FindFirstChild("SlasherTrainingController")
if prior then prior:Destroy()end
local controller=Instance.new("Folder")
controller.Name="SlasherTrainingController";controller:SetAttribute("TargetPlayer","");controller:SetAttribute("RagingPace",false);controller:SetAttribute("Difficulty","Hard")
controller:SetAttribute("Paused",false)
controller:SetAttribute("Reset",false)
controller:SetAttribute("Debug",false)
for _,name in {"Slash","Behead","GashingWound","RagingPace"}do controller:SetAttribute("Use"..name,true)end
controller.Parent=workspace
local alive,rig,actor,currentHitbox=true,nil,nil,nil
local targetPlayer
local tracks,connections,abilityTimers={},{},{}
local attackGeneration=0
local function cleanup(skipRig,skipController,skipScript)
 if not alive then return end
 alive=false;attackGeneration+=1
 for _,connection in connections do connection:Disconnect()end
 if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
 if rig then
  if Actors.CurrentActors[rig]==actor then Actors.CurrentActors[rig]=nil end
  Rage.Destroy({Rig=rig})
  Statuses:RemoveStatuses(rig)
  if not skipRig then rig:Destroy()end
 end
 if not skipController and controller.Parent then controller:Destroy()end
 if not skipScript and script.Parent then script:Destroy()end
end
table.insert(connections,controller.Destroying:Connect(function()cleanup(false,true)end))
table.insert(connections,script.Destroying:Connect(function()cleanup(false,false,true)end))
local function registeredActor(character,player)
 local actor=player and Actors.CurrentActors[player]or Actors.CurrentActors[character]
 if actor and actor.Rig==character then return actor end
 for _,candidate in pairs(Actors.CurrentActors)do if candidate.Rig==character then return candidate end end
end
local waitingForActor=false
local function targetRig()
 local name=controller:GetAttribute("TargetPlayer")
 targetPlayer=name and name~=""and Players:FindFirstChild(name)or targetPlayer and targetPlayer.Parent==Players and targetPlayer or Players:GetPlayers()[1]
 local character=targetPlayer and targetPlayer.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not humanoid or humanoid.Health<=0 or not character.PrimaryPart then return nil end
 local targetActor=registeredActor(character,targetPlayer)
 if character:HasTag("Ghost") or character.Parent~=workspace.Players:FindFirstChild("Survivors") then return nil end
 if not targetActor then
  controller:SetAttribute("RegisteredTarget",false)
  if not waitingForActor then warn("[Slasher Test Bot] Waiting for the target's real server actor. Spawn as a survivor; attacks are paused until registration is ready.");waitingForActor=true end
  return nil
 end
 if tostring(targetActor.ActorName or character:GetAttribute("ActorDisplayName")or character.Name):lower():find("guest",1,true)and(type(targetActor.Behavior)~="table"or type(targetActor.Behavior.OnHit)~="function")then
  controller:SetAttribute("RegisteredTarget",false)
  if not waitingForActor then warn("[Slasher Test Bot] Guest's server actor has no OnHit callback; attacks paused.");waitingForActor=true end
  return nil
 end
 if waitingForActor then print("[Slasher Test Bot] Server actor found; target ready.")end
 waitingForActor=false;controller:SetAttribute("RegisteredTarget",true)
 return character
end
local function endRage()
 if not alive or not actor or not actor.State.isEnraged then return end
 actor.State.isEnraged=false;controller:SetAttribute("RagingPace",false);Rage.EndRage(actor)
end
local function setup(target)
 local assets=ServerStorage:FindFirstChild("Assets")
 local rigs=assets and assets:FindFirstChild("Rigs")
 local killers=rigs and rigs:FindFirstChild("Killers")
 local slasher=killers and killers:FindFirstChild("Slasher")
 local template=slasher and slasher:FindFirstChild("Default")
 assert(template and template:IsA("Model"),"Missing ServerStorage.Assets.Rigs.Killers.Slasher.Default")
 rig=template:Clone();rig.Name="Slasher_Practice";rig:SetAttribute("GuestBlockTestBot",true);rig:SetAttribute("Team","Killers");rig:SetAttribute("HitboxPriority",1);rig:RemoveTag("Replicating")
 local humanoid=assert(rig:FindFirstChildOfClass("Humanoid"),"Slasher rig has no Humanoid")
 local root=assert(rig:FindFirstChild("HumanoidRootPart")or rig.PrimaryPart,"Slasher rig has no root");rig.PrimaryPart=root
 humanoid.MaxHealth=config.Health;humanoid.Health=config.Health;humanoid.WalkSpeed=0;humanoid.AutoRotate=false;humanoid.DisplayName="Slasher • Practice"
 for _,part in rig:GetDescendants()do
  if part:IsA("BasePart")then part.Anchored=false end
  if part:IsA("Script")or part:IsA("LocalScript")then part:Destroy()end
 end
 root.Anchored=false
 humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
 humanoid.JumpPower=0;humanoid.JumpHeight=0
 for _,name in {"SpeedMultipliers","ResistanceMultipliers"}do
  if not rig:FindFirstChild(name)then local folder=Instance.new("Folder");folder.Name=name;folder.Parent=rig end
 end
 local players=workspace:FindFirstChild("Players")or Instance.new("Folder");players.Name="Players";players.Parent=workspace
 local folder=players:FindFirstChild("Killers")or Instance.new("Folder");folder.Name="Killers";folder.Parent=players
 local rays=RaycastParams.new()
 rays.FilterType=Enum.RaycastFilterType.Exclude
 rays.FilterDescendantsInstances={players,rig}
 rays.RespectCanCollide=true
 local function clear(a,b)
  return not workspace:Raycast(a,b-a,rays)
 end
 local function ground(pos)
  local hit=workspace:Raycast(pos+Vector3.yAxis*2,-Vector3.yAxis*10,rays)
  if hit and hit.Normal.Y>.65 then return hit.Position+Vector3.yAxis*3 end
 end
 local function spawnAt()
  local start=target.PrimaryPart.CFrame
  for _,radius in {22,14,8,5} do
   for i=0,7 do
    local pos=ground(start.Position+(start*CFrame.Angles(0,i*math.pi/4,0)).LookVector*radius)
    if pos and clear(start.Position,pos) and clear(pos-Vector3.yAxis*2,pos+Vector3.yAxis*2) then
     rig:PivotTo(CFrame.lookAt(pos,Vector3.new(start.X,pos.Y,start.Z)))
     root.AssemblyLinearVelocity=Vector3.zero
     return
    end
   end
  end
  error("No clear spawn. Move to open ground and relaunch.")
 end
 spawnAt()
 rig.Parent=folder
 root:SetNetworkOwner(nil)
 actor={Rig=rig,Player=rig,Config=config,ActorName="Slasher",ActorType="Killer",ActorSkin="Default",Behavior={},Cache={},State={},Instances={},Meta={},Animations=tracks,AbilityDisablers={}}
 function actor:GetPivot()return rig:GetPivot()end
 function actor:DisableAbilities(source,active,duration)
  local token={};abilityTimers[source]=token;self.AbilityDisablers[source]=active and true or nil
  if active then
   attackGeneration+=1
   if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
   for _,track in tracks do track:Stop(.05)end
  end
  if duration then task.delay(duration,function()if alive and abilityTimers[source]==token then self:DisableAbilities(source,not active)end end)end
 end
 Actors.CurrentActors[rig]=actor
 table.insert(connections,rig.Destroying:Connect(function()cleanup(true,false)end));table.insert(connections,humanoid.Died:Connect(function()cleanup()end))
 local animator=humanoid:FindFirstChildOfClass("Animator")or Instance.new("Animator",humanoid)
 for _,name in {"Idle","Walk","Run","EnragedIdle","EnragedWalk","EnragedStart","Slash","EnragedSlash","Behead","EnragedBehead","GashingWoundStart","Combo","Stun"}do
  local id=name=="Combo" and config.Animations.GashingWound.KillerRig or name=="Stun" and config.Animations.Stunned.Start or config.Animations[name]
  if type(id)=="string"and id~=""then
   local animation=Instance.new("Animation");animation.AnimationId=id
   local ok,track=pcall(function()return animator:LoadAnimation(animation)end);animation:Destroy()
   if ok then track.Looped=(name:find("Idle") or name:find("Walk") or name=="Run") and true or false;track.Priority=track.Looped and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action;tracks[name]=track end
  end
 end
 if tracks.Idle then tracks.Idle:Play(.15)end
 local th=target:FindFirstChildOfClass("Humanoid")
 local opponent=registeredActor(target,targetPlayer)
 local tc=opponent.Config or {}
 local max=tc.MaxStamina or 100
 local function valid()
  return alive and rig.Parent and humanoid.Health>0 and targetPlayer.Character==target and target.Parent==players:FindFirstChild("Survivors") and th.Health>0 and target.PrimaryPart and not target:HasTag("Ghost")
 end
 local function state(k,v)
  if controller:GetAttribute(k)~=v then controller:SetAttribute(k,v) end
 end
 local function play(name)
  if tracks[name] then tracks[name]:Play(.06) end
 end
 local function sound(name)
  if config.Sounds[name] then Sounds:Play(config.Sounds[name],{Parent=root}) end
 end
 local function status(name)return Statuses:PlayerHasStatus(rig,name)end
 local function stunned()return rig:GetAttribute("Stunned") or status("Stunned")end
 local function blocked()
  return stunned() or actor.AbilitiesDisabled or next(actor.AbilityDisablers) or status("Helpless")
 end
 local function flat(v)return Vector3.new(v.X,0,v.Z)end
 local function face(p)
  local d=flat(p-root.Position)
  if d.Magnitude>.05 then root.CFrame=CFrame.lookAt(root.Position,root.Position+d)end
 end
 local nav=game:GetService("PathfindingService")
 local route,index,computing,nextPlan,pathToken=nil,1,false,0,0
 local function forgetPath()
  pathToken+=1;route=nil;nextPlan=0
 end
 local checkAt,previousSpot,detourUntil=0,root.Position,0
 local function steer(goal,now)
  local here=root.Position
  local delta=flat(goal-here)
  if delta.Magnitude<1 then return Vector3.zero end
  local side=delta.Unit:Cross(Vector3.yAxis)*1.3
  local direct=math.abs(here.Y-goal.Y)<4
  for _,offset in {side,-side,-Vector3.yAxis*1.7} do
   if not clear(here+offset,goal+offset) then direct=false;break end
  end
  if direct then
   for i=3,math.min(15,delta.Magnitude),3 do
    if not ground(here+delta.Unit*i) then direct=false;break end
   end
  end
  if now>=checkAt then
   if checkAt>0 and (here-previousSpot).Magnitude<.6 and delta.Magnitude>5 and humanoid.WalkSpeed>1 then detourUntil=now+1.4 end
   previousSpot=here;checkAt=now+.6
  end
  if direct and now>=detourUntil then
   route=nil;return delta.Unit
  end
  if not computing and now>=nextPlan then
   computing=true;nextPlan=now+.6
   local token=pathToken
   task.spawn(function()
    local path=nav:CreatePath({AgentCanJump=false,AgentCanClimb=false,AgentRadius=2,AgentHeight=5,WaypointSpacing=4})
    local ok=pcall(path.ComputeAsync,path,here,goal)
    if token==pathToken and alive then
     route=ok and path.Status==Enum.PathStatus.Success and path:GetWaypoints() or nil
     index=1
    end
    path:Destroy();computing=false
   end)
  end
  while route and route[index] do
   local d=flat(route[index].Position-here)
   if d.Magnitude>2 then return d.Unit end
   index+=1
  end
  return Vector3.zero
 end
 local start=os.clock()
 local rageStartUntil=0
 local stamina,estimate=config.MaxStamina,max
 local regenAt,rageEnd,lock,wind,slow,launch=0,0,start+2,0,0,0
 local cooldown={}
 local swings,hits,blocks,stuns,damage=0,0,0,0,0
 local function report()
  print(("[Practice] %.1fs | %d landed / %d attempts | %d blocked contacts | %d stuns | %.1f HP lost"):format(os.clock()-start,hits,swings,blocks,stuns,damage))
 end
 table.insert(connections,th.HealthChanged:Connect((function()
  local hp=th.Health
  return function(new)
   damage+=math.max(0,hp-new);hp=new
  end
 end)()))
 local function ready(name,t)
  return controller:GetAttribute("Use"..name) and t>=(cooldown[name] or 0)
 end
 local parryUntil=0
 local function attack(name,t,aim)
  local rage=actor.State.isEnraged
  local prefix=rage and "Enraged" or ""
  if name=="RagingPace" then
   cooldown[name]=t+config.RagingPaceCooldown
   lock=t+1;wind=lock;rageStartUntil=lock
   play("EnragedStart");sound("EnragedStart")
   local gen=attackGeneration
   task.delay(config.EnragedStartup,function()
    if valid() and gen==attackGeneration and not blocked() and not controller:GetAttribute("Paused") then
     actor.State.isEnraged=true;Rage.StartRage(actor);state("RagingPace",true)
     rageEnd=os.clock()+config.EnragedTime
    end
   end)
   return
  end
  face(aim)
  local slash,gash=name=="Slash",name=="GashingWound"
  local gen=attackGeneration
  local base=config[prefix..name.."Damage"]
  cooldown[name]=t+config[prefix..name.."Cooldown"]
  local frames=gash and config.GashingWoundHitData() or {[config[name.."Windup"]]={Time=config[name.."Linger"],DamageDivisor=1}}
  local first,last=math.huge,0
  for at,data in frames do first=math.min(first,at);last=math.max(last,at+data.Time)end
  wind=t+first;lock=t+(gash and 1.6 or slash and .85 or 1.25)
  launch=not slash and not gash and wind or 0
  swings+=1
  state("LastAttack",name)
  play(gash and "GashingWoundStart" or prefix..name)
  sound(gash and "GashingWoundSwing" or "Swing")
  local landed,contact=false,false
  local function active()
   return valid() and attackGeneration==gen and not stunned() and not controller:GetAttribute("Paused")
  end
  if rage and slash then
   task.delay(.075,function()
    if active() then
     local push=Util:ApplyVelocity(root,config.EnragedSlashLungeForce)
     if push then
      game:GetService("Debris"):AddItem(push,.6)
      game:GetService("TweenService"):Create(push,TweenInfo.new(.45),{LineVelocity=push.LineVelocity/100}):Play()
     end
    end
   end)
  end
  for at,data in frames do
   task.delay(at,function()
    if not active() or (at>first and not landed) then return end
    currentHitbox=Hitboxes:CreateHitbox(rig,{
     Size=slash and Vector3.new(4.5,6,7.5) or gash and Vector3.new(8,4,8) or Vector3.new(8,2,7),
     CFrameOffset=CFrame.new(0,0,slash and -1.75 or gash and -2.25 or -2),
     Target=target,AbilityType=slash and "MainAbility" or gash and "AltAbility2" or "AltAbility1",
     ExecuteOnKill=false,HitMultiple=false,Knockback=gash and 0 or 2,Time=data.Time,
     IsProjectile=false,Blockable=slash,
     HitFilter=function(v)return v==target and active()end,
     Damage=function()return math.min(base/data.DamageDivisor,math.max(0,th.Health-1))end,
     Connections={
      HitAbsolute=function()contact=true end,
      Hit=function(v)
       if not active() then return end
       if not landed then
        landed=true;hits+=1
        if gash then
         lock=t+last+.2;wind=lock;play("Combo")
        else
         Util:CreateSpeedMultiplier(v,1.5,"HitSpeedBonus",slash and 1.25 or .9)
         if not slash then Statuses:ApplyStatus(v,"Helpless",{Level=1,Duration=config.BeheadStatusTime}) end
        end
       end
       sound("Hit")
       if rage then endRage()end
      end,
     }
    })
   end)
  end
  task.delay(first+frames[first].Time+.05,function()
   if not active() then return end
   if slash and contact and not landed then blocks+=1;parryUntil=os.clock()+.8 end
   if rage then endRage()end
   if not slash and not gash and not rage and not Rage.SkipBeheadSlow(actor) then slow=os.clock()+2 end
  end)
  if gash then task.delay(last+.2,function()if active() and landed then Rage.GashingRecovered(actor,true)end end)end
 end
 local history,seen,last={},nil,nil

 local sprinting,wasStunned,paused=false,false,false
 local blockHabit,turnHabit,turnSide=0,0,0
 local baitUntil,nextBait,avoid,recover,juke,still,rest=0,0,0,0,0,0,0
 local function observe(now,diff)
  local pos=target.PrimaryPart.Position
  local delta=pos-root.Position
  local visible=delta.Magnitude<=diff[2] and (delta.Magnitude<8 or root.CFrame.LookVector:Dot(delta.Unit)>-.25)
   and clear(root.Position,pos) and not Statuses:PlayerHasStatus(target,"Invisibility")
  local sample={time=now,visible=visible}
  if visible then
   sample.pos=pos;sample.hp=th.Health
   sample.block=opponent.Blocking==true
   sample.swing=false
   local anims=opponent.Animations or {}
   for _,key in {"Slash","Stab","Punch","Parry","Hatchet"}do
    local track=anims[key]
    if typeof(track)=="Instance" and track:IsA("AnimationTrack") and track.IsPlaying then sample.swing=true end
   end
  end
  table.insert(history,sample)
  while history[1] and history[1].time<=now-diff[1] do
   local v=table.remove(history,1)
   seen=v.visible
   if seen then
    local dt=last and v.time-last.time or 1
    local continuous=dt<.23
    local vel=continuous and flat(v.pos-last.pos)/dt or Vector3.zero
    if vel.Magnitude>36 then vel=vel.Unit*36 end
    v.vel=continuous and last.vel:Lerp(vel,.46) or vel
    if not continuous then
     still=now;estimate=math.min(max,estimate+dt*(tc.StaminaGain or 20))
    else
     estimate=AI.estimate(estimate,dt,v.vel.Magnitude,max,tc.StaminaLoss or 10,tc.StaminaGain or 20,math.max(0,rest-now+dt))
     if v.vel.Magnitude>17 then rest=now+(estimate<1 and 2 or .55)end
     if v.vel.Magnitude>3 then still=now end
     if v.block and not last.block then blockHabit+=1 end
     if v.swing and not last.swing then avoid=now+.36 end
     if (last.swing and not v.swing) or (last.block and not v.block) then recover=now+.45 end
     local rel=flat(v.pos-root.Position)
     if rel.Magnitude<9 and rel.Magnitude>0 and v.vel:Dot(rel.Unit)<-9 and now>juke then
      juke=now+.38
      local side=v.vel:Dot(root.CFrame.RightVector)
      if math.abs(side)>4 then turnSide=math.sign(side);turnHabit=turnHabit*.7+turnSide end
     end
    end
    last=v
   end
  end
 end
 local roam,untilRoam=nil,0
 local function think(now,dt)
  local diff=AI.levels[controller:GetAttribute("Difficulty")] or AI.levels.Hard
  observe(now,diff)
  blockHabit*=math.exp(-dt/32);turnHabit*=math.exp(-dt/28)
  if actor.State.isEnraged and now>=rageEnd then endRage()end
  if stunned() then
   if not wasStunned then
    stuns+=1;play("Stun");endRage();wind=0;lock=0;launch=0
   end
   wasStunned=true
   return Vector3.zero,false,"Stunned"
  end
  wasStunned=false
  if now<start+2 then return Vector3.zero,false,"Get ready" end
  if not last or now-last.time>diff[3] then
   if now>=untilRoam then
    untilRoam=now+3
    roam=ground(root.Position+CFrame.Angles(0,math.random()*6.28,0).LookVector*20)
   end
   return roam and steer(roam,now) or Vector3.zero,false,"Searching"
  end
  if not seen then
   local move=steer(last.pos,now)
   if move.Magnitude==0 then root.CFrame*=CFrame.Angles(0,dt*1.9,0)end
   return move,false,"Last known position"
  end
  local dist=(last.pos-root.Position).Magnitude
  local projected=last.pos+last.vel*math.min(.55,diff[1]+dist/70)*diff[4]
  local aim=last.pos+last.vel*(diff[1]+.15)*diff[4]
  if now<juke and math.abs(turnHabit)>1.4 then aim+=root.CFrame.RightVector*math.sign(turnHabit)*1.3*diff[4]end
  local predicted=flat(aim-root.Position).Magnitude
  local close=predicted<5.6 and dist<8 and math.abs(last.pos.Y-root.Position.Y)<3
  local rage=actor.State.isEnraged
  local low=estimate<24
  local move=steer(clear(last.pos,projected) and projected or last.pos,now)
  local run=dist>3 and stamina>(sprinting and 3 or 22) and (dist<32 or stamina>55)
  if now<wind then
   if dist<3 or wind-now>.5 then return Vector3.zero,false,"Committed"end
   return root.CFrame.LookVector,run,"Committed"
  end
  if now<parryUntil and dist<7 and diff[4]>.3 then
   return -move,true,"Dodge windup"
  end
  if now<baitUntil then return Vector3.zero,false,"Baiting block"end
  if now>=lock and not blocked() then
   local decision,reason=AI.choose({
    distance=dist,block=last.block and dist<8,low=low,tired=stamina<23,
    lethal=last.hp<=(rage and config.EnragedBeheadDamage or config.BeheadDamage),
    rageReady=not rage and ready("RagingPace",now),
    danger=now<avoid and dist<9 and not rage,
    recovery=now<recover,juke=now<juke,stationary=now-still>.8,
    bait=diff[4]>0 and blockHabit>1.1-diff[4] and now>nextBait,
    slash=ready("Slash",now) and (close or rage and predicted<9 and dist<10),
    behead=ready("Behead",now) and close,
    gash=ready("GashingWound",now) and dist<7 and predicted<6.6
   })
   state("Reason",reason)
   if decision=="Wait" then return Vector3.zero,false,reason end
   if decision=="Back" then return -move,true,reason end
   if decision=="Bait" then
    baitUntil=now+.47;nextBait=now+5
    return Vector3.zero,false,reason
   end
   if decision~="Pursue" then
    attack(decision,now,aim)
    return dist>3 and root.CFrame.LookVector or Vector3.zero,run,decision
   end
  end
  if dist<3 then face(last.pos);return Vector3.zero,false,"Pressure"end
  return move,run,"Chasing"
 end
 local prev=os.clock()
 local finished=false
 local function stop()
  attackGeneration+=1
  if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
  endRage();forgetPath()
  humanoid:Move(Vector3.zero);humanoid.WalkSpeed=0
  for _,track in tracks do track:Stop(.1)end
 end
 print("[Practice] Chase begins in 2s. Change Workspace.SlasherTrainingController attributes on the server.")
 while valid() do
  local now=os.clock()
  local dt=math.clamp(now-prev,.001,.2);prev=now
  if controller:GetAttribute("Reset") and not stunned() then
   stop();state("Reset",false);state("Paused",false)
   spawnAt();th.Health=th.MaxHealth;humanoid.Health=humanoid.MaxHealth
   cooldown={};stamina=config.MaxStamina;estimate=max;history={};last=nil
   checkAt=0;detourUntil=0;regenAt=0;rest=0;parryUntil=0;avoid=0;recover=0;juke=0;baitUntil=0;nextBait=0
   actor.State.GashingBeheadUntil=nil
   Rage.Destroy(actor)
   start=now;lock=now+2;wind=0;slow=0;launch=0;finished=false
   swings,hits,blocks,stuns,damage=0,0,0,0,0
  end
  if th.Health<=1 and not finished then finished=true;report() end
  if finished or controller:GetAttribute("Paused") then
   if not paused then stop();paused=true end
   state("State",finished and "Finished - set Reset" or "Paused")
  else
   if paused then last=nil;history={};paused=false;wind=0;launch=0 end
   local move,run,mode=think(now,dt)
   local rage=actor.State.isEnraged
   sprinting=run and not rage and move.Magnitude>0 and stamina>0
   if sprinting then
    stamina=math.max(0,stamina-config.StaminaLoss*dt)
    regenAt=now+(stamina<=0 and 2 or .55)
   elseif now>=regenAt then stamina=math.min(config.MaxStamina,stamina+dt*config.StaminaGain)end
   if rage then stamina=math.min(stamina,config.EnragedStaminaCap)end
   local speed=rage and config.EnragedSpeed or sprinting and config.SprintSpeed or config.Speed
   if now<launch then speed*=rage and config.EnragedBeheadLunge or config.BeheadLunge end
   if now<slow then speed*=.9 end
   for _,v in rig.SpeedMultipliers:GetChildren()do if v:IsA("NumberValue")then speed*=v.Value end end
   local debuff=status("Slowness")
   if debuff then speed*=math.max(0,1-.1*(debuff.Level or 1))end
   if now<wind and (wind-now>.5 or mode=="RagingPace" or now<rageStartUntil) then move=Vector3.zero end
   if move.Magnitude>0 and not ground(root.Position+move*2) then move=Vector3.zero end
   if move.Magnitude>0 and now>=wind and mode~="Dodge windup" then face(root.Position+move)end
   humanoid.WalkSpeed=stunned() and 0 or speed
   humanoid:Move(move,false)
   local locomotion=(rage and "Enraged" or "")..(move.Magnitude==0 and "Idle" or sprinting and "Run" or "Walk")
   for key,tr in tracks do
    if tr.Looped then
     if key==locomotion and not stunned() then
      if not tr.IsPlaying then tr:Play(.12)end
     elseif tr.IsPlaying then tr:Stop(.12)end
    end
   end
   state("State",mode)
   state("Stamina",math.round(stamina))
   state("EstimatedTargetStamina",math.round(estimate))
   state("Elapsed",math.floor(now-start))
   state("Landed",hits);state("Attempts",swings)
   if controller:GetAttribute("Debug") and actor.lastMode~=mode then print("[Practice]",mode,controller:GetAttribute("Reason"),math.round(stamina),math.round(estimate))end
   actor.lastMode=mode
  end
  task.wait(.05)
 end
 if not finished then report()end
 cleanup()

end
task.spawn(function()
 local ok,err=xpcall(function()
  local target
  repeat target=targetRig();if not target and alive then task.wait(.25)end until target or not alive
  if alive then setup(target)end
 end,debug.traceback)
 if not ok then warn("[Practice] "..tostring(err));cleanup()end
end)
print("[Practice] Server Script started; waiting for a living, registered player character.")
]========]
host.Parent=ServerScriptService
