# Azure vine height repair

Stop Play. Paste `Apply-Vine-Height-Fix.command.luau` into Studio's Command Bar and run it. Start a fresh Play session. This works before or after Azure Follow-up; it does not require reinstalling that bundle.

The reported `sv_Vine:177` error is a missing `HitboxHeight`. The supplied config contains length 20 and width 10 but no height. The newer behavior divides that missing height by two before it can aim or create its attack. This repair uses the older implementation's two-stud height as a default for aiming, the telegraph, and the damage hitbox. Positive numeric custom heights remain supported.

Other vine lifecycle fixes and uploaded asset IDs are preserved. The older ServerStorage implementation already hardcodes height 2 and is left unchanged. All targets are checked before writes. Original sources are backed up in `ServerStorage/AzureVineHeightBackup_*`; stop Play and run the restore script to revert.

Verified: Luau compilation; reproducing the original nil division; default and custom dimensions; original and prior-patch compatibility; preserving unrelated edits; repeated installation; incompatible-source preflight without writes. Live Studio grab testing remains necessary.

The log also reports asset permissions, which this source fix does not grant:

- Sounds: `140497149694034`, `140416853347238`.
- Animation: `106192989997940`.

Use assets owned by or shared with the experience, then update their IDs. These permission warnings are separate from the server's missing-height error.
