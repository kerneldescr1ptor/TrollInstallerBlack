# TrollInstaller iOS 17.0-17.3.1 / TrollInstallerDark v1.3.0 — TrollStore installer for iOS 17

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.3.0  
**IPA SHA-256:** `E5130E93FA852740FDC7836A2264984C9B0119522F2E26151EDBEA39C1EB7832`  
**Build:** SAFE-PE-v9, TheosWin on Windows, `MinimumOSVersion` 17.0

**Search terms:** trollinstaller ios 17.0-17.3.1, TrollStore iOS 17,
TrollInstallerDark, TrollInstaller iOS 17, DarkSword iOS 17,
Dopamine iOS 17, TheosWin Windows TrollStore installer.

---

## English

This release addresses the reported on-screen error:

```text
PE failed at ucred.posix.1: write failed at ucred+0x18: wanted 0 readback 0x1f15
```

The failure came from our own extra verification: after writing a 32-byte ucred
image we re-read every single field through the same ICMPv6 kernel primitive.
On iOS 17 `ucred` is SMR/refcount-managed, so that readback can observe a stale
or swapped object even when the credentials did change. Dopamine verifies
privileges in userland (`getuid()`/`getgid()`), not field-by-field through
`kread`. This build follows that approach.

### Changes

- Removed the aborting per-field kernel readback check. Writes are still logged
  with before/after bytes, but the authoritative checks are now:
  `getuid() == 0`, `getgid() == 0`, and a real filesystem write probe.
- Rewrote the ucred patch as **four 32-byte-aligned windows**:
  `+0x00`, `+0x20`, `+0x40`, `+0x60` (covering `0x00..0x7f`). All non-target
  bytes — refcount, flags and the MAC label at `+0x78` — are preserved by
  read/modify/write. No window crosses the end of `struct ucred`.
- Kept all SAFE-PE-v7/v8 hardening:
  - no `sbx_ucredbyproc()`, no SMR guessing, no proc-list/launchd fallback;
  - only `ds_get_our_proc()` is trusted, with a pid cross-check;
  - strict iOS 17 offsets `proc_ro=0x18 pid=0x60 flag=0x454 ucred=0x20 label=0x78`;
  - PAC detection masks CPU_SUBTYPE capability bits like Dopamine;
  - one MAC label sandbox write (`label+0x10 = -1`);
  - no platformization / `proc_ro.csflags`, no P_SUGID/proc-flag write,
    no `sbx_escape()` chain patching, no launchd ucred theft.
- New recovery stages `writing-ucred-block4` / `ucred-block3-ok` so a later
  report names the exact window.
- The main menu still shows only `remade by Twealinject and Empire`; full author
  information remains in Credits.

### Status and disclaimer

**This is still a beta.** It can reboot the device, fail during exploitation,
leave the app inconsistent or require a restore. Use it only on a device whose
data you can afford to lose. **I take no responsibility for other people's
devices.**

The reboot around the kernel patch is **not claimed fixed**. The device that
reported the `ucred.posix.1` error did not reach root; this build changes the
verification logic and write alignment, but it still needs a fresh device test.
If a reboot or a new error occurs, send the last `[stage]`/`[!]` line or the tail
of `Documents/TIDAutoFix.log`.

**Tested devices (previous releases):** iPhone 15 Pro / iOS 17.1.1 and
iPhone 14 Pro Max / iOS 17.2.1. No other device is claimed as tested.

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original
TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine).

---

## Русский

Ключевые запросы: trollinstaller ios 17.0-17.3.1, TrollStore iOS 17,
TrollInstallerDark, TrollInstaller для iOS 17, DarkSword iOS 17,
Dopamine iOS 17, установщик TrollStore с Windows через TheosWin.

Этот релиз отвечает на сообщённую ошибку на экране:

```text
PE failed at ucred.posix.1: write failed at ucred+0x18: wanted 0 readback 0x1f15
```

Причина — наша дополнительная проверка: после записи 32-байтового образа ucred
мы повторно читали каждое поле через тот же примитив ICMPv6. В iOS 17 `ucred`
находится под SMR/refcount, поэтому такое чтение может вернуть устаревший или
уже заменённый объект, даже когда учётные данные реально изменились. Dopamine
проверяет права в пользовательском пространстве (`getuid()`/`getgid()`), а не
по каждому полю через `kread`. Новая сборка делает так же.

### Изменения

- Убрано прерывание по побайтовому `kread`-контролю. Записи по-прежнему
  логируются с байтами до/после, но окончательная проверка теперь:
  `getuid() == 0`, `getgid() == 0` и реальная проверка записи в файловую систему.
- Патч ucred переписан на **четыре выровненных по 32 байта окна**:
  `+0x00`, `+0x20`, `+0x40`, `+0x60` (диапазон `0x00..0x7f`). Все нецелевые
  байты — счётчик ссылок, флаги и MAC-метка на `+0x78` — сохраняются через
  read/modify/write. Ни одно окно не выходит за границы `struct ucred`.
- Сохранено всё ужесточение SAFE-PE-v7/v8:
  - нет `sbx_ucredbyproc()`, SMR-угадываний, обхода списка процессов и launchd;
  - доверяем только `ds_get_our_proc()` с проверкой pid;
  - строгие офсеты iOS 17: `proc_ro=0x18 pid=0x60 flag=0x454 ucred=0x20 label=0x78`;
  - определение PAC маскирует биты возможностей CPU_SUBTYPE, как в Dopamine;
  - одна запись sandbox-слота MAC-метки (`label+0x10 = -1`);
  - нет platformization / `proc_ro.csflags`, записи P_SUGID/флагов proc,
    патчинга цепочек `sbx_escape()` и кражи ucred launchd.
- Добавлены этапы `writing-ucred-block4` / `ucred-block3-ok`, чтобы следующий
  отчёт называл конкретное окно записи.
- В главном меню по-прежнему только `remade by Twealinject and Empire`; полные
  данные об авторах остаются в Credits.

### Статус и предупреждение

**Это всё ещё бета.** Она может перезагрузить устройство, упасть на этапе
эксплойта, оставить приложение в несогласованном состоянии или потребовать
восстановления. Используйте только на устройстве, данные которого вы готовы
потерять. **Я не беру ответственности за чужие устройства.**

Ребут вокруг патча ядра **не объявляется исправленным**. Устройство, на котором
появилась ошибка `ucred.posix.1`, не получило root; эта сборка меняет логику
проверки и выравнивание записей, но всё ещё требует свежего теста на устройстве.
Если произойдёт ребут или появится новая ошибка, пришлите последнюю строку
`[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`.

**Протестированные устройства (предыдущие релизы):** iPhone 15 Pro с iOS 17.1.1
и iPhone 14 Pro Max с iOS 17.2.1. Другие устройства не заявлены как проверенные.

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный
TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine).
