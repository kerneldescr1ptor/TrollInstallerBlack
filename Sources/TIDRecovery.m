#import "TIDRecovery.h"
#import "TIDLogger.h"
#import "TIDLanguage.h"
#include "Lara/darksword.h"

static NSString *const kTIDRecoveryBuild = @"SAFE-PE-v10";

// One of these is always shown in the post-reboot banner. If a record is
// missing, corrupt or from another build, we show "unknown-stage" instead of
// silently using a stage that was never reached.
static NSArray<NSString *> *TIDKnownStages(void)
{
	static NSArray<NSString *> *stages = nil;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		stages = @[
			@"install-tapped",
			@"darksword-ok",
			@"pac-ok",
			@"pe-start",
			@"pe-check-version",
			@"pe-check-ready",
			@"pe-check-offsets",
			@"pe-resolve-proc",
			@"pe-read-proc-ro",
			@"pe-read-ucred",
			@"pe-read-label",
			@"pe-read-sandbox-slot",
			@"pe-validated-before-writes",
			@"writing-ucred-block1",
			@"ucred-block1-ok",
			@"writing-ucred-block2",
			@"ucred-block2-ok",
			@"writing-ucred-block3",
			@"ucred-block3-ok",
			@"writing-ucred-block4",
			@"pe-ucred-root-ok",
			@"writing-label-sandbox",
			@"pe-label-cleared",
			@"pe-platformization-skipped",
			@"pe-done-unsandboxed",
			@"pe-success",
			@"install-start",
			@"extract-trollstore",
			@"tips-helper-installed",
			@"helper-exec-start",
			@"install-success"
		];
	});
	return stages;
}

@implementation TIDRecovery

+ (instancetype)shared
{
	static TIDRecovery *shared = nil;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		shared = [[self alloc] init];
	});
	return shared;
}

- (NSString *)path
{
	NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	return [documents stringByAppendingPathComponent:@"TIDRecovery.json"];
}

- (NSMutableDictionary *)load
{
	NSData *data = [NSData dataWithContentsOfFile:[self path]];
	if (!data) return nil;
	NSDictionary *saved = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
	if (![saved isKindOfClass:[NSDictionary class]]) return nil;
	return [saved mutableCopy];
}

- (void)save:(NSDictionary *)record
{
	NSData *data = [NSJSONSerialization dataWithJSONObject:record options:NSJSONWritingPrettyPrinted error:nil];
	if (!data) return;
	// Non-atomic first write: a panic in the middle of a write still leaves a
	// readable prefix with the previous stage in the primary file.
	[data writeToFile:[self path] atomically:NO];
	// Second copy makes the record survive a truncated primary file.
	[data writeToFile:[[self path] stringByAppendingString:@".bak"] atomically:NO];
}

- (void)beginAttempt
{
	NSMutableDictionary *record = [NSMutableDictionary dictionary];
	record[@"attemptID"] = [[NSUUID UUID] UUIDString];
	record[@"build"] = kTIDRecoveryBuild;
	record[@"stage"] = @"install-tapped";
	record[@"stages"] = @[@"install-tapped"];
	record[@"detail"] = @"";
	record[@"error"] = @"";
	record[@"finished"] = @NO;
	record[@"succeeded"] = @NO;
	record[@"timestamp"] = [NSDate date].description;
	[self save:record];
}

- (void)updateWithBlock:(void (^)(NSMutableDictionary *record))block
{
	NSMutableDictionary *record = [self load];
	if (!record) {
		[self beginAttempt];
		record = [self load] ?: [NSMutableDictionary dictionary];
	}
	block(record);
	[self save:record];
}

- (void)setStage:(NSString *)stage detail:(NSString *)detail
{
	if (!stage) return;
	[self updateWithBlock:^(NSMutableDictionary *record) {
		record[@"stage"] = stage;
		NSMutableArray *history = [record[@"stages"] isKindOfClass:[NSArray class]] ? [record[@"stages"] mutableCopy] : [NSMutableArray array];
		if (![history.lastObject isEqualToString:stage]) [history addObject:stage];
		record[@"stages"] = history.copy;
		record[@"detail"] = detail ?: @"";
		record[@"timestamp"] = [NSDate date].description;
		record[@"finished"] = @NO;
	}];
}

- (void)setDetail:(NSString *)detail
{
	[self updateWithBlock:^(NSMutableDictionary *record) {
		record[@"detail"] = detail ?: @"";
		record[@"timestamp"] = [NSDate date].description;
	}];
}

- (void)setError:(NSString *)error
{
	if (!error) return;
	[self updateWithBlock:^(NSMutableDictionary *record) {
		record[@"error"] = error;
		record[@"timestamp"] = [NSDate date].description;
		record[@"finished"] = @NO;
	}];
}

- (void)markSuccess
{
	[self updateWithBlock:^(NSMutableDictionary *record) {
		record[@"stage"] = @"install-success";
		record[@"error"] = @"";
		record[@"finished"] = @YES;
		record[@"succeeded"] = @YES;
		record[@"timestamp"] = [NSDate date].description;
	}];
}

- (void)markFinished
{
	[self updateWithBlock:^(NSMutableDictionary *record) {
		record[@"finished"] = @YES;
		record[@"timestamp"] = [NSDate date].description;
	}];
}

- (NSDictionary *)lastAttempt
{
	NSDictionary *record = [self load];
	if (record) return record;
	return [self loadBackup];
}

- (NSDictionary *)loadBackup
{
	NSData *data = [NSData dataWithContentsOfFile:[[self path] stringByAppendingString:@".bak"]];
	if (!data) return nil;
	NSDictionary *saved = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
	if (![saved isKindOfClass:[NSDictionary class]]) return nil;
	return saved;
}

- (NSDictionary *)unfinishedAttempt
{
	NSDictionary *record = [self lastAttempt];
	if (!record) return nil;
	if ([record[@"finished"] boolValue]) return nil;
	if (![record[@"stage"] length]) return nil;
	return record;
}

- (NSString *)normalizedStage:(NSDictionary *)attempt
{
	NSString *stage = attempt[@"stage"];
	if ([stage length] && [TIDKnownStages() containsObject:stage]) return stage;

	// If the final stage was corrupted by a panic, fall back to the newest
	// stage in the history that is one of our documented variants.
	NSArray *history = attempt[@"stages"];
	if ([history isKindOfClass:[NSArray class]]) {
		for (NSString *candidate in history.reverseObjectEnumerator) {
			if ([candidate isKindOfClass:[NSString class]] && [TIDKnownStages() containsObject:candidate]) {
				return candidate;
			}
		}
	}
	return TIDLocalized(@"unknownStage");
}

- (NSString *)errorTextForStage:(NSString *)stage recordedError:(NSString *)error
{
	if (error.length) return error;
	if ([stage isEqualToString:@"writing-ucred-block1"] ||
	    [stage isEqualToString:@"ucred-block1-ok"] ||
	    [stage isEqualToString:@"writing-ucred-block2"] ||
	    [stage isEqualToString:@"ucred-block2-ok"] ||
	    [stage isEqualToString:@"writing-ucred-block3"] ||
	    [stage isEqualToString:@"ucred-block3-ok"] ||
	    [stage isEqualToString:@"writing-ucred-block4"] ||
	    [stage isEqualToString:@"pe-ucred-root-ok"] ||
	    [stage isEqualToString:@"writing-label-sandbox"] ||
	    [stage isEqualToString:@"pe-label-cleared"] ||
	    [stage isEqualToString:@"pe-validated-before-writes"]) {
		return TIDLocalized(@"errKernelWrite");
	}
	if ([stage isEqualToString:@"pe-check-version"] || [stage isEqualToString:@"pe-check-ready"] ||
	    [stage isEqualToString:@"pe-check-offsets"] ||
	    [stage isEqualToString:@"pe-resolve-proc"] || [stage isEqualToString:@"pe-read-proc-ro"] ||
	    [stage isEqualToString:@"pe-read-ucred"] || [stage isEqualToString:@"pe-read-label"] ||
	    [stage isEqualToString:@"pe-read-sandbox-slot"]) {
		return TIDLocalized(@"errKernelRead");
	}
	if ([stage isEqualToString:@"darksword-ok"] || [stage isEqualToString:@"pac-ok"] || [stage isEqualToString:@"pe-start"]) {
		return TIDLocalized(@"errBeforeWrite");
	}
	if ([stage isEqualToString:@"pe-success"] || [stage isEqualToString:@"install-start"] ||
	    [stage isEqualToString:@"extract-trollstore"] || [stage isEqualToString:@"tips-helper-installed"] ||
	    [stage isEqualToString:@"helper-exec-start"]) {
		return TIDLocalized(@"errAfterPatch");
	}
	return TIDLocalized(@"errGeneric");
}

- (NSString *)summaryForAttempt:(NSDictionary *)attempt
{
	NSString *stage = [self normalizedStage:attempt];
	NSString *detail = attempt[@"detail"] ?: @"";
	NSString *error = [self errorTextForStage:stage recordedError:attempt[@"error"] ?: @""];
	NSString *timestamp = attempt[@"timestamp"] ?: @"unknown";
	NSString *build = attempt[@"build"] ?: @"unknown";
	NSArray *history = attempt[@"stages"];

	NSMutableString *summary = [NSMutableString string];
	[summary appendString:[NSString stringWithFormat:TIDLocalized(@"rebootStage"), stage]];
	if (detail.length) [summary appendFormat:@": %@", detail];
	[summary appendString:@"\n"];
	[summary appendFormat:@"%@\n", [NSString stringWithFormat:TIDLocalized(@"errorLine"), error]];
	if ([history isKindOfClass:[NSArray class]] && history.count) {
		[summary appendFormat:@"%@\n", [NSString stringWithFormat:TIDLocalized(@"pathLine"), [history componentsJoinedByString:@" → "]]];
	}
	[summary appendFormat:TIDLocalized(@"buildLine"), build, timestamp];
	return summary.copy;
}

- (NSString *)rawRecordText
{
	NSString *path = [self path];
	NSDictionary *record = [self lastAttempt];
	NSMutableString *result = [NSMutableString stringWithFormat:TIDLocalized(@"fileLine"), path];
	[result appendString:@"\n"];
	if (record) {
		[result appendFormat:@"%@\n", [NSString stringWithFormat:TIDLocalized(@"stageLine"), [self normalizedStage:record]]];
		NSArray *history = record[@"stages"];
		if ([history isKindOfClass:[NSArray class]]) {
			[result appendFormat:@"%@\n", [NSString stringWithFormat:TIDLocalized(@"pathLine"), [history componentsJoinedByString:@" → "]]];
		}
	}
	NSString *missing = TIDLocalized(@"missing");
	NSString *unreadable = TIDLocalized(@"unreadable");
	NSData *primary = [NSData dataWithContentsOfFile:path];
	NSString *primaryText = primary.length ? ([[NSString alloc] initWithData:primary encoding:NSUTF8StringEncoding] ?: unreadable) : missing;
	[result appendFormat:@"%@\n", [NSString stringWithFormat:TIDLocalized(@"primaryLine"), primaryText]];
	NSString *backupPath = [path stringByAppendingString:@".bak"];
	NSData *backup = [NSData dataWithContentsOfFile:backupPath];
	NSString *backupText = backup.length ? ([[NSString alloc] initWithData:backup encoding:NSUTF8StringEncoding] ?: unreadable) : missing;
	[result appendFormat:@"%@\n", [NSString stringWithFormat:TIDLocalized(@"backupLine"), backupText]];
	NSString *logText = [[TIDLogger sharedLogger] text] ?: missing;
	[result appendFormat:@"%@\n%@", TIDLocalized(@"logLine"), logText];
	return result.copy;
}

@end

static void TIDKernelWriteObserver(uint64_t address, uint64_t size)
{
	NSString *detail = [NSString stringWithFormat:@"kernel write @0x%llX, size %llu",
	                    (unsigned long long)address, (unsigned long long)size];
	[[TIDRecovery shared] setDetail:detail];
	[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[kernel-write] %@", detail]];
}

void TIDInstallKernelWriteObserver(void)
{
	ds_set_kernel_write_observer(TIDKernelWriteObserver);
	ds_set_kernel_write_observer_enabled(true);
}

void TIDRemoveKernelWriteObserver(void)
{
	ds_set_kernel_write_observer_enabled(false);
	ds_set_kernel_write_observer(NULL);
}
