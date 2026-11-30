# TrollInstallerDark v1.9.0 — TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.9.0  
**IPA SHA-256:** `2D7F7275195FB12687C6A493FFE2B16C6371E888E32E8FB599AD1D0A49403B41`  
**IPA size:** `3205101` bytes  
**Source ZIP:** `TrollInstallerDark-v1.9.0-source.zip` (attached to the release; contains all TheosWin sources, resources, scripts and docs)<br>
**Build:** SAFE-PE-v12, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

v1.9.0 adds a switchable **Dark/Light base interface** to the **iOS 17.0-17.3.1 only** installer. The accent preset and accent hue now work as a layer on top of either base mode. Privilege escalation and installation logic are unchanged from v1.8.0 (SAFE-PE-v12).

### What changed

- **Dark and Light base modes.** Settings has a new **Interface mode** segmented control with **Dark** and **Light**. The choice is saved and applied immediately.
- **Accent layers over either mode.** The five presets (`Dopamine`, `ElleKit`, `Deep Blue Sky`, `Blood Sky`, `Desert Dusk`) and the accent hue slider still tune the accent, but now keep their separate dark or light base palette.
- **Mode-aware palette.** Background, cards, borders, text, status badge, controls, install gradient, shadows and animated log colors adapt to the selected base mode. Light mode uses a soft tinted white background and darker text; Dark mode keeps the previous deep background.
- **System controls follow the mode.** The window interface style is switched as well, so alerts, switches, segmented controls and the keyboard match the selected base mode.
- **Reset includes the mode.** Resetting settings restores Dark mode together with the default preset and hue. The `[settings]` log line now records `appearance=dark` or `appearance=light`.
- **Source archive attached.** `TrollInstallerDark-v1.9.0-source.zip` contains all TheosWin sources, resources, scripts and docs, and is also committed under `assets/`.

### Important status

**This is still a beta.** It can reboot the device, fail during exploitation, leave the app inconsistent or require a restore. Use it only on a device whose data you can afford to lose. **I take no responsibility for other people's devices.**

User testing of v1.6.0 and v1.7.0 reported **no reboot**. This is an observation, not a claim that the kernel-patch reboot is fixed. If a reboot or a new error occurs, send the last `[stage]`/`[!]` line or the tail of `Documents\TIDAutoFix.log`.

**Tested devices:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine). The animated log presentation and preset approach are inspired by Dopamine.

---

## Русский

v1.9.0 добавляет переключаемую **основу интерфейса Dark/Light** в установщик **только для iOS 17.0-17.3.1**. Пресет акцента и оттенок акцента теперь накладываются поверх любой из основ. Логика повышения привилегий и установки не изменилась с v1.8.0 (SAFE-PE-v12).

### Что изменилось

- **Основы Dark и Light.** В настройках появился сегмент **Режим интерфейса** с вариантами **Тёмный** и **Светлый**. Выбор сохраняется и применяется сразу.
- **Акцент поверх любой основы.** Пять пресетов (`Dopamine`, `ElleKit`, `Deep Blue Sky`, `Blood Sky`, `Desert Dusk`) и слайдер оттенка акцента по-прежнему настраивают акцент, но теперь сохраняют отдельную тёмную или светлую базовую палитру.
- **Палитра зависит от режима.** Фон, карточки, границы, текст, плашка статуса, элементы управления, градиент кнопки установки, тени и анимированный лог адаптируются к выбранной основе. Светлый режим использует мягкий тонированный белый фон и тёмный текст; тёмный режим сохраняет прежний глубокий фон.
- **Системные элементы следуют режиму.** Стиль окна тоже переключается, поэтому предупреждения, переключатели, сегментированные элементы и клавиатура соответствуют выбранной основе.
- **Сброс включает режим.** Сброс настроек возвращает тёмный режим вместе с пресетом и оттенком по умолчанию. В строку лога `[settings]` добавляется `appearance=dark` или `appearance=light`.
- **Архив исходников приложен.** `TrollInstallerDark-v1.9.0-source.zip` содержит все исходники TheosWin, ресурсы, скрипты и документацию; он также зафиксирован в `assets/`.

### Статус и предупреждение

**Это всё ещё бета.** Она может перезагрузить устройство, упасть на этапе эксплуатации, оставить приложение в несогласованном состоянии или потребовать восстановления. Используйте только на устройстве, данные которого вы готовы потерять. **Я не беру ответственности за чужие устройства.**

По сообщению пользователя, в v1.6.0 и v1.7.0 **ребутов не было**. Это наблюдение, а не заявление о том, что ребут вокруг патча ядра исправлен. Если ребут или новая ошибка всё же произойдут, пришлите последнюю строку `[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`.

**Протестированные устройства:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine). Анимация лога и подход к пресетам вдохновлены Dopamine.
