-- Decompiled with Potassium's decompiler.

return {
    Updated = function(p1, p2) -- Line: 3, Name: Updated
        if p1.IsInitialized then
            require(game.ReplicatedStorage.Systems.Character.Game.Sprinting):BindKeybinds();

            return;
        end;

        p1.IsInitialized = true;
    end
};