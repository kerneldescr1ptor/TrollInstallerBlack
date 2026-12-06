#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, TIDUcredWriteMode) {
    TIDUcredWriteModeDopamine = 0, // minimal proven field writes
    TIDUcredWriteModeBlock32  = 1, // three 32-byte in-object windows
    TIDUcredWriteModeCustom   = 2  // user-selected start + byte count
};

typedef NS_ENUM(NSInteger, TIDAppearanceMode) {
    TIDAppearanceModeDark  = 0,
    TIDAppearanceModeLight = 1
};

typedef NS_ENUM(NSInteger, TIDSandboxBypassMode) {
    TIDSandboxBypassModeAuto          = 0, // label slot(s), then extension-chain fallback
    TIDSandboxBypassModeLabelSlot     = 1, // configured label slot only
    TIDSandboxBypassModeLabelSlotBoth = 2, // try 0x10 and 0x8
    TIDSandboxBypassModeExtensionChain = 3 // Lara sbx_escape() extension chain (experimental)
};

extern NSString * const TIDSettingWriteModeKey;
extern NSString * const TIDSettingCustomStartKey;
extern NSString * const TIDSettingCustomBytesKey;
extern NSString * const TIDSettingDopamineCompatKey;
extern NSString * const TIDSettingPatchAuditTokenKey;
extern NSString * const TIDSettingThemeKey;
extern NSString * const TIDSettingAccentHueKey;
extern NSString * const TIDSettingAppearanceModeKey;
extern NSString * const TIDSandboxBypassModeKey;

extern NSString * const TIDSettingProcROOffsetKey;
extern NSString * const TIDSettingProcPIDOffsetKey;
extern NSString * const TIDSettingProcFlagOffsetKey;
extern NSString * const TIDSettingProcROUcredOffsetKey;
extern NSString * const TIDSettingUcredLabelOffsetKey;
extern NSString * const TIDSettingUcredUIDOffsetKey;
extern NSString * const TIDSettingUcredRUIDOffsetKey;
extern NSString * const TIDSettingUcredSVUIDOffsetKey;
extern NSString * const TIDSettingUcredGroupsOffsetKey;
extern NSString * const TIDSettingUcredRGIDOffsetKey;
extern NSString * const TIDSettingUcredSVGIDOffsetKey;
extern NSString * const TIDSettingLabelSlotOffsetKey;
extern NSString * const TIDSettingProcSVUIDOffsetKey;
extern NSString * const TIDSettingProcSVGIDOffsetKey;
extern NSString * const TIDSettingTaskTokensOffsetKey;
extern NSString * const TIDSettingAuditTokenOffsetKey;
extern NSString * const TIDSettingKernelCacheOffsetsKey;
extern NSString * const TIDSettingKernelVersionKey;

@interface TIDSettings : NSObject
+ (instancetype)shared;
+ (NSString *)kernelCachePath;

@property (nonatomic, assign) TIDUcredWriteMode writeMode;
@property (nonatomic, assign) uint32_t customStart;
@property (nonatomic, assign) uint32_t customBytes;
@property (nonatomic, assign) BOOL dopamineCompat;
@property (nonatomic, assign) BOOL patchAuditToken;
@property (nonatomic, assign) TIDSandboxBypassMode sandboxBypassMode;
@property (nonatomic, copy) NSString *themeIdentifier;
@property (nonatomic, assign) CGFloat accentHue;
@property (nonatomic, assign) TIDAppearanceMode appearanceMode;
@property (nonatomic, assign) BOOL kernelCacheOffsets;
@property (nonatomic, copy, nullable) NSString *kernelVersion;

- (uint32_t)offsetForKey:(NSString *)key default:(uint32_t)defaultValue;
- (void)setOffset:(uint32_t)value forKey:(NSString *)key;
- (BOOL)boolForKey:(NSString *)key default:(BOOL)defaultValue;
- (void)setBool:(BOOL)value forKey:(NSString *)key;
- (NSString *)logDescription;
- (void)save;
- (void)reset;
@end

NS_ASSUME_NONNULL_END
