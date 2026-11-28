# Jane Doe balance, pink Subspaced and n7 clone lifespan bar

Stop Play, save a copy, run Apply-Jane-Subspace.command.luau in Studio's Command Bar, save and restart Play. No asset import is required. This builds on the installed n7/Vee/global HUD update.

The installer validates eight Source targets before editing, preserves unrelated custom assets and IDs, backs up actual original Sources under ServerStorage, and rolls back if a write fails. Restore.command.luau restores the latest backup. Existing XP doubling, Malice removal, stun protection, client lifecycle repair, skins and animations are retained.

## Jane Doe

- Shatterpoint starts at base 20 reduced by 10% per additional living Jane. Counting explicitly includes a spawning Jane before Actors.CurrentActors registers them, and deduplicates rigs.
- All ability Shatterpoint gains are scaled once at the shared restore function by the same 10% stacking penalty, clamped to zero. The former Hatchet-only 8% adjustment is removed, preventing double scaling.
- Crystal Pitch permits Resonance on stun-immune killers, but rejects actively stunned or Dissonant targets. It credits killer-hit Shatterpoint only when ApplyStatus actually succeeds. Mixed hits preserve successful survivor/other-killer credit without crediting rejected targets.
- Crystal gain settles in the hitbox Ended callback after target processing.
- Holding Crystal Pitch no longer restores a frozen charge-start camera snapshot on every Heartbeat. Camera shake runs just after the normal camera update, and both the loop and release restore the latest pre-shake view. A replaced CurrentCamera is left alone.
- Crystal Pitch's global cooldown is 12s. Successful Resonance applies it, and a killer being stunned while Jane is alive starts or refreshes it, even if it is already active. The shared named attribute timer replaces its previous expiry on refresh.
- Hatchet Resonance stun durations are 2.25 / 3.25 / 4.25s. Each additional living Jane subtracts a flat 30% of the base duration, clamped at zero; zero-duration stuns are not submitted to the older status system.
- Hatchet's base Shatterpoint gains are 5 / 10 / 15 / 20 before stacking reduction. The Resonance status table and ability descriptions are updated consistently.

Health, max Shatterpoint, broken-shield recovery rules, prices/unlocks, assets, skins and animation IDs are otherwise preserved. The donor's incomplete server behavior is not substituted for working code.

## Subspaced

The existing effect explicitly chooses a white tint in EpilepsyMode/reduced-effects mode, producing grayscale with its desaturation. The repair uses the original pink tint Color3.new(1, 0.6, 1) in both modes. Reduced-effects brightness, contrast and camera-motion behavior remain intact; the setting is not disabled.

## n7 tracker

The prior update supplied countdown text above Clone. This adds a visible shrinking lifespan bar beneath that text, still above the ability icon. The server publishes the selected lifetime so the bar scales correctly for 10s normal/pathfinding clones and 5s cursor clones. Death, removal, timeout and HUD cleanup still hide/remove the tracker.

## Verification

All production Luau compiles. Runtime checks execute Jane's actual crystal-impact and shield-restore functions, covering successful/rejected Resonance, immunity versus active stun, completion-time gain settlement, 10% gain scaling, unregistered spawning counts, final Hatchet tiers, flat 30% stun scaling, zero clamps and repeated 12s cooldown refresh calls.

The actual HUD helper is exercised for full/half bars and countdowns at both 5s and 10s, recovery indicators, visibility and cleanup. The actual Subspaced tween properties are checked for pink at all three levels in both modes, retaining reduced brightness. Installer checks cover all eight expected outputs, repeat installation, mismatch rejection and write-failure rollback.

Live Studio visuals and multiplayer playtesting remain necessary.

Camera regression checks execute the actual render callback, Heartbeat restore and cleanup fragments with changing camera position/yaw across frames. They verify shake composition, post-camera render priority, retained release orientation and replacement-camera safety.
