-- Decompiled with Potassium's decompiler.

local u1 = {};
u1.__index = u1;

function u1.CreateSettingUI(p2, u3, p4) -- Line: 4
    -- upvalues: u1 (copy)
    if not u3 then
        u3 = Instance.new("BoolValue");
        u3.Name = "SettingValue";
    end;

    local u5 = setmetatable({
        SettingValue = u3
    }, u1);
    u5.isDebounce = false;
    u5.Instance = p4 or script.Checkbox:Clone();
    u5.Instance.CheckboxButton.MouseButton1Click:Connect(function() -- Line: 14
        -- upvalues: u5 (copy), u3 (ref)
        if u5.isDebounce then
            return;
        end;

        u5.isDebounce = true;
        task.delay(0.25, function() -- Line: 17
            -- upvalues: u5 (ref)
            u5.isDebounce = false;
        end);
        require(game.ReplicatedStorage.Modules.Sounds):Play("switch");
        require(game.ReplicatedStorage.Modules.Network):FireServerConnection("UpdateSettings", "REMOTE_EVENT", u3, not u3.Value);
    end);

    return u5;
end;

function u1.OnUpdate(p6) -- Line: 29
    p6.Value = p6.SettingValue.Value;
    p6.Instance.CheckboxButton.Checked.Visible = p6.Value;
end;

return u1;