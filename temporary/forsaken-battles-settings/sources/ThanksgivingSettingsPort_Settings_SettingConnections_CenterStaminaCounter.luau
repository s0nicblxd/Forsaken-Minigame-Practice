-- Decompiled with Potassium's decompiler.

return {
    Updated = function(p1, p2) -- Line: 3, Name: Updated
        local TemporaryUI = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI");

        if TemporaryUI then
            local PlayerInfo = TemporaryUI:FindFirstChild("PlayerInfo");
            local v3 = PlayerInfo and PlayerInfo:FindFirstChild("CenterStaminaCounter");

            if v3 then
                v3.Visible = p2;
            end;
        end;
    end
};