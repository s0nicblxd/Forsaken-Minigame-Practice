-- Decompiled with Potassium's decompiler.

return {
    Updated = function(p1, p2) -- Line: 3, Name: Updated
        if p2 then
            if not p1.Connection then
                p1.Connection = workspace:WaitForChild("Hitboxes").ChildAdded:Connect(function(p3) -- Line: 7
                    if p3:GetAttribute("Hidden") then
                        return;
                    end;

                    p3.Material = Enum.Material.ForceField;
                    local Character = game.Players.LocalPlayer.Character;
                    local v4;

                    if Character and (Character.Parent and (Character.PrimaryPart and Character.Parent.Name ~= "Spectating")) then
                        local math_max_ret = math.max(p3.Size.X, p3.Size.Y, p3.Size.Z);
                        v4 = (game.Players.LocalPlayer.Name .. "Hitbox" == p3.Name and 0 or math.max(0, (Character.PrimaryPart.Position - p3.Position).Magnitude - math_max_ret)) / 30 * 0.9 + 0.1;
                    else
                        v4 = 0.1;
                    end;

                    p3.Transparency = v4;
                end);
            end;
        elseif p1.Connection then
            p1.Connection:Disconnect();
            p1.Connection = nil;
        end;
    end
};