-- Decompiled with Potassium's decompiler.

local u1 = {
    Off = {
        KillerAura = {
            Color = Color3.fromRGB(255, 0, 0)
        },
        SurvivorAura = {
            Color = Color3.fromRGB(255, 191, 0)
        },
        SpectatorAura = {
            Color = Color3.fromRGB(255, 255, 255)
        }
    },
    Protanopia = {
        KillerAura = {
            FillTransparency = 0.35,
            Color = Color3.fromRGB(255, 110, 0)
        },
        SurvivorAura = {
            FillTransparency = 0.85,
            Color = Color3.fromRGB(86, 180, 233)
        },
        SpectatorAura = {
            Color = Color3.fromRGB(255, 255, 255)
        }
    },
    Deuteranopia = {
        KillerAura = {
            FillTransparency = 0.35,
            Color = Color3.fromRGB(230, 90, 0)
        },
        SurvivorAura = {
            FillTransparency = 0.85,
            Color = Color3.fromRGB(0, 114, 230)
        },
        SpectatorAura = {
            Color = Color3.fromRGB(255, 255, 255)
        }
    },
    Tritanopia = {
        KillerAura = {
            FillTransparency = 0.35,
            Color = Color3.fromRGB(255, 0, 60)
        },
        SurvivorAura = {
            FillTransparency = 0.85,
            Color = Color3.fromRGB(0, 200, 200)
        },
        SpectatorAura = {
            Color = Color3.fromRGB(255, 255, 255)
        }
    },
    Achromatopsia = {
        KillerAura = {
            FillTransparency = 0.25,
            Color = Color3.fromRGB(255, 255, 255)
        },
        SurvivorAura = {
            FillTransparency = 0.9,
            Color = Color3.fromRGB(120, 120, 120)
        },
        SpectatorAura = {
            Color = Color3.fromRGB(200, 200, 200)
        }
    }
};

return {
    Current = "Off",

    Set = function(p2: table, p3: string) -- Line: 54, Name: Set
        -- upvalues: u1 (copy)
        p2.Current = not u1[p3] and "Off" or p3;
    end,

    GetEntry = function(p4: table, p5: string) -- Line: 60, Name: GetEntry
        -- upvalues: u1 (copy)
        return (u1[p4.Current] or u1.Off)[p5] or u1.Off[p5];
    end,

    Get = function(p6: table, p7: string) -- Line: 67, Name: Get
        local Entry = p6:GetEntry(p7);

        if Entry then
            Entry = Entry.Color;
        end;

        return Entry;
    end
};