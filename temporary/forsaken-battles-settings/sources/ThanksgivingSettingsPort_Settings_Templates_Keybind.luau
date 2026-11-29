-- Decompiled with Potassium's decompiler.

local u1 = {};
u1.__index = u1;

function u1.CreateSettingUI(p2, u3, p4) -- Line: 4
    -- upvalues: u1 (copy)
    local Sounds = require(game.ReplicatedStorage.Modules.Sounds);
    local Device = require(game.ReplicatedStorage.Modules.CombatMenuCompat.Device);

    if not u3 then
        u3 = Instance.new("StringValue");
        u3.Name = "SettingValue";
    end;

    local u5 = setmetatable({
        SettingValue = u3
    }, u1);
    u5.Instance = p4 or script.KeybindFrame:Clone();
    u5.IsKeybind = true;

    local function clearCurrentConnection() -- Line: 18
        -- upvalues: u1 (ref)
        if u1.__currentConnection then
            u1.__currentConnection:Disconnect();
            u1.__currentConnection = nil;
        end;
    end;

    local u6 = { "None", "Unknown", "MouseMovement", "Focus", "Accelerometer", "TextInput" };
    u5.Instance.KeybindButton.MouseButton1Click:Connect(function() -- Line: 36
        -- upvalues: Sounds (copy), u1 (ref), u5 (copy), u6 (copy), u3 (ref), Device (copy)
        Sounds:Play("click");

        if u1.__currentConnection then
            return;
        end;

        if u5.__debounce then
            return;
        end;

        u5.__debounce = true;
        task.delay(0.25, function() -- Line: 46
            -- upvalues: u5 (ref)
            u5.__debounce = nil;
        end);
        task.wait(0.05);
        u5.Instance.KeybindButton.CurrentBind.Title.Text = "...";
        u1.__currentConnection = game.UserInputService.InputEnded:Connect(function(p7) -- Line: 51
            -- upvalues: u1 (ref), u6 (ref), u3 (ref), Sounds (ref), Device (ref), u5 (ref)
            if u1.__currentConnection then
                local v8 = p7.KeyCode == Enum.KeyCode.Unknown and p7.UserInputType.Name or p7.KeyCode.Name;

                if table.find(u6, v8) or p7.KeyCode == Enum.KeyCode.Unknown and u3:GetAttribute("KeycodeOnly") then
                    Sounds:Play("error");

                    return;
                end;

                if not Device:IsKeybindAllowed(u3.Name, v8) then
                    Sounds:Play("error");

                    return;
                end;

                local Initializer = require(game.ReplicatedStorage.Initializer);

                for i, v in pairs(Initializer.PlayerSettings) do
                    if v.IsKeybind and (v.Value == v8 and i ~= u3.Name) then
                        Sounds:Play("error");

                        return;
                    end;
                end;

                require(game.ReplicatedStorage.Modules.Network):FireServerConnection("UpdateSettings", "REMOTE_EVENT", u3, v8);
                Sounds:Play("switch");

                if u1.__currentConnection then
                    u1.__currentConnection:Disconnect();
                    u1.__currentConnection = nil;
                end;

                u5.Instance.KeybindButton.CurrentBind.Title.Text = v8;
            end;
        end);
    end);

    local function isConsoleKeybind() -- Line: 87
        -- upvalues: u3 (ref)
        return u3.Name:find("~Console") ~= nil and true or u3.Name:find("Console$") ~= nil;
    end;

    local function updateVisibility() -- Line: 91
        -- upvalues: Device (copy), u3 (ref), u5 (copy)
        local PlayerDevice = Device:GetPlayerDevice();

        if PlayerDevice == "Console" and (u3.Name:find("~Console") ~= nil or u3.Name:find("Console$") ~= nil) then
            u5.Instance.Visible = true;

            return;
        end;

        if PlayerDevice == "PC" and (u3.Name:find("~Console") == nil and u3.Name:find("Console$") == nil) then
            u5.Instance.Visible = true;

            return;
        end;

        u5.Instance.Visible = false;
    end;

    local PlayerDevice = Device:GetPlayerDevice();

    if PlayerDevice == "Console" and (u3.Name:find("~Console") ~= nil or u3.Name:find("Console$") ~= nil) then
        u5.Instance.Visible = true;
    elseif PlayerDevice == "PC" and (u3.Name:find("~Console") == nil and u3.Name:find("Console$") == nil) then
        u5.Instance.Visible = true;
    else
        u5.Instance.Visible = false;
    end;

    Device.Changed:Connect(updateVisibility);

    return u5;
end;

function u1.OnUpdate(p9) -- Line: 109
    p9.Instance.KeybindButton.CurrentBind.Title.Text = p9.Value;
end;

return u1;