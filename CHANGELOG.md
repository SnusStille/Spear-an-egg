# Changelog — Spear an Egg!

Format follows [Keep a Changelog](https://keepachangelog.com/).
Dates/releases below are repository events, not necessarily public
game launches.

## [Unreleased] — functional fixes (2026-12-28)

- Paid Robux sales gated off (`ProductCatalog.PaidEnabled = false`, client
  purchase path shows coming soon) until products/passes are recreated
  under Stilledev and every receipt kind has a tested grant handler.
- Limited/Exclusive Hunter Guild spears can no longer be bought for
  $0 through the cash SpearShop path.
- `TotalRobuxSpent` is now credited on granted receipts, so the
  TopSupporters board is no longer permanently zero.
- Community Chest claim now verifies group membership server-side and
  the reward stays disabled until the Stilledev group id is configured
  (`CommunityChestConfig.Enabled`).
- Titles/Achievements: progress derived canonically from profile totals
  for all Realm I kinds, claimed titles populate the owned list, equip
  resolves Title→achievement correctly, `AchievementsClaimable` is set,
  and Look/Walk/Face cosmetic toggles are handled server-side.
- Offline cash implemented server-side from `LastLeaveAt` (pending id,
  claim/stale handling, double stays paid-disabled); engagement
  projected amount field fixed.
- Admin: unknown OwnerAdmin/LiveEventAdmin/RealmLaunchAdmin commands no
  longer report false success; RealmLaunch pause toggle respects its
  argument; EggHunt admin start/expire publishes the `EggHunt` attribute
  the client listens to; feedback inbox speaks the panel's normalized
  View/ReadAll/SetState/SetSpam protocol.
- Creature Gift prompts disabled (server handler is still a stub) and
  the fabricated GlobalRank 0 is hidden until a real global rank exists.

## TEST 02 · Animal Index (private test build)

- Discovered pets now show their existing 3D models with IndexArt framing,
  names and rarity. Locked entries keep the animal hidden. Only visible
  world rows mount models. The grid uses three or six columns.
- Added collection totals, progress per world, a shortcut to available
  rewards and live refresh when discoveries or claims replicate.
  Reward eligibility, currency and luck calculations remain server-owned.
- Includes TEST 01 fixes for session handling, receipt retries, daily
  progress, giant egg cleanup and throw meter rounding. Retest in a
  separate private universe before any production rollout.

For a full export, run `lune run scripts/check_index.luau path/to/place.rbxl`
from the repository root to verify the client code and model coverage.
In Studio, check the first hatch, a claimed reward, an incomplete and a
complete world, scrolling, closing and reopening, and phone rotation.
Check texture and mesh permissions in the test experience.

## [Unreleased] — Stilledev infrastructure migration (2026-12-28)

Full migration from the acquired place build (`Spear and Hatch.rbxl`)
to a Stilledev-owned, Rojo-managed production codebase. **No gameplay,
economy, map, or UI behaviour changes** — changes are ownership,
security, persistence, and infrastructure only.

### Added

- Complete pre-migration backup with SHA-256 verification
  (`backups/`, see docs/RECOVERY.md).
- Structured Luau source tree in `src/` (483 scripts extracted from the
  place via new read-only parser `scripts/parse_rbxl.py`), split into
  server / shared / client / replicated-first, plus `src/_reference/`
  for unsynced provenance-flagged scripts.
- `default.project.json` Rojo mapping (ServerScriptService,
  ReplicatedStorage/Shared, StarterPlayerScripts, ReplicatedFirst).
- Central ownership: `src/shared/OwnerConfig.luau` (branding + cosmetic
  owner checks) and server-only `src/server/Modules/OwnerAuth.luau`.
- Production DataService hardening: cross-server session locking,
  load retry + never-save-on-failed-load, save retry, 180 s autosave,
  schema versioning + migration, verified gamepass sync at join.
- CI (`.github/workflows/ci.yml`): Rojo build, Luau parse gate,
  gitleaks secret scanning. No auto-publish.
- Documentation set: README, AGENTS, SYSTEM_MAP, SECURITY,
  LICENSES, docs/DATABASE, docs/PUBLISHING, docs/RECOVERY,
  docs/STATUS_REPORT.

### Changed

- All former-owner (`2915984049`) admin/owner grants removed; former
  "FYO"/"Spear and Hatch" branding replaced with Stilledev / "Spear an
  Egg!" throughout configs and UI strings. DataStore renamed to
  `SpearAnEgg_v1` (fresh universe).
- Throw system: server-recomputed throw meter, mandatory pick token,
  landed-only skip/return grants, un-spammable throw cadence,
  `ThrowStarted` no longer leaks other players' rolls.
- Economy guards: `SellMany` de-duplication, hotbar sanitisation,
  achievement-equip validation, giant-egg hit membership/rate-limit/
  kind whitelist.

### Fixed

- **Critical:** failed data load could overwrite real progress with
  defaults (now: profile poisoned, never saved, player kicked safely).
- `ProcessReceipt` double-grants on redelivery and silent consumption
  of unhandled products (now idempotent; unknown stays pending).
- Paid features (`AutoTrain`, `AutoSkip`, paid training bubble)
  lockable/unlockable without ownership checks (now server-verified).
- DimensionCrossing issued a hardcoded ticket to any caller (now
  denied by default; feature not yet implemented server-side).
- Remaining former-owner branding in admin-event dialogue, disco admin
  panel hints, and the update log replaced with Stille; internal
  identifiers renamed (`giantFyo`→`giantAvatar`, `fyoDraw`→`heroDraw`,
  `fyoLeap`→`heroLeap`, `fyo` cue→`hero`, `fyoClone`→`heroClone`,
  GreatswordAura palette `Fyo`→`Stille`). One Studio model is still
  named `Fyo` (RealmStory cast, looked up in `StoryPlay.luau`) —
  rename it in Studio and update that one string afterwards.

### Fixed (2026-12-28 owner-requested pass)

- Hunter Guild menu never opened for players with story progress: the
  controller hung indefinitely on `StoryConfig`/`StoryJournal` modules
  that do not exist in this build (unguarded `WaitForChild` at script
  init, before the menu API registered). Loads are now guarded with
  timeouts and fall back to the quests view. The guild "Reroll" action
  also now actually regenerates contracts (previously a no-op).
- Leaderboard "your rank" panel always showed `--`: the server now sets
  the `LB_*` rank attributes it reads, and empty board rows are cleared
  instead of keeping stale template text.

### Changed (2026-12-28 owner-requested pass)

- Removed the Starter Pack offer menu (`SaleEnabled = false`; product
  kept in the catalog) and the x2 Luck potion slot in the right rail.
- Admin button shrunk (80% → 60% scale, muted face); it remains visible
  to admins only.
- prinsenEmil (1361211403) granted the Admin rank directly below Owner
  (`OwnerConfig.ADMIN_USER_IDS`, enforced by `OwnerAuth` server-side).
- Update log cleared to a single "Update soon!" entry (Version 9).
- Balance: mutations dramatically rarer at base luck (Golden visual
  32% → 12%, Void 6.5% → 2.5%, Normal size 35% → 70%); pet money income
  halved; player leveling ~2x slower. See comments in
  `MutationConfig.luau` / `EconomyConfig.luau`.

### Known limitations / TODO (see SECURITY.md + PUBLISHING.md)

- `OWNER_USER_ID` is set to Stille's verified UserId (2026-12-28); the
  monetisation-ID recreation below remains outstanding.
- All GamePass/Product IDs are the previous universe's; recreate under
  Stilledev and update configs. Several product grant kinds are not yet
  implemented (purchases stay pending safely until wired).
- First Studio Rojo sync must be verified in a place copy.
- Provenance of `(CU)`-marked material to be confirmed by Stilledev.
