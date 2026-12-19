# Runtime asset manifest

Textures are loaded by Tour.gd. The fighter sprites are 1040 x 512 RGBA atlases: 5 columns, 4 rows, 208 x 128 cells. Each cell shares a baseline. The new arenas are 830 x 376 PNGs.

| Boss | Atlas | Arena |
|---|---|---|
| Selmon Bhai | art/selmon_bhai.png | art/dance_mahal.png |
| Barroz Pappa | art/barroz_pappa.png | art/christmas_castle.png |
| Vijay na | art/vijay_na.png | art/warrior_arena.png |
| Putturumees | art/putturumees.png | art/christmas_junction.png |
| Balayya Garu | art/balayya_garu.png | art/mahasabha.png |
| Odiyan | art/odiyan.png | art/midnight_mana.png |
| Sampoornesh Babu | art/sampoornesh_babu.png | art/christmas_cinema.png |
| Govind Raj | art/govind_raj.png | art/midnight_club.png |

Existing Sahur, Chayakada, Rasheed, Shadow and three Santa form atlases are retained.

The local `asset-source/` directory preserves editable, full-resolution boss sheets, extra combat poses, arena source panels, the eight original reference photos and earlier artwork for current fighters. This directory is ignored by Godot and excluded from distribution. To regenerate the new runtime art, run `python prepare_christmas_art.py` from the project root (requires Pillow). The released asset ZIP includes the ready-to-use runtime images, not the private user reference photos.
