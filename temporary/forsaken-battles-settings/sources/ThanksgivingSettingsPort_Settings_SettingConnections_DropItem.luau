-- Decompiled with Potassium's decompiler.

local ContextActionService = game:GetService("ContextActionService");
local Players = game:GetService("Players");
local Network = require(game.ReplicatedStorage.Modules.Network);
local LocalPlayer = Players.LocalPlayer;
local u1 = {
    PC = "Backspace",
    Console = "DPadUp"
};
local u2 = 0;
local v3 = {};

local function onDrop(p4: string, p5: any) -- Line: 24
    -- upvalues: LocalPlayer (copy), u2 (ref), Network (copy)
    if p5 ~= Enum.UserInputState.Begin then
        return Enum.ContextActionResult.Pass;
    end;

    local Character = LocalPlayer.Character;

    if Character then
        Character = Character:FindFirstChildOfClass("Tool");
    end;

    if not Character then
        return Enum.ContextActionResult.Pass;
    end;

    local os_clock_ret = os.clock();

    if os_clock_ret - u2 >= 0.3 then
        u2 = os_clock_ret;
        Network:FireServerConnection("DropItem", "REMOTE_EVENT", Character);
    end;

    return Enum.ContextActionResult.Sink;
end;

local function rebind() -- Line: 47
    -- upvalues: u1 (copy), ContextActionService (copy), onDrop (copy)
    local v6 = {};

    for _, v in u1 do
        local success, result = pcall(function() -- Line: 50
            -- upvalues: v (copy)
            return Enum.KeyCode[v];
        end);

        if success and (result and result ~= Enum.KeyCode.Unknown) then
            table.insert(v6, result);
        end;
    end;

    ContextActionService:UnbindAction("DropItem");

    if #v6 > 0 then
        ContextActionService:BindActionAtPriority("DropItem", onDrop, false, 2000, table.unpack(v6));
    end;
end;

rebind();

function v3.SetKey(p7: table, p8: string, p9: any) -- Line: 71
    -- upvalues: u1 (copy), rebind (copy)
    if typeof(p9) == "string" and (p9 ~= "" and u1[p8] ~= p9) then
        u1[p8] = p9;
        rebind();
    end;
end;

function v3.Updated(p10, p11) -- Line: 79
    p10:SetKey("PC", p11);
end;

return v3;