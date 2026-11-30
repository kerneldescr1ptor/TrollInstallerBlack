# TrollInstallerDark v1.5.0 — TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.5.0  
**IPA SHA-256:** `1509ED0018102C0317CB5C07AC052E00B7671B2FACF22F1F8BA27426AE5B61D6`  
**Build:** SAFE-PE-v11, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

v1.4.0 added an early check that exposed the real problem:

```text
uid write did not take effect. uid=501 gid=501
```

### What was wrong

Lara has no 4-byte kernel write: every write is a 32-byte
read/modify/write. In v1.3.0 and v1.4.0 the first ucred window started at
`ucred+0x00`, so it also rewrote the first 0x18 bytes of `struct ucred`:
`cr_lock`, the `ucred_rw` pointer and `cr_ref`. Those are SMR/refcount-managed
on iOS 17. Rewriting them with values read from a possibly stale object makes
the live process keep using the old credentials.

Dopamine's in-place iOS 17 root patch writes only the POSIX fields and starts
at `ucred+0x18`. It never touches `cr_lock`, `ucred_rw` or `cr_ref`.

### Changes

- Restored the three in-object ucred windows:
  - `+0x18..0x37`: uid, ruid, svuid, groups[0..3];
  - `+0x38..0x57`: groups[4..11];
  - `+0x58..0x77`: groups[12..15], rgid, svgid.
- The third window ends at `+0x77`, immediately before the MAC label at
  `+0x78`. The label is still never overwritten by the ucred patch.
- The first `0x18` bytes of `struct ucred` are now never written.
- Kept the early `getuid()` check after the first window. If the uid write
  does not take effect, the installer aborts instead of continuing.
- Kept the earlier fix that removed aborting per-field kernel readback.
  Privileges are verified with `getuid()/getgid()` and a real filesystem probe.
- Kept all speculative reads disabled: no `sbx_ucredbyproc()`, no SMR guessing,
  no proc-list walk, no launchd fallback. Only `ds_get_our_proc()` is trusted,
  with a pid cross-check.
- Kept the strict iOS 17 offsets: `proc_ro=0x18 pid=0x60 flag=0x454 ucred=0x20
  label=0x78`, and PAC detection that masks CPU_SUBTYPE capability bits.
- Kept the single sandbox label write (`label+0x10 = -1`) as the unsandbox step.
- Still skipped: `proc_ro.csflags`/platformization, P_SUGID/proc flags,
  `sbx_escape()` chain patching and launchd ucred theft.
- Main menu still shows only `remade by Twealinject and Empire`; full author
  information remains in Credits.

### Status and disclaimer

**This is still a beta.** It can reboot the device, fail during exploitation,
leave the app inconsistent or require a restore. Use it only on a device whose
data you can afford to lose. **I take no responsibility for other people's
devices.**

The reboot around the kernel patch is **not claimed fixed**. This release
removes the write that kept credentials at uid 501; it still needs a fresh
device test. If a reboot or a new error occurs, send the last `[stage]`/`[!]`
line or the tail of `Documents/TIDAutoFix.log`.

**Tested devices (previous releases):** iPhone 15 Pro / iOS 17.1.1 and
iPhone 14 Pro Max / iOS 17.2.1. No other device is claimed as tested.

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original
TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine).

---

## Русский

v1.4.0 добавила раннюю проверку, которая показала настоящую проблему:

```text
uid write did not take effect. uid=501 gid=501
```

### Что было не так

У Lara нет примитива записи 4 байта: каждая запись — это read/modify/write
на 32 байта. В v1.3.0 и v1.4.0 первое окно ucred начиналось с `ucred+0x00`,
то есть перезаписывало и первые 0x18 байт `struct ucred`: `cr_lock`, указатель
`ucred_rw` и `cr_ref`. В iOS 17 они находятся под SMR/refcount. Повторная запись
туда значений, прочитанных из возможно устаревшего объекта, заставляла живой
процесс продолжать использовать старые учётные данные.

In-place-патч Dopamine на iOS 17 пишет только POSIX-поля и начинается с
`ucred+0x18`. Он не трогает `cr_lock`, `ucred_rw` и `cr_ref`.

### Изменения

- Восстановлены три окна внутри ucred:
  - `+0x18..0x37`: uid, ruid, svuid, groups[0..3];
  - `+0x38..0x57`: groups[4..11];
  - `+0x58..0x77`: groups[12..15], rgid, svgid.
- Третье окно заканчивается на `+0x77`, сразу перед MAC-меткой на `+0x78`.
  Метка по-прежнему не перезаписывается патчем ucred.
- Первые `0x18` байт `struct ucred` больше не записываются вообще.
- Сохранена ранняя проверка `getuid()` после первого окна. Если uid не стал
  нулевым, установщик завершается, а не идёт дальше.
- Сохранено предыдущее исправление: нет прерывания по побайтовому `kread`.
  Права проверяются через `getuid()/getgid()` и реальную запись в файловую
  систему.
- Все спекулятивные чтения по-прежнему отключены: нет `sbx_ucredbyproc()`,
  SMR-угадываний, обхода списка процессов и launchd. Доверяем только
  `ds_get_our_proc()` с проверкой pid.
- Сохранены строгие офсеты iOS 17: `proc_ro=0x18 pid=0x60 flag=0x454 ucred=0x20
  label=0x78`, а также определение PAC с маской битов возможностей CPU_SUBTYPE.
- Сохранена одна запись sandbox-слота MAC-метки (`label+0x10 = -1`) как шаг
  выхода из песочницы.
- По-прежнему пропущены: `proc_ro.csflags`/platformization, P_SUGID/флаги proc,
  патчинг цепочек `sbx_escape()` и кража ucred launchd.
- В главном меню по-прежнему только `remade by Twealinject and Empire`; полные
  данные об авторах остаются в Credits.

### Статус и предупреждение

**Это всё ещё бета.** Она может перезагрузить устройство, упасть на этапе
эксплойта, оставить приложение в несогласованном состоянии или потребовать
восстановления. Используйте только на устройстве, данные которого вы готовы
потерять. **Я не беру ответственности за чужие устройства.**

Ребут вокруг патча ядра **не объявлен исправленным**. Эта версия убирает запись,
из-за которой учётные данные оставались на uid 501, но всё ещё требует свежего
теста на устройстве. Если произойдёт ребут или появится новая ошибка, пришлите
последнюю строку `[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`.

**Протестированные устройства (предыдущие релизы):** iPhone 15 Pro с iOS 17.1.1
и iPhone 14 Pro Max с iOS 17.2.1. Другие устройства не заявлены как проверенные.

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный
TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine).
