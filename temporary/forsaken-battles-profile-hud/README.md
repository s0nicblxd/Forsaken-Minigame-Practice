# Thanksgiving player list, profiles and side HUD

Apply after the Thanksgiving Settings rebuild and the existing combat statistics port.

## Install

1. Stop Play and save your place.
2. Download/extract `Profile-HUD-Bundle.zip`.
3. Insert `ProfileHUDPort.rbxmx` into ServerStorage. Keep its folder named `ProfileHUDPort`.
4. Run all of `Apply-Profile-HUD.command.luau` in Studio's Command Bar.
5. Save and start a fresh playtest. Keep the backup/import while testing.

The installer backs up the previous PlayerList and PlayerInfoDisplay trees, Settings/Profile templates and the two edited Settings Sources under `ServerStorage.ProfileHUDBackup_*`. It prepares the replacements before live writes, rejects unsupported SettingsCatalog edits, rolls back failed writes, and supports repeat execution. `Restore.command.luau` restores the most recent backup; preserve later edits before restoring. Saved profile preferences remain in player data even if the UI is restored.

## Included

- Native classic and minimalist player lists: avatar/character renders, equipped-character information, collapse/expand behavior, profile opening, input navigation and AFK labels. The displayed second stat is **Total Kills across both roles**, read from `Stats.General.TotalKills`; currency uses `Stats.Currency.Money`. Remote rows sort by kills. The invitation button remains available without inventing an XP reward.
- Native desktop/mobile profiles and automatic layout selection, equipped survivor/killer renders and levels, hover/tooltips, three editable showcase slots, achievement/stat picker, search and cosmetic background picker.
- Showcase choices use FB's Time Played, In-Game Time, Total Kills/Deaths, role Kills/Deaths, best role survival times and best role killstreaks. Default slots are Time Played, Survivor Kills and Killer Kills. The existing Stats menu/counters, character balances and reward systems remain intact.
- Server-owned validation and persistence for showcase/background edits; completed-achievement checks; duplicate/invalid/oversized choices rejected; per-player update rate limits. Profile defaults are added to the existing native data template and save through the existing PlayerData store.
- Profile level-privacy settings replicate to player attributes and are respected by the new profiles. AFK status has dedicated sync/update endpoints. Original Forsaken staff badges/developer backgrounds and profile moderation buttons are omitted; existing game administration remains in the command panel.
- Profile backgrounds use available map artwork from the game's existing map Configs. All available background artwork is unlocked for this fighting game; there are no round-win requirements. If maps lack a supported `RenderImage`/`Image`/`render_image` asset ID, the default Lobby background remains available.
- Native in-game health/stamina presentation, Side/Stacked/Icons survivor roster, center health counter and size setting, stamina size/counting, held-item indicator and dynamic stamina-recovery visuals. Center recovery retains the native maximum width of 0.2 viewport width (`fraction / 5`).
- Compatibility for the existing Sprinting module, which lacks the newer recovery-change signal, and optional removed ServerList/EventBar references. Exhausted keeps a red stamina display. Character abilities and their independent Haste/Pulse/Clone cooldown trackers are not replaced. The existing left menu sidebar retains the prior exclusions.
- Settings integration: Player List Style = Classic / Minimalist; Player Info Layout = Auto / Desktop / Mobile. Existing preferences are retained. Center health/profile layout settings now drive the installed features. Center stamina sizing is handled by the new HUD, replacing the earlier additional UIScale handler to prevent double scaling.

## Verification and limits

All seven model scripts and the shipped controllers/installers/tests compile. Direct module dependencies were checked against the current game's paths plus installed modules; model object references are internal. Four executable suites exercise the native showcase implementation and its achievement lookup fix; profile endpoint validation/rate limits/privacy/AFK and profile value roundtrip; installer defaults, idempotence, Source rejection, injected-write rollback and restoration; native kill/money rendering/order and recovery geometry/expiry.

These use mocked Roblox services and selected native renderer functions. Full Studio rendering, touch/controller focus, public asset access, native initialization timing and published-server persistence still need live checks. No full multiplayer Studio playtest is claimed.

Test opening your own and another player's profiles; desktop/mobile layouts; both list styles; changing/clearing showcase slots; selecting only earned achievements; background changes and rejoining; level privacy; AFK labels; kill counts after combat; health/stamina counters; Exhausted; roster styles; and the existing Helperbot/n7 ability indicators.

Ghost gameplay, haptics, voice selection and unrelated Settings feature backends are outside this package. This does not make the earlier Settings port an exact complete match to Forsaken's undisclosed server settings schema.
