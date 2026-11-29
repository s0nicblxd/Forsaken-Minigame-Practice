# 150 HP baseline for playable killers

Stop Play, save a copy of the place, paste **Apply-150-Killer-HP.command.luau** into Studio's Command Bar, and run it. Save and restart Play. Newly spawned playable killers start at **150/150 HP**. Survivor health stays unchanged.

The installer updates the base Health entry in killer Configs in ReplicatedStorage and ServerStorage, including existing killer-skin Health overrides. It also normalizes returned Config table event-day Health assignments, so Slasher's special-day variant cannot restore its old 3000 HP. Runtime actor creation clamps killer Config.Health to 150 immediately before the existing Humanoid MaxHealth/Health setup, after skin/config selection. This also covers future playable killers and skins at spawn.

It does not rewrite survivor Configs, NPC/minion health, training-bot health, damage, cooldowns, assets, or survivor balance. The shared actor spawn guard explicitly checks ActorType == "Killer". Temporary health effects and other character mechanics are outside this baseline change.

Config changes are computed from current Source and limited to its first Health field and returned-table Health assignments; unrelated uploaded asset IDs/edits remain intact. Only killer asset/skin roots are visited. Unsupported Health syntax or an unrecognized actor health-setup fragment fails preflight before any Sources are written. No Config modules are required/executed by the installer.

Actual originals are backed up under ServerStorage/Killer150HPBackup_*. Re-running makes no further edits. Write failures restore previous Sources. Restore.command.luau restores the latest backup; save/restart Play afterward.

Validation: all Luau compiles. Runtime checks cover config/event expressions, comments/assets/minion fields, repeated transformation, normal/event HP variants at spawn and unchanged survivor HP. Installer tests use the supplied build's 24 killer/skin Configs plus its actual Actors source, check survivor/NPC sentinels, idempotence, preflight rejection and injected write-failure rollback. Live Studio verification should confirm 150/150 after spawning different killers, including a skin, and the usual HP when spawning a survivor.
