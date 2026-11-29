# Native Clone lifespan bar

Stop Play, run **Use-Native-Clone-Bar.command.luau** in Studio's Command Bar, save and restart Play. Apply this after the preceding Clone bar repair.

Clone now uses its ability icon's existing **Charges.Recharge** bar—the same widget Jane's Crystal cooldown uses. The custom overlay and numeric lifespan text are removed. Native position, size, color and styling are retained. It shrinks over 10s normally / 5s in cursor mode and hides when the clone dies, is removed or expires.

The component drives Clone's native ChargeDuration/CurrentRecharge/RechargeInverted fields and updates the existing fill from the server-time deadline. The server clone tracker and death/removal behavior are unchanged. Both n7 Created callbacks pass their actor into the component. No GUI instances or extra labels are created.

The installer validates three Sources, backs up originals under ServerStorage/N7NativeBarBackup_*, supports repeated installation and rolls back failed writes. Restore.command.luau restores the latest backup. Tests execute native-widget identity/styling, zero custom overlay creation, full/half 10s and 5s bars, death/expiry hiding, UI rebuilding and cleanup; installer tests check actual outputs, idempotence, preflight rejection and rollback. Live Studio appearance still needs verification.

The pasted CorePackages log names Roblox's PurchasePrompt/InExperienceShop/TopBar timeout chain; it does not identify a Clone tracker exception.
