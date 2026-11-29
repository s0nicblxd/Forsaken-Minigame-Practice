-- Decompiled with Potassium's decompiler.

return {
    Updated = function(p1, p2) -- Line: 5, Name: Updated
        local Character = game.Players.LocalPlayer.Character;
        local v3;

        if Character then
            v3 = Character:FindFirstChild("FOVMultipliers");
        else
            v3 = Character;
        end;

        if not v3 then
            return;
        end;

        local FOVSetting = v3:FindFirstChild("FOVSetting");

        if FOVSetting then
            game.TweenService:Create(FOVSetting, TweenInfo.new(0.125), {
                Value = p2 / 70
            }):Play();

            return;
        end;

        require(game.ReplicatedStorage.Modules.Util):CreateFOVMultiplier(Character, p2 / 70, "FOVSetting");
    end
};