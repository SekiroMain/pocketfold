# PocketFold — iPhone 3DS emulator development kit (v0.1)

**Status:** source/build kit, not an installable emulator yet. The workflow builds a genuine upstream iOS emulator, Neroli (Azahar-based, native Metal), and makes an unsigned IPA with a PocketFold display name. No compiled IPA was produced or tested in the Linux preparation environment. The new mobile layout package is stand-alone and is not wired into Neroli yet; the first IPA will have the existing Neroli interface, including its existing configurable layouts and input.

## First build from Windows (no Mac purchase)

1. Extract this ZIP. Create an empty GitHub repository called `pocketfold` (public if you want standard GitHub-hosted compute free; **never upload ROMs, saves, Apple logins, certificates, or personal files**). If using private, check the included minutes and spending limit first.
2. Upload all files inside the extracted PocketFold folder, keeping the folder structure including `.github/workflows/build-ios.yml`. If the browser upload drops dot-folders or you have Git installed, open a terminal in the folder and run:

   ```powershell
   git init
   git add .
   git commit -m "Initial PocketFold build kit"
   git branch -M main
   git remote add origin https://github.com/YOUR-USERNAME/pocketfold.git
   git push -u origin main
   ```

   Replace YOUR-USERNAME. Authenticate directly with GitHub when prompted, never in a chat. Create the empty repo without a README to avoid conflicting initial commits.

3. In the repo, go to **Actions → Build PocketFold for iPhone → Run workflow**. Leave `upstream_ref` at `master` for the first build and choose `macos-26`. This is a manual build so it does not consume compute until requested. GitHub may ask you to enable Actions first.
4. The cloud Mac checks the package code, downloads Neroli and its submodules, compiles through upstream's official iOS build scripts, and packages an unsigned IPA. Expect a lengthy build. Dependencies and runner disk/RAM can cause a failure; the workflow is not yet verified end-to-end.
5. On success, download **PocketFold-unsigned** under Artifacts. Extract it to get `PocketFold-unsigned.ipa`, source revisions and SHA256. Do not use any artifact from a failed run. Keep source-revisions.txt so future builds can use the exact same upstream commit rather than moving master.
6. Install AltStore Classic for Windows using the official guide: https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows . Sign in yourself in AltServer; enable Developer Mode if required. Import the IPA through the **+** button in AltStore's My Apps view. AltStore signs it with your account. Free signing requires refresh every seven days. No Apple account or signing key is needed by GitHub.
7. Test launch, ROM import, visible framebuffer output, touch, audio and saves with an authorized open-source homebrew you have obtained. Test the interpreter (no JIT) first. Do not upload game files to GitHub. Test on your iPhone 17 before importing an authorized personal game backup. Compatibility and speed are not guaranteed.

## If first build fails

Download **PocketFold-build-logs** from that run, or copy the final 50–100 lines of the first failing step. Give those logs to ChatGPT. The workflow calls Neroli's documented configure/build/package commands. A failed checkout or missing SDK is different from a compiler error. Don't pay for a larger runner or disable signing/security checks to fix it. The optional Intel standard runner has more RAM but is untested with this kit; try it only if the error is an actual resource issue and the upstream build supports that host.

## What's included

- A manual iOS build workflow using macOS 26.
- An IPA display-name repackager: changes only the main Info.plist, preserves the upstream executable and bundle ID, and validates the archive. AltStore must re-sign the package. Localized display names can still override the name.
- A stand-alone Swift layout package with geometry for stacked, side-by-side, focused top/bottom and single-screen modes. It preserves framebuffer proportions and maps touch coordinates to native 320×240 bottom-screen pixels.
- Unit tests for packaging and layout; Swift tests are scheduled on the cloud Mac, not verified here.
- No emulator binary, games, Nintendo firmware, keys, or protected game assets.

## Next milestone: mobile mode integration

After the first successful build, obtain the exact checked-out Neroli source archive from its repository (the SHA in source-revisions.txt). Work against that exact revision. Inspect its actual framebuffer layout, input mapper and per-game settings UI. Add MobileLayout to that code and integrate the geometry with real screen rendering, a persistent game profile, swap button, and touch event mapping. Do **not** substitute fake screens or simulated ROM loading. Then test no-JIT performance and save/restores on device.

## Upstream and licensing

Neroli: https://github.com/JMillz269/Neroli (GPL-3.0-or-later; individual files/dependencies may have their own compatible licenses). The documented iOS build uses `.ci/ios.sh configure`, `build`, and `package`; its resulting package is artifacts/Neroli-unsigned.ipa. The workflow does not build the optional Rust-based JIT-helper library. It is intended for ordinary interpreter-mode testing first. No JIT setup is required to begin.

PocketFold's original scripts and layout package are GPL-3.0-or-later. If redistributing an IPA, comply with the upstream and all third-party licenses and make the complete corresponding source available, including precise upstream and submodule revisions, this kit and any patches. The revision manifest alone is not a substitute for corresponding source obligations. This kit is for personal development and does not include commercial game content.

PocketFold is a temporary project name and an independent fork/build kit. Not affiliated with Nintendo, Azahar or Neroli.
