-- Decompiled with Potassium's decompiler.

local u1 = {};
u1.__index = u1;

local function mapValue(p2, p3, p4) -- Line: 5
    return math.clamp(p3 + (p4 - p3) * p2, p3, p4);
end;

local function normalizeValue(p5, p6, p7) -- Line: 9
    return math.clamp((p5 - p6) / (p7 - p6), 0, 1);
end;

local function snap(p8, p9) -- Line: 13
    return p9 == 0 and p8 and p8 or math.floor((p8 + p9 / 2) / p9) * p9;
end;

function u1.CreateSettingUI(p10, u11, p12, u13) -- Line: 18
    -- upvalues: u1 (copy)
    local Sounds = require(game.ReplicatedStorage.Modules.Sounds);

    if not u11 then
        u11 = Instance.new("NumberValue");
        u11.Name = "SettingValue";
    end;

    local u14 = setmetatable({
        SettingValue = u11
    }, u1);
    u14.Instance = p12 or script.Slider:Clone();
    u14.Value = u11.Value;
    local DragBar = u14.Instance.DragBar;
    local Dragger = DragBar.Dragger;
    local Mouse = game.Players.LocalPlayer:GetMouse();
    local Attribute = u11:GetAttribute("MinValue");
    local Attribute2 = u11:GetAttribute("MaxValue");
    local Attribute3 = u11:GetAttribute("Step");
    u14.__displayValue = Instance.new("NumberValue");
    u14.__displayValue.Name = "__displayValue";
    u14.__displayValue.Value = u11.Value;
    u14.__displayValue.Parent = u14.Instance;
    u14.__displayValue:GetPropertyChangedSignal("Value"):Connect(function() -- Line: 44
        -- upvalues: Dragger (copy), u14 (copy)
        Dragger.Title.Text = string.format("%g", u14.__displayValue.Value);
    end);
    Dragger.Title.Text = string.format("%g", u14.__displayValue.Value);

    local function onInputEnded(p15) -- Line: 69
        -- upvalues: u14 (copy), Sounds (copy), u11 (ref), u13 (copy)
        if not u14.Dragging then
            return;
        end;

        if p15.UserInputType == Enum.UserInputType.MouseButton1 or (p15.UserInputType == Enum.UserInputType.Touch or p15.UserInputType == Enum.UserInputType.Gamepad1 and p15.KeyCode == Enum.KeyCode.ButtonR2) then
            u14.Dragging = false;
            Sounds:Play("switch");

            if u11.Name ~= "SettingValue" and u11.Name ~= "Value" then
                require(game.ReplicatedStorage.Modules.Network):FireServerConnection("UpdateSettings", "REMOTE_EVENT", u11, u14.Value);

                return;
            end;

            u14:OnUpdate();

            if u13 then
                u13(u14.Value);
            end;
        end;
    end;

    Dragger.MouseButton1Down:Connect(function() -- Line: 49, Name: enableDragging
        -- upvalues: u14 (copy), Sounds (copy), Mouse (copy), DragBar (copy), Attribute (copy), Attribute2 (copy), Attribute3 (copy)
        u14.Dragging = true;
        Sounds:Play("switch");

        while task.wait() and u14.Dragging do
            local v16 = Attribute;
            local v17 = Attribute2;
            local math_clamp_ret = math.clamp(v16 + (v17 - v16) * ((Mouse.X - DragBar.AbsolutePosition.X) / DragBar.AbsoluteSize.X), v16, v17);
            local v18 = Attribute3;
            local v19 = v18 == 0 and math_clamp_ret and math_clamp_ret or math.floor((math_clamp_ret + v18 / 2) / v18) * v18;

            if u14.Value ~= v19 then
                Sounds:Play("tick", {
                    Volume = 0.025
                });
                u14.Value = v19;
                u14:OnUpdate();

                if u14.__updatedEvent then
                    u14.__updatedEvent:Fire();
                end;
            end;
        end;
    end);
    game.UserInputService.InputEnded:Connect(onInputEnded);

    return u14;
end;

function u1.OnUpdate(p20) -- Line: 95
    local Attribute = p20.SettingValue:GetAttribute("MinValue");
    local Attribute2 = p20.SettingValue:GetAttribute("MaxValue");
    local math_clamp_ret = math.clamp((p20.Value - Attribute) / (Attribute2 - Attribute), 0, 1);
    local Dragger = p20.Instance.DragBar.Dragger;
    local math_clamp_ret2 = math.clamp(math_clamp_ret, 0, 1);
    game.TweenService:Create(Dragger, TweenInfo.new(0.1), {
        Position = UDim2.fromScale(math_clamp_ret2, 0.5)
    }):Play();
    game.TweenService:Create(p20.__displayValue, TweenInfo.new(0.1), {
        Value = p20.Value
    }):Play();
end;

return u1;