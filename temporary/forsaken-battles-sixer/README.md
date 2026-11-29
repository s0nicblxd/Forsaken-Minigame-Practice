# Sixer / Guest 666 — both updates

Stop Play, paste all of `Apply-Sixer-Update.command.luau` into Studio's Command Bar, run it, save, then start a fresh playtest. Both storage copies are updated. No model import is required. Existing health, animations, sound IDs, and skins are preserved; reference snapshots use the agreed 150 HP baseline.

- Sprint 27.5; Manic Fixation caps 7% in chase / 12% outside chase, build/decay 0.12, brighter UPD color correction.
- Live collision capsule width/depth 2.5, matching the shared killer capsule, preserving its existing height. UPD still contained the old 3.5-wide template; the newer supplied log takes precedence.
- Blood Orbs attract twice as fast (maximum 70 versus 35), expire after 90s, and reduce other cooldowns without reducing Carving Slash.
- Eviscerate applies Slowness I for 2.5s on miss / 1.25s on hit. Hemorrhage applications last 100s.
- Pursuit holds 0.75–1.25s. Damage totals 30 below 1s, 35 below 1.25s, 40 at full charge. Charge time is no longer rounded upward for damage. The existing five-hit sequence splits this total evenly. Blood Hunt adds 5 total and floor(clamp(unhealable HP, 0, victim MaxHealth) × 0.15). Existing integer rounding is preserved.
- Miss recovery totals 1.4s measured from the miss report, including the existing 0.16s movement-stop delay, rather than adding another full recovery afterward. Client and server deduct elapsed time.
- Infernal Cry slows the caster by 25% through windup/endlag, uses UPD's 6.07–6.35 hitbox dimensions (approximately 8% smaller), and has the same size during Blood Hunt. Hunt hits still grant Speed I for 2s / Strength I for 6s; highlights last 11s.
- Blood Rush highlights cap at 15s / 150 studs and its cue plays globally. Blood Hunt speed remains 4%; stun no longer adds its former Slowness/Helpless penalties.

UPD's server ability callbacks were stripped. This ports verified Config/client values into the existing working server implementation. It does not copy UPD's unrelated LMS systems, skins, animations, or intro/outro presentation.

The installer checks all changes before writing, preserves unrelated Source edits and asset IDs, creates `ServerStorage.SixerUpdateBackup_*`, and rolls back failed writes. `Restore.command.luau` restores the latest backup. A Source mismatch stops installation without changes; send the current module if that happens.

Validation: four executable Luau suites cover charge boundaries and capped damage; actual native five-hit Pursuit callbacks and miss recovery; actual Eviscerate, orb collection/expiry, Cry size/buffs/slow and global Blood Rush audio; collision normalization; and installer idempotence, mismatch rejection, rollback and custom asset ID preservation. All production Sources compile. Tests mock physics, networking, rendering and animation clocks; multiplayer movement, effects and asset permissions still require a Studio playtest.
