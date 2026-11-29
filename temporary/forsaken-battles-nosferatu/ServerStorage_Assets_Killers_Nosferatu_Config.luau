-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {
    DisplayName = "Nosferatu", 
    Quote = "Who was flickering the lights bruhhhh", 
    Description = "Tonight, the Nosferatu shall feast!", 
    Credits = "Sayso_1230, ffPrankster. SoyS3BASTIAN, & FallenParadigm", 
    RenderImage = "rbxassetid://78365111323543", 
    Price = 1922, 
    Health = 150, 
    Speed = 7.5, 
    SprintSpeed = 27.5, 
    StaminaLoss = 9.5, 
    StaminaGain = 21, 
    MaxStamina = 110, 
    Slash = {
        Damage = 24, 
        Windup = 0.3, 
        Linger = 0.3, 
        Endlag = 0.5
    }, 
    Uppercut = {
        Windup = 0.8333333333333334, 
        InitialDamage = 15, 
        KickDamage = 25, 
        ProjectileSpeed = 330, 
        ProjectileLifetime = 0.3333333333333333, 
        WeakDamage = 3, 
        WeakDistance = 24, 
        PullWindup = 1, 
        Endlag = 0.5, 
        LingeringInvincibility = 1.5, 
        BasePullSpeed = 16, 
        FailPullSpeed = 40, 
        KickKnockback = 90, 
        QTEFrame = script.QTE, 
        CutsceneSelfStatuses = {
            Helpless = {
                Duration = 2, BypassInvincibility = true
            }, 
            Slowness = {
                Level = 2, 
                Duration = 1, BypassInvincibility = true
            }
        }
    }, 
    Spire = {
        Windup = 0.75, 
        Duration = 1.25, 
        Speed = 15, 
        Delay = 0.55, 
        TurnControl = 10, 
        ExplosionGap = 3.3, 
        ExplosionDamage = 10, 
        ExplosionRadius = 17.5, 
        Endlag = 0.8, 
        PuddleLifetime = 12,
        PuddleStatusDuration = 7.5, 
        BeamTemplate = script.Beam
    }, 
    Ascent = {
        InitialCooldown = 10, 
        Windup = 0.65, 
        Length = 0.35, 
        Speed = 45, 
        Force = 100000, 
        Gravity = 0.8, 
        CanTurn = false, 
        Endlag = 0.2
    }, 
    AscentFlight = {
        Speed = 6.5, 
        Force = 100000, 
        FlapForce = 30, 
        Acceleration = 1600, 
        AuraDuration = 10, 
        Duration = 10, 
        Endlag = 1, 
        GroundSlowness = 0.35,
        ExitStatuses = {
            Slowness = {Level = 3, Duration = 4, BypassInvincibility = true},
            Helpless = {Level = 1, Duration = 4, BypassInvincibility = true}
        }
    }, 
    AscentBite = {
        MinDamage = 10, 
        MaxDamage = 35, 
        RampupTime = 0.55, 
        Windup = 0.6, 
        Speed = 100, 
        TurnSpeed = 4, 
        EndlagMiss = 1, 
        EndlagHit = 2, 
        Knockback = 100, 
        MissedStatuses = {
            Slowness = {
                Level = 3, 
                Duration = 3, BypassInvincibility = true
            }, 
            Helpless = {
                Level = 1, 
                Duration = 3, BypassInvincibility = true
            }
        }
    }, 
    Bats = {
        Damage = 5, 
        Windup = 0.23, 
        Endlag = 0.4,
        RedirectSpeedMultiplier = 4,
        ThrowAnimationSpeed = 1.52, 
        Statuses = {
            Creatures = {
                Duration = 10, 
                Level = 1
            }, 
            Oblivious = {
                Duration = 10, 
                Level = 1
            }
        }, 
        SelfStatuses = {
            Undetectable = {
                Duration = 10
            }, 
            Invisibility = {
                Level = 5, 
                Duration = 10
            }
        }, 
        AuraDuration = 10, 
        HitboxScalar = 5.75, 
        ProjectileSpeed = 30, 
        ProjectileTemplate = script.Bats
    }, 
    DiveWarningLight = script.WarningLight, 
    DiveIndicatorVFX = script.DiveIndicator, 
    FlightUI = script.FlightTimeRemaining, 
    OutroDummy = script.OutroDummy, 
    CustomBatRig = nil, 
    CustomBatRigAnimations = nil, 
    CataclysmTrailFolder = script:FindFirstChild("CataclysmTrail"), 
    CataclysmExplode = script:FindFirstChild("CataclysmExplode"), 
    BatTransform = script.BatTransform, 
    PuddleRootTemplate = script.PuddleRootTemplate, 
    Animations = {
        Idle = "rbxassetid://87054432563363", 
		Walk = "rbxassetid://135170067690107", 
		Run = "rbxassetid://136964729567739", 
        InjuredIdle = "rbxassetid://87054432563363", 
        InjuredWalk = "rbxassetid://106337122598762", 
        InjuredRun = "rbxassetid://125297210990301", 
        Introduction = {
            KillerRig = "rbxassetid://79815223955052", 
            CameraRig = "rbxassetid://120956342575344"
        }, 
        Victory = {
            KillerRig = "rbxassetid://71364247758658", 
            CameraRig = "rbxassetid://126211675178581"
        }, 
        Execution = {
            KillerRig = "rbxassetid://94158773682837", 
            PlayerRig = "rbxassetid://114444075203501"
        }, 
        Stunned = {
            Start = "rbxassetid://138474321654804", 
            Loop = "rbxassetid://126224265341101", 
            End = "rbxassetid://138150308022278"
        }, 
        Slash = "rbxassetid://130820395188443", 
        SlashAir = "rbxassetid://119402009203415", 
        Uppercut = "rbxassetid://97390556709229", 
        UppercutPullingLoop = "rbxassetid://117886710872156", 
        UppercutWinner = "rbxassetid://101571012870174", 
        SpireStart = "rbxassetid://91943940255615", 
        SpireLoop = "rbxassetid://83854949028341", 
        SpireEnd = "rbxassetid://110079180980230", 
        BatAirLoop = "rbxassetid://92413920479121", 
        BatFloorLoop = "rbxassetid://133226832809697", 
        BatStart = "rbxassetid://81987318418681", 
        BatBiteWindup = "rbxassetid://85991753851392", 
        BatBiteWarning = "rbxassetid://75233844730127", 
        BatBiteLoop = "rbxassetid://107688773049733", 
        BatBiteCutscene = {
            Killer = "rbxassetid://103802700061708", 
            Victim = "rbxassetid://105888700377444"
        }, 
        BatsThrow = "rbxassetid://71099121706286", 
        Ascent = "rbxassetid://103186449361950"
    }, 
    Sounds = {
        Ambience = "rbxassetid://104196715793537", 
        Footsteps = {
            "rbxassetid://0", 
            "rbxassetid://0"
        }, 
        TerrorRadiusThemes = {
            [60] = {
                ID = "rbxassetid://79368350590028", 
                BPM = 73
            }, 
            [45] = {
                ID = "rbxassetid://112172740581825", 
                BPM = 73
            }, 
            [20] = {
                ID = "rbxassetid://132072387842237", 
                BPM = 73
            }, 
            [10] = {
                ID = "rbxassetid://115451433622488", 
                BPM = 73, 
                Chase = true
            }
        }, 
        Stunned = "rbxassetid://124019003848857", 
        Introduction = "rbxassetid://120322466052873", 
        VictoryTheme = {
            ID = "rbxassetid://70765893019149", 
            Properties = {
                Volume = 1.45, 
                Looped = false
            }
        }, 
        Execution = "rbxassetid://119013678487175", 
        Hit = "rbxassetid://70789305627641", 
        SlashGround = "rbxassetid://120352523321400", 
        UppercutWindup = "rbxassetid://73363353512965", 
        UppercutCaught = {
            SoundId = "rbxassetid://140194172008986", 
            Volume = 0.55
        }, 
        UppercutMiss = "rbxassetid://133072471020257", 
        UppercutReelLoop = "rbxassetid://138948147339623", 
        UppercutEscape = "rbxassetid://118313228757371", 
        UppercutBreak = "rbxassetid://139535470409055", 
        UppercutCutscene = "rbxassetid://140139514810063", 
        SpireStart = "rbxassetid://89041489037592", 
        SpireLoop = "rbxassetid://91813864459848", 
        SpireExplode = {
            "rbxassetid://115682564643195", 
            "rbxassetid://130719628501628", 
            "rbxassetid://87429416208470"
        }, 
        SpireEnd = "rbxassetid://132192074993325", 
        AscentStart = "rbxassetid://114174515762740", 
        AscentTransform = "rbxassetid://98939868017099", 
        AscentFlyLoop = "rbxassetid://87064293962964", 
        AscentWingFlap = {
            "rbxassetid://77635194855200", 
            "rbxassetid://109098627756396", 
            "rbxassetid://73834405522785"
        }, 
        AscentDetransform = "rbxassetid://93879354106926", 
        AscentBiteWarning = "rbxassetid://120792428701628", 
        AscentBiteStart = "rbxassetid://114174515762740", 
        AscentBiteLoop = "rbxassetid://108563754181453", 
        AscentBiteMiss = "rbxassetid://117611941700013", 
        AscentBiteHit = "rbxassetid://85544168523099", 
        BatsGround = "rbxassetid://103650527494592", 
        BatsBatHit = "rbxassetid://104388455240670", 
        BatsBatMiss = "rbxassetid://104388455240670", 
        BatsBatsIdle = "rbxassetid://78941403214071", 
        QTESucceed = {
            "rbxassetid://117897997345072", 
            "rbxassetid://109704117810311", 
            "rbxassetid://107032865404056"
        }, 
        QTEFail = "rbxassetid://77699647248581"
    }
};
v0.Information = {
    {
        Separator = "GENERAL INFO"
    }, 
    {
        Header = "NOSFERATU", 
        Text = "A sanguine desire, one held by those of bloody code. Tempted by a deal of infinite celebration and desire, Nosferatu arrived to bring forth the Masquerade into the realm, alongside a bloody banquet. Granted power through the Spectre, Nosferatu takes advantage of land and air. Luring those in with his manipulation of bloody code to further feast and infect those around him. Nosferatu was offered a deal in his time of need from a certain agent of the Spectre\226\128\166 \n"
    }, 
    {
        Header = "STATS", 
        Text = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\133\226\152\134\n" .. ("Health: %*\n"):format(v0.Health) .. ("Regular Speed: %*\n"):format(v0.Speed) .. ("Sprinting Speed: %*\n"):format(v0.SprintSpeed) .. ("Max Stamina: %*\n"):format(v0.MaxStamina) .. ("Stamina Loss per sec: %*\n"):format(v0.StaminaLoss) .. ("Stamina Gain per sec: %*\n"):format(v0.StaminaGain) .. "Terror Radius: 60 studs\n"
    }, 
    {
        Separator = "PASSIVES"
    }, 
    {
        Header = "LEVITATION", 
        Quote = "\"To walk without sound is to hunt without mercy.\" \226\128\147 Nosferatu", 
        Text = "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> levitates naturally, meaning that they don't make footstep sounds.\n"
    }, 
    {
        Separator = "ABILITIES"
    }, 
    {
        Image = "rbxassetid://119979438428834", 
        Header = "LACERATE", 
        Quote = "\"We are the things that Robloxians fear.\" - Nosferatu", 
        Text = "Cooldown: 1.85s\n" .. ("Damage: %*\n"):format(v0.Slash.Damage) .. ("Windup: %*\n"):format(v0.Slash.Windup) .. ("Linger: %*\n"):format(v0.Slash.Linger) .. "Length: 8 studs\n" .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> slashes infront of him with his claws.\n"
    }, 
    {
        Image = "rbxassetid://93747578668234", 
        Header = "BLOODHOOK", 
        Quote = "\"We are those who arrive in the night, stalking our prey and pulling them from prying eyes.\" - Nosferatu", 
        Text = "Cooldown: 24s \n" .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> slows himself briefly to wind up a Blood Hook for 0.9s, and will then root himself as he throws it forward at high speed.\n" .. ("If <b>BLOODHOOK</b> connects with a survivor, it will deal %* damage and latch onto them where <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> will then start dragging the survivor towards him.\n"):format(v0.Uppercut.InitialDamage) .. "Both <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> and the Survivor will engage in a minigame where <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> will attempt to keep the survivor hooked and the survivor will attempt to escape.\n" .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> and the hit Survivor must input the correct button shown on screen in order to fight for control of the hook.\n" .. "If <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> inputs the wrong button the Survivor will have an easier time escaping the hook, whereas if the Survivor inputs the wrong button they will be pulled further towards <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b>.\n" .. ("If <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> is successful in pulling the Survivor all the way towards him, he will perform a kick, dealing %* damage and knocking the survivor away from him.\n"):format(v0.Uppercut.KickDamage) .. ("If <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> was within %* studs of the survivor when <b>BLOODHOOK</b> initially hit them, the secondary kick will instead only deal %* damage.\n"):format(v0.Uppercut.WeakDistance, v0.Uppercut.WeakDamage) .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> will be briefly inflicted with <b>Slowness</b> II and <b>Helpless</b> after performing the kick.\n" .. "If the survivor manages to escape the hook, <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> will only be inflicted with <b>Helpless</b>.\n" .. "If <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> does not hit a Survivor with <b>BLOODHOOK</b> the cooldown of the ability will be reduced to 20s.\n"
    }, 
    {
        Image = "rbxassetid://119327945150704", 
        Header = "CATACLYSM", 
        Quote = "\"Dude I swear on my life I saw a vampire dash at like mach 5!!!\" - Random Robloxian", 
        Text = "Cooldown: 22s \n" .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> will briefly wind up and then gain immense speed while also turning invisible. leaving a small trail behind him.\n" .. ("After %*s, <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> will stop moving and then after a short delay explode into a swarm of bats, dealing %* damage, instantly returning to his starting point and leaving a large trail of blood in his path that will inflict Survivors with <b>Bleeding II</b> and <b>Slowness II</b> along with revealing them to <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> for 7.5s if entered.\n"):format(v0.Spire.Duration, v0.Spire.ExplosionDamage) .. ("The trail of blood lasts for %*s.\n"):format(v0.Spire.PuddleLifetime)
    }, 
    {
        Image = "rbxassetid://122139471274199", 
        Header = "HUNTER'S FEAST", 
        Quote = "\"THE BATS AAAAAAAAAAAAAAAAAAAAAAAAAAAA\" - Unfortunate Robloxian", 
        Text = "Cooldown: 16s\n" .. ("Damage: %*\n"):format(v0.Bats.Damage) .. ("After a quick %*s windup, <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> releases a swarm of bats that fly forward and cannot pass through walls.\n"):format(v0.Bats.Windup) .. "If <b>HUNTER'S FEAST</b> hits a survivor, they will be inflicted with <b>Creatures I</b> and <b>Oblivious I</b> for 10s, while <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> will gain <b>Invisibility V</b> and <b>Undetectable I</b> for up to 10s.\n" .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> immediately loses the <b>Invisibility</b> and <b>Undetectable</b> upon using any ability.\n" .. "Survivors afflicted with <b>Creatures</b> take 25% more damage.\n" .. "While <b>HUNTER'S FEAST</b> is in the air, <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> is able to redirect the swarm to their cursor by pressing the ability button again.\n" .. "This can only be done once each use.\n"
    }, 
    {
        Image = "rbxassetid://87426383077507", 
        Header = "ASCENSION", 
        Quote = "\"You know what's in here, I know what's in here. Inside you'll find...\" -???", 
        Text = "Cooldown: 32s\n" .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> leaps upwards before temporarily transforming into a bat and gaining free flight.\n" .. "<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> is able to flap his wings and propel himself upwards by pressing spacebar and can hold the key down to hover briefly.\n" .. "While transformed, <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> can perform a dive attack by pressing the <b>LACERATE ability button.</b> If the dive attack successfully collides with a Survivor, <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> instantly reverts to humanoid shape and bites down on their neck, dealing 5 damage and stunning them before winding up and throwing the survivor for 5-30 damage, depending on how long Nosferatu fell (max 0.55s).\n" .. ("The dive attack has a windup of %*s, can be heard by everyone when used and has limited turn control while diving.\n"):format(v0.AscentBite.Windup) .. "While transformed, <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> has his Terror Radius reduced and his movement speed is increased, but they do not regenerate Stamina.\n" .. "If <b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> misses the dive attack, he will be inflicted with <b>Slowness III</b> and <b>Helpless I</b> for 3s. Exiting without using Dive applies these statuses for 4s.\n" .. ("<b><font color=\"rgb(101, 28, 50)\">Nosferatu</font></b> can remain transformed for up to %*s.\n"):format(v0.AscentFlight.Duration)
    }
};
return v0;
