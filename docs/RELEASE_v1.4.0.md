# TrollInstallerDark v1.4.0 — TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.4.0  
**IPA SHA-256:** `CF50044D99977F068A4EAA0C9B4A11F41E141B0656A2DDA82A090CC20C4E2F3B`  
**Build:** SAFE-PE-v10, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

This release follows a fresh device report. The installer reached:

```text
writing ucred block3 ok
```

and stopped before the fourth credential window completed.

### What was wrong

In v1.3.0 the fourth window started at `ucred+0x60` and wrote 32 bytes:
`0x60..0x7f`. That range includes the MAC label pointer at `+0x78`. Although
the image was built as read/modify/write, iOS 17 ucred is SMR/refcount-managed:
the read can observe an older object. Writing that preserved-but-stale pointer
back is unsafe and can hang or panic right after `ucred-block3-ok`.

### Changes

- The fourth window now starts at **`ucred+0x50`** and covers `0x50..0x6f`.
  It still zeroes `groups[14..15]`, `rgid` and `svgid`, but it **never touches
  the MAC label at `+0x78`**. It deliberately overlaps the third window; that is
  harmless because both windows zero the same group fields.
- Added an early userland check after the first window: if `getuid()` is still
  not `0`, the installer aborts with `uid write did not take effect` instead of
  continuing to later kernel writes.
- Kept the earlier fix: no abort on per-field kernel readback. Privileges are
  verified with `getuid()/getgid()` and a real filesystem probe, as Dopamine
  does.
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
removes one concrete unsafe write window; it still needs a fresh device test.
If a reboot or a new error occurs, send the last `[stage]`/`[!]` line or the
tail of `Documents/TIDAutoFix.log`.

**Tested devices (previous releases):** iPhone 15 Pro / iOS 17.1.1 and
iPhone 14 Pro Max / iOS 17.2.1. No other device is claimed as tested.

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original
TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine).

---

## Русский

Этот релиз выпущен после свежего отчёта с устройства. Установщик доходил до:

```text
writing ucred block3 ok
```

и останавливался до завершения четвёртого окна учётных данных.

### Что было не так

В v1.3.0 четвёртое окно начиналось с `ucred+0x60` и записывало 32 байта:
`0x60..0x7f`. В этот диапазон входит указатель MAC-метки на `+0x78`. Несмотря
на read/modify/write, в iOS 17 ucred живёт под SMR/refcount, поэтому чтение
может вернуть более старый объект. Повторная запись этого сохранённого, но
устаревшего указателя небезопасна и может привести к зависанию или ребуту сразу
после `ucred-block3-ok`.

### Изменения

- Четвёртое окно теперь начинается с **`ucred+0x50`** и покрывает `0x50..0x6f`.
  Оно по-прежнему обнуляет `groups[14..15]`, `rgid` и `svgid`, но **не трогает
  MAC-метку на `+0x78`**. Перекрытие с третьим окном безопасно: оба обнуляют
  одни и те же поля групп.
- Добавлена ранняя проверка после первого окна: если `getuid()` всё ещё не `0`,
  установщик завершается с ошибкой `uid write did not take effect`, а не идёт
  к следующим записям в ядро.
- Сохранено предыдущее исправление: нет прерывания по побайтовому `kread`.
  Права проверяются через `getuid()/getgid()` и реальную запись в файловую
  систему, как в Dopamine.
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

Ребут вокруг патча ядра **не объявлен исправленным**. Эта версия убирает одну
конкретную небезопасную запись, но всё ещё требует свежего теста на устройстве.
Если произойдёт ребут или появится новая ошибка, пришлите последнюю строку
`[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`.

**Протестированные устройства (предыдущие релизы):** iPhone 15 Pro с iOS 17.1.1
и iPhone 14 Pro Max с iOS 17.2.1. Другие устройства не заявлены как проверенные.

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный
TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine).
