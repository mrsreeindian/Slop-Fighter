# Tests

Godot 4.5.1, Windows x64, Compatibility renderer.

- Test.gd: 195 checks passed.
- CampaignTest.gd (Easy, accepting secret encounter): 30 regular matches, secret encounter, 3 Santa forms, credits reached; Govind Raj unlocked.
- CampaignTest.gd (Arcade): 30 regular matches, 3 Santa forms, credits reached.
- ScreenshotTest.gd: 15 rendered scenes, including all major opponents and Santa forms.

The campaign test supplies ordinary held and tapped game inputs. Retries are permitted. These tests are not a substitute for a human playtest or physical gamepad testing.

The staged release was imported, exported to a main PCK, rendered using the packaged PCK and launched directly with the paired executable. Both smoke tests exited successfully.

After project cleanup, a fresh Godot import, all 195 automated checks, a complete Easy campaign including the secret encounter, and a launch of the newly exported standalone pack passed. The sixteen regenerated Christmas textures were verified byte-for-byte against the original runtime assets.
