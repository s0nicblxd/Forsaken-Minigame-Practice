# Slasher/menu repairs and updated block-training bot

## Install the saved-place fixes

Stop Play, save a copy of the place, paste **Repair-Slasher-Menus.command.luau** into Studio's Command Bar and run it. Save and restart Play. This repair builds on the installed Slasher update and Noob/menu update.

The installer validates both Slasher Behavior copies and ModPanel before writing; backs up actual originals under ServerStorage/SlasherRepairBackup_*; rolls back failed writes; and safely handles repeated installation. Restore.command.luau restores the latest backup and removes the helper it added. Existing asset IDs and unrelated code are preserved.

### Gashing Wound / TwoTime

The hit callback used `target.Humanoid` and `target.HumanoidRootPart` after animation setup, when a respawning/replaced target can have lost those children. It now rejects a target missing its Humanoid/root at entry, retains the validated references across animation loading, accepts a nil animation track, guards the later parent lookup, and safely handles an absent Map.Ingame when scanning the optional tripmine achievement. Initial/follow-up hitbox sizes, damage and the previous balance patch stay intact.

### Command panel button

The previous repair corrected command rows but left the old TopbarPlus one-click/deselection route in place. The command entry now uses a native TextButton with a direct Activated connection to the existing menu. It has its own high-display-order ScreenGui, rounded topbar styling, and mouse/touch/controller activation. It retains the existing rank eligibility, server authorization, command rows and M/ButtonStart shortcuts. Reattachment replaces the prior button rather than accumulating duplicates. This changes only the command entry button, not other topbar controls.

### Raging Pace red tint

UPD's normal startup flash is retained. The old code entirely omitted that effect when EpilepsyMode/reduced effects was enabled. That mode now gets a gentle red fade on the current camera: no saturation/contrast/brightness flash, and no shaking added. It fades back to white and is automatically removed. This is the startup presentation effect; it does not change Raging Pace's invincibility or the Guest parry exception.

## Run the bot during Play

Start Play and use the **SERVER** Command Bar. Paste **Spawn-Slasher-Training-Bot.command.luau** and run it. It creates Workspace.SlasherTrainingController and follows a living player. Its TargetPlayer attribute can select a username. Delete the controller to stop it, or run the script again to replace the previous bot.

The bot entry in this folder has been replaced by the current launcher. It creates a real ServerScriptService Script rather than running gameplay modules directly in Command Bar context. The previous direct version could not resolve the live Guest actor, skipping OnHit, guard break, and parry arming. See [the server-bot repair](../forsaken-battles-slasher-server-bot/README.md) for current implementation and verification.

It retains M1/Behead 50/50 training, current Slasher damage, and AlwaysRaging enabled by default. Disable that controller attribute to test the ending/linger window. A registered target actor is now required before attacks; stale or missing actors are not treated as successful blocks.

## Verification

All production Luau and five runtime suites compile. Tests execute the actual Gashing hit callback with a missing Humanoid, a target losing Humanoid/root/parent during animation loading, a nil loaded animation and a missing Map.Ingame. Client helper tests exercise native button activation/reattachment and reduced-effects tint/fade/cleanup. Full ModPanel tests retain rank filtering, malformed-row isolation, command dispatch and keyboard toggling. The entire bot runs with script=nil, spawns a rig, delivers current 25/35 damage budgets, handles rage/linger, and removes its actor/rig on controller deletion. Installer tests cover three actual source outputs, repeat installation, preflight rejection and rollback on a write failure.

Live Roblox mouse/touch hit testing, screen placement, tint appearance, and multiplayer respawn timing still need Studio testing.
