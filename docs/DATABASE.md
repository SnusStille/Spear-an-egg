# Database — Spear an Egg!

How player data is stored, protected, and recovered. Implementation:
`src/server/Modules/DataService.luau`. No external database is used —
Roblox DataStores are the right tool here (single-experience game,
per-player documents). A future Open Cloud dashboard can read the same
stores via the DataStores Open Cloud API; the layout below is designed
for that (stable keys, versioned schema, no functions-in-data).

## Stores

| Store | Key | Contents |
| --- | --- | --- |
| `SpearAnEgg_v1` | `tostring(UserId)` | The player profile (below) |
| `SpearAnEgg_sessions` | `tostring(UserId)` | Session lock: `{ job = serverJobId, ts = epoch }` |

DataStores are per-experience: the previous universe's store
(`SpearAndHatch_v1`) does not exist under the Stilledev experience, so
the game launches with fresh player data. Renaming a store is the
supported way to reset/wedge-fix production data.

In Studio, DataService runs fully in-memory (no DataStore access) —
Studio can never touch production data.

## Profile schema (`_schema = 12`)

TEST 29 retains schema 12. Dragon practice and the favorite fruit shortcut
are local UI state. Travel and feeding use the existing server checks.
Circuit medals derive from `Farm.Times`. A completed lap returns `record`
only as a display flag for a first finish or a strictly faster time.
The `ForgeList` response includes each recipe's combined `inputIncome`
and an optional `suggestion` (species and eligible count) when there
is no recipe. Neither value is accepted as input to `Fuse`.

TEST 28 converts the previous square-root growth curve once on profiles
below version 12. Each saved pet with GrowthXP receives
`ceil(sqrt(clamp(oldXP, 0, 8000) * 8000))`. The new visual multiplier is
`1 + 0.9 * XP / 8000`. Rounding up preserves display size. A pet can cross
a named XP threshold. Growth does not change income, size tier or mutation.

* `Farm.Times` maps grove keys "1" to "29" to personal best milliseconds.
  `Orchard("Circuit")` starts or stops a round. A server clock and distinct
  validated tree hits determine a finish. Active rounds are session-only.
* `Farm.Shell` is an empty string or a key in Farm.Shells. The server
  rechecks mastery on load and on `Orchard("Shell", key)`. Rendering is local.
* `PetInventory("ForgeList")` offers eligible recipes at Fusion Station.
  `PetInventory("Fuse", species, ids)` rechecks the exact three different
  UIDs, distance, current player state, locks, placement and upgrades. A
  successful synchronous grant of one locked Big Rainbow precedes removal
  of all three inputs. This trade is permanent and has no Robux price.

TEST 27 derives `Farm.Zone` from the saved training Power. The server checks
Power for travel and every harvest. `Progress` displays mastery at the highest
open grove. Older cleared groves keep full mastery credit and the last
grove keeps its partial progress. A previously accessible grove may require
more training. Fruit, growth and earned titles stay on the profile.

* `Farm.Fruit`, `Giant` and `Harvests` use stable string indices "1" to "29".
  The bag holds 200 fruits. Giant counts are a subset of Fruit, consumed
  first for double XP. Harvest counts determine permanent grove XP bonuses.
* `Farm.Blooms` counts unspent Sunblooms. `Dry` counts consecutive golden
  harvests without a drop. The 50th harvest guarantees one. A basket award
  does not reset Dry. `Basket.Day` stores the UTC day and `Basket.Mask`
  stores up to five distinct crop bits. The fifth bit awards one item.
* `Pets[uid].GrowthXP` caps at 8000 and changes display size. Applying a
  Sunbloom sets `Sunbloom` and `Locked` on that UID and multiplies Income
  by 1.35 once. It can coexist with Starheart and hatch variants.
* The v10 to v11 migration raises underpaid Winter pets to the configured
  minimum for their existing size, finish and Starheart. Higher rates stay
  intact. Legacy sealed Santa Egg IDs resolve to the original winning slot
  on opening. Unknown results stay sealed. Already granted biome pets have
  no reliable sale provenance and are left alone. Receipt IDs are retained.

`ReplicatedStorage.Remotes.Orchard` is a RemoteFunction. The server resolves
Travel, Status, Throw, Feed, Bloom, Circuit and Shell. Throw checks equipped spear, reach,
line of sight, cooldown and Power. The hit chain and regrowth are per player
and per session. Feed checks UID, fruit, requested portion (1, 5 or 10),
remaining growth and previewed cost and gain. Bloom requires the pet UID
and confirmation. The old altar has been replaced by Fusion Station.

**Rollback warning** — TEST 27 refuses profiles saved with schema 12.
Restart outdated servers after publishing. A rollback build must retain
the schema 12 reader and fields.

TEST 22 adds seasonal pet IDs. Sealed rewards keep their original IDs. Retain the schema 9 reader and seasonal catalog on rollback. Restart older servers after publication.

One table per player. Highlights: `Money`, `Power`, `Level`, `XP`,
`PlotLevel`, `MachineLevel`, `BackpackCap`, `EquippedSpearId`,
`OwnedSpears`, `UnlockedWorlds`, `Pets` (keyed by uid; each pet:
`Uid/PetId/Size/Visual/Income/Locked/T/Fresh/Bonus/Starheart`), `PlacedPets`,
`DiscoveredPets`, `MutationIndex`, `IndexClaims`, `IndexPetClaims`, `Hotbar`
(comma-joined uids), `TutorialStep`, `LuckCharges`, `SpinTickets`,
`Daily*`, `HunterTokens`, `GiantEggsBroken`, `TotalThrows`, `TotalPerfectThrows`, `TotalHatches`,
`Boosts`, `AchState`, `Settings`, `OwnedPasses`,
`ProcessedPurchases` (PurchaseId → true), `TrainBubbleCredit`,
`TotalRobuxSpent`.

TEST 20 migrates to schema 8. Existing wins and pets remain. Convert each
started block of 12 old pearls to one Starheart once, then remove Pearls.
Preserve any higher saved companion income. DragonMilestones tracks the
new win rewards and Afterglow. VoidResearch.ExpeditionGift records the
one-time FREE chest spin. LastDragon guards against duplicate round payouts.

**Rollback warning** — TEST 19 rejects schema 8 profiles. Retain the schema 8
reader and migrated fields in any rollback after live writes. Avoid mixing
old and new servers during rollout.

TEST 19 keeps schema 7 and existing Limited IDs. A nonempty `Hotbar` can
contain `@pickaxe` once if `VoidResearch.Pickaxe` is true. Existing owners
keep the tool. A new purchase debits cash once and restores the balance
if tool creation fails. Fixed pearl infusions retired in TEST 19. Existing
finishes and saved companion income are preserved.

Version 7 adds `OfflineBank`, `VoidResearch.Starhearts`,
`VoidResearch.DragonMilestones` (pet ID keys) and an optional `Starheart`
flag on individual pets. A heart scales saved income once. Dynamic Rift
income reapplies the multiplier to the recomputed base. Older profiles
retain wins and discoveries including the previous 30-win dragon.
Missing threshold rewards are granted on load or the next realm sync.

At load, add 4% of permanent plot income for 60 to 172800 seconds away
using the previous `LastLeaveAt`. Shorter absences earn nothing. An
unclaimed amount carries forward. A session GUID authorizes a single
claim. Saving the profile persists both the bank and wallet together.
Schema 6 servers reject a schema 7 profile. Keep the new reader in any
rollback build once players start saving.

Version 6 extends `VoidResearch` with `Pickaxe`, `Pearls` and `LastDragon`.
The last paid UTC half-hour timestamp prevents duplicate pearl awards.
Old charged crystal sets already paid an egg and are cleared once. Partial
sets, saved eggs, notes, wins and the archive reward survive migration.
New exchanges spend a stored egg first, otherwise 20 crystal slots.
In version 6 an optional infusion could spend pearls with the egg.

Version 5 seals each new Santa outcome as `{Id, S, V}` (species, size and
visual). Older string outcomes keep their original species with normal
size and appearance. New receipts store the pack and purchase ID together.
A rejoin or opening the egg later does not reroll the outcome.

Version 4 adds `SantaEggs`, an array of sealed pet IDs. Older profiles
get an empty array through the default merge. The receipt and all rolls
are written in the same profile snapshot. Only the count is replicated.
The Purchase remote supports `SantaAccess` and `OpenSanta`. Server policy
checks apply to checkout and opening. A paid receipt is still honored when
prompts are off. Opening consumes one stored outcome and creates a locked
pet before the next save. A failed grant restores the outcome. Migrate
older servers before enabling sales. TEST 13 refuses schema 5. Rollbacks must preserve the newer reader.

Version 3 normalizes legacy numeric booleans and audio levels, validates
the throw target against current power and fills missing preference keys.
Old profiles start with zero recorded perfect throws. Standard titles use
server counters and eligible prior progress. The server derives the list of
available titles at runtime. Feedback stays in server memory only.

Evolution rules:

- **Never remove a key; only add.** Old saves merge over defaults
  (default-known keys and the optional Quests and HunterGuild tables are imported, count/number fields are
  type-checked by consumers). Nested tables (`Settings`, `Boosts`) are
  deep-merged so new frontend options appear in old saves.
- Bumping the shape ⇒ set `SCHEMA_VERSION`, add a step in
  `migrateProfile(data, fromVersion)`, note it in CHANGELOG.md.

## Load semantics (the no-data-loss contract)

1. Acquire the session lock (below). Failure ⇒ kick ("still saving…").
2. `GetAsync` retried up to 4× with backoff.
3. **Total failure ⇒ kick, profile marked `poisoned`, nothing is ever
   saved.** The player's real data on the DataStore is untouched.
   Rejoining later (different server/time) loads normally.
4. Success ⇒ migrate, deep-merge, sync verified gamepass ownership
   (`OwnedPasses`), mark `loadedOK`.

`Save()` refuses to run unless `loadedOK` — this single guard is what
makes every load failure safe instead of destructive.

## Session locking

One live server owns a profile at a time. This closes the classic
cross-server dupe: leave server A, join server B before A's exit-save
completed, play on stale data, and A's late save lands afterwards.

- Acquire: `UpdateAsync` on `SpearAnEgg_sessions`; succeeds if the lock
  is absent, stale (>90 s), or already ours. Polls for up to 45 s
  (covers normal job-switch latency), then the player is kicked to
  retry — never loaded unlocked.
- Heartbeat every 45 s refreshes `ts` while staying in-server.
- On exit or shutdown, the server writes an expired marker for its own
  lock after a successful save. Returning nil from UpdateAsync would
  cancel the update. A failed final save leaves the lock to expire.
- Before a profile write the server renews its lease and checks the
  committed result. This rejects a lost lease at that point. The lock
  and profile are separate keys, so a delayed write could still race a
  session change. Test partitions and server hops in a private universe.

Emergency bypass: `SESSION_LOCK_ENABLED = false` in DataService
(re-opens dupe windows — only for incident response).

## Save semantics

- On `PlayerRemoving` and `BindToClose`: `SetAsync` with up to 3
  attempts and backoff; failures log loudly (`[DataService] SAVE FAILED`).
- **Autosave every 180 s**. Recovery depends on the last successful write.
- For supported products, ProcessReceipt stores a grant and its PurchaseId
  together. A failed save returns NotProcessedYet. While the same profile
  is loaded, retrying that receipt retries the save without another grant.
  Pending receipt flags live in server memory only. Test concurrent
  deliveries and crash recovery in Roblox before enabling purchases.

## Operational signals (Studio Output / server logs)

| Log | Meaning | Action |
| --- | --- | --- |
| `Load attempt N failed` / `Load failed … kicking` | DataStore flaky; player kicked safely | None unless persistent — check Roblox status |
| `Session locked by another server` | Player hopped before prior server released | None; transient |
| `Save attempt N failed` / `SAVE FAILED` | Writes failing | Check DataStore budget/API status; players at risk of rollback to last good save |
| `Refusing to save unloaded profile` | Bug or exploit path hit the guard | Investigate — should never fire in normal play |

## Future: Open Cloud dashboard

Planned, not built. The profile layout is dashboard-friendly:
per-UserId keys, `_schema` version field, append-only purchase ledger
(`ProcessedPurchases`). A read-only admin viewer (support lookups,
ban-by-profile-wipe via store rename) can be added later with an
Open Cloud API key kept **outside** git.

## TEST 24

The existing schema 9 milestone map stores `VoidResearch.DragonMilestones.Heartbreaker` as a boolean. Absence means unclaimed. The first rewarded dragon victory with a confirmed melee hit sets it and adds one Starheart. No new store or migration is required.

The existing PetInventory request accepts `ForgeList` and `Fuse`. The server lists exact triples and rechecks proximity, activity, current ownership, species and eligibility on confirmation. The server creates the locked Big Rainbow pet before removing the three exact source UIDs. It uses existing pet records and mutations. A stale selection or failed grant does not consume any pets.

Void combat now accepts `Clash` with the current round deadline. The server checks its own phase, distance, weapon and hit interval. `LandsAt`, `Heart` and `BossSerial` accompany the current round. Strike and melee events carry a sequenced health snapshot. Results include MVP damage and the one-time bonus flag.
