# Publishing guide — Spear an Egg! (Stilledev launch)

Use Stille's user-owned Spear an Egg! experience. Confirm the Dashboard
universe 10796398333 and starred start place 93554999187246 before publishing.
The tracked `Spear and Hatch.rbxl` is the historical recovery file.
Use the full test export or sync Rojo into a backed-up copy of the current place.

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

- [x] `OWNER_USER_ID` in `src/shared/OwnerConfig.luau` is set to Stille's
      verified numeric Roblox UserId. Never use username/display-name
      as identity.
- [ ] Confirm the experience creator is Stilledev (the fallback
      `game.CreatorId` path in OwnerConfig/OwnerAuth depends on it).
- [ ] Optionally add trusted admins to `ADMIN_USER_IDS` in
      `src/server/Modules/OwnerAuth.luau` (numeric UserIds only).
- [ ] Verify in-game: owner panel appears for Stille only; a test alt
      account sees no admin UI and admin remotes return denied.

## 3. Monetisation

- In Creator Dashboard select the correct experience under Stille6912.
  Use Monetization → Passes for one-time perks and Developer Products
  for repeatable purchases. Roblox handles payouts to the creator.
- Record the numeric IDs from this universe in `src/shared/ShopBindings.luau`.
  Verify the type, owner, universe and reward manually before binding.
  Zero means unlinked. Never enter a credential here.
- TEST 03 ships with all 61 historical mappings cleared. Leave
  `checkoutApproved` false. The future pass prompt supports only
  `x2Cash` and `x2Power` following explicit approval and testing.
  Studio simulates purchases, so it cannot verify real ownership or payout.
  Check the price, cancellation, rejoin, existing owners and real benefit
  in an isolated test experience with its own catalog and target settings.
- Keep Developer Products off sale. The remaining grant paths, eligibility
  rules for random rewards, and receipt persistence require testing.
  Check external sales and pending orders before replacing an active catalog.
  Unrecognized receipts stay pending. Existing player data is preserved.
- Run `lune run scripts/check_shop.luau` and `lune run scripts/check_spawn.luau`
  for offline checks. In Studio confirm the four spawn avatars, original poses,
  sign, prompt, and the R6 shopkeeper's accessories. Watch Output for
  `[SpawnAvatars]`. Avatar assignments never grant permissions.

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
