# External asset record

The original five creator pages listed [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/) and declared no generative AI on 2026-12-25. Obtained via the official free option. ZIP integrity checked. All PNG files under desync-starter/art are renamed byte-for-byte copies. Frame and tile regions are editable Godot resources under visuals/. Unused originals stay outside the export.

| Pack and source | Creator | Source → local mapping and runtime use |
|---|---|---|
| [Sci-fi Lab Cyborg Platformer](https://foozlecc.itch.io/sci-fi-lab-cyborg) | aimen23b via Foozle | cyborg_platformer/cyber prisoner *-Sheet.png → player/. Idle, run cycle, jump cycle, Wall grab and double jump. 32 px cells. Jump and fall use different frame ranges, dash uses run. Echo uses opacity and facing. |
| [Critters – Flower Woods](https://foozlecc.itch.io/critters-flower-woods) | David per page, Baldur per pack readme, via Foozle | Tilesets/PNGs/Tileset.png and Background Tileset.png → flower_woods/terrain.png and background.png. Camp. |
| [Cave and Desert Tileset](https://foozlecc.itch.io/cave-and-desert-tileset) | David per page, Baldur per pack readme, via Foozle | Base Tileset/PNG/Tileset Base.png → cave_desert/terrain.png. Desert Background layers Desert 5,4,2,1 and Underground 5,3 → cave_desert/desertN.png and undergroundN.png. Dunes, Clockwork, Timeline and Depths. Camp uses the sky and cloud layers. |
| [Chromatic Campfires](https://idylwild.itch.io/campfires) | Idylwild | campfires_PNG.png → campfire/campfires.png. Four 48 px cells at y=144. Camp spawn. |
| [Animated Gems](https://karsiori.itch.io/free-pixel-art-gem-pack) | karsiori | GEM 1 - {TURQUOISE, GOLD, PURPLE, RED} - Spritesheet.png → crystals/{forest,dunes,mirror,clockwork}.png respectively. Ten 18×30 frames each. |

The three Foozle readmes and the gem readme also specify CC0. The campfire license is documented on its creator page. Both terrain credits are recorded because the creator names differ between the pages and the included readmes. No license discrepancy found. The original turquoise and purple filenames remain for asset compatibility. Their clips are now depths and timeline. Depths also uses purple for bells and gold for shots. The corrupted echo uses the player’s frames.

## Original archive SHA-256

```
f5d50124a18f059db8301e71a69bc09b127e193dce701672ba37984f57565063  assets_inbox/Foozle_2DC0007_Science_Fiction_Labs_Cyborg_Platformer.zip
a9079f773792760dc45ac4e11553b070d39e92e782d4cd0e13ad5e66f35d1242  assets_inbox/Foozle_2DT0004_Critters_Tileset_1_FlowerWoods_Pixel_Art.zip
007c027243099968ed6a951a8cc08696b43b0b6f6953a2cf4133c7c6350511bc  assets_inbox/Foozle_2DT0007_Cave_and_Desert_Tileset_Pixel_Art.zip
73863ef709fd74cd321ac0951db37a4b5a5d5594356ad8619f889b4e3d153cc3  assets_inbox/Idylwild's Chromatic Campfires.zip
cb72c6994fb45128c400db2b5922f0a0827e6ae6f2737bcbbc132a48ddf05a41  assets_inbox/Pixel Art Gem Pack - Animated.zip
```

## Four-world boss packs

All three official download pages were reviewed on 26 December 2026. Each lists game use and modification rights and declares no generative AI. These packs have their own terms. No original archives, editable character projects or separate licensed source sheets are included in the release ZIP. Use the official downloads to prepare an authorized local build.

| Creator and pack | Runtime mapping and use | Creator terms |
|---|---|---|
| [Kronovi- · Mecha-Stone Golem](https://darkpixel-kronovi.itch.io/mecha-golem-free) | PNG sheet/Character_sheet.png → bosses/clockwork.png. 100 × 100 cells. Idle, glow, ranged attack, block and defeat. | Commercial and noncommercial projects and edits permitted. Do not redistribute or resell the asset pack. |
| [CreativeKind · NightBorne Warrior](https://creativekind.itch.io/nightborne-warrior) | NightBorne.png → bosses/timeline.png. 80 × 80 cells. Idle, run, attack, hurt and death. | Commercial and noncommercial projects and edits permitted. No redistribution or resale of the asset. |
| [Bruno Farias · Free Pixel Art Character Boss](https://bruno-farias.itch.io/sidescroller-character-boss) | Dead_anin.png → bosses/depths.png. 80 × 80 cells. Idle, attack, hit and death. Used for the Choir and its copies. | Personal and commercial use, editing and redistribution of free assets permitted. No paid pack used. |

The sheets are unchanged. Godot selects regions, plays frames, flips and scales sprites. No music, voice recordings or sound effects. The human team should link all eight pack pages on itch.io.

## Boss download SHA-256

```
760bce7c53ae803ca2e7280585a862219a56dfaf71b1b19f9ab7b5702930ad92  Dead.rar
7ad4f229be547daaa8868fb5b6f46bf0c4525dc716f2e3bf285acd86c8d52929  NightBorne.zip
79cb7d9864015f80c7eba72da620e57bf769ec346ce411e5cbbbc1dd35e766de  Mecha-stone Golem 0.1.zip
```
