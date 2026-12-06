# TrollInstallerBlack — TrollInstaller / TrollStore for iOS 17.0-17.3.1

TrollInstaller for **iOS 17.0-17.3.1**. TrollStore installer for iOS 17. A Windows-native TheosWin rebuild using Lara DarkSword and Dopamine-derived privilege escalation.

Русский: **TrollInstaller для iOS 17.0-17.3.1**, установщик TrollStore для iOS 17, пересборка под Windows через TheosWin.

Repository: https://github.com/kerneldescr1ptor/TrollInstallerBlack  
Current release v2.1.0: https://github.com/kerneldescr1ptor/TrollInstallerBlack/releases/tag/v2.1.0<br>
Previous release v2.0.0: https://github.com/kerneldescr1ptor/TrollInstallerBlack/releases/tag/v2.0.0

This folder is the Objective-C/UIKit rebuild of TrollInstallerBlack using TheosWin on Windows. The original Xcode/SwiftUI target was not used because TheosWin cannot compile SwiftUI/UIKit Swift imports on Windows. The supported range is iOS 17.0 through 17.3.1 only; older iOS versions are intentionally not supported by this port.

## Test environment

This build was tested on an **iPhone 15 Pro** running **iOS 17.1.1** and on an **iPhone 14 Pro Max** running **iOS 17.2.1**. These are the only device/iOS combinations claimed as tested. No other device or iOS version is claimed as verified.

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
packages/TrollInstallerBlack.ipa
```

Verify the IPA:

```bash
python verify_ipa.py packages/TrollInstallerBlack.ipa
```

## Installation procedure

The package published in `packages/TrollInstallerBlack.ipa` is the current beta build. Installation is performed directly on the device; no macOS host and no Xcode installation are involved.

1. **Prepare the device.** Use an iPhone or iPad on iOS **17.0 - 17.3.1**. This is the only supported range: it is advertised in the interface, enforced by `TIDDevice.isSupported`, and set as `MinimumOSVersion` in `Info.plist`.
2. **Sideload the IPA.** Install `TrollInstallerBlack.ipa` with a developer certificate, AltStore, SideStore, TrollStore, or another available method. Bundle identifier: `com.tweakinject.trollinstallerblack`.
3. **Optional diagnostics bridge.** If automatic log forwarding is required, start `autofix_bridge.py` on the computer. Logs are always written locally to `Documents/TIDAutoFix.log` even when the bridge is unreachable.
4. **Launch the installer.** Open the app and select **EN** or **RU** with the language button if needed. **Settings** is available for Dark/Light interface mode, color presets, accent hue, kernelcache import, PE offsets, write mode and logical write-window size; defaults are correct for iOS 17.0-17.3.1.
5. **Start installation.** Tap **Install TrollStore**. The app runs DarkSword, PAC gadget setup, Dopamine-derived privilege escalation, extraction of `TrollStore.tar`, replacement of the Tips executable with TrollStore Helper, and immediate helper execution to install TrollStore.
6. **A reboot may still occur.** User testing of v1.6.0 and v1.7.0 reported no reboot, but the kernel-patch reboot is under investigation and is **not claimed fixed**. After a reboot, reopen the app; a red banner shows the last recorded stage, error and build identifier. Tap **Diagnostics** for raw recovery files.
7. **Verify completion.** A successful run replaces `Tips.app/Tips` with TrollStore Helper, keeps the original as `Tips.original`, and sets `CFBundleDisplayName` to `TrollStore Helper`.
8. **Report failures.** Send the last `[stage]`/`[!]` line or the tail of `Documents/TIDAutoFix.log`. The stage name identifies the exact operation that must be changed.

## Beta warning and disclaimer

**This is an early beta and it is still buggy.** It can reboot the device, fail during exploitation, leave the application in an inconsistent state, or require a full restore. Use it only on a device whose data you can afford to lose.

**I do not take responsibility for devices other than my own.**

## Tips app replacement

After a successful exploit and TrollStore extraction, the helper executable is copied to `/private/preboot/tmp/TrollStore Helper`, then the iOS Tips app executable is replaced:

```text
Tips.app/Tips -> TrollStore Helper
Tips.app/Tips.original -> original Tips executable
```

`CFBundleDisplayName` is set to `TrollStore Helper`.

## Privilege escalation (SAFE-PE-v12)

Lara's `sbx_elevate()` is broken upstream and can panic on iOS 17. It is replaced by a deterministic Dopamine-derived path in `Sources/PEBypass.m`:

- No `sbx_ucredbyproc()`, no SMR guessing, no proc-list walk, no launchd fallback. Only `ds_get_our_proc()` is trusted, with a pid cross-check.
- DarkSword's exploit offsets must still match the iOS 17 table exactly: `proc_ro=0x18`, `pid=0x60`, `flag=0x454`, `ucred=0x20`, `label=0x78`. User Settings only change the PE write offsets, never the exploit offsets.
- PAC detection masks CPU_SUBTYPE capability bits, as Dopamine does, so XPACI is not skipped on arm64e.
- The default Dopamine mode writes `proc+svuid/svgid` first, then minimal ucred fields `uid`, `ruid`, `svuid`, `groups[0]`, `rgid` and `svgid`. This matches Dopamine's `elevatePrivileges()` order and is the fix for the repeated `uid write did not take effect. uid=501 gid=501` case.
- If `getuid()/getgid()` still report 501 after the selected mode, the installer re-reads `proc_ro -> ucred` and retries the minimal Dopamine set against the freshly resolved credential before failing.
- The previous three-window mode remains available as **Blocks** (`+0x18..0x37`, `+0x38..0x57`, `+0x58..0x77`), and **Custom** allows a start from `0x18` to `0x58` with 4-32 logical bytes. Lara always writes 32 physical bytes; only recognized fields inside the logical window are zeroed.
- The first `0x18` bytes of `struct ucred` and the MAC label at `+0x78` are never included in a ucred write window.
- Privileges are verified in userland with `getuid()/getgid()` plus a filesystem probe. Per-field kernel readback does not abort, because iOS 17 ucred is SMR/refcount-managed and a readback can be stale.
- Sandbox bypass is configurable in Settings: Auto (default) tries the configured label slot, then common slots `0x10` and `0x8` with a `/var/mobile/.tid_unsandbox_probe` check after each attempt. Experimental Lara `sbx_escape(proc)` extension-chain fallback is used only in Auto as a last resort or when explicitly selected.
- Optional audit-token patching is available in Settings but is off by default. Still skipped by default: `proc_ro.csflags`/platformization, P_SUGID/proc flags and launchd ucred theft.
- Stages such as `writing-privilege-fields`, `retry-read-proc-ro` and `retry-ucred-dopamine` pinpoint the exact write or retry step.

After the bypass succeeds, TrollStore installation runs immediately in the same install flow.

## Autofix log bridge

`Sources/TIDLogger.m` writes the full install log to `Documents/TIDAutoFix.log` and POSTs it to a local bridge after every stage. `flushSync()` remains available for log survival around a reboot, but UI actions use the asynchronous `flush()` path so Settings, Diagnostics and the language button open without waiting on the network. The bridge `autofix_bridge.py` listens on port `8787` and forwards logs for analysis.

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

## Interface and animated log

The main screen uses a black terminal-style console layout: a monospaced command header, `[READY]`-style status badge, console-like install log, visible command buttons (`[LANG]`, `[CREDITS]`, `[SETTINGS]`, `[DIAGNOSTICS]`) and a prominent `>_ INSTALL` action. The plain progress text view was replaced by `TIDAnimatedLogView`: one row per user-visible step, a spinner during the step, a checkmark or error icon when it finishes, fade/slide animation, light haptics and automatic scrolling. The full technical log remains in Diagnostics and `Documents/TIDAutoFix.log`. The log presentation is inspired by Dopamine.

The Settings screen supports a Dark/Light interface mode, color presets (`Dopamine`, `ElleKit`, `Deep Blue Sky`, `Blood Sky`, `Desert Dusk`), an accent hue slider, kernelcache import, iOS 17 offset application/editing, write mode selection, logical write-window size and optional audit-token patching. The base mode controls background, cards, text, shadows and system controls; the preset and hue layer the accent on top of either mode. All appearance changes are applied live and persisted. Current settings, appearance mode, theme and hue are logged at every install start.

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

The main menu shows only `remade by Twealinject and Empire`; full author information stays in Credits.

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine).

## Language switch

The interface supports **English** and **Russian**. The choice is persisted in `NSUserDefaults` under `TIDLanguageIdentifier` and changed with the **Language / Язык** button. `Sources/TIDLanguage.h/m` contains the string tables. Technical log markers (`[stage]`, `[pe]`, `[kernel-write]`) stay in English for reliable bridge parsing.

## Publication and reports

- EN technical report: `docs/GITHUB_POST.md`
- RU technical report: `docs/GITHUB_POST_RU.md`
- OpenCode handoff for another PC: `docs/OPENCODE_HANDOFF.txt`
- v2.0.0 release notes (EN + RU): `docs/RELEASE_v2.0.0.md`
- v2.0.0 source archive (all TheosWin sources): `assets/TrollInstallerBlack-v2.0.0-source.zip`
- Supplied icon source kept in git: `assets/TrollInstallerBlack-icon-source.png`
- v1.9.0 release notes (EN + RU): `docs/RELEASE_v1.9.0.md`
- v1.9.0 source archive (all TheosWin sources): `assets/TrollInstallerDark-v1.9.0-source.zip`
- v1.8.0 release notes (EN + RU): `docs/RELEASE_v1.8.0.md`
- v1.8.0 source archive (all TheosWin sources): `assets/TrollInstallerDark-v1.8.0-source.zip`
- v1.7.0 release notes (EN + RU): `docs/RELEASE_v1.7.0.md`
- v1.6.0 release notes (EN + RU): `docs/RELEASE_v1.6.0.md`
- v1.5.0 release notes (EN + RU): `docs/RELEASE_v1.5.0.md`
- v1.4.0 release notes (EN + RU): `docs/RELEASE_v1.4.0.md`
- v1.3.0 release notes (EN + RU): `docs/RELEASE_v1.3.0.md`
- v1.2.0 release notes: `docs/RELEASE_v1.2.0.md`

Verified IPA SHA-256 for v2.0.0:

```text
C2CB51EC5F4C6AB9295BFF05A75B6C2FA5BC53BCB4BA1AE16B949D5B73677101
```

Verified source ZIP SHA-256 for v1.8.0:

```text
947258AE92F378F6F2EB0BE3B670702C2CAAC1F6672D71B1EC2762AF6084597C
```
