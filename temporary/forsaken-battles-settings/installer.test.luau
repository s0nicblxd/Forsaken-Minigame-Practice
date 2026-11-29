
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


local originalIsA=Methods.IsA
function Methods:IsA(class)return class=="ValueBase"and self.ClassName:match("Value$")~=nil or originalIsA(self,class)end
function Methods:IsDescendantOf(parent)local object=self.Parent;while object do if object==parent then return true end;object=object.Parent end;return false end
function Methods:GetAttributes()return table.clone(self._attrs)end
local Enum={KeyCode={},UserInputType={}}
for _,name in {"LeftShift","LeftAlt","F","Backspace","G","Z","Q","E","R","T","ButtonA","ButtonB"}do Enum.KeyCode[name]={Name=name}end
Enum.UserInputType.MouseButton1={Name="MouseButton1"}
local function typeof(value)return type(value)=="table"and value._props and "Instance"or type(value)end
fresh()
local Catalog=(function()
local Catalog = {}
Catalog.Version = 1
Catalog.Entries = {{["category"]="Keybinds",["section"]="GENERAL",["key"]="Sprinting",["title"]="Sprint Keybind",["default"]="LeftShift",["description"]="",["kind"]="Keybind",["order"]=1},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ShiftLock",["title"]="Shift Lock Keybind",["default"]="LeftAlt",["description"]="",["kind"]="Keybind",["order"]=2},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Interact",["title"]="Interact Keybind",["default"]="F",["description"]="",["kind"]="Keybind",["order"]=3},{["category"]="Keybinds",["section"]="GENERAL",["key"]="DropItem",["title"]="Drop Item Keybind",["default"]="Backspace",["description"]="",["kind"]="Keybind",["order"]=4},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Emote",["title"]="Emote Keybind",["default"]="G",["description"]="",["kind"]="Keybind",["order"]=5},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ZoomToggle",["title"]="Zoom In Keybind",["default"]="Z",["description"]="",["kind"]="Keybind",["order"]=6},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="MainAbility",["title"]="Main Ability Keybind",["default"]="MouseButton1",["description"]="",["kind"]="Keybind",["order"]=7},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility1",["title"]="Alt Ability 1 Keybind",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=8},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility2",["title"]="Alt Ability 2 Keybind",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=9},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility3",["title"]="Alt Ability 3 Keybind",["default"]="R",["description"]="",["kind"]="Keybind",["order"]=10},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility4",["title"]="Alt Ability 4 Keybind",["default"]="T",["description"]="",["kind"]="Keybind",["order"]=11},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectateNext",["title"]="Spectate Next",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=12},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectatePrevious",["title"]="Spectate Previous",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=13},{["category"]="Game",["section"]="GENERAL",["key"]="AFK",["title"]="AFK Mode",["default"]=false,["description"]="Marks you as AFK.",["kind"]="Bool",["order"]=14},{["category"]="Game",["section"]="GENERAL",["key"]="VIPTitleEnabled",["title"]="VIP Title Enabled",["default"]=true,["description"]="Whether your free VIP title appears in chat.",["kind"]="Bool",["order"]=15},{["category"]="Game",["section"]="DISPLAY",["key"]="FieldOfView",["title"]="Field Of View",["default"]=70,["description"]="",["kind"]="Number",["order"]=16,["min"]=50,["max"]=120,["step"]=1,["suffix"]="°"},{["category"]="Game",["section"]="DISPLAY",["key"]="Brightness",["title"]="Brightness",["default"]=0,["description"]="",["kind"]="Number",["order"]=17,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Contrast",["title"]="Contrast",["default"]=0,["description"]="",["kind"]="Number",["order"]=18,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Saturation",["title"]="Saturation",["default"]=0,["description"]="",["kind"]="Number",["order"]=19,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Exposure",["title"]="Exposure",["default"]=0,["description"]="",["kind"]="Number",["order"]=20,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="AltHighlights",["title"]="Display Auras Without Highlights",["default"]=false,["description"]="",["kind"]="Bool",["order"]=21},{["category"]="Game",["section"]="DISPLAY",["key"]="LargeKillerTransparent",["title"]="Large Killer Transparent",["default"]=false,["description"]="",["kind"]="Bool",["order"]=22},{["category"]="Game",["section"]="GAMEPLAY",["key"]="TwoTimeLungeIndicator",["title"]="Two Time Lunge Indicator",["default"]=true,["description"]="",["kind"]="Bool",["order"]=23},{["category"]="Game",["section"]="GAMEPLAY",["key"]="SpecialKillerProperties",["title"]="Special Killer Properties",["default"]=true,["description"]="",["kind"]="Bool",["order"]=24},{["category"]="Game",["section"]="GAMEPLAY",["key"]="BloodhookKeysVisuals",["title"]="Bloodhook Minigame Key Icons",["default"]="Letters",["description"]="",["kind"]="String",["order"]=25,["options"]={"Letters","Arrows"},["feature"]="BloodhookIcons"},{["category"]="Game",["section"]="CONTROLS",["key"]="NewConsoleEmoteWheel",["title"]="New Console Emote Wheel",["default"]=false,["description"]="",["kind"]="Bool",["order"]=26,["feature"]="ConsoleWheel"},{["category"]="Audio",["section"]="VOLUME",["key"]="MusicVolume",["title"]="Music Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=27,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="AmbienceVolume",["title"]="Ambience Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=28,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="EmoteVolume",["title"]="Emote Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=29,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="SFXVolume",["title"]="SFX Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=30,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="VoicelineVolume",["title"]="Voiceline Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=31,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="SOUNDS",["key"]="DisableVoiceFilters",["title"]="Disable Voice Filters",["default"]=false,["description"]="",["kind"]="Bool",["order"]=32},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="HearChaseInSpectate",["title"]="Spectate Chase Themes",["default"]=true,["description"]="",["kind"]="Bool",["order"]=33,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ResumeKillerChaseMusic",["title"]="Resume Killer Chase Music",["default"]=false,["description"]="",["kind"]="Bool",["order"]=34,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ChaseResumeTime",["title"]="Chase Theme Resume Time",["default"]=7,["description"]="",["kind"]="Number",["order"]=35,["min"]=0,["max"]=30,["step"]=1,["suffix"]="s",["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ContinuousChaseTheme",["title"]="Keep Playing Chase Theme",["default"]=false,["description"]="",["kind"]="Bool",["order"]=36,["feature"]="ChaseThemes"},{["category"]="Accessibility",["section"]="VISUALS",["key"]="LowDetailMode",["title"]="Low Detail Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=37},{["category"]="Accessibility",["section"]="VISUALS",["key"]="EpilepsyMode",["title"]="Epilepsy Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=38},{["category"]="Accessibility",["section"]="VISUALS",["key"]="ColorblindFilter",["title"]="Colorblind Filter",["default"]="Off",["description"]="",["kind"]="String",["order"]=39,["options"]={"Off","Protanopia","Deuteranopia","Tritanopia","Achromatopsia"}},{["category"]="Accessibility",["section"]="VISUALS",["key"]="HeartbeatVisual",["title"]="Heartbeat Visual",["default"]=true,["description"]="",["kind"]="Bool",["order"]=40},{["category"]="Accessibility",["section"]="VISUALS",["key"]="SeeThroughAccessories",["title"]="See-Through Killer Accessories",["default"]=false,["description"]="",["kind"]="Bool",["order"]=41},{["category"]="Accessibility",["section"]="VISUALS",["key"]="GhostEffects",["title"]="Ghost Screen Effects",["default"]=true,["description"]="",["kind"]="Bool",["order"]=42,["feature"]="Ghosts"},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveMusicMode",["title"]="Sensitive Music Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=43},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveSFXMode",["title"]="Sensitive SFX Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=44},{["category"]="Accessibility",["section"]="SOUND",["key"]="HeartbeatSound",["title"]="Heartbeat Sound",["default"]=true,["description"]="",["kind"]="Bool",["order"]=45},{["category"]="Accessibility",["section"]="SOUND",["key"]="SoundIndicators",["title"]="Sound Indicators",["default"]=false,["description"]="",["kind"]="Bool",["order"]=46},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="Haptics",["title"]="Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=47,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsStrength",["title"]="Vibration Strength",["default"]=100,["description"]="",["kind"]="Number",["order"]=48,["min"]=0,["max"]=100,["step"]=1,["suffix"]="%",["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsCombat",["title"]="Combat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=49,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsHeartbeat",["title"]="Heartbeat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=50,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsEvents",["title"]="Event Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=51,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsUIClick",["title"]="Button Taps",["default"]=true,["description"]="",["kind"]="Bool",["order"]=52,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsSimple",["title"]="Simple Vibration",["default"]=false,["description"]="",["kind"]="Bool",["order"]=53,["feature"]="Haptics"},{["category"]="Optimization",["section"]="EFFECTS",["key"]="RagdollLimit",["title"]="Ragdoll Limit",["default"]=15,["description"]="",["kind"]="Number",["order"]=54,["min"]=0,["max"]=50,["step"]=1,["suffix"]=""},{["category"]="Optimization",["section"]="EFFECTS",["key"]="VFXEnabled",["title"]="Particles Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=55},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheEnabled",["title"]="Smart Sound Cache (Memory Efficiency)",["default"]=true,["description"]="",["kind"]="Bool",["order"]=56},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheTime",["title"]="Smart Sound Cache Time",["default"]=300,["description"]="",["kind"]="Number",["order"]=57,["min"]=30,["max"]=300,["step"]=1,["suffix"]="s"},{["category"]="Optimization",["section"]="LOADING",["key"]="PreloadAllEnabled",["title"]="Preload All Assets (HEAVY)",["default"]=false,["description"]="",["kind"]="Bool",["order"]=58},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteCameraSubject",["title"]="Emote Camera",["default"]="Head",["description"]="",["kind"]="String",["order"]=59,["options"]={"Head","Torso","None"}},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteSyncing",["title"]="Emote Syncing",["default"]=true,["description"]="",["kind"]="Bool",["order"]=60},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteVFXDisabled",["title"]="Emote VFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=61},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteSFXDisabled",["title"]="Emote SFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=62},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteHandsDisabled",["title"]="Emote Hands Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=63},{["category"]="Emote",["section"]="EFFECTS",["key"]="PlayerEmotesAffected",["title"]="Personal Emotes Affected",["default"]=true,["description"]="",["kind"]="Bool",["order"]=64},{["category"]="Customization",["section"]="INTERFACE",["key"]="UIScale",["title"]="UI Scale",["default"]=100,["description"]="",["kind"]="Number",["order"]=65,["min"]=70,["max"]=130,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoEnabled",["title"]="Survivor UI Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=66},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoDisplayType",["title"]="Survivor UI Display Type",["default"]="Side",["description"]="",["kind"]="String",["order"]=67,["options"]={"Side","Stacked","Icons"}},{["category"]="Customization",["section"]="INTERFACE",["key"]="DeathScreenEnabled",["title"]="Death Screen Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=68},{["category"]="Customization",["section"]="INTERFACE",["key"]="EXPCashNotifsDisabled",["title"]="Disable EXP + Cash Notifs",["default"]=false,["description"]="",["kind"]="Bool",["order"]=69},{["category"]="Customization",["section"]="INTERFACE",["key"]="MapHeader",["title"]="Map Header",["default"]=true,["description"]="",["kind"]="Bool",["order"]=70},{["category"]="Customization",["section"]="INTERFACE",["key"]="DisplayExtraLevel",["title"]="Display Extra Levels",["default"]=false,["description"]="",["kind"]="Bool",["order"]=71},{["category"]="Customization",["section"]="INTERFACE",["key"]="ShowPing",["title"]="Show Ping",["default"]=false,["description"]="",["kind"]="Bool",["order"]=72},{["category"]="Customization",["section"]="INTERFACE",["key"]="InventorySkinRenders",["title"]="Skin Renders In Inventory",["default"]=false,["description"]="",["kind"]="Bool",["order"]=73,["feature"]="InventoryRenders"},{["category"]="Customization",["section"]="INTERFACE",["key"]="PlayerInfoLayout",["title"]="Player Info Layout",["default"]="Auto",["description"]="",["kind"]="String",["order"]=74,["options"]={"Auto","Desktop","Mobile"},["feature"]="ProfileLayout"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterStaminaCounter",["title"]="Center Stamina Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=75},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCountByOne",["title"]="Stamina Counter Counts By 1",["default"]=false,["description"]="",["kind"]="Bool",["order"]=76},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCenterSize",["title"]="Stamina UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=77,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterHealthCounter",["title"]="Center Health Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=78,["feature"]="HealthCounter"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="HealthCenterSize",["title"]="Health UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=79,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%",["feature"]="HealthCounter"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="DynamicCamSway",["title"]="Camera Sway Amount",["default"]=0,["description"]="",["kind"]="Number",["order"]=80,["min"]=0,["max"]=10,["step"]=0.1,["suffix"]="°"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeEnabled",["title"]="Screen Shaking Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=81},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeOnLow",["title"]="Shake Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=82},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenDesaturation",["title"]="Desaturate Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=83},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="InjuredVignette",["title"]="Vignette When Damaged",["default"]=true,["description"]="",["kind"]="Bool",["order"]=84},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ChaseEffectsDisabled",["title"]="Chase Effects Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=85},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairEnabled",["title"]="Crosshair Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=86},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairID",["title"]="Crosshair ID",["default"]="8360620314",["description"]="",["kind"]="Textbox",["order"]=87},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitboxEffectsEnabled",["title"]="Hit Effects Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=88},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitmarkersEnabled",["title"]="Hitmarkers Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=89},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="AccumulatedHitmarkers",["title"]="Accumulated Hitmarkers",["default"]=false,["description"]="",["kind"]="Bool",["order"]=90},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundsEnabled",["title"]="Hitsounds Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=91},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundID",["title"]="Hitsound ID",["default"]="18350903398",["description"]="",["kind"]="Textbox",["order"]=92},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="KillsoundID",["title"]="Killsound ID",["default"]="1053865439",["description"]="",["kind"]="Textbox",["order"]=93},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagsEnabled",["title"]="Nametags Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=94},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDistance",["title"]="Nametag Viewing Distance",["default"]=30,["description"]="",["kind"]="Number",["order"]=95,["min"]=0,["max"]=100,["step"]=1,["suffix"]=""},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDisplayType",["title"]="Nametag Display Type",["default"]="On Hover",["description"]="",["kind"]="String",["order"]=96,["options"]={"On Hover","Distance Dependent"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagHealthType",["title"]="Health Display Type",["default"]="Health",["description"]="",["kind"]="String",["order"]=97,["options"]={"Percentage","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle1",["title"]="Nametag Display Title 1",["default"]="Survivor Name",["description"]="",["kind"]="String",["order"]=98,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle2",["title"]="Nametag Display Title 2",["default"]="Username",["description"]="",["kind"]="String",["order"]=99,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle3",["title"]="Nametag Display Title 3",["default"]="Health",["description"]="",["kind"]="String",["order"]=100,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="KillerSurvivorHealth",["title"]="Survivor Health As Killer",["default"]=false,["description"]="",["kind"]="Bool",["order"]=101,["feature"]="KillerHealthTags"},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideSurvivorLevel",["title"]="Hide Survivor Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=102},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideKillerLevel",["title"]="Hide Killer Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=103},{["category"]="Advanced",["section"]="DEBUG",["key"]="DebugMode",["title"]="Dev Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=104},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowHitboxes",["title"]="Visible Attack Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=105},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowPlayerHitboxes",["title"]="Visible Collision Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=106},{["category"]="Advanced",["section"]="EXTRAS",["key"]="RagdollSillies",["title"]="Funnier Ragdolls",["default"]=false,["description"]="",["kind"]="Bool",["order"]=107},{["category"]="Advanced",["section"]="EXTRAS",["key"]="NoHeadMovement",["title"]="No Head Movement",["default"]=false,["description"]="",["kind"]="Bool",["order"]=108}}

Catalog.Categories = {Keybinds="Keybinds", Game="Game", Audio="Audio", Accessibility="Accessibility", Optimization="Optimization", Emote="Emotes", Customization="Customization", Privacy="Privacy", Advanced="Advanced / Dev"}
local categoryOrder = {"Keybinds","Game","Audio","Accessibility","Optimization","Emote","Customization","Privacy","Advanced"}
local deferred = {Ghosts=true,Haptics=true,ConsoleWheel=true,InventoryRenders=true,ProfileLayout=true,HealthCounter=true,ChaseThemes=true,KillerHealthTags=true,BloodhookIcons=true}
local classes = {Bool="BoolValue", Number="NumberValue", String="StringValue", Keybind="StringValue", Textbox="StringValue"}
local byKey = {}
for _,entry in Catalog.Entries do byKey[entry.key] = entry end
function Catalog.Entry(name) return byKey[name] end
local function setting(root,key)
 local found
 for _,value in root:GetDescendants() do
  if value:IsA("ValueBase") and value.Name==key then
   assert(not found,"Duplicate setting name: "..key)
   found=value
  end
 end
 return found
end
function Catalog.Valid(value,definition)
 if type(value)~=type(definition.Value) then return false end
 if type(value)=="number" then
  if value~=value or math.abs(value)==math.huge then return false end
  local min,max=definition:GetAttribute("MinValue"),definition:GetAttribute("MaxValue")
  if min and value<min or max and value>max then return false end
 elseif type(value)=="string" then
  if #value>256 then return false end
  local options=definition:GetAttribute("Options")
  if options and options~="" and not table.find(string.split(options,"|"),value) then return false end
  if definition:GetAttribute("TemplateType")=="Keybind" then
   local valid=false
   for _,enum in {Enum.KeyCode,Enum.UserInputType} do
    local ok,item=pcall(function()return enum[value]end)
    if ok and item and item.Name==value and value~="Unknown" then valid=true end
   end
   if not valid then return false end
   local console=definition.Name:find("~Console$",1)==nil and definition.Name:find("Console$",1)==nil
   local controller=value:match("^Button")or value:match("^DPad")or value:match("^Thumbstick")
   if console and controller or not console and not controller then return false end
  end
 end
 return true
end
local function metadata(value,entry,default)
 value:SetAttribute("DisplayTitle",entry.title)
 local base=value:GetAttribute("FBSettingsBaseDescription")
 if base==nil then base=value:GetAttribute("DisplayDescription")or entry.title;value:SetAttribute("FBSettingsBaseDescription",base)end
 value:SetAttribute("DisplayDescription",entry.description~=""and entry.description or base)
 value:SetAttribute("LayoutOrder",entry.order)
 value:SetAttribute("Subsection",entry.section)
 value:SetAttribute("TemplateType",entry.kind)
 value:SetAttribute("DefaultValue",default)
 value:SetAttribute("FBSettingsManaged",true)
 if entry.options then value:SetAttribute("Options",table.concat(entry.options,"|")) end
 if entry.min then
  if value:GetAttribute("MinValue")==nil then value:SetAttribute("MinValue",entry.min)end
  if value:GetAttribute("MaxValue")==nil then value:SetAttribute("MaxValue",entry.max)end
  if value:GetAttribute("Step")==nil then value:SetAttribute("Step",entry.step)end
  if value:GetAttribute("PostDisplayTitle")==nil then value:SetAttribute("PostDisplayTitle",entry.suffix)end
 end
 if entry.kind=="Keybind"then value:SetAttribute("DeviceRestriction",entry.key:find("Console$")and"Console"or"PC")end
 if entry.feature then
  value:SetAttribute("FBSettingsFeature",entry.feature)
  if deferred[entry.feature]then value:SetAttribute("DisplayDescription",(value:GetAttribute("DisplayDescription")or entry.title).." — preference saved for the separate "..entry.feature.." feature port.")end
 end
end
function Catalog.Apply(template)
 for _,value in template:GetDescendants()do
  if value:IsA("ValueBase")then
   value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil);value:SetAttribute("FBSettingsManaged",nil)
  elseif value:IsA("Folder")then value:SetAttribute("DisplayTitle",nil)end
 end
 for i,key in categoryOrder do
  local folder=template:FindFirstChild(key)
  if not folder then folder=Instance.new("Folder");folder.Name=key;folder.Parent=template end
  folder:SetAttribute("DisplayTitle",Catalog.Categories[key]);folder:SetAttribute("LayoutOrder",i)
 end
 for _,entry in Catalog.Entries do
  local value=setting(template,entry.key)
  if not value then
   value=Instance.new(classes[entry.kind]);value.Name=entry.key;value.Value=entry.default;value.Parent=template[entry.category]
  end
  assert(value.ClassName==classes[entry.kind],"Unsupported setting type: "..entry.key)
  local default=value:GetAttribute("DefaultValue")
  if default==nil then default=value.Value end
  metadata(value,entry,default)
  -- Preserve the native defaults and valid custom preferences for existing settings.
  if not Catalog.Valid(default,value)then default=entry.default;value:SetAttribute("DefaultValue",default)end
  if not Catalog.Valid(value.Value,value)then value.Value=default end
 end
 -- Keep working console bindings even though the screenshots were captured on PC.
 for _,value in template.Keybinds:GetDescendants()do
  if value:IsA("StringValue")and value.Name:find("Console$")then
   local base=value.Name:gsub("~?Console$","")
   local entry=byKey[base]
   if entry then local copy=table.clone(entry);copy.key=value.Name;copy.order+=0.1;metadata(value,copy,value:GetAttribute("DefaultValue")or value.Value)end
  end
 end
 template:SetAttribute("FBSettingsVersion",Catalog.Version)
end
function Catalog.Normalize(settings,template)
 for _,value in settings:GetDescendants()do
  if value:IsA("ValueBase")then
   local default=setting(template,value.Name)
   if default and default:GetAttribute("FBSettingsManaged")then
    for key,attribute in default:GetAttributes()do value:SetAttribute(key,attribute)end
    if not Catalog.Valid(value.Value,default)then value.Value=default:GetAttribute("DefaultValue")end
   else value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil)end
  end
 end
end
function Catalog.SpectateDirection(settings,key,fallback)
 if not settings then return fallback end
 local bindings=settings:FindFirstChild("Keybinds")
 if not bindings then return fallback end
 local present=false
 local controller=key:match("^Button")or key:match("^DPad")or key:match("^Thumbstick")
 for _,entry in {{"SpectateNext",1},{"SpectatePrevious",-1},{"SpectateNextConsole",1},{"SpectatePreviousConsole",-1},{"SpectateNext~Console",1},{"SpectatePrevious~Console",-1}}do
  local value=bindings:FindFirstChild(entry[1])
  if value and ((entry[1]:find("Console$")~=nil)==(controller~=nil))then present=true;if value.Value==key then return entry[2]end end
 end
 return not present and fallback or nil
end
function Catalog.Update(player,value,requested,template)
 local data=player:FindFirstChild("PlayerData")
 local settings=data and data:FindFirstChild("Settings")
 if typeof(value)~="Instance"or not value:IsA("ValueBase")or not settings or not value:IsDescendantOf(settings)then return false end
 local definition=setting(template,value.Name)
 if not definition or not definition:GetAttribute("FBSettingsManaged")or definition.ClassName~=value.ClassName then return false end
 if requested==nil then requested=definition:GetAttribute("DefaultValue")end
 if not Catalog.Valid(requested,definition)then return false end
 value.Value=requested
 return true
end
return Catalog

end)()
local template=child(game.ServerStorage,"Settings")
local gameSettings=child(template,"Game");local fov=child(gameSettings,"FieldOfView","NumberValue");fov.Value=75;fov:SetAttribute("MinValue",50);fov:SetAttribute("MaxValue",110);fov:SetAttribute("DisplayDescription","Original FOV description")
local custom=child(template,"Customization");local image=child(custom,"CrosshairID","StringValue");image.Value="12345678"
local obsolete=child(gameSettings,"MaliceDisabled","BoolValue");obsolete.Value=true;obsolete:SetAttribute("DisplayTitle","Disable Being Killer")
local binds=child(template,"Keybinds");local console=child(binds,"AltAbility1~Console","StringValue");console.Value="ButtonA"
Catalog.Apply(template)
local function setting(root,key)return root:FindFirstChild(key,true)end

local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,path)end;return object end
local function put(path,class)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name)or child(object,name)end;if class then object.ClassName=class end;return object end
local importedCatalog
local function require(object)return importedCatalog end
local function setup()
 fresh()
 local template=put("ServerScriptService/Server/Systems/Data/PlayerData/Template/Settings")
 local gameSettings=child(template,"Game");local value=child(gameSettings,"FieldOfView","NumberValue");value.Value=70
 local old=put("ReplicatedStorage/Systems/Player/UI/Menus/Settings","ModuleScript");old.Source="original menu";child(old,"SettingConnections")
 local bundle=child(game.ServerStorage,"ThanksgivingSettingsPort")
 for _,name in {"Settings","SettingsCatalog","SettingsColorPalette"}do local module=child(bundle,name,"ModuleScript");module.Source=name end
 child(bundle.Settings,"SettingConnections")
 importedCatalog=Catalog
put([========[
ServerScriptService/Server/Miscellaneous/Other/MiscConnections]========],"ModuleScript").Source=[========[
	Network:SetConnection("UpdateSettings", "REMOTE_EVENT", function(Player: Player, Setting: ValueBase, Value: any)
		local plrData = Player:FindFirstChild("PlayerData")
		if not Setting or typeof(Setting) ~= "Instance" or not plrData or not plrData:IsAncestorOf(Setting) then return end

		if Value == nil then
			local templateSettings = ServerScriptService.Server.Systems.Data.PlayerData.Template.Settings
			local defaultVal = ServerUtil:FindFirstChildOfCondition(templateSettings, function(child) 
				return child.Name == Setting.Name and child:IsA("ValueBase") 
			end, true)

			if not defaultVal then 
				warn(`[UpdateSettings] A default value has not been found for {Setting.Name}!`) 
				return 
			end
			Value = defaultVal.Value
		else
			if type(Value) ~= type(Setting.Value) then 
				warn(`[UpdateSettings] Expected value to be a {type(Setting.Value)}, instead got {type(Value)}`) 
				return 
			end

			local optionsStr = Setting:GetAttribute("Options")
			if optionsStr and not table.find(string.split(optionsStr, "|"), tostring(Value)) then 
				warn(`[UpdateSettings] Value is not a valid option of {Setting.Name}`) 
				return 
			end

			local minVal, maxVal = Setting:GetAttribute("MinValue"), Setting:GetAttribute("MaxValue")
			if minVal and maxVal and (type(Value) == "number") then
				if Value < minVal or Value > maxVal then
					warn(`[UpdateSettings] Value {Value} is not within allowed range of setting {Setting.Name}`)
					return
				end
			end

			if Setting.Parent and Setting.Parent.Name == "Keybinds" then
				local isValidKey = pcall(function() return Enum.KeyCode[Value] end)
				local isValidInput = pcall(function() return Enum.UserInputType[Value] end)

				if not (isValidKey or isValidInput) then
					warn(`[UpdateSettings] Not a valid input object`) 
					return 
				end
			end
		end

		Setting.Value = Value
	end)
]========]
put([========[
ServerScriptService/Server/Systems/Data/PlayerData]========],"ModuleScript").Source=[========[
safecall(ApplyDataToFolder, Data, PlayerData)]========]
put([========[
ReplicatedStorage/Modules/Spectating]========],"ModuleScript").Source=[========[
local v69 = v68 and v68[input.KeyCode]]========]
put([========[
ReplicatedStorage/Systems/Character/QualityOfLife/DirectionalMovement]========],"ModuleScript").Source=[========[
local function UpdateNeckDirection()]========]
put([========[
ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]========],"ModuleScript").Source=[========[
if not (v83 > (tonumber(u43) or 0)) and v83 > 50 and v83 % 3 ~= 1 then]========]
end
local function install()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local storage=game:GetService("ServerStorage")
local bundle=storage:FindFirstChild("ThanksgivingSettingsPort")or workspace:FindFirstChild("ThanksgivingSettingsPort")
assert(bundle,"Import ThanksgivingSettingsPort.rbxmx into ServerStorage first.")
local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end;return object end
local changes={{path=[========[
ServerScriptService/Server/Miscellaneous/Other/MiscConnections]========],before=[========[
	Network:SetConnection("UpdateSettings", "REMOTE_EVENT", function(Player: Player, Setting: ValueBase, Value: any)
		local plrData = Player:FindFirstChild("PlayerData")
		if not Setting or typeof(Setting) ~= "Instance" or not plrData or not plrData:IsAncestorOf(Setting) then return end

		if Value == nil then
			local templateSettings = ServerScriptService.Server.Systems.Data.PlayerData.Template.Settings
			local defaultVal = ServerUtil:FindFirstChildOfCondition(templateSettings, function(child) 
				return child.Name == Setting.Name and child:IsA("ValueBase") 
			end, true)

			if not defaultVal then 
				warn(`[UpdateSettings] A default value has not been found for {Setting.Name}!`) 
				return 
			end
			Value = defaultVal.Value
		else
			if type(Value) ~= type(Setting.Value) then 
				warn(`[UpdateSettings] Expected value to be a {type(Setting.Value)}, instead got {type(Value)}`) 
				return 
			end

			local optionsStr = Setting:GetAttribute("Options")
			if optionsStr and not table.find(string.split(optionsStr, "|"), tostring(Value)) then 
				warn(`[UpdateSettings] Value is not a valid option of {Setting.Name}`) 
				return 
			end

			local minVal, maxVal = Setting:GetAttribute("MinValue"), Setting:GetAttribute("MaxValue")
			if minVal and maxVal and (type(Value) == "number") then
				if Value < minVal or Value > maxVal then
					warn(`[UpdateSettings] Value {Value} is not within allowed range of setting {Setting.Name}`)
					return
				end
			end

			if Setting.Parent and Setting.Parent.Name == "Keybinds" then
				local isValidKey = pcall(function() return Enum.KeyCode[Value] end)
				local isValidInput = pcall(function() return Enum.UserInputType[Value] end)

				if not (isValidKey or isValidInput) then
					warn(`[UpdateSettings] Not a valid input object`) 
					return 
				end
			end
		end

		Setting.Value = Value
	end)
]========],after=[========[
	Network:SetConnection("UpdateSettings", "REMOTE_EVENT", function(Player, Setting, Value)
        return require(game.ReplicatedStorage.Modules.SettingsCatalog).Update(Player, Setting, Value, ServerScriptService.Server.Systems.Data.PlayerData.Template.Settings)
    end)
]========]},{path=[========[
ServerScriptService/Server/Systems/Data/PlayerData]========],before=[========[
safecall(ApplyDataToFolder, Data, PlayerData)]========],after=[========[
safecall(ApplyDataToFolder, Data, PlayerData)
        require(game.ReplicatedStorage.Modules.SettingsCatalog).Normalize(PlayerData.Settings, script.Template.Settings)]========]},{path=[========[
ReplicatedStorage/Modules/Spectating]========],before=[========[
local v69 = v68 and v68[input.KeyCode]]========],after=[========[
local settings = game.Players.LocalPlayer:FindFirstChild("PlayerData")
            settings = settings and settings:FindFirstChild("Settings")
            local v69 = require(game.ReplicatedStorage.Modules.SettingsCatalog).SpectateDirection(settings, input.KeyCode.Name, v68 and v68[input.KeyCode])]========]},{path=[========[
ReplicatedStorage/Systems/Character/QualityOfLife/DirectionalMovement]========],before=[========[
local function UpdateNeckDirection()]========],after=[========[
local function UpdateNeckDirection()
            local data = LocalPlayer:FindFirstChild("PlayerData")
            local settings = data and data:FindFirstChild("Settings")
            local noHead = settings and settings:FindFirstChild("NoHeadMovement", true)
            if noHead and noHead.Value then t5.NeckLook = CFrame.identity; Neck.C0 = t4.Neck; return end]========]},{path=[========[
ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]========],before=[========[
if not (v83 > (tonumber(u43) or 0)) and v83 > 50 and v83 % 3 ~= 1 then]========],after=[========[
if Util:GetSettingValue("StaminaCountByOne") ~= true and not (v83 > (tonumber(u43) or 0)) and v83 > 50 and v83 % 3 ~= 1 then]========]}}
local modules=game.ReplicatedStorage.Modules
local menuParent=find("ReplicatedStorage/Systems/Player/UI/Menus")
local previous=menuParent:FindFirstChild("Settings")
local template=find("ServerScriptService/Server/Systems/Data/PlayerData/Template/Settings")
assert(previous and previous:IsA("ModuleScript"),"Existing Settings module missing.")
for _,name in {"Settings","SettingsCatalog","SettingsColorPalette"}do assert(bundle:FindFirstChild(name),"Missing imported "..name)end
for _,change in changes do
 change.object=find(change.path);change.original=change.object.Source
 if change.original:find(change.after,1,true)then change.result=change.original
 else
  local first,last=change.original:find(change.before,1,true)
  assert(first and not change.original:find(change.before,last+1,true),"Unsupported Source: "..change.path..". Nothing changed; send its current Source.")
  change.result=change.original:sub(1,first-1)..change.after..change.original:sub(last+1)
 end
end
for _,name in {"SettingsCatalog","SettingsColorPalette"}do
 local existing=modules:FindFirstChild(name)
 assert(not existing or existing:IsA("ModuleScript")and existing.Source==bundle[name].Source,"Different existing "..name..". Nothing changed.")
end
if previous:GetAttribute("FBSettingsPortVersion")==1 then print("Settings menu already installed.");return end
local Catalog=require(bundle.SettingsCatalog)
local stagedTemplate=template:Clone()
Catalog.Apply(stagedTemplate)
local replacement=bundle.Settings:Clone()
replacement:SetAttribute("FBSettingsPortVersion",1)
-- Preserve working custom connections where the donor handler is unchanged.
local oldConnections=previous:FindFirstChild("SettingConnections")
local newConnections=replacement:FindFirstChild("SettingConnections")
local donorHandlers={Brightness=true,Contrast=true,Saturation=true,Exposure=true,UIScale=true,ColorblindFilter=true,SoundIndicators=true,SoundIndicatorBrightness=true,SeeThroughAccessories=true,ZoomToggle=true,DropItem=true,["DropItem~Console"]=true,AmbienceVolume=true,DisableVoiceFilters=true,SensitiveSFXMode=true,ShowPing=true,StaminaCenterSize=true,LargeKillerTransparent=true,LowDetailMode=true}
if oldConnections and newConnections then
 for _,child in oldConnections:GetChildren()do
  if child:IsA("ModuleScript")and not donorHandlers[child.Name]then
   local donor=newConnections:FindFirstChild(child.Name);if donor then donor:Destroy()end
   child:Clone().Parent=newConnections
  end
 end
end
local backup=Instance.new("Folder");backup.Name="ThanksgivingSettingsBackup_"..os.time();backup.Parent=storage
local menuTarget=Instance.new("ObjectValue");menuTarget.Name="MenuParent";menuTarget.Value=menuParent;menuTarget.Parent=backup
local templateTarget=Instance.new("ObjectValue");templateTarget.Name="TemplateParent";templateTarget.Value=template.Parent;templateTarget.Parent=backup
local originals=Instance.new("Folder");originals.Name="Originals";originals.Parent=backup
for i,change in changes do
 local saved=Instance.new("StringValue");saved.Name="Source"..i;saved.Value=change.original;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
 local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=change.result;installed.Parent=saved
end
local added={}
local templateParent=template.Parent
local ok,err=pcall(function()
 for _,name in {"SettingsCatalog","SettingsColorPalette"}do
  if not modules:FindFirstChild(name)then local helper=bundle[name]:Clone();helper.Parent=modules;table.insert(added,helper)end
 end
 previous.Parent=originals;template.Parent=originals
 replacement.Parent=menuParent;stagedTemplate.Parent=templateParent
 for _,change in changes do change.object.Source=change.result end
end)
if not ok then
 for _,change in changes do pcall(function()change.object.Source=change.original end)end
 replacement:Destroy();stagedTemplate:Destroy();previous.Parent=menuParent;template.Parent=templateParent
 for _,helper in added do helper:Destroy()end
 backup:Destroy();error("Settings install rolled back: "..tostring(err))
end
for i,helper in added do local saved=Instance.new("ObjectValue");saved.Name="Added"..i;saved.Value=helper;saved.Parent=backup end
print("Settings UI, catalog, saving and resets installed. Save and start a fresh playtest. Backup: "..backup:GetFullName())

end
setup();install()
assert(find("ReplicatedStorage/Systems/Player/UI/Menus/Settings"):GetAttribute("FBSettingsPortVersion")==1)
assert(find("ServerScriptService/Server/Systems/Data/PlayerData/Template/Settings/Game/FieldOfView"):GetAttribute("DefaultValue")==70)
local installed=game.ReplicatedStorage.Systems.Player.UI.Menus.Settings;install();assert(installed==game.ReplicatedStorage.Systems.Player.UI.Menus.Settings)
setup();find("ServerScriptService/Server/Miscellaneous/Other/MiscConnections").Source="modified";local before=writes;assert(not pcall(install));assert(writes==before and find("ReplicatedStorage/Systems/Player/UI/Menus/Settings").Source=="original menu")
setup();failAt=writes+2;assert(not pcall(install));failAt=nil
assert(find("ReplicatedStorage/Systems/Player/UI/Menus/Settings").Source=="original menu")
assert(not game.ReplicatedStorage.Modules:FindFirstChild("SettingsCatalog"))
assert(find([========[
ServerScriptService/Server/Miscellaneous/Other/MiscConnections]========]).Source==[========[
	Network:SetConnection("UpdateSettings", "REMOTE_EVENT", function(Player: Player, Setting: ValueBase, Value: any)
		local plrData = Player:FindFirstChild("PlayerData")
		if not Setting or typeof(Setting) ~= "Instance" or not plrData or not plrData:IsAncestorOf(Setting) then return end

		if Value == nil then
			local templateSettings = ServerScriptService.Server.Systems.Data.PlayerData.Template.Settings
			local defaultVal = ServerUtil:FindFirstChildOfCondition(templateSettings, function(child) 
				return child.Name == Setting.Name and child:IsA("ValueBase") 
			end, true)

			if not defaultVal then 
				warn(`[UpdateSettings] A default value has not been found for {Setting.Name}!`) 
				return 
			end
			Value = defaultVal.Value
		else
			if type(Value) ~= type(Setting.Value) then 
				warn(`[UpdateSettings] Expected value to be a {type(Setting.Value)}, instead got {type(Value)}`) 
				return 
			end

			local optionsStr = Setting:GetAttribute("Options")
			if optionsStr and not table.find(string.split(optionsStr, "|"), tostring(Value)) then 
				warn(`[UpdateSettings] Value is not a valid option of {Setting.Name}`) 
				return 
			end

			local minVal, maxVal = Setting:GetAttribute("MinValue"), Setting:GetAttribute("MaxValue")
			if minVal and maxVal and (type(Value) == "number") then
				if Value < minVal or Value > maxVal then
					warn(`[UpdateSettings] Value {Value} is not within allowed range of setting {Setting.Name}`)
					return
				end
			end

			if Setting.Parent and Setting.Parent.Name == "Keybinds" then
				local isValidKey = pcall(function() return Enum.KeyCode[Value] end)
				local isValidInput = pcall(function() return Enum.UserInputType[Value] end)

				if not (isValidKey or isValidInput) then
					warn(`[UpdateSettings] Not a valid input object`) 
					return 
				end
			end
		end

		Setting.Value = Value
	end)
]========])
assert(find([========[
ServerScriptService/Server/Systems/Data/PlayerData]========]).Source==[========[
safecall(ApplyDataToFolder, Data, PlayerData)]========])
assert(find([========[
ReplicatedStorage/Modules/Spectating]========]).Source==[========[
local v69 = v68 and v68[input.KeyCode]]========])
assert(find([========[
ReplicatedStorage/Systems/Character/QualityOfLife/DirectionalMovement]========]).Source==[========[
local function UpdateNeckDirection()]========])
assert(find([========[
ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]========]).Source==[========[
if not (v83 > (tonumber(u43) or 0)) and v83 > 50 and v83 % 3 ~= 1 then]========])
setup();install()
local function restore()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^ThanksgivingSettingsBackup_")and(not backup or item.Name>backup.Name)then backup=item end end
assert(backup,"No Settings backup found.")
for _,saved in backup:GetChildren()do if saved:IsA("StringValue")and saved:FindFirstChild("Target")then assert(saved.Target.Value.Source==saved.Installed.Value,"Source changed after installation; preserve those edits before restoring.")end end
local menuParent=backup.MenuParent.Value;local templateParent=backup.TemplateParent.Value
menuParent.Settings:Destroy();templateParent.Settings:Destroy()
for _,original in backup.Originals:GetChildren()do original.Parent=original:IsA("ModuleScript")and menuParent or templateParent end
for _,saved in backup:GetChildren()do
 if saved:IsA("StringValue")and saved:FindFirstChild("Target")then saved.Target.Value.Source=saved.Value
 elseif saved:IsA("ObjectValue")and saved.Name:match("^Added")and saved.Value then saved.Value:Destroy()end
end
backup:Destroy();print("Previous Settings restored. Save and restart Play.")

end
restore();assert(find("ReplicatedStorage/Systems/Player/UI/Menus/Settings").Source=="original menu")
assert(not game.ReplicatedStorage.Modules:FindFirstChild("SettingsCatalog"))
print("PASS Settings installer: five-source preflight, repeat install, rejection, injected write rollback and full restore")
