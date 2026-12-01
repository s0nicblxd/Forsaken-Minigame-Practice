# Inventory status tooltip repair

Stop Play, paste `Apply-Inventory-Status-Fix.command.luau` into Studio's Command Bar, run it, then restart Play. No model import is required.

Inventory retained two references to the donor's `Modules.Schematics.StatusEffects` folder. This build's actual effects live under `Modules.StatusEffects`. Both references are corrected without creating duplicate status implementations or replacing the whole Inventory source.

The tooltip collector also validates returned status data and catches individual require errors, so an unrelated broken status module cannot abort all tooltips. Failed modules produce a warning identifying their path; they are not silently treated as working gameplay effects.

Original source is backed up as `ServerStorage/InventoryStatusBackup_*`. Stop Play and run the restore script to revert; it refuses to discard changes made after this repair.

Verification: all sources compile. Two executable mocked Luau suites cover nested status descriptions, helper modules without Data, broken module isolation, both corrected references, preservation of unrelated edits, repeat installation, restore, and no-write preflight. Live Studio tooltip rendering still needs checking.
