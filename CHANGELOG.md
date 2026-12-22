# Changelog

## V1.2.3 - Windows compatibility

- Windows defaults to Direct3D 11 through ANGLE, capped at 60 FPS. The first launch resets display mode, resolution and pixel scaling.
- Hold Shift at startup or press F11 to restore a 640x360 window. The Windows installer also adds a Direct3D 12 recovery shortcut with audio disabled.
- Ignore zero-size windows during display changes.

## V1.2.2 - Windows stability update

- Windows now starts with Direct3D 12. The game data is bundled into SlopFighter.exe so older packs cannot be mixed with the new build.

## V1.2.1 - Windows graphics hotfix

- Windows now prefers Vulkan to avoid crashes in the NVIDIA OpenGL driver. Windows game logs are enabled for troubleshooting.

## V1.2.0 - Secret Santa

- Choose one of two timed rewards by fighting. Eight shuffled challenges, five gifts, and 500 points per delivery.
- Switch to classic fights in Options. Training remains consistent.
- Browser lobby launches Arcade, Stage Select or Training directly.

## V1.1.1 - Responsive Display Update

- Responsive, edge-to-edge arena rendering and HUD for different display aspect ratios. Fighter proportions and combat physics remain unchanged; touch controls retain their dedicated space.

## V1.1.0 - Christmas Arcade Update

- Redesigned Vercel landing page with real Christmas key art, gameplay screenshots, responsive navigation, trailer player and browser game launcher.

- Dev Ji introduces himself with “Ath eppo parayan kazhiyila”; Rizz Khan opens with “Ammayi!! fish fry”. Both lines also appear in match banter.

- Rasheed Ikka runs a Christmas porotta-and-beef stall. Food projectiles, a seven-shot feast super, food-themed Malayalam banter, kitchen percussion, custom entrance and victory visuals. Existing combat timing and damage are preserved.

- In-match trash-talk subtitles alternate between Festive Shadow and every boss in Malayalam, Tamil, Telugu and Hindi.

- Dev Ji opens the campaign; defeating him displays `#DEVJIKKOPPAM`.
- Rizz Khan is the penultimate boss, immediately before Pe10. Eleven regular matches; Govind Raj remains optional.

## v1.0.0 — Christmas Arcade

The first public release of Slop Fighter, an independent Christmas-themed arcade fighter set in Kerala.

- Play as Festive Shadow in a nine-match campaign, with an optional secret challenger, Govind Raj, and a three-phase Pe10 finale.
- Eight named regular bosses, including Balayya Garu with his dedicated match-victory audio. Unrequested filler characters have been removed.
- Arcade with saved progress, Stage Select, Training, and adjustable difficulty, audio, controls and accessibility settings.
- Keyboard, controller and multitouch input; responsive on-screen controls for Android and touch-enabled browsers.
- Fullscreen, 23 desktop resolution presets, six window aspect ratios, and fit or integer scaling without distorting the arena.
- Windows x64, Linux x64, Android ARM (Android 7.0+), and single-threaded WebGL 2 browser builds with static Vercel deployment support.

### Downloads

- Windows setup: run `SlopFighter-Christmas-Windows-Setup.exe` for a per-user installation and Start menu shortcut. The installer is unsigned.
- Linux: install the Debian/Ubuntu amd64 package with `sudo apt install ./SlopFighter-Christmas-Linux-amd64.deb`, or extract the portable ZIP on another compatible Linux distribution.
- Android APK: install the non-debuggable release-signed v1.0.0 build directly; Play Store distribution requires separate setup.
- Web ZIP: extracted static hosting files and Vercel configuration. A compatible WebGL 2 browser and HTTP(S) hosting are required.
- SHA-256 manifest verifies the release downloads.

### Testing and limitations

148 automated game checks passed; the Easy campaign with the secret challenger and the Arcade campaign reached the credits. Windows startup, local browser gameplay and touch input were checked. Linux headless startup succeeded in the user's WSL environment; physical Android gameplay, full Linux graphical playtesting, and physical controller testing remain outstanding. See `docs/TESTING.md`.

Original code is licensed under PolyForm Noncommercial 1.0.0. See `ASSETS-LICENSE.md` and `THIRD_PARTY_NOTICES.md` for separate asset terms; third-party material is not relicensed by the project.
