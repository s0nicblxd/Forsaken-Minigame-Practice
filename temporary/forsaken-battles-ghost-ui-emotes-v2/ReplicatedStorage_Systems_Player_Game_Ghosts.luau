if not game:GetService("RunService"):IsClient() then return {} end


local Players = game:GetService("Players");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local CollectionService = game:GetService("CollectionService");
local SoundService = game:GetService("SoundService");
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then
    Bypass = Instance.new("SoundGroup")
    Bypass.Name = "Bypass"
    Bypass.Parent = SoundService
end
assert(Bypass:IsA("SoundGroup"), "Bypass must be a SoundGroup")

local Lighting = game:GetService("Lighting");
local UserInputService = game:GetService("UserInputService");
local TweenService = game:GetService("TweenService");
local StarterGui = game:GetService("StarterGui");
local ProximityPromptService = game:GetService("ProximityPromptService");
local Config = require(ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice.Config);
local RippleMesh = ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice.RippleMesh;
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local Util = require(ReplicatedStorage.Modules.Util);
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local Network = require(ReplicatedStorage.Modules.Network);
local Device = require(ReplicatedStorage.Modules.Device);
local DeathChoice = require(ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice);
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting);
local ChaseThemes = require(ReplicatedStorage.Systems.Character.Game.ChaseThemes);
local function ghostLayerAt(position)
    if ChaseThemes.GetLayerAt then return ChaseThemes:GetLayerAt(position) end
    local nearest, distance = nil, math.huge
    local players = workspace:FindFirstChild("Players")
    local killers = players and players:FindFirstChild("Killers")
    if not killers then return 0 end
    for _, killer in killers:GetChildren() do
        if killer.PrimaryPart and not killer:GetAttribute("Undetectable") then
            local delta = (killer.PrimaryPart.Position - position) * (Util.KillerDistanceVector or Vector3.new(1, 1, 1))
            if delta.Magnitude < distance then nearest = killer; distance = delta.Magnitude end
        end
    end
    local themes = nearest and ChaseThemes.KillerThemes and ChaseThemes.KillerThemes[nearest]
    if not themes then return 0 end
    local sorted = {}
    for key, theme in themes do
        local range = tonumber(theme.Distance) or tonumber(key)
        if range then table.insert(sorted, range) end
    end
    table.sort(sorted)
    distance /= (tonumber(nearest:GetAttribute("TerrorMultiplier")) or 1) * 1.25
    for index, range in sorted do
        if distance <= range then return math.clamp(5 - index, 1, 4) end
    end
    return 0
end
local u1 = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" };
local u2 = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" };
local u3 = {
    Bypass = true,
    GhostMusic = true,
    GhostAmbience = true,
    FBGhostEmotes = true
};
local UDim2_new_ret = UDim2.new(1, -160, 1, -170);
local UDim2_fromOffset_ret = UDim2.fromOffset(125, 125);
local u4 = {
    Sound = "PlaybackSpeed",
    ParticleEmitter = "TimeScale"
};
local u5 = { {
        Class = "BasePart",
        Property = "Transparency",
        Value = 1
    }, {
        Class = "Decal",
        Property = "Transparency",
        Value = 1
    }, {
        Class = "Sound",
        Property = "Volume",
        Value = 0
    }, {
        Class = "ParticleEmitter",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Beam",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Trail",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Light",
        Property = "Enabled",
        Value = false
    }, {
        Class = "BillboardGui",
        Property = "Enabled",
        Value = false
    }, {
        Class = "SurfaceGui",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Highlight",
        Property = "Enabled",
        Value = false
    }, {
        Class = "ProximityPrompt",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Fire",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Smoke",
        Property = "Enabled",
        Value = false
    }, {
        Class = "Sparkles",
        Property = "Enabled",
        Value = false
    }, {
        Class = "GuiBase3d",
        Property = "Visible",
        Value = false
    }, {
        Class = "AudioEmitter",
        Property = "AudioInteractionGroup",
        Value = "GhostVoice"
    } };
local LocalPlayer = Players.LocalPlayer;
local u6 = {};
local u7 = {};
local u8 = {};
local u9 = {};
local u10 = {};
local u11 = 0;
local u12 = {};
local u13 = nil;
local u14 = 0;
local u15 = 0;
local u16 = {};
local u17 = {};
local u18 = { { "MouseButton1", "LMB" }, { "MouseButton2", "RMB" }, { "MouseButton3", "MMB" }, { "Button", "" } };
local Random_new_ret = Random.new();
local u19 = nil;
local u20 = nil;
local u21 = nil;
local v22 = {};

local function heldValue(p23: table, p24: userdata, p25: table)
    local v26 = p23.Originals[p24];

    if p25.Class == "BasePart" and (p23.Haunt > 0 and (typeof(v26) == "number" and v26 < 1)) then
        return 1 - (1 - v26) * p23.Haunt;
    end;

    return p25.Value;
end;

local function isHeld(p27, p28)
    if typeof(p27) == "number" and typeof(p28) == "number" then
        return math.abs(p27 - p28) < 0.001;
    end;

    return p27 == p28;
end;

local function hideItem(u29: table, u30: userdata)

    for _, v in u5 do
        if u30:IsA(v.Class) then
            if u29.Originals[u30] == nil then
                u29.Originals[u30] = u30[v.Property];
            end;

            local Property = v.Property;
            local v31 = u29.Originals[u30];
            local v32;

            if v.Class == "BasePart" and (u29.Haunt > 0 and (typeof(v31) == "number" and v31 < 1)) then
                v32 = 1 - (1 - v31) * u29.Haunt;
            else
                v32 = v.Value;
            end;

            u30[Property] = v32;
            local Connections = u29.Connections;
            local PropertyChangedSignal = u30:GetPropertyChangedSignal(v.Property);
            table.insert(Connections, PropertyChangedSignal:Connect(function()

                local v33 = u30[v.Property];
                local v34 = u29;
                local v35 = v;
                local v36 = v34.Originals[u30];
                local v37;

                if v35.Class == "BasePart" and (v34.Haunt > 0 and (typeof(v36) == "number" and v36 < 1)) then
                    v37 = 1 - (1 - v36) * v34.Haunt;
                else
                    v37 = v35.Value;
                end;

                local v38;

                if typeof(v33) == "number" and typeof(v37) == "number" then
                    v38 = math.abs(v33 - v37) < 0.001;
                else
                    v38 = v33 == v37;
                end;

                if not v38 then
                    u29.Originals[u30] = u30[v.Property];
                    local Property2 = v.Property;
                    local v39 = u29;
                    local v40 = v;
                    local v41 = v39.Originals[u30];
                    local v42;

                    if v40.Class == "BasePart" and (v39.Haunt > 0 and (typeof(v41) == "number" and v41 < 1)) then
                        v42 = 1 - (1 - v41) * v39.Haunt;
                    else
                        v42 = v40.Value;
                    end;

                    u30[Property2] = v42;
                end;
            end));

            return;
        end;
    end;
end;

local function hideGhost(p43: userdata)

    if u6[p43] then
        return;
    end;

    local u44 = {
        Haunt = 0,
        Originals = {},
        Connections = {}
    };
    u6[p43] = u44;

    for _, descendant in p43:GetDescendants() do
        hideItem(u44, descendant);
    end;

    table.insert(u44.Connections, p43.DescendantAdded:Connect(function(p45: userdata)

        hideItem(u44, p45);
    end));
end;

local function showGhost(p46: userdata)

    local v47 = u6[p46];

    if not v47 then
        return;
    end;

    u6[p46] = nil;

    for _, v in v47.Connections do
        v:Disconnect();
    end;

    for i, v in v47.Originals do
        local u48 = v;
        local u49 = i;

        for _, v2 in u5 do
            if u49:IsA(v2.Class) then
                pcall(function()

                    u49[v2.Property] = u48;
                end);
                break;
            end;
        end;
    end;
end;

local function stepHaunt()

    local os_clock_ret = os.clock();

    for i, v in u16 do
        if v + 1 <= os_clock_ret or not i.Parent then
            u16[i] = nil;
        end;
    end;

    for i, v in u6 do
        local v50 = 0;
        local v51 = u16[i];

        if v51 and os_clock_ret < v51 then
            local math_min_ret = math.min((os_clock_ret - (v51 - Config.HauntTime)) / Config.HauntFadeTime, (v51 - os_clock_ret) / Config.HauntFadeTime, 1);
            v50 = Config.HauntOpacity * math.max(math_min_ret, 0);
        elseif v51 then
            u16[i] = nil;
        end;

        if math.abs(v50 - v.Haunt) >= 0.01 or v50 <= 0 and v.Haunt ~= 0 then
            v.Haunt = v50;
            local v52 = v;

            for i2 in v.Originals do
                if i2:IsA("BasePart") and i2.Parent then
                    local v53 = u5[1];
                    local v54 = v52.Originals[i2];
                    local v55;

                    if v53.Class == "BasePart" and (v52.Haunt > 0 and (typeof(v54) == "number" and v54 < 1)) then
                        v55 = 1 - (1 - v54) * v52.Haunt;
                    else
                        v55 = v53.Value;
                    end;

                    i2.Transparency = v55;
                end;
            end;
        end;
    end;
end;

local function stash(p56: table, p57: userdata)
    if p57:IsA("Clothing") or (p57:IsA("ShirtGraphic") or p57:IsA("SurfaceAppearance")) then
        p56[p57] = p57.Parent;
        p57.Parent = nil;
    end;
end;

local function addPulse(p58: table, p59: table, p60: userdata)

    if p60:IsA("Clothing") or (p60:IsA("ShirtGraphic") or p60:IsA("SurfaceAppearance")) then
        p59[p60] = p60.Parent;
        p60.Parent = nil;
    end;

    if not p60:IsA("BasePart") or p60.Transparency >= 1 then
        return;
    end;

    local v61 = {
        Part = p60,
        Speed = Random_new_ret:NextNumber(Config.PulseSpeed.Min, Config.PulseSpeed.Max),
        Phase = Random_new_ret:NextNumber(0, 6.283185307179586),
        Color = p60.Color
    };
    p60.Color = Config.GhostColor;

    if p60:IsA("MeshPart") then
        v61.Texture = p60.TextureID;
        p60.TextureID = "";
    end;

    table.insert(p58, v61);
end;

local function makeMarker(p62: userdata)

    local BillboardGui = Instance.new("BillboardGui");
    BillboardGui.Name = "GhostMarker";
    BillboardGui.AlwaysOnTop = true;
    BillboardGui.LightInfluence = 0;
    BillboardGui.MaxDistance = (1 / 0);
    BillboardGui.ResetOnSpawn = false;
    BillboardGui.Size = UDim2.fromOffset(Config.GhostMarkerSize, Config.GhostMarkerSize);
    BillboardGui.StudsOffsetWorldSpace = Vector3.new(0, Config.GhostMarkerHeight, 0);
    local Head = p62:FindFirstChild("Head");

    if not (Head and Head:IsA("BasePart")) then
        Head = p62.PrimaryPart or p62;
    end;

    BillboardGui.Adornee = Head;
    BillboardGui.Enabled = false;
    local ImageLabel = Instance.new("ImageLabel");
    ImageLabel.BackgroundTransparency = 1;
    ImageLabel.Size = UDim2.fromScale(1, 1);
    ImageLabel.Image = Config.GhostMarkerIcon;
    ImageLabel.ImageColor3 = Config.GhostColor;
    ImageLabel.Parent = BillboardGui;
    BillboardGui.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    return BillboardGui;
end;

local function startPulse(p63: userdata)

    if u7[p63] then
        return;
    end;

    local u64 = {};
    local u65 = {};

    for _, descendant in p63:GetDescendants() do
        addPulse(u64, u65, descendant);
    end;

    local v66 = script.GhostGlow:Clone();
    v66.Adornee = p63;
    v66.Parent = p63;
    local v68 = {
        WasNear = true,
        Parts = u64,
        Added = p63.DescendantAdded:Connect(function(p67: userdata)

            addPulse(u64, u65, p67);
        end),
        Glow = v66
    };
    local v69;

    if p63 == LocalPlayer.Character then
        v69 = nil;
    else
        v69 = makeMarker(p63);
    end;

    v68.Marker = v69;
    v68.Stashed = u65;
    u7[p63] = v68;
end;

local function stopPulse(p70: userdata)

    local v71 = u7[p70];

    if not v71 then
        return;
    end;

    u7[p70] = nil;
    v71.Added:Disconnect();
    v71.Glow:Destroy();

    if v71.Marker then
        v71.Marker:Destroy();
    end;

    for _, v in v71.Parts do
        local v72 = u10[v.Part];
        u10[v.Part] = nil;
        local v73;

        if v72 then
            v73 = v;

            for _, v2 in v72 do
                v2:Destroy();
            end;
        else
            v73 = v;
        end;

        v73.Part.Transparency = Config.GhostTransparency;
        v73.Part.Color = v73.Color;

        if v73.Texture and v73.Part:IsA("MeshPart") then
            v73.Part.TextureID = v73.Texture;
        end;
    end;

    for i, v in v71.Stashed do
        if v and v.Parent then
            i.Parent = v;
        end;
    end;
end;

local function hauntSolid(p74: number)

    if u14 <= p74 then
        return 0;
    end;

    local math_min_ret = math.min((p74 - (u14 - Config.HauntTime)) / Config.HauntFadeTime, (u14 - p74) / Config.HauntFadeTime);

    return math.clamp(math_min_ret, 0, 1);
end;

local function stepPulse()

    local os_clock_ret = os.clock();

    if os_clock_ret - u11 < Config.PulseGap and u14 <= os_clock_ret then
        return;
    end;

    u11 = os_clock_ret;
    local workspace_CurrentCamera = workspace.CurrentCamera;

    for i, v in u7 do
        local v75 = i == LocalPlayer.Character;
        local v76 = v75 or (not workspace_CurrentCamera and 0 or (i:GetPivot().Position - workspace_CurrentCamera.CFrame.Position).Magnitude) <= Config.EchoRange;
        local v77;

        if u15 > 0 then
            v77 = v75;
        else
            v77 = false;
        end;

        local v78;

        if v76 then
            v78 = not v77;
        else
            v78 = v76;
        end;

        if v.Glow.Enabled ~= v78 then
            v.Glow.Enabled = v78;
        end;

        if v.Marker and v.Marker.Enabled == v76 then
            v.Marker.Enabled = not v76;
        end;

        if v76 then
            v.WasNear = true;
            local v79;

            if v75 and u14 > os_clock_ret then
                local math_min_ret = math.min((os_clock_ret - (u14 - Config.HauntTime)) / Config.HauntFadeTime, (u14 - os_clock_ret) / Config.HauntFadeTime);
                v79 = math.clamp(math_min_ret, 0, 1);
            else
                v79 = 0;
            end;

            for _, v2 in v.Parts do
                local math_sin_ret = math.sin(os_clock_ret * v2.Speed + v2.Phase);
                local math_clamp_ret = math.clamp(Config.GhostTransparency + math_sin_ret * Config.PulseAmount, 0, 0.95);
                local v80 = math_clamp_ret + (1 - Config.HauntSelfOpacity - math_clamp_ret) * v79;

                if v77 then
                    v80 = 1 - Config.AimOpacity;
                end;

                v2.Part.Transparency = v80;
            end;
        elseif v.WasNear then
            v.WasNear = false;

            for _, v2 in v.Parts do
                v2.Part.Transparency = Config.GhostTransparency;
            end;
        end;
    end;
end;

local function takeEchoPart(p81: userdata)

    local v82 = u10[p81];

    if v82 and #v82 > 0 then
        return table.remove(v82);
    end;

    local v83 = p81:Clone();

    for _, child in v83:GetChildren() do
        if not child:IsA("DataModelMesh") then
            child:Destroy();
        end;
    end;

    v83.Anchored = true;
    v83.CanCollide = false;
    v83.CanQuery = false;
    v83.CanTouch = false;

    return v83;
end;

local function giveEchoPart(p84: userdata, p85: userdata)

    p85.Parent = nil;
    local v86 = u10[p84];

    if v86 and p84.Parent then
        table.insert(v86, p85);

        return;
    end;

    p85:Destroy();
end;

local function makeEcho(p87: userdata, p88: number)

    local v89 = u7[p87];

    if not v89 then
        return;
    end;

    local v90 = {};
    local v91 = {};

    for _, v in v89.Parts do
        local Part = v.Part;

        if Part.Parent and Part.Transparency < 1 then
            u10[Part] = u10[Part] or {};
            local v92 = takeEchoPart(Part);
            v92.Transparency = Config.EchoStart;
            v92.CFrame = Part.CFrame;
            v92.Parent = workspace.CurrentCamera;
            table.insert(v90, v92);
            table.insert(v91, Part);
        end;
    end;

    table.insert(u9, {
        Parts = v90,
        From = v91,
        Born = p88
    });
end;

local function skipsEchoes(p93: userdata)

    local workspace_CurrentCamera = workspace.CurrentCamera;

    if p93 ~= LocalPlayer.Character then
        local v94;

        if workspace_CurrentCamera == nil then
            v94 = false;
        else
            v94 = (p93:GetPivot().Position - workspace_CurrentCamera.CFrame.Position).Magnitude > Config.EchoRange;
        end;

        return v94;
    end;

    if u15 > 0 then
        return true;
    end;

    local Head = p93:FindFirstChild("Head");
    local v95;

    if Head == nil then
        v95 = false;
    else
        v95 = Head:IsA("BasePart");

        if v95 then
            if workspace_CurrentCamera == nil then
                v95 = false;
            else
                v95 = (workspace_CurrentCamera.CFrame.Position - Head.Position).Magnitude < Config.EchoFirstPerson;
            end;
        end;
    end;

    return v95;
end;

local function stepEchoes()

    local os_clock_ret = os.clock();

    for i in u7 do
        if not skipsEchoes(i) then
            local PrimaryPart = i.PrimaryPart;
            local v96;

            if PrimaryPart == nil then
                v96 = false;
            else
                v96 = (PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude >= Config.EchoMinSpeed;
            end;

            if v96 and os_clock_ret - (u12[i] or 0) >= Config.EchoGap then
                u12[i] = os_clock_ret;
                makeEcho(i, os_clock_ret);
            end;
        end;
    end;

    for i = #u9, 1, -1 do
        local v97 = u9[i];
        local v98 = (os_clock_ret - v97.Born) / Config.EchoTime;
        local v99;

        if v98 >= 1 then
            v99 = i;

            for i2, v in v97.Parts do
                local v100 = v97.From[i2];
                v.Parent = nil;
                local v101 = u10[v100];

                if v101 and v100.Parent then
                    table.insert(v101, v);
                else
                    v:Destroy();
                end;
            end;

            table.remove(u9, v99);
        else
            v99 = i;

            for _, v in v97.Parts do
                v.Transparency = Config.EchoStart + (1 - Config.EchoStart) * v98;
            end;
        end;
    end;
end;

local function refresh()

    local Character = LocalPlayer.Character;
    local v102;

    if Character == nil then
        v102 = false;
    else
        v102 = Character:HasTag(Config.GhostTag);
    end;

    for _, v in CollectionService:GetTagged(Config.GhostTag) do
        if v:IsA("Model") then
            if v102 or v == Character then
                showGhost(v);
                startPulse(v);
            else
                stopPulse(v);
                hideGhost(v);
            end;
        end;
    end;
end;

local function refreshGenerator(p103: userdata)

    local Character = LocalPlayer.Character;
    local v104;

    if Character == nil or Character.Parent == nil then
        v104 = false;
    else
        v104 = Character.Parent.Name == "Killers";
    end;

    local v105;

    if p103:GetAttribute(Config.GhostFixing) == true then
        v105 = not v104 and p103.Parent ~= nil;
    else
        v105 = false;
    end;

    local v106 = u8[p103];

    if not v105 or v106 then
        if not v105 and v106 then
            u8[p103] = nil;
            v106:Destroy();
        end;

        return;
    end;

    local v107 = script.GeneratorHighlight:Clone();
    v107.Adornee = p103;
    v107.Parent = p103;
    u8[p103] = v107;
end;

local function watchGenerator(u108: userdata)

    refreshGenerator(u108);
    u108:GetAttributeChangedSignal(Config.GhostFixing):Connect(function()

        refreshGenerator(u108);
    end);
end;

local function refreshGenerators()

    for i in u8 do
        refreshGenerator(i);
    end;

    for _, v in CollectionService:GetTagged("GeneratorEntity") do
        refreshGenerator(v);
    end;
end;

local function animate(p109: userdata)

    if u19 then
        u19();
        u19 = nil;
    end;

    local Humanoid = p109:WaitForChild("Humanoid", 5);
    local v110;

    if Humanoid then
        v110 = Humanoid:WaitForChild("Animator", 5);
    else
        v110 = Humanoid;
    end;

    local PrimaryPart = p109.PrimaryPart;

    if not (Humanoid and (v110 and (v110:IsA("Animator") and (PrimaryPart and LocalPlayer.Character == p109)))) then
        return;
    end;

    local script_Animations = script.Animations;
    local u111 = v110:LoadAnimation(script_Animations.Rise);
    u111.Priority = Enum.AnimationPriority.Action;
    u111.Looped = false;
    u111:Play();
    local u112 = {};

    for _, v in { "Idle", "Walk", "Run" } do
        local v113 = v110:LoadAnimation((script_Animations:FindFirstChild(v)));
        local v114;

        if v == "Idle" then
            v114 = Enum.AnimationPriority.Idle;
        else
            v114 = Enum.AnimationPriority.Movement;
        end;

        v113.Priority = v114;
        v113.Looped = true;
        u112[v] = v113;
    end;

    local u115 = "";
    local u117 = RunService.Heartbeat:Connect(function()

        local Magnitude = (PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude;
        local v116 = Magnitude < 0.5 and "Idle" or (Magnitude < Config.RunSpeed and "Walk" or "Run");

        if v116 == u115 then
            return;
        end;

        if u112[u115] then
            u112[u115]:Stop(Config.AnimationFade);
        end;

        u112[v116]:Play(Config.AnimationFade);
        u115 = v116;
    end);

    u19 = function()

        u117:Disconnect();
        u111:Stop();

        for _, v in u112 do
            v:Stop();
        end;
    end;
end;

local function isOnOther(p118: userdata, p119: userdata)

    local v120 = p118:FindFirstAncestorWhichIsA("Model");

    while v120 and (v120.Parent and v120.Parent.Parent ~= p119) do
        v120 = v120:FindFirstAncestorWhichIsA("Model");
    end;

    local v121;

    if v120 == nil or v120 == LocalPlayer.Character then
        v121 = false;
    else
        v121 = not v120:HasTag(Config.GhostTag);
    end;

    return v121;
end;

local function slowedValue(p122: table?, p123: number)

    if p122 and math.abs(p123 - p122.Last) <= 0.001 then
        return p122, false;
    end;

    return {
        Base = p123,
        Last = p123 * Config.OthersSpeed
    }, true;
end;

local function startSlow(u124: boolean)

    local Players2 = workspace:FindFirstChild("Players");

    if not Players2 then
        return function()
        end;
    end;

    local u125 = {};
    local u126 = {};
    local u127 = setmetatable({}, {
        __mode = "k"
    });

    local function watch(p128: userdata)

        if p128:IsA("Animator") and isOnOther(p128, Players2) then
            u126[p128] = true;

            return;
        end;

        if u4[p128.ClassName] and (u124 or not p128:IsA("Sound")) and isOnOther(p128, Players2) then
            u125[p128] = false;
        end;
    end;

    for _, descendant in Players2:GetDescendants() do
        watch(descendant);
    end;

    local u129 = Players2.DescendantAdded:Connect(watch);
    local u130 = 0;
    local u137 = RunService.Heartbeat:Connect(function()

        local os_clock_ret = os.clock();

        if os_clock_ret - u130 < Config.SlowCheckGap then
            return;
        end;

        u130 = os_clock_ret;

        for i, v in u125 do
            if i.Parent then
                local v131 = u4[i.ClassName];
                local v132 = v or nil;
                local v133 = i[v131];
                local v134;

                if v132 and math.abs(v133 - v132.Last) <= 0.001 then
                    v134 = false;
                else
                    v132 = {
                        Base = v133,
                        Last = v133 * Config.OthersSpeed
                    };
                    v134 = true;
                end;

                if v134 then
                    u125[i] = v132;
                    i[v131] = v132.Last;
                end;
            else
                u125[i] = nil;
            end;
        end;

        for i in u126 do
            if i.Parent then
                for _, v in i:GetPlayingAnimationTracks() do
                    local v135 = u127[v];
                    local Speed = v.Speed;
                    local v136;

                    if v135 and math.abs(Speed - v135.Last) <= 0.001 then
                        v136 = false;
                    else
                        v135 = {
                            Base = Speed,
                            Last = Speed * Config.OthersSpeed
                        };
                        v136 = true;
                    end;

                    if v136 then
                        u127[v] = v135;
                        v:AdjustSpeed(v135.Last);
                    end;
                end;
            else
                u126[i] = nil;
            end;
        end;
    end);

    return function()

        u129:Disconnect();
        u137:Disconnect();

        for i, v in u125 do
            local v138 = u4[i.ClassName];

            if v and (i.Parent and math.abs(i[v138] - v.Last) <= 0.001) then
                i[v138] = v.Base;
            end;
        end;

        for i, v in u127 do
            if i.IsPlaying and math.abs(i.Speed - v.Last) <= 0.001 then
                i:AdjustSpeed(v.Base);
            end;
        end;
    end;
end;

local function noStart()
    return function()
    end;
end;

local function startMuffle()

    local u139 = {};

    for _, descendant in SoundService:GetDescendants() do
        if descendant:IsA("SoundGroup") and not u3[descendant.Name] then
            local v140 = descendant;

            for _, v in { script.GhostMuffle, script.GhostPitch } do
                local v141 = v:Clone();
                v141.Parent = v140;
                table.insert(u139, v141);
            end;
        end;
    end;

    return function()

        for _, v in u139 do
            v:Destroy();
        end;
    end;
end;

local function startSoundGroups()

    local Soundtrack = SoundService:FindFirstChild("Soundtrack");
    local u142;

    if Soundtrack then
        u142 = Soundtrack:FindFirstChild("Ambience");
    else
        u142 = Soundtrack;
    end;

    local SoundGroup = Instance.new("SoundGroup");
    SoundGroup.Name = "GhostMusic";
    SoundGroup.Parent = SoundService;
    local SoundGroup2 = Instance.new("SoundGroup");
    SoundGroup2.Name = "GhostAmbience";
    SoundGroup2.Parent = SoundService;
    local v143 = not (Soundtrack and Soundtrack:IsA("SoundGroup")) and 1 or Soundtrack.Volume;
    SoundGroup.Volume = v143;
    SoundGroup2.Volume = v143 * (not (u142 and u142:IsA("SoundGroup")) and 1 or u142.Volume);
    local u144 = {};

    local function follow()

        local v145 = not (Soundtrack and Soundtrack:IsA("SoundGroup")) and 1 or Soundtrack.Volume;
        SoundGroup.Volume = v145;
        SoundGroup2.Volume = v145 * (not (u142 and u142:IsA("SoundGroup")) and 1 or u142.Volume);
    end;

    for _, v in { Soundtrack, u142 } do
        if v and v:IsA("SoundGroup") then
            local PropertyChangedSignal = v:GetPropertyChangedSignal("Volume");
            table.insert(u144, PropertyChangedSignal:Connect(follow));
        end;
    end;

    local u146 = {};

    local function take(p147: userdata)

        if p147:IsA("Sound") and (p147.Name == "deathLobby" and not u146[p147]) then
            u146[p147] = true;
            p147.SoundGroup = SoundGroup;
        end;
    end;

    local Themes = workspace:FindFirstChild("Themes");

    if Themes then
        for _, child in Themes:GetChildren() do
            if child:IsA("Sound") and (child.Name == "deathLobby" and not u146[child]) then
                u146[child] = true;
                child.SoundGroup = SoundGroup;
            end;
        end;

        table.insert(u144, Themes.ChildAdded:Connect(take));
    end;

    return {
        Music = SoundGroup,
        Ambience = SoundGroup2
    }, function()

        for _, v in u144 do
            v:Disconnect();
        end;

        for i in u146 do
            if i.Parent and i.SoundGroup == SoundGroup then
                local v148;

                if Soundtrack and Soundtrack:IsA("SoundGroup") then
                    v148 = Soundtrack;
                else
                    v148 = nil;
                end;

                i.SoundGroup = v148;
            end;
        end;

        SoundGroup:Destroy();
        SoundGroup2:Destroy();
    end;
end;

local function clearDarken(p149: userdata?)
    local workspace_CurrentCamera = workspace.CurrentCamera;

    if not workspace_CurrentCamera then
        return;
    end;

    for _, child in workspace_CurrentCamera:GetChildren() do
        if child ~= p149 and (child.Name == script.GhostDarken.Name and child:IsA("ColorCorrectionEffect")) then
            child:Destroy();
        end;
    end;
end;

local function startDarken()

    local u150 = script.GhostDarken:Clone();
    local GhostBrightness = Config.GhostBrightness;

    if typeof(GhostBrightness) ~= "number" then
        GhostBrightness = u150.Brightness;
    end;

    u150.Brightness = GhostBrightness;

    local function attach()

        local workspace_CurrentCamera = workspace.CurrentCamera;

        if workspace_CurrentCamera and u150.Parent ~= workspace_CurrentCamera then
            clearDarken(u150);
            u150.Parent = workspace_CurrentCamera;
        end;
    end;

    local workspace_CurrentCamera = workspace.CurrentCamera;

    if workspace_CurrentCamera and u150.Parent ~= workspace_CurrentCamera then
        clearDarken(u150);
        u150.Parent = workspace_CurrentCamera;
    end;

    local u151 = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(attach);

    return function()

        u151:Disconnect();
        u150:Destroy();
    end;
end;

local function startVignette(p152)

    local u153 = script.GhostVignette:Clone();
    local v154 = u153:FindFirstChildOfClass("ImageLabel");

    if v154 and p152 then
        v154.ImageColor3 = p152;
    end;

    u153.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    return function()

        u153:Destroy();
    end;
end;

local function setProperty(p155: userdata, p156: string, p157: any)
    p155[p156] = p157;
end;

local function addFov(u158: userdata, p159: number, p160: string)

    local u161 = Util:CreateFOVMultiplier(LocalPlayer, p159, p160);

    if u161 and not u161.Parent then
        task.spawn(function()

            local FOVMultipliers = u158:WaitForChild("FOVMultipliers", 10);

            if FOVMultipliers and u161 then
                pcall(setProperty, u161, "Parent", FOVMultipliers);
            end;
        end);
    end;

    return u161;
end;

local function startWarp(u162: userdata)

    local u163 = Util:CreateFOVMultiplier(LocalPlayer, 1, "GhostWarp");

    if u163 and not u163.Parent then
        task.spawn(function()

            local FOVMultipliers = u162:WaitForChild("FOVMultipliers", 10);

            if FOVMultipliers and u163 then
                pcall(setProperty, u163, "Parent", FOVMultipliers);
            end;
        end);
    end;

    local os_clock_ret = os.clock();
    RunService:BindToRenderStep("GhostWarp", Enum.RenderPriority.Camera.Value + 2, function()

        local v164 = os.clock() - os_clock_ret;
        local workspace_CurrentCamera = workspace.CurrentCamera;

        if workspace_CurrentCamera.CameraType ~= Enum.CameraType.Custom then
            return;
        end;

        workspace_CurrentCamera.CFrame = workspace_CurrentCamera.CFrame * CFrame.Angles(0, 0, math.rad(Config.WarpRoll) * math.sin(v164 * Config.WarpSpeed));

        if u163 and u163.Parent then
            u163.Value = 1 + Config.WarpFov * math.sin(v164 * Config.WarpSpeed * 0.7 + 1);
        end;
    end);

    return function()

        RunService:UnbindFromRenderStep("GhostWarp");

        if u163 then
            u163:Destroy();
        end;
    end;
end;

local function getLiving(p165: table, p166: boolean)

    local Players2 = workspace:FindFirstChild("Players");
    local u167 = {};
    local u168 = {};

    local function add(p169: userdata)

        if not (p169:IsA("Model") and (p169 ~= LocalPlayer.Character and not (u168[p169] or p169:HasTag(Config.GhostTag)))) then
            return;
        end;

        local v170 = p169:FindFirstChildOfClass("Humanoid");

        if v170 and v170.Health > 0 then
            u168[p169] = true;
            table.insert(u167, p169);
        end;
    end;

    for _, v in p165 do
        local v171;

        if Players2 then
            v171 = Players2:FindFirstChild(v);
        else
            v171 = Players2;
        end;

        if v171 then
            for _, child in v171:GetChildren() do
                add(child);
            end;
        end;
    end;

    if p166 then
        local Map = workspace:FindFirstChild("Map");

        if Map then
            Map = Map:FindFirstChild("Ingame");
        end;

        local Ragdolls = workspace:FindFirstChild("Ragdolls");
        local workspace_CurrentCamera = workspace.CurrentCamera;

        for _, v in CollectionService:GetTagged(Config.DummyTag) do
            local v172 = Ragdolls ~= nil and v:IsDescendantOf(Ragdolls);

            if not v172 then
                if workspace_CurrentCamera == nil then
                    v172 = false;
                else
                    v172 = v:IsDescendantOf(workspace_CurrentCamera);
                end;
            end;

            if not (v172 or (Players:GetPlayerFromCharacter(v) or Map and v:IsDescendantOf(Map))) and v:IsDescendantOf(workspace) then
                add(v);
            end;
        end;
    end;

    return u167;
end;

local function startHeld(u173: userdata, u174: table, u175: string)

    local u176 = {};
    local u177 = nil;
    local u178 = nil;
    local u179 = {};

    local function hold(p180: userdata)

        if not u176[p180] then
            local v181 = {};

            for _, v in u174 do
                v181[v] = p180:GetAttribute(v) or p180[v];
            end;

            u176[p180] = v181;
        end;

        for _, v in u174 do
            local v182 = u173[v];

            if p180[v] ~= v182 then
                p180[v] = v182;
            end;
        end;
    end;

    local function find()

        u178 = nil;

        for _, child in Lighting:GetChildren() do
            if child.ClassName == u173.ClassName and child ~= u177 then
                u178 = child;
                break;
            end;
        end;

        for _, v in u179 do
            v:Disconnect();
        end;

        table.clear(u179);
        local u183 = u178;

        if u183 then
            for _, v in u174 do
                local PropertyChangedSignal = u183:GetPropertyChangedSignal(v);
                table.insert(u179, PropertyChangedSignal:Connect(function()

                    hold(u183);
                end));
            end;
        end;
    end;

    find();
    local u184 = Lighting.ChildAdded:Connect(find);
    local u185 = Lighting.ChildRemoved:Connect(find);
    RunService:BindToRenderStep(u175, Enum.RenderPriority.Last.Value, function()

        local v186 = u178;

        if u177 and not u177.Parent then
            u177 = nil;
        end;

        if v186 and u177 then
            u177:Destroy();
            u177 = nil;
        end;

        if v186 then
            hold(v186);

            return;
        end;

        if not u177 then
            local v187 = u173:Clone();
            u177 = v187;
            v187.Parent = Lighting;
        end;
    end);

    return function()

        RunService:UnbindFromRenderStep(u175);
        u184:Disconnect();
        u185:Disconnect();

        for _, v in u179 do
            v:Disconnect();
        end;

        if u177 then
            u177:Destroy();
        end;

        for i, v in u176 do
            if i.Parent then
                local v188 = i;

                for i2, v2 in v do
                    v188[i2] = v2;
                end;
            end;
        end;
    end;
end;

local function startFog()

    return startHeld(script.GhostFog, u2, "GhostFog");
end;

local function startSky()

    return startHeld(script.GhostSky, u1, "GhostSky");
end;

local function startRain(p189: userdata)

    local u190 = script.GhostRain:Clone();
    local workspace_CurrentCamera = workspace.CurrentCamera;

    for _, descendant in u190:GetDescendants() do
        if descendant:IsA("Sound") then
            descendant.SoundGroup = p189;
        end;
    end;

    local u191 = RippleMesh:Clone();
    local u192 = nil;

    for _, child in u191:GetChildren() do
        if not child:IsA("SurfaceAppearance") then
            child:Destroy();
        end;
    end;

    local u193 = 1 - u191.Transparency;
    local u194 = {};
    local u195 = 0;
    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.FilterDescendantsInstances = { workspace:FindFirstChild("Players") or workspace_CurrentCamera, workspace_CurrentCamera };

    local function _()

        local Position = workspace_CurrentCamera.CFrame.Position;

        if not u192 or (Position - u192).Magnitude > Config.RainMove then
            u192 = Position;
            u190.CFrame = CFrame.new(Position + Vector3.new(0, Config.RainHeight, 0));
        end;
    end;

    local function splash()

        local v196 = math.random() * 3.141592653589793 * 2;
        local math_random_ret = math.random();
        local v197 = math.sqrt(math_random_ret) * Config.SplashRange;
        local Position = workspace_CurrentCamera.CFrame.Position;
        local v198 = math.cos(v196) * v197;
        local RainHeight = Config.RainHeight;
        local v199 = math.sin(v196) * v197;
        local v200 = Position + Vector3.new(v198, RainHeight, v199);
        local v201 = workspace:Raycast(v200, Vector3.new(0, -Config.RainHeight * 3, 0), RaycastParams_new_ret);

        if not v201 then
            return;
        end;

        local v202 = u191:Clone();
        local CFrame_new_ret = CFrame.new(v201.Position + Vector3.new(0, 1, 0) * Config.RippleLift);
        v202.Size = Vector3.new(0.05, Config.SplashHeight, 0.05);
        v202.CFrame = CFrame_new_ret;
        v202.Parent = workspace_CurrentCamera;
        local v203 = {
            Ring = v202,
            Born = os.clock(),
            At = CFrame_new_ret
        };
        table.insert(u194, v203);
    end;

    local function step()

        local Position = workspace_CurrentCamera.CFrame.Position;

        if not u192 or (Position - u192).Magnitude > Config.RainMove then
            u192 = Position;
            u190.CFrame = CFrame.new(Position + Vector3.new(0, Config.RainHeight, 0));
        end;

        local os_clock_ret = os.clock();

        if u195 <= os_clock_ret then
            u195 = os_clock_ret + 1 / Config.SplashRate;
            splash();
        end;

        for i = #u194, 1, -1 do
            local v204 = u194[i];
            local v205 = (os_clock_ret - v204.Born) / Config.SplashTime;
            local v206;

            if v205 >= 1 then
                v204.Ring:Destroy();
                table.remove(u194, i);
                v206 = i;
            else
                local math_max_ret = math.max((1 - (1 - v205) ^ 3) * Config.SplashSize, 0.05);
                v204.Ring.Size = Vector3.new(math_max_ret, Config.SplashHeight, math_max_ret);
                v204.Ring.CFrame = v204.At;
                v204.Ring.Transparency = 1 - u193 * (1 - v205);
                v206 = i;
            end;
        end;
    end;

    local Position = workspace_CurrentCamera.CFrame.Position;

    if not u192 or (Position - u192).Magnitude > Config.RainMove then
        u192 = Position;
        u190.CFrame = CFrame.new(Position + Vector3.new(0, Config.RainHeight, 0));
    end;

    u190.Parent = workspace_CurrentCamera;
    local u207 = RunService.Heartbeat:Connect(step);

    return function()

        u207:Disconnect();
        u190:Destroy();

        for _, v in u194 do
            v.Ring:Destroy();
        end;

        table.clear(u194);
        u191:Destroy();
    end;
end;

local function toGray(p208)
    local v209 = p208.R * 0.299 + p208.G * 0.587 + p208.B * 0.114;

    return Color3.new(v209, v209, v209);
end;

local function grayLight(p210)
    local v211;

    if math.abs(p210.R - p210.G) < 0.001 then
        v211 = math.abs(p210.G - p210.B) < 0.001;
    else
        v211 = false;
    end;

    return v211;
end;

local function sameColor(p212, p213)
    local v214;

    if math.abs(p212.R - p213.R) < 0.001 and math.abs(p212.G - p213.G) < 0.001 then
        v214 = math.abs(p212.B - p213.B) < 0.001;
    else
        v214 = false;
    end;

    return v214;
end;

local u215 = nil;

local function startGray()

    if u215 then
        u215();
    end;

    local Map = workspace:FindFirstChild("Map");

    if Map then
        Map = Map:FindFirstChild("Ingame");
    end;

    local workspace_Terrain = workspace.Terrain;
    local u216 = not Map and {} or Map:GetDescendants();
    local u217 = {};
    local u218 = {};
    local u219 = 1;

    for _, v in CollectionService:GetTagged(Config.DummyTag) do
        if Map and v:IsDescendantOf(Map) then
            table.insert(u217, v);
        end;
    end;

    local function isDummy(p220: userdata)

        for _, v in u217 do
            if p220:IsDescendantOf(v) then
                return true;
            end;
        end;

        return false;
    end;

    local function remember(p221: userdata, p222: string, p223: any)

        local v224 = u218[p221] or {};
        v224[p222] = p223;
        u218[p221] = v224;
    end;

    local function gray(p225: userdata)

        if u218[p225] or not p225.Parent then
            return;
        end;

        if p225:IsA("BasePart") then
            local v226 = false;

            for _, v in u217 do
                if p225:IsDescendantOf(v) then
                    v226 = true;
                    break;
                end;
            end;

            if v226 then
                return;
            end;

            local v227 = u218[p225] or {};
            v227.Color = p225.Color;
            u218[p225] = v227;
            local v228 = u218[p225] or {};
            v228.Material = p225.Material;
            u218[p225] = v228;
            local v229 = u218[p225] or {};
            v229.MaterialVariant = p225.MaterialVariant;
            u218[p225] = v229;
            local Color = p225.Color;
            local v230 = Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114;
            local v231 = Color3.new(v230, v230, v230).R + Random_new_ret:NextNumber(-Config.GrayVary, Config.GrayVary);
            local math_clamp_ret = math.clamp(v231, Config.GrayRange.Min, Config.GrayRange.Max);
            p225.Color = Color3.new(math_clamp_ret, math_clamp_ret, math_clamp_ret);
            p225.Material = Config.GrayMaterial;
            p225.MaterialVariant = "";

            if p225:IsA("MeshPart") and p225.TextureID ~= "" then
                local v232 = u218[p225] or {};
                v232.TextureID = p225.TextureID;
                u218[p225] = v232;
                p225.TextureID = "";
            end;
        else
            if p225:IsA("SurfaceAppearance") or p225:IsA("Decal") then
                local v233 = u218[p225] or {};
                v233.Parent = p225.Parent;
                u218[p225] = v233;
                p225.Parent = nil;

                return;
            end;

            if p225:IsA("SpecialMesh") and p225.TextureId ~= "" then
                local v234 = u218[p225] or {};
                v234.TextureId = p225.TextureId;
                u218[p225] = v234;
                p225.TextureId = "";

                return;
            end;

            if p225:IsA("ParticleEmitter") or (p225:IsA("Beam") or p225:IsA("Trail")) then
                local v235 = {};

                for _, v in p225.Color.Keypoints do
                    table.insert(v235, ColorSequenceKeypoint.new(v.Time, toGray(v.Value)));
                end;

                local v236 = u218[p225] or {};
                v236.Color = p225.Color;
                u218[p225] = v236;
                p225.Color = ColorSequence.new(v235);

                return;
            end;

            if p225:IsA("Light") then
                local v237 = u218[p225] or {};
                v237.Color = p225.Color;
                u218[p225] = v237;
                local Color = p225.Color;
                local v238 = Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114;
                p225.Color = Color3.new(v238, v238, v238);
            end;
        end;
    end;

    local u239 = {};

    for _, v in Enum.Material:GetEnumItems() do
        local success, result = pcall(workspace_Terrain.GetMaterialColor, workspace_Terrain, v);

        if success then
            u239[v] = result;
            pcall(workspace_Terrain.SetMaterialColor, workspace_Terrain, v, toGray(result));
        end;
    end;

    local WaterColor = workspace_Terrain.WaterColor;
    local v240 = WaterColor.R * 0.299 + WaterColor.G * 0.587 + WaterColor.B * 0.114;
    workspace_Terrain.WaterColor = Color3.new(v240, v240, v240);
    local u241 = {};
    local u242 = {};

    local function grayTint(p243: string)

        local v244 = Lighting[p243];
        local v245 = u242[p243];

        if v245 then
            local v246;

            if math.abs(v244.R - v245.R) < 0.001 and math.abs(v244.G - v245.G) < 0.001 then
                v246 = math.abs(v244.B - v245.B) < 0.001;
            else
                v246 = false;
            end;

            if v246 then
                return;
            end;
        end;

        u241[p243] = v244;
        local v247;

        if math.abs(v244.R - v244.G) < 0.001 then
            v247 = math.abs(v244.G - v244.B) < 0.001;
        else
            v247 = false;
        end;

        if v247 then
            u242[p243] = nil;

            return;
        end;

        local v248 = v244.R * 0.299 + v244.G * 0.587 + v244.B * 0.114;
        local Color3_new_ret = Color3.new(v248, v248, v248);
        u242[p243] = Color3_new_ret;
        Lighting[p243] = Color3_new_ret;
    end;

    local u249 = {};

    for _, v in { "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "FogColor" } do
        local v250 = Lighting[v];
        local v251 = u242[v];
        local v252, v253, v254;

        if v251 then
            local v255;

            if math.abs(v250.R - v251.R) < 0.001 and math.abs(v250.G - v251.G) < 0.001 then
                v255 = math.abs(v250.B - v251.B) < 0.001;
            else
                v255 = false;
            end;

            if not v255 then
                u241[v] = v250;

                if math.abs(v250.R - v250.G) < 0.001 then
                    v252 = math.abs(v250.G - v250.B) < 0.001;
                else
                    v252 = false;
                end;

                if v252 then
                    u242[v] = nil;
                else
                    v253 = v250.R * 0.299 + v250.G * 0.587 + v250.B * 0.114;
                    v254 = Color3.new(v253, v253, v253);
                    u242[v] = v254;
                    Lighting[v] = v254;
                end;
            end;
        else
            u241[v] = v250;

            if math.abs(v250.R - v250.G) < 0.001 then
                v252 = math.abs(v250.G - v250.B) < 0.001;
            else
                v252 = false;
            end;

            if v252 then
                u242[v] = nil;
            else
                v253 = v250.R * 0.299 + v250.G * 0.587 + v250.B * 0.114;
                v254 = Color3.new(v253, v253, v253);
                u242[v] = v254;
                Lighting[v] = v254;
            end;
        end;

        local PropertyChangedSignal = Lighting:GetPropertyChangedSignal(v);
        table.insert(u249, PropertyChangedSignal:Connect(function()

            local v256 = v;
            local v257 = Lighting[v256];
            local v258 = u242[v256];

            if v258 then
                local v259;

                if math.abs(v257.R - v258.R) < 0.001 and math.abs(v257.G - v258.G) < 0.001 then
                    v259 = math.abs(v257.B - v258.B) < 0.001;
                else
                    v259 = false;
                end;

                if v259 then
                    return;
                end;
            end;

            u241[v256] = v257;
            local v260;

            if math.abs(v257.R - v257.G) < 0.001 then
                v260 = math.abs(v257.G - v257.B) < 0.001;
            else
                v260 = false;
            end;

            if v260 then
                u242[v256] = nil;

                return;
            end;

            local v261 = v257.R * 0.299 + v257.G * 0.587 + v257.B * 0.114;
            local Color3_new_ret = Color3.new(v261, v261, v261);
            u242[v256] = Color3_new_ret;
            Lighting[v256] = Color3_new_ret;
        end));
    end;

    local u262;

    if Map then
        u262 = Map.DescendantAdded:Connect(function(p263: userdata)

            table.insert(u216, p263);
        end);
    else
        u262 = nil;
    end;

    local u264 = RunService.Heartbeat:Connect(function()

        local math_min_ret = math.min(u219 + Config.GrayBatch - 1, #u216);

        for i = u219, math_min_ret do
            gray(u216[i]);
            local _ = i;
        end;

        u219 = math_min_ret + 1;

        if u219 > #u216 then
            table.clear(u216);
            u219 = 1;
        end;
    end);

    return function()

        u264:Disconnect();

        if u262 then
            u262:Disconnect();
        end;

        for _, v in u249 do
            v:Disconnect();
        end;

        for i, v in u242 do
            local v265 = Lighting[i];
            local v266;

            if math.abs(v265.R - v.R) < 0.001 and math.abs(v265.G - v.G) < 0.001 then
                v266 = math.abs(v265.B - v.B) < 0.001;
            else
                v266 = false;
            end;

            if v266 then
                Lighting[i] = u241[i];
            end;
        end;

        for i, v in u239 do
            pcall(workspace_Terrain.SetMaterialColor, workspace_Terrain, i, v);
        end;

        workspace_Terrain.WaterColor = WaterColor;
        local u267 = {};

        for i in u218 do
            table.insert(u267, i);
        end;

        local u268 = 0;

        local function restoreNext()

            u268 = u268 + 1;
            local v269 = u267[u268];

            if not v269 then
                return false;
            end;

            for i, v in u218[v269] do
                if i == "Parent" then
                    if v.Parent then
                        pcall(setProperty, v269, i, v);
                    end;
                elseif v269.Parent then
                    pcall(setProperty, v269, i, v);
                end;
            end;

            return true;
        end;

        local function finish()

            if u215 == finish then
                u215 = nil;
            end;

            while restoreNext() do

            end;
        end;

        u215 = finish;
        task.spawn(function()

            while u215 == finish do
                for i = 1, Config.GrayBatch do
                    if not restoreNext() then
                        if u215 == finish then
                            u215 = nil;
                        end;

                        while restoreNext() do

                        end;

                        return;
                    end;

                    local _ = i;
                end;

                RunService.Heartbeat:Wait();
            end;
        end);
    end;
end;

local function startHearts()

    local u270 = LocalPlayer:FindFirstChildOfClass("PlayerGui");
    local u271 = {};

    local function pump(p272: table, p273: number)

        TweenService:Create(p272.Gui.HeartbeatFrame.UIScale, TweenInfo.new(60 / p273 * 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), {
            Scale = Config.HeartPump
        }):Play();
    end;

    local u274 = 0;
    local u281 = RunService.Heartbeat:Connect(function()

        local os_clock_ret = os.clock();

        for _, v in u271 do
            local v275 = v.Stage and Config.HeartBPM[v.Stage];

            if v275 and v.Next <= os_clock_ret then
                v.Next = os_clock_ret + 60 / v275;
                pump(v, v275);
            end;
        end;

        if os_clock_ret - u274 < Config.HeartCheckGap then
            return;
        end;

        u274 = os_clock_ret;
        local v276 = {};

        for _, v in getLiving({ "Survivors" }, false) do
            local v277 = v:FindFirstChild("Torso") or v.PrimaryPart;

            if v277 and v277:IsA("BasePart") then
                v276[v] = true;
                local LayerAt = ghostLayerAt(v277.Position);
                local v278;

                if LayerAt > 0 then
                    v278 = `stage{LayerAt}`;
                else
                    v278 = nil;
                end;

                local v279 = u271[v];

                if v279 and not v279.Gui.Parent then
                    u271[v] = nil;
                    v279 = nil;
                end;

                if not v279 then
                    local v280 = script.GhostHeart:Clone();
                    v280.Enabled = false;
                    v280.Parent = u270;
                    v279 = {
                        Next = 0,
                        Gui = v280
                    };
                    u271[v] = v279;
                end;

                if v279.Torso ~= v277 then
                    v279.Torso = v277;
                    v279.Gui.Adornee = v277;
                end;

                if v279.Stage ~= v278 then
                    v279.Stage = v278;
                    v279.Gui.Enabled = v278 ~= nil;

                    for _, child in v279.Gui.HeartbeatFrame.HeartbeatImages:GetChildren() do
                        if child:IsA("ImageLabel") then
                            child.ImageTransparency = child.Name == v278 and 0 or 1;
                        end;
                    end;
                end;
            end;
        end;

        for i, v in u271 do
            if not v276[i] then
                v.Gui:Destroy();
                u271[i] = nil;
            end;
        end;
    end);

    return function()

        u281:Disconnect();

        for _, v in u271 do
            v.Gui:Destroy();
        end;

        table.clear(u271);
    end;
end;

local function startEsp()

    local u282 = {};

    local function getOrigin()

        local Character = LocalPlayer.Character;

        if Character and Character.Parent then
            return Character:GetPivot().Position;
        end;

        local workspace_CurrentCamera = workspace.CurrentCamera;

        return not workspace_CurrentCamera and Vector3.new(0, 0, 0) or workspace_CurrentCamera.CFrame.Position;
    end;

    local function pickHighlighted(p283: vector)

        local v284 = getLiving({ "Survivors", "Killers" }, false);
        local u285 = {};

        for _, v in v284 do
            u285[v] = (v:GetPivot().Position - p283).Magnitude;
        end;

        table.sort(v284, function(p286: userdata, p287: userdata)

            return u285[p286] < u285[p287];
        end);
        local v288 = {};

        for i = 1, math.min(#v284, Config.EspLimit) do
            local v289 = v284[i];
            v288[v289] = true;
            local v290 = u282[v289];

            if not (v290 and v290.Parent) then
                v290 = Instance.new("Highlight");
                v290.Name = "GhostEsp";
                v290.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                v290.Enabled = false;
                v290.FillTransparency = 1;
                v290.OutlineTransparency = 1;
                v290.Adornee = v289;
                v290.Parent = v289;
                u282[v289] = v290;
            end;

            local v291 = Config.EspColors[not v289.Parent and "" or v289.Parent.Name] or Config.EspColors.Survivors;
            local v292;

            if v290 and v290.FillColor ~= v291 then
                v290.FillColor = v291;
                v290.OutlineColor = v291;
                v292 = i;
            else
                v292 = i;
            end;
        end;

        for i, v in u282 do
            if not v288[i] then
                v:Destroy();
                u282[i] = nil;
            end;
        end;
    end;

    local function fadeHighlights(p293: vector)

        for i, v in u282 do
            if v.Parent then
                local v294 = ((i:GetPivot().Position - p293).Magnitude - Config.EspFadeNear) / math.max(Config.EspFadeFar - Config.EspFadeNear, 1);
                local math_clamp_ret = math.clamp(v294, 0, 1);
                local v295 = 1 - (1 - Config.EspFillTransparency) * math_clamp_ret;
                local v296 = 1 - math_clamp_ret;

                if math.abs(v.FillTransparency - v295) > 0.005 or v295 == 1 ~= (v.FillTransparency == 1) then
                    v.FillTransparency = v295;
                end;

                if math.abs(v.OutlineTransparency - v296) > 0.005 or v296 == 1 ~= (v.OutlineTransparency == 1) then
                    v.OutlineTransparency = v296;
                end;

                if v.Enabled ~= (math_clamp_ret > 0) then
                    v.Enabled = math_clamp_ret > 0;
                end;
            end;
        end;
    end;

    local u297 = 0;
    local u299 = RunService.Heartbeat:Connect(function()

        local Character = LocalPlayer.Character;
        local v298;

        if Character and Character.Parent then
            v298 = Character:GetPivot().Position;
        else
            local workspace_CurrentCamera = workspace.CurrentCamera;
            v298 = not workspace_CurrentCamera and Vector3.new(0, 0, 0) or workspace_CurrentCamera.CFrame.Position;
        end;

        local os_clock_ret = os.clock();

        if os_clock_ret - u297 >= Config.HeartCheckGap then
            u297 = os_clock_ret;
            pickHighlighted(v298);
        end;

        fadeHighlights(v298);
    end);

    return function()

        u299:Disconnect();

        for _, v in u282 do
            v:Destroy();
        end;

        table.clear(u282);
    end;
end;

local function startPrompt(p300: string, u301: (...any) -> ...any)

    local u302 = script.ItemOffer:Clone();
    local Holder = u302.Holder;
    Holder.Label.Text = p300;
    Holder.Price.Visible = false;
    Holder.Icon.Visible = false;
    u302.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui");
    local Label = Holder.Label;
    local Key = Holder.KeyFrame.Key;
    local u303 = {
        Label = Label.TextSize,
        Key = Key.TextSize,
        Size = Holder.Size,
        Position = Holder.Position
    };

    local function fit()

        if Device:GetPlayerDevice() ~= "Mobile" then
            Label.TextSize = u303.Label;
            Key.TextSize = u303.Key;
            Holder.Size = u303.Size;
            Holder.Position = u303.Position;

            return;
        end;

        local math_round_ret = math.round(u302.AbsoluteSize.Y * 0.05);
        local math_min_ret = math.min(math_round_ret, u303.Label);
        Label.TextSize = math_min_ret;
        Key.TextSize = math.round(u303.Key * math_min_ret / u303.Label);
        Holder.Size = UDim2.new(u303.Size.X.Scale, u303.Size.X.Offset, 0, math_min_ret);
        Holder.Position = UDim2.new(u303.Position.X.Scale, u303.Position.X.Offset, 0.84, 0);
    end;

    fit();
    local u304 = u302:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit);
    local Ring = Holder.KeyFrame.Ring;
    local Progress = Ring.Progress;
    local UIGradient = Ring.LeftGradient.ProgressBarImage.UIGradient;
    local UIGradient2 = Ring.RightGradient.ProgressBarImage.UIGradient;
    local u305 = nil;
    Progress.Value = 0;
    Progress.Changed:Connect(function(p306: number)

        local math_clamp_ret = math.clamp(p306 * 360, 0, 360);
        UIGradient.Rotation = math.clamp(math_clamp_ret, 180, 360);
        UIGradient2.Rotation = math.clamp(math_clamp_ret, 0, 180);
    end);

    local function stopHold()

        if u305 then
            u305:Cancel();
            u305 = nil;
        end;

        Progress.Value = 0;
    end;

    local u307 = (-1 / 0);

    local function isReady()

        local Attribute = LocalPlayer:GetAttribute(Config.SwitchAttribute);
        local v308;

        if os.clock() - u307 >= Config.SwitchWait then
            v308 = typeof(Attribute) ~= "number" and true or Attribute <= workspace:GetServerTimeNow();
        else
            v308 = false;
        end;

        return v308;
    end;

    local function startHold()

        if not u305 then
            local Attribute = LocalPlayer:GetAttribute(Config.SwitchAttribute);
            local v309;

            if os.clock() - u307 >= Config.SwitchWait then
                v309 = typeof(Attribute) ~= "number" and true or Attribute <= workspace:GetServerTimeNow();
            else
                v309 = false;
            end;

            if v309 then
                local u310 = TweenService:Create(Progress, TweenInfo.new(Config.OfferHoldTime, Enum.EasingStyle.Linear), {
                    Value = 1
                });
                u310.Completed:Once(function(p311)

                    if u305 == u310 and p311 == Enum.PlaybackState.Completed then
                        u305 = nil;
                        Progress.Value = 0;
                        u307 = os.clock();
                        u301();
                    end;
                end);
                u305 = u310;
                u310:Play();
            end;
        end;
    end;

    local Attribute = LocalPlayer:GetAttribute(Config.SwitchAttribute);
    local v312;

    if os.clock() - u307 >= Config.SwitchWait then
        v312 = typeof(Attribute) ~= "number" and true or Attribute <= workspace:GetServerTimeNow();
    else
        v312 = false;
    end;

    u302.Enabled = v312;
    local u314 = RunService.Heartbeat:Connect(function()

        local Attribute2 = LocalPlayer:GetAttribute(Config.SwitchAttribute);
        local v313;

        if os.clock() - u307 >= Config.SwitchWait then
            v313 = typeof(Attribute2) ~= "number" and true or Attribute2 <= workspace:GetServerTimeNow();
        else
            v313 = false;
        end;

        if u302.Enabled ~= v313 then
            u302.Enabled = v313;
        end;
    end);
    local u315 = {};
    local u317 = ProximityPromptService.PromptShown:Connect(function(p316: userdata)

        u315[p316] = true;
    end);
    local u319 = ProximityPromptService.PromptHidden:Connect(function(p318: userdata)

        u315[p318] = nil;
    end);

    local function isPromptUp()

        for i in u315 do
            if i.Parent and i.Enabled then
                return true;
            end;

            u315[i] = nil;
        end;

        return false;
    end;

    local function isPromptKey(p320: userdata)

        return p320.KeyCode == Config.ItemKey and true or p320.KeyCode == Config.ItemKeyConsole;
    end;

    local u324 = UserInputService.InputBegan:Connect(function(p321: userdata, p322: boolean)

        if not (p322 or p321.KeyCode ~= Config.ItemKey and p321.KeyCode ~= Config.ItemKeyConsole) then
            local v323 = false;

            for i in u315 do
                if i.Parent and i.Enabled then
                    v323 = true;
                    break;
                end;

                u315[i] = nil;
            end;

            if not v323 then
                startHold();
            end;
        end;
    end);
    local u326 = UserInputService.InputEnded:Connect(function(p325: userdata)

        if p325.KeyCode == Config.ItemKey and true or p325.KeyCode == Config.ItemKeyConsole then
            if u305 then
                u305:Cancel();
                u305 = nil;
            end;

            Progress.Value = 0;
        end;
    end);
    local u327 = Holder.MouseButton1Down:Connect(startHold);
    local u328 = Holder.MouseButton1Up:Connect(stopHold);
    local u329 = Holder.MouseLeave:Connect(stopHold);
    local Frame = Instance.new("Frame");
    Frame.Name = "TouchDot";
    Frame.AnchorPoint = Vector2.new(0.5, 0.5);
    Frame.Position = UDim2.fromScale(0.5, 0.5);
    Frame.Size = UDim2.fromScale(0.5, 0.5);
    Frame.BackgroundColor3 = Key.TextColor3;
    Frame.BorderSizePixel = 0;
    Frame.ZIndex = Key.ZIndex;
    Frame.Visible = false;
    local UICorner = Instance.new("UICorner");
    UICorner.CornerRadius = UDim.new(0.5, 0);
    UICorner.Parent = Frame;
    Frame.Parent = Holder.KeyFrame;

    local function showKey()

        local PlayerDevice = Device:GetPlayerDevice();
        Key.Text = PlayerDevice == "Console" and "X" or (PlayerDevice == "Mobile" and "" or Config.ItemKey.Name);
        Frame.Visible = PlayerDevice == "Mobile";
    end;

    local PlayerDevice = Device:GetPlayerDevice();
    Key.Text = PlayerDevice == "Console" and "X" or (PlayerDevice == "Mobile" and "" or Config.ItemKey.Name);
    Frame.Visible = PlayerDevice == "Mobile";
    local u330 = Device.Changed:Connect(function()

        local PlayerDevice2 = Device:GetPlayerDevice();
        Key.Text = PlayerDevice2 == "Console" and "X" or (PlayerDevice2 == "Mobile" and "" or Config.ItemKey.Name);
        Frame.Visible = PlayerDevice2 == "Mobile";
        fit();
    end);

    return function()

        for _, v in {
            u324,
            u326,
            u327,
            u328,
            u329,
            u330,
            u317,
            u319,
            u314,
            u304
        } do
            v:Disconnect();
        end;

        if u305 then
            u305:Cancel();
            u305 = nil;
        end;

        Progress.Value = 0;
        u302:Destroy();
    end;
end;

local function startLeavePrompt()

    return startPrompt(Config.LeaveText, function()

        Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", "Leave");
    end);
end;

local u331 = nil;

local function refreshJoin()

    local Character = LocalPlayer.Character;
    local Players2 = workspace:FindFirstChild("Players");

    if Players2 then
        Players2 = Players2:FindFirstChild("Spectating");
    end;

    local v332;

    if LocalPlayer:GetAttribute("FBTitleActive") ~= true and workspace:GetAttribute(Config.JoinAttribute) == true and (Character ~= nil and (Players2 ~= nil and Character.Parent == Players2)) then
        v332 = not Character:HasTag(Config.GhostTag) and LocalPlayer:GetAttribute(Config.Attribute) ~= true;
    else
        v332 = false;
    end;

    if v332 and not u331 then
        u331 = startPrompt(Config.JoinText, function()

            Network:FireServerConnection(Config.Remote, "REMOTE_EVENT", "Join");
        end);

        return;
    end;

    if not v332 and u331 then
        u331();
        u331 = nil;
    end;
end;

local function setResetButton(u333)

    task.spawn(function()

        for i = 1, 10 do
            if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u333) then
                return;
            end;

            task.wait(0.5);
            local _ = i;
        end;
    end);
end;

local function startResetButton()

    local u334 = script.ResetBind:Clone();
    u334.Event:Connect(function()

        Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", "Leave");
    end);
    task.spawn(function()

        for i = 1, 10 do
            if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u334) then
                return;
            end;

            task.wait(0.5);
            local _ = i;
        end;
    end);
    local u335 = true;
    task.spawn(function()

        while u335 do
            task.wait(0.5);

            if u335 then
                pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u334);
            end;
        end;
    end);

    return function()

        u335 = false;
        local u336 = true;
        task.spawn(function()

            for i = 1, 10 do
                if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", u336) then
                    return;
                end;

                task.wait(0.5);
                local _ = i;
            end;
        end);
        u334:Destroy();
    end;
end;

local function startSprintBoost(character)
    local savedSpeed = Sprinting.SprintSpeed
    local savedDisabled = Sprinting.StaminaLossDisabled
    local savedMobile
    local button = Sprinting.MobileButton
    if button then savedMobile = {button.AnchorPoint, button.Position, button.Size} end
    local timeMoving = 0
    local boosted = false
    Sprinting.StaminaLossDisabled = true
    Sprinting.SprintSpeed = Config.FlySpeed
    if Sprinting.Resync then Sprinting:Resync() end
    local connection = RunService.Heartbeat:Connect(function(dt)
        if LocalPlayer.Character ~= character then return end
        local root = character.PrimaryPart
        local moving = root and (root.AssemblyLinearVelocity * Vector3.new(1,0,1)).Magnitude > .5
        timeMoving = Sprinting.IsSprinting and moving and timeMoving + dt or 0
        local nextBoost = timeMoving > Config.SprintBoostAfter
        if nextBoost ~= boosted then
            boosted = nextBoost
            Sprinting.SprintSpeed = Config.FlySpeed * (boosted and Config.SprintBoost or 1)
            if Sprinting.Resync then Sprinting:Resync() end
        end
    end)
    return function()
        connection:Disconnect()
        if button and button.Parent and savedMobile then
            button.AnchorPoint = savedMobile[1]; button.Position = savedMobile[2]; button.Size = savedMobile[3]
        end
        if LocalPlayer.Character == character then
            Sprinting.SprintSpeed = savedSpeed
            Sprinting.StaminaLossDisabled = savedDisabled
            if Sprinting.Resync then Sprinting:Resync() end
        end
    end
end

local function startFly(p345: userdata)

    local PrimaryPart = p345.PrimaryPart;
    local u346 = p345:FindFirstChildOfClass("Humanoid");

    if not (PrimaryPart and u346) then
        return function()
        end;
    end;

    local u347 = script.FlyAttachment:Clone();
    u347.Parent = PrimaryPart;
    local u348 = script.FlyVelocity:Clone();
    u348.Attachment0 = u347;
    u348.Parent = PrimaryPart;
    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.RespectCanCollide = true;
    RaycastParams_new_ret.CollisionGroup = "FBGhosts";
    RaycastParams_new_ret.FilterDescendantsInstances = { p345, workspace:FindFirstChild("Players") or p345, workspace.CurrentCamera };
    local u353 = RunService.Heartbeat:Connect(function(dt)

        local LookVector = workspace.CurrentCamera.CFrame.LookVector;
        local Vector3_new_ret = Vector3.new(LookVector.X, 0, LookVector.Z);
        local MoveDirection = u346.MoveDirection;
        local v349 = Vector3_new_ret.Magnitude <= 0.01 and 0 or MoveDirection:Dot(Vector3_new_ret.Unit);
        local v350 = u346.Jump or (UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA));
        local math_clamp_ret = math.clamp(LookVector.Y * v349 + (v350 and 1 or 0), -1, 1);
        local v351 = MoveDirection + Vector3.new(0, math_clamp_ret, 0);

        if v351.Magnitude > 1 then
            v351 = v351.Unit;
        end;

        local v352 = v351 * (Sprinting.IsSprinting and Sprinting.SprintSpeed or Config.FlySpeed) * (os.clock() >= u14 and 1 or Config.HauntSlow);

        if v352.Y > 0 and not workspace:Raycast(PrimaryPart.Position, Vector3.new(0, -Config.FlyMaxHeight, 0), RaycastParams_new_ret) then
            v352 = Vector3.new(v352.X, 0, v352.Z);
        elseif v352.Y < 0 and workspace:Raycast(PrimaryPart.Position, Vector3.new(0, -(u346.HipHeight + PrimaryPart.Size.Y / 2 + 1), 0), RaycastParams_new_ret) then
            v352 = Vector3.new(v352.X, 0, v352.Z);
        end;

        if v352.Magnitude > .01 then
            local wall = workspace:Spherecast(PrimaryPart.Position, .8, v352 * math.min(dt, .1), RaycastParams_new_ret)
            if wall then
                local toward = v352:Dot(wall.Normal)
                if toward < 0 then v352 -= wall.Normal * toward end
            end
        end
        u348.VectorVelocity = v352;
    end);

    return function()

        u353:Disconnect();
        u348:Destroy();
        u347:Destroy();
    end;
end;

local function startPicking(p354: userdata, u355: table, u356: number, p357)

    local PrimaryPart = p354.PrimaryPart;
    local u358 = script.FlyAttachment:Clone();
    u358.Parent = PrimaryPart;
    local u359 = script.FlyAttachment:Clone();
    u359.Parent = workspace.Terrain;
    local u360 = script.AimBeam:Clone();
    u360.Attachment0 = u358;
    u360.Attachment1 = u359;
    u360.Color = ColorSequence.new(p357);
    u360.Parent = u359;
    local u361 = script.AimParticle:Clone();
    u361.Color = ColorSequence.new(p357);
    u361.Parent = u359;
    local u362 = script.AimTarget:Clone();
    u362.Color = p357;
    local u363 = nil;
    local u371 = RunService.RenderStepped:Connect(function()

        local workspace_CurrentCamera = workspace.CurrentCamera;
        local math_rad_ret = math.rad(Config.CheerAngle);
        local v364 = nil;

        for _, v in getLiving(u355, false) do
            local v365 = v:IsA("Model") and v.PrimaryPart;

            if v365 and Players:GetPlayerFromCharacter(v) and (v ~= LocalPlayer.Character and not (v:HasTag(Config.GhostTag) or PrimaryPart and u356 < (v365.Position - PrimaryPart.Position).Magnitude)) then
                local v366 = (v365.Position - workspace_CurrentCamera.CFrame.Position).Unit:Dot(workspace_CurrentCamera.CFrame.LookVector);
                local math_clamp_ret = math.clamp(v366, -1, 1);
                local math_acos_ret = math.acos(math_clamp_ret);

                if math_acos_ret < math_rad_ret then
                    v364 = v365;
                    math_rad_ret = math_acos_ret;
                end;
            end;
        end;

        local v367;

        if v364 then
            v367 = v364.Parent;
        else
            v367 = v364;
        end;

        if not (v367 and v367:IsA("Model")) then
            v367 = nil;
        end;

        u363 = v367;
        local v368;

        if u363 == nil then
            v368 = false;
        else
            v368 = v364 ~= nil;
        end;

        u360.Enabled = v368;
        u361.Enabled = v368;

        if not (v368 and v364) then
            u362.Parent = nil;

            return;
        end;

        local v369 = u358.WorldPosition - v364.Position;
        local v370;

        if v369.Magnitude > 0.01 then
            v370 = v364.Position + v369.Unit * 1.5;
        else
            v370 = v364.Position;
        end;

        u359.WorldPosition = v370;
        u362:PivotTo(CFrame.lookAt(v370, u358.WorldPosition));
        u362.Parent = workspace.Terrain;
    end);

    return function()

        u371:Disconnect();
        u358:Destroy();
        u359:Destroy();
        u362:Destroy();

        return u363;
    end;
end;

local function showLine(p372: userdata, u373: string, p374: boolean, u375: number?)

    local u376 = p372:FindFirstChild("Head") or p372.PrimaryPart;
    local v377 = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if not (u376 and (u376:IsA("BasePart") and v377)) then
        return;
    end;

    if u13 then
        u13();
    end;

    local u378;

    if p374 then
        u378 = script.CheerHighlight:Clone();
    else
        u378 = nil;
    end;

    if u378 then
        u378.Adornee = p372;
        u378.Parent = p372;
    end;

    local u379 = script.CheerGui:Clone();
    u379.Parent = v377;
    local u380 = u379:FindFirstChildOfClass("TextLabel");
    local u383 = RunService.RenderStepped:Connect(function()

        if not u380 then
            return;
        end;

        local v381, v382 = workspace.CurrentCamera:WorldToViewportPoint(u376.Position + Vector3.new(0, u376.Size.Y + 1, 0));
        u380.Visible = v382;
        u380.Position = UDim2.fromOffset(v381.X, v381.Y);
    end);

    local function stop()

        u383:Disconnect();

        if u378 then
            u378:Destroy();
        end;

        u379:Destroy();

        if u13 == stop then
            u13 = nil;
        end;
    end;

    u13 = stop;
    task.spawn(function()

        RunService.RenderStepped:Wait();
        local v384 = not u380 and {} or DeathChoice.TypeOut(u380, u373, function()

            return u379.Parent == nil;
        end, Config.CheerColor);
        task.wait(u375 or Config.CheerTime);

        if u13 ~= stop then
            return;
        end;

        local TweenInfo_new_ret = TweenInfo.new(Config.CheerFadeTime);

        for _, v in v384 do
            if v.Parent then
                TweenService:Create(v, TweenInfo_new_ret, {
                    TextTransparency = 1,
                    TextStrokeTransparency = 1
                }):Play();
            end;
        end;

        if u378 then
            TweenService:Create(u378, TweenInfo_new_ret, {
                FillTransparency = 1,
                OutlineTransparency = 1
            }):Play();
        end;

        task.wait(Config.CheerFadeTime);

        if u13 == stop then
            u383:Disconnect();

            if u378 then
                u378:Destroy();
            end;

            u379:Destroy();

            if u13 == stop then
                u13 = nil;
            end;
        end;
    end);
end;

local function showCheer(p385, p386)

    local Character = LocalPlayer.Character;
    local v387 = Config.CheerLines[typeof(p386) ~= "number" and 1 or p386] or Config.CheerLines[1];

    if typeof(p385) == "string" and Character then
        showLine(Character, string.gsub(v387.Got, "%[USERNAME%]", p385), true);
    end;
end;

local function showHaunt(p388)

    if typeof(p388) == "Instance" and p388:IsA("Model") then
        u16[p388] = os.clock() + Config.HauntTime;
    end;
end;

local function playAnim(p389: userdata, p390: string, p391: boolean)
    local v392 = p389:FindFirstChildOfClass("Humanoid");

    if v392 then
        v392 = v392:FindFirstChildOfClass("Animator");
    end;

    local v393 = script.Animations:FindFirstChild(p390);

    if not (v392 and (v393 and v393:IsA("Animation"))) then
        return nil;
    end;

    local v394 = v392:LoadAnimation(v393);
    v394.Priority = Enum.AnimationPriority.Action2;
    v394.Looped = p391;
    v394:Play();

    return v394;
end;

local function playHaunt(p395: userdata)

    Sounds:Play(Config.HauntSound, {
        SoundGroup = Bypass
    });
    local u396 = playAnim(p395, "Haunt", false);
    u14 = os.clock() + Config.HauntTime;
    Util:CreateSpeedMultiplier(p395, Config.HauntSlow, "GhostHaunt", Config.HauntTime);
    task.delay(Config.HauntTime, function()

        if u396 then
            u396:Stop(0.2);
        end;
    end);
end;

local function startAbilities(u397: userdata, u398: table)

    local v399 = LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if v399 then
        v399 = v399:FindFirstChild("MainUI");
    end;

    if not v399 then
        return function()
        end;
    end;

    local AbilityIcon = ReplicatedStorage.Assets.UI.AbilityIcon;
    local u400 = ReplicatedStorage.Systems.Player.UI.CustomBackpack.Backpack:Clone();
    local AnchorPoint = u400.AnchorPoint;
    local UIListLayout = u400.UIListLayout;
    u400.Name = "GhostAbilities";
    u400.Size = Config.AbilityBarSize;
    u400.Position = Config.AbilityBarPosition;
    UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right;
    u400.Parent = v399;
    local u401 = ReplicatedStorage.Systems.Player.Networks.ActorNetwork.ButtonPath:Clone();
    local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint");
    local u402 = false;
    local u403 = DataHandler:ReadPath("Settings");
    local u404 = {};

    local function keyOf(p405: table)

        local v406 = Device:GetPlayerDevice() == "Console";
        local v407 = u403;

        if v407 then
            local v408;

            if v406 then
                v408 = `{p405.Key}~Console`;
            else
                v408 = p405.Key;
            end;

            v407 = u403:FindFirstChild(v408, true);
        end;

        if not (v407 and v407:IsA("StringValue")) then
            return "";
        end;

        local Value = v407.Value;

        for _, v in u18 do
            Value = string.gsub(Value, v[1], v[2]);
        end;

        return Value;
    end;

    local function show(p409: table)

        local v410 = u404[p409];
        local Top = v410.Clipping.Top;
        local v411;

        if p409.On then
            v411 = Config.AbilityOnColor;
        else
            v411 = Color3.new(1, 1, 1);
        end;

        Top.ImageColor3 = v411;
        v410.KeybindName.Text = keyOf(p409);
    end;

    local function press(p412: table, p413: userdata)

        local os_clock_ret = os.clock();

        if os_clock_ret - p412.Last < p412.Gap or p412.Hold and p412.On then
            return;
        end;

        if p412.Hold then
            p412.Input = p413;
        else
            p412.Last = os_clock_ret;
        end;

        p412.On = not p412.On;
        p412.Use(p412.On);
        local v414 = u404[p412];
        local Top = v414.Clipping.Top;
        local v415;

        if p412.On then
            v415 = Config.AbilityOnColor;
        else
            v415 = Color3.new(1, 1, 1);
        end;

        Top.ImageColor3 = v415;
        v414.KeybindName.Text = keyOf(p412);
    end;

    local function release(p416: table, p417: userdata)

        if p416.Hold and (p416.On and p416.Input == p417) then
            p416.Input = nil;
            p416.On = false;
            p416.Use(false);
            local v418 = u404[p416];
            local Top = v418.Clipping.Top;
            local v419;

            if p416.On then
                v419 = Config.AbilityOnColor;
            else
                v419 = Color3.new(1, 1, 1);
            end;

            Top.ImageColor3 = v419;
            v418.KeybindName.Text = keyOf(p416);
        end;
    end;

    local function placeMobile()

        if not u402 or LocalPlayer.Character ~= u397 then
            return;
        end;

        local MobileButton = Sprinting.MobileButton;

        if MobileButton then
            MobileButton.AnchorPoint = Vector2.zero;
            MobileButton.Size = UDim2_fromOffset_ret;
            MobileButton.Position = UDim2_new_ret;
        end;

        u400.AnchorPoint = Vector2.zero;
        u400.Position = UDim2_new_ret;
        u400.Size = UDim2_fromOffset_ret + UDim2.fromScale(0.075, 0.075);
    end;

    local function arrange()

        u401.Thickness = u401.Thickness == 2 and 1 or 2;

        for i, v in u398 do
            u404[v].Position = u401:GetPositionOnCurveArcLength(i / (#u398 + 1));
        end;
    end;

    local u420 = {};

    local function layout()

        u402 = Device:GetPlayerDevice() == "Mobile";
        local v421;

        if u402 then
            v421 = nil;
        else
            v421 = u400;
        end;

        UIListLayout.Parent = v421;
        local v422;

        if u402 then
            v422 = u400;
        else
            v422 = nil;
        end;

        u401.Parent = v422;
        local v423;

        if u402 then
            v423 = u400;
        else
            v423 = nil;
        end;

        UIAspectRatioConstraint.Parent = v423;

        for _, v in u404 do
            v.KeybindName.Visible = not u402;
            local v424;

            if u402 then
                v424 = Vector2.new(0.5, 0.5);
            else
                v424 = AbilityIcon.AnchorPoint;
            end;

            v.AnchorPoint = v424;
            local v425;

            if u402 then
                v425 = UDim2.fromScale(0.45, 0.45);
            else
                v425 = AbilityIcon.Size;
            end;

            v.Size = v425;
        end;

        if u402 then
            if u402 and LocalPlayer.Character == u397 then
                local MobileButton = Sprinting.MobileButton;

                if MobileButton then
                    MobileButton.AnchorPoint = Vector2.zero;
                    MobileButton.Size = UDim2_fromOffset_ret;
                    MobileButton.Position = UDim2_new_ret;
                end;

                u400.AnchorPoint = Vector2.zero;
                u400.Position = UDim2_new_ret;
                u400.Size = UDim2_fromOffset_ret + UDim2.fromScale(0.075, 0.075);
            end;

            arrange();

            return;
        end;

        u400.AnchorPoint = AnchorPoint;
        u400.Size = Config.AbilityBarSize;
        u400.Position = Config.AbilityBarPosition;
    end;

    local u426 = {};

    local function drawCooldowns()

        local os_clock_ret = os.clock();

        for _, v in u398 do
            local v427 = os_clock_ret - v.Last >= v.Gap;

            if v.Gap >= 1 and (not v427 or u420[v]) then
                u420[v] = not v427;
                local v428 = u404[v];
                local math_clamp_ret = math.clamp((os_clock_ret - v.Last) / v.Gap, 0, 1);
                local v429 = v.Gap - (os_clock_ret - v.Last);
                v428.Clipping.Size = UDim2.fromScale(1, math_clamp_ret);
                v428.Clipping.Top.Size = UDim2.fromScale(1, math_clamp_ret == 0 and 0 or 1 / math_clamp_ret);
                local CooldownTime = v428.CooldownTime;
                local v430;

                if v427 then
                    v430 = "";
                elseif v429 < 10 then
                    v430 = string.format("%.1f", v429);
                else
                    local math_round_ret = math.round(v429);
                    v430 = tostring(math_round_ret);
                end;

                CooldownTime.Text = v430;
            end;
        end;
    end;

    local function isPressed(p431: table, p432: userdata)

        for _, v in { p431.Key, (`{p431.Key}~Console`) } do
            local v433 = u403 and u403:FindFirstChild(v, true);

            if v433 and (v433:IsA("StringValue") and (p432.KeyCode.Name == v433.Value or p432.UserInputType.Name == v433.Value)) then
                return true;
            end;
        end;

        return false;
    end;

    for i, v in u398 do
        local v434 = AbilityIcon:Clone();
        v434.Name = v.Name;
        v434.Image = v.Icon;
        v434.Clipping.Top.Image = v.Icon;
        v434.AbilityName.Text = v.Name;
        v434.FlavorText.Visible = false;
        v434.CooldownTime.Text = "";
        v434.Charges.Text = "";
        v434.LayoutOrder = i;
        v434.Parent = u400;
        u404[v] = v434;
        local v435 = u404[v];
        local Top = v435.Clipping.Top;
        local v436;

        if v.On then
            v436 = Config.AbilityOnColor;
        else
            v436 = Color3.new(1, 1, 1);
        end;

        Top.ImageColor3 = v436;
        v435.KeybindName.Text = keyOf(v);
        table.insert(u426, v434.InputBegan:Connect(function(p437: userdata)

            if p437.UserInputType == Enum.UserInputType.MouseButton1 or p437.UserInputType == Enum.UserInputType.Touch then
                press(v, p437);
            end;
        end));
    end;

    table.insert(u426, UserInputService.InputBegan:Connect(function(p438: userdata, p439: boolean)

        if p439 then
            return;
        end;

        for _, v in u398 do
            if isPressed(v, p438) then
                press(v, p438);
            end;
        end;
    end));
    table.insert(u426, UserInputService.InputEnded:Connect(function(p440: userdata)

        for _, v in u398 do
            if v.Hold and (v.On and v.Input == p440) then
                v.Input = nil;
                v.On = false;
                v.Use(false);
                local v441 = u404[v];
                local Top = v441.Clipping.Top;
                local v442;

                if v.On then
                    v442 = Config.AbilityOnColor;
                else
                    v442 = Color3.new(1, 1, 1);
                end;

                Top.ImageColor3 = v442;
                v441.KeybindName.Text = keyOf(v);
            end;
        end;
    end));
    table.insert(u426, Device.Changed:Connect(function()

        for _, v in u398 do
            local v443 = u404[v];
            local Top = v443.Clipping.Top;
            local v444;

            if v.On then
                v444 = Config.AbilityOnColor;
            else
                v444 = Color3.new(1, 1, 1);
            end;

            Top.ImageColor3 = v444;
            v443.KeybindName.Text = keyOf(v);
        end;

        layout();
    end));
    table.insert(u426, RunService.RenderStepped:Connect(drawCooldowns));
    layout();
    local MobileButton = Sprinting.MobileButton;

    if MobileButton then
        local PropertyChangedSignal = MobileButton:GetPropertyChangedSignal("Position");
        table.insert(u426, PropertyChangedSignal:Connect(placeMobile));
    end;

    local task_delay_ret = task.delay(0.25, function()

        while true do
            if u402 then
                if u402 and LocalPlayer.Character == u397 then
                    local MobileButton2 = Sprinting.MobileButton;

                    if MobileButton2 then
                        MobileButton2.AnchorPoint = Vector2.zero;
                        MobileButton2.Size = UDim2_fromOffset_ret;
                        MobileButton2.Position = UDim2_new_ret;
                    end;

                    u400.AnchorPoint = Vector2.zero;
                    u400.Position = UDim2_new_ret;
                    u400.Size = UDim2_fromOffset_ret + UDim2.fromScale(0.075, 0.075);
                end;

                arrange();
            end;

            task.wait(1);
        end;
    end);

    return function()

        task.cancel(task_delay_ret);

        for _, v in u426 do
            v:Disconnect();
        end;

        for _, v in u398 do
            if v.On then
                v.On = false;
                v.Use(false, true);
            end;
        end;

        u400:Destroy();
        UIListLayout:Destroy();
        u401:Destroy();
        UIAspectRatioConstraint:Destroy();
    end;
end;

local function startFollow(u445: userdata)

    local workspace_CurrentCamera = workspace.CurrentCamera;

    if not workspace_CurrentCamera then
        return function()
        end;
    end;

    local function _(p446: boolean)

        local v447 = u445:FindFirstChildOfClass("Humanoid");
        local CameraSubject = workspace_CurrentCamera.CameraSubject;

        if not (v447 and (LocalPlayer.Character == u445 and workspace_CurrentCamera.CameraType ~= Enum.CameraType.Scriptable)) then
            return;
        end;

        local v448 = CameraSubject == nil and true or not CameraSubject:IsDescendantOf(workspace);

        if p446 then
            if CameraSubject == nil then
                p446 = false;
            else
                p446 = not CameraSubject:IsDescendantOf(u445);
            end;
        end;

        if v448 or p446 then
            workspace_CurrentCamera.CameraSubject = v447;
        end;
    end;

    local v449 = u445:FindFirstChildOfClass("Humanoid");
    local CameraSubject = workspace_CurrentCamera.CameraSubject;

    if v449 and (LocalPlayer.Character == u445 and workspace_CurrentCamera.CameraType ~= Enum.CameraType.Scriptable) then
        local v450 = CameraSubject == nil and true or not CameraSubject:IsDescendantOf(workspace);
        local v451;

        if CameraSubject == nil then
            v451 = false;
        else
            v451 = not CameraSubject:IsDescendantOf(u445);
        end;

        if v450 or v451 then
            workspace_CurrentCamera.CameraSubject = v449;
        end;
    end;

    local u453 = workspace_CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()

        local v452 = u445:FindFirstChildOfClass("Humanoid");
        local CameraSubject2 = workspace_CurrentCamera.CameraSubject;

        if v452 and LocalPlayer.Character == u445 then
            if workspace_CurrentCamera.CameraType == Enum.CameraType.Scriptable then
                return;
            end;

            if CameraSubject2 ~= nil and CameraSubject2:IsDescendantOf(workspace) then
                return;
            end;

            workspace_CurrentCamera.CameraSubject = v452;
        end;
    end);
    local u455 = workspace_CurrentCamera:GetPropertyChangedSignal("CameraType"):Connect(function()

        local v454 = u445:FindFirstChildOfClass("Humanoid");
        local CameraSubject2 = workspace_CurrentCamera.CameraSubject;

        if v454 and LocalPlayer.Character == u445 then
            if workspace_CurrentCamera.CameraType == Enum.CameraType.Scriptable then
                return;
            end;

            if CameraSubject2 ~= nil and CameraSubject2:IsDescendantOf(workspace) then
                return;
            end;

            workspace_CurrentCamera.CameraSubject = v454;
        end;
    end);

    return function()

        u453:Disconnect();
        u455:Disconnect();
    end;
end;

local function startView(u456: userdata)

    Sounds:Play(Config.GhostSpawnSound, {
        PlaybackSpeed = Config.GhostSpawnPitch,
        Volume = Config.GhostSpawnVolume,
        SoundGroup = Bypass
    });
    pcall(function()

        local Spectating = require(ReplicatedStorage.Modules.Spectating);

        if Spectating.Spectating then
            Spectating:Toggle(false);
        end;
    end);
    local u457 = startFollow(u456);
    local u458, u459 = startSoundGroups();
    local u466 = startSprintBoost(u456);
    local u467 = startResetButton();
    local v468 = u456:FindFirstChildOfClass("Humanoid");
    local deadWasEnabled = v468 and v468:GetStateEnabled(Enum.HumanoidStateType.Dead);

    if v468 then
        v468:SetStateEnabled(Enum.HumanoidStateType.Dead, false);
    end;

    local v469 = DataHandler:ReadPath("Settings");
    local v470;

    if v469 then
        v470 = v469:FindFirstChild("FieldOfView", true);
    else
        v470 = v469;
    end;

    local v471 = not (v470 and (v470:IsA("NumberValue") and v470.Value > 0)) and 70 or v470.Value;
    local u472 = Util:CreateFOVMultiplier(LocalPlayer, (v471 + Config.GhostFov) / v471, "GhostFov");

    if u472 and not u472.Parent then
        task.spawn(function()

            local FOVMultipliers = u456:WaitForChild("FOVMultipliers", 10);

            if FOVMultipliers and u472 then
                pcall(setProperty, u472, "Parent", FOVMultipliers);
            end;
        end);
    end;

    local u473 = {};
    local u474 = false;

    local function setPiece(p475: string, p476: boolean, p477: (...any) -> ...any)

        if p476 and not u473[p475] then
            u473[p475] = p477();

            return;
        end;

        if not p476 and u473[p475] then
            u473[p475]();
            u473[p475] = nil;
        end;
    end;

    local function startZoom(p478: string, p479: number)

        local u480 = u456;
        local u481 = Util:CreateFOVMultiplier(LocalPlayer, 1, p478);

        if u481 and not u481.Parent then
            task.spawn(function()

                local FOVMultipliers = u480:WaitForChild("FOVMultipliers", 10);

                if FOVMultipliers and u481 then
                    pcall(setProperty, u481, "Parent", FOVMultipliers);
                end;
            end);
        end;

        local TweenInfo_new_ret = TweenInfo.new(Config.ListenZoomTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut);

        if u481 then
            TweenService:Create(u481, TweenInfo_new_ret, {
                Value = p479
            }):Play();
        end;

        return function()

            if u481 then
                TweenService:Create(u481, TweenInfo_new_ret, {
                    Value = 1
                }):Play();
                task.delay(Config.ListenZoomTime, function()

                    u481:Destroy();
                end);
            end;
        end;
    end;

    local function startListenView()

        local u482 = startVignette(Color3.new(0, 0, 0));
        local u483 = startZoom("GhostListen", Config.ListenZoom);
        local u484 = playAnim(u456, "Listen", false);

        return function()

            u482();
            u483();

            if u484 then
                u484:Stop(Config.AnimationFade);
            end;
        end;
    end;

    local function refreshEffects()

        local v485 = DeathChoice.IsSettingOn(Config.EffectsSetting);
        local v486 = startDarken;

        if v485 and not u473.Darken then
            u473.Darken = v486();
        elseif not v485 and u473.Darken then
            u473.Darken();
            u473.Darken = nil;
        end;

        local v487;

        if v485 then
            v487 = not u474;
        else
            v487 = v485;
        end;

        local function _()

            return startVignette(nil);
        end;

        if v487 and not u473.Vignette then
            u473.Vignette = startVignette(nil);
        elseif not v487 and u473.Vignette then
            u473.Vignette();
            u473.Vignette = nil;
        end;

        local v488 = u474;
        local v489 = startListenView;

        if v488 and not u473.Listen then
            u473.Listen = v489();
        elseif not v488 and u473.Listen then
            u473.Listen();
            u473.Listen = nil;
        end;

        local function _()

            return startWarp(u456);
        end;

        if v485 and not u473.Warp then
            u473.Warp = startWarp(u456);
        elseif not v485 and u473.Warp then
            u473.Warp();
            u473.Warp = nil;
        end;

        local v490;

        if v485 then
            v490 = not u474;
        else
            v490 = v485;
        end;

        local v491 = startMuffle;

        if v490 and not u473.Muffle then
            u473.Muffle = v491();
        elseif not v490 and u473.Muffle then
            u473.Muffle();
            u473.Muffle = nil;
        end;

        if v485 and not u473.Fog then
            u473.Fog = startHeld(script.GhostFog, u2, "GhostFog");
        elseif not v485 and u473.Fog then
            u473.Fog();
            u473.Fog = nil;
        end;

        local v492 = startGray;

        if not u473.Gray then
            u473.Gray = v492();
        end;

        if not u473.Sky then
            u473.Sky = startHeld(script.GhostSky, u1, "GhostSky");
        end;

        local function _()

            return startRain(u458.Ambience);
        end;

        if not u473.Rain then
            u473.Rain = startRain(u458.Ambience);
        end;

        if not u473.Leave then
            u473.Leave = startPrompt(Config.LeaveText, function()

                Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", "Leave");
            end);
        end;

        local v493 = startHearts;

        if not u473.Hearts then
            u473.Hearts = v493();
        end;

        local v494 = startEsp;

        if not u473.Esp then
            u473.Esp = v494();
        end;

        if v485 then
            v485 = not u474;
        end;

        local function _()

            return startSlow(true);
        end;

        if v485 and not u473.Slow then
            u473.Slow = startSlow(true);

            return;
        end;

        if not v485 and u473.Slow then
            u473.Slow();
            u473.Slow = nil;
        end;
    end;

    refreshEffects();

    if v469 then
        v469 = v469:FindFirstChild(Config.EffectsSetting, true);
    end;

    local u495;

    if v469 and v469:IsA("BoolValue") then
        u495 = v469.Changed:Connect(refreshEffects);
    else
        u495 = nil;
    end;

    local u496 = nil;

    local function aimed(u497: string, p498: string, p499: string, p500: number, u501: table, u502: number, u503, u504: (...any) -> ...any)

        local u505 = nil;
        local u506 = nil;
        local u507 = nil;
        local u508 = {
            On = false,
            Hold = true,
            Name = u497,
            Key = p498,
            Icon = p499,
            Last = u17[u497] or (-1 / 0),
            Gap = p500,

            Use = function()
            end
        };

        function u508.Use(p509: boolean, p510: boolean?)

            if not p509 or u505 then
                if not p509 and u505 then
                    local v511 = u505();
                    u505 = nil;

                    if u506 then
                        u506();
                        u506 = nil;
                    end;

                    if u507 then
                        u507();
                        u507 = nil;
                    end;

                    u15 = math.max(u15 - 1, 0);

                    if v511 and not p510 then
                        local v512 = Random_new_ret:NextInteger(1, #Config.CheerLines);
                        u508.Last = os.clock();
                        u17[u497] = u508.Last;
                        Network:FireServerConnection(Config.AbilityRemote, "REMOTE_EVENT", u497, v511, v512);
                        u504(v511, v512);
                    end;
                end;

                return;
            end;

            u505 = startPicking(u456, u501, u502, u503);
            u506 = startZoom(`GhostAim{u497}`, Config.AimZoom);
            u507 = startVignette(Color3.new(0, 0, 0));
            u15 = u15 + 1;
        end;

        return u508;
    end;

    local v513 = aimed("Haunt", "AltAbility3", Config.HauntIcon, Config.HauntCooldown, { "Survivors", "Killers" }, Config.HauntRange, Config.AimColor, function()

        playHaunt(u456);
    end);
    local v517 = aimed("Cheer", "AltAbility4", Config.CheerIcon, Config.CheerCooldown, { "Survivors" }, Config.CheerRange, Config.CheerColor, function(p514: userdata, p515: number)

        Sounds:Play(Config.CheerSound, {
            SoundGroup = Bypass
        });
        playAnim(u456, "Cheer", false);
        local PlayerFromCharacter = Players:GetPlayerFromCharacter(p514);
        local v516;

        if PlayerFromCharacter then
            v516 = PlayerFromCharacter.Name;
        else
            v516 = p514.Name;
        end;

        showLine(p514, string.gsub(Config.CheerLines[p515].Sent, "%[USERNAME%]", v516), false);
    end);
    local u520 = startAbilities(u456, {
        {
            Name = "Fly",
            Key = "AltAbility1",
            On = false,
            Last = 0,
            Hold = false,
            Icon = Config.FlyIcon,
            Gap = Config.HauntToggleGap,

            Use = function(p518: boolean)

                if p518 and not u496 then
                    u496 = startFly(u456);

                    return;
                end;

                if not p518 and u496 then
                    u496();
                    u496 = nil;
                end;
            end
        },
        {
            Name = "Listen In",
            Key = "AltAbility2",
            On = false,
            Last = 0,
            Hold = false,
            Icon = Config.ListenIcon,
            Gap = Config.HauntToggleGap,

            Use = function(p519: boolean)

                u474 = p519;
                refreshEffects();
            end
        },
        v513,
        v517
    });

    return function()

        u466();
        u467();
        if v468 and v468.Parent then v468:SetStateEnabled(Enum.HumanoidStateType.Dead, deadWasEnabled); end;
        u520();

        if u495 then
            u495:Disconnect();
        end;

        for i in u473 do
            if u473[i] then
                u473[i]();
                u473[i] = nil;
            end;
        end;

        u459();
        u457();

        if u472 then
            u472:Destroy();
        end;

        u14 = 0;
    end;
end;

local characterGeneration = 0
local function clearLocalView()
    characterGeneration += 1
    if u19 then u19(); u19 = nil end
    if u20 then u20(); u20 = nil end
    u21 = nil
    if u13 then u13(); u13 = nil end
    u14 = 0
    u15 = 0
    clearDarken()
end

local function characterAdded(character)
    if character ~= LocalPlayer.Character then return end
    clearLocalView()
    refresh()
    if not character:HasTag(Config.GhostTag) then return end
    local generation = characterGeneration
    task.spawn(function()
        local deadline = os.clock() + 10
        repeat
            RunService.Heartbeat:Wait()
            if generation ~= characterGeneration or character ~= LocalPlayer.Character or not character:HasTag(Config.GhostTag) then return end
        until (Sprinting.__speedMultiplier and Sprinting.__speedMultiplier.Parent == character:FindFirstChild("SpeedMultipliers")) or os.clock() >= deadline
        if generation ~= characterGeneration or not character.Parent then return end
        u21 = character
        u20 = startView(character)
        task.spawn(animate, character)
    end)
end

function v22.Start(p522)

    if v22._started then return end
    v22._started = true
    CollectionService:GetInstanceAddedSignal(Config.GhostTag):Connect(function(character)
        refresh()
        if character == LocalPlayer.Character then characterAdded(character) end
    end)
    CollectionService:GetInstanceRemovedSignal(Config.GhostTag):Connect(function(character)
        if character:IsA("Model") then
            u12[character] = nil
            stopPulse(character)
            showGhost(character)
            if character == u21 or character == LocalPlayer.Character then clearLocalView() end
            refresh()
        end
    end)
    LocalPlayer.CharacterRemoving:Connect(function(character)
        if character == u21 or character == LocalPlayer.Character then clearLocalView() end
    end)
    RunService.Heartbeat:Connect(stepPulse);
    RunService.Heartbeat:Connect(stepEchoes);
    RunService.Heartbeat:Connect(stepHaunt);
    local u525 = 0;
    RunService.Heartbeat:Connect(function()

        local os_clock_ret = os.clock();

        if os_clock_ret - u525 >= Config.HeartCheckGap then
            u525 = os_clock_ret;
            refreshJoin();
        end;
    end);
    Network:SetConnection(Config.CheerRemote, "REMOTE_EVENT", showCheer);
    Network:SetConnection(Config.HauntRemote, "REMOTE_EVENT", showHaunt);
    workspace:GetAttributeChangedSignal(Config.JoinAttribute):Connect(function()

        if workspace:GetAttribute(Config.JoinAttribute) ~= true then
            table.clear(u17);
        end;
    end);

    LocalPlayer.CharacterAdded:Connect(characterAdded);

    if LocalPlayer.Character then
        characterAdded(LocalPlayer.Character);
    else
        refresh();
    end;
end;

return v22;
