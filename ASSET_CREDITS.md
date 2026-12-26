# External asset record

All five creator pages listed [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/) and declared no generative AI on 2026-12-25. Obtained via the official free option. ZIP integrity checked. All PNG files under desync-starter/art are renamed byte-for-byte copies. Frame and tile regions are editable Godot resources under visuals/. Unused originals stay outside the export.

| Pack and source | Creator | Source → local mapping and runtime use |
|---|---|---|
| [Sci-fi Lab Cyborg Platformer](https://foozlecc.itch.io/sci-fi-lab-cyborg) | aimen23b via Foozle | cyborg_platformer/cyber prisoner *-Sheet.png → player/. Idle, run cycle, jump cycle, Wall grab and double jump. 32 px cells. Jump and fall use different frame ranges, dash uses run. Echo uses opacity and facing. |
| [Critters – Flower Woods](https://foozlecc.itch.io/critters-flower-woods) | David per page, Baldur per pack readme, via Foozle | Tilesets/PNGs/Tileset.png and Background Tileset.png → flower_woods/terrain.png and background.png. Camp and Forest. |
| [Cave and Desert Tileset](https://foozlecc.itch.io/cave-and-desert-tileset) | David per page, Baldur per pack readme, via Foozle | Base Tileset/PNG/Tileset Base.png → cave_desert/terrain.png. Desert Background layers Desert 5,4,2,1 and Underground 5,3 → cave_desert/desertN.png and undergroundN.png. Dunes and Mirror. Clockwork reuses terrain and Underground 5 and 3. Core reuses terrain and Desert 5 and 4. |
| [Chromatic Campfires](https://idylwild.itch.io/campfires) | Idylwild | campfires_PNG.png → campfire/campfires.png. Four 48 px cells at y=144. Camp spawn. |
| [Animated Gems](https://karsiori.itch.io/free-pixel-art-gem-pack) | karsiori | GEM 1 - {TURQUOISE, GOLD, PURPLE} - Spritesheet.png → crystals/{forest,dunes,mirror}.png respectively. Ten 18×30 frames each. |

The three Foozle readmes and the gem readme also specify CC0. The campfire license is documented on its creator page. Both terrain credits are recorded because the creator names differ between the pages and the included readmes. No license discrepancy found. No missing packs. Human team to link all five pages on itch.io.

## Original archive SHA-256

```
f5d50124a18f059db8301e71a69bc09b127e193dce701672ba37984f57565063  assets_inbox/Foozle_2DC0007_Science_Fiction_Labs_Cyborg_Platformer.zip
a9079f773792760dc45ac4e11553b070d39e92e782d4cd0e13ad5e66f35d1242  assets_inbox/Foozle_2DT0004_Critters_Tileset_1_FlowerWoods_Pixel_Art.zip
007c027243099968ed6a951a8cc08696b43b0b6f6953a2cf4133c7c6350511bc  assets_inbox/Foozle_2DT0007_Cave_and_Desert_Tileset_Pixel_Art.zip
73863ef709fd74cd321ac0951db37a4b5a5d5594356ad8619f889b4e3d153cc3  assets_inbox/Idylwild's Chromatic Campfires.zip
cb72c6994fb45128c400db2b5922f0a0827e6ae6f2737bcbbc132a48ddf05a41  assets_inbox/Pixel Art Gem Pack - Animated.zip
```

## Fractured Timeline reuse · 2026-12-26

The Timeline rooms reuse the existing Cave and Desert terrain atlas and Underground 5 and 3 layers. The Guardian uses the same licensed cyborg idle/run frames in its three forms. Its reward uses the existing Mirror gem clip. Hazard overlays and interaction prompts are functional UI. No added PNGs, audio or new licenses.

## Echoing Depths reuse · 2026-12-26

Depths reuses the approved Cave and Desert terrain atlas and Underground 5 and 3 backgrounds, Sci-fi Lab Cyborg idle and run frames for the delayed pursuer and Choir, and Animated Gems clips `mirror` for bell targets and `dunes` for ranged shots. Labels and colored hit areas communicate game state. No additional media, generated artwork, sounds or external licenses. The submitted test project included no audio files.
