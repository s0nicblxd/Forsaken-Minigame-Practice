# Prebalance cleanup, title handoff and combat camera repairs

Apply after the existing Ghost/death/title port. This patch includes the user's latest decision: **keep the Ghost/Lobby choice on the first playable death per server session**. Lobby resets neither show nor consume that choice. Later deaths keep the black death screen. The death-choice controllers are not replaced or disabled by this installer.

## Install

1. Stop Play and save your place.
2. Extract **Prebalance-Cleanup-Bundle.zip**.
3. Run all of **Apply-Prebalance-Cleanup.command.luau** in Studio's Command Bar in Edit mode. **No model import is needed.**
4. Save and start a fresh Play session.

The installer accepts the supplied place's supported Sources and the earlier title-port variants. It stops before writing if any affected Source has unsupported newer edits. Existing command scripts, character configurations and uploaded animation/audio assets are retained. A repeat run is harmless.

## Included

- **Jason:** the playable Jason catalogs, skins and any corresponding rig folder are removed from their live ReplicatedStorage/ServerStorage catalog paths into the backup. The empty Jason favorites-template section is archived if present. Map decorations and another character's cosmetic models named Jason are not removed. A saved equipped Jason changes to **Slasher** when player data loads; owned/purchased records are preserved.
- **Achievements:** the existing sidebar menu opens a responsive **COMING SOON** placeholder, using its native frame/header styling. No achievement list or progress renderer is started. Achievement data and server tracking remain available for later work.
- **Quests:** the quest-menu module is inert, retaining its public methods without creating a button or loading its unavailable basement/location dependencies.
- **Command panel:** Force Next Map, Force Next Gamemode, Force Next Killer, Force Round End, Force Intermission End, Map Voting and Max Killer Cap are omitted from visible rows. Their server command scripts remain intact. Disable Timer and Friendly Fire retain their row names, show **Not your decision.** in red, omit Currently true/false text and cannot be clicked/executed through those rows. Other commands retain their controls. NoTimer and FriendlyFire remain fixed on by server rules.
- **Title screen:** the loading screen remains opaque until the native title cover is parented. A same-frame cover-ready handoff prevents the game view from appearing between loading and the title. The title uses the donor's animated noise, floating/mouse-responsive logo, entrance/exit fades, sound cues and transition effects. The previously requested high arena orbit remains: at least 200 studs above the highest map bounding point, including clearance for the native startup camera dip. Epilepsy Mode and Skip Title are respected. The original title assets already present in the installed model are reused.
- **Azure camera:** CreateCameraOffset now creates native per-character Vector3Value offsets instead of unused workspace values. A small client controller applies their sum to Humanoid.CameraOffset and clears it when values expire or the character changes. Enstrangle retains its existing 2.5-stud right/1-stud up offset and tween timings; existing golem offsets also work. Azure's behavior, damage, cooldowns and animations are not replaced.
- **Slasher Raging Pace:** the existing native activation tint runs first in the client branch, before animation-dependent calls, and is parented to the active camera. Its original pink/red/recovery colors, easing and timings remain unchanged. Replaced tint instances are cleaned up safely, and Epilepsy Mode keeps its reduced effect. Other ability behavior, balance and uploaded assets are preserved.

## Backup and validation

Backups live in **ServerStorage.PrebalanceCleanupBackup_***. **Restore-Prebalance-Cleanup.command.luau** restores the prior Sources and archived Jason assets with Play stopped. It refuses later Source edits or occupied asset destinations; preserve newer changes before restoring. Saved equipment already migrated from Jason to Slasher is not automatically reverted, but purchase records remain intact.

Executable Luau checks cover the full command-row renderer and placeholder, quest API behavior, fixed game rules and equipment migration, camera-offset factory/consumer, native Slasher tint stages, native title/loader handoff and SFX paths, lobby-reset/first-death behavior, installer idempotence, all eight Source-write failure positions, archival and restoration. All shipped scripts compile.

These checks use mocked Roblox services. They do not establish a visually verified 1:1 Studio rendering or public permissions for donor assets. Check the title on join, one lobby reset followed by a playable death, a second playable death, both first-death choices in separate Play sessions, the menu/command rows, Azure aiming and Slasher activation in Studio.
