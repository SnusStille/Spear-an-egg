# System Map — Spear an Egg!

Architecture reference for the production codebase. For contributor rules
see [AGENTS.md](AGENTS.md); for the data layer see
[docs/DATABASE.md](docs/DATABASE.md).

## Bootstrap

`ServerScriptService/ServerMain.server.luau` is the only enabled server
Script. It requires the modules in `ServerScriptService/Modules` and calls
`Init()` in this exact order (later services' remote handlers intentionally
overwrite earlier stubs):

1. **DataService** — profiles, DataStores, currency/power/XP mutation,
   leaderstats/attributes sync, per-second tick (playtime, idle income,
   boost countdowns), autosave, session locking.
2. **PlotService** — plots, placing/picking up pets, pet inventory
   (lock/sell/hotbar).
3. **TrainingService** — training machine loop (server-timed hits), bubbles.
4. **ThrowService** — spear throws, server-side pet/mutation rolls,
   egg-encounter picks, void spears.
5. **ShopService** — spear shop, promo codes, index claims,
   `MarketplaceService.ProcessReceipt`.
6. **ProgressionService** — achievements, daily rewards, lucky spin,
   hunter guild. Progress events are fired *server-side* by other services
   (`TrackProgress`), so they cannot be forged by clients.
7. **EventsAndWorldService** — leaderboards (60 s cycle), giant-egg fight,
   world event state attributes.
8. **VoidRealmService** — mining, recovered logs, dragon fights and Stille’s shop.
   Hooks into `EventsAndWorldService.OnForestReady` and uses the server
   visitor list. `VoidRealmController` draws the encounter for visitors.
9. **AdminService** — owner/admin panels (live events, realm launch,
   feedback inbox). Initialised last because its `OnServerInvoke` handlers
   for `LiveEventAdmin`, `OwnerAdmin`, `RealmLaunchAdmin`, and `Feedback`
   replace stubs registered by earlier services.

`PlayerAdded` flow: `DataService.Load` → `PlotService.Assign` →
`ProgressionService.PushInitial` (deferred). `CharacterAdded` pivots the
player to their plot spawn and equips the spear (`ThrowService.EquipSpear`).

In Studio only, `ServerMain` also clones animation clips from
`ServerStorage/Animations` into `ReplicatedStorage/Assets/Animations`.

## Player join → first throw (data flow)

1. **Load** — session lock acquired (cross-server), profile loaded with
   retries, schema-migrated, gamepasses synced. Any failure kicks the
   player *without saving* (docs/DATABASE.md).
2. **Assign** — plot claimed in Workspace/plots; pets/inventory instances
   materialise under the player.
3. **Throw** — client fires `MeterStart`, plays the power meter, then
   `ThrowRequest`. The server recomputes the meter from its own timestamp,
   resolves distance/power server-side, rolls 7 pet options server-side,
   and fires `ThrowStarted`: the **full** payload (options + pick token)
   only to the thrower, a public animation-only payload to everyone else.
4. **Pick** — the thrower picks 1 of 7 via `EggEncounterPick` /
   `TutorialEggPick` with the per-throw token; the server grants exactly
   once. Unclaimed throws auto-grant the best option after flight + 12 s.
5. **Train/place/sell** — pets generate income on plots; the training
   machine awards hits on a server timer while the player stands in the
   zone (not while throwing).

## Remotes

Remotes live under `ReplicatedStorage/Remotes` and the
`DimensionCrossing` remote folder. The server creates the `VoidRealm`
RemoteEvent on startup. Clients request Sync, Strike, Pickaxe, EquipPickaxe, Close, Hatch or UseHeart. The server schedules the dragon and checks range,
profile health, equipped weapons, cooldowns and balances.
ProximityPrompts on the original landmarks handle collection. Stille sends
a short-lived offer ID and the pages the player has found. Pickaxe, Close
and hatch requests must return that ID. A successful hatch sends the awarded
pet and cost to the client for a 3D reveal. VisualMutation resolves skins
through the configured source rig and tints Rift surfaces if there is no dedicated finish.
Void eggs cost 20 crystals or one stored egg. The string keys in the saved
crystal set are now pouch slots. Per-player vein timers run in memory.
Mining checks the equipped tool. Each vein recharges in 60 seconds per player.
The inventory and hotbar share the reserved tool key `@pickaxe`.
The server owns attacks, dodges, damage and payouts.
DragonRise announces each five-minute encounter in both realms. DragonUntil
also serves late arrivals. Lifetime wins award companions at 1, 10 and 30,
Starhearts at 5 and 20 and another heart every third win after 30.
The stored keys Heart2 and Heart4 remain stable for previous winners.
The server verifies the round, milestones, offer and ownership. One
Starheart increases an eligible pet's income by 50% once.
PetIndexController
uses VoidCollection separately from world rewards and normal progression.
Handlers by service:

| Service | RemoteFunctions | Notable RemoteEvents |
| --- | --- | --- |
| AdminService | LiveEventAdmin, OwnerAdmin, RealmLaunchAdmin, FeedbackAdmin, Feedback | — |
| DataService | — | SetSetting, UpdateLogSeen, friend-boost pings |
| PlotService | PetInventory (lock/sell/hotbar/place/pickup/Base) | CarryPet etc. |
| ProgressionService | DailyReward, LuckySpin, OfflineIncome, Achievements, HunterGuild | — |
| ShopService | SpearShop, RedeemCode, IndexClaim, Purchase | PurchaseResult |
| ThrowService | VoidSpear, EggEncounterPick, TutorialEggPick | MeterStart, ThrowRequest, HatchSkip, ThrowReturn, ThrowStarted (server→client) |
| TrainingService | MachineUpgrade | TrainingBubble, TrainingStop, TrainingThrow |
| EventsAndWorldService | GiantEggJoin, leaderboards | GiantEggAct, GiantEggFx |
| VoidRealmService | — | VoidRealm |

Client code lives in `src/client/Controllers/` (ThrowController is the
largest single client script) plus feature folders such as `RealmStory/`,
`DimensionCrossingClient/`, and `GiantEggClient/`.

## Shared configuration (`src/shared/`)

195 modules. The ones operators touch most:

| Module | Purpose |
| --- | --- |
| `OwnerConfig.luau` | **Set this first:** `OWNER_USER_ID` (Stilledev owner) + branding |
| `ProductCatalog.luau` | All GamePass/product IDs, prices, kinds (former universe — recreate, see PUBLISHING.md) |
| `VipConfig.luau` | VIP pass config |
| `EconomyConfig.luau` | Money/power/XP curves, machine levels |
| `SpearCatalog.luau`, `PetConfig.luau`, `MutationConfig.luau` | Content catalogs |
| `ThrowConfig.luau`, `ThrowMath.luau`, `ThrowTargeting.luau` | Throw meter curve, distance/power math (shared client+server; server recomputes meter from these) |
| `ZoneConfig.luau`, `PlotConfig.luau`, `MapConfig.luau` | Worlds, plots, field layout |
| `GiantEggConfig.luau` | Giant-egg HP/damage model (server whitelists hit kinds) |

## Rojo mapping

`default.project.json` syncs **only** these subtrees. Everything else in
the place (map geometry, models, `ReplicatedStorage/Remotes`,
`ReplicatedStorage/Assets`, `ServerStorage`, sounds, etc.) is untouched by
sync and remains exactly as authored in Studio.

| Filesystem | DataModel |
| --- | --- |
| `src/server/` | `ServerScriptService/` (`ServerMain.server.luau` + `Modules/`) |
| `src/shared/` | `ReplicatedStorage/Shared/` |
| `src/client/` | `StarterPlayer/StarterPlayerScripts/` |
| `src/replicated-first/` | `ReplicatedFirst/` |
| `src/_reference/` | **not synced** (provenance-flagged leftovers) |

Conventions: `.server.luau` → Script, `.client.luau` → LocalScript,
`.luau` → ModuleScript; a folder containing `init.*.luau` becomes a script
of that class with the folder's other files as children. Three scripts
that are `Disabled` in the original place carry a sibling `.meta.json`
(`DefaultCameraZoom`, `StudioShowcase`, `Controllers/CelestialShowcase`).

The original place's service subtrees were verified to contain only
Scripts, LocalScripts, ModuleScripts, and Folders, so this mapping cannot
overwrite models or map objects.
