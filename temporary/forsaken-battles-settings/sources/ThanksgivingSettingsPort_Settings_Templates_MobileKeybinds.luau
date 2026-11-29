-- Decompiled with Potassium's decompiler.

local u1 = {};
u1.__index = u1;

function u1.CreateSettingUI(p2, p3, p4) -- Line: 4
    -- upvalues: u1 (copy)
    require(game.ReplicatedStorage.Modules.Sounds);
    require(game.ReplicatedStorage.Modules.CombatMenuCompat.Device);

    if not p3 then
        p3 = Instance.new("StringValue");
        p3.Name = "SettingValue";
    end;

    local v5 = setmetatable({
        SettingValue = p3
    }, u1);
    v5.Instance = p4 or script.KeybindFrame:Clone();

    local function clearCurrentConnection() -- Line: 16
        -- upvalues: u1 (ref)
        if u1.__currentConnection then
            u1.__currentConnection:Disconnect();
            u1.__currentConnection = nil;
        end;
    end;

    v5.Instance.KeybindButton.MouseButton1Click:Connect(function() -- Line: 23
    end);

    return v5;
end;

function u1.OnUpdate(p6) -- Line: 30
end;

return u1;