> Historical migration snapshot. For the current TEST 05 build, supported products and release checks, see [TEST 05](TEST-05.md).

# Migration status report — Spear an Egg! (2026-12-28)

Stilledev infrastructure migration: acquired place build → production
Rojo codebase. Ratings are based on what was actually verified in this
environment (StyLua parse of all 483 scripts: 0 errors; checksum-verified
backup; grep-level audits). Items requiring Roblox Studio/dashboard
access are marked accordingly — they cannot be verified from here.

Legend: 🟢 done & verified · 🟡 done in code, verification/outstanding
value pending · 🔴 blocked on owner-side action (dashboard/Studio)

| Area | Rating | Notes |
| --- | --- | --- |
| **Ownership & Branding** | 🟢 | Former owner `2915984049` fully removed from authority paths; FYO branding → Stilledev throughout. `OWNER_USER_ID` is set to Stille's verified UserId in `src/shared/OwnerConfig.luau` (CreatorId fallback retained as a safety net). |
| **Admin Permissions** | 🟡 | Server-only `OwnerAuth` (numeric UserId; Studio trusted; explicit admin list, empty by default). All admin remotes gate through it. Verify owner-only visibility with a test alt in Studio. |
| **Security** | 🟡 | Audit found **no backdoors/obfuscation/webhooks/exposed keys**. 17 issues fixed (SECURITY.md) incl. critical load-overwrite bug, client-trusted throw meter, receipt double-grants. Open: recreate monetisation IDs; implement remaining product grant kinds; DimensionCrossing unimplemented (now deny-by-default); asset-ownership + provenance verification. |
| **GitHub Infrastructure** | 🟢 | CI green on the migration PR: Rojo build + Luau parse gate + gitleaks secret scan (no auto-publish). Selene runs non-blocking until legacy warnings are burned down. Note: repo is currently **public** — consider making it private. |
| **Rojo Integration** | 🟡 | `default.project.json` written from a verified service census (subtrees contain only scripts/folders — sync cannot overwrite map/models). **`rojo build` verified green in CI.** Remaining: first interactive `rojo serve` into a real place must be tested in a copy (RECOVERY.md). |
| **AI Development Readiness** | 🟢 | AGENTS.md rules, SYSTEM_MAP architecture/remotes, clean `src/` layout, parser tooling, exact commands. A fresh agent can work immediately. |
| **Database** | 🟡 | Production DataService: session locking, retrying load/save, poisoned-profile guard, 180 s autosave, schema v2 + migrations, pass sync. Needs one live-universe smoke test (join/leave/rejoin + server hop). |
| **Roblox Cloud** | 🔴 | No cloud resources exist under Stilledev yet: experience/universe, passes, products, badges must be created in the Creator Dashboard (PUBLISHING.md). Open Cloud API not used; schema is dashboard-ready. |
| **Multiplayer** | 🟡 | Server authority + session locking protect cross-server state; throw/gain flows are server-timed. Live multi-client test still required (spectator throws after payload split, giant-egg with several players). |
| **Performance** | 🟡 | No structural perf changes; `ThrowStarted` now unicasts a *smaller* payload to spectators. Runtime profiling (instance counts unchanged) should be done in Studio with the microprofiler before launch tuning. |
| **Production Readiness** | 🟡 | Codebase is production-grade; launch blocked on owner actions: set UserId → create universe/passes/products → verify assets → first-sync test → QA pass (PUBLISHING.md §6). |

## Verified in this environment

- Backup: SHA-256 `7a4b2a28…c5457` matches the original place byte-for-byte.
- Extraction: 484 scripts parsed from the binary place, 0 decode errors.
- All 483 `src/` Luau files pass StyLua parsing (0 errors).
- Former-owner UserId appears nowhere in `src/` except one history comment.
- No webhooks/HTTP clients/dynamic loading/backdoor patterns anywhere.

## Not verified (needs Studio/dashboard/CI)

- `rojo serve` round-trip into a real place (`rojo build` itself is
  verified green in CI).
- Live DataStore behaviour in the new universe (API access enabled,
  budgets, Studio-vs-live differences).
- Asset (animation/audio/mesh) availability under the Stilledev owner.
- Purchasable-flow testing with real/recreated IDs.
