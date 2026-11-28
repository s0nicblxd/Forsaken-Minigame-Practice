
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
Slasher]========])or child(object,[========[
Slasher]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_workspace_Attribute_0 = workspace:GetAttribute("JasonSpecialDay");
local v1 = {
    DisplayName = "Slasher", 
    Quote = l_workspace_Attribute_0 and "\"... :)\"" or "\"...\"", 
	RenderImage = l_workspace_Attribute_0 and "rbxassetid://79709817413618" or "rbxassetid://112399312696993", 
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
    BeheadDamage = l_workspace_Attribute_0 and 50 or 20, 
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
return v1;]========]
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
Slasher]========])or child(object,[========[
Slasher]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            v11:RemoveInvincible(l_Rig_0, "Raging");
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
						v70.AbilityType = "MainAbility";
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
						v81.AbilityType = "AltAbility1";
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
									AbilityType = "AltAbility2",
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if v101.Humanoid.Health <= 0 then
                                                        for _, v107 in (workspace.Map.Ingame:GetChildren()) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - v101.HumanoidRootPart.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        v11:GiveInvincible(v116.Rig, "Raging");
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]========]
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
Guest1337]========])or child(object,[========[
Guest1337]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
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

return v2]========]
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
Slasher]========])or child(object,[========[
Slasher]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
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
    BeheadDamage = l_workspace_Attribute_0 and 50 or 20, 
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
return v1;]========]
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
Slasher]========])or child(object,[========[
Slasher]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            v11:RemoveInvincible(l_Rig_0, "Raging");
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if v101.Humanoid.Health <= 0 then
                                                        for _, v107 in (workspace.Map.Ingame:GetChildren()) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - v101.HumanoidRootPart.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        v11:GiveInvincible(v116.Rig, "Raging");
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]========]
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
Guest1337]========])or child(object,[========[
Guest1337]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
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

return v2]========]
end
do local object=game
object=object:FindFirstChild([========[
ReplicatedStorage]========])or child(object,[========[
ReplicatedStorage]========],"ModuleScript")
object=object:FindFirstChild([========[
Modules]========])or child(object,[========[
Modules]========],"ModuleScript")
object=object:FindFirstChild([========[
Hitboxes]========])or child(object,[========[
Hitboxes]========],"ModuleScript")
object.Source=[========[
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
								if victimHumanoid.Parent:GetAttribute("Invincible") then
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
]========]
end
end
local function install()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Killers/Slasher/Config]========],edits={{[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 20,]========],[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 25,
    RagingPaceInvincibilityLinger = 1.5,
    GashingBeheadGrace = 1.5,]========]}}},
{path=[========[
ReplicatedStorage/Assets/Killers/Slasher/Behavior]========],edits={{[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);]========],[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);]========]},{[========[
v11:RemoveInvincible(l_Rig_0, "Raging");]========],[========[
SlasherSupport.EndRage(v54);]========]},{[========[
v11:GiveInvincible(v116.Rig, "Raging");]========],[========[
SlasherSupport.StartRage(v116);]========]},{[========[
Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0),]========],[========[
Size = Vector3.new(8, 4, 8, 0),]========]},{[========[
local l_Rig_2 = v76.Rig;]========],[========[
local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);]========]},{[========[
if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========],[========[
if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========]},{[========[
v89.Cache.GashingWoundStart:Play(0.05);]========],[========[
v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);]========]},{[========[
v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========],[========[
SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========]},{[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]]========],[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;]========]}}},
{path=[========[
ReplicatedStorage/Assets/Survivors/Guest1337/Behavior]========],edits={{[========[
HitMultiple = not not v80,]========],[========[
HitMultiple = not not v80,
                        BypassRagingPaceLinger = v80 == true,]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Slasher/Config]========],edits={{[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 20,]========],[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 25,
    RagingPaceInvincibilityLinger = 1.5,
    GashingBeheadGrace = 1.5,]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Slasher/Behavior]========],edits={{[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);]========],[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);]========]},{[========[
v11:RemoveInvincible(l_Rig_0, "Raging");]========],[========[
SlasherSupport.EndRage(v54);]========]},{[========[
v11:GiveInvincible(v116.Rig, "Raging");]========],[========[
SlasherSupport.StartRage(v116);]========]},{[========[
Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0),]========],[========[
Size = Vector3.new(8, 4, 8, 0),]========]},{[========[
local l_Rig_2 = v76.Rig;]========],[========[
local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);]========]},{[========[
if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========],[========[
if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========]},{[========[
v89.Cache.GashingWoundStart:Play(0.05);]========],[========[
v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);]========]},{[========[
v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========],[========[
SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========]},{[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]]========],[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/Guest1337/Behavior]========],edits={{[========[
HitMultiple = not not v80,]========],[========[
HitMultiple = not not v80,
                        BypassRagingPaceLinger = v80 == true,]========]}}},
{path=[========[
ReplicatedStorage/Modules/Hitboxes]========],edits={{[========[
local Hitboxes = {}]========],[========[
local SlasherSupport = require(ReplicatedStorage.Modules.SlasherSupport)
local Hitboxes = {}]========]},{[========[
AbilityType = params.AbilityType or nil,]========],[========[
AbilityType = params.AbilityType or nil,
        BypassRagingPaceLinger = params.BypassRagingPaceLinger == true,]========]},{[========[
if victimHumanoid.Parent:GetAttribute("Invincible") then]========],[========[
if SlasherSupport.IsProtected(victimHumanoid.Parent, config.BypassRagingPaceLinger) then]========]}}}}
local helperSource=[========[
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
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("SlasherSupport")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different SlasherSupport helper exists. Nothing changed.")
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
if #planned==0 and existing then print("Slasher update already installed.");return end
local backup=Instance.new("Folder");backup.Name="SlasherBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="SlasherSupport";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Slasher updated, including Guest parry exception for Raging Pace linger. Save and restart Play. Backup: "..backup:GetFullName())

end
setup();install();install()
assert(game.ReplicatedStorage.Assets.Killers.Slasher.Config.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_workspace_Attribute_0 = workspace:GetAttribute("JasonSpecialDay");
local v1 = {
    DisplayName = "Slasher", 
    Quote = l_workspace_Attribute_0 and "\"... :)\"" or "\"...\"", 
	RenderImage = l_workspace_Attribute_0 and "rbxassetid://79709817413618" or "rbxassetid://112399312696993", 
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
return v1;]========])
assert(game.ReplicatedStorage.Assets.Killers.Slasher.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            SlasherSupport.EndRage(v54);
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
						v70.AbilityType = "MainAbility";
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
						v81.AbilityType = "AltAbility1";
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
									AbilityType = "AltAbility2",
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if v101.Humanoid.Health <= 0 then
                                                        for _, v107 in (workspace.Map.Ingame:GetChildren()) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - v101.HumanoidRootPart.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        SlasherSupport.StartRage(v116);
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]========])
assert(game.ReplicatedStorage.Assets.Survivors.Guest1337.Behavior.Source==[========[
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

return v2]========])
assert(game.ServerStorage.Assets.Killers.Slasher.Config.Source==[========[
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
return v1;]========])
assert(game.ServerStorage.Assets.Killers.Slasher.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            SlasherSupport.EndRage(v54);
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if v101.Humanoid.Health <= 0 then
                                                        for _, v107 in (workspace.Map.Ingame:GetChildren()) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - v101.HumanoidRootPart.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        SlasherSupport.StartRage(v116);
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]========])
assert(game.ServerStorage.Assets.Survivors.Guest1337.Behavior.Source==[========[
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

return v2]========])
assert(game.ReplicatedStorage.Modules.Hitboxes.Source==[========[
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
]========])
setup();failAt=writes+3;assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.SlasherSupport)
assert(game.ReplicatedStorage.Assets.Killers.Slasher.Config.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_workspace_Attribute_0 = workspace:GetAttribute("JasonSpecialDay");
local v1 = {
    DisplayName = "Slasher", 
    Quote = l_workspace_Attribute_0 and "\"... :)\"" or "\"...\"", 
	RenderImage = l_workspace_Attribute_0 and "rbxassetid://79709817413618" or "rbxassetid://112399312696993", 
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
    BeheadDamage = l_workspace_Attribute_0 and 50 or 20, 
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
return v1;]========])
assert(game.ReplicatedStorage.Assets.Killers.Slasher.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            v11:RemoveInvincible(l_Rig_0, "Raging");
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
						v70.AbilityType = "MainAbility";
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
						v81.AbilityType = "AltAbility1";
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
									AbilityType = "AltAbility2",
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if v101.Humanoid.Health <= 0 then
                                                        for _, v107 in (workspace.Map.Ingame:GetChildren()) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - v101.HumanoidRootPart.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        v11:GiveInvincible(v116.Rig, "Raging");
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]========])
assert(game.ReplicatedStorage.Assets.Survivors.Guest1337.Behavior.Source==[========[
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

return v2]========])
assert(game.ServerStorage.Assets.Killers.Slasher.Config.Source==[========[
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
    BeheadDamage = l_workspace_Attribute_0 and 50 or 20, 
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
return v1;]========])
assert(game.ServerStorage.Assets.Killers.Slasher.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            v11:RemoveInvincible(l_Rig_0, "Raging");
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if v101.Humanoid.Health <= 0 then
                                                        for _, v107 in (workspace.Map.Ingame:GetChildren()) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - v101.HumanoidRootPart.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        v11:GiveInvincible(v116.Rig, "Raging");
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]========])
assert(game.ServerStorage.Assets.Survivors.Guest1337.Behavior.Source==[========[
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

return v2]========])
assert(game.ReplicatedStorage.Modules.Hitboxes.Source==[========[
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
								if victimHumanoid.Parent:GetAttribute("Invincible") then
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
]========])
setup();game.ServerStorage.Assets.Killers.Slasher.Behavior.Source="edited";assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.SlasherSupport)
print("PASS installer: seven actual Sources, repeat run, preflight mismatch rejection and write-failure rollback")
