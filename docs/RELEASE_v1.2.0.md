# TrollInstallerDark v1.2.0 — PE-start fix, compact progress, honest support range

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.2.0
**IPA SHA-256:** `C689B476B7DF7922ED36BF7D8C402D40E98F9A24242EBE629BAE7ED9D83D57FA`

---

## English

This release addresses the reported reboot at **`pe start`** and makes the
on-screen output short and actionable. It does **not** claim the reboot is
fixed — it removes one likely cause and adds markers that name the exact
operation if it happens again.

### Code changes

- **PE-start path** (`Sources/PEBypass.m`): removed the diagnostic-only launchd
  process-list walk from the active path. It performed many kernel reads before
  the first credential write and could panic with a marginal PAC gadget. No
  launchd ucred is stolen, as before.
- **PAC guard** (`Sources/LaraBridge.m`): `findpacia() == 0` now aborts with a
  precise error instead of continuing with invalid kernel pointers. `ds_run()`
  failure now reports its code and ready state to the user.
- **Read-stage markers** (`Sources/PEBypass.m`, `Sources/TIDRecovery.m`): added
  `pe-check-version`, `pe-check-offsets`, `pe-resolve-proc`, `pe-read-proc-ro`,
  `pe-read-ucred`, `pe-read-label` and `pe-read-sandbox-slot`. Each marker is
  persisted before the corresponding read, so the last marker after a reboot
  names the exact read that failed.
- **Unified precise errors** (`Sources/PEBypass.m`, `Sources/TIDInstaller.m`):
  every failure writes one short line with the stage and reason to the screen,
  the same text into `TIDRecovery.json`, and addresses/values into the technical
  log. No generic "failed" line overwrites a precise one.
- **Compact user log** (`Sources/TIDLogger.h/m`, `Sources/TIDRootViewController.m`):
  the main screen now shows Dopamine-style progress (`[*]`, `[+]`, `[!]`);
  full `T+` timestamps, addresses and byte values remain in
  `Documents/TIDAutoFix.log`, the autofix bridge and **Diagnostics**.
- **Support range** (`Sources/TIDLanguage.m`, `Sources/TIDDevice.m`,
  `Sources/TIDInstaller.m`, `Resources/Info.plist`, `Makefile`): the advertised
  range is now **iOS 17.0 - 17.3.1** in both languages, in `isSupported`, in the
  PE guard and in `MinimumOSVersion`. The 14.0 - 16.6.1 claim was removed
  because the kfd/landa backend is not in this TheosWin port.
- The main menu still shows only `remade by Twealinject and Empire`; full author
  information remains in Credits.

### Status and disclaimer

**Beta disclaimer:** this is an early beta and it is still buggy. It can reboot
the device, fail during exploitation, leave the app in an inconsistent state or
require a full restore. Use it only on a device whose data you can afford to
lose. **I take no responsibility for other people's devices.**

The unexplained reboot during/after the kernel patch is **not fixed** in this
release. If it recurs, the red banner or the last `[!]` line names the exact
stage and reason. Do not remove kernel writes blindly.

**Tested devices:** iPhone 15 Pro / iOS 17.1.1 and iPhone 14 Pro Max /
iOS 17.2.1. No other device is claimed as tested.

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original
TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine).

Full reports: [EN](GITHUB_POST.md) · [RU](GITHUB_POST_RU.md) ·
[v1.1.0 notes](RELEASE_v1.1.0.md)

---

## Русский

Этот релиз отвечает на сообщённый ребут на **`pe start`** и делает вывод на
экране коротким и понятным. Он **не** заявляет, что ребут исправлен: убрана одна
вероятная причина и добавлены маркеры, которые при повторе называют точную
операцию.

### Изменения в коде

- **Путь старта PE** (`Sources/PEBypass.m`): удалён диагностический обход процессов
  launchd. Он делал много чтений ядра до первой записи учётных данных и мог
  вызвать панику при пограничном PAC-гаджете. Как и раньше, ucred launchd некрадётся.
- **Проверка PAC** (`Sources/LaraBridge.m`): `findpacia() == 0` теперь прерывает
  работу с точной ошибкой, вместо продолжения с невалидными указателями. При
  ошибке `ds_run()` пользователю показываются код и состояние ready.
- **Маркеры чтений** (`Sources/PEBypass.m`, `Sources/TIDRecovery.m`): добавлены
  `pe-check-version`, `pe-check-offsets`, `pe-resolve-proc`, `pe-read-proc-ro`,
  `pe-read-ucred`, `pe-read-label`, `pe-read-sandbox-slot`. Каждый маркер
  сохраняется до соответствующего чтения, поэтому последний маркер после
  ребута называет конкретное чтение, на котором всё упало.
- **Единые точные ошибки** (`Sources/PEBypass.m`, `Sources/TIDInstaller.m`):
  любая ошибка даёт одну короткую строку с этапом и причиной на экран, тот же
  текст в `TIDRecovery.json` и адреса/значения в технический лог. Общая строка
  «failed» больше не перезаписывает точную.
- **Компактный лог** (`Sources/TIDLogger.h/m`, `Sources/TIDRootViewController.m`):
  на главном экране прогресс в стиле Dopamine (`[*]`, `[+]`, `[!]`); полные
  метки `T+`, адреса и байты остаются в `Documents\TIDAutoFix.log`, в мосте и
  в кнопке **Diagnostics**.
- **Диапазон поддержки** (`Sources/TIDLanguage.m`, `Sources/TIDDevice.m`,
  `Sources/TIDInstaller.m`, `Resources/Info.plist`, `Makefile`): на обоих языках,
  в `isSupported`, в проверке PE и в `MinimumOSVersion` теперь указано
  **iOS 17.0 - 17.3.1**. Утверждение про 14.0 - 16.6.1 убрано, потому что бэкенд
  kfd/landa в эту пересборку TheosWin не входит.
- В главном меню по-прежнему только `remade by Twealinject and Empire`; полные
  данные об авторах остаются в Credits.

### Статус и предупреждение

**Предупреждение о бета-версии:** это ранняя бета, и она всё ещё багованная. Она
может перезагрузить устройство, завершиться ошибкой на этапе эксплойта, оставить
приложение в несогласованном состоянии или потребовать полного восстановления.
Используйте её только на устройстве, данные которого вы готовы потерять.
**Я не беру ответственности за чужие устройства.**

Необъяснимый ребут во время/после патча ядра в этом релизе **не исправлен**.
Если он повторится, красный баннер или последняя строка `[!]` назовут точный
этап и причину. Не удаляйте записи в ядро вслепую.

**Протестированные устройства:** iPhone 15 Pro с iOS 17.1.1 и iPhone 14 Pro Max
с iOS 17.2.1. Другие устройства не заявлены как проверенные.

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный
TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine).

Полные отчёты: [RU](GITHUB_POST_RU.md) · [EN](GITHUB_POST.md) ·
[заметки v1.1.0](RELEASE_v1.1.0.md)
