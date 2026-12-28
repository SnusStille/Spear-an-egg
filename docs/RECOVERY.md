# Recovery guide — Spear an Egg!

How to get back to a known-good state after a bad sync, a bad publish, or
a data incident. Read this before your first Rojo sync.

## The backups

| Copy | Location | Notes |
| --- | --- | --- |
| Local verified backup | `backups/Spear and Hatch_ORIGINAL_backup_2026-12-28.rbxl` | Byte-identical copy of the original place, made before any migration work (gitignored — local only) |
| Git copy | `Spear and Hatch.rbxl` at commit `a3f5c65` ("Upload Roblox game by Stille") | The original file as first committed; always restorable from history |

Backup integrity (SHA-256, computed at migration time):

```
7a4b2a285f0757c596e5a74cca8d19e68a6747ab34808e6a55e7e7c5c0fc5457
```
File size: 24,577,254 bytes. Verify any time with
`sha256sum "Spear and Hatch.rbxl"` — it must match before you trust it
as a restore source.

## Restore the original place (pre-Rojo state)

1. `git checkout a3f5c65 -- "Spear and Hatch.rbxl"` (or download the file
   from GitHub at that commit).
2. Open it in Roblox Studio → **File → Publish to Roblox** to the target
   place. This restores the exact original place, scripts included.
3. Confirm `ServerScriptService`/`Shared`/client scripts are present,
   playtest spawn/throw/save in a private server.

## Restore from a bad Rojo sync

Rojo only manages the four mapped subtrees (see `default.project.json`).

- **Wrong script content synced:** fix the file in `src/`, let Rojo
  re-sync. The place's map/models/other services are untouched by sync.
- **Sync damaged a place:** open the place's **Version History** in
  Studio (Creator Dashboard → place → Version History) and revert to the
  version before the sync. Then sync into a *copy* next time.
- **Need a clean slate:** publish the original `.rbxl` (above), then
  `rojo serve` against it and re-verify the four subtrees visually
  before playing.

## Regenerate the extracted source

If `src/` were ever lost or drifted from the place:

```bash
python3 -m venv .venv && .venv/bin/pip install zstandard lz4
.venv/bin/python scripts/parse_rbxl.py "Spear and Hatch.rbxl" --out analysis
```

`analysis/scripts/` then contains the place's scripts exactly as authored
(483 files in DataModel layout). Note: this produces the *original*
branding/ownership — re-apply the migration changes (see git history of
`src/` after `a3f5c65`) before using it.

## Data incidents

- **Corrupt profile shape after an update:** DataStores are versioned
  (`_schema` + `migrateProfile`). Fix forward with a new migration step;
  do not wipe stores casually.
- **Store genuinely wedged:** rename the store in `DataService`
  (`SpearAnEgg_v1` → `SpearAnEgg_v2`). Players start fresh — last resort,
  announce it first.
- **"SAVE FAILED" warnings:** check
  <https://status.roblox.com> and DataStore budget; profiles keep their
  last successfully written save, and load failures never overwrite
  (docs/DATABASE.md).
- **A player insists data rolled back:** autosave cadence is 180 s;
  anything older than that is recoverable from the last good save only.
  There is no per-version DataStore history — consider Open Cloud
  exports for support cases (docs/DATABASE.md, future work).

## Git recovery

- Everything since migration is ordinary commits on the migration
  branch. `git log --oneline` + `git revert <sha>` undo changes safely.
- The original place + this history means the pre-migration game can
  always be rebuilt: checkout `a3f5c65`, open the `.rbxl`, publish.
