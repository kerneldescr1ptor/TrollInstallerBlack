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
            @"title": @"TrollInstallerDark",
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
            @"title": @"TrollInstallerDark",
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
