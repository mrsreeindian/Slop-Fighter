# Slop Fighter development

Open project.godot in Godot 4.5.1 and press F5. No external runtime dependencies. The arena keeps a 640x360 logical canvas at 60 Hz using the compatibility renderer.

- Game.gd — menus, controls, progression, save data, round manager
- Duel.gd — combat simulation, motion parsing, frame data, collision, AI
- BossData.gd — boss profiles, move names, super types
- Tour.gd — roster, arenas, cutscenes, boss form selection
- Cabinet.gd — sprite rendering, HUD, particles and effects
- Hardware.gd — input, sound and pad vibration
- art/ — runtime atlases and backgrounds; audio/ — music notes and effects
- asset-source/ — local editable artwork and reference photos (excluded from imports and releases)
- docs/ — asset manifest, test notes and gameplay preview

Run these commands with the Godot 4.5.1 executable on PATH:

```sh
godot --headless --editor --import --quit
godot --headless --script Test.gd
godot --headless --script CampaignTest.gd -- secret
godot --headless --script CampaignTest.gd -- arcade
godot --headless --export-pack "Windows Desktop" SlopFighter.pck
```

For all four export presets, see [deployment instructions](DEPLOYMENT.md). The source ZIP omits generated editor caches and private full-resolution artwork; all runtime assets are included. The optional local `prepare_christmas_art.py` script regenerates the sixteen new textures from `asset-source/` using Pillow.

## Artwork and audio

The eight new boss atlases are based on the supplied character references. Odiyan is clean-shaven. Each runtime atlas contains 20 pose slots on a 5 x 4 grid. Pose reuse and timing-based animation are intentional; the sprites are generated interpretations rather than exact photographic likenesses. Only the named opponents are in the campaign. All stages use original generated scenery, with animated winter effects in the appropriate arenas. Original music and sound effects are synthesized locally; Balayya Garu has the supplied victory recording; the ending uses original music and an original dance gag.

## Testing and limitations

The automated checks exercise input, combat, menus, new asset paths, Pe10 phase transitions and secret encounter progression. Automated campaign players use game input without changing health/timers/outcomes. Rendered screenshots cover the title and major boss fights. Physical controllers, human balance and native Android and Linux launch tests require suitable hardware or an available runtime. Bosses share several combat archetypes and key poses, while their AI, visuals, names and move pools vary. Difficulty still adjusts opponent damage along with AI.

See [the asset manifest](ASSETS.md) and [the test notes](TESTING.md).

## Windows package

The Windows release pairs the Godot 4.5.1 editor executable running in game mode with a separate main pack. Keep SlopFighter.exe and SlopFighter.pck together. License notices are in Godot-Licenses.txt. Player progress is stored in user://arcade.cfg.

## Trailer

The 32-second trailer uses choreographed captures of the game's combat simulation, added title cards and camera moves, an original score and English narration synthesized with Microsoft Ravi. The MP4 includes an optional English subtitle track. Keep the video and cover in the docs/ subdirectory when packaging the README. The game does not load either file.
