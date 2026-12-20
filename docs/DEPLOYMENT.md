# Multi-platform builds

The project uses Godot 4.5.1 and its matching export templates. The Compatibility renderer supports desktop OpenGL and WebGL 2. No separate game backend is required.

## Vercel

The `web/` directory at the repository root is a complete prebuilt Godot Web export. The web preset uses single-threaded WebAssembly so special cross-origin isolation headers are unnecessary. `vercel.json` serves only the static `web/` directory.

1. Commit and push the updated project, including all files in `web/`.
2. In Vercel, create a project by importing the GitHub repository. Set the Root Directory to the repository root.
3. Choose Framework Preset **Other**. Leave Install Command and Build Command empty. Set Output Directory to **web** (already set in `vercel.json`).
4. Deploy and open the generated HTTPS URL. Select Play to enable audio. The browser saves campaign progress in local site storage.

No API keys, server code, Node dependencies, or serverless functions are required. The included recording and reference-based artwork may have third-party rights; review distribution rights before making the site public.

To update the web game, re-export into `web/index.html` and commit the generated files together. Keep `cover.webp`, the `media/` directory (game screenshots, icon and trailer), and the licenses directory. The page HTML is generated from `web_shell.html`; landing changes must be preserved there for future exports. Test locally by serving over HTTP, not by opening the HTML file directly:

```sh
python -m http.server 8080 --directory web
```

## Local exports

Install the matching Godot 4.5.1 export templates in the editor. Create `build/` and `web/` before running exports.

```sh
godot --headless --editor --import --quit
godot --headless --export-release "Windows Desktop" build/SlopFighter.exe
godot --headless --export-release "Linux" build/SlopFighter.x86_64
godot --headless --export-debug "Android" build/SlopFighter.apk
godot --headless --export-release "Web" web/index.html
```

Windows and Linux target x86-64. The Linux binary embeds its game pack. Use `chmod +x SlopFighter.x86_64` if required by your extraction tool. The Android preset packages ARMv7 and ARM64, is landscape oriented, and uses on-screen touch controls. The v1.0.0 Android APK distributed on GitHub is a non-debuggable release build signed with the project’s dedicated release key. The debug export command above is for local development only. For production exports, use the Android release preset and the same private signing key, or export unsigned with the temporary signing option disabled and sign the aligned APK with Android SDK `apksigner`. Verify the result with `apksigner verify --verbose --print-certs`. Never commit private keystores or passwords. Keep a secure backup of the signing key for updates. Users who previously installed a differently signed debug APK must uninstall it before installing this release; back up game progress first. Google Play distribution requires separate Play Console setup.

For the Android export, configure the editor with the Java SDK and Android SDK paths. Godot 4.5.1 recommends JDK 17, and the tested export also worked with JDK 21. The prebuilt APK export uses Android SDK Build-Tools 35.0.0 and Platform-Tools; a Gradle/Play Store build has additional requirements. See the official [Godot Android export instructions](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html).

## WSL smoke test

If WSL is available, run the following from PowerShell in the project directory. This opens the Linux build in headless mode, waits briefly, then exits automatically.

```powershell
wsl.exe -d kali-linux --exec bash -lc 'cd "/mnt/c/Users/Sreedev M Nair/Documents/Projects/Slop Fighter/build/linux" && ./SlopFighter.x86_64 --headless -- --smoke-test'
```

A zero exit code confirms the Linux build initializes. The supplied Linux build passed this WSL smoke test (exit code 0, reported by the user). A regular launch with WSLg requires its graphics support. Physical Android testing and Linux gameplay testing are still useful before distribution.
