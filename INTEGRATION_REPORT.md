# DESYNC four-world integration report

**27 December 2026.** The playable route is Camp → any of four pits → puzzle and boss → physical crystal → Camp. The last gate is the ending. Earlier handoff notes and backup locations for the eight-area build are preserved in Git at `git show b54d493:INTEGRATION_REPORT.md`. [PROGRESS.md](PROGRESS.md) retains the chronology.

## What changed

- Kept Echoing Depths, Fractured Timeline, Clockwork Ruins and Echoing Dunes. Removed the Forest, Mirror and Core routes, their exclusive scripts, mechanics, previews, tests and rescue state. The two legacy gem image names are still used by Depths and Timeline. Shared terrain, platformer controls and replay assets remain.
- Replaced the old Camp portals with four actual holes. Enter by falling through the threshold. Each has a level run-up and a safe return. Moved practice terrain to the left of the spawn. Added smooth physics-timed transitions, faster retries, a single in-flight transition guard and explicit pause on browser focus loss.
- Separated winning from claiming a crystal. Leaving before pickup takes the player back to the reward on re-entry. Completed puzzles and boss facts survive retry. No boss can grant two crystals. The Camp gate lists missing worlds, shows four crystal indicators and accepts grounded E at 4/4. The victory panel can reset the run.
- The pause menu provides a Camp map with progress, key bindings and help for the active world. Return to Camp preserves facts. Restart Run asks for confirmation. Rules, contacts and camera movement continue to use the fixed-step host.
- Replaced the first Clockwork section with the v2 mechanisms. Kept the gear section and drain connection. Added the Mecha-Stone Golem. The two Clockwork locks now have distinct Wait and LOCK states. The Timeline Guardian uses NightBorne Warrior. The Silent Choir uses Bruno Farias' free boss. Dunes uses a hostile replay of the current character. [Asset records](ASSET_CREDITS.md) cover the creator terms, mappings and original downloads.
- Tightened release checks for required scenes, nested resources, boss sheets, retired paths and test exclusions. The complete run is exercised against the actual PCK with an outside driver. Desktop and browser evidence is in [TEST_REPORT.md](TEST_REPORT.md).

## Regional inputs

The original ZIPs are local inputs under `incoming/`. Their code was adapted to the active host. Other incoming archives, old backups and historical packages remain outside the runtime and were left in place.

| Input | SHA-256 |
|---|---|
| `clockwork_a_v2.zip` | `5b431c7b590c5cf17588b26b308869760f8f167f35be45444508d896ebd3c481` |
| `clockwork_b_section3.zip` | `8274c15ab751d553c1904e9192239acc7a236f97e97860d4d9264888f29e37b7` |
| `depths_section.zip` | `080be14eb406267b777a82f41f6ff3032996f2d2fa9181ce778b074842bbbc90` |
| `timeline-A.zip` | `d6efabe0326127545a3db4528013936eb656137da31c057f5416cec89f9c7285` |
| `timeline-B.zip` | `d035bfd56063002d479f2100790f354b68c0889f959aa0bb765c8ad24d73f95f` |

## Corrections and open risks

- The moving-hazard test uses a shared swept rectangle intersection after the original segment approach failed in Godot. Frozen Clockwork bodies wait for clearance before becoming solid. The player clock stays independent of local fields.
- Boss art is installed only from hash-verified local inputs. A fresh Git checkout can exercise development diagnostics. The release script requires prepared sheets. No game asset downloads happen while playing.
- The standard font lacks the original menu symbol. The three-dot menu uses a checked glyph. The gate tiles now sit behind the actor and below the text. The controls table fits the native menu. Web scaling checks visible frame size when a high-density canvas would otherwise make the game too small.
- The build is silent and session-only. Closing or reloading clears progress. No external service is needed to play after loading. No hosted itch.io test, human playability approval or submission has been completed here. See [integration guide](INTEGRATION_GUIDE.md) for the handoff.
