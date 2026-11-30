# TrollInstallerDark v1.8.0 — TrollStore installer for iOS 17.0-17.3.1

**Repository:** https://github.com/kerneldescr1ptor/TrollInstallerDark  
**Release:** https://github.com/kerneldescr1ptor/TrollInstallerDark/releases/tag/v1.8.0  
**IPA SHA-256:** `FABF26DA70C7533BFA8C90748B83D7ADB6643FF56111D1F7BE7DD607D30BD8EB`  
**IPA size:** `3202448` bytes  
**Source ZIP:** `TrollInstallerDark-v1.8.0-source.zip` — SHA-256 `947258AE92F378F6F2EB0BE3B670702C2CAAC1F6672D71B1EC2762AF6084597C` — `3203394` bytes<br>
**Build:** SAFE-PE-v12, TheosWin on Windows, `MinimumOSVersion` 17.0

---

## English

v1.8.0 is an interface and responsiveness update for the **iOS 17.0-17.3.1 only** installer. Privilege escalation and installation logic are unchanged from v1.7.0 (SAFE-PE-v12).

### What changed

- **Settings opens immediately.** The log upload no longer blocks the main thread. Settings, Diagnostics and the language button now use the asynchronous log flush; the full log is still written locally to `Documents/TIDAutoFix.log`.
- **Status pill no longer overflows.** The language button uses compact `EN`/`RU` titles, and the status label is clipped inside a minimum-width pill with truncation and font adjustment. `Ready`, `Working`, `Installed` and `Failed` stay inside the badge.
- **Dopamine-style color presets.** Settings now offers five complete palette presets: `Dopamine`, `ElleKit`, `Deep Blue Sky`, `Blood Sky` and `Desert Dusk`.
- **Accent hue slider.** The active preset can be fine-tuned with a hue slider. The choice is saved and applied live to the main screen, status badge, install button, animated log, cards, navigation bar and switches.
- **More refined controls.** Switches, the segmented write-mode control, text fields and table cells now follow the active theme. Footer buttons, cards and the install button received subtle shadows, borders and highlights.
- **Ambient detail.** A soft accent glow sits behind the hero card, and the install button has a diagonal shine layer.
- **Reset includes appearance.** Resetting settings restores the default preset and hue together with the PE defaults. Current theme and hue are included in the `[settings]` log line.
- **Source archive attached.** `TrollInstallerDark-v1.8.0-source.zip` contains all TheosWin sources, resources, scripts and docs, and is also committed under `assets/`.

### Important status

**This is still a beta.** It can reboot the device, fail during exploitation, leave the app inconsistent or require a restore. Use it only on a device whose data you can afford to lose. **I take no responsibility for other people's devices.**

User testing of v1.6.0 and v1.7.0 reported **no reboot**. This is an observation, not a claim that the kernel-patch reboot is fixed. If a reboot or a new error occurs, send the last `[stage]`/`[!]` line or the tail of `Documents\TIDAutoFix.log`.

**Tested devices:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Credits: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (original TrollInstallerX), rooootdev (lara/DarkSword) and opa334 (Dopamine). The animated log presentation and preset approach are inspired by Dopamine.

---

## Русский

v1.8.0 — обновление интерфейса и отзывчивости установщика **только для iOS 17.0-17.3.1**. Логика повышения привилегий и установки не изменилась с v1.7.0 (SAFE-PE-v12).

### Что изменилось

- **Настройки открываются сразу.** Отправка лога больше не блокирует главный поток. Настройки, диагностика и кнопка языка теперь используют асинхронную отправку; полный лог по-прежнему сохраняется в `Documents/TIDAutoFix.log`.
- **Статус больше не вылезает из плашки.** Кнопка языка использует компактные `EN`/`RU`, а текст статуса обрезается внутри плашки с минимальной шириной и подгонкой шрифта. `Ready`, `Working`, `Installed` и `Failed` остаются внутри плашки.
- **Цветовые пресеты в стиле Dopamine.** В настройках пять готовых палитр: `Dopamine`, `ElleKit`, `Deep Blue Sky`, `Blood Sky` и `Desert Dusk`.
- **Слайдер оттенка акцента.** Активный пресет можно тонко настраивать оттенком. Значение сохраняется и сразу применяется к главному экрану, статусу, кнопке установки, анимированному логу, карточкам, панели навигации и переключателям.
- **Более аккуратные элементы.** Переключатели, сегментированный режим записи, поля ввода и ячейки теперь следуют активной теме. Нижние кнопки, карточки и кнопка установки получили мягкие тени, границы и блики.
- **Мелкие детали.** За главной карточкой появилось мягкое свечение акцента, а на кнопке установки — диагональный блик.
- **Сброс включает оформление.** Сброс настроек возвращает пресет и оттенок по умолчанию вместе с PE-значениями. Тема и оттенок добавляются в строку лога `[settings]`.
- **Архив исходников приложен.** `TrollInstallerDark-v1.8.0-source.zip` содержит все исходники TheosWin, ресурсы, скрипты и документацию; он также зафиксирован в `assets/`.

### Статус и предупреждение

**Это всё ещё бета.** Она может перезагрузить устройство, упасть на этапе эксплуатации, оставить приложение в несогласованном состоянии или потребовать восстановления. Используйте только на устройстве, данные которого вы готовы потерять. **Я не беру ответственности за чужие устройства.**

По сообщению пользователя, в v1.6.0 и v1.7.0 **ребутов не было**. Это наблюдение, а не заявление о том, что ребут вокруг патча ядра исправлен. Если ребут или новая ошибка всё же произойдут, пришлите последнюю строку `[stage]`/`[!]` или хвост `Documents\TIDAutoFix.log`.

**Протестированные устройства:**

- `iPhone 15 Pro / iOS 17.1.1`
- `iPhone 14 Pro Max / iOS 17.2.1`

Кредиты: Tweakinject, Malcev Demid, OpenCode, empire, Alfie CG (оригинальный TrollInstallerX), rooootdev (lara/DarkSword) и opa334 (Dopamine). Анимация лога и подход к пресетам вдохновлены Dopamine.
