-- Decompiled with Potassium's decompiler.

return {
    Connections = {},

    Updated = function(p1, p2) -- Line: 5, Name: Updated
        if p2 then
            return;
        end;

        for _, v in pairs(p1.Connections or {}) do
            v:Disconnect();
        end;
    end
};