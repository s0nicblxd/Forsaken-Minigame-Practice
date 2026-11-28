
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
Survivors]========])or child(object,[========[
Survivors]========],"ModuleScript")
object=object:FindFirstChild([========[
Noob]========])or child(object,[========[
Noob]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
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
    BloxyColaSpeedTime = 10, 
    DrinkingColaSpeedMultiplier = 0.9, 
    BloxyColaAwardThreshold = 140, 
    SlateskinPotionCooldown = 55, 
    SlateskinEffectDuration = 6, 
    SlateskinSpeedDuration = 2, 
    SlateskinLevel = 3, 
    DrinkingSlateskinSpeedMultiplier = 0.8, 
    GhostburgerCooldown = 45, 
    GhostburgerUndetectableTime = 10, 
    GhostburgerInvisibilityTime = 10, 
    EatingSpeedMultiplier = 0.8, 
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
        Text = ("Cooldown: %*s\n"):format(v0.SlateskinPotionCooldown) .. ("Noob pulls out a Slate-skin Potion and takes a sip of it to gain <b>Slateskin III</b> for %*s.\n"):format(v0.SlateskinEffectDuration) .. ("If the slateskin effect wears off naturally, Noob gains <b>Speed II</b> for %*s.\n"):format(v0.SlateskinSpeedDuration) .. "Noob can also instead activate the ability again to cancel its effects early, gaining <b>Speed I</b> for the same duration.\n" .. "20% less speed & cannot sprint while drinking.\n"
    }, 
    {
        Image = "rbxassetid://112547374697556", 
        Header = "GHOSTBURGER", 
        Quote = "\"What happens if you eat a ghost? You'll find out.\" - Roblox", 
        Text = ("Cooldown: %*s\n"):format(v0.GhostburgerCooldown) .. ("Noob takes a bite of a Ghostburger and gains <b>Undetectable I</b> for %*s and <b>Invisibility IV</b> for %*s.\n"):format(v0.GhostburgerUndetectableTime, v0.GhostburgerInvisibilityTime) .. "20% less speed & cannot sprint while eating.\n"
    }
};
return v0;]========]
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
Noob]========])or child(object,[========[
Noob]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
local v1 = require(game.ReplicatedStorage.Modules.Util);
local v2 = require(game.ReplicatedStorage.Modules.Statuses);
local v3 = require(game.ReplicatedStorage.Modules.Network);
local v4 = require(game.ReplicatedStorage.Modules.Sounds);
local v5 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local function v11(v6, v7, v8, ...) --[[ Line: 10 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 11 ]]
        -- upvalues: v8 (copy), v6 (copy)
        if v8.Behavior[v6] then
            v8.Behavior[v6](v8.Behavior, v8);
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v7, v6, l_result_0)));
    end;
end;
v0.Abilities = {
    BloxyCola = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://133994175153795", 
        Callback = function(v12, _) --[[ Line: 27 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v5 (copy), v4 (copy), v2 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                local l_StackingThreshold_0 = require(game.ReplicatedStorage.Assets.Items.BloxyCola.Config).StackingThreshold;
                v12.AbilitiesDisabled = true;
                v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                task.delay(1.6, function() --[[ Line: 36 ]]
                    -- upvalues: v12 (copy)
                    v12:ChangeExpression("Drinking", 0.85);
                end);
                task.delay(2.45, function() --[[ Line: 41 ]]
                    -- upvalues: v12 (copy), v11 (ref), v5 (ref), v4 (ref), v2 (ref)
                    if not v12.Rig.Parent then
                        return;
                    else
                        v11("OnBloxyConsumed", ("%*/OnBloxyConsumed"):format(script.Parent), v12);
                        if v12.Rig:GetAttribute("SpeedDisabled") then
                            v5:IncrementAchievementProgress(v12.Player, "NoobDumb");
                            v4:Play("rbxassetid://8090403894", {
                                Parent = v12.Rig.PrimaryPart
                            });
                            return;
                        else
                            v2:ApplyStatus(v12.Player, "Speed", {
                                Level = 1, 
                                Duration = v12.Config.BloxyColaSpeedTime
                            });
                            v2:RemoveStatus(v12.Player, "Slowness");
                            return;
                        end;
                    end;
                end);
                task.delay(5, function() --[[ Line: 54 ]]
                    -- upvalues: v12 (copy)
                    v12.AbilitiesDisabled = false;
                end);
                task.spawn(function() --[[ Line: 59 ]]
                    -- upvalues: v12 (copy), v5 (ref), l_StackingThreshold_0 (copy)
                    local v15 = os.clock();
                    local v16 = 0;
                    local l_Position_0 = v12.Rig.PrimaryPart.Position;
                    while os.clock() - v15 <= v12.Config.BloxyColaSpeedTime do
                        local v18 = game["Run Service"].Heartbeat:Wait();
                        v16 = v16 + (v12.Rig.PrimaryPart.Velocity * Vector3.new(1, 0, 1, 0) * v18).Magnitude;
                    end;
                    local v19 = v12.Config.BloxyColaAwardThreshold or 140;
                    if (v12.Rig.PrimaryPart.Position - l_Position_0).Magnitude > 220 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobQuick");
                    end;
                    if v19 < v16 then
                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v12.Player, {
                            Action = ("Ran more than %* studs with Bloxy Cola"):format(v19), 
                            RewardType = "Survivalist"
                        });
                    end;
                    if v12.LastDrankCola and os.clock() - v12.LastDrankCola <= l_StackingThreshold_0 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobCola");
                    end;
                    v12.LastDrankCola = os.clock();
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v12.Animations.Drinking1:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinking", true);
                    local l_v1_SpeedMultiplier_0 = v1:CreateSpeedMultiplier(v12.Player, 1, "DrinkingCola");
                    game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                        Value = v12.Config.DrinkingColaSpeedMultiplier
                    }):Play();
                    task.delay(2.45, function() --[[ Line: 101 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_0 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinking", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_0, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    SlateskinPotion = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://133354880475554", 
        Callback = function(v21, v22) --[[ Line: 115 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v11 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                if v21.SlateskinEffect then
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });
                    return "Cancel";
                else
                    v21.AbilitiesDisabled = true;
                    v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                    v21:SetCooldownOf("SlateskinPotion", 2.5);
                    task.delay(0.8, function() --[[ Line: 135 ]]
                        -- upvalues: v21 (copy)
                        v21:ChangeExpression("Drinking", 0.85);
                    end);
                    task.delay(1.2, function() --[[ Line: 140 ]]
                        -- upvalues: v21 (copy), v11 (ref), v2 (ref)
                        if not v21.Rig.Parent then
                            return;
                        else
                            v11("OnSlateConsumed", ("%*/OnSlateConsumed"):format(script.Parent), v21);
                            v21.SlateskinEffect = v2:ApplyStatus(v21.Player, "Slateskin", {
                                Level = v21.Config.SlateskinLevel, 
                                Duration = v21.Config.SlateskinEffectDuration
                            });
                            task.delay(v21.Config.SlateskinEffectDuration, function() --[[ Line: 146 ]]
                                -- upvalues: v21 (ref), v2 (ref)
                                if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then
                                        v2:ApplyStatus(v21.Player, "Speed", {
                                            Level = 2, 
                                            Duration = v21.Config.SlateskinSpeedDuration
                                        });
                                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v21.Player, {
                                            Action = "Slateskin effect ended naturally", 
                                            RewardType = "Survivalist"
                                        });
                                    end;
                                    v21.SlateskinEffect = nil;
                                    v21:SetCooldownOf("SlateskinPotion", v21.Config.SlateskinPotionCooldown);
                                end;
                            end);
                            return;
                        end;
                    end);
                    task.delay(2.5, function() --[[ Line: 168 ]]
                        -- upvalues: v21 (copy)
                        v21.AbilitiesDisabled = false;
                    end);
                    return "Drink";
                end;
            else
                if game["Run Service"]:IsClient() and v22 == "Drink" then
                    v21.Animations.Drinking2:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", true);
                    local l_v1_SpeedMultiplier_1 = v1:CreateSpeedMultiplier(v21.Player, 1, "DrinkingSlateskin");
                    game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                        Value = v21.Config.DrinkingSlateskinSpeedMultiplier
                    }):Play();
                    task.delay(1.2, function() --[[ Line: 185 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_1 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_1, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    Ghostburger = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://112547374697556", 
        Callback = function(v24, _) --[[ Line: 199 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v4 (copy), v2 (copy), v0 (copy), v5 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                v24.AbilitiesDisabled = true;
                v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                task.delay(0.5, function() --[[ Line: 208 ]]
                    -- upvalues: v24 (copy)
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.4);
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.3);
                    task.wait(0.2);
                    v24:ChangeExpression("Eating", 1);
                end);
                task.delay(1.6, function() --[[ Line: 223 ]]
                    -- upvalues: v24 (copy), v4 (ref)
                    local l_PrimaryPart_0 = v24.Rig.PrimaryPart;
                    if l_PrimaryPart_0 then
                        v4:Play(v24.Config.Sounds.GhostburgerEffect, {
                            Parent = l_PrimaryPart_0, 
                            Position = l_PrimaryPart_0.Position
                        });
                    end;
                end);
                task.delay(2, function() --[[ Line: 231 ]]
                    -- upvalues: v24 (copy), v11 (ref), v2 (ref), v0 (ref), v5 (ref)
                    if not v24.Rig.Parent then
                        return;
                    else
                        v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        v2:ApplyStatus(v24.Player, "Undetectable", {
                            Level = 1, 
                            Duration = v24.Config.GhostburgerUndetectableTime
                        });
                        v2:ApplyStatus(v24.Player, "Invisibility", {
                            Level = 4, 
                            Duration = v24.Config.GhostburgerInvisibilityTime
                        });
                        if v0:NeedsToHide(v24) then
                            require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v24.Player, {
                                Action = "Hid with Ghostburger", 
                                RewardType = "Survivalist"
                            });
                            v5:IncrementAchievementProgress(v24.Player, "NoobGenius");
                        end;
                        return;
                    end;
                end);
                task.delay(5, function() --[[ Line: 255 ]]
                    -- upvalues: v24 (copy)
                    v24.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v24.Animations.Eating:Play();
                    v3:FireConnection("DisableSprinting", "NoobGhostBurger", true);
                    local l_v1_SpeedMultiplier_2 = v1:CreateSpeedMultiplier(v24.Player, 1, "EatingGhostburger");
                    game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                        Value = v24.Config.EatingSpeedMultiplier
                    }):Play();
                    task.delay(2, function() --[[ Line: 269 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_2 (copy)
                        v3:FireConnection("DisableSprinting", "NoobGhostBurger", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_2, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }
};
v0.OnGhostBegin = function(_, v29) --[[ Line: 280 ]] --[[ Name: OnGhostBegin ]]
    if v29.Rig and v29.Rig.Parent then
        v29.Rig.Ghostburger.Transparency = 0.1;
    end;
end;
v0.OnGhostConsumed = function(_, v31) --[[ Line: 286 ]] --[[ Name: OnGhostConsumed ]]
    if v31.Rig and v31.Rig.Parent then
        v31.Rig.Ghostburger.Transparency = 1;
    end;
end;
v0.OnBloxyBegin = function(_, v33) --[[ Line: 292 ]] --[[ Name: OnBloxyBegin ]]
    if v33.Rig and v33.Rig.Parent then
        v33.Rig.BloxyCola.Transparency = 0;
    end;
end;
v0.OnBloxyConsumed = function(_, v35) --[[ Line: 298 ]] --[[ Name: OnBloxyConsumed ]]
    if v35.Rig and v35.Rig.Parent then
        v35.Rig.BloxyCola.Transparency = 1;
    end;
end;
v0.OnSlateBegin = function(_, v37) --[[ Line: 304 ]] --[[ Name: OnSlateBegin ]]
    if v37.Rig and v37.Rig.Parent then
        v37.Rig.Slateskin.Transparency = 0.011;
    end;
end;
v0.OnSlateConsumed = function(_, v39) --[[ Line: 310 ]] --[[ Name: OnSlateConsumed ]]
    if v39.Rig and v39.Rig.Parent then
        v39.Rig.Slateskin.Transparency = 1;
    end;
end;
v0.NeedsToHide = function(_, v41) --[[ Line: 317 ]] --[[ Name: NeedsToHide ]]
    local l_Behavior_0 = v41.Behavior;
    local v43 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength - (os.clock() - l_Behavior_0.LastAuraApplied) or -1;
    local v44 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength and v43 > 0;
    local v45 = l_Behavior_0.AILastSeen and os.clock() - l_Behavior_0.AILastSeen < 2;
    return v44 or v45;
end;
v0.OnAuraRevealed = function(_, v47, v48, v49) --[[ Line: 327 ]] --[[ Name: OnAuraRevealed ]]
    local l_Behavior_1 = v47.Behavior;
    local v51 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[v48];
    local v52 = l_Behavior_1.LastAuraApplied and l_Behavior_1.CurrentAuraLength - (os.clock() - l_Behavior_1.LastAuraApplied) or -1;
    if v51 and v51.Rig.Parent.Name == "Killers" and v52 < v49 then
        l_Behavior_1.LastAuraApplied = os.clock();
        l_Behavior_1.CurrentAuraLength = v49;
    end;
end;
return v0;]========]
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
Slateskin]========])or child(object,[========[
Slateskin]========],"ModuleScript")
object.Source=[========[
local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 5,
		Stackable = false,
		Description = "Gives the user overheal at the cost of being 45% slower.\n40 overheal is added for every level of this status.\nIf the overheal reaches 0 while still in effect, then the effect is forcibly cancelled.\nUser cannot be inflicted with Bleeding, Burning, Poisoned, Regeneration, Speed, or Vulnerable while in effect."
	}
}
local t2 = {
	"Bleeding",
	"Burning",
	"Poisoned",
	"Regeneration",
	"Speed",
	"Vulnerable",
	"Corrupted"
}
local _ = {
	Head = true,
	Torso = true,
	LeftArm = true,
	RightArm = true,
	LeftLeg = true,
	RightLeg = true
}
local Util = require(game.ReplicatedStorage.Modules.Util)
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)

function t1.Applied(p1) -- line: 36
	-- upvalues: t2 (copy), Statuses (copy), Util (copy)
	if game["Run Service"]:IsServer() and not p1.LimbData then
		for _, v in pairs(t2) do
			Statuses:RemoveStatus(p1.Player, v)
			p1.Character:SetAttribute(`{ v }Disabled`, true)
		end

		Util:ApplyOverheal(p1.Player, p1.Level * 40, true)

		if p1.Character.PrimaryPart then
			require(game.ReplicatedStorage.Modules.Sounds):Play("rbxassetid://11450310", {
				Parent = p1.Character.PrimaryPart
			})
		end

		p1.LimbData = {}
		p1.ClothingData = {}

		for _, descendant in pairs(p1.Character:GetDescendants()) do
			if descendant:IsA("BasePart") then
				local v11 = descendant.Name == "Handle"

				p1.LimbData[descendant] = {
					Color = descendant.Color,
					Material = descendant.Material,
					TextureId = v11 and (not not descendant:FindFirstChildOfClass("SpecialMesh") and descendant:FindFirstChildOfClass("SpecialMesh").TextureId) or nil,
					MeshTextureID = descendant:IsA("MeshPart") and descendant.TextureID or nil
				}
				descendant.Color = Color3.fromRGB(99, 95, 98)
				descendant.Material = Enum.Material.Slate

				if v11 and descendant:FindFirstChildOfClass("SpecialMesh") then
					descendant:FindFirstChildOfClass("SpecialMesh").TextureId = ""
				end

				if descendant:IsA("MeshPart") then
					descendant.TextureID = ""
				end
			elseif descendant:IsA("Pants") then
				p1.ClothingData[descendant] = {
					PantsTemplate = descendant.PantsTemplate
				}
				descendant.PantsTemplate = ""
			elseif descendant:IsA("Shirt") then
				p1.ClothingData[descendant] = {
					ShirtTemplate = descendant.ShirtTemplate
				}
				descendant.ShirtTemplate = ""
			elseif descendant:IsA("Decal") then
				p1.ClothingData[descendant] = {
					DecalId = descendant.Texture
				}
				descendant.Texture = ""
			end
		end

		if p1.Data.OnStart then
			task.spawn(p1.Data.OnStart)
		end

		local Humanoid = p1.Character:FindFirstChild("Humanoid")

		if Humanoid then
			p1.OverhealConnection = Humanoid:GetAttributeChangedSignal("Overheal"):Connect(function() -- line: 98
				-- upvalues: Humanoid (copy), p1 (copy), Statuses (copy)
				local Overheal = Humanoid:GetAttribute("Overheal")

				if not Overheal or Overheal <= 0 then
					p1.Cancelled = true
					Statuses:RemoveStatus(p1.Player, "Slateskin")
				end
			end)

			return
		end
	elseif game["Run Service"]:IsClient() then
		local Util2 = require(game.ReplicatedStorage.Modules.Util)

		if not p1.SpeedMultiplier then
			p1.SpeedMultiplier = Util2:CreateSpeedMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		if not p1.FOVMultiplier then
			p1.FOVMultiplier = Util2:CreateFOVMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		local v14 = not p1.Data.Instant and 0.3 or 0

		game.TweenService:Create(p1.SpeedMultiplier, TweenInfo.new(v14), {
			Value = 0.55
		}):Play()
		game.TweenService:Create(p1.FOVMultiplier, TweenInfo.new(v14), {
			Value = 0.85
		}):Play()
	end
end
function t1.Removed(p2) -- line: 120
	-- upvalues: Util (copy), t2 (copy)
	if p2.OverhealConnection then
		p2.OverhealConnection:Disconnect()
		p2.OverhealConnection = nil
	end

	if game["Run Service"]:IsServer() then
		Util:ApplyOverheal(p2.Player, 0)

		for k, v in pairs(p2.LimbData or {}) do
			if v.TextureId and k:FindFirstChildOfClass("SpecialMesh") then
				k:FindFirstChildOfClass("SpecialMesh").TextureId = v.TextureId
			end

			if v.MeshTextureID and k:IsA("MeshPart") then
				k.TextureID = v.MeshTextureID
			end

			k.Color = v.Color
			k.Material = v.Material
		end

		for v18, v19 in p2.ClothingData or {} do
			if v18:IsA("Pants") then
				v18.PantsTemplate = v19.PantsTemplate
			elseif v18:IsA("Shirt") then
				v18.ShirtTemplate = v19.ShirtTemplate
			elseif v18:IsA("Decal") then
				v18.Texture = v19.DecalId
			end
		end

		if p2.Data.OnEnd then
			task.spawn(p2.Data.OnEnd)
		end

		for _, v in pairs(t2) do
			p2.Character:SetAttribute(`{ v }Disabled`, nil)
		end

		return
	end

	if game["Run Service"]:IsClient() then
		for _, v in pairs({
			p2.SpeedMultiplier,
			p2.FOVMultiplier
		}) do
			game.TweenService:Create(v, TweenInfo.new(1), {
				Value = 1
			}):Play()
			game.Debris:AddItem(v, 1)
		end

		p2.SpeedMultiplier = nil
		p2.FOVMultiplier = nil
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
Systems]========])or child(object,[========[
Systems]========],"ModuleScript")
object=object:FindFirstChild([========[
Player]========])or child(object,[========[
Player]========],"ModuleScript")
object=object:FindFirstChild([========[
UI]========])or child(object,[========[
UI]========],"ModuleScript")
object=object:FindFirstChild([========[
Menus]========])or child(object,[========[
Menus]========],"ModuleScript")
object=object:FindFirstChild([========[
ModPanel]========])or child(object,[========[
ModPanel]========],"ModuleScript")
object.Source=[========[
local t1 = {}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getGroupRank() -- line: 9
	-- upvalues: Players (copy)
	local LocalPlayer = Players.LocalPlayer

	if game:GetService("RunService"):IsStudio() then
		return 255
	end

	if workspace:GetAttribute("Testing") then
		return 255
	end

	if LocalPlayer.UserId <= 0 then
		return 255
	end

	if game.CreatorType == Enum.CreatorType.User and LocalPlayer.UserId == game.CreatorId then
		return 255
	end

	local n1 = 0

	if game.CreatorType == Enum.CreatorType.Group then
		pcall(function() -- line: 20
			-- upvalues: n1 (ref), LocalPlayer (copy)
			n1 = LocalPlayer:GetRankInGroup(game.CreatorId)
		end)
	end

	return n1
end
local function checkVIPOwner() -- line: 28
	-- upvalues: Players (copy)
	local LocalPlayer = Players.LocalPlayer

	return workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
end

function t1.Start(_) -- line: 34
	-- upvalues: ReplicatedStorage (copy), t1 (copy), Players (copy), getGroupRank (copy), UserInputService (copy)
	local Initializer = require(ReplicatedStorage.Initializer)
	local Network = require(ReplicatedStorage.Modules.Network)

	t1.ModMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("ModPanel", script.ModScreen)

	local Contents = t1.ModMenu.Menu.ModContainer.Contents
	local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations)
	local Templates = ReplicatedStorage.Systems.Player.UI.Menus.Settings.Templates
	local Templates2 = script.Templates

	task.spawn(function() -- line: 51
		-- upvalues: Players (copy), getGroupRank (copy), GroupRankTranslations (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Templates (copy), Network (copy), t1 (copy), UserInputService (copy)
		local LocalPlayer = Players.LocalPlayer
		local v18 = workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
		local v19 = getGroupRank()

		local function createCommandUI(p2) -- line: 57
			-- upvalues: v18 (copy), GroupRankTranslations (copy), v19 (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Players (copy), Templates (copy), Network (copy)
			if p2.RequiredRank and ((not v18 or not p2.AllowedInVIP) and (GroupRankTranslations[p2.RequiredRank] or (tonumber(p2.RequiredRank) or 255)) > v19) then
				return
			end

			local clone = Templates2.Command:Clone()

			clone.Title.Visible = p2.Title
			clone.Title.Text = tostring(p2.Title)
			clone.LayoutOrder = tonumber(p2.LayoutOrder)
			clone.ZIndex = -clone.LayoutOrder
			clone.Parent = Contents

			if p2.DisplayedAttribute then
				clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				workspace:GetAttributeChangedSignal((tostring(p2.DisplayedAttribute))):Connect(function() -- line: 79
					-- upvalues: clone (copy), p2 (copy)
					clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				end)
			end

			local t2 = {}
			local t3 = {}

			local function resetParamsToDefault() -- line: 86
				-- upvalues: p2 (copy), t2 (copy), t3 (copy)
				for k, v in pairs(p2.Parameters or {}) do
					t2[k] = v.DefaultValue
				end

				for _, v in pairs(t3) do
					v.Value = v.DefaultValue
					v:OnUpdate()
				end
			end

			resetParamsToDefault()

			for k, v in pairs(p2.Parameters or {}) do
				local v33 = Templates2:FindFirstChild(`{ tostring(v.Type) }Parameter`)

				if v33 then
					local clone2 = v33:Clone()

					clone2.LayoutOrder = k + 10
					clone2.Title.Visible = v.Title
					clone2.Title.Text = tostring(v.Title)
					clone2.Parent = clone

					local v35 = ({
						Textbox = "String"
					})[v.Type] or v.Type

					if v35 then
						local v36 = Instance.new(`{ v35 }Value`)

						v36.Value = v.DefaultValue or v36.Value
						v36.Parent = clone2

						for k2, v2 in pairs(v.Metadata or {}) do
							local v39 = v2
							local SharedModeratorCommands = require(ReplicatedStorage.Modules.Misc.SharedModeratorCommands)

							v36:SetAttribute(k2, typeof(v39) == "function" and v39() or (typeof(v39) == "string" and (not not SharedModeratorCommands[v39] and SharedModeratorCommands[v39]()) or v39))
						end

						if tostring(v.Title):find("Player") then
							local function updateOptions() -- line: 127
								-- upvalues: v (copy), Players (copy), v36 (copy)
								local v51 = v.Metadata and (not not v.Metadata.AllPlayersOptionDisabled and {}) or { "All" }

								for _, player in pairs(Players:GetPlayers()) do
									table.insert(v51, player.Name)
								end

								local v54 = table.concat(v51, "|")

								v36:SetAttribute("Options", v54)
							end

							updateOptions()
							Players.PlayerAdded:Connect(updateOptions)
							Players.PlayerRemoving:Connect(updateOptions)
						end

						local v42 = Templates:FindFirstChild((tostring(v.Type)))

						if v42 then
							local v43 = require(v42):CreateSettingUI(v36, clone2, function(p3) -- line: 147
								-- upvalues: t2 (copy), k (copy), p2 (copy), ReplicatedStorage (copy), p2 (copy), resetParamsToDefault (copy)
								t2[k] = p3

								if not p2.Executable then
									require(ReplicatedStorage.Modules.Network):FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))

									if p2.ResetOnExecution then
										resetParamsToDefault()
									end
								end
							end)

							v43:OnUpdate()
							v43.DefaultValue = v.DefaultValue
							table.insert(t3, v43)
						end
					end
				end
			end

			local Sounds = require(ReplicatedStorage.Modules.Sounds)

			clone.Execute.Visible = p2.Executable
			clone.Execute.Title.Text = p2.ExecuteTitle or "Execute"
			clone.Execute.MouseButton1Click:Connect(function() -- line: 162
				-- upvalues: Network (copy), p2 (copy), t2 (copy), Sounds (copy), p2 (copy), resetParamsToDefault (copy)
				Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))
				Sounds:Play("switch")

				if p2.ResetOnExecution then
					resetParamsToDefault()
				end
			end)
			clone.Execute.MouseEnter:Connect(function() -- line: 167
				-- upvalues: Sounds (copy)
				Sounds:Play("hover")
			end)
			clone.Execute.MouseLeave:Connect(function() -- line: 168
				-- upvalues: Sounds (copy)
				Sounds:Play("hoverEnd")
			end)
		end

		local v21 = Network:FireServerConnection("GetCommandData", "REMOTE_FUNCTION")

		for _, v in pairs(v21) do
			createCommandUI(v)
		end

		if v18 or v19 >= (GroupRankTranslations.Moderator or 200) then
			local Icon = require(ReplicatedStorage.Modules.Icon)

			require(ReplicatedStorage.Modules.Device)

			local v25 = Icon.new()

			v25:setOrder(1)
			v25:oneClick(true)
			v25:setLabel("Command Panel")
			v25:bindEvent("deselected", function() -- line: 192
				-- upvalues: t1 (copy)
				t1.ModMenu:ToggleMenu()
			end)
			UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 197
				-- upvalues: t1 (copy)
				if gameProcessed then
					return
				end

				if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonStart then
					t1.ModMenu:ToggleMenu()
				end
			end)
		end
	end)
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
Survivors]========])or child(object,[========[
Survivors]========],"ModuleScript")
object=object:FindFirstChild([========[
Noob]========])or child(object,[========[
Noob]========],"ModuleScript")
object=object:FindFirstChild([========[
Config]========])or child(object,[========[
Config]========],"ModuleScript")
object.Source=[========[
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
    BloxyColaSpeedTime = 10, 
    DrinkingColaSpeedMultiplier = 0.9, 
    BloxyColaAwardThreshold = 140, 
    SlateskinPotionCooldown = 55, 
    SlateskinEffectDuration = 6, 
    SlateskinSpeedDuration = 2, 
    SlateskinLevel = 3, 
    DrinkingSlateskinSpeedMultiplier = 0.8, 
    GhostburgerCooldown = 45, 
    GhostburgerUndetectableTime = 10, 
    GhostburgerInvisibilityTime = 10, 
    EatingSpeedMultiplier = 0.8, 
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
        Text = ("Cooldown: %*s\n"):format(v0.SlateskinPotionCooldown) .. ("Noob pulls out a Slate-skin Potion and takes a sip of it to gain <b>Slateskin III</b> for %*s.\n"):format(v0.SlateskinEffectDuration) .. ("If the slateskin effect wears off naturally, Noob gains <b>Speed II</b> for %*s.\n"):format(v0.SlateskinSpeedDuration) .. "Noob can also instead activate the ability again to cancel its effects early, gaining <b>Speed I</b> for the same duration.\n" .. "20% less speed & cannot sprint while drinking.\n"
    }, 
    {
        Image = "rbxassetid://112547374697556", 
        Header = "GHOSTBURGER", 
        Quote = "\"What happens if you eat a ghost? You'll find out.\" - Roblox", 
        Text = ("Cooldown: %*s\n"):format(v0.GhostburgerCooldown) .. ("Noob takes a bite of a Ghostburger and gains <b>Undetectable I</b> for %*s and <b>Invisibility IV</b> for %*s.\n"):format(v0.GhostburgerUndetectableTime, v0.GhostburgerInvisibilityTime) .. "20% less speed & cannot sprint while eating.\n"
    }
};
return v0;]========]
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
Noob]========])or child(object,[========[
Noob]========],"ModuleScript")
object=object:FindFirstChild([========[
Behavior]========])or child(object,[========[
Behavior]========],"ModuleScript")
object.Source=[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
local v1 = require(game.ReplicatedStorage.Modules.Util);
local v2 = require(game.ReplicatedStorage.Modules.Statuses);
local v3 = require(game.ReplicatedStorage.Modules.Network);
local v4 = require(game.ReplicatedStorage.Modules.Sounds);
local v5 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local function v11(v6, v7, v8, ...) --[[ Line: 10 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 11 ]]
        -- upvalues: v8 (copy), v6 (copy)
        if v8.Behavior[v6] then
            v8.Behavior[v6](v8.Behavior, v8);
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v7, v6, l_result_0)));
    end;
end;
v0.Abilities = {
    BloxyCola = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://133994175153795", 
        Callback = function(v12, _) --[[ Line: 27 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v5 (copy), v4 (copy), v2 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                local l_StackingThreshold_0 = require(game.ReplicatedStorage.Assets.Items.BloxyCola.Config).StackingThreshold;
                v12.AbilitiesDisabled = true;
                v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                task.delay(1.6, function() --[[ Line: 36 ]]
                    -- upvalues: v12 (copy)
                    v12:ChangeExpression("Drinking", 0.85);
                end);
                task.delay(2.45, function() --[[ Line: 41 ]]
                    -- upvalues: v12 (copy), v11 (ref), v5 (ref), v4 (ref), v2 (ref)
                    if not v12.Rig.Parent then
                        return;
                    else
                        v11("OnBloxyConsumed", ("%*/OnBloxyConsumed"):format(script.Parent), v12);
                        if v12.Rig:GetAttribute("SpeedDisabled") then
                            v5:IncrementAchievementProgress(v12.Player, "NoobDumb");
                            v4:Play("rbxassetid://8090403894", {
                                Parent = v12.Rig.PrimaryPart
                            });
                            return;
                        else
                            v2:ApplyStatus(v12.Player, "Speed", {
                                Level = 1, 
                                Duration = v12.Config.BloxyColaSpeedTime
                            });
                            v2:RemoveStatus(v12.Player, "Slowness");
                            return;
                        end;
                    end;
                end);
                task.delay(5, function() --[[ Line: 54 ]]
                    -- upvalues: v12 (copy)
                    v12.AbilitiesDisabled = false;
                end);
                task.spawn(function() --[[ Line: 59 ]]
                    -- upvalues: v12 (copy), v5 (ref), l_StackingThreshold_0 (copy)
                    local v15 = os.clock();
                    local v16 = 0;
                    local l_Position_0 = v12.Rig.PrimaryPart.Position;
                    while os.clock() - v15 <= v12.Config.BloxyColaSpeedTime do
                        local v18 = game["Run Service"].Heartbeat:Wait();
                        v16 = v16 + (v12.Rig.PrimaryPart.Velocity * Vector3.new(1, 0, 1, 0) * v18).Magnitude;
                    end;
                    local v19 = v12.Config.BloxyColaAwardThreshold or 140;
                    if (v12.Rig.PrimaryPart.Position - l_Position_0).Magnitude > 220 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobQuick");
                    end;
                    if v19 < v16 then
                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v12.Player, {
                            Action = ("Ran more than %* studs with Bloxy Cola"):format(v19), 
                            RewardType = "Survivalist"
                        });
                    end;
                    if v12.LastDrankCola and os.clock() - v12.LastDrankCola <= l_StackingThreshold_0 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobCola");
                    end;
                    v12.LastDrankCola = os.clock();
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v12.Animations.Drinking1:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinking", true);
                    local l_v1_SpeedMultiplier_0 = v1:CreateSpeedMultiplier(v12.Player, 1, "DrinkingCola");
                    game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                        Value = v12.Config.DrinkingColaSpeedMultiplier
                    }):Play();
                    task.delay(2.45, function() --[[ Line: 101 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_0 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinking", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_0, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    SlateskinPotion = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://133354880475554", 
        Callback = function(v21, v22) --[[ Line: 115 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v11 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                if v21.SlateskinEffect then
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });
                    return "Cancel";
                else
                    v21.AbilitiesDisabled = true;
                    v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                    v21:SetCooldownOf("SlateskinPotion", 2.5);
                    task.delay(0.8, function() --[[ Line: 135 ]]
                        -- upvalues: v21 (copy)
                        v21:ChangeExpression("Drinking", 0.85);
                    end);
                    task.delay(1.2, function() --[[ Line: 140 ]]
                        -- upvalues: v21 (copy), v11 (ref), v2 (ref)
                        if not v21.Rig.Parent then
                            return;
                        else
                            v11("OnSlateConsumed", ("%*/OnSlateConsumed"):format(script.Parent), v21);
                            v21.SlateskinEffect = v2:ApplyStatus(v21.Player, "Slateskin", {
                                Level = v21.Config.SlateskinLevel, 
                                Duration = v21.Config.SlateskinEffectDuration
                            });
                            task.delay(v21.Config.SlateskinEffectDuration, function() --[[ Line: 146 ]]
                                -- upvalues: v21 (ref), v2 (ref)
                                if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then
                                        v2:ApplyStatus(v21.Player, "Speed", {
                                            Level = 2, 
                                            Duration = v21.Config.SlateskinSpeedDuration
                                        });
                                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v21.Player, {
                                            Action = "Slateskin effect ended naturally", 
                                            RewardType = "Survivalist"
                                        });
                                    end;
                                    v21.SlateskinEffect = nil;
                                    v21:SetCooldownOf("SlateskinPotion", v21.Config.SlateskinPotionCooldown);
                                end;
                            end);
                            return;
                        end;
                    end);
                    task.delay(2.5, function() --[[ Line: 168 ]]
                        -- upvalues: v21 (copy)
                        v21.AbilitiesDisabled = false;
                    end);
                    return "Drink";
                end;
            else
                if game["Run Service"]:IsClient() and v22 == "Drink" then
                    v21.Animations.Drinking2:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", true);
                    local l_v1_SpeedMultiplier_1 = v1:CreateSpeedMultiplier(v21.Player, 1, "DrinkingSlateskin");
                    game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                        Value = v21.Config.DrinkingSlateskinSpeedMultiplier
                    }):Play();
                    task.delay(1.2, function() --[[ Line: 185 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_1 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_1, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    Ghostburger = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://112547374697556", 
        Callback = function(v24, _) --[[ Line: 199 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v4 (copy), v2 (copy), v0 (copy), v5 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                v24.AbilitiesDisabled = true;
                v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                task.delay(0.5, function() --[[ Line: 208 ]]
                    -- upvalues: v24 (copy)
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.4);
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.3);
                    task.wait(0.2);
                    v24:ChangeExpression("Eating", 1);
                end);
                task.delay(1.6, function() --[[ Line: 223 ]]
                    -- upvalues: v24 (copy), v4 (ref)
                    local l_PrimaryPart_0 = v24.Rig.PrimaryPart;
                    if l_PrimaryPart_0 then
                        v4:Play(v24.Config.Sounds.GhostburgerEffect, {
                            Parent = l_PrimaryPart_0, 
                            Position = l_PrimaryPart_0.Position
                        });
                    end;
                end);
                task.delay(2, function() --[[ Line: 231 ]]
                    -- upvalues: v24 (copy), v11 (ref), v2 (ref), v0 (ref), v5 (ref)
                    if not v24.Rig.Parent then
                        return;
                    else
                        v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        v2:ApplyStatus(v24.Player, "Undetectable", {
                            Level = 1, 
                            Duration = v24.Config.GhostburgerUndetectableTime
                        });
                        v2:ApplyStatus(v24.Player, "Invisibility", {
                            Level = 4, 
                            Duration = v24.Config.GhostburgerInvisibilityTime
                        });
                        if v0:NeedsToHide(v24) then
                            require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v24.Player, {
                                Action = "Hid with Ghostburger", 
                                RewardType = "Survivalist"
                            });
                            v5:IncrementAchievementProgress(v24.Player, "NoobGenius");
                        end;
                        return;
                    end;
                end);
                task.delay(5, function() --[[ Line: 255 ]]
                    -- upvalues: v24 (copy)
                    v24.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v24.Animations.Eating:Play();
                    v3:FireConnection("DisableSprinting", "NoobGhostBurger", true);
                    local l_v1_SpeedMultiplier_2 = v1:CreateSpeedMultiplier(v24.Player, 1, "EatingGhostburger");
                    game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                        Value = v24.Config.EatingSpeedMultiplier
                    }):Play();
                    task.delay(2, function() --[[ Line: 269 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_2 (copy)
                        v3:FireConnection("DisableSprinting", "NoobGhostBurger", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_2, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }
};
v0.OnGhostBegin = function(_, v29) --[[ Line: 280 ]] --[[ Name: OnGhostBegin ]]
    if v29.Rig and v29.Rig.Parent then
        v29.Rig.Ghostburger.Transparency = 0.1;
    end;
end;
v0.OnGhostConsumed = function(_, v31) --[[ Line: 286 ]] --[[ Name: OnGhostConsumed ]]
    if v31.Rig and v31.Rig.Parent then
        v31.Rig.Ghostburger.Transparency = 1;
    end;
end;
v0.OnBloxyBegin = function(_, v33) --[[ Line: 292 ]] --[[ Name: OnBloxyBegin ]]
    if v33.Rig and v33.Rig.Parent then
        v33.Rig.BloxyCola.Transparency = 0;
    end;
end;
v0.OnBloxyConsumed = function(_, v35) --[[ Line: 298 ]] --[[ Name: OnBloxyConsumed ]]
    if v35.Rig and v35.Rig.Parent then
        v35.Rig.BloxyCola.Transparency = 1;
    end;
end;
v0.OnSlateBegin = function(_, v37) --[[ Line: 304 ]] --[[ Name: OnSlateBegin ]]
    if v37.Rig and v37.Rig.Parent then
        v37.Rig.Slateskin.Transparency = 0.011;
    end;
end;
v0.OnSlateConsumed = function(_, v39) --[[ Line: 310 ]] --[[ Name: OnSlateConsumed ]]
    if v39.Rig and v39.Rig.Parent then
        v39.Rig.Slateskin.Transparency = 1;
    end;
end;
v0.NeedsToHide = function(_, v41) --[[ Line: 317 ]] --[[ Name: NeedsToHide ]]
    local l_Behavior_0 = v41.Behavior;
    local v43 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength - (os.clock() - l_Behavior_0.LastAuraApplied) or -1;
    local v44 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength and v43 > 0;
    local v45 = l_Behavior_0.AILastSeen and os.clock() - l_Behavior_0.AILastSeen < 2;
    return v44 or v45;
end;
v0.OnAuraRevealed = function(_, v47, v48, v49) --[[ Line: 327 ]] --[[ Name: OnAuraRevealed ]]
    local l_Behavior_1 = v47.Behavior;
    local v51 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[v48];
    local v52 = l_Behavior_1.LastAuraApplied and l_Behavior_1.CurrentAuraLength - (os.clock() - l_Behavior_1.LastAuraApplied) or -1;
    if v51 and v51.Rig.Parent.Name == "Killers" and v52 < v49 then
        l_Behavior_1.LastAuraApplied = os.clock();
        l_Behavior_1.CurrentAuraLength = v49;
    end;
end;
return v0;]========]
end
end
local function install()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Survivors/Noob/Config]========],edits={{[========[
BloxyColaSpeedTime = 10]========],[========[
BloxyColaSpeedTime = 7]========]},{[========[
SlateskinPotionCooldown = 55]========],[========[
SlateskinPotionCooldown = 44]========]},{[========[
SlateskinSpeedDuration = 2]========],[========[
SlateskinSpeedDuration = 2.5]========]},{[========[
GhostburgerCooldown = 45]========],[========[
GhostburgerCooldown = 40]========]},{[========[
GhostburgerUndetectableTime = 10]========],[========[
GhostburgerUndetectableTime = 7]========]},{[========[
GhostburgerInvisibilityTime = 10]========],[========[
GhostburgerInvisibilityTime = 7]========]},{[========[
    EatingSpeedMultiplier = 0.8,]========],[========[
    EatingSpeedMultiplier = 0.8,
    GhostburgerHealingPercent = 25,
    GhostburgerHealingMinimum = 6,
    GhostburgerHealingDuration = 7,
    SlateskinCancelSpeedDuration = 2.5,
    SlateskinShatterKnockback = 6,
    SlateskinShatterSize = 14,
    SlateskinHitSoundThreshold = 6,]========]},{[========[
    Sounds = {]========],[========[
    Sounds = {
        GhostburgerWindup = "rbxassetid://113525575193366",
        SlateskinActiveLoop = "rbxassetid://83151166587315",
        SlateskinEnd = "rbxassetid://75649380602073",
        BloxyColaWindup = {"rbxassetid://84344207851772","rbxassetid://88464995038897","rbxassetid://82878515473340"},
        GhostburgerEnd = {"rbxassetid://77760651094884","rbxassetid://122237979129223","rbxassetid://95741853261629"},
        SlateskinHit = {"rbxassetid://131853012520936","rbxassetid://80279367077659","rbxassetid://107845540138182","rbxassetid://126645405281636","rbxassetid://113742925052473"},
        SlateskinFootsteps = {"rbxassetid://86881527750058","rbxassetid://79474747445732","rbxassetid://101620947524081","rbxassetid://90316205955629"},
        SlateskinWindup = {"rbxassetid://138546408169272","rbxassetid://108460419648806","rbxassetid://99561387151942"},
        SlateskinManualCancel = {"rbxassetid://98299529792147","rbxassetid://100161749342866","rbxassetid://76509870750986"},]========]},{[========[
20% less speed & cannot sprint while eating.\n]========],[========[
Restores 25% of missing HP (minimum 6, capped at missing HP) over 7s.\n20% less speed & cannot sprint while eating.\n]========]},{[========[
20% less speed & cannot sprint while drinking.\n]========],[========[
Slateskin adds +1 hitbox priority. Cancelling shatters the stone and knocks nearby Killers back.\n20% less speed & cannot sprint while drinking.\n]========]}}},
{path=[========[
ReplicatedStorage/Assets/Survivors/Noob/Behavior]========],edits={{[========[
local v0 = {};]========],[========[
local v0 = {};
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport);]========]},{[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);]========],[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                NoobSupport.Sound(v12, "BloxyColaWindup");]========]},{[========[
if not v12.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v12) then]========]},{[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);]========],[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                NoobSupport.Sound(v21, "SlateskinWindup");]========]},{[========[
if not v21.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v21) then]========]},{[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);]========],[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                NoobSupport.Sound(v24, "GhostburgerWindup");]========]},{[========[
if not v24.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v24) then]========]},{[========[
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });]========],[========[
                    NoobSupport.CancelSlate(v21);]========]},{[========[
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========],[========[
                            local appliedSlate = v21.SlateskinEffect;
                            NoobSupport.SlateApplied(v21, appliedSlate);
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========]},{[========[
if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then]========],[========[
if appliedSlate and v21.SlateskinEffect == appliedSlate then
                                    if NoobSupport.NaturalSlate(v21, appliedSlate) then]========]},{[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);]========],[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        NoobSupport.GhostHeal(v24);
                        task.delay(v24.Config.GhostburgerInvisibilityTime, function() NoobSupport.Sound(v24, "GhostburgerEnd") end);]========]}}},
{path=[========[
ReplicatedStorage/Modules/StatusEffects/Slateskin]========],edits={{[========[
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)]========],[========[
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport)]========]},{[========[
if game["Run Service"]:IsServer() and not p1.LimbData then]========],[========[
if game["Run Service"]:IsServer() and not p1.LimbData then
        NoobSupport.PriorityOn(p1)]========]},{[========[
p1.Cancelled = true]========],[========[
p1.NoobBroken = true
                    p1.Cancelled = true]========]},{[========[
		Util:ApplyOverheal(p2.Player, 0)]========],[========[
        NoobSupport.SlateRemoved(p2)
		Util:ApplyOverheal(p2.Player, 0)]========]},{[========[
			p1.OverhealConnection =]========],[========[
            p1.NoobLastOverheal = Humanoid:GetAttribute("Overheal") or 0
			p1.OverhealConnection =]========]},{[========[
local Overheal = Humanoid:GetAttribute("Overheal")]========],[========[
local Overheal = Humanoid:GetAttribute("Overheal")
                local lost = (p1.NoobLastOverheal or 0) - (Overheal or 0)
                p1.NoobLastOverheal = Overheal or 0
                if p1.NoobActor and lost >= (p1.NoobActor.Config.SlateskinHitSoundThreshold or 6) then NoobSupport.Sound(p1.NoobActor, "SlateskinHit") end]========]}}},
{path=[========[
ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]========],edits={{[========[
local n1 = 0]========],[========[
local rank = LocalPlayer:GetAttribute("Rank")
    if type(rank) == "number" then return rank end
    local n1 = 0]========]},{[========[
clone.Title.Visible = p2.Title]========],[========[
clone.Title.Visible = p2.Title ~= nil and p2.Title ~= false]========]},{[========[
clone2.Title.Visible = v.Title]========],[========[
clone2.Title.Visible = v.Title ~= nil and v.Title ~= false]========]},{[========[
clone.LayoutOrder = tonumber(p2.LayoutOrder)]========],[========[
clone.LayoutOrder = tonumber(p2.LayoutOrder) or 0]========]},{[========[
clone.ZIndex = -clone.LayoutOrder]========],[========[
clone.ZIndex = 1]========]},{[========[
clone.Execute.Visible = p2.Executable]========],[========[
clone.Execute.Visible = p2.Executable == true]========]},{[========[
clone.Execute.MouseButton1Click:Connect]========],[========[
clone.Execute.Activated:Connect]========]},{[========[
for _, v in pairs(v21) do
			createCommandUI(v)
		end]========],[========[
for _, v in pairs(type(v21) == "table" and v21 or {}) do
            local ok, err = pcall(createCommandUI, v)
            if not ok then warn("Command panel row failed: " .. tostring(err)) end
        end]========]}}},
{path=[========[
ReplicatedStorage/Modules/GameplayPolish]========],edits={{[========[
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
function Support.RecoveryFraction(remaining)return 1-(1-math.clamp(remaining,0,1))^2 end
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
 local smooth,previous,blend,phase=0,0,0,0
 local TweenService=game:GetService("TweenService")
 local function renderDrain(image,fraction,pulse)
  if not image then return end
  image.Visible=ui.Visible and sprinting.Stamina>(sprinting.MinStamina or 0)
  image.ImageTransparency=1-.65*pulse
  local base=image:FindFirstChildOfClass("UIGradient")
  local fill=image:FindFirstChild("Fill")
  local gradient=fill and fill:FindFirstChildOfClass("UIGradient")
  local edge=math.clamp(fraction,0,.999)
  local mask=fraction<=.001 and NumberSequence.new(1)or NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(edge,0),NumberSequenceKeypoint.new(edge,1),NumberSequenceKeypoint.new(1,1)})
  if base then base.Transparency=mask;base.Color=ColorSequence.new(Color3.new(1,1,1):Lerp(Color3.fromRGB(147,147,147),pulse))end
  if gradient then gradient.Transparency=mask;gradient.Color=ColorSequence.new(Color3.new(0,0,0):Lerp(Color3.new(1,1,1),pulse))end
 end
 local cloneLabel=nil
 local alive=true
 local function cleanup()
  if not alive then return end
  alive=false
  for _,connection in connections do connection:Disconnect()end
  for _,object in owned do object:Destroy()end
  if cloneLabel then cloneLabel:Destroy();cloneLabel=nil end
 end
 table.insert(connections,RunService.RenderStepped:Connect(function(dt)
  if not character.Parent or not ui.Parent then cleanup();return end
  local remaining=math.max(0,sprinting.timeUntilStaminaRecovers or 0)
  local increasing=remaining>0 and remaining>previous
  previous=remaining
  smooth+=(remaining-smooth)*math.min(dt*16,1)
  if increasing then phase+=dt;blend=(math.sin(phase*math.pi/.75-math.pi/2)+1)/2
  else blend=math.max(blend-dt/.75,0);phase=0 end
  local pulse=TweenService:GetValue(blend,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
  local fraction=Support.RecoveryFraction(smooth)
  if fraction<.01 then fraction=0 end
  renderDrain(drain,fraction,pulse)
  if central then
   central.Visible=ui.Visible and center.Visible and sprinting.Stamina>(sprinting.MinStamina or 0)
   central.Size=UDim2.fromScale(fraction/5,.005)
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
]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/Noob/Config]========],edits={{[========[
BloxyColaSpeedTime = 10]========],[========[
BloxyColaSpeedTime = 7]========]},{[========[
SlateskinPotionCooldown = 55]========],[========[
SlateskinPotionCooldown = 44]========]},{[========[
SlateskinSpeedDuration = 2]========],[========[
SlateskinSpeedDuration = 2.5]========]},{[========[
GhostburgerCooldown = 45]========],[========[
GhostburgerCooldown = 40]========]},{[========[
GhostburgerUndetectableTime = 10]========],[========[
GhostburgerUndetectableTime = 7]========]},{[========[
GhostburgerInvisibilityTime = 10]========],[========[
GhostburgerInvisibilityTime = 7]========]},{[========[
    EatingSpeedMultiplier = 0.8,]========],[========[
    EatingSpeedMultiplier = 0.8,
    GhostburgerHealingPercent = 25,
    GhostburgerHealingMinimum = 6,
    GhostburgerHealingDuration = 7,
    SlateskinCancelSpeedDuration = 2.5,
    SlateskinShatterKnockback = 6,
    SlateskinShatterSize = 14,
    SlateskinHitSoundThreshold = 6,]========]},{[========[
    Sounds = {]========],[========[
    Sounds = {
        GhostburgerWindup = "rbxassetid://113525575193366",
        SlateskinActiveLoop = "rbxassetid://83151166587315",
        SlateskinEnd = "rbxassetid://75649380602073",
        BloxyColaWindup = {"rbxassetid://84344207851772","rbxassetid://88464995038897","rbxassetid://82878515473340"},
        GhostburgerEnd = {"rbxassetid://77760651094884","rbxassetid://122237979129223","rbxassetid://95741853261629"},
        SlateskinHit = {"rbxassetid://131853012520936","rbxassetid://80279367077659","rbxassetid://107845540138182","rbxassetid://126645405281636","rbxassetid://113742925052473"},
        SlateskinFootsteps = {"rbxassetid://86881527750058","rbxassetid://79474747445732","rbxassetid://101620947524081","rbxassetid://90316205955629"},
        SlateskinWindup = {"rbxassetid://138546408169272","rbxassetid://108460419648806","rbxassetid://99561387151942"},
        SlateskinManualCancel = {"rbxassetid://98299529792147","rbxassetid://100161749342866","rbxassetid://76509870750986"},]========]},{[========[
20% less speed & cannot sprint while eating.\n]========],[========[
Restores 25% of missing HP (minimum 6, capped at missing HP) over 7s.\n20% less speed & cannot sprint while eating.\n]========]},{[========[
20% less speed & cannot sprint while drinking.\n]========],[========[
Slateskin adds +1 hitbox priority. Cancelling shatters the stone and knocks nearby Killers back.\n20% less speed & cannot sprint while drinking.\n]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/Noob/Behavior]========],edits={{[========[
local v0 = {};]========],[========[
local v0 = {};
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport);]========]},{[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);]========],[========[
v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                NoobSupport.Sound(v12, "BloxyColaWindup");]========]},{[========[
if not v12.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v12) then]========]},{[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);]========],[========[
v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                NoobSupport.Sound(v21, "SlateskinWindup");]========]},{[========[
if not v21.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v21) then]========]},{[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);]========],[========[
v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                NoobSupport.Sound(v24, "GhostburgerWindup");]========]},{[========[
if not v24.Rig.Parent then]========],[========[
if not NoobSupport.Alive(v24) then]========]},{[========[
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });]========],[========[
                    NoobSupport.CancelSlate(v21);]========]},{[========[
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========],[========[
                            local appliedSlate = v21.SlateskinEffect;
                            NoobSupport.SlateApplied(v21, appliedSlate);
                            task.delay(v21.Config.SlateskinEffectDuration, function()]========]},{[========[
if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then]========],[========[
if appliedSlate and v21.SlateskinEffect == appliedSlate then
                                    if NoobSupport.NaturalSlate(v21, appliedSlate) then]========]},{[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);]========],[========[
v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        NoobSupport.GhostHeal(v24);
                        task.delay(v24.Config.GhostburgerInvisibilityTime, function() NoobSupport.Sound(v24, "GhostburgerEnd") end);]========]}}}}
local helperSource=[========[
local Modules=game.ReplicatedStorage.Modules
local Util=require(Modules.Util)
local Sounds=require(Modules.Sounds)
local Statuses=require(Modules.Statuses)
local Hitboxes=require(Modules.Hitboxes)
local RunService=game:GetService("RunService")
local Support={}
function Support.Alive(actor)
 local rig=actor and actor.Rig
 local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 return rig and rig.Parent and hum and hum.Health>0
end
function Support.Sound(actor,key,options)
 if not Support.Alive(actor)then return end
 local id=actor.Config.Sounds and actor.Config.Sounds[key]
 if not id then return end
 options=options or {};options.Parent=options.Parent or actor.Rig.PrimaryPart
 local ok,result=pcall(Sounds.Play,Sounds,id,options)
 return ok and result or nil
end
function Support.HealBudget(health,maximum,percent,minimum)
 local missing=math.max(0,maximum-health)
 return math.min(missing,math.max(missing*math.max(0,percent)/100,math.max(0,minimum)))
end
function Support.GhostHeal(actor)
 if not Support.Alive(actor)then return end
 local rig=actor.Rig;local hum=rig:FindFirstChildOfClass("Humanoid");local config=actor.Config
 local budget=Support.HealBudget(hum.Health,hum.MaxHealth,config.GhostburgerHealingPercent or 25,config.GhostburgerHealingMinimum or 6)
 if budget<=0 then return end
 local duration=config.GhostburgerHealingDuration or 7
 if duration<=0 then Util:Heal(hum,budget,actor.Player);return end
 task.spawn(function()
  local elapsed=0
  while elapsed<duration do
   local dt=RunService.Heartbeat:Wait()
   if not Support.Alive(actor)or hum.Parent~=rig or hum.Health>=hum.MaxHealth then return end
   local step=math.min(dt,duration-elapsed);elapsed+=step
   Util:Heal(hum,math.min(budget*step/duration,hum.MaxHealth-hum.Health),actor.Player)
  end
 end)
end
function Support.SlateApplied(actor,effect)
 if not effect then actor:SetCooldownOf("SlateskinPotion",actor.Config.SlateskinPotionCooldown);return end
 effect.NoobActor=actor
 effect.NoobLoopSound=Support.Sound(actor,"SlateskinActiveLoop",{Looped=true})
 local rig=actor.Rig
 effect.NoobPriorFootstep=rig:GetAttribute("FootstepOverride")
 rig:SetAttribute("FootstepOverride","SlateskinFootsteps")
end
function Support.Shockwave(actor)
 if not Support.Alive(actor)or not actor.Rig.PrimaryPart then return end
 local root=actor.Rig.PrimaryPart;local origin=root.Position;local config=actor.Config
 Hitboxes:CreateHitbox(actor.Player,{Damage=0,Time=.1,HitMultiple=true,Team="Killers",PredictVelocity=false,Size=Vector3.new(1,1,1)*(config.SlateskinShatterSize or 14),Shape=Enum.PartType.Ball,Knockback=function(target)
  local delta=(target:GetPivot().Position-origin)*Vector3.new(1,0,1)
  return(delta.Magnitude>.1 and delta.Unit or root.CFrame.LookVector)*(config.SlateskinShatterKnockback or 6)
 end})
 local ring=Instance.new("Part");ring.Name="NoobSlateskinShockwave";ring.Shape=Enum.PartType.Cylinder
 ring.Size=Vector3.new(.12,.2,.2);ring.CFrame=CFrame.new(origin)*CFrame.Angles(0,0,math.pi/2)
 ring.Anchored=true;ring.CanCollide=false;ring.CanTouch=false;ring.CanQuery=false;ring.Material=Enum.Material.Neon;ring.Color=Color3.fromRGB(160,185,220);ring.Transparency=.55;ring.Parent=workspace:FindFirstChild("Map")or workspace
 local size=config.SlateskinShatterSize or 14
 game:GetService("TweenService"):Create(ring,TweenInfo.new(.35),{Size=Vector3.new(.12,size,size),Transparency=1}):Play()
 game:GetService("Debris"):AddItem(ring,.4)
 for i=1,8 do
  local angle=i*math.pi/4
  local shard=Instance.new("Part");shard.Name="NoobSlateShard";shard.Size=Vector3.new(.3,.35,.3)
  shard.Anchored=true;shard.CanCollide=false;shard.CanTouch=false;shard.CanQuery=false;shard.Material=Enum.Material.Slate;shard.Color=Color3.fromRGB(99,95,98)
  shard.CFrame=CFrame.new(origin+Vector3.new(math.cos(angle),0,math.sin(angle)));shard.Parent=ring.Parent
  game:GetService("TweenService"):Create(shard,TweenInfo.new(.35),{CFrame=shard.CFrame*CFrame.new(math.cos(angle)*2,-1,math.sin(angle)*2),Transparency=1}):Play()
  game:GetService("Debris"):AddItem(shard,.4)
 end
end
function Support.CancelSlate(actor)
 local effect=actor.SlateskinEffect
 if not effect then return end
 local active=not effect.Cancelled
 effect.NoobManualCancelled=true;actor.SlateskinEffect=nil
 Statuses:RemoveStatus(actor.Player,"Slateskin")
 actor:SetCooldownOf("SlateskinPotion",actor.Config.SlateskinPotionCooldown)
 if active and Support.Alive(actor)then
  Statuses:ApplyStatus(actor.Player,"Speed",{Level=1,Duration=actor.Config.SlateskinCancelSpeedDuration or 2.5})
  Support.Sound(actor,"SlateskinManualCancel");Support.Shockwave(actor)
 end
end
function Support.NaturalSlate(actor,effect)
 return effect and Support.Alive(actor)and not effect.NoobManualCancelled and not effect.NoobBroken and(not effect.Cancelled or effect.NoobEndedNaturally)
end
function Support.PriorityOn(effect)
 if effect.NoobPriorityActive then return end
 local rig=effect.Character
 effect.NoobPriorityBefore=rig:GetAttribute("HitboxPriority")
 effect.NoobPriorityApplied=(tonumber(effect.NoobPriorityBefore)or 1)+1
 effect.NoobPriorityActive=true;rig:SetAttribute("HitboxPriority",effect.NoobPriorityApplied)
end
function Support.PriorityOff(effect)
 if not effect.NoobPriorityActive then return end
 effect.NoobPriorityActive=nil
 local rig=effect.Character;local current=rig:GetAttribute("HitboxPriority")
 if current==effect.NoobPriorityApplied then rig:SetAttribute("HitboxPriority",effect.NoobPriorityBefore)
 elseif type(current)=="number"then rig:SetAttribute("HitboxPriority",current-1)end
end
function Support.SlateRemoved(effect)
 Support.PriorityOff(effect)
 effect.NoobEndedNaturally=not effect.NoobBroken and not effect.NoobManualCancelled and(effect.TimePast or 0)>=(effect.TimeRequired or (effect.Data and effect.Data.Duration) or 6)-.05
 if effect.NoobLoopSound then effect.NoobLoopSound:Destroy();effect.NoobLoopSound=nil end
 local actor=effect.NoobActor
 if actor then
  if actor.Rig:GetAttribute("FootstepOverride")=="SlateskinFootsteps"then actor.Rig:SetAttribute("FootstepOverride",effect.NoobPriorFootstep)end
  if not effect.NoobManualCancelled then Support.Sound(actor,"SlateskinEnd")end
 end
end
return Support
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("NoobSupport")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different NoobSupport helper exists. Nothing changed.")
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
if #planned==0 and existing then print("Noob and HUD update already installed.");return end
local backup=Instance.new("Folder");backup.Name="NoobHUDBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="NoobSupport";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Noob kit, command panel and stamina recovery visuals updated. Save and restart Play. Backup: "..backup:GetFullName())

end
setup();install();install()
assert(game.ReplicatedStorage.Assets.Survivors.Noob.Config.Source==[========[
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
return v0;]========])
assert(game.ReplicatedStorage.Assets.Survivors.Noob.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport);
local v1 = require(game.ReplicatedStorage.Modules.Util);
local v2 = require(game.ReplicatedStorage.Modules.Statuses);
local v3 = require(game.ReplicatedStorage.Modules.Network);
local v4 = require(game.ReplicatedStorage.Modules.Sounds);
local v5 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local function v11(v6, v7, v8, ...) --[[ Line: 10 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 11 ]]
        -- upvalues: v8 (copy), v6 (copy)
        if v8.Behavior[v6] then
            v8.Behavior[v6](v8.Behavior, v8);
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v7, v6, l_result_0)));
    end;
end;
v0.Abilities = {
    BloxyCola = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://133994175153795", 
        Callback = function(v12, _) --[[ Line: 27 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v5 (copy), v4 (copy), v2 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                local l_StackingThreshold_0 = require(game.ReplicatedStorage.Assets.Items.BloxyCola.Config).StackingThreshold;
                v12.AbilitiesDisabled = true;
                v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                NoobSupport.Sound(v12, "BloxyColaWindup");
                task.delay(1.6, function() --[[ Line: 36 ]]
                    -- upvalues: v12 (copy)
                    v12:ChangeExpression("Drinking", 0.85);
                end);
                task.delay(2.45, function() --[[ Line: 41 ]]
                    -- upvalues: v12 (copy), v11 (ref), v5 (ref), v4 (ref), v2 (ref)
                    if not NoobSupport.Alive(v12) then
                        return;
                    else
                        v11("OnBloxyConsumed", ("%*/OnBloxyConsumed"):format(script.Parent), v12);
                        if v12.Rig:GetAttribute("SpeedDisabled") then
                            v5:IncrementAchievementProgress(v12.Player, "NoobDumb");
                            v4:Play("rbxassetid://8090403894", {
                                Parent = v12.Rig.PrimaryPart
                            });
                            return;
                        else
                            v2:ApplyStatus(v12.Player, "Speed", {
                                Level = 1, 
                                Duration = v12.Config.BloxyColaSpeedTime
                            });
                            v2:RemoveStatus(v12.Player, "Slowness");
                            return;
                        end;
                    end;
                end);
                task.delay(5, function() --[[ Line: 54 ]]
                    -- upvalues: v12 (copy)
                    v12.AbilitiesDisabled = false;
                end);
                task.spawn(function() --[[ Line: 59 ]]
                    -- upvalues: v12 (copy), v5 (ref), l_StackingThreshold_0 (copy)
                    local v15 = os.clock();
                    local v16 = 0;
                    local l_Position_0 = v12.Rig.PrimaryPart.Position;
                    while os.clock() - v15 <= v12.Config.BloxyColaSpeedTime do
                        local v18 = game["Run Service"].Heartbeat:Wait();
                        v16 = v16 + (v12.Rig.PrimaryPart.Velocity * Vector3.new(1, 0, 1, 0) * v18).Magnitude;
                    end;
                    local v19 = v12.Config.BloxyColaAwardThreshold or 140;
                    if (v12.Rig.PrimaryPart.Position - l_Position_0).Magnitude > 220 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobQuick");
                    end;
                    if v19 < v16 then
                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v12.Player, {
                            Action = ("Ran more than %* studs with Bloxy Cola"):format(v19), 
                            RewardType = "Survivalist"
                        });
                    end;
                    if v12.LastDrankCola and os.clock() - v12.LastDrankCola <= l_StackingThreshold_0 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobCola");
                    end;
                    v12.LastDrankCola = os.clock();
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v12.Animations.Drinking1:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinking", true);
                    local l_v1_SpeedMultiplier_0 = v1:CreateSpeedMultiplier(v12.Player, 1, "DrinkingCola");
                    game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                        Value = v12.Config.DrinkingColaSpeedMultiplier
                    }):Play();
                    task.delay(2.45, function() --[[ Line: 101 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_0 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinking", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_0, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    SlateskinPotion = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://133354880475554", 
        Callback = function(v21, v22) --[[ Line: 115 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v11 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                if v21.SlateskinEffect then
                    NoobSupport.CancelSlate(v21);
                    return "Cancel";
                else
                    v21.AbilitiesDisabled = true;
                    v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                NoobSupport.Sound(v21, "SlateskinWindup");
                    v21:SetCooldownOf("SlateskinPotion", 2.5);
                    task.delay(0.8, function() --[[ Line: 135 ]]
                        -- upvalues: v21 (copy)
                        v21:ChangeExpression("Drinking", 0.85);
                    end);
                    task.delay(1.2, function() --[[ Line: 140 ]]
                        -- upvalues: v21 (copy), v11 (ref), v2 (ref)
                        if not NoobSupport.Alive(v21) then
                            return;
                        else
                            v11("OnSlateConsumed", ("%*/OnSlateConsumed"):format(script.Parent), v21);
                            v21.SlateskinEffect = v2:ApplyStatus(v21.Player, "Slateskin", {
                                Level = v21.Config.SlateskinLevel, 
                                Duration = v21.Config.SlateskinEffectDuration
                            });
                            local appliedSlate = v21.SlateskinEffect;
                            NoobSupport.SlateApplied(v21, appliedSlate);
                            task.delay(v21.Config.SlateskinEffectDuration, function() --[[ Line: 146 ]]
                                -- upvalues: v21 (ref), v2 (ref)
                                if appliedSlate and v21.SlateskinEffect == appliedSlate then
                                    if NoobSupport.NaturalSlate(v21, appliedSlate) then
                                        v2:ApplyStatus(v21.Player, "Speed", {
                                            Level = 2, 
                                            Duration = v21.Config.SlateskinSpeedDuration
                                        });
                                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v21.Player, {
                                            Action = "Slateskin effect ended naturally", 
                                            RewardType = "Survivalist"
                                        });
                                    end;
                                    v21.SlateskinEffect = nil;
                                    v21:SetCooldownOf("SlateskinPotion", v21.Config.SlateskinPotionCooldown);
                                end;
                            end);
                            return;
                        end;
                    end);
                    task.delay(2.5, function() --[[ Line: 168 ]]
                        -- upvalues: v21 (copy)
                        v21.AbilitiesDisabled = false;
                    end);
                    return "Drink";
                end;
            else
                if game["Run Service"]:IsClient() and v22 == "Drink" then
                    v21.Animations.Drinking2:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", true);
                    local l_v1_SpeedMultiplier_1 = v1:CreateSpeedMultiplier(v21.Player, 1, "DrinkingSlateskin");
                    game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                        Value = v21.Config.DrinkingSlateskinSpeedMultiplier
                    }):Play();
                    task.delay(1.2, function() --[[ Line: 185 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_1 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_1, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    Ghostburger = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://112547374697556", 
        Callback = function(v24, _) --[[ Line: 199 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v4 (copy), v2 (copy), v0 (copy), v5 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                v24.AbilitiesDisabled = true;
                v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                NoobSupport.Sound(v24, "GhostburgerWindup");
                task.delay(0.5, function() --[[ Line: 208 ]]
                    -- upvalues: v24 (copy)
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.4);
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.3);
                    task.wait(0.2);
                    v24:ChangeExpression("Eating", 1);
                end);
                task.delay(1.6, function() --[[ Line: 223 ]]
                    -- upvalues: v24 (copy), v4 (ref)
                    local l_PrimaryPart_0 = v24.Rig.PrimaryPart;
                    if l_PrimaryPart_0 then
                        v4:Play(v24.Config.Sounds.GhostburgerEffect, {
                            Parent = l_PrimaryPart_0, 
                            Position = l_PrimaryPart_0.Position
                        });
                    end;
                end);
                task.delay(2, function() --[[ Line: 231 ]]
                    -- upvalues: v24 (copy), v11 (ref), v2 (ref), v0 (ref), v5 (ref)
                    if not NoobSupport.Alive(v24) then
                        return;
                    else
                        v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        NoobSupport.GhostHeal(v24);
                        task.delay(v24.Config.GhostburgerInvisibilityTime, function() NoobSupport.Sound(v24, "GhostburgerEnd") end);
                        v2:ApplyStatus(v24.Player, "Undetectable", {
                            Level = 1, 
                            Duration = v24.Config.GhostburgerUndetectableTime
                        });
                        v2:ApplyStatus(v24.Player, "Invisibility", {
                            Level = 4, 
                            Duration = v24.Config.GhostburgerInvisibilityTime
                        });
                        if v0:NeedsToHide(v24) then
                            require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v24.Player, {
                                Action = "Hid with Ghostburger", 
                                RewardType = "Survivalist"
                            });
                            v5:IncrementAchievementProgress(v24.Player, "NoobGenius");
                        end;
                        return;
                    end;
                end);
                task.delay(5, function() --[[ Line: 255 ]]
                    -- upvalues: v24 (copy)
                    v24.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v24.Animations.Eating:Play();
                    v3:FireConnection("DisableSprinting", "NoobGhostBurger", true);
                    local l_v1_SpeedMultiplier_2 = v1:CreateSpeedMultiplier(v24.Player, 1, "EatingGhostburger");
                    game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                        Value = v24.Config.EatingSpeedMultiplier
                    }):Play();
                    task.delay(2, function() --[[ Line: 269 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_2 (copy)
                        v3:FireConnection("DisableSprinting", "NoobGhostBurger", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_2, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }
};
v0.OnGhostBegin = function(_, v29) --[[ Line: 280 ]] --[[ Name: OnGhostBegin ]]
    if v29.Rig and v29.Rig.Parent then
        v29.Rig.Ghostburger.Transparency = 0.1;
    end;
end;
v0.OnGhostConsumed = function(_, v31) --[[ Line: 286 ]] --[[ Name: OnGhostConsumed ]]
    if v31.Rig and v31.Rig.Parent then
        v31.Rig.Ghostburger.Transparency = 1;
    end;
end;
v0.OnBloxyBegin = function(_, v33) --[[ Line: 292 ]] --[[ Name: OnBloxyBegin ]]
    if v33.Rig and v33.Rig.Parent then
        v33.Rig.BloxyCola.Transparency = 0;
    end;
end;
v0.OnBloxyConsumed = function(_, v35) --[[ Line: 298 ]] --[[ Name: OnBloxyConsumed ]]
    if v35.Rig and v35.Rig.Parent then
        v35.Rig.BloxyCola.Transparency = 1;
    end;
end;
v0.OnSlateBegin = function(_, v37) --[[ Line: 304 ]] --[[ Name: OnSlateBegin ]]
    if v37.Rig and v37.Rig.Parent then
        v37.Rig.Slateskin.Transparency = 0.011;
    end;
end;
v0.OnSlateConsumed = function(_, v39) --[[ Line: 310 ]] --[[ Name: OnSlateConsumed ]]
    if v39.Rig and v39.Rig.Parent then
        v39.Rig.Slateskin.Transparency = 1;
    end;
end;
v0.NeedsToHide = function(_, v41) --[[ Line: 317 ]] --[[ Name: NeedsToHide ]]
    local l_Behavior_0 = v41.Behavior;
    local v43 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength - (os.clock() - l_Behavior_0.LastAuraApplied) or -1;
    local v44 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength and v43 > 0;
    local v45 = l_Behavior_0.AILastSeen and os.clock() - l_Behavior_0.AILastSeen < 2;
    return v44 or v45;
end;
v0.OnAuraRevealed = function(_, v47, v48, v49) --[[ Line: 327 ]] --[[ Name: OnAuraRevealed ]]
    local l_Behavior_1 = v47.Behavior;
    local v51 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[v48];
    local v52 = l_Behavior_1.LastAuraApplied and l_Behavior_1.CurrentAuraLength - (os.clock() - l_Behavior_1.LastAuraApplied) or -1;
    if v51 and v51.Rig.Parent.Name == "Killers" and v52 < v49 then
        l_Behavior_1.LastAuraApplied = os.clock();
        l_Behavior_1.CurrentAuraLength = v49;
    end;
end;
return v0;]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.Slateskin.Source==[========[
local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 5,
		Stackable = false,
		Description = "Gives the user overheal at the cost of being 45% slower.\n40 overheal is added for every level of this status.\nIf the overheal reaches 0 while still in effect, then the effect is forcibly cancelled.\nUser cannot be inflicted with Bleeding, Burning, Poisoned, Regeneration, Speed, or Vulnerable while in effect."
	}
}
local t2 = {
	"Bleeding",
	"Burning",
	"Poisoned",
	"Regeneration",
	"Speed",
	"Vulnerable",
	"Corrupted"
}
local _ = {
	Head = true,
	Torso = true,
	LeftArm = true,
	RightArm = true,
	LeftLeg = true,
	RightLeg = true
}
local Util = require(game.ReplicatedStorage.Modules.Util)
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport)

function t1.Applied(p1) -- line: 36
	-- upvalues: t2 (copy), Statuses (copy), Util (copy)
	if game["Run Service"]:IsServer() and not p1.LimbData then
        NoobSupport.PriorityOn(p1)
		for _, v in pairs(t2) do
			Statuses:RemoveStatus(p1.Player, v)
			p1.Character:SetAttribute(`{ v }Disabled`, true)
		end

		Util:ApplyOverheal(p1.Player, p1.Level * 40, true)

		if p1.Character.PrimaryPart then
			require(game.ReplicatedStorage.Modules.Sounds):Play("rbxassetid://11450310", {
				Parent = p1.Character.PrimaryPart
			})
		end

		p1.LimbData = {}
		p1.ClothingData = {}

		for _, descendant in pairs(p1.Character:GetDescendants()) do
			if descendant:IsA("BasePart") then
				local v11 = descendant.Name == "Handle"

				p1.LimbData[descendant] = {
					Color = descendant.Color,
					Material = descendant.Material,
					TextureId = v11 and (not not descendant:FindFirstChildOfClass("SpecialMesh") and descendant:FindFirstChildOfClass("SpecialMesh").TextureId) or nil,
					MeshTextureID = descendant:IsA("MeshPart") and descendant.TextureID or nil
				}
				descendant.Color = Color3.fromRGB(99, 95, 98)
				descendant.Material = Enum.Material.Slate

				if v11 and descendant:FindFirstChildOfClass("SpecialMesh") then
					descendant:FindFirstChildOfClass("SpecialMesh").TextureId = ""
				end

				if descendant:IsA("MeshPart") then
					descendant.TextureID = ""
				end
			elseif descendant:IsA("Pants") then
				p1.ClothingData[descendant] = {
					PantsTemplate = descendant.PantsTemplate
				}
				descendant.PantsTemplate = ""
			elseif descendant:IsA("Shirt") then
				p1.ClothingData[descendant] = {
					ShirtTemplate = descendant.ShirtTemplate
				}
				descendant.ShirtTemplate = ""
			elseif descendant:IsA("Decal") then
				p1.ClothingData[descendant] = {
					DecalId = descendant.Texture
				}
				descendant.Texture = ""
			end
		end

		if p1.Data.OnStart then
			task.spawn(p1.Data.OnStart)
		end

		local Humanoid = p1.Character:FindFirstChild("Humanoid")

		if Humanoid then
            p1.NoobLastOverheal = Humanoid:GetAttribute("Overheal") or 0
			p1.OverhealConnection = Humanoid:GetAttributeChangedSignal("Overheal"):Connect(function() -- line: 98
				-- upvalues: Humanoid (copy), p1 (copy), Statuses (copy)
				local Overheal = Humanoid:GetAttribute("Overheal")
                local lost = (p1.NoobLastOverheal or 0) - (Overheal or 0)
                p1.NoobLastOverheal = Overheal or 0
                if p1.NoobActor and lost >= (p1.NoobActor.Config.SlateskinHitSoundThreshold or 6) then NoobSupport.Sound(p1.NoobActor, "SlateskinHit") end

				if not Overheal or Overheal <= 0 then
					p1.NoobBroken = true
                    p1.Cancelled = true
					Statuses:RemoveStatus(p1.Player, "Slateskin")
				end
			end)

			return
		end
	elseif game["Run Service"]:IsClient() then
		local Util2 = require(game.ReplicatedStorage.Modules.Util)

		if not p1.SpeedMultiplier then
			p1.SpeedMultiplier = Util2:CreateSpeedMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		if not p1.FOVMultiplier then
			p1.FOVMultiplier = Util2:CreateFOVMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		local v14 = not p1.Data.Instant and 0.3 or 0

		game.TweenService:Create(p1.SpeedMultiplier, TweenInfo.new(v14), {
			Value = 0.55
		}):Play()
		game.TweenService:Create(p1.FOVMultiplier, TweenInfo.new(v14), {
			Value = 0.85
		}):Play()
	end
end
function t1.Removed(p2) -- line: 120
	-- upvalues: Util (copy), t2 (copy)
	if p2.OverhealConnection then
		p2.OverhealConnection:Disconnect()
		p2.OverhealConnection = nil
	end

	if game["Run Service"]:IsServer() then
        NoobSupport.SlateRemoved(p2)
		Util:ApplyOverheal(p2.Player, 0)

		for k, v in pairs(p2.LimbData or {}) do
			if v.TextureId and k:FindFirstChildOfClass("SpecialMesh") then
				k:FindFirstChildOfClass("SpecialMesh").TextureId = v.TextureId
			end

			if v.MeshTextureID and k:IsA("MeshPart") then
				k.TextureID = v.MeshTextureID
			end

			k.Color = v.Color
			k.Material = v.Material
		end

		for v18, v19 in p2.ClothingData or {} do
			if v18:IsA("Pants") then
				v18.PantsTemplate = v19.PantsTemplate
			elseif v18:IsA("Shirt") then
				v18.ShirtTemplate = v19.ShirtTemplate
			elseif v18:IsA("Decal") then
				v18.Texture = v19.DecalId
			end
		end

		if p2.Data.OnEnd then
			task.spawn(p2.Data.OnEnd)
		end

		for _, v in pairs(t2) do
			p2.Character:SetAttribute(`{ v }Disabled`, nil)
		end

		return
	end

	if game["Run Service"]:IsClient() then
		for _, v in pairs({
			p2.SpeedMultiplier,
			p2.FOVMultiplier
		}) do
			game.TweenService:Create(v, TweenInfo.new(1), {
				Value = 1
			}):Play()
			game.Debris:AddItem(v, 1)
		end

		p2.SpeedMultiplier = nil
		p2.FOVMultiplier = nil
	end
end

return t1

]========])
assert(game.ReplicatedStorage.Systems.Player.UI.Menus.ModPanel.Source==[========[
local t1 = {}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getGroupRank() -- line: 9
	-- upvalues: Players (copy)
	local LocalPlayer = Players.LocalPlayer

	if game:GetService("RunService"):IsStudio() then
		return 255
	end

	if workspace:GetAttribute("Testing") then
		return 255
	end

	if LocalPlayer.UserId <= 0 then
		return 255
	end

	if game.CreatorType == Enum.CreatorType.User and LocalPlayer.UserId == game.CreatorId then
		return 255
	end

	local rank = LocalPlayer:GetAttribute("Rank")
    if type(rank) == "number" then return rank end
    local n1 = 0

	if game.CreatorType == Enum.CreatorType.Group then
		pcall(function() -- line: 20
			-- upvalues: n1 (ref), LocalPlayer (copy)
			n1 = LocalPlayer:GetRankInGroup(game.CreatorId)
		end)
	end

	return n1
end
local function checkVIPOwner() -- line: 28
	-- upvalues: Players (copy)
	local LocalPlayer = Players.LocalPlayer

	return workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
end

function t1.Start(_) -- line: 34
	-- upvalues: ReplicatedStorage (copy), t1 (copy), Players (copy), getGroupRank (copy), UserInputService (copy)
	local Initializer = require(ReplicatedStorage.Initializer)
	local Network = require(ReplicatedStorage.Modules.Network)

	t1.ModMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("ModPanel", script.ModScreen)

	local Contents = t1.ModMenu.Menu.ModContainer.Contents
	local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations)
	local Templates = ReplicatedStorage.Systems.Player.UI.Menus.Settings.Templates
	local Templates2 = script.Templates

	task.spawn(function() -- line: 51
		-- upvalues: Players (copy), getGroupRank (copy), GroupRankTranslations (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Templates (copy), Network (copy), t1 (copy), UserInputService (copy)
		local LocalPlayer = Players.LocalPlayer
		local v18 = workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
		local v19 = getGroupRank()

		local function createCommandUI(p2) -- line: 57
			-- upvalues: v18 (copy), GroupRankTranslations (copy), v19 (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Players (copy), Templates (copy), Network (copy)
			if p2.RequiredRank and ((not v18 or not p2.AllowedInVIP) and (GroupRankTranslations[p2.RequiredRank] or (tonumber(p2.RequiredRank) or 255)) > v19) then
				return
			end

			local clone = Templates2.Command:Clone()

			clone.Title.Visible = p2.Title ~= nil and p2.Title ~= false
			clone.Title.Text = tostring(p2.Title)
			clone.LayoutOrder = tonumber(p2.LayoutOrder) or 0
			clone.ZIndex = 1
			clone.Parent = Contents

			if p2.DisplayedAttribute then
				clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				workspace:GetAttributeChangedSignal((tostring(p2.DisplayedAttribute))):Connect(function() -- line: 79
					-- upvalues: clone (copy), p2 (copy)
					clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				end)
			end

			local t2 = {}
			local t3 = {}

			local function resetParamsToDefault() -- line: 86
				-- upvalues: p2 (copy), t2 (copy), t3 (copy)
				for k, v in pairs(p2.Parameters or {}) do
					t2[k] = v.DefaultValue
				end

				for _, v in pairs(t3) do
					v.Value = v.DefaultValue
					v:OnUpdate()
				end
			end

			resetParamsToDefault()

			for k, v in pairs(p2.Parameters or {}) do
				local v33 = Templates2:FindFirstChild(`{ tostring(v.Type) }Parameter`)

				if v33 then
					local clone2 = v33:Clone()

					clone2.LayoutOrder = k + 10
					clone2.Title.Visible = v.Title ~= nil and v.Title ~= false
					clone2.Title.Text = tostring(v.Title)
					clone2.Parent = clone

					local v35 = ({
						Textbox = "String"
					})[v.Type] or v.Type

					if v35 then
						local v36 = Instance.new(`{ v35 }Value`)

						v36.Value = v.DefaultValue or v36.Value
						v36.Parent = clone2

						for k2, v2 in pairs(v.Metadata or {}) do
							local v39 = v2
							local SharedModeratorCommands = require(ReplicatedStorage.Modules.Misc.SharedModeratorCommands)

							v36:SetAttribute(k2, typeof(v39) == "function" and v39() or (typeof(v39) == "string" and (not not SharedModeratorCommands[v39] and SharedModeratorCommands[v39]()) or v39))
						end

						if tostring(v.Title):find("Player") then
							local function updateOptions() -- line: 127
								-- upvalues: v (copy), Players (copy), v36 (copy)
								local v51 = v.Metadata and (not not v.Metadata.AllPlayersOptionDisabled and {}) or { "All" }

								for _, player in pairs(Players:GetPlayers()) do
									table.insert(v51, player.Name)
								end

								local v54 = table.concat(v51, "|")

								v36:SetAttribute("Options", v54)
							end

							updateOptions()
							Players.PlayerAdded:Connect(updateOptions)
							Players.PlayerRemoving:Connect(updateOptions)
						end

						local v42 = Templates:FindFirstChild((tostring(v.Type)))

						if v42 then
							local v43 = require(v42):CreateSettingUI(v36, clone2, function(p3) -- line: 147
								-- upvalues: t2 (copy), k (copy), p2 (copy), ReplicatedStorage (copy), p2 (copy), resetParamsToDefault (copy)
								t2[k] = p3

								if not p2.Executable then
									require(ReplicatedStorage.Modules.Network):FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))

									if p2.ResetOnExecution then
										resetParamsToDefault()
									end
								end
							end)

							v43:OnUpdate()
							v43.DefaultValue = v.DefaultValue
							table.insert(t3, v43)
						end
					end
				end
			end

			local Sounds = require(ReplicatedStorage.Modules.Sounds)

			clone.Execute.Visible = p2.Executable == true
			clone.Execute.Title.Text = p2.ExecuteTitle or "Execute"
			clone.Execute.Activated:Connect(function() -- line: 162
				-- upvalues: Network (copy), p2 (copy), t2 (copy), Sounds (copy), p2 (copy), resetParamsToDefault (copy)
				Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))
				Sounds:Play("switch")

				if p2.ResetOnExecution then
					resetParamsToDefault()
				end
			end)
			clone.Execute.MouseEnter:Connect(function() -- line: 167
				-- upvalues: Sounds (copy)
				Sounds:Play("hover")
			end)
			clone.Execute.MouseLeave:Connect(function() -- line: 168
				-- upvalues: Sounds (copy)
				Sounds:Play("hoverEnd")
			end)
		end

		local v21 = Network:FireServerConnection("GetCommandData", "REMOTE_FUNCTION")

		for _, v in pairs(type(v21) == "table" and v21 or {}) do
            local ok, err = pcall(createCommandUI, v)
            if not ok then warn("Command panel row failed: " .. tostring(err)) end
        end

		if v18 or v19 >= (GroupRankTranslations.Moderator or 200) then
			local Icon = require(ReplicatedStorage.Modules.Icon)

			require(ReplicatedStorage.Modules.Device)

			local v25 = Icon.new()

			v25:setOrder(1)
			v25:oneClick(true)
			v25:setLabel("Command Panel")
			v25:bindEvent("deselected", function() -- line: 192
				-- upvalues: t1 (copy)
				t1.ModMenu:ToggleMenu()
			end)
			UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 197
				-- upvalues: t1 (copy)
				if gameProcessed then
					return
				end

				if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonStart then
					t1.ModMenu:ToggleMenu()
				end
			end)
		end
	end)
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
function Support.RecoveryFraction(remaining)return 1-(1-math.clamp(remaining,0,1))^2 end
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
 local smooth,previous,blend,phase=0,0,0,0
 local TweenService=game:GetService("TweenService")
 local function renderDrain(image,fraction,pulse)
  if not image then return end
  image.Visible=ui.Visible and sprinting.Stamina>(sprinting.MinStamina or 0)
  image.ImageTransparency=1-.65*pulse
  local base=image:FindFirstChildOfClass("UIGradient")
  local fill=image:FindFirstChild("Fill")
  local gradient=fill and fill:FindFirstChildOfClass("UIGradient")
  local edge=math.clamp(fraction,0,.999)
  local mask=fraction<=.001 and NumberSequence.new(1)or NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(edge,0),NumberSequenceKeypoint.new(edge,1),NumberSequenceKeypoint.new(1,1)})
  if base then base.Transparency=mask;base.Color=ColorSequence.new(Color3.new(1,1,1):Lerp(Color3.fromRGB(147,147,147),pulse))end
  if gradient then gradient.Transparency=mask;gradient.Color=ColorSequence.new(Color3.new(0,0,0):Lerp(Color3.new(1,1,1),pulse))end
 end
 local cloneLabel=nil
 local alive=true
 local function cleanup()
  if not alive then return end
  alive=false
  for _,connection in connections do connection:Disconnect()end
  for _,object in owned do object:Destroy()end
  if cloneLabel then cloneLabel:Destroy();cloneLabel=nil end
 end
 table.insert(connections,RunService.RenderStepped:Connect(function(dt)
  if not character.Parent or not ui.Parent then cleanup();return end
  local remaining=math.max(0,sprinting.timeUntilStaminaRecovers or 0)
  local increasing=remaining>0 and remaining>previous
  previous=remaining
  smooth+=(remaining-smooth)*math.min(dt*16,1)
  if increasing then phase+=dt;blend=(math.sin(phase*math.pi/.75-math.pi/2)+1)/2
  else blend=math.max(blend-dt/.75,0);phase=0 end
  local pulse=TweenService:GetValue(blend,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
  local fraction=Support.RecoveryFraction(smooth)
  if fraction<.01 then fraction=0 end
  renderDrain(drain,fraction,pulse)
  if central then
   central.Visible=ui.Visible and center.Visible and sprinting.Stamina>(sprinting.MinStamina or 0)
   central.Size=UDim2.fromScale(fraction/5,.005)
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
]========])
assert(game.ServerStorage.Assets.Survivors.Noob.Config.Source==[========[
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
return v0;]========])
assert(game.ServerStorage.Assets.Survivors.Noob.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport);
local v1 = require(game.ReplicatedStorage.Modules.Util);
local v2 = require(game.ReplicatedStorage.Modules.Statuses);
local v3 = require(game.ReplicatedStorage.Modules.Network);
local v4 = require(game.ReplicatedStorage.Modules.Sounds);
local v5 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local function v11(v6, v7, v8, ...) --[[ Line: 10 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 11 ]]
        -- upvalues: v8 (copy), v6 (copy)
        if v8.Behavior[v6] then
            v8.Behavior[v6](v8.Behavior, v8);
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v7, v6, l_result_0)));
    end;
end;
v0.Abilities = {
    BloxyCola = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://133994175153795", 
        Callback = function(v12, _) --[[ Line: 27 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v5 (copy), v4 (copy), v2 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                local l_StackingThreshold_0 = require(game.ReplicatedStorage.Assets.Items.BloxyCola.Config).StackingThreshold;
                v12.AbilitiesDisabled = true;
                v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                NoobSupport.Sound(v12, "BloxyColaWindup");
                task.delay(1.6, function() --[[ Line: 36 ]]
                    -- upvalues: v12 (copy)
                    v12:ChangeExpression("Drinking", 0.85);
                end);
                task.delay(2.45, function() --[[ Line: 41 ]]
                    -- upvalues: v12 (copy), v11 (ref), v5 (ref), v4 (ref), v2 (ref)
                    if not NoobSupport.Alive(v12) then
                        return;
                    else
                        v11("OnBloxyConsumed", ("%*/OnBloxyConsumed"):format(script.Parent), v12);
                        if v12.Rig:GetAttribute("SpeedDisabled") then
                            v5:IncrementAchievementProgress(v12.Player, "NoobDumb");
                            v4:Play("rbxassetid://8090403894", {
                                Parent = v12.Rig.PrimaryPart
                            });
                            return;
                        else
                            v2:ApplyStatus(v12.Player, "Speed", {
                                Level = 1, 
                                Duration = v12.Config.BloxyColaSpeedTime
                            });
                            v2:RemoveStatus(v12.Player, "Slowness");
                            return;
                        end;
                    end;
                end);
                task.delay(5, function() --[[ Line: 54 ]]
                    -- upvalues: v12 (copy)
                    v12.AbilitiesDisabled = false;
                end);
                task.spawn(function() --[[ Line: 59 ]]
                    -- upvalues: v12 (copy), v5 (ref), l_StackingThreshold_0 (copy)
                    local v15 = os.clock();
                    local v16 = 0;
                    local l_Position_0 = v12.Rig.PrimaryPart.Position;
                    while os.clock() - v15 <= v12.Config.BloxyColaSpeedTime do
                        local v18 = game["Run Service"].Heartbeat:Wait();
                        v16 = v16 + (v12.Rig.PrimaryPart.Velocity * Vector3.new(1, 0, 1, 0) * v18).Magnitude;
                    end;
                    local v19 = v12.Config.BloxyColaAwardThreshold or 140;
                    if (v12.Rig.PrimaryPart.Position - l_Position_0).Magnitude > 220 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobQuick");
                    end;
                    if v19 < v16 then
                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v12.Player, {
                            Action = ("Ran more than %* studs with Bloxy Cola"):format(v19), 
                            RewardType = "Survivalist"
                        });
                    end;
                    if v12.LastDrankCola and os.clock() - v12.LastDrankCola <= l_StackingThreshold_0 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobCola");
                    end;
                    v12.LastDrankCola = os.clock();
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v12.Animations.Drinking1:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinking", true);
                    local l_v1_SpeedMultiplier_0 = v1:CreateSpeedMultiplier(v12.Player, 1, "DrinkingCola");
                    game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                        Value = v12.Config.DrinkingColaSpeedMultiplier
                    }):Play();
                    task.delay(2.45, function() --[[ Line: 101 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_0 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinking", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_0, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    SlateskinPotion = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://133354880475554", 
        Callback = function(v21, v22) --[[ Line: 115 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v11 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                if v21.SlateskinEffect then
                    NoobSupport.CancelSlate(v21);
                    return "Cancel";
                else
                    v21.AbilitiesDisabled = true;
                    v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                NoobSupport.Sound(v21, "SlateskinWindup");
                    v21:SetCooldownOf("SlateskinPotion", 2.5);
                    task.delay(0.8, function() --[[ Line: 135 ]]
                        -- upvalues: v21 (copy)
                        v21:ChangeExpression("Drinking", 0.85);
                    end);
                    task.delay(1.2, function() --[[ Line: 140 ]]
                        -- upvalues: v21 (copy), v11 (ref), v2 (ref)
                        if not NoobSupport.Alive(v21) then
                            return;
                        else
                            v11("OnSlateConsumed", ("%*/OnSlateConsumed"):format(script.Parent), v21);
                            v21.SlateskinEffect = v2:ApplyStatus(v21.Player, "Slateskin", {
                                Level = v21.Config.SlateskinLevel, 
                                Duration = v21.Config.SlateskinEffectDuration
                            });
                            local appliedSlate = v21.SlateskinEffect;
                            NoobSupport.SlateApplied(v21, appliedSlate);
                            task.delay(v21.Config.SlateskinEffectDuration, function() --[[ Line: 146 ]]
                                -- upvalues: v21 (ref), v2 (ref)
                                if appliedSlate and v21.SlateskinEffect == appliedSlate then
                                    if NoobSupport.NaturalSlate(v21, appliedSlate) then
                                        v2:ApplyStatus(v21.Player, "Speed", {
                                            Level = 2, 
                                            Duration = v21.Config.SlateskinSpeedDuration
                                        });
                                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v21.Player, {
                                            Action = "Slateskin effect ended naturally", 
                                            RewardType = "Survivalist"
                                        });
                                    end;
                                    v21.SlateskinEffect = nil;
                                    v21:SetCooldownOf("SlateskinPotion", v21.Config.SlateskinPotionCooldown);
                                end;
                            end);
                            return;
                        end;
                    end);
                    task.delay(2.5, function() --[[ Line: 168 ]]
                        -- upvalues: v21 (copy)
                        v21.AbilitiesDisabled = false;
                    end);
                    return "Drink";
                end;
            else
                if game["Run Service"]:IsClient() and v22 == "Drink" then
                    v21.Animations.Drinking2:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", true);
                    local l_v1_SpeedMultiplier_1 = v1:CreateSpeedMultiplier(v21.Player, 1, "DrinkingSlateskin");
                    game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                        Value = v21.Config.DrinkingSlateskinSpeedMultiplier
                    }):Play();
                    task.delay(1.2, function() --[[ Line: 185 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_1 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_1, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    Ghostburger = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://112547374697556", 
        Callback = function(v24, _) --[[ Line: 199 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v4 (copy), v2 (copy), v0 (copy), v5 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                v24.AbilitiesDisabled = true;
                v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                NoobSupport.Sound(v24, "GhostburgerWindup");
                task.delay(0.5, function() --[[ Line: 208 ]]
                    -- upvalues: v24 (copy)
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.4);
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.3);
                    task.wait(0.2);
                    v24:ChangeExpression("Eating", 1);
                end);
                task.delay(1.6, function() --[[ Line: 223 ]]
                    -- upvalues: v24 (copy), v4 (ref)
                    local l_PrimaryPart_0 = v24.Rig.PrimaryPart;
                    if l_PrimaryPart_0 then
                        v4:Play(v24.Config.Sounds.GhostburgerEffect, {
                            Parent = l_PrimaryPart_0, 
                            Position = l_PrimaryPart_0.Position
                        });
                    end;
                end);
                task.delay(2, function() --[[ Line: 231 ]]
                    -- upvalues: v24 (copy), v11 (ref), v2 (ref), v0 (ref), v5 (ref)
                    if not NoobSupport.Alive(v24) then
                        return;
                    else
                        v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        NoobSupport.GhostHeal(v24);
                        task.delay(v24.Config.GhostburgerInvisibilityTime, function() NoobSupport.Sound(v24, "GhostburgerEnd") end);
                        v2:ApplyStatus(v24.Player, "Undetectable", {
                            Level = 1, 
                            Duration = v24.Config.GhostburgerUndetectableTime
                        });
                        v2:ApplyStatus(v24.Player, "Invisibility", {
                            Level = 4, 
                            Duration = v24.Config.GhostburgerInvisibilityTime
                        });
                        if v0:NeedsToHide(v24) then
                            require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v24.Player, {
                                Action = "Hid with Ghostburger", 
                                RewardType = "Survivalist"
                            });
                            v5:IncrementAchievementProgress(v24.Player, "NoobGenius");
                        end;
                        return;
                    end;
                end);
                task.delay(5, function() --[[ Line: 255 ]]
                    -- upvalues: v24 (copy)
                    v24.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v24.Animations.Eating:Play();
                    v3:FireConnection("DisableSprinting", "NoobGhostBurger", true);
                    local l_v1_SpeedMultiplier_2 = v1:CreateSpeedMultiplier(v24.Player, 1, "EatingGhostburger");
                    game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                        Value = v24.Config.EatingSpeedMultiplier
                    }):Play();
                    task.delay(2, function() --[[ Line: 269 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_2 (copy)
                        v3:FireConnection("DisableSprinting", "NoobGhostBurger", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_2, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }
};
v0.OnGhostBegin = function(_, v29) --[[ Line: 280 ]] --[[ Name: OnGhostBegin ]]
    if v29.Rig and v29.Rig.Parent then
        v29.Rig.Ghostburger.Transparency = 0.1;
    end;
end;
v0.OnGhostConsumed = function(_, v31) --[[ Line: 286 ]] --[[ Name: OnGhostConsumed ]]
    if v31.Rig and v31.Rig.Parent then
        v31.Rig.Ghostburger.Transparency = 1;
    end;
end;
v0.OnBloxyBegin = function(_, v33) --[[ Line: 292 ]] --[[ Name: OnBloxyBegin ]]
    if v33.Rig and v33.Rig.Parent then
        v33.Rig.BloxyCola.Transparency = 0;
    end;
end;
v0.OnBloxyConsumed = function(_, v35) --[[ Line: 298 ]] --[[ Name: OnBloxyConsumed ]]
    if v35.Rig and v35.Rig.Parent then
        v35.Rig.BloxyCola.Transparency = 1;
    end;
end;
v0.OnSlateBegin = function(_, v37) --[[ Line: 304 ]] --[[ Name: OnSlateBegin ]]
    if v37.Rig and v37.Rig.Parent then
        v37.Rig.Slateskin.Transparency = 0.011;
    end;
end;
v0.OnSlateConsumed = function(_, v39) --[[ Line: 310 ]] --[[ Name: OnSlateConsumed ]]
    if v39.Rig and v39.Rig.Parent then
        v39.Rig.Slateskin.Transparency = 1;
    end;
end;
v0.NeedsToHide = function(_, v41) --[[ Line: 317 ]] --[[ Name: NeedsToHide ]]
    local l_Behavior_0 = v41.Behavior;
    local v43 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength - (os.clock() - l_Behavior_0.LastAuraApplied) or -1;
    local v44 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength and v43 > 0;
    local v45 = l_Behavior_0.AILastSeen and os.clock() - l_Behavior_0.AILastSeen < 2;
    return v44 or v45;
end;
v0.OnAuraRevealed = function(_, v47, v48, v49) --[[ Line: 327 ]] --[[ Name: OnAuraRevealed ]]
    local l_Behavior_1 = v47.Behavior;
    local v51 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[v48];
    local v52 = l_Behavior_1.LastAuraApplied and l_Behavior_1.CurrentAuraLength - (os.clock() - l_Behavior_1.LastAuraApplied) or -1;
    if v51 and v51.Rig.Parent.Name == "Killers" and v52 < v49 then
        l_Behavior_1.LastAuraApplied = os.clock();
        l_Behavior_1.CurrentAuraLength = v49;
    end;
end;
return v0;]========])
setup();failAt=writes+2;assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.NoobSupport)
assert(game.ReplicatedStorage.Assets.Survivors.Noob.Config.Source==[========[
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
    BloxyColaSpeedTime = 10, 
    DrinkingColaSpeedMultiplier = 0.9, 
    BloxyColaAwardThreshold = 140, 
    SlateskinPotionCooldown = 55, 
    SlateskinEffectDuration = 6, 
    SlateskinSpeedDuration = 2, 
    SlateskinLevel = 3, 
    DrinkingSlateskinSpeedMultiplier = 0.8, 
    GhostburgerCooldown = 45, 
    GhostburgerUndetectableTime = 10, 
    GhostburgerInvisibilityTime = 10, 
    EatingSpeedMultiplier = 0.8, 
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
        Text = ("Cooldown: %*s\n"):format(v0.SlateskinPotionCooldown) .. ("Noob pulls out a Slate-skin Potion and takes a sip of it to gain <b>Slateskin III</b> for %*s.\n"):format(v0.SlateskinEffectDuration) .. ("If the slateskin effect wears off naturally, Noob gains <b>Speed II</b> for %*s.\n"):format(v0.SlateskinSpeedDuration) .. "Noob can also instead activate the ability again to cancel its effects early, gaining <b>Speed I</b> for the same duration.\n" .. "20% less speed & cannot sprint while drinking.\n"
    }, 
    {
        Image = "rbxassetid://112547374697556", 
        Header = "GHOSTBURGER", 
        Quote = "\"What happens if you eat a ghost? You'll find out.\" - Roblox", 
        Text = ("Cooldown: %*s\n"):format(v0.GhostburgerCooldown) .. ("Noob takes a bite of a Ghostburger and gains <b>Undetectable I</b> for %*s and <b>Invisibility IV</b> for %*s.\n"):format(v0.GhostburgerUndetectableTime, v0.GhostburgerInvisibilityTime) .. "20% less speed & cannot sprint while eating.\n"
    }
};
return v0;]========])
assert(game.ReplicatedStorage.Assets.Survivors.Noob.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
local v1 = require(game.ReplicatedStorage.Modules.Util);
local v2 = require(game.ReplicatedStorage.Modules.Statuses);
local v3 = require(game.ReplicatedStorage.Modules.Network);
local v4 = require(game.ReplicatedStorage.Modules.Sounds);
local v5 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local function v11(v6, v7, v8, ...) --[[ Line: 10 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 11 ]]
        -- upvalues: v8 (copy), v6 (copy)
        if v8.Behavior[v6] then
            v8.Behavior[v6](v8.Behavior, v8);
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v7, v6, l_result_0)));
    end;
end;
v0.Abilities = {
    BloxyCola = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://133994175153795", 
        Callback = function(v12, _) --[[ Line: 27 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v5 (copy), v4 (copy), v2 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                local l_StackingThreshold_0 = require(game.ReplicatedStorage.Assets.Items.BloxyCola.Config).StackingThreshold;
                v12.AbilitiesDisabled = true;
                v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                task.delay(1.6, function() --[[ Line: 36 ]]
                    -- upvalues: v12 (copy)
                    v12:ChangeExpression("Drinking", 0.85);
                end);
                task.delay(2.45, function() --[[ Line: 41 ]]
                    -- upvalues: v12 (copy), v11 (ref), v5 (ref), v4 (ref), v2 (ref)
                    if not v12.Rig.Parent then
                        return;
                    else
                        v11("OnBloxyConsumed", ("%*/OnBloxyConsumed"):format(script.Parent), v12);
                        if v12.Rig:GetAttribute("SpeedDisabled") then
                            v5:IncrementAchievementProgress(v12.Player, "NoobDumb");
                            v4:Play("rbxassetid://8090403894", {
                                Parent = v12.Rig.PrimaryPart
                            });
                            return;
                        else
                            v2:ApplyStatus(v12.Player, "Speed", {
                                Level = 1, 
                                Duration = v12.Config.BloxyColaSpeedTime
                            });
                            v2:RemoveStatus(v12.Player, "Slowness");
                            return;
                        end;
                    end;
                end);
                task.delay(5, function() --[[ Line: 54 ]]
                    -- upvalues: v12 (copy)
                    v12.AbilitiesDisabled = false;
                end);
                task.spawn(function() --[[ Line: 59 ]]
                    -- upvalues: v12 (copy), v5 (ref), l_StackingThreshold_0 (copy)
                    local v15 = os.clock();
                    local v16 = 0;
                    local l_Position_0 = v12.Rig.PrimaryPart.Position;
                    while os.clock() - v15 <= v12.Config.BloxyColaSpeedTime do
                        local v18 = game["Run Service"].Heartbeat:Wait();
                        v16 = v16 + (v12.Rig.PrimaryPart.Velocity * Vector3.new(1, 0, 1, 0) * v18).Magnitude;
                    end;
                    local v19 = v12.Config.BloxyColaAwardThreshold or 140;
                    if (v12.Rig.PrimaryPart.Position - l_Position_0).Magnitude > 220 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobQuick");
                    end;
                    if v19 < v16 then
                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v12.Player, {
                            Action = ("Ran more than %* studs with Bloxy Cola"):format(v19), 
                            RewardType = "Survivalist"
                        });
                    end;
                    if v12.LastDrankCola and os.clock() - v12.LastDrankCola <= l_StackingThreshold_0 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobCola");
                    end;
                    v12.LastDrankCola = os.clock();
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v12.Animations.Drinking1:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinking", true);
                    local l_v1_SpeedMultiplier_0 = v1:CreateSpeedMultiplier(v12.Player, 1, "DrinkingCola");
                    game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                        Value = v12.Config.DrinkingColaSpeedMultiplier
                    }):Play();
                    task.delay(2.45, function() --[[ Line: 101 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_0 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinking", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_0, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    SlateskinPotion = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://133354880475554", 
        Callback = function(v21, v22) --[[ Line: 115 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v11 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                if v21.SlateskinEffect then
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });
                    return "Cancel";
                else
                    v21.AbilitiesDisabled = true;
                    v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                    v21:SetCooldownOf("SlateskinPotion", 2.5);
                    task.delay(0.8, function() --[[ Line: 135 ]]
                        -- upvalues: v21 (copy)
                        v21:ChangeExpression("Drinking", 0.85);
                    end);
                    task.delay(1.2, function() --[[ Line: 140 ]]
                        -- upvalues: v21 (copy), v11 (ref), v2 (ref)
                        if not v21.Rig.Parent then
                            return;
                        else
                            v11("OnSlateConsumed", ("%*/OnSlateConsumed"):format(script.Parent), v21);
                            v21.SlateskinEffect = v2:ApplyStatus(v21.Player, "Slateskin", {
                                Level = v21.Config.SlateskinLevel, 
                                Duration = v21.Config.SlateskinEffectDuration
                            });
                            task.delay(v21.Config.SlateskinEffectDuration, function() --[[ Line: 146 ]]
                                -- upvalues: v21 (ref), v2 (ref)
                                if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then
                                        v2:ApplyStatus(v21.Player, "Speed", {
                                            Level = 2, 
                                            Duration = v21.Config.SlateskinSpeedDuration
                                        });
                                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v21.Player, {
                                            Action = "Slateskin effect ended naturally", 
                                            RewardType = "Survivalist"
                                        });
                                    end;
                                    v21.SlateskinEffect = nil;
                                    v21:SetCooldownOf("SlateskinPotion", v21.Config.SlateskinPotionCooldown);
                                end;
                            end);
                            return;
                        end;
                    end);
                    task.delay(2.5, function() --[[ Line: 168 ]]
                        -- upvalues: v21 (copy)
                        v21.AbilitiesDisabled = false;
                    end);
                    return "Drink";
                end;
            else
                if game["Run Service"]:IsClient() and v22 == "Drink" then
                    v21.Animations.Drinking2:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", true);
                    local l_v1_SpeedMultiplier_1 = v1:CreateSpeedMultiplier(v21.Player, 1, "DrinkingSlateskin");
                    game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                        Value = v21.Config.DrinkingSlateskinSpeedMultiplier
                    }):Play();
                    task.delay(1.2, function() --[[ Line: 185 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_1 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_1, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    Ghostburger = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://112547374697556", 
        Callback = function(v24, _) --[[ Line: 199 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v4 (copy), v2 (copy), v0 (copy), v5 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                v24.AbilitiesDisabled = true;
                v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                task.delay(0.5, function() --[[ Line: 208 ]]
                    -- upvalues: v24 (copy)
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.4);
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.3);
                    task.wait(0.2);
                    v24:ChangeExpression("Eating", 1);
                end);
                task.delay(1.6, function() --[[ Line: 223 ]]
                    -- upvalues: v24 (copy), v4 (ref)
                    local l_PrimaryPart_0 = v24.Rig.PrimaryPart;
                    if l_PrimaryPart_0 then
                        v4:Play(v24.Config.Sounds.GhostburgerEffect, {
                            Parent = l_PrimaryPart_0, 
                            Position = l_PrimaryPart_0.Position
                        });
                    end;
                end);
                task.delay(2, function() --[[ Line: 231 ]]
                    -- upvalues: v24 (copy), v11 (ref), v2 (ref), v0 (ref), v5 (ref)
                    if not v24.Rig.Parent then
                        return;
                    else
                        v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        v2:ApplyStatus(v24.Player, "Undetectable", {
                            Level = 1, 
                            Duration = v24.Config.GhostburgerUndetectableTime
                        });
                        v2:ApplyStatus(v24.Player, "Invisibility", {
                            Level = 4, 
                            Duration = v24.Config.GhostburgerInvisibilityTime
                        });
                        if v0:NeedsToHide(v24) then
                            require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v24.Player, {
                                Action = "Hid with Ghostburger", 
                                RewardType = "Survivalist"
                            });
                            v5:IncrementAchievementProgress(v24.Player, "NoobGenius");
                        end;
                        return;
                    end;
                end);
                task.delay(5, function() --[[ Line: 255 ]]
                    -- upvalues: v24 (copy)
                    v24.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v24.Animations.Eating:Play();
                    v3:FireConnection("DisableSprinting", "NoobGhostBurger", true);
                    local l_v1_SpeedMultiplier_2 = v1:CreateSpeedMultiplier(v24.Player, 1, "EatingGhostburger");
                    game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                        Value = v24.Config.EatingSpeedMultiplier
                    }):Play();
                    task.delay(2, function() --[[ Line: 269 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_2 (copy)
                        v3:FireConnection("DisableSprinting", "NoobGhostBurger", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_2, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }
};
v0.OnGhostBegin = function(_, v29) --[[ Line: 280 ]] --[[ Name: OnGhostBegin ]]
    if v29.Rig and v29.Rig.Parent then
        v29.Rig.Ghostburger.Transparency = 0.1;
    end;
end;
v0.OnGhostConsumed = function(_, v31) --[[ Line: 286 ]] --[[ Name: OnGhostConsumed ]]
    if v31.Rig and v31.Rig.Parent then
        v31.Rig.Ghostburger.Transparency = 1;
    end;
end;
v0.OnBloxyBegin = function(_, v33) --[[ Line: 292 ]] --[[ Name: OnBloxyBegin ]]
    if v33.Rig and v33.Rig.Parent then
        v33.Rig.BloxyCola.Transparency = 0;
    end;
end;
v0.OnBloxyConsumed = function(_, v35) --[[ Line: 298 ]] --[[ Name: OnBloxyConsumed ]]
    if v35.Rig and v35.Rig.Parent then
        v35.Rig.BloxyCola.Transparency = 1;
    end;
end;
v0.OnSlateBegin = function(_, v37) --[[ Line: 304 ]] --[[ Name: OnSlateBegin ]]
    if v37.Rig and v37.Rig.Parent then
        v37.Rig.Slateskin.Transparency = 0.011;
    end;
end;
v0.OnSlateConsumed = function(_, v39) --[[ Line: 310 ]] --[[ Name: OnSlateConsumed ]]
    if v39.Rig and v39.Rig.Parent then
        v39.Rig.Slateskin.Transparency = 1;
    end;
end;
v0.NeedsToHide = function(_, v41) --[[ Line: 317 ]] --[[ Name: NeedsToHide ]]
    local l_Behavior_0 = v41.Behavior;
    local v43 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength - (os.clock() - l_Behavior_0.LastAuraApplied) or -1;
    local v44 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength and v43 > 0;
    local v45 = l_Behavior_0.AILastSeen and os.clock() - l_Behavior_0.AILastSeen < 2;
    return v44 or v45;
end;
v0.OnAuraRevealed = function(_, v47, v48, v49) --[[ Line: 327 ]] --[[ Name: OnAuraRevealed ]]
    local l_Behavior_1 = v47.Behavior;
    local v51 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[v48];
    local v52 = l_Behavior_1.LastAuraApplied and l_Behavior_1.CurrentAuraLength - (os.clock() - l_Behavior_1.LastAuraApplied) or -1;
    if v51 and v51.Rig.Parent.Name == "Killers" and v52 < v49 then
        l_Behavior_1.LastAuraApplied = os.clock();
        l_Behavior_1.CurrentAuraLength = v49;
    end;
end;
return v0;]========])
assert(game.ReplicatedStorage.Modules.StatusEffects.Slateskin.Source==[========[
local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 5,
		Stackable = false,
		Description = "Gives the user overheal at the cost of being 45% slower.\n40 overheal is added for every level of this status.\nIf the overheal reaches 0 while still in effect, then the effect is forcibly cancelled.\nUser cannot be inflicted with Bleeding, Burning, Poisoned, Regeneration, Speed, or Vulnerable while in effect."
	}
}
local t2 = {
	"Bleeding",
	"Burning",
	"Poisoned",
	"Regeneration",
	"Speed",
	"Vulnerable",
	"Corrupted"
}
local _ = {
	Head = true,
	Torso = true,
	LeftArm = true,
	RightArm = true,
	LeftLeg = true,
	RightLeg = true
}
local Util = require(game.ReplicatedStorage.Modules.Util)
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)

function t1.Applied(p1) -- line: 36
	-- upvalues: t2 (copy), Statuses (copy), Util (copy)
	if game["Run Service"]:IsServer() and not p1.LimbData then
		for _, v in pairs(t2) do
			Statuses:RemoveStatus(p1.Player, v)
			p1.Character:SetAttribute(`{ v }Disabled`, true)
		end

		Util:ApplyOverheal(p1.Player, p1.Level * 40, true)

		if p1.Character.PrimaryPart then
			require(game.ReplicatedStorage.Modules.Sounds):Play("rbxassetid://11450310", {
				Parent = p1.Character.PrimaryPart
			})
		end

		p1.LimbData = {}
		p1.ClothingData = {}

		for _, descendant in pairs(p1.Character:GetDescendants()) do
			if descendant:IsA("BasePart") then
				local v11 = descendant.Name == "Handle"

				p1.LimbData[descendant] = {
					Color = descendant.Color,
					Material = descendant.Material,
					TextureId = v11 and (not not descendant:FindFirstChildOfClass("SpecialMesh") and descendant:FindFirstChildOfClass("SpecialMesh").TextureId) or nil,
					MeshTextureID = descendant:IsA("MeshPart") and descendant.TextureID or nil
				}
				descendant.Color = Color3.fromRGB(99, 95, 98)
				descendant.Material = Enum.Material.Slate

				if v11 and descendant:FindFirstChildOfClass("SpecialMesh") then
					descendant:FindFirstChildOfClass("SpecialMesh").TextureId = ""
				end

				if descendant:IsA("MeshPart") then
					descendant.TextureID = ""
				end
			elseif descendant:IsA("Pants") then
				p1.ClothingData[descendant] = {
					PantsTemplate = descendant.PantsTemplate
				}
				descendant.PantsTemplate = ""
			elseif descendant:IsA("Shirt") then
				p1.ClothingData[descendant] = {
					ShirtTemplate = descendant.ShirtTemplate
				}
				descendant.ShirtTemplate = ""
			elseif descendant:IsA("Decal") then
				p1.ClothingData[descendant] = {
					DecalId = descendant.Texture
				}
				descendant.Texture = ""
			end
		end

		if p1.Data.OnStart then
			task.spawn(p1.Data.OnStart)
		end

		local Humanoid = p1.Character:FindFirstChild("Humanoid")

		if Humanoid then
			p1.OverhealConnection = Humanoid:GetAttributeChangedSignal("Overheal"):Connect(function() -- line: 98
				-- upvalues: Humanoid (copy), p1 (copy), Statuses (copy)
				local Overheal = Humanoid:GetAttribute("Overheal")

				if not Overheal or Overheal <= 0 then
					p1.Cancelled = true
					Statuses:RemoveStatus(p1.Player, "Slateskin")
				end
			end)

			return
		end
	elseif game["Run Service"]:IsClient() then
		local Util2 = require(game.ReplicatedStorage.Modules.Util)

		if not p1.SpeedMultiplier then
			p1.SpeedMultiplier = Util2:CreateSpeedMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		if not p1.FOVMultiplier then
			p1.FOVMultiplier = Util2:CreateFOVMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		local v14 = not p1.Data.Instant and 0.3 or 0

		game.TweenService:Create(p1.SpeedMultiplier, TweenInfo.new(v14), {
			Value = 0.55
		}):Play()
		game.TweenService:Create(p1.FOVMultiplier, TweenInfo.new(v14), {
			Value = 0.85
		}):Play()
	end
end
function t1.Removed(p2) -- line: 120
	-- upvalues: Util (copy), t2 (copy)
	if p2.OverhealConnection then
		p2.OverhealConnection:Disconnect()
		p2.OverhealConnection = nil
	end

	if game["Run Service"]:IsServer() then
		Util:ApplyOverheal(p2.Player, 0)

		for k, v in pairs(p2.LimbData or {}) do
			if v.TextureId and k:FindFirstChildOfClass("SpecialMesh") then
				k:FindFirstChildOfClass("SpecialMesh").TextureId = v.TextureId
			end

			if v.MeshTextureID and k:IsA("MeshPart") then
				k.TextureID = v.MeshTextureID
			end

			k.Color = v.Color
			k.Material = v.Material
		end

		for v18, v19 in p2.ClothingData or {} do
			if v18:IsA("Pants") then
				v18.PantsTemplate = v19.PantsTemplate
			elseif v18:IsA("Shirt") then
				v18.ShirtTemplate = v19.ShirtTemplate
			elseif v18:IsA("Decal") then
				v18.Texture = v19.DecalId
			end
		end

		if p2.Data.OnEnd then
			task.spawn(p2.Data.OnEnd)
		end

		for _, v in pairs(t2) do
			p2.Character:SetAttribute(`{ v }Disabled`, nil)
		end

		return
	end

	if game["Run Service"]:IsClient() then
		for _, v in pairs({
			p2.SpeedMultiplier,
			p2.FOVMultiplier
		}) do
			game.TweenService:Create(v, TweenInfo.new(1), {
				Value = 1
			}):Play()
			game.Debris:AddItem(v, 1)
		end

		p2.SpeedMultiplier = nil
		p2.FOVMultiplier = nil
	end
end

return t1

]========])
assert(game.ReplicatedStorage.Systems.Player.UI.Menus.ModPanel.Source==[========[
local t1 = {}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getGroupRank() -- line: 9
	-- upvalues: Players (copy)
	local LocalPlayer = Players.LocalPlayer

	if game:GetService("RunService"):IsStudio() then
		return 255
	end

	if workspace:GetAttribute("Testing") then
		return 255
	end

	if LocalPlayer.UserId <= 0 then
		return 255
	end

	if game.CreatorType == Enum.CreatorType.User and LocalPlayer.UserId == game.CreatorId then
		return 255
	end

	local n1 = 0

	if game.CreatorType == Enum.CreatorType.Group then
		pcall(function() -- line: 20
			-- upvalues: n1 (ref), LocalPlayer (copy)
			n1 = LocalPlayer:GetRankInGroup(game.CreatorId)
		end)
	end

	return n1
end
local function checkVIPOwner() -- line: 28
	-- upvalues: Players (copy)
	local LocalPlayer = Players.LocalPlayer

	return workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
end

function t1.Start(_) -- line: 34
	-- upvalues: ReplicatedStorage (copy), t1 (copy), Players (copy), getGroupRank (copy), UserInputService (copy)
	local Initializer = require(ReplicatedStorage.Initializer)
	local Network = require(ReplicatedStorage.Modules.Network)

	t1.ModMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("ModPanel", script.ModScreen)

	local Contents = t1.ModMenu.Menu.ModContainer.Contents
	local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations)
	local Templates = ReplicatedStorage.Systems.Player.UI.Menus.Settings.Templates
	local Templates2 = script.Templates

	task.spawn(function() -- line: 51
		-- upvalues: Players (copy), getGroupRank (copy), GroupRankTranslations (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Templates (copy), Network (copy), t1 (copy), UserInputService (copy)
		local LocalPlayer = Players.LocalPlayer
		local v18 = workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
		local v19 = getGroupRank()

		local function createCommandUI(p2) -- line: 57
			-- upvalues: v18 (copy), GroupRankTranslations (copy), v19 (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Players (copy), Templates (copy), Network (copy)
			if p2.RequiredRank and ((not v18 or not p2.AllowedInVIP) and (GroupRankTranslations[p2.RequiredRank] or (tonumber(p2.RequiredRank) or 255)) > v19) then
				return
			end

			local clone = Templates2.Command:Clone()

			clone.Title.Visible = p2.Title
			clone.Title.Text = tostring(p2.Title)
			clone.LayoutOrder = tonumber(p2.LayoutOrder)
			clone.ZIndex = -clone.LayoutOrder
			clone.Parent = Contents

			if p2.DisplayedAttribute then
				clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				workspace:GetAttributeChangedSignal((tostring(p2.DisplayedAttribute))):Connect(function() -- line: 79
					-- upvalues: clone (copy), p2 (copy)
					clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				end)
			end

			local t2 = {}
			local t3 = {}

			local function resetParamsToDefault() -- line: 86
				-- upvalues: p2 (copy), t2 (copy), t3 (copy)
				for k, v in pairs(p2.Parameters or {}) do
					t2[k] = v.DefaultValue
				end

				for _, v in pairs(t3) do
					v.Value = v.DefaultValue
					v:OnUpdate()
				end
			end

			resetParamsToDefault()

			for k, v in pairs(p2.Parameters or {}) do
				local v33 = Templates2:FindFirstChild(`{ tostring(v.Type) }Parameter`)

				if v33 then
					local clone2 = v33:Clone()

					clone2.LayoutOrder = k + 10
					clone2.Title.Visible = v.Title
					clone2.Title.Text = tostring(v.Title)
					clone2.Parent = clone

					local v35 = ({
						Textbox = "String"
					})[v.Type] or v.Type

					if v35 then
						local v36 = Instance.new(`{ v35 }Value`)

						v36.Value = v.DefaultValue or v36.Value
						v36.Parent = clone2

						for k2, v2 in pairs(v.Metadata or {}) do
							local v39 = v2
							local SharedModeratorCommands = require(ReplicatedStorage.Modules.Misc.SharedModeratorCommands)

							v36:SetAttribute(k2, typeof(v39) == "function" and v39() or (typeof(v39) == "string" and (not not SharedModeratorCommands[v39] and SharedModeratorCommands[v39]()) or v39))
						end

						if tostring(v.Title):find("Player") then
							local function updateOptions() -- line: 127
								-- upvalues: v (copy), Players (copy), v36 (copy)
								local v51 = v.Metadata and (not not v.Metadata.AllPlayersOptionDisabled and {}) or { "All" }

								for _, player in pairs(Players:GetPlayers()) do
									table.insert(v51, player.Name)
								end

								local v54 = table.concat(v51, "|")

								v36:SetAttribute("Options", v54)
							end

							updateOptions()
							Players.PlayerAdded:Connect(updateOptions)
							Players.PlayerRemoving:Connect(updateOptions)
						end

						local v42 = Templates:FindFirstChild((tostring(v.Type)))

						if v42 then
							local v43 = require(v42):CreateSettingUI(v36, clone2, function(p3) -- line: 147
								-- upvalues: t2 (copy), k (copy), p2 (copy), ReplicatedStorage (copy), p2 (copy), resetParamsToDefault (copy)
								t2[k] = p3

								if not p2.Executable then
									require(ReplicatedStorage.Modules.Network):FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))

									if p2.ResetOnExecution then
										resetParamsToDefault()
									end
								end
							end)

							v43:OnUpdate()
							v43.DefaultValue = v.DefaultValue
							table.insert(t3, v43)
						end
					end
				end
			end

			local Sounds = require(ReplicatedStorage.Modules.Sounds)

			clone.Execute.Visible = p2.Executable
			clone.Execute.Title.Text = p2.ExecuteTitle or "Execute"
			clone.Execute.MouseButton1Click:Connect(function() -- line: 162
				-- upvalues: Network (copy), p2 (copy), t2 (copy), Sounds (copy), p2 (copy), resetParamsToDefault (copy)
				Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))
				Sounds:Play("switch")

				if p2.ResetOnExecution then
					resetParamsToDefault()
				end
			end)
			clone.Execute.MouseEnter:Connect(function() -- line: 167
				-- upvalues: Sounds (copy)
				Sounds:Play("hover")
			end)
			clone.Execute.MouseLeave:Connect(function() -- line: 168
				-- upvalues: Sounds (copy)
				Sounds:Play("hoverEnd")
			end)
		end

		local v21 = Network:FireServerConnection("GetCommandData", "REMOTE_FUNCTION")

		for _, v in pairs(v21) do
			createCommandUI(v)
		end

		if v18 or v19 >= (GroupRankTranslations.Moderator or 200) then
			local Icon = require(ReplicatedStorage.Modules.Icon)

			require(ReplicatedStorage.Modules.Device)

			local v25 = Icon.new()

			v25:setOrder(1)
			v25:oneClick(true)
			v25:setLabel("Command Panel")
			v25:bindEvent("deselected", function() -- line: 192
				-- upvalues: t1 (copy)
				t1.ModMenu:ToggleMenu()
			end)
			UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 197
				-- upvalues: t1 (copy)
				if gameProcessed then
					return
				end

				if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonStart then
					t1.ModMenu:ToggleMenu()
				end
			end)
		end
	end)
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
]========])
assert(game.ServerStorage.Assets.Survivors.Noob.Config.Source==[========[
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
    BloxyColaSpeedTime = 10, 
    DrinkingColaSpeedMultiplier = 0.9, 
    BloxyColaAwardThreshold = 140, 
    SlateskinPotionCooldown = 55, 
    SlateskinEffectDuration = 6, 
    SlateskinSpeedDuration = 2, 
    SlateskinLevel = 3, 
    DrinkingSlateskinSpeedMultiplier = 0.8, 
    GhostburgerCooldown = 45, 
    GhostburgerUndetectableTime = 10, 
    GhostburgerInvisibilityTime = 10, 
    EatingSpeedMultiplier = 0.8, 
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
        Text = ("Cooldown: %*s\n"):format(v0.SlateskinPotionCooldown) .. ("Noob pulls out a Slate-skin Potion and takes a sip of it to gain <b>Slateskin III</b> for %*s.\n"):format(v0.SlateskinEffectDuration) .. ("If the slateskin effect wears off naturally, Noob gains <b>Speed II</b> for %*s.\n"):format(v0.SlateskinSpeedDuration) .. "Noob can also instead activate the ability again to cancel its effects early, gaining <b>Speed I</b> for the same duration.\n" .. "20% less speed & cannot sprint while drinking.\n"
    }, 
    {
        Image = "rbxassetid://112547374697556", 
        Header = "GHOSTBURGER", 
        Quote = "\"What happens if you eat a ghost? You'll find out.\" - Roblox", 
        Text = ("Cooldown: %*s\n"):format(v0.GhostburgerCooldown) .. ("Noob takes a bite of a Ghostburger and gains <b>Undetectable I</b> for %*s and <b>Invisibility IV</b> for %*s.\n"):format(v0.GhostburgerUndetectableTime, v0.GhostburgerInvisibilityTime) .. "20% less speed & cannot sprint while eating.\n"
    }
};
return v0;]========])
assert(game.ServerStorage.Assets.Survivors.Noob.Behavior.Source==[========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
local v1 = require(game.ReplicatedStorage.Modules.Util);
local v2 = require(game.ReplicatedStorage.Modules.Statuses);
local v3 = require(game.ReplicatedStorage.Modules.Network);
local v4 = require(game.ReplicatedStorage.Modules.Sounds);
local v5 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local function v11(v6, v7, v8, ...) --[[ Line: 10 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 11 ]]
        -- upvalues: v8 (copy), v6 (copy)
        if v8.Behavior[v6] then
            v8.Behavior[v6](v8.Behavior, v8);
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v7, v6, l_result_0)));
    end;
end;
v0.Abilities = {
    BloxyCola = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://133994175153795", 
        Callback = function(v12, _) --[[ Line: 27 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v5 (copy), v4 (copy), v2 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                local l_StackingThreshold_0 = require(game.ReplicatedStorage.Assets.Items.BloxyCola.Config).StackingThreshold;
                v12.AbilitiesDisabled = true;
                v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                task.delay(1.6, function() --[[ Line: 36 ]]
                    -- upvalues: v12 (copy)
                    v12:ChangeExpression("Drinking", 0.85);
                end);
                task.delay(2.45, function() --[[ Line: 41 ]]
                    -- upvalues: v12 (copy), v11 (ref), v5 (ref), v4 (ref), v2 (ref)
                    if not v12.Rig.Parent then
                        return;
                    else
                        v11("OnBloxyConsumed", ("%*/OnBloxyConsumed"):format(script.Parent), v12);
                        if v12.Rig:GetAttribute("SpeedDisabled") then
                            v5:IncrementAchievementProgress(v12.Player, "NoobDumb");
                            v4:Play("rbxassetid://8090403894", {
                                Parent = v12.Rig.PrimaryPart
                            });
                            return;
                        else
                            v2:ApplyStatus(v12.Player, "Speed", {
                                Level = 1, 
                                Duration = v12.Config.BloxyColaSpeedTime
                            });
                            v2:RemoveStatus(v12.Player, "Slowness");
                            return;
                        end;
                    end;
                end);
                task.delay(5, function() --[[ Line: 54 ]]
                    -- upvalues: v12 (copy)
                    v12.AbilitiesDisabled = false;
                end);
                task.spawn(function() --[[ Line: 59 ]]
                    -- upvalues: v12 (copy), v5 (ref), l_StackingThreshold_0 (copy)
                    local v15 = os.clock();
                    local v16 = 0;
                    local l_Position_0 = v12.Rig.PrimaryPart.Position;
                    while os.clock() - v15 <= v12.Config.BloxyColaSpeedTime do
                        local v18 = game["Run Service"].Heartbeat:Wait();
                        v16 = v16 + (v12.Rig.PrimaryPart.Velocity * Vector3.new(1, 0, 1, 0) * v18).Magnitude;
                    end;
                    local v19 = v12.Config.BloxyColaAwardThreshold or 140;
                    if (v12.Rig.PrimaryPart.Position - l_Position_0).Magnitude > 220 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobQuick");
                    end;
                    if v19 < v16 then
                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v12.Player, {
                            Action = ("Ran more than %* studs with Bloxy Cola"):format(v19), 
                            RewardType = "Survivalist"
                        });
                    end;
                    if v12.LastDrankCola and os.clock() - v12.LastDrankCola <= l_StackingThreshold_0 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobCola");
                    end;
                    v12.LastDrankCola = os.clock();
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v12.Animations.Drinking1:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinking", true);
                    local l_v1_SpeedMultiplier_0 = v1:CreateSpeedMultiplier(v12.Player, 1, "DrinkingCola");
                    game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                        Value = v12.Config.DrinkingColaSpeedMultiplier
                    }):Play();
                    task.delay(2.45, function() --[[ Line: 101 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_0 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinking", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_0, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    SlateskinPotion = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://133354880475554", 
        Callback = function(v21, v22) --[[ Line: 115 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v11 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                if v21.SlateskinEffect then
                    v2:RemoveStatus(v21.Player, "Slateskin");
                    v21.SlateskinEffect = nil;
                    v2:ApplyStatus(v21.Player, "Speed", {
                        Level = 1, 
                        Duration = v21.Config.SlateskinSpeedDuration
                    });
                    return "Cancel";
                else
                    v21.AbilitiesDisabled = true;
                    v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                    v21:SetCooldownOf("SlateskinPotion", 2.5);
                    task.delay(0.8, function() --[[ Line: 135 ]]
                        -- upvalues: v21 (copy)
                        v21:ChangeExpression("Drinking", 0.85);
                    end);
                    task.delay(1.2, function() --[[ Line: 140 ]]
                        -- upvalues: v21 (copy), v11 (ref), v2 (ref)
                        if not v21.Rig.Parent then
                            return;
                        else
                            v11("OnSlateConsumed", ("%*/OnSlateConsumed"):format(script.Parent), v21);
                            v21.SlateskinEffect = v2:ApplyStatus(v21.Player, "Slateskin", {
                                Level = v21.Config.SlateskinLevel, 
                                Duration = v21.Config.SlateskinEffectDuration
                            });
                            task.delay(v21.Config.SlateskinEffectDuration, function() --[[ Line: 146 ]]
                                -- upvalues: v21 (ref), v2 (ref)
                                if v21.SlateskinEffect then
                                    if not v21.SlateskinEffect.Cancelled then
                                        v2:ApplyStatus(v21.Player, "Speed", {
                                            Level = 2, 
                                            Duration = v21.Config.SlateskinSpeedDuration
                                        });
                                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v21.Player, {
                                            Action = "Slateskin effect ended naturally", 
                                            RewardType = "Survivalist"
                                        });
                                    end;
                                    v21.SlateskinEffect = nil;
                                    v21:SetCooldownOf("SlateskinPotion", v21.Config.SlateskinPotionCooldown);
                                end;
                            end);
                            return;
                        end;
                    end);
                    task.delay(2.5, function() --[[ Line: 168 ]]
                        -- upvalues: v21 (copy)
                        v21.AbilitiesDisabled = false;
                    end);
                    return "Drink";
                end;
            else
                if game["Run Service"]:IsClient() and v22 == "Drink" then
                    v21.Animations.Drinking2:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", true);
                    local l_v1_SpeedMultiplier_1 = v1:CreateSpeedMultiplier(v21.Player, 1, "DrinkingSlateskin");
                    game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                        Value = v21.Config.DrinkingSlateskinSpeedMultiplier
                    }):Play();
                    task.delay(1.2, function() --[[ Line: 185 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_1 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_1, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    Ghostburger = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://112547374697556", 
        Callback = function(v24, _) --[[ Line: 199 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v4 (copy), v2 (copy), v0 (copy), v5 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                v24.AbilitiesDisabled = true;
                v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                task.delay(0.5, function() --[[ Line: 208 ]]
                    -- upvalues: v24 (copy)
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.4);
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.3);
                    task.wait(0.2);
                    v24:ChangeExpression("Eating", 1);
                end);
                task.delay(1.6, function() --[[ Line: 223 ]]
                    -- upvalues: v24 (copy), v4 (ref)
                    local l_PrimaryPart_0 = v24.Rig.PrimaryPart;
                    if l_PrimaryPart_0 then
                        v4:Play(v24.Config.Sounds.GhostburgerEffect, {
                            Parent = l_PrimaryPart_0, 
                            Position = l_PrimaryPart_0.Position
                        });
                    end;
                end);
                task.delay(2, function() --[[ Line: 231 ]]
                    -- upvalues: v24 (copy), v11 (ref), v2 (ref), v0 (ref), v5 (ref)
                    if not v24.Rig.Parent then
                        return;
                    else
                        v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        v2:ApplyStatus(v24.Player, "Undetectable", {
                            Level = 1, 
                            Duration = v24.Config.GhostburgerUndetectableTime
                        });
                        v2:ApplyStatus(v24.Player, "Invisibility", {
                            Level = 4, 
                            Duration = v24.Config.GhostburgerInvisibilityTime
                        });
                        if v0:NeedsToHide(v24) then
                            require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v24.Player, {
                                Action = "Hid with Ghostburger", 
                                RewardType = "Survivalist"
                            });
                            v5:IncrementAchievementProgress(v24.Player, "NoobGenius");
                        end;
                        return;
                    end;
                end);
                task.delay(5, function() --[[ Line: 255 ]]
                    -- upvalues: v24 (copy)
                    v24.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v24.Animations.Eating:Play();
                    v3:FireConnection("DisableSprinting", "NoobGhostBurger", true);
                    local l_v1_SpeedMultiplier_2 = v1:CreateSpeedMultiplier(v24.Player, 1, "EatingGhostburger");
                    game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                        Value = v24.Config.EatingSpeedMultiplier
                    }):Play();
                    task.delay(2, function() --[[ Line: 269 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_2 (copy)
                        v3:FireConnection("DisableSprinting", "NoobGhostBurger", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_2, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }
};
v0.OnGhostBegin = function(_, v29) --[[ Line: 280 ]] --[[ Name: OnGhostBegin ]]
    if v29.Rig and v29.Rig.Parent then
        v29.Rig.Ghostburger.Transparency = 0.1;
    end;
end;
v0.OnGhostConsumed = function(_, v31) --[[ Line: 286 ]] --[[ Name: OnGhostConsumed ]]
    if v31.Rig and v31.Rig.Parent then
        v31.Rig.Ghostburger.Transparency = 1;
    end;
end;
v0.OnBloxyBegin = function(_, v33) --[[ Line: 292 ]] --[[ Name: OnBloxyBegin ]]
    if v33.Rig and v33.Rig.Parent then
        v33.Rig.BloxyCola.Transparency = 0;
    end;
end;
v0.OnBloxyConsumed = function(_, v35) --[[ Line: 298 ]] --[[ Name: OnBloxyConsumed ]]
    if v35.Rig and v35.Rig.Parent then
        v35.Rig.BloxyCola.Transparency = 1;
    end;
end;
v0.OnSlateBegin = function(_, v37) --[[ Line: 304 ]] --[[ Name: OnSlateBegin ]]
    if v37.Rig and v37.Rig.Parent then
        v37.Rig.Slateskin.Transparency = 0.011;
    end;
end;
v0.OnSlateConsumed = function(_, v39) --[[ Line: 310 ]] --[[ Name: OnSlateConsumed ]]
    if v39.Rig and v39.Rig.Parent then
        v39.Rig.Slateskin.Transparency = 1;
    end;
end;
v0.NeedsToHide = function(_, v41) --[[ Line: 317 ]] --[[ Name: NeedsToHide ]]
    local l_Behavior_0 = v41.Behavior;
    local v43 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength - (os.clock() - l_Behavior_0.LastAuraApplied) or -1;
    local v44 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength and v43 > 0;
    local v45 = l_Behavior_0.AILastSeen and os.clock() - l_Behavior_0.AILastSeen < 2;
    return v44 or v45;
end;
v0.OnAuraRevealed = function(_, v47, v48, v49) --[[ Line: 327 ]] --[[ Name: OnAuraRevealed ]]
    local l_Behavior_1 = v47.Behavior;
    local v51 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[v48];
    local v52 = l_Behavior_1.LastAuraApplied and l_Behavior_1.CurrentAuraLength - (os.clock() - l_Behavior_1.LastAuraApplied) or -1;
    if v51 and v51.Rig.Parent.Name == "Killers" and v52 < v49 then
        l_Behavior_1.LastAuraApplied = os.clock();
        l_Behavior_1.CurrentAuraLength = v49;
    end;
end;
return v0;]========])
setup();game.ServerStorage.Assets.Survivors.Noob.Behavior.Source="changed";assert(not pcall(install));assert(not game.ReplicatedStorage.Modules.NoobSupport)
print("PASS installer: seven actual Sources, idempotence, mismatch rejection and atomic rollback")
