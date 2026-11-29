-- Decompiled with Potassium's decompiler.

local SoundIndicators = require(script.Parent.SoundIndicators);

return {
    Updated = function(p1, p2) -- Line: 7, Name: Updated
        -- upvalues: SoundIndicators (copy)
        SoundIndicators.SetBrightness((tonumber(p2) or 0) / 100);
    end
};