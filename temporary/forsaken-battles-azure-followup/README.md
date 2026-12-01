# Azure follow-up

Apply after Prebalance Cleanup. Stop Play, open `Apply-Azure-Followup.command.luau`, paste its contents into Studio's Command Bar, and run it once. Start a fresh Play session. No model import is needed.

Changes:

- Camera offsets update before Roblox's camera step, follow character replacements, and use Azure's four-stud Golem offset as a fallback when the native tween has not been created. Existing native Golem and Enstrangle offsets still combine normally.
- Roblox ForceField visibility is suppressed during steady Golem control, after the existing five-second entry protection. New ForceFields are also hidden during that period. Switching back restores each field's previous visibility. Invincibility attributes, durations, and particle-based 2D effects are preserved.
- Black DeathUI is created synchronously on death; the existing quarter-second audio setup remains deferred. First playable-death Ghost choice, lobby reset handling, and the Death Screen setting are preserved.
- Vine attack outlines tolerate missing replicated references. Missing ambient sound cannot abort client vine creation. Server grabbing checks for removed roots and humanoids before using them.

Vines: these address identifiable failure paths in the supplied source. The reported error itself was unavailable, so this is not confirmation that its exact cause is fixed. Retest a fully grown vine against a living target; send the first red error line and stack if it still fails.

Verification: all supplied Luau files compile. Five executable mocked suites cover immediate black screen and settings, camera composition and respawning, shield transition/restoration, installer preflight/idempotence, and absent vine visual references. Roblox Studio rendering, replication, animation permissions, and a live vine grab still require in-game testing.

The installer validates all anchors before writing and preserves unrelated edits, including uploaded animation IDs. Original sources are stored in `ServerStorage/AzureFollowupBackup_*`. To revert, stop Play and run `Restore-Azure-Followup.command.luau`.

Installer compatibility revision: DeathScreen is patched at two small source anchors instead of comparing/replacing the entire module. Unrelated edits and Windows line endings are supported. The separately installed vine-height repair is preserved. Use this refreshed installer if the original stopped at `Unrecognized source: .../DeathScreen`.
