# Noob rework, command panel and stamina recovery visuals

Stop Play, save a copy of the place, paste **Apply-Noob-HUD.command.luau** into Studio's Command Bar and run it. Save and restart Play. No model import is needed. This builds on the installed Jane/Subspaced/n7 tracker update.

The installer checks seven Sources before writing, backs up actual originals in ServerStorage/NoobHUDBackup_*, rolls back failed writes, and supports repeat installation. Restore.command.luau restores the newest backup. Both ReplicatedStorage and ServerStorage copies of Noob are patched. Existing animation, expression and sound IDs are preserved; additional sound slots use UPD IDs, which may need your permitted reuploads.

## Noob

- Cola grants Speed I for 7s. Its existing 50s cooldown stays unchanged.
- Slateskin cooldown 44s, active duration 6s, +1 hitbox priority while active. Removal restores previous priority, including an initially absent attribute.
- Natural expiry grants Speed II for 2.5s and retains its existing reward. Manual cancellation grants Speed I for 2.5s, starts the full cooldown, and creates a zero-damage, killer-only radial knockback hitbox (14-stud diameter, knockback 6), matching UPD's combat parameters.
- Shatter visuals use short-lived slate fragments and an expanding pulse, generated without external assets. These are a compatible reconstruction rather than an imported donor effect. They have no collisions or query participation.
- Expiry callbacks track their original status instance so an older cast cannot clear a newer one. Destroyed/dead rigs cannot consume the delayed buffs.
- Ghostburger cooldown 40s; Invisible IV and Undetectable I last 7s. At consumption it budgets 25% of missing health, minimum 6, capped at missing health, and delivers that budget over 7s as in UPD. It stops on death/removal/full health. Taking damage does not increase the original healing budget.
- New windup, stone loop/hit/footstep/end/shatter and burger-end sound slots are wired in. Existing eating/drinking animations and GhostburgerEffect are preserved. Sound access permissions still depend on your experience.

## Command panel

Uses the server-replicated Rank attribute when available, retaining existing access filtering and all server authorization. Corrects string/nil assignments to boolean Visible properties, default layout ordering and negative row ZIndex. Execute uses Activated for mouse/touch/controller input. One malformed command row no longer prevents creation of the panel toggle. Existing one-click icon semantics and M/ButtonStart shortcuts are retained.

## Stamina recovery visualizer

Uses the UPD template already imported by the previous HUD update. The bar's full-sized images receive animated transparency masks rather than compressing the Fill image. Recovery time smooths at the donor's dt*16 rate and uses a 1-second range with Quad-Out easing, plus the donor's running/idle gradient colors and background fade.

The center indicator preserves its authored position and reaches **20% of viewport width**, with height 0.5% of viewport height. At 1920px that is 384px wide. Its prior width depended on the small stamina text and divided recovery time by 3; a fixed 10x multiplier is not the correct fix. The added numeric “Regen” label is removed. The center stamina number remains under its existing setting. n7's 5s/10s clone tracker and the other GameplayPolish functions remain intact.

## Verification

All Luau compiles. Five runtime suites cover actual helper healing and priority cleanup, actual Noob callback cooldown/reward/old-timer handling, UPD HUD masks and viewport geometry with clone tracker regression checks, command panel startup and execution with strict boolean properties and a malformed row, and all seven installer outputs/idempotence/preflight rejection/write-failure rollback.

These are mocked runtime checks, not a live Roblox playtest. In Studio, verify Noob's three consumables, manual/natural/broken Slateskin, knockback against another player, permitted sound uploads, command menu mouse/touch input, and both stamina indicator settings at different screen sizes.
