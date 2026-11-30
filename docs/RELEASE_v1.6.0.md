# TrollInstallerDark v1.6.0 — TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.6.0  
**IPA SHA-256:** `F1331A75000C54C56D139FF480820A64818E54801C354DEE55663B55080C69C1`  
**IPA size:** `3152991` bytes  
**Build:** SAFE-PE-v11, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

v1.6.0 is a UI update. The privilege escalation path is unchanged from v1.5.0 / SAFE-PE-v11.

### What changed

- Rebuilt the main screen as a softer card layout: gradient background, rounded hero card, status pill, improved install button and paired footer buttons.
- Replaced the plain scrolling text log with an animated Dopamine-style progress stack:
  - one row per user-visible step;
  - spinner while the step is active;
  - checkmark or error icon when it finishes;
  - fade and spring slide animation for every new row;
  - light haptic feedback when a step completes;
  - automatic scroll to the newest row.
- The log stack keeps the last 8 rows so the screen stays readable. The full technical log is still written to `Documents/TIDAutoFix.log` and available in **Diagnostics**.
- Added English and Russian strings for the new status and log labels.
- The main menu still shows only `remade by Twealinject and Empire`; full author information remains in **Credits**.

### What did not change

- SAFE-PE-v11 is unchanged: three in-object ucred windows `+0x18..0x37`, `+0x38..0x57` and `+0x58..0x77`. The first `0x18` bytes of `struct ucred` and the MAC label at `+0x78` are never written by the ucred patch.
- Still disabled: `sbx_ucredbyproc()`, SMR guessing, proc-list walk, launchd fallback, `proc_ro.csflags`/platformization, P_SUGID/proc flags, `sbx_escape()` chain patching and launchd ucred theft.
- Technical log markers (`[stage]`, `[pe]`, `[kernel-write]`) stay in English for reliable bridge parsing.

### Status and disclaimer

**This is still a beta.** It can reboot the device, fail during exploitation, leave the app inconsistent or require a restore. Use it only on a device whose data you can afford to lose. **I take no responsibility for other people's devices.**

User testing of v1.6.0 and v1.7.0 reported **no reboot**. This release changes only the interface and uses the same v1.5.0 exploit path. The reboot around the kernel patch is **not claimed fixed**. If a reboot or a new error occurs, send the last `[stage]`/`[!]` line or the tail of `Documents\TIDAutoFix.log`.

**Tested devices:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine). The animated log presentation is inspired by Dopamine.

---

## Русский

v1.6.0 — обновление интерфейса. Путь повышения привилегий остался таким же, как в v1.5.0 / SAFE-PE-v11.

### Что изменилось

- Главный экран переработан в более мягком стиле: градиентный фон, округлая карточка, индикатор статуса, улучшенная кнопка установки и пара кнопок внизу.
- Обычный текстовый лог заменён анимированным списком в стиле Dopamine:
  - одна строка на каждый видимый пользователю этап;
  - индикатор загрузки, пока этап выполняется;
  - иконка галочки или ошибки после завершения;
  - плавное появление и пружинное скольжение каждой новой строки;
  - лёгкая тактильная отдача при завершении этапа;
  - автоматическая прокрутка к последней строке.
- В списке остаётся последних 8 строк, чтобы экран не перегружался. Полный технический лог по-прежнему пишется в `Documents\TIDAutoFix.log` и доступен в разделе **Диагностика**.
- Добавлены английские и русские строки для новых подписей статуса и лога.
- В главном меню по-прежнему только `remade by Twealinject and Empire`; полные данные об авторах остаются в разделе **Авторы**.

### Что не изменилось

- SAFE-PE-v11 не изменён: три окна внутри ucred `+0x18..0x37`, `+0x38..0x57` и `+0x58..0x77`. Первые `0x18` байт `struct ucred` и MAC-метка на `+0x78` не записываются патчем ucred.
- По-прежнему отключены: `sbx_ucredbyproc()`, угадывание SMR, обход списка процессов, launchd, `proc_ro.csflags`/platformization, P_SUGID/флаги proc, патчинг цепочек `sbx_escape()` и кража ucred launchd.
- Технические маркеры лога (`[stage]`, `[pe]`, `[kernel-write]`) остаются на английском для надёжного разбора мостом.

### Статус и предупреждение

**Это всё ещё бета.** Она может перезагрузить устройство, упасть на этапе эксплуатации, оставить приложение в несогласованном состоянии или потребовать восстановления. Используйте только на устройстве, данные которого вы готовы потерять. **Я не беру ответственности за чужие устройства.**

По сообщению пользователя, в v1.6.0 и v1.7.0 **ребутов не было**. Эта версия меняет только интерфейс и использует тот же путь эксплуатации, что и v1.5.0. Ребут вокруг патча ядра **не объявлен исправленным**. Если ребут или новая ошибка всё же произойдут, пришлите последнюю строку `[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`.

**Протестированные устройства:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine). Анимация лога вдохновлена Dopamine.
