-- Decompiled with Potassium's decompiler.

local TweenService = game:GetService("TweenService");
local GeneratorAmbience = game:GetService("SoundService"):WaitForChild("GeneratorAmbience");

local function isGeneratorAmbience(p1: userdata) -- Line: 12
    local v2 = p1:IsA("Sound");

    if v2 then
        if string.lower(p1.Name) == "generatorambience" then
            v2 = p1:FindFirstAncestor("Generator") ~= nil;
        else
            v2 = false;
        end;
    end;

    return v2;
end;

local function route(p3: userdata) -- Line: 17
    -- upvalues: GeneratorAmbience (copy)
    local v4 = p3:IsA("Sound");

    if v4 then
        if string.lower(p3.Name) == "generatorambience" then
            v4 = p3:FindFirstAncestor("Generator") ~= nil;
        else
            v4 = false;
        end;
    end;

    if v4 then
        p3.SoundGroup = GeneratorAmbience;
    end;
end;

local v5 = {};

for _, descendant in workspace:GetDescendants() do
    local v6 = descendant:IsA("Sound");

    if v6 then
        if string.lower(descendant.Name) == "generatorambience" then
            v6 = descendant:FindFirstAncestor("Generator") ~= nil;
        else
            v6 = false;
        end;
    end;

    if v6 then
        descendant.SoundGroup = GeneratorAmbience;
    end;
end;

workspace.DescendantAdded:Connect(route);

function v5.Updated(p7: table, p8: number) -- Line: 31
    -- upvalues: TweenService (copy), GeneratorAmbience (copy)
    TweenService:Create(GeneratorAmbience, TweenInfo.new(0.1), {
        Volume = p8 / 100
    }):Play();
end;

return v5;