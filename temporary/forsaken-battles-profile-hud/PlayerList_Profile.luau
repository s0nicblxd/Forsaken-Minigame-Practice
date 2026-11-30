-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local TweenService = game:GetService("TweenService");
local UserInputService = game:GetService("UserInputService");
local GuiService = game:GetService("GuiService");
local GroupService = game:GetService("GroupService");
local Actors = require(ReplicatedStorage.Modules.Actors);
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local Network = require(ReplicatedStorage.Modules.Network);
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local Util = require(ReplicatedStorage.Modules.Util);
local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations);
local script_Showcase = require(script.Showcase);
local script_MapUnlocks = require(script.MapUnlocks);
local Rows = require(ReplicatedStorage.Systems.Player.UI.Menus.Settings.Rows);
local LocalPlayer = Players.LocalPlayer;
local TweenInfo_new_ret = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);
local TweenInfo_new_ret2 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
local Color3_fromRGB_ret = Color3.fromRGB(165, 165, 165);
local TweenInfo_new_ret3 = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);
local Color3_fromRGB_ret2 = Color3.fromRGB(242, 196, 48);
local TweenInfo_new_ret4 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
local u1 = {};
local u2 = { {
        Class = "GuiObject",
        Property = "BackgroundTransparency"
    }, {
        Class = "ImageLabel",
        Property = "ImageTransparency"
    }, {
        Class = "ImageButton",
        Property = "ImageTransparency"
    }, {
        Class = "TextLabel",
        Property = "TextTransparency"
    }, {
        Class = "TextButton",
        Property = "TextTransparency"
    }, {
        Class = "TextBox",
        Property = "TextTransparency"
    }, {
        Class = "UIStroke",
        Property = "Transparency"
    } };
local u3 = nil;
local u4 = nil;
local u5 = nil;
local u6 = 0;
local u7 = nil;
local u8 = false;
local u9 = nil;
local u10 = false;
local u11 = {
    Changed = nil
};

local function getRank(u12: userdata) -- Line: 110
    -- upvalues: LocalPlayer (copy), RunService (copy)
    if u12 == LocalPlayer and RunService:IsStudio() then
        return 255;
    end;

    local u13 = 0;
    pcall(function() -- Line: 116
        -- upvalues: u13 (ref), u12 (copy)
        u13 = u12:GetRankInGroup((game.CreatorType == Enum.CreatorType.Group and game.CreatorId or 0));
    end);

    return u13;
end;

local function addSounds(p14: table, p15: userdata) -- Line: 124
    -- upvalues: Sounds (copy)
    table.insert(p14.Connections, p15.MouseButton1Click:Connect(function() -- Line: 125
        -- upvalues: Sounds (ref)
        Sounds:Play("select");
    end));
end;

local function watch(p16: table, p17: userdata?, p18: (...any) -> ...any) -- Line: 132
    if p17 and p17:IsA("ValueBase") then
        table.insert(p16.Connections, p17.Changed:Connect(p18));
    end;
end;

local function getFades(p19: userdata) -- Line: 144
    -- upvalues: u2 (copy)
    local v20 = {};

    for _, descendant in p19:GetDescendants() do
        local v21 = descendant;

        for _, v in u2 do
            if v21:IsA(v.Class) then
                table.insert(v20, {
                    Item = v21,
                    Property = v.Property,
                    Base = v21[v.Property]
                });
            end;
        end;
    end;

    return v20;
end;

local function setFade(p22: table, p23: number) -- Line: 158
    for _, v in p22 do
        if v.Item.Parent then
            v.Item[v.Property] = v.Base + (1 - v.Base) * p23;
        end;
    end;
end;

local u24 = setmetatable({}, {
    __mode = "k"
});

local function fadeIn(u25: userdata, p26: userdata) -- Line: 169
    -- upvalues: u24 (copy), setFade (copy), getFades (copy), TweenService (copy)
    local v27 = u24[u25];

    if v27 then
        v27.Tween:Cancel();
        setFade(v27.Fades, 0);
    end;

    local u28 = getFades(u25);
    local u29 = script.Progress:Clone();
    u29.Value = 1;
    setFade(u28, 1);
    u29.Changed:Connect(function(p30: number) -- Line: 180
        -- upvalues: setFade (ref), u28 (copy)
        setFade(u28, p30);
    end);
    local u31 = TweenService:Create(u29, p26, {
        Value = 0
    });
    u24[u25] = {
        Fades = u28,
        Tween = u31
    };
    u31.Completed:Once(function() -- Line: 186
        -- upvalues: u29 (copy), u24 (ref), u25 (copy), u31 (copy)
        u29:Destroy();

        if u24[u25] and u24[u25].Tween == u31 then
            u24[u25] = nil;
        end;
    end);
    u31:Play();
end;

local function getTemplate() -- Line: 196
    -- upvalues: Util (copy), UserInputService (copy)
    local PlayerInfoMobile = script:FindFirstChild("PlayerInfoMobile");
    local SettingValue = Util:GetSettingValue("PlayerInfoLayout");

    if not PlayerInfoMobile or SettingValue == "Desktop" then
        return script.PlayerInfo;
    end;

    if SettingValue == "Mobile" then
        return PlayerInfoMobile;
    end;

    local workspace_CurrentCamera = workspace.CurrentCamera;
    local v32;

    if workspace_CurrentCamera == nil then
        v32 = false;
    else
        v32 = workspace_CurrentCamera.ViewportSize.Y > workspace_CurrentCamera.ViewportSize.X;
    end;

    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled or v32 then
        return PlayerInfoMobile;
    end;

    return script.PlayerInfo;
end;

local function getShift(p33: table) -- Line: 213
    local Parent = p33.Gui.Parent;

    if not (p33.Gui.SideFrame.Visible and (Parent and Parent:IsA("GuiBase2d"))) then
        return 0;
    end;

    local Template = p33.Template;
    local AspectRatio = Template.UIAspectRatioConstraint.AspectRatio;
    local AbsoluteSize = Parent.AbsoluteSize;
    local v34 = p33.Gui:FindFirstChildOfClass("UIScale");
    local v35 = ((not v34 or v34.Scale <= 0) and 1 or v34.Scale) * math.min(Template.Size.X.Scale * AbsoluteSize.X + Template.Size.X.Offset, (Template.Size.Y.Scale * AbsoluteSize.Y + Template.Size.Y.Offset) * AspectRatio);
    local SideFrame = Template.SideFrame;

    return AbsoluteSize.X <= 0 and 0 or v35 * (SideFrame.Position.X.Scale + SideFrame.Size.X.Scale - 1) / 2 / AbsoluteSize.X;
end;

local function getTarget(p36: table) -- Line: 235
    -- upvalues: getShift (copy)
    return p36.Template.Position - UDim2.fromScale(getShift(p36), 0);
end;

local function animate(p37: table, p38: boolean, u39: (...any) -> ...any?) -- Line: 242
    -- upvalues: getShift (copy), TweenInfo_new_ret (copy), TweenInfo_new_ret2 (copy), getFades (copy), setFade (copy), TweenService (copy)
    local Gui = p37.Gui;
    local Template = p37.Template;
    local v40 = p37.Template.Position - UDim2.fromScale(getShift(p37), 0);
    local v41 = v40 + UDim2.fromScale(0, 0.03);
    local Size = Template.Size;
    local UDim2_new_ret = UDim2.new(Size.X.Scale * 0.92, Size.X.Offset * 0.92, Size.Y.Scale * 0.92, Size.Y.Offset * 0.92);
    local v42;

    if p38 then
        v42 = TweenInfo_new_ret;
    else
        v42 = TweenInfo_new_ret2;
    end;

    local u43 = getFades(Gui);
    local u44 = script.Progress:Clone();
    u44.Value = p38 and 1 or 0;
    setFade(u43, u44.Value);
    u44.Changed:Connect(function(p45: number) -- Line: 256
        -- upvalues: setFade (ref), u43 (copy)
        setFade(u43, p45);
    end);

    if p38 then
        Gui.Size = UDim2_new_ret;
        Gui.Position = v41;
    end;

    local v46 = {};

    if p38 then
        UDim2_new_ret = Size;
    end;

    v46.Size = UDim2_new_ret;

    if p38 then
        v41 = v40;
    end;

    v46.Position = v41;
    TweenService:Create(Gui, v42, v46):Play();
    local v47 = TweenService:Create(u44, v42, {
        Value = p38 and 0 or 1
    });
    v47.Completed:Once(function() -- Line: 270
        -- upvalues: u44 (copy), u39 (copy)
        u44:Destroy();

        if u39 then
            u39();
        end;
    end);
    v47:Play();

    return v47;
end;

local function cleanUp(p48: table) -- Line: 281
    -- upvalues: GuiService (copy)
    if p48.Gone then
        return;
    end;

    for _, v in p48.Connections do
        v:Disconnect();
    end;

    table.clear(p48.Connections);
    p48.Gone = true;

    if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(p48.Gui) then
        GuiService.SelectedObject = nil;
    end;

    p48.Gui:Destroy();
end;

local function getFolders(p49: string, p50: string, p51: string) -- Line: 303
    -- upvalues: ReplicatedStorage (copy)
    local Assets = ReplicatedStorage:FindFirstChild("Assets");
    local v52;

    if Assets then
        v52 = Assets:FindFirstChild((`{p49}s`));
    else
        v52 = Assets;
    end;

    if v52 then
        v52 = v52:FindFirstChild(p50);
    end;

    if Assets then
        Assets = Assets:FindFirstChild("Skins");
    end;

    if Assets then
        Assets = Assets:FindFirstChild((`{p49}s`));
    end;

    if Assets then
        Assets = Assets:FindFirstChild(p50);
    end;

    local v53;

    if p51 == "" or not Assets then
        v53 = nil;
    else
        v53 = Assets:FindFirstChild(p51, true);
    end;

    return v52, v53;
end;

local function getConfig(p54: userdata?) -- Line: 317
    if p54 then
        p54 = p54:FindFirstChild("Config");
    end;

    if not (p54 and p54:IsA("ModuleScript")) then
        return nil;
    end;

    local success, result = pcall(require, p54);

    if success and typeof(result) == "table" then
        return result;
    end;

    return nil;
end;

local function getRender(p55, p56) -- Line: 329
    return tostring(p56 and p56.RenderImage or (p55 and p55.RenderImage or "rbxassetid://13373279056"));
end;

local function getLevel(p57: userdata, p58: string, p59: string) -- Line: 337
    -- upvalues: LocalPlayer (copy), DataHandler (copy), Util (copy)
    if p57 ~= LocalPlayer and p57:GetAttribute((`Hide{p58}Level`)) == true then
        return nil;
    end;

    local v60 = DataHandler:Get(p57, 0);

    if v60 then
        v60 = v60:FindFirstChild("Purchased");
    end;

    if v60 then
        v60 = v60:FindFirstChild((`{p58}s`));
    end;

    if v60 then
        v60 = v60:FindFirstChild(p59);
    end;

    if v60 and v60:IsA("ValueBase") then
        return Util:CalculateLevelFromEXP(tonumber(v60.Value) or 0);
    end;

    return nil;
end;

local function spinRandom(p61: table, p62: string, p63: any, p64: number) -- Line: 354
    -- upvalues: DataHandler (copy), Actors (copy), getFolders (copy)
    local InfoFrame = p63.InfoFrame;
    InfoFrame.NameFrame.NameLabel.Text = "???";
    InfoFrame.NameFrame.LevelLabel.Visible = false;
    InfoFrame:FindFirstChild("SkinLabel", true).Visible = false;
    local v65 = DataHandler:Get(p61.Player, 0);

    if v65 then
        v65 = v65:FindFirstChild("Equipped");
    end;

    if v65 then
        v65 = v65:FindFirstChild("Skins");
    end;

    while not (p61.Gone or (not p61.Gui.Parent or p61.Shown[p62] ~= p64)) do
        local RandomActorFromPlayer = Actors.GetRandomActorFromPlayer and Actors:GetRandomActorFromPlayer(p61.Player, p62) or Actors:GetEquippedActorInfo(p61.Player, p62);
        local v66;

        if v65 then
            if RandomActorFromPlayer then
                v66 = v65:FindFirstChild(RandomActorFromPlayer);
            else
                v66 = RandomActorFromPlayer;
            end;
        else
            v66 = v65;
        end;

        local v67, v68 = getFolders(p62, RandomActorFromPlayer or "", not (v66 and v66:IsA("StringValue")) and "" or v66.Value);
        local Render = p63.Render;

        if v67 then
            v67 = v67:FindFirstChild("Config");
        end;

        local v69;

        if v67 and v67:IsA("ModuleScript") then
            local v70;
            v70, v69 = pcall(require, v67);

            if not v70 or typeof(v69) ~= "table" then
                v69 = nil;
            end;
        else
            v69 = nil;
        end;

        if v68 then
            v68 = v68:FindFirstChild("Config");
        end;

        local v71;

        if v68 and v68:IsA("ModuleScript") then
            local v72;
            v72, v71 = pcall(require, v68);

            if not v72 or typeof(v71) ~= "table" then
                v71 = nil;
            end;
        else
            v71 = nil;
        end;

        Render.Image = tostring(v71 and v71.RenderImage or (v69 and v69.RenderImage or "rbxassetid://13373279056"));
        task.wait(1);
    end;
end;

local function showCharacter(p73: table, p74: string) -- Line: 374
    -- upvalues: Actors (copy), spinRandom (copy), getFolders (copy), getLevel (copy)
    local v75 = (p73.Shown[p74] or 0) + 1;
    p73.Shown[p74] = v75;
    local v76 = p73.Gui.BodyFrame:FindFirstChild(`{p74}Frame`, true);
    local InfoFrame = v76.InfoFrame;
    local SkinLabel = InfoFrame:FindFirstChild("SkinLabel", true);
    local EquippedActorInfo, v77 = Actors:GetEquippedActorInfo(p73.Player, p74);

    if workspace:GetAttribute("ForcedServerGamemode") == "Randomizer" or EquippedActorInfo == "Randomized" then
        spinRandom(p73, p74, v76, v75);

        return;
    end;

    local v78, v79 = getFolders(p74, tostring(EquippedActorInfo or ""), (tostring(v77 or "")));
    local v80;

    if v78 then
        v80 = v78:FindFirstChild("Config");
    else
        v80 = v78;
    end;

    local v81;

    if v80 and v80:IsA("ModuleScript") then
        local v82;
        v82, v81 = pcall(require, v80);

        if not v82 or typeof(v81) ~= "table" then
            v81 = nil;
        end;
    else
        v81 = nil;
    end;

    local v83;

    if v79 then
        v83 = v79:FindFirstChild("Config");
    else
        v83 = v79;
    end;

    local v84;

    if v83 and v83:IsA("ModuleScript") then
        local v85;
        v85, v84 = pcall(require, v83);

        if not v85 or typeof(v84) ~= "table" then
            v84 = nil;
        end;
    else
        v84 = nil;
    end;

    local v86;

    if v78 then
        v86 = getLevel(p73.Player, p74, v78.Name);
    else
        v86 = v78;
    end;

    local v87;

    if v79 then
        v87 = tostring(v84 and v84.DisplayName or v79.Name);
    else
        v87 = nil;
    end;

    local NameLabel = InfoFrame.NameFrame.NameLabel;
    local v88;

    if v81 and v81.DisplayName then
        v88 = tostring(v81.DisplayName);
    else
        v88 = not v78 and "???" or v78.Name;
    end;

    NameLabel.Text = v88;
    InfoFrame.NameFrame.LevelLabel.Visible = v86 ~= nil;
    InfoFrame.NameFrame.LevelLabel.Text = `Level {v86 or 1}`;
    SkinLabel.Visible = v78 ~= nil;
    SkinLabel.Text = `({v87 or "Default"})`;
    v76.Render.Image = not v78 and "rbxassetid://13373279056" or tostring(v84 and v84.RenderImage or (v81 and v81.RenderImage or "rbxassetid://13373279056"));
end;

local function showShowcase(p89: table) -- Line: 407
    -- upvalues: LocalPlayer (copy), script_Showcase (copy)
    local v90 = p89.Player == LocalPlayer;
    local SlotsFrame = p89.Gui.BodyFrame.ShowcaseFrame.SlotsFrame;
    local Shown = script_Showcase:GetShown(p89.Player);

    if p89.Picks then
        Shown = {};

        for i = 1, script_Showcase.Slots do
            local v91 = p89.Picks[i];
            local v92;

            if v91 then
                v92 = script_Showcase:GetOption(p89.Player, v91);
            else
                v92 = nil;
            end;

            Shown[i] = v92;
            local _ = i;
        end;
    end;

    for i = 1, script_Showcase.Slots do
        local v93 = SlotsFrame:FindFirstChild((`Slot{i}Frame`));
        local v94 = SlotsFrame:FindFirstChild((`Slot{i}Empty`));
        local v95 = Shown[i];

        if v93 then
            v93.Visible = v95 ~= nil;

            if v95 then
                v93.IconFrame.Icon.Image = v95.Icon;
                v93.TextFrame.NameLabel.Text = v95.Title;
                v93.TextFrame.DescriptionLabel.Text = v95.Description;
            end;
        end;

        local v96;

        if v94 then
            local v97;

            if v90 then
                v97 = v95 == nil;
            else
                v97 = v90;
            end;

            v94.Visible = v97;
            v96 = i;
        else
            v96 = i;
        end;
    end;
end;

local function getMapImage(p98) -- Line: 444
    if typeof(p98) ~= "table" then
        return nil;
    end;

    if typeof(p98.render_image) == "string" then
        return p98.render_image;
    end;

    for _, v in p98 do
        if typeof(v) == "table" and typeof(v.render_image) == "string" then
            return v.render_image;
        end;
    end;

    return nil;
end;

local function getMapImages() -- Line: 463
    -- upvalues: u8 (ref), u7 (ref), Network (copy), getMapImage (copy)
    while u8 do
        task.wait();
    end;

    if u7 then
        return u7;
    end;

    u8 = true;
    local u99 = nil;

    for i = 1, 5 do
        pcall(function() -- Line: 474
            -- upvalues: u99 (ref), Network (ref)
            u99 = Network:FireServerConnection("FBProfileImages", "REMOTE_FUNCTION");
        end);

        if typeof(u99) == "table" then
            break;
        end;

        task.wait(3);
        local _ = i;
    end;

    u8 = false;

    if typeof(u99) ~= "table" then
        return {};
    end;

    local v100 = {};

    for i, v in u99 do
        local v101 = getMapImage(v);

        if typeof(i) == "string" and v101 then
            v100[i] = v101;
        end;
    end;

    u7 = v100;

    return v100;
end;

local function getPlayableMaps() -- Line: 499
    -- upvalues: u10 (ref), u9 (ref), Network (copy)
    while u10 do
        task.wait();
    end;

    if u9 then
        return u9;
    end;

    u10 = true;
    local u102 = nil;

    for i = 1, 5 do
        pcall(function() -- Line: 510
            -- upvalues: u102 (ref), Network (ref)
            u102 = Network:FireServerConnection("FBProfileMapNames", "REMOTE_FUNCTION");
        end);

        if typeof(u102) == "table" then
            break;
        end;

        task.wait(3);
        local _ = i;
    end;

    u10 = false;

    if typeof(u102) ~= "table" then
        return nil;
    end;

    local v103 = {};

    for _, v in u102 do
        if typeof(v) == "string" then
            v103[v] = true;
        end;
    end;

    u9 = v103;

    return v103;
end;

local function getBackground(p104: userdata) -- Line: 535
    -- upvalues: DataHandler (copy)
    local v105 = DataHandler:Get(p104, 0);

    if v105 then
        v105 = v105:FindFirstChild("Profile");
    end;

    if v105 then
        v105 = v105:FindFirstChild("Background");
    end;

    return not (v105 and v105:IsA("StringValue")) and "" or v105.Value;
end;

local function isLocked(p106: userdata, p107: string) -- Line: 543
    -- upvalues: script_Showcase (copy), script_MapUnlocks (copy)
    local v108;

    if p107 == "" or (p107 == "Lobby" or script_Showcase.DevBackgrounds[p107] ~= nil) then
        v108 = false;
    else
        v108 = not script_MapUnlocks:IsUnlocked(p106, p107);
    end;

    return v108;
end;

local function showUnlock(p109: userdata, p110: any, p111: string, p112: boolean) -- Line: 548
    -- upvalues: script_MapUnlocks (copy)
    p110.Visible = p112;

    if not p112 then
        return;
    end;

    local Wins = script_MapUnlocks:GetWins(p109, p111);

    for i, v in script_MapUnlocks.Needed do
        local v113 = p110:FindFirstChild((`{i}Win`));

        if v113 then
            v113.Label.Text = `{math.min(Wins[i], v)}/{v}`;
        end;
    end;
end;

local function showBackground(u114: table) -- Line: 564
    -- upvalues: u11 (copy)
    local BackgroundImage = u114.Gui.BodyFrame.ProfileFrame.BackgroundImage;
    task.spawn(function() -- Line: 568
        -- upvalues: u11 (ref), u114 (copy), BackgroundImage (copy)
        local BackgroundImage2, v115 = u11:GetBackgroundImage(u114.Player);

        if not u114.Gone then
            BackgroundImage.Image = BackgroundImage2;
            BackgroundImage.ImageColor3 = v115;
        end;
    end);
end;

local function startSidePanel(u116: table) -- Line: 585
    -- upvalues: script_Showcase (copy), TweenService (copy), TweenInfo_new_ret3 (copy), getShift (copy), Color3_fromRGB_ret2 (copy), Network (copy), TweenInfo_new_ret4 (copy), showShowcase (copy), Sounds (copy), script_MapUnlocks (copy), showUnlock (copy), DataHandler (copy), getMapImages (copy), getPlayableMaps (copy), LocalPlayer (copy), Color3_fromRGB_ret (copy), fadeIn (copy)
    local Gui = u116.Gui;
    local SideFrame = Gui.SideFrame;
    local BodyFrame = SideFrame.BodyFrame;
    local HeaderFrame = BodyFrame.HeaderFrame;
    local ShowcaseSelectFrame = BodyFrame.ShowcaseSelectFrame;
    local BackgroundSelectFrame = BodyFrame.BackgroundSelectFrame;
    local u117 = {
        Showcase = ShowcaseSelectFrame,
        Background = BackgroundSelectFrame
    };
    local Position = SideFrame.Position;
    local Position2 = ShowcaseSelectFrame.Position;
    local ScrollingFrame = ShowcaseSelectFrame.ScrollingFrame;
    local TextBox = ShowcaseSelectFrame.SearchFrame.TextBox;
    local ScrollingFrame2 = BackgroundSelectFrame.ScrollingFrame;
    local OwnedFrame = ScrollingFrame2.OwnedFrame;
    local DevSection = ScrollingFrame2.DevSection;
    local DevFrame = ScrollingFrame2.DevFrame;
    local SlotsFrame = Gui.BodyFrame.ShowcaseFrame.SlotsFrame;
    local BackgroundImage = Gui.BodyFrame.ProfileFrame.BackgroundImage;
    SideFrame.Visible = false;
    local SectionTemplate = ScrollingFrame.SectionTemplate;
    local OptionTemplate = ScrollingFrame.OptionTemplate;
    local OptionTemplate_Selected = ScrollingFrame.OptionTemplate_Selected;
    local BackgroundTemplate = OwnedFrame.BackgroundTemplate;
    SectionTemplate.Parent = nil;
    OptionTemplate.Parent = nil;
    OptionTemplate_Selected.Parent = nil;
    BackgroundTemplate.Parent = nil;
    OwnedFrame.BackgroundTemplate_Selected:Destroy();
    local Shown = script_Showcase:GetShown(u116.Player);
    local u118 = {};

    for i = 1, script_Showcase.Slots do
        local v119 = Shown[i];
        local v120;

        if v119 then
            v120 = v119.Id;
        else
            v120 = nil;
        end;

        u118[i] = v120;
        local _ = i;
    end;

    u116.Picks = u118;
    local u121 = {};
    local u122 = nil;
    local u123 = 0;
    local u124 = 1;
    local u125 = {};
    local u126 = {};
    local u127 = "";
    local u128 = 0;
    local u129 = {};
    local u130 = {};
    local u131 = {};

    for i = 1, script_Showcase.Slots do
        local v132 = SlotsFrame:FindFirstChild((`Slot{i}Frame`));
        local v133 = SlotsFrame:FindFirstChild((`Slot{i}Empty`));

        if v132 then
            table.insert(u121, {
                Property = "ImageColor3",
                Slot = i,
                Item = v132.Outline,
                Base = v132.Outline.ImageColor3
            });
            table.insert(u121, {
                Property = "ImageTransparency",
                Slot = i,
                Item = v132.Outline,
                Base = v132.Outline.ImageTransparency
            });
        end;

        local v134 = i;

        for _, v in not v133 and {} or v133:GetDescendants() do
            if v.Name == "Dash" then
                table.insert(u121, {
                    Property = "BackgroundColor3",
                    Slot = v134,
                    Item = v,
                    Base = v.BackgroundColor3
                });
            elseif v.Name == "PlusIcon" then
                table.insert(u121, {
                    Property = "ImageColor3",
                    Slot = v134,
                    Item = v,
                    Base = v.ImageColor3
                });
            end;
        end;
    end;

    local function recenter() -- Line: 655
        -- upvalues: TweenService (ref), Gui (copy), TweenInfo_new_ret3 (ref), u116 (copy), getShift (ref)
        local v135 = {};
        local v136 = u116;
        v135.Position = v136.Template.Position - UDim2.fromScale(getShift(v136), 0);
        TweenService:Create(Gui, TweenInfo_new_ret3, v135):Play();
    end;

    local function showTarget() -- Line: 660
        -- upvalues: u121 (copy), u127 (ref), u124 (ref), Color3_fromRGB_ret2 (ref)
        for _, v in u121 do
            local v137;

            if u127 == "Showcase" then
                v137 = v.Slot == u124;
            else
                v137 = false;
            end;

            if v.Property == "ImageTransparency" then
                v.Item.ImageTransparency = v137 and 0 or v.Base;
            else
                local v138;

                if v137 then
                    v138 = Color3_fromRGB_ret2;
                else
                    v138 = v.Base;
                end;

                v.Item[v.Property] = v138;
            end;
        end;
    end;

    local function close() -- Line: 671
        -- upvalues: u127 (ref), SideFrame (copy), showTarget (copy), TweenService (ref), Gui (copy), TweenInfo_new_ret3 (ref), u116 (copy), getShift (ref)
        u127 = "";
        SideFrame.Visible = false;
        showTarget();
        local v139 = {};
        local v140 = u116;
        v139.Position = v140.Template.Position - UDim2.fromScale(getShift(v140), 0);
        TweenService:Create(Gui, TweenInfo_new_ret3, v139):Play();
    end;

    local function clear(p141: userdata) -- Line: 679
        for _, child in p141:GetChildren() do
            if child:GetAttribute("Filled") then
                child:Destroy();
            end;
        end;
    end;

    local function save() -- Line: 688
        -- upvalues: u128 (ref), script_Showcase (ref), u118 (copy), Network (ref)
        u128 = u128 + 1;
        local u142 = u128;
        task.delay(0.5, function() -- Line: 691
            -- upvalues: u142 (copy), u128 (ref), script_Showcase (ref), u118 (ref), Network (ref)
            if u142 ~= u128 then
                return;
            end;

            local v143 = {};

            for i = 1, script_Showcase.Slots do
                v143[i] = u118[i] or script_Showcase.Empty;
                local _ = i;
            end;

            Network:FireServerConnection("FBProfileShowcase", "REMOTE_EVENT", v143);
        end);
    end;

    local function paintRow(p144: any, p145: boolean) -- Line: 706
        -- upvalues: OptionTemplate_Selected (copy), OptionTemplate (copy), TweenService (ref), TweenInfo_new_ret4 (ref), u125 (copy)
        local v146;

        if p145 then
            v146 = OptionTemplate_Selected;
        else
            v146 = OptionTemplate;
        end;

        local HolderFrame = v146.HolderFrame;
        local HolderFrame2 = p144.HolderFrame;
        local BackgroundColor3 = HolderFrame.BackgroundColor3;
        local v147;

        if p145 then
            v147 = Color3.new(0, 0, 0);
        else
            v147 = Color3.new(1, 1, 1);
        end;

        local v148 = BackgroundColor3:Lerp(v147, 0.2);
        local v149 = {};

        if u125[p144] then
            BackgroundColor3 = v148;
        end;

        v149.BackgroundColor3 = BackgroundColor3;
        TweenService:Create(HolderFrame2, TweenInfo_new_ret4, v149):Play();
        HolderFrame2.BackgroundTransparency = HolderFrame.BackgroundTransparency;
        HolderFrame2.Label.TextColor3 = HolderFrame.Label.TextColor3;
        HolderFrame2.Description.TextColor3 = HolderFrame.Description.TextColor3;
        local v150;

        if p145 then
            v150 = HolderFrame.Label.TextColor3;
        else
            v150 = HolderFrame.Icon.ImageColor3;
        end;

        HolderFrame2.Icon.ImageColor3 = v150;
        HolderFrame2.Fade.Transparency = HolderFrame.Fade.Transparency;
    end;

    local function slotOf(p151: string) -- Line: 720
        -- upvalues: script_Showcase (ref), u118 (copy)
        for i = 1, script_Showcase.Slots do
            if u118[i] == p151 then
                return i;
            end;

            local _ = i;
        end;

        return nil;
    end;

    local function showPicks() -- Line: 730
        -- upvalues: u131 (copy), paintRow (copy), script_Showcase (ref), u118 (copy), showShowcase (ref), u116 (copy), showTarget (copy)
        for i, v in u131 do
            local v152 = i;
            local v153 = nil;

            for i2 = 1, script_Showcase.Slots do
                if u118[i2] == v152 then
                    v153 = i2;
                    break;
                end;

                local _ = i2;
            end;

            paintRow(v, v153 ~= nil);
        end;

        showShowcase(u116);
        showTarget();
    end;

    local function nextTarget() -- Line: 739
        -- upvalues: script_Showcase (ref), u118 (copy), u124 (ref)
        for i = 1, script_Showcase.Slots do
            if not u118[i] then
                return i;
            end;

            local _ = i;
        end;

        return u124;
    end;

    local function pick(p154: string) -- Line: 749
        -- upvalues: script_Showcase (ref), u118 (copy), u124 (ref), Sounds (ref), showPicks (copy), u128 (ref), Network (ref)
        local v155 = nil;

        for i = 1, script_Showcase.Slots do
            if u118[i] == p154 then
                v155 = i;
                break;
            end;

            local _ = i;
        end;

        if v155 then
            u118[v155] = nil;
            u124 = v155;
        else
            u118[u124] = p154;
            local v156;

            for i = 1, script_Showcase.Slots do
                if not u118[i] then
                    v156 = i;
                    break;
                end;

                local _ = i;
            end;

            v156 = u124;
            u124 = v156;
        end;

        Sounds:Play("select");
        showPicks();
        u128 = u128 + 1;
        local u157 = u128;
        task.delay(0.5, function() -- Line: 691
            -- upvalues: u157 (copy), u128 (ref), script_Showcase (ref), u118 (ref), Network (ref)
            if u157 ~= u128 then
                return;
            end;

            local v158 = {};

            for i = 1, script_Showcase.Slots do
                v158[i] = u118[i] or script_Showcase.Empty;
                local _ = i;
            end;

            Network:FireServerConnection("FBProfileShowcase", "REMOTE_EVENT", v158);
        end);
    end;

    local function filter() -- Line: 765
        -- upvalues: TextBox (copy), u129 (copy), u131 (copy)
        local string_lower_ret = string.lower(TextBox.Text);

        for _, v in u129 do
            local v159 = false;

            for _, v2 in v.Options do
                local v160 = string_lower_ret == "" and true or (v2.Pinned or string.find(string.lower(v2.Title), string_lower_ret, 1, true) ~= nil);
                u131[v2.Id].Visible = v160;
                v159 = v159 or v160;
            end;

            v.Frame.Visible = v159;
        end;
    end;

    local function showOptions() -- Line: 779
        -- upvalues: clear (copy), ScrollingFrame (copy), u131 (copy), u129 (copy), u130 (copy), u125 (copy), script_Showcase (ref), u116 (copy), SectionTemplate (copy), OptionTemplate (copy), u118 (copy), u124 (ref), Sounds (ref), showPicks (copy), u128 (ref), Network (ref), paintRow (copy), filter (copy)
        clear(ScrollingFrame);
        table.clear(u131);
        table.clear(u129);
        table.clear(u130);
        table.clear(u125);

        for i, v in script_Showcase:GetOptions(u116.Player) do
            local v161 = u129[#u129];

            if not v161 or v161.Options[1].Section ~= v.Section then
                local v162 = SectionTemplate:Clone();
                v162:SetAttribute("Filled", true);
                v162.LayoutOrder = i * 2 - 1;
                v162.HolderFrame.HeaderLabel.Text = string.upper(v.Section);
                v162.Parent = ScrollingFrame;
                table.insert(u129, {
                    Frame = v162,
                    Options = {}
                });
            end;

            table.insert(u129[#u129].Options, v);
            local u163 = OptionTemplate:Clone();
            u163:SetAttribute("Filled", true);
            u163.LayoutOrder = i * 2;
            u163.HolderFrame.Label.Text = v.Title;
            u163.HolderFrame.Description.Text = v.Description;
            u163.HolderFrame.Icon.Image = v.Icon;
            u163.Parent = ScrollingFrame;
            u131[v.Id] = u163;

            if v.Section == "Stats" then
                u130[v.Id] = u163.HolderFrame.Description;
            end;

            u163.MouseButton1Click:Connect(function() -- Line: 809
                -- upvalues: v (copy), script_Showcase (ref), u118 (ref), u124 (ref), Sounds (ref), showPicks (ref), u128 (ref), Network (ref)
                local Id = v.Id;
                local v164 = nil;

                for i2 = 1, script_Showcase.Slots do
                    if u118[i2] == Id then
                        v164 = i2;
                        break;
                    end;

                    local _ = i2;
                end;

                if v164 then
                    u118[v164] = nil;
                    u124 = v164;
                else
                    u118[u124] = Id;
                    local v165;

                    for i2 = 1, script_Showcase.Slots do
                        if not u118[i2] then
                            v165 = i2;
                            break;
                        end;

                        local _ = i2;
                    end;

                    v165 = u124;
                    u124 = v165;
                end;

                Sounds:Play("select");
                showPicks();
                u128 = u128 + 1;
                local u166 = u128;
                task.delay(0.5, function() -- Line: 691
                    -- upvalues: u166 (copy), u128 (ref), script_Showcase (ref), u118 (ref), Network (ref)
                    if u166 ~= u128 then
                        return;
                    end;

                    local v167 = {};

                    for i2 = 1, script_Showcase.Slots do
                        v167[i2] = u118[i2] or script_Showcase.Empty;
                        local _ = i2;
                    end;

                    Network:FireServerConnection("FBProfileShowcase", "REMOTE_EVENT", v167);
                end);
            end);

            local function setHover(p168: boolean) -- Line: 814
                -- upvalues: u125 (ref), u163 (copy), paintRow (ref), v (copy), script_Showcase (ref), u118 (ref)
                u125[u163] = p168 and true or nil;
                local Id = v.Id;
                local v169 = nil;

                for i2 = 1, script_Showcase.Slots do
                    if u118[i2] == Id then
                        v169 = i2;
                        break;
                    end;

                    local _ = i2;
                end;

                paintRow(u163, v169 ~= nil);
            end;

            u163.MouseEnter:Connect(function() -- Line: 818
                -- upvalues: u125 (ref), u163 (copy), paintRow (ref), v (copy), script_Showcase (ref), u118 (ref)
                u125[u163] = true;
                local Id = v.Id;
                local v170 = nil;

                for i2 = 1, script_Showcase.Slots do
                    if u118[i2] == Id then
                        v170 = i2;
                        break;
                    end;

                    local _ = i2;
                end;

                paintRow(u163, v170 ~= nil);
            end);
            u163.MouseLeave:Connect(function() -- Line: 821
                -- upvalues: u125 (ref), u163 (copy), paintRow (ref), v (copy), script_Showcase (ref), u118 (ref)
                u125[u163] = nil;
                local Id = v.Id;
                local v171 = nil;

                for i2 = 1, script_Showcase.Slots do
                    if u118[i2] == Id then
                        v171 = i2;
                        break;
                    end;

                    local _ = i2;
                end;

                paintRow(u163, v171 ~= nil);
            end);
            u163.SelectionGained:Connect(function() -- Line: 824
                -- upvalues: u125 (ref), u163 (copy), paintRow (ref), v (copy), script_Showcase (ref), u118 (ref)
                u125[u163] = true;
                local Id = v.Id;
                local v172 = nil;

                for i2 = 1, script_Showcase.Slots do
                    if u118[i2] == Id then
                        v172 = i2;
                        break;
                    end;

                    local _ = i2;
                end;

                paintRow(u163, v172 ~= nil);
            end);
            u163.SelectionLost:Connect(function() -- Line: 827
                -- upvalues: u125 (ref), u163 (copy), paintRow (ref), v (copy), script_Showcase (ref), u118 (ref)
                u125[u163] = nil;
                local Id = v.Id;
                local v173 = nil;

                for i2 = 1, script_Showcase.Slots do
                    if u118[i2] == Id then
                        v173 = i2;
                        break;
                    end;

                    local _ = i2;
                end;

                paintRow(u163, v173 ~= nil);
            end);
        end;

        filter();
        showPicks();
    end;

    local function showTiles(p174: string) -- Line: 836
        -- upvalues: u126 (copy), Color3_fromRGB_ret2 (ref), BackgroundTemplate (copy)
        for i, v in u126 do
            local v175;

            if i == p174 then
                v175 = Color3_fromRGB_ret2;
            else
                v175 = BackgroundTemplate.Outline.ImageColor3;
            end;

            v.ImageColor3 = v175;
        end;
    end;

    local function addTile(p176: userdata, u177: string, u178: string, p179: number, u180) -- Line: 843
        -- upvalues: BackgroundTemplate (copy), u116 (copy), script_Showcase (ref), script_MapUnlocks (ref), showUnlock (ref), u126 (copy), u122 (ref), Sounds (ref), Color3_fromRGB_ret2 (ref), BackgroundImage (copy), u123 (ref), Network (ref)
        local v181 = BackgroundTemplate:Clone();
        local Player = u116.Player;
        local u182;

        if u177 == "" or (u177 == "Lobby" or script_Showcase.DevBackgrounds[u177] ~= nil) then
            u182 = false;
        else
            u182 = not script_MapUnlocks:IsUnlocked(Player, u177);
        end;

        v181:SetAttribute("Filled", true);
        v181.LayoutOrder = p179;
        v181.Label.Text = u177;
        v181.PreviewImage.Image = u178;
        showUnlock(u116.Player, v181.UnlockLock, u177, u182);
        v181.Parent = p176;
        u126[u177] = v181.Outline;
        v181.MouseButton1Click:Connect(function() -- Line: 853
            -- upvalues: u177 (copy), u122 (ref), u182 (copy), Sounds (ref), u126 (ref), Color3_fromRGB_ret2 (ref), BackgroundTemplate (ref), BackgroundImage (ref), u178 (copy), u180 (copy), u123 (ref), Network (ref)
            if u177 == u122 or u182 then
                return;
            end;

            Sounds:Play("select");
            u122 = u177;
            local v183 = u177;

            for i, v in u126 do
                local v184;

                if i == v183 then
                    v184 = Color3_fromRGB_ret2;
                else
                    v184 = BackgroundTemplate.Outline.ImageColor3;
                end;

                v.ImageColor3 = v184;
            end;

            BackgroundImage.Image = u178;
            BackgroundImage.ImageColor3 = u180;
            u123 = u123 + 1;
            local u185 = u123;
            task.delay(0.5, function() -- Line: 865
                -- upvalues: u185 (copy), u123 (ref), Network (ref), u177 (ref)
                if u185 == u123 then
                    Network:FireServerConnection("FBProfileBackground", "REMOTE_EVENT", u177 == "Lobby" and "" or u177);
                end;
            end);
        end);
    end;

    local function showBackgrounds() -- Line: 874
        -- upvalues: u116 (copy), DataHandler (ref), u122 (ref), script_Showcase (ref), script_MapUnlocks (ref), getMapImages (ref), getPlayableMaps (ref), u127 (ref), clear (copy), OwnedFrame (copy), DevFrame (copy), u126 (copy), addTile (copy), LocalPlayer (ref), DevSection (copy), Color3_fromRGB_ret (ref), Color3_fromRGB_ret2 (ref), BackgroundTemplate (copy)
        local v186 = DataHandler:Get(u116.Player, 0);

        if v186 then
            v186 = v186:FindFirstChild("Profile");
        end;

        if v186 then
            v186 = v186:FindFirstChild("Background");
        end;

        local v187 = not (v186 and v186:IsA("StringValue")) and "" or v186.Value;
        local v188 = u122;

        if not v188 then
            if v187 == "" then
                v188 = "Lobby";
            else
                local Player = u116.Player;
                local v189;

                if v187 == "" or (v187 == "Lobby" or script_Showcase.DevBackgrounds[v187] ~= nil) then
                    v189 = false;
                else
                    v189 = not script_MapUnlocks:IsUnlocked(Player, v187);
                end;

                v188 = v189 and "Lobby" or v187;
            end;
        end;

        u122 = v188;
        local v190 = getMapImages();
        local v191 = getPlayableMaps();

        if u127 ~= "Background" or u116.Gone then
            return;
        end;

        clear(OwnedFrame);
        clear(DevFrame);
        table.clear(u126);
        local v192 = {};

        for i in v190 do
            if not v191 or (v191[i] or script_MapUnlocks:IsUnlocked(u116.Player, i)) then
                table.insert(v192, i);
            end;
        end;

        table.sort(v192);
        table.insert(v192, 1, "Lobby");

        for i, v in v192 do
            addTile(OwnedFrame, v, v == "Lobby" and "rbxassetid://108091950415463" or v190[v], i, Color3.new(1, 1, 1));
        end;

        local v193 = script_Showcase:IsDev(LocalPlayer);
        DevSection.Visible = v193;
        DevFrame.Visible = v193;

        if v193 then
            local v194 = {};

            for i in script_Showcase.DevBackgrounds do
                table.insert(v194, i);
            end;

            table.sort(v194);

            for i, v in v194 do
                addTile(DevFrame, v, script_Showcase.DevBackgrounds[v], i, Color3_fromRGB_ret);
            end;
        end;

        local v195 = u122;

        for i, v in u126 do
            local v196;

            if i == v195 then
                v196 = Color3_fromRGB_ret2;
            else
                v196 = BackgroundTemplate.Outline.ImageColor3;
            end;

            v.ImageColor3 = v196;
        end;
    end;

    local function showPage(p197: string, p198: boolean?, p199: number?) -- Line: 917
        -- upvalues: u124 (ref), u127 (ref), script_Showcase (ref), u118 (copy), SideFrame (copy), showTarget (copy), TweenService (ref), Gui (copy), TweenInfo_new_ret3 (ref), u116 (copy), getShift (ref), u117 (copy), HeaderFrame (copy), TextBox (copy), showOptions (copy), showBackgrounds (copy), Position2 (copy), Position (copy), fadeIn (ref)
        if p197 == "Showcase" then
            if not p199 then
                if u127 == "Showcase" then
                    p199 = u124;
                else
                    for i = 1, script_Showcase.Slots do
                        if not u118[i] then
                            p199 = i;
                            break;
                        end;

                        local _ = i;
                    end;

                    p199 = u124;
                end;
            end;

            u124 = p199;
        end;

        if u127 == p197 then
            if not p198 then
                showTarget();

                return;
            end;

            u127 = "";
            SideFrame.Visible = false;
            showTarget();
            local v200 = {};
            local v201 = u116;
            v200.Position = v201.Template.Position - UDim2.fromScale(getShift(v201), 0);
            TweenService:Create(Gui, TweenInfo_new_ret3, v200):Play();

            return;
        end;

        local v202 = u117[p197];
        local Visible = SideFrame.Visible;
        u127 = p197;

        for i, v in u117 do
            v.Visible = i == p197;
        end;

        local HeaderLabel = HeaderFrame.TextFrame.HeaderLabel;
        local v203 = v202:GetAttribute("Title") or "";
        HeaderLabel.Text = tostring(v203);
        local Icon = HeaderFrame.IconFrame.Icon;
        local v204 = v202:GetAttribute("Icon") or "";
        Icon.Image = tostring(v204);

        if p197 == "Showcase" then
            TextBox.Text = "";
            showOptions();
        else
            task.spawn(showBackgrounds);
        end;

        if Visible then
            v202.Position = Position2 + UDim2.fromScale(0.15, 0);
            TweenService:Create(v202, TweenInfo_new_ret3, {
                Position = Position2
            }):Play();
        else
            SideFrame.Position = Position - UDim2.fromScale(0.05, 0);
            SideFrame.Visible = true;
            TweenService:Create(SideFrame, TweenInfo_new_ret3, {
                Position = Position
            }):Play();
            fadeIn(SideFrame, TweenInfo_new_ret3);
        end;

        showTarget();
        local v205 = {};
        local v206 = u116;
        v205.Position = v206.Template.Position - UDim2.fromScale(getShift(v206), 0);
        TweenService:Create(Gui, TweenInfo_new_ret3, v205):Play();
    end;

    table.insert(u116.Connections, HeaderFrame.CloseButton.MouseButton1Click:Connect(function() -- Line: 125
        -- upvalues: Sounds (ref)
        Sounds:Play("select");
    end));
    table.insert(u116.Connections, HeaderFrame.CloseButton.MouseButton1Click:Connect(close));
    local Connections = u116.Connections;
    local PropertyChangedSignal = TextBox:GetPropertyChangedSignal("Text");
    table.insert(Connections, PropertyChangedSignal:Connect(function() -- Line: 962
        -- upvalues: u127 (ref), filter (copy)
        if u127 == "Showcase" then
            filter();
        end;
    end));

    function u116.RefreshStats() -- Line: 969
        -- upvalues: u130 (copy), script_Showcase (ref), u116 (copy)
        for i, v in u130 do
            local Option = script_Showcase:GetOption(u116.Player, i);

            if Option and v.Parent then
                v.Text = Option.Description;
            end;
        end;
    end;

    function u116.CloseSide() -- Line: 979
        -- upvalues: SideFrame (copy), u127 (ref), showTarget (copy), TweenService (ref), Gui (copy), TweenInfo_new_ret3 (ref), u116 (copy), getShift (ref)
        if not SideFrame.Visible then
            return false;
        end;

        u127 = "";
        SideFrame.Visible = false;
        showTarget();
        local v207 = {};
        local v208 = u116;
        v207.Position = v208.Template.Position - UDim2.fromScale(getShift(v208), 0);
        TweenService:Create(Gui, TweenInfo_new_ret3, v207):Play();

        return true;
    end;

    return showPage;
end;

local function startSlots(p209: table, u210: (...any) -> ...any?) -- Line: 993
    -- upvalues: script_Showcase (copy), TweenService (copy), TweenInfo_new_ret4 (copy), Sounds (copy)
    local SlotsFrame = p209.Gui.BodyFrame.ShowcaseFrame.SlotsFrame;

    for i = 1, script_Showcase.Slots do
        local u211 = SlotsFrame:FindFirstChild((`Slot{i}Frame`));
        local v212 = SlotsFrame:FindFirstChild((`Slot{i}Empty`));
        local v213;

        if u211 then
            v213 = u211:FindFirstChild("ClickButton");
        else
            v213 = u211;
        end;

        if v213 then
            v213.Visible = u210 ~= nil;
        end;

        if v213 and u210 then
            local UIScale = Instance.new("UIScale");
            UIScale.Parent = u211;
            local BackgroundColor3 = u211.BackgroundColor3;

            local function u217(p214: boolean) -- Line: 1006
                -- upvalues: TweenService (ref), UIScale (copy), TweenInfo_new_ret4 (ref), u211 (copy), BackgroundColor3 (copy)
                TweenService:Create(UIScale, TweenInfo_new_ret4, {
                    Scale = p214 and 1.04 or 1
                }):Play();
                local v215 = {};
                local v216;

                if p214 then
                    v216 = BackgroundColor3:Lerp(Color3.new(1, 1, 1), 0.1);
                else
                    v216 = BackgroundColor3;
                end;

                v215.BackgroundColor3 = v216;
                TweenService:Create(u211, TweenInfo_new_ret4, v215):Play();
            end;

            table.insert(p209.Connections, v213.MouseEnter:Connect(function() -- Line: 1010
                -- upvalues: u217 (copy)
                u217(true);
            end));
            table.insert(p209.Connections, v213.MouseLeave:Connect(function() -- Line: 1013
                -- upvalues: u217 (copy)
                u217(false);
            end));
            table.insert(p209.Connections, v213.SelectionGained:Connect(function() -- Line: 1016
                -- upvalues: u217 (copy)
                u217(true);
            end));
            table.insert(p209.Connections, v213.SelectionLost:Connect(function() -- Line: 1019
                -- upvalues: u217 (copy)
                u217(false);
            end));
        end;

        local u218 = i;

        for _, v in { v213, v212 } do
            if v and u210 then
                table.insert(p209.Connections, v.MouseButton1Click:Connect(function() -- Line: 125
                    -- upvalues: Sounds (ref)
                    Sounds:Play("select");
                end));
                table.insert(p209.Connections, v.MouseButton1Click:Connect(function() -- Line: 1026
                    -- upvalues: u210 (copy), u218 (copy)
                    u210("Showcase", false, u218);
                end));
            end;
        end;
    end;
end;

local function showPlayer(u219: table) -- Line: 1040
    -- upvalues: u1 (copy), u11 (copy), u6 (ref), Players (copy), GroupService (copy)
    local Player = u219.Player;
    local PlayerFrame = u219.Gui.BodyFrame:FindFirstChild("PlayerFrame", true);
    PlayerFrame.TextFrame.DisplayNameLabel.Text = Player.DisplayName;
    PlayerFrame.TextFrame.UsernameLabel.Text = `(@{Player.Name})`;

    for _, v in u1 do
        local u220 = PlayerFrame.RolesFrame:FindFirstChild(v.Icon);

        if u220 then
            u220.Visible = false;
            table.insert(u219.Connections, u220.MouseEnter:Connect(function() -- Line: 1051
                -- upvalues: u11 (ref), v (copy), u220 (copy)
                u11:ShowTooltip(v.Name, u220.ImageColor3);
            end));
            table.insert(u219.Connections, u220.MouseLeave:Connect(function() -- Line: 1054
                -- upvalues: u11 (ref)
                u11:ShowTooltip();
            end));
            table.insert(u219.Connections, u220.InputBegan:Connect(function(p221: userdata) -- Line: 1057
                -- upvalues: u11 (ref), v (copy), u220 (copy), u6 (ref)
                if p221.UserInputType ~= Enum.UserInputType.Touch then
                    return;
                end;

                u11:ShowTooltip(v.Name, u220.ImageColor3);
                u6 = u6 + 1;
                local u222 = u6;
                task.delay(2, function() -- Line: 1064
                    -- upvalues: u6 (ref), u222 (copy), u11 (ref)
                    if u6 == u222 then
                        u11:ShowTooltip();
                    end;
                end);
            end));
        end;
    end;

    task.spawn(function() -- Line: 1073
        -- upvalues: Players (ref), Player (copy), u219 (copy), PlayerFrame (copy)
        local success, result = pcall(function() -- Line: 1074
            -- upvalues: Players (ref), Player (ref)
            return Players:GetUserThumbnailAsync(Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420);
        end);

        if success and not u219.Gone then
            PlayerFrame.AvatarImage.Image = result;
        end;
    end);

    for _, v in u1 do
        local u223 = PlayerFrame.RolesFrame:FindFirstChild(v.Icon);

        if u223 and v.Attribute then
            local Attribute = v.Attribute;
            u223.Visible = Player:GetAttribute(Attribute) == true;
            local Connections = u219.Connections;
            local AttributeChangedSignal = Player:GetAttributeChangedSignal(Attribute);
            table.insert(Connections, AttributeChangedSignal:Connect(function() -- Line: 1088
                -- upvalues: u223 (copy), Player (copy), Attribute (copy)
                u223.Visible = Player:GetAttribute(Attribute) == true;
            end));
        end;
    end;

    task.spawn(function() -- Line: 1095
        -- upvalues: GroupService (ref), Player (copy), u219 (copy), u1 (ref), PlayerFrame (copy)
        local success, result = pcall(function() -- Line: 1096
            -- upvalues: GroupService (ref), Player (ref)
            return {Roles={}};
        end);

        if not (success and (result and not u219.Gone)) then
            return;
        end;

        for _, v in result.Roles do
            local v224 = v;

            for _, v2 in u1 do
                local v225 = PlayerFrame.RolesFrame:FindFirstChild(v2.Icon);

                if v225 and v2.Id == v224.Id then
                    v225.Visible = true;
                end;
            end;
        end;
    end);
end;

local function startButtons(u226: table, p227: boolean, u228: (...any) -> ...any?) -- Line: 1117
    -- upvalues: Sounds (copy), u11 (copy), Network (copy), LocalPlayer (copy), RunService (copy), GroupRankTranslations (copy)
    local ButtonsFrame = u226.Gui.BodyFrame.ProfileFrame.ButtonsFrame;
    local EditShowcaseButton = u226.Gui.BodyFrame.ShowcaseFrame.HeaderFrame.EditShowcaseButton;
    ButtonsFrame.BackgroundButton.Visible = u228 ~= nil;
    EditShowcaseButton.Visible = u228 ~= nil;
    ButtonsFrame.KickButton.Visible = false;
    table.insert(u226.Connections, ButtonsFrame.CloseButton.MouseButton1Click:Connect(function() -- Line: 125
        -- upvalues: Sounds (ref)
        Sounds:Play("select");
    end));
    table.insert(u226.Connections, ButtonsFrame.KickButton.MouseButton1Click:Connect(function() -- Line: 125
        -- upvalues: Sounds (ref)
        Sounds:Play("select");
    end));
    table.insert(u226.Connections, ButtonsFrame.CloseButton.MouseButton1Click:Connect(function() -- Line: 1126
        -- upvalues: u11 (ref)
        u11:Close();
    end));
    table.insert(u226.Connections, ButtonsFrame.KickButton.MouseButton1Click:Connect(function() -- Line: 1129
        -- upvalues: Network (ref), u226 (copy), u11 (ref)
        Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", "KickPlayer", u226.Player.Name);
        u11:Close();
    end));

    if u228 then
        table.insert(u226.Connections, ButtonsFrame.BackgroundButton.MouseButton1Click:Connect(function() -- Line: 125
            -- upvalues: Sounds (ref)
            Sounds:Play("select");
        end));
        table.insert(u226.Connections, EditShowcaseButton.MouseButton1Click:Connect(function() -- Line: 125
            -- upvalues: Sounds (ref)
            Sounds:Play("select");
        end));
        table.insert(u226.Connections, ButtonsFrame.BackgroundButton.MouseButton1Click:Connect(function() -- Line: 1136
            -- upvalues: u228 (copy)
            u228("Background", true);
        end));
        table.insert(u226.Connections, EditShowcaseButton.MouseButton1Click:Connect(function() -- Line: 1139
            -- upvalues: u228 (copy)
            u228("Showcase", true);
        end));
    end;

    if false then
        task.spawn(function() -- Line: 1146
            -- upvalues: LocalPlayer (ref), RunService (ref), GroupRankTranslations (ref), u226 (copy), ButtonsFrame (copy)
            local u229 = LocalPlayer;
            local v230;

            if u229 == LocalPlayer and RunService:IsStudio() then
                v230 = 255;
            else
                local u231 = 0;
                pcall(function() -- Line: 116
                    -- upvalues: u231 (ref), u229 (copy)
                    u231 = u229:GetRankInGroup((game.CreatorType == Enum.CreatorType.Group and game.CreatorId or 0));
                end);
                v230 = u231;
            end;

            if false and (tonumber(GroupRankTranslations.Moderator) or (1 / 0)) <= v230 and not u226.Gone then
                ButtonsFrame.KickButton.Visible = true;
            end;
        end);
    end;
end;

local function startWatching(u232: table) -- Line: 1156
    -- upvalues: DataHandler (copy), script_Showcase (copy), showShowcase (copy), u11 (copy), showCharacter (copy)
    local v233 = DataHandler:Get(u232.Player, 0);

    if not v233 then
        return;
    end;

    local Profile = v233:FindFirstChild("Profile");

    for i = 1, script_Showcase.Slots do
        local v234;

        if Profile then
            v234 = Profile:FindFirstChild((`Showcase{i}`));
        else
            v234 = Profile;
        end;

        local function v235() -- Line: 1164
            -- upvalues: showShowcase (ref), u232 (copy)
            showShowcase(u232);
        end;

        local v236;

        if v234 and v234:IsA("ValueBase") then
            table.insert(u232.Connections, v234.Changed:Connect(v235));
            v236 = i;
        else
            v236 = i;
        end;
    end;

    if Profile then
        Profile = Profile:FindFirstChild("Background");
    end;

    local function v239() -- Line: 1168
        -- upvalues: u232 (copy), u11 (ref)
        local u237 = u232;
        local BackgroundImage = u237.Gui.BodyFrame.ProfileFrame.BackgroundImage;
        task.spawn(function() -- Line: 568
            -- upvalues: u11 (ref), u237 (copy), BackgroundImage (copy)
            local BackgroundImage2, v238 = u11:GetBackgroundImage(u237.Player);

            if not u237.Gone then
                BackgroundImage.Image = BackgroundImage2;
                BackgroundImage.ImageColor3 = v238;
            end;
        end);
    end;

    if Profile and Profile:IsA("ValueBase") then
        table.insert(u232.Connections, Profile.Changed:Connect(v239));
    end;

    local Stats = v233:FindFirstChild("Stats");

    for _, v in script_Showcase.Stats do
        local v240;

        if Stats then
            v240 = Stats:FindFirstChild(v.Folder);
        else
            v240 = Stats;
        end;

        if v240 then
            v240 = v240:FindFirstChild(v.Name);
        end;

        local function v241() -- Line: 1175
            -- upvalues: u232 (copy)
            if u232.RefreshStats then
                u232.RefreshStats();
            end;
        end;

        if v240 and v240:IsA("ValueBase") then
            table.insert(u232.Connections, v240.Changed:Connect(v241));
        end;
    end;

    local Equipped = v233:FindFirstChild("Equipped");
    local v242;

    if Equipped then
        v242 = Equipped:FindFirstChild("Skins");
    else
        v242 = Equipped;
    end;

    local function u243() -- Line: 1184
        -- upvalues: showCharacter (ref), u232 (copy)
        task.spawn(showCharacter, u232, "Killer");
        task.spawn(showCharacter, u232, "Survivor");
    end;

    for _, v in { "Killer", "Survivor" } do
        local v244;

        if Equipped then
            v244 = Equipped:FindFirstChild(v);
        else
            v244 = Equipped;
        end;

        local function v245() -- Line: 1189
            -- upvalues: showCharacter (ref), u232 (copy), v (copy)
            task.spawn(showCharacter, u232, v);
        end;

        if v244 and v244:IsA("ValueBase") then
            table.insert(u232.Connections, v244.Changed:Connect(v245));
        end;

        local Connections = u232.Connections;
        local AttributeChangedSignal = u232.Player:GetAttributeChangedSignal((`Hide{v}Level`));
        table.insert(Connections, AttributeChangedSignal:Connect(function() -- Line: 1194
            -- upvalues: showCharacter (ref), u232 (copy), v (copy)
            task.spawn(showCharacter, u232, v);
        end));
    end;

    for _, v in not v242 and {} or v242:GetChildren() do
        if v and v:IsA("ValueBase") then
            table.insert(u232.Connections, v.Changed:Connect(u243));
        end;
    end;

    if v242 then
        table.insert(u232.Connections, v242.ChildAdded:Connect(function(p246: userdata) -- Line: 1204
            -- upvalues: u232 (copy), u243 (copy), showCharacter (ref)
            local v247 = u232;
            local v248 = u243;

            if p246 and p246:IsA("ValueBase") then
                table.insert(v247.Connections, p246.Changed:Connect(v248));
            end;

            task.spawn(showCharacter, u232, "Killer");
            task.spawn(showCharacter, u232, "Survivor");
        end));
    end;
end;

function u11.GetBackgroundImage(p249: table, p250: userdata) -- Line: 1218
    -- upvalues: DataHandler (copy), script_Showcase (copy), script_MapUnlocks (copy), Color3_fromRGB_ret (copy), getMapImages (copy)
    local v251 = DataHandler:Get(p250, 0);

    if v251 then
        v251 = v251:FindFirstChild("Profile");
    end;

    if v251 then
        v251 = v251:FindFirstChild("Background");
    end;

    local v252 = not (v251 and v251:IsA("StringValue")) and "" or v251.Value;

    if v252 ~= "" and v252 ~= "Lobby" then
        local v253;

        if v252 == "" or (v252 == "Lobby" or script_Showcase.DevBackgrounds[v252] ~= nil) then
            v253 = false;
        else
            v253 = not script_MapUnlocks:IsUnlocked(p250, v252);
        end;

        if not v253 then
            local v254 = script_Showcase.DevBackgrounds[v252];

            if v254 then
                return v254, Color3_fromRGB_ret;
            end;

            return getMapImages()[v252] or "rbxassetid://108091950415463", Color3.new(1, 1, 1);
        end;
    end;

    return "rbxassetid://108091950415463", Color3.new(1, 1, 1);
end;

function u11.GetRender(p255: table, p256: userdata, p257: string) -- Line: 1236
    -- upvalues: Actors (copy), getFolders (copy)
    local EquippedActorInfo, v258 = Actors:GetEquippedActorInfo(p256, p257);

    if workspace:GetAttribute("ForcedServerGamemode") == "Randomizer" or EquippedActorInfo == "Randomized" then
        return "rbxassetid://13373279056";
    end;

    local v259, v260 = getFolders(p257, tostring(EquippedActorInfo or ""), (tostring(v258 or "")));

    if not v259 then
        return "rbxassetid://13373279056";
    end;

    if v259 then
        v259 = v259:FindFirstChild("Config");
    end;

    local v261;

    if v259 and v259:IsA("ModuleScript") then
        local v262;
        v262, v261 = pcall(require, v259);

        if not v262 or typeof(v261) ~= "table" then
            v261 = nil;
        end;
    else
        v261 = nil;
    end;

    if v260 then
        v260 = v260:FindFirstChild("Config");
    end;

    local v263;

    if v260 and v260:IsA("ModuleScript") then
        local v264;
        v264, v263 = pcall(require, v260);

        if not v264 or typeof(v263) ~= "table" then
            v263 = nil;
        end;
    else
        v263 = nil;
    end;

    return tostring(v263 and v263.RenderImage or (v261 and v261.RenderImage or "rbxassetid://13373279056"));
end;

function u11.GetCharacterName(p265: table, p266: userdata, p267: string) -- Line: 1248
    -- upvalues: Actors (copy), getFolders (copy)
    local EquippedActorInfo, v268 = Actors:GetEquippedActorInfo(p266, p267);

    if workspace:GetAttribute("ForcedServerGamemode") == "Randomizer" or EquippedActorInfo == "Randomized" then
        return nil, nil;
    end;

    local v269, v270 = getFolders(p267, tostring(EquippedActorInfo or ""), (tostring(v268 or "")));

    if not v269 then
        return nil, nil;
    end;

    local v271;

    if v269 then
        v271 = v269:FindFirstChild("Config");
    else
        v271 = v269;
    end;

    local v272;

    if v271 and v271:IsA("ModuleScript") then
        local v273;
        v273, v272 = pcall(require, v271);

        if not v273 or typeof(v272) ~= "table" then
            v272 = nil;
        end;
    else
        v272 = nil;
    end;

    local v274;

    if v270 then
        v274 = v270:FindFirstChild("Config");
    else
        v274 = v270;
    end;

    local v275;

    if v274 and v274:IsA("ModuleScript") then
        local v276;
        v276, v275 = pcall(require, v274);

        if not v276 or typeof(v275) ~= "table" then
            v275 = nil;
        end;
    else
        v275 = nil;
    end;

    local v277 = tostring(v272 and v272.DisplayName or v269.Name);

    if v270 then
        return v277, tostring(v275 and v275.DisplayName or v270.Name);
    end;

    return v277, nil;
end;

function u11.ShowTooltip(p278: table, p279: string?, p280) -- Line: 1266
    -- upvalues: u5 (ref), u4 (ref), LocalPlayer (copy), UserInputService (copy), RunService (copy)
    if u5 then
        u5:Disconnect();
        u5 = nil;
    end;

    if not p279 then
        if u4 then
            u4.Enabled = false;
        end;

        return;
    end;

    if not (u4 and u4.Parent) then
        u4 = script.Tooltip:Clone();
        u4.Parent = LocalPlayer.PlayerGui;
    end;

    local TooltipLabel = u4.TooltipLabel;
    TooltipLabel.Text = p279;
    TooltipLabel.TextColor3 = p280 or Color3.new(1, 1, 1);

    local function follow() -- Line: 1287
        -- upvalues: UserInputService (ref), TooltipLabel (copy)
        local MouseLocation = UserInputService:GetMouseLocation();
        TooltipLabel.Position = UDim2.fromOffset(MouseLocation.X, MouseLocation.Y + 24);
    end;

    local MouseLocation = UserInputService:GetMouseLocation();
    TooltipLabel.Position = UDim2.fromOffset(MouseLocation.X, MouseLocation.Y + 24);
    u4.Enabled = true;
    u5 = RunService.RenderStepped:Connect(follow);
end;

local function setCurrent(p281: table?) -- Line: 1298
    -- upvalues: u3 (ref), u11 (copy)
    u3 = p281;

    if u11.Changed then
        local v282;

        if p281 then
            v282 = p281.Player;
        else
            v282 = nil;
        end;

        u11.Changed(v282);
    end;
end;

local function getSidebar() -- Line: 1307
    -- upvalues: ReplicatedStorage (copy)
    local success, result = pcall(require, ReplicatedStorage.Systems.Player.UI.SidebarHandler);

    if success then
        return result;
    end;

    return nil;
end;

function u11.Toggle(p283: table, u284: userdata, p285: userdata) -- Line: 1314
    -- upvalues: u3 (ref), u11 (copy), getTemplate (copy), LocalPlayer (copy), startSidePanel (copy), Rows (copy), showPlayer (copy), startButtons (copy), showShowcase (copy), startSlots (copy), startWatching (copy), animate (copy), ReplicatedStorage (copy), UserInputService (copy), GuiService (copy), getShift (copy), cleanUp (copy), Players (copy), showCharacter (copy)
    if u3 and u3.Player == u284 then
        u11:Close();

        return;
    end;

    if u3 then
        u11:Close();
    end;

    local v286 = getTemplate();
    local u287 = {
        Closing = false,
        Gone = false,
        Tween = nil,
        RefreshStats = nil,
        CloseSide = nil,
        Picks = nil,
        Player = u284,
        Template = v286,
        Gui = v286:Clone(),
        Connections = {},
        Shown = {}
    };
    u3 = u287;

    if u11.Changed then
        local v288;

        if u287 then
            v288 = u287.Player;
        else
            v288 = nil;
        end;

        u11.Changed(v288);
    end;

    u287.Gui.Name = u284.Name;
    u287.Gui.ZIndex = 3;
    local v289 = u284 == LocalPlayer;
    local v290;

    if v289 then
        v290 = startSidePanel(u287);
    else
        v290 = nil;
    end;

    u287.Gui.SideFrame.Visible = false;
    Rows.hoverAll(u287.Gui);
    Rows.scaleSlices(u287.Gui, 733);
    showPlayer(u287);
    local BackgroundImage = u287.Gui.BodyFrame.ProfileFrame.BackgroundImage;
    task.spawn(function() -- Line: 568
        -- upvalues: u11 (ref), u287 (copy), BackgroundImage (copy)
        local BackgroundImage2, v291 = u11:GetBackgroundImage(u287.Player);

        if not u287.Gone then
            BackgroundImage.Image = BackgroundImage2;
            BackgroundImage.ImageColor3 = v291;
        end;
    end);
    startButtons(u287, v289, v290);
    showShowcase(u287);
    startSlots(u287, v290);
    startWatching(u287);
    u287.Gui.Parent = p285;
    u287.Tween = animate(u287, true);
    local success, result = pcall(require, ReplicatedStorage.Systems.Player.UI.SidebarHandler);

    if not success then
        result = nil;
    end;

    for _, v in not result and {} or result.SidebarMenus do
        if v.Menu.Visible then
            v:ToggleMenu(false, true);
        end;

        local Connections = u287.Connections;
        local v293 = v.Toggled:Connect(function(p292: boolean) -- Line: 1364
            -- upvalues: u3 (ref), u287 (copy), u11 (ref)
            if p292 and u3 == u287 then
                u11:Close();
            end;
        end);
        table.insert(Connections, v293);
    end;

    if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
        task.defer(function() -- Line: 1373
            -- upvalues: u287 (copy), GuiService (ref), Rows (ref)
            if not u287.Gone then
                GuiService.SelectedObject = Rows.firstShown(u287.Gui);
            end;
        end);
    end;

    table.insert(u287.Connections, UserInputService.InputBegan:Connect(function(p294: userdata) -- Line: 1379
        -- upvalues: u3 (ref), u287 (copy), u11 (ref)
        if p294.KeyCode ~= Enum.KeyCode.ButtonB or u3 ~= u287 then
            return;
        end;

        if not (u287.CloseSide and u287.CloseSide()) then
            u11:Close();
        end;
    end));

    local function u296() -- Line: 1389
        -- upvalues: u287 (copy), getShift (ref)
        if not (u287.Closing or u287.Tween and u287.Tween.PlaybackState == Enum.PlaybackState.Playing) then
            local v295 = u287;
            u287.Gui.Position = v295.Template.Position - UDim2.fromScale(getShift(v295), 0);
        end;
    end;

    local Connections = u287.Connections;
    local PropertyChangedSignal = p285:GetPropertyChangedSignal("AbsoluteSize");
    table.insert(Connections, PropertyChangedSignal:Connect(u296));
    table.insert(u287.Connections, u287.Gui.ChildAdded:Connect(function(p297: userdata) -- Line: 1396
        -- upvalues: u287 (copy), u296 (copy), getShift (ref)
        if p297:IsA("UIScale") then
            local Connections2 = u287.Connections;
            local PropertyChangedSignal2 = p297:GetPropertyChangedSignal("Scale");
            table.insert(Connections2, PropertyChangedSignal2:Connect(u296));

            if not (u287.Closing or u287.Tween and u287.Tween.PlaybackState == Enum.PlaybackState.Playing) then
                local v298 = u287;
                u287.Gui.Position = v298.Template.Position - UDim2.fromScale(getShift(v298), 0);
            end;
        end;
    end));
    local v299 = u287.Gui:FindFirstChildOfClass("UIScale");

    if v299 then
        local Connections2 = u287.Connections;
        local PropertyChangedSignal2 = v299:GetPropertyChangedSignal("Scale");
        table.insert(Connections2, PropertyChangedSignal2:Connect(u296));
    end;

    table.insert(u287.Connections, u287.Gui.Destroying:Connect(function() -- Line: 1408
        -- upvalues: u3 (ref), u287 (copy), u11 (ref), cleanUp (ref)
        if u3 == u287 then
            u3 = nil;

            if u11.Changed then
                u11.Changed(nil);
            end;
        end;

        if not u287.Gone then
            task.defer(cleanUp, u287);
        end;
    end));
    table.insert(u287.Connections, Players.PlayerRemoving:Connect(function(p300: userdata) -- Line: 1416
        -- upvalues: u284 (copy), u3 (ref), u287 (copy), u11 (ref)
        if p300 == u284 and u3 == u287 then
            u11:Close();
        end;
    end));
    task.spawn(showCharacter, u287, "Killer");
    task.spawn(showCharacter, u287, "Survivor");
end;

function u11.Close(p301) -- Line: 1429
    -- upvalues: u3 (ref), u11 (copy), animate (copy), cleanUp (copy)
    local u302 = u3;

    if not u302 or u302.Closing then
        return;
    end;

    u302.Closing = true;
    u3 = nil;

    if u11.Changed then
        u11.Changed(nil);
    end;

    u11:ShowTooltip();

    if u302.Tween then
        u302.Tween:Cancel();
    end;

    u302.Tween = animate(u302, false, function() -- Line: 1441
        -- upvalues: cleanUp (ref), u302 (copy)
        cleanUp(u302);
    end);
end;

if RunService:IsClient() then
    LocalPlayer.CharacterAdded:Connect(function() -- Line: 1449
        -- upvalues: u11 (copy)
        u11:Close();
    end);
    task.spawn(function() -- Line: 1453
        -- upvalues: DataHandler (copy), LocalPlayer (copy), u3 (ref), getTemplate (copy), u11 (copy)
        local v303 = DataHandler:Get(LocalPlayer);

        if v303 then
            v303 = v303:FindFirstChild("Settings");
        end;

        if v303 then
            v303 = v303:FindFirstChild("PlayerInfoLayout", true);
        end;

        if not (v303 and v303:IsA("ValueBase")) then
            return;
        end;

        v303.Changed:Connect(function() -- Line: 1461
            -- upvalues: u3 (ref), getTemplate (ref), u11 (ref)
            local v304 = u3;

            if not (v304 and (not v304.Closing and getTemplate() ~= v304.Template)) then
                return;
            end;

            local Parent = v304.Gui.Parent;
            u11:Close();

            if Parent then
                u11:Toggle(v304.Player, Parent);
            end;
        end);
    end);
end;

return u11;