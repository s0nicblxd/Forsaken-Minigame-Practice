# FBM combined combat foundation fix

Stop Play, paste `Apply-Combined-FBM-Fix.command.luau` into Studio's Command Bar, run it, and start a fresh Play session. No model import is needed. This package is the agreed bugfix/foundation pass; the character balance draft is not implemented here.

## Grab cleanup and Sixer/Azure interaction

`GrabOwnership` reserves the grabbing character and victim while a grab is active. It refuses ghosts, dead/removed rigs, already reserved characters, AzureGrabbed victims, executing victims, anchored characters, and targets currently in Demonic Pursuit. Sixer can begin his own successful grab while his own pursuit state is active.

Sixer's Demonic Pursuit binds cleanup before the cutscene begins. Disconnect, death, character replacement/removal, interrupted animation, and an eight-second fail-safe remove its owned anchor/NoItems/invincibility/movement locks. Cleanup preserves independently owned locks. The victim is released for new grabs after the final attack, while Sixer remains reserved through his native endlag. If that victim enters a new Azure grab, a delayed cleanup from the old Sixer grab cannot reset their movement or clear the newer ownership token. Normal successful completion retains the original NoItems duration, damage timing, ragdoll launch, and endlag.

The active ReplicatedStorage Azure Enstrangle implementation acquires the same ownership lease and connects it to its existing comprehensive cleanup. Its normal timing is unchanged; a 45-second technical fail-safe covers unexpected script/animation failure. The older ServerStorage Azure copy receives an entry guard against overlapping captures. Both Sixer copies receive the pursuit repair. The existing creature-specific animation IDs and recent grab-camera side fix are preserved.

## Status effects

The shared status engine already uses role-neutral Player/Model subjects; it has no blanket killer/survivor application restriction to remove. This patch explicitly rejects dead/ghost/missing-humanoid targets and clears stale statuses on dead, removed, ghost, or replaced characters. Hemmorhage assistance accepts living survivors or killers and excludes ghosts. Resistance/Vulnerable removal destroys only the corresponding owned modifier instead of creating a temporary 1% modifier.

This does not enable every ability's future cross-role target filter, modify status strengths/durations, remove deliberate immunities, or implement the later support toggles.

## Playable character collisions

`CombatCollisions` enables Survivors↔Survivors, Survivors↔Killers, and Killers↔Killers physical group collisions. It configures existing/new native CollisionHitbox capsules as collidable and QueryHitbox parts as queryable/noncollidable. Missing capsules are created through the existing Util:AddHitboxes path with actor configuration when available. Native sizes are retained.

Ghosts, spectators, world/ghost collision groups, and unrelated objects are not assigned new groups. Setup is not repeated every heartbeat, so grab/ragdoll code can temporarily disable collisions and restore them normally. This provides collision bodies for the future Guest/SK8 interaction; it does not implement that ability's block/crash balance change yet.

## Unearthing and command labels

Both Azure Behavior copies lose only the explicit GolemFissure/Unearthing self movement multiplier (`Stimpy`, 0.01). Windup, damage, geometry, endlag, aiming and other abilities remain unchanged.

The two locked command rows retain their disabled behavior and text. Their Execute border image/background are hidden, the text becomes slightly larger in scaled and unscaled layouts, and red changes to RGB(255,48,60). Other command rows are untouched.

## Verification and restore

Seven executable mocked Luau suites pass: grab ownership/lifecycle; playable collisions; shared statuses; modifier cleanup; actual Sixer heartbeat integration; label styling; and installer compatibility/rollback/idempotence/restore/no-write preflight. All modified Sources, helpers, installer/restore scripts, and tests compile. The installer was checked with the latest connected-grab camera sign and unrelated custom Source edits present.

Roblox Studio multiplayer physics, collision feel, animation permissions and visual framing were not executable here. Playtest with two clients: leave/reset during a Sixer grab, try Azure against charging/holding Sixer, chain a new Azure grab after Sixer releases a victim, walk the playable roles into each other, and confirm ghosts still pass through players. Check Unearthing movement and the two command labels as well.

Original Sources are backed up in `ServerStorage/FBMCombatFoundationBackup_*`. Stop Play and run the restore script to revert. Restore refuses to discard edits made after installation. Collision matrices are modified only during Play, so stopping/restarting Play clears that runtime state.
