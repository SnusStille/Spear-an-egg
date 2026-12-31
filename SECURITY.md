# Security — Spear an Egg!

Stilledev production security posture. This document records the audit of
the migrated codebase, what was fixed, and what remains open. **Do not put
secrets, keys, or webhook URLs in this repo — ever.** Report suspected
exploits to Stille privately (info@stilledev.se), not in public issues.

## TEST 08 · Staff and reward changes

- The server-side OwnerAuth list grants prinsenEmil Admin. Staff can run server events, award items to loaded profiles and read filtered feedback. The owner badge and owner-only gear still require the configured owner. Studio trusts local developers, so test production role boundaries on a private server.
- Settings opens the panel with a local BindableEvent. The replicated badge controls client presentation only. All admin remote handlers still check the caller on the server.
- Free training bubbles carry server-generated IDs, tier, multiplier and a display lifetime. Claiming requires an unexpired matching bubble during training. A successful claim consumes it and returns the boost duration. Paid training bubbles remain disabled.
- Top Supporters counts CurrencySpent only in the developer product receipt path with the existing processed-purchase guard. A client cannot submit a score. Rankings cover the current server and reuse the existing profile fields.
- The recording place is built separately from four cloned pet models. It contains one Studio-only LocalScript, no gameplay remotes and no save or checkout code.

## Audit method

The original place (1.6M instances, 484 scripts) was parsed read-only with
`scripts/parse_rbxl.py`. Every script was scanned for: backdoor patterns,
obfuscated payloads, dynamic code loading, numeric-asset `require`,
HTTP/webhook calls, exposed keys, and client-trusted economy logic. Every
server remote handler (74 remotes) was reviewed for input validation.
All attributes/tags (308 custom attribute keys, all game/VFX-related) and
all string content were reviewed.

**Clean:** no backdoors, no obfuscated scripts (the two large numeric
tables, `MoneyIconArt`/`PowerBoltArt`, are legitimate pixel data), no
`loadstring`/`getgenv`/writefile-style APIs, no numeric-asset requires, no
`HttpService` requests, no webhooks, no Discord/pastebin/raw-git URLs, no
exposed keys. URLs in code are `roblox.com/asset` / asset-delivery only.

## Fixed during migration

| # | Issue | Fix |
| --- | --- | --- |
| 1 | Former owner's UserId (`2915984049`) granted admin/owner rights in 7 places (client-visible configs + server check) | Centralised: `OwnerConfig` (brand + UI) and server-only `OwnerAuth` (numeric UserId). Former grants removed everywhere; former-owner branding replaced with Stilledev. `OWNER_USER_ID` set to Stille's verified UserId (2026-12-28). |
| 2 | Failed DataStore load fell through with default data, then **saved defaults over real progress** | Load retries 4×; on failure the profile is marked *poisoned* and **never saved**; player is kicked with progress intact. Save also refuses unloaded profiles. Cross-server session locking added (see DATABASE.md). |
| 3 | Client-supplied throw meter value trusted → perfect throw on demand | Server recomputes the meter from its own `MeterStart` timestamp using the shared `ThrowMath` curve (±0.2 s jitter window). No server-timed meter ⇒ perfect impossible. |
| 4 | Egg-pick token check bypassed when token omitted | Token is now mandatory and must match exactly. |
| 5 | `ThrowStarted` broadcast full payload (all 7 rolled options + token) to **all** clients | Thrower receives the full payload; everyone else receives a public version with `Options`/`Token` stripped. |
| 6 | Throw-spam: `HatchSkip`/`ThrowReturn` could complete the throw cycle instantly | Grants only honoured after the spear lands; a new throw cannot start until the previous flight time has elapsed (server-enforced). Legit play (skip after landing, re-throw after cinematic) is unaffected. |
| 7 | `SellMany` paid out per *listed* uid — `[uid, uid]` double-paid | UID de-duplication (also applied to hotbar). |
| 8 | `SetHotbar` string form stored unchecked client input | Sanitised: only owned, de-duplicated uids accepted. |
| 9 | Paid pass-gated settings (`AutoTrain`, `AutoSkip`) toggleable by anyone via `SetSetting`; passes were never verified in production at all | DataService syncs real pass ownership at join; setting changes and the auto-train loop require verified ownership (Studio exempt for testing). |
| 10 | `ProcessReceipt`: no idempotency (Roblox redelivery = double grant); unknown products silently consumed | PurchaseId de-duplication persisted before granting; grant saved immediately; unknown products now return `NotProcessedYet` (purchase stays pending, money not lost). TrainBubble + AutoTrain grants wired. |
| 11 | `TrainingBubble buyPaid` granted the paid ×50 multiplier for free | Requires a `TrainBubbleCredit` stocked only by `ProcessReceipt` after a real purchase. |
| 12 | Giant-egg damage: no membership check, no rate limit, client-chosen kind (`"perfect"` = fixed max damage) | Membership required, 5 hits/s cap per player, kind whitelisted to the legit client set (`hit/rush/f/r/a/s`). |
| 13 | Achievement titles equippable without earning them | Equip requires the achievement's server state to be `claimed`. |
| 14 | DimensionCrossing `Request` issued hardcoded `studio-ticket` to any caller | Single-use tickets expire in 45 seconds. Both request and commit validate the player, character, gate, distance and progression. Staff testing requires server authority. |
| 15 | Feedback spam surface: unbounded in-memory list | Only configured categories accepted. Roblox broadcast filtering fails closed. Per-server cooldown and daily quota. Only admins can read or moderate the last 200 filtered entries. |
| 16 | Weak admin fallbacks (`UserId == game.CreatorId`) in stub handlers | All admin checks delegate to `OwnerAuth.IsAdmin`. |
| 17 | No autosave — server crash rolled everyone back to join-time state | Autosave every 180 s (+ save retries, session heartbeat/release). |
| 18 | Reward spears exposed through the cash shop | New cash purchases require membership in the standard spear catalog. Owner equipment requires OwnerAuth. |
| 19 | Preference aliases could bypass paid settings | Server validates each control and mirrors only known attributes. Stored pass flags cannot be toggled directly. |
| 20 | Stale quest or guild actions | Claims require the correct day or contract sequence and an unclaimed objective. |

## Open items (must-fix before public launch)

1. **Verify the catalog in Creator Dashboard.** TEST 05 uses a per-place
   allowlist in ReplicatedStorage. Live checkout defaults off. Passes x2Cash
   and x2Power require sale, creator and ownership checks. Cash1–4 and Power1–3
   require a listing in this universe before prompting. Only ProcessReceipt
   grants paid packs. A failed save keeps the receipt pending. Do not remove
   mappings with outstanding purchases. Verify the payout and delivery in Roblox.
   See [TEST 05](docs/TEST-05.md).
2. Keep unsupported sales disabled, including gifts, Rift eggs, machine-level,
   offline-income double and starter pack. Santa eggs require eligibility. Unknown receipts stay pending.
   With group ID zero, the FREE chest grants a single spin ticket per profile
   after explicit interaction and a server proximity check. Cosmetic badges and avatar
   lookups never grant permissions. Admin gifts target loaded players on the same
   server only. Only server-filtered messages can be broadcast from the panel.
3. ~~**Set `OWNER_USER_ID`**~~ — **done** (2026-12-28): set to Stille's
   verified UserId in `src/shared/OwnerConfig.luau`. The CreatorId
   fallback remains as a safety net when the place is user-owned.
4. **DimensionCrossing** stays in the same server. Only a verified owner
   using the staff trip can bypass the tutorial and 16 biome requirements.
   The normal portal checks both even for the owner. Returning works during
   a pause. The server checks its active visitor list and loaded profile
   before accepting Void actions. The server selects the collection target,
   enforces distance and cooldowns, and computes damage and egg rewards.
   No reward is granted simply for travelling.
   Santa checkout and opening require server policy approval. Only
   ProcessReceipt fulfills a live purchase. Santa listings were activated after the owner
   confirmed publication of TEST 14. The Void shop requires a recent server
   prompt and proximity to Stille. Each offer is tied to one player and character
   and expires after 90 seconds. The server consumes the offer before charging
   for a hatch. A failed grant restores the cost and allows a retry if no newer
   offer exists. Only the server selects costs, calculates damage and records
   the last rewarded half-hour in the saved profile. For an existing pet
   the server resolves its UID inside the requesting player's own bag and
   rejects placed or carried pets. The server rejects legacy infusion requests.
   Mining requires ownership and an equipped, server-issued pickaxe. The
   server accepts the reserved hotbar key only for owners of this tool. Starhearts allow existing finishes and apply
   once per pet. Offline Cash uses a one-use session token and the
   server's saved balance. The client cannot
   choose the damage, victory count or companion grant. Returning through
   the portal requires server proximity validation. PetInventory Base uses
   only the server-assigned plot in Realm I, checks ownership and activity,
   and allows at most one return every five seconds.
5. **Verify asset ownership.** Animation/audio/model asset IDs in the
   place were uploaded under the previous account. Under a new owner they
   must be re-uploaded/transferred or they will fail to load. Test every
   animation, sound, and mesh in the Stilledev universe.
6. **Provenance.** Three `(CU) README` marker scripts attribute parts of
   the build to "@fhl" via a Discord "uncopylocker" community (kept in
   `src/_reference/`, unsynced). Rights cannot be verified from the
   artifacts — see LICENSES.md. Confirm your rights to the codebase
   before commercial public release.
7. **Test Rojo sync in Studio.** `rojo build` is verified green in CI,
   but the first interactive `rojo serve` sync into a real place must
   still happen in a *copy* of the place (docs/RECOVERY.md).

## Standing rules

- Server decides all rewards. Remotes treat every argument as hostile.
- New currency/pet/purchase grants must be idempotent and server-side.
- Pass/product features must check ownership server-side (join-sync +
  `PromptGamePassPurchaseFinished` / `ProcessReceipt`), never trust the
  client's purchase UI.
- Secrets live outside git (Studio/Creator Dashboard or a secrets
  manager). CI runs gitleaks on every push.

## TEST 09 shop

Checkout remains off by default. Only a user-owned Stille6912 universe 10796398333 with an explicit checkout flag and linked IDs can enable it. The 4 supported passes are x2Cash, x2Power, AutoTrain and AutoSkip (Quick Hatch). The 12 supported developer products are four cash packs, three power packs, TrainingPotion and four guaranteed Rift pets. Pass ownership and receipt grants are checked on the server. Keep IDs stable for pending receipts. Do not enable legacy VIP, gifts, spins or paid random rewards without reviewing grants, eligibility and odds. Never put API keys in the place. Studio simulations do not verify live payments.

## TEST 10

- Session locks now use a per-connection token in the existing job string. Interrupted loads release only their own lease. Failed reads, invalid nested tables and newer schemas fail closed. No store names or saved profile fields changed. Saving still spans two stores, so do not claim atomic recovery from every outage.
- Session-local rate buckets protect common inventory, economy, preference and gameplay requests. Placed pet coordinates and hatch option indices must be finite. Server state determines damage, milestone rewards, prices, plot limits and all payouts. Creature gifting is disabled while transfer is unsupported.
- Only a successful pass ownership query or a receipt persisted with the profile grants a live purchase. No new marketplace IDs are embedded. The manual installer checks owner, root place and catalog identity when using Open Cloud. CSV mode requires the owner to verify IDs. Use temporary scoped credentials outside Studio.
- The existing Studio-only admin exception remains. Test non-staff accounts in a separate private Roblox universe. See releases/TEST-10 for remaining checks.
