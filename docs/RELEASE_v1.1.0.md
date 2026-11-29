# TrollInstallerDark v1.1.0 — code-level diagnostics rebuild

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.1.0
**IPA SHA-256:** `6BD9F4AE17F15F1A825EAED9A995D9AEDDE6AC0FB4F15BB1F344A897E29FA432`

---

## English

This release is a **code-level change**, not a rename or a wording-only edit. The
exploit chain and the privileged path are unchanged; what changed is the
instrumentation that lets us isolate the real-device reboot around the kernel
patch.

### What was actually changed in code

- `Sources/TIDLogger.h` / `Sources/TIDLogger.m`: added a monotonic clock
  (`mach_absolute_time()` + `mach_timebase_info`) with `TIDLogElapsedSeconds()`
  and `TIDLogElapsedString()`. Every log line is now prefixed with `T+seconds`,
  so the gap before a reboot is measurable instead of guessed.
- `Sources/PEBypass.m`: stage markers now record the exact timestamp and the
  delta from the previous stage. Before **every** kernel write the logger emits
  the address, the 32-byte `before` image, the target fields, the post-write
  readback and the resulting uid/gid. Added `csops()` code-signing status,
  kernel base/slide, valid kernel range, proc/proc_ro/ucred/label addresses,
  and the sandbox-probe path, fd and errno. The kernel-write observer is armed
  explicitly so the exact address is persisted before the write happens. The
  three-write SAFE-PE-v6 layout itself was kept: two 32-byte ucred blocks plus
  one sandbox-label write, with no `proc_ro.csflags`, no platformization, no
  `p_svuid`/`p_svgid`, no P_SUGID/proc flags and no launchd ucred theft.
- `Sources/TIDInstaller.m`: added filesystem diagnostics (`stat`/`lstat` mode,
  uid, gid, size; `statfs` free space), tar path and bundled fallback logging,
  extracted-directory listing, helper copy/`chmod`/`chown` results, the exact
  helper command, its exit code and output size, Tips.app candidate probing,
  before/after executable state and `Info.plist` key values.
- `Sources/LaraBridge.m`: `ds_run()` now logs its return code and the
  `ds_is_ready()` result, so a failed exploit is distinguishable from a reboot
  inside a later stage.
- `Sources/TIDRootViewController.m` / `Sources/TIDLanguage.m`: the main menu now
  shows only `remade by Twealinject and Empire`. The full author and credit
  information stays in the Credits screen. This is a UI-logic change, but it is
  **not** the reason for the version bump — the diagnostics code above is.

### Status

**Beta disclaimer:** this is an early beta and it is still buggy. It can reboot
the device, fail during exploitation, leave the app in an inconsistent state or
require a full device restore. Use it only on a device whose data you can
afford to lose. **I take no responsibility for other people's devices.**

The unexplained reboot during/after the kernel patch is **not fixed** in this
release. This build exists to capture the last `[stage]`, the exact
`[kernel-write]` address and the readback value so the failing operation can be
identified instead of guessed. Do not remove kernel writes blindly.

**Tested devices:** iPhone 15 Pro / iOS 17.1.1 and iPhone 14 Pro Max /
iOS 17.2.1. These are the only combinations claimed as tested; all other
devices remain unverified.

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original
TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine).

Full technical report: [docs/GITHUB_POST.md](GITHUB_POST.md) ·
Русская версия: [docs/GITHUB_POST_RU.md](GITHUB_POST_RU.md)

---

## Русский

Этот релиз — **изменение на уровне кода**, а не переименование и не правка
подписей. Цепочка эксплойта и привилегированный путь не изменились; изменилась
инструментальная часть, которая позволяет изолировать ребут устройства вокруг
патча ядра.

### Что именно изменилось в коде

- `Sources/TIDLogger.h` / `Sources/TIDLogger.m`: добавлены монотонные часы
  (`mach_absolute_time()` + `mach_timebase_info`) с функциями
  `TIDLogElapsedSeconds()` и `TIDLogElapsedString()`. Каждая строка лога теперь
  начинается с `T+секунды`, поэтому паузу перед ребутом можно измерить, а не
  угадывать.
- `Sources/PEBypass.m`: маркеры этапов теперь пишут точное время и дельту от
  предыдущего этапа. Перед **каждой** записью в ядро логгер выводит адрес,
  32-байтовый образ `before`, целевые поля, результат readback и итоговые
  uid/gid. Добавлены статус кодовой подписи через `csops()`, kernel base/slide,
  допустимый диапазон ядра, адреса proc/proc_ro/ucred/label, а также путь,
  fd и errno sandbox-пробы. Наблюдатель kernel write включается явно, чтобы
  точный адрес сохранялся до самой записи. Сама трёхзаписная схема SAFE-PE-v6
  сохранена: два 32-байтовых блока ucred плюс одна запись метки песочницы, без
  `proc_ro.csflags`, без платформизации, без `p_svuid`/`p_svgid`, без
  P_SUGID/флагов proc и без кражи ucred launchd.
- `Sources/TIDInstaller.m`: добавлена диагностика файловой системы
  (`stat`/`lstat`: режим, uid, gid, размер; `statfs`: свободное место), лог пути
  tar и резервного встроенного файла, список распакованной директории, результаты
  копирования helper и вызовов `chmod`/`chown`, точная команда helper, её код
  выхода и размер вывода, перебор кандидатов Tips.app, состояние исполняемого
  файла до/после и значения ключей `Info.plist`.
- `Sources/LaraBridge.m`: `ds_run()` теперь логирует код возврата и результат
  `ds_is_ready()`, поэтому провал эксплойта отличается от ребута на позднем
  этапе.
- `Sources/TIDRootViewController.m` / `Sources/TIDLanguage.m`: в главном меню
  осталась только строка `remade by Twealinject and Empire`. Полная информация
  об авторах остаётся в экране Credits. Это изменение UI-логики, но оно **не**
  является причиной обновления версии — причина выше, в коде диагностики.

### Статус

**Предупреждение о бета-версии:** это ранняя бета, и она всё ещё багованная. Она
может перезагрузить устройство, завершиться ошибкой на этапе эксплойта, оставить
приложение в несогласованном состоянии или потребовать полного восстановления
устройства. Используйте её только на том устройстве, данные которого вы готовы
потерять. **Я не беру ответственности за чужие устройства.**

Необъяснимый ребут во время/после патча ядра в этом релизе **не исправлен**.
Эта сборка существует ради того, чтобы поймать последний `[stage]`, точный
адрес `[kernel-write]` и значение readback, чтобы определить падающую операцию,
а не гадать. Не удаляйте записи в ядро вслепую.

**Протестированные устройства:** iPhone 15 Pro с iOS 17.1.1 и iPhone 14 Pro Max
с iOS 17.2.1. Это единственные заявленные как протестированные связки; все
остальные устройства считаются непроверенными.

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный
TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine).

Полный технический отчёт: [docs/GITHUB_POST_RU.md](GITHUB_POST_RU.md) ·
English version: [docs/GITHUB_POST.md](GITHUB_POST.md)
