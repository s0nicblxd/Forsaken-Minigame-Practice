
local builtinTypeof=typeof
local typeof=function(v)return type(v)=="table"and v.__type or builtinTypeof(v)end
local Vector3={new=function(x,y,z)return {X=x,Y=y,Z=z}end}
local Vector3int16=Vector3
local CF={__mul=function(a,b)return a end}
local CFrame={new=function()return setmetatable({Position=Vector3.new(0,0,0)},CF)end}
local Color3={new=function()return {}end}
local Enum={PartType={Block=true},RaycastFilterType={Exclude=true},HumanoidStateType={Dead=true}}
local OverlapParams={new=function()return {}end}
local task={spawn=function(fn)fn()end,delay=function()end}
local function signal()return {Fire=function()end,Destroy=function()end}end
local actors={CurrentActors={}}
local util={IsAlive=function()return true end,CopyTable=function(_,t)return table.clone(t)end}
local damageRules={ScaleDamage=function(_,damage)return damage end}
local modules={Ragdolls={AddProfile=function()end},Util=util,AchievementUtil={},Actors=actors,Network={},Sounds={},Stats={},Statuses={},DamageRules=damageRules,Misc={Janitor={new=function()return {Add=function()end,Cleanup=function()end}end},Signal={new=signal}}}
local playerService={GetPlayerFromCharacter=function()end}
local run={IsServer=function()return true end,IsStudio=function()return true end,Heartbeat={Wait=function()return 1 end}}
local game={ReplicatedStorage={Modules=modules,CoreLoader={}}}
function game:GetService(name)if name=="ReplicatedStorage"then return self.ReplicatedStorage elseif name=="RunService"then return run elseif name=="Players"then return playerService else return {}end end
local require=function(v)return v end
local function instance(class)
 local x={__type="Instance",ClassName=class,Parent={},attributes={}}
 function x:IsA(name)return self.ClassName==name end
 function x:HasTag()return false end
 function x:GetAttribute(name)return self.attributes[name]end
 function x:SetAttribute(name,value)self.attributes[name]=value end
 function x:FindFirstChild()end
 function x:Destroy()self.Parent=nil end
 return x
end
local Instance={new=instance}
local function character()
 local model=instance("Model");local hum=instance("Humanoid");hum.Health=100;hum.Parent=model
 local root=instance("Part");root.Parent=model;root.Name="Root";root.CFrame=CFrame.new();root.Position=root.CFrame.Position
 model.PrimaryPart=root
 function model:FindFirstChildOfClass(name)if name=="Humanoid"then return hum end end
 return model,hum,root
end
local creator=character()
local victim,hum,body=character()
local workspace={GetAttribute=function()return false end,FindFirstChild=function()return {}end,GetPartsInPart=function()return {body}end}

local now=10
function workspace:GetServerTimeNow()return now end
local queue={}
function task.delay(duration,callback)table.insert(queue,{duration=duration,callback=callback})end
local protection={}
function util:GiveInvincible(rig,key)
 protection[rig]=protection[rig]or {};protection[rig][key]=true
 local n=0;for _ in protection[rig]do n+=1 end;rig:SetAttribute("Invincible",n)
end
function util:RemoveInvincible(rig,key)
 local reasons=protection[rig]or {};reasons[key]=nil
 local n=0;for _ in reasons do n+=1 end;rig:SetAttribute("Invincible",n>0 and n or nil)
end
game.ServerScriptService={Server={Systems={Data={CombatStatistics={RecordDamage=function()end}}}}}
modules.SlasherSupport=(function()
local Util=require(game.ReplicatedStorage.Modules.Util)
local Support={}
local function nextSerial(rig)
 local serial=(rig:GetAttribute("FBRagingSerial")or 0)+1
 rig:SetAttribute("FBRagingSerial",serial)
 return serial
end
function Support.StartRage(actor)
 local rig=actor.Rig
 nextSerial(rig)
 rig:SetAttribute("FBRagingActive",true)
 rig:SetAttribute("FBRagingLingerUntil",nil)
 Util:GiveInvincible(rig,"Raging")
end
function Support.EndRage(actor)
 local rig=actor.Rig
 if not rig:GetAttribute("FBRagingActive") then return end
 rig:SetAttribute("FBRagingActive",nil)
 local serial=nextSerial(rig)
 local duration=actor.Config.RagingPaceInvincibilityLinger or 1.5
 rig:SetAttribute("FBRagingLingerUntil",workspace:GetServerTimeNow()+duration)
 task.delay(duration,function()
  if rig:GetAttribute("FBRagingSerial")~=serial then return end
  rig:SetAttribute("FBRagingLingerUntil",nil)
  Util:RemoveInvincible(rig,"Raging")
 end)
end
function Support.Destroy(actor)
 local rig=actor.Rig
 if not rig then return end
 rig:SetAttribute("FBRagingActive",nil)
 nextSerial(rig)
 rig:SetAttribute("FBRagingLingerUntil",nil)
 Util:RemoveInvincible(rig,"Raging")
end
function Support.IsProtected(rig,parryBypass)
 local invincible=rig:GetAttribute("Invincible")
 if not invincible then return false end
 local deadline=rig:GetAttribute("FBRagingLingerUntil")
 if parryBypass and invincible==1 and type(deadline)=="number"and workspace:GetServerTimeNow()<deadline then return false end
 return true
end
function Support.GashingRecovered(actor,hit)
 actor.State.GashingBeheadUntil=hit and workspace:GetServerTimeNow()+(actor.Config.GashingBeheadGrace or 1.5)or nil
end
function Support.SkipBeheadSlow(actor)
 local deadline=actor.State.GashingBeheadUntil
 return type(deadline)=="number"and workspace:GetServerTimeNow()<deadline
end
return Support

end)()
local Support=modules.SlasherSupport

local delayed=queue
function task.delay(duration,callback)local h={duration=duration,callback=callback};table.insert(delayed,h);return h end
function task.cancel(h)h.cancelled=true end
function task.defer(fn)fn()end
function util:CreateSpeedMultiplier()return {Destroy=function()end}end
function util:ApplyOverheal(rig,n)rig.Humanoid:SetAttribute("Overheal",n)end
function util:ApplyVelocity()local obj=instance("LinearVelocity");obj.Parent=creator.PrimaryPart;return obj end
function modules.Statuses:ApplyStatus(target,name,data)self.calls=self.calls or {};table.insert(self.calls,{target=target,name=name,data=data})end
function modules.Statuses:RemoveStatus()end
modules.Sounds={Play=function()end,PlayVoiceline=function()end}
modules.AchievementUtil={IncrementAchievementProgress=function()end}
modules.Network={FireClientConnection=function()end}
function actors:IncrementActorStats()end
function run:IsClient()return false end
local script={Parent="Guest"}
local round={}
game.ServerScriptService.Server.Systems.Core={RoundManager=round}
game.Debris={AddItem=function()end}
function victim:GetPivot()return self.PrimaryPart.CFrame end
local bodyPart=body
local scan=bodyPart
function workspace:GetPartsInPart()return {scan}end
local Hitboxes=(function()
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

				if victimHumanoid and not (victimHumanoid.Health <= 0) and (not victimHumanoid.Parent:HasTag("Replicating") or not Players:GetPlayerFromCharacter(victimHumanoid.Parent) or hitPart.Name == "QueryHitbox") and ((not victimHumanoid.Parent:HasTag("SurvivorConstruct") or not config.OnlyHitPlayers) and not hitboxState.HumanoidsDamaged[victimHumanoid]) and (not config.Team or tostring(hitPart.Parent.Parent) == config.Team or tostring(hitPart.Parent:GetAttribute("Team")) == config.Team) and ((workspace:GetAttribute("FriendlyFire") or config.FriendlyFire or config.Team and config.Team == tostring(creatorChar.Parent) or tostring(hitPart.Parent:GetAttribute("Team")) ~= tostring(creatorChar.Parent) and tostring(hitPart.Parent.Parent) ~= tostring(creatorChar.Parent)) and (not config.Target or config.Target == victimHumanoid.Parent)) then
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

end)()
function Hitboxes:LineOfSight()return true end
modules.Hitboxes=Hitboxes
local Guest=(function()
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local v2 = {};
local v3 = require(l_ReplicatedStorage_0.Modules.Util);
local v4 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v5 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v6 = require(l_ReplicatedStorage_0.Modules.Network);
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Misc.Trove);
local v9 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v10 = Color3.new(1, 1, 1);
local v11 = Color3.new(0.392157, 0.392157, 0.392157);
local v12 = Color3.new(1, 0.933333, 0.027451);
local v13 = Color3.new(1, 1, 1);
local function _(v14, v15, v16) --[[ Line: 23 ]] --[[ Name: pcallMethod ]]
	local l_status_0, l_result_0 = pcall(function() --[[ Line: 24 ]]
		-- upvalues: v16 (copy), v14 (copy)
		if v16.Behavior[v14] then
			v16.Behavior[v14](v16);
		end;
	end);
	if not l_status_0 then
		warn((("[%*]: Failed to call .%*() due to: %*"):format(v15, v14, l_result_0)));
	end;
end;
-- Block owns a separate ability lock, so its timers cannot clear another ability's lock.
local function cancelGuestBlockTask(actor, name)
	local thread = actor[name]
	actor[name] = nil
	if thread then pcall(task.cancel, thread) end
end

local function clearGuestBlockSlow(actor)
	if actor.BlockingSlowness then
		actor.BlockingSlowness:Destroy()
		actor.BlockingSlowness = nil
	end
end

local function restoreGuestBlockHitbox(actor)
	local rig = actor.Rig
	if not rig then return end
	local query = rig:FindFirstChild("QueryHitbox")
	if query and actor.__blockDefaultHitboxSize then
		query.Size = actor.__blockDefaultHitboxSize
	end
	rig:SetAttribute("HitboxPriority", 2)
end

local function callGuestBlockHook(actor, name)
	local hook = actor.Behavior and actor.Behavior[name]
	if hook then
		local ok, err = pcall(hook, actor)
		if not ok then warn("[Guest Rework] " .. name .. ": " .. tostring(err)) end
	end
end

local function resolveGuestBlock(actor)
	actor.Blocking = nil
	actor.BlockSucceeded = true
	cancelGuestBlockTask(actor, "BlockThread")
	cancelGuestBlockTask(actor, "__blockSlowThread")
	cancelGuestBlockTask(actor, "__blockUnlockThread")
	clearGuestBlockSlow(actor)
	restoreGuestBlockHitbox(actor)
	actor:DisableAbilities("GuestReworkBlock", false)
end

local function setGuestParryWindow(actor, active)
	actor.Blocked = active and true or nil
	if actor.Rig then
		actor.Rig:SetAttribute("GuestReworkParryUntil",
			active and (workspace:GetServerTimeNow() + actor.Config.BlockDuration) or 0)
	end
end

local function stopGuestParryMotion(rig)
	local root = rig and rig.PrimaryPart
	if not root or not root.Parent then return end
	local velocity = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(0, velocity.Y, 0)
end

v2.Abilities = {
	Block = {
		LayoutOrder = 1,
		KeybindType = "AltAbility1",
		Icon = "rbxassetid://137576632569674",
		Callback = function(actor)
			if l_RunService_0:IsClient() then
				if actor.Animations.Block then
					actor.Animations.Block:Play(0.175)
				end
				return
			end

			local rig = actor.Rig
			local humanoid = rig and rig:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then return end

			cancelGuestBlockTask(actor, "BlockThread")
			cancelGuestBlockTask(actor, "__blockSlowThread")
			cancelGuestBlockTask(actor, "__blockUnlockThread")
			cancelGuestBlockTask(actor, "BlockedThread")
			setGuestParryWindow(actor, false)
			actor.Blocking = true
			actor.BlockSucceeded = false
			actor:DisableAbilities("GuestReworkBlock", true)
			callGuestBlockHook(actor, "BlockStart")
			v4:ApplyStatus(actor.Player, "Resistance", {
				Level = actor.Config.ResistanceLevel,
				Duration = actor.Config.BlockDuration
			})
			rig:SetAttribute("HitboxPriority", 3)
			local query = rig:FindFirstChild("QueryHitbox")
			if query then
				actor.__blockDefaultHitboxSize = actor.__blockDefaultHitboxSize or query.Size
				query.Size = actor.__blockDefaultHitboxSize * Vector3.new(2.1, 1.2, 2.1)
			end
			clearGuestBlockSlow(actor)
			actor.BlockingSlowness = v3:CreateSpeedMultiplier(rig, 0.5, "GuestBlocking")
			actor.__blockSlowThread = task.delay(actor.Config.SlownessDuration, function()
				actor.__blockSlowThread = nil
				clearGuestBlockSlow(actor)
			end)

			local previousBlockCount = actor.BlockCount
			task.delay(2, function()
				if actor.BlockCount == previousBlockCount then actor.BlockCount = 0 end
			end)

			actor.BlockThread = task.delay(actor.Config.BlockDuration, function()
				actor.BlockThread = nil
				if not actor.Blocking then return end
				actor.Blocking = nil
				restoreGuestBlockHitbox(actor)
				callGuestBlockHook(actor, "BlockExpire")
				callGuestBlockHook(actor, "BlockEnd")
				-- Failure means the full guard window elapsed without a hit.
				-- Keep this named lock for TWO SECONDS AFTER that failure.
				actor.__blockUnlockThread = task.delay(actor.Config.FailedBlockAbilityLockout, function()
					actor.__blockUnlockThread = nil
					actor:DisableAbilities("GuestReworkBlock", false)
				end)
			end)
			v7:Play(actor.Config.Sounds.BlockStart, { Parent = rig.PrimaryPart })
		end
	},
	Charge = {
		LayoutOrder = 2, 
		KeybindType = "AltAbility2", 
		Icon = "rbxassetid://73254549946762", 
		Callback = function(v33, v34) --[[ Line: 121 ]] --[[ Name: Callback ]]
			-- upvalues: l_RunService_0 (copy), v3 (copy), v5 (copy), v7 (copy), v6 (copy), v9 (copy), l_ReplicatedStorage_0 (copy), v4 (copy)
			if l_RunService_0:IsServer() then
				v33.DisabledAbilities = {
					Block = true,
					Charge = true,
					Punch = true
				};
				local chargeStartedAt = workspace:GetServerTimeNow()
				local v35 = v33 and v33.Rig;
				if v35 then
					v35:SetAttribute("AnimationsDisabled", true);
					v35:SetAttribute("AnimationsExtraDisabled", true);
					v35:SetAttribute("UsingItemsDisabled", true);
				end;
				v3:SetSpeedCap(v33.Player, "GuestCharging", v33.Config.ChargingSpeed / v33.Config.Speed);
				local v36 = ("%*/ChargeStart"):format(script.Parent);
				local l_pcall_2 = pcall;
				local v38 = "ChargeStart";
				local v39;
				l_pcall_2, v39 = l_pcall_2(function() --[[ Line: 24 ]]
					-- upvalues: v33 (copy), v38 (copy)
					if v33.Behavior[v38] then
						v33.Behavior[v38](v33);
					end;
				end);
				if not l_pcall_2 then
					warn((("[%*]: Failed to call .ChargeStart() due to: %*"):format(v36, v39)));
				end;
				v33.Rig:SetAttribute("GuestCharging", true);
				v36 = ("Result%*"):format((tostring(math.random(-10000, 10000))));
				task.delay(0.125, function() --[[ Line: 141 ]]
					-- upvalues: v33 (copy), v5 (ref), v7 (ref), v6 (ref), v3 (ref), v9 (ref), l_ReplicatedStorage_0 (ref), v36 (copy), v4 (ref)
					local l_PrimaryPart_0 = v33.Rig.PrimaryPart;
					local v41 = nil;
					local v42 = nil;
					local l_v5_Hitbox_0 = v5:CreateHitbox(v33.Player, {
						FriendlyFire = true,
						AbilityType = "AltAbility2",
						Size = Vector3.new(4, 5, 6, 0), 
						CFrameOffset = CFrame.new(0, 0, -1), 
						Damage = function(target)
							if target:GetAttribute("PreviouslyChargedInto") then
								return 0
							end

							return v33.Config.ChargeDamage
						end,
						Knockback = function(target)
							if target:GetAttribute("PreviouslyChargedInto") then
								return 0
							end

							local elapsed = workspace:GetServerTimeNow() - chargeStartedAt
							local progress = math.clamp(
								elapsed / v33.Config.ChargeKnockbackRampTime,
								0,
								1
							)

							local knockback = v33.Config.ChargeKnockback
								+ (
									v33.Config.ChargeKnockbackTotal
									- v33.Config.ChargeKnockback
								) * progress

							local Actors = require(game.ReplicatedStorage.Modules.Actors)
							local extraGuests = 0

							for _, actor in pairs(Actors.CurrentActors) do
								local humanoid = actor.Rig
									and actor.Rig:FindFirstChildOfClass("Humanoid")

								if actor ~= v33
									and actor.ActorName == "Guest1337"
									and humanoid
									and humanoid.Health > 0 then

									extraGuests += 1
								end
							end

							return knockback * math.max(0, 1 - 0.10 * extraGuests)
						end,
						Time = v33.Config.ChargingDuration, 
						HitMultiple = true, 
						Connections = {
							Hit = function(v44) --[[ Line: 161 ]] --[[ Name: Hit ]]
								-- upvalues: v41 (ref), v33 (ref), v7 (ref), l_PrimaryPart_0 (copy), v6 (ref), v3 (ref), v9 (ref), l_ReplicatedStorage_0 (ref)
								v41 = v44;
								if v41 then
									if not v41:GetAttribute("PreviouslyChargedInto") then
										v41:SetAttribute("PreviouslyChargedInto", true);
										task.delay(v33.Config.KillerChargeResistanceDuration, function() --[[ Line: 169 ]]
											-- upvalues: v41 (ref)
											v41:SetAttribute("PreviouslyChargedInto", nil);
										end);
										v7:Play(v33.Config.Sounds.ChargingHit, {
											Parent = l_PrimaryPart_0
										});
										if v41.Parent == workspace.Players.Killers then
											v6:FireAllClientConnection(("%*On1337ChargeHit"):format(v33.Player.Name), "REMOTE_EVENT");
										end;
										if v41:GetAttribute("VoidRushState") == "Dashing" then
											v9:IncrementAchievementProgress(v33.Player, "NoliCar");
											v9:IncrementAchievementProgress(game.Players:GetPlayerFromCharacter(v41), "NoliCar");
										end;
									else
										v3:ApplyDamage(v33.Rig, v33.Config.KillerChargeResistanceDamage);
										v7:Play(v33.Config.Sounds.ChargingHitWeak, {
											Parent = l_PrimaryPart_0
										});
										return;
									end;
								end;                                
							end, 
							Ended = function() --[[ Line: 204 ]] --[[ Name: Ended ]]
								-- upvalues: v42 (ref)
								v42 = true;
							end
						}
					});
					local v47 = v7:Play(v33.Config.Sounds.ChargingStart, {
						Parent = l_PrimaryPart_0
					});
					local v48 = false;
					local v49 = ("%*Guest1337Collision"):format(v33.Player.Name);
					v6:SetConnection(v49, "REMOTE_EVENT", function(v50) --[[ Line: 214 ]]
						-- upvalues: v33 (ref), v48 (ref)
						if v50 == v33.Player then
							v48 = true;
						end;
					end);
					repeat
						task.wait();
					until v41 or v42 or v48;
					local v51 = ("%*/ChargeEnd"):format(script.Parent);
					local l_v33_0 = v33;
					local l_pcall_3 = pcall;
					local v54 = "ChargeEnd";
					local l_l_v33_0_0 = l_v33_0 --[[ copy: 8 -> 12 ]];
					local l_v54_0 = v54 --[[ copy: 11 -> 13 ]];
					local v57;
					l_pcall_3, v57 = l_pcall_3(function() --[[ Line: 24 ]]
						-- upvalues: l_l_v33_0_0 (copy), l_v54_0 (copy)
						if l_l_v33_0_0.Behavior[l_v54_0] then
							l_l_v33_0_0.Behavior[l_v54_0](l_l_v33_0_0);
						end;
					end);
					if not l_pcall_3 then
						warn((("[%*]: Failed to call .ChargeEnd() due to: %*"):format(v51, v57)));
					end;
					v33.Rig:SetAttribute("GuestCharging", nil);
					v51 = "IDK";
					if v41 then
						v51 = "Hit";
					elseif v48 then
						v51 = "Collide";
					elseif v42 then
						v51 = "Timeout";
					end;
					v7:PlayVoiceline(v33, ("Charge%*"):format(v51), {
						Priority = 1
					});
					l_v33_0 = Instance.new("StringValue");
					l_v33_0.Name = v36;
					l_v33_0.Value = v51;
					l_v33_0.Parent = v33.Rig;
					game.Debris:AddItem(l_v33_0, 1);
					if v51 == "Hit"
						and v41
						and (
							v41.Parent == workspace.Players.Killers
								or v41.Parent == workspace.Players.Survivors
						) then

						v4:ApplyStatus(v33.Player, "Resistance", {
							Level = 3,
							Duration = 0.5
						});
					else
						l_pcall_3, v57 = v3:GetClosestPlayerFromPosition(l_PrimaryPart_0.Position, {
							PlayerSelection = "Killers"
						});
						if not v57 then
							v57 = 999;
						end;
						v54 = math.clamp(math.floor(v57 / v33.Config.ChargePunishmentDistanceInterval) * v33.Config.ChargePunishmentSlownessDurationMultiplier, 0, v33.Config.ChargePunishmentSlownessMaxDuration);
						if v54 > 0 then
							v4:ApplyStatus(v33.Player, "Slowness", {
								Duration = v54, 
								Level = v33.Config.ChargePunishmentSlownessLevel
							});
						end;
					end;
					task.delay(v33.Config.ChargeAbilityLockout, function()
						v33.DisabledAbilities = nil;
					end);
					l_pcall_3 = v33 and v33.Rig;
					if l_pcall_3 then
						l_pcall_3:SetAttribute("AnimationsDisabled", nil);
						l_pcall_3:SetAttribute("AnimationsExtraDisabled", nil);
						l_pcall_3:SetAttribute("UsingItemsDisabled", nil);
					end;
					if v47 then
						game.TweenService:Create(v47, TweenInfo.new(0.2), {
							Volume = 0
						}):Play();
					end;
					if v51 ~= "Hit" then
						v7:Play(v33.Config.Sounds[("Charging%*"):format(v51)], {
							Parent = l_PrimaryPart_0
						});
					end;
					v6:RemoveConnection(v49, "REMOTE_EVENT");
					l_v5_Hitbox_0:Cancel();
					v3:SetSpeedCap(v33.Player, "GuestCharging", nil);
				end);
				return v36;
			else
				if l_RunService_0:IsClient() then
					v33.Animations.Charge:Play();
					v33.MovementAnimSpeed = 2.25;
					local v58 = require(
						l_ReplicatedStorage_0.Systems.Character.Game.Sprinting
					);

					local previousChargeStaminaGain = v58.StaminaGain;
					local previousChargeStaminaLoss = v58.StaminaLoss;
					local previousChargeSpeedLock = v58.isSpeedLocked;

					-- Keep sprint input active without adding sprint speed to Charge.
					v58.isSpeedLocked = true;
					v58.StaminaGain = 0;
					v58.StaminaLoss = 0;

					if v58.__currentSpeedTween then
						v58.__currentSpeedTween:Cancel();
						v58.__currentSpeedTween = nil;
					end;

					v58.__speedMultiplier.Value = 1;
					local l_v3_FOVMultiplier_0 = v3:CreateFOVMultiplier(v33.Player, 1, "Guest1337Charge");
					game.TweenService:Create(l_v3_FOVMultiplier_0, TweenInfo.new(0.8), {
						Value = 0.75
					}):Play();
					local l_v3_SpeedMultiplier_0 = v3:CreateSpeedMultiplier(v33.Rig, v33.Config.ChargingSpeed / v33.Config.Speed, "Guest1337Charge");
					local l_LookVector_0 = workspace.CurrentCamera.CFrame.LookVector;
					local l_Unit_0 = Vector3.new(l_LookVector_0.X, 0, l_LookVector_0.Z).Unit;
					local v63 = Vector3.new(0, 0, 0, 0);
					local v64 = 0;
					local v65 = false;
					pcall(function() --[[ Line: 308 ]]
						-- upvalues: l_RunService_0 (ref)
						l_RunService_0:UnbindFromRenderStep("GuestCharging");
					end);
					do
						local l_l_Unit_0_0, l_v63_0, l_v64_0, l_v65_0 = l_Unit_0, v63, v64, v65;
						l_RunService_0:BindToRenderStep("GuestCharging", Enum.RenderPriority.Character.Value + 1, function(v70) --[[ Line: 309 ]]
							-- upvalues: v33 (copy), l_RunService_0 (ref), l_v64_0 (ref), l_v65_0 (ref), v6 (ref), l_v63_0 (ref), l_l_Unit_0_0 (ref)
							if not v33.Rig.Parent or not v33.Rig.PrimaryPart then
								l_RunService_0:UnbindFromRenderStep("GuestCharging");
								return;
							else
								l_v64_0 = l_v64_0 + v70;
								if l_v64_0 >= 0.3 and v33.Rig.PrimaryPart.Velocity.Magnitude <= v33.Config.ChargingSpeed / 2 then
									if not l_v65_0 then
										l_v65_0 = true;
										v6:FireServerConnection(("%*Guest1337Collision"):format(v33.Player.Name), "REMOTE_EVENT");
									end;
									return;
								else
									local l_LookVector_1 = workspace.CurrentCamera.CFrame.LookVector;
									l_v63_0 = Vector3.new(l_LookVector_1.X, 0, l_LookVector_1.Z).Unit;
									local v72 = l_v63_0 - l_l_Unit_0_0;
									local l_Magnitude_0 = v72.Magnitude;
									if l_Magnitude_0 > 0 then
										local v74 = v33.Config.ChargingTurnSpeed * v70;
										if l_Magnitude_0 <= v74 then
											l_l_Unit_0_0 = l_v63_0;
										else
											l_l_Unit_0_0 = l_l_Unit_0_0 + v72.Unit * v74;
										end;
										l_l_Unit_0_0 = l_l_Unit_0_0.Unit;
									end;
									v33.Rig.Humanoid:Move(l_l_Unit_0_0);
									return;
								end;
							end;
						end);
						local v75 = v33.Rig:WaitForChild(v34, v33.Config.ChargingDuration + 0.5);
						local v76 = v75 and v75.Value;
						if v75 then
							v75:Destroy();
						end;
						if v76 == "Collide" then
							local l_v3_SpeedMultiplier_1 = v3:CreateSpeedMultiplier(v33.Rig, 0.2, "GuestChargeEnded");
							game.TweenService:Create(l_v3_SpeedMultiplier_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
								Value = 1
							}):Play();
							game.Debris:AddItem(l_v3_SpeedMultiplier_1, 1);
						end;
						l_RunService_0:UnbindFromRenderStep("GuestCharging");
						v33.Animations.Charge:Stop();
						v33.MovementAnimSpeed = nil;
						game.TweenService:Create(l_v3_FOVMultiplier_0, TweenInfo.new(0.4), {
							Value = 1
						}):Play();
						game.Debris:AddItem(l_v3_FOVMultiplier_0, 0.4);
						l_v3_SpeedMultiplier_0:Destroy();
						v58.isSpeedLocked = previousChargeSpeedLock;
						v58.StaminaGain = previousChargeStaminaGain;
						v58.StaminaLoss = previousChargeStaminaLoss;
						v58:Resync();
					end;
				end;
				return;
			end;
		end
	}, 
	Punch = {
		LayoutOrder = 3, 
		KeybindType = "AltAbility3", 
		Icon = "rbxassetid://86535502112498", 
		Callback = function(v78, v79) --[[ Line: 379 ]] --[[ Name: Callback ]]
			-- upvalues: l_RunService_0 (copy), v4 (copy), v7 (copy), v3 (copy), v5 (copy), v9 (copy), l_ReplicatedStorage_0 (copy), v6 (copy)
			local v80
			if l_RunService_0:IsServer() then
				v80 = v78.Blocked == true
			else
				v80 = v79 == true
			end
			local v81 = v80 and "Parry" or "Punch";
			local function _(v82) --[[ Line: 383 ]] --[[ Name: getConfig ]]
				-- upvalues: v78 (copy), v81 (copy)
				return v78.Config[("%*%*"):format(v81, v82)];
			end;
			if l_RunService_0:IsServer() then
				cancelGuestBlockTask(v78, "BlockedThread")
				setGuestParryWindow(v78, false)
				v78.AbilitiesDisabled = true;
				task.delay(2, function() --[[ Line: 390 ]]
					-- upvalues: v78 (copy)
					v78.AbilitiesDisabled = false;
				end);
				if v81 == "Parry" then
					v4:ApplyStatus(v78.Rig, "Resistance", {
						Level = 3, 
						Duration = v78.Config.ParryWindupTime
					});
					local v84 = ("%*/Start"):format(script.Parent);
					local l_pcall_4 = pcall;
					local v86 = "ParryStart";
					local v87;
					l_pcall_4, v87 = l_pcall_4(function() --[[ Line: 24 ]]
						-- upvalues: v78 (copy), v86 (copy)
						if v78.Behavior[v86] then
							v78.Behavior[v86](v78);
						end;
					end);
					if not l_pcall_4 then
						warn((("[%*]: Failed to call .ParryStart() due to: %*"):format(v84, v87)));
					end;
				end;
				v7:Play(v78.Config.Sounds.PunchWindup, {
					Parent = v78.Rig.PrimaryPart
				});
				v7:PlayVoiceline(v78, ("%*Windup"):format(v81), {
					Priority = 1
				});
				task.delay(v78.Config[("%*WindupTime"):format(v81)], function() --[[ Line: 406 ]]
					-- upvalues: v3 (ref), v78 (copy), v81 (copy), v5 (ref), v7 (ref), v4 (ref), v80 (copy), v9 (ref), l_ReplicatedStorage_0 (ref)
					local v88 = v3:ApplyVelocity(v78.Rig.PrimaryPart, v78.Config[("%*DashForce"):format(v81)]);
					local Actors = require(game.ReplicatedStorage.Modules.Actors)
					local extraGuests = 0

					for _, actor in pairs(Actors.CurrentActors) do
						local humanoid = actor.Rig
							and actor.Rig:FindFirstChildOfClass("Humanoid")

						if actor ~= v78
							and actor.ActorName == "Guest1337"
							and humanoid
							and humanoid.Health > 0 then

							extraGuests += 1
						end
					end

					local punchDebuffDuration = math.max(
						0,
						v78.Config.PunchDebuffDuration - 0.35 * extraGuests
					)

					local punchKnockbackMultiplier = math.max(
						0,
						1 - 0.10 * extraGuests
					)
					game.Debris:AddItem(v88, 0.1);
					local parryConnected = false
					local _ = v5:CreateHitbox(v78.Player, {
						FriendlyFire = true,
						AbilityType = "AltAbility3",
						Size = Vector3.new(4.5, 6, 7.5, 0), 
						CFrameOffset = CFrame.new(0, 0, -1), 
						Damage = v78.Config[("%*Damage"):format(v81)], 
						Time = 0.25, 
						Knockback = v78.Config[("%*Knockback"):format(v81)]
							* punchKnockbackMultiplier,
						HitMultiple = not not v80,
                        BypassRagingPaceLinger = v80 == true,
						Connections = {
							Hit = function(v89) --[[ Line: 423 ]] --[[ Name: Hit ]]
								-- upvalues: v7 (ref), v78 (ref), v81 (ref), v4 (ref), v80 (ref), v9 (ref), l_ReplicatedStorage_0 (ref)
								if v80 and not parryConnected then
									parryConnected = true
									if v88 and v88.Parent then v88:Destroy() end
									stopGuestParryMotion(v78.Rig)
									v6:FireClientConnection(v78.Player,
										v78.Player.Name .. "1337ReworkParryStop", "REMOTE_EVENT", v78.Rig)
								end
								v7:Play(v78.Config.Sounds[v81], {
									Parent = v89.PrimaryPart or v78.Rig.PrimaryPart
								});
								v7:PlayVoiceline(v78, ("%*Hit"):format(v81), {
									Priority = 1
								});
								if v80 then
									v4:ApplyStatus(v89, "Stunned", {
										Level = 1,
										Duration = v78.Config.ParryStunTime
									});
								elseif punchDebuffDuration > 0 then
									v4:ApplyStatus(v89, "Helpless", {
										Level = 1,
										Duration = punchDebuffDuration
									});

									v4:ApplyStatus(v89, "Slowness", {
										Level = 2,
										Duration = punchDebuffDuration
									});
								end;
								if v80 then
									v9:IncrementAchievementProgress(v78.Player, "GuestParry");
									local v90 = ("%*/Hit"):format(script.Parent);
									local l_v78_0 = v78;
									local l_pcall_5 = pcall;
									local v93 = "ParryHit";
									local l_l_v78_0_0 = l_v78_0 --[[ copy: 2 -> 7 ]];
									local l_v93_0 = v93 --[[ copy: 5 -> 8 ]];
									local v96;
									l_pcall_5, v96 = l_pcall_5(function() --[[ Line: 24 ]]
										-- upvalues: l_l_v78_0_0 (copy), l_v93_0 (copy)
										if l_l_v78_0_0.Behavior[l_v93_0] then
											l_l_v78_0_0.Behavior[l_v93_0](l_l_v78_0_0);
										end;
									end);
									if not l_pcall_5 then
										warn((("[%*]: Failed to call .ParryHit() due to: %*"):format(v90, v96)));
									end;
								end;
								if v78.Rig.PrimaryPart.AssemblyLinearVelocity.Y < -8 then
									v7:Play(v78.Config.Sounds.CriticalPunch, {
										Parent = v89.PrimaryPart or v78.Rig.PrimaryPart,
										Volume = 0.1
									});
									v9:IncrementAchievementProgress(v78.Player, "GuestAlpha");
								end;
								local v97 = v80 and "Parried" or "Punched";
								v78.Rig:SetAttribute(v97, true);
								task.delay(0.25, function() --[[ Line: 441 ]]
									-- upvalues: v78 (ref), v97 (copy)
									v78.Rig:SetAttribute(v97, nil);
								end);
								local v98 = require(l_ReplicatedStorage_0.Modules.Actors);
								if v80 then
									local l_v78_1 = v78;
									local l_pcall_6 = pcall;
									local v101 = "OnParry";
									local v102;
									l_pcall_6, v102 = l_pcall_6(function() --[[ Line: 24 ]]
										-- upvalues: l_v78_1 (copy), v101 (copy)
										if l_v78_1.Behavior[v101] then
											l_v78_1.Behavior[v101](l_v78_1);
										end;
									end);
									if not l_pcall_6 then
										warn((("[Guest1337]: Failed to call .OnParry() due to: %*"):format(v102)));
									end;
									v98:IncrementActorStats(v78.Player, {
										Action = "Parried Killer as Guest 1337", 
										RewardType = "Offensive"
									});
									return;
								else
									v98:IncrementActorStats(v78.Player, {
										Action = "Punched Killer as Guest 1337", 
										RewardType = "Offensive"
									});
									return;
								end;
							end
						}
					});
				end);
				return v80;
			else
				if l_RunService_0:IsClient() then
					local v104 = v78.Animations[v80 and "ParryPunch" or "Punch"];
					if v104 then
						v104:Play();
						if not v78.Config.RawAnims then
							v104:AdjustSpeed((v104.Length - 0.55) / v78.Config[("%*WindupTime"):format(v81)]);
						end;
					end;
					v6:FireConnection("DisableSprinting", "GuestPunch", true);
					local l_v3_SpeedMultiplier_2 = v3:CreateSpeedMultiplier(v78.Rig, 1, "PunchAbility");
					game.TweenService:Create(l_v3_SpeedMultiplier_2, TweenInfo.new(0.25), {
						Value = 0.25
					}):Play();
					task.wait(v80 and v78.Config.ParryWindupTime or v78.Config.PunchWindupTime);
					task.wait(0.8);
					v6:FireConnection("DisableSprinting", "GuestPunch", false);
					game.TweenService:Create(l_v3_SpeedMultiplier_2, TweenInfo.new(0.15), {
						Value = 1
					}):Play();
					game.Debris:AddItem(l_v3_SpeedMultiplier_2, 0.15);
				end;
				return;
			end;
		end
	}
};
v2.cl_OnChargeProcGlobal = function(_, v107, v108) --[[ Line: 498 ]] --[[ Name: cl_OnChargeProcGlobal ]]
	-- upvalues: v7 (copy)
	v7:Play(v107.Config.Sounds.ChargeCooldownActivated);
	local l_Charge_0 = v107.Behavior.Abilities.Charge;
	if l_Charge_0 then
		l_Charge_0.CurrentRecharge = 0;
		l_Charge_0.ChargeDuration = v108.Config.KillerChargeResistanceDuration;
	end;
end;
v2.OnHit = function(_, v111, v112) --[[ Line: 507 ]] --[[ Name: OnHit ]]
	-- special attacks and projectiles breaks block.
	if v111.Blocking
		and v112.Creator
		and (
			v112.IsProjectile
				or v112.AbilityType ~= "MainAbility"
		) then

		local rawDamage = typeof(v112.Damage) == "function"
			and v112.Damage(v111.Rig)
			or v112.Damage
			or 0

		-- guarding/parry state before registerin' the hit.
		resolveGuestBlock(v111)
		setGuestParryWindow(v111, false)

		if v111.BlockedThread then
			task.cancel(v111.BlockedThread)
			v111.BlockedThread = nil
		end

		if v111.BlockThread then
			task.cancel(v111.BlockThread)
			v111.BlockThread = nil
		end

		-- Restore movement and the normal query hitbox.
		if v111.BlockingSlowness then
			v111.BlockingSlowness:Destroy()
			v111.BlockingSlowness = nil
		end

		local queryHitbox = v111.Rig:FindFirstChild("QueryHitbox")
		if queryHitbox and v111.__blockDefaultHitboxSize then
			queryHitbox.Size = v111.__blockDefaultHitboxSize
		end

		v111.Rig:SetAttribute("HitboxPriority", 2)

		if v111.Behavior.BlockEnd then
			v111.Behavior.BlockEnd(v111)
		end

		-- Replace the blocking Resistance with post-break Resistance.
		v4:RemoveStatus(v111.Player, "Resistance")
		v4:ApplyStatus(v111.Player, "Resistance", {
			Level = 2,
			Duration = 3
		})

		-- Hitboxes applies this once, then continues normal hit effects.
		v6:FireClientConnection(
			v111.Player,
			v111.Player.Name .. "1337ReworkBlockBroken",
			"REMOTE_EVENT"
		)
		return {
			DamageOverride = rawDamage * 0.6
		}
	end
	if not v112.IsProjectile
		and v112.AbilityType == "MainAbility"
		and v112.Creator
		and v111.Blocking then
		resolveGuestBlock(v111);
		cancelGuestBlockTask(v111, "BlockedThread")
		setGuestParryWindow(v111, true)
		v111.BlockedThread = task.delay(v111.Config.BlockDuration, function()
			v111.BlockedThread = nil
			setGuestParryWindow(v111, false)
		end)
		v111:SetCooldownOf("Punch", 0);
		v7:Play(v111.Config.Sounds.BlockSuccess, {
			Parent = v111.Rig.PrimaryPart
		});
		local v113 = typeof(v112.Damage) == "function" and v112.Damage(v111.Rig) or v112.Damage or 0;
		local l_Health_0 = v111.Rig.Humanoid.Health;
		-- Reworked Guest Shit, please work ;-;
		local humanoid = v111.Rig:FindFirstChildOfClass("Humanoid")

		if humanoid then
			local currentOverheal = humanoid:GetAttribute("Overheal") or 0
			local protectedFloor = humanoid:GetAttribute("OverhealDecayMin") or 0

			local gain = math.clamp(
				v111.Config.BlockOverhealCap - currentOverheal,
				0,
				v111.Config.BlockOverhealGain
			)

			if gain > 0 then
				v3:ApplyOverheal(v111.Rig, currentOverheal + gain)
				humanoid:SetAttribute("OverhealDecayMin", protectedFloor + gain)
			end
		end
		v4:ApplyStatus(v111.Rig, "Strength", {
			Level = 1,
			Duration = 5
		})
		local attacker = v112.Creator
		local slow = v111.Config.KillerSlownessPercent / 100
		local duration = v111.Config.KillerSlownessDuration
		task.defer(function()
			local rig = typeof(attacker) == "Instance" and (attacker:IsA("Model") and attacker or attacker:IsA("Player") and attacker.Character)
				or typeof(attacker) == "table" and (attacker.Rig or attacker.Character)
			if not rig or not rig.Parent then return end
			local multiplier = v3:CreateSpeedMultiplier(rig, slow, "GuestBlockedAttacker", duration)
			if multiplier then game.Debris:AddItem(multiplier, duration) end
		end)
		v4:ApplyStatus(v111.Player, "Speed", {
			Level = v111.Config.BlockSpeedLevel, 
			Duration = v111.Config.BlockSpeedDuration
		});
		v4:RemoveStatus(v111.Player, "Resistance");


		local v116 = ("%*/BlockEnd"):format(script.Parent);
		local l_pcall_7 = pcall;
		local v118 = "BlockEnd";
		local l_v118_0 = v118 --[[ copy: 9 -> 10 ]];
		local v120;
		l_pcall_7, v120 = l_pcall_7(function() --[[ Line: 24 ]]
			-- upvalues: v111 (copy), l_v118_0 (copy)
			if v111.Behavior[l_v118_0] then
				v111.Behavior[l_v118_0](v111);
			end;
		end);
		if not l_pcall_7 then
			warn((("[%*]: Failed to call .BlockEnd() due to: %*"):format(v116, v120)));
		end;
		v116 = v111.Rig:FindFirstChild("QueryHitbox");
		if v116 and v111.__blockDefaultHitboxSize then
			v116.Size = v111.__blockDefaultHitboxSize;
		end;
		require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v111.Player, {
			Action = "Successfully blocked an attack", 
			RewardType = "Survivalist"
		});
		if not v111.BlockCount then
			v111.BlockCount = 0;
		end;
		v111.BlockCount = v111.BlockCount + 1;
		if v111.BlockCount >= 3 then
			v9:IncrementAchievementProgress(v111.Player, "GuestBlock");
		end;
		v120 = l_Health_0 < v113;
		v118 = require(game.ServerScriptService.Server.Systems.Core.RoundManager);
		if v120 and v118.CurrentSession and v118.CurrentSession.LastSurvivorAlive then
			v111.Daigo = true;
		end;
		return "Ignored";
	else
		return;
	end;
end;
v2.Created = function(_, v122) --[[ Line: 578 ]] --[[ Name: Created ]]
	-- upvalues: l_RunService_0 (copy), v6 (copy), v3 (copy)
	if l_RunService_0:IsServer() then
		v122.Rig:SetAttribute("HitboxPriority", 2);
		return;
	else
		if v122.Player == game.Players.LocalPlayer then
			v6:SetConnection(v122.Player.Name .. "1337ReworkParryStop", "REMOTE_EVENT", function(rig)
				if rig == v122.Rig and rig == game.Players.LocalPlayer.Character then
					stopGuestParryMotion(rig)
				end
			end)

			v6:SetConnection(
				v122.Player.Name .. "1337ReworkBlockBroken",
				"REMOTE_EVENT",
				function()
					if not v122.Rig or not v122.Rig.Parent then
						return
					end

					local animations = v122.Animations
					if not animations then
						return
					end

					-- Stop the guarding pose before playing the break agyluugyuaydgakdjhkhjdakhjg WHY IS THIS PAIN 2 MAKE!!!
					if animations.Block then
						animations.Block:Stop(0)
					end

					local broken = animations.BlockBroken
					if broken then
						broken.Looped = false
						broken:Play(0)
					else
						warn("[Guest Rework] BlockBroken animation is missing")
					end
				end
			)
		end
		v6:SetConnection(("%*On1337ChargeHit"):format(v122.Player.Name), "REMOTE_EVENT", function() --[[ Line: 583 ]]
			-- upvalues: v3 (ref), v122 (copy)
			local l_v3_Actor_0 = v3:GetActor(game.Players.LocalPlayer);
			if v122 and l_v3_Actor_0 and l_v3_Actor_0.Behavior.cl_OnChargeProcGlobal then
				l_v3_Actor_0.Behavior:cl_OnChargeProcGlobal(l_v3_Actor_0, v122);
			end;
		end);
		return;
	end;
end;
v2.CreatedPost = function(_, actor)
	if l_RunService_0:IsServer()
		or actor.Player ~= game.Players.LocalPlayer then
		return
	end

	if actor.__parryTrove then
		actor.__parryTrove:Destroy()
	end

	local trove = v8.new()
	actor.__parryTrove = trove

	local currentButton
	local stroke

	local function clearStroke()
		if stroke then
			stroke:Destroy()
			stroke = nil
		end
	end

	local function refresh()
		-- An old character must not change the new character's UI.
		if require(l_ReplicatedStorage_0.Modules.Actors).CurrentActors[game.Players.LocalPlayer] ~= actor then
			clearStroke()
			currentButton = nil
			return
		end

		local rig = actor.Rig
		if not rig or not rig.Parent then
			clearStroke()
			return
		end

		local deadline = rig:GetAttribute("GuestReworkParryUntil") or 0
		local active = deadline > workspace:GetServerTimeNow()

		local icon = active
			and "rbxassetid://76339130778616"
			or "rbxassetid://86535502112498"

		local name = active and "Parry" or "Punch"
		local textColor = active and v12 or v13

		-- Update the source used by the hotbar's own refresh loop.
		local punch = actor.Behavior.Abilities.Punch
		punch.Icon = icon
		punch.Name = name

		-- Find the current UI, including after respawning or morphing.
		local playerGui = actor.Player:FindFirstChild("PlayerGui")
		local mainUI = playerGui and playerGui:FindFirstChild("MainUI")
		local container = mainUI
			and mainUI:FindFirstChild("AbilityContainer")
		local button = container and container:FindFirstChild("Punch")

		if button ~= currentButton then
			clearStroke()
			currentButton = button
		end

		if not button then return end

		if button.Image ~= icon then
			button.Image = icon
		end
		button.ImageColor3 = active and v10 or v11

		local clipping = button:FindFirstChild("Clipping")
		local top = clipping and clipping:FindFirstChild("Top")
		if top and top.Image ~= icon then
			top.Image = icon
		end

		local label = button:FindFirstChild("AbilityName")
		if label then
			label.Text = name
			label.TextColor3 = textColor
		end

		local keybind = button:FindFirstChild("KeybindName")
		if keybind then
			keybind.TextColor3 = textColor
		end

		local charges = button:FindFirstChild("Charges")
		if charges then
			charges.Visible = false
		end

		if stroke and (not active or stroke.Parent ~= label) then
			clearStroke()
		end

		if active and label and not stroke
			and actor.Config.ParryUIStroke then
			stroke = actor.Config.ParryUIStroke:Clone()
			stroke.Parent = label
		end
	end

	trove:Add(clearStroke)
	trove:Add(l_RunService_0.Heartbeat:Connect(refresh))
	refresh()
end
v2.Destroyed = function(_, v134)
	if l_RunService_0:IsServer() then
		cancelGuestBlockTask(v134, "BlockThread")
		cancelGuestBlockTask(v134, "__blockSlowThread")
		cancelGuestBlockTask(v134, "__blockUnlockThread")
		cancelGuestBlockTask(v134, "BlockedThread")
		clearGuestBlockSlow(v134)
		restoreGuestBlockHitbox(v134)
		v134.Blocking = nil
		setGuestParryWindow(v134, false)
		v134:DisableAbilities("GuestReworkBlock", false)
	end

	if l_RunService_0:IsServer() then
		return
	end

	if v134.Player == game.Players.LocalPlayer then
		v6:RemoveConnection(v134.Player.Name .. "1337ReworkParryStop", "REMOTE_EVENT")
		v6:RemoveConnection(
			v134.Player.Name .. "1337ReworkBlockBroken",
			"REMOTE_EVENT"
		)
	end

	if v134.__parryTrove then
		v134.__parryTrove:Destroy()
		v134.__parryTrove = nil
	end

	v6:RemoveConnection(
		("%*On1337ChargeHit"):format(v134.Player.Name),
		"REMOTE_EVENT"
	)
end

return v2
end)()
local player=instance("Player");player.Name="GuestPlayer";player.Character=victim
function playerService:GetPlayerFromCharacter(rig)if rig==victim then return player end end
victim.Humanoid=hum;victim.PrimaryPart.AssemblyLinearVelocity={Y=0}
creator.PrimaryPart.AssemblyLinearVelocity={Y=0}
local actor={Player=player,Rig=victim,Behavior=Guest,Config={BlockDuration=1,ResistanceLevel=5,SlownessDuration=1.75,FailedBlockAbilityLockout=2,Sounds={},BlockOverhealCap=30,BlockOverhealGain=10,KillerSlownessPercent=70,KillerSlownessDuration=1,BlockSpeedLevel=1,BlockSpeedDuration=2,ParryWindupTime=.4,PunchWindupTime=.6,ParryDashForce=80,PunchDashForce=40,PunchDebuffDuration=2,ParryDamage=35,PunchDamage=25,ParryKnockback=0,PunchKnockback=0,ParryStunTime=2},AbilityDisablers={}}
function actor:GetPivot()return victim.PrimaryPart.CFrame end
function actor:DisableAbilities(key,active)self.AbilityDisablers[key]=active end
function actor:SetCooldownOf()end
actors.CurrentActors[player]=actor

victim.Name="Guest1337"
function run:IsRunning()return true end
function playerService:GetPlayers()return {player}end
local function event()
 local entries={}
 return {Connect=function(_,fn)table.insert(entries,fn);return {Disconnect=function()end}end,Fire=function()for _,fn in entries do fn()end end}
end
local previousNew=Instance.new
local diagnosticOwner
function Instance.new(class)
 local object=previousNew(class)
 if class=="Folder"then diagnosticOwner=object;object.Destroying=event();function object:Destroy()self.Destroying:Fire();self.Parent=nil end end
 return object
end
local oldFind=workspace.FindFirstChild
function workspace:FindFirstChild(name)if name=="GuestBlockDiagnostic"then return diagnosticOwner and diagnosticOwner.Parent==self and diagnosticOwner or nil end;return oldFind(self,name)end
local beforeCreate=Hitboxes.CreateHitbox
local beforeHit=Guest.OnHit
local function installProbe()
local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play, spawn as Guest, and run in the SERVER Command Bar.")
local Players=game:GetService("Players")
local Modules=game:GetService("ReplicatedStorage").Modules
local Actors=require(Modules.Actors)
local Hitboxes=require(Modules.Hitboxes)
local old=workspace:FindFirstChild("GuestBlockDiagnostic")
if old then old:Destroy()end
local owner=Instance.new("Folder");owner.Name="GuestBlockDiagnostic";owner.Parent=workspace
local active=true
local restorers={}
local wrappedBehaviors={}
local function name(object)return object and tostring(object)or "nil"end
local function source(callback)return type(callback)=="function"and debug.info(callback,"s")or "missing"end
local function actorFor(rig)
 for _,actor in pairs(Actors.CurrentActors)do if actor.Rig==rig then return actor end end
end
local function isGuest(rig)
 return rig and(tostring(rig:GetAttribute("ActorDisplayName")or rig.Name):lower():find("guest",1,true)~=nil)
end
local function snapshot(rig,actor)
 local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 local remaining=rig and rig:GetAttribute("GuestReworkParryUntil")
 return string.format("health=%s blocking=%s blocked=%s lock=%s parryRemaining=%.3f",tostring(hum and hum.Health),tostring(actor and actor.Blocking),tostring(actor and actor.Blocked),tostring(actor and actor.AbilityDisablers and actor.AbilityDisablers.GuestReworkBlock),type(remaining)=="number"and math.max(0,remaining-workspace:GetServerTimeNow())or 0)
end
local function attach(actor)
 local behavior=actor and actor.Behavior
 if not behavior or wrappedBehaviors[behavior]or type(behavior.OnHit)~="function"then return end
 local original=behavior.OnHit
 local wrapper
 wrapper=function(self,victim,hit,damage,...)
  if active then print("[Guest block trace] OnHit BEFORE",name(victim.Rig),"ability="..tostring(hit and hit.AbilityType),"projectile="..tostring(hit and hit.IsProjectile),snapshot(victim.Rig,victim))end
  local results=table.pack(original(self,victim,hit,damage,...))
  if active then print("[Guest block trace] OnHit AFTER","result="..tostring(results[1]),snapshot(victim.Rig,victim))end
  return table.unpack(results,1,results.n)
 end
 wrappedBehaviors[behavior]=true;behavior.OnHit=wrapper
 table.insert(restorers,function()if behavior.OnHit==wrapper then behavior.OnHit=original end end)
 print("[Guest block trace] Watching",name(actor.Rig),"OnHit source="..source(original))
end
local count=0
for _,actor in pairs(Actors.CurrentActors)do count+=1;if isGuest(actor.Rig)then attach(actor)end end
print("[Guest block trace] Registry count="..count,"Hitboxes source="..source(Hitboxes.CreateHitbox))
for _,player in Players:GetPlayers()do
 local rig=player.Character
 if isGuest(rig)then local actor=actorFor(rig);print("[Guest block trace] Player",player.Name,"registered="..tostring(actor~=nil),snapshot(rig,actor))end
end
local originalCreate=Hitboxes.CreateHitbox
local wrappedCreate
wrappedCreate=function(self,creator,params,...)
 if not active then return originalCreate(self,creator,params,...)end
 local copy=table.clone(params or {})
 local callbacks=table.clone(copy.Connections or {})
 local oldAbsolute=callbacks.HitAbsolute
 callbacks.HitAbsolute=function(victim,...)
  if isGuest(victim)then
   local actor=actorFor(victim);attach(actor)
   print("[Guest block trace] CONTACT","creator="..name(creator),"ability="..tostring(copy.AbilityType),"projectile="..tostring(copy.IsProjectile),"registered="..tostring(actor~=nil),snapshot(victim,actor))
   task.defer(function()if active then print("[Guest block trace] SETTLED",snapshot(victim,actor))end end)
  end
  if oldAbsolute then return oldAbsolute(victim,...)end
 end
 copy.Connections=callbacks
 local state=originalCreate(self,creator,copy,...)
 local rig=typeof(creator)=="Instance"and(creator:IsA("Model")and creator or creator:IsA("Player")and creator.Character)
 if rig and rig:GetAttribute("GuestBlockTestBot")then print("[Guest block trace] BOT PACKET","move="..tostring(rig:GetAttribute("LastAttack")),"ability="..tostring(state and state.AbilityType),"projectile="..tostring(state and state.IsProjectile))end
 return state
end
Hitboxes.CreateHitbox=wrappedCreate
table.insert(restorers,function()if Hitboxes.CreateHitbox==wrappedCreate then Hitboxes.CreateHitbox=originalCreate end end)
local function cleanup()
 if not active then return end
 active=false
 for _,restore in restorers do restore()end
 print("[Guest block trace] Removed; original callbacks restored.")
end
owner.Destroying:Connect(cleanup)
task.delay(45,function()if active then cleanup();owner:Destroy()end end)
print("[Guest block trace] Active for 45s. Block one M1 and one Behead, then copy the lines starting [Guest block trace]. Delete Workspace.GuestBlockDiagnostic to stop early.")

end
installProbe();assert(Hitboxes.CreateHitbox~=beforeCreate and Guest.OnHit~=beforeHit)
Guest.Abilities.Block.Callback(actor)
Hitboxes:CreateHitbox(creator,{AbilityType="AltAbility1",IsProjectile=false,Damage=25,CastPoint=false})
print("Behead",hum.Health,actor.Blocked,actor.Blocking)
assert(hum.Health==85 and not actor.Blocked and not actor.Blocking)
hum.Health=100;Guest.Abilities.Block.Callback(actor)
Hitboxes:CreateHitbox(creator,{AbilityType="MainAbility",IsProjectile=false,Damage=20,CastPoint=false})
print("M1",hum.Health,actor.Blocked,actor.Blocking)
assert(actor.Blocked==true and hum.Health==100)
scan=creator.PrimaryPart
local result=Guest.Abilities.Punch.Callback(actor)
print("Parry result",result)
assert(result==true)
for _,timer in table.clone(delayed)do if timer.duration==.4 and not timer.cancelled then timer.callback()end end
print("Parry hit",creator:GetAttribute("TimesHit"))
assert(creator:GetAttribute("TimesHit")==1)
print("PASS integrated Guest/Hitboxes baseline")

for _,timer in delayed do if timer.duration==45 then timer.callback()end end
assert(Hitboxes.CreateHitbox==beforeCreate and Guest.OnHit==beforeHit)
installProbe();assert(Hitboxes.CreateHitbox~=beforeCreate);diagnosticOwner:Destroy()
assert(Hitboxes.CreateHitbox==beforeCreate and Guest.OnHit==beforeHit)
print("PASS diagnostic preserves integrated damage/parry behavior and restores both callbacks on timeout/controller deletion")
