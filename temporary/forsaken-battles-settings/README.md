# Thanksgiving Settings — UI, catalog and persistence port

This is a working first pass for steps 1–2, **not a verified, complete copy of every current Forsaken setting**. The donor contains the client UI but no server Settings template. The screenshots confirm many titles/options, but do not establish every dropdown choice, original default or slider range. Read the limits below before installing.

## Install

1. Stop Play and save your place.
2. Download `ThanksgivingSettingsPort.rbxmx`. Right-click ServerStorage → Insert from File. Keep the imported folder named `ThanksgivingSettingsPort`.
3. Paste all of `Apply-Settings.command.luau` into the Studio Command Bar and run it.
4. Save and start a fresh playtest. Retain the backup and import while testing.

The installer replaces only the Settings menu tree, adds two shared helpers, updates the Settings template, and makes five small Source patches: settings request validation, loaded-data normalization, spectating bindings, No Head Movement, and stamina counting. It checks all patches before writes, preserves unrelated edits, backs up the original trees/Sources, and rolls back failed writes. Reapplying is a no-op. Use `Restore.command.luau` in Edit mode to restore the latest backup. Preserve later edits before restoring.

## Included

- Donor category/sidebar layout, subsection navigation, search/empty-state presentation, redesigned checkbox/slider/dropdown/text/keybind controls, changed-value indicators, individual resets, Reset All confirmation/progress, touch/controller popup handling and responsive layouts.
- 108 catalog entries based on the screenshots and supplied client references. Nametag options are verified: On Hover / Distance Dependent; Percentage / Health; Survivor Name / Username / Health. Emote Camera, Survivor UI layout, Bloodhook visuals and colorblind options use the confirmed choices/source references. Player Info Layout uses the client-supported Auto / Desktop / Mobile choices.
- Existing defaults, numeric limits, valid preferences, asset IDs and saved values are retained where available. Preferences load through the native PlayerData store and survive normal save/rejoin. Out-of-range or invalid loaded values normalize to the configured default.
- Obsolete/excluded options are hidden from the menu; their legacy values remain stored so unrelated gameplay code and existing saves are not broken. Controller bindings remain visible on their device. Spectating and combat can share keys intentionally.
- New verified setting handlers include the color adjustments/filter, UI scale, ping display, ambience volume, voice-filter bypass, sensitive SFX, sound indicators, accessory transparency, zoom and drop-item bindings. Ambience routing creates its missing subgroup without waiting forever. Center stamina sizing, count-by-one, No Head Movement and spectating rebinding are connected to the existing systems.
- Server settings requests accept only the requesting player's allowed Settings ValueBases, reject stats/currency/unrelated instances, invalid types, invalid options, nonfinite numbers and invalid/device-inappropriate keybinds. Resets use server definitions.

## Limits and later features

- **Player List Style and Voice Type are not added yet:** their complete choices were not supplied or confirmed. No choices are invented for them.
- **New slider defaults/ranges are not all verified official values.** Existing template defaults/bounds take priority. New fields use neutral/compatible defaults and bounded ranges; UI Scale and color-adjustment limits follow the supplied handler clamps. These new-field defaults can differ from Forsaken. Starred screenshot values are not treated as original defaults.
- Options for Ghost effects, haptics, the new console wheel, profile layouts, inventory skin renders, center health display, newer chase-theme behavior, Bloodhook arrow visuals and killer health tags are **preferences prepared for their separate feature ports**. Their descriptions identify this. This package does not implement those feature backends, replace character kits, or overwrite the existing HUD/profile modules wholesale. Several other consumer integrations still need verification before the entire Settings feature set can be called complete.
- Generator, malice, monetization, round-only betting/LMS and cutscene controls remain excluded for FB. Free VIP title visibility remains an ordinary preference.
- Custom assets are preserved. Sensitive SFX only has the donor's known replacements; custom replacement IDs/skin coverage require a live check.

## Validation

All 58 scripts in the imported model, the installers/catalog/tests, and the five patched native module references compile. Three executable suites cover catalog/default/preference preservation and value roundtrip; server validation and reset payloads; native Rows changed-value handling; spectating key selection; installer repeat runs, mismatch rejection, injected Source-write rollback and restoration. Physics, UI rendering, real networking, published-server datastore persistence, touch and controller navigation require Studio/live testing.

Check search/categories, one setting of each row type, reset/Reset All, keybind capture, switching input devices, rejoining, custom IDs, No Head Movement, stamina size/counting, zoom, spectating and the existing combat HUD. None of those live checks have been claimed as completed here.
