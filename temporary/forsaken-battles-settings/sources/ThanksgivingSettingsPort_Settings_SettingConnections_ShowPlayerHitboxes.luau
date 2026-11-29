-- Decompiled with Potassium's decompiler.

local u1 = {
    Connections = {}
};

local function toggleHitbox(u2, u3) -- Line: 5
    -- upvalues: u1 (copy)
    if (u2.Name == "CollisionHitbox" or u2.Name == "QueryHitbox") and u2:IsA("BasePart") then
        local u4 = u2.Parent == game.Players.LocalPlayer.Character;
        u2.Transparency = not u4 and 1 or u3;
        local u5 = u2.Parent:IsA("Model") and u2.Parent:FindFirstChild("Torso");

        if u5 and (u5:IsA("BasePart") and u1.Connections) then
            local Connections = u1.Connections;
            local PropertyChangedSignal = u5:GetPropertyChangedSignal("Transparency");
            table.insert(Connections, PropertyChangedSignal:Connect(function() -- Line: 12
                -- upvalues: u5 (copy), u2 (copy), u4 (copy), u3 (copy)
                if u5.Transparency > 0.05 then
                    u2.Transparency = 1;

                    return;
                end;

                u2.Transparency = not u4 and 1 or u3;
            end));
        end;
    end;
end;

function u1.Updated(p6, p7) -- Line: 23
    -- upvalues: toggleHitbox (copy)
    if p7 then
        for _, descendant in pairs(workspace:GetDescendants()) do
            toggleHitbox(descendant, 0.6);
        end;

        if not p6.Connection then
            p6.Connection = workspace.DescendantAdded:Connect(function(p8) -- Line: 28
                -- upvalues: toggleHitbox (ref)
                toggleHitbox(p8, 0.6);
            end);
        end;
    else
        for _, descendant in pairs(workspace:GetDescendants()) do
            toggleHitbox(descendant, 1);
        end;

        if p6.Connection then
            p6.Connection:Disconnect();
            p6.Connection = nil;
        end;

        if p6.Connections then
            for _, v in pairs(p6.Connections) do
                v:Disconnect();
            end;

            table.clear(p6.Connections);
        end;
    end;
end;

return u1;