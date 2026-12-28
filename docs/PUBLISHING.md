# Publishing guide — Spear an Egg! (Stilledev launch)

Everything that must be verified/recreated under the **Stilledev** account
before the migrated game goes public. **None of the IDs currently in the
code are valid for a Stilledev-owned universe** — they belonged to the
previous owner's experience. Never invent IDs; only paste IDs you created
and verified in the Creator Dashboard.

## 1. Experience & place

- [ ] Create/claim the experience under the Stilledev account (Stille's
      account or Stilledev group). Note the new **UniverseId** and
      **PlaceId** — the place must be the one this repo's Rojo project
      builds/syncs to.
- [ ] Publish the base place (map, models, leisure content) to that
      PlaceId from Studio **before** the first Rojo sync, so Rojo merges
      scripts into a real place instead of an empty one.
- [ ] First Rojo sync into a **copy** of the place
      (`rojo serve default.project.json`, connect, verify tree, playtest).
      Only then sync the real launch place. (docs/RECOVERY.md)

## 2. Ownership

- [ ] Set `OWNER_USER_ID` in `src/shared/OwnerConfig.luau` to Stille's
      verified numeric Roblox UserId (Creator Dashboard → account page).
      Never use username/display-name as identity.
- [ ] Confirm the experience creator is Stilledev (the fallback
      `game.CreatorId` path in OwnerConfig/OwnerAuth depends on it).
- [ ] Optionally add trusted admins to `ADMIN_USER_IDS` in
      `src/server/Modules/OwnerAuth.luau` (numeric UserIds only).
- [ ] Verify in-game: owner panel appears for Stille only; a test alt
      account sees no admin UI and admin remotes return denied.

## 3. Monetisation (recreate everything)

Create under the Stilledev universe, then update the code:

| Item | Where the ID lives in code |
| --- | --- |
| VIP pass | `VipConfig.PassId` (`src/shared/VipConfig.luau`) |
| ×2 Cash / ×2 Power / ×2 Luck passes | `ProductCatalog.PassIds` (`src/shared/ProductCatalog.luau`) |
| AutoSkip pass | `ProductCatalog.AutoSkipPassId` |
| ×2 Train Speed pass | `ProductCatalog.SpeedPassId` |
| AutoTrain (dev product) | `ProductCatalog.AutoTrainProductId` → grant wired in ShopService |
| x50 Training Bubble (dev product) | `TrainingBubbleConfig.Paid.Rainbow.ProductId` → grant wired |
| Void spear products | `VoidSpearConfig` product list → grant wired |
| Lucky Spin products | `LuckySpinConfig.Products` → grant wired |
| Cash/power packs, rift eggs, machine level, potions, offline double, starter pack, gifts | `ProductCatalog` items — **grant handlers NOT implemented** (SECURITY.md #2). Implement handlers before enabling these products. |

- [ ] Prices in code must match Creator Dashboard prices.
- [ ] Test each purchase with a test account (one of each kind), confirm
      exactly-once delivery, then disconnect/reconnect and confirm no
      double grant on redelivery.
- [ ] Badges (if any): recreate under the new universe and update badge
      IDs in code; verify awarding in a live server.

## 4. Assets & permissions

The place references 1.6M instances' worth of assets uploaded under the
previous account. Under a Stilledev-owned universe, assets you don't own
may fail to load (animations especially).

- [ ] In Studio (new universe): playtest every animation, sound, mesh,
      decal, and particle. Fix access errors by re-uploading owned
      copies and updating the asset IDs **in the place** (scripted asset
      IDs live in `src/shared/` configs — update those in git).
- [ ] Audio: confirm all `rbxassetid://` sounds are owned/licensed for
      the new experience; replace any that aren't.
- [ ] Animation permissions: rigs owned by Stilledev only; re-upload any
      animation the new owner can't use.

## 5. Services & APIs checklist

- [ ] DataStores: first live join creates `SpearAnEgg_v1` /
      `SpearAnEgg_sessions` automatically. Join with owner + alt,
      leave, rejoin, verify persistence; watch Output for
      `[DataService]` warnings (docs/DATABASE.md).
- [ ] Teleport: DimensionCrossing is **not implemented** server-side and
      its config references former places (10775920583 / 10792220563).
      Leave doorway features disabled until tickets are properly
      implemented and place IDs replaced with verified Stilledev ones.
- [ ] Marketplace: pass/product prompts from the client UI must resolve
      to the recreated IDs (step 3) — test prompts, don't just test
      grants.
- [ ] Open Cloud: not used yet. If added later, keys stay outside git.

## 6. Pre-launch QA (in the new universe, private place)

- [ ] Spawn, plot assignment, first throw, egg pick, tutorial steps 1–7.
- [ ] Training machine loop, bubble claim, machine upgrade.
- [ ] Pet place/pickup/sell (incl. multi-sell), hotbar, index.
- [ ] Daily reward, lucky spin, achievements equip (claimed-only).
- [ ] Giant egg event join/hit/break rewards.
- [ ] Leaderboards populate; DataService session lock holds across
      server hops (join server B immediately after leaving A).
- [ ] PC + mobile client; Studio Output free of errors.
- [ ] No former-owner branding anywhere in UI text; no debug/admin UI
      visible to non-admins.

## 7. Rollout & rollback

1. Private place → team test (Stille + alts).
2. Small public whitelist days → monitor DataService logs + economy.
3. Public launch.
Rollback = republish the previous place version (Studio version
history) and/or revert the git commit; DataStore writes are
schema-versioned (`_schema`) so a code rollback must still understand
the newest saves — prefer forward-fixes for data issues.
