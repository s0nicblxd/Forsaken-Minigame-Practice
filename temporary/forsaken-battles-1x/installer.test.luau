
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
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Assets]========])or child(object,[========[
Assets]========],"ModuleScript")
object=object:FindFirstChild([========[
Killers]========])or child(object,[========[
Killers]========],"ModuleScript")
object=object:FindFirstChild([========[
1x1x1x1]========])or child(object,[========[
1x1x1x1]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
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
	RenderImage = "rbxassetid://76610168896044",
    Price = 1250, 
    Health = 150, 
    Speed = 8, 
    HighlightDisabled = false, 
    HighlightProperties = {
        FillColor = Color3.fromRGB(74, 74, 74), 
        OutlineColor = Color3.new(), 
        FillTransparency = 15, 
        OutlineTransparency = 0.95
    }, 
    SprintSpeed = 27, 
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
    MassInfectionCooldown = 15, 
    MassInfectionSlashDamage = 25, 
    MassInfectionSpeedMultDist = NumberRange.new(0, 40), 
    MassInfectionSpeedMult = NumberRange.new(1.1, 1.25), 
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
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
    MassInfectionShockwaveSpeed = 100, 
    MassInfectionShockwaveLunge = 42, 
    MassInfectionShockwaveLifetime = 6, 
    MassInfectionShockwaveDamage = 30, 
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
    EntanglementCooldown = 15, 
    EntanglementSpeed = 125, 
    EntanglementLifetime = 1, 
    EntanglementDamage = 10, 
    EntanglementPullFactor = 40.92, 
    EntangelmentInFrontOffset = 2.5, 
    EntanglementMaxPullDistance = 15, 
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
    EntanglementHelplessDuration = 6, 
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
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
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
    ZombieTargetRange = 24, 
    ZombieLoseFocusRange = 40, 
    ZombieKillSpeedLevel = 1, 
    ZombieKillSpeedDuration = 8, 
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
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"
};
v16 = {
    Header = "ENTANGLEMENT", 
    Quote = "\"I joined him in Crossroads, and it started raining heads saying things along the lines of \"He's coming back!\" and \"1x1x1x1 is coming for you!\" and the likes.\" - Roblox Admin", 
    Text = ("Cooldown: %*s\n"):format(v7.EntanglementCooldown) .. ("Damage: %*\n"):format(v7.EntanglementDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.EntanglementLifetime) .. ("Following a windup of 0.75s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> throws his two swords forwards at a speed of %* studs per second.\n"):format(v7.EntanglementSpeed) .. "Upon hitting a survivor, they will be completely unable to move for 1s and popups will appear on their screen.\n" .. "Additionally, hit survivors are slightly pulled towards <font color=\"rgb(50,225,50)\">1x1x1x1</font> and are inflicted with <b>Glitched I</b> and <b>Helpless I</b> for 6s.\n" .. "The strength of the pull is increased by 50% if <b>ENTANGLEMENT</b> hits a survivor already inflicted with <b>Glitched</b>.\n" .. ("Survivors hit by <b>ENTANGLEMENT</b> have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s.\n"):format(v7.EntanglementAuraDuration)
};
v17 = {
    Header = "UNSTABLE EYE", 
    Quote = "<b>\"I see you.\"</b>", 
    Text = ("Cooldown: %*s\n"):format(v7.UnstableEyeCooldown) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> digs into his glaring red eye and tears at it, inflicting himself with multiple buffs & debuffs afterwards.\n" .. ("Reveals the auras of all living players to you for %*s while also applying <b>Speed II</b> for 1.25s and <b>Blindness III</b> for 7s.\n"):format(v7.UnstableEyeAuraDuration) .. "The aura reveal of this ability displays the amount of health the revealed player has upon use, starting at green for full health and scaling down to red at very low health.\n" .. "This ability is able to be heard by every survivor when used regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "This ability starts on a 12.5s cooldown at the beginning of the game.\n"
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
local v29 = "Although the zombies are loyal to <font color=\"rgb(50,225,50)\">1x1x1x1</font>, <font color=\"rgb(50,225,50)\">1x1x1x1</font> can kill them to gain <b>Speed %*</b> for %*s. However, <b>MASS INFECTION</b> will not kill them.\n";
local l_ZombieKillSpeedLevel_0 = v7.ZombieKillSpeedLevel;
v18.Text = v20 .. v21 .. v27 .. v22 .. v28 .. v24 .. v29:format(require(game.ReplicatedStorage.Modules.Util):IntToRoman(l_ZombieKillSpeedLevel_0), v7.ZombieKillSpeedDuration) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> is unable to ressurect players that he has already resurrected with a previous use of the ability.\n" .. "This ability starts off with 0 charges and a charge is given on kill. Max of 1 charge.\n";
v6(v10, 1, v11, v12, v13, v14, v15, v26, v16, v17, v18);
v7.Information = v10;
return v7;]========]
end
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Assets]========])or child(object,[========[
Assets]========],"ModuleScript")
object=object:FindFirstChild([========[
Killers]========])or child(object,[========[
Killers]========],"ModuleScript")
object=object:FindFirstChild([========[
1x1x1x1]========])or child(object,[========[
1x1x1x1]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_Debris_0 = game:GetService("Debris");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local _ = game:GetService("UserInputService");
local v6 = {};
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Util);
local v9 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v10 = require(l_ReplicatedStorage_0.Modules.Projectiles);
local v11 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v12 = require(l_ReplicatedStorage_0.Modules.Network);
local v13 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v14 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v15 = {
    "Big",
    "Flames",
    "Shockwave",
    "Small :D",
    "SmokeBLACK",
    "SmokeRed"
};
local function _(v16) --[[ Line: 29 ]] --[[ Name: hasGlitched ]]
    -- upvalues: v11 (copy)
    return v11:PlayerHasStatus(v16, "Glitched");
end;
local function _(v18, v19, v20, v21, v22) --[[ Line: 34 ]] --[[ Name: pull ]]
    -- upvalues: v11 (copy), l_Debris_0 (copy)
    local l_Humanoid_0 = v18:FindFirstChild("Humanoid");
    if not l_Humanoid_0 or l_Humanoid_0.Health <= 0 or not v18.PrimaryPart then
        return;
    else
        local l_v18_Pivot_0 = v18:GetPivot();
        local l_v19_Pivot_0 = v19:GetPivot();
        local l_Magnitude_0 = (l_v18_Pivot_0.Position - l_v19_Pivot_0.Position).Magnitude;
        v21 = v21 or 2.5;
        v22 = v22 or 10;
        local v27 = nil;
        if l_Magnitude_0 <= v22 then
            v27 = l_v19_Pivot_0.Position + l_v19_Pivot_0.LookVector * v21;
        else
            local l_Unit_0 = (l_v19_Pivot_0.Position - l_v18_Pivot_0.Position).Unit;
            v27 = l_v18_Pivot_0.Position + l_Unit_0 * v22;
        end;
        local l_Unit_1 = (v27 - l_v18_Pivot_0.Position).Unit;
        local l_Magnitude_1 = (v27 - l_v18_Pivot_0.Position).Magnitude;
        local v31 = (v20 or 50) * math.clamp(l_Magnitude_1 / 10, 0.5, 2);
        if v11:PlayerHasStatus(v18, "Glitched") then
            v31 = v31 * 1.3;
        end;
        local l_Attachment_0 = Instance.new("Attachment");
        l_Attachment_0.Parent = v18.PrimaryPart;
        local l_LinearVelocity_0 = Instance.new("LinearVelocity");
        l_LinearVelocity_0.Parent = v18.PrimaryPart;
        l_LinearVelocity_0.Attachment0 = l_Attachment_0;
        l_LinearVelocity_0.MaxForce = 40000;
        l_LinearVelocity_0.VectorVelocity = l_Unit_1 * v31;
        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World;
        l_Debris_0:AddItem(l_LinearVelocity_0, 0.35);
        l_Debris_0:AddItem(l_Attachment_0, 0.35);
        task.delay(0.35, function() --[[ Line: 77 ]]
            -- upvalues: v18 (copy)
            if v18.PrimaryPart then
                v18.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
            end;
        end);
        return;
    end;
end;
local function v42(v35, v36) --[[ Line: 84 ]] --[[ Name: toggleSwords ]]
    if v35 and v35.Parent and v35:FindFirstChild("ExtraModels") then
        for v37, v38 in pairs({
            v35.ExtraModels.HaxxedSwordLeft,
            v35.ExtraModels.HaxxedSwordRight
        }) do
            local v39 = v37 == 1 and "L" or "R";
            v38.Parts[("HaxxedBlade%*2"):format(v39)].Transparency = v36 and 0 or 1;
            for _, v41 in pairs(v38.Parts[("HaxxedBlade%*"):format(v39)]:GetChildren()) do
                if v41:IsA("Beam") or v41:IsA("ParticleEmitter") then
                    v41.Enabled = v36;
                end;
            end;
        end;
    end;
end;
local function v47(v43, v44) --[[ Line: 98 ]] --[[ Name: __getShockwaveDamage ]]
    -- upvalues: v11 (copy)
    if not v43.Rig then
        return;
    else
        local l_MassInfectionShockwaveDamage_0 = v43.Config.MassInfectionShockwaveDamage;
        local v46 = v44:FindFirstChild("Humanoid") ~= nil;
        if v11:PlayerHasStatus(v44, "Glitched") and v46 then
            l_MassInfectionShockwaveDamage_0 = l_MassInfectionShockwaveDamage_0 + v43.Config.MassInfectionShockwaveBonusDamage;
        end;
        return l_MassInfectionShockwaveDamage_0;
    end;
end;
local function v53(v48, v49, v50, ...) --[[ Line: 124 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 125 ]]
        -- upvalues: v50 (copy), v48 (copy)
        if v50.Behavior[v48] then
            return v50.Behavior[v48](v50, ...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v49, v48, l_result_0)));
    end;
    return l_result_0;
end;
local function v57(v54, v55) --[[ Line: 138 ]] --[[ Name: zombieCheck ]]
    -- upvalues: v11 (copy)
    if v55.Name == "1x1x1x1Zombie" then
        local _ = v11:PlayerHasStatus(v54.Player, "Speed");
        v11:ApplyStatus(v54.Rig, "Speed", {
            Stackable = true,
            MaxLevel = 1,
            Level = v54.Config.ZombieKillSpeedLevel,
            Duration = v54.Config.ZombieKillSpeedDuration
        });
        v54:PlayVoiceline("MinionSpeed", {
            Priority = 3
        });
        return true;
    else
        return;
    end;
end;
v6.Abilities = {
    Slash = {
        LayoutOrder = 1,
        Icon = "rbxassetid://120590195585579",
        KeybindType = "MainAbility",
        Callback = function(v58) --[[ Line: 154 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v9 (copy), v57 (copy), v8 (copy), v11 (copy)
            if game["Run Service"]:IsServer() then
                v58.AbilitiesDisabled = true;
                v7:Play(v58.Config.Sounds.Swing, {
                    Parent = v58.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.25
                });
                task.delay(v58.Config.SlashWindup, function() --[[ Line: 161 ]]
                    -- upvalues: v9 (ref), v58 (copy), v57 (ref), v8 (ref), v11 (ref), v7 (ref)
                    local _ = v9:CreateHitbox(v58.Player, { AbilityType = "MainAbility", IsProjectile = false,
                        Size = Vector3.new(4.5, 6, 7.5, 0),
                        CFrameOffset = CFrame.new(0, 0, -1.75),
                        Damage = function(v59) --[[ Line: 165 ]] --[[ Name: Damage ]]
                            -- upvalues: v58 (ref)
                            if v59.Name == "1x1x1x1Zombie" then
                                local l_Humanoid_1 = v59:FindFirstChild("Humanoid");
                                if l_Humanoid_1 then
                                    return l_Humanoid_1.MaxHealth;
                                end;
                            end;
                            return v58.Config.SlashDamage;
                        end,
                        Time = v58.Config.SlashLinger,
                        Knockback = 2,
                        HitMultiple = false,
                        ExecuteOnKill = true,
                        Connections = {
                            Hit = function(v61, v62) --[[ Line: 182 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v58 (ref), v8 (ref), v11 (ref), v7 (ref)
                                if v61.Name == "1x1x1x1Zombie" then
                                    v57(v58, v61);
                                    return;
                                else
                                    v57(v58, v61);
                                    v8:CreateSpeedMultiplier(v61, 1.5, "HitSpeedBonus", 1.25);
                                    v11:ApplyStatus(v61, "Poisoned", {
                                        Stackable = true,
                                        Level = v58.Config.SlashPoisonLevel,
                                        Duration = v58.Config.SlashPoisonDuration
                                    });
                                    v11:ApplyStatus(v61, "Glitched", {
                                        Stackable = true,
                                        Level = v58.Config.SlashGlitchLevel,
                                        Duration = v58.Config.SlashGlitchDuration
                                    });
                                    if v62 then
                                        v7:Play(v58.Config.Sounds.Hit, {
                                            Parent = v58.Rig.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                end);
                task.delay(1, function() --[[ Line: 202 ]]
                    -- upvalues: v58 (copy)
                    v58.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v58.Animations.Slash:Play(0.175);
                end;
                return;
            end;
        end
    },
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
    Entanglement = {
        LayoutOrder = 3,
        Icon = "rbxassetid://119069138923680",
        KeybindType = "AltAbility2",
        Callback = function(v105) --[[ Line: 509 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v42 (copy), v57 (copy), v11 (copy), l_Debris_0 (copy), v8 (copy), v12 (copy), l_ReplicatedStorage_0 (copy), v10 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v105.AbilitiesDisabled = true;
                v7:Play(v105.Config.Sounds.EntanglementActivate, {
                    Parent = v105.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.5
                });
                v53("EntangleStart", ("%*/EntangleStart"):format(script.Parent), v105);
                task.delay(0.75, function() --[[ Line: 516 ]]
                    -- upvalues: v42 (ref), v105 (copy), v57 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    v42(v105.Rig, false);
                    local function v124(v106) --[[ Line: 520 ]] --[[ Name: onEntangledHit ]]
                        -- upvalues: v57 (ref), v105 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref)
                        if v106.Name == "1x1x1x1Zombie" then
                            local l_Humanoid_2 = v106:FindFirstChild("Humanoid");
                            if l_Humanoid_2 then
                                l_Humanoid_2.Health = 0;
                            end;
                            v57(v105, v106);
                            return;
                        else
                            v57(v105, v106);
                            v7:Play(v105.Config.Sounds.Hit, {
                                Parent = v106.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.25
                            });
                            if not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors) then
                                return;
                            else
                                local l_Humanoid_3 = v106:FindFirstChild("Humanoid");
                                if l_Humanoid_3 and l_Humanoid_3.Health > 0 and v106.PrimaryPart then
                                    local l_v106_Pivot_0 = v106:GetPivot();
                                    local l_Pivot_0 = v105.Player.Character:GetPivot();
                                    local l_Magnitude_3 = (l_v106_Pivot_0.Position - l_Pivot_0.Position).Magnitude;
                                    local v112 = v105.Config.EntangelmentInFrontOffset or 2.5;
                                    local v113 = v105.Config.EntanglementMaxPullDistance or 10;
                                    local v114 = v105.Config.EntanglementPullFactor or 50;
                                    local v115 = l_Pivot_0.Position + l_Pivot_0.LookVector * v112;
                                    local v116 = nil;
                                    if l_Magnitude_3 <= v113 then
                                        v116 = v115;
                                    else
                                        local l_Unit_2 = (l_Pivot_0.Position - l_v106_Pivot_0.Position).Unit;
                                        v116 = l_v106_Pivot_0.Position + l_Unit_2 * v113;
                                    end;
                                    if (l_Pivot_0.Position - l_v106_Pivot_0.Position).Magnitude < (v116 - l_v106_Pivot_0.Position).Magnitude then
                                        v116 = v115;
                                    end;
                                    local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;
                                    local v119 = v114 * math.clamp((v116 - l_v106_Pivot_0.Position).Magnitude / 10, 0.5, 2);
                                    if v11:PlayerHasStatus(v106, "Glitched") then
                                        v119 = v119 * 1.3;
                                    end;
                                    local l_Attachment_1 = Instance.new("Attachment");
                                    l_Attachment_1.Parent = v106.PrimaryPart;
                                    local l_LinearVelocity_1 = Instance.new("LinearVelocity");
                                    l_LinearVelocity_1.Parent = v106.PrimaryPart;
                                    l_LinearVelocity_1.Attachment0 = l_Attachment_1;
                                    l_LinearVelocity_1.MaxForce = 40000;
                                    l_LinearVelocity_1.VectorVelocity = l_Unit_3 * v119;
                                    l_LinearVelocity_1.RelativeTo = Enum.ActuatorRelativeTo.World;
                                    l_Debris_0:AddItem(l_LinearVelocity_1, 0.35);
                                    l_Debris_0:AddItem(l_Attachment_1, 0.35);
                                    task.delay(0.35, function() --[[ Line: 592 ]]
                                        -- upvalues: v106 (copy)
                                        if v106.PrimaryPart then
                                            v106.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                        end;
                                    end);
                                end;
                                v8:RevealPlayerAuraTo(v105.Player, v106, v105.Config.EntanglementAuraDuration);
                                for _, v123 in v105.Config.EntanglementEffects do
                                    v11:ApplyStatus(v106, table.unpack(v123));
                                end;
                                v106:SetAttribute("Entangled", true);
                                v11:ApplyStatus(v106, "Helpless", {
                                    Level = 1,
                                    Duration = v105.Config.EntanglementHelplessDuration
                                });
                                v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });
                                v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");
                                if tostring(v106.Parent) == "Survivors" then
                                    require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v105.Player, {
                                        Action = "Landed Entanglement hit",
                                        RewardType = "RegularKillerAction"
                                    });
                                end;
                                return;
                            end;
                        end;
                    end;
                    local v125 = {
                        Size = Vector3.new(4.5, 1.75, 5, 0),
                        Damage = v105.Config.EntanglementDamage,
                        Time = v105.Config.EntanglementLifetime,
                        Knockback = 0.5,
                        HitMultiple = true,
                        PredictVelocity = false,
                        Connections = {
                            Hit = v124
                        }
                    };
                    local v126 = v105.Config.SwordsTemplate:Clone();
                    v7:Play(v105.Config.Sounds.EntanglementProjectile, {
                        Parent = v126.PrimaryPart,
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                        Volume = 0.25,
                        Looped = true,
                        RollOffMaxDistance = 40
                    });
                    local v127 = {
                        Owner = v105.Player,
                        HitboxConfig = v125,
                        Lifetime = v105.Config.EntanglementLifetime,
                        InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),
                        InitialVelocity = v105:GetPivot().LookVector * v105.Config.EntanglementSpeed,
                        Model = v126
                    };
                    v10.new(v127):Launch();
                end);
                task.delay(1.5, function() --[[ Line: 653 ]]
                    -- upvalues: v105 (copy), v42 (ref)
                    v105.AbilitiesDisabled = false;
                    v42(v105.Rig, true);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v105.Animations.Entanglement:Play(0.175, 0.9, nil);
                    v105.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v128 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_2 = v8:CreateSpeedMultiplier(v105.Player, 1, "Entanglement", 1.3, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_2, TweenInfo.new(0.45), {
                        Value = 0.1
                    }):Play();
                    task.spawn(function() --[[ Line: 674 ]]
                        -- upvalues: v105 (copy), l_v8_SpeedMultiplier_2 (copy), l_RunService_0 (ref), v128 (copy)
                        local v130 = os.clock();
                        local l_StaminaGain_0 = v105.Config.StaminaGain;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_2 and l_v8_SpeedMultiplier_2.Parent and os.clock() - v130 < 1.1 do
                            if v105.Player.Character and v105.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v128.Stamina = math.clamp(v128.Stamina + l_StaminaGain_0 * l_RunService_0.Heartbeat:Wait(), v128.MinStamina, v128.StaminaCap or v128.MaxStamina);
                                v128.__staminaChangedEvent:Fire(v128.Stamina);
                            end;
                        end;
                        if v105.Player.Character then
                            v105.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                end;
                return;
            end;
        end
    },
    UnstableEye = {
        LayoutOrder = 4,
        Icon = "rbxassetid://135373963092918",
        KeybindType = "AltAbility3",
        Callback = function(v132) --[[ Line: 721 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v11 (copy), v15 (copy), l_ReplicatedStorage_0 (copy), l_RunService_0 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
            if game["Run Service"]:IsServer() then
                v132.AbilitiesDisabled = true;
                v7:Play(v132.Config.Sounds.UnstableEyeActivate, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.6,
                    RollOffMaxDistance = 400
                });
                v7:Play(v132.Config.Sounds.UnstableEyeMode, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = 1.25,
                    Volume = 0.25
                });
                task.delay(0.9, function() --[[ Line: 729 ]]
                    -- upvalues: v132 (copy), v8 (ref), v11 (ref)
                    local l_Unstable_0 = v132.Rig.HumanoidRootPart:FindFirstChild("Unstable");
                    if l_Unstable_0 then
                        v8:EmitParticlesFromAttachment(l_Unstable_0);
                    end;
                    for _, v135 in v132.Config.UnstableEyeEffects do
                        v11:ApplyStatus(v132.Player, table.unpack(v135));
                    end;
                end);
                task.delay(1.5, function() --[[ Line: 741 ]]
                    -- upvalues: v132 (copy)
                    v132.AbilitiesDisabled = false;
                end);
                task.delay(0.9, function() --[[ Line: 746 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v137 in v15 do
                        local l_FirstChild_2 = v132.Rig.Head.EyesFlare:FindFirstChild(v137);
                        if l_FirstChild_2 then
                            l_FirstChild_2.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.1, function() --[[ Line: 756 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v140 in v15 do
                        local l_FirstChild_3 = v132.Rig.Head.EyesFlare:FindFirstChild(v140);
                        if l_FirstChild_3 then
                            l_FirstChild_3.Enabled = false;
                        end;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v132.Animations.UnstableEye:Play(0.175);
                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v142 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    if v132.__currentMultiplier then
                        v132.__currentMultiplier:Destroy();
                        v132.__currentMultiplier = nil;
                    end;
                    local l_v8_SpeedMultiplier_3 = v8:CreateSpeedMultiplier(v132.Player, 1, "UnstableEye", 1, true);
                    v132.__currentMultiplier = l_v8_SpeedMultiplier_3;
                    local v144 = nil;
                    do
                        local l_v144_0 = v144;
                        l_v144_0 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 790 ]]
                            -- upvalues: l_v8_SpeedMultiplier_3 (copy), l_v144_0 (ref), v132 (copy), v142 (copy), l_TweenService_0 (ref)
                            if not l_v8_SpeedMultiplier_3 or not l_v8_SpeedMultiplier_3.Parent then
                                if l_v144_0 then
                                    l_v144_0:Disconnect();
                                    l_v144_0 = nil;
                                end;
                                if v132.Player.Character then
                                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                                end;
                                return;
                            elseif v142.IsSprinting then
                                local v146 = v132.Config.Speed / v132.Config.SprintSpeed;
                                l_TweenService_0:Create(l_v8_SpeedMultiplier_3, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Value = v146
                                }):Play();
                                return;
                            else
                                l_v8_SpeedMultiplier_3.Value = 1;
                                return;
                            end;
                        end);
                        task.delay(1, function() --[[ Line: 814 ]]
                            -- upvalues: l_v144_0 (ref), v132 (copy)
                            if l_v144_0 then
                                l_v144_0:Disconnect();
                                l_v144_0 = nil;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        task.spawn(function() --[[ Line: 827 ]]
                            -- upvalues: v132 (copy), l_v8_SpeedMultiplier_3 (copy), l_RunService_0 (ref), v142 (copy)
                            local v147 = v132.Config.StaminaGain * 1.05;
                            task.wait(0.2);
                            while l_v8_SpeedMultiplier_3 and l_v8_SpeedMultiplier_3.Parent do
                                if v132.Player.Character and v132.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                    l_RunService_0.Heartbeat:Wait();
                                else
                                    v142.Stamina = math.clamp(v142.Stamina + v147 * l_RunService_0.Heartbeat:Wait(), v142.MinStamina, v142.StaminaCap or v142.MaxStamina);
                                    v142.__staminaChangedEvent:Fire(v142.Stamina);
                                end;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        local l_UnstableEyeVignette_0 = v132.Config.UnstableEyeVignette;
                        local v149 = l_UnstableEyeVignette_0 and l_UnstableEyeVignette_0:Clone();
                        local v150 = v149 and v149:FindFirstChildOfClass("ImageLabel");
                        if l_UnstableEyeVignette_0 and v149 and v150 then
                            v150.ImageTransparency = 1;
                            l_Debris_0:AddItem(v149, 3);
                            v149.Parent = v132.Player.PlayerGui;
                        end;
                        local l_v8_FOVMultiplier_1 = v8:CreateFOVMultiplier(v132.Player, 1, "UnstableEye");
                        l_Debris_0:AddItem(l_v8_FOVMultiplier_1, 1.5);
                        l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = 0.9
                        }):Play();
                        task.delay(0.85, function() --[[ Line: 883 ]]
                            -- upvalues: l_v8_FOVMultiplier_1 (copy), v150 (copy), l_TweenService_0 (ref)
                            l_v8_FOVMultiplier_1.Value = 0.86;
                            if v150 then
                                v150.ImageTransparency = 0.3;
                                l_TweenService_0:Create(v150, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    ImageTransparency = 1
                                }):Play();
                            end;
                            l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                Value = 1
                            }):Play();
                        end);
                        task.delay(0.9, function() --[[ Line: 914 ]]
                            -- upvalues: v8 (ref), v132 (copy)
                            for _, v153 in pairs(workspace.Players.Survivors:GetChildren()) do
                                local l_Humanoid_4 = v153:FindFirstChild("Humanoid");
                                if l_Humanoid_4 then
                                    for _, v156 in pairs(v153:GetDescendants()) do
                                        if v156:IsA("Highlight") and v156.Name == "PlayerAura" then
                                            v156:Destroy();
                                        end;
                                    end;
                                    local v157 = l_Humanoid_4.Health / l_Humanoid_4.MaxHealth;
                                    local v158 = Color3.fromHSV(v157 / 3, 0.6, 1);
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration, v158);
                                else
                                    for _, v160 in pairs(v153:GetDescendants()) do
                                        if v160:IsA("Highlight") and v160.Name == "PlayerAura" then
                                            v160:Destroy();
                                        end;
                                    end;
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration);
                                end;
                            end;
                        end);
                    end;
                end;
                return;
            end;
        end
    },
    RejuvenateTheRotten = {
        LayoutOrder = 5,
        Icon = "rbxassetid://102037518703784",
        KeybindType = "AltAbility4",
        Charges = 0,
        Callback = function(v161) --[[ Line: 951 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v8 (copy), l_ReplicatedStorage_0 (copy), v11 (copy), v15 (copy)
            if game["Run Service"]:IsServer() then
                v161.AbilitiesDisabled = true;
                v7:Play(v161.Config.Sounds.RejuvenateTheRottenActivate, {
                    Parent = v161.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75
                });
                task.delay(1, function() --[[ Line: 960 ]]
                    -- upvalues: v161 (copy), v53 (ref), v7 (ref), v8 (ref), l_ReplicatedStorage_0 (ref), v11 (ref)
                    local l_PrimaryPart_0 = v161.Rig.PrimaryPart;
                    local l_pairs_0 = pairs;
                    local v164 = v161.KilledLocations or {};
                    for v165, v166 in l_pairs_0(v164) do
                        v161.KilledLocations[v165] = nil;
                        task.spawn(function() --[[ Line: 965 ]]
                            -- upvalues: v161 (ref), v53 (ref), v7 (ref), v8 (ref), v166 (copy), l_PrimaryPart_0 (copy), l_ReplicatedStorage_0 (ref), v11 (ref)
                            local v167 = nil;
                            if v161.Behavior.GetZombie then
                                v167 = v53("GetZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161);
                            end;
                            if not v167 or not v161.Behavior.GetZombie then
                                v167 = v161.Config.ZombieTemplate:IsA("Model") and v161.Config.ZombieTemplate:Clone() or v161.Config.ZombieTemplate:GetChildren()[math.random(1, #v161.Config.ZombieTemplate:GetChildren())]:Clone();
                            end;
                            v167:SetAttribute("ExecutionsDisabled", true);
                            v167:SetAttribute("OverrideRagdollValidation", true);
                            v167.Name = "1x1x1x1Zombie";
                            v167:SetAttribute("HitboxPriority", 0);
                            v167.PrimaryPart.Anchored = true;
                            v167.Humanoid.Health = v161.Config.ZombieHealth;
                            v167.Humanoid.EvaluateStateMachine = false;
                            v167.Parent = workspace.Map.Ingame;
                            v53("SummonZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161, v167);
                            local l_Highlight_0 = Instance.new("Highlight");
                            l_Highlight_0.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                            l_Highlight_0.FillColor = Color3.fromRGB(0, 100, 0);
                            l_Highlight_0.OutlineColor = Color3.fromRGB(0, 150, 0);
                            l_Highlight_0.FillTransparency = 0.5;
                            l_Highlight_0.OutlineTransparency = 0;
                            l_Highlight_0.Adornee = v167;
                            local l_PlayerGui_0 = v161.Player:FindFirstChild("PlayerGui");
                            if l_PlayerGui_0 then
                                local l_ZombieHighlights_0 = l_PlayerGui_0:FindFirstChild("ZombieHighlights");
                                if not l_ZombieHighlights_0 then
                                    l_ZombieHighlights_0 = Instance.new("Folder");
                                    l_ZombieHighlights_0.Name = "ZombieHighlights";
                                    l_ZombieHighlights_0.Parent = l_PlayerGui_0;
                                end;
                                l_Highlight_0.Parent = l_ZombieHighlights_0;
                            else
                                l_Highlight_0.Parent = v167;
                            end;
                            v167.AncestryChanged:Connect(function() --[[ Line: 1012 ]]
                                -- upvalues: v167 (ref), l_Highlight_0 (copy)
                                if not v167.Parent then
                                    l_Highlight_0:Destroy();
                                end;
                            end);
                            local v171 = v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionIdle, {
                                Parent = v167.PrimaryPart,
                                Looped = true,
                                Volume = 0
                            });
                            game.TweenService:Create(v171, TweenInfo.new(2.5), {
                                Volume = 0.5
                            }):Play();
                            v8:FixCharacter(v167, "Killers");
                            v8:AddHitboxes(v167, "Killers");
                            local v172 = {};
                            for v173, v174 in pairs(v161.Config.ZombieAnimations) do
                                v172[v173] = v8:LoadAnimationFromID(v167, v174);
                            end;
                            v172.Summon:Play(0);
                            v172.Idle:Play(0);
                            local l_lookAt_0 = CFrame.lookAt;
                            local l_v166_0 = v166;
                            local v177 = Vector3.new(l_PrimaryPart_0.Position.X, v166.Y, l_PrimaryPart_0.Position.Z);
                            v167:SetPrimaryPartCFrame(l_lookAt_0(l_v166_0, v177));
                            v7:Play(v161.Config.Sounds.RejuvenateTheRottenRevive, {
                                Parent = v167.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.5
                            });
                            local v178 = false;
                            v172.Summon.Stopped:Connect(function() --[[ Line: 1041 ]]
                                -- upvalues: v178 (ref)
                                v178 = true;
                            end);
                            local v179 = 0;
                            while not v178 and v167.Parent and v167.Humanoid.Health > 0 do
                                v179 = v179 + task.wait();
                            end;
                            if not v167.Parent or v167.Humanoid.Health <= 0 then
                                return;
                            else
                                l_lookAt_0 = "";
                                v167.Humanoid.Running:Connect(function(v180) --[[ Line: 1059 ]]
                                    -- upvalues: v167 (ref), v161 (ref), l_lookAt_0 (ref), v172 (copy)
                                    if v180 > 0.01 then
                                        if v167.Humanoid.WalkSpeed == v161.Config.ZombieWalkSpeed and l_lookAt_0 ~= "Walk" then
                                            v172.Walk:Play();
                                            v172.Run:Stop();
                                            return;
                                        elseif v167.Humanoid.WalkSpeed == v161.Config.ZombieSprintSpeed and l_lookAt_0 ~= "Run" then
                                            v172.Walk:Stop();
                                            v172.Run:Play();
                                            return;
                                        end;
                                    else
                                        l_lookAt_0 = "";
                                        v172.Walk:Stop();
                                        v172.Run:Stop();
                                    end;
                                end);
                                task.spawn(function() --[[ Line: 1078 ]]
                                    -- upvalues: v161 (ref), v167 (ref), v7 (ref)
                                    local l_ZombieSounds_0 = v161.Config.ZombieSounds;
                                    if l_ZombieSounds_0 then
                                        local v182 = #l_ZombieSounds_0;
                                        while v167.Parent and v167.PrimaryPart do
                                            v7:Play(l_ZombieSounds_0[math.random(1, v182)], {
                                                Parent = v167.PrimaryPart,
                                                Volume = 0.4,
                                                PlaybackSpeed = Random.new():NextNumber(0.8, 2)
                                            });
                                            task.wait(math.random(10, 25));
                                        end;
                                    end;
                                end);
                                v167.PrimaryPart.Anchored = false;
                                v167.Humanoid.EvaluateStateMachine = true;
                                task.spawn(function() --[[ Line: 1094 ]]
                                    -- upvalues: l_ReplicatedStorage_0 (ref), v167 (ref), v161 (ref), v172 (copy), v7 (ref), v11 (ref), v8 (ref), v171 (copy)
                                    local v183 = require(l_ReplicatedStorage_0.Modules.Actors);
                                    local v184 = 0;
                                    local v185 = math.random(6, 12);
                                    local v186 = nil;
                                    local v187 = nil;
                                    local v188 = require(l_ReplicatedStorage_0.Modules.SimplePath).new(v167);
                                    v167:AddTag("Ragdoll");
                                    while v167.Parent and v167.PrimaryPart and v167.Humanoid.Health > 0 do
                                        if v186 and v186.PrimaryPart and v186.Humanoid.Health > 0 and not v186:GetAttribute("Undetectable") then
                                            local l_Magnitude_4 = (v186.PrimaryPart.Position - v167.PrimaryPart.Position).Magnitude;
                                            if l_Magnitude_4 <= v161.Config.ZombieAttackRange then
                                                v172.Attack:Play();
                                                v7:Play(v161.Config.Sounds.Swing, {
                                                    Parent = v167.PrimaryPart,
                                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                                    Volume = 0.25
                                                });
                                                local l_Humanoid_5 = v186:FindFirstChild("Humanoid");
                                                if l_Humanoid_5 then
                                                    v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionHit, {
                                                        Parent = v167.PrimaryPart
                                                    });
                                                    local l_Parent_0 = l_Humanoid_5.Parent;
                                                    local v192 = v11:PlayerHasStatus(l_Parent_0, "Glitched");
                                                    for _, v194 in v161.Config.ZombieAttackEffects do
                                                        v11:ApplyStatus(l_Parent_0, table.unpack(v194));
                                                    end;
                                                    if v192 then
                                                        v8:ApplyDamage(l_Parent_0, v161.Config.ZombieAttackDamage, nil, v161.Rig);
                                                    else
                                                        l_Humanoid_5.Health = math.max(1, l_Humanoid_5.Health - v161.Config.ZombieAttackDamage);
                                                    end;
                                                    v8:RevealPlayerAuraTo(v161.Player, l_Parent_0, v161.Config.ZombieRevealTime);
                                                end;
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = nil;
                                                end;
                                                task.wait(v161.Config.ZombieAttackCooldown);
                                                continue;
                                            elseif v161.Config.ZombieLoseFocusRange <= l_Magnitude_4 then
                                                v186 = nil;
                                                v187 = nil;
                                                v188:Stop();
                                            else
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = os.clock();
                                                end;
                                                v167.Humanoid.WalkSpeed = v161.Config.ZombieSprintSpeed;
                                                v188:Run(v186.PrimaryPart.Position);
                                            end;
                                        else
                                            v186 = nil;
                                            v187 = nil;
                                            v167.Humanoid.WalkSpeed = v161.Config.ZombieWalkSpeed;
                                        end;
                                        local l_v8_ClosestPlayerFromPosition_0 = v8:GetClosestPlayerFromPosition(v167.PrimaryPart.Position, {
                                            PlayerSelection = "Survivors",
                                            MaxDistance = v161.Config.ZombieTargetRange
                                        });
                                        if l_v8_ClosestPlayerFromPosition_0 then
                                            v186 = l_v8_ClosestPlayerFromPosition_0;
                                            local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(l_v8_ClosestPlayerFromPosition_0);
                                            v187 = l_PlayerFromCharacter_0 and v183.CurrentActors[l_PlayerFromCharacter_0];
                                        end;
                                        if v185 <= v184 then
                                            v184 = 0;
                                            v185 = math.random(6, 12);
                                            v167.Humanoid:MoveTo(v167.PrimaryPart.Position + Vector3.new(math.random(-80, 80), 0, math.random(-80, 80)));
                                        end;
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                                        v184 = v184 + game["Run Service"].Heartbeat:Wait();
                                    end;
                                    if v171 and v171.Parent then
                                        game.TweenService:Create(v171, TweenInfo.new(0.8), {
                                            PlaybackSpeed = 0
                                        }):Play();
                                    end;
                                    if v188 then
                                        v188:Destroy();
                                    end;
                                end);
                                return;
                            end;
                        end);
                    end;
                end);
                task.delay(v161.Config.RejuvenateEndlag, function() --[[ Line: 1214 ]]
                    -- upvalues: v161 (copy)
                    v161.AbilitiesDisabled = false;
                end);
                task.delay(0.98, function() --[[ Line: 1219 ]]
                    -- upvalues: v15 (ref), v161 (copy), v7 (ref)
                    for _, v198 in v15 do
                        local l_FirstChild_4 = v161.Rig.Head.EyesFlare:FindFirstChild(v198);
                        if l_FirstChild_4 then
                            l_FirstChild_4.Enabled = true;
                        end;
                    end;
                    for v200 = 1, 6 do
                        v161.Rig.HumanoidRootPart["Chain" .. v200]["Chain" .. v200].Enabled = true;
                        v7:Play(v161.Config.Sounds.Chains, {
                            Parent = v161.Rig.PrimaryPart,
                            PlaybackSpeed = 0.75,
                            Volume = 0.1
                        });
                    end;
                end);
                task.delay(1.35, function() --[[ Line: 1234 ]]
                    -- upvalues: v15 (ref), v161 (copy)
                    for _, v202 in v15 do
                        local l_FirstChild_5 = v161.Rig.Head.EyesFlare:FindFirstChild(v202);
                        if l_FirstChild_5 then
                            l_FirstChild_5.Enabled = false;
                        end;
                    end;
                end);
                task.delay(1.98, function() --[[ Line: 1245 ]]
                    -- upvalues: v161 (copy)
                    v161.Rig.HumanoidRootPart["Chain" .. 1]["Chain" .. 1].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 2]["Chain" .. 2].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 3]["Chain" .. 3].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 4]["Chain" .. 4].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 5]["Chain" .. 5].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 6]["Chain" .. 6].Enabled = false;
                end);
                task.delay(2.1, function() --[[ Line: 1251 ]]

                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v161.Animations.RejuvenateTheRotten:Play(0.175);
                    v8:CreateSpeedMultiplier(v161.Player, 0.01, "RejuvenateTheRotten", v161.Config.RejuvenateEndlag, true);
                end;
                return;
            end;
        end
    }
};
v6.Created = function(_, v205) --[[ Line: 1267 ]] --[[ Name: Created ]]
    -- upvalues: v12 (copy), v53 (copy)
    if game["Run Service"]:IsServer() then
        v205.KilledLocations = {};
        local function v209(v206) --[[ Line: 1282 ]] --[[ Name: setDeathConnection ]]
            -- upvalues: v205 (copy)
            local l_Humanoid_6 = v206:FindFirstChild("Humanoid");
            local l_PrimaryPart_1 = v206.PrimaryPart;
            if l_Humanoid_6 and l_PrimaryPart_1 then
                l_Humanoid_6.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (ref), l_PrimaryPart_1 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_1.Position);
                end);
            end;
        end;
        for _, v211 in pairs(workspace.Players.Survivors:GetChildren()) do
            local l_Humanoid_7 = v211:FindFirstChild("Humanoid");
            local l_PrimaryPart_2 = v211.PrimaryPart;
            if l_Humanoid_7 and l_PrimaryPart_2 then
                l_Humanoid_7.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (copy), l_PrimaryPart_2 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_2.Position);
                end);
            end;
        end;
        local v214 = nil;
        v214 = workspace.Players.Survivors.ChildAdded:Connect(v209);
        v205.Rig.AncestryChanged:Connect(function(_, v216) --[[ Line: 1300 ]]
            -- upvalues: v214 (ref)
            if not v216 then
                v214:Disconnect();
                v214 = nil;
            end;
        end);
        if not v205.Config.HighlightDisabled then
            local l_Highlight_1 = Instance.new("Highlight");
            l_Highlight_1.DepthMode = Enum.HighlightDepthMode.Occluded;
            l_Highlight_1.Parent = v205.Rig;
            for v218, v219 in pairs(v205.Config.HighlightProperties) do
                l_Highlight_1[v218] = v219;
            end;
        end;
        v205:SetCooldownOf("UnstableEye", v205.Config.UnstableEyeCooldown / 2);
        return;
    else
        if game["Run Service"]:IsClient() then
            v12:SetConnection("Entangled", "REMOTE_EVENT", function() --[[ Line: 1319 ]]
                -- upvalues: v53 (ref), v205 (copy)
                v53("cl_Entangled", "feel my entanglement", v205);
            end);
        end;
        return;
    end;
end;
v6.OnIntroduction = function(_, v221, v222, v223) --[[ Line: 1332 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: v14 (copy), l_Debris_0 (copy), v15 (copy), v8 (copy)
    v14:SetCustomLighting(v221.Config.IntroLighting);
    local v224 = v221.Config.IntroHeadTemplate:Clone();
    v224:SetPrimaryPartCFrame(v222:WaitForChild("Right Arm").CFrame * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, 0.9, 0.1));
    v224.ArmWeld.Part0 = v222:WaitForChild("Right Arm");
    v224.Parent = workspace;
    l_Debris_0:AddItem(v224, 5);
    task.delay(0.92, function() --[[ Line: 1342 ]]
        -- upvalues: v224 (copy)
        local l_Root_0 = v224:FindFirstChild("Root");
        local v226 = l_Root_0 and l_Root_0:FindFirstChild("Blood");
        if v226 then
            v226:Emit(30);
        end;
    end);
    task.delay(0.94, function() --[[ Line: 1350 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v228 in v15 do
            local l_FirstChild_6 = v221.Rig.Head.EyesFlare:FindFirstChild(v228);
            if l_FirstChild_6 then
                l_FirstChild_6.Enabled = true;
            end;
        end;
    end);
    task.delay(0.966, function() --[[ Line: 1362 ]]
        -- upvalues: v224 (copy)
        v224.Head:Destroy();
        v224.Hair:Destroy();
    end);
    task.delay(1.2, function() --[[ Line: 1368 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v231 in v15 do
            local l_FirstChild_7 = v221.Rig.Head.EyesFlare:FindFirstChild(v231);
            if l_FirstChild_7 then
                l_FirstChild_7.Enabled = false;
            end;
        end;
    end);
    v8:CreateFOVMultiplier(game.Players.LocalPlayer, 0.6, "1x1x1x1IntroScene", v223);
    task.delay(v223, function() --[[ Line: 1383 ]]
        -- upvalues: v14 (ref)
        v14:SetAsCurrentLighting();
    end);
end;
v6.OnKill = function(v233, v234) --[[ Line: 1388 ]] --[[ Name: OnKill ]]
    -- upvalues: v13 (copy)
    if v234.Name == "Shedletsky" then
        v13:IncrementAchievementProgress(v233.Player, "1x1x1x1Hunt");
    end;
end;
v6.OnExecution = function(_, v236, v237) --[[ Line: 1394 ]] --[[ Name: OnExecution ]]
    local l_Sword_0 = v237:FindFirstChild("Sword");
    local l_Humanoid_8 = v237:FindFirstChild("Humanoid");
    local l_Head_0 = v237:FindFirstChild("Head");
    local v241 = require(game.ReplicatedStorage.Modules.Ragdolls);
    if v237.Name == "Shedletsky" then
        l_Sword_0.Transparency = 0;
        local _ = workspace:GetServerTimeNow() + 3.23;
        task.delay(3.23, function() --[[ Line: 1404 ]]
            -- upvalues: l_Humanoid_8 (copy), v241 (copy), v237 (copy), l_Head_0 (copy)
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = Vector3.new(0, 50, 0, 0),
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
                local l_ipairs_0 = ipairs;
                local v244 = v237 and v237:GetChildren() or {};
                for _, v246 in l_ipairs_0(v244) do
                    if v246:IsA("Accessory") then
                        v246:Destroy();
                    end;
                end;
                if l_Head_0 then
                    l_Head_0:Destroy();
                end;
            end;
        end);
        return;
    else
        local _ = workspace:GetServerTimeNow() + 2;
        task.delay(2, function() --[[ Line: 1423 ]]
            -- upvalues: v236 (copy), l_Humanoid_8 (copy), v241 (copy), v237 (copy)
            local l_FirstChild_8 = v236.Rig["Left Arm"]:FindFirstChild("Blood", true);
            if l_FirstChild_8 then
                l_FirstChild_8.Enabled = true;
                task.delay(0.2, function() --[[ Line: 1427 ]]
                    -- upvalues: l_FirstChild_8 (copy)
                    l_FirstChild_8.Enabled = false;
                end);
            end;
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = v236.Rig.PrimaryPart.CFrame.LookVector.Unit * 35,
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
            end;
        end);
        return;
    end;
end;
v6.OnVictory = function(_, v250, v251, v252, v253) --[[ Line: 1441 ]] --[[ Name: OnVictory ]]
    -- upvalues: v14 (copy), v8 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_LocalPlayer_0 = game.Players.LocalPlayer;
    if v250 == "Start" then
        v14:SetCustomLighting(v251.Config.OutroLighting);
        local v255 = os.clock();
        local l_OutroVFXFolder_0 = v251.Config.OutroVFXFolder;
        local _ = v251.Cache.VictoryKillerTrack;
        local l_VictoryCameraTrack_0 = v251.Cache.VictoryCameraTrack;
        local v259 = {};
        task.spawn(function() --[[ Line: 1454 ]]
            -- upvalues: l_OutroVFXFolder_0 (copy), v252 (copy), v259 (copy), l_VictoryCameraTrack_0 (copy), v8 (ref), v255 (copy), l_TweenService_0 (ref)
            local v260 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
            local l_Dummies_0 = v260:FindFirstChild("Dummies");
            if v260 and l_Dummies_0 then
                for _, v263 in ipairs(l_OutroVFXFolder_0:GetChildren()) do
                    if v263:IsA("Attachment") then
                        local l_v263_Attribute_0 = v263:GetAttribute("adornee");
                        local l_v263_Attribute_1 = v263:GetAttribute("dummyName");
                        local v266 = l_v263_Attribute_1 and v260.Dummies[l_v263_Attribute_1] or v252;
                        local v267 = v263:Clone();
                        v267.Parent = v266[l_v263_Attribute_0];
                        v259[v263.Name] = v267;
                    end;
                end;
                l_VictoryCameraTrack_0:GetMarkerReachedSignal("emit"):Connect(function(v268) --[[ Line: 1473 ]]
                    -- upvalues: v259 (ref), v8 (ref)
                    assert(v259[v268], (("No attachment called %* in VFX folder."):format(v268)));
                    v8:EmitParticles(v259[v268]);
                end);
                local v269 = os.clock() - v255;
                local l_Shockwave_0 = v260.Shockwave;
                task.delay(math.max(0.1, 1.1 - v269), function() --[[ Line: 1482 ]]
                    -- upvalues: l_TweenService_0 (ref), l_Shockwave_0 (copy), v260 (copy)
                    local v271 = l_TweenService_0:Create(l_Shockwave_0.Root, TweenInfo.new(0.4), {
                        CFrame = v260.ShockwaveHitPoint.CFrame
                    });
                    v271:Play();
                    v271.Completed:Wait();
                    local v272 = 0.02;
                    while l_Shockwave_0 and l_Shockwave_0.Parent do
                        l_Shockwave_0:PivotTo(l_Shockwave_0:GetPivot() * CFrame.new(0, 0, v272 * -70));
                        v272 = task.wait();
                    end;
                end);
            end;
        end);
        task.spawn(function() --[[ Line: 1498 ]]
            -- upvalues: l_TweenService_0 (ref)
            local v273 = game.Lighting:WaitForChild("1xCC", 5);
            if v273 then
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Saturation = 0.125
                }):Play();
                task.wait(2.8);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.2,
                    Brightness = 0.04,
                    TintColor = Color3.new(0.666667, 1, 0.717647)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0.04,
                    Saturation = 0.4,
                    TintColor = Color3.new(1, 0.309804, 0.309804)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0,
                    Saturation = 0,
                    TintColor = Color3.new(1, 1, 1)
                }):Play();
                task.wait(1.3);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.1,
                    Brightness = -0.1
                }):Play();
                task.wait(0.3);
                l_TweenService_0:Create(v273, TweenInfo.new(1.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Contrast = 0.3,
                    Brightness = 0.2,
                    Saturation = 0.3,
                    TintColor = Color3.new(0.721569, 1, 0.752941)
                }):Play();
            end;
        end);
        local l_CurrentCamera_0 = workspace.CurrentCamera;
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", true);
        l_RunService_0:BindToRenderStep("1x1x1x1Outro", 1, function() --[[ Line: 1543 ]]
            -- upvalues: l_CurrentCamera_0 (copy)
            l_CurrentCamera_0.FieldOfView = 50;
        end);
        v8:PlayDummyCutsceneAnimations(v251, v253, "Victory");
        return;
    else
        l_RunService_0:UnbindFromRenderStep("1x1x1x1Outro");
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", nil);
        v14:SetAsCurrentLighting();
        return;
    end;
end;
v6.cl_Entangled = function(v275) --[[ Line: 1556 ]] --[[ Name: cl_Entangled ]]
    -- upvalues: v8 (copy), l_Debris_0 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_v8_SettingValue_0 = v8:GetSettingValue("EpilepsyMode", game.Players.LocalPlayer);
    local function v283(v277) --[[ Line: 1559 ]] --[[ Name: generate ]]
        -- upvalues: l_v8_SettingValue_0 (copy)
        local v278 = {};
        for _ = 1, 18 do
            local v280 = Random.new();
            local v281 = v280:NextInteger(0, 1);
            local v282 = Instance.new("Frame", v277);
            v282.Size = UDim2.fromScale(v280:NextNumber() / 2 + 0.2 + (l_v8_SettingValue_0 and 0.1 or 0), v280:NextNumber() / 3 + 0.15 + (l_v8_SettingValue_0 and 0.05 or 0));
            v282.BackgroundColor3 = l_v8_SettingValue_0 and Color3.new(0, 0, 0) or Color3.new(v281 / 8, math.clamp(v281 - v280:NextNumber(0, 0.1), 0, 1), v281 / 8);
            v282.Position = UDim2.fromScale(v280:NextNumber(), v280:NextNumber());
            v282.AnchorPoint = Vector2.new(0.5, 0.5);
            v282.BorderSizePixel = 0;
            v282.ZIndex = 3;
            table.insert(v278, v282);
        end;
        return v278;
    end;
    local l_PopupsFolder_0 = v275.Config.PopupsFolder;
    local v285 = {};
    for _ = 1, v275.Config.EntanglementPopupCount do
        local l_l_PopupsFolder_0_Children_0 = l_PopupsFolder_0:GetChildren();
        local v288 = l_l_PopupsFolder_0_Children_0[math.random(1, #l_l_PopupsFolder_0_Children_0)];
        local l_ImageLabel_1 = Instance.new("ImageLabel");
        for _, v291 in ipairs({
            "Image",
            "Size",
            "BackgroundTransparency",
            "AnchorPoint",
            "ImageColor3"
        }) do
            l_ImageLabel_1[v291] = v288[v291];
        end;
        table.insert(v285, l_ImageLabel_1);
    end;
    local l_TemporaryUI_0 = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI");
    for _, v294 in pairs(v285) do
        local v295 = {};
        local v296 = math.random(120, 260) / 100;
        local v297 = TweenInfo.new(v296 - 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In);
        local v298 = math.random(90, 130) / 100;
        local v299 = UDim2.fromOffset(v294.Size.X.Offset * v298, v294.Size.Y.Offset * v298);
        v294.Name = "1x1x1x1Popup";
        v294.ImageTransparency = 1;
        v294.Selectable = false;
        v294.Size = v299;
        v294.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(math.random(-100, 100) / 300, math.random(-100, 100) / 300);
        v294:SetAttribute("OGPos", v294.Position);
        v294.Parent = l_TemporaryUI_0;
        l_Debris_0:AddItem(v294, v296);
        do
            local l_v295_0 = v295;
            task.spawn(function() --[[ Line: 1612 ]]
                -- upvalues: v294 (copy), l_TemporaryUI_0 (copy), l_v295_0 (ref), v283 (copy), l_TweenService_0 (ref), v297 (copy)
                local v301 = os.clock();
                while v294 and v294.Parent == l_TemporaryUI_0 and os.clock() - v301 < 0.15 do
                    for _, v303 in ipairs(l_v295_0) do
                        v303:Destroy();
                    end;
                    table.clear(l_v295_0);
                    l_v295_0 = v283(v294);
                    task.wait();
                end;
                v294.ImageTransparency = 0;
                l_TweenService_0:Create(v294, v297, {
                    ImageTransparency = 1
                }):Play();
                for _, v305 in ipairs(l_v295_0) do
                    v305:Destroy();
                end;
            end);
        end;
    end;
    local v306 = os.clock();
    local v312 = l_RunService_0.RenderStepped:Connect(function(_) --[[ Line: 1632 ]]
        -- upvalues: v285 (copy), v306 (copy)
        for _, v309 in pairs(v285) do
            if v309 and v309.Parent then
                local l_v309_Attribute_0 = v309:GetAttribute("OGPos");
                local v311 = os.clock() - v306;
                v309.Position = l_v309_Attribute_0 + UDim2.fromScale(math.random(-100, 100) / (10000 + v311 * 12000), math.random(-100, 100) / (10000 + v311 * 12000));
            end;
        end;
    end);
    task.delay(3, function() --[[ Line: 1642 ]]
        -- upvalues: v312 (copy)
        v312:Disconnect();
    end);
end;
return v6;
]========]
end
do local object=game
object=object:FindFirstChild([========[
ServerStorage]========])or child(object,[========[
ServerStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Assets]========])or child(object,[========[
Assets]========],"ModuleScript")
object=object:FindFirstChild([========[
Killers]========])or child(object,[========[
Killers]========],"ModuleScript")
object=object:FindFirstChild([========[
1x1x1x1]========])or child(object,[========[
1x1x1x1]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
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
    Speed = 8, 
    HighlightDisabled = false, 
    HighlightProperties = {
        FillColor = Color3.fromRGB(74, 74, 74), 
        OutlineColor = Color3.new(), 
        FillTransparency = 15, 
        OutlineTransparency = 0.95
    }, 
    SprintSpeed = 27, 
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
    MassInfectionCooldown = 15, 
    MassInfectionSlashDamage = 25, 
    MassInfectionSpeedMultDist = NumberRange.new(0, 40), 
    MassInfectionSpeedMult = NumberRange.new(1.1, 1.25), 
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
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
    MassInfectionShockwaveSpeed = 100, 
    MassInfectionShockwaveLunge = 42, 
    MassInfectionShockwaveLifetime = 6, 
    MassInfectionShockwaveDamage = 30, 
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
    EntanglementCooldown = 15, 
    EntanglementSpeed = 125, 
    EntanglementLifetime = 1, 
    EntanglementDamage = 10, 
    EntanglementPullFactor = 40.92, 
    EntangelmentInFrontOffset = 2.5, 
    EntanglementMaxPullDistance = 15, 
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
    EntanglementHelplessDuration = 6, 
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
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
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
    ZombieTargetRange = 24, 
    ZombieLoseFocusRange = 40, 
    ZombieKillSpeedLevel = 1, 
    ZombieKillSpeedDuration = 8, 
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
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"
};
v16 = {
    Header = "ENTANGLEMENT", 
    Quote = "\"I joined him in Crossroads, and it started raining heads saying things along the lines of \"He's coming back!\" and \"1x1x1x1 is coming for you!\" and the likes.\" - Roblox Admin", 
    Text = ("Cooldown: %*s\n"):format(v7.EntanglementCooldown) .. ("Damage: %*\n"):format(v7.EntanglementDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.EntanglementLifetime) .. ("Following a windup of 0.75s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> throws his two swords forwards at a speed of %* studs per second.\n"):format(v7.EntanglementSpeed) .. "Upon hitting a survivor, they will be completely unable to move for 1s and popups will appear on their screen.\n" .. "Additionally, hit survivors are slightly pulled towards <font color=\"rgb(50,225,50)\">1x1x1x1</font> and are inflicted with <b>Glitched I</b> and <b>Helpless I</b> for 6s.\n" .. "The strength of the pull is increased by 50% if <b>ENTANGLEMENT</b> hits a survivor already inflicted with <b>Glitched</b>.\n" .. ("Survivors hit by <b>ENTANGLEMENT</b> have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s.\n"):format(v7.EntanglementAuraDuration)
};
v17 = {
    Header = "UNSTABLE EYE", 
    Quote = "<b>\"I see you.\"</b>", 
    Text = ("Cooldown: %*s\n"):format(v7.UnstableEyeCooldown) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> digs into his glaring red eye and tears at it, inflicting himself with multiple buffs & debuffs afterwards.\n" .. ("Reveals the auras of all living players to you for %*s while also applying <b>Speed II</b> for 1.25s and <b>Blindness III</b> for 7s.\n"):format(v7.UnstableEyeAuraDuration) .. "The aura reveal of this ability displays the amount of health the revealed player has upon use, starting at green for full health and scaling down to red at very low health.\n" .. "This ability is able to be heard by every survivor when used regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "This ability starts on a 12.5s cooldown at the beginning of the game.\n"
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
local v29 = "Although the zombies are loyal to <font color=\"rgb(50,225,50)\">1x1x1x1</font>, <font color=\"rgb(50,225,50)\">1x1x1x1</font> can kill them to gain <b>Speed %*</b> for %*s. However, <b>MASS INFECTION</b> will not kill them.\n";
local l_ZombieKillSpeedLevel_0 = v7.ZombieKillSpeedLevel;
v18.Text = v20 .. v21 .. v27 .. v22 .. v28 .. v24 .. v29:format(require(game.ReplicatedStorage.Modules.Util):IntToRoman(l_ZombieKillSpeedLevel_0), v7.ZombieKillSpeedDuration) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> is unable to ressurect players that he has already resurrected with a previous use of the ability.\n" .. "This ability starts off with 0 charges and a charge is given on kill. Max of 1 charge.\n";
v6(v10, 1, v11, v12, v13, v14, v15, v26, v16, v17, v18);
v7.Information = v10;
return v7;]========]
end
do local object=game
object=object:FindFirstChild([========[
ServerStorage]========])or child(object,[========[
ServerStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Assets]========])or child(object,[========[
Assets]========],"ModuleScript")
object=object:FindFirstChild([========[
Killers]========])or child(object,[========[
Killers]========],"ModuleScript")
object=object:FindFirstChild([========[
1x1x1x1]========])or child(object,[========[
1x1x1x1]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_Debris_0 = game:GetService("Debris");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local _ = game:GetService("UserInputService");
local v6 = {};
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Util);
local v9 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v10 = require(l_ReplicatedStorage_0.Modules.Projectiles);
local v11 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v12 = require(l_ReplicatedStorage_0.Modules.Network);
local v13 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v14 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v15 = {
    "Big",
    "Flames",
    "Shockwave",
    "Small :D",
    "SmokeBLACK",
    "SmokeRed"
};
local function _(v16) --[[ Line: 29 ]] --[[ Name: hasGlitched ]]
    -- upvalues: v11 (copy)
    return v11:PlayerHasStatus(v16, "Glitched");
end;
local function _(v18, v19, v20, v21, v22) --[[ Line: 34 ]] --[[ Name: pull ]]
    -- upvalues: v11 (copy), l_Debris_0 (copy)
    local l_Humanoid_0 = v18:FindFirstChild("Humanoid");
    if not l_Humanoid_0 or l_Humanoid_0.Health <= 0 or not v18.PrimaryPart then
        return;
    else
        local l_v18_Pivot_0 = v18:GetPivot();
        local l_v19_Pivot_0 = v19:GetPivot();
        local l_Magnitude_0 = (l_v18_Pivot_0.Position - l_v19_Pivot_0.Position).Magnitude;
        v21 = v21 or 2.5;
        v22 = v22 or 10;
        local v27 = nil;
        if l_Magnitude_0 <= v22 then
            v27 = l_v19_Pivot_0.Position + l_v19_Pivot_0.LookVector * v21;
        else
            local l_Unit_0 = (l_v19_Pivot_0.Position - l_v18_Pivot_0.Position).Unit;
            v27 = l_v18_Pivot_0.Position + l_Unit_0 * v22;
        end;
        local l_Unit_1 = (v27 - l_v18_Pivot_0.Position).Unit;
        local l_Magnitude_1 = (v27 - l_v18_Pivot_0.Position).Magnitude;
        local v31 = (v20 or 50) * math.clamp(l_Magnitude_1 / 10, 0.5, 2);
        if v11:PlayerHasStatus(v18, "Glitched") then
            v31 = v31 * 1.3;
        end;
        local l_Attachment_0 = Instance.new("Attachment");
        l_Attachment_0.Parent = v18.PrimaryPart;
        local l_LinearVelocity_0 = Instance.new("LinearVelocity");
        l_LinearVelocity_0.Parent = v18.PrimaryPart;
        l_LinearVelocity_0.Attachment0 = l_Attachment_0;
        l_LinearVelocity_0.MaxForce = 40000;
        l_LinearVelocity_0.VectorVelocity = l_Unit_1 * v31;
        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World;
        l_Debris_0:AddItem(l_LinearVelocity_0, 0.35);
        l_Debris_0:AddItem(l_Attachment_0, 0.35);
        task.delay(0.35, function() --[[ Line: 77 ]]
            -- upvalues: v18 (copy)
            if v18.PrimaryPart then
                v18.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
            end;
        end);
        return;
    end;
end;
local function v42(v35, v36) --[[ Line: 84 ]] --[[ Name: toggleSwords ]]
    if v35 and v35.Parent and v35:FindFirstChild("ExtraModels") then
        for v37, v38 in pairs({
            v35.ExtraModels.HaxxedSwordLeft,
            v35.ExtraModels.HaxxedSwordRight
        }) do
            local v39 = v37 == 1 and "L" or "R";
            v38.Parts[("HaxxedBlade%*2"):format(v39)].Transparency = v36 and 0 or 1;
            for _, v41 in pairs(v38.Parts[("HaxxedBlade%*"):format(v39)]:GetChildren()) do
                if v41:IsA("Beam") or v41:IsA("ParticleEmitter") then
                    v41.Enabled = v36;
                end;
            end;
        end;
    end;
end;
local function v47(v43, v44) --[[ Line: 98 ]] --[[ Name: __getShockwaveDamage ]]
    -- upvalues: v11 (copy)
    if not v43.Rig then
        return;
    else
        local l_MassInfectionShockwaveDamage_0 = v43.Config.MassInfectionShockwaveDamage;
        local v46 = v44:FindFirstChild("Humanoid") ~= nil;
        if v11:PlayerHasStatus(v44, "Glitched") and v46 then
            l_MassInfectionShockwaveDamage_0 = l_MassInfectionShockwaveDamage_0 + v43.Config.MassInfectionShockwaveBonusDamage;
        end;
        return l_MassInfectionShockwaveDamage_0;
    end;
end;
local function v53(v48, v49, v50, ...) --[[ Line: 124 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 125 ]]
        -- upvalues: v50 (copy), v48 (copy)
        if v50.Behavior[v48] then
            return v50.Behavior[v48](v50, ...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v49, v48, l_result_0)));
    end;
    return l_result_0;
end;
local function v57(v54, v55) --[[ Line: 138 ]] --[[ Name: zombieCheck ]]
    -- upvalues: v11 (copy)
    if v55.Name == "1x1x1x1Zombie" then
        local _ = v11:PlayerHasStatus(v54.Player, "Speed");
        v11:ApplyStatus(v54.Rig, "Speed", {
            Stackable = true,
            MaxLevel = 1,
            Level = v54.Config.ZombieKillSpeedLevel,
            Duration = v54.Config.ZombieKillSpeedDuration
        });
        v54:PlayVoiceline("MinionSpeed", {
            Priority = 3
        });
        return true;
    else
        return;
    end;
end;
v6.Abilities = {
    Slash = {
        LayoutOrder = 1,
        Icon = "rbxassetid://120590195585579",
        KeybindType = "MainAbility",
        Callback = function(v58) --[[ Line: 154 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v9 (copy), v57 (copy), v8 (copy), v11 (copy)
            if game["Run Service"]:IsServer() then
                v58.AbilitiesDisabled = true;
                v7:Play(v58.Config.Sounds.Swing, {
                    Parent = v58.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.25
                });
                task.delay(v58.Config.SlashWindup, function() --[[ Line: 161 ]]
                    -- upvalues: v9 (ref), v58 (copy), v57 (ref), v8 (ref), v11 (ref), v7 (ref)
                    local _ = v9:CreateHitbox(v58.Player, {
                        Size = Vector3.new(4.5, 6, 7.5, 0),
                        CFrameOffset = CFrame.new(0, 0, -1.75),
                        Damage = function(v59) --[[ Line: 165 ]] --[[ Name: Damage ]]
                            -- upvalues: v58 (ref)
                            if v59.Name == "1x1x1x1Zombie" then
                                local l_Humanoid_1 = v59:FindFirstChild("Humanoid");
                                if l_Humanoid_1 then
                                    return l_Humanoid_1.MaxHealth;
                                end;
                            end;
                            return v58.Config.SlashDamage;
                        end,
                        Time = v58.Config.SlashLinger,
                        Knockback = 2,
                        HitMultiple = false,
                        ExecuteOnKill = true,
                        Connections = {
                            Hit = function(v61, v62) --[[ Line: 182 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v58 (ref), v8 (ref), v11 (ref), v7 (ref)
                                if v61.Name == "1x1x1x1Zombie" then
                                    v57(v58, v61);
                                    return;
                                else
                                    v57(v58, v61);
                                    v8:CreateSpeedMultiplier(v61, 1.5, "HitSpeedBonus", 1.25);
                                    v11:ApplyStatus(v61, "Poisoned", {
                                        Stackable = true,
                                        Level = v58.Config.SlashPoisonLevel,
                                        Duration = v58.Config.SlashPoisonDuration
                                    });
                                    v11:ApplyStatus(v61, "Glitched", {
                                        Stackable = true,
                                        Level = v58.Config.SlashGlitchLevel,
                                        Duration = v58.Config.SlashGlitchDuration
                                    });
                                    if v62 then
                                        v7:Play(v58.Config.Sounds.Hit, {
                                            Parent = v58.Rig.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                end);
                task.delay(1, function() --[[ Line: 202 ]]
                    -- upvalues: v58 (copy)
                    v58.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v58.Animations.Slash:Play(0.175);
                end;
                return;
            end;
        end
    },
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
    Entanglement = {
        LayoutOrder = 3,
        Icon = "rbxassetid://119069138923680",
        KeybindType = "AltAbility2",
        Callback = function(v105) --[[ Line: 509 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v42 (copy), v57 (copy), v11 (copy), l_Debris_0 (copy), v8 (copy), v12 (copy), l_ReplicatedStorage_0 (copy), v10 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v105.AbilitiesDisabled = true;
                v7:Play(v105.Config.Sounds.EntanglementActivate, {
                    Parent = v105.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.5
                });
                v53("EntangleStart", ("%*/EntangleStart"):format(script.Parent), v105);
                task.delay(0.75, function() --[[ Line: 516 ]]
                    -- upvalues: v42 (ref), v105 (copy), v57 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    v42(v105.Rig, false);
                    local function v124(v106) --[[ Line: 520 ]] --[[ Name: onEntangledHit ]]
                        -- upvalues: v57 (ref), v105 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref)
                        if v106.Name == "1x1x1x1Zombie" then
                            local l_Humanoid_2 = v106:FindFirstChild("Humanoid");
                            if l_Humanoid_2 then
                                l_Humanoid_2.Health = 0;
                            end;
                            v57(v105, v106);
                            return;
                        else
                            v57(v105, v106);
                            v7:Play(v105.Config.Sounds.Hit, {
                                Parent = v106.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.25
                            });
                            if not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors) then
                                return;
                            else
                                local l_Humanoid_3 = v106:FindFirstChild("Humanoid");
                                if l_Humanoid_3 and l_Humanoid_3.Health > 0 and v106.PrimaryPart then
                                    local l_v106_Pivot_0 = v106:GetPivot();
                                    local l_Pivot_0 = v105.Player.Character:GetPivot();
                                    local l_Magnitude_3 = (l_v106_Pivot_0.Position - l_Pivot_0.Position).Magnitude;
                                    local v112 = v105.Config.EntangelmentInFrontOffset or 2.5;
                                    local v113 = v105.Config.EntanglementMaxPullDistance or 10;
                                    local v114 = v105.Config.EntanglementPullFactor or 50;
                                    local v115 = l_Pivot_0.Position + l_Pivot_0.LookVector * v112;
                                    local v116 = nil;
                                    if l_Magnitude_3 <= v113 then
                                        v116 = v115;
                                    else
                                        local l_Unit_2 = (l_Pivot_0.Position - l_v106_Pivot_0.Position).Unit;
                                        v116 = l_v106_Pivot_0.Position + l_Unit_2 * v113;
                                    end;
                                    if (l_Pivot_0.Position - l_v106_Pivot_0.Position).Magnitude < (v116 - l_v106_Pivot_0.Position).Magnitude then
                                        v116 = v115;
                                    end;
                                    local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;
                                    local v119 = v114 * math.clamp((v116 - l_v106_Pivot_0.Position).Magnitude / 10, 0.5, 2);
                                    if v11:PlayerHasStatus(v106, "Glitched") then
                                        v119 = v119 * 1.3;
                                    end;
                                    local l_Attachment_1 = Instance.new("Attachment");
                                    l_Attachment_1.Parent = v106.PrimaryPart;
                                    local l_LinearVelocity_1 = Instance.new("LinearVelocity");
                                    l_LinearVelocity_1.Parent = v106.PrimaryPart;
                                    l_LinearVelocity_1.Attachment0 = l_Attachment_1;
                                    l_LinearVelocity_1.MaxForce = 40000;
                                    l_LinearVelocity_1.VectorVelocity = l_Unit_3 * v119;
                                    l_LinearVelocity_1.RelativeTo = Enum.ActuatorRelativeTo.World;
                                    l_Debris_0:AddItem(l_LinearVelocity_1, 0.35);
                                    l_Debris_0:AddItem(l_Attachment_1, 0.35);
                                    task.delay(0.35, function() --[[ Line: 592 ]]
                                        -- upvalues: v106 (copy)
                                        if v106.PrimaryPart then
                                            v106.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                        end;
                                    end);
                                end;
                                v8:RevealPlayerAuraTo(v105.Player, v106, v105.Config.EntanglementAuraDuration);
                                for _, v123 in v105.Config.EntanglementEffects do
                                    v11:ApplyStatus(v106, table.unpack(v123));
                                end;
                                v106:SetAttribute("Entangled", true);
                                v11:ApplyStatus(v106, "Helpless", {
                                    Level = 1,
                                    Duration = v105.Config.EntanglementHelplessDuration
                                });
                                v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });
                                v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");
                                if tostring(v106.Parent) == "Survivors" then
                                    require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v105.Player, {
                                        Action = "Landed Entanglement hit",
                                        RewardType = "RegularKillerAction"
                                    });
                                end;
                                return;
                            end;
                        end;
                    end;
                    local v125 = {
                        Size = Vector3.new(4.5, 1.75, 5, 0),
                        Damage = v105.Config.EntanglementDamage,
                        Time = v105.Config.EntanglementLifetime,
                        Knockback = 0.5,
                        HitMultiple = true,
                        PredictVelocity = false,
                        Connections = {
                            Hit = v124
                        }
                    };
                    local v126 = v105.Config.SwordsTemplate:Clone();
                    v7:Play(v105.Config.Sounds.EntanglementProjectile, {
                        Parent = v126.PrimaryPart,
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                        Volume = 0.25,
                        Looped = true,
                        RollOffMaxDistance = 40
                    });
                    local v127 = {
                        Owner = v105.Player,
                        HitboxConfig = v125,
                        Lifetime = v105.Config.EntanglementLifetime,
                        InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),
                        InitialVelocity = v105:GetPivot().LookVector * v105.Config.EntanglementSpeed,
                        Model = v126
                    };
                    v10.new(v127):Launch();
                end);
                task.delay(1.5, function() --[[ Line: 653 ]]
                    -- upvalues: v105 (copy), v42 (ref)
                    v105.AbilitiesDisabled = false;
                    v42(v105.Rig, true);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v105.Animations.Entanglement:Play(0.175, 0.9, nil);
                    v105.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v128 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_2 = v8:CreateSpeedMultiplier(v105.Player, 1, "Entanglement", 1.3, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_2, TweenInfo.new(0.45), {
                        Value = 0.1
                    }):Play();
                    task.spawn(function() --[[ Line: 674 ]]
                        -- upvalues: v105 (copy), l_v8_SpeedMultiplier_2 (copy), l_RunService_0 (ref), v128 (copy)
                        local v130 = os.clock();
                        local l_StaminaGain_0 = v105.Config.StaminaGain;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_2 and l_v8_SpeedMultiplier_2.Parent and os.clock() - v130 < 1.1 do
                            if v105.Player.Character and v105.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v128.Stamina = math.clamp(v128.Stamina + l_StaminaGain_0 * l_RunService_0.Heartbeat:Wait(), v128.MinStamina, v128.StaminaCap or v128.MaxStamina);
                                v128.__staminaChangedEvent:Fire(v128.Stamina);
                            end;
                        end;
                        if v105.Player.Character then
                            v105.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                end;
                return;
            end;
        end
    },
    UnstableEye = {
        LayoutOrder = 4,
        Icon = "rbxassetid://135373963092918",
        KeybindType = "AltAbility3",
        Callback = function(v132) --[[ Line: 721 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v11 (copy), v15 (copy), l_ReplicatedStorage_0 (copy), l_RunService_0 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
            if game["Run Service"]:IsServer() then
                v132.AbilitiesDisabled = true;
                v7:Play(v132.Config.Sounds.UnstableEyeActivate, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.6,
                    RollOffMaxDistance = 400
                });
                v7:Play(v132.Config.Sounds.UnstableEyeMode, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = 1.25,
                    Volume = 0.25
                });
                task.delay(0.9, function() --[[ Line: 729 ]]
                    -- upvalues: v132 (copy), v8 (ref), v11 (ref)
                    local l_Unstable_0 = v132.Rig.HumanoidRootPart:FindFirstChild("Unstable");
                    if l_Unstable_0 then
                        v8:EmitParticlesFromAttachment(l_Unstable_0);
                    end;
                    for _, v135 in v132.Config.UnstableEyeEffects do
                        v11:ApplyStatus(v132.Player, table.unpack(v135));
                    end;
                end);
                task.delay(1.5, function() --[[ Line: 741 ]]
                    -- upvalues: v132 (copy)
                    v132.AbilitiesDisabled = false;
                end);
                task.delay(0.9, function() --[[ Line: 746 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v137 in v15 do
                        local l_FirstChild_2 = v132.Rig.Head.EyesFlare:FindFirstChild(v137);
                        if l_FirstChild_2 then
                            l_FirstChild_2.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.1, function() --[[ Line: 756 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v140 in v15 do
                        local l_FirstChild_3 = v132.Rig.Head.EyesFlare:FindFirstChild(v140);
                        if l_FirstChild_3 then
                            l_FirstChild_3.Enabled = false;
                        end;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v132.Animations.UnstableEye:Play(0.175);
                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v142 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    if v132.__currentMultiplier then
                        v132.__currentMultiplier:Destroy();
                        v132.__currentMultiplier = nil;
                    end;
                    local l_v8_SpeedMultiplier_3 = v8:CreateSpeedMultiplier(v132.Player, 1, "UnstableEye", 1, true);
                    v132.__currentMultiplier = l_v8_SpeedMultiplier_3;
                    local v144 = nil;
                    do
                        local l_v144_0 = v144;
                        l_v144_0 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 790 ]]
                            -- upvalues: l_v8_SpeedMultiplier_3 (copy), l_v144_0 (ref), v132 (copy), v142 (copy), l_TweenService_0 (ref)
                            if not l_v8_SpeedMultiplier_3 or not l_v8_SpeedMultiplier_3.Parent then
                                if l_v144_0 then
                                    l_v144_0:Disconnect();
                                    l_v144_0 = nil;
                                end;
                                if v132.Player.Character then
                                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                                end;
                                return;
                            elseif v142.IsSprinting then
                                local v146 = v132.Config.Speed / v132.Config.SprintSpeed;
                                l_TweenService_0:Create(l_v8_SpeedMultiplier_3, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Value = v146
                                }):Play();
                                return;
                            else
                                l_v8_SpeedMultiplier_3.Value = 1;
                                return;
                            end;
                        end);
                        task.delay(1, function() --[[ Line: 814 ]]
                            -- upvalues: l_v144_0 (ref), v132 (copy)
                            if l_v144_0 then
                                l_v144_0:Disconnect();
                                l_v144_0 = nil;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        task.spawn(function() --[[ Line: 827 ]]
                            -- upvalues: v132 (copy), l_v8_SpeedMultiplier_3 (copy), l_RunService_0 (ref), v142 (copy)
                            local v147 = v132.Config.StaminaGain * 1.05;
                            task.wait(0.2);
                            while l_v8_SpeedMultiplier_3 and l_v8_SpeedMultiplier_3.Parent do
                                if v132.Player.Character and v132.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                    l_RunService_0.Heartbeat:Wait();
                                else
                                    v142.Stamina = math.clamp(v142.Stamina + v147 * l_RunService_0.Heartbeat:Wait(), v142.MinStamina, v142.StaminaCap or v142.MaxStamina);
                                    v142.__staminaChangedEvent:Fire(v142.Stamina);
                                end;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        local l_UnstableEyeVignette_0 = v132.Config.UnstableEyeVignette;
                        local v149 = l_UnstableEyeVignette_0 and l_UnstableEyeVignette_0:Clone();
                        local v150 = v149 and v149:FindFirstChildOfClass("ImageLabel");
                        if l_UnstableEyeVignette_0 and v149 and v150 then
                            v150.ImageTransparency = 1;
                            l_Debris_0:AddItem(v149, 3);
                            v149.Parent = v132.Player.PlayerGui;
                        end;
                        local l_v8_FOVMultiplier_1 = v8:CreateFOVMultiplier(v132.Player, 1, "UnstableEye");
                        l_Debris_0:AddItem(l_v8_FOVMultiplier_1, 1.5);
                        l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = 0.9
                        }):Play();
                        task.delay(0.85, function() --[[ Line: 883 ]]
                            -- upvalues: l_v8_FOVMultiplier_1 (copy), v150 (copy), l_TweenService_0 (ref)
                            l_v8_FOVMultiplier_1.Value = 0.86;
                            if v150 then
                                v150.ImageTransparency = 0.3;
                                l_TweenService_0:Create(v150, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    ImageTransparency = 1
                                }):Play();
                            end;
                            l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                Value = 1
                            }):Play();
                        end);
                        task.delay(0.9, function() --[[ Line: 914 ]]
                            -- upvalues: v8 (ref), v132 (copy)
                            for _, v153 in pairs(workspace.Players.Survivors:GetChildren()) do
                                local l_Humanoid_4 = v153:FindFirstChild("Humanoid");
                                if l_Humanoid_4 then
                                    for _, v156 in pairs(v153:GetDescendants()) do
                                        if v156:IsA("Highlight") and v156.Name == "PlayerAura" then
                                            v156:Destroy();
                                        end;
                                    end;
                                    local v157 = l_Humanoid_4.Health / l_Humanoid_4.MaxHealth;
                                    local v158 = Color3.fromHSV(v157 / 3, 0.6, 1);
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration, v158);
                                else
                                    for _, v160 in pairs(v153:GetDescendants()) do
                                        if v160:IsA("Highlight") and v160.Name == "PlayerAura" then
                                            v160:Destroy();
                                        end;
                                    end;
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration);
                                end;
                            end;
                        end);
                    end;
                end;
                return;
            end;
        end
    },
    RejuvenateTheRotten = {
        LayoutOrder = 5,
        Icon = "rbxassetid://102037518703784",
        KeybindType = "AltAbility4",
        Charges = 0,
        Callback = function(v161) --[[ Line: 951 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v8 (copy), l_ReplicatedStorage_0 (copy), v11 (copy), v15 (copy)
            if game["Run Service"]:IsServer() then
                v161.AbilitiesDisabled = true;
                v7:Play(v161.Config.Sounds.RejuvenateTheRottenActivate, {
                    Parent = v161.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75
                });
                task.delay(1, function() --[[ Line: 960 ]]
                    -- upvalues: v161 (copy), v53 (ref), v7 (ref), v8 (ref), l_ReplicatedStorage_0 (ref), v11 (ref)
                    local l_PrimaryPart_0 = v161.Rig.PrimaryPart;
                    local l_pairs_0 = pairs;
                    local v164 = v161.KilledLocations or {};
                    for v165, v166 in l_pairs_0(v164) do
                        v161.KilledLocations[v165] = nil;
                        task.spawn(function() --[[ Line: 965 ]]
                            -- upvalues: v161 (ref), v53 (ref), v7 (ref), v8 (ref), v166 (copy), l_PrimaryPart_0 (copy), l_ReplicatedStorage_0 (ref), v11 (ref)
                            local v167 = nil;
                            if v161.Behavior.GetZombie then
                                v167 = v53("GetZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161);
                            end;
                            if not v167 or not v161.Behavior.GetZombie then
                                v167 = v161.Config.ZombieTemplate:IsA("Model") and v161.Config.ZombieTemplate:Clone() or v161.Config.ZombieTemplate:GetChildren()[math.random(1, #v161.Config.ZombieTemplate:GetChildren())]:Clone();
                            end;
                            v167:SetAttribute("ExecutionsDisabled", true);
                            v167:SetAttribute("OverrideRagdollValidation", true);
                            v167.Name = "1x1x1x1Zombie";
                            v167:SetAttribute("HitboxPriority", 0);
                            v167.PrimaryPart.Anchored = true;
                            v167.Humanoid.Health = v161.Config.ZombieHealth;
                            v167.Humanoid.EvaluateStateMachine = false;
                            v167.Parent = workspace.Map.Ingame;
                            v53("SummonZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161, v167);
                            local l_Highlight_0 = Instance.new("Highlight");
                            l_Highlight_0.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                            l_Highlight_0.FillColor = Color3.fromRGB(0, 100, 0);
                            l_Highlight_0.OutlineColor = Color3.fromRGB(0, 150, 0);
                            l_Highlight_0.FillTransparency = 0.5;
                            l_Highlight_0.OutlineTransparency = 0;
                            l_Highlight_0.Adornee = v167;
                            local l_PlayerGui_0 = v161.Player:FindFirstChild("PlayerGui");
                            if l_PlayerGui_0 then
                                local l_ZombieHighlights_0 = l_PlayerGui_0:FindFirstChild("ZombieHighlights");
                                if not l_ZombieHighlights_0 then
                                    l_ZombieHighlights_0 = Instance.new("Folder");
                                    l_ZombieHighlights_0.Name = "ZombieHighlights";
                                    l_ZombieHighlights_0.Parent = l_PlayerGui_0;
                                end;
                                l_Highlight_0.Parent = l_ZombieHighlights_0;
                            else
                                l_Highlight_0.Parent = v167;
                            end;
                            v167.AncestryChanged:Connect(function() --[[ Line: 1012 ]]
                                -- upvalues: v167 (ref), l_Highlight_0 (copy)
                                if not v167.Parent then
                                    l_Highlight_0:Destroy();
                                end;
                            end);
                            local v171 = v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionIdle, {
                                Parent = v167.PrimaryPart,
                                Looped = true,
                                Volume = 0
                            });
                            game.TweenService:Create(v171, TweenInfo.new(2.5), {
                                Volume = 0.5
                            }):Play();
                            v8:FixCharacter(v167, "Killers");
                            v8:AddHitboxes(v167, "Killers");
                            local v172 = {};
                            for v173, v174 in pairs(v161.Config.ZombieAnimations) do
                                v172[v173] = v8:LoadAnimationFromID(v167, v174);
                            end;
                            v172.Summon:Play(0);
                            v172.Idle:Play(0);
                            local l_lookAt_0 = CFrame.lookAt;
                            local l_v166_0 = v166;
                            local v177 = Vector3.new(l_PrimaryPart_0.Position.X, v166.Y, l_PrimaryPart_0.Position.Z);
                            v167:SetPrimaryPartCFrame(l_lookAt_0(l_v166_0, v177));
                            v7:Play(v161.Config.Sounds.RejuvenateTheRottenRevive, {
                                Parent = v167.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.5
                            });
                            local v178 = false;
                            v172.Summon.Stopped:Connect(function() --[[ Line: 1041 ]]
                                -- upvalues: v178 (ref)
                                v178 = true;
                            end);
                            local v179 = 0;
                            while not v178 and v167.Parent and v167.Humanoid.Health > 0 do
                                v179 = v179 + task.wait();
                            end;
                            if not v167.Parent or v167.Humanoid.Health <= 0 then
                                return;
                            else
                                l_lookAt_0 = "";
                                v167.Humanoid.Running:Connect(function(v180) --[[ Line: 1059 ]]
                                    -- upvalues: v167 (ref), v161 (ref), l_lookAt_0 (ref), v172 (copy)
                                    if v180 > 0.01 then
                                        if v167.Humanoid.WalkSpeed == v161.Config.ZombieWalkSpeed and l_lookAt_0 ~= "Walk" then
                                            v172.Walk:Play();
                                            v172.Run:Stop();
                                            return;
                                        elseif v167.Humanoid.WalkSpeed == v161.Config.ZombieSprintSpeed and l_lookAt_0 ~= "Run" then
                                            v172.Walk:Stop();
                                            v172.Run:Play();
                                            return;
                                        end;
                                    else
                                        l_lookAt_0 = "";
                                        v172.Walk:Stop();
                                        v172.Run:Stop();
                                    end;
                                end);
                                task.spawn(function() --[[ Line: 1078 ]]
                                    -- upvalues: v161 (ref), v167 (ref), v7 (ref)
                                    local l_ZombieSounds_0 = v161.Config.ZombieSounds;
                                    if l_ZombieSounds_0 then
                                        local v182 = #l_ZombieSounds_0;
                                        while v167.Parent and v167.PrimaryPart do
                                            v7:Play(l_ZombieSounds_0[math.random(1, v182)], {
                                                Parent = v167.PrimaryPart,
                                                Volume = 0.4,
                                                PlaybackSpeed = Random.new():NextNumber(0.8, 2)
                                            });
                                            task.wait(math.random(10, 25));
                                        end;
                                    end;
                                end);
                                v167.PrimaryPart.Anchored = false;
                                v167.Humanoid.EvaluateStateMachine = true;
                                task.spawn(function() --[[ Line: 1094 ]]
                                    -- upvalues: l_ReplicatedStorage_0 (ref), v167 (ref), v161 (ref), v172 (copy), v7 (ref), v11 (ref), v8 (ref), v171 (copy)
                                    local v183 = require(l_ReplicatedStorage_0.Modules.Actors);
                                    local v184 = 0;
                                    local v185 = math.random(6, 12);
                                    local v186 = nil;
                                    local v187 = nil;
                                    local v188 = require(l_ReplicatedStorage_0.Modules.SimplePath).new(v167);
                                    v167:AddTag("Ragdoll");
                                    while v167.Parent and v167.PrimaryPart and v167.Humanoid.Health > 0 do
                                        if v186 and v186.PrimaryPart and v186.Humanoid.Health > 0 and not v186:GetAttribute("Undetectable") then
                                            local l_Magnitude_4 = (v186.PrimaryPart.Position - v167.PrimaryPart.Position).Magnitude;
                                            if l_Magnitude_4 <= v161.Config.ZombieAttackRange then
                                                v172.Attack:Play();
                                                v7:Play(v161.Config.Sounds.Swing, {
                                                    Parent = v167.PrimaryPart,
                                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                                    Volume = 0.25
                                                });
                                                local l_Humanoid_5 = v186:FindFirstChild("Humanoid");
                                                if l_Humanoid_5 then
                                                    v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionHit, {
                                                        Parent = v167.PrimaryPart
                                                    });
                                                    local l_Parent_0 = l_Humanoid_5.Parent;
                                                    local v192 = v11:PlayerHasStatus(l_Parent_0, "Glitched");
                                                    for _, v194 in v161.Config.ZombieAttackEffects do
                                                        v11:ApplyStatus(l_Parent_0, table.unpack(v194));
                                                    end;
                                                    if v192 then
                                                        v8:ApplyDamage(l_Parent_0, v161.Config.ZombieAttackDamage, nil, v161.Rig);
                                                    else
                                                        l_Humanoid_5.Health = math.max(1, l_Humanoid_5.Health - v161.Config.ZombieAttackDamage);
                                                    end;
                                                    v8:RevealPlayerAuraTo(v161.Player, l_Parent_0, v161.Config.ZombieRevealTime);
                                                end;
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = nil;
                                                end;
                                                task.wait(v161.Config.ZombieAttackCooldown);
                                                continue;
                                            elseif v161.Config.ZombieLoseFocusRange <= l_Magnitude_4 then
                                                v186 = nil;
                                                v187 = nil;
                                                v188:Stop();
                                            else
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = os.clock();
                                                end;
                                                v167.Humanoid.WalkSpeed = v161.Config.ZombieSprintSpeed;
                                                v188:Run(v186.PrimaryPart.Position);
                                            end;
                                        else
                                            v186 = nil;
                                            v187 = nil;
                                            v167.Humanoid.WalkSpeed = v161.Config.ZombieWalkSpeed;
                                        end;
                                        local l_v8_ClosestPlayerFromPosition_0 = v8:GetClosestPlayerFromPosition(v167.PrimaryPart.Position, {
                                            PlayerSelection = "Survivors",
                                            MaxDistance = v161.Config.ZombieTargetRange
                                        });
                                        if l_v8_ClosestPlayerFromPosition_0 then
                                            v186 = l_v8_ClosestPlayerFromPosition_0;
                                            local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(l_v8_ClosestPlayerFromPosition_0);
                                            v187 = l_PlayerFromCharacter_0 and v183.CurrentActors[l_PlayerFromCharacter_0];
                                        end;
                                        if v185 <= v184 then
                                            v184 = 0;
                                            v185 = math.random(6, 12);
                                            v167.Humanoid:MoveTo(v167.PrimaryPart.Position + Vector3.new(math.random(-80, 80), 0, math.random(-80, 80)));
                                        end;
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                                        v184 = v184 + game["Run Service"].Heartbeat:Wait();
                                    end;
                                    if v171 and v171.Parent then
                                        game.TweenService:Create(v171, TweenInfo.new(0.8), {
                                            PlaybackSpeed = 0
                                        }):Play();
                                    end;
                                    if v188 then
                                        v188:Destroy();
                                    end;
                                end);
                                return;
                            end;
                        end);
                    end;
                end);
                task.delay(v161.Config.RejuvenateEndlag, function() --[[ Line: 1214 ]]
                    -- upvalues: v161 (copy)
                    v161.AbilitiesDisabled = false;
                end);
                task.delay(0.98, function() --[[ Line: 1219 ]]
                    -- upvalues: v15 (ref), v161 (copy), v7 (ref)
                    for _, v198 in v15 do
                        local l_FirstChild_4 = v161.Rig.Head.EyesFlare:FindFirstChild(v198);
                        if l_FirstChild_4 then
                            l_FirstChild_4.Enabled = true;
                        end;
                    end;
                    for v200 = 1, 6 do
                        v161.Rig.HumanoidRootPart["Chain" .. v200]["Chain" .. v200].Enabled = true;
                        v7:Play(v161.Config.Sounds.Chains, {
                            Parent = v161.Rig.PrimaryPart,
                            PlaybackSpeed = 0.75,
                            Volume = 0.1
                        });
                    end;
                end);
                task.delay(1.35, function() --[[ Line: 1234 ]]
                    -- upvalues: v15 (ref), v161 (copy)
                    for _, v202 in v15 do
                        local l_FirstChild_5 = v161.Rig.Head.EyesFlare:FindFirstChild(v202);
                        if l_FirstChild_5 then
                            l_FirstChild_5.Enabled = false;
                        end;
                    end;
                end);
                task.delay(1.98, function() --[[ Line: 1245 ]]
                    -- upvalues: v161 (copy)
                    v161.Rig.HumanoidRootPart["Chain" .. 1]["Chain" .. 1].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 2]["Chain" .. 2].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 3]["Chain" .. 3].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 4]["Chain" .. 4].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 5]["Chain" .. 5].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 6]["Chain" .. 6].Enabled = false;
                end);
                task.delay(2.1, function() --[[ Line: 1251 ]]

                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v161.Animations.RejuvenateTheRotten:Play(0.175);
                    v8:CreateSpeedMultiplier(v161.Player, 0.01, "RejuvenateTheRotten", v161.Config.RejuvenateEndlag, true);
                end;
                return;
            end;
        end
    }
};
v6.Created = function(_, v205) --[[ Line: 1267 ]] --[[ Name: Created ]]
    -- upvalues: v12 (copy), v53 (copy)
    if game["Run Service"]:IsServer() then
        v205.KilledLocations = {};
        local function v209(v206) --[[ Line: 1282 ]] --[[ Name: setDeathConnection ]]
            -- upvalues: v205 (copy)
            local l_Humanoid_6 = v206:FindFirstChild("Humanoid");
            local l_PrimaryPart_1 = v206.PrimaryPart;
            if l_Humanoid_6 and l_PrimaryPart_1 then
                l_Humanoid_6.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (ref), l_PrimaryPart_1 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_1.Position);
                end);
            end;
        end;
        for _, v211 in pairs(workspace.Players.Survivors:GetChildren()) do
            local l_Humanoid_7 = v211:FindFirstChild("Humanoid");
            local l_PrimaryPart_2 = v211.PrimaryPart;
            if l_Humanoid_7 and l_PrimaryPart_2 then
                l_Humanoid_7.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (copy), l_PrimaryPart_2 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_2.Position);
                end);
            end;
        end;
        local v214 = nil;
        v214 = workspace.Players.Survivors.ChildAdded:Connect(v209);
        v205.Rig.AncestryChanged:Connect(function(_, v216) --[[ Line: 1300 ]]
            -- upvalues: v214 (ref)
            if not v216 then
                v214:Disconnect();
                v214 = nil;
            end;
        end);
        if not v205.Config.HighlightDisabled then
            local l_Highlight_1 = Instance.new("Highlight");
            l_Highlight_1.DepthMode = Enum.HighlightDepthMode.Occluded;
            l_Highlight_1.Parent = v205.Rig;
            for v218, v219 in pairs(v205.Config.HighlightProperties) do
                l_Highlight_1[v218] = v219;
            end;
        end;
        v205:SetCooldownOf("UnstableEye", v205.Config.UnstableEyeCooldown / 2);
        return;
    else
        if game["Run Service"]:IsClient() then
            v12:SetConnection("Entangled", "REMOTE_EVENT", function() --[[ Line: 1319 ]]
                -- upvalues: v53 (ref), v205 (copy)
                v53("cl_Entangled", "feel my entanglement", v205);
            end);
        end;
        return;
    end;
end;
v6.OnIntroduction = function(_, v221, v222, v223) --[[ Line: 1332 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: v14 (copy), l_Debris_0 (copy), v15 (copy), v8 (copy)
    v14:SetCustomLighting(v221.Config.IntroLighting);
    local v224 = v221.Config.IntroHeadTemplate:Clone();
    v224:SetPrimaryPartCFrame(v222:WaitForChild("Right Arm").CFrame * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, 0.9, 0.1));
    v224.ArmWeld.Part0 = v222:WaitForChild("Right Arm");
    v224.Parent = workspace;
    l_Debris_0:AddItem(v224, 5);
    task.delay(0.92, function() --[[ Line: 1342 ]]
        -- upvalues: v224 (copy)
        local l_Root_0 = v224:FindFirstChild("Root");
        local v226 = l_Root_0 and l_Root_0:FindFirstChild("Blood");
        if v226 then
            v226:Emit(30);
        end;
    end);
    task.delay(0.94, function() --[[ Line: 1350 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v228 in v15 do
            local l_FirstChild_6 = v221.Rig.Head.EyesFlare:FindFirstChild(v228);
            if l_FirstChild_6 then
                l_FirstChild_6.Enabled = true;
            end;
        end;
    end);
    task.delay(0.966, function() --[[ Line: 1362 ]]
        -- upvalues: v224 (copy)
        v224.Head:Destroy();
        v224.Hair:Destroy();
    end);
    task.delay(1.2, function() --[[ Line: 1368 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v231 in v15 do
            local l_FirstChild_7 = v221.Rig.Head.EyesFlare:FindFirstChild(v231);
            if l_FirstChild_7 then
                l_FirstChild_7.Enabled = false;
            end;
        end;
    end);
    v8:CreateFOVMultiplier(game.Players.LocalPlayer, 0.6, "1x1x1x1IntroScene", v223);
    task.delay(v223, function() --[[ Line: 1383 ]]
        -- upvalues: v14 (ref)
        v14:SetAsCurrentLighting();
    end);
end;
v6.OnKill = function(v233, v234) --[[ Line: 1388 ]] --[[ Name: OnKill ]]
    -- upvalues: v13 (copy)
    if v234.Name == "Shedletsky" then
        v13:IncrementAchievementProgress(v233.Player, "1x1x1x1Hunt");
    end;
end;
v6.OnExecution = function(_, v236, v237) --[[ Line: 1394 ]] --[[ Name: OnExecution ]]
    local l_Sword_0 = v237:FindFirstChild("Sword");
    local l_Humanoid_8 = v237:FindFirstChild("Humanoid");
    local l_Head_0 = v237:FindFirstChild("Head");
    local v241 = require(game.ReplicatedStorage.Modules.Ragdolls);
    if v237.Name == "Shedletsky" then
        l_Sword_0.Transparency = 0;
        local _ = workspace:GetServerTimeNow() + 3.23;
        task.delay(3.23, function() --[[ Line: 1404 ]]
            -- upvalues: l_Humanoid_8 (copy), v241 (copy), v237 (copy), l_Head_0 (copy)
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = Vector3.new(0, 50, 0, 0),
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
                local l_ipairs_0 = ipairs;
                local v244 = v237 and v237:GetChildren() or {};
                for _, v246 in l_ipairs_0(v244) do
                    if v246:IsA("Accessory") then
                        v246:Destroy();
                    end;
                end;
                if l_Head_0 then
                    l_Head_0:Destroy();
                end;
            end;
        end);
        return;
    else
        local _ = workspace:GetServerTimeNow() + 2;
        task.delay(2, function() --[[ Line: 1423 ]]
            -- upvalues: v236 (copy), l_Humanoid_8 (copy), v241 (copy), v237 (copy)
            local l_FirstChild_8 = v236.Rig["Left Arm"]:FindFirstChild("Blood", true);
            if l_FirstChild_8 then
                l_FirstChild_8.Enabled = true;
                task.delay(0.2, function() --[[ Line: 1427 ]]
                    -- upvalues: l_FirstChild_8 (copy)
                    l_FirstChild_8.Enabled = false;
                end);
            end;
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = v236.Rig.PrimaryPart.CFrame.LookVector.Unit * 35,
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
            end;
        end);
        return;
    end;
end;
v6.OnVictory = function(_, v250, v251, v252, v253) --[[ Line: 1441 ]] --[[ Name: OnVictory ]]
    -- upvalues: v14 (copy), v8 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_LocalPlayer_0 = game.Players.LocalPlayer;
    if v250 == "Start" then
        v14:SetCustomLighting(v251.Config.OutroLighting);
        local v255 = os.clock();
        local l_OutroVFXFolder_0 = v251.Config.OutroVFXFolder;
        local _ = v251.Cache.VictoryKillerTrack;
        local l_VictoryCameraTrack_0 = v251.Cache.VictoryCameraTrack;
        local v259 = {};
        task.spawn(function() --[[ Line: 1454 ]]
            -- upvalues: l_OutroVFXFolder_0 (copy), v252 (copy), v259 (copy), l_VictoryCameraTrack_0 (copy), v8 (ref), v255 (copy), l_TweenService_0 (ref)
            local v260 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
            local l_Dummies_0 = v260:FindFirstChild("Dummies");
            if v260 and l_Dummies_0 then
                for _, v263 in ipairs(l_OutroVFXFolder_0:GetChildren()) do
                    if v263:IsA("Attachment") then
                        local l_v263_Attribute_0 = v263:GetAttribute("adornee");
                        local l_v263_Attribute_1 = v263:GetAttribute("dummyName");
                        local v266 = l_v263_Attribute_1 and v260.Dummies[l_v263_Attribute_1] or v252;
                        local v267 = v263:Clone();
                        v267.Parent = v266[l_v263_Attribute_0];
                        v259[v263.Name] = v267;
                    end;
                end;
                l_VictoryCameraTrack_0:GetMarkerReachedSignal("emit"):Connect(function(v268) --[[ Line: 1473 ]]
                    -- upvalues: v259 (ref), v8 (ref)
                    assert(v259[v268], (("No attachment called %* in VFX folder."):format(v268)));
                    v8:EmitParticles(v259[v268]);
                end);
                local v269 = os.clock() - v255;
                local l_Shockwave_0 = v260.Shockwave;
                task.delay(math.max(0.1, 1.1 - v269), function() --[[ Line: 1482 ]]
                    -- upvalues: l_TweenService_0 (ref), l_Shockwave_0 (copy), v260 (copy)
                    local v271 = l_TweenService_0:Create(l_Shockwave_0.Root, TweenInfo.new(0.4), {
                        CFrame = v260.ShockwaveHitPoint.CFrame
                    });
                    v271:Play();
                    v271.Completed:Wait();
                    local v272 = 0.02;
                    while l_Shockwave_0 and l_Shockwave_0.Parent do
                        l_Shockwave_0:PivotTo(l_Shockwave_0:GetPivot() * CFrame.new(0, 0, v272 * -70));
                        v272 = task.wait();
                    end;
                end);
            end;
        end);
        task.spawn(function() --[[ Line: 1498 ]]
            -- upvalues: l_TweenService_0 (ref)
            local v273 = game.Lighting:WaitForChild("1xCC", 5);
            if v273 then
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Saturation = 0.125
                }):Play();
                task.wait(2.8);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.2,
                    Brightness = 0.04,
                    TintColor = Color3.new(0.666667, 1, 0.717647)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0.04,
                    Saturation = 0.4,
                    TintColor = Color3.new(1, 0.309804, 0.309804)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0,
                    Saturation = 0,
                    TintColor = Color3.new(1, 1, 1)
                }):Play();
                task.wait(1.3);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.1,
                    Brightness = -0.1
                }):Play();
                task.wait(0.3);
                l_TweenService_0:Create(v273, TweenInfo.new(1.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Contrast = 0.3,
                    Brightness = 0.2,
                    Saturation = 0.3,
                    TintColor = Color3.new(0.721569, 1, 0.752941)
                }):Play();
            end;
        end);
        local l_CurrentCamera_0 = workspace.CurrentCamera;
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", true);
        l_RunService_0:BindToRenderStep("1x1x1x1Outro", 1, function() --[[ Line: 1543 ]]
            -- upvalues: l_CurrentCamera_0 (copy)
            l_CurrentCamera_0.FieldOfView = 50;
        end);
        v8:PlayDummyCutsceneAnimations(v251, v253, "Victory");
        return;
    else
        l_RunService_0:UnbindFromRenderStep("1x1x1x1Outro");
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", nil);
        v14:SetAsCurrentLighting();
        return;
    end;
end;
v6.cl_Entangled = function(v275) --[[ Line: 1556 ]] --[[ Name: cl_Entangled ]]
    -- upvalues: v8 (copy), l_Debris_0 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_v8_SettingValue_0 = v8:GetSettingValue("EpilepsyMode", game.Players.LocalPlayer);
    local function v283(v277) --[[ Line: 1559 ]] --[[ Name: generate ]]
        -- upvalues: l_v8_SettingValue_0 (copy)
        local v278 = {};
        for _ = 1, 18 do
            local v280 = Random.new();
            local v281 = v280:NextInteger(0, 1);
            local v282 = Instance.new("Frame", v277);
            v282.Size = UDim2.fromScale(v280:NextNumber() / 2 + 0.2 + (l_v8_SettingValue_0 and 0.1 or 0), v280:NextNumber() / 3 + 0.15 + (l_v8_SettingValue_0 and 0.05 or 0));
            v282.BackgroundColor3 = l_v8_SettingValue_0 and Color3.new(0, 0, 0) or Color3.new(v281 / 8, math.clamp(v281 - v280:NextNumber(0, 0.1), 0, 1), v281 / 8);
            v282.Position = UDim2.fromScale(v280:NextNumber(), v280:NextNumber());
            v282.AnchorPoint = Vector2.new(0.5, 0.5);
            v282.BorderSizePixel = 0;
            v282.ZIndex = 3;
            table.insert(v278, v282);
        end;
        return v278;
    end;
    local l_PopupsFolder_0 = v275.Config.PopupsFolder;
    local v285 = {};
    for _ = 1, v275.Config.EntanglementPopupCount do
        local l_l_PopupsFolder_0_Children_0 = l_PopupsFolder_0:GetChildren();
        local v288 = l_l_PopupsFolder_0_Children_0[math.random(1, #l_l_PopupsFolder_0_Children_0)];
        local l_ImageLabel_1 = Instance.new("ImageLabel");
        for _, v291 in ipairs({
            "Image",
            "Size",
            "BackgroundTransparency",
            "AnchorPoint",
            "ImageColor3"
        }) do
            l_ImageLabel_1[v291] = v288[v291];
        end;
        table.insert(v285, l_ImageLabel_1);
    end;
    local l_TemporaryUI_0 = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI");
    for _, v294 in pairs(v285) do
        local v295 = {};
        local v296 = math.random(120, 260) / 100;
        local v297 = TweenInfo.new(v296 - 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In);
        local v298 = math.random(90, 130) / 100;
        local v299 = UDim2.fromOffset(v294.Size.X.Offset * v298, v294.Size.Y.Offset * v298);
        v294.Name = "1x1x1x1Popup";
        v294.ImageTransparency = 1;
        v294.Selectable = false;
        v294.Size = v299;
        v294.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(math.random(-100, 100) / 300, math.random(-100, 100) / 300);
        v294:SetAttribute("OGPos", v294.Position);
        v294.Parent = l_TemporaryUI_0;
        l_Debris_0:AddItem(v294, v296);
        do
            local l_v295_0 = v295;
            task.spawn(function() --[[ Line: 1612 ]]
                -- upvalues: v294 (copy), l_TemporaryUI_0 (copy), l_v295_0 (ref), v283 (copy), l_TweenService_0 (ref), v297 (copy)
                local v301 = os.clock();
                while v294 and v294.Parent == l_TemporaryUI_0 and os.clock() - v301 < 0.15 do
                    for _, v303 in ipairs(l_v295_0) do
                        v303:Destroy();
                    end;
                    table.clear(l_v295_0);
                    l_v295_0 = v283(v294);
                    task.wait();
                end;
                v294.ImageTransparency = 0;
                l_TweenService_0:Create(v294, v297, {
                    ImageTransparency = 1
                }):Play();
                for _, v305 in ipairs(l_v295_0) do
                    v305:Destroy();
                end;
            end);
        end;
    end;
    local v306 = os.clock();
    local v312 = l_RunService_0.RenderStepped:Connect(function(_) --[[ Line: 1632 ]]
        -- upvalues: v285 (copy), v306 (copy)
        for _, v309 in pairs(v285) do
            if v309 and v309.Parent then
                local l_v309_Attribute_0 = v309:GetAttribute("OGPos");
                local v311 = os.clock() - v306;
                v309.Position = l_v309_Attribute_0 + UDim2.fromScale(math.random(-100, 100) / (10000 + v311 * 12000), math.random(-100, 100) / (10000 + v311 * 12000));
            end;
        end;
    end);
    task.delay(3, function() --[[ Line: 1642 ]]
        -- upvalues: v312 (copy)
        v312:Disconnect();
    end);
end;
return v6;
]========]
end
end
local function install()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Killers/1x1x1x1/Config]========],edits={{[========[
Speed = 8,]========],[========[
Speed = 8.5,]========]},{[========[
SprintSpeed = 27,]========],[========[
SprintSpeed = 27.25,]========]},{[========[
MassInfectionCooldown = 15,]========],[========[
MassInfectionCooldown = 17,]========]},{[========[
MassInfectionSlashDamage = 25,]========],[========[
MassInfectionSlashDamage = 20,]========]},{[========[
MassInfectionShockwaveSpeed = 100,]========],[========[
MassInfectionShockwaveSpeed = 125,]========]},{[========[
MassInfectionShockwaveLifetime = 6,]========],[========[
MassInfectionShockwaveLifetime = 1.5,]========]},{[========[
MassInfectionShockwaveDamage = 30,]========],[========[
MassInfectionShockwaveDamage = 18,]========]},{[========[
EntanglementCooldown = 15,]========],[========[
EntanglementCooldown = 18,]========]},{[========[
EntanglementSpeed = 125,]========],[========[
EntanglementSpeed = 150,]========]},{[========[
EntanglementPullFactor = 40.92,]========],[========[
EntanglementPullFactor = 20.46,]========]},{[========[
EntanglementHelplessDuration = 6,]========],[========[
EntanglementHelplessDuration = 5,]========]},{[========[
ZombieTargetRange = 24,]========],[========[
ZombieTargetRange = 20,]========]},{[========[
ZombieLoseFocusRange = 40,]========],[========[
ZombieLoseFocusRange = 30,]========]},{[========[
ZombieKillSpeedDuration = 8,]========],[========[
ZombieKillSpeedDuration = 7,]========]},{[========[
MassInfectionSlashDamage = 20,]========],[========[
MassInfectionSlashDamage = 20,
    MassInfectionWindup = 1.5,
    MassInfectionWindupSoundRange = 240,
    MassInfectionHitEffects = {{"Speed", {Level = 2, Duration = 1.5}}},]========]},{[========[
EntanglementDamage = 10,]========],[========[
EntanglementDamage = 10,
    EntanglementMinStunDuration = 0.5,
    EntanglementMaxStunDuration = 0.75,
    EntanglementMaxStunDistance = 75,
    EntanglementGlitchedPullMultiplier = 1.75,]========]},{[========[
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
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
]========],[========[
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
]========]},{[========[
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
]========],[========[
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
]========]},{[========[
    UnstableEyeEffects = {
        {
            "Speed", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
                Duration = 7
            }
        }
    }, 
]========],[========[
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
]========]},{[========[
completely unable to move for 1s]========],[========[
immobilized for 0.5s at point-blank range, scaling linearly to 0.75s at 75 studs or farther]========]},{[========[
for 6s.\n]========],[========[
for 5s.\n]========]},{[========[
increased by 50%]========],[========[
increased by 75%]========]},{[========[
<b>Speed II</b> for 1.25s and <b>Blindness III</b>]========],[========[
<b>Speed II</b> for 1s and <b>Blindness II</b>]========]},{[========[
However, <b>MASS INFECTION</b> will not kill them.]========],[========[
<b>MASS INFECTION</b> can also damage and kill them.]========]},{[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"]========],[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Projectile damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "After a 1.5s windup, slash nearby targets for 20 damage and release a shockwave travelling at 125 studs per second. The shockwave applies Poisoned I for 4s and Glitched I for 5s; hitting a target grants Speed II for 1.5s. Close-range hits apply Poisoned V for 3s and Glitched II for 6s. Targets already afflicted with Glitched take 10 bonus projectile damage. The windup can be heard within 240 studs.\n"]========]}}},
{path=[========[
ReplicatedStorage/Assets/Killers/1x1x1x1/Behavior]========],edits={{[========[
local v6 = {};]========],[========[
local v6 = {};
local OneXBalance = require(game.ReplicatedStorage.Modules.OneXBalance);]========]},{[========[
    if v55.Name == "1x1x1x1Zombie" then
        local _ =]========],[========[
    if v55.Name == "1x1x1x1Zombie" then
        local minionHumanoid = v55:FindFirstChildOfClass("Humanoid");
        if not minionHumanoid or minionHumanoid.Health > 0 then return; end;
        local _ =]========]},{[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
]========],[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            return v64.Config.MassInfectionSlashDamage;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    v57(v64, v68);
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                return v47(v64, v74);
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                    v57(v64, v75);
                                    return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        OneXBalance.ProjectileHit(v64);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = v64.Config.MassInfectionWindupSoundRange
                        });
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup - 0.05, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup + 0.1, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, 1.1333333333333333);
                    v8:ToggleSprinting("MassInfection", false, v64.Config.MassInfectionWindup);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89 and v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.08
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(v64.Config.MassInfectionWindup, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        -- Speed is awarded only on a successful projectile hit.
                    end);
                end;
                return;
            end;
        end
    },
]========]},{[========[
                    local function v124(v106)]========],[========[
                    local entangleLaunchCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6);
                    local entangleOrigin = entangleLaunchCFrame.Position;
                    local entangleProjectile;
                    local function v124(v106)]========]},{[========[
not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors)]========],[========[
not OneXBalance.IsCombatTarget(v106, v105.Rig)]========]},{[========[
local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;]========],[========[
local l_Unit_3 = OneXBalance.PullDirection(v116 - l_v106_Pivot_0.Position);]========]},{[========[
v119 = v119 * 1.3;]========],[========[
v119 = v119 * (v105.Config.EntanglementGlitchedPullMultiplier or 1.75);]========]},{[========[
v106:SetAttribute("Entangled", true);]========],[========[
local immobilizeTime = OneXBalance.EntangleDuration(v105.Config, OneXBalance.TravelDistance(entangleOrigin, entangleProjectile, v106));
                                OneXBalance.MarkEntangled(v106, immobilizeTime);]========]},{[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });]========],[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = immobilizeTime
                                });]========]},{[========[
v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");]========],[========[
local entangledPlayer = game.Players:GetPlayerFromCharacter(v106);
                                if entangledPlayer then v12:FireClientConnection(entangledPlayer, "Entangled", "REMOTE_EVENT"); end;]========]},{[========[
InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),]========],[========[
InitialCFrame = entangleLaunchCFrame,]========]},{[========[
v10.new(v127):Launch();]========],[========[
entangleProjectile = v10.new(v127);
                    entangleProjectile:Launch();]========]},{[========[
v167.Humanoid.Health = v161.Config.ZombieHealth;]========],[========[
OneXBalance.PrepareMinion(v167, v161.Config.ZombieHealth);]========]}}},
{path=[========[
ServerStorage/Assets/Killers/1x1x1x1/Config]========],edits={{[========[
Speed = 8,]========],[========[
Speed = 8.5,]========]},{[========[
SprintSpeed = 27,]========],[========[
SprintSpeed = 27.25,]========]},{[========[
MassInfectionCooldown = 15,]========],[========[
MassInfectionCooldown = 17,]========]},{[========[
MassInfectionSlashDamage = 25,]========],[========[
MassInfectionSlashDamage = 20,]========]},{[========[
MassInfectionShockwaveSpeed = 100,]========],[========[
MassInfectionShockwaveSpeed = 125,]========]},{[========[
MassInfectionShockwaveLifetime = 6,]========],[========[
MassInfectionShockwaveLifetime = 1.5,]========]},{[========[
MassInfectionShockwaveDamage = 30,]========],[========[
MassInfectionShockwaveDamage = 18,]========]},{[========[
EntanglementCooldown = 15,]========],[========[
EntanglementCooldown = 18,]========]},{[========[
EntanglementSpeed = 125,]========],[========[
EntanglementSpeed = 150,]========]},{[========[
EntanglementPullFactor = 40.92,]========],[========[
EntanglementPullFactor = 20.46,]========]},{[========[
EntanglementHelplessDuration = 6,]========],[========[
EntanglementHelplessDuration = 5,]========]},{[========[
ZombieTargetRange = 24,]========],[========[
ZombieTargetRange = 20,]========]},{[========[
ZombieLoseFocusRange = 40,]========],[========[
ZombieLoseFocusRange = 30,]========]},{[========[
ZombieKillSpeedDuration = 8,]========],[========[
ZombieKillSpeedDuration = 7,]========]},{[========[
MassInfectionSlashDamage = 20,]========],[========[
MassInfectionSlashDamage = 20,
    MassInfectionWindup = 1.5,
    MassInfectionWindupSoundRange = 240,
    MassInfectionHitEffects = {{"Speed", {Level = 2, Duration = 1.5}}},]========]},{[========[
EntanglementDamage = 10,]========],[========[
EntanglementDamage = 10,
    EntanglementMinStunDuration = 0.5,
    EntanglementMaxStunDuration = 0.75,
    EntanglementMaxStunDistance = 75,
    EntanglementGlitchedPullMultiplier = 1.75,]========]},{[========[
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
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
]========],[========[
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
]========]},{[========[
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
]========],[========[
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
]========]},{[========[
    UnstableEyeEffects = {
        {
            "Speed", 
            {
                Stackable = true, 
                Level = 2, 
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
                Duration = 7
            }
        }
    }, 
]========],[========[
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
]========]},{[========[
completely unable to move for 1s]========],[========[
immobilized for 0.5s at point-blank range, scaling linearly to 0.75s at 75 studs or farther]========]},{[========[
for 6s.\n]========],[========[
for 5s.\n]========]},{[========[
increased by 50%]========],[========[
increased by 75%]========]},{[========[
<b>Speed II</b> for 1.25s and <b>Blindness III</b>]========],[========[
<b>Speed II</b> for 1s and <b>Blindness II</b>]========]},{[========[
However, <b>MASS INFECTION</b> will not kill them.]========],[========[
<b>MASS INFECTION</b> can also damage and kill them.]========]},{[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"]========],[========[
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Projectile damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "After a 1.5s windup, slash nearby targets for 20 damage and release a shockwave travelling at 125 studs per second. The shockwave applies Poisoned I for 4s and Glitched I for 5s; hitting a target grants Speed II for 1.5s. Close-range hits apply Poisoned V for 3s and Glitched II for 6s. Targets already afflicted with Glitched take 10 bonus projectile damage. The windup can be heard within 240 studs.\n"]========]}}},
{path=[========[
ServerStorage/Assets/Killers/1x1x1x1/Behavior]========],edits={{[========[
local v6 = {};]========],[========[
local v6 = {};
local OneXBalance = require(game.ReplicatedStorage.Modules.OneXBalance);]========]},{[========[
    if v55.Name == "1x1x1x1Zombie" then
        local _ =]========],[========[
    if v55.Name == "1x1x1x1Zombie" then
        local minionHumanoid = v55:FindFirstChildOfClass("Humanoid");
        if not minionHumanoid or minionHumanoid.Health > 0 then return; end;
        local _ =]========]},{[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
]========],[========[
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            return v64.Config.MassInfectionSlashDamage;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    v57(v64, v68);
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                return v47(v64, v74);
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                    v57(v64, v75);
                                    return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        OneXBalance.ProjectileHit(v64);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = v64.Config.MassInfectionWindupSoundRange
                        });
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup - 0.05, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup + 0.1, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, 1.1333333333333333);
                    v8:ToggleSprinting("MassInfection", false, v64.Config.MassInfectionWindup);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89 and v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.08
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(v64.Config.MassInfectionWindup, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        -- Speed is awarded only on a successful projectile hit.
                    end);
                end;
                return;
            end;
        end
    },
]========]},{[========[
                    local function v124(v106)]========],[========[
                    local entangleLaunchCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6);
                    local entangleOrigin = entangleLaunchCFrame.Position;
                    local entangleProjectile;
                    local function v124(v106)]========]},{[========[
not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors)]========],[========[
not OneXBalance.IsCombatTarget(v106, v105.Rig)]========]},{[========[
local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;]========],[========[
local l_Unit_3 = OneXBalance.PullDirection(v116 - l_v106_Pivot_0.Position);]========]},{[========[
v119 = v119 * 1.3;]========],[========[
v119 = v119 * (v105.Config.EntanglementGlitchedPullMultiplier or 1.75);]========]},{[========[
v106:SetAttribute("Entangled", true);]========],[========[
local immobilizeTime = OneXBalance.EntangleDuration(v105.Config, OneXBalance.TravelDistance(entangleOrigin, entangleProjectile, v106));
                                OneXBalance.MarkEntangled(v106, immobilizeTime);]========]},{[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });]========],[========[
v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = immobilizeTime
                                });]========]},{[========[
v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");]========],[========[
local entangledPlayer = game.Players:GetPlayerFromCharacter(v106);
                                if entangledPlayer then v12:FireClientConnection(entangledPlayer, "Entangled", "REMOTE_EVENT"); end;]========]},{[========[
InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),]========],[========[
InitialCFrame = entangleLaunchCFrame,]========]},{[========[
v10.new(v127):Launch();]========],[========[
entangleProjectile = v10.new(v127);
                    entangleProjectile:Launch();]========]},{[========[
v167.Humanoid.Health = v161.Config.ZombieHealth;]========],[========[
OneXBalance.PrepareMinion(v167, v161.Config.ZombieHealth);]========]}}}}
local helperSource=[========[
local Statuses=require(game.ReplicatedStorage.Modules.Statuses)
local Balance={}
function Balance.EntangleDuration(config,distance)
 local fraction=math.clamp(distance/(config.EntanglementMaxStunDistance or 75),0,1)
 return(config.EntanglementMinStunDuration or .5)+((config.EntanglementMaxStunDuration or .75)-(config.EntanglementMinStunDuration or .5))*fraction
end
function Balance.TravelDistance(origin,projectile,victim)
 local frame=projectile and(projectile.PreviousCFrame or projectile.InitialCFrame)
 local position=typeof(frame)=="CFrame"and frame.Position or victim and victim.PrimaryPart and victim.PrimaryPart.Position
 return position and(position-origin).Magnitude or 0
end
function Balance.IsCombatTarget(victim,owner)
 if not victim or victim==owner or not victim:IsA("Model")then return false end
 local hum=victim:FindFirstChildOfClass("Humanoid")
 local players=workspace:FindFirstChild("Players")
 local survivors=players and players:FindFirstChild("Survivors")
 local killers=players and players:FindFirstChild("Killers")
 return((survivors and victim:IsDescendantOf(survivors))or(killers and victim:IsDescendantOf(killers)))and hum and hum.Health>0 and victim.PrimaryPart~=nil
end
function Balance.PullDirection(delta)
 return delta.Magnitude>.001 and delta.Unit or Vector3.new(0,0,0)
end
function Balance.MarkEntangled(victim,duration)
 local serial=(victim:GetAttribute("OneXEntangleSerial")or 0)+1
 victim:SetAttribute("OneXEntangleSerial",serial);victim:SetAttribute("Entangled",true)
 task.delay(duration,function()
  if victim.Parent and victim:GetAttribute("OneXEntangleSerial")==serial then victim:SetAttribute("Entangled",nil)end
 end)
end
function Balance.ProjectileHit(actor)
 for _,effect in actor.Config.MassInfectionHitEffects or {}do Statuses:ApplyStatus(actor.Rig,effect[1],table.clone(effect[2]))end
end
function Balance.PrepareMinion(model,health)
 local hum=model:FindFirstChildOfClass("Humanoid")
 if not hum then return end
 hum.MaxHealth=health or 25;hum.Health=hum.MaxHealth
 model:SetAttribute("Invincible",nil)
 local dead=false
 local connections={}
 local function disconnect()for _,connection in connections do connection:Disconnect()end end
 local function died()
  if dead then return end
  dead=true;disconnect()
  hum.EvaluateStateMachine=true
  hum:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
  if model.PrimaryPart then model.PrimaryPart.Anchored=false end
  local animator=hum:FindFirstChildOfClass("Animator")
  if animator then for _,track in animator:GetPlayingAnimationTracks()do track:Stop(.05)end end
  hum:ChangeState(Enum.HumanoidStateType.Dead)
  game:GetService("Debris"):AddItem(model,3)
 end
 table.insert(connections,hum.Died:Connect(died))
 table.insert(connections,hum.HealthChanged:Connect(function(value)if value<=0 then died()end end))
 table.insert(connections,model.Destroying:Connect(disconnect))
 return died
end
return Balance
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("OneXBalance")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different OneXBalance helper exists. Nothing changed.")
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
if #planned==0 and existing then print("1x update already installed.");return end
local backup=Instance.new("Folder");backup.Name="OneXUpdateBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="OneXBalance";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("1x update 3 installed, including minion damage and distance-scaled Entanglement. Save and restart Play. Backup: "..backup:GetFullName())

end
setup();install();install()
assert(game.ReplicatedStorage.Assets.Killers["1x1x1x1"].Config.Source==[========[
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
	RenderImage = "rbxassetid://76610168896044",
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
return v7;]========])
assert(game.ReplicatedStorage.Assets.Killers["1x1x1x1"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_Debris_0 = game:GetService("Debris");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local _ = game:GetService("UserInputService");
local v6 = {};
local OneXBalance = require(game.ReplicatedStorage.Modules.OneXBalance);
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Util);
local v9 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v10 = require(l_ReplicatedStorage_0.Modules.Projectiles);
local v11 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v12 = require(l_ReplicatedStorage_0.Modules.Network);
local v13 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v14 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v15 = {
    "Big",
    "Flames",
    "Shockwave",
    "Small :D",
    "SmokeBLACK",
    "SmokeRed"
};
local function _(v16) --[[ Line: 29 ]] --[[ Name: hasGlitched ]]
    -- upvalues: v11 (copy)
    return v11:PlayerHasStatus(v16, "Glitched");
end;
local function _(v18, v19, v20, v21, v22) --[[ Line: 34 ]] --[[ Name: pull ]]
    -- upvalues: v11 (copy), l_Debris_0 (copy)
    local l_Humanoid_0 = v18:FindFirstChild("Humanoid");
    if not l_Humanoid_0 or l_Humanoid_0.Health <= 0 or not v18.PrimaryPart then
        return;
    else
        local l_v18_Pivot_0 = v18:GetPivot();
        local l_v19_Pivot_0 = v19:GetPivot();
        local l_Magnitude_0 = (l_v18_Pivot_0.Position - l_v19_Pivot_0.Position).Magnitude;
        v21 = v21 or 2.5;
        v22 = v22 or 10;
        local v27 = nil;
        if l_Magnitude_0 <= v22 then
            v27 = l_v19_Pivot_0.Position + l_v19_Pivot_0.LookVector * v21;
        else
            local l_Unit_0 = (l_v19_Pivot_0.Position - l_v18_Pivot_0.Position).Unit;
            v27 = l_v18_Pivot_0.Position + l_Unit_0 * v22;
        end;
        local l_Unit_1 = (v27 - l_v18_Pivot_0.Position).Unit;
        local l_Magnitude_1 = (v27 - l_v18_Pivot_0.Position).Magnitude;
        local v31 = (v20 or 50) * math.clamp(l_Magnitude_1 / 10, 0.5, 2);
        if v11:PlayerHasStatus(v18, "Glitched") then
            v31 = v31 * 1.3;
        end;
        local l_Attachment_0 = Instance.new("Attachment");
        l_Attachment_0.Parent = v18.PrimaryPart;
        local l_LinearVelocity_0 = Instance.new("LinearVelocity");
        l_LinearVelocity_0.Parent = v18.PrimaryPart;
        l_LinearVelocity_0.Attachment0 = l_Attachment_0;
        l_LinearVelocity_0.MaxForce = 40000;
        l_LinearVelocity_0.VectorVelocity = l_Unit_1 * v31;
        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World;
        l_Debris_0:AddItem(l_LinearVelocity_0, 0.35);
        l_Debris_0:AddItem(l_Attachment_0, 0.35);
        task.delay(0.35, function() --[[ Line: 77 ]]
            -- upvalues: v18 (copy)
            if v18.PrimaryPart then
                v18.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
            end;
        end);
        return;
    end;
end;
local function v42(v35, v36) --[[ Line: 84 ]] --[[ Name: toggleSwords ]]
    if v35 and v35.Parent and v35:FindFirstChild("ExtraModels") then
        for v37, v38 in pairs({
            v35.ExtraModels.HaxxedSwordLeft,
            v35.ExtraModels.HaxxedSwordRight
        }) do
            local v39 = v37 == 1 and "L" or "R";
            v38.Parts[("HaxxedBlade%*2"):format(v39)].Transparency = v36 and 0 or 1;
            for _, v41 in pairs(v38.Parts[("HaxxedBlade%*"):format(v39)]:GetChildren()) do
                if v41:IsA("Beam") or v41:IsA("ParticleEmitter") then
                    v41.Enabled = v36;
                end;
            end;
        end;
    end;
end;
local function v47(v43, v44) --[[ Line: 98 ]] --[[ Name: __getShockwaveDamage ]]
    -- upvalues: v11 (copy)
    if not v43.Rig then
        return;
    else
        local l_MassInfectionShockwaveDamage_0 = v43.Config.MassInfectionShockwaveDamage;
        local v46 = v44:FindFirstChild("Humanoid") ~= nil;
        if v11:PlayerHasStatus(v44, "Glitched") and v46 then
            l_MassInfectionShockwaveDamage_0 = l_MassInfectionShockwaveDamage_0 + v43.Config.MassInfectionShockwaveBonusDamage;
        end;
        return l_MassInfectionShockwaveDamage_0;
    end;
end;
local function v53(v48, v49, v50, ...) --[[ Line: 124 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 125 ]]
        -- upvalues: v50 (copy), v48 (copy)
        if v50.Behavior[v48] then
            return v50.Behavior[v48](v50, ...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v49, v48, l_result_0)));
    end;
    return l_result_0;
end;
local function v57(v54, v55) --[[ Line: 138 ]] --[[ Name: zombieCheck ]]
    -- upvalues: v11 (copy)
    if v55.Name == "1x1x1x1Zombie" then
        local minionHumanoid = v55:FindFirstChildOfClass("Humanoid");
        if not minionHumanoid or minionHumanoid.Health > 0 then return; end;
        local _ = v11:PlayerHasStatus(v54.Player, "Speed");
        v11:ApplyStatus(v54.Rig, "Speed", {
            Stackable = true,
            MaxLevel = 1,
            Level = v54.Config.ZombieKillSpeedLevel,
            Duration = v54.Config.ZombieKillSpeedDuration
        });
        v54:PlayVoiceline("MinionSpeed", {
            Priority = 3
        });
        return true;
    else
        return;
    end;
end;
v6.Abilities = {
    Slash = {
        LayoutOrder = 1,
        Icon = "rbxassetid://120590195585579",
        KeybindType = "MainAbility",
        Callback = function(v58) --[[ Line: 154 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v9 (copy), v57 (copy), v8 (copy), v11 (copy)
            if game["Run Service"]:IsServer() then
                v58.AbilitiesDisabled = true;
                v7:Play(v58.Config.Sounds.Swing, {
                    Parent = v58.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.25
                });
                task.delay(v58.Config.SlashWindup, function() --[[ Line: 161 ]]
                    -- upvalues: v9 (ref), v58 (copy), v57 (ref), v8 (ref), v11 (ref), v7 (ref)
                    local _ = v9:CreateHitbox(v58.Player, { AbilityType = "MainAbility", IsProjectile = false,
                        Size = Vector3.new(4.5, 6, 7.5, 0),
                        CFrameOffset = CFrame.new(0, 0, -1.75),
                        Damage = function(v59) --[[ Line: 165 ]] --[[ Name: Damage ]]
                            -- upvalues: v58 (ref)
                            if v59.Name == "1x1x1x1Zombie" then
                                local l_Humanoid_1 = v59:FindFirstChild("Humanoid");
                                if l_Humanoid_1 then
                                    return l_Humanoid_1.MaxHealth;
                                end;
                            end;
                            return v58.Config.SlashDamage;
                        end,
                        Time = v58.Config.SlashLinger,
                        Knockback = 2,
                        HitMultiple = false,
                        ExecuteOnKill = true,
                        Connections = {
                            Hit = function(v61, v62) --[[ Line: 182 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v58 (ref), v8 (ref), v11 (ref), v7 (ref)
                                if v61.Name == "1x1x1x1Zombie" then
                                    v57(v58, v61);
                                    return;
                                else
                                    v57(v58, v61);
                                    v8:CreateSpeedMultiplier(v61, 1.5, "HitSpeedBonus", 1.25);
                                    v11:ApplyStatus(v61, "Poisoned", {
                                        Stackable = true,
                                        Level = v58.Config.SlashPoisonLevel,
                                        Duration = v58.Config.SlashPoisonDuration
                                    });
                                    v11:ApplyStatus(v61, "Glitched", {
                                        Stackable = true,
                                        Level = v58.Config.SlashGlitchLevel,
                                        Duration = v58.Config.SlashGlitchDuration
                                    });
                                    if v62 then
                                        v7:Play(v58.Config.Sounds.Hit, {
                                            Parent = v58.Rig.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                end);
                task.delay(1, function() --[[ Line: 202 ]]
                    -- upvalues: v58 (copy)
                    v58.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v58.Animations.Slash:Play(0.175);
                end;
                return;
            end;
        end
    },
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            return v64.Config.MassInfectionSlashDamage;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    v57(v64, v68);
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                return v47(v64, v74);
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                    v57(v64, v75);
                                    return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        OneXBalance.ProjectileHit(v64);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = v64.Config.MassInfectionWindupSoundRange
                        });
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup - 0.05, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup + 0.1, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, 1.1333333333333333);
                    v8:ToggleSprinting("MassInfection", false, v64.Config.MassInfectionWindup);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89 and v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.08
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(v64.Config.MassInfectionWindup, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        -- Speed is awarded only on a successful projectile hit.
                    end);
                end;
                return;
            end;
        end
    },
    Entanglement = {
        LayoutOrder = 3,
        Icon = "rbxassetid://119069138923680",
        KeybindType = "AltAbility2",
        Callback = function(v105) --[[ Line: 509 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v42 (copy), v57 (copy), v11 (copy), l_Debris_0 (copy), v8 (copy), v12 (copy), l_ReplicatedStorage_0 (copy), v10 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v105.AbilitiesDisabled = true;
                v7:Play(v105.Config.Sounds.EntanglementActivate, {
                    Parent = v105.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.5
                });
                v53("EntangleStart", ("%*/EntangleStart"):format(script.Parent), v105);
                task.delay(0.75, function() --[[ Line: 516 ]]
                    -- upvalues: v42 (ref), v105 (copy), v57 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    v42(v105.Rig, false);
                    local entangleLaunchCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6);
                    local entangleOrigin = entangleLaunchCFrame.Position;
                    local entangleProjectile;
                    local function v124(v106) --[[ Line: 520 ]] --[[ Name: onEntangledHit ]]
                        -- upvalues: v57 (ref), v105 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref)
                        if v106.Name == "1x1x1x1Zombie" then
                            local l_Humanoid_2 = v106:FindFirstChild("Humanoid");
                            if l_Humanoid_2 then
                                l_Humanoid_2.Health = 0;
                            end;
                            v57(v105, v106);
                            return;
                        else
                            v57(v105, v106);
                            v7:Play(v105.Config.Sounds.Hit, {
                                Parent = v106.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.25
                            });
                            if not OneXBalance.IsCombatTarget(v106, v105.Rig) then
                                return;
                            else
                                local l_Humanoid_3 = v106:FindFirstChild("Humanoid");
                                if l_Humanoid_3 and l_Humanoid_3.Health > 0 and v106.PrimaryPart then
                                    local l_v106_Pivot_0 = v106:GetPivot();
                                    local l_Pivot_0 = v105.Player.Character:GetPivot();
                                    local l_Magnitude_3 = (l_v106_Pivot_0.Position - l_Pivot_0.Position).Magnitude;
                                    local v112 = v105.Config.EntangelmentInFrontOffset or 2.5;
                                    local v113 = v105.Config.EntanglementMaxPullDistance or 10;
                                    local v114 = v105.Config.EntanglementPullFactor or 50;
                                    local v115 = l_Pivot_0.Position + l_Pivot_0.LookVector * v112;
                                    local v116 = nil;
                                    if l_Magnitude_3 <= v113 then
                                        v116 = v115;
                                    else
                                        local l_Unit_2 = (l_Pivot_0.Position - l_v106_Pivot_0.Position).Unit;
                                        v116 = l_v106_Pivot_0.Position + l_Unit_2 * v113;
                                    end;
                                    if (l_Pivot_0.Position - l_v106_Pivot_0.Position).Magnitude < (v116 - l_v106_Pivot_0.Position).Magnitude then
                                        v116 = v115;
                                    end;
                                    local l_Unit_3 = OneXBalance.PullDirection(v116 - l_v106_Pivot_0.Position);
                                    local v119 = v114 * math.clamp((v116 - l_v106_Pivot_0.Position).Magnitude / 10, 0.5, 2);
                                    if v11:PlayerHasStatus(v106, "Glitched") then
                                        v119 = v119 * (v105.Config.EntanglementGlitchedPullMultiplier or 1.75);
                                    end;
                                    local l_Attachment_1 = Instance.new("Attachment");
                                    l_Attachment_1.Parent = v106.PrimaryPart;
                                    local l_LinearVelocity_1 = Instance.new("LinearVelocity");
                                    l_LinearVelocity_1.Parent = v106.PrimaryPart;
                                    l_LinearVelocity_1.Attachment0 = l_Attachment_1;
                                    l_LinearVelocity_1.MaxForce = 40000;
                                    l_LinearVelocity_1.VectorVelocity = l_Unit_3 * v119;
                                    l_LinearVelocity_1.RelativeTo = Enum.ActuatorRelativeTo.World;
                                    l_Debris_0:AddItem(l_LinearVelocity_1, 0.35);
                                    l_Debris_0:AddItem(l_Attachment_1, 0.35);
                                    task.delay(0.35, function() --[[ Line: 592 ]]
                                        -- upvalues: v106 (copy)
                                        if v106.PrimaryPart then
                                            v106.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                        end;
                                    end);
                                end;
                                v8:RevealPlayerAuraTo(v105.Player, v106, v105.Config.EntanglementAuraDuration);
                                for _, v123 in v105.Config.EntanglementEffects do
                                    v11:ApplyStatus(v106, table.unpack(v123));
                                end;
                                local immobilizeTime = OneXBalance.EntangleDuration(v105.Config, OneXBalance.TravelDistance(entangleOrigin, entangleProjectile, v106));
                                OneXBalance.MarkEntangled(v106, immobilizeTime);
                                v11:ApplyStatus(v106, "Helpless", {
                                    Level = 1,
                                    Duration = v105.Config.EntanglementHelplessDuration
                                });
                                v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = immobilizeTime
                                });
                                local entangledPlayer = game.Players:GetPlayerFromCharacter(v106);
                                if entangledPlayer then v12:FireClientConnection(entangledPlayer, "Entangled", "REMOTE_EVENT"); end;
                                if tostring(v106.Parent) == "Survivors" then
                                    require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v105.Player, {
                                        Action = "Landed Entanglement hit",
                                        RewardType = "RegularKillerAction"
                                    });
                                end;
                                return;
                            end;
                        end;
                    end;
                    local v125 = {
                        Size = Vector3.new(4.5, 1.75, 5, 0),
                        Damage = v105.Config.EntanglementDamage,
                        Time = v105.Config.EntanglementLifetime,
                        Knockback = 0.5,
                        HitMultiple = true,
                        PredictVelocity = false,
                        Connections = {
                            Hit = v124
                        }
                    };
                    local v126 = v105.Config.SwordsTemplate:Clone();
                    v7:Play(v105.Config.Sounds.EntanglementProjectile, {
                        Parent = v126.PrimaryPart,
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                        Volume = 0.25,
                        Looped = true,
                        RollOffMaxDistance = 40
                    });
                    local v127 = {
                        Owner = v105.Player,
                        HitboxConfig = v125,
                        Lifetime = v105.Config.EntanglementLifetime,
                        InitialCFrame = entangleLaunchCFrame,
                        InitialVelocity = v105:GetPivot().LookVector * v105.Config.EntanglementSpeed,
                        Model = v126
                    };
                    entangleProjectile = v10.new(v127);
                    entangleProjectile:Launch();
                end);
                task.delay(1.5, function() --[[ Line: 653 ]]
                    -- upvalues: v105 (copy), v42 (ref)
                    v105.AbilitiesDisabled = false;
                    v42(v105.Rig, true);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v105.Animations.Entanglement:Play(0.175, 0.9, nil);
                    v105.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v128 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_2 = v8:CreateSpeedMultiplier(v105.Player, 1, "Entanglement", 1.3, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_2, TweenInfo.new(0.45), {
                        Value = 0.1
                    }):Play();
                    task.spawn(function() --[[ Line: 674 ]]
                        -- upvalues: v105 (copy), l_v8_SpeedMultiplier_2 (copy), l_RunService_0 (ref), v128 (copy)
                        local v130 = os.clock();
                        local l_StaminaGain_0 = v105.Config.StaminaGain;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_2 and l_v8_SpeedMultiplier_2.Parent and os.clock() - v130 < 1.1 do
                            if v105.Player.Character and v105.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v128.Stamina = math.clamp(v128.Stamina + l_StaminaGain_0 * l_RunService_0.Heartbeat:Wait(), v128.MinStamina, v128.StaminaCap or v128.MaxStamina);
                                v128.__staminaChangedEvent:Fire(v128.Stamina);
                            end;
                        end;
                        if v105.Player.Character then
                            v105.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                end;
                return;
            end;
        end
    },
    UnstableEye = {
        LayoutOrder = 4,
        Icon = "rbxassetid://135373963092918",
        KeybindType = "AltAbility3",
        Callback = function(v132) --[[ Line: 721 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v11 (copy), v15 (copy), l_ReplicatedStorage_0 (copy), l_RunService_0 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
            if game["Run Service"]:IsServer() then
                v132.AbilitiesDisabled = true;
                v7:Play(v132.Config.Sounds.UnstableEyeActivate, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.6,
                    RollOffMaxDistance = 400
                });
                v7:Play(v132.Config.Sounds.UnstableEyeMode, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = 1.25,
                    Volume = 0.25
                });
                task.delay(0.9, function() --[[ Line: 729 ]]
                    -- upvalues: v132 (copy), v8 (ref), v11 (ref)
                    local l_Unstable_0 = v132.Rig.HumanoidRootPart:FindFirstChild("Unstable");
                    if l_Unstable_0 then
                        v8:EmitParticlesFromAttachment(l_Unstable_0);
                    end;
                    for _, v135 in v132.Config.UnstableEyeEffects do
                        v11:ApplyStatus(v132.Player, table.unpack(v135));
                    end;
                end);
                task.delay(1.5, function() --[[ Line: 741 ]]
                    -- upvalues: v132 (copy)
                    v132.AbilitiesDisabled = false;
                end);
                task.delay(0.9, function() --[[ Line: 746 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v137 in v15 do
                        local l_FirstChild_2 = v132.Rig.Head.EyesFlare:FindFirstChild(v137);
                        if l_FirstChild_2 then
                            l_FirstChild_2.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.1, function() --[[ Line: 756 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v140 in v15 do
                        local l_FirstChild_3 = v132.Rig.Head.EyesFlare:FindFirstChild(v140);
                        if l_FirstChild_3 then
                            l_FirstChild_3.Enabled = false;
                        end;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v132.Animations.UnstableEye:Play(0.175);
                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v142 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    if v132.__currentMultiplier then
                        v132.__currentMultiplier:Destroy();
                        v132.__currentMultiplier = nil;
                    end;
                    local l_v8_SpeedMultiplier_3 = v8:CreateSpeedMultiplier(v132.Player, 1, "UnstableEye", 1, true);
                    v132.__currentMultiplier = l_v8_SpeedMultiplier_3;
                    local v144 = nil;
                    do
                        local l_v144_0 = v144;
                        l_v144_0 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 790 ]]
                            -- upvalues: l_v8_SpeedMultiplier_3 (copy), l_v144_0 (ref), v132 (copy), v142 (copy), l_TweenService_0 (ref)
                            if not l_v8_SpeedMultiplier_3 or not l_v8_SpeedMultiplier_3.Parent then
                                if l_v144_0 then
                                    l_v144_0:Disconnect();
                                    l_v144_0 = nil;
                                end;
                                if v132.Player.Character then
                                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                                end;
                                return;
                            elseif v142.IsSprinting then
                                local v146 = v132.Config.Speed / v132.Config.SprintSpeed;
                                l_TweenService_0:Create(l_v8_SpeedMultiplier_3, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Value = v146
                                }):Play();
                                return;
                            else
                                l_v8_SpeedMultiplier_3.Value = 1;
                                return;
                            end;
                        end);
                        task.delay(1, function() --[[ Line: 814 ]]
                            -- upvalues: l_v144_0 (ref), v132 (copy)
                            if l_v144_0 then
                                l_v144_0:Disconnect();
                                l_v144_0 = nil;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        task.spawn(function() --[[ Line: 827 ]]
                            -- upvalues: v132 (copy), l_v8_SpeedMultiplier_3 (copy), l_RunService_0 (ref), v142 (copy)
                            local v147 = v132.Config.StaminaGain * 1.05;
                            task.wait(0.2);
                            while l_v8_SpeedMultiplier_3 and l_v8_SpeedMultiplier_3.Parent do
                                if v132.Player.Character and v132.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                    l_RunService_0.Heartbeat:Wait();
                                else
                                    v142.Stamina = math.clamp(v142.Stamina + v147 * l_RunService_0.Heartbeat:Wait(), v142.MinStamina, v142.StaminaCap or v142.MaxStamina);
                                    v142.__staminaChangedEvent:Fire(v142.Stamina);
                                end;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        local l_UnstableEyeVignette_0 = v132.Config.UnstableEyeVignette;
                        local v149 = l_UnstableEyeVignette_0 and l_UnstableEyeVignette_0:Clone();
                        local v150 = v149 and v149:FindFirstChildOfClass("ImageLabel");
                        if l_UnstableEyeVignette_0 and v149 and v150 then
                            v150.ImageTransparency = 1;
                            l_Debris_0:AddItem(v149, 3);
                            v149.Parent = v132.Player.PlayerGui;
                        end;
                        local l_v8_FOVMultiplier_1 = v8:CreateFOVMultiplier(v132.Player, 1, "UnstableEye");
                        l_Debris_0:AddItem(l_v8_FOVMultiplier_1, 1.5);
                        l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = 0.9
                        }):Play();
                        task.delay(0.85, function() --[[ Line: 883 ]]
                            -- upvalues: l_v8_FOVMultiplier_1 (copy), v150 (copy), l_TweenService_0 (ref)
                            l_v8_FOVMultiplier_1.Value = 0.86;
                            if v150 then
                                v150.ImageTransparency = 0.3;
                                l_TweenService_0:Create(v150, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    ImageTransparency = 1
                                }):Play();
                            end;
                            l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                Value = 1
                            }):Play();
                        end);
                        task.delay(0.9, function() --[[ Line: 914 ]]
                            -- upvalues: v8 (ref), v132 (copy)
                            for _, v153 in pairs(workspace.Players.Survivors:GetChildren()) do
                                local l_Humanoid_4 = v153:FindFirstChild("Humanoid");
                                if l_Humanoid_4 then
                                    for _, v156 in pairs(v153:GetDescendants()) do
                                        if v156:IsA("Highlight") and v156.Name == "PlayerAura" then
                                            v156:Destroy();
                                        end;
                                    end;
                                    local v157 = l_Humanoid_4.Health / l_Humanoid_4.MaxHealth;
                                    local v158 = Color3.fromHSV(v157 / 3, 0.6, 1);
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration, v158);
                                else
                                    for _, v160 in pairs(v153:GetDescendants()) do
                                        if v160:IsA("Highlight") and v160.Name == "PlayerAura" then
                                            v160:Destroy();
                                        end;
                                    end;
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration);
                                end;
                            end;
                        end);
                    end;
                end;
                return;
            end;
        end
    },
    RejuvenateTheRotten = {
        LayoutOrder = 5,
        Icon = "rbxassetid://102037518703784",
        KeybindType = "AltAbility4",
        Charges = 0,
        Callback = function(v161) --[[ Line: 951 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v8 (copy), l_ReplicatedStorage_0 (copy), v11 (copy), v15 (copy)
            if game["Run Service"]:IsServer() then
                v161.AbilitiesDisabled = true;
                v7:Play(v161.Config.Sounds.RejuvenateTheRottenActivate, {
                    Parent = v161.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75
                });
                task.delay(1, function() --[[ Line: 960 ]]
                    -- upvalues: v161 (copy), v53 (ref), v7 (ref), v8 (ref), l_ReplicatedStorage_0 (ref), v11 (ref)
                    local l_PrimaryPart_0 = v161.Rig.PrimaryPart;
                    local l_pairs_0 = pairs;
                    local v164 = v161.KilledLocations or {};
                    for v165, v166 in l_pairs_0(v164) do
                        v161.KilledLocations[v165] = nil;
                        task.spawn(function() --[[ Line: 965 ]]
                            -- upvalues: v161 (ref), v53 (ref), v7 (ref), v8 (ref), v166 (copy), l_PrimaryPart_0 (copy), l_ReplicatedStorage_0 (ref), v11 (ref)
                            local v167 = nil;
                            if v161.Behavior.GetZombie then
                                v167 = v53("GetZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161);
                            end;
                            if not v167 or not v161.Behavior.GetZombie then
                                v167 = v161.Config.ZombieTemplate:IsA("Model") and v161.Config.ZombieTemplate:Clone() or v161.Config.ZombieTemplate:GetChildren()[math.random(1, #v161.Config.ZombieTemplate:GetChildren())]:Clone();
                            end;
                            v167:SetAttribute("ExecutionsDisabled", true);
                            v167:SetAttribute("OverrideRagdollValidation", true);
                            v167.Name = "1x1x1x1Zombie";
                            v167:SetAttribute("HitboxPriority", 0);
                            v167.PrimaryPart.Anchored = true;
                            OneXBalance.PrepareMinion(v167, v161.Config.ZombieHealth);
                            v167.Humanoid.EvaluateStateMachine = false;
                            v167.Parent = workspace.Map.Ingame;
                            v53("SummonZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161, v167);
                            local l_Highlight_0 = Instance.new("Highlight");
                            l_Highlight_0.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                            l_Highlight_0.FillColor = Color3.fromRGB(0, 100, 0);
                            l_Highlight_0.OutlineColor = Color3.fromRGB(0, 150, 0);
                            l_Highlight_0.FillTransparency = 0.5;
                            l_Highlight_0.OutlineTransparency = 0;
                            l_Highlight_0.Adornee = v167;
                            local l_PlayerGui_0 = v161.Player:FindFirstChild("PlayerGui");
                            if l_PlayerGui_0 then
                                local l_ZombieHighlights_0 = l_PlayerGui_0:FindFirstChild("ZombieHighlights");
                                if not l_ZombieHighlights_0 then
                                    l_ZombieHighlights_0 = Instance.new("Folder");
                                    l_ZombieHighlights_0.Name = "ZombieHighlights";
                                    l_ZombieHighlights_0.Parent = l_PlayerGui_0;
                                end;
                                l_Highlight_0.Parent = l_ZombieHighlights_0;
                            else
                                l_Highlight_0.Parent = v167;
                            end;
                            v167.AncestryChanged:Connect(function() --[[ Line: 1012 ]]
                                -- upvalues: v167 (ref), l_Highlight_0 (copy)
                                if not v167.Parent then
                                    l_Highlight_0:Destroy();
                                end;
                            end);
                            local v171 = v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionIdle, {
                                Parent = v167.PrimaryPart,
                                Looped = true,
                                Volume = 0
                            });
                            game.TweenService:Create(v171, TweenInfo.new(2.5), {
                                Volume = 0.5
                            }):Play();
                            v8:FixCharacter(v167, "Killers");
                            v8:AddHitboxes(v167, "Killers");
                            local v172 = {};
                            for v173, v174 in pairs(v161.Config.ZombieAnimations) do
                                v172[v173] = v8:LoadAnimationFromID(v167, v174);
                            end;
                            v172.Summon:Play(0);
                            v172.Idle:Play(0);
                            local l_lookAt_0 = CFrame.lookAt;
                            local l_v166_0 = v166;
                            local v177 = Vector3.new(l_PrimaryPart_0.Position.X, v166.Y, l_PrimaryPart_0.Position.Z);
                            v167:SetPrimaryPartCFrame(l_lookAt_0(l_v166_0, v177));
                            v7:Play(v161.Config.Sounds.RejuvenateTheRottenRevive, {
                                Parent = v167.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.5
                            });
                            local v178 = false;
                            v172.Summon.Stopped:Connect(function() --[[ Line: 1041 ]]
                                -- upvalues: v178 (ref)
                                v178 = true;
                            end);
                            local v179 = 0;
                            while not v178 and v167.Parent and v167.Humanoid.Health > 0 do
                                v179 = v179 + task.wait();
                            end;
                            if not v167.Parent or v167.Humanoid.Health <= 0 then
                                return;
                            else
                                l_lookAt_0 = "";
                                v167.Humanoid.Running:Connect(function(v180) --[[ Line: 1059 ]]
                                    -- upvalues: v167 (ref), v161 (ref), l_lookAt_0 (ref), v172 (copy)
                                    if v180 > 0.01 then
                                        if v167.Humanoid.WalkSpeed == v161.Config.ZombieWalkSpeed and l_lookAt_0 ~= "Walk" then
                                            v172.Walk:Play();
                                            v172.Run:Stop();
                                            return;
                                        elseif v167.Humanoid.WalkSpeed == v161.Config.ZombieSprintSpeed and l_lookAt_0 ~= "Run" then
                                            v172.Walk:Stop();
                                            v172.Run:Play();
                                            return;
                                        end;
                                    else
                                        l_lookAt_0 = "";
                                        v172.Walk:Stop();
                                        v172.Run:Stop();
                                    end;
                                end);
                                task.spawn(function() --[[ Line: 1078 ]]
                                    -- upvalues: v161 (ref), v167 (ref), v7 (ref)
                                    local l_ZombieSounds_0 = v161.Config.ZombieSounds;
                                    if l_ZombieSounds_0 then
                                        local v182 = #l_ZombieSounds_0;
                                        while v167.Parent and v167.PrimaryPart do
                                            v7:Play(l_ZombieSounds_0[math.random(1, v182)], {
                                                Parent = v167.PrimaryPart,
                                                Volume = 0.4,
                                                PlaybackSpeed = Random.new():NextNumber(0.8, 2)
                                            });
                                            task.wait(math.random(10, 25));
                                        end;
                                    end;
                                end);
                                v167.PrimaryPart.Anchored = false;
                                v167.Humanoid.EvaluateStateMachine = true;
                                task.spawn(function() --[[ Line: 1094 ]]
                                    -- upvalues: l_ReplicatedStorage_0 (ref), v167 (ref), v161 (ref), v172 (copy), v7 (ref), v11 (ref), v8 (ref), v171 (copy)
                                    local v183 = require(l_ReplicatedStorage_0.Modules.Actors);
                                    local v184 = 0;
                                    local v185 = math.random(6, 12);
                                    local v186 = nil;
                                    local v187 = nil;
                                    local v188 = require(l_ReplicatedStorage_0.Modules.SimplePath).new(v167);
                                    v167:AddTag("Ragdoll");
                                    while v167.Parent and v167.PrimaryPart and v167.Humanoid.Health > 0 do
                                        if v186 and v186.PrimaryPart and v186.Humanoid.Health > 0 and not v186:GetAttribute("Undetectable") then
                                            local l_Magnitude_4 = (v186.PrimaryPart.Position - v167.PrimaryPart.Position).Magnitude;
                                            if l_Magnitude_4 <= v161.Config.ZombieAttackRange then
                                                v172.Attack:Play();
                                                v7:Play(v161.Config.Sounds.Swing, {
                                                    Parent = v167.PrimaryPart,
                                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                                    Volume = 0.25
                                                });
                                                local l_Humanoid_5 = v186:FindFirstChild("Humanoid");
                                                if l_Humanoid_5 then
                                                    v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionHit, {
                                                        Parent = v167.PrimaryPart
                                                    });
                                                    local l_Parent_0 = l_Humanoid_5.Parent;
                                                    local v192 = v11:PlayerHasStatus(l_Parent_0, "Glitched");
                                                    for _, v194 in v161.Config.ZombieAttackEffects do
                                                        v11:ApplyStatus(l_Parent_0, table.unpack(v194));
                                                    end;
                                                    if v192 then
                                                        v8:ApplyDamage(l_Parent_0, v161.Config.ZombieAttackDamage, nil, v161.Rig);
                                                    else
                                                        l_Humanoid_5.Health = math.max(1, l_Humanoid_5.Health - v161.Config.ZombieAttackDamage);
                                                    end;
                                                    v8:RevealPlayerAuraTo(v161.Player, l_Parent_0, v161.Config.ZombieRevealTime);
                                                end;
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = nil;
                                                end;
                                                task.wait(v161.Config.ZombieAttackCooldown);
                                                continue;
                                            elseif v161.Config.ZombieLoseFocusRange <= l_Magnitude_4 then
                                                v186 = nil;
                                                v187 = nil;
                                                v188:Stop();
                                            else
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = os.clock();
                                                end;
                                                v167.Humanoid.WalkSpeed = v161.Config.ZombieSprintSpeed;
                                                v188:Run(v186.PrimaryPart.Position);
                                            end;
                                        else
                                            v186 = nil;
                                            v187 = nil;
                                            v167.Humanoid.WalkSpeed = v161.Config.ZombieWalkSpeed;
                                        end;
                                        local l_v8_ClosestPlayerFromPosition_0 = v8:GetClosestPlayerFromPosition(v167.PrimaryPart.Position, {
                                            PlayerSelection = "Survivors",
                                            MaxDistance = v161.Config.ZombieTargetRange
                                        });
                                        if l_v8_ClosestPlayerFromPosition_0 then
                                            v186 = l_v8_ClosestPlayerFromPosition_0;
                                            local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(l_v8_ClosestPlayerFromPosition_0);
                                            v187 = l_PlayerFromCharacter_0 and v183.CurrentActors[l_PlayerFromCharacter_0];
                                        end;
                                        if v185 <= v184 then
                                            v184 = 0;
                                            v185 = math.random(6, 12);
                                            v167.Humanoid:MoveTo(v167.PrimaryPart.Position + Vector3.new(math.random(-80, 80), 0, math.random(-80, 80)));
                                        end;
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                                        v184 = v184 + game["Run Service"].Heartbeat:Wait();
                                    end;
                                    if v171 and v171.Parent then
                                        game.TweenService:Create(v171, TweenInfo.new(0.8), {
                                            PlaybackSpeed = 0
                                        }):Play();
                                    end;
                                    if v188 then
                                        v188:Destroy();
                                    end;
                                end);
                                return;
                            end;
                        end);
                    end;
                end);
                task.delay(v161.Config.RejuvenateEndlag, function() --[[ Line: 1214 ]]
                    -- upvalues: v161 (copy)
                    v161.AbilitiesDisabled = false;
                end);
                task.delay(0.98, function() --[[ Line: 1219 ]]
                    -- upvalues: v15 (ref), v161 (copy), v7 (ref)
                    for _, v198 in v15 do
                        local l_FirstChild_4 = v161.Rig.Head.EyesFlare:FindFirstChild(v198);
                        if l_FirstChild_4 then
                            l_FirstChild_4.Enabled = true;
                        end;
                    end;
                    for v200 = 1, 6 do
                        v161.Rig.HumanoidRootPart["Chain" .. v200]["Chain" .. v200].Enabled = true;
                        v7:Play(v161.Config.Sounds.Chains, {
                            Parent = v161.Rig.PrimaryPart,
                            PlaybackSpeed = 0.75,
                            Volume = 0.1
                        });
                    end;
                end);
                task.delay(1.35, function() --[[ Line: 1234 ]]
                    -- upvalues: v15 (ref), v161 (copy)
                    for _, v202 in v15 do
                        local l_FirstChild_5 = v161.Rig.Head.EyesFlare:FindFirstChild(v202);
                        if l_FirstChild_5 then
                            l_FirstChild_5.Enabled = false;
                        end;
                    end;
                end);
                task.delay(1.98, function() --[[ Line: 1245 ]]
                    -- upvalues: v161 (copy)
                    v161.Rig.HumanoidRootPart["Chain" .. 1]["Chain" .. 1].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 2]["Chain" .. 2].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 3]["Chain" .. 3].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 4]["Chain" .. 4].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 5]["Chain" .. 5].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 6]["Chain" .. 6].Enabled = false;
                end);
                task.delay(2.1, function() --[[ Line: 1251 ]]

                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v161.Animations.RejuvenateTheRotten:Play(0.175);
                    v8:CreateSpeedMultiplier(v161.Player, 0.01, "RejuvenateTheRotten", v161.Config.RejuvenateEndlag, true);
                end;
                return;
            end;
        end
    }
};
v6.Created = function(_, v205) --[[ Line: 1267 ]] --[[ Name: Created ]]
    -- upvalues: v12 (copy), v53 (copy)
    if game["Run Service"]:IsServer() then
        v205.KilledLocations = {};
        local function v209(v206) --[[ Line: 1282 ]] --[[ Name: setDeathConnection ]]
            -- upvalues: v205 (copy)
            local l_Humanoid_6 = v206:FindFirstChild("Humanoid");
            local l_PrimaryPart_1 = v206.PrimaryPart;
            if l_Humanoid_6 and l_PrimaryPart_1 then
                l_Humanoid_6.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (ref), l_PrimaryPart_1 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_1.Position);
                end);
            end;
        end;
        for _, v211 in pairs(workspace.Players.Survivors:GetChildren()) do
            local l_Humanoid_7 = v211:FindFirstChild("Humanoid");
            local l_PrimaryPart_2 = v211.PrimaryPart;
            if l_Humanoid_7 and l_PrimaryPart_2 then
                l_Humanoid_7.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (copy), l_PrimaryPart_2 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_2.Position);
                end);
            end;
        end;
        local v214 = nil;
        v214 = workspace.Players.Survivors.ChildAdded:Connect(v209);
        v205.Rig.AncestryChanged:Connect(function(_, v216) --[[ Line: 1300 ]]
            -- upvalues: v214 (ref)
            if not v216 then
                v214:Disconnect();
                v214 = nil;
            end;
        end);
        if not v205.Config.HighlightDisabled then
            local l_Highlight_1 = Instance.new("Highlight");
            l_Highlight_1.DepthMode = Enum.HighlightDepthMode.Occluded;
            l_Highlight_1.Parent = v205.Rig;
            for v218, v219 in pairs(v205.Config.HighlightProperties) do
                l_Highlight_1[v218] = v219;
            end;
        end;
        v205:SetCooldownOf("UnstableEye", v205.Config.UnstableEyeCooldown / 2);
        return;
    else
        if game["Run Service"]:IsClient() then
            v12:SetConnection("Entangled", "REMOTE_EVENT", function() --[[ Line: 1319 ]]
                -- upvalues: v53 (ref), v205 (copy)
                v53("cl_Entangled", "feel my entanglement", v205);
            end);
        end;
        return;
    end;
end;
v6.OnIntroduction = function(_, v221, v222, v223) --[[ Line: 1332 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: v14 (copy), l_Debris_0 (copy), v15 (copy), v8 (copy)
    v14:SetCustomLighting(v221.Config.IntroLighting);
    local v224 = v221.Config.IntroHeadTemplate:Clone();
    v224:SetPrimaryPartCFrame(v222:WaitForChild("Right Arm").CFrame * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, 0.9, 0.1));
    v224.ArmWeld.Part0 = v222:WaitForChild("Right Arm");
    v224.Parent = workspace;
    l_Debris_0:AddItem(v224, 5);
    task.delay(0.92, function() --[[ Line: 1342 ]]
        -- upvalues: v224 (copy)
        local l_Root_0 = v224:FindFirstChild("Root");
        local v226 = l_Root_0 and l_Root_0:FindFirstChild("Blood");
        if v226 then
            v226:Emit(30);
        end;
    end);
    task.delay(0.94, function() --[[ Line: 1350 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v228 in v15 do
            local l_FirstChild_6 = v221.Rig.Head.EyesFlare:FindFirstChild(v228);
            if l_FirstChild_6 then
                l_FirstChild_6.Enabled = true;
            end;
        end;
    end);
    task.delay(0.966, function() --[[ Line: 1362 ]]
        -- upvalues: v224 (copy)
        v224.Head:Destroy();
        v224.Hair:Destroy();
    end);
    task.delay(1.2, function() --[[ Line: 1368 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v231 in v15 do
            local l_FirstChild_7 = v221.Rig.Head.EyesFlare:FindFirstChild(v231);
            if l_FirstChild_7 then
                l_FirstChild_7.Enabled = false;
            end;
        end;
    end);
    v8:CreateFOVMultiplier(game.Players.LocalPlayer, 0.6, "1x1x1x1IntroScene", v223);
    task.delay(v223, function() --[[ Line: 1383 ]]
        -- upvalues: v14 (ref)
        v14:SetAsCurrentLighting();
    end);
end;
v6.OnKill = function(v233, v234) --[[ Line: 1388 ]] --[[ Name: OnKill ]]
    -- upvalues: v13 (copy)
    if v234.Name == "Shedletsky" then
        v13:IncrementAchievementProgress(v233.Player, "1x1x1x1Hunt");
    end;
end;
v6.OnExecution = function(_, v236, v237) --[[ Line: 1394 ]] --[[ Name: OnExecution ]]
    local l_Sword_0 = v237:FindFirstChild("Sword");
    local l_Humanoid_8 = v237:FindFirstChild("Humanoid");
    local l_Head_0 = v237:FindFirstChild("Head");
    local v241 = require(game.ReplicatedStorage.Modules.Ragdolls);
    if v237.Name == "Shedletsky" then
        l_Sword_0.Transparency = 0;
        local _ = workspace:GetServerTimeNow() + 3.23;
        task.delay(3.23, function() --[[ Line: 1404 ]]
            -- upvalues: l_Humanoid_8 (copy), v241 (copy), v237 (copy), l_Head_0 (copy)
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = Vector3.new(0, 50, 0, 0),
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
                local l_ipairs_0 = ipairs;
                local v244 = v237 and v237:GetChildren() or {};
                for _, v246 in l_ipairs_0(v244) do
                    if v246:IsA("Accessory") then
                        v246:Destroy();
                    end;
                end;
                if l_Head_0 then
                    l_Head_0:Destroy();
                end;
            end;
        end);
        return;
    else
        local _ = workspace:GetServerTimeNow() + 2;
        task.delay(2, function() --[[ Line: 1423 ]]
            -- upvalues: v236 (copy), l_Humanoid_8 (copy), v241 (copy), v237 (copy)
            local l_FirstChild_8 = v236.Rig["Left Arm"]:FindFirstChild("Blood", true);
            if l_FirstChild_8 then
                l_FirstChild_8.Enabled = true;
                task.delay(0.2, function() --[[ Line: 1427 ]]
                    -- upvalues: l_FirstChild_8 (copy)
                    l_FirstChild_8.Enabled = false;
                end);
            end;
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = v236.Rig.PrimaryPart.CFrame.LookVector.Unit * 35,
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
            end;
        end);
        return;
    end;
end;
v6.OnVictory = function(_, v250, v251, v252, v253) --[[ Line: 1441 ]] --[[ Name: OnVictory ]]
    -- upvalues: v14 (copy), v8 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_LocalPlayer_0 = game.Players.LocalPlayer;
    if v250 == "Start" then
        v14:SetCustomLighting(v251.Config.OutroLighting);
        local v255 = os.clock();
        local l_OutroVFXFolder_0 = v251.Config.OutroVFXFolder;
        local _ = v251.Cache.VictoryKillerTrack;
        local l_VictoryCameraTrack_0 = v251.Cache.VictoryCameraTrack;
        local v259 = {};
        task.spawn(function() --[[ Line: 1454 ]]
            -- upvalues: l_OutroVFXFolder_0 (copy), v252 (copy), v259 (copy), l_VictoryCameraTrack_0 (copy), v8 (ref), v255 (copy), l_TweenService_0 (ref)
            local v260 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
            local l_Dummies_0 = v260:FindFirstChild("Dummies");
            if v260 and l_Dummies_0 then
                for _, v263 in ipairs(l_OutroVFXFolder_0:GetChildren()) do
                    if v263:IsA("Attachment") then
                        local l_v263_Attribute_0 = v263:GetAttribute("adornee");
                        local l_v263_Attribute_1 = v263:GetAttribute("dummyName");
                        local v266 = l_v263_Attribute_1 and v260.Dummies[l_v263_Attribute_1] or v252;
                        local v267 = v263:Clone();
                        v267.Parent = v266[l_v263_Attribute_0];
                        v259[v263.Name] = v267;
                    end;
                end;
                l_VictoryCameraTrack_0:GetMarkerReachedSignal("emit"):Connect(function(v268) --[[ Line: 1473 ]]
                    -- upvalues: v259 (ref), v8 (ref)
                    assert(v259[v268], (("No attachment called %* in VFX folder."):format(v268)));
                    v8:EmitParticles(v259[v268]);
                end);
                local v269 = os.clock() - v255;
                local l_Shockwave_0 = v260.Shockwave;
                task.delay(math.max(0.1, 1.1 - v269), function() --[[ Line: 1482 ]]
                    -- upvalues: l_TweenService_0 (ref), l_Shockwave_0 (copy), v260 (copy)
                    local v271 = l_TweenService_0:Create(l_Shockwave_0.Root, TweenInfo.new(0.4), {
                        CFrame = v260.ShockwaveHitPoint.CFrame
                    });
                    v271:Play();
                    v271.Completed:Wait();
                    local v272 = 0.02;
                    while l_Shockwave_0 and l_Shockwave_0.Parent do
                        l_Shockwave_0:PivotTo(l_Shockwave_0:GetPivot() * CFrame.new(0, 0, v272 * -70));
                        v272 = task.wait();
                    end;
                end);
            end;
        end);
        task.spawn(function() --[[ Line: 1498 ]]
            -- upvalues: l_TweenService_0 (ref)
            local v273 = game.Lighting:WaitForChild("1xCC", 5);
            if v273 then
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Saturation = 0.125
                }):Play();
                task.wait(2.8);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.2,
                    Brightness = 0.04,
                    TintColor = Color3.new(0.666667, 1, 0.717647)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0.04,
                    Saturation = 0.4,
                    TintColor = Color3.new(1, 0.309804, 0.309804)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0,
                    Saturation = 0,
                    TintColor = Color3.new(1, 1, 1)
                }):Play();
                task.wait(1.3);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.1,
                    Brightness = -0.1
                }):Play();
                task.wait(0.3);
                l_TweenService_0:Create(v273, TweenInfo.new(1.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Contrast = 0.3,
                    Brightness = 0.2,
                    Saturation = 0.3,
                    TintColor = Color3.new(0.721569, 1, 0.752941)
                }):Play();
            end;
        end);
        local l_CurrentCamera_0 = workspace.CurrentCamera;
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", true);
        l_RunService_0:BindToRenderStep("1x1x1x1Outro", 1, function() --[[ Line: 1543 ]]
            -- upvalues: l_CurrentCamera_0 (copy)
            l_CurrentCamera_0.FieldOfView = 50;
        end);
        v8:PlayDummyCutsceneAnimations(v251, v253, "Victory");
        return;
    else
        l_RunService_0:UnbindFromRenderStep("1x1x1x1Outro");
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", nil);
        v14:SetAsCurrentLighting();
        return;
    end;
end;
v6.cl_Entangled = function(v275) --[[ Line: 1556 ]] --[[ Name: cl_Entangled ]]
    -- upvalues: v8 (copy), l_Debris_0 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_v8_SettingValue_0 = v8:GetSettingValue("EpilepsyMode", game.Players.LocalPlayer);
    local function v283(v277) --[[ Line: 1559 ]] --[[ Name: generate ]]
        -- upvalues: l_v8_SettingValue_0 (copy)
        local v278 = {};
        for _ = 1, 18 do
            local v280 = Random.new();
            local v281 = v280:NextInteger(0, 1);
            local v282 = Instance.new("Frame", v277);
            v282.Size = UDim2.fromScale(v280:NextNumber() / 2 + 0.2 + (l_v8_SettingValue_0 and 0.1 or 0), v280:NextNumber() / 3 + 0.15 + (l_v8_SettingValue_0 and 0.05 or 0));
            v282.BackgroundColor3 = l_v8_SettingValue_0 and Color3.new(0, 0, 0) or Color3.new(v281 / 8, math.clamp(v281 - v280:NextNumber(0, 0.1), 0, 1), v281 / 8);
            v282.Position = UDim2.fromScale(v280:NextNumber(), v280:NextNumber());
            v282.AnchorPoint = Vector2.new(0.5, 0.5);
            v282.BorderSizePixel = 0;
            v282.ZIndex = 3;
            table.insert(v278, v282);
        end;
        return v278;
    end;
    local l_PopupsFolder_0 = v275.Config.PopupsFolder;
    local v285 = {};
    for _ = 1, v275.Config.EntanglementPopupCount do
        local l_l_PopupsFolder_0_Children_0 = l_PopupsFolder_0:GetChildren();
        local v288 = l_l_PopupsFolder_0_Children_0[math.random(1, #l_l_PopupsFolder_0_Children_0)];
        local l_ImageLabel_1 = Instance.new("ImageLabel");
        for _, v291 in ipairs({
            "Image",
            "Size",
            "BackgroundTransparency",
            "AnchorPoint",
            "ImageColor3"
        }) do
            l_ImageLabel_1[v291] = v288[v291];
        end;
        table.insert(v285, l_ImageLabel_1);
    end;
    local l_TemporaryUI_0 = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI");
    for _, v294 in pairs(v285) do
        local v295 = {};
        local v296 = math.random(120, 260) / 100;
        local v297 = TweenInfo.new(v296 - 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In);
        local v298 = math.random(90, 130) / 100;
        local v299 = UDim2.fromOffset(v294.Size.X.Offset * v298, v294.Size.Y.Offset * v298);
        v294.Name = "1x1x1x1Popup";
        v294.ImageTransparency = 1;
        v294.Selectable = false;
        v294.Size = v299;
        v294.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(math.random(-100, 100) / 300, math.random(-100, 100) / 300);
        v294:SetAttribute("OGPos", v294.Position);
        v294.Parent = l_TemporaryUI_0;
        l_Debris_0:AddItem(v294, v296);
        do
            local l_v295_0 = v295;
            task.spawn(function() --[[ Line: 1612 ]]
                -- upvalues: v294 (copy), l_TemporaryUI_0 (copy), l_v295_0 (ref), v283 (copy), l_TweenService_0 (ref), v297 (copy)
                local v301 = os.clock();
                while v294 and v294.Parent == l_TemporaryUI_0 and os.clock() - v301 < 0.15 do
                    for _, v303 in ipairs(l_v295_0) do
                        v303:Destroy();
                    end;
                    table.clear(l_v295_0);
                    l_v295_0 = v283(v294);
                    task.wait();
                end;
                v294.ImageTransparency = 0;
                l_TweenService_0:Create(v294, v297, {
                    ImageTransparency = 1
                }):Play();
                for _, v305 in ipairs(l_v295_0) do
                    v305:Destroy();
                end;
            end);
        end;
    end;
    local v306 = os.clock();
    local v312 = l_RunService_0.RenderStepped:Connect(function(_) --[[ Line: 1632 ]]
        -- upvalues: v285 (copy), v306 (copy)
        for _, v309 in pairs(v285) do
            if v309 and v309.Parent then
                local l_v309_Attribute_0 = v309:GetAttribute("OGPos");
                local v311 = os.clock() - v306;
                v309.Position = l_v309_Attribute_0 + UDim2.fromScale(math.random(-100, 100) / (10000 + v311 * 12000), math.random(-100, 100) / (10000 + v311 * 12000));
            end;
        end;
    end);
    task.delay(3, function() --[[ Line: 1642 ]]
        -- upvalues: v312 (copy)
        v312:Disconnect();
    end);
end;
return v6;
]========])
assert(game.ServerStorage.Assets.Killers["1x1x1x1"].Config.Source==[========[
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
return v7;]========])
assert(game.ServerStorage.Assets.Killers["1x1x1x1"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_Debris_0 = game:GetService("Debris");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local _ = game:GetService("UserInputService");
local v6 = {};
local OneXBalance = require(game.ReplicatedStorage.Modules.OneXBalance);
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Util);
local v9 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v10 = require(l_ReplicatedStorage_0.Modules.Projectiles);
local v11 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v12 = require(l_ReplicatedStorage_0.Modules.Network);
local v13 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v14 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v15 = {
    "Big",
    "Flames",
    "Shockwave",
    "Small :D",
    "SmokeBLACK",
    "SmokeRed"
};
local function _(v16) --[[ Line: 29 ]] --[[ Name: hasGlitched ]]
    -- upvalues: v11 (copy)
    return v11:PlayerHasStatus(v16, "Glitched");
end;
local function _(v18, v19, v20, v21, v22) --[[ Line: 34 ]] --[[ Name: pull ]]
    -- upvalues: v11 (copy), l_Debris_0 (copy)
    local l_Humanoid_0 = v18:FindFirstChild("Humanoid");
    if not l_Humanoid_0 or l_Humanoid_0.Health <= 0 or not v18.PrimaryPart then
        return;
    else
        local l_v18_Pivot_0 = v18:GetPivot();
        local l_v19_Pivot_0 = v19:GetPivot();
        local l_Magnitude_0 = (l_v18_Pivot_0.Position - l_v19_Pivot_0.Position).Magnitude;
        v21 = v21 or 2.5;
        v22 = v22 or 10;
        local v27 = nil;
        if l_Magnitude_0 <= v22 then
            v27 = l_v19_Pivot_0.Position + l_v19_Pivot_0.LookVector * v21;
        else
            local l_Unit_0 = (l_v19_Pivot_0.Position - l_v18_Pivot_0.Position).Unit;
            v27 = l_v18_Pivot_0.Position + l_Unit_0 * v22;
        end;
        local l_Unit_1 = (v27 - l_v18_Pivot_0.Position).Unit;
        local l_Magnitude_1 = (v27 - l_v18_Pivot_0.Position).Magnitude;
        local v31 = (v20 or 50) * math.clamp(l_Magnitude_1 / 10, 0.5, 2);
        if v11:PlayerHasStatus(v18, "Glitched") then
            v31 = v31 * 1.3;
        end;
        local l_Attachment_0 = Instance.new("Attachment");
        l_Attachment_0.Parent = v18.PrimaryPart;
        local l_LinearVelocity_0 = Instance.new("LinearVelocity");
        l_LinearVelocity_0.Parent = v18.PrimaryPart;
        l_LinearVelocity_0.Attachment0 = l_Attachment_0;
        l_LinearVelocity_0.MaxForce = 40000;
        l_LinearVelocity_0.VectorVelocity = l_Unit_1 * v31;
        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World;
        l_Debris_0:AddItem(l_LinearVelocity_0, 0.35);
        l_Debris_0:AddItem(l_Attachment_0, 0.35);
        task.delay(0.35, function() --[[ Line: 77 ]]
            -- upvalues: v18 (copy)
            if v18.PrimaryPart then
                v18.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
            end;
        end);
        return;
    end;
end;
local function v42(v35, v36) --[[ Line: 84 ]] --[[ Name: toggleSwords ]]
    if v35 and v35.Parent and v35:FindFirstChild("ExtraModels") then
        for v37, v38 in pairs({
            v35.ExtraModels.HaxxedSwordLeft,
            v35.ExtraModels.HaxxedSwordRight
        }) do
            local v39 = v37 == 1 and "L" or "R";
            v38.Parts[("HaxxedBlade%*2"):format(v39)].Transparency = v36 and 0 or 1;
            for _, v41 in pairs(v38.Parts[("HaxxedBlade%*"):format(v39)]:GetChildren()) do
                if v41:IsA("Beam") or v41:IsA("ParticleEmitter") then
                    v41.Enabled = v36;
                end;
            end;
        end;
    end;
end;
local function v47(v43, v44) --[[ Line: 98 ]] --[[ Name: __getShockwaveDamage ]]
    -- upvalues: v11 (copy)
    if not v43.Rig then
        return;
    else
        local l_MassInfectionShockwaveDamage_0 = v43.Config.MassInfectionShockwaveDamage;
        local v46 = v44:FindFirstChild("Humanoid") ~= nil;
        if v11:PlayerHasStatus(v44, "Glitched") and v46 then
            l_MassInfectionShockwaveDamage_0 = l_MassInfectionShockwaveDamage_0 + v43.Config.MassInfectionShockwaveBonusDamage;
        end;
        return l_MassInfectionShockwaveDamage_0;
    end;
end;
local function v53(v48, v49, v50, ...) --[[ Line: 124 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 125 ]]
        -- upvalues: v50 (copy), v48 (copy)
        if v50.Behavior[v48] then
            return v50.Behavior[v48](v50, ...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v49, v48, l_result_0)));
    end;
    return l_result_0;
end;
local function v57(v54, v55) --[[ Line: 138 ]] --[[ Name: zombieCheck ]]
    -- upvalues: v11 (copy)
    if v55.Name == "1x1x1x1Zombie" then
        local minionHumanoid = v55:FindFirstChildOfClass("Humanoid");
        if not minionHumanoid or minionHumanoid.Health > 0 then return; end;
        local _ = v11:PlayerHasStatus(v54.Player, "Speed");
        v11:ApplyStatus(v54.Rig, "Speed", {
            Stackable = true,
            MaxLevel = 1,
            Level = v54.Config.ZombieKillSpeedLevel,
            Duration = v54.Config.ZombieKillSpeedDuration
        });
        v54:PlayVoiceline("MinionSpeed", {
            Priority = 3
        });
        return true;
    else
        return;
    end;
end;
v6.Abilities = {
    Slash = {
        LayoutOrder = 1,
        Icon = "rbxassetid://120590195585579",
        KeybindType = "MainAbility",
        Callback = function(v58) --[[ Line: 154 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v9 (copy), v57 (copy), v8 (copy), v11 (copy)
            if game["Run Service"]:IsServer() then
                v58.AbilitiesDisabled = true;
                v7:Play(v58.Config.Sounds.Swing, {
                    Parent = v58.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.25
                });
                task.delay(v58.Config.SlashWindup, function() --[[ Line: 161 ]]
                    -- upvalues: v9 (ref), v58 (copy), v57 (ref), v8 (ref), v11 (ref), v7 (ref)
                    local _ = v9:CreateHitbox(v58.Player, {
                        Size = Vector3.new(4.5, 6, 7.5, 0),
                        CFrameOffset = CFrame.new(0, 0, -1.75),
                        Damage = function(v59) --[[ Line: 165 ]] --[[ Name: Damage ]]
                            -- upvalues: v58 (ref)
                            if v59.Name == "1x1x1x1Zombie" then
                                local l_Humanoid_1 = v59:FindFirstChild("Humanoid");
                                if l_Humanoid_1 then
                                    return l_Humanoid_1.MaxHealth;
                                end;
                            end;
                            return v58.Config.SlashDamage;
                        end,
                        Time = v58.Config.SlashLinger,
                        Knockback = 2,
                        HitMultiple = false,
                        ExecuteOnKill = true,
                        Connections = {
                            Hit = function(v61, v62) --[[ Line: 182 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v58 (ref), v8 (ref), v11 (ref), v7 (ref)
                                if v61.Name == "1x1x1x1Zombie" then
                                    v57(v58, v61);
                                    return;
                                else
                                    v57(v58, v61);
                                    v8:CreateSpeedMultiplier(v61, 1.5, "HitSpeedBonus", 1.25);
                                    v11:ApplyStatus(v61, "Poisoned", {
                                        Stackable = true,
                                        Level = v58.Config.SlashPoisonLevel,
                                        Duration = v58.Config.SlashPoisonDuration
                                    });
                                    v11:ApplyStatus(v61, "Glitched", {
                                        Stackable = true,
                                        Level = v58.Config.SlashGlitchLevel,
                                        Duration = v58.Config.SlashGlitchDuration
                                    });
                                    if v62 then
                                        v7:Play(v58.Config.Sounds.Hit, {
                                            Parent = v58.Rig.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                end);
                task.delay(1, function() --[[ Line: 202 ]]
                    -- upvalues: v58 (copy)
                    v58.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v58.Animations.Slash:Play(0.175);
                end;
                return;
            end;
        end
    },
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            return v64.Config.MassInfectionSlashDamage;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    v57(v64, v68);
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                return v47(v64, v74);
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                    v57(v64, v75);
                                    return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        OneXBalance.ProjectileHit(v64);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = v64.Config.MassInfectionWindupSoundRange
                        });
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup - 0.05, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(v64.Config.MassInfectionWindup + 0.1, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, 1.1333333333333333);
                    v8:ToggleSprinting("MassInfection", false, v64.Config.MassInfectionWindup);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89 and v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.08
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(v64.Config.MassInfectionWindup, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(v64.Config.MassInfectionWindup, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        -- Speed is awarded only on a successful projectile hit.
                    end);
                end;
                return;
            end;
        end
    },
    Entanglement = {
        LayoutOrder = 3,
        Icon = "rbxassetid://119069138923680",
        KeybindType = "AltAbility2",
        Callback = function(v105) --[[ Line: 509 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v42 (copy), v57 (copy), v11 (copy), l_Debris_0 (copy), v8 (copy), v12 (copy), l_ReplicatedStorage_0 (copy), v10 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v105.AbilitiesDisabled = true;
                v7:Play(v105.Config.Sounds.EntanglementActivate, {
                    Parent = v105.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.5
                });
                v53("EntangleStart", ("%*/EntangleStart"):format(script.Parent), v105);
                task.delay(0.75, function() --[[ Line: 516 ]]
                    -- upvalues: v42 (ref), v105 (copy), v57 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    v42(v105.Rig, false);
                    local entangleLaunchCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6);
                    local entangleOrigin = entangleLaunchCFrame.Position;
                    local entangleProjectile;
                    local function v124(v106) --[[ Line: 520 ]] --[[ Name: onEntangledHit ]]
                        -- upvalues: v57 (ref), v105 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref)
                        if v106.Name == "1x1x1x1Zombie" then
                            local l_Humanoid_2 = v106:FindFirstChild("Humanoid");
                            if l_Humanoid_2 then
                                l_Humanoid_2.Health = 0;
                            end;
                            v57(v105, v106);
                            return;
                        else
                            v57(v105, v106);
                            v7:Play(v105.Config.Sounds.Hit, {
                                Parent = v106.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.25
                            });
                            if not OneXBalance.IsCombatTarget(v106, v105.Rig) then
                                return;
                            else
                                local l_Humanoid_3 = v106:FindFirstChild("Humanoid");
                                if l_Humanoid_3 and l_Humanoid_3.Health > 0 and v106.PrimaryPart then
                                    local l_v106_Pivot_0 = v106:GetPivot();
                                    local l_Pivot_0 = v105.Player.Character:GetPivot();
                                    local l_Magnitude_3 = (l_v106_Pivot_0.Position - l_Pivot_0.Position).Magnitude;
                                    local v112 = v105.Config.EntangelmentInFrontOffset or 2.5;
                                    local v113 = v105.Config.EntanglementMaxPullDistance or 10;
                                    local v114 = v105.Config.EntanglementPullFactor or 50;
                                    local v115 = l_Pivot_0.Position + l_Pivot_0.LookVector * v112;
                                    local v116 = nil;
                                    if l_Magnitude_3 <= v113 then
                                        v116 = v115;
                                    else
                                        local l_Unit_2 = (l_Pivot_0.Position - l_v106_Pivot_0.Position).Unit;
                                        v116 = l_v106_Pivot_0.Position + l_Unit_2 * v113;
                                    end;
                                    if (l_Pivot_0.Position - l_v106_Pivot_0.Position).Magnitude < (v116 - l_v106_Pivot_0.Position).Magnitude then
                                        v116 = v115;
                                    end;
                                    local l_Unit_3 = OneXBalance.PullDirection(v116 - l_v106_Pivot_0.Position);
                                    local v119 = v114 * math.clamp((v116 - l_v106_Pivot_0.Position).Magnitude / 10, 0.5, 2);
                                    if v11:PlayerHasStatus(v106, "Glitched") then
                                        v119 = v119 * (v105.Config.EntanglementGlitchedPullMultiplier or 1.75);
                                    end;
                                    local l_Attachment_1 = Instance.new("Attachment");
                                    l_Attachment_1.Parent = v106.PrimaryPart;
                                    local l_LinearVelocity_1 = Instance.new("LinearVelocity");
                                    l_LinearVelocity_1.Parent = v106.PrimaryPart;
                                    l_LinearVelocity_1.Attachment0 = l_Attachment_1;
                                    l_LinearVelocity_1.MaxForce = 40000;
                                    l_LinearVelocity_1.VectorVelocity = l_Unit_3 * v119;
                                    l_LinearVelocity_1.RelativeTo = Enum.ActuatorRelativeTo.World;
                                    l_Debris_0:AddItem(l_LinearVelocity_1, 0.35);
                                    l_Debris_0:AddItem(l_Attachment_1, 0.35);
                                    task.delay(0.35, function() --[[ Line: 592 ]]
                                        -- upvalues: v106 (copy)
                                        if v106.PrimaryPart then
                                            v106.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                        end;
                                    end);
                                end;
                                v8:RevealPlayerAuraTo(v105.Player, v106, v105.Config.EntanglementAuraDuration);
                                for _, v123 in v105.Config.EntanglementEffects do
                                    v11:ApplyStatus(v106, table.unpack(v123));
                                end;
                                local immobilizeTime = OneXBalance.EntangleDuration(v105.Config, OneXBalance.TravelDistance(entangleOrigin, entangleProjectile, v106));
                                OneXBalance.MarkEntangled(v106, immobilizeTime);
                                v11:ApplyStatus(v106, "Helpless", {
                                    Level = 1,
                                    Duration = v105.Config.EntanglementHelplessDuration
                                });
                                v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = immobilizeTime
                                });
                                local entangledPlayer = game.Players:GetPlayerFromCharacter(v106);
                                if entangledPlayer then v12:FireClientConnection(entangledPlayer, "Entangled", "REMOTE_EVENT"); end;
                                if tostring(v106.Parent) == "Survivors" then
                                    require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v105.Player, {
                                        Action = "Landed Entanglement hit",
                                        RewardType = "RegularKillerAction"
                                    });
                                end;
                                return;
                            end;
                        end;
                    end;
                    local v125 = {
                        Size = Vector3.new(4.5, 1.75, 5, 0),
                        Damage = v105.Config.EntanglementDamage,
                        Time = v105.Config.EntanglementLifetime,
                        Knockback = 0.5,
                        HitMultiple = true,
                        PredictVelocity = false,
                        Connections = {
                            Hit = v124
                        }
                    };
                    local v126 = v105.Config.SwordsTemplate:Clone();
                    v7:Play(v105.Config.Sounds.EntanglementProjectile, {
                        Parent = v126.PrimaryPart,
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                        Volume = 0.25,
                        Looped = true,
                        RollOffMaxDistance = 40
                    });
                    local v127 = {
                        Owner = v105.Player,
                        HitboxConfig = v125,
                        Lifetime = v105.Config.EntanglementLifetime,
                        InitialCFrame = entangleLaunchCFrame,
                        InitialVelocity = v105:GetPivot().LookVector * v105.Config.EntanglementSpeed,
                        Model = v126
                    };
                    entangleProjectile = v10.new(v127);
                    entangleProjectile:Launch();
                end);
                task.delay(1.5, function() --[[ Line: 653 ]]
                    -- upvalues: v105 (copy), v42 (ref)
                    v105.AbilitiesDisabled = false;
                    v42(v105.Rig, true);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v105.Animations.Entanglement:Play(0.175, 0.9, nil);
                    v105.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v128 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_2 = v8:CreateSpeedMultiplier(v105.Player, 1, "Entanglement", 1.3, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_2, TweenInfo.new(0.45), {
                        Value = 0.1
                    }):Play();
                    task.spawn(function() --[[ Line: 674 ]]
                        -- upvalues: v105 (copy), l_v8_SpeedMultiplier_2 (copy), l_RunService_0 (ref), v128 (copy)
                        local v130 = os.clock();
                        local l_StaminaGain_0 = v105.Config.StaminaGain;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_2 and l_v8_SpeedMultiplier_2.Parent and os.clock() - v130 < 1.1 do
                            if v105.Player.Character and v105.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v128.Stamina = math.clamp(v128.Stamina + l_StaminaGain_0 * l_RunService_0.Heartbeat:Wait(), v128.MinStamina, v128.StaminaCap or v128.MaxStamina);
                                v128.__staminaChangedEvent:Fire(v128.Stamina);
                            end;
                        end;
                        if v105.Player.Character then
                            v105.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                end;
                return;
            end;
        end
    },
    UnstableEye = {
        LayoutOrder = 4,
        Icon = "rbxassetid://135373963092918",
        KeybindType = "AltAbility3",
        Callback = function(v132) --[[ Line: 721 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v11 (copy), v15 (copy), l_ReplicatedStorage_0 (copy), l_RunService_0 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
            if game["Run Service"]:IsServer() then
                v132.AbilitiesDisabled = true;
                v7:Play(v132.Config.Sounds.UnstableEyeActivate, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.6,
                    RollOffMaxDistance = 400
                });
                v7:Play(v132.Config.Sounds.UnstableEyeMode, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = 1.25,
                    Volume = 0.25
                });
                task.delay(0.9, function() --[[ Line: 729 ]]
                    -- upvalues: v132 (copy), v8 (ref), v11 (ref)
                    local l_Unstable_0 = v132.Rig.HumanoidRootPart:FindFirstChild("Unstable");
                    if l_Unstable_0 then
                        v8:EmitParticlesFromAttachment(l_Unstable_0);
                    end;
                    for _, v135 in v132.Config.UnstableEyeEffects do
                        v11:ApplyStatus(v132.Player, table.unpack(v135));
                    end;
                end);
                task.delay(1.5, function() --[[ Line: 741 ]]
                    -- upvalues: v132 (copy)
                    v132.AbilitiesDisabled = false;
                end);
                task.delay(0.9, function() --[[ Line: 746 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v137 in v15 do
                        local l_FirstChild_2 = v132.Rig.Head.EyesFlare:FindFirstChild(v137);
                        if l_FirstChild_2 then
                            l_FirstChild_2.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.1, function() --[[ Line: 756 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v140 in v15 do
                        local l_FirstChild_3 = v132.Rig.Head.EyesFlare:FindFirstChild(v140);
                        if l_FirstChild_3 then
                            l_FirstChild_3.Enabled = false;
                        end;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v132.Animations.UnstableEye:Play(0.175);
                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v142 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    if v132.__currentMultiplier then
                        v132.__currentMultiplier:Destroy();
                        v132.__currentMultiplier = nil;
                    end;
                    local l_v8_SpeedMultiplier_3 = v8:CreateSpeedMultiplier(v132.Player, 1, "UnstableEye", 1, true);
                    v132.__currentMultiplier = l_v8_SpeedMultiplier_3;
                    local v144 = nil;
                    do
                        local l_v144_0 = v144;
                        l_v144_0 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 790 ]]
                            -- upvalues: l_v8_SpeedMultiplier_3 (copy), l_v144_0 (ref), v132 (copy), v142 (copy), l_TweenService_0 (ref)
                            if not l_v8_SpeedMultiplier_3 or not l_v8_SpeedMultiplier_3.Parent then
                                if l_v144_0 then
                                    l_v144_0:Disconnect();
                                    l_v144_0 = nil;
                                end;
                                if v132.Player.Character then
                                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                                end;
                                return;
                            elseif v142.IsSprinting then
                                local v146 = v132.Config.Speed / v132.Config.SprintSpeed;
                                l_TweenService_0:Create(l_v8_SpeedMultiplier_3, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Value = v146
                                }):Play();
                                return;
                            else
                                l_v8_SpeedMultiplier_3.Value = 1;
                                return;
                            end;
                        end);
                        task.delay(1, function() --[[ Line: 814 ]]
                            -- upvalues: l_v144_0 (ref), v132 (copy)
                            if l_v144_0 then
                                l_v144_0:Disconnect();
                                l_v144_0 = nil;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        task.spawn(function() --[[ Line: 827 ]]
                            -- upvalues: v132 (copy), l_v8_SpeedMultiplier_3 (copy), l_RunService_0 (ref), v142 (copy)
                            local v147 = v132.Config.StaminaGain * 1.05;
                            task.wait(0.2);
                            while l_v8_SpeedMultiplier_3 and l_v8_SpeedMultiplier_3.Parent do
                                if v132.Player.Character and v132.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                    l_RunService_0.Heartbeat:Wait();
                                else
                                    v142.Stamina = math.clamp(v142.Stamina + v147 * l_RunService_0.Heartbeat:Wait(), v142.MinStamina, v142.StaminaCap or v142.MaxStamina);
                                    v142.__staminaChangedEvent:Fire(v142.Stamina);
                                end;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        local l_UnstableEyeVignette_0 = v132.Config.UnstableEyeVignette;
                        local v149 = l_UnstableEyeVignette_0 and l_UnstableEyeVignette_0:Clone();
                        local v150 = v149 and v149:FindFirstChildOfClass("ImageLabel");
                        if l_UnstableEyeVignette_0 and v149 and v150 then
                            v150.ImageTransparency = 1;
                            l_Debris_0:AddItem(v149, 3);
                            v149.Parent = v132.Player.PlayerGui;
                        end;
                        local l_v8_FOVMultiplier_1 = v8:CreateFOVMultiplier(v132.Player, 1, "UnstableEye");
                        l_Debris_0:AddItem(l_v8_FOVMultiplier_1, 1.5);
                        l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = 0.9
                        }):Play();
                        task.delay(0.85, function() --[[ Line: 883 ]]
                            -- upvalues: l_v8_FOVMultiplier_1 (copy), v150 (copy), l_TweenService_0 (ref)
                            l_v8_FOVMultiplier_1.Value = 0.86;
                            if v150 then
                                v150.ImageTransparency = 0.3;
                                l_TweenService_0:Create(v150, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    ImageTransparency = 1
                                }):Play();
                            end;
                            l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                Value = 1
                            }):Play();
                        end);
                        task.delay(0.9, function() --[[ Line: 914 ]]
                            -- upvalues: v8 (ref), v132 (copy)
                            for _, v153 in pairs(workspace.Players.Survivors:GetChildren()) do
                                local l_Humanoid_4 = v153:FindFirstChild("Humanoid");
                                if l_Humanoid_4 then
                                    for _, v156 in pairs(v153:GetDescendants()) do
                                        if v156:IsA("Highlight") and v156.Name == "PlayerAura" then
                                            v156:Destroy();
                                        end;
                                    end;
                                    local v157 = l_Humanoid_4.Health / l_Humanoid_4.MaxHealth;
                                    local v158 = Color3.fromHSV(v157 / 3, 0.6, 1);
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration, v158);
                                else
                                    for _, v160 in pairs(v153:GetDescendants()) do
                                        if v160:IsA("Highlight") and v160.Name == "PlayerAura" then
                                            v160:Destroy();
                                        end;
                                    end;
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration);
                                end;
                            end;
                        end);
                    end;
                end;
                return;
            end;
        end
    },
    RejuvenateTheRotten = {
        LayoutOrder = 5,
        Icon = "rbxassetid://102037518703784",
        KeybindType = "AltAbility4",
        Charges = 0,
        Callback = function(v161) --[[ Line: 951 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v8 (copy), l_ReplicatedStorage_0 (copy), v11 (copy), v15 (copy)
            if game["Run Service"]:IsServer() then
                v161.AbilitiesDisabled = true;
                v7:Play(v161.Config.Sounds.RejuvenateTheRottenActivate, {
                    Parent = v161.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75
                });
                task.delay(1, function() --[[ Line: 960 ]]
                    -- upvalues: v161 (copy), v53 (ref), v7 (ref), v8 (ref), l_ReplicatedStorage_0 (ref), v11 (ref)
                    local l_PrimaryPart_0 = v161.Rig.PrimaryPart;
                    local l_pairs_0 = pairs;
                    local v164 = v161.KilledLocations or {};
                    for v165, v166 in l_pairs_0(v164) do
                        v161.KilledLocations[v165] = nil;
                        task.spawn(function() --[[ Line: 965 ]]
                            -- upvalues: v161 (ref), v53 (ref), v7 (ref), v8 (ref), v166 (copy), l_PrimaryPart_0 (copy), l_ReplicatedStorage_0 (ref), v11 (ref)
                            local v167 = nil;
                            if v161.Behavior.GetZombie then
                                v167 = v53("GetZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161);
                            end;
                            if not v167 or not v161.Behavior.GetZombie then
                                v167 = v161.Config.ZombieTemplate:IsA("Model") and v161.Config.ZombieTemplate:Clone() or v161.Config.ZombieTemplate:GetChildren()[math.random(1, #v161.Config.ZombieTemplate:GetChildren())]:Clone();
                            end;
                            v167:SetAttribute("ExecutionsDisabled", true);
                            v167:SetAttribute("OverrideRagdollValidation", true);
                            v167.Name = "1x1x1x1Zombie";
                            v167:SetAttribute("HitboxPriority", 0);
                            v167.PrimaryPart.Anchored = true;
                            OneXBalance.PrepareMinion(v167, v161.Config.ZombieHealth);
                            v167.Humanoid.EvaluateStateMachine = false;
                            v167.Parent = workspace.Map.Ingame;
                            v53("SummonZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161, v167);
                            local l_Highlight_0 = Instance.new("Highlight");
                            l_Highlight_0.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                            l_Highlight_0.FillColor = Color3.fromRGB(0, 100, 0);
                            l_Highlight_0.OutlineColor = Color3.fromRGB(0, 150, 0);
                            l_Highlight_0.FillTransparency = 0.5;
                            l_Highlight_0.OutlineTransparency = 0;
                            l_Highlight_0.Adornee = v167;
                            local l_PlayerGui_0 = v161.Player:FindFirstChild("PlayerGui");
                            if l_PlayerGui_0 then
                                local l_ZombieHighlights_0 = l_PlayerGui_0:FindFirstChild("ZombieHighlights");
                                if not l_ZombieHighlights_0 then
                                    l_ZombieHighlights_0 = Instance.new("Folder");
                                    l_ZombieHighlights_0.Name = "ZombieHighlights";
                                    l_ZombieHighlights_0.Parent = l_PlayerGui_0;
                                end;
                                l_Highlight_0.Parent = l_ZombieHighlights_0;
                            else
                                l_Highlight_0.Parent = v167;
                            end;
                            v167.AncestryChanged:Connect(function() --[[ Line: 1012 ]]
                                -- upvalues: v167 (ref), l_Highlight_0 (copy)
                                if not v167.Parent then
                                    l_Highlight_0:Destroy();
                                end;
                            end);
                            local v171 = v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionIdle, {
                                Parent = v167.PrimaryPart,
                                Looped = true,
                                Volume = 0
                            });
                            game.TweenService:Create(v171, TweenInfo.new(2.5), {
                                Volume = 0.5
                            }):Play();
                            v8:FixCharacter(v167, "Killers");
                            v8:AddHitboxes(v167, "Killers");
                            local v172 = {};
                            for v173, v174 in pairs(v161.Config.ZombieAnimations) do
                                v172[v173] = v8:LoadAnimationFromID(v167, v174);
                            end;
                            v172.Summon:Play(0);
                            v172.Idle:Play(0);
                            local l_lookAt_0 = CFrame.lookAt;
                            local l_v166_0 = v166;
                            local v177 = Vector3.new(l_PrimaryPart_0.Position.X, v166.Y, l_PrimaryPart_0.Position.Z);
                            v167:SetPrimaryPartCFrame(l_lookAt_0(l_v166_0, v177));
                            v7:Play(v161.Config.Sounds.RejuvenateTheRottenRevive, {
                                Parent = v167.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.5
                            });
                            local v178 = false;
                            v172.Summon.Stopped:Connect(function() --[[ Line: 1041 ]]
                                -- upvalues: v178 (ref)
                                v178 = true;
                            end);
                            local v179 = 0;
                            while not v178 and v167.Parent and v167.Humanoid.Health > 0 do
                                v179 = v179 + task.wait();
                            end;
                            if not v167.Parent or v167.Humanoid.Health <= 0 then
                                return;
                            else
                                l_lookAt_0 = "";
                                v167.Humanoid.Running:Connect(function(v180) --[[ Line: 1059 ]]
                                    -- upvalues: v167 (ref), v161 (ref), l_lookAt_0 (ref), v172 (copy)
                                    if v180 > 0.01 then
                                        if v167.Humanoid.WalkSpeed == v161.Config.ZombieWalkSpeed and l_lookAt_0 ~= "Walk" then
                                            v172.Walk:Play();
                                            v172.Run:Stop();
                                            return;
                                        elseif v167.Humanoid.WalkSpeed == v161.Config.ZombieSprintSpeed and l_lookAt_0 ~= "Run" then
                                            v172.Walk:Stop();
                                            v172.Run:Play();
                                            return;
                                        end;
                                    else
                                        l_lookAt_0 = "";
                                        v172.Walk:Stop();
                                        v172.Run:Stop();
                                    end;
                                end);
                                task.spawn(function() --[[ Line: 1078 ]]
                                    -- upvalues: v161 (ref), v167 (ref), v7 (ref)
                                    local l_ZombieSounds_0 = v161.Config.ZombieSounds;
                                    if l_ZombieSounds_0 then
                                        local v182 = #l_ZombieSounds_0;
                                        while v167.Parent and v167.PrimaryPart do
                                            v7:Play(l_ZombieSounds_0[math.random(1, v182)], {
                                                Parent = v167.PrimaryPart,
                                                Volume = 0.4,
                                                PlaybackSpeed = Random.new():NextNumber(0.8, 2)
                                            });
                                            task.wait(math.random(10, 25));
                                        end;
                                    end;
                                end);
                                v167.PrimaryPart.Anchored = false;
                                v167.Humanoid.EvaluateStateMachine = true;
                                task.spawn(function() --[[ Line: 1094 ]]
                                    -- upvalues: l_ReplicatedStorage_0 (ref), v167 (ref), v161 (ref), v172 (copy), v7 (ref), v11 (ref), v8 (ref), v171 (copy)
                                    local v183 = require(l_ReplicatedStorage_0.Modules.Actors);
                                    local v184 = 0;
                                    local v185 = math.random(6, 12);
                                    local v186 = nil;
                                    local v187 = nil;
                                    local v188 = require(l_ReplicatedStorage_0.Modules.SimplePath).new(v167);
                                    v167:AddTag("Ragdoll");
                                    while v167.Parent and v167.PrimaryPart and v167.Humanoid.Health > 0 do
                                        if v186 and v186.PrimaryPart and v186.Humanoid.Health > 0 and not v186:GetAttribute("Undetectable") then
                                            local l_Magnitude_4 = (v186.PrimaryPart.Position - v167.PrimaryPart.Position).Magnitude;
                                            if l_Magnitude_4 <= v161.Config.ZombieAttackRange then
                                                v172.Attack:Play();
                                                v7:Play(v161.Config.Sounds.Swing, {
                                                    Parent = v167.PrimaryPart,
                                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                                    Volume = 0.25
                                                });
                                                local l_Humanoid_5 = v186:FindFirstChild("Humanoid");
                                                if l_Humanoid_5 then
                                                    v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionHit, {
                                                        Parent = v167.PrimaryPart
                                                    });
                                                    local l_Parent_0 = l_Humanoid_5.Parent;
                                                    local v192 = v11:PlayerHasStatus(l_Parent_0, "Glitched");
                                                    for _, v194 in v161.Config.ZombieAttackEffects do
                                                        v11:ApplyStatus(l_Parent_0, table.unpack(v194));
                                                    end;
                                                    if v192 then
                                                        v8:ApplyDamage(l_Parent_0, v161.Config.ZombieAttackDamage, nil, v161.Rig);
                                                    else
                                                        l_Humanoid_5.Health = math.max(1, l_Humanoid_5.Health - v161.Config.ZombieAttackDamage);
                                                    end;
                                                    v8:RevealPlayerAuraTo(v161.Player, l_Parent_0, v161.Config.ZombieRevealTime);
                                                end;
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = nil;
                                                end;
                                                task.wait(v161.Config.ZombieAttackCooldown);
                                                continue;
                                            elseif v161.Config.ZombieLoseFocusRange <= l_Magnitude_4 then
                                                v186 = nil;
                                                v187 = nil;
                                                v188:Stop();
                                            else
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = os.clock();
                                                end;
                                                v167.Humanoid.WalkSpeed = v161.Config.ZombieSprintSpeed;
                                                v188:Run(v186.PrimaryPart.Position);
                                            end;
                                        else
                                            v186 = nil;
                                            v187 = nil;
                                            v167.Humanoid.WalkSpeed = v161.Config.ZombieWalkSpeed;
                                        end;
                                        local l_v8_ClosestPlayerFromPosition_0 = v8:GetClosestPlayerFromPosition(v167.PrimaryPart.Position, {
                                            PlayerSelection = "Survivors",
                                            MaxDistance = v161.Config.ZombieTargetRange
                                        });
                                        if l_v8_ClosestPlayerFromPosition_0 then
                                            v186 = l_v8_ClosestPlayerFromPosition_0;
                                            local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(l_v8_ClosestPlayerFromPosition_0);
                                            v187 = l_PlayerFromCharacter_0 and v183.CurrentActors[l_PlayerFromCharacter_0];
                                        end;
                                        if v185 <= v184 then
                                            v184 = 0;
                                            v185 = math.random(6, 12);
                                            v167.Humanoid:MoveTo(v167.PrimaryPart.Position + Vector3.new(math.random(-80, 80), 0, math.random(-80, 80)));
                                        end;
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                                        v184 = v184 + game["Run Service"].Heartbeat:Wait();
                                    end;
                                    if v171 and v171.Parent then
                                        game.TweenService:Create(v171, TweenInfo.new(0.8), {
                                            PlaybackSpeed = 0
                                        }):Play();
                                    end;
                                    if v188 then
                                        v188:Destroy();
                                    end;
                                end);
                                return;
                            end;
                        end);
                    end;
                end);
                task.delay(v161.Config.RejuvenateEndlag, function() --[[ Line: 1214 ]]
                    -- upvalues: v161 (copy)
                    v161.AbilitiesDisabled = false;
                end);
                task.delay(0.98, function() --[[ Line: 1219 ]]
                    -- upvalues: v15 (ref), v161 (copy), v7 (ref)
                    for _, v198 in v15 do
                        local l_FirstChild_4 = v161.Rig.Head.EyesFlare:FindFirstChild(v198);
                        if l_FirstChild_4 then
                            l_FirstChild_4.Enabled = true;
                        end;
                    end;
                    for v200 = 1, 6 do
                        v161.Rig.HumanoidRootPart["Chain" .. v200]["Chain" .. v200].Enabled = true;
                        v7:Play(v161.Config.Sounds.Chains, {
                            Parent = v161.Rig.PrimaryPart,
                            PlaybackSpeed = 0.75,
                            Volume = 0.1
                        });
                    end;
                end);
                task.delay(1.35, function() --[[ Line: 1234 ]]
                    -- upvalues: v15 (ref), v161 (copy)
                    for _, v202 in v15 do
                        local l_FirstChild_5 = v161.Rig.Head.EyesFlare:FindFirstChild(v202);
                        if l_FirstChild_5 then
                            l_FirstChild_5.Enabled = false;
                        end;
                    end;
                end);
                task.delay(1.98, function() --[[ Line: 1245 ]]
                    -- upvalues: v161 (copy)
                    v161.Rig.HumanoidRootPart["Chain" .. 1]["Chain" .. 1].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 2]["Chain" .. 2].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 3]["Chain" .. 3].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 4]["Chain" .. 4].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 5]["Chain" .. 5].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 6]["Chain" .. 6].Enabled = false;
                end);
                task.delay(2.1, function() --[[ Line: 1251 ]]

                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v161.Animations.RejuvenateTheRotten:Play(0.175);
                    v8:CreateSpeedMultiplier(v161.Player, 0.01, "RejuvenateTheRotten", v161.Config.RejuvenateEndlag, true);
                end;
                return;
            end;
        end
    }
};
v6.Created = function(_, v205) --[[ Line: 1267 ]] --[[ Name: Created ]]
    -- upvalues: v12 (copy), v53 (copy)
    if game["Run Service"]:IsServer() then
        v205.KilledLocations = {};
        local function v209(v206) --[[ Line: 1282 ]] --[[ Name: setDeathConnection ]]
            -- upvalues: v205 (copy)
            local l_Humanoid_6 = v206:FindFirstChild("Humanoid");
            local l_PrimaryPart_1 = v206.PrimaryPart;
            if l_Humanoid_6 and l_PrimaryPart_1 then
                l_Humanoid_6.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (ref), l_PrimaryPart_1 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_1.Position);
                end);
            end;
        end;
        for _, v211 in pairs(workspace.Players.Survivors:GetChildren()) do
            local l_Humanoid_7 = v211:FindFirstChild("Humanoid");
            local l_PrimaryPart_2 = v211.PrimaryPart;
            if l_Humanoid_7 and l_PrimaryPart_2 then
                l_Humanoid_7.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (copy), l_PrimaryPart_2 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_2.Position);
                end);
            end;
        end;
        local v214 = nil;
        v214 = workspace.Players.Survivors.ChildAdded:Connect(v209);
        v205.Rig.AncestryChanged:Connect(function(_, v216) --[[ Line: 1300 ]]
            -- upvalues: v214 (ref)
            if not v216 then
                v214:Disconnect();
                v214 = nil;
            end;
        end);
        if not v205.Config.HighlightDisabled then
            local l_Highlight_1 = Instance.new("Highlight");
            l_Highlight_1.DepthMode = Enum.HighlightDepthMode.Occluded;
            l_Highlight_1.Parent = v205.Rig;
            for v218, v219 in pairs(v205.Config.HighlightProperties) do
                l_Highlight_1[v218] = v219;
            end;
        end;
        v205:SetCooldownOf("UnstableEye", v205.Config.UnstableEyeCooldown / 2);
        return;
    else
        if game["Run Service"]:IsClient() then
            v12:SetConnection("Entangled", "REMOTE_EVENT", function() --[[ Line: 1319 ]]
                -- upvalues: v53 (ref), v205 (copy)
                v53("cl_Entangled", "feel my entanglement", v205);
            end);
        end;
        return;
    end;
end;
v6.OnIntroduction = function(_, v221, v222, v223) --[[ Line: 1332 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: v14 (copy), l_Debris_0 (copy), v15 (copy), v8 (copy)
    v14:SetCustomLighting(v221.Config.IntroLighting);
    local v224 = v221.Config.IntroHeadTemplate:Clone();
    v224:SetPrimaryPartCFrame(v222:WaitForChild("Right Arm").CFrame * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, 0.9, 0.1));
    v224.ArmWeld.Part0 = v222:WaitForChild("Right Arm");
    v224.Parent = workspace;
    l_Debris_0:AddItem(v224, 5);
    task.delay(0.92, function() --[[ Line: 1342 ]]
        -- upvalues: v224 (copy)
        local l_Root_0 = v224:FindFirstChild("Root");
        local v226 = l_Root_0 and l_Root_0:FindFirstChild("Blood");
        if v226 then
            v226:Emit(30);
        end;
    end);
    task.delay(0.94, function() --[[ Line: 1350 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v228 in v15 do
            local l_FirstChild_6 = v221.Rig.Head.EyesFlare:FindFirstChild(v228);
            if l_FirstChild_6 then
                l_FirstChild_6.Enabled = true;
            end;
        end;
    end);
    task.delay(0.966, function() --[[ Line: 1362 ]]
        -- upvalues: v224 (copy)
        v224.Head:Destroy();
        v224.Hair:Destroy();
    end);
    task.delay(1.2, function() --[[ Line: 1368 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v231 in v15 do
            local l_FirstChild_7 = v221.Rig.Head.EyesFlare:FindFirstChild(v231);
            if l_FirstChild_7 then
                l_FirstChild_7.Enabled = false;
            end;
        end;
    end);
    v8:CreateFOVMultiplier(game.Players.LocalPlayer, 0.6, "1x1x1x1IntroScene", v223);
    task.delay(v223, function() --[[ Line: 1383 ]]
        -- upvalues: v14 (ref)
        v14:SetAsCurrentLighting();
    end);
end;
v6.OnKill = function(v233, v234) --[[ Line: 1388 ]] --[[ Name: OnKill ]]
    -- upvalues: v13 (copy)
    if v234.Name == "Shedletsky" then
        v13:IncrementAchievementProgress(v233.Player, "1x1x1x1Hunt");
    end;
end;
v6.OnExecution = function(_, v236, v237) --[[ Line: 1394 ]] --[[ Name: OnExecution ]]
    local l_Sword_0 = v237:FindFirstChild("Sword");
    local l_Humanoid_8 = v237:FindFirstChild("Humanoid");
    local l_Head_0 = v237:FindFirstChild("Head");
    local v241 = require(game.ReplicatedStorage.Modules.Ragdolls);
    if v237.Name == "Shedletsky" then
        l_Sword_0.Transparency = 0;
        local _ = workspace:GetServerTimeNow() + 3.23;
        task.delay(3.23, function() --[[ Line: 1404 ]]
            -- upvalues: l_Humanoid_8 (copy), v241 (copy), v237 (copy), l_Head_0 (copy)
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = Vector3.new(0, 50, 0, 0),
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
                local l_ipairs_0 = ipairs;
                local v244 = v237 and v237:GetChildren() or {};
                for _, v246 in l_ipairs_0(v244) do
                    if v246:IsA("Accessory") then
                        v246:Destroy();
                    end;
                end;
                if l_Head_0 then
                    l_Head_0:Destroy();
                end;
            end;
        end);
        return;
    else
        local _ = workspace:GetServerTimeNow() + 2;
        task.delay(2, function() --[[ Line: 1423 ]]
            -- upvalues: v236 (copy), l_Humanoid_8 (copy), v241 (copy), v237 (copy)
            local l_FirstChild_8 = v236.Rig["Left Arm"]:FindFirstChild("Blood", true);
            if l_FirstChild_8 then
                l_FirstChild_8.Enabled = true;
                task.delay(0.2, function() --[[ Line: 1427 ]]
                    -- upvalues: l_FirstChild_8 (copy)
                    l_FirstChild_8.Enabled = false;
                end);
            end;
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = v236.Rig.PrimaryPart.CFrame.LookVector.Unit * 35,
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
            end;
        end);
        return;
    end;
end;
v6.OnVictory = function(_, v250, v251, v252, v253) --[[ Line: 1441 ]] --[[ Name: OnVictory ]]
    -- upvalues: v14 (copy), v8 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_LocalPlayer_0 = game.Players.LocalPlayer;
    if v250 == "Start" then
        v14:SetCustomLighting(v251.Config.OutroLighting);
        local v255 = os.clock();
        local l_OutroVFXFolder_0 = v251.Config.OutroVFXFolder;
        local _ = v251.Cache.VictoryKillerTrack;
        local l_VictoryCameraTrack_0 = v251.Cache.VictoryCameraTrack;
        local v259 = {};
        task.spawn(function() --[[ Line: 1454 ]]
            -- upvalues: l_OutroVFXFolder_0 (copy), v252 (copy), v259 (copy), l_VictoryCameraTrack_0 (copy), v8 (ref), v255 (copy), l_TweenService_0 (ref)
            local v260 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
            local l_Dummies_0 = v260:FindFirstChild("Dummies");
            if v260 and l_Dummies_0 then
                for _, v263 in ipairs(l_OutroVFXFolder_0:GetChildren()) do
                    if v263:IsA("Attachment") then
                        local l_v263_Attribute_0 = v263:GetAttribute("adornee");
                        local l_v263_Attribute_1 = v263:GetAttribute("dummyName");
                        local v266 = l_v263_Attribute_1 and v260.Dummies[l_v263_Attribute_1] or v252;
                        local v267 = v263:Clone();
                        v267.Parent = v266[l_v263_Attribute_0];
                        v259[v263.Name] = v267;
                    end;
                end;
                l_VictoryCameraTrack_0:GetMarkerReachedSignal("emit"):Connect(function(v268) --[[ Line: 1473 ]]
                    -- upvalues: v259 (ref), v8 (ref)
                    assert(v259[v268], (("No attachment called %* in VFX folder."):format(v268)));
                    v8:EmitParticles(v259[v268]);
                end);
                local v269 = os.clock() - v255;
                local l_Shockwave_0 = v260.Shockwave;
                task.delay(math.max(0.1, 1.1 - v269), function() --[[ Line: 1482 ]]
                    -- upvalues: l_TweenService_0 (ref), l_Shockwave_0 (copy), v260 (copy)
                    local v271 = l_TweenService_0:Create(l_Shockwave_0.Root, TweenInfo.new(0.4), {
                        CFrame = v260.ShockwaveHitPoint.CFrame
                    });
                    v271:Play();
                    v271.Completed:Wait();
                    local v272 = 0.02;
                    while l_Shockwave_0 and l_Shockwave_0.Parent do
                        l_Shockwave_0:PivotTo(l_Shockwave_0:GetPivot() * CFrame.new(0, 0, v272 * -70));
                        v272 = task.wait();
                    end;
                end);
            end;
        end);
        task.spawn(function() --[[ Line: 1498 ]]
            -- upvalues: l_TweenService_0 (ref)
            local v273 = game.Lighting:WaitForChild("1xCC", 5);
            if v273 then
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Saturation = 0.125
                }):Play();
                task.wait(2.8);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.2,
                    Brightness = 0.04,
                    TintColor = Color3.new(0.666667, 1, 0.717647)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0.04,
                    Saturation = 0.4,
                    TintColor = Color3.new(1, 0.309804, 0.309804)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0,
                    Saturation = 0,
                    TintColor = Color3.new(1, 1, 1)
                }):Play();
                task.wait(1.3);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.1,
                    Brightness = -0.1
                }):Play();
                task.wait(0.3);
                l_TweenService_0:Create(v273, TweenInfo.new(1.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Contrast = 0.3,
                    Brightness = 0.2,
                    Saturation = 0.3,
                    TintColor = Color3.new(0.721569, 1, 0.752941)
                }):Play();
            end;
        end);
        local l_CurrentCamera_0 = workspace.CurrentCamera;
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", true);
        l_RunService_0:BindToRenderStep("1x1x1x1Outro", 1, function() --[[ Line: 1543 ]]
            -- upvalues: l_CurrentCamera_0 (copy)
            l_CurrentCamera_0.FieldOfView = 50;
        end);
        v8:PlayDummyCutsceneAnimations(v251, v253, "Victory");
        return;
    else
        l_RunService_0:UnbindFromRenderStep("1x1x1x1Outro");
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", nil);
        v14:SetAsCurrentLighting();
        return;
    end;
end;
v6.cl_Entangled = function(v275) --[[ Line: 1556 ]] --[[ Name: cl_Entangled ]]
    -- upvalues: v8 (copy), l_Debris_0 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_v8_SettingValue_0 = v8:GetSettingValue("EpilepsyMode", game.Players.LocalPlayer);
    local function v283(v277) --[[ Line: 1559 ]] --[[ Name: generate ]]
        -- upvalues: l_v8_SettingValue_0 (copy)
        local v278 = {};
        for _ = 1, 18 do
            local v280 = Random.new();
            local v281 = v280:NextInteger(0, 1);
            local v282 = Instance.new("Frame", v277);
            v282.Size = UDim2.fromScale(v280:NextNumber() / 2 + 0.2 + (l_v8_SettingValue_0 and 0.1 or 0), v280:NextNumber() / 3 + 0.15 + (l_v8_SettingValue_0 and 0.05 or 0));
            v282.BackgroundColor3 = l_v8_SettingValue_0 and Color3.new(0, 0, 0) or Color3.new(v281 / 8, math.clamp(v281 - v280:NextNumber(0, 0.1), 0, 1), v281 / 8);
            v282.Position = UDim2.fromScale(v280:NextNumber(), v280:NextNumber());
            v282.AnchorPoint = Vector2.new(0.5, 0.5);
            v282.BorderSizePixel = 0;
            v282.ZIndex = 3;
            table.insert(v278, v282);
        end;
        return v278;
    end;
    local l_PopupsFolder_0 = v275.Config.PopupsFolder;
    local v285 = {};
    for _ = 1, v275.Config.EntanglementPopupCount do
        local l_l_PopupsFolder_0_Children_0 = l_PopupsFolder_0:GetChildren();
        local v288 = l_l_PopupsFolder_0_Children_0[math.random(1, #l_l_PopupsFolder_0_Children_0)];
        local l_ImageLabel_1 = Instance.new("ImageLabel");
        for _, v291 in ipairs({
            "Image",
            "Size",
            "BackgroundTransparency",
            "AnchorPoint",
            "ImageColor3"
        }) do
            l_ImageLabel_1[v291] = v288[v291];
        end;
        table.insert(v285, l_ImageLabel_1);
    end;
    local l_TemporaryUI_0 = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI");
    for _, v294 in pairs(v285) do
        local v295 = {};
        local v296 = math.random(120, 260) / 100;
        local v297 = TweenInfo.new(v296 - 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In);
        local v298 = math.random(90, 130) / 100;
        local v299 = UDim2.fromOffset(v294.Size.X.Offset * v298, v294.Size.Y.Offset * v298);
        v294.Name = "1x1x1x1Popup";
        v294.ImageTransparency = 1;
        v294.Selectable = false;
        v294.Size = v299;
        v294.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(math.random(-100, 100) / 300, math.random(-100, 100) / 300);
        v294:SetAttribute("OGPos", v294.Position);
        v294.Parent = l_TemporaryUI_0;
        l_Debris_0:AddItem(v294, v296);
        do
            local l_v295_0 = v295;
            task.spawn(function() --[[ Line: 1612 ]]
                -- upvalues: v294 (copy), l_TemporaryUI_0 (copy), l_v295_0 (ref), v283 (copy), l_TweenService_0 (ref), v297 (copy)
                local v301 = os.clock();
                while v294 and v294.Parent == l_TemporaryUI_0 and os.clock() - v301 < 0.15 do
                    for _, v303 in ipairs(l_v295_0) do
                        v303:Destroy();
                    end;
                    table.clear(l_v295_0);
                    l_v295_0 = v283(v294);
                    task.wait();
                end;
                v294.ImageTransparency = 0;
                l_TweenService_0:Create(v294, v297, {
                    ImageTransparency = 1
                }):Play();
                for _, v305 in ipairs(l_v295_0) do
                    v305:Destroy();
                end;
            end);
        end;
    end;
    local v306 = os.clock();
    local v312 = l_RunService_0.RenderStepped:Connect(function(_) --[[ Line: 1632 ]]
        -- upvalues: v285 (copy), v306 (copy)
        for _, v309 in pairs(v285) do
            if v309 and v309.Parent then
                local l_v309_Attribute_0 = v309:GetAttribute("OGPos");
                local v311 = os.clock() - v306;
                v309.Position = l_v309_Attribute_0 + UDim2.fromScale(math.random(-100, 100) / (10000 + v311 * 12000), math.random(-100, 100) / (10000 + v311 * 12000));
            end;
        end;
    end);
    task.delay(3, function() --[[ Line: 1642 ]]
        -- upvalues: v312 (copy)
        v312:Disconnect();
    end);
end;
return v6;
]========])
setup();failAt=writes+3;assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.OneXBalance)
assert(game.ReplicatedStorage.Assets.Killers["1x1x1x1"].Config.Source==[========[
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
	RenderImage = "rbxassetid://76610168896044",
    Price = 1250, 
    Health = 150, 
    Speed = 8, 
    HighlightDisabled = false, 
    HighlightProperties = {
        FillColor = Color3.fromRGB(74, 74, 74), 
        OutlineColor = Color3.new(), 
        FillTransparency = 15, 
        OutlineTransparency = 0.95
    }, 
    SprintSpeed = 27, 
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
    MassInfectionCooldown = 15, 
    MassInfectionSlashDamage = 25, 
    MassInfectionSpeedMultDist = NumberRange.new(0, 40), 
    MassInfectionSpeedMult = NumberRange.new(1.1, 1.25), 
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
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
    MassInfectionShockwaveSpeed = 100, 
    MassInfectionShockwaveLunge = 42, 
    MassInfectionShockwaveLifetime = 6, 
    MassInfectionShockwaveDamage = 30, 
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
    EntanglementCooldown = 15, 
    EntanglementSpeed = 125, 
    EntanglementLifetime = 1, 
    EntanglementDamage = 10, 
    EntanglementPullFactor = 40.92, 
    EntangelmentInFrontOffset = 2.5, 
    EntanglementMaxPullDistance = 15, 
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
    EntanglementHelplessDuration = 6, 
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
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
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
    ZombieTargetRange = 24, 
    ZombieLoseFocusRange = 40, 
    ZombieKillSpeedLevel = 1, 
    ZombieKillSpeedDuration = 8, 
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
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"
};
v16 = {
    Header = "ENTANGLEMENT", 
    Quote = "\"I joined him in Crossroads, and it started raining heads saying things along the lines of \"He's coming back!\" and \"1x1x1x1 is coming for you!\" and the likes.\" - Roblox Admin", 
    Text = ("Cooldown: %*s\n"):format(v7.EntanglementCooldown) .. ("Damage: %*\n"):format(v7.EntanglementDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.EntanglementLifetime) .. ("Following a windup of 0.75s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> throws his two swords forwards at a speed of %* studs per second.\n"):format(v7.EntanglementSpeed) .. "Upon hitting a survivor, they will be completely unable to move for 1s and popups will appear on their screen.\n" .. "Additionally, hit survivors are slightly pulled towards <font color=\"rgb(50,225,50)\">1x1x1x1</font> and are inflicted with <b>Glitched I</b> and <b>Helpless I</b> for 6s.\n" .. "The strength of the pull is increased by 50% if <b>ENTANGLEMENT</b> hits a survivor already inflicted with <b>Glitched</b>.\n" .. ("Survivors hit by <b>ENTANGLEMENT</b> have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s.\n"):format(v7.EntanglementAuraDuration)
};
v17 = {
    Header = "UNSTABLE EYE", 
    Quote = "<b>\"I see you.\"</b>", 
    Text = ("Cooldown: %*s\n"):format(v7.UnstableEyeCooldown) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> digs into his glaring red eye and tears at it, inflicting himself with multiple buffs & debuffs afterwards.\n" .. ("Reveals the auras of all living players to you for %*s while also applying <b>Speed II</b> for 1.25s and <b>Blindness III</b> for 7s.\n"):format(v7.UnstableEyeAuraDuration) .. "The aura reveal of this ability displays the amount of health the revealed player has upon use, starting at green for full health and scaling down to red at very low health.\n" .. "This ability is able to be heard by every survivor when used regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "This ability starts on a 12.5s cooldown at the beginning of the game.\n"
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
local v29 = "Although the zombies are loyal to <font color=\"rgb(50,225,50)\">1x1x1x1</font>, <font color=\"rgb(50,225,50)\">1x1x1x1</font> can kill them to gain <b>Speed %*</b> for %*s. However, <b>MASS INFECTION</b> will not kill them.\n";
local l_ZombieKillSpeedLevel_0 = v7.ZombieKillSpeedLevel;
v18.Text = v20 .. v21 .. v27 .. v22 .. v28 .. v24 .. v29:format(require(game.ReplicatedStorage.Modules.Util):IntToRoman(l_ZombieKillSpeedLevel_0), v7.ZombieKillSpeedDuration) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> is unable to ressurect players that he has already resurrected with a previous use of the ability.\n" .. "This ability starts off with 0 charges and a charge is given on kill. Max of 1 charge.\n";
v6(v10, 1, v11, v12, v13, v14, v15, v26, v16, v17, v18);
v7.Information = v10;
return v7;]========])
assert(game.ReplicatedStorage.Assets.Killers["1x1x1x1"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_Debris_0 = game:GetService("Debris");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local _ = game:GetService("UserInputService");
local v6 = {};
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Util);
local v9 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v10 = require(l_ReplicatedStorage_0.Modules.Projectiles);
local v11 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v12 = require(l_ReplicatedStorage_0.Modules.Network);
local v13 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v14 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v15 = {
    "Big",
    "Flames",
    "Shockwave",
    "Small :D",
    "SmokeBLACK",
    "SmokeRed"
};
local function _(v16) --[[ Line: 29 ]] --[[ Name: hasGlitched ]]
    -- upvalues: v11 (copy)
    return v11:PlayerHasStatus(v16, "Glitched");
end;
local function _(v18, v19, v20, v21, v22) --[[ Line: 34 ]] --[[ Name: pull ]]
    -- upvalues: v11 (copy), l_Debris_0 (copy)
    local l_Humanoid_0 = v18:FindFirstChild("Humanoid");
    if not l_Humanoid_0 or l_Humanoid_0.Health <= 0 or not v18.PrimaryPart then
        return;
    else
        local l_v18_Pivot_0 = v18:GetPivot();
        local l_v19_Pivot_0 = v19:GetPivot();
        local l_Magnitude_0 = (l_v18_Pivot_0.Position - l_v19_Pivot_0.Position).Magnitude;
        v21 = v21 or 2.5;
        v22 = v22 or 10;
        local v27 = nil;
        if l_Magnitude_0 <= v22 then
            v27 = l_v19_Pivot_0.Position + l_v19_Pivot_0.LookVector * v21;
        else
            local l_Unit_0 = (l_v19_Pivot_0.Position - l_v18_Pivot_0.Position).Unit;
            v27 = l_v18_Pivot_0.Position + l_Unit_0 * v22;
        end;
        local l_Unit_1 = (v27 - l_v18_Pivot_0.Position).Unit;
        local l_Magnitude_1 = (v27 - l_v18_Pivot_0.Position).Magnitude;
        local v31 = (v20 or 50) * math.clamp(l_Magnitude_1 / 10, 0.5, 2);
        if v11:PlayerHasStatus(v18, "Glitched") then
            v31 = v31 * 1.3;
        end;
        local l_Attachment_0 = Instance.new("Attachment");
        l_Attachment_0.Parent = v18.PrimaryPart;
        local l_LinearVelocity_0 = Instance.new("LinearVelocity");
        l_LinearVelocity_0.Parent = v18.PrimaryPart;
        l_LinearVelocity_0.Attachment0 = l_Attachment_0;
        l_LinearVelocity_0.MaxForce = 40000;
        l_LinearVelocity_0.VectorVelocity = l_Unit_1 * v31;
        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World;
        l_Debris_0:AddItem(l_LinearVelocity_0, 0.35);
        l_Debris_0:AddItem(l_Attachment_0, 0.35);
        task.delay(0.35, function() --[[ Line: 77 ]]
            -- upvalues: v18 (copy)
            if v18.PrimaryPart then
                v18.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
            end;
        end);
        return;
    end;
end;
local function v42(v35, v36) --[[ Line: 84 ]] --[[ Name: toggleSwords ]]
    if v35 and v35.Parent and v35:FindFirstChild("ExtraModels") then
        for v37, v38 in pairs({
            v35.ExtraModels.HaxxedSwordLeft,
            v35.ExtraModels.HaxxedSwordRight
        }) do
            local v39 = v37 == 1 and "L" or "R";
            v38.Parts[("HaxxedBlade%*2"):format(v39)].Transparency = v36 and 0 or 1;
            for _, v41 in pairs(v38.Parts[("HaxxedBlade%*"):format(v39)]:GetChildren()) do
                if v41:IsA("Beam") or v41:IsA("ParticleEmitter") then
                    v41.Enabled = v36;
                end;
            end;
        end;
    end;
end;
local function v47(v43, v44) --[[ Line: 98 ]] --[[ Name: __getShockwaveDamage ]]
    -- upvalues: v11 (copy)
    if not v43.Rig then
        return;
    else
        local l_MassInfectionShockwaveDamage_0 = v43.Config.MassInfectionShockwaveDamage;
        local v46 = v44:FindFirstChild("Humanoid") ~= nil;
        if v11:PlayerHasStatus(v44, "Glitched") and v46 then
            l_MassInfectionShockwaveDamage_0 = l_MassInfectionShockwaveDamage_0 + v43.Config.MassInfectionShockwaveBonusDamage;
        end;
        return l_MassInfectionShockwaveDamage_0;
    end;
end;
local function v53(v48, v49, v50, ...) --[[ Line: 124 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 125 ]]
        -- upvalues: v50 (copy), v48 (copy)
        if v50.Behavior[v48] then
            return v50.Behavior[v48](v50, ...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v49, v48, l_result_0)));
    end;
    return l_result_0;
end;
local function v57(v54, v55) --[[ Line: 138 ]] --[[ Name: zombieCheck ]]
    -- upvalues: v11 (copy)
    if v55.Name == "1x1x1x1Zombie" then
        local _ = v11:PlayerHasStatus(v54.Player, "Speed");
        v11:ApplyStatus(v54.Rig, "Speed", {
            Stackable = true,
            MaxLevel = 1,
            Level = v54.Config.ZombieKillSpeedLevel,
            Duration = v54.Config.ZombieKillSpeedDuration
        });
        v54:PlayVoiceline("MinionSpeed", {
            Priority = 3
        });
        return true;
    else
        return;
    end;
end;
v6.Abilities = {
    Slash = {
        LayoutOrder = 1,
        Icon = "rbxassetid://120590195585579",
        KeybindType = "MainAbility",
        Callback = function(v58) --[[ Line: 154 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v9 (copy), v57 (copy), v8 (copy), v11 (copy)
            if game["Run Service"]:IsServer() then
                v58.AbilitiesDisabled = true;
                v7:Play(v58.Config.Sounds.Swing, {
                    Parent = v58.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.25
                });
                task.delay(v58.Config.SlashWindup, function() --[[ Line: 161 ]]
                    -- upvalues: v9 (ref), v58 (copy), v57 (ref), v8 (ref), v11 (ref), v7 (ref)
                    local _ = v9:CreateHitbox(v58.Player, { AbilityType = "MainAbility", IsProjectile = false,
                        Size = Vector3.new(4.5, 6, 7.5, 0),
                        CFrameOffset = CFrame.new(0, 0, -1.75),
                        Damage = function(v59) --[[ Line: 165 ]] --[[ Name: Damage ]]
                            -- upvalues: v58 (ref)
                            if v59.Name == "1x1x1x1Zombie" then
                                local l_Humanoid_1 = v59:FindFirstChild("Humanoid");
                                if l_Humanoid_1 then
                                    return l_Humanoid_1.MaxHealth;
                                end;
                            end;
                            return v58.Config.SlashDamage;
                        end,
                        Time = v58.Config.SlashLinger,
                        Knockback = 2,
                        HitMultiple = false,
                        ExecuteOnKill = true,
                        Connections = {
                            Hit = function(v61, v62) --[[ Line: 182 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v58 (ref), v8 (ref), v11 (ref), v7 (ref)
                                if v61.Name == "1x1x1x1Zombie" then
                                    v57(v58, v61);
                                    return;
                                else
                                    v57(v58, v61);
                                    v8:CreateSpeedMultiplier(v61, 1.5, "HitSpeedBonus", 1.25);
                                    v11:ApplyStatus(v61, "Poisoned", {
                                        Stackable = true,
                                        Level = v58.Config.SlashPoisonLevel,
                                        Duration = v58.Config.SlashPoisonDuration
                                    });
                                    v11:ApplyStatus(v61, "Glitched", {
                                        Stackable = true,
                                        Level = v58.Config.SlashGlitchLevel,
                                        Duration = v58.Config.SlashGlitchDuration
                                    });
                                    if v62 then
                                        v7:Play(v58.Config.Sounds.Hit, {
                                            Parent = v58.Rig.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                end);
                task.delay(1, function() --[[ Line: 202 ]]
                    -- upvalues: v58 (copy)
                    v58.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v58.Animations.Slash:Play(0.175);
                end;
                return;
            end;
        end
    },
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
    Entanglement = {
        LayoutOrder = 3,
        Icon = "rbxassetid://119069138923680",
        KeybindType = "AltAbility2",
        Callback = function(v105) --[[ Line: 509 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v42 (copy), v57 (copy), v11 (copy), l_Debris_0 (copy), v8 (copy), v12 (copy), l_ReplicatedStorage_0 (copy), v10 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v105.AbilitiesDisabled = true;
                v7:Play(v105.Config.Sounds.EntanglementActivate, {
                    Parent = v105.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.5
                });
                v53("EntangleStart", ("%*/EntangleStart"):format(script.Parent), v105);
                task.delay(0.75, function() --[[ Line: 516 ]]
                    -- upvalues: v42 (ref), v105 (copy), v57 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    v42(v105.Rig, false);
                    local function v124(v106) --[[ Line: 520 ]] --[[ Name: onEntangledHit ]]
                        -- upvalues: v57 (ref), v105 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref)
                        if v106.Name == "1x1x1x1Zombie" then
                            local l_Humanoid_2 = v106:FindFirstChild("Humanoid");
                            if l_Humanoid_2 then
                                l_Humanoid_2.Health = 0;
                            end;
                            v57(v105, v106);
                            return;
                        else
                            v57(v105, v106);
                            v7:Play(v105.Config.Sounds.Hit, {
                                Parent = v106.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.25
                            });
                            if not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors) then
                                return;
                            else
                                local l_Humanoid_3 = v106:FindFirstChild("Humanoid");
                                if l_Humanoid_3 and l_Humanoid_3.Health > 0 and v106.PrimaryPart then
                                    local l_v106_Pivot_0 = v106:GetPivot();
                                    local l_Pivot_0 = v105.Player.Character:GetPivot();
                                    local l_Magnitude_3 = (l_v106_Pivot_0.Position - l_Pivot_0.Position).Magnitude;
                                    local v112 = v105.Config.EntangelmentInFrontOffset or 2.5;
                                    local v113 = v105.Config.EntanglementMaxPullDistance or 10;
                                    local v114 = v105.Config.EntanglementPullFactor or 50;
                                    local v115 = l_Pivot_0.Position + l_Pivot_0.LookVector * v112;
                                    local v116 = nil;
                                    if l_Magnitude_3 <= v113 then
                                        v116 = v115;
                                    else
                                        local l_Unit_2 = (l_Pivot_0.Position - l_v106_Pivot_0.Position).Unit;
                                        v116 = l_v106_Pivot_0.Position + l_Unit_2 * v113;
                                    end;
                                    if (l_Pivot_0.Position - l_v106_Pivot_0.Position).Magnitude < (v116 - l_v106_Pivot_0.Position).Magnitude then
                                        v116 = v115;
                                    end;
                                    local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;
                                    local v119 = v114 * math.clamp((v116 - l_v106_Pivot_0.Position).Magnitude / 10, 0.5, 2);
                                    if v11:PlayerHasStatus(v106, "Glitched") then
                                        v119 = v119 * 1.3;
                                    end;
                                    local l_Attachment_1 = Instance.new("Attachment");
                                    l_Attachment_1.Parent = v106.PrimaryPart;
                                    local l_LinearVelocity_1 = Instance.new("LinearVelocity");
                                    l_LinearVelocity_1.Parent = v106.PrimaryPart;
                                    l_LinearVelocity_1.Attachment0 = l_Attachment_1;
                                    l_LinearVelocity_1.MaxForce = 40000;
                                    l_LinearVelocity_1.VectorVelocity = l_Unit_3 * v119;
                                    l_LinearVelocity_1.RelativeTo = Enum.ActuatorRelativeTo.World;
                                    l_Debris_0:AddItem(l_LinearVelocity_1, 0.35);
                                    l_Debris_0:AddItem(l_Attachment_1, 0.35);
                                    task.delay(0.35, function() --[[ Line: 592 ]]
                                        -- upvalues: v106 (copy)
                                        if v106.PrimaryPart then
                                            v106.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                        end;
                                    end);
                                end;
                                v8:RevealPlayerAuraTo(v105.Player, v106, v105.Config.EntanglementAuraDuration);
                                for _, v123 in v105.Config.EntanglementEffects do
                                    v11:ApplyStatus(v106, table.unpack(v123));
                                end;
                                v106:SetAttribute("Entangled", true);
                                v11:ApplyStatus(v106, "Helpless", {
                                    Level = 1,
                                    Duration = v105.Config.EntanglementHelplessDuration
                                });
                                v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });
                                v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");
                                if tostring(v106.Parent) == "Survivors" then
                                    require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v105.Player, {
                                        Action = "Landed Entanglement hit",
                                        RewardType = "RegularKillerAction"
                                    });
                                end;
                                return;
                            end;
                        end;
                    end;
                    local v125 = {
                        Size = Vector3.new(4.5, 1.75, 5, 0),
                        Damage = v105.Config.EntanglementDamage,
                        Time = v105.Config.EntanglementLifetime,
                        Knockback = 0.5,
                        HitMultiple = true,
                        PredictVelocity = false,
                        Connections = {
                            Hit = v124
                        }
                    };
                    local v126 = v105.Config.SwordsTemplate:Clone();
                    v7:Play(v105.Config.Sounds.EntanglementProjectile, {
                        Parent = v126.PrimaryPart,
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                        Volume = 0.25,
                        Looped = true,
                        RollOffMaxDistance = 40
                    });
                    local v127 = {
                        Owner = v105.Player,
                        HitboxConfig = v125,
                        Lifetime = v105.Config.EntanglementLifetime,
                        InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),
                        InitialVelocity = v105:GetPivot().LookVector * v105.Config.EntanglementSpeed,
                        Model = v126
                    };
                    v10.new(v127):Launch();
                end);
                task.delay(1.5, function() --[[ Line: 653 ]]
                    -- upvalues: v105 (copy), v42 (ref)
                    v105.AbilitiesDisabled = false;
                    v42(v105.Rig, true);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v105.Animations.Entanglement:Play(0.175, 0.9, nil);
                    v105.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v128 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_2 = v8:CreateSpeedMultiplier(v105.Player, 1, "Entanglement", 1.3, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_2, TweenInfo.new(0.45), {
                        Value = 0.1
                    }):Play();
                    task.spawn(function() --[[ Line: 674 ]]
                        -- upvalues: v105 (copy), l_v8_SpeedMultiplier_2 (copy), l_RunService_0 (ref), v128 (copy)
                        local v130 = os.clock();
                        local l_StaminaGain_0 = v105.Config.StaminaGain;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_2 and l_v8_SpeedMultiplier_2.Parent and os.clock() - v130 < 1.1 do
                            if v105.Player.Character and v105.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v128.Stamina = math.clamp(v128.Stamina + l_StaminaGain_0 * l_RunService_0.Heartbeat:Wait(), v128.MinStamina, v128.StaminaCap or v128.MaxStamina);
                                v128.__staminaChangedEvent:Fire(v128.Stamina);
                            end;
                        end;
                        if v105.Player.Character then
                            v105.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                end;
                return;
            end;
        end
    },
    UnstableEye = {
        LayoutOrder = 4,
        Icon = "rbxassetid://135373963092918",
        KeybindType = "AltAbility3",
        Callback = function(v132) --[[ Line: 721 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v11 (copy), v15 (copy), l_ReplicatedStorage_0 (copy), l_RunService_0 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
            if game["Run Service"]:IsServer() then
                v132.AbilitiesDisabled = true;
                v7:Play(v132.Config.Sounds.UnstableEyeActivate, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.6,
                    RollOffMaxDistance = 400
                });
                v7:Play(v132.Config.Sounds.UnstableEyeMode, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = 1.25,
                    Volume = 0.25
                });
                task.delay(0.9, function() --[[ Line: 729 ]]
                    -- upvalues: v132 (copy), v8 (ref), v11 (ref)
                    local l_Unstable_0 = v132.Rig.HumanoidRootPart:FindFirstChild("Unstable");
                    if l_Unstable_0 then
                        v8:EmitParticlesFromAttachment(l_Unstable_0);
                    end;
                    for _, v135 in v132.Config.UnstableEyeEffects do
                        v11:ApplyStatus(v132.Player, table.unpack(v135));
                    end;
                end);
                task.delay(1.5, function() --[[ Line: 741 ]]
                    -- upvalues: v132 (copy)
                    v132.AbilitiesDisabled = false;
                end);
                task.delay(0.9, function() --[[ Line: 746 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v137 in v15 do
                        local l_FirstChild_2 = v132.Rig.Head.EyesFlare:FindFirstChild(v137);
                        if l_FirstChild_2 then
                            l_FirstChild_2.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.1, function() --[[ Line: 756 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v140 in v15 do
                        local l_FirstChild_3 = v132.Rig.Head.EyesFlare:FindFirstChild(v140);
                        if l_FirstChild_3 then
                            l_FirstChild_3.Enabled = false;
                        end;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v132.Animations.UnstableEye:Play(0.175);
                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v142 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    if v132.__currentMultiplier then
                        v132.__currentMultiplier:Destroy();
                        v132.__currentMultiplier = nil;
                    end;
                    local l_v8_SpeedMultiplier_3 = v8:CreateSpeedMultiplier(v132.Player, 1, "UnstableEye", 1, true);
                    v132.__currentMultiplier = l_v8_SpeedMultiplier_3;
                    local v144 = nil;
                    do
                        local l_v144_0 = v144;
                        l_v144_0 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 790 ]]
                            -- upvalues: l_v8_SpeedMultiplier_3 (copy), l_v144_0 (ref), v132 (copy), v142 (copy), l_TweenService_0 (ref)
                            if not l_v8_SpeedMultiplier_3 or not l_v8_SpeedMultiplier_3.Parent then
                                if l_v144_0 then
                                    l_v144_0:Disconnect();
                                    l_v144_0 = nil;
                                end;
                                if v132.Player.Character then
                                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                                end;
                                return;
                            elseif v142.IsSprinting then
                                local v146 = v132.Config.Speed / v132.Config.SprintSpeed;
                                l_TweenService_0:Create(l_v8_SpeedMultiplier_3, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Value = v146
                                }):Play();
                                return;
                            else
                                l_v8_SpeedMultiplier_3.Value = 1;
                                return;
                            end;
                        end);
                        task.delay(1, function() --[[ Line: 814 ]]
                            -- upvalues: l_v144_0 (ref), v132 (copy)
                            if l_v144_0 then
                                l_v144_0:Disconnect();
                                l_v144_0 = nil;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        task.spawn(function() --[[ Line: 827 ]]
                            -- upvalues: v132 (copy), l_v8_SpeedMultiplier_3 (copy), l_RunService_0 (ref), v142 (copy)
                            local v147 = v132.Config.StaminaGain * 1.05;
                            task.wait(0.2);
                            while l_v8_SpeedMultiplier_3 and l_v8_SpeedMultiplier_3.Parent do
                                if v132.Player.Character and v132.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                    l_RunService_0.Heartbeat:Wait();
                                else
                                    v142.Stamina = math.clamp(v142.Stamina + v147 * l_RunService_0.Heartbeat:Wait(), v142.MinStamina, v142.StaminaCap or v142.MaxStamina);
                                    v142.__staminaChangedEvent:Fire(v142.Stamina);
                                end;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        local l_UnstableEyeVignette_0 = v132.Config.UnstableEyeVignette;
                        local v149 = l_UnstableEyeVignette_0 and l_UnstableEyeVignette_0:Clone();
                        local v150 = v149 and v149:FindFirstChildOfClass("ImageLabel");
                        if l_UnstableEyeVignette_0 and v149 and v150 then
                            v150.ImageTransparency = 1;
                            l_Debris_0:AddItem(v149, 3);
                            v149.Parent = v132.Player.PlayerGui;
                        end;
                        local l_v8_FOVMultiplier_1 = v8:CreateFOVMultiplier(v132.Player, 1, "UnstableEye");
                        l_Debris_0:AddItem(l_v8_FOVMultiplier_1, 1.5);
                        l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = 0.9
                        }):Play();
                        task.delay(0.85, function() --[[ Line: 883 ]]
                            -- upvalues: l_v8_FOVMultiplier_1 (copy), v150 (copy), l_TweenService_0 (ref)
                            l_v8_FOVMultiplier_1.Value = 0.86;
                            if v150 then
                                v150.ImageTransparency = 0.3;
                                l_TweenService_0:Create(v150, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    ImageTransparency = 1
                                }):Play();
                            end;
                            l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                Value = 1
                            }):Play();
                        end);
                        task.delay(0.9, function() --[[ Line: 914 ]]
                            -- upvalues: v8 (ref), v132 (copy)
                            for _, v153 in pairs(workspace.Players.Survivors:GetChildren()) do
                                local l_Humanoid_4 = v153:FindFirstChild("Humanoid");
                                if l_Humanoid_4 then
                                    for _, v156 in pairs(v153:GetDescendants()) do
                                        if v156:IsA("Highlight") and v156.Name == "PlayerAura" then
                                            v156:Destroy();
                                        end;
                                    end;
                                    local v157 = l_Humanoid_4.Health / l_Humanoid_4.MaxHealth;
                                    local v158 = Color3.fromHSV(v157 / 3, 0.6, 1);
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration, v158);
                                else
                                    for _, v160 in pairs(v153:GetDescendants()) do
                                        if v160:IsA("Highlight") and v160.Name == "PlayerAura" then
                                            v160:Destroy();
                                        end;
                                    end;
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration);
                                end;
                            end;
                        end);
                    end;
                end;
                return;
            end;
        end
    },
    RejuvenateTheRotten = {
        LayoutOrder = 5,
        Icon = "rbxassetid://102037518703784",
        KeybindType = "AltAbility4",
        Charges = 0,
        Callback = function(v161) --[[ Line: 951 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v8 (copy), l_ReplicatedStorage_0 (copy), v11 (copy), v15 (copy)
            if game["Run Service"]:IsServer() then
                v161.AbilitiesDisabled = true;
                v7:Play(v161.Config.Sounds.RejuvenateTheRottenActivate, {
                    Parent = v161.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75
                });
                task.delay(1, function() --[[ Line: 960 ]]
                    -- upvalues: v161 (copy), v53 (ref), v7 (ref), v8 (ref), l_ReplicatedStorage_0 (ref), v11 (ref)
                    local l_PrimaryPart_0 = v161.Rig.PrimaryPart;
                    local l_pairs_0 = pairs;
                    local v164 = v161.KilledLocations or {};
                    for v165, v166 in l_pairs_0(v164) do
                        v161.KilledLocations[v165] = nil;
                        task.spawn(function() --[[ Line: 965 ]]
                            -- upvalues: v161 (ref), v53 (ref), v7 (ref), v8 (ref), v166 (copy), l_PrimaryPart_0 (copy), l_ReplicatedStorage_0 (ref), v11 (ref)
                            local v167 = nil;
                            if v161.Behavior.GetZombie then
                                v167 = v53("GetZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161);
                            end;
                            if not v167 or not v161.Behavior.GetZombie then
                                v167 = v161.Config.ZombieTemplate:IsA("Model") and v161.Config.ZombieTemplate:Clone() or v161.Config.ZombieTemplate:GetChildren()[math.random(1, #v161.Config.ZombieTemplate:GetChildren())]:Clone();
                            end;
                            v167:SetAttribute("ExecutionsDisabled", true);
                            v167:SetAttribute("OverrideRagdollValidation", true);
                            v167.Name = "1x1x1x1Zombie";
                            v167:SetAttribute("HitboxPriority", 0);
                            v167.PrimaryPart.Anchored = true;
                            v167.Humanoid.Health = v161.Config.ZombieHealth;
                            v167.Humanoid.EvaluateStateMachine = false;
                            v167.Parent = workspace.Map.Ingame;
                            v53("SummonZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161, v167);
                            local l_Highlight_0 = Instance.new("Highlight");
                            l_Highlight_0.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                            l_Highlight_0.FillColor = Color3.fromRGB(0, 100, 0);
                            l_Highlight_0.OutlineColor = Color3.fromRGB(0, 150, 0);
                            l_Highlight_0.FillTransparency = 0.5;
                            l_Highlight_0.OutlineTransparency = 0;
                            l_Highlight_0.Adornee = v167;
                            local l_PlayerGui_0 = v161.Player:FindFirstChild("PlayerGui");
                            if l_PlayerGui_0 then
                                local l_ZombieHighlights_0 = l_PlayerGui_0:FindFirstChild("ZombieHighlights");
                                if not l_ZombieHighlights_0 then
                                    l_ZombieHighlights_0 = Instance.new("Folder");
                                    l_ZombieHighlights_0.Name = "ZombieHighlights";
                                    l_ZombieHighlights_0.Parent = l_PlayerGui_0;
                                end;
                                l_Highlight_0.Parent = l_ZombieHighlights_0;
                            else
                                l_Highlight_0.Parent = v167;
                            end;
                            v167.AncestryChanged:Connect(function() --[[ Line: 1012 ]]
                                -- upvalues: v167 (ref), l_Highlight_0 (copy)
                                if not v167.Parent then
                                    l_Highlight_0:Destroy();
                                end;
                            end);
                            local v171 = v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionIdle, {
                                Parent = v167.PrimaryPart,
                                Looped = true,
                                Volume = 0
                            });
                            game.TweenService:Create(v171, TweenInfo.new(2.5), {
                                Volume = 0.5
                            }):Play();
                            v8:FixCharacter(v167, "Killers");
                            v8:AddHitboxes(v167, "Killers");
                            local v172 = {};
                            for v173, v174 in pairs(v161.Config.ZombieAnimations) do
                                v172[v173] = v8:LoadAnimationFromID(v167, v174);
                            end;
                            v172.Summon:Play(0);
                            v172.Idle:Play(0);
                            local l_lookAt_0 = CFrame.lookAt;
                            local l_v166_0 = v166;
                            local v177 = Vector3.new(l_PrimaryPart_0.Position.X, v166.Y, l_PrimaryPart_0.Position.Z);
                            v167:SetPrimaryPartCFrame(l_lookAt_0(l_v166_0, v177));
                            v7:Play(v161.Config.Sounds.RejuvenateTheRottenRevive, {
                                Parent = v167.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.5
                            });
                            local v178 = false;
                            v172.Summon.Stopped:Connect(function() --[[ Line: 1041 ]]
                                -- upvalues: v178 (ref)
                                v178 = true;
                            end);
                            local v179 = 0;
                            while not v178 and v167.Parent and v167.Humanoid.Health > 0 do
                                v179 = v179 + task.wait();
                            end;
                            if not v167.Parent or v167.Humanoid.Health <= 0 then
                                return;
                            else
                                l_lookAt_0 = "";
                                v167.Humanoid.Running:Connect(function(v180) --[[ Line: 1059 ]]
                                    -- upvalues: v167 (ref), v161 (ref), l_lookAt_0 (ref), v172 (copy)
                                    if v180 > 0.01 then
                                        if v167.Humanoid.WalkSpeed == v161.Config.ZombieWalkSpeed and l_lookAt_0 ~= "Walk" then
                                            v172.Walk:Play();
                                            v172.Run:Stop();
                                            return;
                                        elseif v167.Humanoid.WalkSpeed == v161.Config.ZombieSprintSpeed and l_lookAt_0 ~= "Run" then
                                            v172.Walk:Stop();
                                            v172.Run:Play();
                                            return;
                                        end;
                                    else
                                        l_lookAt_0 = "";
                                        v172.Walk:Stop();
                                        v172.Run:Stop();
                                    end;
                                end);
                                task.spawn(function() --[[ Line: 1078 ]]
                                    -- upvalues: v161 (ref), v167 (ref), v7 (ref)
                                    local l_ZombieSounds_0 = v161.Config.ZombieSounds;
                                    if l_ZombieSounds_0 then
                                        local v182 = #l_ZombieSounds_0;
                                        while v167.Parent and v167.PrimaryPart do
                                            v7:Play(l_ZombieSounds_0[math.random(1, v182)], {
                                                Parent = v167.PrimaryPart,
                                                Volume = 0.4,
                                                PlaybackSpeed = Random.new():NextNumber(0.8, 2)
                                            });
                                            task.wait(math.random(10, 25));
                                        end;
                                    end;
                                end);
                                v167.PrimaryPart.Anchored = false;
                                v167.Humanoid.EvaluateStateMachine = true;
                                task.spawn(function() --[[ Line: 1094 ]]
                                    -- upvalues: l_ReplicatedStorage_0 (ref), v167 (ref), v161 (ref), v172 (copy), v7 (ref), v11 (ref), v8 (ref), v171 (copy)
                                    local v183 = require(l_ReplicatedStorage_0.Modules.Actors);
                                    local v184 = 0;
                                    local v185 = math.random(6, 12);
                                    local v186 = nil;
                                    local v187 = nil;
                                    local v188 = require(l_ReplicatedStorage_0.Modules.SimplePath).new(v167);
                                    v167:AddTag("Ragdoll");
                                    while v167.Parent and v167.PrimaryPart and v167.Humanoid.Health > 0 do
                                        if v186 and v186.PrimaryPart and v186.Humanoid.Health > 0 and not v186:GetAttribute("Undetectable") then
                                            local l_Magnitude_4 = (v186.PrimaryPart.Position - v167.PrimaryPart.Position).Magnitude;
                                            if l_Magnitude_4 <= v161.Config.ZombieAttackRange then
                                                v172.Attack:Play();
                                                v7:Play(v161.Config.Sounds.Swing, {
                                                    Parent = v167.PrimaryPart,
                                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                                    Volume = 0.25
                                                });
                                                local l_Humanoid_5 = v186:FindFirstChild("Humanoid");
                                                if l_Humanoid_5 then
                                                    v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionHit, {
                                                        Parent = v167.PrimaryPart
                                                    });
                                                    local l_Parent_0 = l_Humanoid_5.Parent;
                                                    local v192 = v11:PlayerHasStatus(l_Parent_0, "Glitched");
                                                    for _, v194 in v161.Config.ZombieAttackEffects do
                                                        v11:ApplyStatus(l_Parent_0, table.unpack(v194));
                                                    end;
                                                    if v192 then
                                                        v8:ApplyDamage(l_Parent_0, v161.Config.ZombieAttackDamage, nil, v161.Rig);
                                                    else
                                                        l_Humanoid_5.Health = math.max(1, l_Humanoid_5.Health - v161.Config.ZombieAttackDamage);
                                                    end;
                                                    v8:RevealPlayerAuraTo(v161.Player, l_Parent_0, v161.Config.ZombieRevealTime);
                                                end;
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = nil;
                                                end;
                                                task.wait(v161.Config.ZombieAttackCooldown);
                                                continue;
                                            elseif v161.Config.ZombieLoseFocusRange <= l_Magnitude_4 then
                                                v186 = nil;
                                                v187 = nil;
                                                v188:Stop();
                                            else
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = os.clock();
                                                end;
                                                v167.Humanoid.WalkSpeed = v161.Config.ZombieSprintSpeed;
                                                v188:Run(v186.PrimaryPart.Position);
                                            end;
                                        else
                                            v186 = nil;
                                            v187 = nil;
                                            v167.Humanoid.WalkSpeed = v161.Config.ZombieWalkSpeed;
                                        end;
                                        local l_v8_ClosestPlayerFromPosition_0 = v8:GetClosestPlayerFromPosition(v167.PrimaryPart.Position, {
                                            PlayerSelection = "Survivors",
                                            MaxDistance = v161.Config.ZombieTargetRange
                                        });
                                        if l_v8_ClosestPlayerFromPosition_0 then
                                            v186 = l_v8_ClosestPlayerFromPosition_0;
                                            local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(l_v8_ClosestPlayerFromPosition_0);
                                            v187 = l_PlayerFromCharacter_0 and v183.CurrentActors[l_PlayerFromCharacter_0];
                                        end;
                                        if v185 <= v184 then
                                            v184 = 0;
                                            v185 = math.random(6, 12);
                                            v167.Humanoid:MoveTo(v167.PrimaryPart.Position + Vector3.new(math.random(-80, 80), 0, math.random(-80, 80)));
                                        end;
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                                        v184 = v184 + game["Run Service"].Heartbeat:Wait();
                                    end;
                                    if v171 and v171.Parent then
                                        game.TweenService:Create(v171, TweenInfo.new(0.8), {
                                            PlaybackSpeed = 0
                                        }):Play();
                                    end;
                                    if v188 then
                                        v188:Destroy();
                                    end;
                                end);
                                return;
                            end;
                        end);
                    end;
                end);
                task.delay(v161.Config.RejuvenateEndlag, function() --[[ Line: 1214 ]]
                    -- upvalues: v161 (copy)
                    v161.AbilitiesDisabled = false;
                end);
                task.delay(0.98, function() --[[ Line: 1219 ]]
                    -- upvalues: v15 (ref), v161 (copy), v7 (ref)
                    for _, v198 in v15 do
                        local l_FirstChild_4 = v161.Rig.Head.EyesFlare:FindFirstChild(v198);
                        if l_FirstChild_4 then
                            l_FirstChild_4.Enabled = true;
                        end;
                    end;
                    for v200 = 1, 6 do
                        v161.Rig.HumanoidRootPart["Chain" .. v200]["Chain" .. v200].Enabled = true;
                        v7:Play(v161.Config.Sounds.Chains, {
                            Parent = v161.Rig.PrimaryPart,
                            PlaybackSpeed = 0.75,
                            Volume = 0.1
                        });
                    end;
                end);
                task.delay(1.35, function() --[[ Line: 1234 ]]
                    -- upvalues: v15 (ref), v161 (copy)
                    for _, v202 in v15 do
                        local l_FirstChild_5 = v161.Rig.Head.EyesFlare:FindFirstChild(v202);
                        if l_FirstChild_5 then
                            l_FirstChild_5.Enabled = false;
                        end;
                    end;
                end);
                task.delay(1.98, function() --[[ Line: 1245 ]]
                    -- upvalues: v161 (copy)
                    v161.Rig.HumanoidRootPart["Chain" .. 1]["Chain" .. 1].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 2]["Chain" .. 2].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 3]["Chain" .. 3].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 4]["Chain" .. 4].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 5]["Chain" .. 5].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 6]["Chain" .. 6].Enabled = false;
                end);
                task.delay(2.1, function() --[[ Line: 1251 ]]

                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v161.Animations.RejuvenateTheRotten:Play(0.175);
                    v8:CreateSpeedMultiplier(v161.Player, 0.01, "RejuvenateTheRotten", v161.Config.RejuvenateEndlag, true);
                end;
                return;
            end;
        end
    }
};
v6.Created = function(_, v205) --[[ Line: 1267 ]] --[[ Name: Created ]]
    -- upvalues: v12 (copy), v53 (copy)
    if game["Run Service"]:IsServer() then
        v205.KilledLocations = {};
        local function v209(v206) --[[ Line: 1282 ]] --[[ Name: setDeathConnection ]]
            -- upvalues: v205 (copy)
            local l_Humanoid_6 = v206:FindFirstChild("Humanoid");
            local l_PrimaryPart_1 = v206.PrimaryPart;
            if l_Humanoid_6 and l_PrimaryPart_1 then
                l_Humanoid_6.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (ref), l_PrimaryPart_1 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_1.Position);
                end);
            end;
        end;
        for _, v211 in pairs(workspace.Players.Survivors:GetChildren()) do
            local l_Humanoid_7 = v211:FindFirstChild("Humanoid");
            local l_PrimaryPart_2 = v211.PrimaryPart;
            if l_Humanoid_7 and l_PrimaryPart_2 then
                l_Humanoid_7.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (copy), l_PrimaryPart_2 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_2.Position);
                end);
            end;
        end;
        local v214 = nil;
        v214 = workspace.Players.Survivors.ChildAdded:Connect(v209);
        v205.Rig.AncestryChanged:Connect(function(_, v216) --[[ Line: 1300 ]]
            -- upvalues: v214 (ref)
            if not v216 then
                v214:Disconnect();
                v214 = nil;
            end;
        end);
        if not v205.Config.HighlightDisabled then
            local l_Highlight_1 = Instance.new("Highlight");
            l_Highlight_1.DepthMode = Enum.HighlightDepthMode.Occluded;
            l_Highlight_1.Parent = v205.Rig;
            for v218, v219 in pairs(v205.Config.HighlightProperties) do
                l_Highlight_1[v218] = v219;
            end;
        end;
        v205:SetCooldownOf("UnstableEye", v205.Config.UnstableEyeCooldown / 2);
        return;
    else
        if game["Run Service"]:IsClient() then
            v12:SetConnection("Entangled", "REMOTE_EVENT", function() --[[ Line: 1319 ]]
                -- upvalues: v53 (ref), v205 (copy)
                v53("cl_Entangled", "feel my entanglement", v205);
            end);
        end;
        return;
    end;
end;
v6.OnIntroduction = function(_, v221, v222, v223) --[[ Line: 1332 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: v14 (copy), l_Debris_0 (copy), v15 (copy), v8 (copy)
    v14:SetCustomLighting(v221.Config.IntroLighting);
    local v224 = v221.Config.IntroHeadTemplate:Clone();
    v224:SetPrimaryPartCFrame(v222:WaitForChild("Right Arm").CFrame * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, 0.9, 0.1));
    v224.ArmWeld.Part0 = v222:WaitForChild("Right Arm");
    v224.Parent = workspace;
    l_Debris_0:AddItem(v224, 5);
    task.delay(0.92, function() --[[ Line: 1342 ]]
        -- upvalues: v224 (copy)
        local l_Root_0 = v224:FindFirstChild("Root");
        local v226 = l_Root_0 and l_Root_0:FindFirstChild("Blood");
        if v226 then
            v226:Emit(30);
        end;
    end);
    task.delay(0.94, function() --[[ Line: 1350 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v228 in v15 do
            local l_FirstChild_6 = v221.Rig.Head.EyesFlare:FindFirstChild(v228);
            if l_FirstChild_6 then
                l_FirstChild_6.Enabled = true;
            end;
        end;
    end);
    task.delay(0.966, function() --[[ Line: 1362 ]]
        -- upvalues: v224 (copy)
        v224.Head:Destroy();
        v224.Hair:Destroy();
    end);
    task.delay(1.2, function() --[[ Line: 1368 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v231 in v15 do
            local l_FirstChild_7 = v221.Rig.Head.EyesFlare:FindFirstChild(v231);
            if l_FirstChild_7 then
                l_FirstChild_7.Enabled = false;
            end;
        end;
    end);
    v8:CreateFOVMultiplier(game.Players.LocalPlayer, 0.6, "1x1x1x1IntroScene", v223);
    task.delay(v223, function() --[[ Line: 1383 ]]
        -- upvalues: v14 (ref)
        v14:SetAsCurrentLighting();
    end);
end;
v6.OnKill = function(v233, v234) --[[ Line: 1388 ]] --[[ Name: OnKill ]]
    -- upvalues: v13 (copy)
    if v234.Name == "Shedletsky" then
        v13:IncrementAchievementProgress(v233.Player, "1x1x1x1Hunt");
    end;
end;
v6.OnExecution = function(_, v236, v237) --[[ Line: 1394 ]] --[[ Name: OnExecution ]]
    local l_Sword_0 = v237:FindFirstChild("Sword");
    local l_Humanoid_8 = v237:FindFirstChild("Humanoid");
    local l_Head_0 = v237:FindFirstChild("Head");
    local v241 = require(game.ReplicatedStorage.Modules.Ragdolls);
    if v237.Name == "Shedletsky" then
        l_Sword_0.Transparency = 0;
        local _ = workspace:GetServerTimeNow() + 3.23;
        task.delay(3.23, function() --[[ Line: 1404 ]]
            -- upvalues: l_Humanoid_8 (copy), v241 (copy), v237 (copy), l_Head_0 (copy)
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = Vector3.new(0, 50, 0, 0),
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
                local l_ipairs_0 = ipairs;
                local v244 = v237 and v237:GetChildren() or {};
                for _, v246 in l_ipairs_0(v244) do
                    if v246:IsA("Accessory") then
                        v246:Destroy();
                    end;
                end;
                if l_Head_0 then
                    l_Head_0:Destroy();
                end;
            end;
        end);
        return;
    else
        local _ = workspace:GetServerTimeNow() + 2;
        task.delay(2, function() --[[ Line: 1423 ]]
            -- upvalues: v236 (copy), l_Humanoid_8 (copy), v241 (copy), v237 (copy)
            local l_FirstChild_8 = v236.Rig["Left Arm"]:FindFirstChild("Blood", true);
            if l_FirstChild_8 then
                l_FirstChild_8.Enabled = true;
                task.delay(0.2, function() --[[ Line: 1427 ]]
                    -- upvalues: l_FirstChild_8 (copy)
                    l_FirstChild_8.Enabled = false;
                end);
            end;
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = v236.Rig.PrimaryPart.CFrame.LookVector.Unit * 35,
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
            end;
        end);
        return;
    end;
end;
v6.OnVictory = function(_, v250, v251, v252, v253) --[[ Line: 1441 ]] --[[ Name: OnVictory ]]
    -- upvalues: v14 (copy), v8 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_LocalPlayer_0 = game.Players.LocalPlayer;
    if v250 == "Start" then
        v14:SetCustomLighting(v251.Config.OutroLighting);
        local v255 = os.clock();
        local l_OutroVFXFolder_0 = v251.Config.OutroVFXFolder;
        local _ = v251.Cache.VictoryKillerTrack;
        local l_VictoryCameraTrack_0 = v251.Cache.VictoryCameraTrack;
        local v259 = {};
        task.spawn(function() --[[ Line: 1454 ]]
            -- upvalues: l_OutroVFXFolder_0 (copy), v252 (copy), v259 (copy), l_VictoryCameraTrack_0 (copy), v8 (ref), v255 (copy), l_TweenService_0 (ref)
            local v260 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
            local l_Dummies_0 = v260:FindFirstChild("Dummies");
            if v260 and l_Dummies_0 then
                for _, v263 in ipairs(l_OutroVFXFolder_0:GetChildren()) do
                    if v263:IsA("Attachment") then
                        local l_v263_Attribute_0 = v263:GetAttribute("adornee");
                        local l_v263_Attribute_1 = v263:GetAttribute("dummyName");
                        local v266 = l_v263_Attribute_1 and v260.Dummies[l_v263_Attribute_1] or v252;
                        local v267 = v263:Clone();
                        v267.Parent = v266[l_v263_Attribute_0];
                        v259[v263.Name] = v267;
                    end;
                end;
                l_VictoryCameraTrack_0:GetMarkerReachedSignal("emit"):Connect(function(v268) --[[ Line: 1473 ]]
                    -- upvalues: v259 (ref), v8 (ref)
                    assert(v259[v268], (("No attachment called %* in VFX folder."):format(v268)));
                    v8:EmitParticles(v259[v268]);
                end);
                local v269 = os.clock() - v255;
                local l_Shockwave_0 = v260.Shockwave;
                task.delay(math.max(0.1, 1.1 - v269), function() --[[ Line: 1482 ]]
                    -- upvalues: l_TweenService_0 (ref), l_Shockwave_0 (copy), v260 (copy)
                    local v271 = l_TweenService_0:Create(l_Shockwave_0.Root, TweenInfo.new(0.4), {
                        CFrame = v260.ShockwaveHitPoint.CFrame
                    });
                    v271:Play();
                    v271.Completed:Wait();
                    local v272 = 0.02;
                    while l_Shockwave_0 and l_Shockwave_0.Parent do
                        l_Shockwave_0:PivotTo(l_Shockwave_0:GetPivot() * CFrame.new(0, 0, v272 * -70));
                        v272 = task.wait();
                    end;
                end);
            end;
        end);
        task.spawn(function() --[[ Line: 1498 ]]
            -- upvalues: l_TweenService_0 (ref)
            local v273 = game.Lighting:WaitForChild("1xCC", 5);
            if v273 then
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Saturation = 0.125
                }):Play();
                task.wait(2.8);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.2,
                    Brightness = 0.04,
                    TintColor = Color3.new(0.666667, 1, 0.717647)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0.04,
                    Saturation = 0.4,
                    TintColor = Color3.new(1, 0.309804, 0.309804)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0,
                    Saturation = 0,
                    TintColor = Color3.new(1, 1, 1)
                }):Play();
                task.wait(1.3);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.1,
                    Brightness = -0.1
                }):Play();
                task.wait(0.3);
                l_TweenService_0:Create(v273, TweenInfo.new(1.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Contrast = 0.3,
                    Brightness = 0.2,
                    Saturation = 0.3,
                    TintColor = Color3.new(0.721569, 1, 0.752941)
                }):Play();
            end;
        end);
        local l_CurrentCamera_0 = workspace.CurrentCamera;
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", true);
        l_RunService_0:BindToRenderStep("1x1x1x1Outro", 1, function() --[[ Line: 1543 ]]
            -- upvalues: l_CurrentCamera_0 (copy)
            l_CurrentCamera_0.FieldOfView = 50;
        end);
        v8:PlayDummyCutsceneAnimations(v251, v253, "Victory");
        return;
    else
        l_RunService_0:UnbindFromRenderStep("1x1x1x1Outro");
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", nil);
        v14:SetAsCurrentLighting();
        return;
    end;
end;
v6.cl_Entangled = function(v275) --[[ Line: 1556 ]] --[[ Name: cl_Entangled ]]
    -- upvalues: v8 (copy), l_Debris_0 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_v8_SettingValue_0 = v8:GetSettingValue("EpilepsyMode", game.Players.LocalPlayer);
    local function v283(v277) --[[ Line: 1559 ]] --[[ Name: generate ]]
        -- upvalues: l_v8_SettingValue_0 (copy)
        local v278 = {};
        for _ = 1, 18 do
            local v280 = Random.new();
            local v281 = v280:NextInteger(0, 1);
            local v282 = Instance.new("Frame", v277);
            v282.Size = UDim2.fromScale(v280:NextNumber() / 2 + 0.2 + (l_v8_SettingValue_0 and 0.1 or 0), v280:NextNumber() / 3 + 0.15 + (l_v8_SettingValue_0 and 0.05 or 0));
            v282.BackgroundColor3 = l_v8_SettingValue_0 and Color3.new(0, 0, 0) or Color3.new(v281 / 8, math.clamp(v281 - v280:NextNumber(0, 0.1), 0, 1), v281 / 8);
            v282.Position = UDim2.fromScale(v280:NextNumber(), v280:NextNumber());
            v282.AnchorPoint = Vector2.new(0.5, 0.5);
            v282.BorderSizePixel = 0;
            v282.ZIndex = 3;
            table.insert(v278, v282);
        end;
        return v278;
    end;
    local l_PopupsFolder_0 = v275.Config.PopupsFolder;
    local v285 = {};
    for _ = 1, v275.Config.EntanglementPopupCount do
        local l_l_PopupsFolder_0_Children_0 = l_PopupsFolder_0:GetChildren();
        local v288 = l_l_PopupsFolder_0_Children_0[math.random(1, #l_l_PopupsFolder_0_Children_0)];
        local l_ImageLabel_1 = Instance.new("ImageLabel");
        for _, v291 in ipairs({
            "Image",
            "Size",
            "BackgroundTransparency",
            "AnchorPoint",
            "ImageColor3"
        }) do
            l_ImageLabel_1[v291] = v288[v291];
        end;
        table.insert(v285, l_ImageLabel_1);
    end;
    local l_TemporaryUI_0 = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI");
    for _, v294 in pairs(v285) do
        local v295 = {};
        local v296 = math.random(120, 260) / 100;
        local v297 = TweenInfo.new(v296 - 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In);
        local v298 = math.random(90, 130) / 100;
        local v299 = UDim2.fromOffset(v294.Size.X.Offset * v298, v294.Size.Y.Offset * v298);
        v294.Name = "1x1x1x1Popup";
        v294.ImageTransparency = 1;
        v294.Selectable = false;
        v294.Size = v299;
        v294.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(math.random(-100, 100) / 300, math.random(-100, 100) / 300);
        v294:SetAttribute("OGPos", v294.Position);
        v294.Parent = l_TemporaryUI_0;
        l_Debris_0:AddItem(v294, v296);
        do
            local l_v295_0 = v295;
            task.spawn(function() --[[ Line: 1612 ]]
                -- upvalues: v294 (copy), l_TemporaryUI_0 (copy), l_v295_0 (ref), v283 (copy), l_TweenService_0 (ref), v297 (copy)
                local v301 = os.clock();
                while v294 and v294.Parent == l_TemporaryUI_0 and os.clock() - v301 < 0.15 do
                    for _, v303 in ipairs(l_v295_0) do
                        v303:Destroy();
                    end;
                    table.clear(l_v295_0);
                    l_v295_0 = v283(v294);
                    task.wait();
                end;
                v294.ImageTransparency = 0;
                l_TweenService_0:Create(v294, v297, {
                    ImageTransparency = 1
                }):Play();
                for _, v305 in ipairs(l_v295_0) do
                    v305:Destroy();
                end;
            end);
        end;
    end;
    local v306 = os.clock();
    local v312 = l_RunService_0.RenderStepped:Connect(function(_) --[[ Line: 1632 ]]
        -- upvalues: v285 (copy), v306 (copy)
        for _, v309 in pairs(v285) do
            if v309 and v309.Parent then
                local l_v309_Attribute_0 = v309:GetAttribute("OGPos");
                local v311 = os.clock() - v306;
                v309.Position = l_v309_Attribute_0 + UDim2.fromScale(math.random(-100, 100) / (10000 + v311 * 12000), math.random(-100, 100) / (10000 + v311 * 12000));
            end;
        end;
    end);
    task.delay(3, function() --[[ Line: 1642 ]]
        -- upvalues: v312 (copy)
        v312:Disconnect();
    end);
end;
return v6;
]========])
assert(game.ServerStorage.Assets.Killers["1x1x1x1"].Config.Source==[========[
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
    Speed = 8, 
    HighlightDisabled = false, 
    HighlightProperties = {
        FillColor = Color3.fromRGB(74, 74, 74), 
        OutlineColor = Color3.new(), 
        FillTransparency = 15, 
        OutlineTransparency = 0.95
    }, 
    SprintSpeed = 27, 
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
    MassInfectionCooldown = 15, 
    MassInfectionSlashDamage = 25, 
    MassInfectionSpeedMultDist = NumberRange.new(0, 40), 
    MassInfectionSpeedMult = NumberRange.new(1.1, 1.25), 
    MassInfectionSlashEffects = {
        {
            "Poisoned", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 5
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
    MassInfectionShockwaveSpeed = 100, 
    MassInfectionShockwaveLunge = 42, 
    MassInfectionShockwaveLifetime = 6, 
    MassInfectionShockwaveDamage = 30, 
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
    EntanglementCooldown = 15, 
    EntanglementSpeed = 125, 
    EntanglementLifetime = 1, 
    EntanglementDamage = 10, 
    EntanglementPullFactor = 40.92, 
    EntangelmentInFrontOffset = 2.5, 
    EntanglementMaxPullDistance = 15, 
    EntanglementEffects = {
        {
            "Glitched", 
            {
                Stackable = true, 
                Level = 1, 
                Duration = 6
            }
        }
    }, 
    EntanglementHelplessDuration = 6, 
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
                Duration = 1.25
            }
        }, 
        {
            "Blindness", 
            {
                Stackable = true, 
                Level = 3, 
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
    ZombieTargetRange = 24, 
    ZombieLoseFocusRange = 40, 
    ZombieKillSpeedLevel = 1, 
    ZombieKillSpeedDuration = 8, 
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
    Text = ("Cooldown: %*s\n"):format(v7.MassInfectionCooldown) .. ("Damage: %*\n"):format(v7.MassInfectionShockwaveDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.MassInfectionShockwaveLifetime) .. "Following a windup of 1.7s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> takes his two swords and performs a horizontal split with them, creating a sharp shockwave that deals damage to those it hits.\n" .. "Inflicts <b>Glitched I</b> and <b>Poisoned I</b> for 5s if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player with the created shockwave.\n" .. "Inflicts <b>Glitched II</b> for 5s and <b>Poisoned V</b> for 3s and deals 25 damage if <font color=\"rgb(50,225,50)\">1x1x1x1</font> hits a player up close.\n" .. ("The created shockwave deals an additional %* damage if it hits a survivor already afflicted with <b>Glitched</b>.\n"):format(v7.MassInfectionShockwaveBonusDamage) .. ("Survivors hit by the shockwave have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s\n"):format(v7.MassInfectionShockwaveAuraDuration) .. "Upon releasing the shockwave, <font color=\"rgb(50,225,50)\">1x1x1x1</font> is granted a 10% speed boost for 1s, with this boost scaling in strength depending on the distance of the closest survivor to a max of 25% when there are no survivors within 40 studs of <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "<b>It should be noted that the windup of this attack can be heard by all survivors regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.</b>\n"
};
v16 = {
    Header = "ENTANGLEMENT", 
    Quote = "\"I joined him in Crossroads, and it started raining heads saying things along the lines of \"He's coming back!\" and \"1x1x1x1 is coming for you!\" and the likes.\" - Roblox Admin", 
    Text = ("Cooldown: %*s\n"):format(v7.EntanglementCooldown) .. ("Damage: %*\n"):format(v7.EntanglementDamage) .. ("Projectile Lifetime: %*s\n"):format(v7.EntanglementLifetime) .. ("Following a windup of 0.75s, <font color=\"rgb(50,225,50)\">1x1x1x1</font> throws his two swords forwards at a speed of %* studs per second.\n"):format(v7.EntanglementSpeed) .. "Upon hitting a survivor, they will be completely unable to move for 1s and popups will appear on their screen.\n" .. "Additionally, hit survivors are slightly pulled towards <font color=\"rgb(50,225,50)\">1x1x1x1</font> and are inflicted with <b>Glitched I</b> and <b>Helpless I</b> for 6s.\n" .. "The strength of the pull is increased by 50% if <b>ENTANGLEMENT</b> hits a survivor already inflicted with <b>Glitched</b>.\n" .. ("Survivors hit by <b>ENTANGLEMENT</b> have their aura revealed to <font color=\"rgb(50,225,50)\">1x1x1x1</font> for %*s.\n"):format(v7.EntanglementAuraDuration)
};
v17 = {
    Header = "UNSTABLE EYE", 
    Quote = "<b>\"I see you.\"</b>", 
    Text = ("Cooldown: %*s\n"):format(v7.UnstableEyeCooldown) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> digs into his glaring red eye and tears at it, inflicting himself with multiple buffs & debuffs afterwards.\n" .. ("Reveals the auras of all living players to you for %*s while also applying <b>Speed II</b> for 1.25s and <b>Blindness III</b> for 7s.\n"):format(v7.UnstableEyeAuraDuration) .. "The aura reveal of this ability displays the amount of health the revealed player has upon use, starting at green for full health and scaling down to red at very low health.\n" .. "This ability is able to be heard by every survivor when used regardless of proximity to <font color=\"rgb(50,225,50)\">1x1x1x1</font>.\n" .. "This ability starts on a 12.5s cooldown at the beginning of the game.\n"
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
local v29 = "Although the zombies are loyal to <font color=\"rgb(50,225,50)\">1x1x1x1</font>, <font color=\"rgb(50,225,50)\">1x1x1x1</font> can kill them to gain <b>Speed %*</b> for %*s. However, <b>MASS INFECTION</b> will not kill them.\n";
local l_ZombieKillSpeedLevel_0 = v7.ZombieKillSpeedLevel;
v18.Text = v20 .. v21 .. v27 .. v22 .. v28 .. v24 .. v29:format(require(game.ReplicatedStorage.Modules.Util):IntToRoman(l_ZombieKillSpeedLevel_0), v7.ZombieKillSpeedDuration) .. "<font color=\"rgb(50,225,50)\">1x1x1x1</font> is unable to ressurect players that he has already resurrected with a previous use of the ability.\n" .. "This ability starts off with 0 charges and a charge is given on kill. Max of 1 charge.\n";
v6(v10, 1, v11, v12, v13, v14, v15, v26, v16, v17, v18);
v7.Information = v10;
return v7;]========])
assert(game.ServerStorage.Assets.Killers["1x1x1x1"].Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_Debris_0 = game:GetService("Debris");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local _ = game:GetService("UserInputService");
local v6 = {};
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Util);
local v9 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v10 = require(l_ReplicatedStorage_0.Modules.Projectiles);
local v11 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v12 = require(l_ReplicatedStorage_0.Modules.Network);
local v13 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v14 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v15 = {
    "Big",
    "Flames",
    "Shockwave",
    "Small :D",
    "SmokeBLACK",
    "SmokeRed"
};
local function _(v16) --[[ Line: 29 ]] --[[ Name: hasGlitched ]]
    -- upvalues: v11 (copy)
    return v11:PlayerHasStatus(v16, "Glitched");
end;
local function _(v18, v19, v20, v21, v22) --[[ Line: 34 ]] --[[ Name: pull ]]
    -- upvalues: v11 (copy), l_Debris_0 (copy)
    local l_Humanoid_0 = v18:FindFirstChild("Humanoid");
    if not l_Humanoid_0 or l_Humanoid_0.Health <= 0 or not v18.PrimaryPart then
        return;
    else
        local l_v18_Pivot_0 = v18:GetPivot();
        local l_v19_Pivot_0 = v19:GetPivot();
        local l_Magnitude_0 = (l_v18_Pivot_0.Position - l_v19_Pivot_0.Position).Magnitude;
        v21 = v21 or 2.5;
        v22 = v22 or 10;
        local v27 = nil;
        if l_Magnitude_0 <= v22 then
            v27 = l_v19_Pivot_0.Position + l_v19_Pivot_0.LookVector * v21;
        else
            local l_Unit_0 = (l_v19_Pivot_0.Position - l_v18_Pivot_0.Position).Unit;
            v27 = l_v18_Pivot_0.Position + l_Unit_0 * v22;
        end;
        local l_Unit_1 = (v27 - l_v18_Pivot_0.Position).Unit;
        local l_Magnitude_1 = (v27 - l_v18_Pivot_0.Position).Magnitude;
        local v31 = (v20 or 50) * math.clamp(l_Magnitude_1 / 10, 0.5, 2);
        if v11:PlayerHasStatus(v18, "Glitched") then
            v31 = v31 * 1.3;
        end;
        local l_Attachment_0 = Instance.new("Attachment");
        l_Attachment_0.Parent = v18.PrimaryPart;
        local l_LinearVelocity_0 = Instance.new("LinearVelocity");
        l_LinearVelocity_0.Parent = v18.PrimaryPart;
        l_LinearVelocity_0.Attachment0 = l_Attachment_0;
        l_LinearVelocity_0.MaxForce = 40000;
        l_LinearVelocity_0.VectorVelocity = l_Unit_1 * v31;
        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World;
        l_Debris_0:AddItem(l_LinearVelocity_0, 0.35);
        l_Debris_0:AddItem(l_Attachment_0, 0.35);
        task.delay(0.35, function() --[[ Line: 77 ]]
            -- upvalues: v18 (copy)
            if v18.PrimaryPart then
                v18.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
            end;
        end);
        return;
    end;
end;
local function v42(v35, v36) --[[ Line: 84 ]] --[[ Name: toggleSwords ]]
    if v35 and v35.Parent and v35:FindFirstChild("ExtraModels") then
        for v37, v38 in pairs({
            v35.ExtraModels.HaxxedSwordLeft,
            v35.ExtraModels.HaxxedSwordRight
        }) do
            local v39 = v37 == 1 and "L" or "R";
            v38.Parts[("HaxxedBlade%*2"):format(v39)].Transparency = v36 and 0 or 1;
            for _, v41 in pairs(v38.Parts[("HaxxedBlade%*"):format(v39)]:GetChildren()) do
                if v41:IsA("Beam") or v41:IsA("ParticleEmitter") then
                    v41.Enabled = v36;
                end;
            end;
        end;
    end;
end;
local function v47(v43, v44) --[[ Line: 98 ]] --[[ Name: __getShockwaveDamage ]]
    -- upvalues: v11 (copy)
    if not v43.Rig then
        return;
    else
        local l_MassInfectionShockwaveDamage_0 = v43.Config.MassInfectionShockwaveDamage;
        local v46 = v44:FindFirstChild("Humanoid") ~= nil;
        if v11:PlayerHasStatus(v44, "Glitched") and v46 then
            l_MassInfectionShockwaveDamage_0 = l_MassInfectionShockwaveDamage_0 + v43.Config.MassInfectionShockwaveBonusDamage;
        end;
        return l_MassInfectionShockwaveDamage_0;
    end;
end;
local function v53(v48, v49, v50, ...) --[[ Line: 124 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 125 ]]
        -- upvalues: v50 (copy), v48 (copy)
        if v50.Behavior[v48] then
            return v50.Behavior[v48](v50, ...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v49, v48, l_result_0)));
    end;
    return l_result_0;
end;
local function v57(v54, v55) --[[ Line: 138 ]] --[[ Name: zombieCheck ]]
    -- upvalues: v11 (copy)
    if v55.Name == "1x1x1x1Zombie" then
        local _ = v11:PlayerHasStatus(v54.Player, "Speed");
        v11:ApplyStatus(v54.Rig, "Speed", {
            Stackable = true,
            MaxLevel = 1,
            Level = v54.Config.ZombieKillSpeedLevel,
            Duration = v54.Config.ZombieKillSpeedDuration
        });
        v54:PlayVoiceline("MinionSpeed", {
            Priority = 3
        });
        return true;
    else
        return;
    end;
end;
v6.Abilities = {
    Slash = {
        LayoutOrder = 1,
        Icon = "rbxassetid://120590195585579",
        KeybindType = "MainAbility",
        Callback = function(v58) --[[ Line: 154 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v9 (copy), v57 (copy), v8 (copy), v11 (copy)
            if game["Run Service"]:IsServer() then
                v58.AbilitiesDisabled = true;
                v7:Play(v58.Config.Sounds.Swing, {
                    Parent = v58.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.25
                });
                task.delay(v58.Config.SlashWindup, function() --[[ Line: 161 ]]
                    -- upvalues: v9 (ref), v58 (copy), v57 (ref), v8 (ref), v11 (ref), v7 (ref)
                    local _ = v9:CreateHitbox(v58.Player, {
                        Size = Vector3.new(4.5, 6, 7.5, 0),
                        CFrameOffset = CFrame.new(0, 0, -1.75),
                        Damage = function(v59) --[[ Line: 165 ]] --[[ Name: Damage ]]
                            -- upvalues: v58 (ref)
                            if v59.Name == "1x1x1x1Zombie" then
                                local l_Humanoid_1 = v59:FindFirstChild("Humanoid");
                                if l_Humanoid_1 then
                                    return l_Humanoid_1.MaxHealth;
                                end;
                            end;
                            return v58.Config.SlashDamage;
                        end,
                        Time = v58.Config.SlashLinger,
                        Knockback = 2,
                        HitMultiple = false,
                        ExecuteOnKill = true,
                        Connections = {
                            Hit = function(v61, v62) --[[ Line: 182 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v58 (ref), v8 (ref), v11 (ref), v7 (ref)
                                if v61.Name == "1x1x1x1Zombie" then
                                    v57(v58, v61);
                                    return;
                                else
                                    v57(v58, v61);
                                    v8:CreateSpeedMultiplier(v61, 1.5, "HitSpeedBonus", 1.25);
                                    v11:ApplyStatus(v61, "Poisoned", {
                                        Stackable = true,
                                        Level = v58.Config.SlashPoisonLevel,
                                        Duration = v58.Config.SlashPoisonDuration
                                    });
                                    v11:ApplyStatus(v61, "Glitched", {
                                        Stackable = true,
                                        Level = v58.Config.SlashGlitchLevel,
                                        Duration = v58.Config.SlashGlitchDuration
                                    });
                                    if v62 then
                                        v7:Play(v58.Config.Sounds.Hit, {
                                            Parent = v58.Rig.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                end);
                task.delay(1, function() --[[ Line: 202 ]]
                    -- upvalues: v58 (copy)
                    v58.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v58.Animations.Slash:Play(0.175);
                end;
                return;
            end;
        end
    },
    MassInfection = {
        LayoutOrder = 2,
        Icon = "rbxassetid://112065267803856",
        KeybindType = "AltAbility1",
        Callback = function(v64) --[[ Line: 218 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v9 (copy), v57 (copy), v11 (copy), l_ReplicatedStorage_0 (copy), v47 (copy), v10 (copy), v15 (copy), l_TweenService_0 (copy), l_Debris_0 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v64.AbilitiesDisabled = true;
                v7:Play(v64.Config.Sounds.MassInfectionActivate, {
                    Parent = v64.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75,
                    RollOffMaxDistance = 50
                });
                local l_MassInfection_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection");
                if l_MassInfection_0 then
                    v8:EmitParticlesFromAttachment(l_MassInfection_0);
                end;
                task.delay(1.6, function() --[[ Line: 230 ]]
                    -- upvalues: v9 (ref), v64 (copy), v57 (ref), v8 (ref), v7 (ref), v11 (ref), l_ReplicatedStorage_0 (ref)
                    local v66 = {};
                    v9:CreateHitbox(v64.Player, {
                        Size = Vector3.new(9.5, 4, 10, 0),
                        CFrame = v64.Rig:GetPivot(),
                        CFrameOffset = CFrame.new(0, 0, -2),
                        Damage = function(v67) --[[ Line: 237 ]] --[[ Name: Damage ]]
                            -- upvalues: v64 (ref)
                            if v67.Name == "1x1x1x1Zombie" then
                                return 0;
                            else
                                return v64.Config.MassInfectionSlashDamage;
                            end;
                        end,
                        Time = 0.125,
                        Knockback = 5,
                        HitMultiple = true,
                        Connections = {
                            Hit = function(v68, _) --[[ Line: 250 ]] --[[ Name: Hit ]]
                                -- upvalues: v57 (ref), v64 (ref), v8 (ref), v7 (ref), v11 (ref), v66 (copy), l_ReplicatedStorage_0 (ref)
                                if v68.Name == "1x1x1x1Zombie" then
                                    return;
                                else
                                    v57(v64, v68);
                                    v8:CreateSpeedMultiplier(v68, 1.5, "HitSpeedBonus", 2.5);
                                    v7:Play(v64.Config.Sounds.Hit, {
                                        Parent = v68.PrimaryPart,
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                        Volume = 0.3
                                    });
                                    if v64.Config.MassInfectionShockwaveEffects then
                                        for _, v71 in v64.Config.MassInfectionShockwaveEffects do
                                            v11:ApplyStatus(v68, table.unpack(v71));
                                        end;
                                    end;
                                    v66[v68] = true;
                                    task.delay(1, function() --[[ Line: 267 ]]
                                        -- upvalues: v66 (ref), v68 (copy)
                                        v66[v68] = nil;
                                    end);
                                    if tostring(v68.Parent) == "Survivors" then
                                        require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                            Action = "Landed Mass Infection up close",
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                    return;
                                end;
                            end
                        }
                    });
                    v64._massInfectionCloseHits = v66;
                end);
                task.delay(1.7, function() --[[ Line: 288 ]]
                    -- upvalues: v64 (copy), v7 (ref), v8 (ref), v47 (ref), v57 (ref), v11 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    if v64.Rig:GetAttribute("Stunned") then
                        return;
                    else
                        local v72 = v64.Config.ShockwaveTemplate:Clone();
                        v7:Play(v64.Config.Sounds.MassInfectionProjectile, {
                            Parent = v72.PrimaryPart,
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                            Volume = 0.3,
                            Looped = true
                        });
                        local l_MassInfection1_0 = v64.Rig.HumanoidRootPart:FindFirstChild("MassInfection1");
                        if l_MassInfection1_0 then
                            v8:EmitParticlesFromAttachment(l_MassInfection1_0);
                        end;
                        local v78 = {
                            Size = Vector3.new(8.800000190734863, 5.5, 6.599999904632568, 0),
                            Damage = function(v74) --[[ Line: 301 ]] --[[ Name: Damage ]]
                                -- upvalues: v47 (ref), v64 (ref)
                                if v74.Name == "1x1x1x1Zombie" then
                                    return 0;
                                else
                                    return v47(v64, v74);
                                end;
                            end,
                            Time = v64.Config.MassInfectionShockwaveLifetime,
                            Knockback = 0.5,
                            HitMultiple = true,
                            PredictVelocity = false,
                            Connections = {
                                Hit = function(v75) --[[ Line: 315 ]] --[[ Name: Hit ]]
                                    -- upvalues: v57 (ref), v64 (ref), v8 (ref), v11 (ref), v7 (ref), l_ReplicatedStorage_0 (ref)
                                    if v75.Name == "1x1x1x1Zombie" then
                                        return;
                                    else
                                        v57(v64, v75);
                                        v8:RevealPlayerAuraTo(v64.Player, v75, v64.Config.MassInfectionShockwaveAuraDuration);
                                        if not (v64._massInfectionCloseHits and v64._massInfectionCloseHits[v75]) and v64.Config.MassInfectionSlashEffects then
                                            for _, v77 in v64.Config.MassInfectionSlashEffects do
                                                v11:ApplyStatus(v75, table.unpack(v77));
                                            end;
                                        end;
                                        v7:Play(v64.Config.Sounds.EntanglementHit, {
                                            Parent = v75.PrimaryPart,
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                            Volume = 0.25
                                        });
                                        if tostring(v75.Parent) == "Survivors" then
                                            require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v64.Player, {
                                                Action = "Landed Mass Infection hit",
                                                RewardType = "EasyKillerAction"
                                            });
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v79 = {
                            Owner = v64.Player,
                            HitboxConfig = v78,
                            Lifetime = v64.Config.MassInfectionShockwaveLifetime,
                            InitialCFrame = v64:GetPivot() * CFrame.Angles(0, 0, 0) * CFrame.new(-0.25, -0.25, -6),
                            InitialVelocity = v64:GetPivot().LookVector * v64.Config.MassInfectionShockwaveSpeed,
                            Model = v72
                        };
                        v10.new(v79):Launch();
                        return;
                    end;
                end);
                task.delay(2.75, function() --[[ Line: 364 ]]
                    -- upvalues: v64 (copy)
                    v64.AbilitiesDisabled = false;
                end);
                task.delay(0.2, function() --[[ Line: 369 ]]
                    -- upvalues: v64 (copy), v7 (ref)
                    for v80 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Chain" .. v80].Enabled = true;
                        v64.Rig.HumanoidRootPart["Chain" .. v80]["Orb" .. v80].Enabled = true;
                        v7:Play(v64.Config.Sounds.Chains, {
                            Parent = v64.Rig.PrimaryPart,
                            PlaybackSpeed = 1,
                            Volume = 0.1,
                            RollOffMaxDistance = 400
                        });
                    end;
                end);
                task.delay(1.65, function() --[[ Line: 376 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v82 in v15 do
                        local l_FirstChild_0 = v64.Rig.Head.EyesFlare:FindFirstChild(v82);
                        if l_FirstChild_0 then
                            l_FirstChild_0.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.8, function() --[[ Line: 386 ]]
                    -- upvalues: v15 (ref), v64 (copy)
                    for _, v85 in v15 do
                        local l_FirstChild_1 = v64.Rig.Head.EyesFlare:FindFirstChild(v85);
                        if l_FirstChild_1 then
                            l_FirstChild_1.Enabled = false;
                        end;
                    end;
                    for v87 = 1, 6 do
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Chain" .. v87].Enabled = false;
                        v64.Rig.HumanoidRootPart["Chain" .. v87]["Orb" .. v87].Enabled = false;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v64.Animations.MassInfection:Play(0.175, 0.9, nil);
                    v64.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local l_MassInfectionShockwaveVignette_0 = v64.Config.MassInfectionShockwaveVignette;
                    local v89 = l_MassInfectionShockwaveVignette_0 and l_MassInfectionShockwaveVignette_0:Clone();
                    local l_ImageLabel_0 = v89:FindFirstChildOfClass("ImageLabel");
                    if l_MassInfectionShockwaveVignette_0 then
                        l_ImageLabel_0.ImageTransparency = 1;
                        l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(1.42, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                            ImageTransparency = 0.81
                        }):Play();
                        l_Debris_0:AddItem(v89, 2.4);
                        v89.Parent = v64.Player.PlayerGui;
                    end;
                    local v91 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_0 = v8:CreateSpeedMultiplier(v64.Player, 1, "MassInfection", 2.4, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_0, TweenInfo.new(0.35), {
                        Value = 0.025
                    }):Play();
                    task.spawn(function() --[[ Line: 429 ]]
                        -- upvalues: v64 (copy), l_v8_SpeedMultiplier_0 (copy), l_RunService_0 (ref), v91 (copy)
                        local v93 = v64.Config.StaminaGain * 1;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_0 and l_v8_SpeedMultiplier_0.Parent do
                            if v64.Player.Character and v64.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v91.Stamina = math.clamp(v91.Stamina + v93 * l_RunService_0.Heartbeat:Wait(), v91.MinStamina, v91.StaminaCap or v91.MaxStamina);
                                v91.__staminaChangedEvent:Fire(v91.Stamina);
                            end;
                        end;
                        if v64.Player.Character then
                            v64.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                    local l_v8_FOVMultiplier_0 = v8:CreateFOVMultiplier(v64.Player, 1, "MassInfection");
                    l_Debris_0:AddItem(l_v8_FOVMultiplier_0, 2.4);
                    l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0), {
                        Value = 0.75
                    }):Play();
                    task.delay(1.7, function() --[[ Line: 471 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v8_FOVMultiplier_0 (copy), l_MassInfectionShockwaveVignette_0 (copy), l_ImageLabel_0 (copy), l_v8_SpeedMultiplier_0 (copy), v64 (copy), v8 (ref), l_Debris_0 (ref)
                        l_TweenService_0:Create(l_v8_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                        if l_MassInfectionShockwaveVignette_0 then
                            l_TweenService_0:Create(l_ImageLabel_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                ImageTransparency = 1
                            }):Play();
                        end;
                        l_v8_SpeedMultiplier_0:Destroy();
                        local l_MassInfectionSpeedMultDist_0 = v64.Config.MassInfectionSpeedMultDist;
                        local l_MassInfectionSpeedMult_0 = v64.Config.MassInfectionSpeedMult;
                        local l_Max_0 = l_MassInfectionSpeedMultDist_0.Max;
                        for _, v99 in ipairs(workspace.Players.Survivors:GetChildren()) do
                            if v8:IsAlive(v99) then
                                local l_Magnitude_2 = (v64.Rig.PrimaryPart.Position - v99.PrimaryPart.Position).Magnitude;
                                if l_Magnitude_2 < l_Max_0 then
                                    l_Max_0 = l_Magnitude_2;
                                end;
                            end;
                        end;
                        local v101 = l_MassInfectionSpeedMultDist_0.Max - l_MassInfectionSpeedMultDist_0.Min;
                        local v102 = math.clamp((l_Max_0 - l_MassInfectionSpeedMultDist_0.Min) / v101, 0, 1);
                        local v103 = l_MassInfectionSpeedMult_0.Min + math.lerp(0, l_MassInfectionSpeedMult_0.Max - l_MassInfectionSpeedMult_0.Min, v102);
                        local l_v8_SpeedMultiplier_1 = v8:CreateSpeedMultiplier(v64.Player, v103, "MassInfectionBoost", 1, true);
                        l_Debris_0:AddItem(l_v8_SpeedMultiplier_1, 1);
                    end);
                end;
                return;
            end;
        end
    },
    Entanglement = {
        LayoutOrder = 3,
        Icon = "rbxassetid://119069138923680",
        KeybindType = "AltAbility2",
        Callback = function(v105) --[[ Line: 509 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v42 (copy), v57 (copy), v11 (copy), l_Debris_0 (copy), v8 (copy), v12 (copy), l_ReplicatedStorage_0 (copy), v10 (copy), l_RunService_0 (copy)
            if game["Run Service"]:IsServer() then
                v105.AbilitiesDisabled = true;
                v7:Play(v105.Config.Sounds.EntanglementActivate, {
                    Parent = v105.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.5
                });
                v53("EntangleStart", ("%*/EntangleStart"):format(script.Parent), v105);
                task.delay(0.75, function() --[[ Line: 516 ]]
                    -- upvalues: v42 (ref), v105 (copy), v57 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref), v10 (ref)
                    v42(v105.Rig, false);
                    local function v124(v106) --[[ Line: 520 ]] --[[ Name: onEntangledHit ]]
                        -- upvalues: v57 (ref), v105 (ref), v7 (ref), v11 (ref), l_Debris_0 (ref), v8 (ref), v12 (ref), l_ReplicatedStorage_0 (ref)
                        if v106.Name == "1x1x1x1Zombie" then
                            local l_Humanoid_2 = v106:FindFirstChild("Humanoid");
                            if l_Humanoid_2 then
                                l_Humanoid_2.Health = 0;
                            end;
                            v57(v105, v106);
                            return;
                        else
                            v57(v105, v106);
                            v7:Play(v105.Config.Sounds.Hit, {
                                Parent = v106.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.25
                            });
                            if not v106 or not v106:IsA("Model") or not v106:IsDescendantOf(workspace.Players.Survivors) then
                                return;
                            else
                                local l_Humanoid_3 = v106:FindFirstChild("Humanoid");
                                if l_Humanoid_3 and l_Humanoid_3.Health > 0 and v106.PrimaryPart then
                                    local l_v106_Pivot_0 = v106:GetPivot();
                                    local l_Pivot_0 = v105.Player.Character:GetPivot();
                                    local l_Magnitude_3 = (l_v106_Pivot_0.Position - l_Pivot_0.Position).Magnitude;
                                    local v112 = v105.Config.EntangelmentInFrontOffset or 2.5;
                                    local v113 = v105.Config.EntanglementMaxPullDistance or 10;
                                    local v114 = v105.Config.EntanglementPullFactor or 50;
                                    local v115 = l_Pivot_0.Position + l_Pivot_0.LookVector * v112;
                                    local v116 = nil;
                                    if l_Magnitude_3 <= v113 then
                                        v116 = v115;
                                    else
                                        local l_Unit_2 = (l_Pivot_0.Position - l_v106_Pivot_0.Position).Unit;
                                        v116 = l_v106_Pivot_0.Position + l_Unit_2 * v113;
                                    end;
                                    if (l_Pivot_0.Position - l_v106_Pivot_0.Position).Magnitude < (v116 - l_v106_Pivot_0.Position).Magnitude then
                                        v116 = v115;
                                    end;
                                    local l_Unit_3 = (v116 - l_v106_Pivot_0.Position).Unit;
                                    local v119 = v114 * math.clamp((v116 - l_v106_Pivot_0.Position).Magnitude / 10, 0.5, 2);
                                    if v11:PlayerHasStatus(v106, "Glitched") then
                                        v119 = v119 * 1.3;
                                    end;
                                    local l_Attachment_1 = Instance.new("Attachment");
                                    l_Attachment_1.Parent = v106.PrimaryPart;
                                    local l_LinearVelocity_1 = Instance.new("LinearVelocity");
                                    l_LinearVelocity_1.Parent = v106.PrimaryPart;
                                    l_LinearVelocity_1.Attachment0 = l_Attachment_1;
                                    l_LinearVelocity_1.MaxForce = 40000;
                                    l_LinearVelocity_1.VectorVelocity = l_Unit_3 * v119;
                                    l_LinearVelocity_1.RelativeTo = Enum.ActuatorRelativeTo.World;
                                    l_Debris_0:AddItem(l_LinearVelocity_1, 0.35);
                                    l_Debris_0:AddItem(l_Attachment_1, 0.35);
                                    task.delay(0.35, function() --[[ Line: 592 ]]
                                        -- upvalues: v106 (copy)
                                        if v106.PrimaryPart then
                                            v106.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                        end;
                                    end);
                                end;
                                v8:RevealPlayerAuraTo(v105.Player, v106, v105.Config.EntanglementAuraDuration);
                                for _, v123 in v105.Config.EntanglementEffects do
                                    v11:ApplyStatus(v106, table.unpack(v123));
                                end;
                                v106:SetAttribute("Entangled", true);
                                v11:ApplyStatus(v106, "Helpless", {
                                    Level = 1,
                                    Duration = v105.Config.EntanglementHelplessDuration
                                });
                                v11:ApplyStatus(v106, "Slowness", {
                                    Level = 10,
                                    Duration = 1
                                });
                                v12:FireClientConnection(game.Players:GetPlayerFromCharacter(v106), "Entangled", "REMOTE_EVENT");
                                if tostring(v106.Parent) == "Survivors" then
                                    require(l_ReplicatedStorage_0.Modules.Actors):IncrementActorStats(v105.Player, {
                                        Action = "Landed Entanglement hit",
                                        RewardType = "RegularKillerAction"
                                    });
                                end;
                                return;
                            end;
                        end;
                    end;
                    local v125 = {
                        Size = Vector3.new(4.5, 1.75, 5, 0),
                        Damage = v105.Config.EntanglementDamage,
                        Time = v105.Config.EntanglementLifetime,
                        Knockback = 0.5,
                        HitMultiple = true,
                        PredictVelocity = false,
                        Connections = {
                            Hit = v124
                        }
                    };
                    local v126 = v105.Config.SwordsTemplate:Clone();
                    v7:Play(v105.Config.Sounds.EntanglementProjectile, {
                        Parent = v126.PrimaryPart,
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                        Volume = 0.25,
                        Looped = true,
                        RollOffMaxDistance = 40
                    });
                    local v127 = {
                        Owner = v105.Player,
                        HitboxConfig = v125,
                        Lifetime = v105.Config.EntanglementLifetime,
                        InitialCFrame = v105:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 6),
                        InitialVelocity = v105:GetPivot().LookVector * v105.Config.EntanglementSpeed,
                        Model = v126
                    };
                    v10.new(v127):Launch();
                end);
                task.delay(1.5, function() --[[ Line: 653 ]]
                    -- upvalues: v105 (copy), v42 (ref)
                    v105.AbilitiesDisabled = false;
                    v42(v105.Rig, true);
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v105.Animations.Entanglement:Play(0.175, 0.9, nil);
                    v105.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v128 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    local l_v8_SpeedMultiplier_2 = v8:CreateSpeedMultiplier(v105.Player, 1, "Entanglement", 1.3, true);
                    game.TweenService:Create(l_v8_SpeedMultiplier_2, TweenInfo.new(0.45), {
                        Value = 0.1
                    }):Play();
                    task.spawn(function() --[[ Line: 674 ]]
                        -- upvalues: v105 (copy), l_v8_SpeedMultiplier_2 (copy), l_RunService_0 (ref), v128 (copy)
                        local v130 = os.clock();
                        local l_StaminaGain_0 = v105.Config.StaminaGain;
                        task.wait(0.2);
                        while l_v8_SpeedMultiplier_2 and l_v8_SpeedMultiplier_2.Parent and os.clock() - v130 < 1.1 do
                            if v105.Player.Character and v105.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                l_RunService_0.Heartbeat:Wait();
                            else
                                v128.Stamina = math.clamp(v128.Stamina + l_StaminaGain_0 * l_RunService_0.Heartbeat:Wait(), v128.MinStamina, v128.StaminaCap or v128.MaxStamina);
                                v128.__staminaChangedEvent:Fire(v128.Stamina);
                            end;
                        end;
                        if v105.Player.Character then
                            v105.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                        end;
                    end);
                end;
                return;
            end;
        end
    },
    UnstableEye = {
        LayoutOrder = 4,
        Icon = "rbxassetid://135373963092918",
        KeybindType = "AltAbility3",
        Callback = function(v132) --[[ Line: 721 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v8 (copy), v11 (copy), v15 (copy), l_ReplicatedStorage_0 (copy), l_RunService_0 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
            if game["Run Service"]:IsServer() then
                v132.AbilitiesDisabled = true;
                v7:Play(v132.Config.Sounds.UnstableEyeActivate, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.6,
                    RollOffMaxDistance = 400
                });
                v7:Play(v132.Config.Sounds.UnstableEyeMode, {
                    Parent = v132.Rig.PrimaryPart,
                    PlaybackSpeed = 1.25,
                    Volume = 0.25
                });
                task.delay(0.9, function() --[[ Line: 729 ]]
                    -- upvalues: v132 (copy), v8 (ref), v11 (ref)
                    local l_Unstable_0 = v132.Rig.HumanoidRootPart:FindFirstChild("Unstable");
                    if l_Unstable_0 then
                        v8:EmitParticlesFromAttachment(l_Unstable_0);
                    end;
                    for _, v135 in v132.Config.UnstableEyeEffects do
                        v11:ApplyStatus(v132.Player, table.unpack(v135));
                    end;
                end);
                task.delay(1.5, function() --[[ Line: 741 ]]
                    -- upvalues: v132 (copy)
                    v132.AbilitiesDisabled = false;
                end);
                task.delay(0.9, function() --[[ Line: 746 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v137 in v15 do
                        local l_FirstChild_2 = v132.Rig.Head.EyesFlare:FindFirstChild(v137);
                        if l_FirstChild_2 then
                            l_FirstChild_2.Enabled = true;
                        end;
                    end;
                end);
                task.delay(1.1, function() --[[ Line: 756 ]]
                    -- upvalues: v15 (ref), v132 (copy)
                    for _, v140 in v15 do
                        local l_FirstChild_3 = v132.Rig.Head.EyesFlare:FindFirstChild(v140);
                        if l_FirstChild_3 then
                            l_FirstChild_3.Enabled = false;
                        end;
                    end;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v132.Animations.UnstableEye:Play(0.175);
                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", true);
                    local v142 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
                    if v132.__currentMultiplier then
                        v132.__currentMultiplier:Destroy();
                        v132.__currentMultiplier = nil;
                    end;
                    local l_v8_SpeedMultiplier_3 = v8:CreateSpeedMultiplier(v132.Player, 1, "UnstableEye", 1, true);
                    v132.__currentMultiplier = l_v8_SpeedMultiplier_3;
                    local v144 = nil;
                    do
                        local l_v144_0 = v144;
                        l_v144_0 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 790 ]]
                            -- upvalues: l_v8_SpeedMultiplier_3 (copy), l_v144_0 (ref), v132 (copy), v142 (copy), l_TweenService_0 (ref)
                            if not l_v8_SpeedMultiplier_3 or not l_v8_SpeedMultiplier_3.Parent then
                                if l_v144_0 then
                                    l_v144_0:Disconnect();
                                    l_v144_0 = nil;
                                end;
                                if v132.Player.Character then
                                    v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                                end;
                                return;
                            elseif v142.IsSprinting then
                                local v146 = v132.Config.Speed / v132.Config.SprintSpeed;
                                l_TweenService_0:Create(l_v8_SpeedMultiplier_3, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Value = v146
                                }):Play();
                                return;
                            else
                                l_v8_SpeedMultiplier_3.Value = 1;
                                return;
                            end;
                        end);
                        task.delay(1, function() --[[ Line: 814 ]]
                            -- upvalues: l_v144_0 (ref), v132 (copy)
                            if l_v144_0 then
                                l_v144_0:Disconnect();
                                l_v144_0 = nil;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        task.spawn(function() --[[ Line: 827 ]]
                            -- upvalues: v132 (copy), l_v8_SpeedMultiplier_3 (copy), l_RunService_0 (ref), v142 (copy)
                            local v147 = v132.Config.StaminaGain * 1.05;
                            task.wait(0.2);
                            while l_v8_SpeedMultiplier_3 and l_v8_SpeedMultiplier_3.Parent do
                                if v132.Player.Character and v132.Player.Character:GetAttribute("StaminaPenaltyActive") then
                                    l_RunService_0.Heartbeat:Wait();
                                else
                                    v142.Stamina = math.clamp(v142.Stamina + v147 * l_RunService_0.Heartbeat:Wait(), v142.MinStamina, v142.StaminaCap or v142.MaxStamina);
                                    v142.__staminaChangedEvent:Fire(v142.Stamina);
                                end;
                            end;
                            if v132.Player.Character then
                                v132.Player.Character:SetAttribute("AbilityStaminaOverride", nil);
                            end;
                        end);
                        local l_UnstableEyeVignette_0 = v132.Config.UnstableEyeVignette;
                        local v149 = l_UnstableEyeVignette_0 and l_UnstableEyeVignette_0:Clone();
                        local v150 = v149 and v149:FindFirstChildOfClass("ImageLabel");
                        if l_UnstableEyeVignette_0 and v149 and v150 then
                            v150.ImageTransparency = 1;
                            l_Debris_0:AddItem(v149, 3);
                            v149.Parent = v132.Player.PlayerGui;
                        end;
                        local l_v8_FOVMultiplier_1 = v8:CreateFOVMultiplier(v132.Player, 1, "UnstableEye");
                        l_Debris_0:AddItem(l_v8_FOVMultiplier_1, 1.5);
                        l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = 0.9
                        }):Play();
                        task.delay(0.85, function() --[[ Line: 883 ]]
                            -- upvalues: l_v8_FOVMultiplier_1 (copy), v150 (copy), l_TweenService_0 (ref)
                            l_v8_FOVMultiplier_1.Value = 0.86;
                            if v150 then
                                v150.ImageTransparency = 0.3;
                                l_TweenService_0:Create(v150, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                    ImageTransparency = 1
                                }):Play();
                            end;
                            l_TweenService_0:Create(l_v8_FOVMultiplier_1, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                                Value = 1
                            }):Play();
                        end);
                        task.delay(0.9, function() --[[ Line: 914 ]]
                            -- upvalues: v8 (ref), v132 (copy)
                            for _, v153 in pairs(workspace.Players.Survivors:GetChildren()) do
                                local l_Humanoid_4 = v153:FindFirstChild("Humanoid");
                                if l_Humanoid_4 then
                                    for _, v156 in pairs(v153:GetDescendants()) do
                                        if v156:IsA("Highlight") and v156.Name == "PlayerAura" then
                                            v156:Destroy();
                                        end;
                                    end;
                                    local v157 = l_Humanoid_4.Health / l_Humanoid_4.MaxHealth;
                                    local v158 = Color3.fromHSV(v157 / 3, 0.6, 1);
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration, v158);
                                else
                                    for _, v160 in pairs(v153:GetDescendants()) do
                                        if v160:IsA("Highlight") and v160.Name == "PlayerAura" then
                                            v160:Destroy();
                                        end;
                                    end;
                                    v8:RevealPlayerAura(v153, v132.Config.UnstableEyeAuraDuration);
                                end;
                            end;
                        end);
                    end;
                end;
                return;
            end;
        end
    },
    RejuvenateTheRotten = {
        LayoutOrder = 5,
        Icon = "rbxassetid://102037518703784",
        KeybindType = "AltAbility4",
        Charges = 0,
        Callback = function(v161) --[[ Line: 951 ]] --[[ Name: Callback ]]
            -- upvalues: v7 (copy), v53 (copy), v8 (copy), l_ReplicatedStorage_0 (copy), v11 (copy), v15 (copy)
            if game["Run Service"]:IsServer() then
                v161.AbilitiesDisabled = true;
                v7:Play(v161.Config.Sounds.RejuvenateTheRottenActivate, {
                    Parent = v161.Rig.PrimaryPart,
                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                    Volume = 0.75
                });
                task.delay(1, function() --[[ Line: 960 ]]
                    -- upvalues: v161 (copy), v53 (ref), v7 (ref), v8 (ref), l_ReplicatedStorage_0 (ref), v11 (ref)
                    local l_PrimaryPart_0 = v161.Rig.PrimaryPart;
                    local l_pairs_0 = pairs;
                    local v164 = v161.KilledLocations or {};
                    for v165, v166 in l_pairs_0(v164) do
                        v161.KilledLocations[v165] = nil;
                        task.spawn(function() --[[ Line: 965 ]]
                            -- upvalues: v161 (ref), v53 (ref), v7 (ref), v8 (ref), v166 (copy), l_PrimaryPart_0 (copy), l_ReplicatedStorage_0 (ref), v11 (ref)
                            local v167 = nil;
                            if v161.Behavior.GetZombie then
                                v167 = v53("GetZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161);
                            end;
                            if not v167 or not v161.Behavior.GetZombie then
                                v167 = v161.Config.ZombieTemplate:IsA("Model") and v161.Config.ZombieTemplate:Clone() or v161.Config.ZombieTemplate:GetChildren()[math.random(1, #v161.Config.ZombieTemplate:GetChildren())]:Clone();
                            end;
                            v167:SetAttribute("ExecutionsDisabled", true);
                            v167:SetAttribute("OverrideRagdollValidation", true);
                            v167.Name = "1x1x1x1Zombie";
                            v167:SetAttribute("HitboxPriority", 0);
                            v167.PrimaryPart.Anchored = true;
                            v167.Humanoid.Health = v161.Config.ZombieHealth;
                            v167.Humanoid.EvaluateStateMachine = false;
                            v167.Parent = workspace.Map.Ingame;
                            v53("SummonZombie", ("%*/Abilities/RejuvenateTheRotten"):format(script.Parent), v161, v167);
                            local l_Highlight_0 = Instance.new("Highlight");
                            l_Highlight_0.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                            l_Highlight_0.FillColor = Color3.fromRGB(0, 100, 0);
                            l_Highlight_0.OutlineColor = Color3.fromRGB(0, 150, 0);
                            l_Highlight_0.FillTransparency = 0.5;
                            l_Highlight_0.OutlineTransparency = 0;
                            l_Highlight_0.Adornee = v167;
                            local l_PlayerGui_0 = v161.Player:FindFirstChild("PlayerGui");
                            if l_PlayerGui_0 then
                                local l_ZombieHighlights_0 = l_PlayerGui_0:FindFirstChild("ZombieHighlights");
                                if not l_ZombieHighlights_0 then
                                    l_ZombieHighlights_0 = Instance.new("Folder");
                                    l_ZombieHighlights_0.Name = "ZombieHighlights";
                                    l_ZombieHighlights_0.Parent = l_PlayerGui_0;
                                end;
                                l_Highlight_0.Parent = l_ZombieHighlights_0;
                            else
                                l_Highlight_0.Parent = v167;
                            end;
                            v167.AncestryChanged:Connect(function() --[[ Line: 1012 ]]
                                -- upvalues: v167 (ref), l_Highlight_0 (copy)
                                if not v167.Parent then
                                    l_Highlight_0:Destroy();
                                end;
                            end);
                            local v171 = v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionIdle, {
                                Parent = v167.PrimaryPart,
                                Looped = true,
                                Volume = 0
                            });
                            game.TweenService:Create(v171, TweenInfo.new(2.5), {
                                Volume = 0.5
                            }):Play();
                            v8:FixCharacter(v167, "Killers");
                            v8:AddHitboxes(v167, "Killers");
                            local v172 = {};
                            for v173, v174 in pairs(v161.Config.ZombieAnimations) do
                                v172[v173] = v8:LoadAnimationFromID(v167, v174);
                            end;
                            v172.Summon:Play(0);
                            v172.Idle:Play(0);
                            local l_lookAt_0 = CFrame.lookAt;
                            local l_v166_0 = v166;
                            local v177 = Vector3.new(l_PrimaryPart_0.Position.X, v166.Y, l_PrimaryPart_0.Position.Z);
                            v167:SetPrimaryPartCFrame(l_lookAt_0(l_v166_0, v177));
                            v7:Play(v161.Config.Sounds.RejuvenateTheRottenRevive, {
                                Parent = v167.PrimaryPart,
                                PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                Volume = 0.5
                            });
                            local v178 = false;
                            v172.Summon.Stopped:Connect(function() --[[ Line: 1041 ]]
                                -- upvalues: v178 (ref)
                                v178 = true;
                            end);
                            local v179 = 0;
                            while not v178 and v167.Parent and v167.Humanoid.Health > 0 do
                                v179 = v179 + task.wait();
                            end;
                            if not v167.Parent or v167.Humanoid.Health <= 0 then
                                return;
                            else
                                l_lookAt_0 = "";
                                v167.Humanoid.Running:Connect(function(v180) --[[ Line: 1059 ]]
                                    -- upvalues: v167 (ref), v161 (ref), l_lookAt_0 (ref), v172 (copy)
                                    if v180 > 0.01 then
                                        if v167.Humanoid.WalkSpeed == v161.Config.ZombieWalkSpeed and l_lookAt_0 ~= "Walk" then
                                            v172.Walk:Play();
                                            v172.Run:Stop();
                                            return;
                                        elseif v167.Humanoid.WalkSpeed == v161.Config.ZombieSprintSpeed and l_lookAt_0 ~= "Run" then
                                            v172.Walk:Stop();
                                            v172.Run:Play();
                                            return;
                                        end;
                                    else
                                        l_lookAt_0 = "";
                                        v172.Walk:Stop();
                                        v172.Run:Stop();
                                    end;
                                end);
                                task.spawn(function() --[[ Line: 1078 ]]
                                    -- upvalues: v161 (ref), v167 (ref), v7 (ref)
                                    local l_ZombieSounds_0 = v161.Config.ZombieSounds;
                                    if l_ZombieSounds_0 then
                                        local v182 = #l_ZombieSounds_0;
                                        while v167.Parent and v167.PrimaryPart do
                                            v7:Play(l_ZombieSounds_0[math.random(1, v182)], {
                                                Parent = v167.PrimaryPart,
                                                Volume = 0.4,
                                                PlaybackSpeed = Random.new():NextNumber(0.8, 2)
                                            });
                                            task.wait(math.random(10, 25));
                                        end;
                                    end;
                                end);
                                v167.PrimaryPart.Anchored = false;
                                v167.Humanoid.EvaluateStateMachine = true;
                                task.spawn(function() --[[ Line: 1094 ]]
                                    -- upvalues: l_ReplicatedStorage_0 (ref), v167 (ref), v161 (ref), v172 (copy), v7 (ref), v11 (ref), v8 (ref), v171 (copy)
                                    local v183 = require(l_ReplicatedStorage_0.Modules.Actors);
                                    local v184 = 0;
                                    local v185 = math.random(6, 12);
                                    local v186 = nil;
                                    local v187 = nil;
                                    local v188 = require(l_ReplicatedStorage_0.Modules.SimplePath).new(v167);
                                    v167:AddTag("Ragdoll");
                                    while v167.Parent and v167.PrimaryPart and v167.Humanoid.Health > 0 do
                                        if v186 and v186.PrimaryPart and v186.Humanoid.Health > 0 and not v186:GetAttribute("Undetectable") then
                                            local l_Magnitude_4 = (v186.PrimaryPart.Position - v167.PrimaryPart.Position).Magnitude;
                                            if l_Magnitude_4 <= v161.Config.ZombieAttackRange then
                                                v172.Attack:Play();
                                                v7:Play(v161.Config.Sounds.Swing, {
                                                    Parent = v167.PrimaryPart,
                                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025),
                                                    Volume = 0.25
                                                });
                                                local l_Humanoid_5 = v186:FindFirstChild("Humanoid");
                                                if l_Humanoid_5 then
                                                    v7:Play(v161.Config.Sounds.RejuvenateTheRottenMinionHit, {
                                                        Parent = v167.PrimaryPart
                                                    });
                                                    local l_Parent_0 = l_Humanoid_5.Parent;
                                                    local v192 = v11:PlayerHasStatus(l_Parent_0, "Glitched");
                                                    for _, v194 in v161.Config.ZombieAttackEffects do
                                                        v11:ApplyStatus(l_Parent_0, table.unpack(v194));
                                                    end;
                                                    if v192 then
                                                        v8:ApplyDamage(l_Parent_0, v161.Config.ZombieAttackDamage, nil, v161.Rig);
                                                    else
                                                        l_Humanoid_5.Health = math.max(1, l_Humanoid_5.Health - v161.Config.ZombieAttackDamage);
                                                    end;
                                                    v8:RevealPlayerAuraTo(v161.Player, l_Parent_0, v161.Config.ZombieRevealTime);
                                                end;
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = nil;
                                                end;
                                                task.wait(v161.Config.ZombieAttackCooldown);
                                                continue;
                                            elseif v161.Config.ZombieLoseFocusRange <= l_Magnitude_4 then
                                                v186 = nil;
                                                v187 = nil;
                                                v188:Stop();
                                            else
                                                if v187 and v187.Behavior then
                                                    v187.Behavior.AILastSeen = os.clock();
                                                end;
                                                v167.Humanoid.WalkSpeed = v161.Config.ZombieSprintSpeed;
                                                v188:Run(v186.PrimaryPart.Position);
                                            end;
                                        else
                                            v186 = nil;
                                            v187 = nil;
                                            v167.Humanoid.WalkSpeed = v161.Config.ZombieWalkSpeed;
                                        end;
                                        local l_v8_ClosestPlayerFromPosition_0 = v8:GetClosestPlayerFromPosition(v167.PrimaryPart.Position, {
                                            PlayerSelection = "Survivors",
                                            MaxDistance = v161.Config.ZombieTargetRange
                                        });
                                        if l_v8_ClosestPlayerFromPosition_0 then
                                            v186 = l_v8_ClosestPlayerFromPosition_0;
                                            local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(l_v8_ClosestPlayerFromPosition_0);
                                            v187 = l_PlayerFromCharacter_0 and v183.CurrentActors[l_PlayerFromCharacter_0];
                                        end;
                                        if v185 <= v184 then
                                            v184 = 0;
                                            v185 = math.random(6, 12);
                                            v167.Humanoid:MoveTo(v167.PrimaryPart.Position + Vector3.new(math.random(-80, 80), 0, math.random(-80, 80)));
                                        end;
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false);
                                        v167.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false);
                                        v184 = v184 + game["Run Service"].Heartbeat:Wait();
                                    end;
                                    if v171 and v171.Parent then
                                        game.TweenService:Create(v171, TweenInfo.new(0.8), {
                                            PlaybackSpeed = 0
                                        }):Play();
                                    end;
                                    if v188 then
                                        v188:Destroy();
                                    end;
                                end);
                                return;
                            end;
                        end);
                    end;
                end);
                task.delay(v161.Config.RejuvenateEndlag, function() --[[ Line: 1214 ]]
                    -- upvalues: v161 (copy)
                    v161.AbilitiesDisabled = false;
                end);
                task.delay(0.98, function() --[[ Line: 1219 ]]
                    -- upvalues: v15 (ref), v161 (copy), v7 (ref)
                    for _, v198 in v15 do
                        local l_FirstChild_4 = v161.Rig.Head.EyesFlare:FindFirstChild(v198);
                        if l_FirstChild_4 then
                            l_FirstChild_4.Enabled = true;
                        end;
                    end;
                    for v200 = 1, 6 do
                        v161.Rig.HumanoidRootPart["Chain" .. v200]["Chain" .. v200].Enabled = true;
                        v7:Play(v161.Config.Sounds.Chains, {
                            Parent = v161.Rig.PrimaryPart,
                            PlaybackSpeed = 0.75,
                            Volume = 0.1
                        });
                    end;
                end);
                task.delay(1.35, function() --[[ Line: 1234 ]]
                    -- upvalues: v15 (ref), v161 (copy)
                    for _, v202 in v15 do
                        local l_FirstChild_5 = v161.Rig.Head.EyesFlare:FindFirstChild(v202);
                        if l_FirstChild_5 then
                            l_FirstChild_5.Enabled = false;
                        end;
                    end;
                end);
                task.delay(1.98, function() --[[ Line: 1245 ]]
                    -- upvalues: v161 (copy)
                    v161.Rig.HumanoidRootPart["Chain" .. 1]["Chain" .. 1].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 2]["Chain" .. 2].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 3]["Chain" .. 3].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 4]["Chain" .. 4].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 5]["Chain" .. 5].Enabled = false;
                    v161.Rig.HumanoidRootPart["Chain" .. 6]["Chain" .. 6].Enabled = false;
                end);
                task.delay(2.1, function() --[[ Line: 1251 ]]

                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v161.Animations.RejuvenateTheRotten:Play(0.175);
                    v8:CreateSpeedMultiplier(v161.Player, 0.01, "RejuvenateTheRotten", v161.Config.RejuvenateEndlag, true);
                end;
                return;
            end;
        end
    }
};
v6.Created = function(_, v205) --[[ Line: 1267 ]] --[[ Name: Created ]]
    -- upvalues: v12 (copy), v53 (copy)
    if game["Run Service"]:IsServer() then
        v205.KilledLocations = {};
        local function v209(v206) --[[ Line: 1282 ]] --[[ Name: setDeathConnection ]]
            -- upvalues: v205 (copy)
            local l_Humanoid_6 = v206:FindFirstChild("Humanoid");
            local l_PrimaryPart_1 = v206.PrimaryPart;
            if l_Humanoid_6 and l_PrimaryPart_1 then
                l_Humanoid_6.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (ref), l_PrimaryPart_1 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_1.Position);
                end);
            end;
        end;
        for _, v211 in pairs(workspace.Players.Survivors:GetChildren()) do
            local l_Humanoid_7 = v211:FindFirstChild("Humanoid");
            local l_PrimaryPart_2 = v211.PrimaryPart;
            if l_Humanoid_7 and l_PrimaryPart_2 then
                l_Humanoid_7.Died:Once(function() --[[ Line: 1286 ]]
                    -- upvalues: v205 (copy), l_PrimaryPart_2 (copy)
                    v205:IncrementCharges("RejuvenateTheRotten", 1, 1);
                    table.insert(v205.KilledLocations, l_PrimaryPart_2.Position);
                end);
            end;
        end;
        local v214 = nil;
        v214 = workspace.Players.Survivors.ChildAdded:Connect(v209);
        v205.Rig.AncestryChanged:Connect(function(_, v216) --[[ Line: 1300 ]]
            -- upvalues: v214 (ref)
            if not v216 then
                v214:Disconnect();
                v214 = nil;
            end;
        end);
        if not v205.Config.HighlightDisabled then
            local l_Highlight_1 = Instance.new("Highlight");
            l_Highlight_1.DepthMode = Enum.HighlightDepthMode.Occluded;
            l_Highlight_1.Parent = v205.Rig;
            for v218, v219 in pairs(v205.Config.HighlightProperties) do
                l_Highlight_1[v218] = v219;
            end;
        end;
        v205:SetCooldownOf("UnstableEye", v205.Config.UnstableEyeCooldown / 2);
        return;
    else
        if game["Run Service"]:IsClient() then
            v12:SetConnection("Entangled", "REMOTE_EVENT", function() --[[ Line: 1319 ]]
                -- upvalues: v53 (ref), v205 (copy)
                v53("cl_Entangled", "feel my entanglement", v205);
            end);
        end;
        return;
    end;
end;
v6.OnIntroduction = function(_, v221, v222, v223) --[[ Line: 1332 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: v14 (copy), l_Debris_0 (copy), v15 (copy), v8 (copy)
    v14:SetCustomLighting(v221.Config.IntroLighting);
    local v224 = v221.Config.IntroHeadTemplate:Clone();
    v224:SetPrimaryPartCFrame(v222:WaitForChild("Right Arm").CFrame * CFrame.Angles(0, 0, 3.141592653589793) * CFrame.new(0, 0.9, 0.1));
    v224.ArmWeld.Part0 = v222:WaitForChild("Right Arm");
    v224.Parent = workspace;
    l_Debris_0:AddItem(v224, 5);
    task.delay(0.92, function() --[[ Line: 1342 ]]
        -- upvalues: v224 (copy)
        local l_Root_0 = v224:FindFirstChild("Root");
        local v226 = l_Root_0 and l_Root_0:FindFirstChild("Blood");
        if v226 then
            v226:Emit(30);
        end;
    end);
    task.delay(0.94, function() --[[ Line: 1350 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v228 in v15 do
            local l_FirstChild_6 = v221.Rig.Head.EyesFlare:FindFirstChild(v228);
            if l_FirstChild_6 then
                l_FirstChild_6.Enabled = true;
            end;
        end;
    end);
    task.delay(0.966, function() --[[ Line: 1362 ]]
        -- upvalues: v224 (copy)
        v224.Head:Destroy();
        v224.Hair:Destroy();
    end);
    task.delay(1.2, function() --[[ Line: 1368 ]]
        -- upvalues: v15 (ref), v221 (copy)
        for _, v231 in v15 do
            local l_FirstChild_7 = v221.Rig.Head.EyesFlare:FindFirstChild(v231);
            if l_FirstChild_7 then
                l_FirstChild_7.Enabled = false;
            end;
        end;
    end);
    v8:CreateFOVMultiplier(game.Players.LocalPlayer, 0.6, "1x1x1x1IntroScene", v223);
    task.delay(v223, function() --[[ Line: 1383 ]]
        -- upvalues: v14 (ref)
        v14:SetAsCurrentLighting();
    end);
end;
v6.OnKill = function(v233, v234) --[[ Line: 1388 ]] --[[ Name: OnKill ]]
    -- upvalues: v13 (copy)
    if v234.Name == "Shedletsky" then
        v13:IncrementAchievementProgress(v233.Player, "1x1x1x1Hunt");
    end;
end;
v6.OnExecution = function(_, v236, v237) --[[ Line: 1394 ]] --[[ Name: OnExecution ]]
    local l_Sword_0 = v237:FindFirstChild("Sword");
    local l_Humanoid_8 = v237:FindFirstChild("Humanoid");
    local l_Head_0 = v237:FindFirstChild("Head");
    local v241 = require(game.ReplicatedStorage.Modules.Ragdolls);
    if v237.Name == "Shedletsky" then
        l_Sword_0.Transparency = 0;
        local _ = workspace:GetServerTimeNow() + 3.23;
        task.delay(3.23, function() --[[ Line: 1404 ]]
            -- upvalues: l_Humanoid_8 (copy), v241 (copy), v237 (copy), l_Head_0 (copy)
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = Vector3.new(0, 50, 0, 0),
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
                local l_ipairs_0 = ipairs;
                local v244 = v237 and v237:GetChildren() or {};
                for _, v246 in l_ipairs_0(v244) do
                    if v246:IsA("Accessory") then
                        v246:Destroy();
                    end;
                end;
                if l_Head_0 then
                    l_Head_0:Destroy();
                end;
            end;
        end);
        return;
    else
        local _ = workspace:GetServerTimeNow() + 2;
        task.delay(2, function() --[[ Line: 1423 ]]
            -- upvalues: v236 (copy), l_Humanoid_8 (copy), v241 (copy), v237 (copy)
            local l_FirstChild_8 = v236.Rig["Left Arm"]:FindFirstChild("Blood", true);
            if l_FirstChild_8 then
                l_FirstChild_8.Enabled = true;
                task.delay(0.2, function() --[[ Line: 1427 ]]
                    -- upvalues: l_FirstChild_8 (copy)
                    l_FirstChild_8.Enabled = false;
                end);
            end;
            if l_Humanoid_8 then
                v241.AddProfile(v237, {
                    Velocity = v236.Rig.PrimaryPart.CFrame.LookVector.Unit * 35,
                    KillEffects = {
                        HeadSquash = true
                    }
                });
                l_Humanoid_8.Health = 0;
            end;
        end);
        return;
    end;
end;
v6.OnVictory = function(_, v250, v251, v252, v253) --[[ Line: 1441 ]] --[[ Name: OnVictory ]]
    -- upvalues: v14 (copy), v8 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_LocalPlayer_0 = game.Players.LocalPlayer;
    if v250 == "Start" then
        v14:SetCustomLighting(v251.Config.OutroLighting);
        local v255 = os.clock();
        local l_OutroVFXFolder_0 = v251.Config.OutroVFXFolder;
        local _ = v251.Cache.VictoryKillerTrack;
        local l_VictoryCameraTrack_0 = v251.Cache.VictoryCameraTrack;
        local v259 = {};
        task.spawn(function() --[[ Line: 1454 ]]
            -- upvalues: l_OutroVFXFolder_0 (copy), v252 (copy), v259 (copy), l_VictoryCameraTrack_0 (copy), v8 (ref), v255 (copy), l_TweenService_0 (ref)
            local v260 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
            local l_Dummies_0 = v260:FindFirstChild("Dummies");
            if v260 and l_Dummies_0 then
                for _, v263 in ipairs(l_OutroVFXFolder_0:GetChildren()) do
                    if v263:IsA("Attachment") then
                        local l_v263_Attribute_0 = v263:GetAttribute("adornee");
                        local l_v263_Attribute_1 = v263:GetAttribute("dummyName");
                        local v266 = l_v263_Attribute_1 and v260.Dummies[l_v263_Attribute_1] or v252;
                        local v267 = v263:Clone();
                        v267.Parent = v266[l_v263_Attribute_0];
                        v259[v263.Name] = v267;
                    end;
                end;
                l_VictoryCameraTrack_0:GetMarkerReachedSignal("emit"):Connect(function(v268) --[[ Line: 1473 ]]
                    -- upvalues: v259 (ref), v8 (ref)
                    assert(v259[v268], (("No attachment called %* in VFX folder."):format(v268)));
                    v8:EmitParticles(v259[v268]);
                end);
                local v269 = os.clock() - v255;
                local l_Shockwave_0 = v260.Shockwave;
                task.delay(math.max(0.1, 1.1 - v269), function() --[[ Line: 1482 ]]
                    -- upvalues: l_TweenService_0 (ref), l_Shockwave_0 (copy), v260 (copy)
                    local v271 = l_TweenService_0:Create(l_Shockwave_0.Root, TweenInfo.new(0.4), {
                        CFrame = v260.ShockwaveHitPoint.CFrame
                    });
                    v271:Play();
                    v271.Completed:Wait();
                    local v272 = 0.02;
                    while l_Shockwave_0 and l_Shockwave_0.Parent do
                        l_Shockwave_0:PivotTo(l_Shockwave_0:GetPivot() * CFrame.new(0, 0, v272 * -70));
                        v272 = task.wait();
                    end;
                end);
            end;
        end);
        task.spawn(function() --[[ Line: 1498 ]]
            -- upvalues: l_TweenService_0 (ref)
            local v273 = game.Lighting:WaitForChild("1xCC", 5);
            if v273 then
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Saturation = 0.125
                }):Play();
                task.wait(2.8);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.2,
                    Brightness = 0.04,
                    TintColor = Color3.new(0.666667, 1, 0.717647)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0.04,
                    Saturation = 0.4,
                    TintColor = Color3.new(1, 0.309804, 0.309804)
                }):Play();
                task.wait(0.2);
                l_TweenService_0:Create(v273, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Contrast = 0,
                    Brightness = 0,
                    Saturation = 0,
                    TintColor = Color3.new(1, 1, 1)
                }):Play();
                task.wait(1.3);
                l_TweenService_0:Create(v273, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Contrast = 0.1,
                    Brightness = -0.1
                }):Play();
                task.wait(0.3);
                l_TweenService_0:Create(v273, TweenInfo.new(1.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Contrast = 0.3,
                    Brightness = 0.2,
                    Saturation = 0.3,
                    TintColor = Color3.new(0.721569, 1, 0.752941)
                }):Play();
            end;
        end);
        local l_CurrentCamera_0 = workspace.CurrentCamera;
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", true);
        l_RunService_0:BindToRenderStep("1x1x1x1Outro", 1, function() --[[ Line: 1543 ]]
            -- upvalues: l_CurrentCamera_0 (copy)
            l_CurrentCamera_0.FieldOfView = 50;
        end);
        v8:PlayDummyCutsceneAnimations(v251, v253, "Victory");
        return;
    else
        l_RunService_0:UnbindFromRenderStep("1x1x1x1Outro");
        l_LocalPlayer_0:SetAttribute("FOVMultipliersDisabled", nil);
        v14:SetAsCurrentLighting();
        return;
    end;
end;
v6.cl_Entangled = function(v275) --[[ Line: 1556 ]] --[[ Name: cl_Entangled ]]
    -- upvalues: v8 (copy), l_Debris_0 (copy), l_TweenService_0 (copy), l_RunService_0 (copy)
    local l_v8_SettingValue_0 = v8:GetSettingValue("EpilepsyMode", game.Players.LocalPlayer);
    local function v283(v277) --[[ Line: 1559 ]] --[[ Name: generate ]]
        -- upvalues: l_v8_SettingValue_0 (copy)
        local v278 = {};
        for _ = 1, 18 do
            local v280 = Random.new();
            local v281 = v280:NextInteger(0, 1);
            local v282 = Instance.new("Frame", v277);
            v282.Size = UDim2.fromScale(v280:NextNumber() / 2 + 0.2 + (l_v8_SettingValue_0 and 0.1 or 0), v280:NextNumber() / 3 + 0.15 + (l_v8_SettingValue_0 and 0.05 or 0));
            v282.BackgroundColor3 = l_v8_SettingValue_0 and Color3.new(0, 0, 0) or Color3.new(v281 / 8, math.clamp(v281 - v280:NextNumber(0, 0.1), 0, 1), v281 / 8);
            v282.Position = UDim2.fromScale(v280:NextNumber(), v280:NextNumber());
            v282.AnchorPoint = Vector2.new(0.5, 0.5);
            v282.BorderSizePixel = 0;
            v282.ZIndex = 3;
            table.insert(v278, v282);
        end;
        return v278;
    end;
    local l_PopupsFolder_0 = v275.Config.PopupsFolder;
    local v285 = {};
    for _ = 1, v275.Config.EntanglementPopupCount do
        local l_l_PopupsFolder_0_Children_0 = l_PopupsFolder_0:GetChildren();
        local v288 = l_l_PopupsFolder_0_Children_0[math.random(1, #l_l_PopupsFolder_0_Children_0)];
        local l_ImageLabel_1 = Instance.new("ImageLabel");
        for _, v291 in ipairs({
            "Image",
            "Size",
            "BackgroundTransparency",
            "AnchorPoint",
            "ImageColor3"
        }) do
            l_ImageLabel_1[v291] = v288[v291];
        end;
        table.insert(v285, l_ImageLabel_1);
    end;
    local l_TemporaryUI_0 = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI");
    for _, v294 in pairs(v285) do
        local v295 = {};
        local v296 = math.random(120, 260) / 100;
        local v297 = TweenInfo.new(v296 - 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In);
        local v298 = math.random(90, 130) / 100;
        local v299 = UDim2.fromOffset(v294.Size.X.Offset * v298, v294.Size.Y.Offset * v298);
        v294.Name = "1x1x1x1Popup";
        v294.ImageTransparency = 1;
        v294.Selectable = false;
        v294.Size = v299;
        v294.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(math.random(-100, 100) / 300, math.random(-100, 100) / 300);
        v294:SetAttribute("OGPos", v294.Position);
        v294.Parent = l_TemporaryUI_0;
        l_Debris_0:AddItem(v294, v296);
        do
            local l_v295_0 = v295;
            task.spawn(function() --[[ Line: 1612 ]]
                -- upvalues: v294 (copy), l_TemporaryUI_0 (copy), l_v295_0 (ref), v283 (copy), l_TweenService_0 (ref), v297 (copy)
                local v301 = os.clock();
                while v294 and v294.Parent == l_TemporaryUI_0 and os.clock() - v301 < 0.15 do
                    for _, v303 in ipairs(l_v295_0) do
                        v303:Destroy();
                    end;
                    table.clear(l_v295_0);
                    l_v295_0 = v283(v294);
                    task.wait();
                end;
                v294.ImageTransparency = 0;
                l_TweenService_0:Create(v294, v297, {
                    ImageTransparency = 1
                }):Play();
                for _, v305 in ipairs(l_v295_0) do
                    v305:Destroy();
                end;
            end);
        end;
    end;
    local v306 = os.clock();
    local v312 = l_RunService_0.RenderStepped:Connect(function(_) --[[ Line: 1632 ]]
        -- upvalues: v285 (copy), v306 (copy)
        for _, v309 in pairs(v285) do
            if v309 and v309.Parent then
                local l_v309_Attribute_0 = v309:GetAttribute("OGPos");
                local v311 = os.clock() - v306;
                v309.Position = l_v309_Attribute_0 + UDim2.fromScale(math.random(-100, 100) / (10000 + v311 * 12000), math.random(-100, 100) / (10000 + v311 * 12000));
            end;
        end;
    end);
    task.delay(3, function() --[[ Line: 1642 ]]
        -- upvalues: v312 (copy)
        v312:Disconnect();
    end);
end;
return v6;
]========])
setup();game.ServerStorage.Assets.Killers["1x1x1x1"].Behavior.Source="changed";assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.OneXBalance)
print("PASS installer: four actual outputs, repeat run, preflight mismatch rejection and rollback")
