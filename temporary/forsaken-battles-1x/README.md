# 1x1x1x1 update 3

Stop Play, paste `Apply-1x-Update.command.luau` into Studio's Command Bar, run it, save, and start a fresh playtest.

Ports the latest movement speeds, Mass Infection damage/timing/projectile and on-hit Speed, distance-scaled Entanglement, weaker pull, shorter status durations, Unstable Eye, and minion ranges/harvest duration. Mass Infection can damage and kill minions again. Uses 17s Mass Infection and 18s Entanglement cooldowns from the supplied logs. Preserves installed health (150 HP baseline), asset IDs, and existing gameplay integrations.

Both ReplicatedStorage and ServerStorage Sources are checked before changes. The installer creates a Source backup, rolls back failed writes, and supports repeat execution. `Restore.command.luau` restores the latest backup.

Validation: production Sources compile; five executable Luau suites cover actual server/client ability callbacks, native hitbox damage against minions, distance scaling, installer repeat runs, mismatch rejection, and rollback. Studio multiplayer, animation playback, visual placement, and asset permissions still need live testing. UPD server callbacks were incomplete, so this adapts the working server implementation rather than copying stripped callbacks.
