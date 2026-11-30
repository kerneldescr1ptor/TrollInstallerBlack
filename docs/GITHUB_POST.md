# TrollInstallerBlack — TrollStore installer for iOS 17.0-17.3.1

TheosWin rebuild — technical report.

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerBlack  
**Release v1.2.0:** https://github.com/kerneldescr1ptor/TrollInstallerBlack/releases/tag/v1.2.0  
**Previous release v1.1.0:** https://github.com/kerneldescr1ptor/TrollInstallerBlack/releases/tag/v1.1.0  
**Russian version / Русская версия:** [docs/GITHUB_POST_RU.md](GITHUB_POST_RU.md)  
**Developed by:** Tweakinject  
**Co-author:** Malcev Demid  
**Reverse engineering and automation:** OpenCode  
**Additional contribution:** empire took part in the work and actively assisted throughout the development, testing and debugging process.  
**Test environment:** this build was tested on an **iPhone 15 Pro** running **iOS 17.1.1** and on an **iPhone 14 Pro Max** running **iOS 17.2.1**. These are the only device and iOS version combinations claimed as tested; all other devices remain unverified.

---

## 1. Purpose

This project is a Windows-native rebuild of TrollInstallerBlack. The original product was an iOS application written with SwiftUI and compiled with Xcode. The target environment for this rebuild is **TheosWin on Windows**, therefore the SwiftUI layer was replaced with a hand-written **Objective-C / UIKit** interface. No macOS host and no Xcode installation are used at any point in the build.

The installer performs the following tasks in one continuous flow:

1. Detects the device and iOS version.
2. Runs the **DarkSword** kernel exploit from **lara** (`rooootdev`).
3. Sets up the PAC gadget required for kernel pointer handling.
4. Performs a Dopamine-derived privilege escalation: root uid/gid, unsandboxing.
5. Extracts the bundled `TrollStore.tar`.
6. Replaces the iOS Tips application executable with **TrollStore Helper**.
7. Installs TrollStore immediately after privilege escalation, without requiring a second app launch.

The supported range is now consistently **iOS 17.0 – 17.3.1** everywhere: the interface strings, `TIDDevice.isSupported`, the PE guard and `MinimumOSVersion` in `Info.plist`. Earlier builds advertised 14.0 – 17.3.1 for interface compatibility, but the kfd/landa backend for 14.0 – 16.6.1 is not part of this TheosWin port, so that claim was removed in v1.2.0.

---

## 2. Build and verification

Build command:

```bash
C:\msys64\usr\bin\bash.exe -lc 'cd /c/dev/TID-Rebuild/TheosWin && bash build.sh'
```

Verification command:

```bash
python verify_ipa.py packages/TrollInstallerBlack.ipa
```

The packer produces `packages/TrollInstallerBlack.ipa` with a valid bundle identifier `com.tweakinject.trollinstallerblack`, a valid `Info.plist`, a launch screen, full-screen layout, and the required bundled resources (`TrollStore.tar`, `libgrabkernel2.dylib`, `libxpf.dylib`).

The verified IPA SHA-256 for the build described by this report is:

```text
C689B476B7DF7922ED36BF7D8C402D40E98F9A24242EBE629BAE7ED9D83D57FA
```

Every rebuilt IPA must be verified again because the hash changes with each source modification.

Version v1.1.0 was a code-level rebuild of the diagnostics path, not a naming-only update. The logger timestamps every line, records elapsed time between stages, logs exact kernel-write addresses and before/after values, reports file states and helper exit codes, and the main screen keeps only the short author line while the full credits remain in the Credits screen.

Version v1.2.0 changes the PE-start path itself. The diagnostic-only launchd process-list walk was removed because it performs many kernel reads before the patch and can panic with a marginal PAC gadget; `findpacia() == 0` now aborts with a precise error; stage markers were added around every read between `pe-start` and the first write; and all failures now produce one short exact message on screen plus the same text in the recovery record. The on-screen log is compact Dopamine-style progress while full technical detail stays in `TIDAutoFix.log` and Diagnostics. The reboot around the kernel patch is still under investigation.

---

## 3. Kernel exploit and privilege escalation

### 3.1 DarkSword

The exploit entry point is `TIDRunLaraDarkSword()` in `Sources/LaraBridge.m`. It initialises Lara offsets, calls `ds_run()`, and validates `ds_is_ready()`. Kernel base and kernel slide are logged before any credential write is attempted.

### 3.2 PAC

`TIDRunPacSetup()` calls `pacsignworks()` and `findpacia()`. The resulting gadget is logged. The PE path deliberately uses plain PAC-stripped pointers read with `ds_kreadptr()`, matching Dopamine's `proc_ucred()` behaviour. SMR-decoding is used only as a fallback candidate and is never preferred on iOS 17.

### 3.3 Why Lara's own unsandboxing is not used

`sbx_elevate()` is marked broken upstream and, in the observed code path, steals launchd's ucred without maintaining reference counts. That can corrupt kernel state and reboot the device. `sbx_escape()` performs chain patching that rewrites sandbox extension objects in kernel memory (`patchext()`, `setrwclass()`, empty-slot filling). On iOS 17 this can also panic the kernel.

For these reasons both are excluded from the active path. The implemented bypass follows Dopamine's `DOJailbreaker.m -elevatePrivileges:` but reduces it to the fields required for root and unsandboxing.

### 3.4 SAFE-PE hardening

The current PE implementation is named **SAFE-PE-v6**. Its rules are strict:

- iOS 17.0 – 17.3.1 only; any other version is refused before a write.
- All required Lara offsets must be present; guessed offsets are never used.
- The resolved `proc` must match `getpid()` through its `p_pid`.
- `proc_ro`, `ucred` and the MAC label must all be valid kernel pointers.
- The ucred is accepted only when its `cr_uid` matches userland `getuid()` before modification.
- The sandbox slot value must be a plausible pointer, zero, or `-1`.
- No `proc_ro.csflags` / `CS_PLATFORM_BINARY` write is performed. That is the only write into a protected read-only kernel structure and it is not required by TrollStore Helper.
- No proc-level `p_svuid` / `p_svgid` write is performed.
- No P_SUGID / proc-flag write is performed.
- No launchd ucred theft is performed. Launchd lookup is diagnostic only.

Because Lara's `kwrite32` is a 32-byte read/modify/write, six overlapping credential writes were collapsed into two 32-byte block images plus one sandbox label write. Total kernel writes in the PE phase: **three**.

Every stage is persisted to disk before the corresponding write:

```text
pe-validated-before-writes
writing-ucred-block1
ucred-block1-ok
writing-ucred-block2
pe-ucred-root-ok
writing-label-sandbox
pe-label-cleared
pe-platformization-skipped
pe-done-unsandboxed
```

A kernel-write observer is enabled only for this phase. It records the exact kernel address of every 32-byte write into the recovery record. After a reboot the installer displays the last stage, the exact write address, the stage history, the build tag and the timestamp.

---

## 4. Recovery and autofix bridge

`Sources/TIDRecovery.m` stores the current attempt in:

```text
Documents/TIDRecovery.json
Documents/TIDRecovery.json.bak
```

Writes are non-atomic and duplicated so that a kernel panic in the middle of a write still leaves readable diagnostics. On the next launch a red banner shows:

- the last stage, normalised to a documented variant or `unknown-stage`;
- the exact recorded error;
- the full stage path;
- the build tag and timestamp.

Tapping the banner dismisses it. The **Diagnostics** button shows the raw recovery files and the full log.

`Sources/TIDLogger.m` writes `Documents/TIDAutoFix.log` and POSTs it to a local bridge on port `8787`. `flushSync()` is called before kernel writes and after each stage so that diagnostics reach the bridge even if the device reboots immediately afterwards. `autofix_bridge.py` forwards new logs into the OpenCode session with instructions to apply the minimal safe fix, rebuild, verify and sync the IPA.

---

## 5. Language setting

The interface supports **English** and **Russian**. The language is stored in `NSUserDefaults` under `TIDLanguageIdentifier` and can be switched with the **Language / Язык** button in the main view. All user-facing labels, buttons, the reboot banner, diagnostics and credits are localised. Technical log markers such as `[stage]`, `[pe]` and `[kernel-write]` remain in English so the autofix bridge can parse them reliably.

Credit line shown in the application:

```text
empire took part and actively helped throughout this work.
```

---

## 6. Installation procedure

The published IPA is the current beta build. Installation is performed on the device itself; no macOS host and no Xcode installation are part of the procedure.

1. **Device preparation.** Use an iPhone or iPad on iOS **17.0 - 17.3.1**. This is the only supported range and it is enforced in the interface, in `TIDDevice.isSupported` and by `MinimumOSVersion` in `Info.plist`. Older versions are rejected before any exploit code runs.
2. **IPA installation.** Sideload `TrollInstallerBlack.ipa` using a developer certificate, AltStore, SideStore, TrollStore, or another available installation method. The bundle identifier is `com.tweakinject.trollinstallerblack`.
3. **Optional diagnostics bridge.** Start `autofix_bridge.py` on the computer if remote log forwarding is required. Logs are always written locally to `Documents/TIDAutoFix.log`, even when the bridge cannot be reached.
4. **Application launch.** Open the installer. Select **English** or **Russian** with the language button if required.
5. **Installation run.** Tap **Install TrollStore**. The application executes the complete chain in one pass: DarkSword kernel exploit, PAC gadget setup, Dopamine-derived privilege escalation, extraction of `TrollStore.tar`, replacement of the Tips executable with TrollStore Helper, and immediate helper execution to install TrollStore.
6. **Reboot handling.** The device may reboot during or immediately after the kernel patch. After the reboot, reopen the application. The red banner records the last stage, the exact kernel-write address, the error, the stage history and the build identifier. The **Diagnostics** button exposes the raw recovery files.
7. **Completion check.** A successful run leaves `Tips.original` as the backup of the original application, sets `TrollStore Helper` as the Tips executable and display name, and installs TrollStore without a second manual launch.
8. **Failure reporting.** Send the banner text or Diagnostics output. The stage name and write address identify the exact operation to change; no kernel write is removed blindly.

## 7. Beta warning and disclaimer

**This is the first beta and it is very buggy.** It may reboot the device, fail during exploitation, leave the application in an inconsistent state, or require a full restore. Use it only on a device whose data you are prepared to lose.

**I do not take responsibility for devices other than my own.** Installing this build on any other device means accepting all risk of data loss, boot loops, instability and any other consequence. The software is provided for authorised security research only.

Technical status: the build was tested on an iPhone 15 Pro running iOS 17.1.1 and on an iPhone 14 Pro Max running iOS 17.2.1. An unexplained reboot during or immediately after the kernel patch is still under active investigation, and no other device is claimed as verified. The IPA hash changes with every build, so always use the hash published with the associated build.

---

## 8. Components with known problems

The following elements are the ones where failures or instability have actually been observed. The list exists so that testing and fixes stay focused; it is not a claim that every device is affected.

| Component | Observed problem | Current handling |
|---|---|---|
| DarkSword (`ds_run()`, `ds_is_ready()`) | The exploit itself is a reboot point before any credential write. | Progress is flushed synchronously before and after the run; kernel base, slide and the result code are logged. |
| PAC setup (`pacsignworks()`, `findpacia()`) | An incorrect gadget or PAC assumption can produce an invalid kernel pointer. | Only plain PAC-stripped pointers from `ds_kreadptr()` are used; SMR values are fallback candidates only. A missing gadget (`findpacia() == 0`) now aborts with a precise error. |
| PE-start kernel reads (`pe-check-version` ... `pe-read-sandbox-slot`) | A reboot right after `pe-start` and before the first kernel write was reported. | The diagnostic-only launchd process walk was removed from the active path, and a marker is persisted before each read so the last stage names the failing operation. |
| SAFE-PE kernel writes (`writing-ucred-block1`, `writing-ucred-block2`, `writing-label-sandbox`) | Reboot during or immediately after the patch. The exact failing write is still under investigation. | Stage markers are persisted before every write; a kernel-write observer records the exact address; readback is verified after each write. |
| Lara `sbx_escape()` / `sbx_elevate()` | Chain patching rewrites sandbox extension objects and can panic iOS 17; ucred theft ignores reference counts. | Both are excluded from the active path. |
| Tips.app replacement (`installHelperIntoTipsApp`) | The Tips path, permissions or `Info.plist` state can differ between devices. | Candidate paths are probed and logged; file state is logged before and after; the original executable is saved as `Tips.original`. |
| TrollStore helper execution (`run_binary`) | The helper can fail with a non-zero exit code or produce no output. | The command, exit code, output size and free space are logged. |
| Autofix bridge (`autofix_bridge.py`) | The USB/Wi-Fi endpoints may be unreachable. | Logs are always written to `Documents/TIDAutoFix.log`; `flushSync()` runs before kernel writes. |
| Support range (resolved in v1.2.0) | Earlier builds advertised iOS 14.0 - 17.3.1 although only 17.0 - 17.3.1 works in this port. | The advertised range, `TIDDevice.isSupported`, the PE guard and `MinimumOSVersion` now all say 17.0 - 17.3.1. |

The main open issue is the reboot around the kernel patch. Do not remove any write blindly: report the last stage and the `[kernel-write]` address from the recovery banner or Diagnostics.

---

## 9. Credits

- **Tweakinject** — project owner and developer.
- **Malcev Demid** — co-author, reverse engineering.
- **OpenCode** — reverse engineering assistance, automation, diagnostics pipeline.
- **empire** — took part in the work and actively helped during development, testing and debugging.
- **Alfie CG** — original developer of TrollInstallerX; the official TrollInstallerDark is derived from his installer architecture.
- **rooootdev (lara)** — DarkSword exploit and kernel primitives.
- **opa334 / Dopamine** — privilege escalation design reference.
- Additional upstream contributors are listed in the in-app Credits screen and in the README.
