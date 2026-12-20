# Tests

Godot 4.5.1, Windows x64, Compatibility renderer.

- Test.gd: 148 checks passed.
- CampaignTest.gd (Easy, accepting secret encounter): 9 campaign matches, secret encounter, 3 Pe10 phases, credits reached; Govind Raj unlocked.
- CampaignTest.gd (Arcade): 9 campaign matches, 3 Pe10 phases, credits reached.
- Balayya Garu victory audio: match-only playback, volume, mute, automatic end, skip, and isolation from other victories verified.
- ScreenshotTest.gd: 13 rendered scenes, including all major opponents and Pe10 phases.

The campaign test supplies ordinary held and tapped game inputs. Retries are permitted. These tests are not a substitute for a human playtest or physical gamepad testing.

The Windows executable started and exited successfully with the updated pack in a headless smoke test.

- Touch controls: multi-finger, diagonal, independent release, special input and layout reflow tests. Windows rendering and synthetic touch hit targets verified at 1280x720, 1440x640 and 540x920.
- Web: local HTTP preview loaded the exported WebAssembly game, navigated to Stage Select, opened a match, and used Display settings and clickable on-screen controls. Browser console returned no errors.
- Android: the v1.0.0 release APK was exported using the release template, aligned, and signed with the project release key. APK signature schemes v2 and v3, non-debuggable manifest, version 1.0.0, and ZIP alignment were verified. ARM64 and ARM32, minSdk 24, targetSdk 35. No physical Android playtest yet.
- Linux: x86-64 standalone executable exported. The user ran the headless startup smoke test from their own WSL terminal and reported exit code 0. Graphical gameplay and physical controller testing on Linux remain outstanding.

## Unreleased roster and banter update

- 199 automated checks passed, including Dev Ji as the first opponent, the `#DEVJIKKOPPAM` defeat text and bitmap hashtag glyph, Rizz Khan as the penultimate opponent, and alternating localized banter for every opponent and Shadow.
- Full 11-match Easy and Arcade simulations reached the credits and all three Pe10 forms. The Easy simulation accepting Govind Raj also reached the credits and unlocked the secret challenger (one retry; Arcade simulation used 47 retries).
- Rendered screenshots confirmed the Dev Ji victory message and in-match subtitles for Vijay na and Rizz Khan. Windows startup smoke test passed. This is an unreleased local update; physical Android and Linux graphical gameplay still need testing.

## Rasheed Ikka feast update

- 221 automated checks passed (including the two requested taglines), including three distinct food projectiles, the alternating seven-shot super, counter cues, neutral player/other boss projectiles, and four original sound resources.
- Easy + secret and Arcade campaign simulations completed all 11 matches and all Pe10 phases, with Govind Raj still unlockable. Rendered entrance, food barrage, super and victory screenshots.
- Windows, Linux and Web exports compiled; the local Vercel web pack has been refreshed. Android release installer and physical-device tests are pending.

## Responsive viewport update

- 255 automated checks passed, including logical viewport layouts for 16:9, 16:10, 4:3, 5:4, 21:9, 32:9, portrait and odd pixel dimensions in Fit and Integer modes.
- Captured native rendered frames at 960×540, 960×600, 800×600, 960×408, 1152×324 and 420×720, plus integer and side-rail touch layouts. Background and HUD expand while combat geometry stays fixed.
- Full campaign simulation completed all 11 fights and all three Pe10 forms, reaching credits with zero retries. Windows, Linux and Web exports succeeded.
