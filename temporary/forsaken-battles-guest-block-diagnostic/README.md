# Trace Guest's live block/parry dispatch

The saved Guest behavior and shared Hitboxes pass an integrated test: Behead breaks block and takes 60% raw hit damage; M1 is ignored, opens a one-second parry window, and the actual Punch callback becomes Parry and hits the attacker. The reported live symptoms differ, so this tool identifies the active code path before another behavior change.

1. In Studio Play, spawn as Guest and start the Slasher training bot.
2. Paste Trace-Guest-Block.command.luau into the SERVER Command Bar and run it.
3. Block an M1 and a Behead within 45 seconds.
4. Send the Output lines beginning `[Guest block trace]`.

The trace reports actor registration, the active hitbox/OnHit source, incoming ability/projectile tags, block lock state, OnHit results, and the remaining parry window. It observes the existing callbacks and preserves their arguments, return values, damage, statuses and cooldowns. It restores original callbacks after 45 seconds or when Workspace.GuestBlockDiagnostic is deleted. Re-running replaces the prior observer. Nothing is saved into script Sources.

The tool needs the running session because a saved file alone cannot establish which cached module or actor instance handled a hit. In addition to this trace, the stored Slasher Behavior was found to lack M1 metadata present in the replicated copy; that difference is recorded for the subsequent repair, but it does not by itself explain the confirmed bot symptoms.

Validation: all three Luau files compile. The integrated baseline exercises the actual full Guest and Hitboxes modules for Behead damage/block break, M1 ignore/parry arming, and an actual parry hit. The diagnostic runtime test repeats that sequence with the observer installed and checks that timeout and manual removal restore both callbacks.
