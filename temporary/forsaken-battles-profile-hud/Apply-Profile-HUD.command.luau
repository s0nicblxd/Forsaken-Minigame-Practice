assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local storage=game:GetService("ServerStorage")
local bundle=storage:FindFirstChild("ProfileHUDPort")or workspace:FindFirstChild("ProfileHUDPort")
assert(bundle,"Import ProfileHUDPort.rbxmx into ServerStorage first.")
local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end;return object end
for _,name in {"PlayerList","PlayerInfoDisplay","ProfileSupport","SettingsCatalog"}do assert(bundle:FindFirstChild(name),"Incomplete import: "..name)end
local modules=game.ReplicatedStorage.Modules
local previousList=modules:FindFirstChild("PlayerList")
local hudParent=find("ReplicatedStorage/Systems/Character/Game")
local previousHUD=hudParent:FindFirstChild("PlayerInfoDisplay")
local template=find("ServerScriptService/Server/Systems/Data/PlayerData/Template")
local dataSystems=find("ServerScriptService/Server/Systems/Data")
local catalog=modules:FindFirstChild("SettingsCatalog")
assert(previousList and previousList:IsA("ModuleScript")and previousHUD and previousHUD:IsA("ModuleScript"),"Player list/HUD missing.")
assert(catalog,"Apply the Settings rebuild first.")
local support=dataSystems:FindFirstChild("ProfileSupport")
if previousList:GetAttribute("FBProfileHUDVersion")==1 and previousHUD:GetAttribute("FBProfileHUDVersion")==1 and support then print("Profile/HUD port already installed.");return end
assert(not support,"Another ProfileSupport already exists. Nothing changed.")
assert(catalog.Source==[========[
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
]========]or catalog.Source==bundle.SettingsCatalog.Source,"SettingsCatalog has unsupported edits. Nothing changed; send its current Source.")
assert(template:FindFirstChild("Settings")and template:FindFirstChild("Stats"),"Settings and combat stats templates required.")
local profile=template:FindFirstChild("Profile")
assert(not profile or profile:IsA("Folder"),"Existing Profile has unsupported type.")
local newList=bundle.PlayerList:Clone();local newHUD=bundle.PlayerInfoDisplay:Clone();local newSupport=bundle.ProfileSupport:Clone()
local newSettings=template.Settings:Clone();local newProfile=profile and profile:Clone()or Instance.new("Folder");newProfile.Name="Profile"
require(bundle.SettingsCatalog).Apply(newSettings)
for i,default in {"Stat:TimePlayed","Stat:SurvivorKills","Stat:KillerKills"}do
 local field=newProfile:FindFirstChild("Showcase"..i)
 if not field then field=Instance.new("StringValue");field.Name="Showcase"..i;field.Value=default;field.Parent=newProfile end
 assert(field:IsA("StringValue"),"Unsupported showcase slot type.")
end
local background=newProfile:FindFirstChild("Background")
if not background then background=Instance.new("StringValue");background.Name="Background";background.Value="";background.Parent=newProfile end
assert(background:IsA("StringValue"),"Unsupported profile background type.")
newList:SetAttribute("FBProfileHUDVersion",1);newHUD:SetAttribute("FBProfileHUDVersion",1)
local size=find("ReplicatedStorage/Systems/Player/UI/Menus/Settings/SettingConnections/StaminaCenterSize")
local backup=Instance.new("Folder");backup.Name="ProfileHUDBackup_"..os.time()
local originals=Instance.new("Folder");originals.Name="Originals";originals.Parent=backup
local oldSettings=template.Settings
for name,object in {PlayerList=previousList,PlayerInfoDisplay=previousHUD,Settings=oldSettings,Profile=profile}do
 local target=Instance.new("ObjectValue");target.Name=name.."Parent";target.Value=object.Parent;target.Parent=backup
end
for name,object in {Catalog=catalog,CounterSize=size}do
 local saved=Instance.new("StringValue");saved.Name=name;saved.Value=object.Source;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=object;target.Parent=saved
end
backup.Parent=storage
local sizeSource="return {Updated=function()end}"
local ok,err=pcall(function()
 previousList.Parent=originals;previousHUD.Parent=originals;oldSettings.Parent=originals
 if profile then profile.Parent=originals end
 newList.Parent=modules;newHUD.Parent=hudParent;newSettings.Parent=template;newProfile.Parent=template
 catalog.Source=bundle.SettingsCatalog.Source;size.Source=sizeSource;newSupport.Parent=dataSystems
end)
if not ok then
 newList:Destroy();newHUD:Destroy();newSettings:Destroy();newProfile:Destroy();newSupport:Destroy()
 previousList.Parent=modules;previousHUD.Parent=hudParent;oldSettings.Parent=template;if profile then profile.Parent=template end
 pcall(function()catalog.Source=backup.Catalog.Value end);pcall(function()size.Source=backup.CounterSize.Value end)
 backup:Destroy();error("Profile/HUD install rolled back: "..tostring(err))
end
for name,source in {Catalog=catalog.Source,CounterSize=size.Source}do local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=source;installed.Parent=backup[name]end
local added=Instance.new("ObjectValue");added.Name="AddedSupport";added.Value=newSupport;added.Parent=backup
local profileTarget=Instance.new("ObjectValue");profileTarget.Name="DataTemplate";profileTarget.Value=template;profileTarget.Parent=backup
print("Player list, profiles/showcases and side HUD installed. Save and restart Play. Backup: "..backup:GetFullName())
