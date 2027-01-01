# Spear an Egg!

A Roblox creature-hatching game: throw spears, hatch eggs, collect and place
pets on your plot, train your machine, and progress through worlds.

This repository is the **production source** for the game, owned by
**Stilledev** (Stille). The game code lives in `src/` as plain Luau files and
is synced into Roblox Studio with [Rojo](https://rojo.space). The original
binary place file (`Spear and Hatch.rbxl`) is kept in git history as the
restorable source of truth — see [docs/RECOVERY.md](docs/RECOVERY.md).

> **TEST 27** · [Full Roblox Studio place](releases/TEST-27/Spear-an-Egg-Stilledev-TEST-27.rbxl) · [Swedish test guide and Power requirements](releases/TEST-27/README.md) · [Previous release](releases/TEST-26/README.md)
>
> Train your spear at Base to unlock fruit. Use Farm and Map to visit a grove. Hit gold trees for a chance at Sunbloom, or collect five distinct fruits in a day. Choose a pet in Inventory to preview growth before feeding it. TEST 27 also corrects Santa Egg grants and upgrades winter pets. Read the [profile migration notes](docs/DATABASE.md) before publishing.

## Quickstart

Prerequisites: [Rojo](https://rojo.space/docs/getting-started/installation/)
(7.4.x), Roblox Studio, and git.

```bash
# 1. Clone and enter the repo
git clone https://github.com/SnusStille/Spear-an-egg.git
cd Spear-an-egg

# 2. Build a place file from source (CI does this too)
rojo build default.project.json --output build.rbxlx

# 3. ...or sync live into an open Studio session (recommended for dev)
rojo serve default.project.json
# then in Studio: Plugins → Rojo → connect (default port 34872)
```

Before your **first** sync into a real place, read
[docs/RECOVERY.md](docs/RECOVERY.md) and sync into a *copy* of the place —
Rojo only manages the mapped service subtrees in `default.project.json`, but
a first sync should always be verified visually.

## Repository layout

| Path | What it is |
| --- | --- |
| `src/server/` | `ServerScriptService` — `ServerMain` + 9 service modules |
| `src/shared/` | `ReplicatedStorage/Shared` — 195 config/logic modules |
| `src/client/` | `StarterPlayer/StarterPlayerScripts` — 268 client scripts |
| `src/replicated-first/` | `ReplicatedFirst` — 3 early-loading LocalScripts |
| `src/_reference/` | Scripts **not** synced by Rojo (provenance-flagged, see LICENSES.md) |
| `scripts/parse_rbxl.py` | Read-only `.rbxl` → Luau extractor used for the migration |
| `backups/` | Local, verified backup of the original place (not in git) |
| `.github/workflows/` | CI: Rojo build, parse checks, secret scanning |

Filesystem ↔ DataModel mapping is documented in
[SYSTEM_MAP.md](SYSTEM_MAP.md#rojo-mapping).

## Documentation

| Doc | Contents |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Rules for AI coding agents working in this repo |
| [SYSTEM_MAP.md](SYSTEM_MAP.md) | Architecture, services, remotes, data flow |
| [SECURITY.md](SECURITY.md) | Security audit findings and fixes |
| [docs/DATABASE.md](docs/DATABASE.md) | DataStore schema, session locking, failure semantics |
| [docs/PUBLISHING.md](docs/PUBLISHING.md) | Pre-launch checklist (IDs, passes, assets, rollout) |
| [docs/RECOVERY.md](docs/RECOVERY.md) | Backup, restore, and disaster procedures |
| [docs/STATUS_REPORT.md](docs/STATUS_REPORT.md) | Migration status report (red/yellow/green) |
| [LICENSES.md](LICENSES.md) | Ownership and third-party material notes |
| [CHANGELOG.md](CHANGELOG.md) | Change history |

## Development rules (short version)

- **Never change gameplay, economy, map, or UI as a side effect.** Changes
  are for security, ownership, infrastructure, storage, or verified bugs.
  Full rules: [AGENTS.md](AGENTS.md).
- All authoritative logic is server-side. The client never decides rewards.
- Owner/admin authority comes only from `src/server/Modules/OwnerAuth.luau`
  (numeric UserId). Never hardcode UserIds elsewhere.
- A failed data load must never overwrite a real save — see
  [docs/DATABASE.md](docs/DATABASE.md).

## License

© Stilledev. All rights reserved unless stated otherwise in
[LICENSES.md](LICENSES.md).
