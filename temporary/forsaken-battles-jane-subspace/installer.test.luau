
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
 local getter=game.GetService
 function game:GetService(name)if name=="RunService"then return {IsRunning=function()return false end}end;return getter(self,name)end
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
JaneDoe]========])or child(object,[========[
JaneDoe]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v1 = {
	["DisplayName"] = "Jane Doe",
	["Quote"] = "\"Do you still hold on to that fleeting light?\"",
	["Credits"] = "AlexisFunny, sayso_1230, SoyS3BASTIAN, OutIaw_Nova and AerelisVA",
	["RenderImage"] = "rbxassetid://71544296474381",
	["Price"] =67,
	["Class"] = "Sentinel",
	["Locked"] = true,
	["DisplayPrice"] = true,
	["LockedText"] = "Unlock after completing Jane Doe\'s Quests in the Basement. (Found on the side of the Cabin)",
	["Health"] = 60,
	["Speed"] = 12,
	["SilencedTag"] = "JaneDoeSilenced",
	["UI"] = {
		["BaseHealth"] = script.UI.Health,
		["CrystalHeart"] = script.UI.CrystalHeart,
		["CrystallizedBar"] = script.UI.Crystallized
	},
	["Shatterpoint"] = {
		["Max"] = 30,
		["Start"] = 20,
		["DamageMult"] = 0.6,
		["BrokenTime"] = 40
	},
	["Crystal"] = {
		["Damage"] = 0,
		["EquipCooldown"] = 2,
		["AbilityDebounce"] = 0.05,
		["ChannelTime"] = 0.2,
		["DissonanceDuration"] = 10,
		["MaximumHoldTime"] = 2,
		["CrystalChargeVFX"] = script.VFX.Charge,
		["CrystalExplosionVFX"] = script.VFX.Explosion,
		["SpeedMult"] = 0.9,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.5,
		["ProjectileLifetime"] = 6.5,
		["SurvivorHighlightTime"] = 3,
		["KillerHighlightTime"] = 3,
		["SelfHighlightTime"] = 3,
		["SurvivorBuffs"] = {
			["Purified"] = {
				["Level"] = 1,
				["Duration"] = 3
			}
		},
		["SurvivorHeal"] = 0,
		["StatusMaxDuration"] = 30,
		["StatusAddDuration"] = 30,
		["StatusMaxLevel"] = 3,
		["HitKillerRecharge"] = 3,
		["HitSurvivorRecharge"] = 2,
		["AxeDebounce"] = 8,
		["Endlag"] = 0.15,
		["CrystalTemplateSurvivor"] = script.CrystalTemplateSurvivor,
		["CrystalTemplateKiller"] = script.CrystalTemplateKiller,
		["ChargeUI"] = script.ChargeDisplay,
		["ChargeVFX"] = script.AimIndicator,
		["MinSpeed"] = 35,
		["MaxSpeed"] = 250,
		["MinSplash"] = 6,
		["MaxSplash"] = 10,
		["MinChargeTime"] = 0.25,
		["MaxChargeTime"] = 2,
		["ChargeSpeedMult"] = 0.75,
		["ProjectileArc"] = 40
	},
	["Axe"] = {
		["Damage"] = 25,
		["DamageWife"] = 10,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.25,
		["DashSpeed"] = 90,
		["DashLength"] = 0.25,
		["EndlagMiss"] = 1.2,
		["EndlagHit"] = 0.6,
		["EndlagSlowness"] = 0.75,
		["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		},
		["NoResonanceStatuses"] = {
			["Helpless"] = {
				["Duration"] = 2
			},
			["Slowness"] = {
				["Duration"] = 2,
				["Level"] = 2
			}
		},
		["ResonanceStatuses"] = {
			["Stunned"] = {
				["Duration"] = 1.5
			}
		},
		["StunStackPenalty"] = 0.125
	},
	["Expressions"] = {
		["Happy"] = "rbxassetid://125960986904591",
		["Default"] = "rbxassetid://98066770740677",
		["Hurt"] = "rbxassetid://116237039880946",
		["Injured"] = "rbxassetid://130362664593971",
		["Dead"] = "rbxassetid://101586579828855",
		["Drinking"] = "rbxassetid://130133276094543",
		["Focus"] = "rbxassetid://73118711618481",
		["Sad"] = "rbxassetid://117148619091006"
	},
	["Follower"] = {
		["InitialDistance"] = 10,
		["MaintainDistance"] = 60,
		["FootstepDistance"] = 3.5,
		["FootstepTemplate"] = script.Footstep,
		["FootstepSpeed"] = 1.05,
		["FootstepAccel"] = 0.1,
		["FootstepDecay"] = 0.5,
		["FootstepFadeSpeed"] = 1.65,
		["FootstepMaxTransparency"] = 0.65,
		["FootstepLifetime"] = 15,
		["FootstepDisappearLifetime"] = 25,
		["FootstepColor"] = {
			["Survivalist"] = Color3.new(1, 0.968627, 0),
			["Sentinel"] = Color3.new(0.72549, 0, 0),
			["Support"] = Color3.new(0.313725, 1, 0.239216)
		}
	},
	["Animations"] = {
		["Axe"] = "rbxassetid://132256099401529",
		["CrystalThrowCharge"] = "rbxassetid://135345787924593",
		["CrystalThrow"] = "rbxassetid://91081703577244"
	},
	["Sounds"] = {
		["Draw"] = "rbxassetid://76379715457515",
		["Swing"] = "rbxassetid://94765556012798",
		["ResonanceStun1"] = "rbxassetid://76527717477593",
		["ResonanceStun2"] = "rbxassetid://128075551540549",
		["ResonanceStun3"] = "rbxassetid://138198711606556",
		["DefaultHit"] = "rbxassetid://126964476237069",
		["CrystalWindup"] = {
			["SoundId"] = "rbxassetid://125731634464518",
			["Volume"] = 0.65
		},
		["CrystalAmbience"] = "rbxassetid://107491091905317",
		["CrystalFire"] = "rbxassetid://112743771083364",
		["CrystalHitKiller"] = "rbxassetid://71755198326416",
		["CrystalImpact"] = "rbxassetid://73534888421649",
		["CrystalNotif"] = {
			["SoundId"] = "rbxassetid://85295518950172",
			["RollOffMaxDistance"] = 500,
			["RollOffMode"] = Enum.RollOffMode.Linear,
			["Volume"] = 0.35
		},
		["ShatterDamagedSmall"] = {
			"rbxassetid://125363726771347",
			"rbxassetid://117185916499584",
			"rbxassetid://112842587714571",
			"rbxassetid://107110968189406"
		},
		["ShatterDamagedBig"] = {
			"rbxassetid://125164254852943",
			"rbxassetid://119983604247211",
			"rbxassetid://132013114416132",
			"rbxassetid://121822577999863"
		},
		["ShatterBroken"] = "rbxassetid://123194398104143",
		["ShatterRepair"] = "rbxassetid://77687944468796",
		["ShatterCharge"] = "rbxassetid://106523875468227"
	},
	["TextInteractions"] = {
		["Requests"] = {
			["ElliotPizza"] = {
				"Elliot, do you still have a pizza slice?",
				"Excuse me, how many more slices do you have?",
				"I.. need some help, could you spare a slice?",
				"You are far stronger than you think, no matter what happens.",
				"May you hand me a slice?"
			},
			["BuildermanSentry"] = {
				"... A sentry is needed here.",
				"Help the others and place down a sentry.",
				"You need to place a sentry here, Builderman.",
				"Instead of standing there, set up your sentry.",
				"Your assistance is needed, so put down a sentry and help."
			},
			["BuildermanDispenser"] = {
				"We need a dispenser here, Builderman.",
				"Place your Dispenser. Hurry.",
				"You\226\128\153re needed, Builderman. Put down a Dispenser.",
				"A Dispenser is needed here. Do your part.",
				"Stop standing there and place your Dispenser"
			},
			["DusekkarProtection"] = {
				"Dusekkar, your magic would be helpful here.",
				"Can you cast your shield on me? That would be appreciated.",
				"Your force field would be useful here.",
				"I need your assistance, Dusekkar, cast your shield.",
				"Dusekkar, using your force field would be a great help. "
			},
			["HemmorhageAsk"] = {
				"Ha... My wounds need tending to... could you help?",
				"I can\'t wrap this... I could use some assistance here.",
				"Tch... I need some help with this deep wound.",
				"Hey, this wound is growing... can you help me with this?",
				"I\'ve done what I can for this wound... I need your help with it..."
			}
		},
		["Thanks"] = {
			["Regular"] = {
				"Thank you.",
				"I appreciate it.",
				"Stay aware.",
				"This means alot, Thanks.",
				"I\'ll remember this.",
				"I\'ll make it last."
			},
			["DusekkarProtection"] = {
				{
					"Dusekkar: The one who worried the most, ROBLOX\'s issues was something foremost.",
					"JaneDoe: ...",
					"JaneDoe: Of course I worried about ROBLOX.",
					"JaneDoe: Someone had to."
				},
				{ "Dusekkar: Stay sound, the killer is inbound.", "JaneDoe: Thanks." }
			},
			["BuildermanDispenser"] = {
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: I\'ll always be here for you, Jane.",
					"JaneDoe: Here for me? Where were you for the \226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136?!",
					"JaneDoe: What about Doombringer? How is he doing...?",
					"Builderman: He\'s... I... mh...",
					"JaneDoe: Focus."
				}
			},
			["BuildermanSentry"] = {
				{
					"JaneDoe: ...",
					"Builderman: Jane.., I\'ve been worried about you an-",
					"JaneDoe: No.",
					"JaneDoe: I am the last person you should be concerned with.",
					"Builderman: ... Ho- How have you been holding up?",
					"JaneDoe: ..."
				},
				{ "Builderman: There we go, all set up!", "JaneDoe: Tch..." },
				{ "JaneDoe: ...", "Builderman: N-no problem..." }
			}
		}
	}
}
v1.Information = {
	{
		["Separator"] = "GENERAL INFO"
	},
	{
		["Header"] = "JANE DOE",
		["Text"] = "A former tester for ROBLOX, one that was drowning in obsession and isolation. After gaining her ring, a reminder of who she is chasing after, Jane now has a new resolve. Utilizing the same corruption that once took <font color=\"rgb(248,217,109)\">Him</font> away, Jane is able to create openings for her hatchet from a distance and self-sustain through landing her abilities. \n"
	},
	{
		["Header"] = "STATS",
		["Text"] = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v1.Health or 100) .. ("Regular Speed: %*\n"):format(v1.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v1.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v1.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v1.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v1.StaminaGain or 20)
	},
	{
		["Separator"] = "PASSIVES"
	},
	{
		["Header"] = "DIGITAL FOOTPRINT",
		["Quote"] = "\226\128\156JANE DOE TURNED SCARY AFTER MARCH 18!\226\128\157 - Some Robloxian",
		["Text"] = "Jane Doe is able to see the footprints of the Killer.\n"
	},
	{
		["Header"] = "SHATTERPOINT",
		["Quote"] = "\"Throw everything you\226\128\153ve got at me, I\226\128\153ve got nothing to lose.\" - Jane",
		["Text"] = "Jane Doe has a unique health type that is unable to be healed by outside means, but has 40% damage reduction.\n" .. ("Jane Doe spawns with %* Shatterpoint HP and is able to restore it by landing her abilities, up to a maximum of %* Shatterpoint HP.\n"):format(v1.Shatterpoint.Start, v1.Shatterpoint.Max) .. ("If Jane Doe completely loses all of her Shatterpoint HP, <b>she is unable to restore it for %*s.</b>\n"):format(v1.Shatterpoint.BrokenTime) .. "For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.\n"
	},
	{
		["Separator"] = "ABILITIES"
	},
	{
		["Image"] = "rbxassetid://105915329809523",
		["Header"] = "CRYSTAL PITCH",
		["Quote"] = "\"The same corruption that had taken over <font color=\"rgb(248,217,109)\">Him</font>, was repurposed by me.\" - Jane",
		["Text"] = "Cooldown: 16s\n" .. ("Projectile Lifetime: %*s\n"):format(v1.Crystal.ProjectileLifetime) .. "Jane Doe takes out a crystal and pitches it, with the crystal exploding in a radius upon impact with a Killer or surface.\n" .. ("The crystal is initially a slow projectile with a heavy arc, but Jane Doe is able to empower the crystal by holding down the ability and charging it for up to %*s, which increases the speed and explosion radius of the crystal but slows Jane Doe by 30%% while charging.\n"):format(v1.Crystal.MaxChargeTime) .. ("If the crystal hits a survivor, they are granted <b>Purified I</b> for %*s and Jane Doe gains %* Shatterpoint HP.\n"):format(v1.Crystal.SurvivorBuffs.Purified.Duration, v1.Crystal.HitSurvivorRecharge) .. ("If the crystal hits the Killer, they are inflicted with a stack of <b>Resonance</b> and Jane Doe gains %* Shatterpoint HP while also revealing her aura to the Killer for %*s.\n"):format(v1.Crystal.HitKillerRecharge, v1.Crystal.SelfHighlightTime) .. "Hitting the Killer with the crystal from at least 110 studs away will inflict them with two stacks of <b>Resonance</b> instead of just one.\n" .. ("<b>Resonance</b> has a duration of %*s, and repeated applications of <b>Resonance</b> refresh the duration and increase the level of the status by 1, up to a maximum of <b>Resonance III</b>.\n"):format(v1.Crystal.StatusMaxDuration) .. ("<b>Resonance</b> is unable to be applied to the Killer if they are stunned, stun immune, or have had <b>Resonance</b> applied to them within the last %*s.\n"):format(v1.DissonanceDuration)
	},
	{
		["Image"] = "rbxassetid://132860556350463",
		["Header"] = "HATCHET",
		["Quote"] = "\"I wasn\'t going to sit idly, I need to finish this. No matter what.\"",
		["Text"] = "Cooldown: 35s \n" .. ("Damage: %* \n"):format(v1.Axe.Damage) .. ("Jane Doe will equip her Axe, gain <b>Resistance I</b> and after a %*s windup, lunge forward while swinging her Axe.\n"):format(v1.Axe.Windup) .. "If the Axe hits a Killer, it will apply <b>Helpless I</b> and <b>Slowness II</b> for 2s and restore 5 Shatterpoint HP.\n" .. "However, the effects of the Axe scale significantly depending on the amount of <b>Resonance</b> applied to the Killer.\n" .. "If the Killer has <b>Resonance I</b>, they will be Stunned for 2.5s, and Jane Doe will gain 10 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance II</b>, they will be Stunned for 3.5s, and Jane Doe will gain 20 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance III</b>, they will be Stunned for 4.5s, and Jane Doe will gain 30 Shatterpoint HP.\n" .. ("The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.\n"):format(v1.Axe.StunStackPenalty)
	}
}
return v1]========]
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
JaneDoe]========])or child(object,[========[
JaneDoe]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

require(game.ReplicatedStorage.GlobalTypes)
local v1 = {}
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("TweenService")
local v_u_5 = game:GetService("Players")
local v_u_6 = game:GetService("Debris")
game:GetService("Lighting")
game:GetService("CollectionService")
game:GetService("UserInputService")
local v_u_7 = require(v2.Modules.Misc.Shake)
local v_u_8 = require(v2.Modules.Sounds)
local v_u_9 = require(v2.Modules.Actors)
require(v2.Modules.Ragdolls)
require(v2.Modules.Schematics.Lighting)
local v_u_10 = require(v2.Modules.Util)
require(v2.Systems.Character.Game.Sprinting)
local v_u_11 = require(v2.Modules.Hitboxes)
local v_u_12 = require(v2.Modules.Misc.Maid)
local v_u_13 = require(v2.Modules.Statuses)
local v_u_14 = require(v2.Modules.Network)
local v_u_15 = require(v2.Modules.AchievementUtil)
local v_u_16 = require(v2.Modules.Projectiles)
local v_u_17 = RaycastParams.new()
v_u_17.FilterType = Enum.RaycastFilterType.Exclude
v_u_17.FilterDescendantsInstances = { workspace.Players }
v_u_17.CollisionGroup = "Survivors"
v_u_17.RespectCanCollide = true
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local v_u_18 = task.spawn
local v_u_19 = task.delay
local _ = coroutine.close
local v_u_20 = v_u_3:IsClient()
local v_u_21 = v_u_3:IsServer()
local v_u_22 = v_u_3:IsStudio()
TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)
local v_u_23
if v_u_20 then
	v_u_23 = v_u_5.LocalPlayer
else
	v_u_23 = v_u_20
end
if v_u_20 then
	local _ = workspace.CurrentCamera
end
local function v_u_43(p24, p25, p26, p27)
	local v28 = p27 ^ 2
	local v29 = p25 * p27
	local v30 = 0.5 * p24 * v28 + v29 + p26
	local v31 = v30 - (p24 * v28 + v29) / 3
	local v32 = (0.125 * p24 * v28 + 0.5 * v29 + p26 - 0.125 * (p26 + v30)) / 0.375 - v31
	local v33 = (v32 - p26).magnitude
	local v34 = (v31 - v30).magnitude
	local v35 = (p26 - v30).unit
	local v36 = (v32 - p26).unit
	local v37 = v36:Cross(v35).unit
	local v38 = (v31 - v30).unit
	local v39 = v38:Cross(v35).unit
	local v40 = v37:Cross(v36).unit
	local v41 = CFrame.new(p26.x, p26.y, p26.z, v36.x, v37.x, v40.x, v36.y, v37.y, v40.y, v36.z, v37.z, v40.z)
	local v42 = CFrame.new(v30.x, v30.y, v30.z, v38.x, v39.x, v40.x, v38.y, v39.y, v40.y, v38.z, v39.z, v40.z)
	return v33, -v34, v41, v42
end
local function v_u_62(p44, p45, p46, p47)
	-- upvalues: (copy) v_u_43
	local v48 = p46
	local v49 = {}
	local v50 = 5
	for v51 = 0.05, 5, 0.05 do
		local v52 = v51 ^ 2
		local v53 = p45 * v51
		local v54 = p44 * 0.5 * v52 + v53 + p46
		local v55 = v54.x
		local v56 = v54.y
		local v57 = v54.z
		local v58 = vector.create(v55, v56, v57)
		local v59 = v58 - v48
		local v60 = workspace:Raycast(v48, v59, p47)
		if v60 then
			v50 = v51 - 0.05 + (v60.Position - v48).Magnitude / v59.Magnitude * 0.05
			local v61 = v60.Position
			table.insert(v49, v61)
			break
		end
		table.insert(v49, v58)
		v48 = v58
	end
	return v49, v_u_43(p44, p45, p46, v50)
end
local function v_u_68(p_u_63, p64, p_u_65, ...)
	local v66, v67 = pcall(function(...)
		-- upvalues: (copy) p_u_65, (copy) p_u_63
		if p_u_65.Behavior[p_u_63] then
			return p_u_65.Behavior[p_u_63](p_u_65.Behavior, p_u_65, ...)
		end
	end, ...)
	if v66 then
		return v67
	end
	warn((("[%*]: Failed to call .%*() due to: %*"):format(p64, p_u_63, v67)))
end
local function v_u_73(p69, p70)
	-- upvalues: (copy) v_u_13
	for v71, v72 in pairs(p70) do
		v_u_13:ApplyStatus(p69, v71, v72)
	end
end
local function v_u_78(p74, p75, p76)
	-- upvalues: (copy) v_u_10, (copy) v_u_8
	if p74.Rig and (p74.Rig.Parent and p74.Rig.PrimaryPart) then
		local v77 = v_u_10:CopyTable(p76 or {
			["PlaybackSpeed"] = 0.975 + Random.new():NextNumber() * 0.04999999999999993,
			["Volume"] = 0.35
		})
		v77.Parent = p74.Rig.PrimaryPart
		return v_u_8:Play(p74.Config.Sounds[p75], v77)
	end
end
local function v_u_83(p79)
	-- upvalues: (copy) v_u_9
	local v80 = 0
	for _, v81 in pairs(v_u_9.CurrentActors) do
		local v82 = v81.Rig
		if v82 then
			v82 = v81.Rig:FindFirstChild("Humanoid")
		end
		if p79.ActorName == v81.ActorName and (v82 and v82.Health > 0) then
			v80 = v80 + 1
		end
	end
	return v80
end
local function v_u_89(p84, p85, p86, p87)
	-- upvalues: (copy) v_u_10, (copy) v_u_9
	local v88 = v_u_10:MergeTables({
		["Action"] = p87,
		["RewardType"] = p85
	}, p86 or {})
	v_u_9:IncrementActorStats(p84.Player, v88)
end
function v1.Created(_, p_u_90)
	-- upvalues: (copy) v_u_12, (copy) v_u_21, (copy) v_u_14, (copy) v_u_68, (copy) v_u_22, (copy) v_u_20, (copy) v_u_23, (copy) v_u_10, (copy) v_u_4, (copy) v_u_3, (copy) v_u_9, (copy) v_u_17, (copy) v_u_6
	p_u_90.Maid = v_u_12.new()
	p_u_90.Meta = {}
	p_u_90.Instances = {}
	p_u_90.State = {}
	p_u_90.NetworkConnections = {}
	p_u_90.ConnectionDictionary = {}
	p_u_90.State.Footsteps = {}
	p_u_90.State.TrackedFootsteps = {}
	p_u_90.State.IsCrystalEquipped = false
	p_u_90.State.CrystalMode = "Survivor"
	p_u_90.State.IsChargingCrystal = false
	p_u_90.State.KillerCrystalDisabled = false
	p_u_90.State.Shattered = false
	p_u_90.State.CrystalFullChargeTime = nil
	p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)
	p_u_90.Rig:SetAttribute("ShatterpointResistance", p_u_90.Config.Shatterpoint.DamageMult)
	p_u_90.Rig:AddTag(p_u_90.Config.SilencedTag)
	if v_u_21 then
		p_u_90.DisabledAbilities = {}
		p_u_90.State.CrystalStoppers = {}
		p_u_90.State.LastCrystalEquipped = 0
		p_u_90.State.ResonanceCooldowns = {}
		function p_u_90.PCallAllClients(_, p91, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireAllClientConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", p91, ...)
		end
		function p_u_90.PCallLocal(_, p92, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireClientConnection(p_u_90.Player, ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", p92, ...)
		end
		p_u_90.NetworkConnections.CrystalInput = { ("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p93, p94)
			-- upvalues: (copy) p_u_90, (ref) v_u_68, (ref) v_u_22
			if p93 == p_u_90.Player then
				if os.clock() - p_u_90.State.LastCrystalEquipped < p_u_90.Config.Crystal.ChannelTime then
					return
				elseif p94 > 1 or p94 < 0 then
					p93:Kick("Bloodbath is a 1.9-2.1 Extreme Demon mega-collaboration level hosted, verified and published by Riot on 12 August 2015.[1] Following its verification, it was initially placed at #1 on the Official Extreme and Insane Demon Records List (nowadays known as the Demonlist). Barely any other level would challenge this position for over a year until Sakupen Hell was released, marking the beginning of Bloodbath\'s descent in perceived difficulty. It is the second instalment of the community-designated \'Apocalyptic Trilogy\' of similarly-themed Extreme Demon levels, succeeding Cataclysm and preceding aftermath. A buffed and extended remake, Bloodlust, was verified by knobbelboy and released in 2.1.")
					return
				elseif p_u_90.State.IsCrystalEquipped then
					v_u_68("sv_OnCrystalFire", "JaneDoe/CrystalFire", p_u_90, p94)
				elseif v_u_22 then
					warn("[Jane Doe]: Where yo crystal at?")
				end
			else
				return
			end
		end)
	elseif v_u_20 then
		local v95 = p_u_90.Player == v_u_23
		p_u_90.NetworkConnections.PCallAllClients = { ("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p96, ...)
			-- upvalues: (ref) v_u_68, (copy) p_u_90
			v_u_68("cl_" .. p96, "JaneDoe", p_u_90, ...)
		end)
		if v95 then
			p_u_90.State.ShatterpointHP = p_u_90.Config.Shatterpoint.Max
			p_u_90.Cache.FootstepSpeed = v_u_10:CreateSpeedMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepBoost")
			p_u_90.Cache.FootstepFOV = v_u_10:CreateFOVMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepFOV")
			p_u_90.NetworkConnections.PCallLocal = { ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
			v_u_14:SetConnection(("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p97, ...)
				-- upvalues: (ref) v_u_68, (copy) p_u_90
				v_u_68("lcl_" .. p97, "JaneDoe", p_u_90, ...)
			end)
			local v_u_98 = v_u_23.PlayerGui
			local v_u_99 = nil
			local v_u_100 = nil
			local v_u_101 = nil
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (ref) v_u_99, (copy) p_u_90, (ref) v_u_100, (ref) v_u_101
				local v102 = v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_99 = p_u_90.Config.UI.CrystalHeart:Clone()
				v_u_99.Parent = v102.Bars.Health
				v_u_100 = p_u_90.Config.UI.CrystallizedBar:Clone()
				v_u_100.Parent = v102.Bars.Health
				v_u_101 = p_u_90.Config.UI.BaseHealth:Clone()
				v_u_101.Parent = v102.Bars.Health
			end)
			local v_u_103 = nil
			local v_u_104 = false
			local function v_u_115(p105)
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_101, (ref) v_u_103, (ref) v_u_4, (ref) v_u_104
				if v_u_98.TemporaryUI:FindFirstChild("PlayerInfo") then
					local v106 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health:FindFirstChild("Overheal")
					if v106 then
						if p105 then
							local v_u_107 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v_u_107 then
								return
							end
							v106.Position = UDim2.new(1, 0, -0.37, -4)
							local v108 = v_u_101
							local v109 = v_u_107.Health
							v108.Text = ("%*/%*"):format(math.floor(v109), v_u_107.MaxHealth)
							v_u_103 = v_u_107:GetPropertyChangedSignal("Health"):Connect(function()
								-- upvalues: (ref) v_u_101, (copy) v_u_107
								local v110 = v_u_101
								local v111 = v_u_107.Health
								v110.Text = ("%*/%*"):format(math.floor(v111), v_u_107.MaxHealth)
							end)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
							v_u_101.Position = UDim2.fromScale(0.9, -0.01)
							v_u_4:Create(v_u_101, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Position"] = UDim2.fromScale(1, -0.01),
								["TextTransparency"] = 0,
								["TextStrokeTransparency"] = 0
							}):Play()
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", true)
						else
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", nil)
							if v_u_103 then
								v_u_103:Disconnect()
								v_u_103 = nil
							end
							local v112 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
							if not v112 then
								return
							end
							local v113 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v113 then
								return
							end
							local v114 = v113.Health
							v112.Text = ("%*/%*"):format(math.floor(v114), v113.MaxHealth)
							v106.Position = UDim2.new(1, 0, 0.083, -4)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
						end
						v_u_104 = p105
					end
				else
					return
				end
			end
			local v_u_116 = 0
			local v_u_117 = false
			local v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
			local v_u_119 = NumberSequence.new(1)
			local function v_u_122()
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (ref) v_u_100, (copy) v_u_115, (ref) v_u_104
				local v120 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
				p_u_90.State.ShatterpointHP = v_u_118
				if v_u_118 <= 0 then
					v_u_117 = true
					v_u_116 = 0
					v120.TextColor3 = Color3.fromRGB(255, 111, 111)
					v120.Text = ("0/%*"):format(p_u_90.Config.Shatterpoint.Max)
					if v_u_100 then
						v_u_100.Visible = false
					end
					v_u_115(false)
				else
					if not v_u_104 then
						v_u_115(true)
					end
					if v_u_100 then
						v_u_100.Visible = true
					end
					v120.TextColor3 = Color3.fromRGB(221, 49, 172)
					local v121 = v_u_118
					v120.Text = ("%*/%*"):format(math.floor(v121), p_u_90.Config.Shatterpoint.Max)
				end
			end
			p_u_90.ConnectionDictionary.UpdateShatterpoint = p_u_90.Rig:GetAttributeChangedSignal("ShatterpointHP"):Connect(function()
				-- upvalues: (ref) v_u_118, (copy) p_u_90, (copy) v_u_122
				v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
				v_u_122()
			end)
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (copy) v_u_122
				v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_122()
			end)
			local v_u_123 = v_u_118 / p_u_90.Config.Shatterpoint.Max
			p_u_90.ConnectionDictionary.UpdateCrystalBar = v_u_3.Heartbeat:Connect(function(_)
				-- upvalues: (ref) v_u_123, (ref) v_u_118, (copy) p_u_90, (ref) v_u_100
				local v124 = v_u_123
				local v125 = v_u_118 / p_u_90.Config.Shatterpoint.Max
				v_u_123 = math.lerp(v124, v125, 0.2)
				local v126 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(v_u_123, 0),
					NumberSequenceKeypoint.new(v_u_123, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
				if v_u_100 and v_u_100.Bar then
					v_u_100.Bar.UIGradient.Transparency = v126
				end
			end)
			p_u_90.ConnectionDictionary.UpdateCooldown = v_u_3.Heartbeat:Connect(function(p127)
				-- upvalues: (ref) v_u_99, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (copy) v_u_119, (copy) p_u_90
				if v_u_99 then
					if v_u_118 > 0 then
						if v_u_117 then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						end
						return
					elseif v_u_117 then
						v_u_116 = v_u_116 + p127
						if v_u_116 >= p_u_90.Config.Shatterpoint.BrokenTime then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						else
							if not v_u_99.Cooldown.Visible then
								v_u_99.Cooldown.Visible = true
								v_u_99.Fill.CrystalHeart.UIGradient.Enabled = true
							end
							local v128 = v_u_99.Cooldown
							local v129 = p_u_90.Config.Shatterpoint.BrokenTime - v_u_116
							v128.Text = math.ceil(v129)
							local v130 = v_u_116 / p_u_90.Config.Shatterpoint.BrokenTime
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(v130, 0),
								NumberSequenceKeypoint.new(v130, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						end
					else
						return
					end
				else
					return
				end
			end)
			local v_u_131 = nil
			task.spawn(function()
				-- upvalues: (ref) v_u_23, (ref) v_u_131
				v_u_131 = v_u_23.PlayerGui.MainUI:WaitForChild("AbilityContainer"):WaitForChild("Axe")
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceUpdate = { "JaneDoeResonanceUpdate", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", function(p132, p133)
				-- upvalues: (ref) v_u_131, (copy) p_u_90
				if v_u_131 then
					local v_u_134 = p_u_90.Behavior.Abilities.Axe
					if v_u_134 then
						local function v_u_135()
							-- upvalues: (copy) v_u_134, (ref) v_u_131, (ref) p_u_90
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = 0
							if v_u_131 then
								v_u_131.Charges.Text = ""
								v_u_131.Charges.TextColor3 = Color3.new(1, 1, 1)
							end
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
								p_u_90._ResonanceExpireThread = nil
							end
						end
						if p132 <= 0 or p133 <= 0 then
							v_u_135()
						else
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = p133
							v_u_131.Charges.Text = ("Lv. %*"):format(p132)
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
							end
							p_u_90._ResonanceExpireThread = task.delay(p133, function()
								-- upvalues: (ref) p_u_90, (copy) v_u_135
								p_u_90._ResonanceExpireThread = nil
								v_u_135()
							end)
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							local v_u_136 = Color3.fromRGB(130, 220, 255)
							local v_u_137 = Color3.new(1, 1, 1)
							if v_u_131 then
								v_u_131.Charges.TextColor3 = v_u_136
							end
							local v_u_138 = os.clock()
							p_u_90._ResonanceFlashConnection = game:GetService("RunService").RenderStepped:Connect(function()
								-- upvalues: (copy) v_u_138, (ref) v_u_131, (copy) v_u_136, (copy) v_u_137, (ref) p_u_90
								local v139 = (os.clock() - v_u_138) / 1.5
								local v140 = math.clamp(v139, 0, 1)
								local v141 = v140 * v140 * (3 - v140 * 2)
								if v_u_131 then
									v_u_131.Charges.TextColor3 = v_u_136:Lerp(v_u_137, v141)
								end
								if v141 >= 1 then
									p_u_90._ResonanceFlashConnection:Disconnect()
									p_u_90._ResonanceFlashConnection = nil
								end
							end)
						end
					else
						return
					end
				else
					return
				end
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceCooldown = { "JaneDoeResonanceCooldown", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", function(p142)
				-- upvalues: (copy) p_u_90
				local v143 = p_u_90.Behavior.Abilities.Crystal
				if v143 then
					v143.CurrentRecharge = 0
					v143.ChargeDuration = p142
				end
			end)
			p_u_90.ConnectionDictionary.Footsteps = v_u_3.Heartbeat:Connect(function(p144)
				-- upvalues: (copy) p_u_90, (ref) v_u_9, (ref) v_u_17, (ref) v_u_4, (ref) v_u_68, (ref) v_u_6
				local v_u_145 = p_u_90.Config.Follower
				local v146 = game.Players.LocalPlayer.Character
				if v146 then
					v146:FindFirstChild("Humanoid")
				end
				if v146 and v146.Parent then
					local _ = v146.Parent.Name
				end
				for _, v147 in ipairs(workspace.Players.Killers:GetChildren()) do
					if not p_u_90.State.TrackedFootsteps[v147] then
						local v148 = v147.PrimaryPart
						local v149 = v147:FindFirstChild("Humanoid")
						if v148 and (v149 and v149.Health > 0) then
							local v150 = game.Players:GetPlayerFromCharacter(v147)
							if v150 then
								local _ = v_u_9.CurrentActors[v150]
							end
							p_u_90.State.TrackedFootsteps[v147] = {
								["LastFootstepPosition"] = v148.Position,
								["FootstepColor"] = Color3.new(1, 0, 0.0156863),
								["IsLeft"] = true
							}
						end
					end
				end
				for v151, v152 in pairs(p_u_90.State.TrackedFootsteps) do
					if v151 and (v151.Parent and (v151:FindFirstChild("Humanoid") and (v151.Humanoid.Health > 0 and v151.PrimaryPart))) then
						local v153 = v151.PrimaryPart
						if (v153.Position - v152.LastFootstepPosition).Magnitude >= v_u_145.FootstepDistance then
							local v154 = workspace:Raycast(v153.Position, Vector3.new(0, -5, 0), v_u_17)
							if v154 and v154.Instance then
								local v155 = v153.CFrame.RightVector * (v152.IsLeft and -0.6 or 0.6)
								local v_u_156 = v_u_145.FootstepTemplate:Clone()
								v_u_156.Name = "Footstep"
								v_u_156.Parent = workspace.Map.Ingame
								v_u_156.CFrame = CFrame.lookAt(v154.Position, v154.Position + v154.Normal, v153.CFrame.LookVector) * (v_u_145.FootprintOffset or CFrame.Angles(-1.5707963267948966, 0, 0)) + v155
								v_u_156.Color = v152.FootstepColor
								local v_u_157 = v_u_145.FootstepLifetime / v_u_145.FootstepFadeSpeed / 2
								local v158 = v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Color3.fromRGB(255, 200, 0),
									["Transparency"] = v_u_145.FootstepMaxTransparency * 0.4
								})
								v158.Completed:Connect(function()
									-- upvalues: (copy) v_u_156, (ref) v_u_4, (copy) v_u_157, (copy) v_u_145
									if v_u_156.Parent then
										v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
											["Color"] = Color3.fromRGB(90, 90, 95),
											["Transparency"] = v_u_145.FootstepMaxTransparency
										}):Play()
									end
								end)
								v158:Play()
								v_u_68("cl_DetailFootstep", "JaneDoe/Heartbeat", p_u_90, v_u_156, v152.FootstepColor)
								p_u_90.State.Footsteps[v_u_156] = os.clock()
								v_u_6:AddItem(v_u_156, v_u_145.FootstepDisappearLifetime)
							end
							v152.IsLeft = not v152.IsLeft
							v152.LastFootstepPosition = v151.PrimaryPart.Position
						end
					else
						v152[v151] = nil
					end
				end
				local v159 = false
				for v160, v161 in pairs(p_u_90.State.Footsteps) do
					if v160 and (v160.Parent and os.clock() - v161 <= v_u_145.FootstepLifetime) then
						if (p_u_90.Rig.PrimaryPart.Position - v160.Position).Magnitude < 5 then
							v159 = true
							break
						end
					else
						p_u_90.State.Footsteps[v160] = nil
					end
				end
				local v162 = p_u_90.Cache.FootstepSpeed.Value + (v159 and p144 and p144 or -p144 * v_u_145.FootstepDecay) * v_u_145.FootstepAccel
				local v163 = v_u_145.FootstepSpeed
				local v164 = math.clamp(v162, 1, v163)
				p_u_90.Cache.FootstepSpeed.Value = v164
				p_u_90.Cache.FootstepFOV.Value = v164
			end)
		end
	end
end
function v1.Destroyed(_, p165)
	-- upvalues: (copy) v_u_21, (copy) v_u_22, (copy) v_u_14
	p165.Maid:Destroy()
	local v166 = ("%* | Destroyed Maid!"):format(v_u_21 and "SERVER" or "CLIENT")
	if v_u_22 then
		warn((("[Jane Doe]: %*"):format(v166)))
	end
	for v167, v168 in p165.ConnectionDictionary do
		local v169 = ("%* | Disconnected connection: %*"):format(v_u_21 and "SERVER" or "CLIENT", v168)
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v169)))
		end
		v168:Disconnect()
		p165.ConnectionDictionary[v167] = nil
	end
	for v170, v171 in p165.NetworkConnections do
		local v172 = ("%* | Disconnected network connection: %*/%*"):format(v_u_21 and "SERVER" or "CLIENT", v171[2], v171[1])
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v172)))
		end
		v_u_14:RemoveConnection(v171[1], v171[2])
		p165.NetworkConnections[v170] = nil
	end
	if not v_u_21 then
	end
end
if v_u_21 then
	function v1.sv_OnCrystalImpact(_, p_u_173, p_u_174, p175, p_u_176)
		-- upvalues: (copy) v_u_11, (copy) v_u_13, (copy) v_u_14, (copy) v_u_10, (copy) v_u_15, (copy) v_u_78, (copy) v_u_89, (copy) v_u_73, (copy) v_u_6, (copy) v_u_68
		local v_u_177 = p_u_173.Config.Crystal
		local v_u_178 = { 0, 0 }
		local v_u_179 = 0
		local v_u_180 = false
		v_u_11:CreateHitbox(p_u_173.Player, {
			["Size"] = Vector3.new(1, 1, 1) * p175 * 2,
			["Damage"] = function(p181)
				-- upvalues: (copy) v_u_177
				local v182 = p181.Parent
				return tostring(v182) == "Survivors" and 0 or v_u_177.Damage
			end,
			["Shape"] = Enum.PartType.Ball,
			["Time"] = 0.01,
			["HitMultiple"] = true,
			["CFrame"] = CFrame.new(p_u_174),
			["FriendlyFire"] = true,
			["OnlyHitPlayers"] = true,
			["Connections"] = {
				["Hit"] = function(p183)
					-- upvalues: (copy) p_u_173, (copy) p_u_174, (copy) v_u_177, (ref) v_u_13, (ref) v_u_14, (ref) v_u_10, (ref) v_u_178, (ref) v_u_179, (ref) v_u_180, (copy) p_u_176, (ref) v_u_15, (ref) v_u_78, (ref) v_u_89, (ref) v_u_73, (ref) v_u_6
					local v184 = p183.Parent
					if tostring(v184) == "Killers" then
						local v185 = false
						local v186 = (p_u_173.Rig.PrimaryPart.Position - p_u_174).Magnitude
						local v187 = 1
						local v188 = v_u_177.StatusMaxDuration
						local v189 = v_u_13:PlayerHasStatus(p183, "Resonance")
						local v190 = p_u_173.Config.Crystal.DissonanceDuration
						if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end
						v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true
						if v189 then
							local v194 = v189.TimeRequired - v189.TimePast
							local v195 = v189.Level + 1
							local v196 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v195, 1, v196)
							local v197 = v194 + v_u_177.StatusAddDuration
							local v198 = v_u_177.StatusAddDuration
							local v199 = v_u_177.StatusMaxDuration
							v188 = math.clamp(v197, v198, v199)
						end
						if p_u_176 and v186 >= 110 then
							local v200 = v187 + 1
							local v201 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v200, 1, v201)
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeFootball")
						end
						if v185 then
							v_u_89(p_u_173, "Survivalist", {}, "Crystal failed to apply Resonance")
						else
							v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})
							v_u_78(p_u_173, "CrystalNotif", {
								["Parent"] = p183.PrimaryPart
							})
							v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", v187, v188)
							if p_u_176 then
								if v186 >= 110 then
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 5,
										["EXP"] = 10
									}, "Applied Resonance from far away as Jane Doe")
								else
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 3
									}, "Applied Resonance to Killer as Jane Doe")
								end
							else
								v_u_89(p_u_173, "Survivalist", {}, "Applied Resonance indirectly as Jane Doe")
							end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
					else
						v_u_178 = { v_u_178[1], v_u_178[2] + 1 }
						if v_u_178[2] == 1 then
							local v202 = v_u_179
							local v203 = string.format
							local v204 = v_u_177.HitSurvivorRecharge / v_u_178[2]
							v_u_179 = v202 + tonumber(v203("%.1f", v204))
						end
						if v_u_178[2] == 3 then
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeAbsolvement")
						end
						v_u_73(p183, v_u_177.SurvivorBuffs)
						v_u_10:Heal(p183.Humanoid, v_u_177.SurvivorHeal, p_u_173.Player)
						v_u_89(p_u_173, nil, {
							["Money"] = 1,
							["EXP"] = 2
						}, "Purified Survivor with Crystal")
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
						for _, v205 in ipairs(workspace.Players.Survivors:GetChildren()) do
							if v205 ~= p183 then
								v_u_10:RevealPlayerAuraTo(v205, p183, v_u_177.SurvivorHighlightTime)
							end
						end
					end
					local v206 = Instance.new("Part")
					v206.Anchored = true
					v206.CanCollide = false
					v206.CanQuery = false
					v206.CanTouch = false
					v206.Transparency = 1
					v206.Size = Vector3.new(1, 1, 1)
					v206.CFrame = CFrame.new(p_u_174)
					v206.Name = "ExplosionVFX"
					v206.Parent = workspace.Map.Ingame
					local v207 = p_u_173.Config.Crystal.CrystalExplosionVFX:Clone()
					v207.Parent = v206
					v_u_10:EmitParticles(v207)
					v_u_6:AddItem(v206, 1)
				end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))
	end
	function v1.sv_SwitchCrystalAppearance(_, p211, p212)
		local v213 = p211.Rig.Crystal.Crystal
		local v214
		if p212 == "Survivor" then
			v214 = Color3.fromRGB(4, 175, 236)
		else
			v214 = Color3.fromRGB(255, 0, 0)
		end
		v213.Color = v214
	end
	function v1.sv_SwitchCrystalMode(_, p215, p216)
		-- upvalues: (copy) v_u_68
		if p216 ~= p215.State.CrystalMode then
			p215.State.CrystalMode = p216
			v_u_68("sv_SwitchCrystalAppearance", "", p215, p216)
		end
	end
	function v1.sv_OnCrystalEquipped(_, p217)
		-- upvalues: (copy) v_u_78
		for _, v218 in p217.Rig.Crystal:GetChildren() do
			if v218:IsA("BasePart") and v218.Name ~= "Root" then
				v218.Transparency = 0
			end
		end
		p217.State.WindupSound = v_u_78(p217, "CrystalWindup")
		p217.Config.Crystal.CrystalChargeVFX:Clone().Parent = p217.Rig.Crystal.PrimaryPart
	end
	function v1.sv_OnCrystalUnequipped(_, p219)
		for _, v220 in p219.Rig.Crystal:GetChildren() do
			if v220:IsA("BasePart") and v220.Name ~= "Root" then
				v220.Transparency = 1
			end
		end
		p219.Rig.Crystal.PrimaryPart:ClearAllChildren()
		if p219.State.WindupSound and p219.State.WindupSound.Parent then
			p219.State.WindupSound:Stop()
			p219.State.WindupSound:Destroy()
			p219.State.WindupSound = nil
		end
	end
	function v1.sv_OnCrystalFire(_, p_u_221, p222)
		-- upvalues: (copy) v_u_68, (copy) v_u_19, (copy) v_u_78, (copy) v_u_14, (copy) v_u_10, (copy) v_u_8, (copy) v_u_5, (copy) v_u_16
		if typeof(p222) == "number" then
			v_u_68("sv_OnCrystalUnequipped", "why is this even here", p_u_221)
			p_u_221:PCallLocal("OnCrystalFire")
			local v223 = p_u_221.Config.Crystal
			local v224 = p_u_221.State.CrystalMode
			p_u_221.State.IsCrystalEquipped = false
			p_u_221.AbilitiesDisabled = true
			v_u_19(v223.Endlag, function()
				-- upvalues: (copy) p_u_221
				p_u_221.AbilitiesDisabled = false
				p_u_221.DisabledAbilities.Axe = nil
			end)
			v_u_78(p_u_221, "CrystalFire")
			p_u_221:SetCooldownOf("Crystal", 16)
			local _ = (p_u_221.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
			local v225
			if p_u_221.Player:GetAttribute("Device") == "Mobile" then
				local v226 = v_u_14:FireClientConnection(p_u_221.Player, "GetCameraCF", "REMOTE_FUNCTION")
				v225 = p_u_221.Rig.PrimaryPart.CFrame.Position + v226.LookVector + v226.UpVector / 3
			else
				v225 = v_u_10:GetPlayerMousePosition(p_u_221.Player)
			end
			local v227 = CFrame.lookAt(p_u_221.Rig.PrimaryPart.Position, v225) * CFrame.new(0, 0, -500)
			local v228 = p_u_221.Rig.PrimaryPart
			local v229 = v223.MinSpeed
			local v230 = v223.MaxSpeed
			local v231 = math.lerp(v229, v230, p222)
			local v232 = v223.MinSplash
			local v233 = v223.MaxSplash
			local v_u_234 = math.lerp(v232, v233, p222)
			local v235 = v223[("CrystalTemplate%*"):format(v224)]:Clone()
			v235.Name = "CrystalProjectile"
			for _, v236 in v235:GetDescendants() do
				if v236:IsA("BasePart") then
					v236.Anchored = true
					v236.CanCollide = false
					v236.CanQuery = false
					v236.CanTouch = false
					if not v236:GetAttribute("IgnoreTransparency") then
						v236.Transparency = 0
					end
				end
			end
			local v237 = v228.CFrame
			local v238 = (p_u_221.Rig.Humanoid.HipHeight + v228.Size.Y / 2) / 2
			local v_u_239 = v237 + Vector3.new(0, v238, 0)
			local v240 = (v227.Position - v_u_239.Position).Unit * v231
			v_u_8:Play(p_u_221.Config.Sounds.CrystalAmbience, {
				["Parent"] = v235.PrimaryPart,
				["Looped"] = true
			})
			local v241 = {
				["Size"] = Vector3.new(4, 4, 4),
				["Damage"] = 0,
				["Time"] = v223.ProjectileLifetime,
				["HitMultiple"] = false,
				["Knockback"] = 0,
				["OnlyHitPlayers"] = true,
				["Connections"] = {}
			}
			local v242 = math.random(-36, 36)
			local v243 = math.random(-36, 36)
			local v244 = math.random
			local v245 = vector.create(v242, v243, v244(-36, 36))
			local v246 = RaycastParams.new()
			v246.RespectCanCollide = true
			v246.CollisionGroup = "Killers"
			v246.FilterType = Enum.RaycastFilterType.Exclude
			v246.FilterDescendantsInstances = { workspace.Players }
			local v253 = {
				["Owner"] = p_u_221.Player,
				["HitboxConfig"] = v241,
				["Lifetime"] = v223.ProjectileLifetime,
				["InitialCFrame"] = v_u_239,
				["InitialVelocity"] = v240,
				["Gravity"] = -v223.ProjectileArc,
				["Model"] = v235,
				["CastParams"] = v246,
				["Callbacks"] = {
					["HitOther"] = function(p247)
						-- upvalues: (copy) v_u_239, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234
						local v248 = p247.PreviousCFrame.Position or v_u_239.Position
						v_u_78(p_u_221, "CrystalImpact", {
							["Position"] = v248
						})
						v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v248, v_u_234, false)
						p247:Destroy()
					end,
					["HitHuman"] = function(p249, p250)
						-- upvalues: (copy) v_u_239, (ref) v_u_10, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234, (ref) v_u_5
						local v251 = p249.PreviousCFrame.Position or v_u_239.Position
						if v_u_10:GetEntityType(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalHitKiller", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalNotif", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, p250.PrimaryPart.Position, v_u_234, true)
							p249:Destroy()
						elseif not v_u_5:GetPlayerFromCharacter(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Position"] = v251
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v251, v_u_234, false)
							p249:Destroy()
						end
					end,
					["Validate"] = function(_, p252)
						if p252 then
							p252 = p252.Instance
						end
						return (not p252 or p252.Transparency <= 0.9) and true or false
					end
				}
			}
			local v254 = {}
			local v255 = {
				["Rotation"] = {
					["rotation"] = v245
				}
			}
			v254.OnHeartbeat = v255
			v253.ClientCallbackData = v254
			v_u_16.new(v253):Launch()
		end
	end
	function v1.sv_ToggleCrystalEnabled(_, p256, p257, p258)
		-- upvalues: (copy) v_u_68
		p256.State.CrystalStoppers[p257] = not p258 and true or nil
		local v259 = 0
		for _, v260 in pairs(p256.State.CrystalStoppers) do
			v259 = v259 + (v260 and 1 or 0)
		end
		local v261 = v259 > 0
		if p256.State.KillerCrystalDisabled ~= v261 then
			v_u_68("sv_SwitchCrystalMode", "JaneDoe/sv_ToggleCrystalEnabled", p256, "Survivor")
			p256.State.KillerCrystalDisabled = v261
		end
	end
	function v1.sv_ToggleAxeVisible(_, p262, p263)
		p262.Rig.Axe.Transparency = p263 and 0 or 1
		p262.Rig.BackAxe.Transparency = p263 and 1 or 0
	end
	function v1.sv_RepairCrystalShield(_, p264, _)
		-- upvalues: (copy) v_u_78
		v_u_78(p264, "ShatterRepair")
		p264:PCallLocal("OnCrystalHPRecharged")
		p264.State.Shattered = false
		p264.Rig:SetAttribute("ShatterpointHP", 5)
	end
	function v1.sv_RestoreCrystalHP(_, p265, p266)
		-- upvalues: (copy) v_u_78
		if p265.State.Shattered then
			return
		elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then
			return
		elseif p266 > 0 then
			local v267 = p265.Config.Shatterpoint
			local v268 = p265.Rig:GetAttribute("ShatterpointHP")
			local v269 = v268 + p266
			local v270 = v267.Max
			local v271 = math.clamp(v269, 0, v270)
			if v268 < v271 then
				v_u_78(p265, "ShatterCharge")
			end
			p265.Rig:SetAttribute("ShatterpointHP", v271)
		end
	end
	function v1.sv_DamageCrystalHP(_, p_u_272, p273)
		-- upvalues: (copy) v_u_78, (copy) v_u_19, (copy) v_u_68
		if p_u_272.State.Shattered then
			if (p_u_272.Rig:GetAttribute("ShatterpointHP") or 0) > 0 then
				p_u_272.Rig:SetAttribute("ShatterpointHP", 0)
			end
		else
			local v274 = p_u_272.Config.Shatterpoint
			local v275 = p_u_272.Rig:GetAttribute("ShatterpointHP") - p273
			local v276 = v274.Max
			local v277 = math.clamp(v275, 0, v276)
			v_u_78(p_u_272, "ShatterDamaged" .. (p273 > 6 and "Big" or "Small"))
			if v277 <= 0 then
				v_u_78(p_u_272, "ShatterBroken")
				p_u_272:SetCooldownOf("Shatterpoint", v274.BrokenTime)
				p_u_272:PCallLocal("OnCrystalHPBroken")
				p_u_272.State.Shattered = true
				if p_u_272.ShatterpointThread then
					task.cancel(p_u_272.ShatterpointThread)
				end
				p_u_272.ShatterpointThread = v_u_19(v274.BrokenTime, function()
					-- upvalues: (ref) v_u_68, (copy) p_u_272
					v_u_68("sv_RepairCrystalShield", "lol", p_u_272)
				end)
			end
			p_u_272.Rig:SetAttribute("ShatterpointHP", v277)
		end
	end
elseif v_u_20 then
	function v1.lcl_OnCrystalHPBroken(_, p278)
		p278.State.Shattered = false
	end
	function v1.lcl_OnCrystalHPRecharged(_, p279)
		p279.State.Shattered = true
	end
	function v1.lcl_createCrystalIndicator(_, p280)
		if p280.Instances.CrystalIndicator then
			for _, v281 in p280.Instances.CrystalIndicator do
				v281:Destroy()
			end
			p280.Instances.CrystalIndicator = nil
		end
		local v282 = Instance.new("Attachment")
		local v283 = Instance.new("Attachment")
		local v284 = p280.Config.Crystal.ChargeVFX.Beam:Clone()
		local v285 = p280.Config.Crystal.ChargeVFX.EndPoint:Clone()
		v282.Position = Vector3.new(0, 0, 0)
		v283.Position = Vector3.new(0, 0, 0)
		v284.Attachment0 = v282
		v284.Attachment1 = v283
		v285.CFrame = p280.Rig.Crystal.PrimaryPart.CFrame
		v285.Transparency = 0.85
		v285.Size = Vector3.new(0, 0, 0)
		v282.Parent = p280.Rig.PrimaryPart
		v283.Parent = workspace.Terrain
		v284.Parent = workspace.Map.Ingame
		v285.Parent = workspace.Map.Ingame
		p280.Instances.CrystalIndicator = {}
		p280.Instances.CrystalIndicator.AttachmentStart = v282
		p280.Instances.CrystalIndicator.AttachmentEnd = v283
		p280.Instances.CrystalIndicator.Beam = v284
		p280.Instances.CrystalIndicator.Target = v285
		return p280.Instances.CrystalIndicator
	end
	function v1.destroyCrystalIndicator(_, p286)
		if p286.Instances.CrystalIndicator then
			for _, v287 in p286.Instances.CrystalIndicator do
				v287:Destroy()
			end
			p286.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalEquipped(_, _) end
	function v1.lcl_OnCrystalUnequipped(_, p288)
		local v289 = p288.ConnectionDictionary.CrystalIndicator
		if v289 then
			v289:Disconnect()
			p288.ConnectionDictionary.CrystalIndicator = nil
		end
		local v290 = p288.Instances.CrystalIndicator
		if v290 then
			for _, v291 in v290 do
				v291:Destroy()
			end
			p288.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalFire(_, p292)
		-- upvalues: (copy) v_u_10, (copy) v_u_68
		local _ = p292.Config.Crystal
		p292.State.IsCrystalEquipped = false
		v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", false)
		v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p292)
		p292.Animations.CrystalThrowCharge:Stop()
		p292.Animations.CrystalThrow:Play()
	end
	function v1.lcl_ToggleCrystalEnabled(_, _, p293)
		-- upvalues: (copy) v_u_10
		v_u_10:ToggleLockForAbilityIcon("Crystal", "CrystalDisablerGlobal", not p293)
	end
	function v1.lcl_OnAxeHit(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeMiss(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeChargeStart(_, _) end
end
local v294 = {}
local v348 = {
	["Name"] = "Crystal Pitch",
	["Icon"] = "rbxassetid://105915329809523",
	["LayoutOrder"] = 1,
	["KeybindType"] = "AltAbility1",
	["DeviceToFlavorText"] = {
		["Mobile"] = "[Hold]",
		["PC"] = "[Use Twice]",
		["Console"] = "[Use Twice]"
	},
	["DeviceToButtonType"] = {
		["Mobile"] = "Sensitive",
		["PC"] = "Toggle",
		["Console"] = "Toggle"
	},
	["Cooldown"] = 16,
	["Callback"] = function(p_u_295, p296)
		-- upvalues: (copy) v_u_21, (copy) v_u_68, (copy) v_u_20, (copy) v_u_10, (copy) v_u_18, (copy) v_u_7, (copy) v_u_4, (copy) v_u_14, (copy) v_u_62, (copy) v_u_3, (copy) v_u_6
		local v297
		if v_u_21 then
			v297 = not p_u_295.State.IsCrystalEquipped
		else
			v297 = p296
		end
		local v_u_298 = p_u_295.Config.Crystal
		if v_u_21 then
			if p_u_295.State.IsCrystalEquipped then
				return "Cancelled"
			end
			p_u_295.State.IsCrystalEquipped = v297
			p_u_295:SetCooldownOf("Crystal", 0)
			p_u_295.State.LastCrystalEquipped = os.clock()
			p_u_295.DisabledAbilities.Axe = true
			v_u_68(("sv_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/sv_CrystalCallback", p_u_295)
			return v297
		end
		if v_u_20 then
			if p296 == "Cancelled" or not v297 then
				return
			end
			p_u_295.State.IsCrystalEquipped = v297
			v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", v297)
			v_u_68(("lcl_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/CrystalEquip", p_u_295)
			if v297 then
				v_u_18(function()
					-- upvalues: (copy) v_u_298, (ref) v_u_10, (copy) p_u_295, (ref) v_u_68, (ref) v_u_7, (ref) v_u_4, (ref) v_u_14, (ref) v_u_62, (ref) v_u_3, (ref) v_u_6
					local v_u_299 = workspace.CurrentCamera
					local v300 = v_u_298.MinChargeTime
					local v301 = v_u_298.MaxChargeTime
					local v_u_302 = 0
					local v303 = 0
					local v304 = v300 / v301
					local v305 = false
					local v306 = os.clock()
					local v_u_307 = v_u_10:CreateSpeedMultiplier(p_u_295.Rig, 1, "JDCrystalCharging")
					local v_u_308 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalChargeFOV")
					local v309 = v_u_68("lcl_createCrystalIndicator", "CrystalPitch", p_u_295)
					local v310 = v_u_7.new()
					v310.FadeInTime = 2
					v310.Frequency = 0.15
					v310.Amplitude = 0.2
					v310.Sustain = true
					v310.PositionInfluence = Vector3.new(0.05, 0.05, 0.05)
					v310.RotationInfluence = Vector3.new(0.1, 0.1, 0.1)
					p_u_295.Maid:GiveTask(v310)
					v310:Start()
					p_u_295.Animations.CrystalThrowCharge:Play()
					local v311 = v_u_298.ChargeUI:Clone()
					local v312 = v311.Bar
					local v313 = v312.Percent
					v311.Parent = p_u_295.Player.PlayerGui.TemporaryUI
					local v_u_314 = v_u_299.CFrame
					v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value, function(p315, p316, _)
						-- upvalues: (ref) v_u_314, (copy) v_u_299, (ref) v_u_302
						v_u_314 = v_u_299.CFrame
						local v317 = v_u_302
						local v318 = math.min(v317, 0.75)
						local v319 = v_u_299
						v319.CFrame = v319.CFrame * (CFrame.new(p315) * CFrame.Angles(p316.X * v318, p316.Y * v318, p316.Z * v318))
					end)
					local v320 = v_u_302
					local v321 = v_u_314
					while p_u_295 and (p_u_295.State and p_u_295.State.IsCrystalEquipped) do
						if os.clock() - v306 > v_u_298.ChannelTime then
							v_u_302 = v320 + v303
							if not v305 then
								v_u_4:Create(v_u_307, TweenInfo.new(0.3), {
									["Value"] = v_u_298.ChargeSpeedMult
								}):Play()
								v305 = true
							end
							local v322 = v_u_302 / v301
							local v323 = math.clamp(v322, 0, 1)
							local v324 = v323 * 100
							v313.Text = ("%*%%"):format((math.floor(v324)))
							v312.ImageColor3 = Color3.new(1, 0, 0):Lerp(Color3.new(0, 1, 0), v323)
							v_u_308.Value = 1 - v323 * 0.04
							local v325 = p_u_295.HeldAbilities
							if v325 then
								v325 = p_u_295.HeldAbilities.Crystal
							end
							if v323 >= 1 and not p_u_295.State.CrystalFullChargeTime then
								p_u_295.State.CrystalFullChargeTime = os.clock()
							end
							local v326 = p_u_295.State.CrystalFullChargeTime and os.clock() - p_u_295.State.CrystalFullChargeTime or 0
							local v327 = v300 < v_u_302 and not v325
							if not v327 then
								if v323 >= 1 then
									v327 = p_u_295.Config.Crystal.MaximumHoldTime <= v326
								else
									v327 = false
								end
							end
							local v328 = v_u_302 / v301
							local v329 = v300 / v301
							v304 = math.clamp(v328, v329, 1)
							if v327 then
								v311:Destroy()
								v_u_10:CreateSpeedMultiplier(p_u_295.Rig, v_u_298.ChargeSpeedMult, "JDCrystalCharging", 1.5, true)
								v_u_14:FireServerConnection(("%*CrystalInput"):format(p_u_295.Player.Name), "REMOTE_EVENT", v304)
								p_u_295.State.CrystalFullChargeTime = nil
								break
							end
							v320 = v_u_302
						end
						local _ = (p_u_295.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
						local v330
						if p_u_295.Player:GetAttribute("Device") == "Mobile" then
							v330 = p_u_295.Rig.PrimaryPart.CFrame.Position + v_u_299.CFrame.LookVector + v_u_299.CFrame.UpVector / 3
						else
							v330 = v_u_10:GetPlayerMousePosition(p_u_295.Player)
						end
						local v331 = CFrame.lookAt(p_u_295.Rig.PrimaryPart.Position, v330) * CFrame.new(0, 0, -500)
						local v332 = p_u_295.Rig.PrimaryPart
						local v333 = v_u_298.MinSpeed
						local v334 = v_u_298.MaxSpeed
						local v335 = math.lerp(v333, v334, v304)
						local v336 = v332.CFrame
						local v337 = (p_u_295.Rig.Humanoid.HipHeight + v332.Size.Y / 2) / 2
						local v338 = v336 + Vector3.new(0, v337, 0)
						local v339 = (v331.Position - v338.Position).Unit * v335
						local v340 = v_u_298.ProjectileArc
						local v341 = RaycastParams.new()
						v341.RespectCanCollide = true
						v341.CollisionGroup = "Killers"
						v341.FilterType = Enum.RaycastFilterType.Exclude
						v341.FilterDescendantsInstances = workspace.Players:GetDescendants()
						local _, v342, v343, v344, v345 = v_u_62(Vector3.new(0, 1, 0) * -v340, v339, v338.Position, v341)
						if v309 and (v309.AttachmentStart and (v309.AttachmentEnd and v309.Beam)) then
							v309.Beam.CurveSize0 = v342
							v309.Beam.CurveSize1 = v343
							v309.AttachmentStart.CFrame = v309.AttachmentStart.Parent.CFrame:inverse() * v344
							v309.AttachmentEnd.CFrame = v309.AttachmentEnd.Parent.CFrame:inverse() * v345
							v309.Target:PivotTo(v345)
						end
						v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321
					end
					task.delay(0.5, function()
						-- upvalues: (copy) v_u_307, (ref) v_u_4, (ref) v_u_6
						if v_u_307 then
							v_u_4:Create(v_u_307, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
								["Value"] = 1
							}):Play()
							v_u_6:AddItem(v_u_307, 0.5)
						end
					end)
					v_u_68("lcl_destroyCrystalIndicator", "CrystalPitch", p_u_295)
					for _, v346 in p_u_295.Rig.PrimaryPart:GetChildren() do
						if v346:IsA("Sound") and v346.Name == "CrystalWindup" then
							v346:Stop()
							v346:Destroy()
						end
					end
					if typeof(v311) == "Instance" and v311.Parent then
						v311:Destroy()
					end
					if v310 then
						v310:Destroy()
						v_u_299.CFrame = v321
					end
					v_u_4:Create(v_u_308, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Value"] = 1
					}):Play()
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_308
						if v_u_308 and v_u_308.Parent then
							v_u_308:Destroy()
						end
					end)
					if v304 > 0.75 then
						task.delay(0.75, function()
							-- upvalues: (ref) v_u_10, (ref) p_u_295, (ref) v_u_4
							local v_u_347 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalThrowBump")
							v_u_4:Create(v_u_347, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Value"] = 1.03
							}):Play()
							task.delay(0.08, function()
								-- upvalues: (ref) v_u_4, (copy) v_u_347
								v_u_4:Create(v_u_347, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Value"] = 1
								}):Play()
								task.delay(0.22, function()
									-- upvalues: (ref) v_u_347
									if v_u_347 and v_u_347.Parent then
										v_u_347:Destroy()
									end
								end)
							end)
						end)
					end
					v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p_u_295)
				end)
			end
		end
	end
}
v294.Crystal = v348
v294.Axe = {
	["Name"] = "Hatchet",
	["Icon"] = "rbxassetid://132860556350463",
	["LayoutOrder"] = 2,
	["KeybindType"] = "AltAbility2",
	["Cooldown"] = 35,
	["CurrentRecharge"] = 0,
	["ChargeDuration"] = 0,
	["RechargeInverted"] = true,
	["Callback"] = function(p_u_349, _)
		-- upvalues: (copy) v_u_21, (copy) v_u_78, (copy) v_u_68, (copy) v_u_13, (copy) v_u_10, (copy) v_u_19, (copy) v_u_4, (copy) v_u_6, (copy) v_u_11, (copy) v_u_83, (copy) v_u_15, (copy) v_u_14, (copy) v_u_89, (copy) v_u_73, (copy) v_u_20
		local v_u_350 = p_u_349.Config.Axe
		if v_u_21 then
			p_u_349.AbilitiesDisabled = true
			v_u_78(p_u_349, "Draw")
			task.delay(0.4, function()
				-- upvalues: (ref) v_u_78, (copy) p_u_349
				v_u_78(p_u_349, "Swing")
			end)
			v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, true)
			v_u_13:ApplyStatus(p_u_349.Rig, "Resistance", {
				["Duration"] = v_u_350.Windup,
				["Level"] = 1
			})
			v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.WindupSpeed, "jdaw", v_u_350.Windup)
			v_u_19(v_u_350.Windup, function()
				-- upvalues: (copy) p_u_349, (ref) v_u_10, (copy) v_u_350, (ref) v_u_4, (ref) v_u_6, (ref) v_u_11, (ref) v_u_13, (ref) v_u_78, (ref) v_u_83, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_19
				p_u_349:PCallLocal("OnAxeChargeStart")
				local v_u_351 = false
				local v_u_352 = v_u_10:ApplyVelocity(p_u_349.Rig.PrimaryPart, v_u_350.DashSpeed)
				v_u_4:Create(v_u_352, TweenInfo.new(v_u_350.DashLength), {
					["LineVelocity"] = v_u_352.LineVelocity / 3
				}):Play()
				v_u_6:AddItem(v_u_352, v_u_350.DashLength)
				local v353 = v_u_11
				local v354 = p_u_349.Player
				local v362 = {
					["Size"] = Vector3.new(5, 7, 5),
					["CFrameOffset"] = CFrame.new(0, 0, -2.5),
					["Damage"] = function(p355)
						-- upvalues: (ref) v_u_350
						if p355.Name == "JohnDoe" then
							return v_u_350.DamageWife
						else
							return v_u_350.Damage
						end
					end,
					["Time"] = v_u_350.DashLength,
					["Knockback"] = 0,
					["HitMultiple"] = false,
					["Connections"] = {
						["Hit"] = function(p356)
							-- upvalues: (ref) v_u_13, (ref) v_u_78, (ref) p_u_349, (copy) v_u_352, (ref) v_u_351, (ref) v_u_83, (ref) v_u_350, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_10, (ref) v_u_19
							local v357 = v_u_13:PlayerHasStatus(p356, "Resonance")
							v_u_78(p_u_349, v357 and "ResonanceHit" or "DefaultHit")
							p_u_349:PCallLocal("OnAxeHit")
							v_u_352:Destroy()
							v_u_351 = true
							local v358 = 0
							if v357 and not p356:GetAttribute("StunnedDisabled") then
								v358 = v357.Level
								local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358
								if v358 == 3 then
									v_u_15:IncrementAchievementProgress(p_u_349.Player, "JaneDoeSuper3")
								end
								local v360 = { "ResonanceStun1", "ResonanceStun2", "ResonanceStun3" }
								if v360[v358] then
									v_u_78(p_u_349, v360[v358], {
										["Parent"] = p356.PrimaryPart
									})
								end
								v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})
								v_u_13:RemoveStatus(p356, "Resonance")
								v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", 0, 0)
								v_u_89(p_u_349, "Offensive", {
									["Money"] = 5
								}, "Hit Killer with Resonance as Jane Doe")
							else
								v_u_73(p356, v_u_350.NoResonanceStatuses)
								v_u_89(p_u_349, "Support", {
									["KillerChance"] = 0.25
								}, "Hit Killer with Hatchet as Jane Doe")
							end
							local v361 = v_u_350.HitRechargeLevels[v358 + 1]
							v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))
							v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagHit, true)
							v_u_19(v_u_350.EndlagHit, function()
								-- upvalues: (ref) p_u_349
								p_u_349.AbilitiesDisabled = false
							end)
						end,
						["Ended"] = function()
							-- upvalues: (ref) v_u_19, (ref) v_u_68, (ref) p_u_349, (ref) v_u_351, (ref) v_u_10, (ref) v_u_350
							v_u_19(0.3, function()
								-- upvalues: (ref) v_u_68, (ref) p_u_349
								v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, false)
							end)
							if not v_u_351 then
								p_u_349:PCallLocal("OnAxeMiss")
								v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagMiss, true)
								v_u_19(v_u_350.EndlagMiss, function()
									-- upvalues: (ref) p_u_349
									p_u_349.AbilitiesDisabled = false
								end)
							end
						end
					}
				}
				v353:CreateHitbox(v354, v362)
			end)
		elseif v_u_20 then
			p_u_349.Animations.Axe:Play()
			v_u_10:ToggleSprinting("JaneAxe", false)
		end
	end
}
v1.Abilities = v294
return v1]========]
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
JaneDoe]========])or child(object,[========[
JaneDoe]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v1 = {
	["DisplayName"] = "Jane Doe",
	["Quote"] = "\"Do you still hold on to that fleeting light?\"",
	["Credits"] = "AlexisFunny, sayso_1230, SoyS3BASTIAN, OutIaw_Nova and AerelisVA",
	["RenderImage"] = "rbxassetid://71544296474381",
	["Price"] = 1500,
	["Class"] = "Sentinel",
	["Locked"] = true,
	["DisplayPrice"] = true,
	["LockedText"] = "Unlock after completing Jane Doe\'s Quests in the Basement. (Found on the side of the Cabin)",
	["Health"] = 60,
	["Speed"] = 12,
	["SilencedTag"] = "JaneDoeSilenced",
	["UI"] = {
		["BaseHealth"] = script.UI.Health,
		["CrystalHeart"] = script.UI.CrystalHeart,
		["CrystallizedBar"] = script.UI.Crystallized
	},
	["Shatterpoint"] = {
		["Max"] = 30,
		["Start"] = 20,
		["DamageMult"] = 0.6,
		["BrokenTime"] = 40
	},
	["Crystal"] = {
		["Damage"] = 0,
		["EquipCooldown"] = 2,
		["AbilityDebounce"] = 0.05,
		["ChannelTime"] = 0.2,
		["DissonanceDuration"] = 10,
		["MaximumHoldTime"] = 2,
		["CrystalChargeVFX"] = script.VFX.Charge,
		["CrystalExplosionVFX"] = script.VFX.Explosion,
		["SpeedMult"] = 0.9,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.5,
		["ProjectileLifetime"] = 6.5,
		["SurvivorHighlightTime"] = 3,
		["KillerHighlightTime"] = 3,
		["SelfHighlightTime"] = 3,
		["SurvivorBuffs"] = {
			["Purified"] = {
				["Level"] = 1,
				["Duration"] = 3
			}
		},
		["SurvivorHeal"] = 0,
		["StatusMaxDuration"] = 30,
		["StatusAddDuration"] = 30,
		["StatusMaxLevel"] = 3,
		["HitKillerRecharge"] = 3,
		["HitSurvivorRecharge"] = 2,
		["AxeDebounce"] = 8,
		["Endlag"] = 0.15,
		["CrystalTemplateSurvivor"] = script.CrystalTemplateSurvivor,
		["CrystalTemplateKiller"] = script.CrystalTemplateKiller,
		["ChargeUI"] = script.ChargeDisplay,
		["ChargeVFX"] = script.AimIndicator,
		["MinSpeed"] = 35,
		["MaxSpeed"] = 250,
		["MinSplash"] = 6,
		["MaxSplash"] = 10,
		["MinChargeTime"] = 0.25,
		["MaxChargeTime"] = 2,
		["ChargeSpeedMult"] = 0.75,
		["ProjectileArc"] = 40
	},
	["Axe"] = {
		["Damage"] = 25,
		["DamageWife"] = 10,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.25,
		["DashSpeed"] = 90,
		["DashLength"] = 0.25,
		["EndlagMiss"] = 1.2,
		["EndlagHit"] = 0.6,
		["EndlagSlowness"] = 0.75,
		["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		},
		["NoResonanceStatuses"] = {
			["Helpless"] = {
				["Duration"] = 2
			},
			["Slowness"] = {
				["Duration"] = 2,
				["Level"] = 2
			}
		},
		["ResonanceStatuses"] = {
			["Stunned"] = {
				["Duration"] = 1.5
			}
		},
		["StunStackPenalty"] = 0.125
	},
	["Expressions"] = {
		["Happy"] = "rbxassetid://125960986904591",
		["Default"] = "rbxassetid://98066770740677",
		["Hurt"] = "rbxassetid://116237039880946",
		["Injured"] = "rbxassetid://130362664593971",
		["Dead"] = "rbxassetid://101586579828855",
		["Drinking"] = "rbxassetid://130133276094543",
		["Focus"] = "rbxassetid://73118711618481",
		["Sad"] = "rbxassetid://117148619091006"
	},
	["Follower"] = {
		["InitialDistance"] = 10,
		["MaintainDistance"] = 60,
		["FootstepDistance"] = 3.5,
		["FootstepTemplate"] = script.Footstep,
		["FootstepSpeed"] = 1.05,
		["FootstepAccel"] = 0.1,
		["FootstepDecay"] = 0.5,
		["FootstepFadeSpeed"] = 1.65,
		["FootstepMaxTransparency"] = 0.65,
		["FootstepLifetime"] = 15,
		["FootstepDisappearLifetime"] = 25,
		["FootstepColor"] = {
			["Survivalist"] = Color3.new(1, 0.968627, 0),
			["Sentinel"] = Color3.new(0.72549, 0, 0),
			["Support"] = Color3.new(0.313725, 1, 0.239216)
		}
	},
	["Animations"] = {
		["Axe"] = "rbxassetid://132256099401529",
		["CrystalThrowCharge"] = "rbxassetid://135345787924593",
		["CrystalThrow"] = "rbxassetid://91081703577244"
	},
	["Sounds"] = {
		["Draw"] = "rbxassetid://76379715457515",
		["Swing"] = "rbxassetid://94765556012798",
		["ResonanceStun1"] = "rbxassetid://76527717477593",
		["ResonanceStun2"] = "rbxassetid://128075551540549",
		["ResonanceStun3"] = "rbxassetid://138198711606556",
		["DefaultHit"] = "rbxassetid://126964476237069",
		["CrystalWindup"] = {
			["SoundId"] = "rbxassetid://125731634464518",
			["Volume"] = 0.65
		},
		["CrystalAmbience"] = "rbxassetid://107491091905317",
		["CrystalFire"] = "rbxassetid://112743771083364",
		["CrystalHitKiller"] = "rbxassetid://71755198326416",
		["CrystalImpact"] = "rbxassetid://73534888421649",
		["CrystalNotif"] = {
			["SoundId"] = "rbxassetid://85295518950172",
			["RollOffMaxDistance"] = 500,
			["RollOffMode"] = Enum.RollOffMode.Linear,
			["Volume"] = 0.35
		},
		["ShatterDamagedSmall"] = {
			"rbxassetid://125363726771347",
			"rbxassetid://117185916499584",
			"rbxassetid://112842587714571",
			"rbxassetid://107110968189406"
		},
		["ShatterDamagedBig"] = {
			"rbxassetid://125164254852943",
			"rbxassetid://119983604247211",
			"rbxassetid://132013114416132",
			"rbxassetid://121822577999863"
		},
		["ShatterBroken"] = "rbxassetid://123194398104143",
		["ShatterRepair"] = "rbxassetid://77687944468796",
		["ShatterCharge"] = "rbxassetid://106523875468227"
	},
	["TextInteractions"] = {
		["Requests"] = {
			["ElliotPizza"] = {
				"Elliot, do you still have a pizza slice?",
				"Excuse me, how many more slices do you have?",
				"I.. need some help, could you spare a slice?",
				"You are far stronger than you think, no matter what happens.",
				"May you hand me a slice?"
			},
			["BuildermanSentry"] = {
				"... A sentry is needed here.",
				"Help the others and place down a sentry.",
				"You need to place a sentry here, Builderman.",
				"Instead of standing there, set up your sentry.",
				"Your assistance is needed, so put down a sentry and help."
			},
			["BuildermanDispenser"] = {
				"We need a dispenser here, Builderman.",
				"Place your Dispenser. Hurry.",
				"You\226\128\153re needed, Builderman. Put down a Dispenser.",
				"A Dispenser is needed here. Do your part.",
				"Stop standing there and place your Dispenser"
			},
			["DusekkarProtection"] = {
				"Dusekkar, your magic would be helpful here.",
				"Can you cast your shield on me? That would be appreciated.",
				"Your force field would be useful here.",
				"I need your assistance, Dusekkar, cast your shield.",
				"Dusekkar, using your force field would be a great help. "
			},
			["HemmorhageAsk"] = {
				"Ha... My wounds need tending to... could you help?",
				"I can\'t wrap this... I could use some assistance here.",
				"Tch... I need some help with this deep wound.",
				"Hey, this wound is growing... can you help me with this?",
				"I\'ve done what I can for this wound... I need your help with it..."
			}
		},
		["Thanks"] = {
			["Regular"] = {
				"Thank you.",
				"I appreciate it.",
				"Stay aware.",
				"This means alot, Thanks.",
				"I\'ll remember this.",
				"I\'ll make it last."
			},
			["DusekkarProtection"] = {
				{
					"Dusekkar: The one who worried the most, ROBLOX\'s issues was something foremost.",
					"JaneDoe: ...",
					"JaneDoe: Of course I worried about ROBLOX.",
					"JaneDoe: Someone had to."
				},
				{ "Dusekkar: Stay sound, the killer is inbound.", "JaneDoe: Thanks." }
			},
			["BuildermanDispenser"] = {
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: I\'ll always be here for you, Jane.",
					"JaneDoe: Here for me? Where were you for the \226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136?!",
					"JaneDoe: What about Doombringer? How is he doing...?",
					"Builderman: He\'s... I... mh...",
					"JaneDoe: Focus."
				}
			},
			["BuildermanSentry"] = {
				{
					"JaneDoe: ...",
					"Builderman: Jane.., I\'ve been worried about you an-",
					"JaneDoe: No.",
					"JaneDoe: I am the last person you should be concerned with.",
					"Builderman: ... Ho- How have you been holding up?",
					"JaneDoe: ..."
				},
				{ "Builderman: There we go, all set up!", "JaneDoe: Tch..." },
				{ "JaneDoe: ...", "Builderman: N-no problem..." }
			}
		}
	}
}
v1.Information = {
	{
		["Separator"] = "GENERAL INFO"
	},
	{
		["Header"] = "JANE DOE",
		["Text"] = "A former tester for ROBLOX, one that was drowning in obsession and isolation. After gaining her ring, a reminder of who she is chasing after, Jane now has a new resolve. Utilizing the same corruption that once took <font color=\"rgb(248,217,109)\">Him</font> away, Jane is able to create openings for her hatchet from a distance and self-sustain through landing her abilities. \n"
	},
	{
		["Header"] = "STATS",
		["Text"] = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v1.Health or 100) .. ("Regular Speed: %*\n"):format(v1.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v1.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v1.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v1.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v1.StaminaGain or 20)
	},
	{
		["Separator"] = "PASSIVES"
	},
	{
		["Header"] = "DIGITAL FOOTPRINT",
		["Quote"] = "\226\128\156JANE DOE TURNED SCARY AFTER MARCH 18!\226\128\157 - Some Robloxian",
		["Text"] = "Jane Doe is able to see the footprints of the Killer.\n"
	},
	{
		["Header"] = "SHATTERPOINT",
		["Quote"] = "\"Throw everything you\226\128\153ve got at me, I\226\128\153ve got nothing to lose.\" - Jane",
		["Text"] = "Jane Doe has a unique health type that is unable to be healed by outside means, but has 40% damage reduction.\n" .. ("Jane Doe spawns with %* Shatterpoint HP and is able to restore it by landing her abilities, up to a maximum of %* Shatterpoint HP.\n"):format(v1.Shatterpoint.Start, v1.Shatterpoint.Max) .. ("If Jane Doe completely loses all of her Shatterpoint HP, <b>she is unable to restore it for %*s.</b>\n"):format(v1.Shatterpoint.BrokenTime) .. "For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.\n"
	},
	{
		["Separator"] = "ABILITIES"
	},
	{
		["Image"] = "rbxassetid://105915329809523",
		["Header"] = "CRYSTAL PITCH",
		["Quote"] = "\"The same corruption that had taken over <font color=\"rgb(248,217,109)\">Him</font>, was repurposed by me.\" - Jane",
		["Text"] = "Cooldown: 16s\n" .. ("Projectile Lifetime: %*s\n"):format(v1.Crystal.ProjectileLifetime) .. "Jane Doe takes out a crystal and pitches it, with the crystal exploding in a radius upon impact with a Killer or surface.\n" .. ("The crystal is initially a slow projectile with a heavy arc, but Jane Doe is able to empower the crystal by holding down the ability and charging it for up to %*s, which increases the speed and explosion radius of the crystal but slows Jane Doe by 30%% while charging.\n"):format(v1.Crystal.MaxChargeTime) .. ("If the crystal hits a survivor, they are granted <b>Purified I</b> for %*s and Jane Doe gains %* Shatterpoint HP.\n"):format(v1.Crystal.SurvivorBuffs.Purified.Duration, v1.Crystal.HitSurvivorRecharge) .. ("If the crystal hits the Killer, they are inflicted with a stack of <b>Resonance</b> and Jane Doe gains %* Shatterpoint HP while also revealing her aura to the Killer for %*s.\n"):format(v1.Crystal.HitKillerRecharge, v1.Crystal.SelfHighlightTime) .. "Hitting the Killer with the crystal from at least 110 studs away will inflict them with two stacks of <b>Resonance</b> instead of just one.\n" .. ("<b>Resonance</b> has a duration of %*s, and repeated applications of <b>Resonance</b> refresh the duration and increase the level of the status by 1, up to a maximum of <b>Resonance III</b>.\n"):format(v1.Crystal.StatusMaxDuration) .. ("<b>Resonance</b> is unable to be applied to the Killer if they are stunned, stun immune, or have had <b>Resonance</b> applied to them within the last %*s.\n"):format(v1.DissonanceDuration)
	},
	{
		["Image"] = "rbxassetid://132860556350463",
		["Header"] = "HATCHET",
		["Quote"] = "\"I wasn\'t going to sit idly, I need to finish this. No matter what.\"",
		["Text"] = "Cooldown: 35s \n" .. ("Damage: %* \n"):format(v1.Axe.Damage) .. ("Jane Doe will equip her Axe, gain <b>Resistance I</b> and after a %*s windup, lunge forward while swinging her Axe.\n"):format(v1.Axe.Windup) .. "If the Axe hits a Killer, it will apply <b>Helpless I</b> and <b>Slowness II</b> for 2s and restore 5 Shatterpoint HP.\n" .. "However, the effects of the Axe scale significantly depending on the amount of <b>Resonance</b> applied to the Killer.\n" .. "If the Killer has <b>Resonance I</b>, they will be Stunned for 2.5s, and Jane Doe will gain 10 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance II</b>, they will be Stunned for 3.5s, and Jane Doe will gain 20 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance III</b>, they will be Stunned for 4.5s, and Jane Doe will gain 30 Shatterpoint HP.\n" .. ("The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.\n"):format(v1.Axe.StunStackPenalty)
	}
}
return v1]========]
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
JaneDoe]========])or child(object,[========[
JaneDoe]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

require(game.ReplicatedStorage.GlobalTypes)
local v1 = {}
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("TweenService")
local v_u_5 = game:GetService("Players")
local v_u_6 = game:GetService("Debris")
game:GetService("Lighting")
game:GetService("CollectionService")
game:GetService("UserInputService")
local v_u_7 = require(v2.Modules.Misc.Shake)
local v_u_8 = require(v2.Modules.Sounds)
local v_u_9 = require(v2.Modules.Actors)
require(v2.Modules.Ragdolls)
require(v2.Modules.Schematics.Lighting)
local v_u_10 = require(v2.Modules.Util)
require(v2.Systems.Character.Game.Sprinting)
local v_u_11 = require(v2.Modules.Hitboxes)
local v_u_12 = require(v2.Modules.Misc.Maid)
local v_u_13 = require(v2.Modules.Statuses)
local v_u_14 = require(v2.Modules.Network)
local v_u_15 = require(v2.Modules.AchievementUtil)
local v_u_16 = require(v2.Modules.Projectiles)
local v_u_17 = RaycastParams.new()
v_u_17.FilterType = Enum.RaycastFilterType.Exclude
v_u_17.FilterDescendantsInstances = { workspace.Players }
v_u_17.CollisionGroup = "Survivors"
v_u_17.RespectCanCollide = true
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local v_u_18 = task.spawn
local v_u_19 = task.delay
local _ = coroutine.close
local v_u_20 = v_u_3:IsClient()
local v_u_21 = v_u_3:IsServer()
local v_u_22 = v_u_3:IsStudio()
TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)
local v_u_23
if v_u_20 then
	v_u_23 = v_u_5.LocalPlayer
else
	v_u_23 = v_u_20
end
if v_u_20 then
	local _ = workspace.CurrentCamera
end
local function v_u_43(p24, p25, p26, p27)
	local v28 = p27 ^ 2
	local v29 = p25 * p27
	local v30 = 0.5 * p24 * v28 + v29 + p26
	local v31 = v30 - (p24 * v28 + v29) / 3
	local v32 = (0.125 * p24 * v28 + 0.5 * v29 + p26 - 0.125 * (p26 + v30)) / 0.375 - v31
	local v33 = (v32 - p26).magnitude
	local v34 = (v31 - v30).magnitude
	local v35 = (p26 - v30).unit
	local v36 = (v32 - p26).unit
	local v37 = v36:Cross(v35).unit
	local v38 = (v31 - v30).unit
	local v39 = v38:Cross(v35).unit
	local v40 = v37:Cross(v36).unit
	local v41 = CFrame.new(p26.x, p26.y, p26.z, v36.x, v37.x, v40.x, v36.y, v37.y, v40.y, v36.z, v37.z, v40.z)
	local v42 = CFrame.new(v30.x, v30.y, v30.z, v38.x, v39.x, v40.x, v38.y, v39.y, v40.y, v38.z, v39.z, v40.z)
	return v33, -v34, v41, v42
end
local function v_u_62(p44, p45, p46, p47)
	-- upvalues: (copy) v_u_43
	local v48 = p46
	local v49 = {}
	local v50 = 5
	for v51 = 0.05, 5, 0.05 do
		local v52 = v51 ^ 2
		local v53 = p45 * v51
		local v54 = p44 * 0.5 * v52 + v53 + p46
		local v55 = v54.x
		local v56 = v54.y
		local v57 = v54.z
		local v58 = vector.create(v55, v56, v57)
		local v59 = v58 - v48
		local v60 = workspace:Raycast(v48, v59, p47)
		if v60 then
			v50 = v51 - 0.05 + (v60.Position - v48).Magnitude / v59.Magnitude * 0.05
			local v61 = v60.Position
			table.insert(v49, v61)
			break
		end
		table.insert(v49, v58)
		v48 = v58
	end
	return v49, v_u_43(p44, p45, p46, v50)
end
local function v_u_68(p_u_63, p64, p_u_65, ...)
	local v66, v67 = pcall(function(...)
		-- upvalues: (copy) p_u_65, (copy) p_u_63
		if p_u_65.Behavior[p_u_63] then
			return p_u_65.Behavior[p_u_63](p_u_65.Behavior, p_u_65, ...)
		end
	end, ...)
	if v66 then
		return v67
	end
	warn((("[%*]: Failed to call .%*() due to: %*"):format(p64, p_u_63, v67)))
end
local function v_u_73(p69, p70)
	-- upvalues: (copy) v_u_13
	for v71, v72 in pairs(p70) do
		v_u_13:ApplyStatus(p69, v71, v72)
	end
end
local function v_u_78(p74, p75, p76)
	-- upvalues: (copy) v_u_10, (copy) v_u_8
	if p74.Rig and (p74.Rig.Parent and p74.Rig.PrimaryPart) then
		local v77 = v_u_10:CopyTable(p76 or {
			["PlaybackSpeed"] = 0.975 + Random.new():NextNumber() * 0.04999999999999993,
			["Volume"] = 0.35
		})
		v77.Parent = p74.Rig.PrimaryPart
		return v_u_8:Play(p74.Config.Sounds[p75], v77)
	end
end
local function v_u_83(p79)
	-- upvalues: (copy) v_u_9
	local v80 = 0
	for _, v81 in pairs(v_u_9.CurrentActors) do
		local v82 = v81.Rig
		if v82 then
			v82 = v81.Rig:FindFirstChild("Humanoid")
		end
		if p79.ActorName == v81.ActorName and (v82 and v82.Health > 0) then
			v80 = v80 + 1
		end
	end
	return v80
end
local function v_u_89(p84, p85, p86, p87)
	-- upvalues: (copy) v_u_10, (copy) v_u_9
	local v88 = v_u_10:MergeTables({
		["Action"] = p87,
		["RewardType"] = p85
	}, p86 or {})
	v_u_9:IncrementActorStats(p84.Player, v88)
end
function v1.Created(_, p_u_90)
	-- upvalues: (copy) v_u_12, (copy) v_u_21, (copy) v_u_14, (copy) v_u_68, (copy) v_u_22, (copy) v_u_20, (copy) v_u_23, (copy) v_u_10, (copy) v_u_4, (copy) v_u_3, (copy) v_u_9, (copy) v_u_17, (copy) v_u_6
	p_u_90.Maid = v_u_12.new()
	p_u_90.Meta = {}
	p_u_90.Instances = {}
	p_u_90.State = {}
	p_u_90.NetworkConnections = {}
	p_u_90.ConnectionDictionary = {}
	p_u_90.State.Footsteps = {}
	p_u_90.State.TrackedFootsteps = {}
	p_u_90.State.IsCrystalEquipped = false
	p_u_90.State.CrystalMode = "Survivor"
	p_u_90.State.IsChargingCrystal = false
	p_u_90.State.KillerCrystalDisabled = false
	p_u_90.State.Shattered = false
	p_u_90.State.CrystalFullChargeTime = nil
	p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)
	p_u_90.Rig:SetAttribute("ShatterpointResistance", p_u_90.Config.Shatterpoint.DamageMult)
	p_u_90.Rig:AddTag(p_u_90.Config.SilencedTag)
	if v_u_21 then
		p_u_90.DisabledAbilities = {}
		p_u_90.State.CrystalStoppers = {}
		p_u_90.State.LastCrystalEquipped = 0
		p_u_90.State.ResonanceCooldowns = {}
		function p_u_90.PCallAllClients(_, p91, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireAllClientConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", p91, ...)
		end
		function p_u_90.PCallLocal(_, p92, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireClientConnection(p_u_90.Player, ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", p92, ...)
		end
		p_u_90.NetworkConnections.CrystalInput = { ("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p93, p94)
			-- upvalues: (copy) p_u_90, (ref) v_u_68, (ref) v_u_22
			if p93 == p_u_90.Player then
				if os.clock() - p_u_90.State.LastCrystalEquipped < p_u_90.Config.Crystal.ChannelTime then
					return
				elseif p94 > 1 or p94 < 0 then
					p93:Kick("Bloodbath is a 1.9-2.1 Extreme Demon mega-collaboration level hosted, verified and published by Riot on 12 August 2015.[1] Following its verification, it was initially placed at #1 on the Official Extreme and Insane Demon Records List (nowadays known as the Demonlist). Barely any other level would challenge this position for over a year until Sakupen Hell was released, marking the beginning of Bloodbath\'s descent in perceived difficulty. It is the second instalment of the community-designated \'Apocalyptic Trilogy\' of similarly-themed Extreme Demon levels, succeeding Cataclysm and preceding aftermath. A buffed and extended remake, Bloodlust, was verified by knobbelboy and released in 2.1.")
					return
				elseif p_u_90.State.IsCrystalEquipped then
					v_u_68("sv_OnCrystalFire", "JaneDoe/CrystalFire", p_u_90, p94)
				elseif v_u_22 then
					warn("[Jane Doe]: Where yo crystal at?")
				end
			else
				return
			end
		end)
	elseif v_u_20 then
		local v95 = p_u_90.Player == v_u_23
		p_u_90.NetworkConnections.PCallAllClients = { ("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p96, ...)
			-- upvalues: (ref) v_u_68, (copy) p_u_90
			v_u_68("cl_" .. p96, "JaneDoe", p_u_90, ...)
		end)
		if v95 then
			p_u_90.State.ShatterpointHP = p_u_90.Config.Shatterpoint.Max
			p_u_90.Cache.FootstepSpeed = v_u_10:CreateSpeedMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepBoost")
			p_u_90.Cache.FootstepFOV = v_u_10:CreateFOVMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepFOV")
			p_u_90.NetworkConnections.PCallLocal = { ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
			v_u_14:SetConnection(("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p97, ...)
				-- upvalues: (ref) v_u_68, (copy) p_u_90
				v_u_68("lcl_" .. p97, "JaneDoe", p_u_90, ...)
			end)
			local v_u_98 = v_u_23.PlayerGui
			local v_u_99 = nil
			local v_u_100 = nil
			local v_u_101 = nil
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (ref) v_u_99, (copy) p_u_90, (ref) v_u_100, (ref) v_u_101
				local v102 = v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_99 = p_u_90.Config.UI.CrystalHeart:Clone()
				v_u_99.Parent = v102.Bars.Health
				v_u_100 = p_u_90.Config.UI.CrystallizedBar:Clone()
				v_u_100.Parent = v102.Bars.Health
				v_u_101 = p_u_90.Config.UI.BaseHealth:Clone()
				v_u_101.Parent = v102.Bars.Health
			end)
			local v_u_103 = nil
			local v_u_104 = false
			local function v_u_115(p105)
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_101, (ref) v_u_103, (ref) v_u_4, (ref) v_u_104
				if v_u_98.TemporaryUI:FindFirstChild("PlayerInfo") then
					local v106 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health:FindFirstChild("Overheal")
					if v106 then
						if p105 then
							local v_u_107 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v_u_107 then
								return
							end
							v106.Position = UDim2.new(1, 0, -0.37, -4)
							local v108 = v_u_101
							local v109 = v_u_107.Health
							v108.Text = ("%*/%*"):format(math.floor(v109), v_u_107.MaxHealth)
							v_u_103 = v_u_107:GetPropertyChangedSignal("Health"):Connect(function()
								-- upvalues: (ref) v_u_101, (copy) v_u_107
								local v110 = v_u_101
								local v111 = v_u_107.Health
								v110.Text = ("%*/%*"):format(math.floor(v111), v_u_107.MaxHealth)
							end)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
							v_u_101.Position = UDim2.fromScale(0.9, -0.01)
							v_u_4:Create(v_u_101, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Position"] = UDim2.fromScale(1, -0.01),
								["TextTransparency"] = 0,
								["TextStrokeTransparency"] = 0
							}):Play()
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", true)
						else
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", nil)
							if v_u_103 then
								v_u_103:Disconnect()
								v_u_103 = nil
							end
							local v112 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
							if not v112 then
								return
							end
							local v113 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v113 then
								return
							end
							local v114 = v113.Health
							v112.Text = ("%*/%*"):format(math.floor(v114), v113.MaxHealth)
							v106.Position = UDim2.new(1, 0, 0.083, -4)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
						end
						v_u_104 = p105
					end
				else
					return
				end
			end
			local v_u_116 = 0
			local v_u_117 = false
			local v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
			local v_u_119 = NumberSequence.new(1)
			local function v_u_122()
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (ref) v_u_100, (copy) v_u_115, (ref) v_u_104
				local v120 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
				p_u_90.State.ShatterpointHP = v_u_118
				if v_u_118 <= 0 then
					v_u_117 = true
					v_u_116 = 0
					v120.TextColor3 = Color3.fromRGB(255, 111, 111)
					v120.Text = ("0/%*"):format(p_u_90.Config.Shatterpoint.Max)
					if v_u_100 then
						v_u_100.Visible = false
					end
					v_u_115(false)
				else
					if not v_u_104 then
						v_u_115(true)
					end
					if v_u_100 then
						v_u_100.Visible = true
					end
					v120.TextColor3 = Color3.fromRGB(221, 49, 172)
					local v121 = v_u_118
					v120.Text = ("%*/%*"):format(math.floor(v121), p_u_90.Config.Shatterpoint.Max)
				end
			end
			p_u_90.ConnectionDictionary.UpdateShatterpoint = p_u_90.Rig:GetAttributeChangedSignal("ShatterpointHP"):Connect(function()
				-- upvalues: (ref) v_u_118, (copy) p_u_90, (copy) v_u_122
				v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
				v_u_122()
			end)
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (copy) v_u_122
				v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_122()
			end)
			local v_u_123 = v_u_118 / p_u_90.Config.Shatterpoint.Max
			p_u_90.ConnectionDictionary.UpdateCrystalBar = v_u_3.Heartbeat:Connect(function(_)
				-- upvalues: (ref) v_u_123, (ref) v_u_118, (copy) p_u_90, (ref) v_u_100
				local v124 = v_u_123
				local v125 = v_u_118 / p_u_90.Config.Shatterpoint.Max
				v_u_123 = math.lerp(v124, v125, 0.2)
				local v126 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(v_u_123, 0),
					NumberSequenceKeypoint.new(v_u_123, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
				if v_u_100 and v_u_100.Bar then
					v_u_100.Bar.UIGradient.Transparency = v126
				end
			end)
			p_u_90.ConnectionDictionary.UpdateCooldown = v_u_3.Heartbeat:Connect(function(p127)
				-- upvalues: (ref) v_u_99, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (copy) v_u_119, (copy) p_u_90
				if v_u_99 then
					if v_u_118 > 0 then
						if v_u_117 then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						end
						return
					elseif v_u_117 then
						v_u_116 = v_u_116 + p127
						if v_u_116 >= p_u_90.Config.Shatterpoint.BrokenTime then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						else
							if not v_u_99.Cooldown.Visible then
								v_u_99.Cooldown.Visible = true
								v_u_99.Fill.CrystalHeart.UIGradient.Enabled = true
							end
							local v128 = v_u_99.Cooldown
							local v129 = p_u_90.Config.Shatterpoint.BrokenTime - v_u_116
							v128.Text = math.ceil(v129)
							local v130 = v_u_116 / p_u_90.Config.Shatterpoint.BrokenTime
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(v130, 0),
								NumberSequenceKeypoint.new(v130, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						end
					else
						return
					end
				else
					return
				end
			end)
			local v_u_131 = nil
			task.spawn(function()
				-- upvalues: (ref) v_u_23, (ref) v_u_131
				v_u_131 = v_u_23.PlayerGui.MainUI:WaitForChild("AbilityContainer"):WaitForChild("Axe")
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceUpdate = { "JaneDoeResonanceUpdate", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", function(p132, p133)
				-- upvalues: (ref) v_u_131, (copy) p_u_90
				if v_u_131 then
					local v_u_134 = p_u_90.Behavior.Abilities.Axe
					if v_u_134 then
						local function v_u_135()
							-- upvalues: (copy) v_u_134, (ref) v_u_131, (ref) p_u_90
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = 0
							if v_u_131 then
								v_u_131.Charges.Text = ""
								v_u_131.Charges.TextColor3 = Color3.new(1, 1, 1)
							end
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
								p_u_90._ResonanceExpireThread = nil
							end
						end
						if p132 <= 0 or p133 <= 0 then
							v_u_135()
						else
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = p133
							v_u_131.Charges.Text = ("Lv. %*"):format(p132)
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
							end
							p_u_90._ResonanceExpireThread = task.delay(p133, function()
								-- upvalues: (ref) p_u_90, (copy) v_u_135
								p_u_90._ResonanceExpireThread = nil
								v_u_135()
							end)
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							local v_u_136 = Color3.fromRGB(130, 220, 255)
							local v_u_137 = Color3.new(1, 1, 1)
							if v_u_131 then
								v_u_131.Charges.TextColor3 = v_u_136
							end
							local v_u_138 = os.clock()
							p_u_90._ResonanceFlashConnection = game:GetService("RunService").RenderStepped:Connect(function()
								-- upvalues: (copy) v_u_138, (ref) v_u_131, (copy) v_u_136, (copy) v_u_137, (ref) p_u_90
								local v139 = (os.clock() - v_u_138) / 1.5
								local v140 = math.clamp(v139, 0, 1)
								local v141 = v140 * v140 * (3 - v140 * 2)
								if v_u_131 then
									v_u_131.Charges.TextColor3 = v_u_136:Lerp(v_u_137, v141)
								end
								if v141 >= 1 then
									p_u_90._ResonanceFlashConnection:Disconnect()
									p_u_90._ResonanceFlashConnection = nil
								end
							end)
						end
					else
						return
					end
				else
					return
				end
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceCooldown = { "JaneDoeResonanceCooldown", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", function(p142)
				-- upvalues: (copy) p_u_90
				local v143 = p_u_90.Behavior.Abilities.Crystal
				if v143 then
					v143.CurrentRecharge = 0
					v143.ChargeDuration = p142
				end
			end)
			p_u_90.ConnectionDictionary.Footsteps = v_u_3.Heartbeat:Connect(function(p144)
				-- upvalues: (copy) p_u_90, (ref) v_u_9, (ref) v_u_17, (ref) v_u_4, (ref) v_u_68, (ref) v_u_6
				local v_u_145 = p_u_90.Config.Follower
				local v146 = game.Players.LocalPlayer.Character
				if v146 then
					v146:FindFirstChild("Humanoid")
				end
				if v146 and v146.Parent then
					local _ = v146.Parent.Name
				end
				for _, v147 in ipairs(workspace.Players.Killers:GetChildren()) do
					if not p_u_90.State.TrackedFootsteps[v147] then
						local v148 = v147.PrimaryPart
						local v149 = v147:FindFirstChild("Humanoid")
						if v148 and (v149 and v149.Health > 0) then
							local v150 = game.Players:GetPlayerFromCharacter(v147)
							if v150 then
								local _ = v_u_9.CurrentActors[v150]
							end
							p_u_90.State.TrackedFootsteps[v147] = {
								["LastFootstepPosition"] = v148.Position,
								["FootstepColor"] = Color3.new(1, 0, 0.0156863),
								["IsLeft"] = true
							}
						end
					end
				end
				for v151, v152 in pairs(p_u_90.State.TrackedFootsteps) do
					if v151 and (v151.Parent and (v151:FindFirstChild("Humanoid") and (v151.Humanoid.Health > 0 and v151.PrimaryPart))) then
						local v153 = v151.PrimaryPart
						if (v153.Position - v152.LastFootstepPosition).Magnitude >= v_u_145.FootstepDistance then
							local v154 = workspace:Raycast(v153.Position, Vector3.new(0, -5, 0), v_u_17)
							if v154 and v154.Instance then
								local v155 = v153.CFrame.RightVector * (v152.IsLeft and -0.6 or 0.6)
								local v_u_156 = v_u_145.FootstepTemplate:Clone()
								v_u_156.Name = "Footstep"
								v_u_156.Parent = workspace.Map.Ingame
								v_u_156.CFrame = CFrame.lookAt(v154.Position, v154.Position + v154.Normal, v153.CFrame.LookVector) * (v_u_145.FootprintOffset or CFrame.Angles(-1.5707963267948966, 0, 0)) + v155
								v_u_156.Color = v152.FootstepColor
								local v_u_157 = v_u_145.FootstepLifetime / v_u_145.FootstepFadeSpeed / 2
								local v158 = v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Color3.fromRGB(255, 200, 0),
									["Transparency"] = v_u_145.FootstepMaxTransparency * 0.4
								})
								v158.Completed:Connect(function()
									-- upvalues: (copy) v_u_156, (ref) v_u_4, (copy) v_u_157, (copy) v_u_145
									if v_u_156.Parent then
										v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
											["Color"] = Color3.fromRGB(90, 90, 95),
											["Transparency"] = v_u_145.FootstepMaxTransparency
										}):Play()
									end
								end)
								v158:Play()
								v_u_68("cl_DetailFootstep", "JaneDoe/Heartbeat", p_u_90, v_u_156, v152.FootstepColor)
								p_u_90.State.Footsteps[v_u_156] = os.clock()
								v_u_6:AddItem(v_u_156, v_u_145.FootstepDisappearLifetime)
							end
							v152.IsLeft = not v152.IsLeft
							v152.LastFootstepPosition = v151.PrimaryPart.Position
						end
					else
						v152[v151] = nil
					end
				end
				local v159 = false
				for v160, v161 in pairs(p_u_90.State.Footsteps) do
					if v160 and (v160.Parent and os.clock() - v161 <= v_u_145.FootstepLifetime) then
						if (p_u_90.Rig.PrimaryPart.Position - v160.Position).Magnitude < 5 then
							v159 = true
							break
						end
					else
						p_u_90.State.Footsteps[v160] = nil
					end
				end
				local v162 = p_u_90.Cache.FootstepSpeed.Value + (v159 and p144 and p144 or -p144 * v_u_145.FootstepDecay) * v_u_145.FootstepAccel
				local v163 = v_u_145.FootstepSpeed
				local v164 = math.clamp(v162, 1, v163)
				p_u_90.Cache.FootstepSpeed.Value = v164
				p_u_90.Cache.FootstepFOV.Value = v164
			end)
		end
	end
end
function v1.Destroyed(_, p165)
	-- upvalues: (copy) v_u_21, (copy) v_u_22, (copy) v_u_14
	p165.Maid:Destroy()
	local v166 = ("%* | Destroyed Maid!"):format(v_u_21 and "SERVER" or "CLIENT")
	if v_u_22 then
		warn((("[Jane Doe]: %*"):format(v166)))
	end
	for v167, v168 in p165.ConnectionDictionary do
		local v169 = ("%* | Disconnected connection: %*"):format(v_u_21 and "SERVER" or "CLIENT", v168)
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v169)))
		end
		v168:Disconnect()
		p165.ConnectionDictionary[v167] = nil
	end
	for v170, v171 in p165.NetworkConnections do
		local v172 = ("%* | Disconnected network connection: %*/%*"):format(v_u_21 and "SERVER" or "CLIENT", v171[2], v171[1])
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v172)))
		end
		v_u_14:RemoveConnection(v171[1], v171[2])
		p165.NetworkConnections[v170] = nil
	end
	if not v_u_21 then
	end
end
if v_u_21 then
	function v1.sv_OnCrystalImpact(_, p_u_173, p_u_174, p175, p_u_176)
		-- upvalues: (copy) v_u_11, (copy) v_u_13, (copy) v_u_14, (copy) v_u_10, (copy) v_u_15, (copy) v_u_78, (copy) v_u_89, (copy) v_u_73, (copy) v_u_6, (copy) v_u_68
		local v_u_177 = p_u_173.Config.Crystal
		local v_u_178 = { 0, 0 }
		local v_u_179 = 0
		local v_u_180 = false
		v_u_11:CreateHitbox(p_u_173.Player, {
			["Size"] = Vector3.new(1, 1, 1) * p175 * 2,
			["Damage"] = function(p181)
				-- upvalues: (copy) v_u_177
				local v182 = p181.Parent
				return tostring(v182) == "Survivors" and 0 or v_u_177.Damage
			end,
			["Shape"] = Enum.PartType.Ball,
			["Time"] = 0.01,
			["HitMultiple"] = true,
			["CFrame"] = CFrame.new(p_u_174),
			["FriendlyFire"] = true,
			["OnlyHitPlayers"] = true,
			["Connections"] = {
				["Hit"] = function(p183)
					-- upvalues: (copy) p_u_173, (copy) p_u_174, (copy) v_u_177, (ref) v_u_13, (ref) v_u_14, (ref) v_u_10, (ref) v_u_178, (ref) v_u_179, (ref) v_u_180, (copy) p_u_176, (ref) v_u_15, (ref) v_u_78, (ref) v_u_89, (ref) v_u_73, (ref) v_u_6
					local v184 = p183.Parent
					if tostring(v184) == "Killers" then
						local v185 = false
						local v186 = (p_u_173.Rig.PrimaryPart.Position - p_u_174).Magnitude
						local v187 = 1
						local v188 = v_u_177.StatusMaxDuration
						local v189 = v_u_13:PlayerHasStatus(p183, "Resonance")
						local v190 = p_u_173.Config.Crystal.DissonanceDuration
						if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end
						v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true
						if v189 then
							local v194 = v189.TimeRequired - v189.TimePast
							local v195 = v189.Level + 1
							local v196 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v195, 1, v196)
							local v197 = v194 + v_u_177.StatusAddDuration
							local v198 = v_u_177.StatusAddDuration
							local v199 = v_u_177.StatusMaxDuration
							v188 = math.clamp(v197, v198, v199)
						end
						if p_u_176 and v186 >= 110 then
							local v200 = v187 + 1
							local v201 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v200, 1, v201)
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeFootball")
						end
						if v185 then
							v_u_89(p_u_173, "Survivalist", {}, "Crystal failed to apply Resonance")
						else
							v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})
							v_u_78(p_u_173, "CrystalNotif", {
								["Parent"] = p183.PrimaryPart
							})
							v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", v187, v188)
							if p_u_176 then
								if v186 >= 110 then
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 5,
										["EXP"] = 10
									}, "Applied Resonance from far away as Jane Doe")
								else
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 3
									}, "Applied Resonance to Killer as Jane Doe")
								end
							else
								v_u_89(p_u_173, "Survivalist", {}, "Applied Resonance indirectly as Jane Doe")
							end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
					else
						v_u_178 = { v_u_178[1], v_u_178[2] + 1 }
						if v_u_178[2] == 1 then
							local v202 = v_u_179
							local v203 = string.format
							local v204 = v_u_177.HitSurvivorRecharge / v_u_178[2]
							v_u_179 = v202 + tonumber(v203("%.1f", v204))
						end
						if v_u_178[2] == 3 then
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeAbsolvement")
						end
						v_u_73(p183, v_u_177.SurvivorBuffs)
						v_u_10:Heal(p183.Humanoid, v_u_177.SurvivorHeal, p_u_173.Player)
						v_u_89(p_u_173, nil, {
							["Money"] = 1,
							["EXP"] = 2
						}, "Purified Survivor with Crystal")
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
						for _, v205 in ipairs(workspace.Players.Survivors:GetChildren()) do
							if v205 ~= p183 then
								v_u_10:RevealPlayerAuraTo(v205, p183, v_u_177.SurvivorHighlightTime)
							end
						end
					end
					local v206 = Instance.new("Part")
					v206.Anchored = true
					v206.CanCollide = false
					v206.CanQuery = false
					v206.CanTouch = false
					v206.Transparency = 1
					v206.Size = Vector3.new(1, 1, 1)
					v206.CFrame = CFrame.new(p_u_174)
					v206.Name = "ExplosionVFX"
					v206.Parent = workspace.Map.Ingame
					local v207 = p_u_173.Config.Crystal.CrystalExplosionVFX:Clone()
					v207.Parent = v206
					v_u_10:EmitParticles(v207)
					v_u_6:AddItem(v206, 1)
				end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))
	end
	function v1.sv_SwitchCrystalAppearance(_, p211, p212)
		local v213 = p211.Rig.Crystal.Crystal
		local v214
		if p212 == "Survivor" then
			v214 = Color3.fromRGB(4, 175, 236)
		else
			v214 = Color3.fromRGB(255, 0, 0)
		end
		v213.Color = v214
	end
	function v1.sv_SwitchCrystalMode(_, p215, p216)
		-- upvalues: (copy) v_u_68
		if p216 ~= p215.State.CrystalMode then
			p215.State.CrystalMode = p216
			v_u_68("sv_SwitchCrystalAppearance", "", p215, p216)
		end
	end
	function v1.sv_OnCrystalEquipped(_, p217)
		-- upvalues: (copy) v_u_78
		for _, v218 in p217.Rig.Crystal:GetChildren() do
			if v218:IsA("BasePart") and v218.Name ~= "Root" then
				v218.Transparency = 0
			end
		end
		p217.State.WindupSound = v_u_78(p217, "CrystalWindup")
		p217.Config.Crystal.CrystalChargeVFX:Clone().Parent = p217.Rig.Crystal.PrimaryPart
	end
	function v1.sv_OnCrystalUnequipped(_, p219)
		for _, v220 in p219.Rig.Crystal:GetChildren() do
			if v220:IsA("BasePart") and v220.Name ~= "Root" then
				v220.Transparency = 1
			end
		end
		p219.Rig.Crystal.PrimaryPart:ClearAllChildren()
		if p219.State.WindupSound and p219.State.WindupSound.Parent then
			p219.State.WindupSound:Stop()
			p219.State.WindupSound:Destroy()
			p219.State.WindupSound = nil
		end
	end
	function v1.sv_OnCrystalFire(_, p_u_221, p222)
		-- upvalues: (copy) v_u_68, (copy) v_u_19, (copy) v_u_78, (copy) v_u_14, (copy) v_u_10, (copy) v_u_8, (copy) v_u_5, (copy) v_u_16
		if typeof(p222) == "number" then
			v_u_68("sv_OnCrystalUnequipped", "why is this even here", p_u_221)
			p_u_221:PCallLocal("OnCrystalFire")
			local v223 = p_u_221.Config.Crystal
			local v224 = p_u_221.State.CrystalMode
			p_u_221.State.IsCrystalEquipped = false
			p_u_221.AbilitiesDisabled = true
			v_u_19(v223.Endlag, function()
				-- upvalues: (copy) p_u_221
				p_u_221.AbilitiesDisabled = false
				p_u_221.DisabledAbilities.Axe = nil
			end)
			v_u_78(p_u_221, "CrystalFire")
			p_u_221:SetCooldownOf("Crystal", 16)
			local _ = (p_u_221.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
			local v225
			if p_u_221.Player:GetAttribute("Device") == "Mobile" then
				local v226 = v_u_14:FireClientConnection(p_u_221.Player, "GetCameraCF", "REMOTE_FUNCTION")
				v225 = p_u_221.Rig.PrimaryPart.CFrame.Position + v226.LookVector + v226.UpVector / 3
			else
				v225 = v_u_10:GetPlayerMousePosition(p_u_221.Player)
			end
			local v227 = CFrame.lookAt(p_u_221.Rig.PrimaryPart.Position, v225) * CFrame.new(0, 0, -500)
			local v228 = p_u_221.Rig.PrimaryPart
			local v229 = v223.MinSpeed
			local v230 = v223.MaxSpeed
			local v231 = math.lerp(v229, v230, p222)
			local v232 = v223.MinSplash
			local v233 = v223.MaxSplash
			local v_u_234 = math.lerp(v232, v233, p222)
			local v235 = v223[("CrystalTemplate%*"):format(v224)]:Clone()
			v235.Name = "CrystalProjectile"
			for _, v236 in v235:GetDescendants() do
				if v236:IsA("BasePart") then
					v236.Anchored = true
					v236.CanCollide = false
					v236.CanQuery = false
					v236.CanTouch = false
					if not v236:GetAttribute("IgnoreTransparency") then
						v236.Transparency = 0
					end
				end
			end
			local v237 = v228.CFrame
			local v238 = (p_u_221.Rig.Humanoid.HipHeight + v228.Size.Y / 2) / 2
			local v_u_239 = v237 + Vector3.new(0, v238, 0)
			local v240 = (v227.Position - v_u_239.Position).Unit * v231
			v_u_8:Play(p_u_221.Config.Sounds.CrystalAmbience, {
				["Parent"] = v235.PrimaryPart,
				["Looped"] = true
			})
			local v241 = {
				["Size"] = Vector3.new(4, 4, 4),
				["Damage"] = 0,
				["Time"] = v223.ProjectileLifetime,
				["HitMultiple"] = false,
				["Knockback"] = 0,
				["OnlyHitPlayers"] = true,
				["Connections"] = {}
			}
			local v242 = math.random(-36, 36)
			local v243 = math.random(-36, 36)
			local v244 = math.random
			local v245 = vector.create(v242, v243, v244(-36, 36))
			local v246 = RaycastParams.new()
			v246.RespectCanCollide = true
			v246.CollisionGroup = "Killers"
			v246.FilterType = Enum.RaycastFilterType.Exclude
			v246.FilterDescendantsInstances = { workspace.Players }
			local v253 = {
				["Owner"] = p_u_221.Player,
				["HitboxConfig"] = v241,
				["Lifetime"] = v223.ProjectileLifetime,
				["InitialCFrame"] = v_u_239,
				["InitialVelocity"] = v240,
				["Gravity"] = -v223.ProjectileArc,
				["Model"] = v235,
				["CastParams"] = v246,
				["Callbacks"] = {
					["HitOther"] = function(p247)
						-- upvalues: (copy) v_u_239, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234
						local v248 = p247.PreviousCFrame.Position or v_u_239.Position
						v_u_78(p_u_221, "CrystalImpact", {
							["Position"] = v248
						})
						v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v248, v_u_234, false)
						p247:Destroy()
					end,
					["HitHuman"] = function(p249, p250)
						-- upvalues: (copy) v_u_239, (ref) v_u_10, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234, (ref) v_u_5
						local v251 = p249.PreviousCFrame.Position or v_u_239.Position
						if v_u_10:GetEntityType(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalHitKiller", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalNotif", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, p250.PrimaryPart.Position, v_u_234, true)
							p249:Destroy()
						elseif not v_u_5:GetPlayerFromCharacter(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Position"] = v251
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v251, v_u_234, false)
							p249:Destroy()
						end
					end,
					["Validate"] = function(_, p252)
						if p252 then
							p252 = p252.Instance
						end
						return (not p252 or p252.Transparency <= 0.9) and true or false
					end
				}
			}
			local v254 = {}
			local v255 = {
				["Rotation"] = {
					["rotation"] = v245
				}
			}
			v254.OnHeartbeat = v255
			v253.ClientCallbackData = v254
			v_u_16.new(v253):Launch()
		end
	end
	function v1.sv_ToggleCrystalEnabled(_, p256, p257, p258)
		-- upvalues: (copy) v_u_68
		p256.State.CrystalStoppers[p257] = not p258 and true or nil
		local v259 = 0
		for _, v260 in pairs(p256.State.CrystalStoppers) do
			v259 = v259 + (v260 and 1 or 0)
		end
		local v261 = v259 > 0
		if p256.State.KillerCrystalDisabled ~= v261 then
			v_u_68("sv_SwitchCrystalMode", "JaneDoe/sv_ToggleCrystalEnabled", p256, "Survivor")
			p256.State.KillerCrystalDisabled = v261
		end
	end
	function v1.sv_ToggleAxeVisible(_, p262, p263)
		p262.Rig.Axe.Transparency = p263 and 0 or 1
		p262.Rig.BackAxe.Transparency = p263 and 1 or 0
	end
	function v1.sv_RepairCrystalShield(_, p264, _)
		-- upvalues: (copy) v_u_78
		v_u_78(p264, "ShatterRepair")
		p264:PCallLocal("OnCrystalHPRecharged")
		p264.State.Shattered = false
		p264.Rig:SetAttribute("ShatterpointHP", 5)
	end
	function v1.sv_RestoreCrystalHP(_, p265, p266)
		-- upvalues: (copy) v_u_78
		if p265.State.Shattered then
			return
		elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then
			return
		elseif p266 > 0 then
			local v267 = p265.Config.Shatterpoint
			local v268 = p265.Rig:GetAttribute("ShatterpointHP")
			local v269 = v268 + p266
			local v270 = v267.Max
			local v271 = math.clamp(v269, 0, v270)
			if v268 < v271 then
				v_u_78(p265, "ShatterCharge")
			end
			p265.Rig:SetAttribute("ShatterpointHP", v271)
		end
	end
	function v1.sv_DamageCrystalHP(_, p_u_272, p273)
		-- upvalues: (copy) v_u_78, (copy) v_u_19, (copy) v_u_68
		if p_u_272.State.Shattered then
			if (p_u_272.Rig:GetAttribute("ShatterpointHP") or 0) > 0 then
				p_u_272.Rig:SetAttribute("ShatterpointHP", 0)
			end
		else
			local v274 = p_u_272.Config.Shatterpoint
			local v275 = p_u_272.Rig:GetAttribute("ShatterpointHP") - p273
			local v276 = v274.Max
			local v277 = math.clamp(v275, 0, v276)
			v_u_78(p_u_272, "ShatterDamaged" .. (p273 > 6 and "Big" or "Small"))
			if v277 <= 0 then
				v_u_78(p_u_272, "ShatterBroken")
				p_u_272:SetCooldownOf("Shatterpoint", v274.BrokenTime)
				p_u_272:PCallLocal("OnCrystalHPBroken")
				p_u_272.State.Shattered = true
				if p_u_272.ShatterpointThread then
					task.cancel(p_u_272.ShatterpointThread)
				end
				p_u_272.ShatterpointThread = v_u_19(v274.BrokenTime, function()
					-- upvalues: (ref) v_u_68, (copy) p_u_272
					v_u_68("sv_RepairCrystalShield", "lol", p_u_272)
				end)
			end
			p_u_272.Rig:SetAttribute("ShatterpointHP", v277)
		end
	end
elseif v_u_20 then
	function v1.lcl_OnCrystalHPBroken(_, p278)
		p278.State.Shattered = false
	end
	function v1.lcl_OnCrystalHPRecharged(_, p279)
		p279.State.Shattered = true
	end
	function v1.lcl_createCrystalIndicator(_, p280)
		if p280.Instances.CrystalIndicator then
			for _, v281 in p280.Instances.CrystalIndicator do
				v281:Destroy()
			end
			p280.Instances.CrystalIndicator = nil
		end
		local v282 = Instance.new("Attachment")
		local v283 = Instance.new("Attachment")
		local v284 = p280.Config.Crystal.ChargeVFX.Beam:Clone()
		local v285 = p280.Config.Crystal.ChargeVFX.EndPoint:Clone()
		v282.Position = Vector3.new(0, 0, 0)
		v283.Position = Vector3.new(0, 0, 0)
		v284.Attachment0 = v282
		v284.Attachment1 = v283
		v285.CFrame = p280.Rig.Crystal.PrimaryPart.CFrame
		v285.Transparency = 0.85
		v285.Size = Vector3.new(0, 0, 0)
		v282.Parent = p280.Rig.PrimaryPart
		v283.Parent = workspace.Terrain
		v284.Parent = workspace.Map.Ingame
		v285.Parent = workspace.Map.Ingame
		p280.Instances.CrystalIndicator = {}
		p280.Instances.CrystalIndicator.AttachmentStart = v282
		p280.Instances.CrystalIndicator.AttachmentEnd = v283
		p280.Instances.CrystalIndicator.Beam = v284
		p280.Instances.CrystalIndicator.Target = v285
		return p280.Instances.CrystalIndicator
	end
	function v1.destroyCrystalIndicator(_, p286)
		if p286.Instances.CrystalIndicator then
			for _, v287 in p286.Instances.CrystalIndicator do
				v287:Destroy()
			end
			p286.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalEquipped(_, _) end
	function v1.lcl_OnCrystalUnequipped(_, p288)
		local v289 = p288.ConnectionDictionary.CrystalIndicator
		if v289 then
			v289:Disconnect()
			p288.ConnectionDictionary.CrystalIndicator = nil
		end
		local v290 = p288.Instances.CrystalIndicator
		if v290 then
			for _, v291 in v290 do
				v291:Destroy()
			end
			p288.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalFire(_, p292)
		-- upvalues: (copy) v_u_10, (copy) v_u_68
		local _ = p292.Config.Crystal
		p292.State.IsCrystalEquipped = false
		v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", false)
		v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p292)
		p292.Animations.CrystalThrowCharge:Stop()
		p292.Animations.CrystalThrow:Play()
	end
	function v1.lcl_ToggleCrystalEnabled(_, _, p293)
		-- upvalues: (copy) v_u_10
		v_u_10:ToggleLockForAbilityIcon("Crystal", "CrystalDisablerGlobal", not p293)
	end
	function v1.lcl_OnAxeHit(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeMiss(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeChargeStart(_, _) end
end
local v294 = {}
local v348 = {
	["Name"] = "Crystal Pitch",
	["Icon"] = "rbxassetid://105915329809523",
	["LayoutOrder"] = 1,
	["KeybindType"] = "AltAbility1",
	["DeviceToFlavorText"] = {
		["Mobile"] = "[Hold]",
		["PC"] = "[Use Twice]",
		["Console"] = "[Use Twice]"
	},
	["DeviceToButtonType"] = {
		["Mobile"] = "Sensitive",
		["PC"] = "Toggle",
		["Console"] = "Toggle"
	},
	["Cooldown"] = 16,
	["Callback"] = function(p_u_295, p296)
		-- upvalues: (copy) v_u_21, (copy) v_u_68, (copy) v_u_20, (copy) v_u_10, (copy) v_u_18, (copy) v_u_7, (copy) v_u_4, (copy) v_u_14, (copy) v_u_62, (copy) v_u_3, (copy) v_u_6
		local v297
		if v_u_21 then
			v297 = not p_u_295.State.IsCrystalEquipped
		else
			v297 = p296
		end
		local v_u_298 = p_u_295.Config.Crystal
		if v_u_21 then
			if p_u_295.State.IsCrystalEquipped then
				return "Cancelled"
			end
			p_u_295.State.IsCrystalEquipped = v297
			p_u_295:SetCooldownOf("Crystal", 0)
			p_u_295.State.LastCrystalEquipped = os.clock()
			p_u_295.DisabledAbilities.Axe = true
			v_u_68(("sv_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/sv_CrystalCallback", p_u_295)
			return v297
		end
		if v_u_20 then
			if p296 == "Cancelled" or not v297 then
				return
			end
			p_u_295.State.IsCrystalEquipped = v297
			v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", v297)
			v_u_68(("lcl_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/CrystalEquip", p_u_295)
			if v297 then
				v_u_18(function()
					-- upvalues: (copy) v_u_298, (ref) v_u_10, (copy) p_u_295, (ref) v_u_68, (ref) v_u_7, (ref) v_u_4, (ref) v_u_14, (ref) v_u_62, (ref) v_u_3, (ref) v_u_6
					local v_u_299 = workspace.CurrentCamera
					local v300 = v_u_298.MinChargeTime
					local v301 = v_u_298.MaxChargeTime
					local v_u_302 = 0
					local v303 = 0
					local v304 = v300 / v301
					local v305 = false
					local v306 = os.clock()
					local v_u_307 = v_u_10:CreateSpeedMultiplier(p_u_295.Rig, 1, "JDCrystalCharging")
					local v_u_308 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalChargeFOV")
					local v309 = v_u_68("lcl_createCrystalIndicator", "CrystalPitch", p_u_295)
					local v310 = v_u_7.new()
					v310.FadeInTime = 2
					v310.Frequency = 0.15
					v310.Amplitude = 0.2
					v310.Sustain = true
					v310.PositionInfluence = Vector3.new(0.05, 0.05, 0.05)
					v310.RotationInfluence = Vector3.new(0.1, 0.1, 0.1)
					p_u_295.Maid:GiveTask(v310)
					v310:Start()
					p_u_295.Animations.CrystalThrowCharge:Play()
					local v311 = v_u_298.ChargeUI:Clone()
					local v312 = v311.Bar
					local v313 = v312.Percent
					v311.Parent = p_u_295.Player.PlayerGui.TemporaryUI
					local v_u_314 = v_u_299.CFrame
					v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value, function(p315, p316, _)
						-- upvalues: (ref) v_u_314, (copy) v_u_299, (ref) v_u_302
						v_u_314 = v_u_299.CFrame
						local v317 = v_u_302
						local v318 = math.min(v317, 0.75)
						local v319 = v_u_299
						v319.CFrame = v319.CFrame * (CFrame.new(p315) * CFrame.Angles(p316.X * v318, p316.Y * v318, p316.Z * v318))
					end)
					local v320 = v_u_302
					local v321 = v_u_314
					while p_u_295 and (p_u_295.State and p_u_295.State.IsCrystalEquipped) do
						if os.clock() - v306 > v_u_298.ChannelTime then
							v_u_302 = v320 + v303
							if not v305 then
								v_u_4:Create(v_u_307, TweenInfo.new(0.3), {
									["Value"] = v_u_298.ChargeSpeedMult
								}):Play()
								v305 = true
							end
							local v322 = v_u_302 / v301
							local v323 = math.clamp(v322, 0, 1)
							local v324 = v323 * 100
							v313.Text = ("%*%%"):format((math.floor(v324)))
							v312.ImageColor3 = Color3.new(1, 0, 0):Lerp(Color3.new(0, 1, 0), v323)
							v_u_308.Value = 1 - v323 * 0.04
							local v325 = p_u_295.HeldAbilities
							if v325 then
								v325 = p_u_295.HeldAbilities.Crystal
							end
							if v323 >= 1 and not p_u_295.State.CrystalFullChargeTime then
								p_u_295.State.CrystalFullChargeTime = os.clock()
							end
							local v326 = p_u_295.State.CrystalFullChargeTime and os.clock() - p_u_295.State.CrystalFullChargeTime or 0
							local v327 = v300 < v_u_302 and not v325
							if not v327 then
								if v323 >= 1 then
									v327 = p_u_295.Config.Crystal.MaximumHoldTime <= v326
								else
									v327 = false
								end
							end
							local v328 = v_u_302 / v301
							local v329 = v300 / v301
							v304 = math.clamp(v328, v329, 1)
							if v327 then
								v311:Destroy()
								v_u_10:CreateSpeedMultiplier(p_u_295.Rig, v_u_298.ChargeSpeedMult, "JDCrystalCharging", 1.5, true)
								v_u_14:FireServerConnection(("%*CrystalInput"):format(p_u_295.Player.Name), "REMOTE_EVENT", v304)
								p_u_295.State.CrystalFullChargeTime = nil
								break
							end
							v320 = v_u_302
						end
						local _ = (p_u_295.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
						local v330
						if p_u_295.Player:GetAttribute("Device") == "Mobile" then
							v330 = p_u_295.Rig.PrimaryPart.CFrame.Position + v_u_299.CFrame.LookVector + v_u_299.CFrame.UpVector / 3
						else
							v330 = v_u_10:GetPlayerMousePosition(p_u_295.Player)
						end
						local v331 = CFrame.lookAt(p_u_295.Rig.PrimaryPart.Position, v330) * CFrame.new(0, 0, -500)
						local v332 = p_u_295.Rig.PrimaryPart
						local v333 = v_u_298.MinSpeed
						local v334 = v_u_298.MaxSpeed
						local v335 = math.lerp(v333, v334, v304)
						local v336 = v332.CFrame
						local v337 = (p_u_295.Rig.Humanoid.HipHeight + v332.Size.Y / 2) / 2
						local v338 = v336 + Vector3.new(0, v337, 0)
						local v339 = (v331.Position - v338.Position).Unit * v335
						local v340 = v_u_298.ProjectileArc
						local v341 = RaycastParams.new()
						v341.RespectCanCollide = true
						v341.CollisionGroup = "Killers"
						v341.FilterType = Enum.RaycastFilterType.Exclude
						v341.FilterDescendantsInstances = workspace.Players:GetDescendants()
						local _, v342, v343, v344, v345 = v_u_62(Vector3.new(0, 1, 0) * -v340, v339, v338.Position, v341)
						if v309 and (v309.AttachmentStart and (v309.AttachmentEnd and v309.Beam)) then
							v309.Beam.CurveSize0 = v342
							v309.Beam.CurveSize1 = v343
							v309.AttachmentStart.CFrame = v309.AttachmentStart.Parent.CFrame:inverse() * v344
							v309.AttachmentEnd.CFrame = v309.AttachmentEnd.Parent.CFrame:inverse() * v345
							v309.Target:PivotTo(v345)
						end
						v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321
					end
					task.delay(0.5, function()
						-- upvalues: (copy) v_u_307, (ref) v_u_4, (ref) v_u_6
						if v_u_307 then
							v_u_4:Create(v_u_307, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
								["Value"] = 1
							}):Play()
							v_u_6:AddItem(v_u_307, 0.5)
						end
					end)
					v_u_68("lcl_destroyCrystalIndicator", "CrystalPitch", p_u_295)
					for _, v346 in p_u_295.Rig.PrimaryPart:GetChildren() do
						if v346:IsA("Sound") and v346.Name == "CrystalWindup" then
							v346:Stop()
							v346:Destroy()
						end
					end
					if typeof(v311) == "Instance" and v311.Parent then
						v311:Destroy()
					end
					if v310 then
						v310:Destroy()
						v_u_299.CFrame = v321
					end
					v_u_4:Create(v_u_308, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Value"] = 1
					}):Play()
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_308
						if v_u_308 and v_u_308.Parent then
							v_u_308:Destroy()
						end
					end)
					if v304 > 0.75 then
						task.delay(0.75, function()
							-- upvalues: (ref) v_u_10, (ref) p_u_295, (ref) v_u_4
							local v_u_347 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalThrowBump")
							v_u_4:Create(v_u_347, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Value"] = 1.03
							}):Play()
							task.delay(0.08, function()
								-- upvalues: (ref) v_u_4, (copy) v_u_347
								v_u_4:Create(v_u_347, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Value"] = 1
								}):Play()
								task.delay(0.22, function()
									-- upvalues: (ref) v_u_347
									if v_u_347 and v_u_347.Parent then
										v_u_347:Destroy()
									end
								end)
							end)
						end)
					end
					v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p_u_295)
				end)
			end
		end
	end
}
v294.Crystal = v348
v294.Axe = {
	["Name"] = "Hatchet",
	["Icon"] = "rbxassetid://132860556350463",
	["LayoutOrder"] = 2,
	["KeybindType"] = "AltAbility2",
	["Cooldown"] = 35,
	["CurrentRecharge"] = 0,
	["ChargeDuration"] = 0,
	["RechargeInverted"] = true,
	["Callback"] = function(p_u_349, _)
		-- upvalues: (copy) v_u_21, (copy) v_u_78, (copy) v_u_68, (copy) v_u_13, (copy) v_u_10, (copy) v_u_19, (copy) v_u_4, (copy) v_u_6, (copy) v_u_11, (copy) v_u_83, (copy) v_u_15, (copy) v_u_14, (copy) v_u_89, (copy) v_u_73, (copy) v_u_20
		local v_u_350 = p_u_349.Config.Axe
		if v_u_21 then
			p_u_349.AbilitiesDisabled = true
			v_u_78(p_u_349, "Draw")
			task.delay(0.4, function()
				-- upvalues: (ref) v_u_78, (copy) p_u_349
				v_u_78(p_u_349, "Swing")
			end)
			v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, true)
			v_u_13:ApplyStatus(p_u_349.Rig, "Resistance", {
				["Duration"] = v_u_350.Windup,
				["Level"] = 1
			})
			v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.WindupSpeed, "jdaw", v_u_350.Windup)
			v_u_19(v_u_350.Windup, function()
				-- upvalues: (copy) p_u_349, (ref) v_u_10, (copy) v_u_350, (ref) v_u_4, (ref) v_u_6, (ref) v_u_11, (ref) v_u_13, (ref) v_u_78, (ref) v_u_83, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_19
				p_u_349:PCallLocal("OnAxeChargeStart")
				local v_u_351 = false
				local v_u_352 = v_u_10:ApplyVelocity(p_u_349.Rig.PrimaryPart, v_u_350.DashSpeed)
				v_u_4:Create(v_u_352, TweenInfo.new(v_u_350.DashLength), {
					["LineVelocity"] = v_u_352.LineVelocity / 3
				}):Play()
				v_u_6:AddItem(v_u_352, v_u_350.DashLength)
				local v353 = v_u_11
				local v354 = p_u_349.Player
				local v362 = {
					["Size"] = Vector3.new(5, 7, 5),
					["CFrameOffset"] = CFrame.new(0, 0, -2.5),
					["Damage"] = function(p355)
						-- upvalues: (ref) v_u_350
						if p355.Name == "JohnDoe" then
							return v_u_350.DamageWife
						else
							return v_u_350.Damage
						end
					end,
					["Time"] = v_u_350.DashLength,
					["Knockback"] = 0,
					["HitMultiple"] = false,
					["Connections"] = {
						["Hit"] = function(p356)
							-- upvalues: (ref) v_u_13, (ref) v_u_78, (ref) p_u_349, (copy) v_u_352, (ref) v_u_351, (ref) v_u_83, (ref) v_u_350, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_10, (ref) v_u_19
							local v357 = v_u_13:PlayerHasStatus(p356, "Resonance")
							v_u_78(p_u_349, v357 and "ResonanceHit" or "DefaultHit")
							p_u_349:PCallLocal("OnAxeHit")
							v_u_352:Destroy()
							v_u_351 = true
							local v358 = 0
							if v357 and not p356:GetAttribute("StunnedDisabled") then
								v358 = v357.Level
								local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358
								if v358 == 3 then
									v_u_15:IncrementAchievementProgress(p_u_349.Player, "JaneDoeSuper3")
								end
								local v360 = { "ResonanceStun1", "ResonanceStun2", "ResonanceStun3" }
								if v360[v358] then
									v_u_78(p_u_349, v360[v358], {
										["Parent"] = p356.PrimaryPart
									})
								end
								v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})
								v_u_13:RemoveStatus(p356, "Resonance")
								v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", 0, 0)
								v_u_89(p_u_349, "Offensive", {
									["Money"] = 5
								}, "Hit Killer with Resonance as Jane Doe")
							else
								v_u_73(p356, v_u_350.NoResonanceStatuses)
								v_u_89(p_u_349, "Support", {
									["KillerChance"] = 0.25
								}, "Hit Killer with Hatchet as Jane Doe")
							end
							local v361 = v_u_350.HitRechargeLevels[v358 + 1]
							v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))
							v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagHit, true)
							v_u_19(v_u_350.EndlagHit, function()
								-- upvalues: (ref) p_u_349
								p_u_349.AbilitiesDisabled = false
							end)
						end,
						["Ended"] = function()
							-- upvalues: (ref) v_u_19, (ref) v_u_68, (ref) p_u_349, (ref) v_u_351, (ref) v_u_10, (ref) v_u_350
							v_u_19(0.3, function()
								-- upvalues: (ref) v_u_68, (ref) p_u_349
								v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, false)
							end)
							if not v_u_351 then
								p_u_349:PCallLocal("OnAxeMiss")
								v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagMiss, true)
								v_u_19(v_u_350.EndlagMiss, function()
									-- upvalues: (ref) p_u_349
									p_u_349.AbilitiesDisabled = false
								end)
							end
						end
					}
				}
				v353:CreateHitbox(v354, v362)
			end)
		elseif v_u_20 then
			p_u_349.Animations.Axe:Play()
			v_u_10:ToggleSprinting("JaneAxe", false)
		end
	end
}
v1.Abilities = v294
return v1]========]
end
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Modules]========])or child(object,[========[
Modules]========],"ModuleScript")
object=object:FindFirstChild([========[
StatusEffects]========])or child(object,[========[
StatusEffects]========],"ModuleScript")
object=object:FindFirstChild([========[
KillerExclusive]========])or child(object,[========[
KillerExclusive]========],"ModuleScript")
object=object:FindFirstChild([========[
Resonance]========])or child(object,[========[
Resonance]========],"ModuleScript")
object.Source=[========[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Util = require(ReplicatedStorage.Modules.Util)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Actors = require(ReplicatedStorage.Modules.Actors)
local t1 = {
	Data = {
		Duration = 40,
		MaxLevel = 3,
		Stackable = false,
		Description = "Increases stun duration for Jane's Hatchet depending on level.\nWears off once stunned.",
		StunDurations = {
			[1] = 2.5,
			[2] = 3.5,
			[3] = 4.5
		}
	}
}

function t1.Applied(p1) -- line: 24
	-- upvalues: RunService (copy), Debris (copy), Actors (copy), t1 (copy), Util (copy), Statuses (copy)
	if RunService:IsServer() then
		if p1.BellParticles then
			for _, v in pairs(p1.BellParticles) do
				v.Enabled = false
				Debris:AddItem(v, 1.75)
			end

			p1.BellParticles = nil
		end

		p1.BellParticles = {}

		local PrimaryPart = p1.Character.PrimaryPart

		if PrimaryPart and p1.Level == 3 then
			local clone = script.ParticleHolder.Level3.Glow:Clone()

			clone.Parent = PrimaryPart
			table.insert(p1.BellParticles, clone)
		end

		local v13 = script.ParticleHolder:FindFirstChild(`Level{ p1.Level }`)

		for _, child in pairs(p1.Character:GetChildren()) do
			if child:IsA("BasePart") and v13 then
				for _, child2 in (v13:GetChildren()) do
					if not child2:GetAttribute("RootPart") then
						local clone = child2:Clone()

						clone.Parent = child
						table.insert(p1.BellParticles, clone)
					end
				end
			end
		end

		local Applier = p1.Data.Applier
		local v20 = Applier and Actors.CurrentActors[Applier]

		if v20 and v20.ActorName == "JaneDoe" then
			if v20.Behavior and v20.Behavior.sv_ToggleCrystalEnabled then
				v20.Behavior:sv_ToggleCrystalEnabled(v20, "AntiStack", false)
			else
				warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
			end
		end

		p1.Appliers = p1.Appliers or {}
		table.insert(p1.Appliers, Applier)

		if t1.Data.MaxLevel == p1.Level then
			for _, child in (workspace.Players.Killers:GetChildren()) do
				if child == p1.Character or not Util:IsAlive(child) then
					continue
				end

				local v23 = Statuses:PlayerHasStatus(child, "Resonance")

				if not v23 or v23.Level ~= t1.Data.MaxLevel then
					return
				end
			end

			if true then
				for _, v in pairs(Actors.CurrentActors) do
					if v.ActorName == "JaneDoe" then
						if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
							v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", false)
						else
							warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
						end
					end
				end
			end
		end
	end
end
function t1.Removed(p2) -- line: 109
	-- upvalues: RunService (copy), Actors (copy)
	if RunService:IsServer() then
		for _, v in ipairs(p2.Appliers) do
			local v29 = v and Actors.CurrentActors[v]

			if v29 and v29.ActorName == "JaneDoe" then
				if v29.Behavior and v29.Behavior.sv_ToggleCrystalEnabled then
					v29.Behavior:sv_ToggleCrystalEnabled(v29, "AntiStack", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end

		for _, v in pairs(Actors.CurrentActors) do
			if v.ActorName == "JaneDoe" then
				if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
					v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end
	end

	if p2.BellParticles then
		for _, v in pairs(p2.BellParticles) do
			v.Enabled = false
			game.Debris:AddItem(v, 1.75)
		end

		p2.BellParticles = nil
	end
end

return t1

]========]
end
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Modules]========])or child(object,[========[
Modules]========],"ModuleScript")
object=object:FindFirstChild([========[
StatusEffects]========])or child(object,[========[
StatusEffects]========],"ModuleScript")
object=object:FindFirstChild([========[
Stunned]========])or child(object,[========[
Stunned]========],"ModuleScript")
object.Source=[========[
-- FCT lifecycle + UPD immunity timing. Existing combat damage behavior is preserved.
local RunService=game:GetService("RunService")
local Modules=game.ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Util=require(Modules.Util)
local Rules=require(script.Rules)
local Stunned={Data={Duration=6,MaxLevel=1,IsNegative=true,Stackable=false,TimeStackable=false,Hidden=false}}
local function actorFor(status)
 return Actors.CurrentActors[status.Player] or Actors.CurrentActors[status.Character]
end
local function sound(actor,name)
 local id=actor and actor.Config and actor.Config.Sounds and actor.Config.Sounds[name]
 if id and actor.Rig and actor.Rig.PrimaryPart then require(Modules.Sounds):Play(id,{Parent=actor.Rig.PrimaryPart}) end
end
local function cancelOverride(status)
 local thread=status.UnstunThread;status.UnstunThread=nil
 if thread and thread~=coroutine.running() then pcall(task.cancel,thread) end
end
function Stunned.Applied(status)
 if RunService:IsClient() then
  local actor=actorFor(status)
  local animation=actor and actor.Animations and actor.Animations.Stunned
  local behavior=actor and actor.Behavior
  if behavior then
   local callback=status.Data.StunDuration and type(animation)=="table" and animation.Cancel and behavior.OnStunnedEnd or behavior.OnStunned
   if callback then callback(behavior,actor,status.Data.StunDuration) end
  end
  if animation then
   if typeof(animation)=="table" then
    if status.Data.StunDuration and animation.Cancel then animation.Cancel:Play(0)
    else
     if animation.Start then animation.Start:Play(0) end
     if animation.Loop then animation.Loop:Play(0) end
     status.StunnedAnims=animation
    end
   else animation:Play(0) end
  end
  if not status.SpeedMultiplier then status.SpeedMultiplier=Util:CreateSpeedMultiplier(status.Player,0,"Stunned") end
  return
 end
 local character=status.Character
 if character.Parent and character.Parent.Name=="Killers"then
  local serial=(character:GetAttribute("FBStunSerial")or 0)+1
  character:SetAttribute("FBStunSerial",serial)
  Util:GiveInvincible(character,"FBStunned")
 end
 local actor=actorFor(status)
 -- Capture before Stunned attribute observers cancel the casting ability and clear its override.
 local override=actor and actor.Config and tonumber(actor.Config.StunDuration)
 if actor and actor.Behavior.GetStunOverride then override=actor.Behavior:GetStunOverride(actor) end
 if override and override>0 then status.Data.StunDuration=override end
 Util:GiveStackableAttribute(character,"StunnedDisabled","StunPort")
 character:SetAttribute("Stunned",true)
 if not actor then return end
 actor:DisableAbilities("Stunned",true)
 if actor.Behavior.OnStunned then actor.Behavior:OnStunned(actor,status.Data.StunDuration) end
 require(Modules.Sounds):PlayVoiceline(actor,"Stunned")
 sound(actor,"Stunned")
 override=override or (not actor.Behavior.GetStunOverride and tonumber(actor.Config.StunDuration) or nil)
 if override and override>0 then
  cancelOverride(status)
  status.UnstunThread=task.delay(override,function()
   status.UnstunThread=nil
   if not character.Parent or not character:GetAttribute("Stunned") then return end
   local statuses=require(Modules.Statuses)
   statuses:RemoveStatus(status.Player,"Stunned")
   local handled=actor.Behavior.OnUnstoppableBoost and actor.Behavior:OnUnstoppableBoost(actor)
   if not handled and not statuses:PlayerHasStatus(status.Player,"Speed") then statuses:ApplyStatus(status.Player,"Speed",{Level=1,Duration=3+Rules.CountSentinels(Actors.CurrentActors)}) end
   sound(actor,"StunEnded")
   if actor.Behavior.OnStunnedEnd then actor.Behavior:OnStunnedEnd(actor) end
  end)
  status.Data.StunDuration=override
 end
end
function Stunned.Removed(status)
 cancelOverride(status)
 if status.SpeedMultiplier then
  local multiplier=status.SpeedMultiplier;status.SpeedMultiplier=nil
  task.delay(status.StunnedAnims and status.StunnedAnims.End and .6 or .25,function()
   if multiplier.Parent then
    game.TweenService:Create(multiplier,TweenInfo.new(.75),{Value=1}):Play()
    game.Debris:AddItem(multiplier,.75)
   end
  end)
 end
 if status.StunnedAnims then
  for _,name in {"Start","Loop"} do if status.StunnedAnims[name] then status.StunnedAnims[name]:Stop() end end
  if status.StunnedAnims.End then status.StunnedAnims.End:Play() end
  status.StunnedAnims=nil
 end
 if RunService:IsServer() then
  local character=status.Character
  character:SetAttribute("Stunned",nil)
  if character.Parent and character.Parent.Name=="Killers"then
   local serial=character:GetAttribute("FBStunSerial")
   task.delay(1,function()
    if character.Parent and not character:GetAttribute("Stunned")and character:GetAttribute("FBStunSerial")==serial then Util:RemoveInvincible(character,"FBStunned")end
   end)
  end
  local duration=Rules.Duration(Rules.CountSentinels(Actors.CurrentActors),status.Data.ResonanceDuration)
  -- Replacing this named source cancels the old timer; unrelated immunity sources survive expiry.
  local humanoid=character:FindFirstChildOfClass("Humanoid")
  if character.Parent and humanoid and humanoid.Health>0 then Util:GiveStackableAttribute(character,"StunnedDisabled","StunPort",duration)
  else Util:RemoveStackableAttribute(character,"StunnedDisabled","StunPort") end
  local actor=actorFor(status)
  if actor then actor:DisableAbilities("Stunned",false) end
 end
end
function Stunned.Heartbeat() end
return Stunned
]========]
end
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Modules]========])or child(object,[========[
Modules]========],"ModuleScript")
object=object:FindFirstChild([========[
StatusEffects]========])or child(object,[========[
StatusEffects]========],"ModuleScript")
object=object:FindFirstChild([========[
SurvivorExclusive]========])or child(object,[========[
SurvivorExclusive]========],"ModuleScript")
object=object:FindFirstChild([========[
Subspaced]========])or child(object,[========[
Subspaced]========],"ModuleScript")
object.Source=[========[
local tweenInfo = TweenInfo.new(1)
local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 3,
		Stackable = false,
		Description = "Applies a pink tint to your screen with high contrast & disorients your screen if inflicted with Subspaced II or greater.\nEvery level of this status intensifies the effect, capping at Subspaced III.\nAlso makes you unable to hear chase & terror radius themes."
	}
}
local t2 = {
	[1] = {
		Default = {
			Brightness = 0.275,
			Contrast = 1,
			Saturation = -0.25
		},
		Epilepsy = {
			Brightness = 0.25,
			Contrast = 1,
			Saturation = -0.25
		}
	},
	[2] = {
		Default = {
			Brightness = 0.55,
			Contrast = 0.8,
			Saturation = -0.5
		},
		Epilepsy = {
			Brightness = 0.15,
			Contrast = 0.9,
			Saturation = -0.5
		}
	},
	[3] = {
		Default = {
			Brightness = 0.825,
			Contrast = 0.6,
			Saturation = -0.75
		},
		Epilepsy = {
			Brightness = 0.05,
			Contrast = 0.8,
			Saturation = -0.75
		}
	}
}

local function toggleChaseThemes(p1) -- line: 52
	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", not p1)
		end
	end
end

function t1.Applied(p2) -- line: 62
	-- upvalues: t2 (copy), tweenInfo (copy)
	if game["Run Service"]:IsClient() and (not p2.Blur or not p2.ColorCorrection) then
		if not p2.Blur or not p2.ColorCorrection then
			for _, child in pairs(game.Lighting:GetChildren()) do
				if child.ClassName:find("Effect") and not child:GetAttribute("originalVal") and not child.Name:find("SubspaceVFX") then
					child:SetAttribute("originalVal", child.Enabled)
					child.Enabled = false
				end
			end

			p2.Blur = Instance.new("BlurEffect")
			p2.Blur.Name = "SubspaceVFXBlur"
			p2.Blur.Size = 0
			p2.Blur.Parent = game.Lighting
			p2.ColorCorrection = Instance.new("ColorCorrectionEffect")
			p2.ColorCorrection.Name = "SubspaceVFXColorCorrection"
			p2.ColorCorrection:SetAttribute("IgnoredByInjuredSaturation", true)
			p2.ColorCorrection.Parent = game.Lighting
		end

		local SettingValue = require(game.ReplicatedStorage.Modules.Util):GetSettingValue("EpilepsyMode")
		local v11 = not SettingValue and "Default" or "Epilepsy"
		local v12 = t2[p2.Level] or t2[3]
		local v13 = v12[v11] or v12.Default

		p2.__highlights = {}
		p2.__connections = {}
		table.insert(p2.__connections, workspace.DescendantAdded:Connect(function(descendant) -- line: 91
			-- upvalues: p2 (copy)
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				descendant.FillTransparency = 1
				descendant.OutlineTransparency = 1
			end
		end))

		for _, descendant in (workspace:GetDescendants()) do
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				game.TweenService:Create(descendant, tweenInfo, {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()
			end
		end

		game.TweenService:Create(p2.Blur, TweenInfo.new(0.5), {
			Size = SettingValue and 2.5 * p2.Level or 4 * p2.Level
		}):Play()
		game.TweenService:Create(p2.ColorCorrection, TweenInfo.new(0.25), {
			Brightness = v13.Brightness,
			Contrast = v13.Contrast,
			Saturation = v13.Saturation,
			TintColor = SettingValue and Color3.new(1, 1, 1) or Color3.new(1, 0.6, 1)
		}):Play()

		if p2.Level > 1 then
			local u16 = math.clamp(p2.Level * 80, 85, not SettingValue and 500 or 250)
			local Unit = Vector3.new(math.random(-40, 40), math.random(-20, 20), math.random(-0, 0)).Unit

			task.spawn(function() -- line: 119
				-- upvalues: p2 (copy), Unit (copy), u16 (ref)
				local n1 = 0.016

				while p2.Blur and p2.Blur.Parent do
					local CurrentCamera = workspace.CurrentCamera

					CurrentCamera.CFrame = CurrentCamera.CFrame * CFrame.Angles(math.rad(Unit.X * u16 * n1), math.rad(Unit.Y * u16 * n1), (math.rad(Unit.Z * u16 * n1)))
					u16 -= u16 * n1 * 1.25
					n1 = task.wait()
				end
			end)
		end
	end

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", true)
		end
	end
end
function t1.Removed(p3) -- line: 133
	-- upvalues: tweenInfo (copy)
	if game["Run Service"]:IsServer() then
		return
	end

	for _, v in pairs({
		p3.Blur,
		p3.ColorCorrection
	}) do
		if v:IsA("BlurEffect") then
			game.TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = 0
			}):Play()
		elseif v:IsA("ColorCorrectionEffect") then
			game.TweenService:Create(v, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Brightness = 0,
				Contrast = 0,
				Saturation = 0,
				TintColor = Color3.new(1, 1, 1)
			}):Play()
		end

		game.Debris:AddItem(v, 1)
	end

	for _, child in pairs(game.Lighting:GetChildren()) do
		if child:GetAttribute("originalVal") then
			child.Enabled = child:GetAttribute("originalVal")
			child:SetAttribute("originalVal", nil)
		end
	end

	for v24, v25 in p3.__highlights or {} do
		if v24 and v24.Parent then
			game.TweenService:Create(v24, tweenInfo, {
				FillTransparency = v25.Fill,
				OutlineTransparency = v25.Outline
			}):Play()
			p3.__highlights[v24] = nil
		end
	end

	for _, v27 in p3.__connections or {} do
		v27:Disconnect()
	end

	p3.Blur = nil
	p3.ColorCorrection = nil

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", false)
		end
	end
end

return t1

]========]
end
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
 rig:SetAttribute("N7CloneEndsAt",deadline)
 local done=false
 local connections={}
 local function clear()
  if done then return end
  done=true
  for _,connection in connections do connection:Disconnect()end
  if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil)end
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
    cloneLabel.AnchorPoint=Vector2.new(.5,1);cloneLabel.Position=UDim2.fromScale(.5,-.05);cloneLabel.Size=UDim2.new(1,0,0,18);cloneLabel.Parent=button
   end
   cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)
  elseif cloneLabel then cloneLabel.Visible=false end
 end))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,ui.Destroying:Connect(cleanup))
 return cleanup
end
return Support
]========]
end
end
local function install()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Survivors/JaneDoe/Config]========],edits={{[========[
["Start"] = 20,]========],[========[
["Start"] = 20,
        ["StackPenalty"] = 0.1,]========]},{[========[
["DissonanceDuration"] = 10,]========],[========[
["DissonanceDuration"] = 12,]========]},{[========[
["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		}]========],[========[
["HitRechargeLevels"] = {
            5,10,15,20
        }]========]},{[========[
["StunStackPenalty"] = 0.125]========],[========[
["StunStackPenalty"] = 0.3,
        ["StunDurations"] = {2.25,3.25,4.25}]========]},{[========[
For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.]========],[========[
Starting Shatterpoint HP and Shatterpoint HP restored by abilities are reduced by 10% for each additional living Jane Doe.]========]},{[========[
stunned, stun immune, or have had]========],[========[
actively stunned or have had]========]},{[========[
format(v1.DissonanceDuration)]========],[========[
format(v1.Crystal.DissonanceDuration) .. "Fully stunning the Killer also starts or refreshes this global cooldown. Failed Resonance applications grant no Shatterpoint HP.\n"]========]},{[========[
Stunned for 2.5s]========],[========[
Stunned for 2.25s]========]},{[========[
Stunned for 3.5s, and Jane Doe will gain 20]========],[========[
Stunned for 3.25s, and Jane Doe will gain 15]========]},{[========[
Stunned for 4.5s, and Jane Doe will gain 30]========],[========[
Stunned for 4.25s, and Jane Doe will gain 20]========]},{[========[
The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.]========],[========[
Hatchet stun duration is reduced by %*%% for every additional living Jane Doe.]========]},{[========[
format(v1.Axe.StunStackPenalty)]========],[========[
format(v1.Axe.StunStackPenalty*100)]========]}}},
{path=[========[
ReplicatedStorage/Assets/Survivors/JaneDoe/Behavior]========],edits={{[========[
local v1 = {}]========],[========[
local JaneBalance=require(game.ReplicatedStorage.Modules.JaneBalance)
local v1 = {}]========]},{[========[
p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)]========],[========[
if v_u_21 or p_u_90.Rig:GetAttribute("ShatterpointHP")==nil then
        p_u_90.Rig:SetAttribute("ShatterpointHP",JaneBalance.Gain(p_u_90.Config.Shatterpoint.Start,JaneBalance.Count(p_u_90),p_u_90.Config.Shatterpoint.StackPenalty))
    end]========]},{[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end]========],[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("Stunned")then
                            v185=true
                        end]========]},{[========[
v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========],[========[
local crystalHitEligible=not v185]========]},{[========[
if v185 then]========],[========[
if not crystalHitEligible then]========]},{[========[
if p_u_176 and v186 >= 110 then]========],[========[
if not v185 and p_u_176 and v186 >= 110 then]========]},{[========[
v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})]========],[========[
local applied=v_u_13:ApplyStatus(p183,"Resonance",{Level=v187,Duration=v188,Applier=p_u_173.Player})
                            if applied then
                                JaneBalance.Cooldown(p183,v190)
                                v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========]},{[========[
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========],[========[
                            else
                                v_u_89(p_u_173,"Survivalist",{},"Crystal failed to apply Resonance")
                            end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========]},{[========[
end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))]========],[========[
end,
                ["Ended"]=function()
                    local maximum=v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
                    v_u_68("sv_RestoreCrystalHP","crystal",p_u_173,math.clamp(v_u_179,0,maximum))
                end
            }
        })]========]},{[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
]========],[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
        if not p265.Rig or not p265.Rig.Parent then return end
        p266=JaneBalance.Gain(p266,JaneBalance.Count(p265),p265.Config.Shatterpoint.StackPenalty)
]========]},{[========[
elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then]========],[========[
elseif (p265.Rig:GetAttribute("ShatterpointHP")or 0) <= 0 then]========]},{[========[
local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358]========],[========[
local v359 = JaneBalance.Stun(v_u_350,v358,JaneBalance.Count(p_u_349))]========]},{[========[
v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})]========],[========[
if v359>0 then v_u_13:ApplyStatus(p356,"Stunned",{Duration=v359})end]========]},{[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))]========],[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361)]========]},{[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value,]========],[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value+1,]========]},{[========[
v_u_314 = v_u_299.CFrame
						local v317]========],[========[
if workspace.CurrentCamera~=v_u_299 then return end
                        v_u_314 = v_u_299.CFrame
						local v317]========]},{[========[
local v321 = v_u_314]========],[========[
local function restoreCrystalCamera()
                        if workspace.CurrentCamera==v_u_299 then v_u_299.CFrame=v_u_314 end
                    end]========]},{[========[
v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321]========],[========[
v303 = v_u_3.Heartbeat:Wait()
                        restoreCrystalCamera()]========]},{[========[
v310:Destroy()
						v_u_299.CFrame = v321]========],[========[
v310:Destroy()
                        restoreCrystalCamera()]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/JaneDoe/Config]========],edits={{[========[
["Start"] = 20,]========],[========[
["Start"] = 20,
        ["StackPenalty"] = 0.1,]========]},{[========[
["DissonanceDuration"] = 10,]========],[========[
["DissonanceDuration"] = 12,]========]},{[========[
["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		}]========],[========[
["HitRechargeLevels"] = {
            5,10,15,20
        }]========]},{[========[
["StunStackPenalty"] = 0.125]========],[========[
["StunStackPenalty"] = 0.3,
        ["StunDurations"] = {2.25,3.25,4.25}]========]},{[========[
For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.]========],[========[
Starting Shatterpoint HP and Shatterpoint HP restored by abilities are reduced by 10% for each additional living Jane Doe.]========]},{[========[
stunned, stun immune, or have had]========],[========[
actively stunned or have had]========]},{[========[
format(v1.DissonanceDuration)]========],[========[
format(v1.Crystal.DissonanceDuration) .. "Fully stunning the Killer also starts or refreshes this global cooldown. Failed Resonance applications grant no Shatterpoint HP.\n"]========]},{[========[
Stunned for 2.5s]========],[========[
Stunned for 2.25s]========]},{[========[
Stunned for 3.5s, and Jane Doe will gain 20]========],[========[
Stunned for 3.25s, and Jane Doe will gain 15]========]},{[========[
Stunned for 4.5s, and Jane Doe will gain 30]========],[========[
Stunned for 4.25s, and Jane Doe will gain 20]========]},{[========[
The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.]========],[========[
Hatchet stun duration is reduced by %*%% for every additional living Jane Doe.]========]},{[========[
format(v1.Axe.StunStackPenalty)]========],[========[
format(v1.Axe.StunStackPenalty*100)]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/JaneDoe/Behavior]========],edits={{[========[
local v1 = {}]========],[========[
local JaneBalance=require(game.ReplicatedStorage.Modules.JaneBalance)
local v1 = {}]========]},{[========[
p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)]========],[========[
if v_u_21 or p_u_90.Rig:GetAttribute("ShatterpointHP")==nil then
        p_u_90.Rig:SetAttribute("ShatterpointHP",JaneBalance.Gain(p_u_90.Config.Shatterpoint.Start,JaneBalance.Count(p_u_90),p_u_90.Config.Shatterpoint.StackPenalty))
    end]========]},{[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end]========],[========[
if p183:GetAttribute("Dissonant") or p183:GetAttribute("Stunned")then
                            v185=true
                        end]========]},{[========[
v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========],[========[
local crystalHitEligible=not v185]========]},{[========[
if v185 then]========],[========[
if not crystalHitEligible then]========]},{[========[
if p_u_176 and v186 >= 110 then]========],[========[
if not v185 and p_u_176 and v186 >= 110 then]========]},{[========[
v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})]========],[========[
local applied=v_u_13:ApplyStatus(p183,"Resonance",{Level=v187,Duration=v188,Applier=p_u_173.Player})
                            if applied then
                                JaneBalance.Cooldown(p183,v190)
                                v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true]========]},{[========[
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========],[========[
                            else
                                v_u_89(p_u_173,"Survivalist",{},"Crystal failed to apply Resonance")
                            end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)]========]},{[========[
end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))]========],[========[
end,
                ["Ended"]=function()
                    local maximum=v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
                    v_u_68("sv_RestoreCrystalHP","crystal",p_u_173,math.clamp(v_u_179,0,maximum))
                end
            }
        })]========]},{[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
]========],[========[
function v1.sv_RestoreCrystalHP(_, p265, p266)
        if not p265.Rig or not p265.Rig.Parent then return end
        p266=JaneBalance.Gain(p266,JaneBalance.Count(p265),p265.Config.Shatterpoint.StackPenalty)
]========]},{[========[
elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then]========],[========[
elseif (p265.Rig:GetAttribute("ShatterpointHP")or 0) <= 0 then]========]},{[========[
local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358]========],[========[
local v359 = JaneBalance.Stun(v_u_350,v358,JaneBalance.Count(p_u_349))]========]},{[========[
v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})]========],[========[
if v359>0 then v_u_13:ApplyStatus(p356,"Stunned",{Duration=v359})end]========]},{[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))]========],[========[
v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361)]========]},{[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value,]========],[========[
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value+1,]========]},{[========[
v_u_314 = v_u_299.CFrame
						local v317]========],[========[
if workspace.CurrentCamera~=v_u_299 then return end
                        v_u_314 = v_u_299.CFrame
						local v317]========]},{[========[
local v321 = v_u_314]========],[========[
local function restoreCrystalCamera()
                        if workspace.CurrentCamera==v_u_299 then v_u_299.CFrame=v_u_314 end
                    end]========]},{[========[
v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321]========],[========[
v303 = v_u_3.Heartbeat:Wait()
                        restoreCrystalCamera()]========]},{[========[
v310:Destroy()
						v_u_299.CFrame = v321]========],[========[
v310:Destroy()
                        restoreCrystalCamera()]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/KillerExclusive/Resonance]========],edits={{[========[
[1] = 2.5,
			[2] = 3.5,
			[3] = 4.5]========],[========[
[1] = 2.25,
            [2] = 3.25,
            [3] = 4.25]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/Stunned]========],edits={{[========[
character:SetAttribute("Stunned",true)]========],[========[
character:SetAttribute("Stunned",true)
 require(Modules.JaneBalance).OnKillerStunned(character)]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/SurvivorExclusive/Subspaced]========],edits={{[========[
TintColor = SettingValue and Color3.new(1, 1, 1) or Color3.new(1, 0.6, 1)]========],[========[
TintColor = Color3.new(1, 0.6, 1)]========]}}},
{path=[========[
ReplicatedStorage/Modules/GameplayPolish]========],edits={{[========[
rig:SetAttribute("N7CloneEndsAt",deadline)]========],[========[
rig:SetAttribute("N7CloneDuration",duration)
 rig:SetAttribute("N7CloneEndsAt",deadline)]========]},{[========[
if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil)end]========],[========[
if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil);rig:SetAttribute("N7CloneDuration",nil)end]========]},{[========[
cloneLabel.AnchorPoint=Vector2.new(.5,1);]========],[========[
cloneLabel.ZIndex=20
    local bar=Instance.new("Frame");bar.Name="LifespanBar";bar.BorderSizePixel=0;bar.BackgroundColor3=Color3.fromRGB(35,35,35);bar.Size=UDim2.new(1,0,0,4);bar.Position=UDim2.fromScale(0,1);bar.ZIndex=21;bar.Parent=cloneLabel
    local fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(125,235,255);fill.Size=UDim2.fromScale(1,1);fill.ZIndex=22;fill.Parent=bar
    cloneLabel.AnchorPoint=Vector2.new(.5,1);]========]},{[========[
cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)]========],[========[
cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)
   local total=character:GetAttribute("N7CloneDuration")or 10
   cloneLabel.LifespanBar.Fill.Size=UDim2.fromScale(math.clamp(left/math.max(.01,total),0,1),1)]========]}}}}
local helperSource=[========[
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
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("JaneBalance")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different JaneBalance helper exists. Nothing changed.")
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
if #planned==0 and existing then print("Jane, pink Subspaced and clone lifespan bar update already installed.");return end
local backup=Instance.new("Folder");backup.Name="JaneSubspaceBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="JaneBalance";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Jane updated, Crystal Pitch camera corrected, Subspaced tinted pink in both effect modes, and n7 clone lifespan bar added. Save and restart Play. Backup: "..backup:GetFullName())

end
setup();install();install()
assert(game.ReplicatedStorage.Assets.Survivors.JaneDoe.Config.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v1 = {
	["DisplayName"] = "Jane Doe",
	["Quote"] = "\"Do you still hold on to that fleeting light?\"",
	["Credits"] = "AlexisFunny, sayso_1230, SoyS3BASTIAN, OutIaw_Nova and AerelisVA",
	["RenderImage"] = "rbxassetid://71544296474381",
	["Price"] =67,
	["Class"] = "Sentinel",
	["Locked"] = true,
	["DisplayPrice"] = true,
	["LockedText"] = "Unlock after completing Jane Doe\'s Quests in the Basement. (Found on the side of the Cabin)",
	["Health"] = 60,
	["Speed"] = 12,
	["SilencedTag"] = "JaneDoeSilenced",
	["UI"] = {
		["BaseHealth"] = script.UI.Health,
		["CrystalHeart"] = script.UI.CrystalHeart,
		["CrystallizedBar"] = script.UI.Crystallized
	},
	["Shatterpoint"] = {
		["Max"] = 30,
		["Start"] = 20,
        ["StackPenalty"] = 0.1,
		["DamageMult"] = 0.6,
		["BrokenTime"] = 40
	},
	["Crystal"] = {
		["Damage"] = 0,
		["EquipCooldown"] = 2,
		["AbilityDebounce"] = 0.05,
		["ChannelTime"] = 0.2,
		["DissonanceDuration"] = 12,
		["MaximumHoldTime"] = 2,
		["CrystalChargeVFX"] = script.VFX.Charge,
		["CrystalExplosionVFX"] = script.VFX.Explosion,
		["SpeedMult"] = 0.9,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.5,
		["ProjectileLifetime"] = 6.5,
		["SurvivorHighlightTime"] = 3,
		["KillerHighlightTime"] = 3,
		["SelfHighlightTime"] = 3,
		["SurvivorBuffs"] = {
			["Purified"] = {
				["Level"] = 1,
				["Duration"] = 3
			}
		},
		["SurvivorHeal"] = 0,
		["StatusMaxDuration"] = 30,
		["StatusAddDuration"] = 30,
		["StatusMaxLevel"] = 3,
		["HitKillerRecharge"] = 3,
		["HitSurvivorRecharge"] = 2,
		["AxeDebounce"] = 8,
		["Endlag"] = 0.15,
		["CrystalTemplateSurvivor"] = script.CrystalTemplateSurvivor,
		["CrystalTemplateKiller"] = script.CrystalTemplateKiller,
		["ChargeUI"] = script.ChargeDisplay,
		["ChargeVFX"] = script.AimIndicator,
		["MinSpeed"] = 35,
		["MaxSpeed"] = 250,
		["MinSplash"] = 6,
		["MaxSplash"] = 10,
		["MinChargeTime"] = 0.25,
		["MaxChargeTime"] = 2,
		["ChargeSpeedMult"] = 0.75,
		["ProjectileArc"] = 40
	},
	["Axe"] = {
		["Damage"] = 25,
		["DamageWife"] = 10,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.25,
		["DashSpeed"] = 90,
		["DashLength"] = 0.25,
		["EndlagMiss"] = 1.2,
		["EndlagHit"] = 0.6,
		["EndlagSlowness"] = 0.75,
		["HitRechargeLevels"] = {
            5,10,15,20
        },
		["NoResonanceStatuses"] = {
			["Helpless"] = {
				["Duration"] = 2
			},
			["Slowness"] = {
				["Duration"] = 2,
				["Level"] = 2
			}
		},
		["ResonanceStatuses"] = {
			["Stunned"] = {
				["Duration"] = 1.5
			}
		},
		["StunStackPenalty"] = 0.3,
        ["StunDurations"] = {2.25,3.25,4.25}
	},
	["Expressions"] = {
		["Happy"] = "rbxassetid://125960986904591",
		["Default"] = "rbxassetid://98066770740677",
		["Hurt"] = "rbxassetid://116237039880946",
		["Injured"] = "rbxassetid://130362664593971",
		["Dead"] = "rbxassetid://101586579828855",
		["Drinking"] = "rbxassetid://130133276094543",
		["Focus"] = "rbxassetid://73118711618481",
		["Sad"] = "rbxassetid://117148619091006"
	},
	["Follower"] = {
		["InitialDistance"] = 10,
		["MaintainDistance"] = 60,
		["FootstepDistance"] = 3.5,
		["FootstepTemplate"] = script.Footstep,
		["FootstepSpeed"] = 1.05,
		["FootstepAccel"] = 0.1,
		["FootstepDecay"] = 0.5,
		["FootstepFadeSpeed"] = 1.65,
		["FootstepMaxTransparency"] = 0.65,
		["FootstepLifetime"] = 15,
		["FootstepDisappearLifetime"] = 25,
		["FootstepColor"] = {
			["Survivalist"] = Color3.new(1, 0.968627, 0),
			["Sentinel"] = Color3.new(0.72549, 0, 0),
			["Support"] = Color3.new(0.313725, 1, 0.239216)
		}
	},
	["Animations"] = {
		["Axe"] = "rbxassetid://132256099401529",
		["CrystalThrowCharge"] = "rbxassetid://135345787924593",
		["CrystalThrow"] = "rbxassetid://91081703577244"
	},
	["Sounds"] = {
		["Draw"] = "rbxassetid://76379715457515",
		["Swing"] = "rbxassetid://94765556012798",
		["ResonanceStun1"] = "rbxassetid://76527717477593",
		["ResonanceStun2"] = "rbxassetid://128075551540549",
		["ResonanceStun3"] = "rbxassetid://138198711606556",
		["DefaultHit"] = "rbxassetid://126964476237069",
		["CrystalWindup"] = {
			["SoundId"] = "rbxassetid://125731634464518",
			["Volume"] = 0.65
		},
		["CrystalAmbience"] = "rbxassetid://107491091905317",
		["CrystalFire"] = "rbxassetid://112743771083364",
		["CrystalHitKiller"] = "rbxassetid://71755198326416",
		["CrystalImpact"] = "rbxassetid://73534888421649",
		["CrystalNotif"] = {
			["SoundId"] = "rbxassetid://85295518950172",
			["RollOffMaxDistance"] = 500,
			["RollOffMode"] = Enum.RollOffMode.Linear,
			["Volume"] = 0.35
		},
		["ShatterDamagedSmall"] = {
			"rbxassetid://125363726771347",
			"rbxassetid://117185916499584",
			"rbxassetid://112842587714571",
			"rbxassetid://107110968189406"
		},
		["ShatterDamagedBig"] = {
			"rbxassetid://125164254852943",
			"rbxassetid://119983604247211",
			"rbxassetid://132013114416132",
			"rbxassetid://121822577999863"
		},
		["ShatterBroken"] = "rbxassetid://123194398104143",
		["ShatterRepair"] = "rbxassetid://77687944468796",
		["ShatterCharge"] = "rbxassetid://106523875468227"
	},
	["TextInteractions"] = {
		["Requests"] = {
			["ElliotPizza"] = {
				"Elliot, do you still have a pizza slice?",
				"Excuse me, how many more slices do you have?",
				"I.. need some help, could you spare a slice?",
				"You are far stronger than you think, no matter what happens.",
				"May you hand me a slice?"
			},
			["BuildermanSentry"] = {
				"... A sentry is needed here.",
				"Help the others and place down a sentry.",
				"You need to place a sentry here, Builderman.",
				"Instead of standing there, set up your sentry.",
				"Your assistance is needed, so put down a sentry and help."
			},
			["BuildermanDispenser"] = {
				"We need a dispenser here, Builderman.",
				"Place your Dispenser. Hurry.",
				"You\226\128\153re needed, Builderman. Put down a Dispenser.",
				"A Dispenser is needed here. Do your part.",
				"Stop standing there and place your Dispenser"
			},
			["DusekkarProtection"] = {
				"Dusekkar, your magic would be helpful here.",
				"Can you cast your shield on me? That would be appreciated.",
				"Your force field would be useful here.",
				"I need your assistance, Dusekkar, cast your shield.",
				"Dusekkar, using your force field would be a great help. "
			},
			["HemmorhageAsk"] = {
				"Ha... My wounds need tending to... could you help?",
				"I can\'t wrap this... I could use some assistance here.",
				"Tch... I need some help with this deep wound.",
				"Hey, this wound is growing... can you help me with this?",
				"I\'ve done what I can for this wound... I need your help with it..."
			}
		},
		["Thanks"] = {
			["Regular"] = {
				"Thank you.",
				"I appreciate it.",
				"Stay aware.",
				"This means alot, Thanks.",
				"I\'ll remember this.",
				"I\'ll make it last."
			},
			["DusekkarProtection"] = {
				{
					"Dusekkar: The one who worried the most, ROBLOX\'s issues was something foremost.",
					"JaneDoe: ...",
					"JaneDoe: Of course I worried about ROBLOX.",
					"JaneDoe: Someone had to."
				},
				{ "Dusekkar: Stay sound, the killer is inbound.", "JaneDoe: Thanks." }
			},
			["BuildermanDispenser"] = {
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: I\'ll always be here for you, Jane.",
					"JaneDoe: Here for me? Where were you for the \226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136?!",
					"JaneDoe: What about Doombringer? How is he doing...?",
					"Builderman: He\'s... I... mh...",
					"JaneDoe: Focus."
				}
			},
			["BuildermanSentry"] = {
				{
					"JaneDoe: ...",
					"Builderman: Jane.., I\'ve been worried about you an-",
					"JaneDoe: No.",
					"JaneDoe: I am the last person you should be concerned with.",
					"Builderman: ... Ho- How have you been holding up?",
					"JaneDoe: ..."
				},
				{ "Builderman: There we go, all set up!", "JaneDoe: Tch..." },
				{ "JaneDoe: ...", "Builderman: N-no problem..." }
			}
		}
	}
}
v1.Information = {
	{
		["Separator"] = "GENERAL INFO"
	},
	{
		["Header"] = "JANE DOE",
		["Text"] = "A former tester for ROBLOX, one that was drowning in obsession and isolation. After gaining her ring, a reminder of who she is chasing after, Jane now has a new resolve. Utilizing the same corruption that once took <font color=\"rgb(248,217,109)\">Him</font> away, Jane is able to create openings for her hatchet from a distance and self-sustain through landing her abilities. \n"
	},
	{
		["Header"] = "STATS",
		["Text"] = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v1.Health or 100) .. ("Regular Speed: %*\n"):format(v1.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v1.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v1.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v1.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v1.StaminaGain or 20)
	},
	{
		["Separator"] = "PASSIVES"
	},
	{
		["Header"] = "DIGITAL FOOTPRINT",
		["Quote"] = "\226\128\156JANE DOE TURNED SCARY AFTER MARCH 18!\226\128\157 - Some Robloxian",
		["Text"] = "Jane Doe is able to see the footprints of the Killer.\n"
	},
	{
		["Header"] = "SHATTERPOINT",
		["Quote"] = "\"Throw everything you\226\128\153ve got at me, I\226\128\153ve got nothing to lose.\" - Jane",
		["Text"] = "Jane Doe has a unique health type that is unable to be healed by outside means, but has 40% damage reduction.\n" .. ("Jane Doe spawns with %* Shatterpoint HP and is able to restore it by landing her abilities, up to a maximum of %* Shatterpoint HP.\n"):format(v1.Shatterpoint.Start, v1.Shatterpoint.Max) .. ("If Jane Doe completely loses all of her Shatterpoint HP, <b>she is unable to restore it for %*s.</b>\n"):format(v1.Shatterpoint.BrokenTime) .. "Starting Shatterpoint HP and Shatterpoint HP restored by abilities are reduced by 10% for each additional living Jane Doe.\n"
	},
	{
		["Separator"] = "ABILITIES"
	},
	{
		["Image"] = "rbxassetid://105915329809523",
		["Header"] = "CRYSTAL PITCH",
		["Quote"] = "\"The same corruption that had taken over <font color=\"rgb(248,217,109)\">Him</font>, was repurposed by me.\" - Jane",
		["Text"] = "Cooldown: 16s\n" .. ("Projectile Lifetime: %*s\n"):format(v1.Crystal.ProjectileLifetime) .. "Jane Doe takes out a crystal and pitches it, with the crystal exploding in a radius upon impact with a Killer or surface.\n" .. ("The crystal is initially a slow projectile with a heavy arc, but Jane Doe is able to empower the crystal by holding down the ability and charging it for up to %*s, which increases the speed and explosion radius of the crystal but slows Jane Doe by 30%% while charging.\n"):format(v1.Crystal.MaxChargeTime) .. ("If the crystal hits a survivor, they are granted <b>Purified I</b> for %*s and Jane Doe gains %* Shatterpoint HP.\n"):format(v1.Crystal.SurvivorBuffs.Purified.Duration, v1.Crystal.HitSurvivorRecharge) .. ("If the crystal hits the Killer, they are inflicted with a stack of <b>Resonance</b> and Jane Doe gains %* Shatterpoint HP while also revealing her aura to the Killer for %*s.\n"):format(v1.Crystal.HitKillerRecharge, v1.Crystal.SelfHighlightTime) .. "Hitting the Killer with the crystal from at least 110 studs away will inflict them with two stacks of <b>Resonance</b> instead of just one.\n" .. ("<b>Resonance</b> has a duration of %*s, and repeated applications of <b>Resonance</b> refresh the duration and increase the level of the status by 1, up to a maximum of <b>Resonance III</b>.\n"):format(v1.Crystal.StatusMaxDuration) .. ("<b>Resonance</b> is unable to be applied to the Killer if they are actively stunned or have had <b>Resonance</b> applied to them within the last %*s.\n"):format(v1.Crystal.DissonanceDuration) .. "Fully stunning the Killer also starts or refreshes this global cooldown. Failed Resonance applications grant no Shatterpoint HP.\n"
	},
	{
		["Image"] = "rbxassetid://132860556350463",
		["Header"] = "HATCHET",
		["Quote"] = "\"I wasn\'t going to sit idly, I need to finish this. No matter what.\"",
		["Text"] = "Cooldown: 35s \n" .. ("Damage: %* \n"):format(v1.Axe.Damage) .. ("Jane Doe will equip her Axe, gain <b>Resistance I</b> and after a %*s windup, lunge forward while swinging her Axe.\n"):format(v1.Axe.Windup) .. "If the Axe hits a Killer, it will apply <b>Helpless I</b> and <b>Slowness II</b> for 2s and restore 5 Shatterpoint HP.\n" .. "However, the effects of the Axe scale significantly depending on the amount of <b>Resonance</b> applied to the Killer.\n" .. "If the Killer has <b>Resonance I</b>, they will be Stunned for 2.25s, and Jane Doe will gain 10 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance II</b>, they will be Stunned for 3.25s, and Jane Doe will gain 15 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance III</b>, they will be Stunned for 4.25s, and Jane Doe will gain 20 Shatterpoint HP.\n" .. ("Hatchet stun duration is reduced by %*%% for every additional living Jane Doe.\n"):format(v1.Axe.StunStackPenalty*100)
	}
}
return v1]========],[========[
ReplicatedStorage/Assets/Survivors/JaneDoe/Config]========])
assert(game.ReplicatedStorage.Assets.Survivors.JaneDoe.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

require(game.ReplicatedStorage.GlobalTypes)
local JaneBalance=require(game.ReplicatedStorage.Modules.JaneBalance)
local v1 = {}
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("TweenService")
local v_u_5 = game:GetService("Players")
local v_u_6 = game:GetService("Debris")
game:GetService("Lighting")
game:GetService("CollectionService")
game:GetService("UserInputService")
local v_u_7 = require(v2.Modules.Misc.Shake)
local v_u_8 = require(v2.Modules.Sounds)
local v_u_9 = require(v2.Modules.Actors)
require(v2.Modules.Ragdolls)
require(v2.Modules.Schematics.Lighting)
local v_u_10 = require(v2.Modules.Util)
require(v2.Systems.Character.Game.Sprinting)
local v_u_11 = require(v2.Modules.Hitboxes)
local v_u_12 = require(v2.Modules.Misc.Maid)
local v_u_13 = require(v2.Modules.Statuses)
local v_u_14 = require(v2.Modules.Network)
local v_u_15 = require(v2.Modules.AchievementUtil)
local v_u_16 = require(v2.Modules.Projectiles)
local v_u_17 = RaycastParams.new()
v_u_17.FilterType = Enum.RaycastFilterType.Exclude
v_u_17.FilterDescendantsInstances = { workspace.Players }
v_u_17.CollisionGroup = "Survivors"
v_u_17.RespectCanCollide = true
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local v_u_18 = task.spawn
local v_u_19 = task.delay
local _ = coroutine.close
local v_u_20 = v_u_3:IsClient()
local v_u_21 = v_u_3:IsServer()
local v_u_22 = v_u_3:IsStudio()
TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)
local v_u_23
if v_u_20 then
	v_u_23 = v_u_5.LocalPlayer
else
	v_u_23 = v_u_20
end
if v_u_20 then
	local _ = workspace.CurrentCamera
end
local function v_u_43(p24, p25, p26, p27)
	local v28 = p27 ^ 2
	local v29 = p25 * p27
	local v30 = 0.5 * p24 * v28 + v29 + p26
	local v31 = v30 - (p24 * v28 + v29) / 3
	local v32 = (0.125 * p24 * v28 + 0.5 * v29 + p26 - 0.125 * (p26 + v30)) / 0.375 - v31
	local v33 = (v32 - p26).magnitude
	local v34 = (v31 - v30).magnitude
	local v35 = (p26 - v30).unit
	local v36 = (v32 - p26).unit
	local v37 = v36:Cross(v35).unit
	local v38 = (v31 - v30).unit
	local v39 = v38:Cross(v35).unit
	local v40 = v37:Cross(v36).unit
	local v41 = CFrame.new(p26.x, p26.y, p26.z, v36.x, v37.x, v40.x, v36.y, v37.y, v40.y, v36.z, v37.z, v40.z)
	local v42 = CFrame.new(v30.x, v30.y, v30.z, v38.x, v39.x, v40.x, v38.y, v39.y, v40.y, v38.z, v39.z, v40.z)
	return v33, -v34, v41, v42
end
local function v_u_62(p44, p45, p46, p47)
	-- upvalues: (copy) v_u_43
	local v48 = p46
	local v49 = {}
	local v50 = 5
	for v51 = 0.05, 5, 0.05 do
		local v52 = v51 ^ 2
		local v53 = p45 * v51
		local v54 = p44 * 0.5 * v52 + v53 + p46
		local v55 = v54.x
		local v56 = v54.y
		local v57 = v54.z
		local v58 = vector.create(v55, v56, v57)
		local v59 = v58 - v48
		local v60 = workspace:Raycast(v48, v59, p47)
		if v60 then
			v50 = v51 - 0.05 + (v60.Position - v48).Magnitude / v59.Magnitude * 0.05
			local v61 = v60.Position
			table.insert(v49, v61)
			break
		end
		table.insert(v49, v58)
		v48 = v58
	end
	return v49, v_u_43(p44, p45, p46, v50)
end
local function v_u_68(p_u_63, p64, p_u_65, ...)
	local v66, v67 = pcall(function(...)
		-- upvalues: (copy) p_u_65, (copy) p_u_63
		if p_u_65.Behavior[p_u_63] then
			return p_u_65.Behavior[p_u_63](p_u_65.Behavior, p_u_65, ...)
		end
	end, ...)
	if v66 then
		return v67
	end
	warn((("[%*]: Failed to call .%*() due to: %*"):format(p64, p_u_63, v67)))
end
local function v_u_73(p69, p70)
	-- upvalues: (copy) v_u_13
	for v71, v72 in pairs(p70) do
		v_u_13:ApplyStatus(p69, v71, v72)
	end
end
local function v_u_78(p74, p75, p76)
	-- upvalues: (copy) v_u_10, (copy) v_u_8
	if p74.Rig and (p74.Rig.Parent and p74.Rig.PrimaryPart) then
		local v77 = v_u_10:CopyTable(p76 or {
			["PlaybackSpeed"] = 0.975 + Random.new():NextNumber() * 0.04999999999999993,
			["Volume"] = 0.35
		})
		v77.Parent = p74.Rig.PrimaryPart
		return v_u_8:Play(p74.Config.Sounds[p75], v77)
	end
end
local function v_u_83(p79)
	-- upvalues: (copy) v_u_9
	local v80 = 0
	for _, v81 in pairs(v_u_9.CurrentActors) do
		local v82 = v81.Rig
		if v82 then
			v82 = v81.Rig:FindFirstChild("Humanoid")
		end
		if p79.ActorName == v81.ActorName and (v82 and v82.Health > 0) then
			v80 = v80 + 1
		end
	end
	return v80
end
local function v_u_89(p84, p85, p86, p87)
	-- upvalues: (copy) v_u_10, (copy) v_u_9
	local v88 = v_u_10:MergeTables({
		["Action"] = p87,
		["RewardType"] = p85
	}, p86 or {})
	v_u_9:IncrementActorStats(p84.Player, v88)
end
function v1.Created(_, p_u_90)
	-- upvalues: (copy) v_u_12, (copy) v_u_21, (copy) v_u_14, (copy) v_u_68, (copy) v_u_22, (copy) v_u_20, (copy) v_u_23, (copy) v_u_10, (copy) v_u_4, (copy) v_u_3, (copy) v_u_9, (copy) v_u_17, (copy) v_u_6
	p_u_90.Maid = v_u_12.new()
	p_u_90.Meta = {}
	p_u_90.Instances = {}
	p_u_90.State = {}
	p_u_90.NetworkConnections = {}
	p_u_90.ConnectionDictionary = {}
	p_u_90.State.Footsteps = {}
	p_u_90.State.TrackedFootsteps = {}
	p_u_90.State.IsCrystalEquipped = false
	p_u_90.State.CrystalMode = "Survivor"
	p_u_90.State.IsChargingCrystal = false
	p_u_90.State.KillerCrystalDisabled = false
	p_u_90.State.Shattered = false
	p_u_90.State.CrystalFullChargeTime = nil
	if v_u_21 or p_u_90.Rig:GetAttribute("ShatterpointHP")==nil then
        p_u_90.Rig:SetAttribute("ShatterpointHP",JaneBalance.Gain(p_u_90.Config.Shatterpoint.Start,JaneBalance.Count(p_u_90),p_u_90.Config.Shatterpoint.StackPenalty))
    end
	p_u_90.Rig:SetAttribute("ShatterpointResistance", p_u_90.Config.Shatterpoint.DamageMult)
	p_u_90.Rig:AddTag(p_u_90.Config.SilencedTag)
	if v_u_21 then
		p_u_90.DisabledAbilities = {}
		p_u_90.State.CrystalStoppers = {}
		p_u_90.State.LastCrystalEquipped = 0
		p_u_90.State.ResonanceCooldowns = {}
		function p_u_90.PCallAllClients(_, p91, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireAllClientConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", p91, ...)
		end
		function p_u_90.PCallLocal(_, p92, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireClientConnection(p_u_90.Player, ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", p92, ...)
		end
		p_u_90.NetworkConnections.CrystalInput = { ("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p93, p94)
			-- upvalues: (copy) p_u_90, (ref) v_u_68, (ref) v_u_22
			if p93 == p_u_90.Player then
				if os.clock() - p_u_90.State.LastCrystalEquipped < p_u_90.Config.Crystal.ChannelTime then
					return
				elseif p94 > 1 or p94 < 0 then
					p93:Kick("Bloodbath is a 1.9-2.1 Extreme Demon mega-collaboration level hosted, verified and published by Riot on 12 August 2015.[1] Following its verification, it was initially placed at #1 on the Official Extreme and Insane Demon Records List (nowadays known as the Demonlist). Barely any other level would challenge this position for over a year until Sakupen Hell was released, marking the beginning of Bloodbath\'s descent in perceived difficulty. It is the second instalment of the community-designated \'Apocalyptic Trilogy\' of similarly-themed Extreme Demon levels, succeeding Cataclysm and preceding aftermath. A buffed and extended remake, Bloodlust, was verified by knobbelboy and released in 2.1.")
					return
				elseif p_u_90.State.IsCrystalEquipped then
					v_u_68("sv_OnCrystalFire", "JaneDoe/CrystalFire", p_u_90, p94)
				elseif v_u_22 then
					warn("[Jane Doe]: Where yo crystal at?")
				end
			else
				return
			end
		end)
	elseif v_u_20 then
		local v95 = p_u_90.Player == v_u_23
		p_u_90.NetworkConnections.PCallAllClients = { ("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p96, ...)
			-- upvalues: (ref) v_u_68, (copy) p_u_90
			v_u_68("cl_" .. p96, "JaneDoe", p_u_90, ...)
		end)
		if v95 then
			p_u_90.State.ShatterpointHP = p_u_90.Config.Shatterpoint.Max
			p_u_90.Cache.FootstepSpeed = v_u_10:CreateSpeedMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepBoost")
			p_u_90.Cache.FootstepFOV = v_u_10:CreateFOVMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepFOV")
			p_u_90.NetworkConnections.PCallLocal = { ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
			v_u_14:SetConnection(("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p97, ...)
				-- upvalues: (ref) v_u_68, (copy) p_u_90
				v_u_68("lcl_" .. p97, "JaneDoe", p_u_90, ...)
			end)
			local v_u_98 = v_u_23.PlayerGui
			local v_u_99 = nil
			local v_u_100 = nil
			local v_u_101 = nil
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (ref) v_u_99, (copy) p_u_90, (ref) v_u_100, (ref) v_u_101
				local v102 = v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_99 = p_u_90.Config.UI.CrystalHeart:Clone()
				v_u_99.Parent = v102.Bars.Health
				v_u_100 = p_u_90.Config.UI.CrystallizedBar:Clone()
				v_u_100.Parent = v102.Bars.Health
				v_u_101 = p_u_90.Config.UI.BaseHealth:Clone()
				v_u_101.Parent = v102.Bars.Health
			end)
			local v_u_103 = nil
			local v_u_104 = false
			local function v_u_115(p105)
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_101, (ref) v_u_103, (ref) v_u_4, (ref) v_u_104
				if v_u_98.TemporaryUI:FindFirstChild("PlayerInfo") then
					local v106 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health:FindFirstChild("Overheal")
					if v106 then
						if p105 then
							local v_u_107 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v_u_107 then
								return
							end
							v106.Position = UDim2.new(1, 0, -0.37, -4)
							local v108 = v_u_101
							local v109 = v_u_107.Health
							v108.Text = ("%*/%*"):format(math.floor(v109), v_u_107.MaxHealth)
							v_u_103 = v_u_107:GetPropertyChangedSignal("Health"):Connect(function()
								-- upvalues: (ref) v_u_101, (copy) v_u_107
								local v110 = v_u_101
								local v111 = v_u_107.Health
								v110.Text = ("%*/%*"):format(math.floor(v111), v_u_107.MaxHealth)
							end)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
							v_u_101.Position = UDim2.fromScale(0.9, -0.01)
							v_u_4:Create(v_u_101, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Position"] = UDim2.fromScale(1, -0.01),
								["TextTransparency"] = 0,
								["TextStrokeTransparency"] = 0
							}):Play()
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", true)
						else
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", nil)
							if v_u_103 then
								v_u_103:Disconnect()
								v_u_103 = nil
							end
							local v112 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
							if not v112 then
								return
							end
							local v113 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v113 then
								return
							end
							local v114 = v113.Health
							v112.Text = ("%*/%*"):format(math.floor(v114), v113.MaxHealth)
							v106.Position = UDim2.new(1, 0, 0.083, -4)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
						end
						v_u_104 = p105
					end
				else
					return
				end
			end
			local v_u_116 = 0
			local v_u_117 = false
			local v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
			local v_u_119 = NumberSequence.new(1)
			local function v_u_122()
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (ref) v_u_100, (copy) v_u_115, (ref) v_u_104
				local v120 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
				p_u_90.State.ShatterpointHP = v_u_118
				if v_u_118 <= 0 then
					v_u_117 = true
					v_u_116 = 0
					v120.TextColor3 = Color3.fromRGB(255, 111, 111)
					v120.Text = ("0/%*"):format(p_u_90.Config.Shatterpoint.Max)
					if v_u_100 then
						v_u_100.Visible = false
					end
					v_u_115(false)
				else
					if not v_u_104 then
						v_u_115(true)
					end
					if v_u_100 then
						v_u_100.Visible = true
					end
					v120.TextColor3 = Color3.fromRGB(221, 49, 172)
					local v121 = v_u_118
					v120.Text = ("%*/%*"):format(math.floor(v121), p_u_90.Config.Shatterpoint.Max)
				end
			end
			p_u_90.ConnectionDictionary.UpdateShatterpoint = p_u_90.Rig:GetAttributeChangedSignal("ShatterpointHP"):Connect(function()
				-- upvalues: (ref) v_u_118, (copy) p_u_90, (copy) v_u_122
				v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
				v_u_122()
			end)
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (copy) v_u_122
				v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_122()
			end)
			local v_u_123 = v_u_118 / p_u_90.Config.Shatterpoint.Max
			p_u_90.ConnectionDictionary.UpdateCrystalBar = v_u_3.Heartbeat:Connect(function(_)
				-- upvalues: (ref) v_u_123, (ref) v_u_118, (copy) p_u_90, (ref) v_u_100
				local v124 = v_u_123
				local v125 = v_u_118 / p_u_90.Config.Shatterpoint.Max
				v_u_123 = math.lerp(v124, v125, 0.2)
				local v126 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(v_u_123, 0),
					NumberSequenceKeypoint.new(v_u_123, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
				if v_u_100 and v_u_100.Bar then
					v_u_100.Bar.UIGradient.Transparency = v126
				end
			end)
			p_u_90.ConnectionDictionary.UpdateCooldown = v_u_3.Heartbeat:Connect(function(p127)
				-- upvalues: (ref) v_u_99, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (copy) v_u_119, (copy) p_u_90
				if v_u_99 then
					if v_u_118 > 0 then
						if v_u_117 then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						end
						return
					elseif v_u_117 then
						v_u_116 = v_u_116 + p127
						if v_u_116 >= p_u_90.Config.Shatterpoint.BrokenTime then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						else
							if not v_u_99.Cooldown.Visible then
								v_u_99.Cooldown.Visible = true
								v_u_99.Fill.CrystalHeart.UIGradient.Enabled = true
							end
							local v128 = v_u_99.Cooldown
							local v129 = p_u_90.Config.Shatterpoint.BrokenTime - v_u_116
							v128.Text = math.ceil(v129)
							local v130 = v_u_116 / p_u_90.Config.Shatterpoint.BrokenTime
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(v130, 0),
								NumberSequenceKeypoint.new(v130, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						end
					else
						return
					end
				else
					return
				end
			end)
			local v_u_131 = nil
			task.spawn(function()
				-- upvalues: (ref) v_u_23, (ref) v_u_131
				v_u_131 = v_u_23.PlayerGui.MainUI:WaitForChild("AbilityContainer"):WaitForChild("Axe")
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceUpdate = { "JaneDoeResonanceUpdate", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", function(p132, p133)
				-- upvalues: (ref) v_u_131, (copy) p_u_90
				if v_u_131 then
					local v_u_134 = p_u_90.Behavior.Abilities.Axe
					if v_u_134 then
						local function v_u_135()
							-- upvalues: (copy) v_u_134, (ref) v_u_131, (ref) p_u_90
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = 0
							if v_u_131 then
								v_u_131.Charges.Text = ""
								v_u_131.Charges.TextColor3 = Color3.new(1, 1, 1)
							end
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
								p_u_90._ResonanceExpireThread = nil
							end
						end
						if p132 <= 0 or p133 <= 0 then
							v_u_135()
						else
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = p133
							v_u_131.Charges.Text = ("Lv. %*"):format(p132)
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
							end
							p_u_90._ResonanceExpireThread = task.delay(p133, function()
								-- upvalues: (ref) p_u_90, (copy) v_u_135
								p_u_90._ResonanceExpireThread = nil
								v_u_135()
							end)
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							local v_u_136 = Color3.fromRGB(130, 220, 255)
							local v_u_137 = Color3.new(1, 1, 1)
							if v_u_131 then
								v_u_131.Charges.TextColor3 = v_u_136
							end
							local v_u_138 = os.clock()
							p_u_90._ResonanceFlashConnection = game:GetService("RunService").RenderStepped:Connect(function()
								-- upvalues: (copy) v_u_138, (ref) v_u_131, (copy) v_u_136, (copy) v_u_137, (ref) p_u_90
								local v139 = (os.clock() - v_u_138) / 1.5
								local v140 = math.clamp(v139, 0, 1)
								local v141 = v140 * v140 * (3 - v140 * 2)
								if v_u_131 then
									v_u_131.Charges.TextColor3 = v_u_136:Lerp(v_u_137, v141)
								end
								if v141 >= 1 then
									p_u_90._ResonanceFlashConnection:Disconnect()
									p_u_90._ResonanceFlashConnection = nil
								end
							end)
						end
					else
						return
					end
				else
					return
				end
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceCooldown = { "JaneDoeResonanceCooldown", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", function(p142)
				-- upvalues: (copy) p_u_90
				local v143 = p_u_90.Behavior.Abilities.Crystal
				if v143 then
					v143.CurrentRecharge = 0
					v143.ChargeDuration = p142
				end
			end)
			p_u_90.ConnectionDictionary.Footsteps = v_u_3.Heartbeat:Connect(function(p144)
				-- upvalues: (copy) p_u_90, (ref) v_u_9, (ref) v_u_17, (ref) v_u_4, (ref) v_u_68, (ref) v_u_6
				local v_u_145 = p_u_90.Config.Follower
				local v146 = game.Players.LocalPlayer.Character
				if v146 then
					v146:FindFirstChild("Humanoid")
				end
				if v146 and v146.Parent then
					local _ = v146.Parent.Name
				end
				for _, v147 in ipairs(workspace.Players.Killers:GetChildren()) do
					if not p_u_90.State.TrackedFootsteps[v147] then
						local v148 = v147.PrimaryPart
						local v149 = v147:FindFirstChild("Humanoid")
						if v148 and (v149 and v149.Health > 0) then
							local v150 = game.Players:GetPlayerFromCharacter(v147)
							if v150 then
								local _ = v_u_9.CurrentActors[v150]
							end
							p_u_90.State.TrackedFootsteps[v147] = {
								["LastFootstepPosition"] = v148.Position,
								["FootstepColor"] = Color3.new(1, 0, 0.0156863),
								["IsLeft"] = true
							}
						end
					end
				end
				for v151, v152 in pairs(p_u_90.State.TrackedFootsteps) do
					if v151 and (v151.Parent and (v151:FindFirstChild("Humanoid") and (v151.Humanoid.Health > 0 and v151.PrimaryPart))) then
						local v153 = v151.PrimaryPart
						if (v153.Position - v152.LastFootstepPosition).Magnitude >= v_u_145.FootstepDistance then
							local v154 = workspace:Raycast(v153.Position, Vector3.new(0, -5, 0), v_u_17)
							if v154 and v154.Instance then
								local v155 = v153.CFrame.RightVector * (v152.IsLeft and -0.6 or 0.6)
								local v_u_156 = v_u_145.FootstepTemplate:Clone()
								v_u_156.Name = "Footstep"
								v_u_156.Parent = workspace.Map.Ingame
								v_u_156.CFrame = CFrame.lookAt(v154.Position, v154.Position + v154.Normal, v153.CFrame.LookVector) * (v_u_145.FootprintOffset or CFrame.Angles(-1.5707963267948966, 0, 0)) + v155
								v_u_156.Color = v152.FootstepColor
								local v_u_157 = v_u_145.FootstepLifetime / v_u_145.FootstepFadeSpeed / 2
								local v158 = v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Color3.fromRGB(255, 200, 0),
									["Transparency"] = v_u_145.FootstepMaxTransparency * 0.4
								})
								v158.Completed:Connect(function()
									-- upvalues: (copy) v_u_156, (ref) v_u_4, (copy) v_u_157, (copy) v_u_145
									if v_u_156.Parent then
										v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
											["Color"] = Color3.fromRGB(90, 90, 95),
											["Transparency"] = v_u_145.FootstepMaxTransparency
										}):Play()
									end
								end)
								v158:Play()
								v_u_68("cl_DetailFootstep", "JaneDoe/Heartbeat", p_u_90, v_u_156, v152.FootstepColor)
								p_u_90.State.Footsteps[v_u_156] = os.clock()
								v_u_6:AddItem(v_u_156, v_u_145.FootstepDisappearLifetime)
							end
							v152.IsLeft = not v152.IsLeft
							v152.LastFootstepPosition = v151.PrimaryPart.Position
						end
					else
						v152[v151] = nil
					end
				end
				local v159 = false
				for v160, v161 in pairs(p_u_90.State.Footsteps) do
					if v160 and (v160.Parent and os.clock() - v161 <= v_u_145.FootstepLifetime) then
						if (p_u_90.Rig.PrimaryPart.Position - v160.Position).Magnitude < 5 then
							v159 = true
							break
						end
					else
						p_u_90.State.Footsteps[v160] = nil
					end
				end
				local v162 = p_u_90.Cache.FootstepSpeed.Value + (v159 and p144 and p144 or -p144 * v_u_145.FootstepDecay) * v_u_145.FootstepAccel
				local v163 = v_u_145.FootstepSpeed
				local v164 = math.clamp(v162, 1, v163)
				p_u_90.Cache.FootstepSpeed.Value = v164
				p_u_90.Cache.FootstepFOV.Value = v164
			end)
		end
	end
end
function v1.Destroyed(_, p165)
	-- upvalues: (copy) v_u_21, (copy) v_u_22, (copy) v_u_14
	p165.Maid:Destroy()
	local v166 = ("%* | Destroyed Maid!"):format(v_u_21 and "SERVER" or "CLIENT")
	if v_u_22 then
		warn((("[Jane Doe]: %*"):format(v166)))
	end
	for v167, v168 in p165.ConnectionDictionary do
		local v169 = ("%* | Disconnected connection: %*"):format(v_u_21 and "SERVER" or "CLIENT", v168)
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v169)))
		end
		v168:Disconnect()
		p165.ConnectionDictionary[v167] = nil
	end
	for v170, v171 in p165.NetworkConnections do
		local v172 = ("%* | Disconnected network connection: %*/%*"):format(v_u_21 and "SERVER" or "CLIENT", v171[2], v171[1])
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v172)))
		end
		v_u_14:RemoveConnection(v171[1], v171[2])
		p165.NetworkConnections[v170] = nil
	end
	if not v_u_21 then
	end
end
if v_u_21 then
	function v1.sv_OnCrystalImpact(_, p_u_173, p_u_174, p175, p_u_176)
		-- upvalues: (copy) v_u_11, (copy) v_u_13, (copy) v_u_14, (copy) v_u_10, (copy) v_u_15, (copy) v_u_78, (copy) v_u_89, (copy) v_u_73, (copy) v_u_6, (copy) v_u_68
		local v_u_177 = p_u_173.Config.Crystal
		local v_u_178 = { 0, 0 }
		local v_u_179 = 0
		local v_u_180 = false
		v_u_11:CreateHitbox(p_u_173.Player, {
			["Size"] = Vector3.new(1, 1, 1) * p175 * 2,
			["Damage"] = function(p181)
				-- upvalues: (copy) v_u_177
				local v182 = p181.Parent
				return tostring(v182) == "Survivors" and 0 or v_u_177.Damage
			end,
			["Shape"] = Enum.PartType.Ball,
			["Time"] = 0.01,
			["HitMultiple"] = true,
			["CFrame"] = CFrame.new(p_u_174),
			["FriendlyFire"] = true,
			["OnlyHitPlayers"] = true,
			["Connections"] = {
				["Hit"] = function(p183)
					-- upvalues: (copy) p_u_173, (copy) p_u_174, (copy) v_u_177, (ref) v_u_13, (ref) v_u_14, (ref) v_u_10, (ref) v_u_178, (ref) v_u_179, (ref) v_u_180, (copy) p_u_176, (ref) v_u_15, (ref) v_u_78, (ref) v_u_89, (ref) v_u_73, (ref) v_u_6
					local v184 = p183.Parent
					if tostring(v184) == "Killers" then
						local v185 = false
						local v186 = (p_u_173.Rig.PrimaryPart.Position - p_u_174).Magnitude
						local v187 = 1
						local v188 = v_u_177.StatusMaxDuration
						local v189 = v_u_13:PlayerHasStatus(p183, "Resonance")
						local v190 = p_u_173.Config.Crystal.DissonanceDuration
						if p183:GetAttribute("Dissonant") or p183:GetAttribute("Stunned")then
                            v185=true
                        end
						local crystalHitEligible=not v185
						if v189 then
							local v194 = v189.TimeRequired - v189.TimePast
							local v195 = v189.Level + 1
							local v196 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v195, 1, v196)
							local v197 = v194 + v_u_177.StatusAddDuration
							local v198 = v_u_177.StatusAddDuration
							local v199 = v_u_177.StatusMaxDuration
							v188 = math.clamp(v197, v198, v199)
						end
						if not v185 and p_u_176 and v186 >= 110 then
							local v200 = v187 + 1
							local v201 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v200, 1, v201)
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeFootball")
						end
						if not crystalHitEligible then
							v_u_89(p_u_173, "Survivalist", {}, "Crystal failed to apply Resonance")
						else
							local applied=v_u_13:ApplyStatus(p183,"Resonance",{Level=v187,Duration=v188,Applier=p_u_173.Player})
                            if applied then
                                JaneBalance.Cooldown(p183,v190)
                                v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true
							v_u_78(p_u_173, "CrystalNotif", {
								["Parent"] = p183.PrimaryPart
							})
							v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", v187, v188)
							if p_u_176 then
								if v186 >= 110 then
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 5,
										["EXP"] = 10
									}, "Applied Resonance from far away as Jane Doe")
								else
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 3
									}, "Applied Resonance to Killer as Jane Doe")
								end
							else
								v_u_89(p_u_173, "Survivalist", {}, "Applied Resonance indirectly as Jane Doe")
							end
                            else
                                v_u_89(p_u_173,"Survivalist",{},"Crystal failed to apply Resonance")
                            end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
					else
						v_u_178 = { v_u_178[1], v_u_178[2] + 1 }
						if v_u_178[2] == 1 then
							local v202 = v_u_179
							local v203 = string.format
							local v204 = v_u_177.HitSurvivorRecharge / v_u_178[2]
							v_u_179 = v202 + tonumber(v203("%.1f", v204))
						end
						if v_u_178[2] == 3 then
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeAbsolvement")
						end
						v_u_73(p183, v_u_177.SurvivorBuffs)
						v_u_10:Heal(p183.Humanoid, v_u_177.SurvivorHeal, p_u_173.Player)
						v_u_89(p_u_173, nil, {
							["Money"] = 1,
							["EXP"] = 2
						}, "Purified Survivor with Crystal")
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
						for _, v205 in ipairs(workspace.Players.Survivors:GetChildren()) do
							if v205 ~= p183 then
								v_u_10:RevealPlayerAuraTo(v205, p183, v_u_177.SurvivorHighlightTime)
							end
						end
					end
					local v206 = Instance.new("Part")
					v206.Anchored = true
					v206.CanCollide = false
					v206.CanQuery = false
					v206.CanTouch = false
					v206.Transparency = 1
					v206.Size = Vector3.new(1, 1, 1)
					v206.CFrame = CFrame.new(p_u_174)
					v206.Name = "ExplosionVFX"
					v206.Parent = workspace.Map.Ingame
					local v207 = p_u_173.Config.Crystal.CrystalExplosionVFX:Clone()
					v207.Parent = v206
					v_u_10:EmitParticles(v207)
					v_u_6:AddItem(v206, 1)
				end,
                ["Ended"]=function()
                    local maximum=v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
                    v_u_68("sv_RestoreCrystalHP","crystal",p_u_173,math.clamp(v_u_179,0,maximum))
                end
            }
        })
	end
	function v1.sv_SwitchCrystalAppearance(_, p211, p212)
		local v213 = p211.Rig.Crystal.Crystal
		local v214
		if p212 == "Survivor" then
			v214 = Color3.fromRGB(4, 175, 236)
		else
			v214 = Color3.fromRGB(255, 0, 0)
		end
		v213.Color = v214
	end
	function v1.sv_SwitchCrystalMode(_, p215, p216)
		-- upvalues: (copy) v_u_68
		if p216 ~= p215.State.CrystalMode then
			p215.State.CrystalMode = p216
			v_u_68("sv_SwitchCrystalAppearance", "", p215, p216)
		end
	end
	function v1.sv_OnCrystalEquipped(_, p217)
		-- upvalues: (copy) v_u_78
		for _, v218 in p217.Rig.Crystal:GetChildren() do
			if v218:IsA("BasePart") and v218.Name ~= "Root" then
				v218.Transparency = 0
			end
		end
		p217.State.WindupSound = v_u_78(p217, "CrystalWindup")
		p217.Config.Crystal.CrystalChargeVFX:Clone().Parent = p217.Rig.Crystal.PrimaryPart
	end
	function v1.sv_OnCrystalUnequipped(_, p219)
		for _, v220 in p219.Rig.Crystal:GetChildren() do
			if v220:IsA("BasePart") and v220.Name ~= "Root" then
				v220.Transparency = 1
			end
		end
		p219.Rig.Crystal.PrimaryPart:ClearAllChildren()
		if p219.State.WindupSound and p219.State.WindupSound.Parent then
			p219.State.WindupSound:Stop()
			p219.State.WindupSound:Destroy()
			p219.State.WindupSound = nil
		end
	end
	function v1.sv_OnCrystalFire(_, p_u_221, p222)
		-- upvalues: (copy) v_u_68, (copy) v_u_19, (copy) v_u_78, (copy) v_u_14, (copy) v_u_10, (copy) v_u_8, (copy) v_u_5, (copy) v_u_16
		if typeof(p222) == "number" then
			v_u_68("sv_OnCrystalUnequipped", "why is this even here", p_u_221)
			p_u_221:PCallLocal("OnCrystalFire")
			local v223 = p_u_221.Config.Crystal
			local v224 = p_u_221.State.CrystalMode
			p_u_221.State.IsCrystalEquipped = false
			p_u_221.AbilitiesDisabled = true
			v_u_19(v223.Endlag, function()
				-- upvalues: (copy) p_u_221
				p_u_221.AbilitiesDisabled = false
				p_u_221.DisabledAbilities.Axe = nil
			end)
			v_u_78(p_u_221, "CrystalFire")
			p_u_221:SetCooldownOf("Crystal", 16)
			local _ = (p_u_221.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
			local v225
			if p_u_221.Player:GetAttribute("Device") == "Mobile" then
				local v226 = v_u_14:FireClientConnection(p_u_221.Player, "GetCameraCF", "REMOTE_FUNCTION")
				v225 = p_u_221.Rig.PrimaryPart.CFrame.Position + v226.LookVector + v226.UpVector / 3
			else
				v225 = v_u_10:GetPlayerMousePosition(p_u_221.Player)
			end
			local v227 = CFrame.lookAt(p_u_221.Rig.PrimaryPart.Position, v225) * CFrame.new(0, 0, -500)
			local v228 = p_u_221.Rig.PrimaryPart
			local v229 = v223.MinSpeed
			local v230 = v223.MaxSpeed
			local v231 = math.lerp(v229, v230, p222)
			local v232 = v223.MinSplash
			local v233 = v223.MaxSplash
			local v_u_234 = math.lerp(v232, v233, p222)
			local v235 = v223[("CrystalTemplate%*"):format(v224)]:Clone()
			v235.Name = "CrystalProjectile"
			for _, v236 in v235:GetDescendants() do
				if v236:IsA("BasePart") then
					v236.Anchored = true
					v236.CanCollide = false
					v236.CanQuery = false
					v236.CanTouch = false
					if not v236:GetAttribute("IgnoreTransparency") then
						v236.Transparency = 0
					end
				end
			end
			local v237 = v228.CFrame
			local v238 = (p_u_221.Rig.Humanoid.HipHeight + v228.Size.Y / 2) / 2
			local v_u_239 = v237 + Vector3.new(0, v238, 0)
			local v240 = (v227.Position - v_u_239.Position).Unit * v231
			v_u_8:Play(p_u_221.Config.Sounds.CrystalAmbience, {
				["Parent"] = v235.PrimaryPart,
				["Looped"] = true
			})
			local v241 = {
				["Size"] = Vector3.new(4, 4, 4),
				["Damage"] = 0,
				["Time"] = v223.ProjectileLifetime,
				["HitMultiple"] = false,
				["Knockback"] = 0,
				["OnlyHitPlayers"] = true,
				["Connections"] = {}
			}
			local v242 = math.random(-36, 36)
			local v243 = math.random(-36, 36)
			local v244 = math.random
			local v245 = vector.create(v242, v243, v244(-36, 36))
			local v246 = RaycastParams.new()
			v246.RespectCanCollide = true
			v246.CollisionGroup = "Killers"
			v246.FilterType = Enum.RaycastFilterType.Exclude
			v246.FilterDescendantsInstances = { workspace.Players }
			local v253 = {
				["Owner"] = p_u_221.Player,
				["HitboxConfig"] = v241,
				["Lifetime"] = v223.ProjectileLifetime,
				["InitialCFrame"] = v_u_239,
				["InitialVelocity"] = v240,
				["Gravity"] = -v223.ProjectileArc,
				["Model"] = v235,
				["CastParams"] = v246,
				["Callbacks"] = {
					["HitOther"] = function(p247)
						-- upvalues: (copy) v_u_239, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234
						local v248 = p247.PreviousCFrame.Position or v_u_239.Position
						v_u_78(p_u_221, "CrystalImpact", {
							["Position"] = v248
						})
						v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v248, v_u_234, false)
						p247:Destroy()
					end,
					["HitHuman"] = function(p249, p250)
						-- upvalues: (copy) v_u_239, (ref) v_u_10, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234, (ref) v_u_5
						local v251 = p249.PreviousCFrame.Position or v_u_239.Position
						if v_u_10:GetEntityType(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalHitKiller", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalNotif", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, p250.PrimaryPart.Position, v_u_234, true)
							p249:Destroy()
						elseif not v_u_5:GetPlayerFromCharacter(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Position"] = v251
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v251, v_u_234, false)
							p249:Destroy()
						end
					end,
					["Validate"] = function(_, p252)
						if p252 then
							p252 = p252.Instance
						end
						return (not p252 or p252.Transparency <= 0.9) and true or false
					end
				}
			}
			local v254 = {}
			local v255 = {
				["Rotation"] = {
					["rotation"] = v245
				}
			}
			v254.OnHeartbeat = v255
			v253.ClientCallbackData = v254
			v_u_16.new(v253):Launch()
		end
	end
	function v1.sv_ToggleCrystalEnabled(_, p256, p257, p258)
		-- upvalues: (copy) v_u_68
		p256.State.CrystalStoppers[p257] = not p258 and true or nil
		local v259 = 0
		for _, v260 in pairs(p256.State.CrystalStoppers) do
			v259 = v259 + (v260 and 1 or 0)
		end
		local v261 = v259 > 0
		if p256.State.KillerCrystalDisabled ~= v261 then
			v_u_68("sv_SwitchCrystalMode", "JaneDoe/sv_ToggleCrystalEnabled", p256, "Survivor")
			p256.State.KillerCrystalDisabled = v261
		end
	end
	function v1.sv_ToggleAxeVisible(_, p262, p263)
		p262.Rig.Axe.Transparency = p263 and 0 or 1
		p262.Rig.BackAxe.Transparency = p263 and 1 or 0
	end
	function v1.sv_RepairCrystalShield(_, p264, _)
		-- upvalues: (copy) v_u_78
		v_u_78(p264, "ShatterRepair")
		p264:PCallLocal("OnCrystalHPRecharged")
		p264.State.Shattered = false
		p264.Rig:SetAttribute("ShatterpointHP", 5)
	end
	function v1.sv_RestoreCrystalHP(_, p265, p266)
        if not p265.Rig or not p265.Rig.Parent then return end
        p266=JaneBalance.Gain(p266,JaneBalance.Count(p265),p265.Config.Shatterpoint.StackPenalty)
		-- upvalues: (copy) v_u_78
		if p265.State.Shattered then
			return
		elseif (p265.Rig:GetAttribute("ShatterpointHP")or 0) <= 0 then
			return
		elseif p266 > 0 then
			local v267 = p265.Config.Shatterpoint
			local v268 = p265.Rig:GetAttribute("ShatterpointHP")
			local v269 = v268 + p266
			local v270 = v267.Max
			local v271 = math.clamp(v269, 0, v270)
			if v268 < v271 then
				v_u_78(p265, "ShatterCharge")
			end
			p265.Rig:SetAttribute("ShatterpointHP", v271)
		end
	end
	function v1.sv_DamageCrystalHP(_, p_u_272, p273)
		-- upvalues: (copy) v_u_78, (copy) v_u_19, (copy) v_u_68
		if p_u_272.State.Shattered then
			if (p_u_272.Rig:GetAttribute("ShatterpointHP") or 0) > 0 then
				p_u_272.Rig:SetAttribute("ShatterpointHP", 0)
			end
		else
			local v274 = p_u_272.Config.Shatterpoint
			local v275 = p_u_272.Rig:GetAttribute("ShatterpointHP") - p273
			local v276 = v274.Max
			local v277 = math.clamp(v275, 0, v276)
			v_u_78(p_u_272, "ShatterDamaged" .. (p273 > 6 and "Big" or "Small"))
			if v277 <= 0 then
				v_u_78(p_u_272, "ShatterBroken")
				p_u_272:SetCooldownOf("Shatterpoint", v274.BrokenTime)
				p_u_272:PCallLocal("OnCrystalHPBroken")
				p_u_272.State.Shattered = true
				if p_u_272.ShatterpointThread then
					task.cancel(p_u_272.ShatterpointThread)
				end
				p_u_272.ShatterpointThread = v_u_19(v274.BrokenTime, function()
					-- upvalues: (ref) v_u_68, (copy) p_u_272
					v_u_68("sv_RepairCrystalShield", "lol", p_u_272)
				end)
			end
			p_u_272.Rig:SetAttribute("ShatterpointHP", v277)
		end
	end
elseif v_u_20 then
	function v1.lcl_OnCrystalHPBroken(_, p278)
		p278.State.Shattered = false
	end
	function v1.lcl_OnCrystalHPRecharged(_, p279)
		p279.State.Shattered = true
	end
	function v1.lcl_createCrystalIndicator(_, p280)
		if p280.Instances.CrystalIndicator then
			for _, v281 in p280.Instances.CrystalIndicator do
				v281:Destroy()
			end
			p280.Instances.CrystalIndicator = nil
		end
		local v282 = Instance.new("Attachment")
		local v283 = Instance.new("Attachment")
		local v284 = p280.Config.Crystal.ChargeVFX.Beam:Clone()
		local v285 = p280.Config.Crystal.ChargeVFX.EndPoint:Clone()
		v282.Position = Vector3.new(0, 0, 0)
		v283.Position = Vector3.new(0, 0, 0)
		v284.Attachment0 = v282
		v284.Attachment1 = v283
		v285.CFrame = p280.Rig.Crystal.PrimaryPart.CFrame
		v285.Transparency = 0.85
		v285.Size = Vector3.new(0, 0, 0)
		v282.Parent = p280.Rig.PrimaryPart
		v283.Parent = workspace.Terrain
		v284.Parent = workspace.Map.Ingame
		v285.Parent = workspace.Map.Ingame
		p280.Instances.CrystalIndicator = {}
		p280.Instances.CrystalIndicator.AttachmentStart = v282
		p280.Instances.CrystalIndicator.AttachmentEnd = v283
		p280.Instances.CrystalIndicator.Beam = v284
		p280.Instances.CrystalIndicator.Target = v285
		return p280.Instances.CrystalIndicator
	end
	function v1.destroyCrystalIndicator(_, p286)
		if p286.Instances.CrystalIndicator then
			for _, v287 in p286.Instances.CrystalIndicator do
				v287:Destroy()
			end
			p286.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalEquipped(_, _) end
	function v1.lcl_OnCrystalUnequipped(_, p288)
		local v289 = p288.ConnectionDictionary.CrystalIndicator
		if v289 then
			v289:Disconnect()
			p288.ConnectionDictionary.CrystalIndicator = nil
		end
		local v290 = p288.Instances.CrystalIndicator
		if v290 then
			for _, v291 in v290 do
				v291:Destroy()
			end
			p288.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalFire(_, p292)
		-- upvalues: (copy) v_u_10, (copy) v_u_68
		local _ = p292.Config.Crystal
		p292.State.IsCrystalEquipped = false
		v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", false)
		v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p292)
		p292.Animations.CrystalThrowCharge:Stop()
		p292.Animations.CrystalThrow:Play()
	end
	function v1.lcl_ToggleCrystalEnabled(_, _, p293)
		-- upvalues: (copy) v_u_10
		v_u_10:ToggleLockForAbilityIcon("Crystal", "CrystalDisablerGlobal", not p293)
	end
	function v1.lcl_OnAxeHit(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeMiss(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeChargeStart(_, _) end
end
local v294 = {}
local v348 = {
	["Name"] = "Crystal Pitch",
	["Icon"] = "rbxassetid://105915329809523",
	["LayoutOrder"] = 1,
	["KeybindType"] = "AltAbility1",
	["DeviceToFlavorText"] = {
		["Mobile"] = "[Hold]",
		["PC"] = "[Use Twice]",
		["Console"] = "[Use Twice]"
	},
	["DeviceToButtonType"] = {
		["Mobile"] = "Sensitive",
		["PC"] = "Toggle",
		["Console"] = "Toggle"
	},
	["Cooldown"] = 16,
	["Callback"] = function(p_u_295, p296)
		-- upvalues: (copy) v_u_21, (copy) v_u_68, (copy) v_u_20, (copy) v_u_10, (copy) v_u_18, (copy) v_u_7, (copy) v_u_4, (copy) v_u_14, (copy) v_u_62, (copy) v_u_3, (copy) v_u_6
		local v297
		if v_u_21 then
			v297 = not p_u_295.State.IsCrystalEquipped
		else
			v297 = p296
		end
		local v_u_298 = p_u_295.Config.Crystal
		if v_u_21 then
			if p_u_295.State.IsCrystalEquipped then
				return "Cancelled"
			end
			p_u_295.State.IsCrystalEquipped = v297
			p_u_295:SetCooldownOf("Crystal", 0)
			p_u_295.State.LastCrystalEquipped = os.clock()
			p_u_295.DisabledAbilities.Axe = true
			v_u_68(("sv_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/sv_CrystalCallback", p_u_295)
			return v297
		end
		if v_u_20 then
			if p296 == "Cancelled" or not v297 then
				return
			end
			p_u_295.State.IsCrystalEquipped = v297
			v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", v297)
			v_u_68(("lcl_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/CrystalEquip", p_u_295)
			if v297 then
				v_u_18(function()
					-- upvalues: (copy) v_u_298, (ref) v_u_10, (copy) p_u_295, (ref) v_u_68, (ref) v_u_7, (ref) v_u_4, (ref) v_u_14, (ref) v_u_62, (ref) v_u_3, (ref) v_u_6
					local v_u_299 = workspace.CurrentCamera
					local v300 = v_u_298.MinChargeTime
					local v301 = v_u_298.MaxChargeTime
					local v_u_302 = 0
					local v303 = 0
					local v304 = v300 / v301
					local v305 = false
					local v306 = os.clock()
					local v_u_307 = v_u_10:CreateSpeedMultiplier(p_u_295.Rig, 1, "JDCrystalCharging")
					local v_u_308 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalChargeFOV")
					local v309 = v_u_68("lcl_createCrystalIndicator", "CrystalPitch", p_u_295)
					local v310 = v_u_7.new()
					v310.FadeInTime = 2
					v310.Frequency = 0.15
					v310.Amplitude = 0.2
					v310.Sustain = true
					v310.PositionInfluence = Vector3.new(0.05, 0.05, 0.05)
					v310.RotationInfluence = Vector3.new(0.1, 0.1, 0.1)
					p_u_295.Maid:GiveTask(v310)
					v310:Start()
					p_u_295.Animations.CrystalThrowCharge:Play()
					local v311 = v_u_298.ChargeUI:Clone()
					local v312 = v311.Bar
					local v313 = v312.Percent
					v311.Parent = p_u_295.Player.PlayerGui.TemporaryUI
					local v_u_314 = v_u_299.CFrame
					v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value+1, function(p315, p316, _)
						-- upvalues: (ref) v_u_314, (copy) v_u_299, (ref) v_u_302
						if workspace.CurrentCamera~=v_u_299 then return end
                        v_u_314 = v_u_299.CFrame
						local v317 = v_u_302
						local v318 = math.min(v317, 0.75)
						local v319 = v_u_299
						v319.CFrame = v319.CFrame * (CFrame.new(p315) * CFrame.Angles(p316.X * v318, p316.Y * v318, p316.Z * v318))
					end)
					local v320 = v_u_302
					local function restoreCrystalCamera()
                        if workspace.CurrentCamera==v_u_299 then v_u_299.CFrame=v_u_314 end
                    end
					while p_u_295 and (p_u_295.State and p_u_295.State.IsCrystalEquipped) do
						if os.clock() - v306 > v_u_298.ChannelTime then
							v_u_302 = v320 + v303
							if not v305 then
								v_u_4:Create(v_u_307, TweenInfo.new(0.3), {
									["Value"] = v_u_298.ChargeSpeedMult
								}):Play()
								v305 = true
							end
							local v322 = v_u_302 / v301
							local v323 = math.clamp(v322, 0, 1)
							local v324 = v323 * 100
							v313.Text = ("%*%%"):format((math.floor(v324)))
							v312.ImageColor3 = Color3.new(1, 0, 0):Lerp(Color3.new(0, 1, 0), v323)
							v_u_308.Value = 1 - v323 * 0.04
							local v325 = p_u_295.HeldAbilities
							if v325 then
								v325 = p_u_295.HeldAbilities.Crystal
							end
							if v323 >= 1 and not p_u_295.State.CrystalFullChargeTime then
								p_u_295.State.CrystalFullChargeTime = os.clock()
							end
							local v326 = p_u_295.State.CrystalFullChargeTime and os.clock() - p_u_295.State.CrystalFullChargeTime or 0
							local v327 = v300 < v_u_302 and not v325
							if not v327 then
								if v323 >= 1 then
									v327 = p_u_295.Config.Crystal.MaximumHoldTime <= v326
								else
									v327 = false
								end
							end
							local v328 = v_u_302 / v301
							local v329 = v300 / v301
							v304 = math.clamp(v328, v329, 1)
							if v327 then
								v311:Destroy()
								v_u_10:CreateSpeedMultiplier(p_u_295.Rig, v_u_298.ChargeSpeedMult, "JDCrystalCharging", 1.5, true)
								v_u_14:FireServerConnection(("%*CrystalInput"):format(p_u_295.Player.Name), "REMOTE_EVENT", v304)
								p_u_295.State.CrystalFullChargeTime = nil
								break
							end
							v320 = v_u_302
						end
						local _ = (p_u_295.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
						local v330
						if p_u_295.Player:GetAttribute("Device") == "Mobile" then
							v330 = p_u_295.Rig.PrimaryPart.CFrame.Position + v_u_299.CFrame.LookVector + v_u_299.CFrame.UpVector / 3
						else
							v330 = v_u_10:GetPlayerMousePosition(p_u_295.Player)
						end
						local v331 = CFrame.lookAt(p_u_295.Rig.PrimaryPart.Position, v330) * CFrame.new(0, 0, -500)
						local v332 = p_u_295.Rig.PrimaryPart
						local v333 = v_u_298.MinSpeed
						local v334 = v_u_298.MaxSpeed
						local v335 = math.lerp(v333, v334, v304)
						local v336 = v332.CFrame
						local v337 = (p_u_295.Rig.Humanoid.HipHeight + v332.Size.Y / 2) / 2
						local v338 = v336 + Vector3.new(0, v337, 0)
						local v339 = (v331.Position - v338.Position).Unit * v335
						local v340 = v_u_298.ProjectileArc
						local v341 = RaycastParams.new()
						v341.RespectCanCollide = true
						v341.CollisionGroup = "Killers"
						v341.FilterType = Enum.RaycastFilterType.Exclude
						v341.FilterDescendantsInstances = workspace.Players:GetDescendants()
						local _, v342, v343, v344, v345 = v_u_62(Vector3.new(0, 1, 0) * -v340, v339, v338.Position, v341)
						if v309 and (v309.AttachmentStart and (v309.AttachmentEnd and v309.Beam)) then
							v309.Beam.CurveSize0 = v342
							v309.Beam.CurveSize1 = v343
							v309.AttachmentStart.CFrame = v309.AttachmentStart.Parent.CFrame:inverse() * v344
							v309.AttachmentEnd.CFrame = v309.AttachmentEnd.Parent.CFrame:inverse() * v345
							v309.Target:PivotTo(v345)
						end
						v303 = v_u_3.Heartbeat:Wait()
                        restoreCrystalCamera()
					end
					task.delay(0.5, function()
						-- upvalues: (copy) v_u_307, (ref) v_u_4, (ref) v_u_6
						if v_u_307 then
							v_u_4:Create(v_u_307, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
								["Value"] = 1
							}):Play()
							v_u_6:AddItem(v_u_307, 0.5)
						end
					end)
					v_u_68("lcl_destroyCrystalIndicator", "CrystalPitch", p_u_295)
					for _, v346 in p_u_295.Rig.PrimaryPart:GetChildren() do
						if v346:IsA("Sound") and v346.Name == "CrystalWindup" then
							v346:Stop()
							v346:Destroy()
						end
					end
					if typeof(v311) == "Instance" and v311.Parent then
						v311:Destroy()
					end
					if v310 then
						v310:Destroy()
                        restoreCrystalCamera()
					end
					v_u_4:Create(v_u_308, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Value"] = 1
					}):Play()
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_308
						if v_u_308 and v_u_308.Parent then
							v_u_308:Destroy()
						end
					end)
					if v304 > 0.75 then
						task.delay(0.75, function()
							-- upvalues: (ref) v_u_10, (ref) p_u_295, (ref) v_u_4
							local v_u_347 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalThrowBump")
							v_u_4:Create(v_u_347, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Value"] = 1.03
							}):Play()
							task.delay(0.08, function()
								-- upvalues: (ref) v_u_4, (copy) v_u_347
								v_u_4:Create(v_u_347, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Value"] = 1
								}):Play()
								task.delay(0.22, function()
									-- upvalues: (ref) v_u_347
									if v_u_347 and v_u_347.Parent then
										v_u_347:Destroy()
									end
								end)
							end)
						end)
					end
					v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p_u_295)
				end)
			end
		end
	end
}
v294.Crystal = v348
v294.Axe = {
	["Name"] = "Hatchet",
	["Icon"] = "rbxassetid://132860556350463",
	["LayoutOrder"] = 2,
	["KeybindType"] = "AltAbility2",
	["Cooldown"] = 35,
	["CurrentRecharge"] = 0,
	["ChargeDuration"] = 0,
	["RechargeInverted"] = true,
	["Callback"] = function(p_u_349, _)
		-- upvalues: (copy) v_u_21, (copy) v_u_78, (copy) v_u_68, (copy) v_u_13, (copy) v_u_10, (copy) v_u_19, (copy) v_u_4, (copy) v_u_6, (copy) v_u_11, (copy) v_u_83, (copy) v_u_15, (copy) v_u_14, (copy) v_u_89, (copy) v_u_73, (copy) v_u_20
		local v_u_350 = p_u_349.Config.Axe
		if v_u_21 then
			p_u_349.AbilitiesDisabled = true
			v_u_78(p_u_349, "Draw")
			task.delay(0.4, function()
				-- upvalues: (ref) v_u_78, (copy) p_u_349
				v_u_78(p_u_349, "Swing")
			end)
			v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, true)
			v_u_13:ApplyStatus(p_u_349.Rig, "Resistance", {
				["Duration"] = v_u_350.Windup,
				["Level"] = 1
			})
			v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.WindupSpeed, "jdaw", v_u_350.Windup)
			v_u_19(v_u_350.Windup, function()
				-- upvalues: (copy) p_u_349, (ref) v_u_10, (copy) v_u_350, (ref) v_u_4, (ref) v_u_6, (ref) v_u_11, (ref) v_u_13, (ref) v_u_78, (ref) v_u_83, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_19
				p_u_349:PCallLocal("OnAxeChargeStart")
				local v_u_351 = false
				local v_u_352 = v_u_10:ApplyVelocity(p_u_349.Rig.PrimaryPart, v_u_350.DashSpeed)
				v_u_4:Create(v_u_352, TweenInfo.new(v_u_350.DashLength), {
					["LineVelocity"] = v_u_352.LineVelocity / 3
				}):Play()
				v_u_6:AddItem(v_u_352, v_u_350.DashLength)
				local v353 = v_u_11
				local v354 = p_u_349.Player
				local v362 = {
					["Size"] = Vector3.new(5, 7, 5),
					["CFrameOffset"] = CFrame.new(0, 0, -2.5),
					["Damage"] = function(p355)
						-- upvalues: (ref) v_u_350
						if p355.Name == "JohnDoe" then
							return v_u_350.DamageWife
						else
							return v_u_350.Damage
						end
					end,
					["Time"] = v_u_350.DashLength,
					["Knockback"] = 0,
					["HitMultiple"] = false,
					["Connections"] = {
						["Hit"] = function(p356)
							-- upvalues: (ref) v_u_13, (ref) v_u_78, (ref) p_u_349, (copy) v_u_352, (ref) v_u_351, (ref) v_u_83, (ref) v_u_350, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_10, (ref) v_u_19
							local v357 = v_u_13:PlayerHasStatus(p356, "Resonance")
							v_u_78(p_u_349, v357 and "ResonanceHit" or "DefaultHit")
							p_u_349:PCallLocal("OnAxeHit")
							v_u_352:Destroy()
							v_u_351 = true
							local v358 = 0
							if v357 and not p356:GetAttribute("StunnedDisabled") then
								v358 = v357.Level
								local v359 = JaneBalance.Stun(v_u_350,v358,JaneBalance.Count(p_u_349))
								if v358 == 3 then
									v_u_15:IncrementAchievementProgress(p_u_349.Player, "JaneDoeSuper3")
								end
								local v360 = { "ResonanceStun1", "ResonanceStun2", "ResonanceStun3" }
								if v360[v358] then
									v_u_78(p_u_349, v360[v358], {
										["Parent"] = p356.PrimaryPart
									})
								end
								if v359>0 then v_u_13:ApplyStatus(p356,"Stunned",{Duration=v359})end
								v_u_13:RemoveStatus(p356, "Resonance")
								v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", 0, 0)
								v_u_89(p_u_349, "Offensive", {
									["Money"] = 5
								}, "Hit Killer with Resonance as Jane Doe")
							else
								v_u_73(p356, v_u_350.NoResonanceStatuses)
								v_u_89(p_u_349, "Support", {
									["KillerChance"] = 0.25
								}, "Hit Killer with Hatchet as Jane Doe")
							end
							local v361 = v_u_350.HitRechargeLevels[v358 + 1]
							v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361)
							v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagHit, true)
							v_u_19(v_u_350.EndlagHit, function()
								-- upvalues: (ref) p_u_349
								p_u_349.AbilitiesDisabled = false
							end)
						end,
						["Ended"] = function()
							-- upvalues: (ref) v_u_19, (ref) v_u_68, (ref) p_u_349, (ref) v_u_351, (ref) v_u_10, (ref) v_u_350
							v_u_19(0.3, function()
								-- upvalues: (ref) v_u_68, (ref) p_u_349
								v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, false)
							end)
							if not v_u_351 then
								p_u_349:PCallLocal("OnAxeMiss")
								v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagMiss, true)
								v_u_19(v_u_350.EndlagMiss, function()
									-- upvalues: (ref) p_u_349
									p_u_349.AbilitiesDisabled = false
								end)
							end
						end
					}
				}
				v353:CreateHitbox(v354, v362)
			end)
		elseif v_u_20 then
			p_u_349.Animations.Axe:Play()
			v_u_10:ToggleSprinting("JaneAxe", false)
		end
	end
}
v1.Abilities = v294
return v1]========],[========[
ReplicatedStorage/Assets/Survivors/JaneDoe/Behavior]========])
assert(game.ServerStorage.Assets.Survivors.JaneDoe.Config.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v1 = {
	["DisplayName"] = "Jane Doe",
	["Quote"] = "\"Do you still hold on to that fleeting light?\"",
	["Credits"] = "AlexisFunny, sayso_1230, SoyS3BASTIAN, OutIaw_Nova and AerelisVA",
	["RenderImage"] = "rbxassetid://71544296474381",
	["Price"] = 1500,
	["Class"] = "Sentinel",
	["Locked"] = true,
	["DisplayPrice"] = true,
	["LockedText"] = "Unlock after completing Jane Doe\'s Quests in the Basement. (Found on the side of the Cabin)",
	["Health"] = 60,
	["Speed"] = 12,
	["SilencedTag"] = "JaneDoeSilenced",
	["UI"] = {
		["BaseHealth"] = script.UI.Health,
		["CrystalHeart"] = script.UI.CrystalHeart,
		["CrystallizedBar"] = script.UI.Crystallized
	},
	["Shatterpoint"] = {
		["Max"] = 30,
		["Start"] = 20,
        ["StackPenalty"] = 0.1,
		["DamageMult"] = 0.6,
		["BrokenTime"] = 40
	},
	["Crystal"] = {
		["Damage"] = 0,
		["EquipCooldown"] = 2,
		["AbilityDebounce"] = 0.05,
		["ChannelTime"] = 0.2,
		["DissonanceDuration"] = 12,
		["MaximumHoldTime"] = 2,
		["CrystalChargeVFX"] = script.VFX.Charge,
		["CrystalExplosionVFX"] = script.VFX.Explosion,
		["SpeedMult"] = 0.9,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.5,
		["ProjectileLifetime"] = 6.5,
		["SurvivorHighlightTime"] = 3,
		["KillerHighlightTime"] = 3,
		["SelfHighlightTime"] = 3,
		["SurvivorBuffs"] = {
			["Purified"] = {
				["Level"] = 1,
				["Duration"] = 3
			}
		},
		["SurvivorHeal"] = 0,
		["StatusMaxDuration"] = 30,
		["StatusAddDuration"] = 30,
		["StatusMaxLevel"] = 3,
		["HitKillerRecharge"] = 3,
		["HitSurvivorRecharge"] = 2,
		["AxeDebounce"] = 8,
		["Endlag"] = 0.15,
		["CrystalTemplateSurvivor"] = script.CrystalTemplateSurvivor,
		["CrystalTemplateKiller"] = script.CrystalTemplateKiller,
		["ChargeUI"] = script.ChargeDisplay,
		["ChargeVFX"] = script.AimIndicator,
		["MinSpeed"] = 35,
		["MaxSpeed"] = 250,
		["MinSplash"] = 6,
		["MaxSplash"] = 10,
		["MinChargeTime"] = 0.25,
		["MaxChargeTime"] = 2,
		["ChargeSpeedMult"] = 0.75,
		["ProjectileArc"] = 40
	},
	["Axe"] = {
		["Damage"] = 25,
		["DamageWife"] = 10,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.25,
		["DashSpeed"] = 90,
		["DashLength"] = 0.25,
		["EndlagMiss"] = 1.2,
		["EndlagHit"] = 0.6,
		["EndlagSlowness"] = 0.75,
		["HitRechargeLevels"] = {
            5,10,15,20
        },
		["NoResonanceStatuses"] = {
			["Helpless"] = {
				["Duration"] = 2
			},
			["Slowness"] = {
				["Duration"] = 2,
				["Level"] = 2
			}
		},
		["ResonanceStatuses"] = {
			["Stunned"] = {
				["Duration"] = 1.5
			}
		},
		["StunStackPenalty"] = 0.3,
        ["StunDurations"] = {2.25,3.25,4.25}
	},
	["Expressions"] = {
		["Happy"] = "rbxassetid://125960986904591",
		["Default"] = "rbxassetid://98066770740677",
		["Hurt"] = "rbxassetid://116237039880946",
		["Injured"] = "rbxassetid://130362664593971",
		["Dead"] = "rbxassetid://101586579828855",
		["Drinking"] = "rbxassetid://130133276094543",
		["Focus"] = "rbxassetid://73118711618481",
		["Sad"] = "rbxassetid://117148619091006"
	},
	["Follower"] = {
		["InitialDistance"] = 10,
		["MaintainDistance"] = 60,
		["FootstepDistance"] = 3.5,
		["FootstepTemplate"] = script.Footstep,
		["FootstepSpeed"] = 1.05,
		["FootstepAccel"] = 0.1,
		["FootstepDecay"] = 0.5,
		["FootstepFadeSpeed"] = 1.65,
		["FootstepMaxTransparency"] = 0.65,
		["FootstepLifetime"] = 15,
		["FootstepDisappearLifetime"] = 25,
		["FootstepColor"] = {
			["Survivalist"] = Color3.new(1, 0.968627, 0),
			["Sentinel"] = Color3.new(0.72549, 0, 0),
			["Support"] = Color3.new(0.313725, 1, 0.239216)
		}
	},
	["Animations"] = {
		["Axe"] = "rbxassetid://132256099401529",
		["CrystalThrowCharge"] = "rbxassetid://135345787924593",
		["CrystalThrow"] = "rbxassetid://91081703577244"
	},
	["Sounds"] = {
		["Draw"] = "rbxassetid://76379715457515",
		["Swing"] = "rbxassetid://94765556012798",
		["ResonanceStun1"] = "rbxassetid://76527717477593",
		["ResonanceStun2"] = "rbxassetid://128075551540549",
		["ResonanceStun3"] = "rbxassetid://138198711606556",
		["DefaultHit"] = "rbxassetid://126964476237069",
		["CrystalWindup"] = {
			["SoundId"] = "rbxassetid://125731634464518",
			["Volume"] = 0.65
		},
		["CrystalAmbience"] = "rbxassetid://107491091905317",
		["CrystalFire"] = "rbxassetid://112743771083364",
		["CrystalHitKiller"] = "rbxassetid://71755198326416",
		["CrystalImpact"] = "rbxassetid://73534888421649",
		["CrystalNotif"] = {
			["SoundId"] = "rbxassetid://85295518950172",
			["RollOffMaxDistance"] = 500,
			["RollOffMode"] = Enum.RollOffMode.Linear,
			["Volume"] = 0.35
		},
		["ShatterDamagedSmall"] = {
			"rbxassetid://125363726771347",
			"rbxassetid://117185916499584",
			"rbxassetid://112842587714571",
			"rbxassetid://107110968189406"
		},
		["ShatterDamagedBig"] = {
			"rbxassetid://125164254852943",
			"rbxassetid://119983604247211",
			"rbxassetid://132013114416132",
			"rbxassetid://121822577999863"
		},
		["ShatterBroken"] = "rbxassetid://123194398104143",
		["ShatterRepair"] = "rbxassetid://77687944468796",
		["ShatterCharge"] = "rbxassetid://106523875468227"
	},
	["TextInteractions"] = {
		["Requests"] = {
			["ElliotPizza"] = {
				"Elliot, do you still have a pizza slice?",
				"Excuse me, how many more slices do you have?",
				"I.. need some help, could you spare a slice?",
				"You are far stronger than you think, no matter what happens.",
				"May you hand me a slice?"
			},
			["BuildermanSentry"] = {
				"... A sentry is needed here.",
				"Help the others and place down a sentry.",
				"You need to place a sentry here, Builderman.",
				"Instead of standing there, set up your sentry.",
				"Your assistance is needed, so put down a sentry and help."
			},
			["BuildermanDispenser"] = {
				"We need a dispenser here, Builderman.",
				"Place your Dispenser. Hurry.",
				"You\226\128\153re needed, Builderman. Put down a Dispenser.",
				"A Dispenser is needed here. Do your part.",
				"Stop standing there and place your Dispenser"
			},
			["DusekkarProtection"] = {
				"Dusekkar, your magic would be helpful here.",
				"Can you cast your shield on me? That would be appreciated.",
				"Your force field would be useful here.",
				"I need your assistance, Dusekkar, cast your shield.",
				"Dusekkar, using your force field would be a great help. "
			},
			["HemmorhageAsk"] = {
				"Ha... My wounds need tending to... could you help?",
				"I can\'t wrap this... I could use some assistance here.",
				"Tch... I need some help with this deep wound.",
				"Hey, this wound is growing... can you help me with this?",
				"I\'ve done what I can for this wound... I need your help with it..."
			}
		},
		["Thanks"] = {
			["Regular"] = {
				"Thank you.",
				"I appreciate it.",
				"Stay aware.",
				"This means alot, Thanks.",
				"I\'ll remember this.",
				"I\'ll make it last."
			},
			["DusekkarProtection"] = {
				{
					"Dusekkar: The one who worried the most, ROBLOX\'s issues was something foremost.",
					"JaneDoe: ...",
					"JaneDoe: Of course I worried about ROBLOX.",
					"JaneDoe: Someone had to."
				},
				{ "Dusekkar: Stay sound, the killer is inbound.", "JaneDoe: Thanks." }
			},
			["BuildermanDispenser"] = {
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: I\'ll always be here for you, Jane.",
					"JaneDoe: Here for me? Where were you for the \226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136?!",
					"JaneDoe: What about Doombringer? How is he doing...?",
					"Builderman: He\'s... I... mh...",
					"JaneDoe: Focus."
				}
			},
			["BuildermanSentry"] = {
				{
					"JaneDoe: ...",
					"Builderman: Jane.., I\'ve been worried about you an-",
					"JaneDoe: No.",
					"JaneDoe: I am the last person you should be concerned with.",
					"Builderman: ... Ho- How have you been holding up?",
					"JaneDoe: ..."
				},
				{ "Builderman: There we go, all set up!", "JaneDoe: Tch..." },
				{ "JaneDoe: ...", "Builderman: N-no problem..." }
			}
		}
	}
}
v1.Information = {
	{
		["Separator"] = "GENERAL INFO"
	},
	{
		["Header"] = "JANE DOE",
		["Text"] = "A former tester for ROBLOX, one that was drowning in obsession and isolation. After gaining her ring, a reminder of who she is chasing after, Jane now has a new resolve. Utilizing the same corruption that once took <font color=\"rgb(248,217,109)\">Him</font> away, Jane is able to create openings for her hatchet from a distance and self-sustain through landing her abilities. \n"
	},
	{
		["Header"] = "STATS",
		["Text"] = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v1.Health or 100) .. ("Regular Speed: %*\n"):format(v1.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v1.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v1.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v1.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v1.StaminaGain or 20)
	},
	{
		["Separator"] = "PASSIVES"
	},
	{
		["Header"] = "DIGITAL FOOTPRINT",
		["Quote"] = "\226\128\156JANE DOE TURNED SCARY AFTER MARCH 18!\226\128\157 - Some Robloxian",
		["Text"] = "Jane Doe is able to see the footprints of the Killer.\n"
	},
	{
		["Header"] = "SHATTERPOINT",
		["Quote"] = "\"Throw everything you\226\128\153ve got at me, I\226\128\153ve got nothing to lose.\" - Jane",
		["Text"] = "Jane Doe has a unique health type that is unable to be healed by outside means, but has 40% damage reduction.\n" .. ("Jane Doe spawns with %* Shatterpoint HP and is able to restore it by landing her abilities, up to a maximum of %* Shatterpoint HP.\n"):format(v1.Shatterpoint.Start, v1.Shatterpoint.Max) .. ("If Jane Doe completely loses all of her Shatterpoint HP, <b>she is unable to restore it for %*s.</b>\n"):format(v1.Shatterpoint.BrokenTime) .. "Starting Shatterpoint HP and Shatterpoint HP restored by abilities are reduced by 10% for each additional living Jane Doe.\n"
	},
	{
		["Separator"] = "ABILITIES"
	},
	{
		["Image"] = "rbxassetid://105915329809523",
		["Header"] = "CRYSTAL PITCH",
		["Quote"] = "\"The same corruption that had taken over <font color=\"rgb(248,217,109)\">Him</font>, was repurposed by me.\" - Jane",
		["Text"] = "Cooldown: 16s\n" .. ("Projectile Lifetime: %*s\n"):format(v1.Crystal.ProjectileLifetime) .. "Jane Doe takes out a crystal and pitches it, with the crystal exploding in a radius upon impact with a Killer or surface.\n" .. ("The crystal is initially a slow projectile with a heavy arc, but Jane Doe is able to empower the crystal by holding down the ability and charging it for up to %*s, which increases the speed and explosion radius of the crystal but slows Jane Doe by 30%% while charging.\n"):format(v1.Crystal.MaxChargeTime) .. ("If the crystal hits a survivor, they are granted <b>Purified I</b> for %*s and Jane Doe gains %* Shatterpoint HP.\n"):format(v1.Crystal.SurvivorBuffs.Purified.Duration, v1.Crystal.HitSurvivorRecharge) .. ("If the crystal hits the Killer, they are inflicted with a stack of <b>Resonance</b> and Jane Doe gains %* Shatterpoint HP while also revealing her aura to the Killer for %*s.\n"):format(v1.Crystal.HitKillerRecharge, v1.Crystal.SelfHighlightTime) .. "Hitting the Killer with the crystal from at least 110 studs away will inflict them with two stacks of <b>Resonance</b> instead of just one.\n" .. ("<b>Resonance</b> has a duration of %*s, and repeated applications of <b>Resonance</b> refresh the duration and increase the level of the status by 1, up to a maximum of <b>Resonance III</b>.\n"):format(v1.Crystal.StatusMaxDuration) .. ("<b>Resonance</b> is unable to be applied to the Killer if they are actively stunned or have had <b>Resonance</b> applied to them within the last %*s.\n"):format(v1.Crystal.DissonanceDuration) .. "Fully stunning the Killer also starts or refreshes this global cooldown. Failed Resonance applications grant no Shatterpoint HP.\n"
	},
	{
		["Image"] = "rbxassetid://132860556350463",
		["Header"] = "HATCHET",
		["Quote"] = "\"I wasn\'t going to sit idly, I need to finish this. No matter what.\"",
		["Text"] = "Cooldown: 35s \n" .. ("Damage: %* \n"):format(v1.Axe.Damage) .. ("Jane Doe will equip her Axe, gain <b>Resistance I</b> and after a %*s windup, lunge forward while swinging her Axe.\n"):format(v1.Axe.Windup) .. "If the Axe hits a Killer, it will apply <b>Helpless I</b> and <b>Slowness II</b> for 2s and restore 5 Shatterpoint HP.\n" .. "However, the effects of the Axe scale significantly depending on the amount of <b>Resonance</b> applied to the Killer.\n" .. "If the Killer has <b>Resonance I</b>, they will be Stunned for 2.25s, and Jane Doe will gain 10 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance II</b>, they will be Stunned for 3.25s, and Jane Doe will gain 15 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance III</b>, they will be Stunned for 4.25s, and Jane Doe will gain 20 Shatterpoint HP.\n" .. ("Hatchet stun duration is reduced by %*%% for every additional living Jane Doe.\n"):format(v1.Axe.StunStackPenalty*100)
	}
}
return v1]========],[========[
ServerStorage/Assets/Survivors/JaneDoe/Config]========])
assert(game.ServerStorage.Assets.Survivors.JaneDoe.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

require(game.ReplicatedStorage.GlobalTypes)
local JaneBalance=require(game.ReplicatedStorage.Modules.JaneBalance)
local v1 = {}
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("TweenService")
local v_u_5 = game:GetService("Players")
local v_u_6 = game:GetService("Debris")
game:GetService("Lighting")
game:GetService("CollectionService")
game:GetService("UserInputService")
local v_u_7 = require(v2.Modules.Misc.Shake)
local v_u_8 = require(v2.Modules.Sounds)
local v_u_9 = require(v2.Modules.Actors)
require(v2.Modules.Ragdolls)
require(v2.Modules.Schematics.Lighting)
local v_u_10 = require(v2.Modules.Util)
require(v2.Systems.Character.Game.Sprinting)
local v_u_11 = require(v2.Modules.Hitboxes)
local v_u_12 = require(v2.Modules.Misc.Maid)
local v_u_13 = require(v2.Modules.Statuses)
local v_u_14 = require(v2.Modules.Network)
local v_u_15 = require(v2.Modules.AchievementUtil)
local v_u_16 = require(v2.Modules.Projectiles)
local v_u_17 = RaycastParams.new()
v_u_17.FilterType = Enum.RaycastFilterType.Exclude
v_u_17.FilterDescendantsInstances = { workspace.Players }
v_u_17.CollisionGroup = "Survivors"
v_u_17.RespectCanCollide = true
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local v_u_18 = task.spawn
local v_u_19 = task.delay
local _ = coroutine.close
local v_u_20 = v_u_3:IsClient()
local v_u_21 = v_u_3:IsServer()
local v_u_22 = v_u_3:IsStudio()
TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)
local v_u_23
if v_u_20 then
	v_u_23 = v_u_5.LocalPlayer
else
	v_u_23 = v_u_20
end
if v_u_20 then
	local _ = workspace.CurrentCamera
end
local function v_u_43(p24, p25, p26, p27)
	local v28 = p27 ^ 2
	local v29 = p25 * p27
	local v30 = 0.5 * p24 * v28 + v29 + p26
	local v31 = v30 - (p24 * v28 + v29) / 3
	local v32 = (0.125 * p24 * v28 + 0.5 * v29 + p26 - 0.125 * (p26 + v30)) / 0.375 - v31
	local v33 = (v32 - p26).magnitude
	local v34 = (v31 - v30).magnitude
	local v35 = (p26 - v30).unit
	local v36 = (v32 - p26).unit
	local v37 = v36:Cross(v35).unit
	local v38 = (v31 - v30).unit
	local v39 = v38:Cross(v35).unit
	local v40 = v37:Cross(v36).unit
	local v41 = CFrame.new(p26.x, p26.y, p26.z, v36.x, v37.x, v40.x, v36.y, v37.y, v40.y, v36.z, v37.z, v40.z)
	local v42 = CFrame.new(v30.x, v30.y, v30.z, v38.x, v39.x, v40.x, v38.y, v39.y, v40.y, v38.z, v39.z, v40.z)
	return v33, -v34, v41, v42
end
local function v_u_62(p44, p45, p46, p47)
	-- upvalues: (copy) v_u_43
	local v48 = p46
	local v49 = {}
	local v50 = 5
	for v51 = 0.05, 5, 0.05 do
		local v52 = v51 ^ 2
		local v53 = p45 * v51
		local v54 = p44 * 0.5 * v52 + v53 + p46
		local v55 = v54.x
		local v56 = v54.y
		local v57 = v54.z
		local v58 = vector.create(v55, v56, v57)
		local v59 = v58 - v48
		local v60 = workspace:Raycast(v48, v59, p47)
		if v60 then
			v50 = v51 - 0.05 + (v60.Position - v48).Magnitude / v59.Magnitude * 0.05
			local v61 = v60.Position
			table.insert(v49, v61)
			break
		end
		table.insert(v49, v58)
		v48 = v58
	end
	return v49, v_u_43(p44, p45, p46, v50)
end
local function v_u_68(p_u_63, p64, p_u_65, ...)
	local v66, v67 = pcall(function(...)
		-- upvalues: (copy) p_u_65, (copy) p_u_63
		if p_u_65.Behavior[p_u_63] then
			return p_u_65.Behavior[p_u_63](p_u_65.Behavior, p_u_65, ...)
		end
	end, ...)
	if v66 then
		return v67
	end
	warn((("[%*]: Failed to call .%*() due to: %*"):format(p64, p_u_63, v67)))
end
local function v_u_73(p69, p70)
	-- upvalues: (copy) v_u_13
	for v71, v72 in pairs(p70) do
		v_u_13:ApplyStatus(p69, v71, v72)
	end
end
local function v_u_78(p74, p75, p76)
	-- upvalues: (copy) v_u_10, (copy) v_u_8
	if p74.Rig and (p74.Rig.Parent and p74.Rig.PrimaryPart) then
		local v77 = v_u_10:CopyTable(p76 or {
			["PlaybackSpeed"] = 0.975 + Random.new():NextNumber() * 0.04999999999999993,
			["Volume"] = 0.35
		})
		v77.Parent = p74.Rig.PrimaryPart
		return v_u_8:Play(p74.Config.Sounds[p75], v77)
	end
end
local function v_u_83(p79)
	-- upvalues: (copy) v_u_9
	local v80 = 0
	for _, v81 in pairs(v_u_9.CurrentActors) do
		local v82 = v81.Rig
		if v82 then
			v82 = v81.Rig:FindFirstChild("Humanoid")
		end
		if p79.ActorName == v81.ActorName and (v82 and v82.Health > 0) then
			v80 = v80 + 1
		end
	end
	return v80
end
local function v_u_89(p84, p85, p86, p87)
	-- upvalues: (copy) v_u_10, (copy) v_u_9
	local v88 = v_u_10:MergeTables({
		["Action"] = p87,
		["RewardType"] = p85
	}, p86 or {})
	v_u_9:IncrementActorStats(p84.Player, v88)
end
function v1.Created(_, p_u_90)
	-- upvalues: (copy) v_u_12, (copy) v_u_21, (copy) v_u_14, (copy) v_u_68, (copy) v_u_22, (copy) v_u_20, (copy) v_u_23, (copy) v_u_10, (copy) v_u_4, (copy) v_u_3, (copy) v_u_9, (copy) v_u_17, (copy) v_u_6
	p_u_90.Maid = v_u_12.new()
	p_u_90.Meta = {}
	p_u_90.Instances = {}
	p_u_90.State = {}
	p_u_90.NetworkConnections = {}
	p_u_90.ConnectionDictionary = {}
	p_u_90.State.Footsteps = {}
	p_u_90.State.TrackedFootsteps = {}
	p_u_90.State.IsCrystalEquipped = false
	p_u_90.State.CrystalMode = "Survivor"
	p_u_90.State.IsChargingCrystal = false
	p_u_90.State.KillerCrystalDisabled = false
	p_u_90.State.Shattered = false
	p_u_90.State.CrystalFullChargeTime = nil
	if v_u_21 or p_u_90.Rig:GetAttribute("ShatterpointHP")==nil then
        p_u_90.Rig:SetAttribute("ShatterpointHP",JaneBalance.Gain(p_u_90.Config.Shatterpoint.Start,JaneBalance.Count(p_u_90),p_u_90.Config.Shatterpoint.StackPenalty))
    end
	p_u_90.Rig:SetAttribute("ShatterpointResistance", p_u_90.Config.Shatterpoint.DamageMult)
	p_u_90.Rig:AddTag(p_u_90.Config.SilencedTag)
	if v_u_21 then
		p_u_90.DisabledAbilities = {}
		p_u_90.State.CrystalStoppers = {}
		p_u_90.State.LastCrystalEquipped = 0
		p_u_90.State.ResonanceCooldowns = {}
		function p_u_90.PCallAllClients(_, p91, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireAllClientConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", p91, ...)
		end
		function p_u_90.PCallLocal(_, p92, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireClientConnection(p_u_90.Player, ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", p92, ...)
		end
		p_u_90.NetworkConnections.CrystalInput = { ("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p93, p94)
			-- upvalues: (copy) p_u_90, (ref) v_u_68, (ref) v_u_22
			if p93 == p_u_90.Player then
				if os.clock() - p_u_90.State.LastCrystalEquipped < p_u_90.Config.Crystal.ChannelTime then
					return
				elseif p94 > 1 or p94 < 0 then
					p93:Kick("Bloodbath is a 1.9-2.1 Extreme Demon mega-collaboration level hosted, verified and published by Riot on 12 August 2015.[1] Following its verification, it was initially placed at #1 on the Official Extreme and Insane Demon Records List (nowadays known as the Demonlist). Barely any other level would challenge this position for over a year until Sakupen Hell was released, marking the beginning of Bloodbath\'s descent in perceived difficulty. It is the second instalment of the community-designated \'Apocalyptic Trilogy\' of similarly-themed Extreme Demon levels, succeeding Cataclysm and preceding aftermath. A buffed and extended remake, Bloodlust, was verified by knobbelboy and released in 2.1.")
					return
				elseif p_u_90.State.IsCrystalEquipped then
					v_u_68("sv_OnCrystalFire", "JaneDoe/CrystalFire", p_u_90, p94)
				elseif v_u_22 then
					warn("[Jane Doe]: Where yo crystal at?")
				end
			else
				return
			end
		end)
	elseif v_u_20 then
		local v95 = p_u_90.Player == v_u_23
		p_u_90.NetworkConnections.PCallAllClients = { ("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p96, ...)
			-- upvalues: (ref) v_u_68, (copy) p_u_90
			v_u_68("cl_" .. p96, "JaneDoe", p_u_90, ...)
		end)
		if v95 then
			p_u_90.State.ShatterpointHP = p_u_90.Config.Shatterpoint.Max
			p_u_90.Cache.FootstepSpeed = v_u_10:CreateSpeedMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepBoost")
			p_u_90.Cache.FootstepFOV = v_u_10:CreateFOVMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepFOV")
			p_u_90.NetworkConnections.PCallLocal = { ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
			v_u_14:SetConnection(("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p97, ...)
				-- upvalues: (ref) v_u_68, (copy) p_u_90
				v_u_68("lcl_" .. p97, "JaneDoe", p_u_90, ...)
			end)
			local v_u_98 = v_u_23.PlayerGui
			local v_u_99 = nil
			local v_u_100 = nil
			local v_u_101 = nil
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (ref) v_u_99, (copy) p_u_90, (ref) v_u_100, (ref) v_u_101
				local v102 = v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_99 = p_u_90.Config.UI.CrystalHeart:Clone()
				v_u_99.Parent = v102.Bars.Health
				v_u_100 = p_u_90.Config.UI.CrystallizedBar:Clone()
				v_u_100.Parent = v102.Bars.Health
				v_u_101 = p_u_90.Config.UI.BaseHealth:Clone()
				v_u_101.Parent = v102.Bars.Health
			end)
			local v_u_103 = nil
			local v_u_104 = false
			local function v_u_115(p105)
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_101, (ref) v_u_103, (ref) v_u_4, (ref) v_u_104
				if v_u_98.TemporaryUI:FindFirstChild("PlayerInfo") then
					local v106 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health:FindFirstChild("Overheal")
					if v106 then
						if p105 then
							local v_u_107 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v_u_107 then
								return
							end
							v106.Position = UDim2.new(1, 0, -0.37, -4)
							local v108 = v_u_101
							local v109 = v_u_107.Health
							v108.Text = ("%*/%*"):format(math.floor(v109), v_u_107.MaxHealth)
							v_u_103 = v_u_107:GetPropertyChangedSignal("Health"):Connect(function()
								-- upvalues: (ref) v_u_101, (copy) v_u_107
								local v110 = v_u_101
								local v111 = v_u_107.Health
								v110.Text = ("%*/%*"):format(math.floor(v111), v_u_107.MaxHealth)
							end)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
							v_u_101.Position = UDim2.fromScale(0.9, -0.01)
							v_u_4:Create(v_u_101, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Position"] = UDim2.fromScale(1, -0.01),
								["TextTransparency"] = 0,
								["TextStrokeTransparency"] = 0
							}):Play()
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", true)
						else
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", nil)
							if v_u_103 then
								v_u_103:Disconnect()
								v_u_103 = nil
							end
							local v112 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
							if not v112 then
								return
							end
							local v113 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v113 then
								return
							end
							local v114 = v113.Health
							v112.Text = ("%*/%*"):format(math.floor(v114), v113.MaxHealth)
							v106.Position = UDim2.new(1, 0, 0.083, -4)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
						end
						v_u_104 = p105
					end
				else
					return
				end
			end
			local v_u_116 = 0
			local v_u_117 = false
			local v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
			local v_u_119 = NumberSequence.new(1)
			local function v_u_122()
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (ref) v_u_100, (copy) v_u_115, (ref) v_u_104
				local v120 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
				p_u_90.State.ShatterpointHP = v_u_118
				if v_u_118 <= 0 then
					v_u_117 = true
					v_u_116 = 0
					v120.TextColor3 = Color3.fromRGB(255, 111, 111)
					v120.Text = ("0/%*"):format(p_u_90.Config.Shatterpoint.Max)
					if v_u_100 then
						v_u_100.Visible = false
					end
					v_u_115(false)
				else
					if not v_u_104 then
						v_u_115(true)
					end
					if v_u_100 then
						v_u_100.Visible = true
					end
					v120.TextColor3 = Color3.fromRGB(221, 49, 172)
					local v121 = v_u_118
					v120.Text = ("%*/%*"):format(math.floor(v121), p_u_90.Config.Shatterpoint.Max)
				end
			end
			p_u_90.ConnectionDictionary.UpdateShatterpoint = p_u_90.Rig:GetAttributeChangedSignal("ShatterpointHP"):Connect(function()
				-- upvalues: (ref) v_u_118, (copy) p_u_90, (copy) v_u_122
				v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
				v_u_122()
			end)
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (copy) v_u_122
				v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_122()
			end)
			local v_u_123 = v_u_118 / p_u_90.Config.Shatterpoint.Max
			p_u_90.ConnectionDictionary.UpdateCrystalBar = v_u_3.Heartbeat:Connect(function(_)
				-- upvalues: (ref) v_u_123, (ref) v_u_118, (copy) p_u_90, (ref) v_u_100
				local v124 = v_u_123
				local v125 = v_u_118 / p_u_90.Config.Shatterpoint.Max
				v_u_123 = math.lerp(v124, v125, 0.2)
				local v126 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(v_u_123, 0),
					NumberSequenceKeypoint.new(v_u_123, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
				if v_u_100 and v_u_100.Bar then
					v_u_100.Bar.UIGradient.Transparency = v126
				end
			end)
			p_u_90.ConnectionDictionary.UpdateCooldown = v_u_3.Heartbeat:Connect(function(p127)
				-- upvalues: (ref) v_u_99, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (copy) v_u_119, (copy) p_u_90
				if v_u_99 then
					if v_u_118 > 0 then
						if v_u_117 then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						end
						return
					elseif v_u_117 then
						v_u_116 = v_u_116 + p127
						if v_u_116 >= p_u_90.Config.Shatterpoint.BrokenTime then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						else
							if not v_u_99.Cooldown.Visible then
								v_u_99.Cooldown.Visible = true
								v_u_99.Fill.CrystalHeart.UIGradient.Enabled = true
							end
							local v128 = v_u_99.Cooldown
							local v129 = p_u_90.Config.Shatterpoint.BrokenTime - v_u_116
							v128.Text = math.ceil(v129)
							local v130 = v_u_116 / p_u_90.Config.Shatterpoint.BrokenTime
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(v130, 0),
								NumberSequenceKeypoint.new(v130, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						end
					else
						return
					end
				else
					return
				end
			end)
			local v_u_131 = nil
			task.spawn(function()
				-- upvalues: (ref) v_u_23, (ref) v_u_131
				v_u_131 = v_u_23.PlayerGui.MainUI:WaitForChild("AbilityContainer"):WaitForChild("Axe")
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceUpdate = { "JaneDoeResonanceUpdate", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", function(p132, p133)
				-- upvalues: (ref) v_u_131, (copy) p_u_90
				if v_u_131 then
					local v_u_134 = p_u_90.Behavior.Abilities.Axe
					if v_u_134 then
						local function v_u_135()
							-- upvalues: (copy) v_u_134, (ref) v_u_131, (ref) p_u_90
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = 0
							if v_u_131 then
								v_u_131.Charges.Text = ""
								v_u_131.Charges.TextColor3 = Color3.new(1, 1, 1)
							end
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
								p_u_90._ResonanceExpireThread = nil
							end
						end
						if p132 <= 0 or p133 <= 0 then
							v_u_135()
						else
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = p133
							v_u_131.Charges.Text = ("Lv. %*"):format(p132)
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
							end
							p_u_90._ResonanceExpireThread = task.delay(p133, function()
								-- upvalues: (ref) p_u_90, (copy) v_u_135
								p_u_90._ResonanceExpireThread = nil
								v_u_135()
							end)
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							local v_u_136 = Color3.fromRGB(130, 220, 255)
							local v_u_137 = Color3.new(1, 1, 1)
							if v_u_131 then
								v_u_131.Charges.TextColor3 = v_u_136
							end
							local v_u_138 = os.clock()
							p_u_90._ResonanceFlashConnection = game:GetService("RunService").RenderStepped:Connect(function()
								-- upvalues: (copy) v_u_138, (ref) v_u_131, (copy) v_u_136, (copy) v_u_137, (ref) p_u_90
								local v139 = (os.clock() - v_u_138) / 1.5
								local v140 = math.clamp(v139, 0, 1)
								local v141 = v140 * v140 * (3 - v140 * 2)
								if v_u_131 then
									v_u_131.Charges.TextColor3 = v_u_136:Lerp(v_u_137, v141)
								end
								if v141 >= 1 then
									p_u_90._ResonanceFlashConnection:Disconnect()
									p_u_90._ResonanceFlashConnection = nil
								end
							end)
						end
					else
						return
					end
				else
					return
				end
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceCooldown = { "JaneDoeResonanceCooldown", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", function(p142)
				-- upvalues: (copy) p_u_90
				local v143 = p_u_90.Behavior.Abilities.Crystal
				if v143 then
					v143.CurrentRecharge = 0
					v143.ChargeDuration = p142
				end
			end)
			p_u_90.ConnectionDictionary.Footsteps = v_u_3.Heartbeat:Connect(function(p144)
				-- upvalues: (copy) p_u_90, (ref) v_u_9, (ref) v_u_17, (ref) v_u_4, (ref) v_u_68, (ref) v_u_6
				local v_u_145 = p_u_90.Config.Follower
				local v146 = game.Players.LocalPlayer.Character
				if v146 then
					v146:FindFirstChild("Humanoid")
				end
				if v146 and v146.Parent then
					local _ = v146.Parent.Name
				end
				for _, v147 in ipairs(workspace.Players.Killers:GetChildren()) do
					if not p_u_90.State.TrackedFootsteps[v147] then
						local v148 = v147.PrimaryPart
						local v149 = v147:FindFirstChild("Humanoid")
						if v148 and (v149 and v149.Health > 0) then
							local v150 = game.Players:GetPlayerFromCharacter(v147)
							if v150 then
								local _ = v_u_9.CurrentActors[v150]
							end
							p_u_90.State.TrackedFootsteps[v147] = {
								["LastFootstepPosition"] = v148.Position,
								["FootstepColor"] = Color3.new(1, 0, 0.0156863),
								["IsLeft"] = true
							}
						end
					end
				end
				for v151, v152 in pairs(p_u_90.State.TrackedFootsteps) do
					if v151 and (v151.Parent and (v151:FindFirstChild("Humanoid") and (v151.Humanoid.Health > 0 and v151.PrimaryPart))) then
						local v153 = v151.PrimaryPart
						if (v153.Position - v152.LastFootstepPosition).Magnitude >= v_u_145.FootstepDistance then
							local v154 = workspace:Raycast(v153.Position, Vector3.new(0, -5, 0), v_u_17)
							if v154 and v154.Instance then
								local v155 = v153.CFrame.RightVector * (v152.IsLeft and -0.6 or 0.6)
								local v_u_156 = v_u_145.FootstepTemplate:Clone()
								v_u_156.Name = "Footstep"
								v_u_156.Parent = workspace.Map.Ingame
								v_u_156.CFrame = CFrame.lookAt(v154.Position, v154.Position + v154.Normal, v153.CFrame.LookVector) * (v_u_145.FootprintOffset or CFrame.Angles(-1.5707963267948966, 0, 0)) + v155
								v_u_156.Color = v152.FootstepColor
								local v_u_157 = v_u_145.FootstepLifetime / v_u_145.FootstepFadeSpeed / 2
								local v158 = v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Color3.fromRGB(255, 200, 0),
									["Transparency"] = v_u_145.FootstepMaxTransparency * 0.4
								})
								v158.Completed:Connect(function()
									-- upvalues: (copy) v_u_156, (ref) v_u_4, (copy) v_u_157, (copy) v_u_145
									if v_u_156.Parent then
										v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
											["Color"] = Color3.fromRGB(90, 90, 95),
											["Transparency"] = v_u_145.FootstepMaxTransparency
										}):Play()
									end
								end)
								v158:Play()
								v_u_68("cl_DetailFootstep", "JaneDoe/Heartbeat", p_u_90, v_u_156, v152.FootstepColor)
								p_u_90.State.Footsteps[v_u_156] = os.clock()
								v_u_6:AddItem(v_u_156, v_u_145.FootstepDisappearLifetime)
							end
							v152.IsLeft = not v152.IsLeft
							v152.LastFootstepPosition = v151.PrimaryPart.Position
						end
					else
						v152[v151] = nil
					end
				end
				local v159 = false
				for v160, v161 in pairs(p_u_90.State.Footsteps) do
					if v160 and (v160.Parent and os.clock() - v161 <= v_u_145.FootstepLifetime) then
						if (p_u_90.Rig.PrimaryPart.Position - v160.Position).Magnitude < 5 then
							v159 = true
							break
						end
					else
						p_u_90.State.Footsteps[v160] = nil
					end
				end
				local v162 = p_u_90.Cache.FootstepSpeed.Value + (v159 and p144 and p144 or -p144 * v_u_145.FootstepDecay) * v_u_145.FootstepAccel
				local v163 = v_u_145.FootstepSpeed
				local v164 = math.clamp(v162, 1, v163)
				p_u_90.Cache.FootstepSpeed.Value = v164
				p_u_90.Cache.FootstepFOV.Value = v164
			end)
		end
	end
end
function v1.Destroyed(_, p165)
	-- upvalues: (copy) v_u_21, (copy) v_u_22, (copy) v_u_14
	p165.Maid:Destroy()
	local v166 = ("%* | Destroyed Maid!"):format(v_u_21 and "SERVER" or "CLIENT")
	if v_u_22 then
		warn((("[Jane Doe]: %*"):format(v166)))
	end
	for v167, v168 in p165.ConnectionDictionary do
		local v169 = ("%* | Disconnected connection: %*"):format(v_u_21 and "SERVER" or "CLIENT", v168)
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v169)))
		end
		v168:Disconnect()
		p165.ConnectionDictionary[v167] = nil
	end
	for v170, v171 in p165.NetworkConnections do
		local v172 = ("%* | Disconnected network connection: %*/%*"):format(v_u_21 and "SERVER" or "CLIENT", v171[2], v171[1])
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v172)))
		end
		v_u_14:RemoveConnection(v171[1], v171[2])
		p165.NetworkConnections[v170] = nil
	end
	if not v_u_21 then
	end
end
if v_u_21 then
	function v1.sv_OnCrystalImpact(_, p_u_173, p_u_174, p175, p_u_176)
		-- upvalues: (copy) v_u_11, (copy) v_u_13, (copy) v_u_14, (copy) v_u_10, (copy) v_u_15, (copy) v_u_78, (copy) v_u_89, (copy) v_u_73, (copy) v_u_6, (copy) v_u_68
		local v_u_177 = p_u_173.Config.Crystal
		local v_u_178 = { 0, 0 }
		local v_u_179 = 0
		local v_u_180 = false
		v_u_11:CreateHitbox(p_u_173.Player, {
			["Size"] = Vector3.new(1, 1, 1) * p175 * 2,
			["Damage"] = function(p181)
				-- upvalues: (copy) v_u_177
				local v182 = p181.Parent
				return tostring(v182) == "Survivors" and 0 or v_u_177.Damage
			end,
			["Shape"] = Enum.PartType.Ball,
			["Time"] = 0.01,
			["HitMultiple"] = true,
			["CFrame"] = CFrame.new(p_u_174),
			["FriendlyFire"] = true,
			["OnlyHitPlayers"] = true,
			["Connections"] = {
				["Hit"] = function(p183)
					-- upvalues: (copy) p_u_173, (copy) p_u_174, (copy) v_u_177, (ref) v_u_13, (ref) v_u_14, (ref) v_u_10, (ref) v_u_178, (ref) v_u_179, (ref) v_u_180, (copy) p_u_176, (ref) v_u_15, (ref) v_u_78, (ref) v_u_89, (ref) v_u_73, (ref) v_u_6
					local v184 = p183.Parent
					if tostring(v184) == "Killers" then
						local v185 = false
						local v186 = (p_u_173.Rig.PrimaryPart.Position - p_u_174).Magnitude
						local v187 = 1
						local v188 = v_u_177.StatusMaxDuration
						local v189 = v_u_13:PlayerHasStatus(p183, "Resonance")
						local v190 = p_u_173.Config.Crystal.DissonanceDuration
						if p183:GetAttribute("Dissonant") or p183:GetAttribute("Stunned")then
                            v185=true
                        end
						local crystalHitEligible=not v185
						if v189 then
							local v194 = v189.TimeRequired - v189.TimePast
							local v195 = v189.Level + 1
							local v196 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v195, 1, v196)
							local v197 = v194 + v_u_177.StatusAddDuration
							local v198 = v_u_177.StatusAddDuration
							local v199 = v_u_177.StatusMaxDuration
							v188 = math.clamp(v197, v198, v199)
						end
						if not v185 and p_u_176 and v186 >= 110 then
							local v200 = v187 + 1
							local v201 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v200, 1, v201)
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeFootball")
						end
						if not crystalHitEligible then
							v_u_89(p_u_173, "Survivalist", {}, "Crystal failed to apply Resonance")
						else
							local applied=v_u_13:ApplyStatus(p183,"Resonance",{Level=v187,Duration=v188,Applier=p_u_173.Player})
                            if applied then
                                JaneBalance.Cooldown(p183,v190)
                                v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true
							v_u_78(p_u_173, "CrystalNotif", {
								["Parent"] = p183.PrimaryPart
							})
							v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", v187, v188)
							if p_u_176 then
								if v186 >= 110 then
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 5,
										["EXP"] = 10
									}, "Applied Resonance from far away as Jane Doe")
								else
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 3
									}, "Applied Resonance to Killer as Jane Doe")
								end
							else
								v_u_89(p_u_173, "Survivalist", {}, "Applied Resonance indirectly as Jane Doe")
							end
                            else
                                v_u_89(p_u_173,"Survivalist",{},"Crystal failed to apply Resonance")
                            end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
					else
						v_u_178 = { v_u_178[1], v_u_178[2] + 1 }
						if v_u_178[2] == 1 then
							local v202 = v_u_179
							local v203 = string.format
							local v204 = v_u_177.HitSurvivorRecharge / v_u_178[2]
							v_u_179 = v202 + tonumber(v203("%.1f", v204))
						end
						if v_u_178[2] == 3 then
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeAbsolvement")
						end
						v_u_73(p183, v_u_177.SurvivorBuffs)
						v_u_10:Heal(p183.Humanoid, v_u_177.SurvivorHeal, p_u_173.Player)
						v_u_89(p_u_173, nil, {
							["Money"] = 1,
							["EXP"] = 2
						}, "Purified Survivor with Crystal")
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
						for _, v205 in ipairs(workspace.Players.Survivors:GetChildren()) do
							if v205 ~= p183 then
								v_u_10:RevealPlayerAuraTo(v205, p183, v_u_177.SurvivorHighlightTime)
							end
						end
					end
					local v206 = Instance.new("Part")
					v206.Anchored = true
					v206.CanCollide = false
					v206.CanQuery = false
					v206.CanTouch = false
					v206.Transparency = 1
					v206.Size = Vector3.new(1, 1, 1)
					v206.CFrame = CFrame.new(p_u_174)
					v206.Name = "ExplosionVFX"
					v206.Parent = workspace.Map.Ingame
					local v207 = p_u_173.Config.Crystal.CrystalExplosionVFX:Clone()
					v207.Parent = v206
					v_u_10:EmitParticles(v207)
					v_u_6:AddItem(v206, 1)
				end,
                ["Ended"]=function()
                    local maximum=v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
                    v_u_68("sv_RestoreCrystalHP","crystal",p_u_173,math.clamp(v_u_179,0,maximum))
                end
            }
        })
	end
	function v1.sv_SwitchCrystalAppearance(_, p211, p212)
		local v213 = p211.Rig.Crystal.Crystal
		local v214
		if p212 == "Survivor" then
			v214 = Color3.fromRGB(4, 175, 236)
		else
			v214 = Color3.fromRGB(255, 0, 0)
		end
		v213.Color = v214
	end
	function v1.sv_SwitchCrystalMode(_, p215, p216)
		-- upvalues: (copy) v_u_68
		if p216 ~= p215.State.CrystalMode then
			p215.State.CrystalMode = p216
			v_u_68("sv_SwitchCrystalAppearance", "", p215, p216)
		end
	end
	function v1.sv_OnCrystalEquipped(_, p217)
		-- upvalues: (copy) v_u_78
		for _, v218 in p217.Rig.Crystal:GetChildren() do
			if v218:IsA("BasePart") and v218.Name ~= "Root" then
				v218.Transparency = 0
			end
		end
		p217.State.WindupSound = v_u_78(p217, "CrystalWindup")
		p217.Config.Crystal.CrystalChargeVFX:Clone().Parent = p217.Rig.Crystal.PrimaryPart
	end
	function v1.sv_OnCrystalUnequipped(_, p219)
		for _, v220 in p219.Rig.Crystal:GetChildren() do
			if v220:IsA("BasePart") and v220.Name ~= "Root" then
				v220.Transparency = 1
			end
		end
		p219.Rig.Crystal.PrimaryPart:ClearAllChildren()
		if p219.State.WindupSound and p219.State.WindupSound.Parent then
			p219.State.WindupSound:Stop()
			p219.State.WindupSound:Destroy()
			p219.State.WindupSound = nil
		end
	end
	function v1.sv_OnCrystalFire(_, p_u_221, p222)
		-- upvalues: (copy) v_u_68, (copy) v_u_19, (copy) v_u_78, (copy) v_u_14, (copy) v_u_10, (copy) v_u_8, (copy) v_u_5, (copy) v_u_16
		if typeof(p222) == "number" then
			v_u_68("sv_OnCrystalUnequipped", "why is this even here", p_u_221)
			p_u_221:PCallLocal("OnCrystalFire")
			local v223 = p_u_221.Config.Crystal
			local v224 = p_u_221.State.CrystalMode
			p_u_221.State.IsCrystalEquipped = false
			p_u_221.AbilitiesDisabled = true
			v_u_19(v223.Endlag, function()
				-- upvalues: (copy) p_u_221
				p_u_221.AbilitiesDisabled = false
				p_u_221.DisabledAbilities.Axe = nil
			end)
			v_u_78(p_u_221, "CrystalFire")
			p_u_221:SetCooldownOf("Crystal", 16)
			local _ = (p_u_221.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
			local v225
			if p_u_221.Player:GetAttribute("Device") == "Mobile" then
				local v226 = v_u_14:FireClientConnection(p_u_221.Player, "GetCameraCF", "REMOTE_FUNCTION")
				v225 = p_u_221.Rig.PrimaryPart.CFrame.Position + v226.LookVector + v226.UpVector / 3
			else
				v225 = v_u_10:GetPlayerMousePosition(p_u_221.Player)
			end
			local v227 = CFrame.lookAt(p_u_221.Rig.PrimaryPart.Position, v225) * CFrame.new(0, 0, -500)
			local v228 = p_u_221.Rig.PrimaryPart
			local v229 = v223.MinSpeed
			local v230 = v223.MaxSpeed
			local v231 = math.lerp(v229, v230, p222)
			local v232 = v223.MinSplash
			local v233 = v223.MaxSplash
			local v_u_234 = math.lerp(v232, v233, p222)
			local v235 = v223[("CrystalTemplate%*"):format(v224)]:Clone()
			v235.Name = "CrystalProjectile"
			for _, v236 in v235:GetDescendants() do
				if v236:IsA("BasePart") then
					v236.Anchored = true
					v236.CanCollide = false
					v236.CanQuery = false
					v236.CanTouch = false
					if not v236:GetAttribute("IgnoreTransparency") then
						v236.Transparency = 0
					end
				end
			end
			local v237 = v228.CFrame
			local v238 = (p_u_221.Rig.Humanoid.HipHeight + v228.Size.Y / 2) / 2
			local v_u_239 = v237 + Vector3.new(0, v238, 0)
			local v240 = (v227.Position - v_u_239.Position).Unit * v231
			v_u_8:Play(p_u_221.Config.Sounds.CrystalAmbience, {
				["Parent"] = v235.PrimaryPart,
				["Looped"] = true
			})
			local v241 = {
				["Size"] = Vector3.new(4, 4, 4),
				["Damage"] = 0,
				["Time"] = v223.ProjectileLifetime,
				["HitMultiple"] = false,
				["Knockback"] = 0,
				["OnlyHitPlayers"] = true,
				["Connections"] = {}
			}
			local v242 = math.random(-36, 36)
			local v243 = math.random(-36, 36)
			local v244 = math.random
			local v245 = vector.create(v242, v243, v244(-36, 36))
			local v246 = RaycastParams.new()
			v246.RespectCanCollide = true
			v246.CollisionGroup = "Killers"
			v246.FilterType = Enum.RaycastFilterType.Exclude
			v246.FilterDescendantsInstances = { workspace.Players }
			local v253 = {
				["Owner"] = p_u_221.Player,
				["HitboxConfig"] = v241,
				["Lifetime"] = v223.ProjectileLifetime,
				["InitialCFrame"] = v_u_239,
				["InitialVelocity"] = v240,
				["Gravity"] = -v223.ProjectileArc,
				["Model"] = v235,
				["CastParams"] = v246,
				["Callbacks"] = {
					["HitOther"] = function(p247)
						-- upvalues: (copy) v_u_239, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234
						local v248 = p247.PreviousCFrame.Position or v_u_239.Position
						v_u_78(p_u_221, "CrystalImpact", {
							["Position"] = v248
						})
						v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v248, v_u_234, false)
						p247:Destroy()
					end,
					["HitHuman"] = function(p249, p250)
						-- upvalues: (copy) v_u_239, (ref) v_u_10, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234, (ref) v_u_5
						local v251 = p249.PreviousCFrame.Position or v_u_239.Position
						if v_u_10:GetEntityType(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalHitKiller", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalNotif", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, p250.PrimaryPart.Position, v_u_234, true)
							p249:Destroy()
						elseif not v_u_5:GetPlayerFromCharacter(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Position"] = v251
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v251, v_u_234, false)
							p249:Destroy()
						end
					end,
					["Validate"] = function(_, p252)
						if p252 then
							p252 = p252.Instance
						end
						return (not p252 or p252.Transparency <= 0.9) and true or false
					end
				}
			}
			local v254 = {}
			local v255 = {
				["Rotation"] = {
					["rotation"] = v245
				}
			}
			v254.OnHeartbeat = v255
			v253.ClientCallbackData = v254
			v_u_16.new(v253):Launch()
		end
	end
	function v1.sv_ToggleCrystalEnabled(_, p256, p257, p258)
		-- upvalues: (copy) v_u_68
		p256.State.CrystalStoppers[p257] = not p258 and true or nil
		local v259 = 0
		for _, v260 in pairs(p256.State.CrystalStoppers) do
			v259 = v259 + (v260 and 1 or 0)
		end
		local v261 = v259 > 0
		if p256.State.KillerCrystalDisabled ~= v261 then
			v_u_68("sv_SwitchCrystalMode", "JaneDoe/sv_ToggleCrystalEnabled", p256, "Survivor")
			p256.State.KillerCrystalDisabled = v261
		end
	end
	function v1.sv_ToggleAxeVisible(_, p262, p263)
		p262.Rig.Axe.Transparency = p263 and 0 or 1
		p262.Rig.BackAxe.Transparency = p263 and 1 or 0
	end
	function v1.sv_RepairCrystalShield(_, p264, _)
		-- upvalues: (copy) v_u_78
		v_u_78(p264, "ShatterRepair")
		p264:PCallLocal("OnCrystalHPRecharged")
		p264.State.Shattered = false
		p264.Rig:SetAttribute("ShatterpointHP", 5)
	end
	function v1.sv_RestoreCrystalHP(_, p265, p266)
        if not p265.Rig or not p265.Rig.Parent then return end
        p266=JaneBalance.Gain(p266,JaneBalance.Count(p265),p265.Config.Shatterpoint.StackPenalty)
		-- upvalues: (copy) v_u_78
		if p265.State.Shattered then
			return
		elseif (p265.Rig:GetAttribute("ShatterpointHP")or 0) <= 0 then
			return
		elseif p266 > 0 then
			local v267 = p265.Config.Shatterpoint
			local v268 = p265.Rig:GetAttribute("ShatterpointHP")
			local v269 = v268 + p266
			local v270 = v267.Max
			local v271 = math.clamp(v269, 0, v270)
			if v268 < v271 then
				v_u_78(p265, "ShatterCharge")
			end
			p265.Rig:SetAttribute("ShatterpointHP", v271)
		end
	end
	function v1.sv_DamageCrystalHP(_, p_u_272, p273)
		-- upvalues: (copy) v_u_78, (copy) v_u_19, (copy) v_u_68
		if p_u_272.State.Shattered then
			if (p_u_272.Rig:GetAttribute("ShatterpointHP") or 0) > 0 then
				p_u_272.Rig:SetAttribute("ShatterpointHP", 0)
			end
		else
			local v274 = p_u_272.Config.Shatterpoint
			local v275 = p_u_272.Rig:GetAttribute("ShatterpointHP") - p273
			local v276 = v274.Max
			local v277 = math.clamp(v275, 0, v276)
			v_u_78(p_u_272, "ShatterDamaged" .. (p273 > 6 and "Big" or "Small"))
			if v277 <= 0 then
				v_u_78(p_u_272, "ShatterBroken")
				p_u_272:SetCooldownOf("Shatterpoint", v274.BrokenTime)
				p_u_272:PCallLocal("OnCrystalHPBroken")
				p_u_272.State.Shattered = true
				if p_u_272.ShatterpointThread then
					task.cancel(p_u_272.ShatterpointThread)
				end
				p_u_272.ShatterpointThread = v_u_19(v274.BrokenTime, function()
					-- upvalues: (ref) v_u_68, (copy) p_u_272
					v_u_68("sv_RepairCrystalShield", "lol", p_u_272)
				end)
			end
			p_u_272.Rig:SetAttribute("ShatterpointHP", v277)
		end
	end
elseif v_u_20 then
	function v1.lcl_OnCrystalHPBroken(_, p278)
		p278.State.Shattered = false
	end
	function v1.lcl_OnCrystalHPRecharged(_, p279)
		p279.State.Shattered = true
	end
	function v1.lcl_createCrystalIndicator(_, p280)
		if p280.Instances.CrystalIndicator then
			for _, v281 in p280.Instances.CrystalIndicator do
				v281:Destroy()
			end
			p280.Instances.CrystalIndicator = nil
		end
		local v282 = Instance.new("Attachment")
		local v283 = Instance.new("Attachment")
		local v284 = p280.Config.Crystal.ChargeVFX.Beam:Clone()
		local v285 = p280.Config.Crystal.ChargeVFX.EndPoint:Clone()
		v282.Position = Vector3.new(0, 0, 0)
		v283.Position = Vector3.new(0, 0, 0)
		v284.Attachment0 = v282
		v284.Attachment1 = v283
		v285.CFrame = p280.Rig.Crystal.PrimaryPart.CFrame
		v285.Transparency = 0.85
		v285.Size = Vector3.new(0, 0, 0)
		v282.Parent = p280.Rig.PrimaryPart
		v283.Parent = workspace.Terrain
		v284.Parent = workspace.Map.Ingame
		v285.Parent = workspace.Map.Ingame
		p280.Instances.CrystalIndicator = {}
		p280.Instances.CrystalIndicator.AttachmentStart = v282
		p280.Instances.CrystalIndicator.AttachmentEnd = v283
		p280.Instances.CrystalIndicator.Beam = v284
		p280.Instances.CrystalIndicator.Target = v285
		return p280.Instances.CrystalIndicator
	end
	function v1.destroyCrystalIndicator(_, p286)
		if p286.Instances.CrystalIndicator then
			for _, v287 in p286.Instances.CrystalIndicator do
				v287:Destroy()
			end
			p286.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalEquipped(_, _) end
	function v1.lcl_OnCrystalUnequipped(_, p288)
		local v289 = p288.ConnectionDictionary.CrystalIndicator
		if v289 then
			v289:Disconnect()
			p288.ConnectionDictionary.CrystalIndicator = nil
		end
		local v290 = p288.Instances.CrystalIndicator
		if v290 then
			for _, v291 in v290 do
				v291:Destroy()
			end
			p288.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalFire(_, p292)
		-- upvalues: (copy) v_u_10, (copy) v_u_68
		local _ = p292.Config.Crystal
		p292.State.IsCrystalEquipped = false
		v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", false)
		v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p292)
		p292.Animations.CrystalThrowCharge:Stop()
		p292.Animations.CrystalThrow:Play()
	end
	function v1.lcl_ToggleCrystalEnabled(_, _, p293)
		-- upvalues: (copy) v_u_10
		v_u_10:ToggleLockForAbilityIcon("Crystal", "CrystalDisablerGlobal", not p293)
	end
	function v1.lcl_OnAxeHit(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeMiss(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeChargeStart(_, _) end
end
local v294 = {}
local v348 = {
	["Name"] = "Crystal Pitch",
	["Icon"] = "rbxassetid://105915329809523",
	["LayoutOrder"] = 1,
	["KeybindType"] = "AltAbility1",
	["DeviceToFlavorText"] = {
		["Mobile"] = "[Hold]",
		["PC"] = "[Use Twice]",
		["Console"] = "[Use Twice]"
	},
	["DeviceToButtonType"] = {
		["Mobile"] = "Sensitive",
		["PC"] = "Toggle",
		["Console"] = "Toggle"
	},
	["Cooldown"] = 16,
	["Callback"] = function(p_u_295, p296)
		-- upvalues: (copy) v_u_21, (copy) v_u_68, (copy) v_u_20, (copy) v_u_10, (copy) v_u_18, (copy) v_u_7, (copy) v_u_4, (copy) v_u_14, (copy) v_u_62, (copy) v_u_3, (copy) v_u_6
		local v297
		if v_u_21 then
			v297 = not p_u_295.State.IsCrystalEquipped
		else
			v297 = p296
		end
		local v_u_298 = p_u_295.Config.Crystal
		if v_u_21 then
			if p_u_295.State.IsCrystalEquipped then
				return "Cancelled"
			end
			p_u_295.State.IsCrystalEquipped = v297
			p_u_295:SetCooldownOf("Crystal", 0)
			p_u_295.State.LastCrystalEquipped = os.clock()
			p_u_295.DisabledAbilities.Axe = true
			v_u_68(("sv_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/sv_CrystalCallback", p_u_295)
			return v297
		end
		if v_u_20 then
			if p296 == "Cancelled" or not v297 then
				return
			end
			p_u_295.State.IsCrystalEquipped = v297
			v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", v297)
			v_u_68(("lcl_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/CrystalEquip", p_u_295)
			if v297 then
				v_u_18(function()
					-- upvalues: (copy) v_u_298, (ref) v_u_10, (copy) p_u_295, (ref) v_u_68, (ref) v_u_7, (ref) v_u_4, (ref) v_u_14, (ref) v_u_62, (ref) v_u_3, (ref) v_u_6
					local v_u_299 = workspace.CurrentCamera
					local v300 = v_u_298.MinChargeTime
					local v301 = v_u_298.MaxChargeTime
					local v_u_302 = 0
					local v303 = 0
					local v304 = v300 / v301
					local v305 = false
					local v306 = os.clock()
					local v_u_307 = v_u_10:CreateSpeedMultiplier(p_u_295.Rig, 1, "JDCrystalCharging")
					local v_u_308 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalChargeFOV")
					local v309 = v_u_68("lcl_createCrystalIndicator", "CrystalPitch", p_u_295)
					local v310 = v_u_7.new()
					v310.FadeInTime = 2
					v310.Frequency = 0.15
					v310.Amplitude = 0.2
					v310.Sustain = true
					v310.PositionInfluence = Vector3.new(0.05, 0.05, 0.05)
					v310.RotationInfluence = Vector3.new(0.1, 0.1, 0.1)
					p_u_295.Maid:GiveTask(v310)
					v310:Start()
					p_u_295.Animations.CrystalThrowCharge:Play()
					local v311 = v_u_298.ChargeUI:Clone()
					local v312 = v311.Bar
					local v313 = v312.Percent
					v311.Parent = p_u_295.Player.PlayerGui.TemporaryUI
					local v_u_314 = v_u_299.CFrame
					v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value+1, function(p315, p316, _)
						-- upvalues: (ref) v_u_314, (copy) v_u_299, (ref) v_u_302
						if workspace.CurrentCamera~=v_u_299 then return end
                        v_u_314 = v_u_299.CFrame
						local v317 = v_u_302
						local v318 = math.min(v317, 0.75)
						local v319 = v_u_299
						v319.CFrame = v319.CFrame * (CFrame.new(p315) * CFrame.Angles(p316.X * v318, p316.Y * v318, p316.Z * v318))
					end)
					local v320 = v_u_302
					local function restoreCrystalCamera()
                        if workspace.CurrentCamera==v_u_299 then v_u_299.CFrame=v_u_314 end
                    end
					while p_u_295 and (p_u_295.State and p_u_295.State.IsCrystalEquipped) do
						if os.clock() - v306 > v_u_298.ChannelTime then
							v_u_302 = v320 + v303
							if not v305 then
								v_u_4:Create(v_u_307, TweenInfo.new(0.3), {
									["Value"] = v_u_298.ChargeSpeedMult
								}):Play()
								v305 = true
							end
							local v322 = v_u_302 / v301
							local v323 = math.clamp(v322, 0, 1)
							local v324 = v323 * 100
							v313.Text = ("%*%%"):format((math.floor(v324)))
							v312.ImageColor3 = Color3.new(1, 0, 0):Lerp(Color3.new(0, 1, 0), v323)
							v_u_308.Value = 1 - v323 * 0.04
							local v325 = p_u_295.HeldAbilities
							if v325 then
								v325 = p_u_295.HeldAbilities.Crystal
							end
							if v323 >= 1 and not p_u_295.State.CrystalFullChargeTime then
								p_u_295.State.CrystalFullChargeTime = os.clock()
							end
							local v326 = p_u_295.State.CrystalFullChargeTime and os.clock() - p_u_295.State.CrystalFullChargeTime or 0
							local v327 = v300 < v_u_302 and not v325
							if not v327 then
								if v323 >= 1 then
									v327 = p_u_295.Config.Crystal.MaximumHoldTime <= v326
								else
									v327 = false
								end
							end
							local v328 = v_u_302 / v301
							local v329 = v300 / v301
							v304 = math.clamp(v328, v329, 1)
							if v327 then
								v311:Destroy()
								v_u_10:CreateSpeedMultiplier(p_u_295.Rig, v_u_298.ChargeSpeedMult, "JDCrystalCharging", 1.5, true)
								v_u_14:FireServerConnection(("%*CrystalInput"):format(p_u_295.Player.Name), "REMOTE_EVENT", v304)
								p_u_295.State.CrystalFullChargeTime = nil
								break
							end
							v320 = v_u_302
						end
						local _ = (p_u_295.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
						local v330
						if p_u_295.Player:GetAttribute("Device") == "Mobile" then
							v330 = p_u_295.Rig.PrimaryPart.CFrame.Position + v_u_299.CFrame.LookVector + v_u_299.CFrame.UpVector / 3
						else
							v330 = v_u_10:GetPlayerMousePosition(p_u_295.Player)
						end
						local v331 = CFrame.lookAt(p_u_295.Rig.PrimaryPart.Position, v330) * CFrame.new(0, 0, -500)
						local v332 = p_u_295.Rig.PrimaryPart
						local v333 = v_u_298.MinSpeed
						local v334 = v_u_298.MaxSpeed
						local v335 = math.lerp(v333, v334, v304)
						local v336 = v332.CFrame
						local v337 = (p_u_295.Rig.Humanoid.HipHeight + v332.Size.Y / 2) / 2
						local v338 = v336 + Vector3.new(0, v337, 0)
						local v339 = (v331.Position - v338.Position).Unit * v335
						local v340 = v_u_298.ProjectileArc
						local v341 = RaycastParams.new()
						v341.RespectCanCollide = true
						v341.CollisionGroup = "Killers"
						v341.FilterType = Enum.RaycastFilterType.Exclude
						v341.FilterDescendantsInstances = workspace.Players:GetDescendants()
						local _, v342, v343, v344, v345 = v_u_62(Vector3.new(0, 1, 0) * -v340, v339, v338.Position, v341)
						if v309 and (v309.AttachmentStart and (v309.AttachmentEnd and v309.Beam)) then
							v309.Beam.CurveSize0 = v342
							v309.Beam.CurveSize1 = v343
							v309.AttachmentStart.CFrame = v309.AttachmentStart.Parent.CFrame:inverse() * v344
							v309.AttachmentEnd.CFrame = v309.AttachmentEnd.Parent.CFrame:inverse() * v345
							v309.Target:PivotTo(v345)
						end
						v303 = v_u_3.Heartbeat:Wait()
                        restoreCrystalCamera()
					end
					task.delay(0.5, function()
						-- upvalues: (copy) v_u_307, (ref) v_u_4, (ref) v_u_6
						if v_u_307 then
							v_u_4:Create(v_u_307, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
								["Value"] = 1
							}):Play()
							v_u_6:AddItem(v_u_307, 0.5)
						end
					end)
					v_u_68("lcl_destroyCrystalIndicator", "CrystalPitch", p_u_295)
					for _, v346 in p_u_295.Rig.PrimaryPart:GetChildren() do
						if v346:IsA("Sound") and v346.Name == "CrystalWindup" then
							v346:Stop()
							v346:Destroy()
						end
					end
					if typeof(v311) == "Instance" and v311.Parent then
						v311:Destroy()
					end
					if v310 then
						v310:Destroy()
                        restoreCrystalCamera()
					end
					v_u_4:Create(v_u_308, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Value"] = 1
					}):Play()
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_308
						if v_u_308 and v_u_308.Parent then
							v_u_308:Destroy()
						end
					end)
					if v304 > 0.75 then
						task.delay(0.75, function()
							-- upvalues: (ref) v_u_10, (ref) p_u_295, (ref) v_u_4
							local v_u_347 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalThrowBump")
							v_u_4:Create(v_u_347, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Value"] = 1.03
							}):Play()
							task.delay(0.08, function()
								-- upvalues: (ref) v_u_4, (copy) v_u_347
								v_u_4:Create(v_u_347, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Value"] = 1
								}):Play()
								task.delay(0.22, function()
									-- upvalues: (ref) v_u_347
									if v_u_347 and v_u_347.Parent then
										v_u_347:Destroy()
									end
								end)
							end)
						end)
					end
					v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p_u_295)
				end)
			end
		end
	end
}
v294.Crystal = v348
v294.Axe = {
	["Name"] = "Hatchet",
	["Icon"] = "rbxassetid://132860556350463",
	["LayoutOrder"] = 2,
	["KeybindType"] = "AltAbility2",
	["Cooldown"] = 35,
	["CurrentRecharge"] = 0,
	["ChargeDuration"] = 0,
	["RechargeInverted"] = true,
	["Callback"] = function(p_u_349, _)
		-- upvalues: (copy) v_u_21, (copy) v_u_78, (copy) v_u_68, (copy) v_u_13, (copy) v_u_10, (copy) v_u_19, (copy) v_u_4, (copy) v_u_6, (copy) v_u_11, (copy) v_u_83, (copy) v_u_15, (copy) v_u_14, (copy) v_u_89, (copy) v_u_73, (copy) v_u_20
		local v_u_350 = p_u_349.Config.Axe
		if v_u_21 then
			p_u_349.AbilitiesDisabled = true
			v_u_78(p_u_349, "Draw")
			task.delay(0.4, function()
				-- upvalues: (ref) v_u_78, (copy) p_u_349
				v_u_78(p_u_349, "Swing")
			end)
			v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, true)
			v_u_13:ApplyStatus(p_u_349.Rig, "Resistance", {
				["Duration"] = v_u_350.Windup,
				["Level"] = 1
			})
			v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.WindupSpeed, "jdaw", v_u_350.Windup)
			v_u_19(v_u_350.Windup, function()
				-- upvalues: (copy) p_u_349, (ref) v_u_10, (copy) v_u_350, (ref) v_u_4, (ref) v_u_6, (ref) v_u_11, (ref) v_u_13, (ref) v_u_78, (ref) v_u_83, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_19
				p_u_349:PCallLocal("OnAxeChargeStart")
				local v_u_351 = false
				local v_u_352 = v_u_10:ApplyVelocity(p_u_349.Rig.PrimaryPart, v_u_350.DashSpeed)
				v_u_4:Create(v_u_352, TweenInfo.new(v_u_350.DashLength), {
					["LineVelocity"] = v_u_352.LineVelocity / 3
				}):Play()
				v_u_6:AddItem(v_u_352, v_u_350.DashLength)
				local v353 = v_u_11
				local v354 = p_u_349.Player
				local v362 = {
					["Size"] = Vector3.new(5, 7, 5),
					["CFrameOffset"] = CFrame.new(0, 0, -2.5),
					["Damage"] = function(p355)
						-- upvalues: (ref) v_u_350
						if p355.Name == "JohnDoe" then
							return v_u_350.DamageWife
						else
							return v_u_350.Damage
						end
					end,
					["Time"] = v_u_350.DashLength,
					["Knockback"] = 0,
					["HitMultiple"] = false,
					["Connections"] = {
						["Hit"] = function(p356)
							-- upvalues: (ref) v_u_13, (ref) v_u_78, (ref) p_u_349, (copy) v_u_352, (ref) v_u_351, (ref) v_u_83, (ref) v_u_350, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_10, (ref) v_u_19
							local v357 = v_u_13:PlayerHasStatus(p356, "Resonance")
							v_u_78(p_u_349, v357 and "ResonanceHit" or "DefaultHit")
							p_u_349:PCallLocal("OnAxeHit")
							v_u_352:Destroy()
							v_u_351 = true
							local v358 = 0
							if v357 and not p356:GetAttribute("StunnedDisabled") then
								v358 = v357.Level
								local v359 = JaneBalance.Stun(v_u_350,v358,JaneBalance.Count(p_u_349))
								if v358 == 3 then
									v_u_15:IncrementAchievementProgress(p_u_349.Player, "JaneDoeSuper3")
								end
								local v360 = { "ResonanceStun1", "ResonanceStun2", "ResonanceStun3" }
								if v360[v358] then
									v_u_78(p_u_349, v360[v358], {
										["Parent"] = p356.PrimaryPart
									})
								end
								if v359>0 then v_u_13:ApplyStatus(p356,"Stunned",{Duration=v359})end
								v_u_13:RemoveStatus(p356, "Resonance")
								v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", 0, 0)
								v_u_89(p_u_349, "Offensive", {
									["Money"] = 5
								}, "Hit Killer with Resonance as Jane Doe")
							else
								v_u_73(p356, v_u_350.NoResonanceStatuses)
								v_u_89(p_u_349, "Support", {
									["KillerChance"] = 0.25
								}, "Hit Killer with Hatchet as Jane Doe")
							end
							local v361 = v_u_350.HitRechargeLevels[v358 + 1]
							v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361)
							v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagHit, true)
							v_u_19(v_u_350.EndlagHit, function()
								-- upvalues: (ref) p_u_349
								p_u_349.AbilitiesDisabled = false
							end)
						end,
						["Ended"] = function()
							-- upvalues: (ref) v_u_19, (ref) v_u_68, (ref) p_u_349, (ref) v_u_351, (ref) v_u_10, (ref) v_u_350
							v_u_19(0.3, function()
								-- upvalues: (ref) v_u_68, (ref) p_u_349
								v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, false)
							end)
							if not v_u_351 then
								p_u_349:PCallLocal("OnAxeMiss")
								v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagMiss, true)
								v_u_19(v_u_350.EndlagMiss, function()
									-- upvalues: (ref) p_u_349
									p_u_349.AbilitiesDisabled = false
								end)
							end
						end
					}
				}
				v353:CreateHitbox(v354, v362)
			end)
		elseif v_u_20 then
			p_u_349.Animations.Axe:Play()
			v_u_10:ToggleSprinting("JaneAxe", false)
		end
	end
}
v1.Abilities = v294
return v1]========],[========[
ServerStorage/Assets/Survivors/JaneDoe/Behavior]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.KillerExclusive.Resonance.Source==[========[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Util = require(ReplicatedStorage.Modules.Util)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Actors = require(ReplicatedStorage.Modules.Actors)
local t1 = {
	Data = {
		Duration = 40,
		MaxLevel = 3,
		Stackable = false,
		Description = "Increases stun duration for Jane's Hatchet depending on level.\nWears off once stunned.",
		StunDurations = {
			[1] = 2.25,
            [2] = 3.25,
            [3] = 4.25
		}
	}
}

function t1.Applied(p1) -- line: 24
	-- upvalues: RunService (copy), Debris (copy), Actors (copy), t1 (copy), Util (copy), Statuses (copy)
	if RunService:IsServer() then
		if p1.BellParticles then
			for _, v in pairs(p1.BellParticles) do
				v.Enabled = false
				Debris:AddItem(v, 1.75)
			end

			p1.BellParticles = nil
		end

		p1.BellParticles = {}

		local PrimaryPart = p1.Character.PrimaryPart

		if PrimaryPart and p1.Level == 3 then
			local clone = script.ParticleHolder.Level3.Glow:Clone()

			clone.Parent = PrimaryPart
			table.insert(p1.BellParticles, clone)
		end

		local v13 = script.ParticleHolder:FindFirstChild(`Level{ p1.Level }`)

		for _, child in pairs(p1.Character:GetChildren()) do
			if child:IsA("BasePart") and v13 then
				for _, child2 in (v13:GetChildren()) do
					if not child2:GetAttribute("RootPart") then
						local clone = child2:Clone()

						clone.Parent = child
						table.insert(p1.BellParticles, clone)
					end
				end
			end
		end

		local Applier = p1.Data.Applier
		local v20 = Applier and Actors.CurrentActors[Applier]

		if v20 and v20.ActorName == "JaneDoe" then
			if v20.Behavior and v20.Behavior.sv_ToggleCrystalEnabled then
				v20.Behavior:sv_ToggleCrystalEnabled(v20, "AntiStack", false)
			else
				warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
			end
		end

		p1.Appliers = p1.Appliers or {}
		table.insert(p1.Appliers, Applier)

		if t1.Data.MaxLevel == p1.Level then
			for _, child in (workspace.Players.Killers:GetChildren()) do
				if child == p1.Character or not Util:IsAlive(child) then
					continue
				end

				local v23 = Statuses:PlayerHasStatus(child, "Resonance")

				if not v23 or v23.Level ~= t1.Data.MaxLevel then
					return
				end
			end

			if true then
				for _, v in pairs(Actors.CurrentActors) do
					if v.ActorName == "JaneDoe" then
						if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
							v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", false)
						else
							warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
						end
					end
				end
			end
		end
	end
end
function t1.Removed(p2) -- line: 109
	-- upvalues: RunService (copy), Actors (copy)
	if RunService:IsServer() then
		for _, v in ipairs(p2.Appliers) do
			local v29 = v and Actors.CurrentActors[v]

			if v29 and v29.ActorName == "JaneDoe" then
				if v29.Behavior and v29.Behavior.sv_ToggleCrystalEnabled then
					v29.Behavior:sv_ToggleCrystalEnabled(v29, "AntiStack", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end

		for _, v in pairs(Actors.CurrentActors) do
			if v.ActorName == "JaneDoe" then
				if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
					v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end
	end

	if p2.BellParticles then
		for _, v in pairs(p2.BellParticles) do
			v.Enabled = false
			game.Debris:AddItem(v, 1.75)
		end

		p2.BellParticles = nil
	end
end

return t1

]========],[========[
ReplicatedStorage/Modules/StatusEffects/KillerExclusive/Resonance]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.Stunned.Source==[========[
-- FCT lifecycle + UPD immunity timing. Existing combat damage behavior is preserved.
local RunService=game:GetService("RunService")
local Modules=game.ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Util=require(Modules.Util)
local Rules=require(script.Rules)
local Stunned={Data={Duration=6,MaxLevel=1,IsNegative=true,Stackable=false,TimeStackable=false,Hidden=false}}
local function actorFor(status)
 return Actors.CurrentActors[status.Player] or Actors.CurrentActors[status.Character]
end
local function sound(actor,name)
 local id=actor and actor.Config and actor.Config.Sounds and actor.Config.Sounds[name]
 if id and actor.Rig and actor.Rig.PrimaryPart then require(Modules.Sounds):Play(id,{Parent=actor.Rig.PrimaryPart}) end
end
local function cancelOverride(status)
 local thread=status.UnstunThread;status.UnstunThread=nil
 if thread and thread~=coroutine.running() then pcall(task.cancel,thread) end
end
function Stunned.Applied(status)
 if RunService:IsClient() then
  local actor=actorFor(status)
  local animation=actor and actor.Animations and actor.Animations.Stunned
  local behavior=actor and actor.Behavior
  if behavior then
   local callback=status.Data.StunDuration and type(animation)=="table" and animation.Cancel and behavior.OnStunnedEnd or behavior.OnStunned
   if callback then callback(behavior,actor,status.Data.StunDuration) end
  end
  if animation then
   if typeof(animation)=="table" then
    if status.Data.StunDuration and animation.Cancel then animation.Cancel:Play(0)
    else
     if animation.Start then animation.Start:Play(0) end
     if animation.Loop then animation.Loop:Play(0) end
     status.StunnedAnims=animation
    end
   else animation:Play(0) end
  end
  if not status.SpeedMultiplier then status.SpeedMultiplier=Util:CreateSpeedMultiplier(status.Player,0,"Stunned") end
  return
 end
 local character=status.Character
 if character.Parent and character.Parent.Name=="Killers"then
  local serial=(character:GetAttribute("FBStunSerial")or 0)+1
  character:SetAttribute("FBStunSerial",serial)
  Util:GiveInvincible(character,"FBStunned")
 end
 local actor=actorFor(status)
 -- Capture before Stunned attribute observers cancel the casting ability and clear its override.
 local override=actor and actor.Config and tonumber(actor.Config.StunDuration)
 if actor and actor.Behavior.GetStunOverride then override=actor.Behavior:GetStunOverride(actor) end
 if override and override>0 then status.Data.StunDuration=override end
 Util:GiveStackableAttribute(character,"StunnedDisabled","StunPort")
 character:SetAttribute("Stunned",true)
 require(Modules.JaneBalance).OnKillerStunned(character)
 if not actor then return end
 actor:DisableAbilities("Stunned",true)
 if actor.Behavior.OnStunned then actor.Behavior:OnStunned(actor,status.Data.StunDuration) end
 require(Modules.Sounds):PlayVoiceline(actor,"Stunned")
 sound(actor,"Stunned")
 override=override or (not actor.Behavior.GetStunOverride and tonumber(actor.Config.StunDuration) or nil)
 if override and override>0 then
  cancelOverride(status)
  status.UnstunThread=task.delay(override,function()
   status.UnstunThread=nil
   if not character.Parent or not character:GetAttribute("Stunned") then return end
   local statuses=require(Modules.Statuses)
   statuses:RemoveStatus(status.Player,"Stunned")
   local handled=actor.Behavior.OnUnstoppableBoost and actor.Behavior:OnUnstoppableBoost(actor)
   if not handled and not statuses:PlayerHasStatus(status.Player,"Speed") then statuses:ApplyStatus(status.Player,"Speed",{Level=1,Duration=3+Rules.CountSentinels(Actors.CurrentActors)}) end
   sound(actor,"StunEnded")
   if actor.Behavior.OnStunnedEnd then actor.Behavior:OnStunnedEnd(actor) end
  end)
  status.Data.StunDuration=override
 end
end
function Stunned.Removed(status)
 cancelOverride(status)
 if status.SpeedMultiplier then
  local multiplier=status.SpeedMultiplier;status.SpeedMultiplier=nil
  task.delay(status.StunnedAnims and status.StunnedAnims.End and .6 or .25,function()
   if multiplier.Parent then
    game.TweenService:Create(multiplier,TweenInfo.new(.75),{Value=1}):Play()
    game.Debris:AddItem(multiplier,.75)
   end
  end)
 end
 if status.StunnedAnims then
  for _,name in {"Start","Loop"} do if status.StunnedAnims[name] then status.StunnedAnims[name]:Stop() end end
  if status.StunnedAnims.End then status.StunnedAnims.End:Play() end
  status.StunnedAnims=nil
 end
 if RunService:IsServer() then
  local character=status.Character
  character:SetAttribute("Stunned",nil)
  if character.Parent and character.Parent.Name=="Killers"then
   local serial=character:GetAttribute("FBStunSerial")
   task.delay(1,function()
    if character.Parent and not character:GetAttribute("Stunned")and character:GetAttribute("FBStunSerial")==serial then Util:RemoveInvincible(character,"FBStunned")end
   end)
  end
  local duration=Rules.Duration(Rules.CountSentinels(Actors.CurrentActors),status.Data.ResonanceDuration)
  -- Replacing this named source cancels the old timer; unrelated immunity sources survive expiry.
  local humanoid=character:FindFirstChildOfClass("Humanoid")
  if character.Parent and humanoid and humanoid.Health>0 then Util:GiveStackableAttribute(character,"StunnedDisabled","StunPort",duration)
  else Util:RemoveStackableAttribute(character,"StunnedDisabled","StunPort") end
  local actor=actorFor(status)
  if actor then actor:DisableAbilities("Stunned",false) end
 end
end
function Stunned.Heartbeat() end
return Stunned
]========],[========[
ReplicatedStorage/Modules/StatusEffects/Stunned]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.SurvivorExclusive.Subspaced.Source==[========[
local tweenInfo = TweenInfo.new(1)
local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 3,
		Stackable = false,
		Description = "Applies a pink tint to your screen with high contrast & disorients your screen if inflicted with Subspaced II or greater.\nEvery level of this status intensifies the effect, capping at Subspaced III.\nAlso makes you unable to hear chase & terror radius themes."
	}
}
local t2 = {
	[1] = {
		Default = {
			Brightness = 0.275,
			Contrast = 1,
			Saturation = -0.25
		},
		Epilepsy = {
			Brightness = 0.25,
			Contrast = 1,
			Saturation = -0.25
		}
	},
	[2] = {
		Default = {
			Brightness = 0.55,
			Contrast = 0.8,
			Saturation = -0.5
		},
		Epilepsy = {
			Brightness = 0.15,
			Contrast = 0.9,
			Saturation = -0.5
		}
	},
	[3] = {
		Default = {
			Brightness = 0.825,
			Contrast = 0.6,
			Saturation = -0.75
		},
		Epilepsy = {
			Brightness = 0.05,
			Contrast = 0.8,
			Saturation = -0.75
		}
	}
}

local function toggleChaseThemes(p1) -- line: 52
	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", not p1)
		end
	end
end

function t1.Applied(p2) -- line: 62
	-- upvalues: t2 (copy), tweenInfo (copy)
	if game["Run Service"]:IsClient() and (not p2.Blur or not p2.ColorCorrection) then
		if not p2.Blur or not p2.ColorCorrection then
			for _, child in pairs(game.Lighting:GetChildren()) do
				if child.ClassName:find("Effect") and not child:GetAttribute("originalVal") and not child.Name:find("SubspaceVFX") then
					child:SetAttribute("originalVal", child.Enabled)
					child.Enabled = false
				end
			end

			p2.Blur = Instance.new("BlurEffect")
			p2.Blur.Name = "SubspaceVFXBlur"
			p2.Blur.Size = 0
			p2.Blur.Parent = game.Lighting
			p2.ColorCorrection = Instance.new("ColorCorrectionEffect")
			p2.ColorCorrection.Name = "SubspaceVFXColorCorrection"
			p2.ColorCorrection:SetAttribute("IgnoredByInjuredSaturation", true)
			p2.ColorCorrection.Parent = game.Lighting
		end

		local SettingValue = require(game.ReplicatedStorage.Modules.Util):GetSettingValue("EpilepsyMode")
		local v11 = not SettingValue and "Default" or "Epilepsy"
		local v12 = t2[p2.Level] or t2[3]
		local v13 = v12[v11] or v12.Default

		p2.__highlights = {}
		p2.__connections = {}
		table.insert(p2.__connections, workspace.DescendantAdded:Connect(function(descendant) -- line: 91
			-- upvalues: p2 (copy)
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				descendant.FillTransparency = 1
				descendant.OutlineTransparency = 1
			end
		end))

		for _, descendant in (workspace:GetDescendants()) do
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				game.TweenService:Create(descendant, tweenInfo, {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()
			end
		end

		game.TweenService:Create(p2.Blur, TweenInfo.new(0.5), {
			Size = SettingValue and 2.5 * p2.Level or 4 * p2.Level
		}):Play()
		game.TweenService:Create(p2.ColorCorrection, TweenInfo.new(0.25), {
			Brightness = v13.Brightness,
			Contrast = v13.Contrast,
			Saturation = v13.Saturation,
			TintColor = Color3.new(1, 0.6, 1)
		}):Play()

		if p2.Level > 1 then
			local u16 = math.clamp(p2.Level * 80, 85, not SettingValue and 500 or 250)
			local Unit = Vector3.new(math.random(-40, 40), math.random(-20, 20), math.random(-0, 0)).Unit

			task.spawn(function() -- line: 119
				-- upvalues: p2 (copy), Unit (copy), u16 (ref)
				local n1 = 0.016

				while p2.Blur and p2.Blur.Parent do
					local CurrentCamera = workspace.CurrentCamera

					CurrentCamera.CFrame = CurrentCamera.CFrame * CFrame.Angles(math.rad(Unit.X * u16 * n1), math.rad(Unit.Y * u16 * n1), (math.rad(Unit.Z * u16 * n1)))
					u16 -= u16 * n1 * 1.25
					n1 = task.wait()
				end
			end)
		end
	end

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", true)
		end
	end
end
function t1.Removed(p3) -- line: 133
	-- upvalues: tweenInfo (copy)
	if game["Run Service"]:IsServer() then
		return
	end

	for _, v in pairs({
		p3.Blur,
		p3.ColorCorrection
	}) do
		if v:IsA("BlurEffect") then
			game.TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = 0
			}):Play()
		elseif v:IsA("ColorCorrectionEffect") then
			game.TweenService:Create(v, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Brightness = 0,
				Contrast = 0,
				Saturation = 0,
				TintColor = Color3.new(1, 1, 1)
			}):Play()
		end

		game.Debris:AddItem(v, 1)
	end

	for _, child in pairs(game.Lighting:GetChildren()) do
		if child:GetAttribute("originalVal") then
			child.Enabled = child:GetAttribute("originalVal")
			child:SetAttribute("originalVal", nil)
		end
	end

	for v24, v25 in p3.__highlights or {} do
		if v24 and v24.Parent then
			game.TweenService:Create(v24, tweenInfo, {
				FillTransparency = v25.Fill,
				OutlineTransparency = v25.Outline
			}):Play()
			p3.__highlights[v24] = nil
		end
	end

	for _, v27 in p3.__connections or {} do
		v27:Disconnect()
	end

	p3.Blur = nil
	p3.ColorCorrection = nil

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", false)
		end
	end
end

return t1

]========],[========[
ReplicatedStorage/Modules/StatusEffects/SurvivorExclusive/Subspaced]========])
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
ReplicatedStorage/Modules/GameplayPolish]========])
setup();failAt=writes+2;assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.JaneBalance)
assert(game.ReplicatedStorage.Assets.Survivors.JaneDoe.Config.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v1 = {
	["DisplayName"] = "Jane Doe",
	["Quote"] = "\"Do you still hold on to that fleeting light?\"",
	["Credits"] = "AlexisFunny, sayso_1230, SoyS3BASTIAN, OutIaw_Nova and AerelisVA",
	["RenderImage"] = "rbxassetid://71544296474381",
	["Price"] =67,
	["Class"] = "Sentinel",
	["Locked"] = true,
	["DisplayPrice"] = true,
	["LockedText"] = "Unlock after completing Jane Doe\'s Quests in the Basement. (Found on the side of the Cabin)",
	["Health"] = 60,
	["Speed"] = 12,
	["SilencedTag"] = "JaneDoeSilenced",
	["UI"] = {
		["BaseHealth"] = script.UI.Health,
		["CrystalHeart"] = script.UI.CrystalHeart,
		["CrystallizedBar"] = script.UI.Crystallized
	},
	["Shatterpoint"] = {
		["Max"] = 30,
		["Start"] = 20,
		["DamageMult"] = 0.6,
		["BrokenTime"] = 40
	},
	["Crystal"] = {
		["Damage"] = 0,
		["EquipCooldown"] = 2,
		["AbilityDebounce"] = 0.05,
		["ChannelTime"] = 0.2,
		["DissonanceDuration"] = 10,
		["MaximumHoldTime"] = 2,
		["CrystalChargeVFX"] = script.VFX.Charge,
		["CrystalExplosionVFX"] = script.VFX.Explosion,
		["SpeedMult"] = 0.9,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.5,
		["ProjectileLifetime"] = 6.5,
		["SurvivorHighlightTime"] = 3,
		["KillerHighlightTime"] = 3,
		["SelfHighlightTime"] = 3,
		["SurvivorBuffs"] = {
			["Purified"] = {
				["Level"] = 1,
				["Duration"] = 3
			}
		},
		["SurvivorHeal"] = 0,
		["StatusMaxDuration"] = 30,
		["StatusAddDuration"] = 30,
		["StatusMaxLevel"] = 3,
		["HitKillerRecharge"] = 3,
		["HitSurvivorRecharge"] = 2,
		["AxeDebounce"] = 8,
		["Endlag"] = 0.15,
		["CrystalTemplateSurvivor"] = script.CrystalTemplateSurvivor,
		["CrystalTemplateKiller"] = script.CrystalTemplateKiller,
		["ChargeUI"] = script.ChargeDisplay,
		["ChargeVFX"] = script.AimIndicator,
		["MinSpeed"] = 35,
		["MaxSpeed"] = 250,
		["MinSplash"] = 6,
		["MaxSplash"] = 10,
		["MinChargeTime"] = 0.25,
		["MaxChargeTime"] = 2,
		["ChargeSpeedMult"] = 0.75,
		["ProjectileArc"] = 40
	},
	["Axe"] = {
		["Damage"] = 25,
		["DamageWife"] = 10,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.25,
		["DashSpeed"] = 90,
		["DashLength"] = 0.25,
		["EndlagMiss"] = 1.2,
		["EndlagHit"] = 0.6,
		["EndlagSlowness"] = 0.75,
		["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		},
		["NoResonanceStatuses"] = {
			["Helpless"] = {
				["Duration"] = 2
			},
			["Slowness"] = {
				["Duration"] = 2,
				["Level"] = 2
			}
		},
		["ResonanceStatuses"] = {
			["Stunned"] = {
				["Duration"] = 1.5
			}
		},
		["StunStackPenalty"] = 0.125
	},
	["Expressions"] = {
		["Happy"] = "rbxassetid://125960986904591",
		["Default"] = "rbxassetid://98066770740677",
		["Hurt"] = "rbxassetid://116237039880946",
		["Injured"] = "rbxassetid://130362664593971",
		["Dead"] = "rbxassetid://101586579828855",
		["Drinking"] = "rbxassetid://130133276094543",
		["Focus"] = "rbxassetid://73118711618481",
		["Sad"] = "rbxassetid://117148619091006"
	},
	["Follower"] = {
		["InitialDistance"] = 10,
		["MaintainDistance"] = 60,
		["FootstepDistance"] = 3.5,
		["FootstepTemplate"] = script.Footstep,
		["FootstepSpeed"] = 1.05,
		["FootstepAccel"] = 0.1,
		["FootstepDecay"] = 0.5,
		["FootstepFadeSpeed"] = 1.65,
		["FootstepMaxTransparency"] = 0.65,
		["FootstepLifetime"] = 15,
		["FootstepDisappearLifetime"] = 25,
		["FootstepColor"] = {
			["Survivalist"] = Color3.new(1, 0.968627, 0),
			["Sentinel"] = Color3.new(0.72549, 0, 0),
			["Support"] = Color3.new(0.313725, 1, 0.239216)
		}
	},
	["Animations"] = {
		["Axe"] = "rbxassetid://132256099401529",
		["CrystalThrowCharge"] = "rbxassetid://135345787924593",
		["CrystalThrow"] = "rbxassetid://91081703577244"
	},
	["Sounds"] = {
		["Draw"] = "rbxassetid://76379715457515",
		["Swing"] = "rbxassetid://94765556012798",
		["ResonanceStun1"] = "rbxassetid://76527717477593",
		["ResonanceStun2"] = "rbxassetid://128075551540549",
		["ResonanceStun3"] = "rbxassetid://138198711606556",
		["DefaultHit"] = "rbxassetid://126964476237069",
		["CrystalWindup"] = {
			["SoundId"] = "rbxassetid://125731634464518",
			["Volume"] = 0.65
		},
		["CrystalAmbience"] = "rbxassetid://107491091905317",
		["CrystalFire"] = "rbxassetid://112743771083364",
		["CrystalHitKiller"] = "rbxassetid://71755198326416",
		["CrystalImpact"] = "rbxassetid://73534888421649",
		["CrystalNotif"] = {
			["SoundId"] = "rbxassetid://85295518950172",
			["RollOffMaxDistance"] = 500,
			["RollOffMode"] = Enum.RollOffMode.Linear,
			["Volume"] = 0.35
		},
		["ShatterDamagedSmall"] = {
			"rbxassetid://125363726771347",
			"rbxassetid://117185916499584",
			"rbxassetid://112842587714571",
			"rbxassetid://107110968189406"
		},
		["ShatterDamagedBig"] = {
			"rbxassetid://125164254852943",
			"rbxassetid://119983604247211",
			"rbxassetid://132013114416132",
			"rbxassetid://121822577999863"
		},
		["ShatterBroken"] = "rbxassetid://123194398104143",
		["ShatterRepair"] = "rbxassetid://77687944468796",
		["ShatterCharge"] = "rbxassetid://106523875468227"
	},
	["TextInteractions"] = {
		["Requests"] = {
			["ElliotPizza"] = {
				"Elliot, do you still have a pizza slice?",
				"Excuse me, how many more slices do you have?",
				"I.. need some help, could you spare a slice?",
				"You are far stronger than you think, no matter what happens.",
				"May you hand me a slice?"
			},
			["BuildermanSentry"] = {
				"... A sentry is needed here.",
				"Help the others and place down a sentry.",
				"You need to place a sentry here, Builderman.",
				"Instead of standing there, set up your sentry.",
				"Your assistance is needed, so put down a sentry and help."
			},
			["BuildermanDispenser"] = {
				"We need a dispenser here, Builderman.",
				"Place your Dispenser. Hurry.",
				"You\226\128\153re needed, Builderman. Put down a Dispenser.",
				"A Dispenser is needed here. Do your part.",
				"Stop standing there and place your Dispenser"
			},
			["DusekkarProtection"] = {
				"Dusekkar, your magic would be helpful here.",
				"Can you cast your shield on me? That would be appreciated.",
				"Your force field would be useful here.",
				"I need your assistance, Dusekkar, cast your shield.",
				"Dusekkar, using your force field would be a great help. "
			},
			["HemmorhageAsk"] = {
				"Ha... My wounds need tending to... could you help?",
				"I can\'t wrap this... I could use some assistance here.",
				"Tch... I need some help with this deep wound.",
				"Hey, this wound is growing... can you help me with this?",
				"I\'ve done what I can for this wound... I need your help with it..."
			}
		},
		["Thanks"] = {
			["Regular"] = {
				"Thank you.",
				"I appreciate it.",
				"Stay aware.",
				"This means alot, Thanks.",
				"I\'ll remember this.",
				"I\'ll make it last."
			},
			["DusekkarProtection"] = {
				{
					"Dusekkar: The one who worried the most, ROBLOX\'s issues was something foremost.",
					"JaneDoe: ...",
					"JaneDoe: Of course I worried about ROBLOX.",
					"JaneDoe: Someone had to."
				},
				{ "Dusekkar: Stay sound, the killer is inbound.", "JaneDoe: Thanks." }
			},
			["BuildermanDispenser"] = {
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: I\'ll always be here for you, Jane.",
					"JaneDoe: Here for me? Where were you for the \226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136?!",
					"JaneDoe: What about Doombringer? How is he doing...?",
					"Builderman: He\'s... I... mh...",
					"JaneDoe: Focus."
				}
			},
			["BuildermanSentry"] = {
				{
					"JaneDoe: ...",
					"Builderman: Jane.., I\'ve been worried about you an-",
					"JaneDoe: No.",
					"JaneDoe: I am the last person you should be concerned with.",
					"Builderman: ... Ho- How have you been holding up?",
					"JaneDoe: ..."
				},
				{ "Builderman: There we go, all set up!", "JaneDoe: Tch..." },
				{ "JaneDoe: ...", "Builderman: N-no problem..." }
			}
		}
	}
}
v1.Information = {
	{
		["Separator"] = "GENERAL INFO"
	},
	{
		["Header"] = "JANE DOE",
		["Text"] = "A former tester for ROBLOX, one that was drowning in obsession and isolation. After gaining her ring, a reminder of who she is chasing after, Jane now has a new resolve. Utilizing the same corruption that once took <font color=\"rgb(248,217,109)\">Him</font> away, Jane is able to create openings for her hatchet from a distance and self-sustain through landing her abilities. \n"
	},
	{
		["Header"] = "STATS",
		["Text"] = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v1.Health or 100) .. ("Regular Speed: %*\n"):format(v1.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v1.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v1.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v1.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v1.StaminaGain or 20)
	},
	{
		["Separator"] = "PASSIVES"
	},
	{
		["Header"] = "DIGITAL FOOTPRINT",
		["Quote"] = "\226\128\156JANE DOE TURNED SCARY AFTER MARCH 18!\226\128\157 - Some Robloxian",
		["Text"] = "Jane Doe is able to see the footprints of the Killer.\n"
	},
	{
		["Header"] = "SHATTERPOINT",
		["Quote"] = "\"Throw everything you\226\128\153ve got at me, I\226\128\153ve got nothing to lose.\" - Jane",
		["Text"] = "Jane Doe has a unique health type that is unable to be healed by outside means, but has 40% damage reduction.\n" .. ("Jane Doe spawns with %* Shatterpoint HP and is able to restore it by landing her abilities, up to a maximum of %* Shatterpoint HP.\n"):format(v1.Shatterpoint.Start, v1.Shatterpoint.Max) .. ("If Jane Doe completely loses all of her Shatterpoint HP, <b>she is unable to restore it for %*s.</b>\n"):format(v1.Shatterpoint.BrokenTime) .. "For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.\n"
	},
	{
		["Separator"] = "ABILITIES"
	},
	{
		["Image"] = "rbxassetid://105915329809523",
		["Header"] = "CRYSTAL PITCH",
		["Quote"] = "\"The same corruption that had taken over <font color=\"rgb(248,217,109)\">Him</font>, was repurposed by me.\" - Jane",
		["Text"] = "Cooldown: 16s\n" .. ("Projectile Lifetime: %*s\n"):format(v1.Crystal.ProjectileLifetime) .. "Jane Doe takes out a crystal and pitches it, with the crystal exploding in a radius upon impact with a Killer or surface.\n" .. ("The crystal is initially a slow projectile with a heavy arc, but Jane Doe is able to empower the crystal by holding down the ability and charging it for up to %*s, which increases the speed and explosion radius of the crystal but slows Jane Doe by 30%% while charging.\n"):format(v1.Crystal.MaxChargeTime) .. ("If the crystal hits a survivor, they are granted <b>Purified I</b> for %*s and Jane Doe gains %* Shatterpoint HP.\n"):format(v1.Crystal.SurvivorBuffs.Purified.Duration, v1.Crystal.HitSurvivorRecharge) .. ("If the crystal hits the Killer, they are inflicted with a stack of <b>Resonance</b> and Jane Doe gains %* Shatterpoint HP while also revealing her aura to the Killer for %*s.\n"):format(v1.Crystal.HitKillerRecharge, v1.Crystal.SelfHighlightTime) .. "Hitting the Killer with the crystal from at least 110 studs away will inflict them with two stacks of <b>Resonance</b> instead of just one.\n" .. ("<b>Resonance</b> has a duration of %*s, and repeated applications of <b>Resonance</b> refresh the duration and increase the level of the status by 1, up to a maximum of <b>Resonance III</b>.\n"):format(v1.Crystal.StatusMaxDuration) .. ("<b>Resonance</b> is unable to be applied to the Killer if they are stunned, stun immune, or have had <b>Resonance</b> applied to them within the last %*s.\n"):format(v1.DissonanceDuration)
	},
	{
		["Image"] = "rbxassetid://132860556350463",
		["Header"] = "HATCHET",
		["Quote"] = "\"I wasn\'t going to sit idly, I need to finish this. No matter what.\"",
		["Text"] = "Cooldown: 35s \n" .. ("Damage: %* \n"):format(v1.Axe.Damage) .. ("Jane Doe will equip her Axe, gain <b>Resistance I</b> and after a %*s windup, lunge forward while swinging her Axe.\n"):format(v1.Axe.Windup) .. "If the Axe hits a Killer, it will apply <b>Helpless I</b> and <b>Slowness II</b> for 2s and restore 5 Shatterpoint HP.\n" .. "However, the effects of the Axe scale significantly depending on the amount of <b>Resonance</b> applied to the Killer.\n" .. "If the Killer has <b>Resonance I</b>, they will be Stunned for 2.5s, and Jane Doe will gain 10 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance II</b>, they will be Stunned for 3.5s, and Jane Doe will gain 20 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance III</b>, they will be Stunned for 4.5s, and Jane Doe will gain 30 Shatterpoint HP.\n" .. ("The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.\n"):format(v1.Axe.StunStackPenalty)
	}
}
return v1]========])
assert(game.ReplicatedStorage.Assets.Survivors.JaneDoe.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

require(game.ReplicatedStorage.GlobalTypes)
local v1 = {}
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("TweenService")
local v_u_5 = game:GetService("Players")
local v_u_6 = game:GetService("Debris")
game:GetService("Lighting")
game:GetService("CollectionService")
game:GetService("UserInputService")
local v_u_7 = require(v2.Modules.Misc.Shake)
local v_u_8 = require(v2.Modules.Sounds)
local v_u_9 = require(v2.Modules.Actors)
require(v2.Modules.Ragdolls)
require(v2.Modules.Schematics.Lighting)
local v_u_10 = require(v2.Modules.Util)
require(v2.Systems.Character.Game.Sprinting)
local v_u_11 = require(v2.Modules.Hitboxes)
local v_u_12 = require(v2.Modules.Misc.Maid)
local v_u_13 = require(v2.Modules.Statuses)
local v_u_14 = require(v2.Modules.Network)
local v_u_15 = require(v2.Modules.AchievementUtil)
local v_u_16 = require(v2.Modules.Projectiles)
local v_u_17 = RaycastParams.new()
v_u_17.FilterType = Enum.RaycastFilterType.Exclude
v_u_17.FilterDescendantsInstances = { workspace.Players }
v_u_17.CollisionGroup = "Survivors"
v_u_17.RespectCanCollide = true
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local v_u_18 = task.spawn
local v_u_19 = task.delay
local _ = coroutine.close
local v_u_20 = v_u_3:IsClient()
local v_u_21 = v_u_3:IsServer()
local v_u_22 = v_u_3:IsStudio()
TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)
local v_u_23
if v_u_20 then
	v_u_23 = v_u_5.LocalPlayer
else
	v_u_23 = v_u_20
end
if v_u_20 then
	local _ = workspace.CurrentCamera
end
local function v_u_43(p24, p25, p26, p27)
	local v28 = p27 ^ 2
	local v29 = p25 * p27
	local v30 = 0.5 * p24 * v28 + v29 + p26
	local v31 = v30 - (p24 * v28 + v29) / 3
	local v32 = (0.125 * p24 * v28 + 0.5 * v29 + p26 - 0.125 * (p26 + v30)) / 0.375 - v31
	local v33 = (v32 - p26).magnitude
	local v34 = (v31 - v30).magnitude
	local v35 = (p26 - v30).unit
	local v36 = (v32 - p26).unit
	local v37 = v36:Cross(v35).unit
	local v38 = (v31 - v30).unit
	local v39 = v38:Cross(v35).unit
	local v40 = v37:Cross(v36).unit
	local v41 = CFrame.new(p26.x, p26.y, p26.z, v36.x, v37.x, v40.x, v36.y, v37.y, v40.y, v36.z, v37.z, v40.z)
	local v42 = CFrame.new(v30.x, v30.y, v30.z, v38.x, v39.x, v40.x, v38.y, v39.y, v40.y, v38.z, v39.z, v40.z)
	return v33, -v34, v41, v42
end
local function v_u_62(p44, p45, p46, p47)
	-- upvalues: (copy) v_u_43
	local v48 = p46
	local v49 = {}
	local v50 = 5
	for v51 = 0.05, 5, 0.05 do
		local v52 = v51 ^ 2
		local v53 = p45 * v51
		local v54 = p44 * 0.5 * v52 + v53 + p46
		local v55 = v54.x
		local v56 = v54.y
		local v57 = v54.z
		local v58 = vector.create(v55, v56, v57)
		local v59 = v58 - v48
		local v60 = workspace:Raycast(v48, v59, p47)
		if v60 then
			v50 = v51 - 0.05 + (v60.Position - v48).Magnitude / v59.Magnitude * 0.05
			local v61 = v60.Position
			table.insert(v49, v61)
			break
		end
		table.insert(v49, v58)
		v48 = v58
	end
	return v49, v_u_43(p44, p45, p46, v50)
end
local function v_u_68(p_u_63, p64, p_u_65, ...)
	local v66, v67 = pcall(function(...)
		-- upvalues: (copy) p_u_65, (copy) p_u_63
		if p_u_65.Behavior[p_u_63] then
			return p_u_65.Behavior[p_u_63](p_u_65.Behavior, p_u_65, ...)
		end
	end, ...)
	if v66 then
		return v67
	end
	warn((("[%*]: Failed to call .%*() due to: %*"):format(p64, p_u_63, v67)))
end
local function v_u_73(p69, p70)
	-- upvalues: (copy) v_u_13
	for v71, v72 in pairs(p70) do
		v_u_13:ApplyStatus(p69, v71, v72)
	end
end
local function v_u_78(p74, p75, p76)
	-- upvalues: (copy) v_u_10, (copy) v_u_8
	if p74.Rig and (p74.Rig.Parent and p74.Rig.PrimaryPart) then
		local v77 = v_u_10:CopyTable(p76 or {
			["PlaybackSpeed"] = 0.975 + Random.new():NextNumber() * 0.04999999999999993,
			["Volume"] = 0.35
		})
		v77.Parent = p74.Rig.PrimaryPart
		return v_u_8:Play(p74.Config.Sounds[p75], v77)
	end
end
local function v_u_83(p79)
	-- upvalues: (copy) v_u_9
	local v80 = 0
	for _, v81 in pairs(v_u_9.CurrentActors) do
		local v82 = v81.Rig
		if v82 then
			v82 = v81.Rig:FindFirstChild("Humanoid")
		end
		if p79.ActorName == v81.ActorName and (v82 and v82.Health > 0) then
			v80 = v80 + 1
		end
	end
	return v80
end
local function v_u_89(p84, p85, p86, p87)
	-- upvalues: (copy) v_u_10, (copy) v_u_9
	local v88 = v_u_10:MergeTables({
		["Action"] = p87,
		["RewardType"] = p85
	}, p86 or {})
	v_u_9:IncrementActorStats(p84.Player, v88)
end
function v1.Created(_, p_u_90)
	-- upvalues: (copy) v_u_12, (copy) v_u_21, (copy) v_u_14, (copy) v_u_68, (copy) v_u_22, (copy) v_u_20, (copy) v_u_23, (copy) v_u_10, (copy) v_u_4, (copy) v_u_3, (copy) v_u_9, (copy) v_u_17, (copy) v_u_6
	p_u_90.Maid = v_u_12.new()
	p_u_90.Meta = {}
	p_u_90.Instances = {}
	p_u_90.State = {}
	p_u_90.NetworkConnections = {}
	p_u_90.ConnectionDictionary = {}
	p_u_90.State.Footsteps = {}
	p_u_90.State.TrackedFootsteps = {}
	p_u_90.State.IsCrystalEquipped = false
	p_u_90.State.CrystalMode = "Survivor"
	p_u_90.State.IsChargingCrystal = false
	p_u_90.State.KillerCrystalDisabled = false
	p_u_90.State.Shattered = false
	p_u_90.State.CrystalFullChargeTime = nil
	p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)
	p_u_90.Rig:SetAttribute("ShatterpointResistance", p_u_90.Config.Shatterpoint.DamageMult)
	p_u_90.Rig:AddTag(p_u_90.Config.SilencedTag)
	if v_u_21 then
		p_u_90.DisabledAbilities = {}
		p_u_90.State.CrystalStoppers = {}
		p_u_90.State.LastCrystalEquipped = 0
		p_u_90.State.ResonanceCooldowns = {}
		function p_u_90.PCallAllClients(_, p91, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireAllClientConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", p91, ...)
		end
		function p_u_90.PCallLocal(_, p92, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireClientConnection(p_u_90.Player, ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", p92, ...)
		end
		p_u_90.NetworkConnections.CrystalInput = { ("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p93, p94)
			-- upvalues: (copy) p_u_90, (ref) v_u_68, (ref) v_u_22
			if p93 == p_u_90.Player then
				if os.clock() - p_u_90.State.LastCrystalEquipped < p_u_90.Config.Crystal.ChannelTime then
					return
				elseif p94 > 1 or p94 < 0 then
					p93:Kick("Bloodbath is a 1.9-2.1 Extreme Demon mega-collaboration level hosted, verified and published by Riot on 12 August 2015.[1] Following its verification, it was initially placed at #1 on the Official Extreme and Insane Demon Records List (nowadays known as the Demonlist). Barely any other level would challenge this position for over a year until Sakupen Hell was released, marking the beginning of Bloodbath\'s descent in perceived difficulty. It is the second instalment of the community-designated \'Apocalyptic Trilogy\' of similarly-themed Extreme Demon levels, succeeding Cataclysm and preceding aftermath. A buffed and extended remake, Bloodlust, was verified by knobbelboy and released in 2.1.")
					return
				elseif p_u_90.State.IsCrystalEquipped then
					v_u_68("sv_OnCrystalFire", "JaneDoe/CrystalFire", p_u_90, p94)
				elseif v_u_22 then
					warn("[Jane Doe]: Where yo crystal at?")
				end
			else
				return
			end
		end)
	elseif v_u_20 then
		local v95 = p_u_90.Player == v_u_23
		p_u_90.NetworkConnections.PCallAllClients = { ("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p96, ...)
			-- upvalues: (ref) v_u_68, (copy) p_u_90
			v_u_68("cl_" .. p96, "JaneDoe", p_u_90, ...)
		end)
		if v95 then
			p_u_90.State.ShatterpointHP = p_u_90.Config.Shatterpoint.Max
			p_u_90.Cache.FootstepSpeed = v_u_10:CreateSpeedMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepBoost")
			p_u_90.Cache.FootstepFOV = v_u_10:CreateFOVMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepFOV")
			p_u_90.NetworkConnections.PCallLocal = { ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
			v_u_14:SetConnection(("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p97, ...)
				-- upvalues: (ref) v_u_68, (copy) p_u_90
				v_u_68("lcl_" .. p97, "JaneDoe", p_u_90, ...)
			end)
			local v_u_98 = v_u_23.PlayerGui
			local v_u_99 = nil
			local v_u_100 = nil
			local v_u_101 = nil
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (ref) v_u_99, (copy) p_u_90, (ref) v_u_100, (ref) v_u_101
				local v102 = v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_99 = p_u_90.Config.UI.CrystalHeart:Clone()
				v_u_99.Parent = v102.Bars.Health
				v_u_100 = p_u_90.Config.UI.CrystallizedBar:Clone()
				v_u_100.Parent = v102.Bars.Health
				v_u_101 = p_u_90.Config.UI.BaseHealth:Clone()
				v_u_101.Parent = v102.Bars.Health
			end)
			local v_u_103 = nil
			local v_u_104 = false
			local function v_u_115(p105)
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_101, (ref) v_u_103, (ref) v_u_4, (ref) v_u_104
				if v_u_98.TemporaryUI:FindFirstChild("PlayerInfo") then
					local v106 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health:FindFirstChild("Overheal")
					if v106 then
						if p105 then
							local v_u_107 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v_u_107 then
								return
							end
							v106.Position = UDim2.new(1, 0, -0.37, -4)
							local v108 = v_u_101
							local v109 = v_u_107.Health
							v108.Text = ("%*/%*"):format(math.floor(v109), v_u_107.MaxHealth)
							v_u_103 = v_u_107:GetPropertyChangedSignal("Health"):Connect(function()
								-- upvalues: (ref) v_u_101, (copy) v_u_107
								local v110 = v_u_101
								local v111 = v_u_107.Health
								v110.Text = ("%*/%*"):format(math.floor(v111), v_u_107.MaxHealth)
							end)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
							v_u_101.Position = UDim2.fromScale(0.9, -0.01)
							v_u_4:Create(v_u_101, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Position"] = UDim2.fromScale(1, -0.01),
								["TextTransparency"] = 0,
								["TextStrokeTransparency"] = 0
							}):Play()
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", true)
						else
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", nil)
							if v_u_103 then
								v_u_103:Disconnect()
								v_u_103 = nil
							end
							local v112 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
							if not v112 then
								return
							end
							local v113 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v113 then
								return
							end
							local v114 = v113.Health
							v112.Text = ("%*/%*"):format(math.floor(v114), v113.MaxHealth)
							v106.Position = UDim2.new(1, 0, 0.083, -4)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
						end
						v_u_104 = p105
					end
				else
					return
				end
			end
			local v_u_116 = 0
			local v_u_117 = false
			local v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
			local v_u_119 = NumberSequence.new(1)
			local function v_u_122()
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (ref) v_u_100, (copy) v_u_115, (ref) v_u_104
				local v120 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
				p_u_90.State.ShatterpointHP = v_u_118
				if v_u_118 <= 0 then
					v_u_117 = true
					v_u_116 = 0
					v120.TextColor3 = Color3.fromRGB(255, 111, 111)
					v120.Text = ("0/%*"):format(p_u_90.Config.Shatterpoint.Max)
					if v_u_100 then
						v_u_100.Visible = false
					end
					v_u_115(false)
				else
					if not v_u_104 then
						v_u_115(true)
					end
					if v_u_100 then
						v_u_100.Visible = true
					end
					v120.TextColor3 = Color3.fromRGB(221, 49, 172)
					local v121 = v_u_118
					v120.Text = ("%*/%*"):format(math.floor(v121), p_u_90.Config.Shatterpoint.Max)
				end
			end
			p_u_90.ConnectionDictionary.UpdateShatterpoint = p_u_90.Rig:GetAttributeChangedSignal("ShatterpointHP"):Connect(function()
				-- upvalues: (ref) v_u_118, (copy) p_u_90, (copy) v_u_122
				v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
				v_u_122()
			end)
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (copy) v_u_122
				v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_122()
			end)
			local v_u_123 = v_u_118 / p_u_90.Config.Shatterpoint.Max
			p_u_90.ConnectionDictionary.UpdateCrystalBar = v_u_3.Heartbeat:Connect(function(_)
				-- upvalues: (ref) v_u_123, (ref) v_u_118, (copy) p_u_90, (ref) v_u_100
				local v124 = v_u_123
				local v125 = v_u_118 / p_u_90.Config.Shatterpoint.Max
				v_u_123 = math.lerp(v124, v125, 0.2)
				local v126 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(v_u_123, 0),
					NumberSequenceKeypoint.new(v_u_123, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
				if v_u_100 and v_u_100.Bar then
					v_u_100.Bar.UIGradient.Transparency = v126
				end
			end)
			p_u_90.ConnectionDictionary.UpdateCooldown = v_u_3.Heartbeat:Connect(function(p127)
				-- upvalues: (ref) v_u_99, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (copy) v_u_119, (copy) p_u_90
				if v_u_99 then
					if v_u_118 > 0 then
						if v_u_117 then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						end
						return
					elseif v_u_117 then
						v_u_116 = v_u_116 + p127
						if v_u_116 >= p_u_90.Config.Shatterpoint.BrokenTime then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						else
							if not v_u_99.Cooldown.Visible then
								v_u_99.Cooldown.Visible = true
								v_u_99.Fill.CrystalHeart.UIGradient.Enabled = true
							end
							local v128 = v_u_99.Cooldown
							local v129 = p_u_90.Config.Shatterpoint.BrokenTime - v_u_116
							v128.Text = math.ceil(v129)
							local v130 = v_u_116 / p_u_90.Config.Shatterpoint.BrokenTime
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(v130, 0),
								NumberSequenceKeypoint.new(v130, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						end
					else
						return
					end
				else
					return
				end
			end)
			local v_u_131 = nil
			task.spawn(function()
				-- upvalues: (ref) v_u_23, (ref) v_u_131
				v_u_131 = v_u_23.PlayerGui.MainUI:WaitForChild("AbilityContainer"):WaitForChild("Axe")
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceUpdate = { "JaneDoeResonanceUpdate", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", function(p132, p133)
				-- upvalues: (ref) v_u_131, (copy) p_u_90
				if v_u_131 then
					local v_u_134 = p_u_90.Behavior.Abilities.Axe
					if v_u_134 then
						local function v_u_135()
							-- upvalues: (copy) v_u_134, (ref) v_u_131, (ref) p_u_90
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = 0
							if v_u_131 then
								v_u_131.Charges.Text = ""
								v_u_131.Charges.TextColor3 = Color3.new(1, 1, 1)
							end
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
								p_u_90._ResonanceExpireThread = nil
							end
						end
						if p132 <= 0 or p133 <= 0 then
							v_u_135()
						else
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = p133
							v_u_131.Charges.Text = ("Lv. %*"):format(p132)
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
							end
							p_u_90._ResonanceExpireThread = task.delay(p133, function()
								-- upvalues: (ref) p_u_90, (copy) v_u_135
								p_u_90._ResonanceExpireThread = nil
								v_u_135()
							end)
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							local v_u_136 = Color3.fromRGB(130, 220, 255)
							local v_u_137 = Color3.new(1, 1, 1)
							if v_u_131 then
								v_u_131.Charges.TextColor3 = v_u_136
							end
							local v_u_138 = os.clock()
							p_u_90._ResonanceFlashConnection = game:GetService("RunService").RenderStepped:Connect(function()
								-- upvalues: (copy) v_u_138, (ref) v_u_131, (copy) v_u_136, (copy) v_u_137, (ref) p_u_90
								local v139 = (os.clock() - v_u_138) / 1.5
								local v140 = math.clamp(v139, 0, 1)
								local v141 = v140 * v140 * (3 - v140 * 2)
								if v_u_131 then
									v_u_131.Charges.TextColor3 = v_u_136:Lerp(v_u_137, v141)
								end
								if v141 >= 1 then
									p_u_90._ResonanceFlashConnection:Disconnect()
									p_u_90._ResonanceFlashConnection = nil
								end
							end)
						end
					else
						return
					end
				else
					return
				end
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceCooldown = { "JaneDoeResonanceCooldown", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", function(p142)
				-- upvalues: (copy) p_u_90
				local v143 = p_u_90.Behavior.Abilities.Crystal
				if v143 then
					v143.CurrentRecharge = 0
					v143.ChargeDuration = p142
				end
			end)
			p_u_90.ConnectionDictionary.Footsteps = v_u_3.Heartbeat:Connect(function(p144)
				-- upvalues: (copy) p_u_90, (ref) v_u_9, (ref) v_u_17, (ref) v_u_4, (ref) v_u_68, (ref) v_u_6
				local v_u_145 = p_u_90.Config.Follower
				local v146 = game.Players.LocalPlayer.Character
				if v146 then
					v146:FindFirstChild("Humanoid")
				end
				if v146 and v146.Parent then
					local _ = v146.Parent.Name
				end
				for _, v147 in ipairs(workspace.Players.Killers:GetChildren()) do
					if not p_u_90.State.TrackedFootsteps[v147] then
						local v148 = v147.PrimaryPart
						local v149 = v147:FindFirstChild("Humanoid")
						if v148 and (v149 and v149.Health > 0) then
							local v150 = game.Players:GetPlayerFromCharacter(v147)
							if v150 then
								local _ = v_u_9.CurrentActors[v150]
							end
							p_u_90.State.TrackedFootsteps[v147] = {
								["LastFootstepPosition"] = v148.Position,
								["FootstepColor"] = Color3.new(1, 0, 0.0156863),
								["IsLeft"] = true
							}
						end
					end
				end
				for v151, v152 in pairs(p_u_90.State.TrackedFootsteps) do
					if v151 and (v151.Parent and (v151:FindFirstChild("Humanoid") and (v151.Humanoid.Health > 0 and v151.PrimaryPart))) then
						local v153 = v151.PrimaryPart
						if (v153.Position - v152.LastFootstepPosition).Magnitude >= v_u_145.FootstepDistance then
							local v154 = workspace:Raycast(v153.Position, Vector3.new(0, -5, 0), v_u_17)
							if v154 and v154.Instance then
								local v155 = v153.CFrame.RightVector * (v152.IsLeft and -0.6 or 0.6)
								local v_u_156 = v_u_145.FootstepTemplate:Clone()
								v_u_156.Name = "Footstep"
								v_u_156.Parent = workspace.Map.Ingame
								v_u_156.CFrame = CFrame.lookAt(v154.Position, v154.Position + v154.Normal, v153.CFrame.LookVector) * (v_u_145.FootprintOffset or CFrame.Angles(-1.5707963267948966, 0, 0)) + v155
								v_u_156.Color = v152.FootstepColor
								local v_u_157 = v_u_145.FootstepLifetime / v_u_145.FootstepFadeSpeed / 2
								local v158 = v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Color3.fromRGB(255, 200, 0),
									["Transparency"] = v_u_145.FootstepMaxTransparency * 0.4
								})
								v158.Completed:Connect(function()
									-- upvalues: (copy) v_u_156, (ref) v_u_4, (copy) v_u_157, (copy) v_u_145
									if v_u_156.Parent then
										v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
											["Color"] = Color3.fromRGB(90, 90, 95),
											["Transparency"] = v_u_145.FootstepMaxTransparency
										}):Play()
									end
								end)
								v158:Play()
								v_u_68("cl_DetailFootstep", "JaneDoe/Heartbeat", p_u_90, v_u_156, v152.FootstepColor)
								p_u_90.State.Footsteps[v_u_156] = os.clock()
								v_u_6:AddItem(v_u_156, v_u_145.FootstepDisappearLifetime)
							end
							v152.IsLeft = not v152.IsLeft
							v152.LastFootstepPosition = v151.PrimaryPart.Position
						end
					else
						v152[v151] = nil
					end
				end
				local v159 = false
				for v160, v161 in pairs(p_u_90.State.Footsteps) do
					if v160 and (v160.Parent and os.clock() - v161 <= v_u_145.FootstepLifetime) then
						if (p_u_90.Rig.PrimaryPart.Position - v160.Position).Magnitude < 5 then
							v159 = true
							break
						end
					else
						p_u_90.State.Footsteps[v160] = nil
					end
				end
				local v162 = p_u_90.Cache.FootstepSpeed.Value + (v159 and p144 and p144 or -p144 * v_u_145.FootstepDecay) * v_u_145.FootstepAccel
				local v163 = v_u_145.FootstepSpeed
				local v164 = math.clamp(v162, 1, v163)
				p_u_90.Cache.FootstepSpeed.Value = v164
				p_u_90.Cache.FootstepFOV.Value = v164
			end)
		end
	end
end
function v1.Destroyed(_, p165)
	-- upvalues: (copy) v_u_21, (copy) v_u_22, (copy) v_u_14
	p165.Maid:Destroy()
	local v166 = ("%* | Destroyed Maid!"):format(v_u_21 and "SERVER" or "CLIENT")
	if v_u_22 then
		warn((("[Jane Doe]: %*"):format(v166)))
	end
	for v167, v168 in p165.ConnectionDictionary do
		local v169 = ("%* | Disconnected connection: %*"):format(v_u_21 and "SERVER" or "CLIENT", v168)
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v169)))
		end
		v168:Disconnect()
		p165.ConnectionDictionary[v167] = nil
	end
	for v170, v171 in p165.NetworkConnections do
		local v172 = ("%* | Disconnected network connection: %*/%*"):format(v_u_21 and "SERVER" or "CLIENT", v171[2], v171[1])
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v172)))
		end
		v_u_14:RemoveConnection(v171[1], v171[2])
		p165.NetworkConnections[v170] = nil
	end
	if not v_u_21 then
	end
end
if v_u_21 then
	function v1.sv_OnCrystalImpact(_, p_u_173, p_u_174, p175, p_u_176)
		-- upvalues: (copy) v_u_11, (copy) v_u_13, (copy) v_u_14, (copy) v_u_10, (copy) v_u_15, (copy) v_u_78, (copy) v_u_89, (copy) v_u_73, (copy) v_u_6, (copy) v_u_68
		local v_u_177 = p_u_173.Config.Crystal
		local v_u_178 = { 0, 0 }
		local v_u_179 = 0
		local v_u_180 = false
		v_u_11:CreateHitbox(p_u_173.Player, {
			["Size"] = Vector3.new(1, 1, 1) * p175 * 2,
			["Damage"] = function(p181)
				-- upvalues: (copy) v_u_177
				local v182 = p181.Parent
				return tostring(v182) == "Survivors" and 0 or v_u_177.Damage
			end,
			["Shape"] = Enum.PartType.Ball,
			["Time"] = 0.01,
			["HitMultiple"] = true,
			["CFrame"] = CFrame.new(p_u_174),
			["FriendlyFire"] = true,
			["OnlyHitPlayers"] = true,
			["Connections"] = {
				["Hit"] = function(p183)
					-- upvalues: (copy) p_u_173, (copy) p_u_174, (copy) v_u_177, (ref) v_u_13, (ref) v_u_14, (ref) v_u_10, (ref) v_u_178, (ref) v_u_179, (ref) v_u_180, (copy) p_u_176, (ref) v_u_15, (ref) v_u_78, (ref) v_u_89, (ref) v_u_73, (ref) v_u_6
					local v184 = p183.Parent
					if tostring(v184) == "Killers" then
						local v185 = false
						local v186 = (p_u_173.Rig.PrimaryPart.Position - p_u_174).Magnitude
						local v187 = 1
						local v188 = v_u_177.StatusMaxDuration
						local v189 = v_u_13:PlayerHasStatus(p183, "Resonance")
						local v190 = p_u_173.Config.Crystal.DissonanceDuration
						if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end
						v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true
						if v189 then
							local v194 = v189.TimeRequired - v189.TimePast
							local v195 = v189.Level + 1
							local v196 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v195, 1, v196)
							local v197 = v194 + v_u_177.StatusAddDuration
							local v198 = v_u_177.StatusAddDuration
							local v199 = v_u_177.StatusMaxDuration
							v188 = math.clamp(v197, v198, v199)
						end
						if p_u_176 and v186 >= 110 then
							local v200 = v187 + 1
							local v201 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v200, 1, v201)
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeFootball")
						end
						if v185 then
							v_u_89(p_u_173, "Survivalist", {}, "Crystal failed to apply Resonance")
						else
							v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})
							v_u_78(p_u_173, "CrystalNotif", {
								["Parent"] = p183.PrimaryPart
							})
							v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", v187, v188)
							if p_u_176 then
								if v186 >= 110 then
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 5,
										["EXP"] = 10
									}, "Applied Resonance from far away as Jane Doe")
								else
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 3
									}, "Applied Resonance to Killer as Jane Doe")
								end
							else
								v_u_89(p_u_173, "Survivalist", {}, "Applied Resonance indirectly as Jane Doe")
							end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
					else
						v_u_178 = { v_u_178[1], v_u_178[2] + 1 }
						if v_u_178[2] == 1 then
							local v202 = v_u_179
							local v203 = string.format
							local v204 = v_u_177.HitSurvivorRecharge / v_u_178[2]
							v_u_179 = v202 + tonumber(v203("%.1f", v204))
						end
						if v_u_178[2] == 3 then
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeAbsolvement")
						end
						v_u_73(p183, v_u_177.SurvivorBuffs)
						v_u_10:Heal(p183.Humanoid, v_u_177.SurvivorHeal, p_u_173.Player)
						v_u_89(p_u_173, nil, {
							["Money"] = 1,
							["EXP"] = 2
						}, "Purified Survivor with Crystal")
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
						for _, v205 in ipairs(workspace.Players.Survivors:GetChildren()) do
							if v205 ~= p183 then
								v_u_10:RevealPlayerAuraTo(v205, p183, v_u_177.SurvivorHighlightTime)
							end
						end
					end
					local v206 = Instance.new("Part")
					v206.Anchored = true
					v206.CanCollide = false
					v206.CanQuery = false
					v206.CanTouch = false
					v206.Transparency = 1
					v206.Size = Vector3.new(1, 1, 1)
					v206.CFrame = CFrame.new(p_u_174)
					v206.Name = "ExplosionVFX"
					v206.Parent = workspace.Map.Ingame
					local v207 = p_u_173.Config.Crystal.CrystalExplosionVFX:Clone()
					v207.Parent = v206
					v_u_10:EmitParticles(v207)
					v_u_6:AddItem(v206, 1)
				end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))
	end
	function v1.sv_SwitchCrystalAppearance(_, p211, p212)
		local v213 = p211.Rig.Crystal.Crystal
		local v214
		if p212 == "Survivor" then
			v214 = Color3.fromRGB(4, 175, 236)
		else
			v214 = Color3.fromRGB(255, 0, 0)
		end
		v213.Color = v214
	end
	function v1.sv_SwitchCrystalMode(_, p215, p216)
		-- upvalues: (copy) v_u_68
		if p216 ~= p215.State.CrystalMode then
			p215.State.CrystalMode = p216
			v_u_68("sv_SwitchCrystalAppearance", "", p215, p216)
		end
	end
	function v1.sv_OnCrystalEquipped(_, p217)
		-- upvalues: (copy) v_u_78
		for _, v218 in p217.Rig.Crystal:GetChildren() do
			if v218:IsA("BasePart") and v218.Name ~= "Root" then
				v218.Transparency = 0
			end
		end
		p217.State.WindupSound = v_u_78(p217, "CrystalWindup")
		p217.Config.Crystal.CrystalChargeVFX:Clone().Parent = p217.Rig.Crystal.PrimaryPart
	end
	function v1.sv_OnCrystalUnequipped(_, p219)
		for _, v220 in p219.Rig.Crystal:GetChildren() do
			if v220:IsA("BasePart") and v220.Name ~= "Root" then
				v220.Transparency = 1
			end
		end
		p219.Rig.Crystal.PrimaryPart:ClearAllChildren()
		if p219.State.WindupSound and p219.State.WindupSound.Parent then
			p219.State.WindupSound:Stop()
			p219.State.WindupSound:Destroy()
			p219.State.WindupSound = nil
		end
	end
	function v1.sv_OnCrystalFire(_, p_u_221, p222)
		-- upvalues: (copy) v_u_68, (copy) v_u_19, (copy) v_u_78, (copy) v_u_14, (copy) v_u_10, (copy) v_u_8, (copy) v_u_5, (copy) v_u_16
		if typeof(p222) == "number" then
			v_u_68("sv_OnCrystalUnequipped", "why is this even here", p_u_221)
			p_u_221:PCallLocal("OnCrystalFire")
			local v223 = p_u_221.Config.Crystal
			local v224 = p_u_221.State.CrystalMode
			p_u_221.State.IsCrystalEquipped = false
			p_u_221.AbilitiesDisabled = true
			v_u_19(v223.Endlag, function()
				-- upvalues: (copy) p_u_221
				p_u_221.AbilitiesDisabled = false
				p_u_221.DisabledAbilities.Axe = nil
			end)
			v_u_78(p_u_221, "CrystalFire")
			p_u_221:SetCooldownOf("Crystal", 16)
			local _ = (p_u_221.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
			local v225
			if p_u_221.Player:GetAttribute("Device") == "Mobile" then
				local v226 = v_u_14:FireClientConnection(p_u_221.Player, "GetCameraCF", "REMOTE_FUNCTION")
				v225 = p_u_221.Rig.PrimaryPart.CFrame.Position + v226.LookVector + v226.UpVector / 3
			else
				v225 = v_u_10:GetPlayerMousePosition(p_u_221.Player)
			end
			local v227 = CFrame.lookAt(p_u_221.Rig.PrimaryPart.Position, v225) * CFrame.new(0, 0, -500)
			local v228 = p_u_221.Rig.PrimaryPart
			local v229 = v223.MinSpeed
			local v230 = v223.MaxSpeed
			local v231 = math.lerp(v229, v230, p222)
			local v232 = v223.MinSplash
			local v233 = v223.MaxSplash
			local v_u_234 = math.lerp(v232, v233, p222)
			local v235 = v223[("CrystalTemplate%*"):format(v224)]:Clone()
			v235.Name = "CrystalProjectile"
			for _, v236 in v235:GetDescendants() do
				if v236:IsA("BasePart") then
					v236.Anchored = true
					v236.CanCollide = false
					v236.CanQuery = false
					v236.CanTouch = false
					if not v236:GetAttribute("IgnoreTransparency") then
						v236.Transparency = 0
					end
				end
			end
			local v237 = v228.CFrame
			local v238 = (p_u_221.Rig.Humanoid.HipHeight + v228.Size.Y / 2) / 2
			local v_u_239 = v237 + Vector3.new(0, v238, 0)
			local v240 = (v227.Position - v_u_239.Position).Unit * v231
			v_u_8:Play(p_u_221.Config.Sounds.CrystalAmbience, {
				["Parent"] = v235.PrimaryPart,
				["Looped"] = true
			})
			local v241 = {
				["Size"] = Vector3.new(4, 4, 4),
				["Damage"] = 0,
				["Time"] = v223.ProjectileLifetime,
				["HitMultiple"] = false,
				["Knockback"] = 0,
				["OnlyHitPlayers"] = true,
				["Connections"] = {}
			}
			local v242 = math.random(-36, 36)
			local v243 = math.random(-36, 36)
			local v244 = math.random
			local v245 = vector.create(v242, v243, v244(-36, 36))
			local v246 = RaycastParams.new()
			v246.RespectCanCollide = true
			v246.CollisionGroup = "Killers"
			v246.FilterType = Enum.RaycastFilterType.Exclude
			v246.FilterDescendantsInstances = { workspace.Players }
			local v253 = {
				["Owner"] = p_u_221.Player,
				["HitboxConfig"] = v241,
				["Lifetime"] = v223.ProjectileLifetime,
				["InitialCFrame"] = v_u_239,
				["InitialVelocity"] = v240,
				["Gravity"] = -v223.ProjectileArc,
				["Model"] = v235,
				["CastParams"] = v246,
				["Callbacks"] = {
					["HitOther"] = function(p247)
						-- upvalues: (copy) v_u_239, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234
						local v248 = p247.PreviousCFrame.Position or v_u_239.Position
						v_u_78(p_u_221, "CrystalImpact", {
							["Position"] = v248
						})
						v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v248, v_u_234, false)
						p247:Destroy()
					end,
					["HitHuman"] = function(p249, p250)
						-- upvalues: (copy) v_u_239, (ref) v_u_10, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234, (ref) v_u_5
						local v251 = p249.PreviousCFrame.Position or v_u_239.Position
						if v_u_10:GetEntityType(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalHitKiller", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalNotif", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, p250.PrimaryPart.Position, v_u_234, true)
							p249:Destroy()
						elseif not v_u_5:GetPlayerFromCharacter(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Position"] = v251
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v251, v_u_234, false)
							p249:Destroy()
						end
					end,
					["Validate"] = function(_, p252)
						if p252 then
							p252 = p252.Instance
						end
						return (not p252 or p252.Transparency <= 0.9) and true or false
					end
				}
			}
			local v254 = {}
			local v255 = {
				["Rotation"] = {
					["rotation"] = v245
				}
			}
			v254.OnHeartbeat = v255
			v253.ClientCallbackData = v254
			v_u_16.new(v253):Launch()
		end
	end
	function v1.sv_ToggleCrystalEnabled(_, p256, p257, p258)
		-- upvalues: (copy) v_u_68
		p256.State.CrystalStoppers[p257] = not p258 and true or nil
		local v259 = 0
		for _, v260 in pairs(p256.State.CrystalStoppers) do
			v259 = v259 + (v260 and 1 or 0)
		end
		local v261 = v259 > 0
		if p256.State.KillerCrystalDisabled ~= v261 then
			v_u_68("sv_SwitchCrystalMode", "JaneDoe/sv_ToggleCrystalEnabled", p256, "Survivor")
			p256.State.KillerCrystalDisabled = v261
		end
	end
	function v1.sv_ToggleAxeVisible(_, p262, p263)
		p262.Rig.Axe.Transparency = p263 and 0 or 1
		p262.Rig.BackAxe.Transparency = p263 and 1 or 0
	end
	function v1.sv_RepairCrystalShield(_, p264, _)
		-- upvalues: (copy) v_u_78
		v_u_78(p264, "ShatterRepair")
		p264:PCallLocal("OnCrystalHPRecharged")
		p264.State.Shattered = false
		p264.Rig:SetAttribute("ShatterpointHP", 5)
	end
	function v1.sv_RestoreCrystalHP(_, p265, p266)
		-- upvalues: (copy) v_u_78
		if p265.State.Shattered then
			return
		elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then
			return
		elseif p266 > 0 then
			local v267 = p265.Config.Shatterpoint
			local v268 = p265.Rig:GetAttribute("ShatterpointHP")
			local v269 = v268 + p266
			local v270 = v267.Max
			local v271 = math.clamp(v269, 0, v270)
			if v268 < v271 then
				v_u_78(p265, "ShatterCharge")
			end
			p265.Rig:SetAttribute("ShatterpointHP", v271)
		end
	end
	function v1.sv_DamageCrystalHP(_, p_u_272, p273)
		-- upvalues: (copy) v_u_78, (copy) v_u_19, (copy) v_u_68
		if p_u_272.State.Shattered then
			if (p_u_272.Rig:GetAttribute("ShatterpointHP") or 0) > 0 then
				p_u_272.Rig:SetAttribute("ShatterpointHP", 0)
			end
		else
			local v274 = p_u_272.Config.Shatterpoint
			local v275 = p_u_272.Rig:GetAttribute("ShatterpointHP") - p273
			local v276 = v274.Max
			local v277 = math.clamp(v275, 0, v276)
			v_u_78(p_u_272, "ShatterDamaged" .. (p273 > 6 and "Big" or "Small"))
			if v277 <= 0 then
				v_u_78(p_u_272, "ShatterBroken")
				p_u_272:SetCooldownOf("Shatterpoint", v274.BrokenTime)
				p_u_272:PCallLocal("OnCrystalHPBroken")
				p_u_272.State.Shattered = true
				if p_u_272.ShatterpointThread then
					task.cancel(p_u_272.ShatterpointThread)
				end
				p_u_272.ShatterpointThread = v_u_19(v274.BrokenTime, function()
					-- upvalues: (ref) v_u_68, (copy) p_u_272
					v_u_68("sv_RepairCrystalShield", "lol", p_u_272)
				end)
			end
			p_u_272.Rig:SetAttribute("ShatterpointHP", v277)
		end
	end
elseif v_u_20 then
	function v1.lcl_OnCrystalHPBroken(_, p278)
		p278.State.Shattered = false
	end
	function v1.lcl_OnCrystalHPRecharged(_, p279)
		p279.State.Shattered = true
	end
	function v1.lcl_createCrystalIndicator(_, p280)
		if p280.Instances.CrystalIndicator then
			for _, v281 in p280.Instances.CrystalIndicator do
				v281:Destroy()
			end
			p280.Instances.CrystalIndicator = nil
		end
		local v282 = Instance.new("Attachment")
		local v283 = Instance.new("Attachment")
		local v284 = p280.Config.Crystal.ChargeVFX.Beam:Clone()
		local v285 = p280.Config.Crystal.ChargeVFX.EndPoint:Clone()
		v282.Position = Vector3.new(0, 0, 0)
		v283.Position = Vector3.new(0, 0, 0)
		v284.Attachment0 = v282
		v284.Attachment1 = v283
		v285.CFrame = p280.Rig.Crystal.PrimaryPart.CFrame
		v285.Transparency = 0.85
		v285.Size = Vector3.new(0, 0, 0)
		v282.Parent = p280.Rig.PrimaryPart
		v283.Parent = workspace.Terrain
		v284.Parent = workspace.Map.Ingame
		v285.Parent = workspace.Map.Ingame
		p280.Instances.CrystalIndicator = {}
		p280.Instances.CrystalIndicator.AttachmentStart = v282
		p280.Instances.CrystalIndicator.AttachmentEnd = v283
		p280.Instances.CrystalIndicator.Beam = v284
		p280.Instances.CrystalIndicator.Target = v285
		return p280.Instances.CrystalIndicator
	end
	function v1.destroyCrystalIndicator(_, p286)
		if p286.Instances.CrystalIndicator then
			for _, v287 in p286.Instances.CrystalIndicator do
				v287:Destroy()
			end
			p286.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalEquipped(_, _) end
	function v1.lcl_OnCrystalUnequipped(_, p288)
		local v289 = p288.ConnectionDictionary.CrystalIndicator
		if v289 then
			v289:Disconnect()
			p288.ConnectionDictionary.CrystalIndicator = nil
		end
		local v290 = p288.Instances.CrystalIndicator
		if v290 then
			for _, v291 in v290 do
				v291:Destroy()
			end
			p288.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalFire(_, p292)
		-- upvalues: (copy) v_u_10, (copy) v_u_68
		local _ = p292.Config.Crystal
		p292.State.IsCrystalEquipped = false
		v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", false)
		v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p292)
		p292.Animations.CrystalThrowCharge:Stop()
		p292.Animations.CrystalThrow:Play()
	end
	function v1.lcl_ToggleCrystalEnabled(_, _, p293)
		-- upvalues: (copy) v_u_10
		v_u_10:ToggleLockForAbilityIcon("Crystal", "CrystalDisablerGlobal", not p293)
	end
	function v1.lcl_OnAxeHit(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeMiss(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeChargeStart(_, _) end
end
local v294 = {}
local v348 = {
	["Name"] = "Crystal Pitch",
	["Icon"] = "rbxassetid://105915329809523",
	["LayoutOrder"] = 1,
	["KeybindType"] = "AltAbility1",
	["DeviceToFlavorText"] = {
		["Mobile"] = "[Hold]",
		["PC"] = "[Use Twice]",
		["Console"] = "[Use Twice]"
	},
	["DeviceToButtonType"] = {
		["Mobile"] = "Sensitive",
		["PC"] = "Toggle",
		["Console"] = "Toggle"
	},
	["Cooldown"] = 16,
	["Callback"] = function(p_u_295, p296)
		-- upvalues: (copy) v_u_21, (copy) v_u_68, (copy) v_u_20, (copy) v_u_10, (copy) v_u_18, (copy) v_u_7, (copy) v_u_4, (copy) v_u_14, (copy) v_u_62, (copy) v_u_3, (copy) v_u_6
		local v297
		if v_u_21 then
			v297 = not p_u_295.State.IsCrystalEquipped
		else
			v297 = p296
		end
		local v_u_298 = p_u_295.Config.Crystal
		if v_u_21 then
			if p_u_295.State.IsCrystalEquipped then
				return "Cancelled"
			end
			p_u_295.State.IsCrystalEquipped = v297
			p_u_295:SetCooldownOf("Crystal", 0)
			p_u_295.State.LastCrystalEquipped = os.clock()
			p_u_295.DisabledAbilities.Axe = true
			v_u_68(("sv_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/sv_CrystalCallback", p_u_295)
			return v297
		end
		if v_u_20 then
			if p296 == "Cancelled" or not v297 then
				return
			end
			p_u_295.State.IsCrystalEquipped = v297
			v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", v297)
			v_u_68(("lcl_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/CrystalEquip", p_u_295)
			if v297 then
				v_u_18(function()
					-- upvalues: (copy) v_u_298, (ref) v_u_10, (copy) p_u_295, (ref) v_u_68, (ref) v_u_7, (ref) v_u_4, (ref) v_u_14, (ref) v_u_62, (ref) v_u_3, (ref) v_u_6
					local v_u_299 = workspace.CurrentCamera
					local v300 = v_u_298.MinChargeTime
					local v301 = v_u_298.MaxChargeTime
					local v_u_302 = 0
					local v303 = 0
					local v304 = v300 / v301
					local v305 = false
					local v306 = os.clock()
					local v_u_307 = v_u_10:CreateSpeedMultiplier(p_u_295.Rig, 1, "JDCrystalCharging")
					local v_u_308 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalChargeFOV")
					local v309 = v_u_68("lcl_createCrystalIndicator", "CrystalPitch", p_u_295)
					local v310 = v_u_7.new()
					v310.FadeInTime = 2
					v310.Frequency = 0.15
					v310.Amplitude = 0.2
					v310.Sustain = true
					v310.PositionInfluence = Vector3.new(0.05, 0.05, 0.05)
					v310.RotationInfluence = Vector3.new(0.1, 0.1, 0.1)
					p_u_295.Maid:GiveTask(v310)
					v310:Start()
					p_u_295.Animations.CrystalThrowCharge:Play()
					local v311 = v_u_298.ChargeUI:Clone()
					local v312 = v311.Bar
					local v313 = v312.Percent
					v311.Parent = p_u_295.Player.PlayerGui.TemporaryUI
					local v_u_314 = v_u_299.CFrame
					v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value, function(p315, p316, _)
						-- upvalues: (ref) v_u_314, (copy) v_u_299, (ref) v_u_302
						v_u_314 = v_u_299.CFrame
						local v317 = v_u_302
						local v318 = math.min(v317, 0.75)
						local v319 = v_u_299
						v319.CFrame = v319.CFrame * (CFrame.new(p315) * CFrame.Angles(p316.X * v318, p316.Y * v318, p316.Z * v318))
					end)
					local v320 = v_u_302
					local v321 = v_u_314
					while p_u_295 and (p_u_295.State and p_u_295.State.IsCrystalEquipped) do
						if os.clock() - v306 > v_u_298.ChannelTime then
							v_u_302 = v320 + v303
							if not v305 then
								v_u_4:Create(v_u_307, TweenInfo.new(0.3), {
									["Value"] = v_u_298.ChargeSpeedMult
								}):Play()
								v305 = true
							end
							local v322 = v_u_302 / v301
							local v323 = math.clamp(v322, 0, 1)
							local v324 = v323 * 100
							v313.Text = ("%*%%"):format((math.floor(v324)))
							v312.ImageColor3 = Color3.new(1, 0, 0):Lerp(Color3.new(0, 1, 0), v323)
							v_u_308.Value = 1 - v323 * 0.04
							local v325 = p_u_295.HeldAbilities
							if v325 then
								v325 = p_u_295.HeldAbilities.Crystal
							end
							if v323 >= 1 and not p_u_295.State.CrystalFullChargeTime then
								p_u_295.State.CrystalFullChargeTime = os.clock()
							end
							local v326 = p_u_295.State.CrystalFullChargeTime and os.clock() - p_u_295.State.CrystalFullChargeTime or 0
							local v327 = v300 < v_u_302 and not v325
							if not v327 then
								if v323 >= 1 then
									v327 = p_u_295.Config.Crystal.MaximumHoldTime <= v326
								else
									v327 = false
								end
							end
							local v328 = v_u_302 / v301
							local v329 = v300 / v301
							v304 = math.clamp(v328, v329, 1)
							if v327 then
								v311:Destroy()
								v_u_10:CreateSpeedMultiplier(p_u_295.Rig, v_u_298.ChargeSpeedMult, "JDCrystalCharging", 1.5, true)
								v_u_14:FireServerConnection(("%*CrystalInput"):format(p_u_295.Player.Name), "REMOTE_EVENT", v304)
								p_u_295.State.CrystalFullChargeTime = nil
								break
							end
							v320 = v_u_302
						end
						local _ = (p_u_295.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
						local v330
						if p_u_295.Player:GetAttribute("Device") == "Mobile" then
							v330 = p_u_295.Rig.PrimaryPart.CFrame.Position + v_u_299.CFrame.LookVector + v_u_299.CFrame.UpVector / 3
						else
							v330 = v_u_10:GetPlayerMousePosition(p_u_295.Player)
						end
						local v331 = CFrame.lookAt(p_u_295.Rig.PrimaryPart.Position, v330) * CFrame.new(0, 0, -500)
						local v332 = p_u_295.Rig.PrimaryPart
						local v333 = v_u_298.MinSpeed
						local v334 = v_u_298.MaxSpeed
						local v335 = math.lerp(v333, v334, v304)
						local v336 = v332.CFrame
						local v337 = (p_u_295.Rig.Humanoid.HipHeight + v332.Size.Y / 2) / 2
						local v338 = v336 + Vector3.new(0, v337, 0)
						local v339 = (v331.Position - v338.Position).Unit * v335
						local v340 = v_u_298.ProjectileArc
						local v341 = RaycastParams.new()
						v341.RespectCanCollide = true
						v341.CollisionGroup = "Killers"
						v341.FilterType = Enum.RaycastFilterType.Exclude
						v341.FilterDescendantsInstances = workspace.Players:GetDescendants()
						local _, v342, v343, v344, v345 = v_u_62(Vector3.new(0, 1, 0) * -v340, v339, v338.Position, v341)
						if v309 and (v309.AttachmentStart and (v309.AttachmentEnd and v309.Beam)) then
							v309.Beam.CurveSize0 = v342
							v309.Beam.CurveSize1 = v343
							v309.AttachmentStart.CFrame = v309.AttachmentStart.Parent.CFrame:inverse() * v344
							v309.AttachmentEnd.CFrame = v309.AttachmentEnd.Parent.CFrame:inverse() * v345
							v309.Target:PivotTo(v345)
						end
						v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321
					end
					task.delay(0.5, function()
						-- upvalues: (copy) v_u_307, (ref) v_u_4, (ref) v_u_6
						if v_u_307 then
							v_u_4:Create(v_u_307, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
								["Value"] = 1
							}):Play()
							v_u_6:AddItem(v_u_307, 0.5)
						end
					end)
					v_u_68("lcl_destroyCrystalIndicator", "CrystalPitch", p_u_295)
					for _, v346 in p_u_295.Rig.PrimaryPart:GetChildren() do
						if v346:IsA("Sound") and v346.Name == "CrystalWindup" then
							v346:Stop()
							v346:Destroy()
						end
					end
					if typeof(v311) == "Instance" and v311.Parent then
						v311:Destroy()
					end
					if v310 then
						v310:Destroy()
						v_u_299.CFrame = v321
					end
					v_u_4:Create(v_u_308, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Value"] = 1
					}):Play()
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_308
						if v_u_308 and v_u_308.Parent then
							v_u_308:Destroy()
						end
					end)
					if v304 > 0.75 then
						task.delay(0.75, function()
							-- upvalues: (ref) v_u_10, (ref) p_u_295, (ref) v_u_4
							local v_u_347 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalThrowBump")
							v_u_4:Create(v_u_347, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Value"] = 1.03
							}):Play()
							task.delay(0.08, function()
								-- upvalues: (ref) v_u_4, (copy) v_u_347
								v_u_4:Create(v_u_347, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Value"] = 1
								}):Play()
								task.delay(0.22, function()
									-- upvalues: (ref) v_u_347
									if v_u_347 and v_u_347.Parent then
										v_u_347:Destroy()
									end
								end)
							end)
						end)
					end
					v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p_u_295)
				end)
			end
		end
	end
}
v294.Crystal = v348
v294.Axe = {
	["Name"] = "Hatchet",
	["Icon"] = "rbxassetid://132860556350463",
	["LayoutOrder"] = 2,
	["KeybindType"] = "AltAbility2",
	["Cooldown"] = 35,
	["CurrentRecharge"] = 0,
	["ChargeDuration"] = 0,
	["RechargeInverted"] = true,
	["Callback"] = function(p_u_349, _)
		-- upvalues: (copy) v_u_21, (copy) v_u_78, (copy) v_u_68, (copy) v_u_13, (copy) v_u_10, (copy) v_u_19, (copy) v_u_4, (copy) v_u_6, (copy) v_u_11, (copy) v_u_83, (copy) v_u_15, (copy) v_u_14, (copy) v_u_89, (copy) v_u_73, (copy) v_u_20
		local v_u_350 = p_u_349.Config.Axe
		if v_u_21 then
			p_u_349.AbilitiesDisabled = true
			v_u_78(p_u_349, "Draw")
			task.delay(0.4, function()
				-- upvalues: (ref) v_u_78, (copy) p_u_349
				v_u_78(p_u_349, "Swing")
			end)
			v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, true)
			v_u_13:ApplyStatus(p_u_349.Rig, "Resistance", {
				["Duration"] = v_u_350.Windup,
				["Level"] = 1
			})
			v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.WindupSpeed, "jdaw", v_u_350.Windup)
			v_u_19(v_u_350.Windup, function()
				-- upvalues: (copy) p_u_349, (ref) v_u_10, (copy) v_u_350, (ref) v_u_4, (ref) v_u_6, (ref) v_u_11, (ref) v_u_13, (ref) v_u_78, (ref) v_u_83, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_19
				p_u_349:PCallLocal("OnAxeChargeStart")
				local v_u_351 = false
				local v_u_352 = v_u_10:ApplyVelocity(p_u_349.Rig.PrimaryPart, v_u_350.DashSpeed)
				v_u_4:Create(v_u_352, TweenInfo.new(v_u_350.DashLength), {
					["LineVelocity"] = v_u_352.LineVelocity / 3
				}):Play()
				v_u_6:AddItem(v_u_352, v_u_350.DashLength)
				local v353 = v_u_11
				local v354 = p_u_349.Player
				local v362 = {
					["Size"] = Vector3.new(5, 7, 5),
					["CFrameOffset"] = CFrame.new(0, 0, -2.5),
					["Damage"] = function(p355)
						-- upvalues: (ref) v_u_350
						if p355.Name == "JohnDoe" then
							return v_u_350.DamageWife
						else
							return v_u_350.Damage
						end
					end,
					["Time"] = v_u_350.DashLength,
					["Knockback"] = 0,
					["HitMultiple"] = false,
					["Connections"] = {
						["Hit"] = function(p356)
							-- upvalues: (ref) v_u_13, (ref) v_u_78, (ref) p_u_349, (copy) v_u_352, (ref) v_u_351, (ref) v_u_83, (ref) v_u_350, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_10, (ref) v_u_19
							local v357 = v_u_13:PlayerHasStatus(p356, "Resonance")
							v_u_78(p_u_349, v357 and "ResonanceHit" or "DefaultHit")
							p_u_349:PCallLocal("OnAxeHit")
							v_u_352:Destroy()
							v_u_351 = true
							local v358 = 0
							if v357 and not p356:GetAttribute("StunnedDisabled") then
								v358 = v357.Level
								local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358
								if v358 == 3 then
									v_u_15:IncrementAchievementProgress(p_u_349.Player, "JaneDoeSuper3")
								end
								local v360 = { "ResonanceStun1", "ResonanceStun2", "ResonanceStun3" }
								if v360[v358] then
									v_u_78(p_u_349, v360[v358], {
										["Parent"] = p356.PrimaryPart
									})
								end
								v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})
								v_u_13:RemoveStatus(p356, "Resonance")
								v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", 0, 0)
								v_u_89(p_u_349, "Offensive", {
									["Money"] = 5
								}, "Hit Killer with Resonance as Jane Doe")
							else
								v_u_73(p356, v_u_350.NoResonanceStatuses)
								v_u_89(p_u_349, "Support", {
									["KillerChance"] = 0.25
								}, "Hit Killer with Hatchet as Jane Doe")
							end
							local v361 = v_u_350.HitRechargeLevels[v358 + 1]
							v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))
							v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagHit, true)
							v_u_19(v_u_350.EndlagHit, function()
								-- upvalues: (ref) p_u_349
								p_u_349.AbilitiesDisabled = false
							end)
						end,
						["Ended"] = function()
							-- upvalues: (ref) v_u_19, (ref) v_u_68, (ref) p_u_349, (ref) v_u_351, (ref) v_u_10, (ref) v_u_350
							v_u_19(0.3, function()
								-- upvalues: (ref) v_u_68, (ref) p_u_349
								v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, false)
							end)
							if not v_u_351 then
								p_u_349:PCallLocal("OnAxeMiss")
								v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagMiss, true)
								v_u_19(v_u_350.EndlagMiss, function()
									-- upvalues: (ref) p_u_349
									p_u_349.AbilitiesDisabled = false
								end)
							end
						end
					}
				}
				v353:CreateHitbox(v354, v362)
			end)
		elseif v_u_20 then
			p_u_349.Animations.Axe:Play()
			v_u_10:ToggleSprinting("JaneAxe", false)
		end
	end
}
v1.Abilities = v294
return v1]========])
assert(game.ServerStorage.Assets.Survivors.JaneDoe.Config.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v1 = {
	["DisplayName"] = "Jane Doe",
	["Quote"] = "\"Do you still hold on to that fleeting light?\"",
	["Credits"] = "AlexisFunny, sayso_1230, SoyS3BASTIAN, OutIaw_Nova and AerelisVA",
	["RenderImage"] = "rbxassetid://71544296474381",
	["Price"] = 1500,
	["Class"] = "Sentinel",
	["Locked"] = true,
	["DisplayPrice"] = true,
	["LockedText"] = "Unlock after completing Jane Doe\'s Quests in the Basement. (Found on the side of the Cabin)",
	["Health"] = 60,
	["Speed"] = 12,
	["SilencedTag"] = "JaneDoeSilenced",
	["UI"] = {
		["BaseHealth"] = script.UI.Health,
		["CrystalHeart"] = script.UI.CrystalHeart,
		["CrystallizedBar"] = script.UI.Crystallized
	},
	["Shatterpoint"] = {
		["Max"] = 30,
		["Start"] = 20,
		["DamageMult"] = 0.6,
		["BrokenTime"] = 40
	},
	["Crystal"] = {
		["Damage"] = 0,
		["EquipCooldown"] = 2,
		["AbilityDebounce"] = 0.05,
		["ChannelTime"] = 0.2,
		["DissonanceDuration"] = 10,
		["MaximumHoldTime"] = 2,
		["CrystalChargeVFX"] = script.VFX.Charge,
		["CrystalExplosionVFX"] = script.VFX.Explosion,
		["SpeedMult"] = 0.9,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.5,
		["ProjectileLifetime"] = 6.5,
		["SurvivorHighlightTime"] = 3,
		["KillerHighlightTime"] = 3,
		["SelfHighlightTime"] = 3,
		["SurvivorBuffs"] = {
			["Purified"] = {
				["Level"] = 1,
				["Duration"] = 3
			}
		},
		["SurvivorHeal"] = 0,
		["StatusMaxDuration"] = 30,
		["StatusAddDuration"] = 30,
		["StatusMaxLevel"] = 3,
		["HitKillerRecharge"] = 3,
		["HitSurvivorRecharge"] = 2,
		["AxeDebounce"] = 8,
		["Endlag"] = 0.15,
		["CrystalTemplateSurvivor"] = script.CrystalTemplateSurvivor,
		["CrystalTemplateKiller"] = script.CrystalTemplateKiller,
		["ChargeUI"] = script.ChargeDisplay,
		["ChargeVFX"] = script.AimIndicator,
		["MinSpeed"] = 35,
		["MaxSpeed"] = 250,
		["MinSplash"] = 6,
		["MaxSplash"] = 10,
		["MinChargeTime"] = 0.25,
		["MaxChargeTime"] = 2,
		["ChargeSpeedMult"] = 0.75,
		["ProjectileArc"] = 40
	},
	["Axe"] = {
		["Damage"] = 25,
		["DamageWife"] = 10,
		["Windup"] = 0.75,
		["WindupSpeed"] = 0.25,
		["DashSpeed"] = 90,
		["DashLength"] = 0.25,
		["EndlagMiss"] = 1.2,
		["EndlagHit"] = 0.6,
		["EndlagSlowness"] = 0.75,
		["HitRechargeLevels"] = {
			5,
			10,
			20,
			30
		},
		["NoResonanceStatuses"] = {
			["Helpless"] = {
				["Duration"] = 2
			},
			["Slowness"] = {
				["Duration"] = 2,
				["Level"] = 2
			}
		},
		["ResonanceStatuses"] = {
			["Stunned"] = {
				["Duration"] = 1.5
			}
		},
		["StunStackPenalty"] = 0.125
	},
	["Expressions"] = {
		["Happy"] = "rbxassetid://125960986904591",
		["Default"] = "rbxassetid://98066770740677",
		["Hurt"] = "rbxassetid://116237039880946",
		["Injured"] = "rbxassetid://130362664593971",
		["Dead"] = "rbxassetid://101586579828855",
		["Drinking"] = "rbxassetid://130133276094543",
		["Focus"] = "rbxassetid://73118711618481",
		["Sad"] = "rbxassetid://117148619091006"
	},
	["Follower"] = {
		["InitialDistance"] = 10,
		["MaintainDistance"] = 60,
		["FootstepDistance"] = 3.5,
		["FootstepTemplate"] = script.Footstep,
		["FootstepSpeed"] = 1.05,
		["FootstepAccel"] = 0.1,
		["FootstepDecay"] = 0.5,
		["FootstepFadeSpeed"] = 1.65,
		["FootstepMaxTransparency"] = 0.65,
		["FootstepLifetime"] = 15,
		["FootstepDisappearLifetime"] = 25,
		["FootstepColor"] = {
			["Survivalist"] = Color3.new(1, 0.968627, 0),
			["Sentinel"] = Color3.new(0.72549, 0, 0),
			["Support"] = Color3.new(0.313725, 1, 0.239216)
		}
	},
	["Animations"] = {
		["Axe"] = "rbxassetid://132256099401529",
		["CrystalThrowCharge"] = "rbxassetid://135345787924593",
		["CrystalThrow"] = "rbxassetid://91081703577244"
	},
	["Sounds"] = {
		["Draw"] = "rbxassetid://76379715457515",
		["Swing"] = "rbxassetid://94765556012798",
		["ResonanceStun1"] = "rbxassetid://76527717477593",
		["ResonanceStun2"] = "rbxassetid://128075551540549",
		["ResonanceStun3"] = "rbxassetid://138198711606556",
		["DefaultHit"] = "rbxassetid://126964476237069",
		["CrystalWindup"] = {
			["SoundId"] = "rbxassetid://125731634464518",
			["Volume"] = 0.65
		},
		["CrystalAmbience"] = "rbxassetid://107491091905317",
		["CrystalFire"] = "rbxassetid://112743771083364",
		["CrystalHitKiller"] = "rbxassetid://71755198326416",
		["CrystalImpact"] = "rbxassetid://73534888421649",
		["CrystalNotif"] = {
			["SoundId"] = "rbxassetid://85295518950172",
			["RollOffMaxDistance"] = 500,
			["RollOffMode"] = Enum.RollOffMode.Linear,
			["Volume"] = 0.35
		},
		["ShatterDamagedSmall"] = {
			"rbxassetid://125363726771347",
			"rbxassetid://117185916499584",
			"rbxassetid://112842587714571",
			"rbxassetid://107110968189406"
		},
		["ShatterDamagedBig"] = {
			"rbxassetid://125164254852943",
			"rbxassetid://119983604247211",
			"rbxassetid://132013114416132",
			"rbxassetid://121822577999863"
		},
		["ShatterBroken"] = "rbxassetid://123194398104143",
		["ShatterRepair"] = "rbxassetid://77687944468796",
		["ShatterCharge"] = "rbxassetid://106523875468227"
	},
	["TextInteractions"] = {
		["Requests"] = {
			["ElliotPizza"] = {
				"Elliot, do you still have a pizza slice?",
				"Excuse me, how many more slices do you have?",
				"I.. need some help, could you spare a slice?",
				"You are far stronger than you think, no matter what happens.",
				"May you hand me a slice?"
			},
			["BuildermanSentry"] = {
				"... A sentry is needed here.",
				"Help the others and place down a sentry.",
				"You need to place a sentry here, Builderman.",
				"Instead of standing there, set up your sentry.",
				"Your assistance is needed, so put down a sentry and help."
			},
			["BuildermanDispenser"] = {
				"We need a dispenser here, Builderman.",
				"Place your Dispenser. Hurry.",
				"You\226\128\153re needed, Builderman. Put down a Dispenser.",
				"A Dispenser is needed here. Do your part.",
				"Stop standing there and place your Dispenser"
			},
			["DusekkarProtection"] = {
				"Dusekkar, your magic would be helpful here.",
				"Can you cast your shield on me? That would be appreciated.",
				"Your force field would be useful here.",
				"I need your assistance, Dusekkar, cast your shield.",
				"Dusekkar, using your force field would be a great help. "
			},
			["HemmorhageAsk"] = {
				"Ha... My wounds need tending to... could you help?",
				"I can\'t wrap this... I could use some assistance here.",
				"Tch... I need some help with this deep wound.",
				"Hey, this wound is growing... can you help me with this?",
				"I\'ve done what I can for this wound... I need your help with it..."
			}
		},
		["Thanks"] = {
			["Regular"] = {
				"Thank you.",
				"I appreciate it.",
				"Stay aware.",
				"This means alot, Thanks.",
				"I\'ll remember this.",
				"I\'ll make it last."
			},
			["DusekkarProtection"] = {
				{
					"Dusekkar: The one who worried the most, ROBLOX\'s issues was something foremost.",
					"JaneDoe: ...",
					"JaneDoe: Of course I worried about ROBLOX.",
					"JaneDoe: Someone had to."
				},
				{ "Dusekkar: Stay sound, the killer is inbound.", "JaneDoe: Thanks." }
			},
			["BuildermanDispenser"] = {
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: Comin\' right up!",
					"JaneDoe: Tch...",
					"Builderman: Did you see something?",
					"JaneDoe: Focus on your dispenser.",
					"Builderman: St-stay safe, Jane"
				},
				{ "Builderman: I ho-", "JaneDoe: Not now." },
				{ "Builderman: Are you doing alright?", "JaneDoe: ..." },
				{
					"Builderman: I\'ll always be here for you, Jane.",
					"JaneDoe: Here for me? Where were you for the \226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136\226\150\136?!",
					"JaneDoe: What about Doombringer? How is he doing...?",
					"Builderman: He\'s... I... mh...",
					"JaneDoe: Focus."
				}
			},
			["BuildermanSentry"] = {
				{
					"JaneDoe: ...",
					"Builderman: Jane.., I\'ve been worried about you an-",
					"JaneDoe: No.",
					"JaneDoe: I am the last person you should be concerned with.",
					"Builderman: ... Ho- How have you been holding up?",
					"JaneDoe: ..."
				},
				{ "Builderman: There we go, all set up!", "JaneDoe: Tch..." },
				{ "JaneDoe: ...", "Builderman: N-no problem..." }
			}
		}
	}
}
v1.Information = {
	{
		["Separator"] = "GENERAL INFO"
	},
	{
		["Header"] = "JANE DOE",
		["Text"] = "A former tester for ROBLOX, one that was drowning in obsession and isolation. After gaining her ring, a reminder of who she is chasing after, Jane now has a new resolve. Utilizing the same corruption that once took <font color=\"rgb(248,217,109)\">Him</font> away, Jane is able to create openings for her hatchet from a distance and self-sustain through landing her abilities. \n"
	},
	{
		["Header"] = "STATS",
		["Text"] = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v1.Health or 100) .. ("Regular Speed: %*\n"):format(v1.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v1.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v1.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v1.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v1.StaminaGain or 20)
	},
	{
		["Separator"] = "PASSIVES"
	},
	{
		["Header"] = "DIGITAL FOOTPRINT",
		["Quote"] = "\226\128\156JANE DOE TURNED SCARY AFTER MARCH 18!\226\128\157 - Some Robloxian",
		["Text"] = "Jane Doe is able to see the footprints of the Killer.\n"
	},
	{
		["Header"] = "SHATTERPOINT",
		["Quote"] = "\"Throw everything you\226\128\153ve got at me, I\226\128\153ve got nothing to lose.\" - Jane",
		["Text"] = "Jane Doe has a unique health type that is unable to be healed by outside means, but has 40% damage reduction.\n" .. ("Jane Doe spawns with %* Shatterpoint HP and is able to restore it by landing her abilities, up to a maximum of %* Shatterpoint HP.\n"):format(v1.Shatterpoint.Start, v1.Shatterpoint.Max) .. ("If Jane Doe completely loses all of her Shatterpoint HP, <b>she is unable to restore it for %*s.</b>\n"):format(v1.Shatterpoint.BrokenTime) .. "For every additional Jane Doe alive, the amount of Shatterpoint HP Jane Doe restores from her abilities is reduced by 8%.\n"
	},
	{
		["Separator"] = "ABILITIES"
	},
	{
		["Image"] = "rbxassetid://105915329809523",
		["Header"] = "CRYSTAL PITCH",
		["Quote"] = "\"The same corruption that had taken over <font color=\"rgb(248,217,109)\">Him</font>, was repurposed by me.\" - Jane",
		["Text"] = "Cooldown: 16s\n" .. ("Projectile Lifetime: %*s\n"):format(v1.Crystal.ProjectileLifetime) .. "Jane Doe takes out a crystal and pitches it, with the crystal exploding in a radius upon impact with a Killer or surface.\n" .. ("The crystal is initially a slow projectile with a heavy arc, but Jane Doe is able to empower the crystal by holding down the ability and charging it for up to %*s, which increases the speed and explosion radius of the crystal but slows Jane Doe by 30%% while charging.\n"):format(v1.Crystal.MaxChargeTime) .. ("If the crystal hits a survivor, they are granted <b>Purified I</b> for %*s and Jane Doe gains %* Shatterpoint HP.\n"):format(v1.Crystal.SurvivorBuffs.Purified.Duration, v1.Crystal.HitSurvivorRecharge) .. ("If the crystal hits the Killer, they are inflicted with a stack of <b>Resonance</b> and Jane Doe gains %* Shatterpoint HP while also revealing her aura to the Killer for %*s.\n"):format(v1.Crystal.HitKillerRecharge, v1.Crystal.SelfHighlightTime) .. "Hitting the Killer with the crystal from at least 110 studs away will inflict them with two stacks of <b>Resonance</b> instead of just one.\n" .. ("<b>Resonance</b> has a duration of %*s, and repeated applications of <b>Resonance</b> refresh the duration and increase the level of the status by 1, up to a maximum of <b>Resonance III</b>.\n"):format(v1.Crystal.StatusMaxDuration) .. ("<b>Resonance</b> is unable to be applied to the Killer if they are stunned, stun immune, or have had <b>Resonance</b> applied to them within the last %*s.\n"):format(v1.DissonanceDuration)
	},
	{
		["Image"] = "rbxassetid://132860556350463",
		["Header"] = "HATCHET",
		["Quote"] = "\"I wasn\'t going to sit idly, I need to finish this. No matter what.\"",
		["Text"] = "Cooldown: 35s \n" .. ("Damage: %* \n"):format(v1.Axe.Damage) .. ("Jane Doe will equip her Axe, gain <b>Resistance I</b> and after a %*s windup, lunge forward while swinging her Axe.\n"):format(v1.Axe.Windup) .. "If the Axe hits a Killer, it will apply <b>Helpless I</b> and <b>Slowness II</b> for 2s and restore 5 Shatterpoint HP.\n" .. "However, the effects of the Axe scale significantly depending on the amount of <b>Resonance</b> applied to the Killer.\n" .. "If the Killer has <b>Resonance I</b>, they will be Stunned for 2.5s, and Jane Doe will gain 10 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance II</b>, they will be Stunned for 3.5s, and Jane Doe will gain 20 Shatterpoint HP.\n" .. "If the Killer has <b>Resonance III</b>, they will be Stunned for 4.5s, and Jane Doe will gain 30 Shatterpoint HP.\n" .. ("The additional stun time granted by each <b>Resonance</b> level starts out at 1s and is decreased by %*s for every additional Jane Doe that is alive.\n"):format(v1.Axe.StunStackPenalty)
	}
}
return v1]========])
assert(game.ServerStorage.Assets.Survivors.JaneDoe.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

require(game.ReplicatedStorage.GlobalTypes)
local v1 = {}
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("TweenService")
local v_u_5 = game:GetService("Players")
local v_u_6 = game:GetService("Debris")
game:GetService("Lighting")
game:GetService("CollectionService")
game:GetService("UserInputService")
local v_u_7 = require(v2.Modules.Misc.Shake)
local v_u_8 = require(v2.Modules.Sounds)
local v_u_9 = require(v2.Modules.Actors)
require(v2.Modules.Ragdolls)
require(v2.Modules.Schematics.Lighting)
local v_u_10 = require(v2.Modules.Util)
require(v2.Systems.Character.Game.Sprinting)
local v_u_11 = require(v2.Modules.Hitboxes)
local v_u_12 = require(v2.Modules.Misc.Maid)
local v_u_13 = require(v2.Modules.Statuses)
local v_u_14 = require(v2.Modules.Network)
local v_u_15 = require(v2.Modules.AchievementUtil)
local v_u_16 = require(v2.Modules.Projectiles)
local v_u_17 = RaycastParams.new()
v_u_17.FilterType = Enum.RaycastFilterType.Exclude
v_u_17.FilterDescendantsInstances = { workspace.Players }
v_u_17.CollisionGroup = "Survivors"
v_u_17.RespectCanCollide = true
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local v_u_18 = task.spawn
local v_u_19 = task.delay
local _ = coroutine.close
local v_u_20 = v_u_3:IsClient()
local v_u_21 = v_u_3:IsServer()
local v_u_22 = v_u_3:IsStudio()
TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)
local v_u_23
if v_u_20 then
	v_u_23 = v_u_5.LocalPlayer
else
	v_u_23 = v_u_20
end
if v_u_20 then
	local _ = workspace.CurrentCamera
end
local function v_u_43(p24, p25, p26, p27)
	local v28 = p27 ^ 2
	local v29 = p25 * p27
	local v30 = 0.5 * p24 * v28 + v29 + p26
	local v31 = v30 - (p24 * v28 + v29) / 3
	local v32 = (0.125 * p24 * v28 + 0.5 * v29 + p26 - 0.125 * (p26 + v30)) / 0.375 - v31
	local v33 = (v32 - p26).magnitude
	local v34 = (v31 - v30).magnitude
	local v35 = (p26 - v30).unit
	local v36 = (v32 - p26).unit
	local v37 = v36:Cross(v35).unit
	local v38 = (v31 - v30).unit
	local v39 = v38:Cross(v35).unit
	local v40 = v37:Cross(v36).unit
	local v41 = CFrame.new(p26.x, p26.y, p26.z, v36.x, v37.x, v40.x, v36.y, v37.y, v40.y, v36.z, v37.z, v40.z)
	local v42 = CFrame.new(v30.x, v30.y, v30.z, v38.x, v39.x, v40.x, v38.y, v39.y, v40.y, v38.z, v39.z, v40.z)
	return v33, -v34, v41, v42
end
local function v_u_62(p44, p45, p46, p47)
	-- upvalues: (copy) v_u_43
	local v48 = p46
	local v49 = {}
	local v50 = 5
	for v51 = 0.05, 5, 0.05 do
		local v52 = v51 ^ 2
		local v53 = p45 * v51
		local v54 = p44 * 0.5 * v52 + v53 + p46
		local v55 = v54.x
		local v56 = v54.y
		local v57 = v54.z
		local v58 = vector.create(v55, v56, v57)
		local v59 = v58 - v48
		local v60 = workspace:Raycast(v48, v59, p47)
		if v60 then
			v50 = v51 - 0.05 + (v60.Position - v48).Magnitude / v59.Magnitude * 0.05
			local v61 = v60.Position
			table.insert(v49, v61)
			break
		end
		table.insert(v49, v58)
		v48 = v58
	end
	return v49, v_u_43(p44, p45, p46, v50)
end
local function v_u_68(p_u_63, p64, p_u_65, ...)
	local v66, v67 = pcall(function(...)
		-- upvalues: (copy) p_u_65, (copy) p_u_63
		if p_u_65.Behavior[p_u_63] then
			return p_u_65.Behavior[p_u_63](p_u_65.Behavior, p_u_65, ...)
		end
	end, ...)
	if v66 then
		return v67
	end
	warn((("[%*]: Failed to call .%*() due to: %*"):format(p64, p_u_63, v67)))
end
local function v_u_73(p69, p70)
	-- upvalues: (copy) v_u_13
	for v71, v72 in pairs(p70) do
		v_u_13:ApplyStatus(p69, v71, v72)
	end
end
local function v_u_78(p74, p75, p76)
	-- upvalues: (copy) v_u_10, (copy) v_u_8
	if p74.Rig and (p74.Rig.Parent and p74.Rig.PrimaryPart) then
		local v77 = v_u_10:CopyTable(p76 or {
			["PlaybackSpeed"] = 0.975 + Random.new():NextNumber() * 0.04999999999999993,
			["Volume"] = 0.35
		})
		v77.Parent = p74.Rig.PrimaryPart
		return v_u_8:Play(p74.Config.Sounds[p75], v77)
	end
end
local function v_u_83(p79)
	-- upvalues: (copy) v_u_9
	local v80 = 0
	for _, v81 in pairs(v_u_9.CurrentActors) do
		local v82 = v81.Rig
		if v82 then
			v82 = v81.Rig:FindFirstChild("Humanoid")
		end
		if p79.ActorName == v81.ActorName and (v82 and v82.Health > 0) then
			v80 = v80 + 1
		end
	end
	return v80
end
local function v_u_89(p84, p85, p86, p87)
	-- upvalues: (copy) v_u_10, (copy) v_u_9
	local v88 = v_u_10:MergeTables({
		["Action"] = p87,
		["RewardType"] = p85
	}, p86 or {})
	v_u_9:IncrementActorStats(p84.Player, v88)
end
function v1.Created(_, p_u_90)
	-- upvalues: (copy) v_u_12, (copy) v_u_21, (copy) v_u_14, (copy) v_u_68, (copy) v_u_22, (copy) v_u_20, (copy) v_u_23, (copy) v_u_10, (copy) v_u_4, (copy) v_u_3, (copy) v_u_9, (copy) v_u_17, (copy) v_u_6
	p_u_90.Maid = v_u_12.new()
	p_u_90.Meta = {}
	p_u_90.Instances = {}
	p_u_90.State = {}
	p_u_90.NetworkConnections = {}
	p_u_90.ConnectionDictionary = {}
	p_u_90.State.Footsteps = {}
	p_u_90.State.TrackedFootsteps = {}
	p_u_90.State.IsCrystalEquipped = false
	p_u_90.State.CrystalMode = "Survivor"
	p_u_90.State.IsChargingCrystal = false
	p_u_90.State.KillerCrystalDisabled = false
	p_u_90.State.Shattered = false
	p_u_90.State.CrystalFullChargeTime = nil
	p_u_90.Rig:SetAttribute("ShatterpointHP", p_u_90.Config.Shatterpoint.Start)
	p_u_90.Rig:SetAttribute("ShatterpointResistance", p_u_90.Config.Shatterpoint.DamageMult)
	p_u_90.Rig:AddTag(p_u_90.Config.SilencedTag)
	if v_u_21 then
		p_u_90.DisabledAbilities = {}
		p_u_90.State.CrystalStoppers = {}
		p_u_90.State.LastCrystalEquipped = 0
		p_u_90.State.ResonanceCooldowns = {}
		function p_u_90.PCallAllClients(_, p91, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireAllClientConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", p91, ...)
		end
		function p_u_90.PCallLocal(_, p92, ...)
			-- upvalues: (ref) v_u_14, (copy) p_u_90
			v_u_14:FireClientConnection(p_u_90.Player, ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", p92, ...)
		end
		p_u_90.NetworkConnections.CrystalInput = { ("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*CrystalInput"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p93, p94)
			-- upvalues: (copy) p_u_90, (ref) v_u_68, (ref) v_u_22
			if p93 == p_u_90.Player then
				if os.clock() - p_u_90.State.LastCrystalEquipped < p_u_90.Config.Crystal.ChannelTime then
					return
				elseif p94 > 1 or p94 < 0 then
					p93:Kick("Bloodbath is a 1.9-2.1 Extreme Demon mega-collaboration level hosted, verified and published by Riot on 12 August 2015.[1] Following its verification, it was initially placed at #1 on the Official Extreme and Insane Demon Records List (nowadays known as the Demonlist). Barely any other level would challenge this position for over a year until Sakupen Hell was released, marking the beginning of Bloodbath\'s descent in perceived difficulty. It is the second instalment of the community-designated \'Apocalyptic Trilogy\' of similarly-themed Extreme Demon levels, succeeding Cataclysm and preceding aftermath. A buffed and extended remake, Bloodlust, was verified by knobbelboy and released in 2.1.")
					return
				elseif p_u_90.State.IsCrystalEquipped then
					v_u_68("sv_OnCrystalFire", "JaneDoe/CrystalFire", p_u_90, p94)
				elseif v_u_22 then
					warn("[Jane Doe]: Where yo crystal at?")
				end
			else
				return
			end
		end)
	elseif v_u_20 then
		local v95 = p_u_90.Player == v_u_23
		p_u_90.NetworkConnections.PCallAllClients = { ("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
		v_u_14:SetConnection(("%*PCallAllClients"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p96, ...)
			-- upvalues: (ref) v_u_68, (copy) p_u_90
			v_u_68("cl_" .. p96, "JaneDoe", p_u_90, ...)
		end)
		if v95 then
			p_u_90.State.ShatterpointHP = p_u_90.Config.Shatterpoint.Max
			p_u_90.Cache.FootstepSpeed = v_u_10:CreateSpeedMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepBoost")
			p_u_90.Cache.FootstepFOV = v_u_10:CreateFOVMultiplier(p_u_90.Rig, 1, "JaneDoeFootstepFOV")
			p_u_90.NetworkConnections.PCallLocal = { ("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT" }
			v_u_14:SetConnection(("%*PCallLocal"):format(p_u_90.Player.Name), "REMOTE_EVENT", function(p97, ...)
				-- upvalues: (ref) v_u_68, (copy) p_u_90
				v_u_68("lcl_" .. p97, "JaneDoe", p_u_90, ...)
			end)
			local v_u_98 = v_u_23.PlayerGui
			local v_u_99 = nil
			local v_u_100 = nil
			local v_u_101 = nil
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (ref) v_u_99, (copy) p_u_90, (ref) v_u_100, (ref) v_u_101
				local v102 = v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_99 = p_u_90.Config.UI.CrystalHeart:Clone()
				v_u_99.Parent = v102.Bars.Health
				v_u_100 = p_u_90.Config.UI.CrystallizedBar:Clone()
				v_u_100.Parent = v102.Bars.Health
				v_u_101 = p_u_90.Config.UI.BaseHealth:Clone()
				v_u_101.Parent = v102.Bars.Health
			end)
			local v_u_103 = nil
			local v_u_104 = false
			local function v_u_115(p105)
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_101, (ref) v_u_103, (ref) v_u_4, (ref) v_u_104
				if v_u_98.TemporaryUI:FindFirstChild("PlayerInfo") then
					local v106 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health:FindFirstChild("Overheal")
					if v106 then
						if p105 then
							local v_u_107 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v_u_107 then
								return
							end
							v106.Position = UDim2.new(1, 0, -0.37, -4)
							local v108 = v_u_101
							local v109 = v_u_107.Health
							v108.Text = ("%*/%*"):format(math.floor(v109), v_u_107.MaxHealth)
							v_u_103 = v_u_107:GetPropertyChangedSignal("Health"):Connect(function()
								-- upvalues: (ref) v_u_101, (copy) v_u_107
								local v110 = v_u_101
								local v111 = v_u_107.Health
								v110.Text = ("%*/%*"):format(math.floor(v111), v_u_107.MaxHealth)
							end)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
							v_u_101.Position = UDim2.fromScale(0.9, -0.01)
							v_u_4:Create(v_u_101, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Position"] = UDim2.fromScale(1, -0.01),
								["TextTransparency"] = 0,
								["TextStrokeTransparency"] = 0
							}):Play()
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", true)
						else
							p_u_90.Rig:SetAttribute("CustomHealthDisplay", nil)
							if v_u_103 then
								v_u_103:Disconnect()
								v_u_103 = nil
							end
							local v112 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
							if not v112 then
								return
							end
							local v113 = p_u_90.Rig:FindFirstChildOfClass("Humanoid")
							if not v113 then
								return
							end
							local v114 = v113.Health
							v112.Text = ("%*/%*"):format(math.floor(v114), v113.MaxHealth)
							v106.Position = UDim2.new(1, 0, 0.083, -4)
							v_u_101.TextTransparency = 1
							v_u_101.TextStrokeTransparency = 1
						end
						v_u_104 = p105
					end
				else
					return
				end
			end
			local v_u_116 = 0
			local v_u_117 = false
			local v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
			local v_u_119 = NumberSequence.new(1)
			local function v_u_122()
				-- upvalues: (copy) v_u_98, (copy) p_u_90, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (ref) v_u_100, (copy) v_u_115, (ref) v_u_104
				local v120 = v_u_98.TemporaryUI.PlayerInfo.Bars.Health.Amount
				p_u_90.State.ShatterpointHP = v_u_118
				if v_u_118 <= 0 then
					v_u_117 = true
					v_u_116 = 0
					v120.TextColor3 = Color3.fromRGB(255, 111, 111)
					v120.Text = ("0/%*"):format(p_u_90.Config.Shatterpoint.Max)
					if v_u_100 then
						v_u_100.Visible = false
					end
					v_u_115(false)
				else
					if not v_u_104 then
						v_u_115(true)
					end
					if v_u_100 then
						v_u_100.Visible = true
					end
					v120.TextColor3 = Color3.fromRGB(221, 49, 172)
					local v121 = v_u_118
					v120.Text = ("%*/%*"):format(math.floor(v121), p_u_90.Config.Shatterpoint.Max)
				end
			end
			p_u_90.ConnectionDictionary.UpdateShatterpoint = p_u_90.Rig:GetAttributeChangedSignal("ShatterpointHP"):Connect(function()
				-- upvalues: (ref) v_u_118, (copy) p_u_90, (copy) v_u_122
				v_u_118 = p_u_90.Rig:GetAttribute("ShatterpointHP")
				v_u_122()
			end)
			task.spawn(function()
				-- upvalues: (copy) v_u_98, (copy) v_u_122
				v_u_98.TemporaryUI:WaitForChild("PlayerInfo")
				v_u_122()
			end)
			local v_u_123 = v_u_118 / p_u_90.Config.Shatterpoint.Max
			p_u_90.ConnectionDictionary.UpdateCrystalBar = v_u_3.Heartbeat:Connect(function(_)
				-- upvalues: (ref) v_u_123, (ref) v_u_118, (copy) p_u_90, (ref) v_u_100
				local v124 = v_u_123
				local v125 = v_u_118 / p_u_90.Config.Shatterpoint.Max
				v_u_123 = math.lerp(v124, v125, 0.2)
				local v126 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(v_u_123, 0),
					NumberSequenceKeypoint.new(v_u_123, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
				if v_u_100 and v_u_100.Bar then
					v_u_100.Bar.UIGradient.Transparency = v126
				end
			end)
			p_u_90.ConnectionDictionary.UpdateCooldown = v_u_3.Heartbeat:Connect(function(p127)
				-- upvalues: (ref) v_u_99, (ref) v_u_118, (ref) v_u_117, (ref) v_u_116, (copy) v_u_119, (copy) p_u_90
				if v_u_99 then
					if v_u_118 > 0 then
						if v_u_117 then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						end
						return
					elseif v_u_117 then
						v_u_116 = v_u_116 + p127
						if v_u_116 >= p_u_90.Config.Shatterpoint.BrokenTime then
							v_u_117 = false
							v_u_116 = 0
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = v_u_119
							v_u_99.Fill.CrystalHeart.UIGradient.Enabled = false
							v_u_99.Cooldown.Visible = false
						else
							if not v_u_99.Cooldown.Visible then
								v_u_99.Cooldown.Visible = true
								v_u_99.Fill.CrystalHeart.UIGradient.Enabled = true
							end
							local v128 = v_u_99.Cooldown
							local v129 = p_u_90.Config.Shatterpoint.BrokenTime - v_u_116
							v128.Text = math.ceil(v129)
							local v130 = v_u_116 / p_u_90.Config.Shatterpoint.BrokenTime
							v_u_99.Fill.CrystalHeart.UIGradient.Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(v130, 0),
								NumberSequenceKeypoint.new(v130, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						end
					else
						return
					end
				else
					return
				end
			end)
			local v_u_131 = nil
			task.spawn(function()
				-- upvalues: (ref) v_u_23, (ref) v_u_131
				v_u_131 = v_u_23.PlayerGui.MainUI:WaitForChild("AbilityContainer"):WaitForChild("Axe")
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceUpdate = { "JaneDoeResonanceUpdate", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", function(p132, p133)
				-- upvalues: (ref) v_u_131, (copy) p_u_90
				if v_u_131 then
					local v_u_134 = p_u_90.Behavior.Abilities.Axe
					if v_u_134 then
						local function v_u_135()
							-- upvalues: (copy) v_u_134, (ref) v_u_131, (ref) p_u_90
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = 0
							if v_u_131 then
								v_u_131.Charges.Text = ""
								v_u_131.Charges.TextColor3 = Color3.new(1, 1, 1)
							end
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
								p_u_90._ResonanceExpireThread = nil
							end
						end
						if p132 <= 0 or p133 <= 0 then
							v_u_135()
						else
							v_u_134.CurrentRecharge = 0
							v_u_134.ChargeDuration = p133
							v_u_131.Charges.Text = ("Lv. %*"):format(p132)
							if p_u_90._ResonanceExpireThread then
								task.cancel(p_u_90._ResonanceExpireThread)
							end
							p_u_90._ResonanceExpireThread = task.delay(p133, function()
								-- upvalues: (ref) p_u_90, (copy) v_u_135
								p_u_90._ResonanceExpireThread = nil
								v_u_135()
							end)
							if p_u_90._ResonanceFlashConnection then
								p_u_90._ResonanceFlashConnection:Disconnect()
								p_u_90._ResonanceFlashConnection = nil
							end
							local v_u_136 = Color3.fromRGB(130, 220, 255)
							local v_u_137 = Color3.new(1, 1, 1)
							if v_u_131 then
								v_u_131.Charges.TextColor3 = v_u_136
							end
							local v_u_138 = os.clock()
							p_u_90._ResonanceFlashConnection = game:GetService("RunService").RenderStepped:Connect(function()
								-- upvalues: (copy) v_u_138, (ref) v_u_131, (copy) v_u_136, (copy) v_u_137, (ref) p_u_90
								local v139 = (os.clock() - v_u_138) / 1.5
								local v140 = math.clamp(v139, 0, 1)
								local v141 = v140 * v140 * (3 - v140 * 2)
								if v_u_131 then
									v_u_131.Charges.TextColor3 = v_u_136:Lerp(v_u_137, v141)
								end
								if v141 >= 1 then
									p_u_90._ResonanceFlashConnection:Disconnect()
									p_u_90._ResonanceFlashConnection = nil
								end
							end)
						end
					else
						return
					end
				else
					return
				end
			end)
			p_u_90.NetworkConnections.JaneDoeResonanceCooldown = { "JaneDoeResonanceCooldown", "REMOTE_EVENT" }
			v_u_14:SetConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", function(p142)
				-- upvalues: (copy) p_u_90
				local v143 = p_u_90.Behavior.Abilities.Crystal
				if v143 then
					v143.CurrentRecharge = 0
					v143.ChargeDuration = p142
				end
			end)
			p_u_90.ConnectionDictionary.Footsteps = v_u_3.Heartbeat:Connect(function(p144)
				-- upvalues: (copy) p_u_90, (ref) v_u_9, (ref) v_u_17, (ref) v_u_4, (ref) v_u_68, (ref) v_u_6
				local v_u_145 = p_u_90.Config.Follower
				local v146 = game.Players.LocalPlayer.Character
				if v146 then
					v146:FindFirstChild("Humanoid")
				end
				if v146 and v146.Parent then
					local _ = v146.Parent.Name
				end
				for _, v147 in ipairs(workspace.Players.Killers:GetChildren()) do
					if not p_u_90.State.TrackedFootsteps[v147] then
						local v148 = v147.PrimaryPart
						local v149 = v147:FindFirstChild("Humanoid")
						if v148 and (v149 and v149.Health > 0) then
							local v150 = game.Players:GetPlayerFromCharacter(v147)
							if v150 then
								local _ = v_u_9.CurrentActors[v150]
							end
							p_u_90.State.TrackedFootsteps[v147] = {
								["LastFootstepPosition"] = v148.Position,
								["FootstepColor"] = Color3.new(1, 0, 0.0156863),
								["IsLeft"] = true
							}
						end
					end
				end
				for v151, v152 in pairs(p_u_90.State.TrackedFootsteps) do
					if v151 and (v151.Parent and (v151:FindFirstChild("Humanoid") and (v151.Humanoid.Health > 0 and v151.PrimaryPart))) then
						local v153 = v151.PrimaryPart
						if (v153.Position - v152.LastFootstepPosition).Magnitude >= v_u_145.FootstepDistance then
							local v154 = workspace:Raycast(v153.Position, Vector3.new(0, -5, 0), v_u_17)
							if v154 and v154.Instance then
								local v155 = v153.CFrame.RightVector * (v152.IsLeft and -0.6 or 0.6)
								local v_u_156 = v_u_145.FootstepTemplate:Clone()
								v_u_156.Name = "Footstep"
								v_u_156.Parent = workspace.Map.Ingame
								v_u_156.CFrame = CFrame.lookAt(v154.Position, v154.Position + v154.Normal, v153.CFrame.LookVector) * (v_u_145.FootprintOffset or CFrame.Angles(-1.5707963267948966, 0, 0)) + v155
								v_u_156.Color = v152.FootstepColor
								local v_u_157 = v_u_145.FootstepLifetime / v_u_145.FootstepFadeSpeed / 2
								local v158 = v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Color"] = Color3.fromRGB(255, 200, 0),
									["Transparency"] = v_u_145.FootstepMaxTransparency * 0.4
								})
								v158.Completed:Connect(function()
									-- upvalues: (copy) v_u_156, (ref) v_u_4, (copy) v_u_157, (copy) v_u_145
									if v_u_156.Parent then
										v_u_4:Create(v_u_156, TweenInfo.new(v_u_157, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
											["Color"] = Color3.fromRGB(90, 90, 95),
											["Transparency"] = v_u_145.FootstepMaxTransparency
										}):Play()
									end
								end)
								v158:Play()
								v_u_68("cl_DetailFootstep", "JaneDoe/Heartbeat", p_u_90, v_u_156, v152.FootstepColor)
								p_u_90.State.Footsteps[v_u_156] = os.clock()
								v_u_6:AddItem(v_u_156, v_u_145.FootstepDisappearLifetime)
							end
							v152.IsLeft = not v152.IsLeft
							v152.LastFootstepPosition = v151.PrimaryPart.Position
						end
					else
						v152[v151] = nil
					end
				end
				local v159 = false
				for v160, v161 in pairs(p_u_90.State.Footsteps) do
					if v160 and (v160.Parent and os.clock() - v161 <= v_u_145.FootstepLifetime) then
						if (p_u_90.Rig.PrimaryPart.Position - v160.Position).Magnitude < 5 then
							v159 = true
							break
						end
					else
						p_u_90.State.Footsteps[v160] = nil
					end
				end
				local v162 = p_u_90.Cache.FootstepSpeed.Value + (v159 and p144 and p144 or -p144 * v_u_145.FootstepDecay) * v_u_145.FootstepAccel
				local v163 = v_u_145.FootstepSpeed
				local v164 = math.clamp(v162, 1, v163)
				p_u_90.Cache.FootstepSpeed.Value = v164
				p_u_90.Cache.FootstepFOV.Value = v164
			end)
		end
	end
end
function v1.Destroyed(_, p165)
	-- upvalues: (copy) v_u_21, (copy) v_u_22, (copy) v_u_14
	p165.Maid:Destroy()
	local v166 = ("%* | Destroyed Maid!"):format(v_u_21 and "SERVER" or "CLIENT")
	if v_u_22 then
		warn((("[Jane Doe]: %*"):format(v166)))
	end
	for v167, v168 in p165.ConnectionDictionary do
		local v169 = ("%* | Disconnected connection: %*"):format(v_u_21 and "SERVER" or "CLIENT", v168)
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v169)))
		end
		v168:Disconnect()
		p165.ConnectionDictionary[v167] = nil
	end
	for v170, v171 in p165.NetworkConnections do
		local v172 = ("%* | Disconnected network connection: %*/%*"):format(v_u_21 and "SERVER" or "CLIENT", v171[2], v171[1])
		if v_u_22 then
			warn((("[Jane Doe]: %*"):format(v172)))
		end
		v_u_14:RemoveConnection(v171[1], v171[2])
		p165.NetworkConnections[v170] = nil
	end
	if not v_u_21 then
	end
end
if v_u_21 then
	function v1.sv_OnCrystalImpact(_, p_u_173, p_u_174, p175, p_u_176)
		-- upvalues: (copy) v_u_11, (copy) v_u_13, (copy) v_u_14, (copy) v_u_10, (copy) v_u_15, (copy) v_u_78, (copy) v_u_89, (copy) v_u_73, (copy) v_u_6, (copy) v_u_68
		local v_u_177 = p_u_173.Config.Crystal
		local v_u_178 = { 0, 0 }
		local v_u_179 = 0
		local v_u_180 = false
		v_u_11:CreateHitbox(p_u_173.Player, {
			["Size"] = Vector3.new(1, 1, 1) * p175 * 2,
			["Damage"] = function(p181)
				-- upvalues: (copy) v_u_177
				local v182 = p181.Parent
				return tostring(v182) == "Survivors" and 0 or v_u_177.Damage
			end,
			["Shape"] = Enum.PartType.Ball,
			["Time"] = 0.01,
			["HitMultiple"] = true,
			["CFrame"] = CFrame.new(p_u_174),
			["FriendlyFire"] = true,
			["OnlyHitPlayers"] = true,
			["Connections"] = {
				["Hit"] = function(p183)
					-- upvalues: (copy) p_u_173, (copy) p_u_174, (copy) v_u_177, (ref) v_u_13, (ref) v_u_14, (ref) v_u_10, (ref) v_u_178, (ref) v_u_179, (ref) v_u_180, (copy) p_u_176, (ref) v_u_15, (ref) v_u_78, (ref) v_u_89, (ref) v_u_73, (ref) v_u_6
					local v184 = p183.Parent
					if tostring(v184) == "Killers" then
						local v185 = false
						local v186 = (p_u_173.Rig.PrimaryPart.Position - p_u_174).Magnitude
						local v187 = 1
						local v188 = v_u_177.StatusMaxDuration
						local v189 = v_u_13:PlayerHasStatus(p183, "Resonance")
						local v190 = p_u_173.Config.Crystal.DissonanceDuration
						if p183:GetAttribute("Dissonant") or p183:GetAttribute("StunnedDisabled") then
							v185 = true
						else
							v_u_14:FireAllClientConnection("JaneDoeResonanceCooldown", "REMOTE_EVENT", v190)
							v_u_10:GiveStackableAttribute(p183, "Dissonant", "JaneCrystal", v190)
						end
						v_u_178 = { v_u_178[1] + 1, v_u_178[2] }
						local v191 = v_u_179
						local v192 = string.format
						local v193 = v_u_177.HitKillerRecharge / v_u_178[1]
						v_u_179 = v191 + tonumber(v192("%.1f", v193))
						v_u_180 = true
						if v189 then
							local v194 = v189.TimeRequired - v189.TimePast
							local v195 = v189.Level + 1
							local v196 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v195, 1, v196)
							local v197 = v194 + v_u_177.StatusAddDuration
							local v198 = v_u_177.StatusAddDuration
							local v199 = v_u_177.StatusMaxDuration
							v188 = math.clamp(v197, v198, v199)
						end
						if p_u_176 and v186 >= 110 then
							local v200 = v187 + 1
							local v201 = v_u_177.StatusMaxLevel
							v187 = math.clamp(v200, 1, v201)
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeFootball")
						end
						if v185 then
							v_u_89(p_u_173, "Survivalist", {}, "Crystal failed to apply Resonance")
						else
							v_u_13:ApplyStatus(p183, "Resonance", {
								["Level"] = v187,
								["Duration"] = v188,
								["Applier"] = p_u_173.Player
							})
							v_u_78(p_u_173, "CrystalNotif", {
								["Parent"] = p183.PrimaryPart
							})
							v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", v187, v188)
							if p_u_176 then
								if v186 >= 110 then
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 5,
										["EXP"] = 10
									}, "Applied Resonance from far away as Jane Doe")
								else
									v_u_89(p_u_173, "Survivalist", {
										["Money"] = 3
									}, "Applied Resonance to Killer as Jane Doe")
								end
							else
								v_u_89(p_u_173, "Survivalist", {}, "Applied Resonance indirectly as Jane Doe")
							end
						end
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
					else
						v_u_178 = { v_u_178[1], v_u_178[2] + 1 }
						if v_u_178[2] == 1 then
							local v202 = v_u_179
							local v203 = string.format
							local v204 = v_u_177.HitSurvivorRecharge / v_u_178[2]
							v_u_179 = v202 + tonumber(v203("%.1f", v204))
						end
						if v_u_178[2] == 3 then
							v_u_15:IncrementAchievementProgress(p_u_173.Player, "JaneDoeAbsolvement")
						end
						v_u_73(p183, v_u_177.SurvivorBuffs)
						v_u_10:Heal(p183.Humanoid, v_u_177.SurvivorHeal, p_u_173.Player)
						v_u_89(p_u_173, nil, {
							["Money"] = 1,
							["EXP"] = 2
						}, "Purified Survivor with Crystal")
						v_u_10:RevealPlayerAuraTo(p183, p_u_173.Rig, v_u_177.SelfHighlightTime)
						for _, v205 in ipairs(workspace.Players.Survivors:GetChildren()) do
							if v205 ~= p183 then
								v_u_10:RevealPlayerAuraTo(v205, p183, v_u_177.SurvivorHighlightTime)
							end
						end
					end
					local v206 = Instance.new("Part")
					v206.Anchored = true
					v206.CanCollide = false
					v206.CanQuery = false
					v206.CanTouch = false
					v206.Transparency = 1
					v206.Size = Vector3.new(1, 1, 1)
					v206.CFrame = CFrame.new(p_u_174)
					v206.Name = "ExplosionVFX"
					v206.Parent = workspace.Map.Ingame
					local v207 = p_u_173.Config.Crystal.CrystalExplosionVFX:Clone()
					v207.Parent = v206
					v_u_10:EmitParticles(v207)
					v_u_6:AddItem(v206, 1)
				end
			}
		})
		local v208 = v_u_68
		local v209 = v_u_180 and v_u_177.HitKillerRecharge or v_u_177.HitSurvivorRecharge
		local v210 = v_u_179
		v208("sv_RestoreCrystalHP", "crystal", p_u_173, (math.clamp(v210, 0, v209)))
	end
	function v1.sv_SwitchCrystalAppearance(_, p211, p212)
		local v213 = p211.Rig.Crystal.Crystal
		local v214
		if p212 == "Survivor" then
			v214 = Color3.fromRGB(4, 175, 236)
		else
			v214 = Color3.fromRGB(255, 0, 0)
		end
		v213.Color = v214
	end
	function v1.sv_SwitchCrystalMode(_, p215, p216)
		-- upvalues: (copy) v_u_68
		if p216 ~= p215.State.CrystalMode then
			p215.State.CrystalMode = p216
			v_u_68("sv_SwitchCrystalAppearance", "", p215, p216)
		end
	end
	function v1.sv_OnCrystalEquipped(_, p217)
		-- upvalues: (copy) v_u_78
		for _, v218 in p217.Rig.Crystal:GetChildren() do
			if v218:IsA("BasePart") and v218.Name ~= "Root" then
				v218.Transparency = 0
			end
		end
		p217.State.WindupSound = v_u_78(p217, "CrystalWindup")
		p217.Config.Crystal.CrystalChargeVFX:Clone().Parent = p217.Rig.Crystal.PrimaryPart
	end
	function v1.sv_OnCrystalUnequipped(_, p219)
		for _, v220 in p219.Rig.Crystal:GetChildren() do
			if v220:IsA("BasePart") and v220.Name ~= "Root" then
				v220.Transparency = 1
			end
		end
		p219.Rig.Crystal.PrimaryPart:ClearAllChildren()
		if p219.State.WindupSound and p219.State.WindupSound.Parent then
			p219.State.WindupSound:Stop()
			p219.State.WindupSound:Destroy()
			p219.State.WindupSound = nil
		end
	end
	function v1.sv_OnCrystalFire(_, p_u_221, p222)
		-- upvalues: (copy) v_u_68, (copy) v_u_19, (copy) v_u_78, (copy) v_u_14, (copy) v_u_10, (copy) v_u_8, (copy) v_u_5, (copy) v_u_16
		if typeof(p222) == "number" then
			v_u_68("sv_OnCrystalUnequipped", "why is this even here", p_u_221)
			p_u_221:PCallLocal("OnCrystalFire")
			local v223 = p_u_221.Config.Crystal
			local v224 = p_u_221.State.CrystalMode
			p_u_221.State.IsCrystalEquipped = false
			p_u_221.AbilitiesDisabled = true
			v_u_19(v223.Endlag, function()
				-- upvalues: (copy) p_u_221
				p_u_221.AbilitiesDisabled = false
				p_u_221.DisabledAbilities.Axe = nil
			end)
			v_u_78(p_u_221, "CrystalFire")
			p_u_221:SetCooldownOf("Crystal", 16)
			local _ = (p_u_221.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
			local v225
			if p_u_221.Player:GetAttribute("Device") == "Mobile" then
				local v226 = v_u_14:FireClientConnection(p_u_221.Player, "GetCameraCF", "REMOTE_FUNCTION")
				v225 = p_u_221.Rig.PrimaryPart.CFrame.Position + v226.LookVector + v226.UpVector / 3
			else
				v225 = v_u_10:GetPlayerMousePosition(p_u_221.Player)
			end
			local v227 = CFrame.lookAt(p_u_221.Rig.PrimaryPart.Position, v225) * CFrame.new(0, 0, -500)
			local v228 = p_u_221.Rig.PrimaryPart
			local v229 = v223.MinSpeed
			local v230 = v223.MaxSpeed
			local v231 = math.lerp(v229, v230, p222)
			local v232 = v223.MinSplash
			local v233 = v223.MaxSplash
			local v_u_234 = math.lerp(v232, v233, p222)
			local v235 = v223[("CrystalTemplate%*"):format(v224)]:Clone()
			v235.Name = "CrystalProjectile"
			for _, v236 in v235:GetDescendants() do
				if v236:IsA("BasePart") then
					v236.Anchored = true
					v236.CanCollide = false
					v236.CanQuery = false
					v236.CanTouch = false
					if not v236:GetAttribute("IgnoreTransparency") then
						v236.Transparency = 0
					end
				end
			end
			local v237 = v228.CFrame
			local v238 = (p_u_221.Rig.Humanoid.HipHeight + v228.Size.Y / 2) / 2
			local v_u_239 = v237 + Vector3.new(0, v238, 0)
			local v240 = (v227.Position - v_u_239.Position).Unit * v231
			v_u_8:Play(p_u_221.Config.Sounds.CrystalAmbience, {
				["Parent"] = v235.PrimaryPart,
				["Looped"] = true
			})
			local v241 = {
				["Size"] = Vector3.new(4, 4, 4),
				["Damage"] = 0,
				["Time"] = v223.ProjectileLifetime,
				["HitMultiple"] = false,
				["Knockback"] = 0,
				["OnlyHitPlayers"] = true,
				["Connections"] = {}
			}
			local v242 = math.random(-36, 36)
			local v243 = math.random(-36, 36)
			local v244 = math.random
			local v245 = vector.create(v242, v243, v244(-36, 36))
			local v246 = RaycastParams.new()
			v246.RespectCanCollide = true
			v246.CollisionGroup = "Killers"
			v246.FilterType = Enum.RaycastFilterType.Exclude
			v246.FilterDescendantsInstances = { workspace.Players }
			local v253 = {
				["Owner"] = p_u_221.Player,
				["HitboxConfig"] = v241,
				["Lifetime"] = v223.ProjectileLifetime,
				["InitialCFrame"] = v_u_239,
				["InitialVelocity"] = v240,
				["Gravity"] = -v223.ProjectileArc,
				["Model"] = v235,
				["CastParams"] = v246,
				["Callbacks"] = {
					["HitOther"] = function(p247)
						-- upvalues: (copy) v_u_239, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234
						local v248 = p247.PreviousCFrame.Position or v_u_239.Position
						v_u_78(p_u_221, "CrystalImpact", {
							["Position"] = v248
						})
						v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v248, v_u_234, false)
						p247:Destroy()
					end,
					["HitHuman"] = function(p249, p250)
						-- upvalues: (copy) v_u_239, (ref) v_u_10, (ref) v_u_78, (copy) p_u_221, (ref) v_u_68, (copy) v_u_234, (ref) v_u_5
						local v251 = p249.PreviousCFrame.Position or v_u_239.Position
						if v_u_10:GetEntityType(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalHitKiller", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_78(p_u_221, "CrystalNotif", {
								["Parent"] = p250.PrimaryPart
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, p250.PrimaryPart.Position, v_u_234, true)
							p249:Destroy()
						elseif not v_u_5:GetPlayerFromCharacter(p250) then
							v_u_78(p_u_221, "CrystalImpact", {
								["Position"] = v251
							})
							v_u_68("sv_OnCrystalImpact", "JaneDoe/CrystalFire", p_u_221, v251, v_u_234, false)
							p249:Destroy()
						end
					end,
					["Validate"] = function(_, p252)
						if p252 then
							p252 = p252.Instance
						end
						return (not p252 or p252.Transparency <= 0.9) and true or false
					end
				}
			}
			local v254 = {}
			local v255 = {
				["Rotation"] = {
					["rotation"] = v245
				}
			}
			v254.OnHeartbeat = v255
			v253.ClientCallbackData = v254
			v_u_16.new(v253):Launch()
		end
	end
	function v1.sv_ToggleCrystalEnabled(_, p256, p257, p258)
		-- upvalues: (copy) v_u_68
		p256.State.CrystalStoppers[p257] = not p258 and true or nil
		local v259 = 0
		for _, v260 in pairs(p256.State.CrystalStoppers) do
			v259 = v259 + (v260 and 1 or 0)
		end
		local v261 = v259 > 0
		if p256.State.KillerCrystalDisabled ~= v261 then
			v_u_68("sv_SwitchCrystalMode", "JaneDoe/sv_ToggleCrystalEnabled", p256, "Survivor")
			p256.State.KillerCrystalDisabled = v261
		end
	end
	function v1.sv_ToggleAxeVisible(_, p262, p263)
		p262.Rig.Axe.Transparency = p263 and 0 or 1
		p262.Rig.BackAxe.Transparency = p263 and 1 or 0
	end
	function v1.sv_RepairCrystalShield(_, p264, _)
		-- upvalues: (copy) v_u_78
		v_u_78(p264, "ShatterRepair")
		p264:PCallLocal("OnCrystalHPRecharged")
		p264.State.Shattered = false
		p264.Rig:SetAttribute("ShatterpointHP", 5)
	end
	function v1.sv_RestoreCrystalHP(_, p265, p266)
		-- upvalues: (copy) v_u_78
		if p265.State.Shattered then
			return
		elseif p265.Rig:GetAttribute("ShatterpointHP") <= 0 then
			return
		elseif p266 > 0 then
			local v267 = p265.Config.Shatterpoint
			local v268 = p265.Rig:GetAttribute("ShatterpointHP")
			local v269 = v268 + p266
			local v270 = v267.Max
			local v271 = math.clamp(v269, 0, v270)
			if v268 < v271 then
				v_u_78(p265, "ShatterCharge")
			end
			p265.Rig:SetAttribute("ShatterpointHP", v271)
		end
	end
	function v1.sv_DamageCrystalHP(_, p_u_272, p273)
		-- upvalues: (copy) v_u_78, (copy) v_u_19, (copy) v_u_68
		if p_u_272.State.Shattered then
			if (p_u_272.Rig:GetAttribute("ShatterpointHP") or 0) > 0 then
				p_u_272.Rig:SetAttribute("ShatterpointHP", 0)
			end
		else
			local v274 = p_u_272.Config.Shatterpoint
			local v275 = p_u_272.Rig:GetAttribute("ShatterpointHP") - p273
			local v276 = v274.Max
			local v277 = math.clamp(v275, 0, v276)
			v_u_78(p_u_272, "ShatterDamaged" .. (p273 > 6 and "Big" or "Small"))
			if v277 <= 0 then
				v_u_78(p_u_272, "ShatterBroken")
				p_u_272:SetCooldownOf("Shatterpoint", v274.BrokenTime)
				p_u_272:PCallLocal("OnCrystalHPBroken")
				p_u_272.State.Shattered = true
				if p_u_272.ShatterpointThread then
					task.cancel(p_u_272.ShatterpointThread)
				end
				p_u_272.ShatterpointThread = v_u_19(v274.BrokenTime, function()
					-- upvalues: (ref) v_u_68, (copy) p_u_272
					v_u_68("sv_RepairCrystalShield", "lol", p_u_272)
				end)
			end
			p_u_272.Rig:SetAttribute("ShatterpointHP", v277)
		end
	end
elseif v_u_20 then
	function v1.lcl_OnCrystalHPBroken(_, p278)
		p278.State.Shattered = false
	end
	function v1.lcl_OnCrystalHPRecharged(_, p279)
		p279.State.Shattered = true
	end
	function v1.lcl_createCrystalIndicator(_, p280)
		if p280.Instances.CrystalIndicator then
			for _, v281 in p280.Instances.CrystalIndicator do
				v281:Destroy()
			end
			p280.Instances.CrystalIndicator = nil
		end
		local v282 = Instance.new("Attachment")
		local v283 = Instance.new("Attachment")
		local v284 = p280.Config.Crystal.ChargeVFX.Beam:Clone()
		local v285 = p280.Config.Crystal.ChargeVFX.EndPoint:Clone()
		v282.Position = Vector3.new(0, 0, 0)
		v283.Position = Vector3.new(0, 0, 0)
		v284.Attachment0 = v282
		v284.Attachment1 = v283
		v285.CFrame = p280.Rig.Crystal.PrimaryPart.CFrame
		v285.Transparency = 0.85
		v285.Size = Vector3.new(0, 0, 0)
		v282.Parent = p280.Rig.PrimaryPart
		v283.Parent = workspace.Terrain
		v284.Parent = workspace.Map.Ingame
		v285.Parent = workspace.Map.Ingame
		p280.Instances.CrystalIndicator = {}
		p280.Instances.CrystalIndicator.AttachmentStart = v282
		p280.Instances.CrystalIndicator.AttachmentEnd = v283
		p280.Instances.CrystalIndicator.Beam = v284
		p280.Instances.CrystalIndicator.Target = v285
		return p280.Instances.CrystalIndicator
	end
	function v1.destroyCrystalIndicator(_, p286)
		if p286.Instances.CrystalIndicator then
			for _, v287 in p286.Instances.CrystalIndicator do
				v287:Destroy()
			end
			p286.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalEquipped(_, _) end
	function v1.lcl_OnCrystalUnequipped(_, p288)
		local v289 = p288.ConnectionDictionary.CrystalIndicator
		if v289 then
			v289:Disconnect()
			p288.ConnectionDictionary.CrystalIndicator = nil
		end
		local v290 = p288.Instances.CrystalIndicator
		if v290 then
			for _, v291 in v290 do
				v291:Destroy()
			end
			p288.Instances.CrystalIndicator = nil
		end
	end
	function v1.lcl_OnCrystalFire(_, p292)
		-- upvalues: (copy) v_u_10, (copy) v_u_68
		local _ = p292.Config.Crystal
		p292.State.IsCrystalEquipped = false
		v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", false)
		v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p292)
		p292.Animations.CrystalThrowCharge:Stop()
		p292.Animations.CrystalThrow:Play()
	end
	function v1.lcl_ToggleCrystalEnabled(_, _, p293)
		-- upvalues: (copy) v_u_10
		v_u_10:ToggleLockForAbilityIcon("Crystal", "CrystalDisablerGlobal", not p293)
	end
	function v1.lcl_OnAxeHit(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeMiss(_, _)
		-- upvalues: (copy) v_u_19, (copy) v_u_10
		v_u_19(0.5, function()
			-- upvalues: (ref) v_u_10
			v_u_10:ToggleSprinting("JaneAxe", true)
		end)
	end
	function v1.lcl_OnAxeChargeStart(_, _) end
end
local v294 = {}
local v348 = {
	["Name"] = "Crystal Pitch",
	["Icon"] = "rbxassetid://105915329809523",
	["LayoutOrder"] = 1,
	["KeybindType"] = "AltAbility1",
	["DeviceToFlavorText"] = {
		["Mobile"] = "[Hold]",
		["PC"] = "[Use Twice]",
		["Console"] = "[Use Twice]"
	},
	["DeviceToButtonType"] = {
		["Mobile"] = "Sensitive",
		["PC"] = "Toggle",
		["Console"] = "Toggle"
	},
	["Cooldown"] = 16,
	["Callback"] = function(p_u_295, p296)
		-- upvalues: (copy) v_u_21, (copy) v_u_68, (copy) v_u_20, (copy) v_u_10, (copy) v_u_18, (copy) v_u_7, (copy) v_u_4, (copy) v_u_14, (copy) v_u_62, (copy) v_u_3, (copy) v_u_6
		local v297
		if v_u_21 then
			v297 = not p_u_295.State.IsCrystalEquipped
		else
			v297 = p296
		end
		local v_u_298 = p_u_295.Config.Crystal
		if v_u_21 then
			if p_u_295.State.IsCrystalEquipped then
				return "Cancelled"
			end
			p_u_295.State.IsCrystalEquipped = v297
			p_u_295:SetCooldownOf("Crystal", 0)
			p_u_295.State.LastCrystalEquipped = os.clock()
			p_u_295.DisabledAbilities.Axe = true
			v_u_68(("sv_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/sv_CrystalCallback", p_u_295)
			return v297
		end
		if v_u_20 then
			if p296 == "Cancelled" or not v297 then
				return
			end
			p_u_295.State.IsCrystalEquipped = v297
			v_u_10:ToggleLockForAbilityIcon("Axe", "JaneDoeCrystalEquipped", v297)
			v_u_68(("lcl_OnCrystal%*"):format(v297 and "Equipped" or "Unequipped"), "JaneDoe/CrystalEquip", p_u_295)
			if v297 then
				v_u_18(function()
					-- upvalues: (copy) v_u_298, (ref) v_u_10, (copy) p_u_295, (ref) v_u_68, (ref) v_u_7, (ref) v_u_4, (ref) v_u_14, (ref) v_u_62, (ref) v_u_3, (ref) v_u_6
					local v_u_299 = workspace.CurrentCamera
					local v300 = v_u_298.MinChargeTime
					local v301 = v_u_298.MaxChargeTime
					local v_u_302 = 0
					local v303 = 0
					local v304 = v300 / v301
					local v305 = false
					local v306 = os.clock()
					local v_u_307 = v_u_10:CreateSpeedMultiplier(p_u_295.Rig, 1, "JDCrystalCharging")
					local v_u_308 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalChargeFOV")
					local v309 = v_u_68("lcl_createCrystalIndicator", "CrystalPitch", p_u_295)
					local v310 = v_u_7.new()
					v310.FadeInTime = 2
					v310.Frequency = 0.15
					v310.Amplitude = 0.2
					v310.Sustain = true
					v310.PositionInfluence = Vector3.new(0.05, 0.05, 0.05)
					v310.RotationInfluence = Vector3.new(0.1, 0.1, 0.1)
					p_u_295.Maid:GiveTask(v310)
					v310:Start()
					p_u_295.Animations.CrystalThrowCharge:Play()
					local v311 = v_u_298.ChargeUI:Clone()
					local v312 = v311.Bar
					local v313 = v312.Percent
					v311.Parent = p_u_295.Player.PlayerGui.TemporaryUI
					local v_u_314 = v_u_299.CFrame
					v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value, function(p315, p316, _)
						-- upvalues: (ref) v_u_314, (copy) v_u_299, (ref) v_u_302
						v_u_314 = v_u_299.CFrame
						local v317 = v_u_302
						local v318 = math.min(v317, 0.75)
						local v319 = v_u_299
						v319.CFrame = v319.CFrame * (CFrame.new(p315) * CFrame.Angles(p316.X * v318, p316.Y * v318, p316.Z * v318))
					end)
					local v320 = v_u_302
					local v321 = v_u_314
					while p_u_295 and (p_u_295.State and p_u_295.State.IsCrystalEquipped) do
						if os.clock() - v306 > v_u_298.ChannelTime then
							v_u_302 = v320 + v303
							if not v305 then
								v_u_4:Create(v_u_307, TweenInfo.new(0.3), {
									["Value"] = v_u_298.ChargeSpeedMult
								}):Play()
								v305 = true
							end
							local v322 = v_u_302 / v301
							local v323 = math.clamp(v322, 0, 1)
							local v324 = v323 * 100
							v313.Text = ("%*%%"):format((math.floor(v324)))
							v312.ImageColor3 = Color3.new(1, 0, 0):Lerp(Color3.new(0, 1, 0), v323)
							v_u_308.Value = 1 - v323 * 0.04
							local v325 = p_u_295.HeldAbilities
							if v325 then
								v325 = p_u_295.HeldAbilities.Crystal
							end
							if v323 >= 1 and not p_u_295.State.CrystalFullChargeTime then
								p_u_295.State.CrystalFullChargeTime = os.clock()
							end
							local v326 = p_u_295.State.CrystalFullChargeTime and os.clock() - p_u_295.State.CrystalFullChargeTime or 0
							local v327 = v300 < v_u_302 and not v325
							if not v327 then
								if v323 >= 1 then
									v327 = p_u_295.Config.Crystal.MaximumHoldTime <= v326
								else
									v327 = false
								end
							end
							local v328 = v_u_302 / v301
							local v329 = v300 / v301
							v304 = math.clamp(v328, v329, 1)
							if v327 then
								v311:Destroy()
								v_u_10:CreateSpeedMultiplier(p_u_295.Rig, v_u_298.ChargeSpeedMult, "JDCrystalCharging", 1.5, true)
								v_u_14:FireServerConnection(("%*CrystalInput"):format(p_u_295.Player.Name), "REMOTE_EVENT", v304)
								p_u_295.State.CrystalFullChargeTime = nil
								break
							end
							v320 = v_u_302
						end
						local _ = (p_u_295.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position
						local v330
						if p_u_295.Player:GetAttribute("Device") == "Mobile" then
							v330 = p_u_295.Rig.PrimaryPart.CFrame.Position + v_u_299.CFrame.LookVector + v_u_299.CFrame.UpVector / 3
						else
							v330 = v_u_10:GetPlayerMousePosition(p_u_295.Player)
						end
						local v331 = CFrame.lookAt(p_u_295.Rig.PrimaryPart.Position, v330) * CFrame.new(0, 0, -500)
						local v332 = p_u_295.Rig.PrimaryPart
						local v333 = v_u_298.MinSpeed
						local v334 = v_u_298.MaxSpeed
						local v335 = math.lerp(v333, v334, v304)
						local v336 = v332.CFrame
						local v337 = (p_u_295.Rig.Humanoid.HipHeight + v332.Size.Y / 2) / 2
						local v338 = v336 + Vector3.new(0, v337, 0)
						local v339 = (v331.Position - v338.Position).Unit * v335
						local v340 = v_u_298.ProjectileArc
						local v341 = RaycastParams.new()
						v341.RespectCanCollide = true
						v341.CollisionGroup = "Killers"
						v341.FilterType = Enum.RaycastFilterType.Exclude
						v341.FilterDescendantsInstances = workspace.Players:GetDescendants()
						local _, v342, v343, v344, v345 = v_u_62(Vector3.new(0, 1, 0) * -v340, v339, v338.Position, v341)
						if v309 and (v309.AttachmentStart and (v309.AttachmentEnd and v309.Beam)) then
							v309.Beam.CurveSize0 = v342
							v309.Beam.CurveSize1 = v343
							v309.AttachmentStart.CFrame = v309.AttachmentStart.Parent.CFrame:inverse() * v344
							v309.AttachmentEnd.CFrame = v309.AttachmentEnd.Parent.CFrame:inverse() * v345
							v309.Target:PivotTo(v345)
						end
						v303 = v_u_3.Heartbeat:Wait()
						v_u_299.CFrame = v321
					end
					task.delay(0.5, function()
						-- upvalues: (copy) v_u_307, (ref) v_u_4, (ref) v_u_6
						if v_u_307 then
							v_u_4:Create(v_u_307, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
								["Value"] = 1
							}):Play()
							v_u_6:AddItem(v_u_307, 0.5)
						end
					end)
					v_u_68("lcl_destroyCrystalIndicator", "CrystalPitch", p_u_295)
					for _, v346 in p_u_295.Rig.PrimaryPart:GetChildren() do
						if v346:IsA("Sound") and v346.Name == "CrystalWindup" then
							v346:Stop()
							v346:Destroy()
						end
					end
					if typeof(v311) == "Instance" and v311.Parent then
						v311:Destroy()
					end
					if v310 then
						v310:Destroy()
						v_u_299.CFrame = v321
					end
					v_u_4:Create(v_u_308, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["Value"] = 1
					}):Play()
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_308
						if v_u_308 and v_u_308.Parent then
							v_u_308:Destroy()
						end
					end)
					if v304 > 0.75 then
						task.delay(0.75, function()
							-- upvalues: (ref) v_u_10, (ref) p_u_295, (ref) v_u_4
							local v_u_347 = v_u_10:CreateFOVMultiplier(p_u_295.Rig, 1, "JDCrystalThrowBump")
							v_u_4:Create(v_u_347, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								["Value"] = 1.03
							}):Play()
							task.delay(0.08, function()
								-- upvalues: (ref) v_u_4, (copy) v_u_347
								v_u_4:Create(v_u_347, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
									["Value"] = 1
								}):Play()
								task.delay(0.22, function()
									-- upvalues: (ref) v_u_347
									if v_u_347 and v_u_347.Parent then
										v_u_347:Destroy()
									end
								end)
							end)
						end)
					end
					v_u_68("lcl_OnCrystalUnequipped", "JaneDoe/CrystalEquip", p_u_295)
				end)
			end
		end
	end
}
v294.Crystal = v348
v294.Axe = {
	["Name"] = "Hatchet",
	["Icon"] = "rbxassetid://132860556350463",
	["LayoutOrder"] = 2,
	["KeybindType"] = "AltAbility2",
	["Cooldown"] = 35,
	["CurrentRecharge"] = 0,
	["ChargeDuration"] = 0,
	["RechargeInverted"] = true,
	["Callback"] = function(p_u_349, _)
		-- upvalues: (copy) v_u_21, (copy) v_u_78, (copy) v_u_68, (copy) v_u_13, (copy) v_u_10, (copy) v_u_19, (copy) v_u_4, (copy) v_u_6, (copy) v_u_11, (copy) v_u_83, (copy) v_u_15, (copy) v_u_14, (copy) v_u_89, (copy) v_u_73, (copy) v_u_20
		local v_u_350 = p_u_349.Config.Axe
		if v_u_21 then
			p_u_349.AbilitiesDisabled = true
			v_u_78(p_u_349, "Draw")
			task.delay(0.4, function()
				-- upvalues: (ref) v_u_78, (copy) p_u_349
				v_u_78(p_u_349, "Swing")
			end)
			v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, true)
			v_u_13:ApplyStatus(p_u_349.Rig, "Resistance", {
				["Duration"] = v_u_350.Windup,
				["Level"] = 1
			})
			v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.WindupSpeed, "jdaw", v_u_350.Windup)
			v_u_19(v_u_350.Windup, function()
				-- upvalues: (copy) p_u_349, (ref) v_u_10, (copy) v_u_350, (ref) v_u_4, (ref) v_u_6, (ref) v_u_11, (ref) v_u_13, (ref) v_u_78, (ref) v_u_83, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_19
				p_u_349:PCallLocal("OnAxeChargeStart")
				local v_u_351 = false
				local v_u_352 = v_u_10:ApplyVelocity(p_u_349.Rig.PrimaryPart, v_u_350.DashSpeed)
				v_u_4:Create(v_u_352, TweenInfo.new(v_u_350.DashLength), {
					["LineVelocity"] = v_u_352.LineVelocity / 3
				}):Play()
				v_u_6:AddItem(v_u_352, v_u_350.DashLength)
				local v353 = v_u_11
				local v354 = p_u_349.Player
				local v362 = {
					["Size"] = Vector3.new(5, 7, 5),
					["CFrameOffset"] = CFrame.new(0, 0, -2.5),
					["Damage"] = function(p355)
						-- upvalues: (ref) v_u_350
						if p355.Name == "JohnDoe" then
							return v_u_350.DamageWife
						else
							return v_u_350.Damage
						end
					end,
					["Time"] = v_u_350.DashLength,
					["Knockback"] = 0,
					["HitMultiple"] = false,
					["Connections"] = {
						["Hit"] = function(p356)
							-- upvalues: (ref) v_u_13, (ref) v_u_78, (ref) p_u_349, (copy) v_u_352, (ref) v_u_351, (ref) v_u_83, (ref) v_u_350, (ref) v_u_15, (ref) v_u_14, (ref) v_u_89, (ref) v_u_73, (ref) v_u_68, (ref) v_u_10, (ref) v_u_19
							local v357 = v_u_13:PlayerHasStatus(p356, "Resonance")
							v_u_78(p_u_349, v357 and "ResonanceHit" or "DefaultHit")
							p_u_349:PCallLocal("OnAxeHit")
							v_u_352:Destroy()
							v_u_351 = true
							local v358 = 0
							if v357 and not p356:GetAttribute("StunnedDisabled") then
								v358 = v357.Level
								local v359 = v357.Data.StunDurations[v357.Level] - (v_u_83(p_u_349) - 1) * v_u_350.StunStackPenalty * v358
								if v358 == 3 then
									v_u_15:IncrementAchievementProgress(p_u_349.Player, "JaneDoeSuper3")
								end
								local v360 = { "ResonanceStun1", "ResonanceStun2", "ResonanceStun3" }
								if v360[v358] then
									v_u_78(p_u_349, v360[v358], {
										["Parent"] = p356.PrimaryPart
									})
								end
								v_u_13:ApplyStatus(p356, "Stunned", {
									["Duration"] = v359
								})
								v_u_13:RemoveStatus(p356, "Resonance")
								v_u_14:FireAllClientConnection("JaneDoeResonanceUpdate", "REMOTE_EVENT", 0, 0)
								v_u_89(p_u_349, "Offensive", {
									["Money"] = 5
								}, "Hit Killer with Resonance as Jane Doe")
							else
								v_u_73(p356, v_u_350.NoResonanceStatuses)
								v_u_89(p_u_349, "Support", {
									["KillerChance"] = 0.25
								}, "Hit Killer with Hatchet as Jane Doe")
							end
							local v361 = v_u_350.HitRechargeLevels[v358 + 1]
							v_u_68("sv_RestoreCrystalHP", "axe", p_u_349, v361 - v361 * 0.08 * (v_u_83(p_u_349) - 1))
							v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagHit, true)
							v_u_19(v_u_350.EndlagHit, function()
								-- upvalues: (ref) p_u_349
								p_u_349.AbilitiesDisabled = false
							end)
						end,
						["Ended"] = function()
							-- upvalues: (ref) v_u_19, (ref) v_u_68, (ref) p_u_349, (ref) v_u_351, (ref) v_u_10, (ref) v_u_350
							v_u_19(0.3, function()
								-- upvalues: (ref) v_u_68, (ref) p_u_349
								v_u_68("sv_ToggleAxeVisible", "JaneDoe/Axe", p_u_349, false)
							end)
							if not v_u_351 then
								p_u_349:PCallLocal("OnAxeMiss")
								v_u_10:CreateSpeedMultiplier(p_u_349.Rig, v_u_350.EndlagSlowness, "JDEndlagAxe", v_u_350.EndlagMiss, true)
								v_u_19(v_u_350.EndlagMiss, function()
									-- upvalues: (ref) p_u_349
									p_u_349.AbilitiesDisabled = false
								end)
							end
						end
					}
				}
				v353:CreateHitbox(v354, v362)
			end)
		elseif v_u_20 then
			p_u_349.Animations.Axe:Play()
			v_u_10:ToggleSprinting("JaneAxe", false)
		end
	end
}
v1.Abilities = v294
return v1]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.KillerExclusive.Resonance.Source==[========[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Util = require(ReplicatedStorage.Modules.Util)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Actors = require(ReplicatedStorage.Modules.Actors)
local t1 = {
	Data = {
		Duration = 40,
		MaxLevel = 3,
		Stackable = false,
		Description = "Increases stun duration for Jane's Hatchet depending on level.\nWears off once stunned.",
		StunDurations = {
			[1] = 2.5,
			[2] = 3.5,
			[3] = 4.5
		}
	}
}

function t1.Applied(p1) -- line: 24
	-- upvalues: RunService (copy), Debris (copy), Actors (copy), t1 (copy), Util (copy), Statuses (copy)
	if RunService:IsServer() then
		if p1.BellParticles then
			for _, v in pairs(p1.BellParticles) do
				v.Enabled = false
				Debris:AddItem(v, 1.75)
			end

			p1.BellParticles = nil
		end

		p1.BellParticles = {}

		local PrimaryPart = p1.Character.PrimaryPart

		if PrimaryPart and p1.Level == 3 then
			local clone = script.ParticleHolder.Level3.Glow:Clone()

			clone.Parent = PrimaryPart
			table.insert(p1.BellParticles, clone)
		end

		local v13 = script.ParticleHolder:FindFirstChild(`Level{ p1.Level }`)

		for _, child in pairs(p1.Character:GetChildren()) do
			if child:IsA("BasePart") and v13 then
				for _, child2 in (v13:GetChildren()) do
					if not child2:GetAttribute("RootPart") then
						local clone = child2:Clone()

						clone.Parent = child
						table.insert(p1.BellParticles, clone)
					end
				end
			end
		end

		local Applier = p1.Data.Applier
		local v20 = Applier and Actors.CurrentActors[Applier]

		if v20 and v20.ActorName == "JaneDoe" then
			if v20.Behavior and v20.Behavior.sv_ToggleCrystalEnabled then
				v20.Behavior:sv_ToggleCrystalEnabled(v20, "AntiStack", false)
			else
				warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
			end
		end

		p1.Appliers = p1.Appliers or {}
		table.insert(p1.Appliers, Applier)

		if t1.Data.MaxLevel == p1.Level then
			for _, child in (workspace.Players.Killers:GetChildren()) do
				if child == p1.Character or not Util:IsAlive(child) then
					continue
				end

				local v23 = Statuses:PlayerHasStatus(child, "Resonance")

				if not v23 or v23.Level ~= t1.Data.MaxLevel then
					return
				end
			end

			if true then
				for _, v in pairs(Actors.CurrentActors) do
					if v.ActorName == "JaneDoe" then
						if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
							v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", false)
						else
							warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
						end
					end
				end
			end
		end
	end
end
function t1.Removed(p2) -- line: 109
	-- upvalues: RunService (copy), Actors (copy)
	if RunService:IsServer() then
		for _, v in ipairs(p2.Appliers) do
			local v29 = v and Actors.CurrentActors[v]

			if v29 and v29.ActorName == "JaneDoe" then
				if v29.Behavior and v29.Behavior.sv_ToggleCrystalEnabled then
					v29.Behavior:sv_ToggleCrystalEnabled(v29, "AntiStack", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end

		for _, v in pairs(Actors.CurrentActors) do
			if v.ActorName == "JaneDoe" then
				if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
					v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end
	end

	if p2.BellParticles then
		for _, v in pairs(p2.BellParticles) do
			v.Enabled = false
			game.Debris:AddItem(v, 1.75)
		end

		p2.BellParticles = nil
	end
end

return t1

]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.Stunned.Source==[========[
-- FCT lifecycle + UPD immunity timing. Existing combat damage behavior is preserved.
local RunService=game:GetService("RunService")
local Modules=game.ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Util=require(Modules.Util)
local Rules=require(script.Rules)
local Stunned={Data={Duration=6,MaxLevel=1,IsNegative=true,Stackable=false,TimeStackable=false,Hidden=false}}
local function actorFor(status)
 return Actors.CurrentActors[status.Player] or Actors.CurrentActors[status.Character]
end
local function sound(actor,name)
 local id=actor and actor.Config and actor.Config.Sounds and actor.Config.Sounds[name]
 if id and actor.Rig and actor.Rig.PrimaryPart then require(Modules.Sounds):Play(id,{Parent=actor.Rig.PrimaryPart}) end
end
local function cancelOverride(status)
 local thread=status.UnstunThread;status.UnstunThread=nil
 if thread and thread~=coroutine.running() then pcall(task.cancel,thread) end
end
function Stunned.Applied(status)
 if RunService:IsClient() then
  local actor=actorFor(status)
  local animation=actor and actor.Animations and actor.Animations.Stunned
  local behavior=actor and actor.Behavior
  if behavior then
   local callback=status.Data.StunDuration and type(animation)=="table" and animation.Cancel and behavior.OnStunnedEnd or behavior.OnStunned
   if callback then callback(behavior,actor,status.Data.StunDuration) end
  end
  if animation then
   if typeof(animation)=="table" then
    if status.Data.StunDuration and animation.Cancel then animation.Cancel:Play(0)
    else
     if animation.Start then animation.Start:Play(0) end
     if animation.Loop then animation.Loop:Play(0) end
     status.StunnedAnims=animation
    end
   else animation:Play(0) end
  end
  if not status.SpeedMultiplier then status.SpeedMultiplier=Util:CreateSpeedMultiplier(status.Player,0,"Stunned") end
  return
 end
 local character=status.Character
 if character.Parent and character.Parent.Name=="Killers"then
  local serial=(character:GetAttribute("FBStunSerial")or 0)+1
  character:SetAttribute("FBStunSerial",serial)
  Util:GiveInvincible(character,"FBStunned")
 end
 local actor=actorFor(status)
 -- Capture before Stunned attribute observers cancel the casting ability and clear its override.
 local override=actor and actor.Config and tonumber(actor.Config.StunDuration)
 if actor and actor.Behavior.GetStunOverride then override=actor.Behavior:GetStunOverride(actor) end
 if override and override>0 then status.Data.StunDuration=override end
 Util:GiveStackableAttribute(character,"StunnedDisabled","StunPort")
 character:SetAttribute("Stunned",true)
 if not actor then return end
 actor:DisableAbilities("Stunned",true)
 if actor.Behavior.OnStunned then actor.Behavior:OnStunned(actor,status.Data.StunDuration) end
 require(Modules.Sounds):PlayVoiceline(actor,"Stunned")
 sound(actor,"Stunned")
 override=override or (not actor.Behavior.GetStunOverride and tonumber(actor.Config.StunDuration) or nil)
 if override and override>0 then
  cancelOverride(status)
  status.UnstunThread=task.delay(override,function()
   status.UnstunThread=nil
   if not character.Parent or not character:GetAttribute("Stunned") then return end
   local statuses=require(Modules.Statuses)
   statuses:RemoveStatus(status.Player,"Stunned")
   local handled=actor.Behavior.OnUnstoppableBoost and actor.Behavior:OnUnstoppableBoost(actor)
   if not handled and not statuses:PlayerHasStatus(status.Player,"Speed") then statuses:ApplyStatus(status.Player,"Speed",{Level=1,Duration=3+Rules.CountSentinels(Actors.CurrentActors)}) end
   sound(actor,"StunEnded")
   if actor.Behavior.OnStunnedEnd then actor.Behavior:OnStunnedEnd(actor) end
  end)
  status.Data.StunDuration=override
 end
end
function Stunned.Removed(status)
 cancelOverride(status)
 if status.SpeedMultiplier then
  local multiplier=status.SpeedMultiplier;status.SpeedMultiplier=nil
  task.delay(status.StunnedAnims and status.StunnedAnims.End and .6 or .25,function()
   if multiplier.Parent then
    game.TweenService:Create(multiplier,TweenInfo.new(.75),{Value=1}):Play()
    game.Debris:AddItem(multiplier,.75)
   end
  end)
 end
 if status.StunnedAnims then
  for _,name in {"Start","Loop"} do if status.StunnedAnims[name] then status.StunnedAnims[name]:Stop() end end
  if status.StunnedAnims.End then status.StunnedAnims.End:Play() end
  status.StunnedAnims=nil
 end
 if RunService:IsServer() then
  local character=status.Character
  character:SetAttribute("Stunned",nil)
  if character.Parent and character.Parent.Name=="Killers"then
   local serial=character:GetAttribute("FBStunSerial")
   task.delay(1,function()
    if character.Parent and not character:GetAttribute("Stunned")and character:GetAttribute("FBStunSerial")==serial then Util:RemoveInvincible(character,"FBStunned")end
   end)
  end
  local duration=Rules.Duration(Rules.CountSentinels(Actors.CurrentActors),status.Data.ResonanceDuration)
  -- Replacing this named source cancels the old timer; unrelated immunity sources survive expiry.
  local humanoid=character:FindFirstChildOfClass("Humanoid")
  if character.Parent and humanoid and humanoid.Health>0 then Util:GiveStackableAttribute(character,"StunnedDisabled","StunPort",duration)
  else Util:RemoveStackableAttribute(character,"StunnedDisabled","StunPort") end
  local actor=actorFor(status)
  if actor then actor:DisableAbilities("Stunned",false) end
 end
end
function Stunned.Heartbeat() end
return Stunned
]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.SurvivorExclusive.Subspaced.Source==[========[
local tweenInfo = TweenInfo.new(1)
local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 3,
		Stackable = false,
		Description = "Applies a pink tint to your screen with high contrast & disorients your screen if inflicted with Subspaced II or greater.\nEvery level of this status intensifies the effect, capping at Subspaced III.\nAlso makes you unable to hear chase & terror radius themes."
	}
}
local t2 = {
	[1] = {
		Default = {
			Brightness = 0.275,
			Contrast = 1,
			Saturation = -0.25
		},
		Epilepsy = {
			Brightness = 0.25,
			Contrast = 1,
			Saturation = -0.25
		}
	},
	[2] = {
		Default = {
			Brightness = 0.55,
			Contrast = 0.8,
			Saturation = -0.5
		},
		Epilepsy = {
			Brightness = 0.15,
			Contrast = 0.9,
			Saturation = -0.5
		}
	},
	[3] = {
		Default = {
			Brightness = 0.825,
			Contrast = 0.6,
			Saturation = -0.75
		},
		Epilepsy = {
			Brightness = 0.05,
			Contrast = 0.8,
			Saturation = -0.75
		}
	}
}

local function toggleChaseThemes(p1) -- line: 52
	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", not p1)
		end
	end
end

function t1.Applied(p2) -- line: 62
	-- upvalues: t2 (copy), tweenInfo (copy)
	if game["Run Service"]:IsClient() and (not p2.Blur or not p2.ColorCorrection) then
		if not p2.Blur or not p2.ColorCorrection then
			for _, child in pairs(game.Lighting:GetChildren()) do
				if child.ClassName:find("Effect") and not child:GetAttribute("originalVal") and not child.Name:find("SubspaceVFX") then
					child:SetAttribute("originalVal", child.Enabled)
					child.Enabled = false
				end
			end

			p2.Blur = Instance.new("BlurEffect")
			p2.Blur.Name = "SubspaceVFXBlur"
			p2.Blur.Size = 0
			p2.Blur.Parent = game.Lighting
			p2.ColorCorrection = Instance.new("ColorCorrectionEffect")
			p2.ColorCorrection.Name = "SubspaceVFXColorCorrection"
			p2.ColorCorrection:SetAttribute("IgnoredByInjuredSaturation", true)
			p2.ColorCorrection.Parent = game.Lighting
		end

		local SettingValue = require(game.ReplicatedStorage.Modules.Util):GetSettingValue("EpilepsyMode")
		local v11 = not SettingValue and "Default" or "Epilepsy"
		local v12 = t2[p2.Level] or t2[3]
		local v13 = v12[v11] or v12.Default

		p2.__highlights = {}
		p2.__connections = {}
		table.insert(p2.__connections, workspace.DescendantAdded:Connect(function(descendant) -- line: 91
			-- upvalues: p2 (copy)
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				descendant.FillTransparency = 1
				descendant.OutlineTransparency = 1
			end
		end))

		for _, descendant in (workspace:GetDescendants()) do
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				game.TweenService:Create(descendant, tweenInfo, {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()
			end
		end

		game.TweenService:Create(p2.Blur, TweenInfo.new(0.5), {
			Size = SettingValue and 2.5 * p2.Level or 4 * p2.Level
		}):Play()
		game.TweenService:Create(p2.ColorCorrection, TweenInfo.new(0.25), {
			Brightness = v13.Brightness,
			Contrast = v13.Contrast,
			Saturation = v13.Saturation,
			TintColor = SettingValue and Color3.new(1, 1, 1) or Color3.new(1, 0.6, 1)
		}):Play()

		if p2.Level > 1 then
			local u16 = math.clamp(p2.Level * 80, 85, not SettingValue and 500 or 250)
			local Unit = Vector3.new(math.random(-40, 40), math.random(-20, 20), math.random(-0, 0)).Unit

			task.spawn(function() -- line: 119
				-- upvalues: p2 (copy), Unit (copy), u16 (ref)
				local n1 = 0.016

				while p2.Blur and p2.Blur.Parent do
					local CurrentCamera = workspace.CurrentCamera

					CurrentCamera.CFrame = CurrentCamera.CFrame * CFrame.Angles(math.rad(Unit.X * u16 * n1), math.rad(Unit.Y * u16 * n1), (math.rad(Unit.Z * u16 * n1)))
					u16 -= u16 * n1 * 1.25
					n1 = task.wait()
				end
			end)
		end
	end

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", true)
		end
	end
end
function t1.Removed(p3) -- line: 133
	-- upvalues: tweenInfo (copy)
	if game["Run Service"]:IsServer() then
		return
	end

	for _, v in pairs({
		p3.Blur,
		p3.ColorCorrection
	}) do
		if v:IsA("BlurEffect") then
			game.TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = 0
			}):Play()
		elseif v:IsA("ColorCorrectionEffect") then
			game.TweenService:Create(v, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Brightness = 0,
				Contrast = 0,
				Saturation = 0,
				TintColor = Color3.new(1, 1, 1)
			}):Play()
		end

		game.Debris:AddItem(v, 1)
	end

	for _, child in pairs(game.Lighting:GetChildren()) do
		if child:GetAttribute("originalVal") then
			child.Enabled = child:GetAttribute("originalVal")
			child:SetAttribute("originalVal", nil)
		end
	end

	for v24, v25 in p3.__highlights or {} do
		if v24 and v24.Parent then
			game.TweenService:Create(v24, tweenInfo, {
				FillTransparency = v25.Fill,
				OutlineTransparency = v25.Outline
			}):Play()
			p3.__highlights[v24] = nil
		end
	end

	for _, v27 in p3.__connections or {} do
		v27:Disconnect()
	end

	p3.Blur = nil
	p3.ColorCorrection = nil

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", false)
		end
	end
end

return t1

]========])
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
 rig:SetAttribute("N7CloneEndsAt",deadline)
 local done=false
 local connections={}
 local function clear()
  if done then return end
  done=true
  for _,connection in connections do connection:Disconnect()end
  if rig.Parent and rig:GetAttribute("N7CloneEndsAt")==deadline then rig:SetAttribute("N7CloneEndsAt",nil)end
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
    cloneLabel.AnchorPoint=Vector2.new(.5,1);cloneLabel.Position=UDim2.fromScale(.5,-.05);cloneLabel.Size=UDim2.new(1,0,0,18);cloneLabel.Parent=button
   end
   cloneLabel.Visible=true;cloneLabel.Text=string.format("%.1fs",left)
  elseif cloneLabel then cloneLabel.Visible=false end
 end))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,ui.Destroying:Connect(cleanup))
 return cleanup
end
return Support
]========])
setup();game.ServerStorage.Assets.Survivors.JaneDoe.Behavior.Source="edited";assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.JaneBalance)
print("PASS installer: eight actual Source targets, repeat run, expected output equality, mismatch rejection and rollback")
