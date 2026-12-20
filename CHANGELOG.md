# Changelog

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
