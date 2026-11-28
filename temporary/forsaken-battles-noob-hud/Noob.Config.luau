-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {
    DisplayName = "Noob", 
    Quote = "\"Bottoms up! Cant get worse than this, right?\"", 
    Credits = "", 
    Class = "Survivalist", 
	RenderImage = "rbxassetid://128552895480708", 
    Price = 0, 
    Health = 100, 
    Speed = 12, 
    BloxyColaCooldown = 50, 
    BloxyColaSpeedTime = 7, 
    DrinkingColaSpeedMultiplier = 0.9, 
    BloxyColaAwardThreshold = 140, 
    SlateskinPotionCooldown = 44, 
    SlateskinEffectDuration = 6, 
    SlateskinSpeedDuration = 2.5, 
    SlateskinLevel = 3, 
    DrinkingSlateskinSpeedMultiplier = 0.8, 
    GhostburgerCooldown = 40, 
    GhostburgerUndetectableTime = 7, 
    GhostburgerInvisibilityTime = 7, 
    EatingSpeedMultiplier = 0.8,
    GhostburgerHealingPercent = 25,
    GhostburgerHealingMinimum = 6,
    GhostburgerHealingDuration = 7,
    SlateskinCancelSpeedDuration = 2.5,
    SlateskinShatterKnockback = 6,
    SlateskinShatterSize = 14,
    SlateskinHitSoundThreshold = 6, 
    Expressions = {
        Happy = "rbxassetid://111240014928534", 
        Default = "rbxassetid://110343006435147", 
        Hurt = "rbxassetid://140635372047268", 
        Injured = "rbxassetid://98570000906611", 
        Dead = "rbxassetid://80305976035164", 
        Drinking = "rbxassetid://79306776097808", 
        EatStart = "rbxassetid://82478444596276", 
        Eating = "rbxassetid://84226306777090"
    }, 
    Animations = {
        Drinking1 = "rbxassetid://122869678690030", 
        Drinking2 = "rbxassetid://91513249877536", 
        Eating = "rbxassetid://119947334563864"
    }, 
    Sounds = {
        GhostburgerWindup = "rbxassetid://113525575193366",
        SlateskinActiveLoop = "rbxassetid://83151166587315",
        SlateskinEnd = "rbxassetid://75649380602073",
        BloxyColaWindup = {"rbxassetid://84344207851772","rbxassetid://88464995038897","rbxassetid://82878515473340"},
        GhostburgerEnd = {"rbxassetid://77760651094884","rbxassetid://122237979129223","rbxassetid://95741853261629"},
        SlateskinHit = {"rbxassetid://131853012520936","rbxassetid://80279367077659","rbxassetid://107845540138182","rbxassetid://126645405281636","rbxassetid://113742925052473"},
        SlateskinFootsteps = {"rbxassetid://86881527750058","rbxassetid://79474747445732","rbxassetid://101620947524081","rbxassetid://90316205955629"},
        SlateskinWindup = {"rbxassetid://138546408169272","rbxassetid://108460419648806","rbxassetid://99561387151942"},
        SlateskinManualCancel = {"rbxassetid://98299529792147","rbxassetid://100161749342866","rbxassetid://76509870750986"},
        GhostburgerEffect = "rbxassetid://89796139014135"
    }, 
    TextInteractions = {
        Requests = {
            ElliotPizza = {
                "N-Need pizza..!", 
                "I r-really could use some pizza...", 
                "P-Pizza..! Please!!", 
                "Need pizza! Quick!!", 
                "I-I need pizza..!"
            }, 
            BuildermanSentry = {
                "Get the sentry going over here..!", 
                "O-Over here! Sentry!", 
                "Sentry here..!", 
                "Place a sentry here..!", 
                "N-Need a sentry!"
            }, 
            BuildermanDispenser = {
                "G-Get the dispenser going over here..!", 
                "Dispenser! H-Here..!", 
                "Need a d-dispenser over here!", 
                "Dispenser here..!", 
                "Place the dispenser here! H-Hurry!!"
            }, 
            DusekkarProtection = {
                "P-Protect me with your force field..!", 
                "I need some magic..! P-Please..!", 
                "C-Cast your force field..!", 
                "N-need a defense..!", 
                "Cast your magical shield..!"
            }, 
            HemmorhageAsk = {
                "I-I'm bleeding! Please help!!", 
                "I'm really, really hurt, please help..!", 
                "Help! I'm bleeding..!", 
                "Hhh.. h-help me! I'm bleeding!", 
                "I need help..! I-I'm bleeding!"
            }
        }, 
        Thanks = {
            Regular = {
                "T-Thank you..", 
                "Thanks..", 
                "Phew.. t-thanks..", 
                "Thank you...", 
                "I-I dunno how I could repay you..", 
                "Thank you..!"
            }
        }
    }
};
v0.Information = {
    {
        Separator = "GENERAL INFO"
    }, 
    {
        Header = "NOOB", 
        Text = "A big snack person at heart, Noob has a handful of food items at their disposal. Sneaking by with their ghostburger, moving faster with their cola, and tanking damage with their slateskin, they're scared, but still pushes on, wanting to find an escape.\n"
    }, 
    {
        Header = "STATS", 
        Text = "Difficulty: \226\152\133\226\152\133\226\152\133\226\152\134\226\152\134\n" .. ("Health: %*\n"):format(v0.Health or 100) .. ("Regular Speed: %*\n"):format(v0.Speed or 12) .. ("Sprinting Speed: %*\n"):format(v0.SprintSpeed or 26) .. ("Max Stamina: %*\n"):format(v0.MaxStamina or 100) .. ("Stamina Loss per sec: %*\n"):format(v0.StaminaLoss or 10) .. ("Stamina Gain per sec: %*\n"):format(v0.StaminaGain or 20)
    }, 
    {
        Separator = "ABILITIES"
    }, 
    {
        Image = "rbxassetid://133994175153795", 
        Header = "BLOXY COLA", 
        Quote = "\"Warning: Bloxy Cola may be habit-forming.\" - Roblox", 
        Text = ("Cooldown: %*s\n"):format(v0.BloxyColaCooldown) .. ("Noob pulls out a Bloxy Cola and takes a sip of it to gain <b>Speed I</b> for %*s.\n"):format(v0.BloxyColaSpeedTime) .. "10% less speed & cannot sprint while drinking.\n" .. "Any pre-existing <b>Slowness</b> status is removed upon consumption.\n"
    }, 
    {
        Image = "rbxassetid://133354880475554", 
        Header = "SLATESKIN POTION", 
        Quote = "\"IM ROCK SOLID!!\" - Homeless Guy", 
        Text = ("Cooldown: %*s\n"):format(v0.SlateskinPotionCooldown) .. ("Noob pulls out a Slate-skin Potion and takes a sip of it to gain <b>Slateskin III</b> for %*s.\n"):format(v0.SlateskinEffectDuration) .. ("If the slateskin effect wears off naturally, Noob gains <b>Speed II</b> for %*s.\n"):format(v0.SlateskinSpeedDuration) .. "Noob can also instead activate the ability again to cancel its effects early, gaining <b>Speed I</b> for the same duration.\n" .. "Slateskin adds +1 hitbox priority. Cancelling shatters the stone and knocks nearby Killers back.\n20% less speed & cannot sprint while drinking.\n"
    }, 
    {
        Image = "rbxassetid://112547374697556", 
        Header = "GHOSTBURGER", 
        Quote = "\"What happens if you eat a ghost? You'll find out.\" - Roblox", 
        Text = ("Cooldown: %*s\n"):format(v0.GhostburgerCooldown) .. ("Noob takes a bite of a Ghostburger and gains <b>Undetectable I</b> for %*s and <b>Invisibility IV</b> for %*s.\n"):format(v0.GhostburgerUndetectableTime, v0.GhostburgerInvisibilityTime) .. "Restores 25% of missing HP (minimum 6, capped at missing HP) over 7s.\n20% less speed & cannot sprint while eating.\n"
    }
};
return v0;