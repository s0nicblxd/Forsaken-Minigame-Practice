# Ghost menus and emote repair V2 — FBMprebalancing

Use this version instead of the first Ghost UI/Emotes patch.

1. Stop Play. If the first Ghost UI/Emotes patch is still installed, run its restore script first. The supplied FBMprebalancing file already contains the restored versions.
2. Paste `Apply-Ghost-Emotes-V2.command.luau` into Studio's Command Bar and run it.
3. Start a fresh Play session. No model import is needed.

What was reproduced in the supplied client:

- After an emote finishes, CurrentEmoteIndex can remain set. The key then repeatedly sends StopEmote and never opens the wheel.
- Start can return before connecting its key listener if the emote menu was not built. The restored script contains both issues, so reverting the first patch does not repair them.
- Ghost menu construction waits for a combat actor even though ghosts intentionally have none.

The repair clears selection on completion/character startup and uses the actual UsingAnimations attribute to decide whether to stop an emote or open the wheel. It keeps input bound even when the initial menu is unavailable, allowing a later key press to build it. Mobile uses the current character and the same active-animation decision. Ghosts skip combat-actor waiting and can use equipped avatar emotes.

Normal lobby/survivor/killer server emote logic is preserved literally. The native handler adds only two early ghost dispatch checks; the independent GhostEmoteHandler does not register or replace the normal PlayEmote/StopEmote network callbacks. It handles ghost animation/audio separately. Server-side custom emote hooks are skipped for ghosts to prevent public sounds/gameplay objects; emotes depending on server-created custom props may lack those props in ghost mode. Ghost actor voicelines remain unavailable.

Ghosts can use lobby-style menus and Inventory tooltips. Existing ghost spawn/combat restrictions remain. Private emote sounds/effects go only to ghost clients, with spatial distance and cleanup on stop, character/tag changes, and disconnection. Ordinary living-player emote sound remains unchanged.

Verification:

- Reproduced the stale-selection failure with the complete native client Start/BuildMenu/input/selection/stop sequence, rather than only an isolated callback.
- Five mocked Luau suites pass: full wheel integration (including ghost/survivor switches and empty-to-available recovery), native/ghost server integration, audio isolation/cleanup, full existing ghost isolation suite, and installer rollback/idempotence/restore/no-write preflight.
- Independently confirmed that removing the two ghost dispatch lines yields exactly the uploaded native server handler.
- All Luau sources compile; ZIP integrity passes.

Roblox Studio rendering, actual keyboard/mobile input, animation asset permissions, and real two-client audibility were not executable here. Test the wheel in the lobby, play and stop an emote, become a ghost and repeat, then return as a survivor and repeat. If the wheel still does not open, run the optional `Check-Emote-Wheel.command.luau` in the CLIENT Command Bar during Play and send its three `[Emote wheel]` output lines. That check changes nothing.

Backups: `ServerStorage/GhostEmoteV2Backup_*`. Stop Play and run the V2 restore script to revert. Restore refuses to discard newer Source edits.
