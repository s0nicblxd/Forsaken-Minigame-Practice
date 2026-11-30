-- Decompiled with Potassium's decompiler.

local GuiService = game:GetService("GuiService");
local Players = game:GetService("Players");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local SocialService = game:GetService("SocialService");
local StarterGui = game:GetService("StarterGui");
local TweenService = game:GetService("TweenService");
local UserInputService = game:GetService("UserInputService");
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local Network = require(ReplicatedStorage.Modules.Network);
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local Util = require(ReplicatedStorage.Modules.Util);
local u1;

if RunService:IsClient() then
    u1 = require(ReplicatedStorage.Systems.Player.UI.Menus.Settings.Rows);
else
    u1 = nil;
end;

local u2;

if RunService:IsClient() then
    u2 = require(script.Profile);
else
    u2 = nil;
end;

local u3;

if RunService:IsClient() then
    u3 = require(ReplicatedStorage.Modules.Actors);
else
    u3 = nil;
end;

local LocalPlayer = Players.LocalPlayer;
local TweenInfo_new_ret = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);
local TweenInfo_new_ret2 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
local u4 = {
    Killer = {
        Slasher = 87504632097225,
        ["!Stalker (mike)"] = 128172817730491,
        c00lkidd = 130062734332244,
        ["1x1x1x1"] = 100956958678807,
        Noli = 106457863413902,
        Sixer = 103938869095564,
        Azure = 98011304824310,
        Nosferatu = 111353380999040,
        JohnDoe = 101096801995181
    },
    Survivor = {
        Guest1337 = 96896910293227,
        Elliot = 135648588254517,
        TwoTime = 134531600799622,
        Builderman = 100461756682264,
        Dusekkar = 112807791886657,
        Taph = 128989793760443,
        Veeronica = 92373362162745,
        JaneDoe = 118325453740778,
        Chance = 109514949368366,
        Helperbot = 114505422489515,
        ["007n7"] = 138804448418166,
        Shedletsky = 100012493301311,
        Noob = 87924120329684
    }
};
local u5 = false;
local u6 = { {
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
        Class = "UIStroke",
        Property = "Transparency"
    } };
local u7 = {};
local u8 = {};
local u9 = nil;
local u10 = {
    Anchor = Vector2.zero,
    Position = UDim2.new()
};
local u11 = {
    Top = 0,
    Gap = 0,
    Row = 0
};
local u12 = true;
local u13 = 0;
local u14 = nil;
local u15 = nil;
local u16 = {
    ListEnabled = true,
    PlayerList = nil,
    DisplayedStats = { "Money", "Kills" }
};

local function addSounds(p17: userdata) -- Line: 130
    -- upvalues: Sounds (copy)
    if not p17:IsA("GuiButton") then
        return;
    end;

    p17.MouseEnter:Connect(function() -- Line: 135
        -- upvalues: Sounds (ref)
        Sounds:Play("hover");
    end);
    p17.MouseLeave:Connect(function() -- Line: 138
        -- upvalues: Sounds (ref)
        Sounds:Play("hoverEnd");
    end);
    p17.MouseButton1Click:Connect(function() -- Line: 141
        -- upvalues: Sounds (ref)
        Sounds:Play("select");
    end);
end;

local function watch(p18: table, p19: userdata?, p20: (...any) -> ...any) -- Line: 148
    if p19 and p19:IsA("ValueBase") then
        table.insert(p18.Connections, p19.Changed:Connect(p20));
    end;
end;

local function getFades(p21: table) -- Line: 156
    -- upvalues: u6 (copy)
    local u22 = {};

    local function add(p23: userdata) -- Line: 158
        -- upvalues: u6 (ref), u22 (copy)
        for _, v in u6 do
            if p23:IsA(v.Class) then
                table.insert(u22, {
                    Item = p23,
                    Property = v.Property,
                    Base = p23[v.Property]
                });
            end;
        end;
    end;

    for _, v in p21 do
        add(v);

        for _, descendant in v:GetDescendants() do
            add(descendant);
        end;
    end;

    return u22;
end;

local function setFade(p24: table, p25: number) -- Line: 177
    for _, v in p24 do
        if v.Item.Parent then
            v.Item[v.Property] = v.Base + (1 - v.Base) * p25;
        end;
    end;
end;

local function fadeCards(u26: table, u27: boolean) -- Line: 187
    -- upvalues: u15 (ref), setFade (copy), getFades (copy), TweenService (copy), TweenInfo_new_ret (copy), u7 (copy)
    if u15 then
        u15.Tween:Cancel();
        setFade(u15.Fades, 0);
    end;

    for _, v in u26 do
        v.Visible = true;
    end;

    local u28 = getFades(u26);
    local NumberValue = Instance.new("NumberValue");

    local function slide(p29: number) -- Line: 199
        -- upvalues: u26 (copy)
        for _, v in u26 do
            local Position = v.Position;
            v.Position = UDim2.new(Position.X.Scale, Position.X.Offset, Position.Y.Scale, p29 * -10);
        end;
    end;

    NumberValue.Value = u27 and 1 or 0;
    setFade(u28, NumberValue.Value);
    slide(NumberValue.Value);
    NumberValue.Changed:Connect(function(p30: number) -- Line: 208
        -- upvalues: setFade (ref), u28 (copy), slide (copy)
        setFade(u28, p30);
        slide(p30);
    end);
    local v31 = TweenService:Create(NumberValue, TweenInfo_new_ret, {
        Value = u27 and 0 or 1
    });
    u15 = {
        Fades = u28,
        Tween = v31
    };
    v31.Completed:Once(function(p32) -- Line: 215
        -- upvalues: NumberValue (copy), u15 (ref), u27 (copy), u26 (copy), setFade (ref), u28 (copy), u7 (ref)
        NumberValue:Destroy();

        if p32 ~= Enum.PlaybackState.Completed then
            return;
        end;

        u15 = nil;

        if not u27 then
            for _, v in u26 do
                v.Visible = false;
                v.Position = UDim2.new(v.Position.X.Scale, v.Position.X.Offset, v.Position.Y.Scale, 0);
            end;

            setFade(u28, 0);
        end;

        for _, v in u7 do
            v.Paint();
        end;
    end);
    v31:Play();
end;

local function showName(p33: table) -- Line: 242
    -- upvalues: u8 (copy)
    local Name = p33.Name;
    local v34;

    if u8[p33.Player] then
        v34 = `{p33.Player.DisplayName} <stroke transparency="1"><font color="rgb(184,37,0)">[AFK]</font></stroke>`;
    else
        v34 = p33.Player.DisplayName;
    end;

    Name.Text = v34;
end;

local function showStat(p35: table, p36: userdata) -- Line: 248
    -- upvalues: Util (copy), LocalPlayer (copy)
    local statName = p36.Name == "TotalKills" and "Kills" or p36.Name;
    local v37 = p35.Stats[statName];

    if not (v37 and p36:IsA("ValueBase")) then
        return;
    end;

    local Value = p36.Value;
    local v38;

    if typeof(Value) == "number" then
        v38 = tostring(Util:ConvertToAbbreviation(Value));
    else
        v38 = tostring(Value);
    end;

    if p36.Name == "Money" then
        v38 = `${v38}`;
    end;

    v37.Text = v38;

    if statName == "Kills" and (p35.Player ~= LocalPlayer and typeof(Value) == "number") then
        p35.Gui.LayoutOrder = p35.Order - math.floor(Value) * 1000;
    end;
end;

local function showCharacters(p39: table) -- Line: 265
    -- upvalues: u2 (copy), u5 (ref), u3 (copy), u4 (copy)
    if p39.Gone or not u2 then
        return;
    end;

    for _, v in { "Killer", "Survivor" } do
        local Render = u2:GetRender(p39.Player, v);

        if u5 and workspace:GetAttribute("ForcedServerGamemode") ~= "Randomizer" then
            local v40 = u3:GetEquippedActorInfo(p39.Player, v) or "";
            local v41 = tostring(v40);
            local v42 = u4[v];
            local v43 = v42[v41] or v42[string.gsub(v41, "Masked$", "")];

            if v43 then
                Render = `rbxassetid://{v43}`;
            end;
        end;

        p39[v].Image = Render;
    end;
end;

local function showBanner(p44: table) -- Line: 286
    -- upvalues: u2 (copy)
    if not u2 then
        return;
    end;

    local BackgroundImage, v45 = u2:GetBackgroundImage(p44.Player);

    if not p44.Gone then
        p44.Banner.Image = BackgroundImage;
        p44.Banner.ImageColor3 = v45;
    end;
end;

local function startWatching(u46: table) -- Line: 300
    -- upvalues: showStat (copy), DataHandler (copy), showCharacters (copy), showBanner (copy), u2 (copy)
    local Player = u46.Player;
    local success, result = pcall(DataHandler.Get, DataHandler, Player, 15);

    if u46.Gone or not (success and result) then
        return;
    end;

    local stats = result:FindFirstChild("Stats");
    for _, entry in {{"Currency", "Money"}, {"General", "TotalKills"}} do
        local folder = stats and stats:FindFirstChild(entry[1]);
        local value = folder and folder:FindFirstChild(entry[2]);
        if value and value:IsA("ValueBase") then
            showStat(u46, value);
            table.insert(u46.Connections, value.Changed:Connect(function() showStat(u46, value); end));
        end;
    end;
    local Equipped = result:FindFirstChild("Equipped");
    local v52;

    if Equipped then
        v52 = Equipped:FindFirstChild("Skins");
    else
        v52 = Equipped;
    end;

    local Profile = result:FindFirstChild("Profile");

    local function u53() -- Line: 333
        -- upvalues: showCharacters (ref), u46 (copy)
        showCharacters(u46);
    end;

    local v54;

    if Equipped then
        v54 = Equipped:FindFirstChild("Killer");
    else
        v54 = Equipped;
    end;

    if v54 and v54:IsA("ValueBase") then
        table.insert(u46.Connections, v54.Changed:Connect(u53));
    end;

    if Equipped then
        Equipped = Equipped:FindFirstChild("Survivor");
    end;

    if Equipped and Equipped:IsA("ValueBase") then
        table.insert(u46.Connections, Equipped.Changed:Connect(u53));
    end;

    if Profile then
        Profile = Profile:FindFirstChild("Background");
    end;

    local function v55() -- Line: 338
        -- upvalues: showBanner (ref), u46 (copy)
        task.spawn(showBanner, u46);
    end;

    if Profile and Profile:IsA("ValueBase") then
        table.insert(u46.Connections, Profile.Changed:Connect(v55));
    end;

    for _, v in not v52 and {} or v52:GetChildren() do
        if v and v:IsA("ValueBase") then
            table.insert(u46.Connections, v.Changed:Connect(u53));
        end;
    end;

    if v52 then
        table.insert(u46.Connections, v52.ChildAdded:Connect(function(p56: userdata) -- Line: 347
            -- upvalues: u46 (copy), u53 (copy), showCharacters (ref)
            local v57 = u46;
            local v58 = u53;

            if p56 and p56:IsA("ValueBase") then
                table.insert(v57.Connections, p56.Changed:Connect(v58));
            end;

            showCharacters(u46);
        end));
    end;

    showCharacters(u46);

    if not u2 then
        return;
    end;

    local BackgroundImage, v59 = u2:GetBackgroundImage(u46.Player);

    if not u46.Gone then
        u46.Banner.Image = BackgroundImage;
        u46.Banner.ImageColor3 = v59;
    end;
end;

local function makeCard(u60: userdata, p61: userdata, p62: any, p63: table, p64: number) -- Line: 359
    -- upvalues: u8 (copy), u14 (ref), TweenService (copy), TweenInfo_new_ret2 (copy), u2 (copy), u16 (copy), startWatching (copy)
    local u65 = {
        Gone = false,
        Player = u60,
        Gui = p61,
        Name = p62.TextFrame:FindFirstChild("DisplayNameLabel", true),
        Stats = p63,
        Killer = p62.CharactersFrame.KillerFrame.KillerImage,
        Survivor = p62.CharactersFrame.SurvivorFrame.SurvivorImage,
        Banner = p62.BannerImage,
        Connections = {},
        Order = p64,

        Paint = function() -- Line: 371, Name: Paint
        end
    };
    p62.AvatarImage.Image = `rbxthumb://type=AvatarHeadShot&id={u60.UserId}&w=150&h=150`;
    local UsernameLabel = p62.TextFrame:FindFirstChild("UsernameLabel");

    if UsernameLabel then
        UsernameLabel.Text = `@{u60.Name}`;
    end;

    u65.Killer.Image = "";
    u65.Survivor.Image = "";
    u65.Banner.Image = "";

    for _, v in p63 do
        v.Text = "?";
    end;

    local Name = u65.Name;
    local v66;

    if u8[u65.Player] then
        v66 = `{u65.Player.DisplayName} <stroke transparency="1"><font color="rgb(184,37,0)">[AFK]</font></stroke>`;
    else
        v66 = u65.Player.DisplayName;
    end;

    Name.Text = v66;
    local u67 = { p62.ShadeFrame, p62.RightShadeFrame };
    local u68 = { p62.ShadeFrame.BackgroundTransparency, p62.RightShadeFrame.BackgroundTransparency };
    local UIScale = Instance.new("UIScale");
    UIScale.Parent = p62;
    local u69 = false;

    function u65.Paint() -- Line: 394
        -- upvalues: u69 (ref), u14 (ref), u60 (copy), TweenService (ref), UIScale (copy), TweenInfo_new_ret2 (ref), u67 (copy), u68 (copy)
        local v70 = u69 or u14 == u60;
        TweenService:Create(UIScale, TweenInfo_new_ret2, {
            Scale = v70 and 1.025 or 1
        }):Play();

        for i, v in u67 do
            local v71 = u68[i];
            local v72 = {};

            if v70 then
                v71 = 1 - (1 - v71) * 0.6;
            end;

            v72.BackgroundTransparency = v71;
            TweenService:Create(v, TweenInfo_new_ret2, v72):Play();
        end;
    end;

    local function setHover(p73: boolean) -- Line: 402
        -- upvalues: u69 (ref), u65 (copy)
        u69 = p73;
        u65.Paint();
    end;

    table.insert(u65.Connections, p61.MouseEnter:Connect(function() -- Line: 406
        -- upvalues: u69 (ref), u65 (copy)
        u69 = true;
        u65.Paint();
    end));
    table.insert(u65.Connections, p61.SelectionGained:Connect(function() -- Line: 409
        -- upvalues: u69 (ref), u65 (copy)
        u69 = true;
        u65.Paint();
    end));
    table.insert(u65.Connections, p61.MouseLeave:Connect(function() -- Line: 412
        -- upvalues: u69 (ref), u65 (copy)
        u69 = false;
        u65.Paint();
    end));
    table.insert(u65.Connections, p61.SelectionLost:Connect(function() -- Line: 415
        -- upvalues: u69 (ref), u65 (copy)
        u69 = false;
        u65.Paint();
    end));

    for _, v in { "Killer", "Survivor" } do
        local v74 = p62.CharactersFrame[`{v}Frame`];
        table.insert(u65.Connections, v74.MouseEnter:Connect(function() -- Line: 422
            -- upvalues: u2 (ref), u60 (copy), v (copy)
            if u2 then
                u2:ShowTooltip(u2:GetCharacterName(u60, v) or "???");
            end;
        end));
        table.insert(u65.Connections, v74.MouseLeave:Connect(function() -- Line: 427
            -- upvalues: u2 (ref)
            if u2 then
                u2:ShowTooltip();
            end;
        end));
    end;

    table.insert(u65.Connections, p61.MouseButton1Click:Connect(function() -- Line: 434
        -- upvalues: u16 (ref), u60 (copy)
        u16:ShowPlayerStats(u60);
    end));
    task.spawn(startWatching, u65);

    return u65;
end;

local function dropCard(p75: table) -- Line: 442
    -- upvalues: u2 (copy)
    p75.Gone = true;

    if u2 then
        u2:ShowTooltip();
    end;

    for _, v in p75.Connections do
        v:Disconnect();
    end;

    table.clear(p75.Connections);
end;

local function makeRow(p76: userdata, p77: userdata) -- Line: 455
    -- upvalues: u9 (ref), u13 (ref), makeCard (copy)
    local v78 = u9:Clone();
    local RowFrame = v78.HolderFrame.RowFrame;
    v78.Name = tostring(p76.UserId);
    local v79 = u13;
    v78.LayoutOrder = v79;
    u13 = u13 + 1;
    local MaliceLabel = RowFrame.MaliceLabel;
    local CharactersFrame = RowFrame.CharactersFrame;
    local Position = CharactersFrame.Position;

    local function fitMalice() -- Line: 467
        -- upvalues: RowFrame (copy), MaliceLabel (copy), CharactersFrame (copy), Position (copy)
        local X = RowFrame.AbsoluteSize.X;

        if X <= 0 then
            return;
        end;

        CharactersFrame.Position = UDim2.new(math.min(Position.X.Scale, MaliceLabel.Position.X.Scale - MaliceLabel.TextBounds.X / X - 0.015 - CharactersFrame.Size.X.Scale), 0, Position.Y.Scale, Position.Y.Offset);
    end;

    MaliceLabel:GetPropertyChangedSignal("TextBounds"):Connect(fitMalice);
    RowFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitMalice);
    local v80 = makeCard(p76, v78, RowFrame, {
        Kills = MaliceLabel
    }, v79);
    v78.Parent = p77;

    return v80;
end;

local function fitList() -- Line: 486
    -- upvalues: u16 (copy), u7 (copy), LocalPlayer (copy), Players (copy), u11 (ref)
    local PlayerList = u16.PlayerList;

    if not PlayerList then
        return;
    end;

    local v81 = 0;
    local v82 = 0;

    for _, v in u7 do
        v81 = v81 + 1;

        if v.Player ~= LocalPlayer then
            v82 = v82 + 1;
        end;
    end;

    PlayerList.HeaderFrame.HeaderLabel.Text = `Player List ({v81}/{Players.MaxPlayers})`;
    local math_min_ret = math.min(v82, 4);

    for _, v in u7 do
        if v.Player ~= LocalPlayer then
            v.Gui.Size = UDim2.fromScale(1, 1 / math_min_ret);
        end;
    end;

    local v83 = math_min_ret * u11.Row;
    PlayerList.ScrollingFrame.Size = UDim2.fromScale(1, v83);
    PlayerList.InviteButton.Position = UDim2.fromScale(PlayerList.InviteButton.AnchorPoint.X, u11.Top + v83 + (v82 <= 0 and 0 or u11.Gap));
end;

function u16.GetPlayerListUI(p84) -- Line: 519
    -- upvalues: u16 (copy)
    while not u16.PlayerList do
        task.wait();
    end;

    return u16.PlayerList;
end;

function u16.TogglePlayerList(p85: table, p86: boolean, p87: boolean?) -- Line: 529
    -- upvalues: u16 (copy), Sounds (copy), u12 (ref), TweenService (copy), TweenInfo_new_ret (copy), u10 (ref), fadeCards (copy)
    if p87 then
        u16.ListEnabled = p86;
    elseif not u16.ListEnabled then
        return;
    end;

    if not p87 then
        Sounds:Play("switch");
    end;

    local PlayerListUI = u16:GetPlayerListUI();
    local v88 = { PlayerListUI.LocalPlayerButton, PlayerListUI.ScrollingFrame, PlayerListUI.InviteButton };
    local v89 = u12;
    u12 = p86;

    if p86 then
        PlayerListUI.Visible = true;
        TweenService:Create(PlayerListUI, TweenInfo_new_ret, {
            AnchorPoint = u10.Anchor,
            Position = u10.Position
        }):Play();

        if not v89 then
            fadeCards(v88, true);
        end;
    elseif p87 then
        local v90 = TweenService:Create(PlayerListUI, TweenInfo_new_ret, {
            AnchorPoint = Vector2.zero,
            Position = UDim2.new(1, 0, u10.Position.Y.Scale, u10.Position.Y.Offset)
        });
        v90.Completed:Once(function(p91) -- Line: 553
            -- upvalues: u16 (ref), PlayerListUI (copy)
            if p91 == Enum.PlaybackState.Completed and not u16.ListEnabled then
                PlayerListUI.Visible = false;
            end;
        end);
        v90:Play();
    else
        fadeCards(v88, false);
    end;

    TweenService:Create(PlayerListUI.HeaderFrame.CollapseButton.ChevronIcon, TweenInfo_new_ret, {
        Rotation = p86 and 0 or -90
    }):Play();
end;

function u16.ShowPlayerStats(p92: table, p93: userdata) -- Line: 568
    -- upvalues: u2 (copy), LocalPlayer (copy)
    if u2 then
        u2:ShowTooltip();
        u2:Toggle(p93, LocalPlayer.PlayerGui.MainUI);
    end;
end;

function u16.IsPlayerHidden(p94: table, p95: userdata) -- Line: 578
    -- upvalues: LocalPlayer (copy)
    local v96;

    if p95 == LocalPlayer then
        v96 = false;
    else
        v96 = p95:GetAttribute("HideYourself") == true;
    end;

    return v96;
end;

function u16.CreatePlayerInList(p97: table, p98: userdata) -- Line: 584
    -- upvalues: u7 (copy), u16 (copy), LocalPlayer (copy), makeCard (copy), fitList (copy), makeRow (copy)
    if not (p98 and (p98.Parent and not u7[p98.UserId])) then
        return;
    end;

    if u16:IsPlayerHidden(p98) then
        return;
    end;

    local PlayerListUI = u16:GetPlayerListUI();

    if not p98.Parent or u7[p98.UserId] then
        return;
    end;

    if p98 ~= LocalPlayer then
        u7[p98.UserId] = makeRow(p98, PlayerListUI.ScrollingFrame);
        fitList();

        return;
    end;

    local LocalPlayerButton = PlayerListUI.LocalPlayerButton;
    u7[p98.UserId] = makeCard(p98, LocalPlayerButton, LocalPlayerButton, {
        Money = LocalPlayerButton.StatsFrame.MoneyFrame.AmountLabel,
        Kills = LocalPlayerButton.StatsFrame.MaliceFrame.AmountLabel
    }, 0);
    fitList();
end;

function u16.UpdateAFKStatus(p99: table, p100: userdata, p101: boolean) -- Line: 612
    -- upvalues: u8 (copy), u7 (copy)
    u8[p100] = p101 and true or nil;
    local v102 = u7[p100.UserId];

    if v102 then
        local Name = v102.Name;
        local v103;

        if u8[v102.Player] then
            v103 = `{v102.Player.DisplayName} <stroke transparency="1"><font color="rgb(184,37,0)">[AFK]</font></stroke>`;
        else
            v103 = v102.Player.DisplayName;
        end;

        Name.Text = v103;
    end;
end;

function u16.RemovePlayerFromList(p104: table, p105: userdata) -- Line: 621
    -- upvalues: u8 (copy), u7 (copy), dropCard (copy), LocalPlayer (copy), fitList (copy)
    u8[p105] = nil;
    local v106 = u7[p105.UserId];
    u7[p105.UserId] = nil;

    if not v106 then
        return;
    end;

    dropCard(v106);

    if p105 ~= LocalPlayer then
        v106.Gui:Destroy();
        fitList();
    end;
end;

function u16.Start(p107) -- Line: 637
    -- upvalues: RunService (copy), u16 (copy), u7 (copy), dropCard (copy), u15 (ref), u5 (ref), u9 (ref), u1 (copy), UserInputService (copy), u10 (ref), GuiService (copy), u12 (ref), u11 (ref), addSounds (copy), LocalPlayer (copy), fitList (copy), TweenService (copy), TweenInfo_new_ret2 (copy), SocialService (copy), Players (copy), u2 (copy), u14 (ref), Network (copy), Util (copy), u8 (copy), DataHandler (copy), StarterGui (copy)
    if RunService:IsServer() then
        return;
    end;

    local ExperienceInviteOptions = Instance.new("ExperienceInviteOptions");
    ExperienceInviteOptions.PromptMessage = "Invite your friends to play.";
    local u108 = 0;
    local u109 = nil;
    local u110 = nil;

    local function getTemplate() -- Line: 649
        -- upvalues: u109 (ref)
        local PlayerListFrame_Minimalist = script:FindFirstChild("PlayerListFrame_Minimalist");

        if PlayerListFrame_Minimalist and (u109 and u109.Value == "Minimalist") then
            return PlayerListFrame_Minimalist;
        end;

        return script.PlayerListFrame;
    end;

    local function build() -- Line: 657
        -- upvalues: u16 (ref), u7 (ref), dropCard (ref), u15 (ref), u109 (ref), u110 (ref), u5 (ref), u9 (ref), u1 (ref), UserInputService (ref), u10 (ref), GuiService (ref), u12 (ref), u11 (ref), addSounds (ref), LocalPlayer (ref), fitList (ref), TweenService (ref), TweenInfo_new_ret2 (ref), SocialService (ref), ExperienceInviteOptions (copy), u108 (ref), Players (ref)
        local PlayerList = u16.PlayerList;

        if PlayerList then
            for i, v in u7 do
                dropCard(v);
                u7[i] = nil;
            end;

            if u15 then
                u15.Tween:Cancel();
                u15 = nil;
            end;

            u16.PlayerList = nil;
            PlayerList:Destroy();
        end;

        local PlayerListFrame_Minimalist = script:FindFirstChild("PlayerListFrame_Minimalist");

        if not (PlayerListFrame_Minimalist and (u109 and u109.Value == "Minimalist")) then
            PlayerListFrame_Minimalist = script.PlayerListFrame;
        end;

        u110 = PlayerListFrame_Minimalist;
        u5 = PlayerListFrame_Minimalist.Name == "PlayerListFrame_Minimalist";
        local v111 = PlayerListFrame_Minimalist:Clone();
        v111.Name = "PlayerListFrame";
        u9 = v111.ScrollingFrame.PlayerTemplate;
        u9.Parent = nil;
        u1.scaleSlices(v111, 519);
        local v112 = {
            Anchor = v111.AnchorPoint
        };
        local v113;

        if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
            v113 = v111.Position;
        else
            v113 = v111.Position - UDim2.fromOffset(0, GuiService:GetGuiInset().Y);
        end;

        v112.Position = v113;
        u10 = v112;
        v111.Position = u10.Position;

        if not u16.ListEnabled then
            v111.AnchorPoint = Vector2.zero;
            v111.Position = UDim2.new(1, 0, u10.Position.Y.Scale, u10.Position.Y.Offset);
            v111.Visible = false;
        end;

        if not u12 then
            for _, v in { v111.LocalPlayerButton, v111.ScrollingFrame, v111.InviteButton } do
                v.Visible = false;
            end;

            v111.HeaderFrame.CollapseButton.ChevronIcon.Rotation = -90;
        end;

        local ScrollingFrame = v111.ScrollingFrame;
        u11 = {
            Top = ScrollingFrame.Position.Y.Scale,
            Gap = v111.InviteButton.Position.Y.Scale - ScrollingFrame.Position.Y.Scale - ScrollingFrame.Size.Y.Scale,
            Row = v111.UIAspectRatioConstraint.AspectRatio / (u9:FindFirstChildWhichIsA("UIAspectRatioConstraint", true) or {
                AspectRatio = 6.176
            }).AspectRatio
        };

        for _, descendant in v111:GetDescendants() do
            addSounds(descendant);
        end;

        v111.DescendantAdded:Connect(addSounds);
        v111.Parent = LocalPlayer.PlayerGui:WaitForChild("MainUI");
        u16.PlayerList = v111;
        fitList();
        local InviteButton = v111.InviteButton;
        local UIScale = Instance.new("UIScale");
        UIScale.Parent = InviteButton;
        local BackgroundColor3 = InviteButton.BackgroundColor3;

        local function hoverInvite(p114: boolean) -- Line: 721
            -- upvalues: TweenService (ref), UIScale (copy), TweenInfo_new_ret2 (ref), InviteButton (copy), BackgroundColor3 (copy)
            TweenService:Create(UIScale, TweenInfo_new_ret2, {
                Scale = p114 and 1.025 or 1
            }):Play();
            local v115 = {};
            local v116;

            if p114 then
                v116 = BackgroundColor3:Lerp(Color3.new(1, 1, 1), 0.08);
            else
                v116 = BackgroundColor3;
            end;

            v115.BackgroundColor3 = v116;
            TweenService:Create(InviteButton, TweenInfo_new_ret2, v115):Play();
        end;

        InviteButton.MouseEnter:Connect(function() -- Line: 725
            -- upvalues: hoverInvite (copy)
            hoverInvite(true);
        end);
        InviteButton.MouseLeave:Connect(function() -- Line: 728
            -- upvalues: hoverInvite (copy)
            hoverInvite(false);
        end);
        InviteButton.SelectionGained:Connect(function() -- Line: 731
            -- upvalues: hoverInvite (copy)
            hoverInvite(true);
        end);
        InviteButton.SelectionLost:Connect(function() -- Line: 734
            -- upvalues: hoverInvite (copy)
            hoverInvite(false);
        end);
        InviteButton.MouseButton1Click:Connect(function() -- Line: 738
            -- upvalues: SocialService (ref), LocalPlayer (ref), ExperienceInviteOptions (ref)
            local success, result = pcall(SocialService.CanSendGameInviteAsync, SocialService, LocalPlayer);

            if success and result then
                SocialService:PromptGameInvite(LocalPlayer, ExperienceInviteOptions);
            end;
        end);
        InviteButton.Label.Text = "Invite Friends";
        local CollapseButton = v111.HeaderFrame.CollapseButton;
        local UIScale2 = Instance.new("UIScale");
        UIScale2.Parent = CollapseButton;

        local function hoverCollapse(p117: boolean) -- Line: 752
            -- upvalues: TweenService (ref), UIScale2 (copy), TweenInfo_new_ret2 (ref)
            TweenService:Create(UIScale2, TweenInfo_new_ret2, {
                Scale = p117 and 1.2 or 1
            }):Play();
        end;

        local HeaderFrame = v111.HeaderFrame;
        HeaderFrame.MouseEnter:Connect(function() -- Line: 756
            -- upvalues: TweenService (ref), UIScale2 (copy), TweenInfo_new_ret2 (ref)
            TweenService:Create(UIScale2, TweenInfo_new_ret2, {
                Scale = 1.2
            }):Play();
        end);
        HeaderFrame.MouseLeave:Connect(function() -- Line: 759
            -- upvalues: TweenService (ref), UIScale2 (copy), TweenInfo_new_ret2 (ref)
            TweenService:Create(UIScale2, TweenInfo_new_ret2, {
                Scale = 1
            }):Play();
        end);
        CollapseButton.SelectionGained:Connect(function() -- Line: 762
            -- upvalues: TweenService (ref), UIScale2 (copy), TweenInfo_new_ret2 (ref)
            TweenService:Create(UIScale2, TweenInfo_new_ret2, {
                Scale = 1.2
            }):Play();
        end);
        CollapseButton.SelectionLost:Connect(function() -- Line: 765
            -- upvalues: TweenService (ref), UIScale2 (copy), TweenInfo_new_ret2 (ref)
            TweenService:Create(UIScale2, TweenInfo_new_ret2, {
                Scale = 1
            }):Play();
        end);
        local u118 = 0;
        CollapseButton.Activated:Connect(function() -- Line: 770, Name: toggleFromHeader
            -- upvalues: u118 (ref), u16 (ref), u12 (ref)
            if os.clock() - u118 < 0.2 then
                return;
            end;

            u118 = os.clock();
            u16:TogglePlayerList(not u12);
        end);
        HeaderFrame.InputBegan:Connect(function(p119: userdata) -- Line: 778
            -- upvalues: u118 (ref), u16 (ref), u12 (ref)
            if p119.UserInputType == Enum.UserInputType.MouseButton1 or p119.UserInputType == Enum.UserInputType.Touch then
                if os.clock() - u118 < 0.2 then
                    return;
                end;

                u118 = os.clock();
                u16:TogglePlayerList(not u12);
            end;
        end);

        if PlayerList then
            for _, v in Players:GetPlayers() do
                task.spawn(u16.CreatePlayerInList, u16, v);
            end;
        end;
    end;

    build();

    if u2 then
        function u2.Changed(p120: userdata?) -- Line: 794
            -- upvalues: u14 (ref), u7 (ref)
            u14 = p120;

            for _, v in u7 do
                v.Paint();
            end;
        end;
    end;

    local function setBoost(p121: userdata, p122: boolean) -- Line: 802
        -- upvalues: LocalPlayer (ref), u108 (ref), u16 (ref)
        local success, result = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, p121.UserId);

        if success and result then
            u108 = math.clamp(u108 + (p122 and 1 or -1) * 10, 0, 20);
        end;

        u16:GetPlayerListUI().InviteButton.Label.Text = "Invite Friends";
    end;

    local u123 = nil;
    pcall(function() -- Line: 813
        -- upvalues: u123 (ref), Network (ref)
        u123 = Network:FireServerConnection("FBProfileAFK", "REMOTE_FUNCTION");
    end);
    Util.OnPlayerAdded(function(p124: userdata) -- Line: 816
        -- upvalues: LocalPlayer (ref), u108 (ref), u16 (ref), u123 (ref), u8 (ref)
        if p124 ~= LocalPlayer then
            local success, result = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, p124.UserId);

            if success and result then
                u108 = math.clamp(u108 + 10, 0, 20);
            end;

            u16:GetPlayerListUI().InviteButton.Label.Text = "Invite Friends";
        end;

        if typeof(u123) == "table" and u123[tostring(p124)] then
            u8[p124] = true;
        end;

        u16:CreatePlayerInList(p124);
    end);
    Players.PlayerRemoving:Connect(function(p125: userdata) -- Line: 826
        -- upvalues: LocalPlayer (ref), u108 (ref), u16 (ref)
        if p125 ~= LocalPlayer then
            local success, result = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, p125.UserId);

            if success and result then
                u108 = math.clamp(u108 + -10, 0, 20);
            end;

            u16:GetPlayerListUI().InviteButton.Label.Text = "Invite Friends";
        end;

        u16:RemovePlayerFromList(p125);
    end);
    Network:SetConnection("FBProfileAFKChanged", "REMOTE_EVENT", function(p126: userdata, p127: boolean) -- Line: 833
        -- upvalues: u16 (ref)
        u16:UpdateAFKStatus(p126, p127);
    end);
    UserInputService.InputBegan:Connect(function(p128: userdata, p129: boolean) -- Line: 837
        -- upvalues: u16 (ref), u12 (ref)
        if not p129 and p128.KeyCode == Enum.KeyCode.Tab then
            u16:TogglePlayerList(not u12);
        end;
    end);
    task.spawn(function() -- Line: 843
        -- upvalues: DataHandler (ref), LocalPlayer (ref), u109 (ref), u110 (ref), build (copy)
        local v130 = DataHandler:Get(LocalPlayer);

        if v130 then
            v130 = v130:FindFirstChild("Settings");
        end;

        if v130 then
            v130 = v130:FindFirstChild("PlayerListStyle", true);
        end;

        if not (v130 and v130:IsA("StringValue")) then
            return;
        end;

        u109 = v130;
        v130.Changed:Connect(function() -- Line: 852, Name: refresh
            -- upvalues: u109 (ref), u110 (ref), build (ref)
            local PlayerListFrame_Minimalist = script:FindFirstChild("PlayerListFrame_Minimalist");

            if not (PlayerListFrame_Minimalist and (u109 and u109.Value == "Minimalist")) then
                PlayerListFrame_Minimalist = script.PlayerListFrame;
            end;

            if PlayerListFrame_Minimalist ~= u110 then
                build();
            end;
        end);
        local PlayerListFrame_Minimalist = script:FindFirstChild("PlayerListFrame_Minimalist");

        if not (PlayerListFrame_Minimalist and (u109 and u109.Value == "Minimalist")) then
            PlayerListFrame_Minimalist = script.PlayerListFrame;
        end;

        if PlayerListFrame_Minimalist ~= u110 then
            build();
        end;
    end);
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false);
end;

return u16;