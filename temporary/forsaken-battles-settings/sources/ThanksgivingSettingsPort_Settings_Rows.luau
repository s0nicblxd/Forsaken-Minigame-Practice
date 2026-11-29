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