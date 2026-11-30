# Ghost spectator port

Apply after the Thanksgiving Settings and Profile/HUD packages. This is a first port for Studio testing, based on the supplied Thanksgiving client/assets and the uploaded gameplay reference. The original Ghost server scripts were absent from the dump; server support here is reconstructed.

## Install

1. Stop Play and save your place.
2. Download and extract `Ghost-Port-Bundle-v2.zip` (the original bundle is also replaced with the corrected model).
3. Insert `GhostPort.rbxmx` into **ServerStorage**. Keep the imported folder named **GhostPort**.
4. Paste all of `Apply-Ghosts.command.luau` into Studio's Command Bar and run it once in Edit mode.
5. Save and start a fresh Play session. While in the lobby, hold **F — Become a Ghost**. As a Ghost, hold **F — Return to Lobby**.

Use your existing ability keybinds: Fly = AltAbility1, Listen In = AltAbility2, Haunt = AltAbility3, Cheer = AltAbility4 (normally Q/E/R/T). The native touch icons and console bindings are retained. Haunt/Cheer use the donor's hold-to-aim, release-to-use controls.

The installer prepares the native asset/module replacements before live writes, patches only the Ghost exclusion in the current Hitboxes victim filter, and backs up replaced modules and the original Hitboxes Source in `ServerStorage.GhostPortBackup_*`. It preserves unrelated character configurations and uploaded animation/audio IDs. Repeating it with the same bundle is harmless. If the Hitboxes filter is unrecognized, it stops before writing. `Restore-Ghosts.command.luau` restores the latest backup and refuses to overwrite subsequent Hitboxes edits; preserve any later module/asset edits before restoring.

## Included behavior

- Ghost entry is available to a loaded, living lobby avatar in `Workspace.Players.Spectating`, regardless of round state. Active Survivors/Killers cannot join. There is no death-choice prompt, title sequence or generator feature.
- The player's lobby avatar is cloned with its accessories, placed at the existing **Survivor spawn points**, and kept in `Workspace.Players.Ghosts`. The native client applies Ghost translucency, animations, outlines, heartbeat displays, audio/view effects, flight and the ability bar. Other living players normally cannot see Ghosts.
- Fly keeps native movement and the height limit, with a colliding torso and a forward sphere sweep to stop flight through solid/invisible walls. Ghosts do not physically push playable characters and their parts do not trigger touch interactions. Recovery returns a Ghost near the void boundary to a usable survivor spawn.
- Listen In retains the donor's toggle, zoom/animation and changes to the Ghost view/audio effects. This does not add a voice-chat listening feature.
- Haunt validates a living Survivor/Killer target within 60 studs and a 30-second cooldown. It sends the donor reveal event **to that targeted player**, temporarily making the Ghost visible there. The native client plays the Haunt animation/sound and slows the Ghost for 2.5 seconds. Exact original server recipient scope is unavailable; targeted delivery is the reconstructed behavior.
- Cheer validates a living Survivor target within 120 studs, an allowed preset line and a separate 30-second cooldown. It delivers the donor encouragement message/visuals to that survivor. It adds no healing, stamina, currency or combat buffs.
- The shared Hitboxes candidate filter excludes the Ghost tag before invincibility, damage or contact callbacks. This prevents Ghosts from consuming hitbox contacts. The supplied Nosferatu Cataclysm, Noli Void Rush and Sixer Demonic Pursuit world casts also exclude `Workspace.Players`, which contains the Ghost folder. Ghosts cannot receive statuses, enter the combat actor registry through Ghost entry, or accrue combat time/kills/deaths from that entry.
- Existing combat spawn-pad requests are blocked while a player is a Ghost. An admin calling the native actor-creation API first clears the old Ghost state; direct Character replacement, reparenting and player departure also clean it up. Client removal stops Ghost animation/effects, flight constraints, aiming, sounds and return controls, and restores the reset button and view changes.
- The older Sprinting and ChaseThemes APIs are bridged within the Ghost client. Ghost sprinting does not consume stamina. Exhausted/character balance changes are untouched.

## Validation and remaining Studio checks

Four executable Luau suites cover the actual server implementation and native client movement helpers: join eligibility/survivor destination, independent cooldowns, invalid types/targets/ranges, targeted event delivery, status immunity, spawn-pad exclusion, leave and void recovery, admin switching, missing-spawn rollback, disconnect/wrapper cleanup, flight normalization/height/wall sweep, sprint boost/restoration, old heartbeat-layer calculation, production hitbox candidate filtering, installer idempotence/restoration and rejected/failed writes. All shipped and embedded Sources compile. Exported model object references are internal.

These are mocked service tests, not a Roblox multiplayer playtest. In Studio, check: join/return; both walking and flying against your map's invisible walls; Haunt/Cheer with a second player; Q/E/R/T plus mobile/controller input; resetting; forcing a playable character with commands; and dashing through a Ghost with Cataclysm, Void Rush and Demonic Pursuit. Verify the native effects look right on your map and that returning restores normal audio/camera/controls. Public permissions for the donor's sound, image and animation assets still depend on your experience; reupload restricted assets as usual. Custom damage code that bypasses the shared Hitboxes module needs a Ghost exclusion if it does not already limit itself to playable roles.

The original server behavior cannot be claimed as an exact match, particularly Haunt recipient scope and any undocumented ability side effects. No unverified combat benefits were added.
