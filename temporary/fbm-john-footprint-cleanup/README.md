# John Digital Footprint cleanup

Stop Play, run Apply-John-Footprint-Cleanup.command.luau in Studio’s Command Bar, then start a fresh Play session.

Removes that John’s Digital Footprint puddles on death, rig removal/destruction, player departure, or actor destruction. Guards delayed arming and stomp positioning after cleanup. Other Johns’ puddles and existing balance/animation configuration are preserved. Both Behavior copies are patched when present. Already-applied patches are skipped.

Original sources are saved under ServerStorage/JohnFootprintBackup_*. To restore in Edit mode, copy the saved Behavior Source back to its OriginalTarget.Value. No models or helper modules are installed.

Both patched sources and installer compile; mocked lifecycle tests pass. Live Studio testing remains required.
