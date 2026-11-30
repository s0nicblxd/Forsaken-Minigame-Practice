# Ghosts, death screens and rotating title

This combined package targets the supplied **FBMthanksgivingportalmostdone.rbxl**. Use it instead of the older Ghost-only installer. The supplied place has no live DeathScreen system, so the package installs that complete container rather than requiring it to exist. It also includes the corrected Ghost mesh shared-data records.

## Installation

1. Stop Play and save a copy of your place.
2. Extract **Ghost-Death-Title-Bundle.zip**.
3. Insert **GhostDeathTitlePort.rbxmx** into **ServerStorage**, retaining the folder name **GhostDeathTitlePort**.
4. Run all of **Apply-Ghost-Death-Title.command.luau** in the Studio Command Bar in Edit mode.
5. Save and start a fresh Play session.

The old `ServerStorage.GhostPort` import can remain; this installer reads the new `GhostDeathTitlePort` folder. You do not need to run the previous Ghost installer first.

## Behavior

- **Every death:** the native black death-screen UI appears, with its standard text, optional `DeathImage` artwork and death theme. This covers playable characters and lobby resets. It clears on respawn. Ghost characters are excluded.
- **First playable death per session:** the native animated death-choice scene offers **Lobby** or **Ghost** after the black screen. Both Survivor and Killer deaths qualify. Later deaths show the black screen without another choice. Lobby resets do not consume the first playable-death offer. The flag resets when rejoining, not when changing characters.
- The first choice survives the game's normal return to a lobby avatar. There is no global respawn hold or change to `Players.CharacterAutoLoads`. Choosing Lobby keeps/loads the lobby avatar. Choosing Ghost loads a lobby avatar if needed, then uses the validated Ghost join path and survivor spawn points. Invalid choices, duplicate requests and choices after an admin switches you into a playable character are rejected. The offer defaults to Lobby on timeout.
- **Death Screen Enabled** controls the black screen and the first-death scene. Turning it off during a scene clears the scene and requests Lobby. If it was off for the first playable death, that session's first-death opportunity is still consumed; turning it on later does not retroactively show the choice.
- **Title screen:** after the existing loading screen, the native donor title artwork appears while the camera slowly orbits the current arena. Click/tap or press a keyboard/controller button to continue. Input during the first half-second is ignored. Camera, field of view, mouse, movement controls and HUD return afterward. Character replacement closes the title safely.
- **Skip Title Screen** is added to the existing Settings interface, with normal validation/persistence and a default of off. Enabling it skips the title on the next join.
- The orbit uses the current map bounds. An optional BasePart named **FBTitleFocus** anywhere under `Workspace.Map.Ingame.Map` overrides the orbit focus. This port adapts the donor title artwork to an arena orbit; the donor's fixed lobby camera marker is not required.
- The prior Ghost implementation is included: lobby join/return, native ability controls/effects, world and invisible-wall collision, combat hitbox exclusion, status exclusion, survivor spawns and forced-character-switch cleanup. Generator features remain excluded. Haunt recipient scope and other missing original server internals remain reconstructed as described in the earlier Ghost package.
- Existing round, stats, balances, character intros/outros and uploaded character assets are not replaced. This does not restore round title cards or killer introduction cutscenes.

## Backups and checks

The installer prepares replacements and Settings defaults before live writes, preserves previous modules/templates in `ServerStorage.GhostDeathTitleBackup_*`, checks Loading/SettingsCatalog against the supplied place, and changes only the Ghost candidate exclusion in the current Hitboxes Source. It supports the older Ghost filter if already installed. Repeating the same installer is harmless. Failure during Source writes rolls back those writes; later unsupported Loading/SettingsCatalog edits are rejected before installation.

**Restore-Ghost-Death-Title.command.luau** restores the latest backup after Play is stopped. Preserve any later module/asset edits first; restoration refuses subsequent edits to the three patched Sources.

Four executable Luau suites exercise the actual death client/server controllers, title controller and installer against the supplied place's Sources. They cover once-per-session offers, both roles, lobby respawns, later black screens, settings, choices/timeouts, admin changes, ragdoll reparenting, title orbit/continue/skip, camera/control restoration, creating the absent DeathScreen, idempotence, rollback and restoration. Model checks verify unique object references, all shared mesh data and compilation of every embedded Source.

These are mocked service tests, not a Studio multiplayer playtest. Test one death as Survivor/Killer, each first-death choice in separate Play sessions, a second death, the death-screen setting, title continuation/skip and Ghost abilities with another player. Confirm native scene rendering on your map and public permissions for donor images/sounds/animations. The `SetDeathEffect` API remains available for compatibility; this package implements the requested default black screen and first-death scene, without separately porting execution-specific effect libraries.
