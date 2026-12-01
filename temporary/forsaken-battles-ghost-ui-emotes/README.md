**Superseded: use [Ghost Emotes V2](../forsaken-battles-ghost-ui-emotes-v2/README.md), prepared against FBMprebalancing.**

# Ghost UI and private emotes

Stop Play, paste `Apply-Ghost-UI-Emotes.command.luau` into Studio's Command Bar, run it, and start a fresh Play session. No model import is needed. Original Sources are saved in `ServerStorage/GhostUIEmoteBackup_*`; the restore script checks for newer edits before reverting.

Changes:

- Ghosts use the lobby-style menu visibility path. Sidebar hide requests cannot hide the normal menus while the local character is a ghost. Inventory description/status tooltips also work while in the Ghosts folder. Existing combat-spawn restrictions remain in place even though menus can be used.
- Emote selection resets on start/stop and character changes. Per-character input listeners are cleaned up. The server stops the old character's emote before cloning it into a ghost and clears inherited UsingAnimations. Natural animation completion and character removal also clean server emote state.
- Ghost animation emote audio is played locally on ghost clients only, with a spatial emitter on the performing ghost. It is not created as a public server sound. Other ghosts hear it at the usual configured distance; survivors, killers, and ordinary lobby players do not receive the audio event. New ghosts receive snapshots of ongoing ghost emote audio.
- Ghost emote client effects are sent only to ghosts. Server-side custom emote hooks do not run for ghosts, preventing those hooks from creating public sounds or gameplay objects. Consequently, emotes that depend on server-created custom props may have only their animation, audio, and client effects in ghost mode. Ghost actor voicelines remain unavailable; ordinary animation emotes are supported.
- Private audio stops on cancellation, character replacement, ghost-tag removal, or disappearance of the performing ghost. Its sound group follows the Emotes volume group (or Soundtrack if unavailable) and is exempt from the native living-world ghost muffle. Ordinary living-player emotes retain their existing sound and custom callbacks.

No hitbox/status immunity, collision groups, ghost abilities, balances, animation IDs, currencies, or combat permissions are replaced. The Inventory status-tooltip repair and unrelated custom Source edits are preserved by small, validated replacements.

Verification: five executable mocked Luau suites cover server emote behavior/recipient isolation, private audio lifecycle, sidebar/client selection handling, installer rollback/idempotence/restore/preflight, and the existing full ghost isolation/spawn/wall/cleanup suite using the changed GhostSupport source. All Luau sources compile. Live Studio animation playback, actual two-client audibility, device input, and physical menu rendering still need testing.
