-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local Color3_fromRGB_ret = Color3.fromRGB(90, 230, 110);
local Color3_fromRGB_ret2 = Color3.fromRGB(255, 215, 60);
local Color3_fromRGB_ret3 = Color3.fromRGB(255, 70, 70);
local u1 = {
    Enabled = false,
    Running = false,
    Label = nil
};

local function getLabel() -- Line: 39
    -- upvalues: u1 (copy), Players (copy)
    local Label = u1.Label;

    if Label and Label.Parent then
        return Label;
    end;

    local v2 = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if v2 then
        v2 = v2:WaitForChild("MainUI", 30);
    end;

    if not v2 then
        return nil;
    end;

    local v3 = script.PingLabel:Clone();
    v3.Parent = v2;
    u1.Label = v3;

    return v3;
end;

function u1.Updated(p4: table, p5: boolean) -- Line: 58
    -- upvalues: u1 (copy), Players (copy), Color3_fromRGB_ret3 (copy), Color3_fromRGB_ret2 (copy), Color3_fromRGB_ret (copy)
    u1.Enabled = p5 == true;

    if not u1.Enabled then
        if u1.Label then
            u1.Label.Visible = false;
        end;

        return;
    end;

    if u1.Running then
        return;
    end;

    u1.Running = true;
    task.spawn(function() -- Line: 70
        -- upvalues: u1 (ref), Players (ref), Color3_fromRGB_ret3 (ref), Color3_fromRGB_ret2 (ref), Color3_fromRGB_ret (ref)
        while u1.Enabled do
            local Label = u1.Label;

            if not (Label and Label.Parent) then
                local v6 = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui");

                if v6 then
                    v6 = v6:WaitForChild("MainUI", 30);
                end;

                if v6 then
                    Label = script.PingLabel:Clone();
                    Label.Parent = v6;
                    u1.Label = Label;
                else
                    Label = nil;
                end;
            end;

            if Label then
                local v7 = Players.LocalPlayer:GetNetworkPing() * 1000;
                local math_round_ret = math.round(v7);
                Label.Text = `{math_round_ret} ms`;
                local v8;

                if math_round_ret >= 300 then
                    v8 = Color3_fromRGB_ret3;
                elseif math_round_ret >= 120 then
                    v8 = Color3_fromRGB_ret2;
                else
                    v8 = Color3_fromRGB_ret;
                end;

                Label.TextColor3 = v8;
                Label.Visible = u1.Enabled;
            end;

            task.wait(0.5);
        end;

        u1.Running = false;
    end);
end;

return u1;