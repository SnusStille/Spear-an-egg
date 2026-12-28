# AGENTS.md — working on Spear an Egg!

Instructions for AI coding agents (and humans) developing this game.
Read this file before editing anything.

## What this project is

Production Roblox game **"Spear an Egg!"** by **Stilledev**. Source of truth
is the Luau tree in `src/`, synced to Studio by Rojo
(`default.project.json`). The binary place `Spear and Hatch.rbxl` in git
history is the pre-migration original — do not edit it; it exists for
recovery ([docs/RECOVERY.md](docs/RECOVERY.md)).

## Current production workflow (updated 2026-12-28)

- **State:** migration merged to `main` (PRs #1–#2); `OWNER_USER_ID` set to
  Stille's verified account; CI green on `main` (`rojo build` + Luau parse
  gate + gitleaks). Backup point: tag `backup/pre-studio-verification-2026-12-28`;
  original place restorable from commit `a3f5c65` ([docs/RECOVERY.md](docs/RECOVERY.md)).
- **Daily loop (owner workstation):** edit files in `src/` → run
  `rojo serve default.project.json` → connect the Studio Rojo plugin
  (localhost:34872) → playtest in Studio. `src/` is the source of truth:
  **never edit mapped scripts inside Studio** — the next sync overwrites
  them. (`src/_reference/` is not synced at all.)
- **Roblox Studio MCP** may be connected locally to the owner's AI tools
  (e.g. Codex) for Studio-side inspection. Agents in other environments
  (CI/sandbox) cannot reach Studio: verify via git + CI + `rojo build`,
  and say explicitly what still needs a Studio check — never claim Studio
  verification you did not perform.
- **Before risky changes:** tag a backup point (`backup/<date>-<purpose>`)
  and verify syncs in a copy of the place first.
- **Repository is private.** No secrets in git (gitleaks runs in CI).
  **Never publish the game without the owner's explicit approval.**

## Hard rules

1. **Do not change gameplay.** No changes to map/world, models, animations,
   SFX/music, UI/menus, economy/balance, eggs/pets/items, or working
   systems — unless the change is necessary for security, ownership,
   infrastructure, data storage, integrations, or a *verified* bug.
   When in doubt, ask the owner instead of "improving" things.
2. **Server authority is absolute.** Currency, pet rolls, purchases, titles,
   and progression are decided only in `src/server/`. Client-sent values
   (meter values, amounts, indices, kinds) are untrusted input: validate,
   recompute server-side, or ignore. See the patterns in
   `ThrowService` (server-timed meter) and `ShopService` (ProcessReceipt).
3. **Ownership/admin checks go through OwnerAuth only.**
   `src/server/Modules/OwnerAuth.luau` — numeric UserId, server-side.
   `src/shared/OwnerConfig.luau` is cosmetic/UI only and must never gate
   anything security-relevant. Never hardcode a raw UserId anywhere else.
4. **Never save over a failed load.** `DataService` marks profiles
   `poisoned` on load failure and refuses to save them. Do not weaken
   `loadedOK`/`poisoned` guards. A failed load kicks the player; it must
   never fall through with default data.
5. **Never invent IDs or secrets.** Roblox UserIds, PlaceIds, GamePassIds,
   ProductIds, badge IDs, API keys: only use values verified by the owner.
   Current catalog IDs belong to the *previous* owner's universe and must
   be recreated — see docs/PUBLISHING.md. No secrets in git, ever.
6. **Don't break Rojo sync.** `src/` maps to services in
   `default.project.json`. Scripts with children are folders containing
   `init.server.luau` / `init.client.luau` / `init.luau`. `src/_reference/`
   is intentionally unsynced — don't move files out of it without owner
   approval (provenance, LICENSES.md).
7. **Test sync in a copy first.** First sync into any place happens in a
   duplicated place served by `rojo serve`, never directly into production.

## Architecture in 30 seconds

- `ServerMain.server.luau` requires 9 modules from `ServerScriptService/Modules`
  and inits them in a fixed order:
  **Data → Plot → Training → Throw → Shop → Progression → Events → Admin**
  (Admin last; its remote handlers overwrite earlier stub handlers).
- `DataService` owns profiles/DataStores (docs/DATABASE.md).
- `ThrowService` rolls pets server-side; clients pick 1 of 7 options via a
  per-throw token. `ShopService` owns purchases (`ProcessReceipt`).
- Full map: [SYSTEM_MAP.md](SYSTEM_MAP.md). Security posture:
  [SECURITY.md](SECURITY.md).

## Commands

```bash
# Sync into Studio (dev)
rojo serve default.project.json        # then connect from Studio's Rojo plugin

# Build a place file (CI does this on every push/PR)
rojo build default.project.json --output build.rbxlx

# Syntax-check Luau files (StyLua parses; formatting diffs are expected
# on legacy code — only parse errors matter)
npx -y @johnnymorganz/stylua-bin --check src/server/Modules/DataService.luau

# Re-extract scripts from the original .rbxl (read-only)
python3 -m venv .venv && .venv/bin/pip install zstandard lz4
.venv/bin/python scripts/parse_rbxl.py "Spear and Hatch.rbxl" --out analysis
```

## Style

- Match the surrounding code (tabs, local naming, `--` comments explaining
  *why*, especially for security guards — every security fix in this repo
  carries a `SECURITY:` comment; keep that convention).
- Prefer small, targeted edits over refactors. This codebase predates
  Rojo; a rewrite is out of scope.
- New server modules go in `src/server/Modules/` and must be wired into
  `ServerMain` explicitly.

## Before you finish a change

- [ ] StyLua parses every edited file (no `error parsing`).
- [ ] No new hardcoded UserIds/IDs/secrets (`grep -rn "2915984049" src/` must
      only hit the history comment in OwnerConfig).
- [ ] Data changes are migration-safe: bump `_schema` + `migrateProfile`
      in DataService if the profile shape changed.
- [ ] Note gameplay impact (should be none) in the PR/commit description.
- [ ] Update docs if you changed remotes, DataStores, or security posture.
