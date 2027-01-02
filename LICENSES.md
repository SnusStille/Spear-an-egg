# Licenses & provenance — Spear an Egg!

## Game code and content

© Stilledev (Stille). All rights reserved.

No open-source license is granted for this repository. The code is
published here as a private production asset (or, if the repository is
public, as source-available showcase only — no reuse rights implied).

## Provenance findings (migration audit, 2026-12-28)

The place was acquired as a finished build. The migration audited every
script for attribution/licensing markers. Results:

- **No per-file license headers** exist in the game's scripts
  (`src/server/`, `src/shared/`, `src/client/`). No MIT/Apache/GPL texts
  were embedded anywhere in the place.
- **Three marker scripts** named `(CU) README` (one each in
  `ReplicatedStorage`, `ServerStorage`, `Workspace`) contain only an
  attribution note:

  ```
  -- Scripted by @fhl (discord: @8.sw)
  -- Expect Bugs or Any mismatch things that occured in-game
  -- This is a VIP files from Codex Uncopylocked, No leaking this at anywhere, please.
  -- > discord.gg/uncopylocker
  ```

  These three markers are preserved verbatim in `src/_reference/`
  (they are not synced by Rojo and were never functional game code).
  They indicate that at least part of the build passed through a
  "Codex Uncopylocked" (CU) distribution channel attributed to
  "@fhl". **Rights in that material cannot be verified from the place
  artifacts.** Stilledev should confirm its rights to the codebase —
  purchase records, transfer agreement with the previous owner, or the
  CU terms — before public commercial release.

- **Previous-owner branding** ("FyoHere"/"FYO") found in configs and UI
  strings was Stilledev-replaced during migration (Stilledev / "Spear
  an Egg!" / stilledev.se). Two internal, non-visible variable names
  (`fyoDraw` in client duel code) remain as harmless identifiers.

- **Roblox assets** (models, meshes, animations, audio, decals) inside
  the place were uploaded under the previous account. Their licenses
  travel with the uploader's rights; under the Stilledev universe they
  must be re-uploaded/verified (docs/PUBLISHING.md §4).

## Third-party components in this repo's tooling (not shipped in-game)

| Component | License | Used for |
| --- | --- | --- |
| Rojo | MIT | place building/sync (dev-time only) |
| StyLua | MIT | syntax/format checks (dev-time only) |
| Selene | MIT | linting (dev-time only) |
| zstandard / lz4 (Python) | BSD / BSD | `.rbxl` parsing tooling (dev-time only) |

None of these are distributed inside the game experience.


## Overhead Tags

UI by UIverse. RoleBadge.luau adapts the text badge from the supplied Tag pack for in-game use. Keep the UIverse credit. Do not resell or reupload the pack.

## TEST 13

Stille supplied the original `Void Map2.rbxl` (SHA-256 `cd22159eeba8b2eb4363aeabe3068a0723c38ae668334d9151d4f05d13212dd6`). The derived Voided Forest model contains the map geometry, signs and visual assets without its embedded scripts. Credit and ownership of third-party material remain with its original authors. No distribution rights are implied. The separately supplied Aquatic Aura package by SemiiDev was excluded.

The TikTok edit uses the supplied gameplay recording and an original instrumental rendering of Edvard Grieg's public-domain *Peer Gynt Suite No. 1*, Op. 46, IV (C. F. Peters, Leipzig, 1888).

## TEST 19

Starheart uses [Kenney's Platformer Kit heart](https://github.com/shorepine/kenney/blob/3694c6879e487c108f55677be7dd2ca75b07cc3b/3d/platformer/heart.glb), distributed under [CC0](https://creativecommons.org/publicdomain/zero/1.0/). The mesh was converted into indexed Roblox wedge geometry in `UIKit.Starheart`, recolored and decorated with a gold star. Both the shop and bag render it locally.

## TEST 22

WinterRelics contains eight filtered rigs and image references supplied by the owner in Chop a Tree and Grow an Egg (1).rbxl. No scripts from that place are included. Verify asset rights and Roblox permissions before publication.

## TEST 23

SkyRelics contains the Wyvern rig and Starfall Egg artwork reference from the owner's supplied `Chop a Tree and Grow an Egg (1).rbxl`. Nightwing uses the rig's original bones and a new local animation. The Christmas egg and eight portrait references come from the same supplied place. No imported game scripts or audio were added. Confirm rights and Roblox asset permissions before publication.

## TEST 24

`src/assets/ForgeRelics.rbxm` includes the Primal Altar geometry from the owner's supplied `Chop a Tree and Grow an Egg (1).rbxl`. The fruit recipe and Titan fight inspired the pet fusion and strike effects. The imported altar contains no scripts. The pavilion and faceted Crystal Dragon are new Roblox geometry. Check rights to publish the supplied assets before release.

## TEST 25

`src/assets/Orchard.rbxm` contains filtered tree, ground, mountain and fruit geometry from the owner's supplied `Chop a Tree and Grow an Egg (1).rbxl`. It reuses Lobby.TreeZones and Scenery.OrchardExtension, with repeated terrain, adjusted colors and an open path. The grove order, fruit names, base XP and health values come from EggGame. The spear and feeding code adapts the harvest and XP mechanics to this game's profiles. Imported geometry contains no executable scripts. Verify publishing rights and Roblox mesh permissions before release.

## TEST 26

The orchard uses three short sound effect references from EggGame.Trees in the owner's supplied `Chop a Tree and Grow an Egg (1).rbxl`. FruitHit uses 9120809954, FruitPop uses 106984966606682 and FruitBonus uses 4612374393. Check publication rights and Roblox audio permissions for the destination experience in Studio.

## TEST 27

The owner's supplied `Chop a Tree and Grow an Egg (1).rbxl` provided the references for the elastic feeding animation in MealFx, the TreeDrops arcs and pickup motion, and the orchard effects. The leaf particles reference the Gold Mutation and green leaf textures 104213452980531 and 138965102259499. FruitThud uses Trees.Sounds.Thud 9113805612. The controller adapts the effects to spears, pet growth and the player's motion preferences. Check distribution rights and the destination experience's access to these textures and sound in Studio.

## TEST 28

The owner supplied `New Model fuse machine By Mr_Wyzoxx.rbxm` and `Classic Studded Eggs.rbxm`. The filtered geometry in `src/assets/Workshop.rbxm` contains the machine's pad and housing and eight eggs. The winged egg has a new jewel setting. The pack also contains local Gravity Papaya and Sunbloom models. No code, prompts, interfaces or remote references were copied from the supplied models. Run `scripts/pack_workshop.luau` with Lune and the two files in the order listed above to regenerate the pack. Check rights to redistribute and publish both supplied packs before release.
