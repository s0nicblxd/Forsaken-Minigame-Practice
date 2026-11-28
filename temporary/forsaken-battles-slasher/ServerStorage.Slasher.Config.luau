-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_workspace_Attribute_0 = workspace:GetAttribute("JasonSpecialDay");
local v1 = {
    DisplayName = "Slasher", 
    Quote = l_workspace_Attribute_0 and "\"... :)\"" or "\"...\"", 
    Credits = "HowsLifeJosh, BakedMesh, koekonaut, BirdieCandles and vladosikos17", 
    RenderImage = l_workspace_Attribute_0 and "rbxassetid://76124973495134" or "rbxassetid://86157931388382", 
    Price = 0, 
    Health = l_workspace_Attribute_0 and 3000 or 1250, 
    Speed = l_workspace_Attribute_0 and 10 or 9, 
    SprintSpeed = l_workspace_Attribute_0 and 30 or 28, 
    StaminaLoss = 9.5, 
    StaminaGain = 21, 
    MaxStamina = l_workspace_Attribute_0 and 40 or 110, 
    SlashDamage = l_workspace_Attribute_0 and 40 or 20, 
    SlashCooldown = l_workspace_Attribute_0 and 3.5 or 1.9, 
    SlashStatusTime = 5, 
    SlashWindup = 0.2, 
    SlashLinger = 0.25, 
    EnragedSlashDamage = l_workspace_Attribute_0 and 50 or 25, 
    EnragedSlashCooldown = l_workspace_Attribute_0 and 1.5 or 0.8, 
    EnragedSlashLungeForce = l_workspace_Attribute_0 and 85 or 65, 
    BeheadDamage = l_workspace_Attribute_0 and 50 or 25,
    RagingPaceInvincibilityLinger = 1.5,
    GashingBeheadGrace = 1.5, 
    BeheadCooldown = l_workspace_Attribute_0 and 24 or 18, 
    BeheadLunge = l_workspace_Attribute_0 and 1.7 or 1.3, 
    BeheadStatusTime = 8, 
    BeheadWindup = 0.45, 
    BeheadLinger = 0.15, 
    EnragedBeheadDamage = l_workspace_Attribute_0 and 75 or 35, 
    EnragedBeheadLunge = l_workspace_Attribute_0 and 2.2 or 2, 
    EnragedBeheadCooldown = l_workspace_Attribute_0 and 18 or 12, 
    GashingWoundDamage = l_workspace_Attribute_0 and 150 or 50, 
    GashingWoundCooldown = l_workspace_Attribute_0 and 60 or 32, 
    GashingWoundStatusTime = 8, 
    GashingWoundHitData = function() --[[ Line: 3 ]] --[[ Name: getHitData ]]
        return {
            [0.333] = {
                DamageDivisor = 5, 
                Time = 0.15, 
                DoLunge = true
            }, 
            [0.75] = {
                DamageDivisor = 5, 
                Time = 0.15, 
                DoLunge = true
            }, 
            [1.533] = {
                DamageDivisor = 5, 
                Time = 0.15, 
                DoLunge = true
            }, 
            [1.966] = {
                DamageDivisor = 10, 
                Time = 0.15, 
                DoLunge = true
            }, 
            [2.333] = {
                DamageDivisor = 10, 
                Time = 0.15
            }, 
            [2.983] = {
                DamageDivisor = 5, 
                Time = 0.15, 
                DoLunge = true
            }
        };
    end, 
    EnragedGashingWoundDamage = l_workspace_Attribute_0 and 250 or 70, 
    EnragedGashingWoundCooldown = l_workspace_Attribute_0 and 50 or 24, 
    RagingPaceCooldown = l_workspace_Attribute_0 and 55 or 30, 
    EnragedSpeed = l_workspace_Attribute_0 and 26 or 19, 
    EnragedTime = l_workspace_Attribute_0 and 8 or 14, 
    EnragedStartup = 0.223, 
    EnragedAuraLingerTime = l_workspace_Attribute_0 and 10 or 2, 
    EnragedStaminaCap = l_workspace_Attribute_0 and 15 or 70, 
    EnragedStaminaCapLerpTime = 6.5, 
    Relations = {
        "Guest1337"
    }, 
    ELMSLighting = script.ELMSLighting, 
    Animations = {
        Idle = "rbxassetid://96402937824003", 
        Walk = "rbxassetid://77119109135289", 
        Run = "rbxassetid://120269000031109", 
        InjuredIdle = "rbxassetid://96402937824003", 
        InjuredWalk = "rbxassetid://77119109135289", 
        InjuredRun = "rbxassetid://120269000031109", 
        EnragedStart = "rbxassetid://137635534247670", 
        EnragedIdle = "rbxassetid://85731505357291", 
        EnragedWalk = "rbxassetid://82097882547093", 
        EnragedRun = "rbxassetid://120269000031109", 
        EnragedSlash = "rbxassetid://87102411502888", 
        EnragedBehead = "rbxassetid://99807527585716", 
        Introduction = {
            KillerRig = "rbxassetid://116464647348536", 
            CameraRig = "rbxassetid://116982484869266"
        }, 
        Victory = {
            KillerRig = "rbxassetid://119263229196890", 
            CameraRig = "rbxassetid://89585666644613"
        }, 
        Execution = {
            KillerRig = "rbxassetid://96405601224117", 
            PlayerRig = "rbxassetid://88377134125249"
        }, 
        ExecutionGuest1337 = {
            KillerRig = "rbxassetid://79999906487102", 
            PlayerRig = "rbxassetid://84488038079169", 
            PlayerCFrameOffset = CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(0, 0, 5)
        }, 
        Stunned = {
            Start = "rbxassetid://116384949315155", 
            Loop = "rbxassetid://130153763530267", 
            End = "rbxassetid://76229749778315"
        }, 
        Slash = "rbxassetid://87102411502888", 
        Behead = "rbxassetid://99807527585716", 
        GashingWoundStart = "rbxassetid://86969283863976", 
        GashingWound = {
            KillerRig = "rbxassetid://73516297160050", 
            PlayerRig = "rbxassetid://88506896516743"
        }
    }, 
    Sounds = {
        Footsteps = {
            "rbxassetid://103244146921081", 
            "rbxassetid://98852761114513"
        }, 
        TerrorRadiusThemes = {
            [45] = {
                ID = "rbxassetid://80071618988016", 
                BPM = 72
            }, 
            [30] = {
                ID = "rbxassetid://112427102389284", 
                BPM = 72
            }, 
            [15] = {
                ID = "rbxassetid://75165180047747", 
                BPM = 72
            }, 
            [6] = {
                ID = "rbxassetid://138970445971313", 
                BPM = 72, 
                Chase = true
            }
        }, 
        Execution = "rbxassetid://80903632607907", 
        ExecutionGuest1337 = "rbxassetid://103264139044472", 
        Stunned = "rbxassetid://136281175461752", 
        Introduction = "rbxassetid://126677344973801", 
        VictoryTheme = {
            ID = "rbxassetid://90514540386506", 
            Properties = {
                Volume = 1.45, 
                Looped = false
            }
        }, 
        Swing = "rbxassetid://112809109188560", 
        Hit = "rbxassetid://84851804266412", 
        EnragedStart = "rbxassetid://112390922764994", 
        GashingWoundSwing = "rbxassetid://115974479939799", 
        GashingWoundMiss = "rbxassetid://84353899757208", 
        GashingWoundHit = "rbxassetid://82938021269005"
    }
};
v1.Information = {
    {
        Separator = "GENERAL INFO"
    }, 
    {
        Header = "SLASHER", 
        Text = "A man who's identity is covered by a crude hockey mask. Wielding several tools at his disposal, along with his thirst for the cat-and-mouse chase, his hands and/or tools are always seen bloody. He enters his damnation wielding his infamous machete & a chainsaw he found in a cabin.\n"
    }, 
    {
        Header = "STATS", 
        Text = "Difficulty: \226\152\133\226\152\133\226\152\134\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v1.Health) .. ("Regular Speed: %*\n"):format(v1.Speed) .. ("Sprinting Speed: %*\n"):format(v1.SprintSpeed) .. ("Max Stamina: %*\n"):format(v1.MaxStamina) .. ("Stamina Loss per sec: %*\n"):format(v1.StaminaLoss) .. ("Stamina Gain per sec: %*\n"):format(v1.StaminaGain) .. "Terror Radius: 45 studs\n"
    }, 
    {
        Separator = "ABILITIES"
    }, 
    {
        Image = "rbxassetid://97183429269286", 
        Header = "SLASH", 
        Quote = "\"Make them remember!\" - Mother", 
        Text = ("Cooldown: %*s (%*s if used while <font color=\"rgb(255,50,50)\">ENRAGED</font>)\n"):format(v1.SlashCooldown, v1.EnragedSlashCooldown) .. ("Damage: %* (%* if used while <font color=\"rgb(255,50,50)\">ENRAGED</font>)\n"):format(v1.SlashDamage, v1.EnragedSlashDamage) .. ("Windup: %*s\n"):format(v1.SlashWindup) .. ("Linger: %*s\n"):format(v1.SlashLinger) .. "Length: 7.5 studs\n" .. "<font color=\"rgb(200,150,20)\">Slasher</font> does a basic slash with his machete; inflicts <b>Bleeding I</b> for 5 seconds.\n" .. "This slash can hit through multiple people at once.\n" .. "A lunge is added to this attack if it's used while <font color=\"rgb(200,150,20)\">Slasher's</font> <font color=\"rgb(255,50,50)\">ENRAGED</font>.\n"
    }, 
    {
        Image = "rbxassetid://115283980500353", 
        Header = "BEHEAD", 
        Quote = "\"No place to hide.\" - Mother", 
        Text = ("Cooldown: %*s (%*s if used while <font color=\"rgb(255,50,50)\">ENRAGED</font>)\n"):format(v1.BeheadCooldown, v1.EnragedBeheadCooldown) .. ("Damage: %* (%* if used while <font color=\"rgb(255,50,50)\">ENRAGED</font>)\n"):format(v1.BeheadDamage, v1.EnragedBeheadDamage) .. "<font color=\"rgb(200,150,20)\">Slasher</font> winds up a strong horizontal swing to the head of his target.\n" .. ("BEHEAD inflicts <b>Helpless I</b> for %* seconds.\n"):format(v1.BeheadStatusTime) .. "After this attack, <font color=\"rgb(200,150,20)\">Slasher</font>, regardless if it hit, gains <b>Slowness I</b> for 2 seconds. This attack will not slow <font color=\"rgb(200,150,20)\">Slasher</font> down if it kills a Survivor.\n"
    }, 
    {
        Image = "rbxassetid://96900331272883", 
        Header = "GASHING WOUND", 
        Quote = "\"It'll be easier for you than it was for him.\" - Mother", 
        Text = ("Cooldown: %*s (%*s if used while <font color=\"rgb(255,50,50)\">ENRAGED</font>)\n"):format(v1.GashingWoundCooldown, v1.EnragedGashingWoundCooldown) .. ("Damage: %* (%* if used while <font color=\"rgb(255,50,50)\">ENRAGED</font>)\n"):format(v1.GashingWoundDamage, v1.EnragedGashingWoundDamage) .. "<font color=\"rgb(200,150,20)\">Slasher</font> does a combination of slashes, starting with 2 hits from his machete, then quickly jams his chainsaw into the victim.\n" .. ("Each slash deals around 1/5 of the attack's total damage, but they all add up to either %* or %* depending on if <font color=\"rgb(200,150,20)\">Slasher's</font> <font color=\"rgb(255,50,50)\">ENRAGED</font>.\n"):format(v1.GashingWoundDamage, v1.EnragedGashingWoundDamage)
    }, 
    {
        Image = "rbxassetid://86530225037587", 
        Header = "RAGING PACE", 
        Quote = "\"Kill them!\" - Mother", 
        Text = ("Cooldown: %*s\n"):format(v1.RagingPaceCooldown) .. "<font color=\"rgb(200,150,20)\">Slasher</font> becomes <font color=\"rgb(255,0,0)\">ENRAGED.</font>\n" .. ("On activation, <font color=\"rgb(200,150,20)\">Slasher</font>'s speed becomes %* for %* seconds, and the aura of the nearest survivor is revealed to him for 16s.\n"):format(v1.EnragedSpeed, v1.EnragedTime) .. ("While in effect, <font color=\"rgb(200,150,20)\">Slasher</font> becomes completely invincible, has his sprinting disabled, and has his stamina slowly become capped at %* over the span of %*s. The cap is removed once he leaves his <font color=\"rgb(255,0,0)\">ENRAGED.</font> state.\n"):format(v1.EnragedStaminaCap, v1.EnragedStaminaCapLerpTime)
    }
};
if not l_workspace_Attribute_0 then
    workspace:GetAttributeChangedSignal("JasonSpecialDay"):Connect(function() --[[ Line: 255 ]]
        -- upvalues: v1 (copy)
        local l_workspace_Attribute_1 = workspace:GetAttribute("JasonSpecialDay");
        if not l_workspace_Attribute_1 then
            return;
        else
            warn((("Got Friday 13th! %*"):format(l_workspace_Attribute_1)));
            v1.Quote = "\"... :)\"";
            v1.RenderImage = "rbxassetid://76124973495134";
            v1.Health = 3000;
            v1.Speed = 10;
            v1.SprintSpeed = 30;
            v1.MaxStamina = 40;
            v1.SlashDamage = 40;
            v1.SlashCooldown = 3.5;
            v1.EnragedSlashDamage = 50;
            v1.EnragedSlashCooldown = 1.5;
            v1.EnragedSlashLungeForce = 85;
            v1.BeheadDamage = 50;
            v1.BeheadCooldown = 24;
            v1.BeheadLunge = 1.7;
            v1.EnragedBeheadDamage = 75;
            v1.EnragedBeheadLunge = 2.2;
            v1.EnragedBeheadCooldown = 18;
            v1.GashingWoundDamage = 150;
            v1.GashingWoundCooldown = 60;
            v1.EnragedGashingWoundDamage = 250;
            v1.EnragedGashingWoundCooldown = 50;
            v1.RagingPaceCooldown = 55;
            v1.EnragedSpeed = 26;
            v1.EnragedTime = 8;
            v1.EnragedAuraLingerTime = 10;
            v1.EnragedStaminaCap = 15;
            return;
        end;
    end);
end;
return v1;