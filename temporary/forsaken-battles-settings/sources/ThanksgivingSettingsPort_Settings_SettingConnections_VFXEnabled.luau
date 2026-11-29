-- Decompiled with Potassium's decompiler.

return {
    Updated = function(u1, u2) -- Line: 3, Name: Updated
        u1.Enabled = u2;

        if not u1.Connection then
            u1.Connection = workspace.DescendantAdded:Connect(function(p3) -- Line: 7
                -- upvalues: u1 (copy)
                if p3:IsA("ParticleEmitter") and not p3:GetAttribute("GameplayCritical") then
                    if not p3:GetAttribute("OriginalRate") then
                        p3:SetAttribute("OriginalRate", p3.Rate);
                    end;

                    p3.Rate = u1.Enabled and (p3:GetAttribute("OriginalRate") or 0) or 0;
                end;
            end);
        end;

        task.spawn(function() -- Line: 15
            -- upvalues: u2 (copy)
            for _, descendant in pairs(workspace:GetDescendants()) do
                if descendant:IsA("ParticleEmitter") and not descendant:GetAttribute("GameplayCritical") then
                    if not descendant:GetAttribute("OriginalRate") then
                        descendant:SetAttribute("OriginalRate", descendant.Rate);
                    end;

                    descendant.Rate = u2 and (descendant:GetAttribute("OriginalRate") or 0) or 0;
                end;
            end;
        end);
    end
};