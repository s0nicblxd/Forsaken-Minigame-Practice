# Native first-time photosensitivity and sound warning

1. Stop Play and import `FirstWarningPort.rbxmx` into **ServerStorage**. Keep its name `FirstWarningPort`.
2. Open `Apply-First-Warning.command.luau`, paste its contents into Studio's Command Bar, and run it.
3. Start a fresh Play session.

The native Thanksgiving UPD warning GUI is preserved, including its text, images, layout, checkbox styling, fade timings, warning sounds, and five-second Continue countdown. Checkbox/Continue input uses Activated for mouse, touch, and gamepad. After the countdown, gamepad focus moves to Continue.

The loading script shows it after the player profile arrives and before game-system initialization and the existing title screen. That keeps title effects behind acknowledgement. The three options update the existing Epilepsy Mode, Sensitive Music Mode, and Sensitive SFX Mode settings through an independent server endpoint, which works before client Network initialization. Only those boolean values in the calling player's own profile can be changed.

Acknowledgement uses `PlayerData/Misc/HasDoneWarning`, added to the existing template as a BoolValue defaulting to false. It is saved and restored by the game's normal profile serializer; there is no separate DataStore. Previously existing accounts without the flag see it once after installing. After acknowledgement and a successful normal profile save, later joins skip it. Studio needs working profile persistence/API access to test this across sessions. If profile loading/saving fails, the flag cannot be guaranteed to persist; the warning may appear again.

To see it again for testing, reset only your saved `Misc.HasDoneWarning` value to false using the existing profile tooling. No reset command is included, to avoid accidentally erasing someone else's acknowledgement.

Original objects/loading source are backed up in `ServerStorage/FirstWarningBackup_*`. Stop Play and run the restore script to revert. Restore refuses to overwrite a loading source changed after installation. Reinstalling the same port is a no-op. Existing title/death/ghost/Azure sources are not replaced.

Verification:

- Exported native GUI subtree equals the donor XML, property for property; all references are internal/null and no SharedStrings are required.
- Four executable mocked Luau suites cover server validation, client countdown/options/returning-player behavior, actual PlayerData serialization round-trip, and installer rollback/idempotence/restore/order/preflight.
- All Luau sources compile and XML/ZIP parse checks pass.

No Roblox Studio rendering, real DataStore call, physical gamepad, or asset permission test was available here. Native sound IDs remain unchanged; if Studio reports an authorization error, replace those with accessible uploads as with the other imported sounds.
