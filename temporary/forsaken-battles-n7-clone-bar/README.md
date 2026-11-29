# 007n7 Clone lifespan bar repair

Stop Play, save a copy of the place, paste **Repair-N7-Clone-Bar.command.luau** into Studio's Command Bar and run it. Save and restart Play. No model/GUI import is required. This repair builds on the installed n7/global update and Noob stamina-visualizer update.

## Result

A white shrinking lifespan bar and remaining seconds appear directly **above Clone's ability icon** while the decoy is alive. It starts full for the chosen duration: **10s normally** and **5s in cursor mode**. Killing/removing the decoy clears the bar immediately on the replicated state update; natural expiry clears it too. Owner death/removal removes the component and its event connections.

The old renderer searched TemporaryUI.AbilityContainer, but ActorNetwork puts the real ability icons in **PlayerGui.MainUI.AbilityContainer**. That wrong path prevented the bar from appearing. The new CloneLifetimeUI module attaches through 007n7's own client Created callback rather than PlayerInfoDisplay/stamina rendering. It locates the real Clone button and draws an overlay under its ScreenGui, outside the icon/container's clipping and list layout. Its position and width follow the icon's measured bounds, including when the UI resizes, hides, or rebuilds.

## Lifecycle

Server tracking listens for the clone's Died event, zero HealthChanged, Destroying, unparenting, owner death/removal, and timeout. Each tracker uses a monotonically increasing cast serial, so an old decoy's death or delayed timeout cannot erase the current decoy's display. Attributes publish the real chosen lifetime and server-time deadline. The UI reacts to attribute changes and renders the remaining fraction every frame. It removes all owned UI and connections on cleanup; repeated attachment is idempotent.

The obsolete clone renderer is removed from GameplayPolish.AttachHUD; stamina recovery geometry/colors and the other helper functions remain intact. Both ReplicatedStorage and ServerStorage 007n7 Behavior copies attach the component on the local client. Existing animation, expression, sound and model IDs are preserved.

## Installation safety

The installer validates three actual Source targets before writing and creates the new CloneLifetimeUI module. It backs up original Sources in ServerStorage/N7CloneBarBackup_*, supports repeat installation, and rolls back write failures. Restore.command.luau restores the latest backup and removes the added helper. A modified/unrecognized GameplayPolish is rejected before any changes rather than overwriting custom code.

## Verification

All production Sources and four test suites compile and pass mocked runtime checks:

- Integrated tracker/UI: the actual MainUI hierarchy, clipped icon/container, 10s/5s full/half bars, zero-health/Died/removal/timeout cleanup, stale cast callback isolation, relative screen geometry, UI visibility/rebuilding and owner cleanup.
- Actual 007n7 Created callback: attaches independently of PlayerInfoDisplay for the local owner only and cleans up on death.
- Stamina regression: existing viewport dimensions, eased gradient masks, full-size fill, center setting visibility, and cleanup remain correct without the old duplicate Clone renderer.
- Installer: three expected Source outputs, idempotence, preflight rejection and write-failure rollback.

Live Studio appearance and replication timing still need playtesting. Test a normal decoy and a cursor decoy, kill each before expiry, then respawn/switch characters and repeat.
