# Azure connected-grab camera side

Stop Play, paste `Apply-Azure-Grab-Camera.command.luau` into Studio's Command Bar, run it, then start a fresh Play session. No model import needed.

Changes the horizontal offset in `lcl_OnHomingStart` from -2.5 to +2.5 in both Azure Behavior copies. Height remains 1, depth remains 0, and the transition remains 0.3 seconds. The aiming offset, aiming transition, release cleanup, Golem camera and unrelated code are preserved.

Verified against FBMprebalancing: the resulting Behavior sources differ only by the removed minus sign in the connected-grab offset. Both modified Sources and installer/restore scripts compile. Camera framing still needs visual checking in Studio.

Original Sources are backed up under `ServerStorage/AzureGrabCameraBackup_*`. The restore script refuses to discard later Behavior edits.
