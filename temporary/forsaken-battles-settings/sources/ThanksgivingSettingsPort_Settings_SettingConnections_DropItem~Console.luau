-- Decompiled with Potassium's decompiler.

local DropItem = require(script.Parent.DropItem);

return {
    Updated = function(p1, p2) -- Line: 7, Name: Updated
        -- upvalues: DropItem (copy)
        DropItem:SetKey("Console", p2);
    end
};