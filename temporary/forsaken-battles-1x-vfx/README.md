# Mass Infection visuals

1. Stop Play in Studio.
2. Download `OneXMassInfectionVFX.rbxm`, then insert it into Workspace (right-click Workspace > Insert from File).
3. Paste all of `Apply.command.luau` into the Command Bar and run it.
4. Delete the imported `Workspace.OneXMassInfectionVFX` model, save, and start a fresh playtest.

Uses the UPD default 1x shockwave, including tornado meshes, lightning, particles, lights, welds, and original asset references. Both storage copies are updated. No Behavior/Config Source edits, balance changes, sound replacement, or skin-specific effects are included. Imported template contains no scripts. A fresh playtest is required because cached Config modules hold the old template reference.

Backups are stored as ServerStorage.OneXVisualBackup_* folders, with separate ReplicatedStorage and ServerStorage entries. To revert in Edit mode, delete each Config's new Shockwave and move the corresponding backup Shockwave to the Config referenced by its Target ObjectValue.

Validation: extracted model reparsed, 27 instances and PrimaryPart/internal references checked; installer compiled. Actual appearance and asset permissions require a Studio playtest.
