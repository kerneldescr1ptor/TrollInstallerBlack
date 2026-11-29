#import "TIDInstaller.h"
#import "TIDDevice.h"
#import "TIDLogger.h"
#import "TIDRecovery.h"
#import "TIDUnarchive.h"
#import "LaraBridge.h"
#import "run.h"

#include <sys/stat.h>
#include <unistd.h>

static NSString *const kTmpRoot = @"/private/preboot/tmp";
static NSString *const kTrollStoreTar = @"TrollStore.tar";
static NSString *const kHelperName = @"TrollStore Helper";

@interface TIDInstaller ()
@property (nonatomic, strong) TIDDevice *device;
@property (nonatomic, copy) void (^completion)(BOOL);
@end

@implementation TIDInstaller

- (void)startInstallWithCompletion:(void (^)(BOOL))completion
{
	self.completion = completion;
	self.device = [TIDDevice currentDevice];

	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
		BOOL success = [self performInstall];
		NSString *trimmed = [[[TIDLogger sharedLogger] text] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
		NSString *lastLine = [[trimmed componentsSeparatedByString:@"\n"] lastObject] ?: @"unknown";
		if (success) {
			[[TIDRecovery shared] markSuccess];
		} else {
			[[TIDRecovery shared] setError:lastLine];
		}
		// Send the complete log to the local autofix bridge before returning.
		[[TIDLogger sharedLogger] flush];
		dispatch_async(dispatch_get_main_queue(), ^{
			if (self.completion) self.completion(success);
		});
	});
}

- (void)log:(NSString *)message
{
	[[TIDLogger sharedLogger] log:message];
}

- (BOOL)performInstall
{
	TIDDevice *device = self.device;
	if (!device.isSupported) {
		[self log:@"This iOS version is outside the 14.0 - 17.3.1 support window"];
		return NO;
	}

	[self log:[NSString stringWithFormat:@"Device: %@ on iOS %@", device.modelIdentifier, device.systemVersion]];
	[self log:@"TrollInstallerDark | made by Tweakinject and by Malcev Demid with Reverse engeenering and OpenCode"];
	// Make sure the bridge has something even if the exploit reboots the phone.
	[[TIDLogger sharedLogger] flushSync];

	if (!device.supportsLaraDarkSword) {
		[self log:@"The TheosWin build only contains the DarkSword backend from lara (iOS 17.0 - 17.3.1)."];
		[self log:@"For iOS 14.0 - 16.6.1 use the original kfd/landa backend in the Xcode project."];
		return NO;
	}

	if (!TIDRunLaraDarkSword()) return NO;
	if (!TIDRunPacSetup()) return NO;
	if (!TIDRunSandboxBypass()) return NO;
	[[TIDLogger sharedLogger] flushSync];
	[self log:@"[stage] install-start"];
	[[TIDRecovery shared] setStage:@"install-start" detail:nil];

	NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	NSString *bundledTar = [[NSBundle mainBundle] pathForResource:@"TrollStore" ofType:@"tar"];
	NSString *tarPath = [[documents stringByAppendingPathComponent:kTrollStoreTar] stringByResolvingSymlinksInPath];
	if (![[NSFileManager defaultManager] fileExistsAtPath:tarPath]) tarPath = bundledTar;
	if (!tarPath) {
		[self log:@"TrollStore.tar not found"];
		return NO;
	}

	NSString *extractPath = [kTmpRoot stringByAppendingPathComponent:@"TrollStore"];
	[[NSFileManager defaultManager] createDirectoryAtPath:kTmpRoot withIntermediateDirectories:YES attributes:nil error:nil];
	[self log:@"[stage] extract-trollstore"];
	[[TIDRecovery shared] setStage:@"extract-trollstore" detail:nil];
	[self log:@"Extracting TrollStore.tar"];
	if (TIDUnarchive(tarPath, extractPath) != 0) {
		[self log:@"Failed to extract TrollStore.tar"];
		return NO;
	}

	NSString *appPath = [extractPath stringByAppendingPathComponent:@"TrollStore.app"];
	NSString *rootHelper = [appPath stringByAppendingPathComponent:@"trollstorehelper"];
	NSString *persistenceHelper = [appPath stringByAppendingPathComponent:@"PersistenceHelper"];

	// The requested rename: the helper file used by the Tips app is called
	// "TrollStore Helper" instead of "trollstorehelper".
	NSString *renamedHelper = [kTmpRoot stringByAppendingPathComponent:kHelperName];
	NSString *sourceHelper = [[NSFileManager defaultManager] fileExistsAtPath:persistenceHelper] ? persistenceHelper : rootHelper;
	if (![self copyHelper:sourceHelper to:renamedHelper]) return NO;
	if (![self installHelperIntoTipsApp:renamedHelper]) return NO;
	[self log:@"[stage] tips-helper-installed"];
	[[TIDRecovery shared] setStage:@"tips-helper-installed" detail:nil];

	[self log:@"[stage] helper-exec-start"];
	[[TIDRecovery shared] setStage:@"helper-exec-start" detail:nil];
	[[TIDLogger sharedLogger] flushSync];
	[self log:@"Installing TrollStore immediately after privilege escalation"];
	NSString *output = nil;
	int rc = run_binary(renamedHelper, @[@"install-trollstore", tarPath], &output);
	if (output.length > 0) [self log:output];
	if (rc != 0) {
		[self log:[NSString stringWithFormat:@"trollstorehelper failed with code %d", rc]];
		return NO;
	}

	[self log:@"Successfully installed TrollStore. Tips is now TrollStore Helper."];
	return YES;
}

- (BOOL)copyHelper:(NSString *)source to:(NSString *)destination
{
	NSFileManager *fm = [NSFileManager defaultManager];
	if (![fm fileExistsAtPath:source]) {
		[self log:[NSString stringWithFormat:@"Helper executable missing: %@", source]];
		return NO;
	}
	[[NSFileManager defaultManager] removeItemAtPath:destination error:nil];
	NSError *error = nil;
	if (![fm copyItemAtPath:source toPath:destination error:&error]) {
		[self log:[NSString stringWithFormat:@"Failed to copy helper: %@", error.localizedDescription]];
		return NO;
	}
	chmod(destination.UTF8String, 0755);
	chown(destination.UTF8String, 0, 0);
	[self log:[NSString stringWithFormat:@"Helper prepared as %@", destination]];
	return YES;
}

- (nullable NSString *)findTipsApp
{
	NSFileManager *fm = [NSFileManager defaultManager];
	NSArray<NSString *> *candidates = @[
		@"/Applications/Tips.app",
		@"/System/Applications/Tips.app",
		@"/System/Library/CoreServices/Tips.app",
		@"/var/containers/Bundle/Application"
	];
	for (NSString *candidate in candidates) {
		BOOL isDirectory = NO;
		if ([fm fileExistsAtPath:candidate isDirectory:&isDirectory]) {
			if ([candidate hasSuffix:@"Tips.app"]) return candidate;
			NSArray<NSString *> *subpaths = [fm contentsOfDirectoryAtPath:candidate error:nil];
			for (NSString *sub in subpaths) {
				NSString *app = [candidate stringByAppendingPathComponent:[sub stringByAppendingPathComponent:@"Tips.app"]];
				if ([fm fileExistsAtPath:app]) return app;
			}
		}
	}
	return nil;
}

- (BOOL)installHelperIntoTipsApp:(NSString *)helperPath
{
	NSString *tipsApp = [self findTipsApp];
	if (!tipsApp) {
		[self log:@"Tips.app (Советы) was not found on this device"];
		return NO;
	}

	NSString *executable = [tipsApp stringByAppendingPathComponent:@"Tips"];
	NSString *backup = [tipsApp stringByAppendingPathComponent:@"Tips.original"];
	NSFileManager *fm = [NSFileManager defaultManager];

	if (![fm fileExistsAtPath:executable] && ![fm fileExistsAtPath:backup]) {
		[self log:@"Tips executable not found"];
		return NO;
	}

	if ([fm fileExistsAtPath:executable] && ![fm fileExistsAtPath:backup]) {
		if (![fm moveItemAtPath:executable toPath:backup error:nil]) {
			[self log:@"Failed to back up the original Tips executable"];
			return NO;
		}
	}
	[fm removeItemAtPath:executable error:nil];
	if (![fm copyItemAtPath:helperPath toPath:executable error:nil]) {
		[self log:@"Failed to install TrollStore Helper into Tips.app"];
		return NO;
	}
	chmod(executable.UTF8String, 0755);
	chown(executable.UTF8String, 0, 0);

	NSString *infoPath = [tipsApp stringByAppendingPathComponent:@"Info.plist"];
	NSMutableDictionary *info = [NSMutableDictionary dictionaryWithContentsOfFile:infoPath];
	if (info) {
		info[@"CFBundleDisplayName"] = kHelperName;
		info[@"CFBundleExecutable"] = @"Tips";
		[info writeToFile:infoPath atomically:YES];
	}

	[self log:[NSString stringWithFormat:@"%@ now launches %@", tipsApp, kHelperName]];
	return YES;
}

@end
