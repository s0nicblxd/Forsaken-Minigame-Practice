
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




local function put(path,class)
 local parent=game;local pieces=string.split(path,"/")
 for i,name in pieces do parent=parent:FindFirstChild(name)or child(parent,name,i==#pieces and(class or "Folder")or "Folder")end
 return parent
end
local function setup()
 fresh()
 for _,path in {"ReplicatedStorage/Systems/Player/Game","ReplicatedStorage/Systems/Character/QualityOfLife","ServerScriptService/Server/Systems/Core","Workspace/Players/Spectating"}do put(path)end
 local template=put("ServerScriptService/Server/Systems/Data/PlayerData/Template")
 child(template,"Settings")
 local catalog=put("ReplicatedStorage/Modules/SettingsCatalog","ModuleScript");catalog.Source=[==========[
local Catalog = {}
Catalog.Version = 1
Catalog.Entries = {{["category"]="Keybinds",["section"]="GENERAL",["key"]="Sprinting",["title"]="Sprint Keybind",["default"]="LeftShift",["description"]="",["kind"]="Keybind",["order"]=1},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ShiftLock",["title"]="Shift Lock Keybind",["default"]="LeftAlt",["description"]="",["kind"]="Keybind",["order"]=2},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Interact",["title"]="Interact Keybind",["default"]="F",["description"]="",["kind"]="Keybind",["order"]=3},{["category"]="Keybinds",["section"]="GENERAL",["key"]="DropItem",["title"]="Drop Item Keybind",["default"]="Backspace",["description"]="",["kind"]="Keybind",["order"]=4},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Emote",["title"]="Emote Keybind",["default"]="G",["description"]="",["kind"]="Keybind",["order"]=5},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ZoomToggle",["title"]="Zoom In Keybind",["default"]="Z",["description"]="",["kind"]="Keybind",["order"]=6},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="MainAbility",["title"]="Main Ability Keybind",["default"]="MouseButton1",["description"]="",["kind"]="Keybind",["order"]=7},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility1",["title"]="Alt Ability 1 Keybind",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=8},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility2",["title"]="Alt Ability 2 Keybind",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=9},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility3",["title"]="Alt Ability 3 Keybind",["default"]="R",["description"]="",["kind"]="Keybind",["order"]=10},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility4",["title"]="Alt Ability 4 Keybind",["default"]="T",["description"]="",["kind"]="Keybind",["order"]=11},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectateNext",["title"]="Spectate Next",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=12},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectatePrevious",["title"]="Spectate Previous",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=13},{["category"]="Game",["section"]="GENERAL",["key"]="AFK",["title"]="AFK Mode",["default"]=false,["description"]="Marks you as AFK.",["kind"]="Bool",["order"]=14},{["category"]="Game",["section"]="GENERAL",["key"]="VIPTitleEnabled",["title"]="VIP Title Enabled",["default"]=true,["description"]="Whether your free VIP title appears in chat.",["kind"]="Bool",["order"]=15},{["category"]="Game",["section"]="DISPLAY",["key"]="FieldOfView",["title"]="Field Of View",["default"]=70,["description"]="",["kind"]="Number",["order"]=16,["min"]=50,["max"]=120,["step"]=1,["suffix"]="°"},{["category"]="Game",["section"]="DISPLAY",["key"]="Brightness",["title"]="Brightness",["default"]=0,["description"]="",["kind"]="Number",["order"]=17,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Contrast",["title"]="Contrast",["default"]=0,["description"]="",["kind"]="Number",["order"]=18,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Saturation",["title"]="Saturation",["default"]=0,["description"]="",["kind"]="Number",["order"]=19,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Exposure",["title"]="Exposure",["default"]=0,["description"]="",["kind"]="Number",["order"]=20,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="AltHighlights",["title"]="Display Auras Without Highlights",["default"]=false,["description"]="",["kind"]="Bool",["order"]=21},{["category"]="Game",["section"]="DISPLAY",["key"]="LargeKillerTransparent",["title"]="Large Killer Transparent",["default"]=false,["description"]="",["kind"]="Bool",["order"]=22},{["category"]="Game",["section"]="GAMEPLAY",["key"]="TwoTimeLungeIndicator",["title"]="Two Time Lunge Indicator",["default"]=true,["description"]="",["kind"]="Bool",["order"]=23},{["category"]="Game",["section"]="GAMEPLAY",["key"]="SpecialKillerProperties",["title"]="Special Killer Properties",["default"]=true,["description"]="",["kind"]="Bool",["order"]=24},{["category"]="Game",["section"]="GAMEPLAY",["key"]="BloodhookKeysVisuals",["title"]="Bloodhook Minigame Key Icons",["default"]="Letters",["description"]="",["kind"]="String",["order"]=25,["options"]={"Letters","Arrows"},["feature"]="BloodhookIcons"},{["category"]="Game",["section"]="CONTROLS",["key"]="NewConsoleEmoteWheel",["title"]="New Console Emote Wheel",["default"]=false,["description"]="",["kind"]="Bool",["order"]=26,["feature"]="ConsoleWheel"},{["category"]="Audio",["section"]="VOLUME",["key"]="MusicVolume",["title"]="Music Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=27,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="AmbienceVolume",["title"]="Ambience Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=28,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="EmoteVolume",["title"]="Emote Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=29,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="SFXVolume",["title"]="SFX Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=30,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="VoicelineVolume",["title"]="Voiceline Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=31,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="SOUNDS",["key"]="DisableVoiceFilters",["title"]="Disable Voice Filters",["default"]=false,["description"]="",["kind"]="Bool",["order"]=32},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="HearChaseInSpectate",["title"]="Spectate Chase Themes",["default"]=true,["description"]="",["kind"]="Bool",["order"]=33,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ResumeKillerChaseMusic",["title"]="Resume Killer Chase Music",["default"]=false,["description"]="",["kind"]="Bool",["order"]=34,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ChaseResumeTime",["title"]="Chase Theme Resume Time",["default"]=7,["description"]="",["kind"]="Number",["order"]=35,["min"]=0,["max"]=30,["step"]=1,["suffix"]="s",["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ContinuousChaseTheme",["title"]="Keep Playing Chase Theme",["default"]=false,["description"]="",["kind"]="Bool",["order"]=36,["feature"]="ChaseThemes"},{["category"]="Accessibility",["section"]="VISUALS",["key"]="LowDetailMode",["title"]="Low Detail Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=37},{["category"]="Accessibility",["section"]="VISUALS",["key"]="EpilepsyMode",["title"]="Epilepsy Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=38},{["category"]="Accessibility",["section"]="VISUALS",["key"]="ColorblindFilter",["title"]="Colorblind Filter",["default"]="Off",["description"]="",["kind"]="String",["order"]=39,["options"]={"Off","Protanopia","Deuteranopia","Tritanopia","Achromatopsia"}},{["category"]="Accessibility",["section"]="VISUALS",["key"]="HeartbeatVisual",["title"]="Heartbeat Visual",["default"]=true,["description"]="",["kind"]="Bool",["order"]=40},{["category"]="Accessibility",["section"]="VISUALS",["key"]="SeeThroughAccessories",["title"]="See-Through Killer Accessories",["default"]=false,["description"]="",["kind"]="Bool",["order"]=41},{["category"]="Accessibility",["section"]="VISUALS",["key"]="GhostEffects",["title"]="Ghost Screen Effects",["default"]=true,["description"]="",["kind"]="Bool",["order"]=42,["feature"]="Ghosts"},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveMusicMode",["title"]="Sensitive Music Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=43},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveSFXMode",["title"]="Sensitive SFX Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=44},{["category"]="Accessibility",["section"]="SOUND",["key"]="HeartbeatSound",["title"]="Heartbeat Sound",["default"]=true,["description"]="",["kind"]="Bool",["order"]=45},{["category"]="Accessibility",["section"]="SOUND",["key"]="SoundIndicators",["title"]="Sound Indicators",["default"]=false,["description"]="",["kind"]="Bool",["order"]=46},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="Haptics",["title"]="Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=47,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsStrength",["title"]="Vibration Strength",["default"]=100,["description"]="",["kind"]="Number",["order"]=48,["min"]=0,["max"]=100,["step"]=1,["suffix"]="%",["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsCombat",["title"]="Combat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=49,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsHeartbeat",["title"]="Heartbeat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=50,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsEvents",["title"]="Event Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=51,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsUIClick",["title"]="Button Taps",["default"]=true,["description"]="",["kind"]="Bool",["order"]=52,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsSimple",["title"]="Simple Vibration",["default"]=false,["description"]="",["kind"]="Bool",["order"]=53,["feature"]="Haptics"},{["category"]="Optimization",["section"]="EFFECTS",["key"]="RagdollLimit",["title"]="Ragdoll Limit",["default"]=15,["description"]="",["kind"]="Number",["order"]=54,["min"]=0,["max"]=50,["step"]=1,["suffix"]=""},{["category"]="Optimization",["section"]="EFFECTS",["key"]="VFXEnabled",["title"]="Particles Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=55},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheEnabled",["title"]="Smart Sound Cache (Memory Efficiency)",["default"]=true,["description"]="",["kind"]="Bool",["order"]=56},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheTime",["title"]="Smart Sound Cache Time",["default"]=300,["description"]="",["kind"]="Number",["order"]=57,["min"]=30,["max"]=300,["step"]=1,["suffix"]="s"},{["category"]="Optimization",["section"]="LOADING",["key"]="PreloadAllEnabled",["title"]="Preload All Assets (HEAVY)",["default"]=false,["description"]="",["kind"]="Bool",["order"]=58},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteCameraSubject",["title"]="Emote Camera",["default"]="Head",["description"]="",["kind"]="String",["order"]=59,["options"]={"Head","Torso","None"}},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteSyncing",["title"]="Emote Syncing",["default"]=true,["description"]="",["kind"]="Bool",["order"]=60},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteVFXDisabled",["title"]="Emote VFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=61},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteSFXDisabled",["title"]="Emote SFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=62},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteHandsDisabled",["title"]="Emote Hands Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=63},{["category"]="Emote",["section"]="EFFECTS",["key"]="PlayerEmotesAffected",["title"]="Personal Emotes Affected",["default"]=true,["description"]="",["kind"]="Bool",["order"]=64},{["category"]="Customization",["section"]="INTERFACE",["key"]="UIScale",["title"]="UI Scale",["default"]=100,["description"]="",["kind"]="Number",["order"]=65,["min"]=70,["max"]=130,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoEnabled",["title"]="Survivor UI Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=66},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoDisplayType",["title"]="Survivor UI Display Type",["default"]="Side",["description"]="",["kind"]="String",["order"]=67,["options"]={"Side","Stacked","Icons"}},{["category"]="Customization",["section"]="INTERFACE",["key"]="DeathScreenEnabled",["title"]="Death Screen Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=68},{["category"]="Customization",["section"]="INTERFACE",["key"]="EXPCashNotifsDisabled",["title"]="Disable EXP + Cash Notifs",["default"]=false,["description"]="",["kind"]="Bool",["order"]=69},{["category"]="Customization",["section"]="INTERFACE",["key"]="MapHeader",["title"]="Map Header",["default"]=true,["description"]="",["kind"]="Bool",["order"]=70},{["category"]="Customization",["section"]="INTERFACE",["key"]="DisplayExtraLevel",["title"]="Display Extra Levels",["default"]=false,["description"]="",["kind"]="Bool",["order"]=71},{["category"]="Customization",["section"]="INTERFACE",["key"]="ShowPing",["title"]="Show Ping",["default"]=false,["description"]="",["kind"]="Bool",["order"]=72},{["category"]="Customization",["section"]="INTERFACE",["key"]="InventorySkinRenders",["title"]="Skin Renders In Inventory",["default"]=false,["description"]="",["kind"]="Bool",["order"]=73,["feature"]="InventoryRenders"},{["category"]="Customization",["section"]="INTERFACE",["key"]="PlayerInfoLayout",["title"]="Player Info Layout",["default"]="Auto",["description"]="",["kind"]="String",["order"]=74,["options"]={"Auto","Desktop","Mobile"},["feature"]="ProfileLayout"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterStaminaCounter",["title"]="Center Stamina Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=75},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCountByOne",["title"]="Stamina Counter Counts By 1",["default"]=false,["description"]="",["kind"]="Bool",["order"]=76},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCenterSize",["title"]="Stamina UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=77,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterHealthCounter",["title"]="Center Health Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=78,["feature"]="HealthCounter"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="HealthCenterSize",["title"]="Health UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=79,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%",["feature"]="HealthCounter"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="DynamicCamSway",["title"]="Camera Sway Amount",["default"]=0,["description"]="",["kind"]="Number",["order"]=80,["min"]=0,["max"]=10,["step"]=0.1,["suffix"]="°"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeEnabled",["title"]="Screen Shaking Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=81},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeOnLow",["title"]="Shake Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=82},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenDesaturation",["title"]="Desaturate Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=83},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="InjuredVignette",["title"]="Vignette When Damaged",["default"]=true,["description"]="",["kind"]="Bool",["order"]=84},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ChaseEffectsDisabled",["title"]="Chase Effects Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=85},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairEnabled",["title"]="Crosshair Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=86},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairID",["title"]="Crosshair ID",["default"]="8360620314",["description"]="",["kind"]="Textbox",["order"]=87},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitboxEffectsEnabled",["title"]="Hit Effects Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=88},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitmarkersEnabled",["title"]="Hitmarkers Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=89},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="AccumulatedHitmarkers",["title"]="Accumulated Hitmarkers",["default"]=false,["description"]="",["kind"]="Bool",["order"]=90},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundsEnabled",["title"]="Hitsounds Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=91},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundID",["title"]="Hitsound ID",["default"]="18350903398",["description"]="",["kind"]="Textbox",["order"]=92},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="KillsoundID",["title"]="Killsound ID",["default"]="1053865439",["description"]="",["kind"]="Textbox",["order"]=93},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagsEnabled",["title"]="Nametags Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=94},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDistance",["title"]="Nametag Viewing Distance",["default"]=30,["description"]="",["kind"]="Number",["order"]=95,["min"]=0,["max"]=100,["step"]=1,["suffix"]=""},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDisplayType",["title"]="Nametag Display Type",["default"]="On Hover",["description"]="",["kind"]="String",["order"]=96,["options"]={"On Hover","Distance Dependent"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagHealthType",["title"]="Health Display Type",["default"]="Health",["description"]="",["kind"]="String",["order"]=97,["options"]={"Percentage","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle1",["title"]="Nametag Display Title 1",["default"]="Survivor Name",["description"]="",["kind"]="String",["order"]=98,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle2",["title"]="Nametag Display Title 2",["default"]="Username",["description"]="",["kind"]="String",["order"]=99,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle3",["title"]="Nametag Display Title 3",["default"]="Health",["description"]="",["kind"]="String",["order"]=100,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="KillerSurvivorHealth",["title"]="Survivor Health As Killer",["default"]=false,["description"]="",["kind"]="Bool",["order"]=101,["feature"]="KillerHealthTags"},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideSurvivorLevel",["title"]="Hide Survivor Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=102},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideKillerLevel",["title"]="Hide Killer Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=103},{["category"]="Advanced",["section"]="DEBUG",["key"]="DebugMode",["title"]="Dev Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=104},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowHitboxes",["title"]="Visible Attack Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=105},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowPlayerHitboxes",["title"]="Visible Collision Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=106},{["category"]="Advanced",["section"]="EXTRAS",["key"]="RagdollSillies",["title"]="Funnier Ragdolls",["default"]=false,["description"]="",["kind"]="Bool",["order"]=107},{["category"]="Advanced",["section"]="EXTRAS",["key"]="NoHeadMovement",["title"]="No Head Movement",["default"]=false,["description"]="",["kind"]="Bool",["order"]=108}}

Catalog.Categories = {Keybinds="Keybinds", Game="Game", Audio="Audio", Accessibility="Accessibility", Optimization="Optimization", Emote="Emotes", Customization="Customization", Privacy="Privacy", Advanced="Advanced / Dev"}
local categoryOrder = {"Keybinds","Game","Audio","Accessibility","Optimization","Emote","Customization","Privacy","Advanced"}
local deferred = {Ghosts=true,Haptics=true,ConsoleWheel=true,InventoryRenders=true,ChaseThemes=true,KillerHealthTags=true,BloodhookIcons=true}
local classes = {Bool="BoolValue", Number="NumberValue", String="StringValue", Keybind="StringValue", Textbox="StringValue"}
-- FBProfileHUD catalog additions
for _,entry in {
 {category="Customization",section="INTERFACE",key="PlayerListStyle",title="Player List Style",default="Minimalist",description="Choose the classic or minimalist player list.",kind="String",options={"Classic","Minimalist"},order=74.5},
}do table.insert(Catalog.Entries,entry)end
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
]==========]
 local loading=put("ReplicatedFirst/Loading","LocalScript");loading.Source=[==========[
--!strict
--!optimize 2

--// services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local FastData: any = require(ReplicatedStorage:WaitForChild("CoreLoader"):WaitForChild("FastData")) -- this is the new module i added, uhm it comes from O(1), expect to see it literally everywhere on the engine since it's so much usable

local localPlayer = Players.LocalPlayer
local loadingGui = script:WaitForChild("LoadingGui")
local mainFrame = loadingGui:WaitForChild("LoadingScreen"):WaitForChild("Main")

local percentLabel = mainFrame:WaitForChild("Percent") :: TextLabel
local infoLabel = mainFrame:WaitForChild("Information") :: TextLabel
local warningLabel = mainFrame:FindFirstChild("Warning") :: TextLabel?
local background = mainFrame:WaitForChild("Background") :: ImageLabel
local gradient = mainFrame:WaitForChild("Gradient") :: UIGradient
local skipButton = mainFrame:FindFirstChild("Skip") :: TextButton?

local barTrack = mainFrame:FindFirstChild("ProgressBarTrack")
local barFill = barTrack and barTrack:FindFirstChild("ProgressBarFill") :: Frame?
local runnerIcon = barFill and barFill:FindFirstChild("RunnerIcon") :: ImageLabel?

loadingGui.Parent = localPlayer:WaitForChild("PlayerGui")
background.ImageTransparency = 1

if skipButton then
	skipButton.Visible = false
end

local imageArrayModule = ReplicatedFirst:WaitForChild("Loading"):FindFirstChild("ImageArray")
if imageArrayModule then
	local images: any = require(imageArrayModule)
	if type(images) == "table" and #images > 0 then
		background.Image = images[math.random(1, #images)]
	end
end

TweenService:Create(background, TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
	ImageTransparency = 0
}):Play()

local loadingFinished: boolean = false
local currentProgress: number = 0
local targetProgress: number = 0
local runnerTimeCounter: number = 0

local renderConnection: RBXScriptConnection
renderConnection = RunService.RenderStepped:Connect(function(deltaTime: number)
	if loadingFinished then
		return
	end

	currentProgress = currentProgress + (targetProgress - currentProgress) * (deltaTime * 10)
	if math.abs(targetProgress - currentProgress) < 0.001 then
		currentProgress = targetProgress
	end

	local displayPercent = math.clamp(currentProgress, 0, 1) * 100 + 0.5
	percentLabel.Text = string.format("%d%%", math.floor(displayPercent))

	if barFill then
		barFill.Size = UDim2.fromScale(math.clamp(currentProgress, 0, 1), 1)
	end

	if runnerIcon and runnerIcon.Parent then
		runnerTimeCounter = runnerTimeCounter + (deltaTime * 7.5)
		local bobbing = math.sin(runnerTimeCounter) * 3
		runnerIcon.Rotation = math.sin(runnerTimeCounter / 2) * 3
		runnerIcon.Position = UDim2.new(1, 0, 0.5, -18 + bobbing)
	end
end)

local currentStatus: string = ""
local statusTimerThread: thread? = nil

local function updateStatus(text: string)
	if statusTimerThread then
		task.cancel(statusTimerThread)
	end
	currentStatus = text
	infoLabel.Text = text

	statusTimerThread = task.spawn(function()
		local elapsed = 0
		while true do
			elapsed = elapsed + task.wait(0.1)
			infoLabel.Text = string.format("%s (%.1fs)", currentStatus, elapsed)
		end
	end)
end

targetProgress = 0.2
updateStatus("Awaiting game environment to load...")
if not game:IsLoaded() then
	game.Loaded:Wait()
end

targetProgress = 0.3
local DataHandlerRS = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("DataHandler") :: ModuleScript
local DataHandler: any = (require :: any)(DataHandlerRS)

targetProgress = 0.4
updateStatus("Awaiting server to load...")
while workspace:GetAttribute("ServerLoaded") ~= true do
	task.wait(0.1)
end

targetProgress = 0.7
updateStatus("Retrieving player profile...")
DataHandler:Get()

targetProgress = 0.95
updateStatus("Starting game systems...")
local InitializerRS = ReplicatedStorage:WaitForChild("Initializer") :: ModuleScript
local Initializer: any = (require :: any)(InitializerRS)
Initializer:Initialize()

if not Initializer.Loaded then
	repeat task.wait(0.1) until Initializer.Loaded
end

updateStatus("Finalizing setup...")
task.wait(0.15)

targetProgress = 1
loadingFinished = true

if barFill then barFill.Size = UDim2.fromScale(1, 1) end
percentLabel.Text = "100%"

if statusTimerThread then
	task.cancel(statusTimerThread)
end

if renderConnection then
	renderConnection:Disconnect()
end

local outroTweenInfo = TweenInfo.new(0.666)
local elementsToFade: {any} = {percentLabel, infoLabel, warningLabel, skipButton, barTrack, barFill, runnerIcon}

for _, element in ipairs(elementsToFade) do
	if element then
		local goals: {[string]: any} = {}
		if element:IsA("TextLabel") or element:IsA("TextButton") then
			goals.TextTransparency = 1
			goals.BackgroundTransparency = 1
		elseif element:IsA("ImageLabel") or element:IsA("ImageButton") then
			goals.ImageTransparency = 1
			goals.BackgroundTransparency = 1
		elseif element:IsA("Frame") then
			goals.BackgroundTransparency = 1
		end

		if next(goals) then
			TweenService:Create(element, outroTweenInfo, goals):Play()
		end
	end
end

local stroke = percentLabel:FindFirstChild("UIStroke") :: UIStroke?
if stroke then
	TweenService:Create(stroke, outroTweenInfo, {Transparency = 1}):Play()
	TweenService:Create(stroke, TweenInfo.new(2), {Thickness = 20}):Play()
end

task.wait(1)

TweenService:Create(percentLabel, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
TweenService:Create(gradient, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromScale(1, 1.15)}):Play()

task.wait(0.5)

TweenService:Create(background, outroTweenInfo, {ImageTransparency = 1}):Play()
local finalTween = TweenService:Create(mainFrame, TweenInfo.new(0.75), {BackgroundTransparency = 1})
finalTween:Play()
finalTween.Completed:Wait()

local itemsToWipe = {
	gui = loadingGui,
	threads = {statusTimerThread}
}
FastData.DeepWipe(itemsToWipe)

if loadingGui and loadingGui.Parent then
	loadingGui:Destroy()
end]==========]
 local hitboxes=put("ReplicatedStorage/Modules/Hitboxes","ModuleScript");hitboxes.Source=[==========[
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
]==========]
local bundle=put("ServerStorage/GhostDeathTitlePortV2")
 for _,name in {"Ghosts","GhostPolicy","GhostSupport","DeathFlow","DeathLifecycle","DeathScreen","TitleScreen","SettingsCatalog","Loading"}do
  local object=child(bundle,name,"ModuleScript");object.Source="return {Name='"..name.."'}"
 end
 local old=child(bundle.Loading,"ExpectedSource","StringValue");old.Value=loading.Source
 old=child(bundle.SettingsCatalog,"ExpectedSource","StringValue");old.Value=catalog.Source
 return template,catalog,loading,hitboxes,bundle
end
local function require()return {Apply=function(settings)local value=child(settings,"SkipTitle","BoolValue");value.Value=false end}end
local function install()
assert(not game:GetService("RunService"):IsRunning(), "Stop Play mode first.")
local storage = game:GetService("ServerStorage")
local bundle = storage:FindFirstChild("GhostDeathTitlePortV2") or workspace:FindFirstChild("GhostDeathTitlePortV2")
assert(bundle, "Import GhostDeathTitlePortV2.rbxmx into ServerStorage first.")
local function find(path)
    local object = game
    for name in path:gmatch("[^/]+") do object = object:FindFirstChild(name); assert(object, "Missing " .. path .. ". Nothing changed.") end
    return object
end
local modules = find("ReplicatedStorage/Modules")
local playerGame = find("ReplicatedStorage/Systems/Player/Game")
local quality = find("ReplicatedStorage/Systems/Character/QualityOfLife")
local core = find("ServerScriptService/Server/Systems/Core")
local loading = find("ReplicatedFirst/Loading")
local catalog = find("ReplicatedStorage/Modules/SettingsCatalog")
local template = find("ServerScriptService/Server/Systems/Data/PlayerData/Template")
local hitboxes = find("ReplicatedStorage/Modules/Hitboxes")
find("Workspace/Players/Spectating")
local replacements = {
    {name = "Ghosts", destination = playerGame},
    {name = "GhostPolicy", destination = modules},
    {name = "GhostSupport", destination = core},
    {name = "DeathFlow", destination = playerGame},
    {name = "DeathLifecycle", destination = core},
    {name = "DeathScreen", destination = quality},
    {name = "TitleScreen", destination = loading},
}
local complete = true
for _, entry in replacements do
    local imported = bundle:FindFirstChild(entry.name)
    assert(imported and imported:IsA("ModuleScript"), "Incomplete bundle: " .. entry.name)
    entry.old = entry.destination:FindFirstChild(entry.name)
    assert(not entry.old or entry.old:IsA("ModuleScript") or entry.name == "DeathScreen" and entry.old:IsA("Folder"), "Unsupported " .. entry.name .. " type. Nothing changed.")
    complete = complete and entry.old ~= nil and entry.old:IsA("ModuleScript") and entry.old.Source == imported.Source and entry.old:GetAttribute("FBDeathTitleVersion") == 2
end
assert(bundle:FindFirstChild("SettingsCatalog") and bundle:FindFirstChild("Loading"), "Incomplete bundle")
if complete and loading.Source == bundle.Loading.Source and catalog.Source == bundle.SettingsCatalog.Source then print("Ghost/death/title port already installed."); return end
local originalLoading = bundle.Loading:FindFirstChild("ExpectedSource") and bundle.Loading.ExpectedSource.Value
local originalCatalog = bundle.SettingsCatalog:FindFirstChild("ExpectedSource") and bundle.SettingsCatalog.ExpectedSource.Value
assert(type(originalLoading) == "string" and type(originalCatalog) == "string", "Bundle preflight data missing.")
local function sameSource(a, b) return a:gsub("\r\n", "\n") == b:gsub("\r\n", "\n") end
assert(sameSource(loading.Source, originalLoading) or sameSource(loading.Source, bundle.Loading.Source), "Loading has edits newer than the supplied place. Nothing changed; supply its current Source.")
assert(sameSource(catalog.Source, originalCatalog) or sameSource(catalog.Source, bundle.SettingsCatalog.Source), "SettingsCatalog has edits newer than the supplied place. Nothing changed; supply its current Source.")
local before = hitboxes.Source
local after = before
if not before:find('not victimHumanoid.Parent:HasTag("Ghost")', 1, true) then
    local needle = "if victimHumanoid and not (victimHumanoid.Health <= 0)"
    local first, last = before:find(needle, 1, true)
    assert(first and not before:find(needle, last + 1, true), "Unrecognized Hitboxes filter. Nothing changed.")
    after = 'local FBGhostHitboxFilterV1 = true\n' .. before:sub(1, first - 1)
        .. 'if victimHumanoid and not victimHumanoid.Parent:HasTag("Ghost") and not (victimHumanoid.Health <= 0)' .. before:sub(last + 1)
end
local oldSettings = assert(template:FindFirstChild("Settings"), "Settings template missing")
local newSettings = oldSettings:Clone()
require(bundle.SettingsCatalog).Apply(newSettings)
for _, entry in replacements do
    entry.new = bundle[entry.name]:Clone()
    entry.new:SetAttribute("FBDeathTitleVersion", 2)
    entry.new:SetAttribute("NoInitializing", entry.name == "GhostPolicy")
end
local writes = {
    {name = "Hitboxes", target = hitboxes, before = before, after = after},
    {name = "Loading", target = loading, before = loading.Source, after = bundle.Loading.Source},
    {name = "SettingsCatalog", target = catalog, before = catalog.Source, after = bundle.SettingsCatalog.Source},
}
local backup = Instance.new("Folder")
backup.Name = "GhostDeathTitleBackup_" .. os.time()
local originals = Instance.new("Folder")
originals.Name = "Originals"
originals.Parent = backup
local function reference(parent, name, target)
    local value = Instance.new("ObjectValue"); value.Name = name; value.Value = target; value.Parent = parent
end
for _, entry in replacements do
    local record = Instance.new("Folder"); record.Name = entry.name; record.Parent = backup
    reference(record, "Destination", entry.destination)
    reference(record, "Installed", entry.new)
    if entry.old then reference(record, "Original", entry.old) end
end
local settingsRecord = Instance.new("Folder"); settingsRecord.Name = "SettingsTemplate"; settingsRecord.Parent = backup
reference(settingsRecord, "Destination", template); reference(settingsRecord, "Original", oldSettings); reference(settingsRecord, "Installed", newSettings)
local sources = Instance.new("Folder"); sources.Name = "Sources"; sources.Parent = backup
for _, write in writes do
    local record = Instance.new("StringValue"); record.Name = write.name; record.Value = write.before; record.Parent = sources
    reference(record, "Target", write.target)
    local installed = Instance.new("StringValue"); installed.Name = "Installed"; installed.Value = write.after; installed.Parent = record
end
backup.Parent = storage
local ok, err = xpcall(function()
    for _, write in writes do write.target.Source = write.after end
    for _, entry in replacements do
        if entry.old then entry.old.Parent = originals end
        entry.new.Parent = entry.destination
    end
    oldSettings.Parent = originals
    newSettings.Parent = template
end, debug.traceback)
if not ok then
    for _, entry in replacements do entry.new:Destroy(); if entry.old then entry.old.Parent = entry.destination end end
    newSettings:Destroy(); oldSettings.Parent = template
    local restored = true
    for _, write in writes do if not pcall(function() write.target.Source = write.before end) then restored = false end end
    if restored then backup:Destroy() end
    error("Ghost/death/title install rolled back: " .. tostring(err) .. (restored and "" or " | Source backup retained; restoration needs checking."))
end
print("Ghosts, first-death choices, every-death black screen and rotating title installed. Save and restart Play. Backup: " .. backup:GetFullName())

end
local function restore()
assert(not game:GetService("RunService"):IsRunning(), "Stop Play mode first.")
local backup
for _, item in game.ServerStorage:GetChildren() do
    if item.Name:match("^GhostDeathTitleBackup_") and (not backup or item.Name > backup.Name) then backup = item end
end
assert(backup, "No Ghost/death/title backup found")
for _, record in backup.Sources:GetChildren() do
    assert(record.Target.Value and record.Target.Value.Source == record.Installed.Value, "Later " .. record.Name .. " edits exist; preserve them before restoring.")
end
for _, name in {"Ghosts", "GhostPolicy", "GhostSupport", "DeathFlow", "DeathLifecycle", "DeathScreen", "TitleScreen", "SettingsTemplate"} do
    local record = backup[name]
    assert(record.Installed.Value and record.Installed.Value.Parent == record.Destination.Value, "Installed " .. name .. " was moved or deleted.")
end
for _, record in backup.Sources:GetChildren() do record.Target.Value.Source = record.Value end
for _, name in {"Ghosts", "GhostPolicy", "GhostSupport", "DeathFlow", "DeathLifecycle", "DeathScreen", "TitleScreen", "SettingsTemplate"} do
    local record = backup[name]
    record.Installed.Value:Destroy()
    local original = record:FindFirstChild("Original")
    if original and original.Value then original.Value.Parent = record.Destination.Value end
end
backup:Destroy()
print("Previous Ghost/death/title systems restored. Save and restart Play.")

end
local template,catalog,loading,hitboxes,bundle=setup()
local oldSettings=template.Settings;local oldLoading=loading.Source;local oldCatalog=catalog.Source;local oldHitboxes=hitboxes.Source
assert(not game.ReplicatedStorage.Systems.Character.QualityOfLife:FindFirstChild("DeathScreen"))
install()
assert(game.ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen:IsA("ModuleScript"))
assert(template.Settings.SkipTitle and not template.Settings.SkipTitle.Value)
assert(loading.TitleScreen and catalog.Source==bundle.SettingsCatalog.Source)
assert(hitboxes.Source:find('not victimHumanoid.Parent:HasTag("Ghost")',1,true))
local count=#game.ServerStorage:GetChildren();install();assert(#game.ServerStorage:GetChildren()==count)
restore();assert(not game.ReplicatedStorage.Systems.Character.QualityOfLife:FindFirstChild("DeathScreen"))
assert(loading.Source==oldLoading and catalog.Source==oldCatalog and hitboxes.Source==oldHitboxes and template.Settings==oldSettings)
template,catalog,loading,hitboxes,bundle=setup()
local previous={}
for name,path in {Ghosts="ReplicatedStorage/Systems/Player/Game/Ghosts",GhostPolicy="ReplicatedStorage/Modules/GhostPolicy",GhostSupport="ServerScriptService/Server/Systems/Core/GhostSupport",DeathFlow="ReplicatedStorage/Systems/Player/Game/DeathFlow",DeathLifecycle="ServerScriptService/Server/Systems/Core/DeathLifecycle",DeathScreen="ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen",TitleScreen="ReplicatedFirst/Loading/TitleScreen"}do
 local old=put(path,"ModuleScript");old.Source="old version 1 "..name;old:SetAttribute("FBDeathTitleVersion",1);previous[name]=old
end
loading.Source=bundle.Loading.Source;catalog.Source=bundle.SettingsCatalog.Source
install();assert(game.ReplicatedStorage.Systems.Player.Game.Ghosts:GetAttribute("FBDeathTitleVersion")==2)
restore();assert(game.ReplicatedStorage.Systems.Player.Game.Ghosts==previous.Ghosts)
for at=1,3 do
 local template,catalog,loading,hitboxes=setup();local old=template.Settings;local original=hitboxes.Source;local loadSource=loading.Source
 failAt=writes+at;assert(not pcall(install));assert(template.Settings==old and hitboxes.Source==original and loading.Source==loadSource)
 assert(not game.ReplicatedStorage.Systems.Character.QualityOfLife:FindFirstChild("DeathScreen"))
end
template,catalog,loading,hitboxes=setup();catalog.Source="custom catalog";assert(not pcall(install));assert(catalog.Source=="custom catalog")
template,catalog,loading,hitboxes=setup();install();loading.Source..="\nlocal later=true";assert(not pcall(restore))
print("PASS installer against supplied place: missing DeathScreen creation, settings/template integration, idempotence/restore, all Source failure rollback and newer edit rejection")
