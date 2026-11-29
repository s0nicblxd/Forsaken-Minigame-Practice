-- Decompiled with Potassium's decompiler.

return {
    Updated = function(p1, p2) -- Line: 3, Name: Updated
        if not p1.AFKTitle then
            p1.AFKTitle = script.AFKLabel:Clone();
            p1.AFKTitle.Parent = game.Players.LocalPlayer.PlayerGui:WaitForChild("MainUI");
        end;

        p1.AFKTitle.Visible = p2;
    end
};