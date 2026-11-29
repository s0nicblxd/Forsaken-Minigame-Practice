-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_select_0 = select;
local function v6(v1, v2, ...)
    local v3, v4 = {
        ...
    }, l_select_0("#", ...);
    for v5 = v2, v2 + v4 - 1 do
        v1[v5] = v3[v5 - v2 + 1];
    end;
end;
local v7 = {
    DisplayName = "1x1x1x1", 
    Quote = "\"Then, in a footnote, <font color=\"rgb(200,200,0)\">he</font> mentions the evil 1x1x1x1.\"", 
    Credits = "By: AndrewDotWeb, nickelj and vladosikos17", 
	RenderImage = "rbxassetid://81142920821937", 
    Price = 1250, 
    Health = 150, 
    Speed = 8.5, 
    HighlightDisabled = false, 
    HighlightProperties = {
        FillColor = Color3.fromRGB(74, 74, 74), 
        OutlineColor = Color3.new(), 
        FillTransparency = 15, 
        OutlineTransparency = 0.95
    }, 
    SprintSpeed = 27.25, 
    StaminaLoss = 9.5, 
    StaminaGain = 21, 
    MaxStamina = 110, 
    Relations = {
        "Shedletsky"
    }, 
    LastManStandingEmotionalData = {
        ThemeID = "rbxassetid://115884097233860", 
        ThemeProperties = {
            Volume = 0.5
        }, 
        RoundTime = 91
    }, 
    IntroHeadTemplate = script.ShedletskyHead, 
    ELMSLighting = script.ELMSLighting, 
    OutroVFXFolder = script.OutroVFX, 
    SlashDamage = 20, 
    SlashWindup = 0.4, 
    SlashLinger = 0.25, 
    SlashPoisonLevel = 1, 
    SlashPoisonDuration = 5, 
    SlashGlitchLevel = 1, 
    SlashGlitchDuration = 5, 
    SlashCooldown = 1.75, 
    MassInfectionCooldown = 17, 
    MassInfectionSlashDamage = 20,
    MassInfectionWindup = 1.5,
    MassInfectionWindupSoundRange = 240,
    MassInfectionHitEffects = {{"Speed", {Level = 2, Duration = 1.5}}}, 
    MassInfectionSpeedMultDist = NumberRange.new(0, 40), 
    MassInfectionSpeedMult = NumberRange.new(1.1, 1.25), 
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 4
            }
        }, 
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
    MassInfectionShockwaveVignette = script.MainVignette, 
    MassInfectionShockwaveSpeed = 125, 
    MassInfectionShockwaveLunge = 42, 
    MassInfectionShockwaveLifetime = 1.5, 
    MassInfectionShockwaveDamage = 18, 
    MassInfectionShockwaveBonusDamage = 10, 
    MassInfectionShockwaveEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 5, 
                Duration = 3
            }
        }, 
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 6
            }
        }
    }, 
    MassInfectionShockwaveAuraDuration = 12, 
    ShockwaveTemplate = script.Shockwave, 
    EntanglementCooldown = 18, 
    EntanglementSpeed = 150, 
    EntanglementLifetime = 1, 
    EntanglementDamage = 10,
    EntanglementMinStunDuration = 0.5,
    EntanglementMaxStunDuration = 0.75,
    EntanglementMaxStunDistance = 75,
    EntanglementGlitchedPullMultiplier = 1.75, 
    EntanglementPullFactor = 20.46, 
    EntangelmentInFrontOffset = 2.5, 
    EntanglementMaxPullDistance = 15, 
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
            }
        }
    }, 
    EntanglementHelplessDuration = 5, 
    EntanglementAuraDuration = 12, 
    EntanglementSurvivorSpeedBuffDuration = 1.25, 
    EntanglementKillerSpeedBuffDuration = 3, 
    EntanglementPopupCount = 9, 
    SwordsTemplate = script.Swords, 
    PopupsFolder = script.Popups, 
    UnstableEyeVignette = script.UnstableEyeVignette, 
    UnstableEyeCooldown = 25, 
    UnstableEyeEffects = {
        {
            "Speed", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 1
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 7
            }
        }
    }, 
    UnstableEyeAuraDuration = 8, 
    RejuvenateEndlag = 2.85, 
    RejuvenateTheRottenCooldown = 30, 
    ZombieHealth = 25, 
    ZombieWalkSpeed = 6, 
    ZombieSprintSpeed = 17.5, 
    ZombieAttackCooldown = 3, 
    ZombieAttackDamage = 1, 
    ZombieAttackEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 8
            }
        }, 
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 8
            }
        }
    }, 
    ZombieRevealTime = 8, 
    ZombieAttackRange = 5, 
    ZombieTargetRange = 20, 
    ZombieLoseFocusRange = 30, 
    ZombieKillSpeedLevel = 1, 
    ZombieKillSpeedDuration = 7, 
    ZombieTemplate = script.Zombie, 
    ZombieAnimations = {
        Idle = "rbxassetid://107322386562373", 
        Walk = "rbxassetid://109103979782651", 
        Run = "rbxassetid://84220303412562", 
        Attack = "rbxassetid://90053735582445", 
        Summon = "rbxassetid://118819959181666"
    }, 
    IntroLighting = script.IntroLighting, 
    OutroLighting = script.OutroLighting, 
    Animations = {
        Idle = "rbxassetid://135745435086311", 
        Walk = "rbxassetid://81658359365000", 
        Run = "rbxassetid://75439241996265", 
        InjuredIdle = "rbxassetid://135745435086311", 
        InjuredWalk = "rbxassetid://81658359365000", 
        InjuredRun = "rbxassetid://75439241996265", 
        Introduction = {
            KillerRig = "rbxassetid://93960479199870", 
            CameraRig = "rbxassetid://121768559140752"
        }, 
        Execution = {
            KillerRig = "rbxassetid://89506725482304", 
            PlayerRig = "rbxassetid://122173941512699"
        }, 
        ExecutionShedletsky = {
            KillerRig = "rbxassetid://123554065907982", 
            PlayerRig = "rbxassetid://75748533548667"
        }, 
        BetterIdle = "rbxassetid://135745435086311", 
        BetterWalk = "rbxassetid://123259864546616", 
        BetterRun = "rbxassetid://96871494331649", 
        Slash = "rbxassetid://106962356450003", 
        Entanglement = "rbxassetid://133169584059723", 
        UnstableEye = "rbxassetid://105205291335403", 
        RejuvenateTheRotten = "rbxassetid://138470236544860", 
        MassInfection = "rbxassetid://127155868891748", 
        Stunned = {
            Start = "rbxassetid://135281579669435", 
            Loop = "rbxassetid://89404684166734", 
            End = "rbxassetid://90342231968261"
        }, 
        Victory = {
            KillerRig = "rbxassetid://129505155421646", 
            CameraRig = "rbxassetid://93894336913006", 
            ShedletskyRig = "rbxassetid://101856884392716"
        }
    }, 
    Sounds = {
        Ambience = "rbxassetid://135626822769942", 
        Footsteps = {
            "rbxassetid://102841463330362", 
            "rbxassetid://75158876617166", 
            "rbxassetid://73186347415862"
        }, 
        TerrorRadiusThemes = {
            [60] = {
                ID = "rbxassetid://114451626488943", 
                BPM = 81
            }, 
            [40] = {
                ID = "rbxassetid://122840570072160", 
                BPM = 81
            }, 
            [20] = {
                ID = "rbxassetid://81907598726427", 
                BPM = 81
            }, 
            [6] = {
                ID = "rbxassetid://76405677281653", 
                BPM = 81, 
                Chase = true
            }
        }, 
        EntanglementActivate = "rbxassetid://123358742970925", 
        EntanglementProjectile = "rbxassetid://97706186297652", 
        EntanglementHit = "rbxassetid://81230439069906", 
        EntanglementJumpscare = "", 
        EntanglementPopup = "rbxassetid://94668461458592", 
        UnstableEyeActivate = "rbxassetid://98243885458303", 
        UnstableEyeMode = "rbxassetid://87075514924614", 
        RejuvenateTheRottenActivate = "rbxassetid://72018700784402", 
        RejuvenateTheRottenRevive = "rbxassetid://75781371200025", 
        RejuvenateTheRottenMinionIdle = "rbxassetid://102603935967246", 
        RejuvenateTheRottenMinionHit = "rbxassetid://81691453800194", 
        MassInfectionActivate = "rbxassetid://132331977491979", 
        MassInfectionProjectile = "rbxassetid://129309186690368", 
        Chains = "rbxassetid://70845653728841", 
        Stunned = {
            Start = "rbxassetid://127973471950318", 
            End = "rbxassetid://91701352272641"
        }, 
        Execution = "rbxassetid://88079488176845", 
        ExecutionShedletsky = "rbxassetid://78889935571145", 
        Swing = "rbxassetid://91138753627152", 
        Hit = "rbxassetid://91281745334257", 
        Introduction = "rbxassetid://96587148000704", 
        VictoryTheme = "rbxassetid://137732745449821"
    }
};
local function _(v8) --[[ Line: 242 ]] --[[ Name: statusLvl ]]
    return require(game.ReplicatedStorage.Modules.Util):IntToRoman(v8);
end;
local v10 = {};
local v11 = {
    Separator = "GENERAL INFO"
};
local v12 = {
    Header = "1x1x1x1", 
    Text = "The physical manifestation of pure malice, hatred, and negativity himself; the one who despises no one else more than the former admin, Shedletsky. With the daemonshank in his hands, he can summon beings of rot from the deceased, as well as target survivors from afar, poisoning them in the process.\n"
};
local v13 = {
    Header = "STATS", 
    Text = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\133\226\152\134\n" .. ("Health: %*\n"):format(v7.Health) .. ("Regular Speed: %*\n"):format(v7.Speed) .. ("Sprinting Speed: %*\n"):format(v7.SprintSpeed) .. ("Max Stamina: %*\n"):format(v7.MaxStamina) .. ("Stamina Loss per sec: %*\n"):format(v7.StaminaLoss) .. ("Stamina Gain per sec: %*\n"):format(v7.StaminaGain) .. "Terror Radius: 60 studs\n"
};
local v14 = {
    Separator = "ABILITIES"
};
local v15 = {
    Header = "SLASH", 
    Quote = "\"Turns out they fixed nothing but the floating plates and jump pads, and the exploits in this game are insane.\" - Concerned SFOTH Player"
};
local v16 = ("Cooldown: %*s\n"):format(v7.SlashCooldown);
local v17 = ("Damage: %*\n"):format(v7.SlashDamage);
local v18 = ("Windup: %*s\n"):format(v7.SlashWindup);
local v19 = ("Linger: %*s\n"):format(v7.SlashLinger);
local v20 = "Length: 7.5 studs\n";
local v21 = "<font color=\"rgb(50,225,50)\">1x1x1x1</font> swings his sword infront of him.\n";
local v22 = "Inflicts <b>Glitched %*</b> for %*s and <b>Poisoned %*</b> for %*s.\n";
local l_SlashGlitchLevel_0 = v7.SlashGlitchLevel;
local v24 = require(game.ReplicatedStorage.Modules.Util):IntToRoman(l_SlashGlitchLevel_0);
l_SlashGlitchLevel_0 = v7.SlashGlitchDuration;
local l_SlashPoisonLevel_0 = v7.SlashPoisonLevel;
v15.Text = v16 .. v17 .. v18 .. v19 .. v20 .. v21 .. v22:format(v24, l_SlashGlitchLevel_0, require(game.ReplicatedStorage.Modules.Util):IntToRoman(l_SlashPoisonLevel_0), v7.SlashPoisonDuration);
local v26 = {
    Header = "MASS INFECTION", 
    Quote = "\"Blame \226\150\136\226\150\136\226\150\136\226\150\136.\" - Roblox Admin", 
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Projectile damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "After a 1.5s windup, slash nearby targets for 20 damage and release a shockwave travelling at 125 studs per second. The shockwave applies Poisoned I for 4s and Glitched I for 5s; hitting a target grants Speed II for 1.5s. Close-range hits apply Poisoned V for 3s and Glitched II for 6s. Targets already afflicted with Glitched take 10 bonus projectile damage. The windup can be heard within 240 studs.\n"
};
v16 = {
    Header = "ENTANGLEMENT", 
    Quote = "\"I joined him in Crossroads, and it started raining heads saying things along the lines of \"He's coming back!\" and \"1x1x1x1 is coming for you!\" and the likes.\" - Roblox Admin", 
    Text = ("Cooldown: %*s\n"):format(v7.EntanglementCooldown) .. ("Damage: %*\n"):format(v7.EntanglementDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.EntanglementLifetime) .. ("Following a windup of 0.75s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> throws his two swords forwards at a speed of %* studs per second.\n"):format(v7.EntanglementSpeed) .. "Upon hitting a survivor, they will be immobilized for 0.5s at point-blank range, scaling linearly to 0.75s at 75 studs or farther and popups will appear on their screen.\n" .. "Additionally, hit survivors are slightly pulled towards <font color=\"rgb(50,225,50)\">1x1x1x1</font> and are inflicted with <b>Glitched I</b> and <b>Helpless I</b> for 5s.\n" .. "The strength of the pull is increased by 75% if <b>ENTANGLEMENT</b> hits a survivor already inflicted with <b>Glitched</b>.\n" .. ("Survivors hit by <b>ENTANGLEMENT</b> have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s.\n"):format(v7.EntanglementAuraDuration)
};
v17 = {
    Header = "UNSTABLE EYE", 
    Quote = "<b>\"I see you.\"</b>", 
    Text = ("Cooldown: %*s\n"):format(v7.UnstableEyeCooldown) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> digs into his glaring red eye and tears at it, inflicting himself with multiple buffs & debuffs afterwards.\n" .. ("Reveals the auras of all living players to you for %*s while also applying <b>Speed II</b> for 1s and <b>Blindness II</b> for 7s.\n"):format(v7.UnstableEyeAuraDuration) .. "The aura reveal of this ability displays the amount of health the revealed player has upon use, starting at green for full health and scaling down to red at very low health.\n" .. "This ability is able to be heard by every survivor when used regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "This ability starts on a 12.5s cooldown at the beginning of the game.\n"
};
v18 = {
    Header = "REJUVENATE THE ROTTEN", 
    Quote = "\"He sent me a message, telling me he had something to demonstrate.\" - Roblox Admin"
};
v20 = ("Cooldown: %*s\n"):format(v7.RejuvenateTheRottenCooldown);
v21 = "<font color=\"rgb(50,225,50)\">1x1x1x1</font> forces his swords into himself and pulls them out, resurrecting any players that he killed in the form of rotten zombies that serve him.\n";
local v27 = ("Summoned zombies wander aimlessly upon spawning and target players that are within a %* stud distance from them. They lose focus on their target if the distance between them & the target exceeds a distance of %* studs.\n"):format(v7.ZombieTargetRange, v7.ZombieLoseFocusRange);
v22 = ("Summoned zombies have %* Health.\n"):format(v7.ZombieHealth);
local v28 = ("If a summoned zombie manages to hit a survivor, they will be inflicted with <b>Poison I, Glitched I, and have their aura revealed</b> for %*s.\n"):format(v7.ZombieRevealTime);
v24 = "Summoned zombies are only able to kill survivors if they are already inflicted with <b>Glitched</b> when being hit by a zombie.\n";
local v29 = "Although the zombies are loyal to <font color=\"rgb(50,225,50)\">1x1x1x1</font>, <font color=\"rgb(50,225,50)\">1x1x1x1</font> can kill them to gain <b>Speed %*</b> for %*s. <b>MASS INFECTION</b> can also damage and kill them.\n";
local l_ZombieKillSpeedLevel_0 = v7.ZombieKillSpeedLevel;
v18.Text = v20 .. v21 .. v27 .. v22 .. v28 .. v24 .. v29:format(require(game.ReplicatedStorage.Modules.Util):IntToRoman(l_ZombieKillSpeedLevel_0), v7.ZombieKillSpeedDuration) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> is unable to ressurect players that he has already resurrected with a previous use of the ability.\n" .. "This ability starts off with 0 charges and a charge is given on kill. Max of 1 charge.\n";
v6(v10, 1, v11, v12, v13, v14, v15, v26, v16, v17, v18);
v7.Information = v10;
return v7;