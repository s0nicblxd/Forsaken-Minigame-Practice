-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local TweenService = game:GetService("TweenService");
local UserInputService = game:GetService("UserInputService");
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler);
local u1 = require(game.ReplicatedStorage.Modules.CombatMenuCompat.Device);
local Sounds = require(game.ReplicatedStorage.Modules.Sounds);
local script_Rows = require(script.Rows);
local u2 = {
    Bool = require(script.Rows.Bool),
    Number = require(script.Rows.Number),
    String = require(script.Rows.String),
    Textbox = require(script.Rows.Textbox),
    Keybind = require(script.Rows.Keybind),
    MobileKeybinds = require(script.Rows.MobileKeybinds)
};
local TweenInfo_new_ret = TweenInfo.new(0.35, Enum.EasingStyle.Quint);
local TweenInfo_new_ret2 = TweenInfo.new(0.15);
local Color3_new_ret = Color3.new(1, 1, 1);
local Color3_fromRGB_ret = Color3.fromRGB(115, 115, 115);
local u3 = {
    IAD = "Virginia, US",
    ATL = "Georgia, US",
    ORD = "Illinois, US",
    DFW = "Texas, US",
    LAX = "California, US",
    SJC = "California, US",
    MIA = "Florida, US",
    EWR = "New Jersey, US",
    SEA = "Washington, US",
    AMS = "Amsterdam, NL",
    FRA = "Frankfurt, DE",
    LHR = "London, GB",
    CDG = "Paris, FR",
    WAW = "Warsaw, PL",
    BOM = "Mumbai, IN",
    SIN = "Singapore, SG",
    SYD = "Sydney, AU",
    NRT = "Tokyo, JP",
    HND = "Tokyo, JP",
    HKG = "Hong Kong, HK",
    GRU = "Sao Paulo, BR"
};
local u4 = {
    Keybinds = {
        Icon = "rbxassetid://95319915965634",
        Banner = "rbxassetid://116969652622953",
        Description = "Click a keybind, then press the key or button you want to use instead."
    },
    MobileKeybinds = {
        Banner = "rbxassetid://116969652622953",
        Description = "Change the buttons on your touch screen."
    },
    Game = {
        Icon = "rbxassetid://122677365660623",
        Banner = "rbxassetid://83469019427939",
        Description = "Anything gameplay related, from Field Of View to Brightness."
    },
    Audio = {
        Icon = "rbxassetid://72974676522818",
        Banner = "rbxassetid://106032832075361",
        Description = "Drag a slider or type a number to change how loud each sound is."
    },
    Accessibility = {
        Icon = "rbxassetid://135524013551180",
        Banner = "rbxassetid://116450413723819",
        Description = "Turn these on to make the game easier to see and hear."
    },
    Optimization = {
        Icon = "rbxassetid://99884888254676",
        Banner = "rbxassetid://114360050501169",
        Description = "Turn effects down if the game lags on your device."
    },
    Emote = {
        Icon = "rbxassetid://101225258349428",
        Banner = "rbxassetid://89303420225336",
        Description = "Choose how emotes look and sound, for you and other players."
    },
    Customization = {
        Icon = "rbxassetid://87651527601878",
        Banner = "rbxassetid://102772469800819",
        Description = "Change your HUD, nametags, hit effects and camera to your liking."
    },
    Privacy = {
        Icon = "rbxassetid://121614819270685",
        Banner = "rbxassetid://76328721259671",
        Description = "Choose which of your stats other players can see."
    },
    Advanced = {
        Icon = "rbxassetid://136144940164500",
        Banner = "rbxassetid://134609667096998",
        Description = "Developer tools and debug views. Most players can leave these off."
    }
};
local u5 = {
    SettingsMenu = nil
};

local function sortedChildren(p6: userdata) -- Line: 127
    local Children = p6:GetChildren();
    table.sort(Children, function(p7, p8) -- Line: 129
        local v9 = tonumber(p7:GetAttribute("LayoutOrder")) or 0;
        local v10 = tonumber(p8:GetAttribute("LayoutOrder")) or 0;

        if v9 == v10 then
            return p7.Name < p8.Name;
        end;

        return v9 < v10;
    end);

    return Children;
end;

local function hasSubsections(p11: userdata) -- Line: 140
    for _, child in p11:GetChildren() do
        if type(child:GetAttribute("Subsection")) == "string" then
            return true;
        end;
    end;

    return false;
end;

local function deviceAllowed(p12: string?) -- Line: 149
    -- upvalues: u1 (copy), UserInputService (copy)
    if not p12 or p12 == "" then
        return true;
    end;

    local PlayerDevice = u1:GetPlayerDevice();

    if not PlayerDevice then
        local PreferredInput = UserInputService.PreferredInput;
        PlayerDevice = PreferredInput == Enum.PreferredInput.Gamepad and "Console" or (PreferredInput == Enum.PreferredInput.Touch and "Mobile" or "PC");
    end;

    for _, v in string.split(p12, ",") do
        if string.match(v, "^%s*(.-)%s*$") == PlayerDevice then
            return true;
        end;
    end;

    return false;
end;

local function pickRowType(p13: userdata) -- Line: 167
    -- upvalues: u2 (copy)
    local v14 = not p13.Parent and "" or p13.Parent.Name;
    local v15 = nil;

    for i in u2 do
        if string.find(v14, i, 1, true) and (not v15 or #i > #v15) then
            v15 = i;
        end;
    end;

    if v15 then
        return u2[v15];
    end;

    local v16 = p13:GetAttribute("TemplateType") or string.gsub(p13.ClassName, "Value", "");

    return u2[tostring(v16)];
end;

local function loadConnection(p17: string) -- Line: 183
    local script_SettingConnections = script.SettingConnections;
    local v18 = script_SettingConnections:FindFirstChild(p17) or script_SettingConnections:FindFirstChild((string.gsub(p17, "~Console$", "Console")));

    if not (v18 and v18:IsA("ModuleScript")) then
        return nil;
    end;

    local success, result = pcall(require, v18);

    if success then
        return result;
    end;

    warn((`[{script}]: setting connection {p17} failed to load: {result}`));

    return nil;
end;

function u5.Start(p19) -- Line: 198
    -- upvalues: Players (copy), DataHandler (copy), script_Rows (copy), u5 (copy), TweenService (copy), TweenInfo_new_ret (copy), TweenInfo_new_ret2 (copy), Color3_fromRGB_ret (copy), Color3_new_ret (copy), deviceAllowed (copy), u1 (copy), Sounds (copy), pickRowType (copy), loadConnection (copy), u4 (copy), hasSubsections (copy), UserInputService (copy), u3 (copy)
    local LocalPlayer = Players.LocalPlayer;
    local Settings = DataHandler:Get():WaitForChild("Settings");
    local Catalog = require(game.ReplicatedStorage.Modules.SettingsCatalog);
    Settings:WaitForChild("Customization"):WaitForChild("ShowPing");
    local Initializer = require(game.ReplicatedStorage.Initializer);
    Initializer.PlayerSettings = {};
    script_Rows.registry = Initializer.PlayerSettings;
    u5.SettingsMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("Settings", script.SettingsScreen);
    local SettingsFrame = u5.SettingsMenu.Menu.SettingsFrame;
    local SidebarFrame = SettingsFrame.BodyFrame.SidebarFrame;
    local ContentFrame = SettingsFrame.BodyFrame.ContentFrame;
    local SettingsList = ContentFrame.SettingsList;
    local CategoryList = SidebarFrame.CategoryList;
    local TextFrame = ContentFrame.HeaderFrame.TextFrame;
    local SearchBox = ContentFrame.SearchFrame.SearchBox;
    local EmptyState = SettingsList.EmptyState;
    local ResetAllButton = SidebarFrame.ResetAllButton;
    local SubtextLabel = SidebarFrame.TitleFrame.SubtextLabel;
    local u20 = {};
    local u21 = "";
    local u22 = nil;
    local u23 = nil;
    local u24 = nil;
    local u25 = false;
    local u26 = 0;
    local u27 = {};
    local u28 = nil;

    local function followSidebar(p29: userdata) -- Line: 231
        -- upvalues: CategoryList (copy), u28 (ref), TweenService (ref), TweenInfo_new_ret (ref)
        local Y = CategoryList.AbsoluteWindowSize.Y;

        if Y <= 0 or not p29.Visible then
            return;
        end;

        local Y2 = CategoryList.CanvasPosition.Y;
        local v30 = p29.AbsolutePosition.Y - CategoryList.AbsolutePosition.Y + Y2;

        if Y2 <= v30 and v30 + p29.AbsoluteSize.Y <= Y2 + Y then
            return;
        end;

        local math_max_ret = math.max(0, CategoryList.AbsoluteCanvasSize.Y - Y);
        local math_clamp_ret = math.clamp(v30 + p29.AbsoluteSize.Y / 2 - Y / 2, 0, math_max_ret);

        if u28 then
            u28:Cancel();
        end;

        u28 = TweenService:Create(CategoryList, TweenInfo_new_ret, {
            CanvasPosition = Vector2.new(0, math_clamp_ret)
        });
        u28:Play();
    end;

    local function showSubsections() -- Line: 247
        -- upvalues: u20 (copy), u22 (ref)
        for _, v in u20 do
            local v31 = v;

            for _, v2 in v.Subsections do
                local v32;

                if v31 == u22 then
                    v32 = v31.Button.Visible and v2.Row.Visible;
                else
                    v32 = false;
                end;

                v2.Label.Visible = v32;
            end;
        end;
    end;

    local function selectCategory(p33: table?) -- Line: 256
        -- upvalues: u22 (ref), showSubsections (copy), script_Rows (ref), TextFrame (copy), ContentFrame (copy), followSidebar (copy)
        if not p33 or p33 == u22 then
            return;
        end;

        local v34 = u22;
        u22 = p33;
        showSubsections();

        if v34 then
            script_Rows.paintTab(v34.Button, false);
        end;

        script_Rows.paintTab(p33.Button, true);
        TextFrame.HeaderLabel.Text = p33.Title;
        TextFrame.DescriptionLabel.Text = p33.Description;
        ContentFrame.HeaderFrame.Icon.Image = p33.Icon;
        ContentFrame.HeaderFrame.BannerImage.Image = p33.Banner;
        task.defer(followSidebar, p33.Button);
    end;

    local u35 = nil;

    local function paintSubsections() -- Line: 275
        -- upvalues: SettingsList (copy), u22 (ref), u35 (ref)
        local v36 = SettingsList.AbsoluteWindowSize.Y > 0;
        local v37 = SettingsList.AbsolutePosition.Y + 4;
        local v38 = nil;

        if u22 then
            for _, v in u22.Subsections do
                if v.Row.Visible then
                    if v38 and (not v36 or v37 < v.Row.AbsolutePosition.Y) then
                        break;
                    end;

                    v38 = v;
                end;
            end;
        end;

        u35(v38);
    end;

    u35 = function(p39: table?) -- Line: 289, Name: highlightSubsection
        -- upvalues: u23 (ref), TweenService (ref), TweenInfo_new_ret2 (ref), Color3_fromRGB_ret (ref), Color3_new_ret (ref), followSidebar (copy)
        if p39 == u23 then
            return;
        end;

        if u23 then
            TweenService:Create(u23.Label, TweenInfo_new_ret2, {
                TextColor3 = Color3_fromRGB_ret
            }):Play();
        end;

        u23 = p39;

        if p39 then
            TweenService:Create(p39.Label, TweenInfo_new_ret2, {
                TextColor3 = Color3_new_ret
            }):Play();
            followSidebar(p39.Label);
        end;
    end;

    local function categoryAtTop() -- Line: 303
        -- upvalues: SettingsList (copy), u20 (copy)
        local v40 = SettingsList.AbsoluteWindowSize.Y > 0;
        local v41 = SettingsList.AbsolutePosition.Y + 4;
        local v42 = nil;

        for _, v in u20 do
            if v.Section.Visible then
                if v42 and (not v40 or v41 < v.Section.AbsolutePosition.Y) then
                    break;
                end;

                v42 = v;
            end;
        end;

        return v42;
    end;

    local function scrollTo(p43: table, u44: userdata?) -- Line: 316
        -- upvalues: SettingsList (copy), u24 (ref), TweenService (ref), TweenInfo_new_ret (ref), paintSubsections (copy), selectCategory (copy), u35 (ref)
        local v45 = (u44 or p43.Section).AbsolutePosition.Y - SettingsList.AbsolutePosition.Y + SettingsList.CanvasPosition.Y;
        local math_max_ret = math.max(0, SettingsList.AbsoluteCanvasSize.Y - SettingsList.AbsoluteWindowSize.Y);

        if u24 then
            u24:Cancel();
        end;

        local u46 = TweenService:Create(SettingsList, TweenInfo_new_ret, {
            CanvasPosition = Vector2.new(0, (math.clamp(v45, 0, math_max_ret)))
        });
        u24 = u46;
        u46.Completed:Connect(function() -- Line: 323
            -- upvalues: u24 (ref), u46 (copy), u44 (copy), paintSubsections (ref)
            if u24 == u46 then
                u24 = nil;
            end;

            if not u44 then
                paintSubsections();
            end;
        end);
        selectCategory(p43);

        for _, v in p43.Subsections do
            if v.Row == u44 then
                u35(v);
            end;
        end;

        u46:Play();
    end;

    local function fitEntry(p47: table, p48: number) -- Line: 339
        -- upvalues: script_Rows (ref)
        p47.FitWidth = p48;

        if p47.Setting then
            script_Rows.fit(p47.Setting, p48);

            return;
        end;

        local Row = p47.Row;
        local UDim2_new = UDim2.new;
        local v49 = script_Rows.baseHeight(p48) * (p47.Height or 1.3);
        Row.Size = UDim2_new(1, 0, 0, (math.floor(v49)));
    end;

    local function contentWidth() -- Line: 349
        -- upvalues: SettingsList (copy), script_Rows (ref)
        local UIPadding = SettingsList.UIPadding;

        return SettingsList.AbsoluteWindowSize.X / script_Rows.uiScale(SettingsList) * (1 - UIPadding.PaddingLeft.Scale - UIPadding.PaddingRight.Scale) - UIPadding.PaddingLeft.Offset - UIPadding.PaddingRight.Offset;
    end;

    local function fitAll() -- Line: 356
        -- upvalues: SettingsList (copy), script_Rows (ref), u26 (ref), u20 (copy), fitEntry (copy), EmptyState (copy), u24 (ref), selectCategory (copy), categoryAtTop (copy), u27 (copy)
        local UIPadding = SettingsList.UIPadding;
        local v50 = SettingsList.AbsoluteWindowSize.X / script_Rows.uiScale(SettingsList) * (1 - UIPadding.PaddingLeft.Scale - UIPadding.PaddingRight.Scale) - UIPadding.PaddingLeft.Offset - UIPadding.PaddingRight.Offset;

        if v50 <= 0 or v50 == u26 then
            return;
        end;

        u26 = v50;

        for _, v in u20 do
            for _, v2 in v.Entries do
                if v2.Row.Visible or not v2.Setting then
                    fitEntry(v2, v50);
                end;
            end;
        end;

        EmptyState.Size = UDim2.new(1, 0, 0, (math.floor(v50 / 4.076)));
        task.defer(function() -- Line: 372
            -- upvalues: u24 (ref), selectCategory (ref), categoryAtTop (ref), u27 (ref)
            if not u24 then
                selectCategory((categoryAtTop()));
            end;

            for _, v in u27 do
                v();
            end;
        end);
    end;

    local function fitSidebar() -- Line: 381
        -- upvalues: u20 (copy), script_Rows (ref), SidebarFrame (copy), CategoryList (copy)
        local v51 = {};

        for _, v in u20 do
            table.insert(v51, v.Button);
        end;

        script_Rows.fitTabs(SidebarFrame, CategoryList, v51, 1);
        local v52 = u20[1];
        local v53 = not v52 and 0 or math.floor(v52.Button.Size.Y.Offset * 0.62);

        for _, v in u20 do
            for _, v2 in v.Subsections do
                v2.Label.Size = UDim2.new(v2.Label.Size.X.Scale, 0, 0, v53);
            end;
        end;
    end;

    local function refreshList() -- Line: 400
        -- upvalues: u20 (copy), deviceAllowed (ref), u21 (ref), u26 (ref), fitEntry (copy), showSubsections (copy), EmptyState (copy), fitSidebar (copy), u24 (ref), selectCategory (copy), categoryAtTop (copy), paintSubsections (copy), u27 (copy)
        local v54 = false;

        for _, v in u20 do
            local v55 = deviceAllowed(v.Restriction);
            local v56 = v;
            local v57 = nil;
            local v58 = false;
            local v59 = false;

            for _, v2 in v.Entries do
                if v2.Setting then
                    local v60 = u21 == "" and true or string.find(v2.SearchText, u21, 1, true) ~= nil;
                    local v61 = v55 and deviceAllowed(v2.Restriction);

                    if v61 then
                        local RequirementMet = v2.RequirementMet;

                        if not RequirementMet then
                            v60 = RequirementMet;
                        end;
                    else
                        v60 = v61;
                    end;

                    v2.Row.Visible = v60;

                    if v60 and (u26 > 0 and v2.FitWidth ~= u26) then
                        fitEntry(v2, u26);
                    end;

                    if v60 then
                        v58 = true;
                        v59 = true;
                    end;
                else
                    if v57 then
                        v57.Row.Visible = v58;
                    end;

                    v57 = v2;
                    v58 = false;
                end;
            end;

            if v57 then
                v57.Row.Visible = v58;
            end;

            v56.Section.Visible = v59;
            v56.Button.Visible = v59;
            v54 = v54 or v59;
        end;

        showSubsections();
        local v62;

        if u21 == "" then
            v62 = false;
        else
            v62 = not v54;
        end;

        EmptyState.Visible = v62;
        fitSidebar();
        task.defer(function() -- Line: 441
            -- upvalues: u24 (ref), selectCategory (ref), categoryAtTop (ref), paintSubsections (ref), u27 (ref)
            if not u24 then
                selectCategory((categoryAtTop()));
            end;

            paintSubsections();

            for _, v in u27 do
                v();
            end;
        end);
    end;

    local function queueRefresh() -- Line: 451
        -- upvalues: u25 (ref), refreshList (copy)
        if u25 then
            return;
        end;

        u25 = true;
        task.defer(function() -- Line: 454
            -- upvalues: u25 (ref), refreshList (ref)
            u25 = false;
            refreshList();
        end);
    end;

    local function watchRequirement(u63: table, p64: userdata) -- Line: 462
        -- upvalues: Settings (copy), script_Rows (ref), u25 (ref), refreshList (copy), LocalPlayer (copy), u1 (ref)
        local Attribute = p64:GetAttribute("Requirement");

        if type(Attribute) ~= "string" then
            return;
        end;

        local u65 = Settings:FindFirstChild(Attribute, true);

        if u65 and u65:IsA("ValueBase") then
            local function update() -- Line: 469
                -- upvalues: script_Rows (ref), u65 (copy), u63 (copy), u25 (ref), refreshList (ref)
                local Value = script_Rows.getValue(u65);
                local v66;

                if Value == nil then
                    v66 = false;
                else
                    v66 = Value ~= false;
                end;

                u63.RequirementMet = v66;

                if u25 then
                    return;
                end;

                u25 = true;
                task.defer(function() -- Line: 454
                    -- upvalues: u25 (ref), refreshList (ref)
                    u25 = false;
                    refreshList();
                end);
            end;

            local Value = script_Rows.getValue(u65);
            local v67;

            if Value == nil then
                v67 = false;
            else
                v67 = Value ~= false;
            end;

            u63.RequirementMet = v67;

            if not u25 then
                u25 = true;
                task.defer(function() -- Line: 454
                    -- upvalues: u25 (ref), refreshList (ref)
                    u25 = false;
                    refreshList();
                end);
            end;

            u65:GetPropertyChangedSignal("Value"):Connect(update);

            return;
        end;

        if Attribute == "VIP" then
            local function v68() -- Line: 478
                -- upvalues: u63 (copy), LocalPlayer (ref), u25 (ref), refreshList (ref)
                u63.RequirementMet = LocalPlayer:GetAttribute("VIP") == true;

                if u25 then
                    return;
                end;

                u25 = true;
                task.defer(function() -- Line: 454
                    -- upvalues: u25 (ref), refreshList (ref)
                    u25 = false;
                    refreshList();
                end);
            end;

            u63.RequirementMet = LocalPlayer:GetAttribute("VIP") == true;

            if not u25 then
                u25 = true;
                task.defer(function() -- Line: 454
                    -- upvalues: u25 (ref), refreshList (ref)
                    u25 = false;
                    refreshList();
                end);
            end;

            LocalPlayer:GetAttributeChangedSignal("VIP"):Connect(v68);

            return;
        end;

        if string.find(Attribute, "Device=", 1, true) then
            local function v69() -- Line: 486
                -- upvalues: u63 (copy), u1 (ref), Attribute (copy), u25 (ref), refreshList (ref)
                u63.RequirementMet = `Device={u1:GetPlayerDevice()}` == Attribute;

                if u25 then
                    return;
                end;

                u25 = true;
                task.defer(function() -- Line: 454
                    -- upvalues: u25 (ref), refreshList (ref)
                    u25 = false;
                    refreshList();
                end);
            end;

            u63.RequirementMet = `Device={u1:GetPlayerDevice()}` == Attribute;

            if not u25 then
                u25 = true;
                task.defer(function() -- Line: 454
                    -- upvalues: u25 (ref), refreshList (ref)
                    u25 = false;
                    refreshList();
                end);
            end;

            u1.Changed:Connect(v69);

            return;
        end;

        if not string.find(Attribute, "UserId=", 1, true) then
            if string.find(Attribute, "Rank=", 1, true) then
                local u70 = 0;
                pcall(function() -- Line: 499
                    -- upvalues: u70 (ref), LocalPlayer (ref)
                    u70 = LocalPlayer:GetRankInGroup(33548380);
                end);
                local v71 = string.split(Attribute, "=")[2];
                u63.RequirementMet = (tonumber(v71) or 255) <= u70;
            end;

            return;
        end;

        local v72 = string.split(Attribute, "=")[2];
        local v73 = tonumber(v72);
        local v74;

        if v73 == nil then
            v74 = false;
        else
            v74 = LocalPlayer.UserId == v73;
        end;

        u63.RequirementMet = v74;
    end;

    local function addSubsectionLabel(u75: table, u76: userdata, p77: string) -- Line: 508
        -- upvalues: Color3_fromRGB_ret (ref), CategoryList (copy), Sounds (ref), scrollTo (copy), script_Rows (ref), fitSidebar (copy)
        local v78 = script.SubsectionButton:Clone();
        v78.Name = u76.Name;
        v78.Text = p77;
        v78.TextColor3 = Color3_fromRGB_ret;
        v78.LayoutOrder = u75.Order * 100 + #u75.Subsections + 1;
        v78.Visible = false;
        v78.Parent = CategoryList;
        table.insert(u75.Subsections, {
            Row = u76,
            Label = v78
        });
        v78.MouseButton1Click:Connect(function() -- Line: 518
            -- upvalues: Sounds (ref), scrollTo (ref), u75 (copy), u76 (copy)
            Sounds:Play("switch");
            scrollTo(u75, u76);
        end);
        script_Rows.hoverSounds(v78);
        fitSidebar();
    end;

    local function addSection(p79: table, p80: userdata, p81: string?) -- Line: 527
        -- upvalues: u27 (copy), u26 (ref), fitEntry (copy), SettingsList (copy), addSubsectionLabel (copy)
        local v82 = #p79.Entries == 0;
        local u83 = script.Rows.Section:Clone();
        u83.Name = p81 or p80.Name;
        u83.LayoutOrder = p79.Order * 1000 + #p79.Entries;
        u83.HolderFrame.HeaderLabel.Text = string.upper(p81 or tostring(p80:GetAttribute("DisplayTitle")));
        u83.Visible = false;
        local HeaderLabel = u83.HolderFrame.HeaderLabel;
        local Divider = u83.HolderFrame.Divider;

        local function fitUnderline() -- Line: 538
            -- upvalues: u83 (copy), HeaderLabel (copy), Divider (copy)
            local X = u83.HolderFrame.AbsoluteSize.X;

            if X <= 0 then
                return;
            end;

            local math_min_ret = math.min(1, HeaderLabel.TextBounds.X * 1.15 / X);
            Divider.Size = UDim2.new(math_min_ret, 0, Divider.Size.Y.Scale, Divider.Size.Y.Offset);
        end;

        HeaderLabel:GetPropertyChangedSignal("TextBounds"):Connect(fitUnderline);
        u83.HolderFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitUnderline);
        table.insert(u27, fitUnderline);
        local X = u83.HolderFrame.AbsoluteSize.X;

        if X > 0 then
            local math_min_ret = math.min(1, HeaderLabel.TextBounds.X * 1.15 / X);
            Divider.Size = UDim2.new(math_min_ret, 0, Divider.Size.Y.Scale, Divider.Size.Y.Offset);
        end;

        local v84 = {
            SearchText = "",
            RequirementMet = true,
            Height = 1.3,
            Row = u83
        };
        local v85;

        if p81 then
            v85 = nil;
        else
            v85 = p80:GetAttribute("DeviceRestriction");
        end;

        v84.Restriction = v85;
        table.insert(p79.Entries, v84);

        if u26 > 0 then
            fitEntry(v84, u26);
        end;

        u83.Parent = SettingsList;

        if not v82 then
            addSubsectionLabel(p79, u83, p81 or tostring(p80:GetAttribute("DisplayTitle")));
        end;

        return u83;
    end;

    local function addSetting(p86: table, u87: userdata, p88: string?) -- Line: 571
        -- upvalues: pickRowType (ref), watchRequirement (copy), Sounds (ref), script_Rows (ref), loadConnection (ref), Initializer (copy), u26 (ref), fitEntry (copy), SettingsList (copy), u25 (ref), refreshList (copy)
        local v89 = pickRowType(u87);

        if not v89 then
            return;
        end;

        local v90 = tostring(u87:GetAttribute("DisplayTitle"));
        local v91 = u87:GetAttribute("DisplayDescription") or "";
        local v92 = tostring(v91);
        local u93 = v89.CreateSettingUI(u87);
        local Instance = u93.Instance;
        local Parts = u93.Parts;
        Instance.Name = u87.Name;
        Instance.LayoutOrder = p86.Order * 1000 + #p86.Entries;
        Instance.Visible = false;
        Parts.Header.Text = v90;
        Parts.Description.Text = v92;
        local string_gsub_ret = string.gsub(v92, "<[^>]->", "");
        local v94 = {
            RequirementMet = true,
            Row = Instance,
            SearchText = string.lower((`{v90} {string_gsub_ret} {p88 or ""} {p86.Title}`))
        };
        local v95 = u87:GetAttribute("DeviceRestriction") or u87.Parent and u87.Parent:GetAttribute("DeviceRestriction");
        v94.Restriction = v95;
        v94.Setting = u93;
        table.insert(p86.Entries, v94);
        watchRequirement(v94, u87);
        Parts.Reset.MouseButton1Click:Connect(function() -- Line: 599
            -- upvalues: Sounds (ref), script_Rows (ref), u87 (copy)
            Sounds:Play("switch");
            script_Rows.send(u87);
        end);
        script_Rows.hoverSounds(Parts.Reset);
        local u96 = loadConnection(u87.Name);

        if u96 then
            u93.Updated:Connect(function() -- Line: 608
                -- upvalues: u96 (copy), u93 (copy)
                u96:Updated(u93.Value);
            end);
        end;

        local function sync() -- Line: 614
            -- upvalues: u93 (copy), script_Rows (ref), u87 (copy)
            u93.Value = script_Rows.getValue(u87);
            u93.OnUpdate();
            script_Rows.placeChanged(u93);
            u93.Updated:Fire();
        end;

        u93.Value = script_Rows.getValue(u87);
        u93.OnUpdate();
        script_Rows.placeChanged(u93);
        u93.Updated:Fire();
        u87:GetPropertyChangedSignal("Value"):Connect(sync);
        Initializer.PlayerSettings[u87.Name] = u93;

        if u26 > 0 then
            fitEntry(v94, u26);
        end;

        Instance.Parent = SettingsList;

        if u25 then
            return;
        end;

        u25 = true;
        task.defer(function() -- Line: 454
            -- upvalues: u25 (ref), refreshList (ref)
            u25 = false;
            refreshList();
        end);
    end;

    local function addChildren(p97: table, p98: userdata) -- Line: 632
        -- upvalues: addSection (copy), addChildren (copy), addSetting (copy)
        local Children = p98:GetChildren();
        table.sort(Children, function(p99, p100) -- Line: 129
            local v101 = tonumber(p99:GetAttribute("LayoutOrder")) or 0;
            local v102 = tonumber(p100:GetAttribute("LayoutOrder")) or 0;

            if v101 == v102 then
                return p99.Name < p100.Name;
            end;

            return v101 < v102;
        end);
        local v103 = nil;

        for _, v in Children do
            if v:GetAttribute("DisplayTitle") ~= nil and v:GetAttribute("LayoutOrder") ~= nil and (v:IsA("Folder") or v:GetAttribute("FBSettingsManaged")) then
                if v:IsA("Folder") then
                    addSection(p97, v);
                    addChildren(p97, v);
                    v103 = nil;
                elseif v:IsA("ValueBase") then
                    local Attribute = v:GetAttribute("Subsection");

                    if type(Attribute) ~= "string" or Attribute == "" then
                        Attribute = nil;
                    end;

                    if Attribute and Attribute ~= v103 then
                        addSection(p97, p98, Attribute);
                    end;

                    addSetting(p97, v, Attribute);
                    task.wait();
                    v103 = Attribute;
                end;
            end;
        end;
    end;

    local function addCategory(p104: userdata, p105: number) -- Line: 658
        -- upvalues: u4 (ref), addSection (copy), u20 (copy), hasSubsections (ref), script_Rows (ref), fitSidebar (copy), CategoryList (copy), Sounds (ref), scrollTo (copy), u22 (ref), addChildren (copy)
        local v106 = u4[p104.Name];
        local v107 = tostring(p104:GetAttribute("DisplayTitle"));
        local v108 = script.CategoryButton:Clone();
        local u109 = {
            Title = v107
        };
        local v110;

        if v106 then
            v110 = v106.Description;
        else
            local v111 = p104:GetAttribute("DisplayDescription") or "";
            v110 = tostring(v111);
        end;

        u109.Description = v110;
        u109.Icon = v106 and (v106.Icon or "rbxassetid://130931563604674") or "rbxassetid://130931563604674";
        u109.Banner = v106 and v106.Banner or "rbxassetid://118160065011799";
        u109.Order = p105;
        u109.Restriction = p104:GetAttribute("DeviceRestriction");
        u109.Button = v108;
        u109.Section = script.Rows.Section;
        u109.Entries = {};
        u109.Subsections = {};
        u109.Section = addSection(u109, p104);
        table.insert(u20, u109);

        if hasSubsections(p104) then
            u109.Entries[1].Height = 0;
            local HolderFrame = u109.Section:FindFirstChild("HolderFrame");

            if HolderFrame and HolderFrame:IsA("GuiObject") then
                HolderFrame.Visible = false;
            end;
        end;

        v108.Name = p104.Name;
        v108.LayoutOrder = p105 * 100;
        v108.Label.Text = v107;
        v108.Icon.Image = u109.Icon;
        v108.Background.Image = u109.Banner;
        v108.Visible = false;
        script_Rows.paintTab(v108, false);
        fitSidebar();
        v108.Parent = CategoryList;
        v108.MouseButton1Click:Connect(function() -- Line: 698
            -- upvalues: Sounds (ref), scrollTo (ref), u109 (copy)
            Sounds:Play("switch");
            scrollTo(u109);
        end);
        script_Rows.hoverTab(v108, function() -- Line: 702
            -- upvalues: u22 (ref), u109 (copy)
            return u22 == u109;
        end);
        addChildren(u109, p104);
    end;

    SettingsList:GetPropertyChangedSignal("ScrollBarThickness"):Connect(function() -- Line: 711, Name: fitScrollbar
        -- upvalues: SettingsList (copy)
        SettingsList.Size = UDim2.new(1, SettingsList.ScrollBarThickness + 3, SettingsList.Size.Y.Scale, 0);
        SettingsList.UIPadding.PaddingRight = UDim.new(0, 3);
    end);
    SettingsList.Size = UDim2.new(1, SettingsList.ScrollBarThickness + 3, SettingsList.Size.Y.Scale, 0);
    SettingsList.UIPadding.PaddingRight = UDim.new(0, 3);
    script_Rows.fitCanvas(SettingsList);
    script_Rows.fitCanvas(CategoryList);
    SettingsList:GetPropertyChangedSignal("CanvasPosition"):Connect(function() -- Line: 723
        -- upvalues: u24 (ref), selectCategory (copy), categoryAtTop (copy), paintSubsections (copy)
        if u24 then
            return;
        end;

        selectCategory((categoryAtTop()));
        paintSubsections();
    end);

    local function afterSettling(u112: (...any) -> ...any) -- Line: 729
        local u113 = 0;

        return function() -- Line: 731
            -- upvalues: u113 (ref), u112 (copy)
            u113 = u113 + 1;
            local u114 = u113;
            task.delay(0.05, function() -- Line: 734
                -- upvalues: u114 (copy), u113 (ref), u112 (ref)
                if u114 == u113 then
                    u112();
                end;
            end);
        end;
    end;

    local PropertyChangedSignal = SettingsList:GetPropertyChangedSignal("AbsoluteWindowSize");
    local u115 = 0;
    PropertyChangedSignal:Connect(function() -- Line: 731
        -- upvalues: u115 (ref), fitAll (copy)
        u115 = u115 + 1;
        local u116 = u115;
        task.delay(0.05, function() -- Line: 734
            -- upvalues: u116 (copy), u115 (ref), fitAll (ref)
            if u116 == u115 then
                fitAll();
            end;
        end);
    end);
    local PropertyChangedSignal2 = SidebarFrame:GetPropertyChangedSignal("AbsoluteSize");
    local u117 = 0;
    PropertyChangedSignal2:Connect(function() -- Line: 731
        -- upvalues: u117 (ref), fitSidebar (copy)
        u117 = u117 + 1;
        local u118 = u117;
        task.delay(0.05, function() -- Line: 734
            -- upvalues: u118 (copy), u117 (ref), fitSidebar (ref)
            if u118 == u117 then
                fitSidebar();
            end;
        end);
    end);
    u1.Changed:Connect(queueRefresh);
    UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(queueRefresh);
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function() -- Line: 745
        -- upvalues: u21 (ref), SearchBox (copy), SettingsList (copy), u25 (ref), refreshList (copy)
        u21 = string.match(string.lower(SearchBox.Text), "^%s*(.-)%s*$") or "";
        SettingsList.CanvasPosition = Vector2.zero;

        if u25 then
            return;
        end;

        u25 = true;
        task.defer(function() -- Line: 454
            -- upvalues: u25 (ref), refreshList (ref)
            u25 = false;
            refreshList();
        end);
    end);
    ContentFrame.CloseButton.MouseButton1Click:Connect(function() -- Line: 752
        -- upvalues: u5 (ref)
        u5.SettingsMenu:ToggleMenu(false);
    end);
    script_Rows.hoverSounds(ContentFrame.CloseButton);
    u5.SettingsMenu.Toggled:Connect(function(p119: boolean) -- Line: 756
        -- upvalues: script_Rows (ref)
        if not p119 then
            script_Rows.closePopup();
        end;
    end);
    script_Rows.gamepadMenu(u5.SettingsMenu.Menu, function() -- Line: 759
        -- upvalues: u22 (ref), script_Rows (ref), CategoryList (copy)
        if u22 and u22.Button.Visible then
            return u22.Button;
        end;

        return script_Rows.firstShown(CategoryList);
    end, function() -- Line: 761
        -- upvalues: u5 (ref)
        u5.SettingsMenu:ToggleMenu(false);
    end);
    local u120 = false;
    local u121 = false;
    local u122 = 0;

    local function setResetText(p123: string, p124: number?) -- Line: 771
        -- upvalues: ResetAllButton (copy), u122 (ref), u120 (ref)
        ResetAllButton.Label.Text = p123;
        u122 = u122 + 1;
        local u125 = u122;

        if not p124 then
            return;
        end;

        task.delay(p124, function() -- Line: 776
            -- upvalues: u125 (copy), u122 (ref), u120 (ref), ResetAllButton (ref)
            if u125 ~= u122 then
                return;
            end;

            u120 = false;
            ResetAllButton.Label.Text = "Reset All";
        end);
    end;

    ResetAllButton.MouseButton1Click:Connect(function() -- Line: 783
        -- upvalues: u121 (ref), u120 (ref), Sounds (ref), ResetAllButton (copy), u122 (ref), u20 (copy), deviceAllowed (ref), script_Rows (ref)
        if u121 then
            return;
        end;

        if not u120 then
            u120 = true;
            Sounds:Play("click");
            ResetAllButton.Label.Text = "Click again to confirm";
            u122 = u122 + 1;
            local u126 = u122;
            task.delay(3, function() -- Line: 776
                -- upvalues: u126 (copy), u122 (ref), u120 (ref), ResetAllButton (ref)
                if u126 ~= u122 then
                    return;
                end;

                u120 = false;
                ResetAllButton.Label.Text = "Reset All";
            end);

            return;
        end;

        u120 = false;
        local u127 = {};

        for _, v in u20 do
            if deviceAllowed(v.Restriction) then
                for _, v2 in v.Entries do
                    local Setting = v2.Setting;

                    if Setting and deviceAllowed(v2.Restriction) then
                        local SettingValue = Setting.SettingValue;

                        if SettingValue:GetAttribute("DefaultValue") == nil or script_Rows.isChanged(SettingValue) then
                            table.insert(u127, SettingValue);
                        end;
                    end;
                end;
            end;
        end;

        if #u127 ~= 0 then
            u121 = true;
            Sounds:Play("switch");
            task.spawn(function() -- Line: 818
                -- upvalues: u127 (copy), ResetAllButton (ref), u122 (ref), script_Rows (ref), u121 (ref)
                for i, v in u127 do
                    local v128 = `Resetting {i}/{#u127}`;
                    ResetAllButton.Label.Text = v128;
                    u122 = u122 + 1;
                    script_Rows.send(v);

                    if i >= 8 then
                        task.wait(0.45);
                    end;
                end;

                u121 = false;
                ResetAllButton.Label.Text = "Reset All";
                u122 = u122 + 1;
            end);

            return;
        end;

        Sounds:Play("error");
        ResetAllButton.Label.Text = "Nothing to reset";
        u122 = u122 + 1;
        local u129 = u122;
        task.delay(1.5, function() -- Line: 776
            -- upvalues: u129 (copy), u122 (ref), u120 (ref), ResetAllButton (ref)
            if u129 ~= u122 then
                return;
            end;

            u120 = false;
            ResetAllButton.Label.Text = "Reset All";
        end);
    end);
    script_Rows.hoverSounds(ResetAllButton);
    script_Rows.hoverAll(SettingsFrame);
    script_Rows.scaleSlices(SettingsFrame, 733);

    local function showServerInfo() -- Line: 832
        -- upvalues: u3 (ref), SubtextLabel (copy)
        local Attribute = workspace:GetAttribute("ServerRegion");
        local v130;

        if typeof(Attribute) == "string" and Attribute ~= "" then
            v130 = u3[Attribute] or Attribute;
        else
            v130 = nil;
        end;

        local v131;

        if v130 then
            v131 = `Game v{game.PlaceVersion} - {v130}`;
        else
            v131 = `Game v{game.PlaceVersion} - Unknown`;
        end;

        SubtextLabel.Text = v131;
    end;

    workspace:GetAttributeChangedSignal("ServerRegion"):Connect(showServerInfo);
    showServerInfo();
    task.spawn(function() -- Line: 842
        -- upvalues: Settings (copy), addCategory (copy)
        local Children = Settings:GetChildren();
        table.sort(Children, function(p132, p133) -- Line: 129
            local v134 = tonumber(p132:GetAttribute("LayoutOrder")) or 0;
            local v135 = tonumber(p133:GetAttribute("LayoutOrder")) or 0;

            if v134 == v135 then
                return p132.Name < p133.Name;
            end;

            return v134 < v135;
        end);

        for i, v in Children do
            if v:IsA("Folder") and v:GetAttribute("DisplayTitle") ~= nil then
                addCategory(v, i);
            end;
        end;
    end);
end;

function u5.OnTransitionState(p136: boolean) -- Line: 853
    -- upvalues: u5 (copy), script_Rows (copy)
    local v137 = u5.SettingsMenu and u5.SettingsMenu.Menu;

    if v137 then
        script_Rows.slideMenu(v137, "SettingsFrame", p136);
    end;

    if not p136 then
        script_Rows.closePopup();
    end;
end;

return u5;