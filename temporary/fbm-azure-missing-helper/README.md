# Azure missing animation helper repair

Stop Play, paste `Repair-Azure-Missing-Helper.command.luau` into Studio’s Command Bar, run it, then start a fresh Play session.

Restores only the missing `ReplicatedStorage/Assets/Killers/Azure/Behavior/OptionalAnimations` ModuleScript using the existing Azure port’s helper. Does not replace Behavior, Config, animation IDs, or any other scripts. If the module already exists, the installer leaves it alone.

Both Luau files compile. Live Roblox Studio testing is still required. This fixes the missing-module error, not asset permissions or the separate DirectionalMovement warnings.

To undo, stop Play and delete only the OptionalAnimations module created by this repair.
