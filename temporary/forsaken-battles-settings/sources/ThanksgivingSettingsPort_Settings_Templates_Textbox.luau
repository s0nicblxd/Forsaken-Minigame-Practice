-- Decompiled with Potassium's decompiler.

local u1 = {};
u1.__index = u1;

function u1.CreateSettingUI(p2, u3, p4, u5) -- Line: 5
    -- upvalues: u1 (copy)
    local Sounds = require(game.ReplicatedStorage.Modules.Sounds);

    if not u3 then
        u3 = Instance.new("StringValue");
        u3.Name = "SettingValue";
    end;

    local u6 = setmetatable({
        SettingValue = u3
    }, u1);
    u6.Value = u3.Value;
    u6.Instance = p4 or script.Textbox:Clone();
    u6.Instance.TextboxBackground.Textbox.Focused:Connect(function() -- Line: 21
        -- upvalues: Sounds (copy)
        Sounds:Play("click");
    end);
    u6.Instance.TextboxBackground.Textbox.FocusLost:Connect(function() -- Line: 25
        -- upvalues: u3 (ref), u6 (copy), u5 (copy), Sounds (copy)
        if u3.Name == "SettingValue" or u3.Name == "Value" then
            u6.Value = u6.Instance.TextboxBackground.Textbox.Text;
            u6:OnUpdate();

            if u5 then
                u5(u6.Value);
            end;
        else
            require(game.ReplicatedStorage.Modules.Network):FireServerConnection("UpdateSettings", "REMOTE_EVENT", u3, u6.Instance.TextboxBackground.Textbox.Text);
        end;

        Sounds:Play("click");
    end);

    return u6;
end;

function u1.OnUpdate(p7) -- Line: 40
    p7.Instance.TextboxBackground.Textbox.Text = p7.Value or "";
end;

return u1;