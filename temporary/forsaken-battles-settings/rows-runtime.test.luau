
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

local sent={}
local network={FireServerConnection=function(_,...)table.insert(sent,table.pack(...))end}
local function require(module)return module end
local modules=game.ReplicatedStorage.Modules
modules.Network=network;modules.Sounds={};modules.Misc.Signal={new=function()return {}end}
local TweenInfo={new=function()return {}end}
local Color3={new=function()return {}end}
local UDim2={new=function()return {}end,fromScale=function()return {}end}
Enum.EasingStyle={Quad=1};Enum.EasingDirection={In=1,Out=2}
local userInput=child(game,"UserInputService");userInput.InputBegan={Connect=function()return {}end}
local Rows=(function()
-- Decompiled with Potassium's decompiler.

local GuiService = game:GetService("GuiService");
local TweenService = game:GetService("TweenService");
local UserInputService = game:GetService("UserInputService");
local Network = require(game.ReplicatedStorage.Modules.Network);
local Signal = require(game.ReplicatedStorage.Modules.Misc.Signal);
local Sounds = require(game.ReplicatedStorage.Modules.Sounds);
local TweenInfo_new_ret = TweenInfo.new(0.2);
local Color3_new_ret = Color3.new(1, 1, 1);
local Color3_new_ret2 = Color3.new(0, 0, 0);
local TweenInfo_new_ret2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
local TweenInfo_new_ret3 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
local UDim2_new_ret = UDim2.new(1, -20, 1, -20);
local UDim2_fromScale_ret = UDim2.fromScale(0.5, 0.5);
local UDim2_fromScale_ret2 = UDim2.fromScale(0.5, 0.8);
local TweenInfo_new_ret4 = TweenInfo.new(0.25);
local u1 = nil;
local u2 = nil;
local u3 = false;
local u4 = {};
local u5 = {};
local u6 = 1;
local u7 = {};
local u8 = setmetatable({}, {
    __mode = "k"
});
local u12 = {
    registry = {},

    getValue = function(p9: userdata) -- Line: 95, Name: getValue
        return p9.Value;
    end,

    send = function(p10: userdata, p11: any) -- Line: 101, Name: send
        -- upvalues: Network (copy)
        Network:FireServerConnection("UpdateSettings", "REMOTE_EVENT", p10, p11);
    end
};

function u12.isChanged(p13: userdata) -- Line: 107
    -- upvalues: u12 (copy)
    local Attribute = p13:GetAttribute("DefaultValue");
    local v14;

    if Attribute == nil then
        v14 = false;
    else
        v14 = u12.getValue(p13) ~= Attribute;
    end;

    return v14;
end;

function u12.uiScale(p15: userdata) -- Line: 114
    local v16 = 1;

    while p15 and not p15:IsA("LayerCollector") do
        local v17 = p15:FindFirstChildOfClass("UIScale");

        if v17 and v17.Name ~= "HoverScale" then
            v16 = v16 * v17.Scale;
        end;

        p15 = p15.Parent;
    end;

    return v16 <= 0 and 1 or v16;
end;

function u12.hoverSounds(u18: userdata) -- Line: 129
    -- upvalues: u8 (copy), TweenService (copy), TweenInfo_new_ret4 (copy), Sounds (copy)
    if u8[u18] then
        return;
    end;

    u8[u18] = true;
    local UIScale = Instance.new("UIScale");
    UIScale.Name = "HoverScale";
    UIScale.Parent = u18;

    local function grow() -- Line: 137
        -- upvalues: TweenService (ref), UIScale (copy), TweenInfo_new_ret4 (ref), u18 (copy), Sounds (ref)
        TweenService:Create(UIScale, TweenInfo_new_ret4, {
            Scale = tonumber(u18:GetAttribute("HoverGrow")) or 1.05
        }):Play();
        Sounds:Play("hover");
    end;

    local function shrink() -- Line: 141
        -- upvalues: TweenService (ref), UIScale (copy), TweenInfo_new_ret4 (ref), Sounds (ref)
        TweenService:Create(UIScale, TweenInfo_new_ret4, {
            Scale = 1
        }):Play();
        Sounds:Play("hoverEnd");
    end;

    u18.MouseEnter:Connect(grow);
    u18.MouseLeave:Connect(shrink);
    u18.SelectionGained:Connect(grow);
    u18.SelectionLost:Connect(shrink);
end;

function u12.hoverAll(p19: userdata) -- Line: 153
    -- upvalues: u12 (copy)
    local function hook(p20: userdata) -- Line: 154
        -- upvalues: u12 (ref)
        if p20:IsA("GuiButton") and p20.Name ~= "SliderBackground" then
            u12.hoverSounds(p20);
        end;
    end;

    for _, descendant in p19:GetDescendants() do
        if descendant:IsA("GuiButton") and descendant.Name ~= "SliderBackground" then
            u12.hoverSounds(descendant);
        end;
    end;

    p19.DescendantAdded:Connect(hook);
end;

function u12.newSetting(p21: userdata, p22: userdata, p23: table) -- Line: 168
    -- upvalues: u12 (copy), Signal (copy)
    local v24 = {};

    for _, child in p23.Holder:GetChildren() do
        if child:IsA("GuiObject") and child ~= p23.Description then
            v24[child] = {
                Pos = child.Position.Y.Scale,
                Size = child.Size.Y.Scale
            };
        end;
    end;

    local u25 = {
        SettingValue = p21,
        Value = u12.getValue(p21),
        Instance = p22,
        Parts = p23,
        Scales = v24,
        Updated = Signal.new(),

        OnUpdate = function() -- Line: 185, Name: OnUpdate
        end
    };
    p23.Header:GetPropertyChangedSignal("TextBounds"):Connect(function() -- Line: 189
        -- upvalues: u12 (ref), u25 (copy)
        u12.placeChanged(u25);
    end);

    return u25;
end;

function u12.placeChanged(p26: table) -- Line: 199
    -- upvalues: u12 (copy)
    local Parts = p26.Parts;
    local Changed = Parts.Changed;
    local math_floor_ret = math.floor(Parts.Holder.Size.Y.Offset * 0.18);
    local v27 = Parts.Header.TextBounds.X / u12.uiScale(Parts.Header);
    local math_floor_ret2 = math.floor(v27);
    local v28 = u12.isChanged(p26.SettingValue);
    Changed.Position = UDim2.new(0, math_floor_ret2 + math_floor_ret, Changed.Position.Y.Scale, Changed.Position.Y.Offset);
    Changed.Visible = v28;
    local v29 = p26.SettingValue:GetAttribute("DefaultValue") ~= nil;
    Parts.Reset.Visible = v28 or not v29;
end;

function u12.baseHeight(p30: number) -- Line: 216
    return math.floor(p30 / 11.506);
end;

function u12.fit(p31: table, p32: number) -- Line: 222
    -- upvalues: u12 (copy)
    local v33 = u12.baseHeight(p32);

    if v33 <= 0 then
        return;
    end;

    local Parts = p31.Parts;
    local Instance2 = p31.Instance;
    Instance2.Size = UDim2.new(1, 0, 0, v33);
    Instance2.AutomaticSize = Enum.AutomaticSize.Y;
    Parts.Holder.Size = UDim2.new(1, 0, 0, v33);
    Parts.Holder.AutomaticSize = Enum.AutomaticSize.Y;
    local v34 = Parts.Holder:FindFirstChildOfClass("UIPadding");

    if v34 then
        v34.PaddingBottom = UDim.new(0, (math.floor(v33 * 0.3)));
    end;

    for i, v in p31.Scales do
        i.Position = UDim2.new(i.Position.X.Scale, i.Position.X.Offset, 0, (math.floor(v33 * v.Pos)));
        i.Size = UDim2.new(i.Size.X.Scale, i.Size.X.Offset, 0, (math.floor(v33 * v.Size)));
    end;

    local Description = Parts.Description;
    Description.Position = UDim2.new(Description.Position.X.Scale, Description.Position.X.Offset, 0, (math.floor(v33 * 0.665)));
    Description.Size = UDim2.new(Description.Size.X.Scale, Description.Size.X.Offset, 0, 0);
    local math_floor_ret = math.floor(v33 * 0.3);
    Description.TextSize = math.max(10, math_floor_ret);
    u12.placeChanged(p31);
end;

function u12.raise(p35: userdata) -- Line: 257
    -- upvalues: u6 (ref)
    u6 = u6 + 1;
    p35.ZIndex = u6;
end;

function u12.claimPopup(p36: (...any) -> ...any, p37: table?, p38: boolean?) -- Line: 265
    -- upvalues: u12 (copy), u1 (ref), u2 (ref), u3 (ref)
    u12.closePopup();
    u1 = p36;
    u2 = p37;
    u3 = p38 == true;
end;

function u12.closePopup() -- Line: 274
    -- upvalues: u1 (ref), u2 (ref), u3 (ref)
    local v39 = u1;
    u1 = nil;
    u2 = nil;
    u3 = false;

    if v39 then
        v39();
    end;
end;

function u12.dropPopup(p40: (...any) -> ...any) -- Line: 284
    -- upvalues: u1 (ref), u2 (ref), u3 (ref)
    if u1 ~= p40 then
        return;
    end;

    u1 = nil;
    u2 = nil;
    u3 = false;
end;

function u12.firstShown(p41: userdata) -- Line: 292
    local v42 = nil;

    for _, descendant in p41:GetDescendants() do
        if descendant:IsA("GuiButton") and (descendant.Selectable and (descendant.Visible and descendant.AbsoluteSize.X > 0)) then
            local Parent = descendant.Parent;
            local v43 = descendant;
            local v44 = true;

            while Parent and Parent ~= p41 do
                if Parent:IsA("GuiObject") and not Parent.Visible then
                    v44 = false;
                    break;
                end;

                Parent = Parent.Parent;
            end;

            if v44 and not (v42 and (v43.AbsolutePosition.Y >= v42.AbsolutePosition.Y and (v43.AbsolutePosition.Y ~= v42.AbsolutePosition.Y or v43.AbsolutePosition.X >= v42.AbsolutePosition.X))) then
                v42 = v43;
            end;
        end;
    end;

    return v42;
end;

function u12.gamepadMenu(p45: userdata, p46: (...any) -> ...any, p47: (...any) -> ...any) -- Line: 314
    -- upvalues: u4 (copy), u5 (copy)
    u4[p45] = p46;
    u5[p45] = p47;
end;

local function selectFirst(p48: userdata) -- Line: 320
    -- upvalues: u4 (copy), UserInputService (copy), GuiService (copy)
    local v49 = u4[p48];

    if not v49 or UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
        return;
    end;

    local v50 = v49();

    if v50 then
        GuiService.SelectedObject = v50;
    end;
end;

function u12.paintTab(p51: userdata, p52: boolean) -- Line: 331
    -- upvalues: TweenService (copy), TweenInfo_new_ret (copy), Color3_new_ret (copy), Color3_new_ret2 (copy)
    local v53 = {};
    local v54;

    if p52 then
        v54 = Color3_new_ret;
    else
        v54 = Color3_new_ret2;
    end;

    v53.BackgroundColor3 = v54;
    v53.BackgroundTransparency = p52 and 0 or 0.4;
    TweenService:Create(p51, TweenInfo_new_ret, v53):Play();
    p51.Size = UDim2.new(p52 and 0.9635 or 0.914, 0, p51.Size.Y.Scale, p51.Size.Y.Offset);
    local Label = p51:FindFirstChild("Label");

    if Label and Label:IsA("TextLabel") then
        local v55 = {};
        local v56;

        if p52 then
            v56 = Color3_new_ret2;
        else
            v56 = Color3_new_ret;
        end;

        v55.TextColor3 = v56;
        TweenService:Create(Label, TweenInfo_new_ret, v55):Play();
        local v57 = Label:FindFirstChildOfClass("UIStroke");

        if v57 then
            v57.Enabled = p52;
        end;
    end;

    local Icon = p51:FindFirstChild("Icon");

    if Icon and Icon:IsA("ImageLabel") then
        local v58 = {};
        local v59;

        if p52 then
            v59 = Color3_new_ret2;
        else
            v59 = Color3_new_ret;
        end;

        v58.ImageColor3 = v59;
        TweenService:Create(Icon, TweenInfo_new_ret, v58):Play();
    end;

    local Texture = p51:FindFirstChild("Texture");

    if Texture and Texture:IsA("ImageLabel") then
        local v60 = {};
        local v61;

        if p52 then
            v61 = Color3_new_ret2;
        else
            v61 = Color3_new_ret;
        end;

        v60.ImageColor3 = v61;
        TweenService:Create(Texture, TweenInfo_new_ret, v60):Play();
    end;

    local Background = p51:FindFirstChild("Background");

    if Background and Background:IsA("ImageLabel") then
        TweenService:Create(Background, TweenInfo_new_ret, {
            ImageTransparency = p52 and 1 or 0
        }):Play();
    end;

    local Outline = p51:FindFirstChild("Outline");

    if Outline and Outline:IsA("ImageLabel") then
        Outline.Image = p52 and "rbxassetid://121122384817797" or "rbxassetid://70431925290903";
        local v62;

        if p52 then
            v62 = Rect.new(16, 16, 384, 64);
        else
            v62 = Rect.new(17, 17, 383, 67);
        end;

        Outline.SliceCenter = v62;
        Outline.SliceScale = p52 and 0.733 or 0.698;
    end;
end;

function u12.hoverTab(u63: userdata, u64: (...any) -> ...any) -- Line: 371
    -- upvalues: TweenService (copy), TweenInfo_new_ret (copy), u12 (copy)
    local function hover(p65: boolean) -- Line: 372
        -- upvalues: u64 (copy), TweenService (ref), u63 (copy), TweenInfo_new_ret (ref)
        if u64() then
            return;
        end;

        TweenService:Create(u63, TweenInfo_new_ret, {
            BackgroundTransparency = p65 and 0.2 or 0.4
        }):Play();
    end;

    u63.MouseEnter:Connect(function() -- Line: 377
        -- upvalues: u64 (copy), TweenService (ref), u63 (copy), TweenInfo_new_ret (ref)
        if u64() then
            return;
        end;

        TweenService:Create(u63, TweenInfo_new_ret, {
            BackgroundTransparency = 0.2
        }):Play();
    end);
    u63.MouseLeave:Connect(function() -- Line: 380
        -- upvalues: u64 (copy), TweenService (ref), u63 (copy), TweenInfo_new_ret (ref)
        if u64() then
            return;
        end;

        TweenService:Create(u63, TweenInfo_new_ret, {
            BackgroundTransparency = 0.4
        }):Play();
    end);
    u12.hoverSounds(u63);
end;

function u12.fitTabs(p66: userdata, p67: userdata, p68: table, p69: number?) -- Line: 388
    -- upvalues: u12 (copy)
    local v70 = p66.AbsoluteSize.Y / u12.uiScale(p66);

    if v70 <= 0 then
        return;
    end;

    local v71 = 0;

    for _, v in p68 do
        if v.Visible then
            v71 = v71 + 1;
        end;
    end;

    local v72 = p67.AbsoluteWindowSize.Y / u12.uiScale(p67);
    local v73 = (v71 <= 0 or v72 <= 0) and 1 or math.clamp(v72 / (v71 * (v70 * 0.09720000000000001)), p69 or 0.7, 1);

    for _, v in p68 do
        v.Size = UDim2.new(v.Size.X.Scale, 0, 0, (math.floor(v70 * 0.0815 * v73)));
    end;

    local v74 = p67:FindFirstChildOfClass("UIListLayout");

    if v74 then
        v74.Padding = UDim.new(0, (math.floor(v70 * 0.0157 * v73)));
    end;
end;

local function followsCanvas(p75: userdata) -- Line: 412
    for _, child in p75:GetChildren() do
        if child:IsA("GuiObject") and (child.Visible and child.Size.Y.Scale ~= 0) then
            return true;
        end;
    end;

    return false;
end;

function u12.fitCanvas(u76: userdata, u77: number?) -- Line: 423
    -- upvalues: followsCanvas (copy), u12 (copy)
    local u78 = u76:FindFirstChildWhichIsA("UIGridStyleLayout");

    if not u78 then
        return;
    end;

    local function fit() -- Line: 427
        -- upvalues: followsCanvas (ref), u76 (copy), u78 (copy), u12 (ref), u77 (copy)
        if followsCanvas(u76) then
            u76.AutomaticCanvasSize = Enum.AutomaticSize.Y;

            return;
        end;

        local v79 = u76:FindFirstChildOfClass("UIPadding");
        local v80 = not v79 and 0 or v79.PaddingTop.Offset + v79.PaddingBottom.Offset;
        local v81 = u78.AbsoluteContentSize.Y / u12.uiScale(u76);
        local math_ceil_ret = math.ceil(v81);
        local UDim2_fromOffset_ret = UDim2.fromOffset(0, math_ceil_ret + v80 + (u77 or 4));
        u76.AutomaticCanvasSize = Enum.AutomaticSize.None;

        if u76.CanvasSize ~= UDim2_fromOffset_ret then
            u76.CanvasSize = UDim2_fromOffset_ret;
        end;
    end;

    u78:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit);
    fit();
end;

function u12.slideMenu(u82: userdata, p83: string, u84: boolean) -- Line: 454
    -- upvalues: GuiService (copy), UDim2_new_ret (copy), UDim2_fromScale_ret (copy), u4 (copy), UserInputService (copy), u7 (copy), UDim2_fromScale_ret2 (copy), TweenInfo_new_ret2 (copy), TweenInfo_new_ret3 (copy), TweenService (copy)
    if not (u84 or u82.Visible) then
        return;
    end;

    local SelectedObject = GuiService.SelectedObject;

    if not u84 and (SelectedObject and SelectedObject:IsDescendantOf(u82)) then
        GuiService.SelectedObject = nil;
    end;

    local Fade = u82:FindFirstChild("Fade");
    local v85 = u82:FindFirstChild(p83, true);

    if not (Fade and (Fade:IsA("CanvasGroup") and v85)) then
        u82.Size = UDim2_new_ret;
        u82.Position = UDim2_fromScale_ret;
        u82.Visible = u84;
        local v86 = u84 and u4[u82];

        if v86 then
            if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
                return;
            end;

            local v87 = v86();

            if v87 then
                GuiService.SelectedObject = v87;
            end;
        end;

        return;
    end;

    local u88 = (u7[u82] or 0) + 1;
    u7[u82] = u88;

    if v85.Parent ~= Fade then
        v85.Parent = Fade;
    end;

    if u84 then
        u82.Size = UDim2_new_ret;
        u82.Position = UDim2_fromScale_ret2;
        Fade.GroupTransparency = 1;
        u82.Visible = true;
    end;

    local v89;

    if u84 then
        v89 = TweenInfo_new_ret2;
    else
        v89 = TweenInfo_new_ret3;
    end;

    local v90 = {};
    local v91;

    if u84 then
        v91 = UDim2_fromScale_ret;
    else
        v91 = UDim2_fromScale_ret2;
    end;

    v90.Position = v91;
    TweenService:Create(u82, v89, v90):Play();
    local v92 = TweenService:Create(Fade, v89, {
        GroupTransparency = u84 and 0 or 1
    });
    v92.Completed:Once(function(p93) -- Line: 493
        -- upvalues: u7 (ref), u82 (copy), u88 (copy), u84 (copy), u4 (ref), UserInputService (ref), GuiService (ref)
        if u7[u82] ~= u88 or p93 ~= Enum.PlaybackState.Completed then
            return;
        end;

        if u84 then
            local v94 = u4[u82];

            if v94 then
                if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
                    return;
                end;

                local v95 = v94();

                if v95 then
                    GuiService.SelectedObject = v95;
                end;
            end;
        else
            u82.Visible = false;
        end;
    end);
    v92:Play();
end;

local function isOver(p96: userdata, p97) -- Line: 506
    local AbsolutePosition = p96.AbsolutePosition;
    local AbsoluteSize = p96.AbsoluteSize;
    local v98;

    if p97.X >= AbsolutePosition.X and (p97.X <= AbsolutePosition.X + AbsoluteSize.X and p97.Y >= AbsolutePosition.Y) then
        v98 = p97.Y <= AbsolutePosition.Y + AbsoluteSize.Y;
    else
        v98 = false;
    end;

    return v98;
end;

UserInputService.InputBegan:Connect(function(p99: userdata) -- Line: 513
    -- upvalues: u1 (ref), u3 (ref), GuiService (copy), u12 (copy), u5 (copy)
    if p99.KeyCode ~= Enum.KeyCode.ButtonB then
        return;
    end;

    if not u1 then
        for i, v in u5 do
            if i.Visible then
                v();

                return;
            end;
        end;

        return;
    end;

    if u3 then
        return;
    end;

    local SelectedObject = GuiService.SelectedObject;
    u12.closePopup();
    task.defer(function() -- Line: 520
        -- upvalues: SelectedObject (copy), GuiService (ref)
        if SelectedObject and (SelectedObject.Parent and GuiService.SelectedObject == nil) then
            GuiService.SelectedObject = SelectedObject;
        end;
    end);
end);
UserInputService.InputBegan:Connect(function(p100: userdata) -- Line: 538
    -- upvalues: u2 (ref), GuiService (copy), u12 (copy)
    local v101 = u2;

    if not v101 then
        return;
    end;

    if p100.UserInputType ~= Enum.UserInputType.MouseButton1 and p100.UserInputType ~= Enum.UserInputType.Touch then
        return;
    end;

    local Vector2_new_ret = Vector2.new(p100.Position.X, p100.Position.Y);
    local v102 = v101[1]:FindFirstAncestorOfClass("ScreenGui");

    if v102 and v102.IgnoreGuiInset then
        Vector2_new_ret = Vector2_new_ret + GuiService:GetGuiInset();
    end;

    for _, v in v101 do
        if v.Visible then
            local AbsolutePosition = v.AbsolutePosition;
            local AbsoluteSize = v.AbsoluteSize;
            local v103;

            if Vector2_new_ret.X >= AbsolutePosition.X and (Vector2_new_ret.X <= AbsolutePosition.X + AbsoluteSize.X and Vector2_new_ret.Y >= AbsolutePosition.Y) then
                v103 = Vector2_new_ret.Y <= AbsolutePosition.Y + AbsoluteSize.Y;
            else
                v103 = false;
            end;

            if v103 then
                return;
            end;
        end;
    end;

    u12.closePopup();
end);

function u12.scaleSlices(u104: userdata, u105: number) -- Line: 556
    -- upvalues: u12 (copy)
    local u106 = {};
    local u107 = {};

    local function share() -- Line: 560
        -- upvalues: u104 (copy), u12 (ref), u105 (copy)
        local v108 = u104.AbsoluteSize.Y / u12.uiScale(u104) / u105;

        return math.max(v108, 0.75);
    end;

    local function apply(p109: any, p110: number) -- Line: 564
        -- upvalues: u106 (copy), u107 (copy)
        p109.SliceScale = u106[p109] * p110;
        u107[p109] = p109.SliceScale;
    end;

    local function track(u111: userdata) -- Line: 569
        -- upvalues: u106 (copy), u104 (copy), u12 (ref), u105 (copy), u107 (copy)
        if u106[u111] or not (u111:IsA("ImageLabel") or u111:IsA("ImageButton")) then
            return;
        end;

        if u111.ScaleType ~= Enum.ScaleType.Slice then
            return;
        end;

        u106[u111] = u111.SliceScale;
        local v112 = u104.AbsoluteSize.Y / u12.uiScale(u104) / u105;
        local math_max_ret = math.max(v112, 0.75);
        u111.SliceScale = u106[u111] * math_max_ret;
        u107[u111] = u111.SliceScale;
        u111:GetPropertyChangedSignal("SliceScale"):Connect(function() -- Line: 575
            -- upvalues: u106 (ref), u111 (copy), u107 (ref), u104 (ref), u12 (ref), u105 (ref)
            if u106[u111] and u111.SliceScale ~= u107[u111] then
                u106[u111] = u111.SliceScale;
                local v113 = u111;
                local v114 = u104.AbsoluteSize.Y / u12.uiScale(u104) / u105;
                local math_max_ret2 = math.max(v114, 0.75);
                v113.SliceScale = u106[v113] * math_max_ret2;
                u107[v113] = v113.SliceScale;
            end;
        end);
        u111.Destroying:Once(function() -- Line: 581
            -- upvalues: u106 (ref), u111 (copy), u107 (ref)
            u106[u111] = nil;
            u107[u111] = nil;
        end);
    end;

    for _, descendant in u104:GetDescendants() do
        track(descendant);
    end;

    u104.DescendantAdded:Connect(track);
    u104:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() -- Line: 591
        -- upvalues: u104 (copy), u12 (ref), u105 (copy), u106 (copy), u107 (copy)
        local v115 = u104.AbsoluteSize.Y / u12.uiScale(u104) / u105;
        local math_max_ret = math.max(v115, 0.75);

        for i in u106 do
            i.SliceScale = u106[i] * math_max_ret;
            u107[i] = i.SliceScale;
        end;
    end);
end;

return u12;
end)()
local value=setting(template,"FieldOfView")
assert(not Rows.isChanged(value));value.Value=90;assert(Rows.isChanged(value))
Rows.send(value,100);assert(sent[1][1]=="UpdateSettings"and sent[1][2]=="REMOTE_EVENT"and sent[1][3]==value and sent[1][4]==100)
Rows.send(value);assert(sent[2][3]==value and sent[2].n==4 and sent[2][4]==nil)
local player=Instance.new("Player");local data=child(player,"PlayerData");local settings=template:Clone();settings.Parent=data
local actual=setting(settings,"FieldOfView");assert(Catalog.Update(player,actual,sent[2][4],template));assert(actual.Value==75 and not Rows.isChanged(actual))
local bindings=settings.Keybinds
assert(Catalog.SpectateDirection(settings,"E",1)==1 and Catalog.SpectateDirection(settings,"Q",-1)==-1)
setting(settings,"SpectateNext").Value="R";assert(Catalog.SpectateDirection(settings,"R",nil)==1 and Catalog.SpectateDirection(settings,"E",1)==nil)
assert(Catalog.SpectateDirection(settings,"DPadRight",1)==1)
print("PASS native Settings Rows: changed-value indicator, update/reset network payloads, server reset result, spectating rebind and controller fallback")
