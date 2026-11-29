-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local UserInputService = game:GetService("UserInputService");
local u1 = { "MainUI", "TemporaryUI", "ChooseTeamUI", "NotificationUI", "RoundTimer" };
local u2 = 1;
local u3 = nil;
local u4 = setmetatable({}, {
    __mode = "k"
});
local v5 = {};
local u6 = {
    CenterStaminaCounter = true,
    CenterHealthCounter = true,
    Drain = true
};

local function isContainer(p7: userdata) -- Line: 29
    if p7:FindFirstChildWhichIsA("UIGridStyleLayout") then
        return true;
    end;

    local v8 = p7:FindFirstAncestorWhichIsA("LayerCollector");

    if v8 then
        v8 = v8.AbsoluteSize;
    end;

    if v8 and (v8.X > 0 and v8.Y > 0) then
        return p7.AbsoluteSize.X >= v8.X * 0.95 and true or p7.AbsoluteSize.Y >= v8.Y * 0.95;
    end;

    return p7.Size.X.Scale >= 0.95 and true or p7.Size.Y.Scale >= 0.95;
end;

local function fittedScale(p9: userdata, p10: userdata) -- Line: 44
    -- upvalues: u2 (ref)
    if u2 <= 1 then
        return u2;
    end;

    local v11 = p9:FindFirstAncestorWhichIsA("LayerCollector");

    if v11 then
        v11 = v11.AbsoluteSize;
    end;

    local Scale = p10.Scale;

    if not (v11 and (Scale > 0 and (p9.AbsoluteSize.X > 0 and p9.AbsoluteSize.Y > 0))) then
        return u2;
    end;

    local math_min_ret = math.min(v11.X * 0.98 / (p9.AbsoluteSize.X / Scale), v11.Y * 0.98 / (p9.AbsoluteSize.Y / Scale));
    local math_max_ret = math.max(1, math_min_ret);

    return math.min(u2, math_max_ret);
end;

local function setScale(p12: userdata, p13: userdata) -- Line: 63
    -- upvalues: fittedScale (copy)
    local v14 = fittedScale(p12, p13);

    if math.abs(p13.Scale - v14) > 0.001 then
        p13.Scale = v14;
    end;
end;

local function scalePanel(u15: userdata, p16: number?) -- Line: 72
    -- upvalues: u6 (copy), fittedScale (copy), isContainer (copy), scalePanel (copy), u4 (copy)
    if not u15:IsA("GuiObject") then
        return;
    end;

    local u17 = p16 or 1;

    if u6[u15.Name] then
        local SettingsUIScale = u15:FindFirstChild("SettingsUIScale");

        if SettingsUIScale then
            SettingsUIScale:Destroy();
        end;

        return;
    end;

    local SettingsUIScale = u15:FindFirstChild("SettingsUIScale");

    if SettingsUIScale then
        local v18 = fittedScale(u15, SettingsUIScale);

        if math.abs(SettingsUIScale.Scale - v18) > 0.001 then
            SettingsUIScale.Scale = v18;
        end;

        return;
    end;

    if isContainer(u15) then
        if u17 >= 5 then
            return;
        end;

        for _, child in u15:GetChildren() do
            scalePanel(child, u17 + 1);
        end;

        if not u4[u15] then
            u4[u15] = true;
            u15.ChildAdded:Connect(function(p19) -- Line: 96
                -- upvalues: scalePanel (ref), u17 (ref)
                scalePanel(p19, u17 + 1);
            end);
        end;

        return;
    end;

    if u15:FindFirstChildOfClass("UIScale") then
        return;
    end;

    local UIScale = Instance.new("UIScale");
    UIScale.Name = "SettingsUIScale";
    UIScale.Parent = u15;
    local v20 = fittedScale(u15, UIScale);

    if math.abs(UIScale.Scale - v20) > 0.001 then
        UIScale.Scale = v20;
    end;

    u15:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() -- Line: 110
        -- upvalues: UIScale (copy), u15 (copy), fittedScale (ref)
        if UIScale.Parent == u15 then
            local v21 = UIScale;
            local v22 = fittedScale(u15, v21);

            if math.abs(v21.Scale - v22) > 0.001 then
                v21.Scale = v22;
            end;
        end;
    end);
end;

local function watchGui(p23: userdata) -- Line: 119
    -- upvalues: u1 (copy), scalePanel (copy), u4 (copy)
    if not (p23:IsA("ScreenGui") and table.find(u1, p23.Name)) then
        return;
    end;

    for _, child in p23:GetChildren() do
        scalePanel(child);
    end;

    if u4[p23] then
        return;
    end;

    u4[p23] = true;
    p23.ChildAdded:Connect(scalePanel);
end;

local function applyAll() -- Line: 133
    -- upvalues: Players (copy), watchGui (copy)
    local v24 = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if not v24 then
        return;
    end;

    for _, child in v24:GetChildren() do
        watchGui(child);
    end;
end;

task.spawn(function() -- Line: 148
    -- upvalues: Players (copy), watchGui (copy)
    Players.LocalPlayer:WaitForChild("PlayerGui").ChildAdded:Connect(watchGui);
end);
local u25 = 0;
UserInputService.InputBegan:Connect(function(p26) -- Line: 156
    -- upvalues: u25 (ref)
    if p26.UserInputType == Enum.UserInputType.Touch then
        u25 = u25 + 1;
    end;
end);
UserInputService.InputEnded:Connect(function(p27) -- Line: 161
    -- upvalues: u25 (ref)
    if p27.UserInputType == Enum.UserInputType.Touch then
        u25 = math.max(u25 - 1, 0);
    end;
end);

local function isHolding() -- Line: 167
    -- upvalues: UserInputService (copy), u25 (ref)
    return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or u25 > 0;
end;

function v5.Updated(p28, p29) -- Line: 173
    -- upvalues: u3 (ref), UserInputService (copy), u25 (ref), u2 (ref), Players (copy), watchGui (copy)
    local v30 = u3 ~= nil;
    local v31 = (tonumber(p29) or 100) / 100;
    u3 = math.clamp(v31, 0.7, 1.3);

    if v30 then
        return;
    end;

    while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or u25 > 0 do
        task.wait();
    end;

    u2 = u3;
    u3 = nil;
    local v32 = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if not v32 then
        return;
    end;

    for _, child in v32:GetChildren() do
        watchGui(child);
    end;
end;

return v5;