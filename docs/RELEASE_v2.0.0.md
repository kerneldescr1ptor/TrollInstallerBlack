# TrollInstallerBlack v2.0.0 — TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerBlack  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerBlack/releases/tag/v2.0.0  
**IPA SHA-256:** `C2CB51EC5F4C6AB9295BFF05A75B6C2FA5BC53BCB4BA1AE16B949D5B73677101`  
**IPA size:** `3414705` bytes  
**Source ZIP:** `TrollInstallerBlack-v2.0.0-source.zip` (attached to the release; contains all TheosWin sources, resources, scripts, docs and the supplied icon source)<br>
**Build:** SAFE-PE-v12, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

v2.0.0 renames the project and the installed app from TrollInstallerDark to **TrollInstallerBlack**. It keeps the iOS 17.0-17.3.1-only installer scope and the SAFE-PE-v12 privilege escalation path. Privilege escalation and installation logic are otherwise unchanged from v1.9.0.

### What changed

- **Project and app renamed.** GitHub repository, app display name, executable, bundle identifier (`com.tweakinject.trollinstallerblack`) and package name now use `TrollInstallerBlack`.
- **New app icon.** The last PNG supplied by the user was converted to a 1024x1024 app icon and is used as `Resources/Icon.png`. The original image is kept in git as `assets/TrollInstallerBlack-icon-source.png`.
- **Exploit / bypass chooser added.** Settings now has an **Exploit** row and a **Bypass mode** row. The exploit sheet states that Lara DarkSword is the only exploit compiled into this build; badRecovery and Relaxin SPTM/PPL are shown as unavailable. The bypass sheet lets the user choose `Dopamine`, `Blocks` or `Custom`.
- **Dark/Light base modes retained.** The Dark/Light interface mode from v1.9.0 remains; accent presets and hue continue to layer on top of either base mode.
- **Handoff document added.** `docs/OPENCODE_HANDOFF.txt` explains the project structure, build commands, release workflow, current blockers and PE diagnostic markers for another OpenCode agent on another PC.
- **Source archive attached.** `TrollInstallerBlack-v2.0.0-source.zip` contains all TheosWin sources, resources, scripts, docs and the supplied icon source, and is also committed under `assets/`.

### Important status

**This is still a beta.** It can reboot the device, fail during exploitation, leave the app inconsistent or require a restore. Use it only on a device whose data you can afford to lose. **I take no responsibility for other people's devices.**

A sandbox-escape failure is still under investigation. If it occurs, send the last `[stage]`/`[!]` line or the tail of `Documents\TIDAutoFix.log`, especially the lines after `[phase] SAFE-PE start`: `writing-label-sandbox`, `pe-label-cleared`, `label sandbox readback=...`, `sandbox probe path=...` and `[pe] ERROR at <stage>: <reason>`. Do not change exploit code without those lines.

User testing of v1.6.0 and v1.7.0 reported **no reboot**. This is an observation, not a claim that the kernel-patch reboot is fixed.

**Tested devices:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine). The animated log presentation and preset approach are inspired by Dopamine.

---

## Русский

v2.0.0 переименовывает проект и установленное приложение из TrollInstallerDark в **TrollInstallerBlack**. Сохранена область установщика **только для iOS 17.0-17.3.1** и путь повышения привилегий SAFE-PE-v12. Логика эксплуатации и установки иначе не изменилась с v1.9.0.

### Что изменилось

- **Проект и приложение переименованы.** Репозиторий, имя приложения, исполняемый файл, bundle identifier (`com.tweakinject.trollinstallerblack`) и имя пакета теперь используют `TrollInstallerBlack`.
- **Новая иконка приложения.** Последний предоставленный пользователем PNG был преобразован в иконку 1024x1024 и используется как `Resources/Icon.png`. Оригинал сохранён в git как `assets/TrollInstallerBlack-icon-source.png`.
- **Добавлен выбор эксплоита и обхода.** В настройках появились строки **Эксплоит** и **Режим обхода**. Окно эксплоита честно сообщает, что Lara DarkSword — единственный собранный эксплоит; badRecovery и Relaxin SPTM/PPL показаны как недоступные. Окно обхода позволяет выбрать `Dopamine`, `Блоки` или `Свой`.
- **Режимы Dark/Light сохранены.** База интерфейса Dark/Light из v1.9.0 осталась; пресеты и оттенок акцента по-прежнему накладываются поверх любой основы.
- **Добавлен документ для continuing-разработки.** `docs/OPENCODE_HANDOFF.txt` объясняет структуру проекта, команды сборки, процесс релиза, текущие блокеры и маркеры PE-лога для другого OpenCode на другом ПК.
- **Архив исходников приложен.** `TrollInstallerBlack-v2.0.0-source.zip` содержит все исходники TheosWin, ресурсы, скрипты, документацию и исходную иконку; он также зафиксирован в `assets/`.

### Статус и предупреждение

**Это всё ещё бета.** Она может перезагрузить устройство, упасть на этапе эксплуатации, оставить приложение в несогласованном состоянии или потребовать восстановления. Используйте только на устройстве, данные которого вы готовы потерять. **Я не беру ответственности за чужие устройства.**

Ошибка выхода из песочницы всё ещё расследуется. Если она произойдёт, пришлите последнюю строку `[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`, особенно строки после `[phase] SAFE-PE start`: `writing-label-sandbox`, `pe-label-cleared`, `label sandbox readback=...`, `sandbox probe path=...` и `[pe] ERROR at <stage>: <reason>`. Без этих строк не меняйте код эксплоита.

По сообщению пользователя, в v1.6.0 и v1.7.0 **ребутов не было**. Это наблюдение, а не заявление о том, что ребут вокруг патча ядра исправлен.

**Протестированные устройства:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine). Анимация лога и подход к пресетам вдохновлены Dopamine.
