# TrollInstallerDark v1.7.0 — TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.7.0  
**IPA SHA-256:** `6F3203F5D211556F8890CE5D80D63E1A5913A1F712BE432E39079EF7DAD1ADAF`  
**IPA size:** `3182905` bytes  
**Build:** SAFE-PE-v12, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

v1.7.0 adds a Settings screen and changes the privilege-escalation write sequence. The installer still targets **iOS 17.0-17.3.1 only**.

### What changed

- Added a **Settings** button to the main menu.
- Kernel cache import:
  - import a kernelcache through the iOS Files document picker;
  - the file is copied to `Documents/kernelcache`;
  - **Apply offsets from kernel cache** reads the kernel version and applies the iOS 17 PE offset table when the cache is Darwin 23.x / iOS 17;
  - imported cache status and **Clear kernel cache** are shown in Settings.
- User-controlled write settings:
  - **Dopamine** (default): minimal proven credential-field writes;
  - **Blocks**: the previous three 32-byte in-object ucred windows;
  - **Custom**: choose a start offset from `0x18` to `0x58` and a logical byte count from 4 to 32.
  - Lara's primitive always writes 32 physical bytes. The logical byte count controls only which recognized fields are zeroed inside that window; other bytes are preserved.
- Added switches for `proc+svuid/svgid` writes and optional audit-token patching.
- Added editable hex offset fields for PE structures: `proc.proc_ro`, `proc.pid`, `proc.flag`, `proc_ro.ucred`, `ucred.label`, `ucred.uid/ruid/svuid/groups/rgid/svgid`, label sandbox slot, `proc.svuid/svgid`, `proc_ro.task_tokens` and `task_token_ro.audit_token`.
- Settings are logged at install start as `[settings] ...` and included in the recovery record.

### uid write fix

The recurring `uid write did not take effect. uid=501 gid=501` is addressed in SAFE-PE-v12:

- `proc+svuid/svgid` are written before the ucred fields, matching Dopamine's `elevatePrivileges()`.
- The default mode writes only the minimal credential fields: `uid`, `ruid`, `svuid`, `groups[0]`, `rgid` and `svgid`.
- If `getuid()/getgid()` still report 501, the installer re-reads `proc_ro -> ucred` and retries the Dopamine minimal set against the freshly resolved credential before failing.
- The first `0x18` bytes of `struct ucred` and the MAC label at `+0x78` are still never included in a ucred write window.
- Unsafe paths remain disabled unless explicitly enabled in Settings: audit-token patching is opt-in; platformization/`csflags`, `sbx_escape()` chain patching, launchd ucred theft, `sbx_ucredbyproc()`, SMR guessing and proc-list walking are still skipped.

### Status and disclaimer

**This is still a beta.** It can reboot the device, fail during exploitation, leave the app inconsistent or require a restore. Use it only on a device whose data you can afford to lose. **I take no responsibility for other people's devices.**

User testing of v1.6.0 and v1.7.0 reported **no reboot**. This is an observation, not a claim that the kernel-patch reboot is fixed. If a reboot or a new error occurs, send the last `[stage]`/`[!]` line or the tail of `Documents\TIDAutoFix.log`.

**Tested devices:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine). The animated log presentation is inspired by Dopamine.

---

## Русский

v1.7.0 добавляет экран настроек и изменяет последовательность записи при повышении привилегий. Установщик по-прежнему предназначен **только для iOS 17.0-17.3.1**.

### Что изменилось

- В главном меню добавлена кнопка **Настройки**.
- Импорт kernel cache:
  - kernelcache импортируется через системный выбор файлов iOS;
  - файл копируется в `Documents/kernelcache`;
  - **Применить офсеты из kernel cache** определяет версию ядра и применяет таблицу офсетов PE, если кэш относится к Darwin 23.x / iOS 17;
  - в настройках показывается статус кэша и есть кнопка **Очистить kernel cache**.
- Настройки записи:
  - **Dopamine** (по умолчанию): минимальная проверенная запись полей ucred;
  - **Блоки**: предыдущие три 32-байтовых окна внутри ucred;
  - **Свой**: стартовый офсет от `0x18` до `0x58` и число логических байт от 4 до 32.
  - Примитив Lara всегда записывает 32 физических байта. Число логических байт определяет только, какие известные поля обнуляются внутри окна; остальные байты сохраняются.
- Добавлены переключатели записи `proc+svuid/svgid` и дополнительной записи audit token.
- Добавлены редактируемые hex-поля офсетов PE: `proc.proc_ro`, `proc.pid`, `proc.flag`, `proc_ro.ucred`, `ucred.label`, `ucred.uid/ruid/svuid/groups/rgid/svgid`, слот sandbox в label, `proc.svuid/svgid`, `proc_ro.task_tokens` и `task_token_ro.audit_token`.
- Настройки записываются в лог при запуске установки как `[settings] ...` и добавляются в запись восстановления.

### Исправление записи uid

Повторяющаяся ошибка `uid write did not take effect. uid=501 gid=501` обработана в SAFE-PE-v12:

- `proc+svuid/svgid` записываются до полей ucred, как в Dopamine `elevatePrivileges()`.
- Режим по умолчанию записывает только минимальные поля: `uid`, `ruid`, `svuid`, `groups[0]`, `rgid` и `svgid`.
- Если `getuid()/getgid()` всё ещё возвращают 501, установщик заново читает `proc_ro -> ucred` и повторяет минимальный набор Dopamine уже с актуальным указателем, прежде чем сообщить об ошибке.
- Первые `0x18` байт `struct ucred` и MAC-метка на `+0x78` по-прежнему не входят в окна записи ucred.
- Небезопасные пути остаются отключёнными, если их явно не включить в настройках: запись audit token — по желанию; platformization/`csflags`, патчинг цепочек `sbx_escape()`, кража ucred launchd, `sbx_ucredbyproc()`, угадывание SMR и обход списка процессов по-прежнему пропускаются.

### Статус и предупреждение

**Это всё ещё бета.** Она может перезагрузить устройство, упасть на этапе эксплуатации, оставить приложение в несогласованном состоянии или потребовать восстановления. Используйте только на устройстве, данные которого вы готовы потерять. **Я не беру ответственности за чужие устройства.**

По сообщению пользователя, в v1.6.0 и v1.7.0 **ребутов не было**. Это наблюдение, а не заявление о том, что ребут вокруг патча ядра исправлен. Если ребут или новая ошибка всё же произойдут, пришлите последнюю строку `[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`.

**Протестированные устройства:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine). Анимация лога вдохновлена Dopamine.
