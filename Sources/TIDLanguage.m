#import "TIDLanguage.h"

static NSString *const kTIDLanguageDefaultsKey = @"TIDLanguageIdentifier";

@implementation TIDLanguageManager

+ (instancetype)shared
{
    static TIDLanguageManager *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[self alloc] init];
    });
    return shared;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        NSInteger saved = [[NSUserDefaults standardUserDefaults] integerForKey:kTIDLanguageDefaultsKey];
        _language = (saved == TIDLanguageIdentifierRussian) ? TIDLanguageIdentifierRussian : TIDLanguageIdentifierEnglish;
    }
    return self;
}

- (NSDictionary<NSString *, NSString *> *)englishStrings
{
    static NSDictionary *strings = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        strings = @{
            @"title": @"TrollInstallerBlack",
            @"subtitle": @"TrollStore installer for iOS 17.0-17.3.1",
            @"madeBy": @"made by Tweakinject and by Malcev Demid with Reverse engeenering and OpenCode",
            @"empire": @"by empire",
            @"empireCredit": @"empire took part and actively helped throughout this work.",
            @"remadeBy": @"remade by Twealinject and Empire",
            @"testedOn": @"Tested on iPhone 15 Pro with iOS 17.1.1\nTested on iPhone 14 Pro Max with iOS 17.2.1",
            @"supported": @"iOS 17.0 - 17.3.1",
            @"darkSword": @"DarkSword (lara): iOS 17.0 - 17.3.1",
            @"install": @"Install TrollStore",
            @"unsupported": @"Unsupported",
            @"installing": @"Installing…",
            @"installed": @"Installed — TrollStore Helper",
            @"tryAgain": @"Try again",
            @"credits": @"Credits",
            @"diagnostics": @"Diagnostics",
            @"languageButton": @"Language: English",
            @"languageButtonShort": @"EN",
            @"statusReady": @"Ready",
            @"statusWorking": @"Working",
            @"statusInstalled": @"Installed",
            @"statusFailed": @"Failed",
            @"progressTitle": @"Progress",
            @"progressHint": @"Full log: Diagnostics",
            @"tapToHide": @"(tap to hide)",
            @"rebootStage": @"⚠️ After reboot: last stage — %@",
            @"errorLine": @"Error: %@",
            @"buildLine": @"Build: %@ • %@",
            @"pathLine": @"Path: %@",
            @"errKernelWrite": @"reboot during kernel write",
            @"errKernelRead": @"reboot while reading kernel objects at this stage",
            @"errBeforeWrite": @"reboot before kernel write (preparation stage)",
            @"errAfterPatch": @"reboot after the patch, before TrollStore installation completed",
            @"errGeneric": @"reboot while the app was running",
            @"unknownStage": @"unknown-stage",
            @"diagTitle": @"Diagnostics",
            @"diagMore": @"… %lu more lines in TIDAutoFix.log",
            @"fileLine": @"File: %@",
            @"stageLine": @"Stage: %@",
            @"primaryLine": @"TIDRecovery.json: %@",
            @"backupLine": @"TIDRecovery.json.bak: %@",
            @"logLine": @"TIDAutoFix.log:",
            @"missing": @"<missing>",
            @"unreadable": @"<unreadable>",
            @"creditsTitle": @"Credits",
            @"settings": @"Settings",
            @"settingsTitle": @"Settings",
            @"settingsAppearanceSection": @"Appearance",
            @"settingsAppearanceFooter": @"Choose a dark or light base, then layer an accent preset and hue on top. Every change updates the whole interface instantly.",
            @"appearanceMode": @"Interface mode",
            @"appearanceDark": @"Dark",
            @"appearanceLight": @"Light",
            @"themeDopamine": @"Dopamine",
            @"themeElleKit": @"ElleKit",
            @"themeDeepBlue": @"Deep Blue Sky",
            @"themeBloodSky": @"Blood Sky",
            @"themeDesertDusk": @"Desert Dusk",
            @"themeAccentHue": @"Accent hue",
            @"settingsKernelSection": @"Kernel cache",
            @"settingsKernelFooter": @"Import a matching iOS 17 kernelcache to apply its kernel version and the iOS 17 PE offset table. The file is stored in Documents/kernelcache.",
            @"importKernelCache": @"Import kernel cache",
            @"resolveKernelOffsets": @"Apply offsets from kernel cache",
            @"clearKernelCache": @"Clear kernel cache",
            @"kernelCacheStatus": @"Kernel cache",
            @"kernelCacheMissing": @"No kernel cache imported",
            @"kernelCacheUnknownVersion": @"unknown kernel version",
            @"kernelCacheLoaded": @"%llu bytes, kernel: %@",
            @"kernelCacheInvalid": @"The selected file is not a valid kernelcache.",
            @"kernelCacheImportFailed": @"Could not import the kernel cache.",
            @"kernelCacheResolved": @"iOS 17 PE offsets applied from kernel %@.",
            @"kernelCacheUnsupported": @"Imported kernel %@ is not iOS 17; PE offsets were not changed.",
            @"kernelCacheResolveFailed": @"The kernel cache could not be parsed.",
            @"settingsEscalationSection": @"Privilege escalation",
            @"settingsEscalationFooter": @"Lara DarkSword is the only compiled kernel exploit for iOS 17.0-17.3.1. Choose credential and sandbox bypass modes below. Auto tries label slots and falls back to the experimental extension chain only if needed.",
            @"writeMode": @"Write mode",
            @"writeModeDopamine": @"Dopamine",
            @"writeModeBlocks": @"Blocks",
            @"writeModeCustom": @"Custom",
            @"exploitRow": @"Exploit",
            @"bypassRow": @"Bypass mode",
            @"sandboxRow": @"Sandbox bypass",
            @"exploitTitle": @"Exploit",
            @"exploitOnly": @"Lara DarkSword is the only exploit compiled into this build for iOS 17.0-17.3.1.",
            @"exploitUnavailable": @"Other exploits are not included in this build. badRecovery needs iOS 15/kcall; SPTM/PPL paths are not portable here.",
            @"bypassTitle": @"Choose bypass mode",
            @"bypassCurrent": @"Current: %@",
            @"sandboxTitle": @"Sandbox bypass",
            @"sandboxCurrent": @"Current: %@",
            @"sandboxAuto": @"Auto (recommended)",
            @"sandboxLabelSlot": @"Label slot (configured)",
            @"sandboxLabelBoth": @"Label slots 0x10 + 0x8",
            @"sandboxExtChain": @"Extension chain (experimental)",
            @"dopamineCompat": @"Write proc svuid/svgid",
            @"patchAuditToken": @"Patch audit token",
            @"settingsWindowSection": @"Write window",
            @"settingsWindowFooter": @"Lara always writes 32 physical bytes. The logical byte count controls which fields are zeroed inside that window.",
            @"customStart": @"Custom start (hex)",
            @"writeBytes": @"Logical bytes",
            @"writeWindowNote": @"The physical primitive is always 32 bytes. Only recognized credential fields inside the selected logical window are zeroed; the MAC label and refcount fields are preserved.",
            @"settingsOffsetsSection": @"Offsets (hex)",
            @"settingsOffsetsFooter": @"Defaults are the iOS 17.0-17.3.1 table. Wrong offsets can cause a kernel panic; use only offsets you have verified.",
            @"settingsResetSection": @"Reset",
            @"resetSettings": @"Reset settings to defaults",
            @"resetSettingsConfirm": @"Reset all PE settings to the iOS 17.0-17.3.1 defaults?",
            @"invalidValue": @"Invalid value",
            @"invalidValueMessage": @"Enter a hex offset such as 0x18. Custom start must be 0x18-0x58 and logical bytes 4-32.",
            @"cancel": @"Cancel",
            @"ok": @"OK"
        };
    });
    return strings;
}

- (NSDictionary<NSString *, NSString *> *)russianStrings
{
    static NSDictionary *strings = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        strings = @{
            @"title": @"TrollInstallerBlack",
            @"subtitle": @"Установщик TrollStore для iOS 17.0-17.3.1",
            @"madeBy": @"made by Tweakinject and by Malcev Demid with Reverse engeenering and OpenCode",
            @"empire": @"by empire",
            @"empireCredit": @"empire принял участие и активно помогал на протяжении всей работы.",
            @"remadeBy": @"remade by Twealinject and Empire",
            @"testedOn": @"Проверено на iPhone 15 Pro с iOS 17.1.1\nПроверено на iPhone 14 Pro Max с iOS 17.2.1",
            @"supported": @"iOS 17.0 - 17.3.1",
            @"darkSword": @"DarkSword (lara): iOS 17.0 - 17.3.1",
            @"install": @"Установить TrollStore",
            @"unsupported": @"Не поддерживается",
            @"installing": @"Установка…",
            @"installed": @"Установлено — TrollStore Helper",
            @"tryAgain": @"Повторить",
            @"credits": @"Авторы",
            @"diagnostics": @"Диагностика",
            @"languageButton": @"Язык: Русский",
            @"languageButtonShort": @"RU",
            @"statusReady": @"Готов",
            @"statusWorking": @"Работает",
            @"statusInstalled": @"Установлено",
            @"statusFailed": @"Ошибка",
            @"progressTitle": @"Прогресс",
            @"progressHint": @"Полный лог: Диагностика",
            @"tapToHide": @"(нажми, чтобы скрыть)",
            @"rebootStage": @"⚠️ После перезагрузки: последний этап — %@",
            @"errorLine": @"Ошибка: %@",
            @"buildLine": @"Сборка: %@ • %@",
            @"pathLine": @"Путь: %@",
            @"errKernelWrite": @"ребут во время записи в ядро",
            @"errKernelRead": @"ребут при чтении объектов ядра на этом этапе",
            @"errBeforeWrite": @"ребут до записи в ядро (этап подготовки)",
            @"errAfterPatch": @"ребут после патча, до завершения установки TrollStore",
            @"errGeneric": @"ребут во время работы приложения",
            @"unknownStage": @"unknown-stage",
            @"diagTitle": @"Диагностика",
            @"diagMore": @"… ещё %lu строк в TIDAutoFix.log",
            @"fileLine": @"Файл: %@",
            @"stageLine": @"Этап: %@",
            @"primaryLine": @"TIDRecovery.json: %@",
            @"backupLine": @"TIDRecovery.json.bak: %@",
            @"logLine": @"TIDAutoFix.log:",
            @"missing": @"<отсутствует>",
            @"unreadable": @"<не удалось прочитать>",
            @"creditsTitle": @"Авторы",
            @"settings": @"Настройки",
            @"settingsTitle": @"Настройки",
            @"settingsAppearanceSection": @"Оформление",
            @"settingsAppearanceFooter": @"Выберите тёмную или светлую основу, затем наложите пресет акцента и оттенок. Изменения сразу обновляют весь интерфейс.",
            @"appearanceMode": @"Режим интерфейса",
            @"appearanceDark": @"Тёмный",
            @"appearanceLight": @"Светлый",
            @"themeDopamine": @"Dopamine",
            @"themeElleKit": @"ElleKit",
            @"themeDeepBlue": @"Deep Blue Sky",
            @"themeBloodSky": @"Blood Sky",
            @"themeDesertDusk": @"Desert Dusk",
            @"themeAccentHue": @"Оттенок акцента",
            @"settingsKernelSection": @"Kernel cache",
            @"settingsKernelFooter": @"Импортируйте подходящий kernelcache iOS 17, чтобы определить версию ядра и применить таблицу офсетов PE. Файл сохраняется в Documents/kernelcache.",
            @"importKernelCache": @"Импортировать kernel cache",
            @"resolveKernelOffsets": @"Применить офсеты из kernel cache",
            @"clearKernelCache": @"Очистить kernel cache",
            @"kernelCacheStatus": @"Kernel cache",
            @"kernelCacheMissing": @"Kernel cache не импортирован",
            @"kernelCacheUnknownVersion": @"неизвестная версия ядра",
            @"kernelCacheLoaded": @"%llu байт, ядро: %@",
            @"kernelCacheInvalid": @"Выбранный файл не является корректным kernelcache.",
            @"kernelCacheImportFailed": @"Не удалось импортировать kernel cache.",
            @"kernelCacheResolved": @"Офсеты PE iOS 17 применены из ядра %@.",
            @"kernelCacheUnsupported": @"Ядро %@ не относится к iOS 17; офсеты PE не изменены.",
            @"kernelCacheResolveFailed": @"Не удалось разобрать kernel cache.",
            @"settingsEscalationSection": @"Повышение привилегий",
            @"settingsEscalationFooter": @"Lara DarkSword — единственный собранный kernel-эксплоит для iOS 17.0-17.3.1. Ниже можно выбрать режимы обхода credential и песочницы. Авто пробует слоты метки и использует экспериментальную extension-цепочку только если нужно.",
            @"writeMode": @"Режим записи",
            @"writeModeDopamine": @"Dopamine",
            @"writeModeBlocks": @"Блоки",
            @"writeModeCustom": @"Свой",
            @"exploitRow": @"Эксплоит",
            @"bypassRow": @"Режим обхода",
            @"sandboxRow": @"Обход песочницы",
            @"exploitTitle": @"Эксплоит",
            @"exploitOnly": @"Lara DarkSword — единственный эксплоит, собранный в этой сборке для iOS 17.0-17.3.1.",
            @"exploitUnavailable": @"Другие эксплоиты в эту сборку не включены. badRecovery требует iOS 15/kcall; пути SPTM/PPL сюда не переносимы.",
            @"bypassTitle": @"Выберите режим обхода",
            @"bypassCurrent": @"Текущий: %@",
            @"sandboxTitle": @"Обход песочницы",
            @"sandboxCurrent": @"Текущий: %@",
            @"sandboxAuto": @"Авто (рекомендуется)",
            @"sandboxLabelSlot": @"Слот метки (настроенный)",
            @"sandboxLabelBoth": @"Слоты метки 0x10 + 0x8",
            @"sandboxExtChain": @"Цепочка extension (эксперимент)",
            @"dopamineCompat": @"Записывать proc svuid/svgid",
            @"patchAuditToken": @"Патчить audit token",
            @"settingsWindowSection": @"Окно записи",
            @"settingsWindowFooter": @"Примитив Lara всегда записывает 32 физических байта. Число логических байт определяет, какие поля обнуляются внутри окна.",
            @"customStart": @"Старт (hex)",
            @"writeBytes": @"Логических байт",
            @"writeWindowNote": @"Физический примитив всегда записывает 32 байта. Внутри выбранного логического окна обнуляются только известные поля ucred; MAC-метка и поля refcount сохраняются.",
            @"settingsOffsetsSection": @"Офсеты (hex)",
            @"settingsOffsetsFooter": @"Значения по умолчанию — таблица iOS 17.0-17.3.1. Неверные офсеты могут вызвать panic ядра; используйте только проверенные значения.",
            @"settingsResetSection": @"Сброс",
            @"resetSettings": @"Сбросить настройки",
            @"resetSettingsConfirm": @"Сбросить все настройки PE к значениям iOS 17.0-17.3.1?",
            @"invalidValue": @"Неверное значение",
            @"invalidValueMessage": @"Введите hex-офсет, например 0x18. Старт должен быть 0x18-0x58, логических байт — 4-32.",
            @"cancel": @"Отмена",
            @"ok": @"OK"
        };
    });
    return strings;
}

- (NSString *)stringForKey:(NSString *)key
{
    NSDictionary *table = (self.language == TIDLanguageIdentifierRussian) ? [self russianStrings] : [self englishStrings];
    NSString *value = table[key];
    if (value.length) return value;
    return [self englishStrings][key] ?: key;
}

- (void)setLanguage:(TIDLanguageIdentifier)language
{
    if (_language == language) return;
    _language = language;
    [[NSUserDefaults standardUserDefaults] setInteger:language forKey:kTIDLanguageDefaultsKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)toggle
{
    [self setLanguage:(self.language == TIDLanguageIdentifierEnglish) ? TIDLanguageIdentifierRussian : TIDLanguageIdentifierEnglish];
}

@end

NSString *TIDLocalized(NSString *key)
{
    return [[TIDLanguageManager shared] stringForKey:key];
}
