# Star Lamp Study

Mobile-first Godot escape game prototype for the next Kindle book plan.

## Run

```bash
godot --path experiments/godot-mobile-escape-book/sample-game/star-lamp-study
```

## Smoke Test

```bash
godot --headless --path experiments/godot-mobile-escape-book/sample-game/star-lamp-study --script res://tools/smoke_test.gd
```

Expected result:

```text
Smoke test passed: key -> box -> chart/lens -> clock -> drawer -> door clear route works.
```

## Clear Route

1. Go to `窓辺`.
2. Take `小さな鍵`.
3. Open the item detail and choose `選択して使う`.
4. Go to `本棚`.
5. Use the key on `小箱`.
6. Take `時計の針`.
7. Take `星図の切れ端`.
8. Open `時計の針` detail and choose `選択して使う`.
9. Go to `時計`.
10. Use the clock hand.
11. Take `星読みレンズ`.
12. Open `星図の切れ端` detail and choose `レンズで読む`.
13. Remember the revealed number.
14. Go to `机`.
15. Enter the revealed number.
16. Take `星のメダル`.
17. Open the item detail and choose `選択して使う`.
18. Go to `扉`.
19. Use the medal on `星のくぼみ`.
20. Clear.

## Current Scope

Implemented:

1. Portrait 540x960 project settings.
2. Multi-scene escape game:
   - 部屋全体
   - 本棚
   - 机
   - 時計
   - 扉
   - 窓辺
3. GPT-generated scene backgrounds.
4. Number puzzle.
5. Inventory selection.
6. Item detail modal.
7. Item use.
8. Items disappear from scenes after pickup.
9. Scene state changes after puzzle progress.
10. Autosave/load.
11. Reset.
12. Headless smoke test.
13. Scene transition flash.
14. Item pickup animation.
15. Puzzle success star burst.
16. Door opening animation with generated open-door image.
17. Procedural sound effects.
18. Mute toggle with save/load.
19. Hotspot guide toggle.
20. Item-detail puzzle reveal with `星図の切れ端` + `星読みレンズ`.
21. Less prototype-looking default play mode with hidden hotspot labels.
22. Title screen.
23. New game / continue flow.
24. Help dialog.
25. Blinking star markers on tappable areas.
26. Marker color changes by state.
27. State patches to reduce picked-up item visual contradictions.
28. Window background switches after key pickup so the key no longer remains visible.
29. App icon source plus main and adaptive Android icon assets.
30. Android APK/AAB export presets and signing-safe helper scripts.
31. Bilingual privacy policy and store-listing draft.

Not implemented yet:

1. iOS export preset.
2. Real-device layout verification.
3. Store screenshots.
4. Public privacy/support page hosting (the copy is prepared in `store/`).

## Book Notes

This is now closer to a short release candidate, but it still needs real-device and store-export checks before submission.

It is enough to support a first manuscript chapter about:

1. Why a one-room escape game is a good mobile teaching target.
2. How hotspots map to game state.
3. How inventory item use works.
4. How to keep the first mobile game small.
5. How generated backgrounds change implementation:
   - background image per scene,
   - tappable rectangles over the image,
   - state-driven hotspot visibility.
6. How small animations improve the feel:
   - item pickup feedback,
   - puzzle unlock feedback,
   - final door-open sequence.
7. How to add simple procedural audio without external assets:
   - pickup sound,
   - unlock sound,
   - door opening sound,
   - clear jingle,
   - mute state saved with the game.
8. How to add a small but real puzzle chain:
   - hidden key,
   - locked box,
   - item detail,
   - lens-based clue reveal,
   - final unlock.
9. How to add release-facing app flow:
   - title screen,
   - new game,
   - continue,
   - help.
10. How to make generated-background escape games playable:
    - hotspot markers,
    - state colors,
    - pickup-state masking.
