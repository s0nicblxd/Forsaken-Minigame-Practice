# Slasher update

Stop Play, save a copy, paste **Apply-Slasher.command.luau** into Studio's Command Bar, run it, save, and restart Play. No model import is required.

The installer checks all seven Source targets before editing, preserves unrelated edits and uploaded asset IDs, backs up actual Sources in ServerStorage/SlasherBackup_*, and rolls back failed writes. Repeating installation makes no further changes. Restore.command.luau restores the latest backup and removes the helper it added.

## Changes

- Normal Behead damage increases from 20 to 25. The current build already has 35 enraged Behead damage; that stays 35. JasonSpecialDay's 50/75 damage variant stays intact.
- All Gashing Wound hits use the initial 8x4x8 hitbox size. Existing follow-up placement, timing, damage divisors, targeting and hit callbacks remain intact.
- Raging Pace's existing invincibility remains for 1.5 seconds after rage ends, including when an attack ends it early. A new rage invalidates the previous expiry callback. Actor destruction invalidates pending callbacks and releases only the Raging protection source.
- Guest's **Parry** can hit through that new lingering Raging protection. Normal Punch and all other attacks remain blocked. Active Raging Pace protection remains intact. Concurrent execution, Gashing Wound, stun or other invincibility still blocks the parry: the exception requires the single remaining protection source to be Raging's live linger window. The invincibility attribute is never globally disabled for a parry.
- Behead cast during the 1.5-second recovery window after a **successful** Gashing Wound does not apply its self-Slowness. The decision is captured when Behead starts, so its windup does not expire the exemption. A missed Gashing Wound or a later Behead still applies the existing Slowness I for 2s; Behead kills retain their existing exemption.

The hidden Behead interaction is a compatibility reconstruction: UPD's server ability callbacks are incomplete, so its precise undocumented window cannot be verified from that file. The 1.5-second successful-Gashing recovery window uses the duration already present in the current build, rather than claiming an unverified UPD timing.

Both ReplicatedStorage and ServerStorage Slasher Config/Behavior and Guest1337 Behavior are patched. The shared Hitboxes change adds one server-side flag used by Guest's existing parry mode and changes only the invincibility gate. Existing damage rules, friendly fire, statistics, hit filtering, stun handling, cutscene suppression, skins and animation/sound IDs are preserved.

## Verification

All production scripts and four test suites compile.

- Actual shared Hitboxes module runs with active rage, its lingering protection, ordinary attacks versus parry, execution/stun overlap, the precise end boundary, and subsequent unprotected damage. Helper lifecycle checks cover fresh-rage timer invalidation, destruction, and a stale end call after destruction.
- Actual Slasher Behead callback checks 25/35 damage, normal self-Slowness, cast-time recovery exemption even when the windup crosses its deadline, expiry, failed-Gashing behavior, killing-hit exemption, and ending rage.
- Actual Config and hitbox expressions check normal/event damage variants, equal initial/follow-up dimensions, and Guest's parry-only bypass flag.
- Installer checks cover all seven expected Sources, repeat installation, mismatch rejection before writes, and rollback after a write failure.

These checks use mocked Roblox services. Live Studio multiplayer testing is still needed, especially overlapping protection sources and the reconstructed Gashing-to-Behead interaction.
