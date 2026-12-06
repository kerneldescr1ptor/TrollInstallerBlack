# TrollInstallerBlack v2.1.0 - TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerBlack  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerBlack/releases/tag/v2.1.0  
**IPA SHA-256:** `FEBCECC0699DB794FAEF39FFCB8B6A157E496F1EE7D31A93DC38BFC026B18A5A`  
**IPA size:** `3423849` bytes  
**Source ZIP:** `TrollInstallerBlack-v2.1.0-source.zip` (attached to the release; contains all TheosWin sources, resources, scripts, docs and the supplied icon source)  
**Source ZIP SHA-256:** `7FD066FA1142D3BFE911576B2F6DB247D86643680C0E33FFA6237275C8FBC323`  
**Source ZIP size:** `5570560` bytes  
**Build:** SAFE-PE-v12, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

v2.1.0 keeps the iOS 17.0-17.3.1-only installer scope and the SAFE-PE-v12 privilege escalation path. This build adds sandbox-bypass mode selection, expands the exploit chooser with honest unavailable options, and redesigns the main screen into a black terminal-style console with visible command buttons.

### What changed

- **Sandbox bypass modes (attempted fix).** Settings now includes a **Sandbox bypass** chooser: `Auto (recommended)`, `Label slot (configured)`, `Label slots 0x10 + 0x8`, and `Extension chain (experimental)`. Auto tries the configured label slot, then common slots `0x10` and `0x8` (32-byte RMW, first 8 bytes set to `0xFF`), probes `/var/mobile/.tid_unsandbox_probe` after each attempt, and only then tries the experimental Lara `sbx_escape(proc)` extension-chain fallback. Extension chain is risky on iOS 17 and is never the default.
- **Sandbox diagnostics.** The log now records the selected sandbox mode, sandbox slot readback/probe result (`fd`/`errno`), and extension-chain return status. This is meant to diagnose "sandbox still active" reports; it is not proof that the sandbox issue is fixed.
- **Exploit chooser expanded (honest).** The exploit sheet still shows **Lara DarkSword** as the only compiled/active kernel exploit for iOS 17.0-17.3.1. Additional names are listed as unavailable/not included: `kfd`, `badRecovery (iOS 15.0-15.4.1 only)`, `multicast_bytecopy`, `weightBufs`, `Relaxin SPTM/PPL`. No fake/unused exploit is activated by this menu.
- **Black terminal-style interface.** The main screen was redesigned as a black console: monospaced terminal header/status, `[READY]`-style status badge, console-like log output, and visible command buttons (`[LANG]`, `[CREDITS]`, `[SETTINGS]`, `[DIAGNOSTICS]`) plus a prominent `>_ INSTALL` action button.
- **Source archive attached.** `TrollInstallerBlack-v2.1.0-source.zip` contains all TheosWin sources, resources, scripts, docs and the supplied icon source, and is also committed under `assets/`.

### Important status

**This is still a beta.** It can reboot the device, fail during exploitation, leave the app inconsistent or require a restore. Use it only on a device whose data you can afford to lose. **I take no responsibility for other people's devices.**

A sandbox-escape failure is still under investigation. This release adds modes and diagnostics, but the fix is **not confirmed on device** without a log. If it fails, send the last `[stage]`/`[!]` line or the tail of `Documents/TIDAutoFix.log`, especially lines after `[phase] SAFE-PE start`: selected `sandbox=` mode, `writing-label-sandbox`, `pe-label-cleared`, `sandbox slot after=...`, `sandbox probe path=... fd=... errno=...`, and `[pe] ERROR at <stage>: <reason>`.

User testing of v1.6.0 and v1.7.0 reported **no reboot**. This is an observation, not a claim that the kernel-patch reboot is fixed.

**Tested devices:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine).

---

## Русский

v2.1.0 сохраняет область работы установщика только для iOS 17.0-17.3.1 и путь повышения привилегий SAFE-PE-v12. В этой сборке добавлен выбор режима обхода песочницы, расширен список эксплоитов (честно, недоступные пункты помечены), а главный экран переделан в чёрный терминал-стиль с видимыми кнопками управления.

### Что изменилось

- **Режимы обхода песочницы (попытка фикса).** В Настройках появился выбор **Обход песочницы**: `Авто (рекомендуется)`, `Слот метки (настроенный)`, `Слоты метки 0x10 + 0x8`, `Цепочка extension (эксперимент)`. Авто пробует настроенный слот метки, затем обычные слоты `0x10` и `0x8` (RMW 32 байта, первые 8 байт `0xFF`), после каждой попытки делает probe `/var/mobile/.tid_unsandbox_probe`, и только потом пробует экспериментальный fallback Lara `sbx_escape(proc)`. Цепочка extension рискованна на iOS 17 и не используется по умолчанию.
- **Диагностика песочницы.** В лог записываются выбранный режим sandbox, readback/probe результата (`fd`/`errno`) и статус возврата extension-chain. Это нужно для диагностики ошибки "песочница всё ещё активна"; это не подтверждение исправления.
- **Выбор эксплоитов расширен (честно).** В списке по-прежнему активен только **Lara DarkSword** как единственный собранный kernel-эксплоит для iOS 17.0-17.3.1. Дополнительные пункты показаны как недоступные/не включённые: `kfd`, `badRecovery (только iOS 15.0-15.4.1)`, `multicast_bytecopy`, `weightBufs`, `Relaxin SPTM/PPL`. Меню не активирует фейковые/несобранные эксплоиты.
- **Чёрный интерфейс в стиле терминала.** Главный экран переделан в чёрную консоль: моноширинная terminal-строка/статус, статус вида `[READY]`, консольный лог и видимые кнопки-команды (`[LANG]`, `[CREDITS]`, `[SETTINGS]`, `[DIAGNOSTICS]`) плюс заметная кнопка `>_ INSTALL`.
- **Приложен исходный архив.** `TrollInstallerBlack-v2.1.0-source.zip` содержит все исходники TheosWin, ресурсы, скрипты, документацию и исходный PNG иконки; он также лежит в `assets/`.

### Важно

**Это всё ещё бета.** Приложение может перезагрузить устройство, упасть во время эксплуатации, оставить систему в нестабильном состоянии или потребовать восстановления. Используйте только на устройстве, данные которого можно потерять. **Я не беру ответственность за чужие устройства.**

Проблема выхода из песочницы всё ещё расследуется. В этом релизе добавлены режимы и диагностика, но исправление **не подтверждено на устройстве** без лога. Если ошибка повторится, пришлите последнюю строку `[stage]`/`[!]` или хвост `Documents/TIDAutoFix.log`, особенно строки после `[phase] SAFE-PE start`: выбранный режим `sandbox=`, `writing-label-sandbox`, `pe-label-cleared`, `sandbox slot after=...`, `sandbox probe path=... fd=... errno=...` и `[pe] ERROR at <stage>: <reason>`.

По отзывам пользователей, на v1.6.0 и v1.7.0 **перезагрузки не было**. Это наблюдение, а не заявление, что перезагрузка из-за kernel-патча исправлена.

**Проверенные устройства:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Благодарности: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine).
