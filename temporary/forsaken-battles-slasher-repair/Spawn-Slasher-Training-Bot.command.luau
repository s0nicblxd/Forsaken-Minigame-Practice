local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play and run this in the SERVER Command Bar.")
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
local prior=workspace:FindFirstChild("SlasherTrainingController")
if prior then prior:Destroy()end
local controller=Instance.new("Folder")
controller.Name="SlasherTrainingController";controller:SetAttribute("TargetPlayer","");controller:SetAttribute("RagingPace",false);controller.Parent=workspace
local alive,rig,actor,currentHitbox=true,nil,nil,nil
local targetPlayer
local tracks,connections,abilityTimers={},{},{}
local attackGeneration=0
local random=Random.new()
local function cleanup(skipRig,skipController)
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
end
table.insert(connections,controller.Destroying:Connect(function()cleanup(false,true)end))
local function targetRig()
 local name=controller:GetAttribute("TargetPlayer")
 targetPlayer=name and name~=""and Players:FindFirstChild(name)or targetPlayer and targetPlayer.Parent==Players and targetPlayer or Players:GetPlayers()[1]
 local character=targetPlayer and targetPlayer.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 return humanoid and humanoid.Health>0 and character.PrimaryPart and character or nil
end
local function blocked()
 if actor.AbilitiesDisabled or rig:GetAttribute("AbilitiesDisabled")then return true end
 for _,disabled in actor.AbilityDisablers do if disabled then return true end end
 return false
end
local function hasStatus(name)return Statuses:PlayerHasStatus(rig,name)~=nil end
local function stunned()return rig:GetAttribute("Stunned")or hasStatus("Stunned")end
local function endRage()
 if not actor or not actor.State.isEnraged then return end
 actor.State.isEnraged=false;Rage.EndRage(actor)
 if controller:GetAttribute("RagingPace")then controller:SetAttribute("RagingPace",false)end
end
local function setup(target)
 local assets=ServerStorage:FindFirstChild("Assets")
 local rigs=assets and assets:FindFirstChild("Rigs")
 local killers=rigs and rigs:FindFirstChild("Killers")
 local slasher=killers and killers:FindFirstChild("Slasher")
 local template=slasher and slasher:FindFirstChild("Default")
 assert(template and template:IsA("Model"),"Missing ServerStorage.Assets.Rigs.Killers.Slasher.Default")
 rig=template:Clone();rig.Name="Slasher_BlockTest";rig:SetAttribute("GuestBlockTestBot",true);rig:SetAttribute("Team","Killers");rig:SetAttribute("HitboxPriority",1);rig:RemoveTag("Replicating")
 local humanoid=assert(rig:FindFirstChildOfClass("Humanoid"),"Slasher rig has no Humanoid")
 local root=assert(rig:FindFirstChild("HumanoidRootPart")or rig.PrimaryPart,"Slasher rig has no root");rig.PrimaryPart=root
 humanoid.MaxHealth=1000;humanoid.Health=1000;humanoid.WalkSpeed=config.Speed or 9;humanoid.DisplayName="Slasher — Block Test"
 for _,part in rig:GetDescendants()do
  if part:IsA("BasePart")then part.Anchored=false end
  if part:IsA("Script")or part:IsA("LocalScript")then part:Destroy()end
 end
 for _,name in {"SpeedMultipliers","ResistanceMultipliers"}do
  if not rig:FindFirstChild(name)then local folder=Instance.new("Folder");folder.Name=name;folder.Parent=rig end
 end
 local players=workspace:FindFirstChild("Players")or Instance.new("Folder");players.Name="Players";players.Parent=workspace
 local folder=players:FindFirstChild("Killers")or Instance.new("Folder");folder.Name="Killers";folder.Parent=players
 rig.Parent=folder;rig:PivotTo(target.PrimaryPart.CFrame*CFrame.new(0,0,-9));pcall(function()root:SetNetworkOwner(nil)end)
 actor={Rig=rig,Player=rig,Config=config,ActorName="Slasher",ActorType="Killer",ActorSkin="Default",Behavior={},Cache={},State={},Instances={},Meta={},Animations=tracks,AbilityDisablers={}}
 function actor:GetPivot()return rig:GetPivot()end
 function actor:DisableAbilities(source,active,duration)
  local token={};abilityTimers[source]=token;self.AbilityDisablers[source]=active and true or nil
  if active then
   attackGeneration+=1
   if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
   for _,name in {"Slash","EnragedSlash","Behead"}do if tracks[name]then tracks[name]:Stop(.05)end end
   if source=="Stunned"and rig.Parent then humanoid.WalkSpeed=0;humanoid:MoveTo(root.Position);humanoid.AutoRotate=true end
  end
  if duration then task.delay(duration,function()if alive and abilityTimers[source]==token then self:DisableAbilities(source,not active)end end)end
 end
 Actors.CurrentActors[rig]=actor
 table.insert(connections,rig.Destroying:Connect(function()cleanup(true,false)end));table.insert(connections,humanoid.Died:Connect(function()cleanup()end))
 table.insert(connections,controller:GetAttributeChangedSignal("RagingPace"):Connect(function()
  if not alive then return end
  if controller:GetAttribute("RagingPace")then
   if actor.State.isEnraged then return end
   actor.State.isEnraged=true;Rage.StartRage(actor)
   local generation=rig:GetAttribute("FBRagingSerial")
   task.delay(config.EnragedTime or 15,function()if alive and rig:GetAttribute("FBRagingSerial")==generation then endRage()end end)
  else endRage()end
 end))
 local animator=humanoid:FindFirstChildOfClass("Animator")or Instance.new("Animator",humanoid)
 for _,name in {"Idle","Walk","Slash","EnragedSlash","Behead"}do
  local id=config.Animations[name]
  if type(id)=="string"and id~=""then
   local animation=Instance.new("Animation");animation.AnimationId=id
   local ok,track=pcall(function()return animator:LoadAnimation(animation)end);animation:Destroy()
   if ok then track.Looped=name=="Idle"or name=="Walk";track.Priority=track.Looped and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action;tracks[name]=track end
  end
 end
 local function locomotion(moving)
  local wanted=moving and "Walk"or "Idle"
  for _,name in {"Idle","Walk"}do local track=tracks[name];if track then if name==wanted then if not track.IsPlaying then track:Play(.15)end elseif track.IsPlaying then track:Stop(.15)end end end
 end
 local function trainAttack(character)
  if blocked()or stunned()or hasStatus("Helpless")or not character.PrimaryPart then return end
  local generation=attackGeneration
  local move=random:NextInteger(1,2)==1 and "Slash"or "Behead"
  local enraged=actor.State.isEnraged==true
  rig:SetAttribute("LastAttack",move);humanoid:MoveTo(root.Position);humanoid.AutoRotate=false;locomotion(false)
  local pos=character.PrimaryPart.Position;local flat=Vector3.new(pos.X,root.Position.Y,pos.Z)
  if(flat-root.Position).Magnitude>.01 then root.CFrame=CFrame.lookAt(root.Position,flat)end
  local animation=enraged and move=="Slash"and "EnragedSlash"or move
  if tracks[animation]then tracks[animation]:Play(.05)end
  if config.Sounds.Swing then Sounds:Play(config.Sounds.Swing,{Parent=root})end
  task.wait(config[move.."Windup"]or(move=="Slash"and .2 or .45))
  if not alive or not rig.Parent or humanoid.Health<=0 then return end
  if generation~=attackGeneration or blocked()or stunned()or hasStatus("Helpless")then humanoid.AutoRotate=true;return end
  local slash=move=="Slash"
  currentHitbox=Hitboxes:CreateHitbox(rig,{
   Size=slash and Vector3.new(4.5,6,7.5)or Vector3.new(8,2,7),CFrameOffset=CFrame.new(0,0,slash and -1.75 or -2),AbilityType=slash and "MainAbility"or "AltAbility1",
   Time=config[move.."Linger"]or .25,Knockback=2,HitMultiple=false,ExecuteOnKill=false,
   Damage=function(victim)
    local hum=victim:FindFirstChildOfClass("Humanoid");if not hum then return 0 end
    local damage=config[(enraged and "Enraged"or "")..move.."Damage"]or config[move.."Damage"]or 20
    return math.min(damage,math.max(0,hum.Health-1))
   end,
   Connections={Hit=function(victim)
    if not alive then return end
    if config.Sounds.Hit then Sounds:Play(config.Sounds.Hit,{Parent=root})end
    Util:CreateSpeedMultiplier(victim,1.5,"SlasherTestHit",slash and 1.25 or .9)
    if not slash then Statuses:ApplyStatus(victim,"Helpless",{Level=1,Duration=8})end
    endRage()
   end}
  })
  task.wait((config[move.."Linger"]or .25)+.1);currentHitbox=nil
  if alive and rig.Parent then humanoid.AutoRotate=true end
 end
 print("[Slasher Test Bot] Ready: M1/Behead 50/50, current Slasher damage, no bleeding or executions. Toggle Workspace.SlasherTrainingController's RagingPace attribute to test rage/linger. Delete that controller to stop.")
 local nextAttack=os.clock()+2
 while alive and rig.Parent and humanoid.Health>0 do
  local character=targetRig()
  local multiplier=1
  for _,value in rig.SpeedMultipliers:GetChildren()do if value:IsA("NumberValue")then multiplier*=value.Value end end
  local slow=Statuses:PlayerHasStatus(rig,"Slowness");if slow then multiplier*=math.max(0,1-.1*slow.Level)end
  humanoid.WalkSpeed=stunned()and 0 or(actor.State.isEnraged and config.EnragedSpeed or config.Speed or 9)*multiplier
  if character then
   local distance=(character.PrimaryPart.Position-root.Position).Magnitude
   if distance>4.5 then humanoid:MoveTo(character.PrimaryPart.Position);locomotion(not stunned())
   else humanoid:MoveTo(root.Position);locomotion(false);if os.clock()>=nextAttack and not blocked()and not stunned()and not hasStatus("Helpless")then trainAttack(character);nextAttack=os.clock()+2.5 end end
  else humanoid:MoveTo(root.Position);locomotion(false)end
  task.wait(.1)
 end
end
task.spawn(function()
 local ok,err=xpcall(function()
  local target
  repeat target=targetRig();if not target and alive then task.wait(.25)end until target or not alive
  if alive then setup(target)end
 end,debug.traceback)
 if not ok then warn("[Slasher Test Bot] "..tostring(err))end
 cleanup()
end)
print("[Slasher Test Bot] Controller created; waiting for a living player character.")
