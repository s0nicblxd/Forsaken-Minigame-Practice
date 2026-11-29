# Nosferatu update and Hunter's Feast redirect repair

Stop Play, save a copy of the place, paste **Apply-Nosferatu-Update.command.luau** into Studio's Command Bar, run it, save and restart Play. No asset import is required. Keep the previously installed 150-HP killer baseline.

The installer preflights both storage copies of Config, Behavior and sv_Puddle (six Sources), preserves unrelated edits/assets, backs up the actual originals under ServerStorage/NosferatuUpdateBackup_*, and rolls back write failures. Repeat installation is safe. Restore.command.luau restores the latest backup and removes the added NosBalance module.

## Hunter's Feast

- Windup remains 0.23s; endlag 0.5 -> 0.4s.
- UPD base projectile speed 60 -> 30; redirect multiplier 1.5 in the supplied build -> 4, giving a redirected speed of 120. The user's log describes a previous 3x value; this saved build was older.
- UPD throw-animation playback speed 1.52 uses the existing uploaded track ID.
- Redirect queries can yield while collision/expiry destroys and clears the projectile table. The old callback then indexed nil frame.Position. The repair rechecks Running after cursor retrieval, resolves a fresh frame (or a valid projectile model frame), handles a zero/invalid aim direction, and safely declines a redirect if the projectile is gone. It never repopulates an expired projectile.
- Bat collision sound callbacks also tolerate missing projectile frame data and avoid destroying a cleared/dead projectile again.

## Cataclysm

- Bleeding II, Slowness II and aura reveal each last 7.5s. This build already used Bleeding II; its puddle durations were 5s rather than the older log's 6s reveal/slow values.
- A downcast final trail attachment is sampled after movement finishes, including the leftover distance shorter than ExplosionGap. Existing beam styling connects it to the previous point; duplicate endpoints are skipped.
- The final attachment always receives a pool even when its index misses the original every-third-point rule. Existing pool lifetime remains 12s.
- UPD's sv_Puddle is empty, so endpoint coverage is reconstructed from the requested behavior using the working local puddle implementation, rather than importing missing server logic.

## Bloodhook

- Pull speed 13.8 -> 16; failed-input speed 36.8 -> 40.
- Additional confirmed UPD values: cooldown 30 -> 24s and kick damage 20 -> 25. Close-range weak damage remains 3; initial hit damage remains 15.
- Self-penalty data includes UPD's BypassInvincibility flags. No global status-system rewrite is included.

## Ascension

- Dive windup 0.7 -> 0.6s.
- Missed Dive: Slowness III and Helpless I for 3s.
- Ending flight without Dive: separate Slowness III and Helpless I table for 4s. The actual no-dive exit function selects this table; Dive's path retains its own miss penalties.
- Existing penalty levels and invincibility-bypass metadata match UPD.

The ability descriptions reflect these final cooldown/duration values. The existing dive damage description is corrected to its already-configured 5 + 5–30 damage split. HP is not changed by the installer (reference Sources show the agreed 150). Survivor HP, skins, custom animation/sound IDs, shared combat modules and installed cutscene suppression are retained.

## Verification

All production Luau and three suites compile. Runtime checks execute the actual bat redirect callback plus helper for the cursor-yield destruction race, missing/model/fresh frame cases, zero aim and 120 redirect speed. The actual Config verifies final balance values and the 150 reference HP. The actual puddle factory/contact method verifies 7.5s Bleeding II/slow/reveal and debounce. Endpoint placement, beam connection, duplicate rejection and final-pool coverage at multiple trail lengths are checked. The actual end-flight function verifies the 4s no-dive table and separate Dive route. Installer checks cover six actual outputs, repeat installation, source mismatch rejection and rollback after an injected write failure.

Live Studio testing is still required for aiming replication, terrain edges/final trail appearance, QTE feel, animation timing and multiplayer status interactions.
