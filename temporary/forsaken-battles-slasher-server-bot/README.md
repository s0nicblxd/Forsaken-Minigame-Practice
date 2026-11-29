# Slasher training bot: execute in the real server Script context

## Run

Start a fresh Studio Play session, spawn as Guest, then paste **Spawn-Slasher-Training-Bot.command.luau** into the **SERVER Command Bar** and run it. This is a runtime launcher; there is no saved-place installer to apply.

The launcher replaces the old bot/controller and creates ServerScriptService.FBSlasherTrainingBot with explicit Server RunContext. That actual server Script loads the game modules and runs the bot. The complete body is embedded, so no import or second command is required. Deleting either Workspace.SlasherTrainingController or the host Script stops the bot. Stop Play removes both.

The original bot link in ../forsaken-battles-slasher-repair/Spawn-Slasher-Training-Bot.command.luau now contains the same launcher for compatibility.

## Constant Raging Pace

The bot now starts with **AlwaysRaging=true**. It enters Raging Pace as soon as its registered target is ready, stays enraged after landing hits, and ignores the normal rage duration. Turning RagingPace off alone cannot interrupt this training mode.

To test the 1.5s ending/linger window, disable **Workspace.SlasherTrainingController.AlwaysRaging**. Re-enable it to immediately restore constant rage. This only changes the training bot; live Slasher and Guest combat rules stay as installed.

## Why this change

The supplied trace reports correct BOT PACKET values (MainAbility for Slash, AltAbility1 for Behead, projectile=false), but every Guest CONTACT reports registered=false and no Guest OnHit is called. The observed bot module context cannot find the target's gameplay actor. That skips the block-break and successful-block/parry logic; independently applied Resistance can still reduce damage, making special attacks appear blockable.

The prior bot ran all gameplay code directly in Command Bar context. Replacing its nil script reference with a Folder fixed its immediate startup error, but did not put its module access into the actual server Script context. This launcher corrects that execution model. It does not create a fabricated Guest actor or alter Guest's balance rules.

The bot now requires a living target whose registered actor matches its exact rig. A Guest target must also expose a real OnHit callback. It waits without attacking if either is missing, resumes when registration is ready, checks registration again at attack start, and rejects unregistered stale rigs in the hit filter. Workspace.SlasherTrainingController.RegisteredTarget reports readiness.

If it remains paused, send its `[Slasher Test Bot]` startup message: that would indicate an actual server actor-creation/registration problem rather than silently treating the block as successful. The old Command Bar-only block trace does not necessarily observe callbacks inside this real server Script context, so use a fresh Play session without that trace.

## Retained behavior

M1/Behead rolls remain 50/50. Behead damage reads 25 normally / 35 enraged from the current Slasher Config. M1 and Behead have explicit ability metadata and IsProjectile=false. The bot still adds no bleeding, rewards or executions and budgets direct damage to leave one HP before other combat modifiers. Its AlwaysRaging controller attribute supports constant rage or testing the existing 1.5s linger/parry exception. This remains a block-training bot, not a full Gashing Wound AI.

## Verification

All production Sources and three test suites compile and pass mocked runtime checks. The actual bot body waits with no target actor, rejects Guest without OnHit, resumes after registration, supplies explicit Behead metadata and current enraged damage, retains rage after expiry/hit, supports disabling/re-enabling constant rage, filters stale rigs, pauses after actor removal, and cleans up its rig/registry entry/host. The actual launcher runs with script=nil, creates an explicitly server-running Script containing the exact body, and replaces the old host/controller. The integration suite executes full Guest and Hitboxes implementations: Behead breaks block and applies the existing reduced hit, M1 is ignored and arms Parry, and the actual Parry callback hits the attacker.

Live Studio testing remains necessary to confirm the actor registry is shared in the user's running place. Asset-permission sound warnings are unrelated and unchanged.
