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
return v1