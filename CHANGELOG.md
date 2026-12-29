# Changelog — Spear an Egg!

Format follows [Keep a Changelog](https://keepachangelog.com/).
Dates/releases below are repository events, not necessarily public
game launches.

## TEST 08 · Private test build based on TEST 07

- Hide both rotating potion offers and the Starter Pack HUD tile. Open staff tools from Settings or F8. Give prinsenEmil the Admin role.
- Reuse the Hunter Guild prompt, populate five current-server leaderboards, and show one upcoming update notice.
- Align species rolls with the odds tables, reduce colour and size mutations, slow training, and adjust machine prices. Existing inventories are retained.
- Repair the training bubble contract and reject expired claims. Count confirmed developer product amounts once per receipt.
- Add an isolated Studio camera stage and a separate animated trailer. See [TEST 08](docs/TEST-08.md).

## TEST 06 · Private test build

- Profile schema 3 restores preferences, validates destination selection
  and records perfect throws. Earned titles now populate the existing menu.
- Corrected quest, daily and guild responses, reward replay checks,
  spear eligibility, configured equipment bonuses and boost timers.
- Connected filtered feedback to the same-server admin inbox.
- See [TEST 06](docs/TEST-06.md) for Studio and private server checks.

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

### Known limitations / TODO (see SECURITY.md + PUBLISHING.md)

- `OWNER_USER_ID` is set to Stille's verified UserId (2026-12-28); the
  monetisation-ID recreation below remains outstanding.
- All GamePass/Product IDs are the previous universe's; recreate under
  Stilledev and update configs. Several product grant kinds are not yet
  implemented (purchases stay pending safely until wired).
- First Studio Rojo sync must be verified in a place copy.
- Provenance of `(CU)`-marked material to be confirmed by Stilledev.

## TEST 09

- Restore Shop during the tutorial, align both HUD columns and add a staff shortcut next to Settings.
- Swap the Dev and Hunter Guild avatars. Keep existing access checks.
- Support four passes and twelve deterministic products. Recompute guaranteed Rift pets from the best ordinary pet on inventory changes and reload. Real checkout defaults to off.

## TEST 10

- Center the Pets and Titles rail, retain the spear stall, improve backpack search and rarity labels, and make shop availability follow Roblox prices.
- Implement Equip, PickUp, EquipBest and UnequipAll in the inventory protocol. Batch sales, protect limited unlocks, confirm single sales and refresh carried/hotbar state.
- Start the five-minute Giant Egg schedule with server-timed combat, biome-safe rewards, Gold protection, two special shells, a temporary vault and two milestone pets.
- Guard session handover, late hatch delivery, rate limits and failed saves. Add offline tests, catalog setup tooling and an audit inventory. No production publish.
