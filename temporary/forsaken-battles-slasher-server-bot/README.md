# Stationary Slasher parry tester

Start Studio Play, spawn as Guest, paste **Spawn-Slasher-Training-Bot.command.luau** into the **SERVER Command Bar**, and run it. It replaces the previous trainer and creates a real server Script so the bot shares the game's registered actors. No saved-place installer or extra import is needed.

## Test sequence

The bot stands still, about 4.5 studs in front of your starting position. Approach its **Test Raging Slash** proximity prompt and press **F** (or use the normal controller/touch prompt).

1. A visible **2 → 1** countdown runs.
2. Your current character's HP is restored to MaxHealth; the bot's HP also resets.
3. The bot enters Raging Pace, faces you, and performs **one enraged M1 Slash**.
4. It leaves rage after that hitbox finishes, including when Guest blocks the Slash and the native Hit callback is skipped. This explicitly exercises the requested post-rage protection window.
5. The existing **1.5-second lingering invincibility** remains, during which Guest's configured parry exception can be tested. The billboard shows the remaining time. This is the installed invincibility mechanic, not a new stun-immunity status.
6. The F prompt becomes available again once all bot protection/stun has cleared.

Block near the end of the countdown/Slash windup, then use Parry. The bot does not chase, automatically repeat attacks, or use Behead. Its root is anchored to make a stable fixture; stun state can still be tested, but knockback displacement cannot. Existing player status effects and overheal are not wiped by the HP reset.

## Lifecycle and safeguards

The launcher creates ServerScriptService.FBSlasherTrainingBot with explicit Server RunContext. Deleting it or Workspace.SlasherTrainingController stops the test, cancels an active hitbox and removes the NPC/actor registry entry. Running the launcher again replaces the previous host/controller. Stop Play removes runtime objects.

A living target must have a registered actor matching its exact rig; Guest also needs its OnHit callback. The bot waits if registration is missing instead of silently bypassing block logic. Only the player triggering the prompt is targeted. Duplicate presses are ignored while a trial is busy, and death/respawn during countdown cannot heal or hit an old character. Trials cannot overlap previous lingering/stun protection. Animation/sound IDs come from the existing Slasher Config; missing sound permissions are unchanged.

This changes only the training fixture. Player-controlled Slasher/Guest rules are not modified. The older bot link in ../forsaken-battles-slasher-repair/Spawn-Slasher-Training-Bot.command.luau contains the same current launcher.

## Verification

All production Sources and three test suites compile and pass mocked runtime checks. The actual fixture body is exercised for actor-registration waiting, stationary setup, F activation, two countdown steps before HP restoration, enraged Slash metadata/damage, guard-blocked versus landed hit endings, one 1.5s linger, waiting through stun before rearming, duplicate activation, repeated trials, respawn cancellation, and deletion during countdown. The launcher test verifies the exact embedded Source and replacement of the old server host/controller. The integration suite runs full Guest and Hitboxes implementations for Behead guard break, M1 block/parry arming, and an actual parry hit.

Live Studio prompt placement, animation timing and multiplayer behavior still need playtesting.
