# TrollInstallerDark — TrollStore installer for iOS 17.0-17.3.1

TheosWin port / Windows-native rebuild.

Repository: https://github.com/kerneldescr1ptor/TrollInstallerDark  
Release with verified IPA v1.2.0: https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.2.0  
Previous release v1.1.0: https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.1.0

This folder is the Objective-C/UIKit rebuild of TrollInstallerDark using TheosWin on Windows. The original Xcode/SwiftUI target was not used because TheosWin cannot compile SwiftUI/UIKit imports from Swift on Windows.

## Test environment

This build was tested on an **iPhone 15 Pro** running **iOS 17.1.1** and on an **iPhone 14 Pro Max** running **iOS 17.2.1**. These are the only device and iOS version combinations claimed as tested. No other device or iOS version is claimed as verified.

## Build

Requirements:

- TheosWin at `C:\dev\theos\theos`
- MSYS2 bash at `C:\msys64\usr\bin\bash.exe`
- iPhoneOS 16.5 SDK / Windows iPhone toolchain
- Python 3 for the IPA packer (wrapper at `C:\dev\theos\tools-bin\python`)

Run:

```bash
C:\msys64\usr\bin\bash.exe -lc 'cd /c/dev/TID-Rebuild/TheosWin && bash build.sh'
```

Output:

```text
packages/TrollInstallerDark.ipa
```

## Installation procedure

The package published in `packages/TrollInstallerDark.ipa` is the current beta build. Installation is performed directly on the device; no macOS host and no Xcode installation are involved.

1. **Prepare the device.** Use an iPhone or iPad on iOS **17.0 - 17.3.1**. This is the only supported range: it is advertised in the interface, enforced by `TIDDevice.isSupported`, and set as `MinimumOSVersion` in `Info.plist`. Older versions are rejected before any exploit code runs; the kfd/landa backend from the Xcode project is not part of this port.
2. **Sideload the IPA.** Install `TrollInstallerDark.ipa` with a developer certificate, AltStore, SideStore, TrollStore, or another installation method available on the device. The bundle identifier is `com.tweakinject.trollinstallerdark`.
3. **Optional diagnostics bridge.** If automatic log forwarding is required, start `autofix_bridge.py` on the computer and make sure the device can reach the configured endpoints. Logs are always written locally to `Documents/TIDAutoFix.log` even when the bridge is unreachable.
4. **Launch the installer.** Open the app and select **English** or **Russian** with the language button if the interface is not in the desired language.
5. **Start installation.** Tap **Install TrollStore**. The app runs the following sequence in one pass: DarkSword kernel exploit, PAC gadget setup, Dopamine-derived privilege escalation, extraction of `TrollStore.tar`, replacement of the Tips application executable with TrollStore Helper, and immediate execution of the helper to install TrollStore.
6. **Expect a reboot.** The device may reboot during or immediately after the kernel patch. This is currently under investigation. After the reboot, reopen the app; a red banner shows the last recorded stage, the exact kernel-write address, the error, the stage history and the build identifier. Tap **Diagnostics** for the raw recovery files.
7. **Verify completion.** A successful run replaces `Tips.app/Tips` with TrollStore Helper, keeps the original as `Tips.original`, and sets `CFBundleDisplayName` to `TrollStore Helper`. TrollStore itself is installed in the same flow and does not require a second manual launch.
8. **Report failures.** Send the red banner text or the Diagnostics output. The stage name and write address identify the exact operation that has to be changed; no kernel write is removed blindly.

## Beta warning and disclaimer

**This is the first beta and it is very buggy.** It can reboot the device, fail during exploitation, leave the application in an inconsistent state, or require a full restore. Use it only on a device whose data you are prepared to lose.

**I do not take responsibility for devices other than my own.** By installing this build on another device you accept all risk of data loss, boot loops, instability, or any other consequence. This software is provided for authorised security research only.

## Tips app replacement

After a successful exploit and TrollStore extraction, the helper executable is copied to:

```text
/private/preboot/tmp/TrollStore Helper
```

Then the iOS Tips app (`Советы`) executable is replaced:

```text
Tips.app/Tips -> TrollStore Helper
Tips.app/Tips.original -> original Tips executable
```

`CFBundleDisplayName` is set to `TrollStore Helper`.

## Privilege escalation bypass

Lara's `sbx_elevate()` is marked as broken upstream and can fail with `could not find launchd` / `uid is not 0`. It is replaced by a Dopamine-derived bypass in `Sources/PEBypass.m`:

- launchd lookup fallbacks: `procbyname("launchd")`, `procbypid(1)` with retries, `proclist("launchd")`, and `/sbin/launchd` PID enumeration;
- direct ucred patch: `uid/ruid/svuid/rgid/svgid/groups` and one sandbox label slot write; no `proc` flag or `proc_ro.csflags` write;
- pointer resolution now follows Dopamine's `proc_ucred()`: `proc_ro` and `ucred` are read as plain PAC-stripped pointers instead of SMR-decoded pointers, with Lara's label-validated ucred logged as a diagnostic candidate;
- strict guards: iOS 17.0–17.3.1 only, all Lara kernel offsets must be present, `proc` must match our PID, `proc_ro`/`ucred`/MAC label must be valid kernel pointers, and every credential field plus the sandbox slot is read back before TrollStore installation;
- the unsafe last-resort launchd ucred steal was removed — it bypassed ucred refcounting and could reboot the device. Launchd lookup is now diagnostic only.

### SAFE-PE-v6 (reboot fix + reliable diagnostics)

- Lara's `sbx_escape()` is no longer called. Its iOS 17 path rewrites sandbox extension objects with `patchext()`, `setrwclass()` and empty-slot filling; those writes can corrupt kernel state and panic. The Dopamine label write (`label + 0x10 = -1`) removes the sandbox policy directly, so the chain patching is unnecessary.
- Only the credential fields Dopamine writes are touched, and **each write is read back before the next one**. The first failed field aborts the whole install.
- The ucred is accepted only when its `uid` matches `getuid()` before the patch, preventing a wrong-object write.
- The proc saved-ID offsets are derived from the validated `p_pid` offset instead of unchecked constants.
- `P_SUGID`/proc-flag write is omitted (Dopamine's own `flag &= P_SUGID` keeps the bit and it is not needed for root).
- SAFE-PE-v6 keeps the v5 removal of the `proc_ro.csflags` / `CS_PLATFORM_BINARY` write entirely. It is the only write into a protected read-only kernel structure and happens after root, matching the observed reboot right after the patch. TrollStore Helper needs root and unsandbox, not platformization.
- Proc-level `p_svuid/p_svgid` writes are removed as well; only the ucred credential fields and the single sandbox label slot are written.
- Lara's `kwrite32` is a 32-byte read/modify/write. v5/v6 collapse six overlapping ucred writes into **two** 32-byte block images (uid/ruid/svuid/groups at `+0x18`, rgid/svgid at `+0x68`, label pointer preserved) plus the one label write — three kernel writes total.
- New per-write stages `writing-ucred-block1`, `ucred-block1-ok`, `writing-ucred-block2`, `writing-label-sandbox` pinpoint which write reboots the phone.
- v6 writes the stage marker to both `TIDRecovery.json` and `TIDRecovery.json.bak` with non-atomic writes, then `flushSync()` before the following kernel write, so a panic cannot leave an unreadable record.
- The banner always normalizes the stage to one of the documented variants (`unknown-stage` if the record is missing/corrupt) and chooses an error message based on that stage: kernel-write, pre-write, or post-patch install. The "Диагностика" button shows the raw recovery files and full stage path.
- `[stage] ...` markers are printed to the on-screen log after DarkSword, PAC, PE validation, each successful PE phase, and install start. The last marker visible before a reboot identifies the exact failing write.
- `Sources/TIDRecovery.m` persists every stage and error into `Documents/TIDRecovery.json` before the write happens. After a reboot the app shows a red banner at the top with the **last stage, the recorded error, build and time**, and also uploads that summary to the bridge. Tap the banner to dismiss it.
- A userland probe writes `/var/mobile/.tid_unsandbox_probe`; the install aborts if the sandbox is still active.
- `flushSync()` sends the whole log to the bridge **before the first kernel write** and after each stage, so a reboot still leaves diagnostics.

After the bypass succeeds, TrollStore installation runs immediately in the same install flow.

## Autofix log bridge

`Sources/TIDLogger.m` writes the full install log to `Documents/TIDAutoFix.log` and POSTs it to the local bridge after every stage. `flushSync()` waits briefly for the POST so logs survive a reboot. The bridge `autofix_bridge.py` listens on port `8787` and forwards each new log into this OpenCode session with instructions to analyze the `[pe]` diagnostics, apply the minimal safe fix, rebuild, verify and sync the IPA automatically.

The app tries these endpoints in order:

```text
http://172.20.10.4:8787/log   (USB tether)
http://192.168.100.15:8787/log (Wi-Fi)
```

Start the bridge after a PC reboot with:

```powershell
python C:\dev\TID-Rebuild\TheosWin\autofix_bridge.py
```

Received logs are stored in `device_logs\`. Use `?dryrun=1` on the POST to save a log without triggering an autofix prompt.

## Credits text

The UI and install log contain:

```text
made by Tweakinject and by Malcev Demid with Reverse engeenering and OpenCode
by empire
```

The Credits screen also states:

```text
Based on TrollInstallerX by Alfie CG
empire took part and actively helped throughout this work.
```

The official TrollInstallerDark is derived from the installer architecture of **TrollInstallerX**, originally developed by **Alfie CG**. That upstream project is the source of the original design followed by this rebuild.

## Language switch

The interface supports **English** and **Russian**. The choice is persisted in `NSUserDefaults` under `TIDLanguageIdentifier` and is changed with the **Language / Язык** button in the main view. `Sources/TIDLanguage.h/m` contains the string tables. All user-facing labels, buttons, the reboot banner, diagnostics and credits are localised. Technical log markers (`[stage]`, `[pe]`, `[kernel-write]`) stay in English for reliable bridge parsing.

## Publication

A strict English technical report intended for GitHub is in `docs/GITHUB_POST.md`. It describes the build, exploit chain, SAFE-PE rules, recovery system, language switch, limitations, components with known problems and credits.

A Russian translation for GitHub is in `docs/GITHUB_POST_RU.md`. It mirrors the English report and includes the same table of components with known problems.

Release notes for v1.1.0 are in `docs/RELEASE_v1.1.0.md` and for v1.2.0 in `docs/RELEASE_v1.2.0.md`. v1.2.0 removes the diagnostic launchd kernel walk from the PE-start path, guards a missing PAC gadget, adds read-stage markers, and switches the user-facing log to compact Dopamine-style progress with precise error text.

Verified IPA SHA-256 for the current build:

```text
C689B476B7DF7922ED36BF7D8C402D40E98F9A24242EBE629BAE7ED9D83D57FA
```
