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

## Profile schema (`_schema = 2`)

One table per player. Highlights: `Money`, `Power`, `Level`, `XP`,
`PlotLevel`, `MachineLevel`, `BackpackCap`, `EquippedSpearId`,
`OwnedSpears`, `UnlockedWorlds`, `Pets` (keyed by uid; each pet:
`Uid/PetId/Size/Visual/Income/Locked/T/Fresh/Bonus`), `PlacedPets`,
`DiscoveredPets`, `MutationIndex`, `IndexClaims`, `PetClaims`, `Hotbar`
(comma-joined uids), `TutorialStep`, `LuckCharges`, `SpinTickets`,
`Daily*`, `HunterTokens`, `GiantEggsBroken`, `TotalThrows`, `Hatches`,
`Boosts`, `AchState`, `Settings`, `OwnedPasses`,
`ProcessedPurchases` (PurchaseId → true), `TrainBubbleCredit`,
`TotalRobuxSpent`.

Evolution rules:

- **Never remove a key; only add.** Old saves merge over defaults
  (only default-known keys are imported, count/number fields are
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
- Release on `PlayerRemoving` (after save) and on `BindToClose`.
- Crashed servers: lock goes stale after 90 s and is stealable — the
  crash window is bounded by the 180 s autosave (below), and the
  previous server can no longer overwrite newer data because its
  profile no longer holds a valid lock expectation... (a crashed
  server can't save at all; a *partitioned* one is fenced by the
  heartbeat stealing + kick-on-load-failure path).

Emergency bypass: `SESSION_LOCK_ENABLED = false` in DataService
(re-opens dupe windows — only for incident response).

## Save semantics

- On `PlayerRemoving` and `BindToClose`: `SetAsync` with up to 3
  attempts and backoff; failures log loudly (`[DataService] SAVE FAILED`).
- **Autosave every 180 s** for everyone in-server, so a hard crash
  loses at most ~3 minutes of progress instead of the whole session.
- Purchases: `ProcessReceipt` calls `DataService.Save` immediately
  after granting + recording the PurchaseId, so a crash/redelivery
  cannot double-grant.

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
