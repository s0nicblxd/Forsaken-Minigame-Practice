-- Decompiled with Potassium's decompiler.

local u1 = {};
u1.__index = u1;
local u2 = 10;

function u1.CreateSettingUI(p3, u4, p5, u6) -- Line: 5
    -- upvalues: u1 (copy), u2 (ref)
    local Sounds = require(game.ReplicatedStorage.Modules.Sounds);

    if not u4 then
        u4 = Instance.new("StringValue");
        u4.Name = "SettingValue";
    end;

    local u7 = setmetatable({
        SettingValue = u4
    }, u1);
    u7.Value = u4.Value;
    u7.Instance = p5 or script.Dropdown:Clone();
    u7.DropdownVisible = false;
    u7.Instance.DropdownFrame.Options:FindFirstChildOfClass("UIListLayout").SortOrder = Enum.SortOrder.LayoutOrder;
    u7.Instance.DropdownFrame.MouseButton1Click:Connect(function() -- Line: 21
        -- upvalues: Sounds (copy), u7 (copy), u2 (ref), u4 (ref), u6 (copy)
        Sounds:Play("click");
        u7.DropdownVisible = not u7.DropdownVisible;
        u7.Instance.DropdownFrame.DropdownArrow.Rotation = u7.DropdownVisible and 180 or 0;
        u7.Instance.DropdownFrame.Options.Visible = u7.DropdownVisible;
        u2 = u2 + 1;
        u7.Instance.ZIndex = u2;

        for _, child in pairs(u7.Instance.DropdownFrame.Options:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy();
            end;
        end;

        local v8 = u4:GetAttribute("Options") and string.split(u4:GetAttribute("Options"), "|");

        for i, v in pairs(v8 or {}) do
            local v9 = script.DropdownOption:Clone();
            v9.Name = v;
            v9.LayoutOrder = i;
            v9.Title.Text = v9.Name;
            v9.Parent = u7.Instance.DropdownFrame.Options;
            v9.MouseButton1Click:Connect(function() -- Line: 46
                -- upvalues: u4 (ref), v (copy), u7 (ref), u6 (ref), Sounds (ref)
                if u4.Name == "SettingValue" or u4.Name == "Value" then
                    u7.Value = v;
                    u7:OnUpdate();

                    if u6 then
                        u6(u7.Value);
                    end;
                else
                    require(game.ReplicatedStorage.Modules.Network):FireServerConnection("UpdateSettings", "REMOTE_EVENT", u4, v);
                end;

                Sounds:Play("switch");
            end);
        end;
    end);

    return u7;
end;

function u1.OnUpdate(p10) -- Line: 63
    p10.Instance.DropdownFrame.ChosenValue.Title.Text = p10.Value;
    p10.Instance.DropdownFrame.Options.Visible = false;
    p10.Instance.DropdownFrame.DropdownArrow.Rotation = 0;
    p10.DropdownVisible = false;
end;

return u1;