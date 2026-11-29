-- Decompiled with Potassium's decompiler.

return {
    Updated = function(p1, p2) -- Line: 3, Name: Updated
        game.TweenService:Create(game.SoundService:WaitForChild("SoundEffects"), TweenInfo.new(0.1), {
            Volume = p2 / 100
        }):Play();
    end
};