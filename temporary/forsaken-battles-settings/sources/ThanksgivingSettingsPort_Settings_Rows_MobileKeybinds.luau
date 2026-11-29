-- Decompiled with Potassium's decompiler.

local script_Parent = require(script.Parent);

return {
    CreateSettingUI = function(p1: userdata) -- Line: 15, Name: CreateSettingUI
        -- upvalues: script_Parent (copy)
        local v2 = script.Row:Clone();
        local HolderFrame = v2.HolderFrame;

        return script_Parent.newSetting(p1, v2, {
            Holder = HolderFrame,
            Header = HolderFrame.HeaderLabel,
            Description = HolderFrame.DescriptionLabel,
            Changed = HolderFrame.ChangedFrame,
            Reset = HolderFrame.ControlsFrame.ResetButton
        });
    end
};