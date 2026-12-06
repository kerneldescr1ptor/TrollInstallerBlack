#import "TIDSettings.h"

NSString * const TIDSettingWriteModeKey = @"TID.writeMode";
NSString * const TIDSettingCustomStartKey = @"TID.customStart";
NSString * const TIDSettingCustomBytesKey = @"TID.customBytes";
NSString * const TIDSettingDopamineCompatKey = @"TID.dopamineCompat";
NSString * const TIDSettingPatchAuditTokenKey = @"TID.patchAuditToken";
NSString * const TIDSettingThemeKey = @"TID.theme";
NSString * const TIDSettingAccentHueKey = @"TID.accentHue";
NSString * const TIDSettingAppearanceModeKey = @"TID.appearanceMode";
NSString * const TIDSandboxBypassModeKey = @"TID.sandboxBypassMode";

NSString * const TIDSettingProcROOffsetKey = @"TID.offset.proc.proc_ro";
NSString * const TIDSettingProcPIDOffsetKey = @"TID.offset.proc.pid";
NSString * const TIDSettingProcFlagOffsetKey = @"TID.offset.proc.flag";
NSString * const TIDSettingProcROUcredOffsetKey = @"TID.offset.proc_ro.ucred";
NSString * const TIDSettingUcredLabelOffsetKey = @"TID.offset.ucred.label";
NSString * const TIDSettingUcredUIDOffsetKey = @"TID.offset.ucred.uid";
NSString * const TIDSettingUcredRUIDOffsetKey = @"TID.offset.ucred.ruid";
NSString * const TIDSettingUcredSVUIDOffsetKey = @"TID.offset.ucred.svuid";
NSString * const TIDSettingUcredGroupsOffsetKey = @"TID.offset.ucred.groups";
NSString * const TIDSettingUcredRGIDOffsetKey = @"TID.offset.ucred.rgid";
NSString * const TIDSettingUcredSVGIDOffsetKey = @"TID.offset.ucred.svgid";
NSString * const TIDSettingLabelSlotOffsetKey = @"TID.offset.label.sandbox_slot";
NSString * const TIDSettingProcSVUIDOffsetKey = @"TID.offset.proc.svuid";
NSString * const TIDSettingProcSVGIDOffsetKey = @"TID.offset.proc.svgid";
NSString * const TIDSettingTaskTokensOffsetKey = @"TID.offset.proc_ro.task_tokens";
NSString * const TIDSettingAuditTokenOffsetKey = @"TID.offset.task_token_ro.audit_token";
NSString * const TIDSettingKernelCacheOffsetsKey = @"TID.kernelCacheOffsets";
NSString * const TIDSettingKernelVersionKey = @"TID.kernelVersion";

static NSString * const TIDDefaultThemeIdentifier = @"default";
static CGFloat const TIDDefaultAccentHue = 0.38f;
static TIDAppearanceMode const TIDDefaultAppearanceMode = TIDAppearanceModeDark;

static NSDictionary<NSString *, NSNumber *> *TIDDefaultOffsets(void)
{
    // iOS 17.0 - 17.3.1 uses the Dopamine iOS 16+/17 offset table.
    return @{
        TIDSettingProcROOffsetKey: @(0x18),
        TIDSettingProcPIDOffsetKey: @(0x60),
        TIDSettingProcFlagOffsetKey: @(0x454),
        TIDSettingProcROUcredOffsetKey: @(0x20),
        TIDSettingUcredLabelOffsetKey: @(0x78),
        TIDSettingUcredUIDOffsetKey: @(0x18),
        TIDSettingUcredRUIDOffsetKey: @(0x1C),
        TIDSettingUcredSVUIDOffsetKey: @(0x20),
        TIDSettingUcredGroupsOffsetKey: @(0x28),
        TIDSettingUcredRGIDOffsetKey: @(0x68),
        TIDSettingUcredSVGIDOffsetKey: @(0x6C),
        TIDSettingLabelSlotOffsetKey: @(0x10),
        TIDSettingProcSVUIDOffsetKey: @(0x3C),
        TIDSettingProcSVGIDOffsetKey: @(0x40),
        TIDSettingTaskTokensOffsetKey: @(0x40),
        TIDSettingAuditTokenOffsetKey: @(0x08)
    };
}

@interface TIDSettings ()
@property (nonatomic, strong) NSUserDefaults *defaults;
@end

@implementation TIDSettings

+ (instancetype)shared
{
    static TIDSettings *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[self alloc] init];
    });
    return shared;
}

+ (NSString *)kernelCachePath
{
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,
                                                        NSUserDomainMask,
                                                        YES).firstObject;
    return [docs stringByAppendingPathComponent:@"kernelcache"];
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        _defaults = [NSUserDefaults standardUserDefaults];
        [self installDefaultsIfNeeded];
    }
    return self;
}

- (void)installDefaultsIfNeeded
{
    [TIDDefaultOffsets() enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSNumber *value, BOOL *stop) {
        if ([self.defaults objectForKey:key] == nil) {
            [self.defaults setInteger:value.unsignedIntegerValue forKey:key];
        }
    }];
    if ([self.defaults objectForKey:TIDSettingWriteModeKey] == nil) {
        [self.defaults setInteger:TIDUcredWriteModeDopamine forKey:TIDSettingWriteModeKey];
    }
    if ([self.defaults objectForKey:TIDSettingCustomStartKey] == nil) {
        [self.defaults setInteger:0x18 forKey:TIDSettingCustomStartKey];
    }
    if ([self.defaults objectForKey:TIDSettingCustomBytesKey] == nil) {
        [self.defaults setInteger:32 forKey:TIDSettingCustomBytesKey];
    }
    if ([self.defaults objectForKey:TIDSettingDopamineCompatKey] == nil) {
        [self.defaults setBool:YES forKey:TIDSettingDopamineCompatKey];
    }
    if ([self.defaults objectForKey:TIDSettingPatchAuditTokenKey] == nil) {
        [self.defaults setBool:NO forKey:TIDSettingPatchAuditTokenKey];
    }
    if ([self.defaults objectForKey:TIDSandboxBypassModeKey] == nil) {
        [self.defaults setInteger:TIDSandboxBypassModeAuto forKey:TIDSandboxBypassModeKey];
    }
    if ([self.defaults objectForKey:TIDSettingThemeKey] == nil) {
        [self.defaults setObject:TIDDefaultThemeIdentifier forKey:TIDSettingThemeKey];
    }
    if ([self.defaults objectForKey:TIDSettingAccentHueKey] == nil) {
        [self.defaults setFloat:TIDDefaultAccentHue forKey:TIDSettingAccentHueKey];
    }
    if ([self.defaults objectForKey:TIDSettingAppearanceModeKey] == nil) {
        [self.defaults setInteger:TIDDefaultAppearanceMode forKey:TIDSettingAppearanceModeKey];
    }
    if ([self.defaults objectForKey:TIDSettingKernelCacheOffsetsKey] == nil) {
        [self.defaults setBool:NO forKey:TIDSettingKernelCacheOffsetsKey];
    }
    [self.defaults synchronize];
}

- (uint32_t)offsetForKey:(NSString *)key default:(uint32_t)defaultValue
{
    if ([self.defaults objectForKey:key] == nil) return defaultValue;
    return (uint32_t)[self.defaults integerForKey:key];
}

- (void)setOffset:(uint32_t)value forKey:(NSString *)key
{
    [self.defaults setInteger:(NSInteger)value forKey:key];
    [self.defaults synchronize];
}

- (BOOL)boolForKey:(NSString *)key default:(BOOL)defaultValue
{
    if ([self.defaults objectForKey:key] == nil) return defaultValue;
    return [self.defaults boolForKey:key];
}

- (void)setBool:(BOOL)value forKey:(NSString *)key
{
    [self.defaults setBool:value forKey:key];
    [self.defaults synchronize];
}

- (TIDUcredWriteMode)writeMode
{
    NSInteger raw = [self.defaults integerForKey:TIDSettingWriteModeKey];
    if (raw < TIDUcredWriteModeDopamine || raw > TIDUcredWriteModeCustom) {
        return TIDUcredWriteModeDopamine;
    }
    return (TIDUcredWriteMode)raw;
}

- (void)setWriteMode:(TIDUcredWriteMode)writeMode
{
    [self.defaults setInteger:writeMode forKey:TIDSettingWriteModeKey];
    [self.defaults synchronize];
}

- (uint32_t)customStart
{
    uint32_t value = (uint32_t)[self.defaults integerForKey:TIDSettingCustomStartKey];
    return value >= 0x18 && value <= 0x77 ? value : 0x18;
}

- (void)setCustomStart:(uint32_t)customStart
{
    [self.defaults setInteger:(NSInteger)customStart forKey:TIDSettingCustomStartKey];
    [self.defaults synchronize];
}

- (uint32_t)customBytes
{
    uint32_t value = (uint32_t)[self.defaults integerForKey:TIDSettingCustomBytesKey];
    if (value < 4) return 4;
    if (value > 32) return 32;
    return value;
}

- (void)setCustomBytes:(uint32_t)customBytes
{
    [self.defaults setInteger:(NSInteger)customBytes forKey:TIDSettingCustomBytesKey];
    [self.defaults synchronize];
}

- (BOOL)dopamineCompat
{
    return [self boolForKey:TIDSettingDopamineCompatKey default:YES];
}

- (void)setDopamineCompat:(BOOL)dopamineCompat
{
    [self setBool:dopamineCompat forKey:TIDSettingDopamineCompatKey];
}

- (BOOL)patchAuditToken
{
    return [self boolForKey:TIDSettingPatchAuditTokenKey default:NO];
}

- (void)setPatchAuditToken:(BOOL)patchAuditToken
{
    [self setBool:patchAuditToken forKey:TIDSettingPatchAuditTokenKey];
}

- (TIDSandboxBypassMode)sandboxBypassMode
{
    NSInteger raw = [self.defaults integerForKey:TIDSandboxBypassModeKey];
    if (raw < TIDSandboxBypassModeAuto || raw > TIDSandboxBypassModeExtensionChain) {
        return TIDSandboxBypassModeAuto;
    }
    return (TIDSandboxBypassMode)raw;
}

- (void)setSandboxBypassMode:(TIDSandboxBypassMode)sandboxBypassMode
{
    TIDSandboxBypassMode value = sandboxBypassMode;
    if (value < TIDSandboxBypassModeAuto || value > TIDSandboxBypassModeExtensionChain) {
        value = TIDSandboxBypassModeAuto;
    }
    [self.defaults setInteger:value forKey:TIDSandboxBypassModeKey];
    [self.defaults synchronize];
}

- (NSString *)themeIdentifier
{
    NSString *value = [self.defaults stringForKey:TIDSettingThemeKey];
    return value.length ? value : TIDDefaultThemeIdentifier;
}

- (void)setThemeIdentifier:(NSString *)themeIdentifier
{
    [self.defaults setObject:(themeIdentifier.length ? themeIdentifier : TIDDefaultThemeIdentifier)
                      forKey:TIDSettingThemeKey];
    [self.defaults synchronize];
}

- (CGFloat)accentHue
{
    if ([self.defaults objectForKey:TIDSettingAccentHueKey] == nil) return TIDDefaultAccentHue;
    CGFloat value = [self.defaults floatForKey:TIDSettingAccentHueKey];
    if (value < 0.0f || value >= 1.0f) return TIDDefaultAccentHue;
    return value;
}

- (void)setAccentHue:(CGFloat)accentHue
{
    CGFloat value = accentHue;
    if (value < 0.0f) value = 0.0f;
    if (value >= 1.0f) value = 0.999f;
    [self.defaults setFloat:value forKey:TIDSettingAccentHueKey];
    [self.defaults synchronize];
}

- (TIDAppearanceMode)appearanceMode
{
    NSInteger raw = [self.defaults integerForKey:TIDSettingAppearanceModeKey];
    return raw == TIDAppearanceModeLight ? TIDAppearanceModeLight : TIDAppearanceModeDark;
}

- (void)setAppearanceMode:(TIDAppearanceMode)appearanceMode
{
    TIDAppearanceMode value = (appearanceMode == TIDAppearanceModeLight) ? TIDAppearanceModeLight : TIDAppearanceModeDark;
    [self.defaults setInteger:value forKey:TIDSettingAppearanceModeKey];
    [self.defaults synchronize];
}

- (BOOL)kernelCacheOffsets
{
    return [self boolForKey:TIDSettingKernelCacheOffsetsKey default:NO];
}

- (void)setKernelCacheOffsets:(BOOL)kernelCacheOffsets
{
    [self setBool:kernelCacheOffsets forKey:TIDSettingKernelCacheOffsetsKey];
}

- (NSString *)kernelVersion
{
    return [self.defaults stringForKey:TIDSettingKernelVersionKey];
}

- (void)setKernelVersion:(NSString *)kernelVersion
{
    if (kernelVersion.length) {
        [self.defaults setObject:kernelVersion forKey:TIDSettingKernelVersionKey];
    } else {
        [self.defaults removeObjectForKey:TIDSettingKernelVersionKey];
    }
    [self.defaults synchronize];
}

- (NSString *)logDescription
{
    NSString *mode = @"dopamine";
    if (self.writeMode == TIDUcredWriteModeBlock32) mode = @"block32";
    if (self.writeMode == TIDUcredWriteModeCustom) mode = @"custom";
    NSString *appearance = self.appearanceMode == TIDAppearanceModeLight ? @"light" : @"dark";
    NSString *sbx = @"auto";
    if (self.sandboxBypassMode == TIDSandboxBypassModeLabelSlot) sbx = @"label-slot";
    if (self.sandboxBypassMode == TIDSandboxBypassModeLabelSlotBoth) sbx = @"label-both";
    if (self.sandboxBypassMode == TIDSandboxBypassModeExtensionChain) sbx = @"ext-chain";
    return [NSString stringWithFormat:
            @"mode=%@ start=0x%x bytes=%u dopamineCompat=%d auditToken=%d sbx=%@ kernelOffsets=%d appearance=%@ theme=%@ hue=%.3f procRO=0x%x ucred=0x%x uid=0x%x labelSlot=0x%x procSVUID=0x%x",
            mode, self.customStart, self.customBytes,
            self.dopamineCompat ? 1 : 0, self.patchAuditToken ? 1 : 0, sbx,
            self.kernelCacheOffsets ? 1 : 0, appearance, self.themeIdentifier, (double)self.accentHue,
            [self offsetForKey:TIDSettingProcROOffsetKey default:0x18],
            [self offsetForKey:TIDSettingProcROUcredOffsetKey default:0x20],
            [self offsetForKey:TIDSettingUcredUIDOffsetKey default:0x18],
            [self offsetForKey:TIDSettingLabelSlotOffsetKey default:0x10],
            [self offsetForKey:TIDSettingProcSVUIDOffsetKey default:0x3C]];
}

- (void)save
{
    [self.defaults synchronize];
}

- (void)reset
{
    NSArray *keys = @[
        TIDSettingWriteModeKey, TIDSettingCustomStartKey, TIDSettingCustomBytesKey,
        TIDSettingDopamineCompatKey, TIDSettingPatchAuditTokenKey, TIDSandboxBypassModeKey,
        TIDSettingThemeKey, TIDSettingAccentHueKey, TIDSettingAppearanceModeKey,
        TIDSettingKernelCacheOffsetsKey, TIDSettingKernelVersionKey
    ];
    for (NSString *key in keys) [self.defaults removeObjectForKey:key];
    for (NSString *key in TIDDefaultOffsets()) [self.defaults removeObjectForKey:key];
    [self installDefaultsIfNeeded];
}

@end
