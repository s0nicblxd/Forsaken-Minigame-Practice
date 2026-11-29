-- Decompiled with Potassium's decompiler.

game:GetService("ReplicatedStorage");
local Lighting = game:GetService("Lighting");
local CollectionService = game:GetService("CollectionService");
game:GetService("HttpService");
local workspace_Terrain = workspace.Terrain;
local u1 = require(game.ReplicatedStorage.Modules.Misc.Trove);
local u2 = {
    WaterWaveSize = workspace_Terrain.WaterWaveSize,
    WaterWaveSpeed = workspace_Terrain.WaterWaveSpeed,
    WaterReflectance = workspace_Terrain.WaterReflectance,
    WaterTransparency = workspace_Terrain.WaterTransparency
};

local function needsWork(p3: userdata) -- Line: 22
    if p3:IsA("BasePart") then
        return p3:FindFirstChildOfClass("SurfaceAppearance") and true or (p3.Reflectance > 0 and true or p3.Material == Enum.Material.Glass);
    end;

    return false;
end;

local function __stash(p4: userdata, p5: string, p6: any) -- Line: 39
    local v7 = "LDM_Org_" .. p5;

    if p4:GetAttribute(v7) == nil then
        local v8 = p4[p5];

        if typeof(v8) == "EnumItem" then
            v8 = v8.Name;
        end;

        p4:SetAttribute(v7, v8);
    end;

    p4[p5] = p6;
end;

local function __restore(p9: userdata) -- Line: 48
    for i, v in p9:GetAttributes() do
        local string_match_ret = string.match(i, "^LDM_Org_(.+)$");

        if string_match_ret then
            local v10;

            if string_match_ret == "Material" then
                v10 = Enum.Material[v];
            else
                v10 = v;
            end;

            p9[string_match_ret] = v10;
            p9:SetAttribute(i, nil);
        end;
    end;
end;

local function __hide(p11: userdata) -- Line: 58
    if p11:GetAttribute("GameplayCritical") then
        return;
    end;

    if not (p11:IsA("BasePart") or p11:IsA("Decal")) then
        if p11:IsA("Fire") or (p11:IsA("SurfaceGui") or p11:IsA("ParticleEmitter")) then
            if p11:GetAttribute("LDM_Org_Enabled") == nil then
                local Enabled = p11.Enabled;

                if typeof(Enabled) == "EnumItem" then
                    Enabled = Enabled.Name;
                end;

                p11:SetAttribute("LDM_Org_Enabled", Enabled);
            end;

            p11.Enabled = false;
        end;

        return;
    end;

    if p11:GetAttribute("LDM_Org_Transparency") == nil then
        local Transparency = p11.Transparency;

        if typeof(Transparency) == "EnumItem" then
            Transparency = Transparency.Name;
        end;

        p11:SetAttribute("LDM_Org_Transparency", Transparency);
    end;

    p11.Transparency = 1;
end;

local function __adjustInstance(p12: boolean, p13: userdata) -- Line: 69
    -- upvalues: __restore (copy)
    if not p13:IsA("BasePart") then
        return;
    end;

    if not p12 then
        __restore(p13);

        return;
    end;

    local Transparency = p13.Transparency;

    if p13:GetAttribute("LDM_Org_Reflectance") == nil then
        local Reflectance = p13.Reflectance;

        if typeof(Reflectance) == "EnumItem" then
            Reflectance = Reflectance.Name;
        end;

        p13:SetAttribute("LDM_Org_Reflectance", Reflectance);
    end;

    p13.Reflectance = 0;

    if p13.Material == Enum.Material.Glass then
        local SmoothPlastic = Enum.Material.SmoothPlastic;

        if p13:GetAttribute("LDM_Org_Material") == nil then
            local Material = p13.Material;

            if typeof(Material) == "EnumItem" then
                Material = Material.Name;
            end;

            p13:SetAttribute("LDM_Org_Material", Material);
        end;

        p13.Material = SmoothPlastic;
        local math_max_ret = math.max(Transparency, 0.35);

        if p13:GetAttribute("LDM_Org_Transparency") == nil then
            local Transparency2 = p13.Transparency;

            if typeof(Transparency2) == "EnumItem" then
                Transparency2 = Transparency2.Name;
            end;

            p13:SetAttribute("LDM_Org_Transparency", Transparency2);
        end;

        p13.Transparency = math_max_ret;
    end;
end;

local function __setInstanceState(p14: boolean, p15: userdata) -- Line: 87
    -- upvalues: __hide (copy), __restore (copy)
    local v16;

    if p14 then
        v16 = __hide;
    else
        v16 = __restore;
    end;

    v16(p15);

    for _, descendant in p15:GetDescendants() do
        v16(descendant);
    end;
end;

local function __pruneTracked(p17) -- Line: 97
    local v18 = {};

    for _, v in p17.__tracked do
        if v:IsDescendantOf(game) then
            table.insert(v18, v);
        else
            p17.__trackedSet[v] = nil;
        end;
    end;

    p17.__tracked = v18;
    p17.__insertsSincePrune = 0;
end;

return {
    Updated = function(u19: any, u20: boolean) -- Line: 112, Name: Updated
        -- upvalues: Lighting (copy), u2 (copy), workspace_Terrain (copy), __restore (copy), u1 (copy), __adjustInstance (copy), __pruneTracked (copy), __hide (copy), CollectionService (copy)
        u19.__tracked = u19.__tracked or {};
        u19.__trackedSet = u19.__trackedSet or {};
        u19.__enabled = u20;
        Lighting.GlobalShadows = not u20;

        for i, v in u2 do
            workspace_Terrain[i] = u20 and 0 or v;
        end;

        u19.__activeToken = {};
        local __activeToken = u19.__activeToken;
        local __tracked = u19.__tracked;
        local v21 = 0;

        for i = #__tracked, 1, -1 do
            if __activeToken ~= u19.__activeToken then
                return;
            end;

            v21 = v21 + 1;

            if v21 % 200 == 0 then
                task.wait();
            end;

            local v22 = __tracked[i];
            local v23;

            if v22:IsDescendantOf(game) then
                if u20 then
                    v23 = i;
                elseif v22:IsA("BasePart") then
                    __restore(v22);
                    v23 = i;
                else
                    v23 = i;
                end;
            else
                table.remove(__tracked, i);
                u19.__trackedSet[v22] = nil;
                v23 = i;
            end;
        end;

        if not u19.__trove then
            u19.__trove = u1.new();
            u19.__watchedLowDetail = {};
            u19.__insertsSincePrune = 0;

            local function __watchLowDetail(p24: userdata) -- Line: 182
                -- upvalues: u19 (copy), __hide (ref)
                if u19.__enabled then
                    local v25 = __hide;
                    v25(p24);

                    for _, descendant in p24:GetDescendants() do
                        v25(descendant);
                    end;
                end;

                local v26 = u19.__watchedLowDetail[p24];

                if v26 then
                    v26:Disconnect();
                    u19.__watchedLowDetail[p24] = nil;
                end;

                u19.__watchedLowDetail[p24] = p24.DescendantAdded:Connect(function(p27: userdata) -- Line: 189
                    -- upvalues: u19 (ref), __hide (ref)
                    if u19.__enabled then
                        __hide(p27);
                    end;
                end);
            end;

            u19.__trove:Connect(workspace.DescendantAdded, function(p28) -- Line: 155, Name: __trackInstance
                -- upvalues: u19 (copy), __adjustInstance (ref), __pruneTracked (ref)
                local v29;

                if p28:IsA("BasePart") then
                    v29 = p28:FindFirstChildOfClass("SurfaceAppearance") and true or (p28.Reflectance > 0 and true or p28.Material == Enum.Material.Glass);
                else
                    v29 = false;
                end;

                if not v29 or u19.__trackedSet[p28] then
                    return;
                end;

                u19.__trackedSet[p28] = true;
                table.insert(u19.__tracked, p28);

                if u19.__enabled then
                    __adjustInstance(true, p28);
                end;

                local v30 = u19;
                v30.__insertsSincePrune = v30.__insertsSincePrune + 1;

                if u19.__insertsSincePrune >= 500 then
                    __pruneTracked(u19);
                end;
            end);
            u19.__trove:Connect(CollectionService:GetInstanceAddedSignal("LowDetail"), __watchLowDetail);
            u19.__trove:Connect(CollectionService:GetInstanceRemovedSignal("LowDetail"), function(p31: userdata) -- Line: 174, Name: __unwatchLowDetail
                -- upvalues: u19 (copy)
                local v32 = u19.__watchedLowDetail[p31];

                if v32 then
                    v32:Disconnect();
                    u19.__watchedLowDetail[p31] = nil;
                end;
            end);
            u19.__trove:Add(function() -- Line: 200
                -- upvalues: u19 (copy)
                for _, v in u19.__watchedLowDetail do
                    v:Disconnect();
                end;

                table.clear(u19.__watchedLowDetail);
            end);
        end;

        for _, v in CollectionService:GetTagged("LowDetail") do
            local v33;

            if u20 then
                v33 = __hide;
            else
                v33 = __restore;
            end;

            v33(v);

            for _, descendant in v:GetDescendants() do
                v33(descendant);
            end;
        end;

        local v34 = 0;
        local u35;

        if u20 then
            u35 = not u19.__scanned;
        else
            u35 = u20;
        end;

        local function __newInstance(p36) -- Line: 217
            -- upvalues: u20 (copy), u35 (copy), u19 (copy), __adjustInstance (ref)
            if not p36.Parent then
                return;
            end;

            if u20 then
                local v37;

                if p36:IsA("BasePart") then
                    v37 = p36:FindFirstChildOfClass("SurfaceAppearance") and true or (p36.Reflectance > 0 and true or p36.Material == Enum.Material.Glass);
                else
                    v37 = false;
                end;

                if not v37 then
                    return;
                end;
            end;

            if u35 and (u20 and not u19.__trackedSet[p36]) then
                u19.__trackedSet[p36] = true;
                table.insert(u19.__tracked, p36);
            end;

            __adjustInstance(u20, p36);
        end;

        for _, v in u35 and workspace:GetDescendants() or u19.__tracked do
            if __activeToken ~= u19.__activeToken then
                return;
            end;

            if v.Parent then
                if u20 then
                    local v38;

                    if v:IsA("BasePart") then
                        v38 = v:FindFirstChildOfClass("SurfaceAppearance") and true or (v.Reflectance > 0 and true or v.Material == Enum.Material.Glass);
                    else
                        v38 = false;
                    end;

                    if v38 then
                        if u35 and (u20 and not u19.__trackedSet[v]) then
                            u19.__trackedSet[v] = true;
                            table.insert(u19.__tracked, v);
                        end;

                        __adjustInstance(u20, v);
                    end;
                else
                    if u35 and (u20 and not u19.__trackedSet[v]) then
                        u19.__trackedSet[v] = true;
                        table.insert(u19.__tracked, v);
                    end;

                    __adjustInstance(u20, v);
                end;
            end;

            v34 = v34 + 1;

            if u35 and v34 % 200 == 0 then
                task.wait();
            end;
        end;

        if u35 and __activeToken == u19.__activeToken then
            u19.__scanned = true;
        end;
    end
};