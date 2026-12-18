# Personal Slasher practice • Studio only

Use your uploaded FBM.rbxl (with SlasherSupport and the Guest hitbox changes). No installation or publishing needed. Start a solo Play test, spawn as a Survivor in open space, switch to Server and paste the entire contents of Start-Practice.command.luau into the Command Bar. It starts a real server script with the server actor registry. Running it again replaces the current trainer including the old stationary tester. Never run in Edit mode. Stop Play to discard all changes.

The two-second lead starts on spawn. Default Hard. Change attributes on Workspace.SlasherTrainingController in **Server** Explorer during Play.

| Attribute | Use |
|---|---|
| Difficulty | Easy, Normal, Hard or Nightmare. Observation lag of 650, 400, 250 or 150 ms, plus server tick time. |
| Paused | Stops movement and attacks. Status timers and cooldowns continue. |
| Reset | Set true to heal both, reposition the bot and restart its cooldowns. Wait for stun to clear. Retains learned tendencies and your existing ability cooldowns/statuses. |
| UseSlash, UseBehead, UseGashingWound, UseRagingPace | Toggle individual moves for drills. |
| Debug | Log decisions and stamina in Server Output. |

For example, disable the other three moves to practice Guest blocks against ordinary Slash. Watch State, Reason, EstimatedTargetStamina, Stamina, LastAttack, Attempts, Landed and RagingPace. Removing the controller ends the session. The first player is selected in solo Play. Leaving the survivor role or killing the bot ends the session. Relaunch after respawning.

## What to expect

The NPC uses the uploaded rig, combat hitboxes, Slasher config, animation/sound IDs and rage protection. Chase logic uses delayed observations with range, sight and invisibility checks, estimated stamina, recent movement and block habits. It searches last known positions and requests non-jumping walking paths. Attack recognition depends on available server animation tracks. This prototype doesn't learn entire map loops or use a separate menu.

Normal direct hits are capped at remaining HP minus one before game damage modifiers. The trial stops at 1 HP with an Output summary. External damage, modifiers or other game scripts can still kill you. Practice intentionally skips executions, Bleeding and the forced Gashing Wound grab. Follow-ups require the opener to land and use separate collision checks. Stamina, lunge, recovery, prediction and rage pacing approximate player behavior. Block counts represent contacts without a landed Slash, which may include other ignored hits. No guarantee of exact match statistics. Use a separate Studio test copy with live data saving disabled.

## Verification

Compile the launcher in Luau. Run Decisions.test.luau and Practice.test.luau with the Luau CLI from the repository folder. Mock movement, animation and hit delivery exercise control flow only. Actual pathfinding, map collisions, latency, animation permissions and real Guest parries require Studio.
