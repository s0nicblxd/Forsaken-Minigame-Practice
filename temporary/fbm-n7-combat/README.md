# FBM 007n7 combat clones

Stop Play, extract the ZIP, run `Apply-N7-Combat.command.luau` in Studio’s Command Bar, then start a fresh Play session. No model import or new animation upload is required. The patch uses the available FBMprebalancing source layout, with small source edits that preserve unrelated changes and uploaded animation IDs. An incompatible source stops installation before anything is changed.

## Behavior

Inject cycles `Mode: Closest`, `Mode: Defend`, `Mode: Custom`. Each cast creates one combat clone and replaces that owner’s previous clone. c00lgui, Clone’s cooldown, its existing invisibility/undetectable cast effects, and its existing three-second cast ability lock remain intact.

- Clones have 30 HP, base movement speed 24, and deal 10 damage with a 1.8-second attack cooldown, 0.25-second windup, and 0.3-second hit window. Attacks use the shared MainAbility hitbox route, so the existing Guest block handler can recognize them. Owner, ghosts, lobby players, other clones and constructs are excluded as attack targets.
- The punch uses the current c00lkidd Config’s `Animations.Attack`, including your uploaded ID. Playback speed is `PunchWindup / 0.25`; with the supplied 0.1-second native windup this is 0.4×. Animation loading failures do not control the server damage timer. Idle/run use the owner’s resolved animation config.
- Closest attacks the nearest eligible survivor or killer, without a chase leash. Defend follows about five studs behind its owner, engages targets within 16 studs of the owner, and drops them beyond 24 studs. The clone also returns if it moves beyond that owner leash.
- Custom uses a mouse click or touch on a playable character. The server checks the ray, active owner, role, mode, request rate and camera-origin distance. Selection has a practical 5,000-stud ray length; its chase has no separate distance leash. UI-processed input is ignored. The red highlight and Clone icon exist only in the owner’s client UI. Retargeting never resets a timer.
- Closest/Defend start a ten-second lifespan when spawned. Custom starts its five-second lifespan at its first attack attempt, including an attempt that misses or is interrupted. Before that attempt its lifespan bar is hidden. It can still be killed during that waiting period. The existing native Clone lifespan bar is reused and cleared on clone death/removal.
- Each additional living 007n7 reduces lifespan by 10%, capped at 40% with five alive: minimum six seconds for Closest/Defend and three seconds for Custom. This count is snapshotted at spawn. Changing mode never extends a deadline: switching a waiting Custom clone to another mode uses its original spawn time, and switching back cannot restart it.
- Owner death, reset, departure, role change or actor destruction removes the clone and its tracking. Recasting removes the old clone. Delayed attacks and callbacks cannot revive it or clear a newer clone’s timer. Pathfinding runs on the server. Owner-only collision constraints avoid spawn overlap pushing the owner; map collision remains active.
- Survivor damage to marked combat clones is doubled in both existing shared damage routes, while killer/environmental damage and ordinary targets are unchanged. Existing Weakness/resistance calculations remain. Speed multipliers, including Guest’s successful-block slowdown, affect the clone.
- The existing combat-stat damage recorder credits clone damage to its living owner’s active session before lethal damage is applied. Stale or mismatched owner references are rejected. No new reward amounts are added.

The base ReplicatedStorage and ServerStorage Behavior/Config copies, shared DamageRules, Hitboxes, Util and CombatStatistics receive narrow edits. The new helper is `ReplicatedStorage.Modules.N7CombatClones` with a Rules child. Skin-specific Behavior overrides are not reworked in this pass.

## Verification and restore

Five executable mocked Luau suites cover rules/damage, actual controller lifecycle/attacks, actual client marker/input handling, actual combat-stat attribution, and installer rollback/idempotence/custom-edit preservation/restore. Every generated Luau file compiles. These checks cannot verify live Roblox physics, real pathfinding, animation permissions or visual punch alignment.

In Studio, test all three modes against survivors and killers; block an attack as Guest; retarget Custom during a swing; kill the clone before its Custom timer starts; reset/leave as its owner; and test multiple living n7s. Confirm the existing native bar and your uploaded c00lkidd animation display correctly. Console targeting is not added; Custom selection uses the requested mouse/touch interaction.

Original Sources are backed up under `ServerStorage/N7CombatBackup_*`. Stop Play and run `Restore-N7-Combat.command.luau` to restore the latest backup. Restore refuses to overwrite source/helper edits made after installation. Keep the backup until you finish testing.
