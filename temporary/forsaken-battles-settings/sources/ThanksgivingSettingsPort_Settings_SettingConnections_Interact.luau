-- Decompiled with Potassium's decompiler.

return {
    Updated = function(p1, u2) -- Line: 3, Name: Updated
        if p1.Connection then
            p1.Connection:Disconnect();
        end;

        p1.Connection = workspace.DescendantAdded:Connect(function(p3) -- Line: 8
            -- upvalues: u2 (copy)
            if p3:IsA("ProximityPrompt") then
                p3.KeyboardKeyCode = Enum.KeyCode[u2];
            end;
        end);

        for _, descendant in pairs(workspace:GetDescendants()) do
            if descendant:IsA("ProximityPrompt") then
                descendant.KeyboardKeyCode = Enum.KeyCode[u2];
            end;
        end;
    end
};