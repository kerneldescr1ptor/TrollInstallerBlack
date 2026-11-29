#import "TIDDevice.h"
#import <UIKit/UIDevice.h>
#include <sys/sysctl.h>
#include <mach/machine.h>

@implementation TIDDevice

+ (instancetype)currentDevice
{
	return [[self alloc] init];
}

- (instancetype)init
{
	self = [super init];
	if (!self) return nil;

	_systemVersion = [UIDevice currentDevice].systemVersion;
	NSArray<NSString *> *parts = [_systemVersion componentsSeparatedByString:@"."];
	_major = parts.count > 0 ? parts[0].integerValue : 0;
	_minor = parts.count > 1 ? parts[1].integerValue : 0;
	_patch = parts.count > 2 ? parts[2].integerValue : 0;

	int32_t subtype = 0;
	size_t len = sizeof(subtype);
	sysctlbyname("hw.cpusubtype", &subtype, &len, NULL, 0);
	_arm64e = (subtype == CPU_SUBTYPE_ARM64E);

	// The only functional range in this TheosWin port: DarkSword covers 17.0 - 17.3.1.
	_isSupported = [self atLeastMajor:17 minor:0 patch:0] && !([self atLeastMajor:17 minor:3 patch:2]);
	_supportsLaraDarkSword = [self atLeastMajor:17 minor:0 patch:0] && !([self atLeastMajor:17 minor:3 patch:2]);

	// model identifier is resolved lazily in -modelIdentifier
	return self;
}

- (BOOL)atLeastMajor:(NSInteger)major minor:(NSInteger)minor patch:(NSInteger)patch
{
	if (_major != major) return _major > major;
	if (_minor != minor) return _minor > minor;
	return _patch >= patch;
}

- (NSString *)modelIdentifier
{
	size_t len = 0;
	sysctlbyname("hw.model", NULL, &len, NULL, 0);
	char *model = calloc(len + 1, 1);
	if (!model) return @"Unknown";
	sysctlbyname("hw.model", model, &len, NULL, 0);
	NSString *result = [NSString stringWithUTF8String:model] ?: @"Unknown";
	free(model);
	return result;
}

@end
