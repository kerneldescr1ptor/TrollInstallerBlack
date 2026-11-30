#import "TIDInstaller.h"
#import "TIDDevice.h"
#import "TIDLogger.h"
#import "TIDRecovery.h"
#import "TIDUnarchive.h"
#import "LaraBridge.h"
#import "run.h"

#include <sys/stat.h>
#include <sys/mount.h>
#include <sys/utsname.h>
#include <errno.h>
#include <string.h>
#include <unistd.h>

static NSString *const kTmpRoot = @"/private/preboot/tmp";
static NSString *const kTrollStoreTar = @"TrollStore.tar";
static NSString *const kHelperName = @"TrollStore Helper";

static void TIDLogFileState(NSString *label, NSString *path)
{
	struct stat info;
	if (lstat(path.UTF8String, &info) == 0) {
		[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[fs] %@ %@: mode=%o uid=%u gid=%u size=%lld",
		                              label, path, (unsigned)(info.st_mode & 07777),
		                              (unsigned)info.st_uid, (unsigned)info.st_gid, (long long)info.st_size]];
	} else {
		[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[fs] %@ %@: missing (errno=%d %s)",
		                              label, path, errno, strerror(errno)]];
	}
}

static void TIDLogFreeSpace(NSString *label, NSString *path)
{
	struct statfs fs;
	if (statfs(path.UTF8String, &fs) == 0) {
		long long freeBytes = (long long)fs.f_bavail * (long long)fs.f_bsize;
		long long totalBytes = (long long)fs.f_blocks * (long long)fs.f_bsize;
		[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[fs] %@ %@: free=%lld total=%lld block=%llu",
		                              label, path, freeBytes, totalBytes, (unsigned long long)fs.f_bsize]];
	}
}

static void TIDLogDirectory(NSString *label, NSString *path, NSUInteger limit)
{
	NSArray<NSString *> *items = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:path error:nil];
	[[TIDLogger sharedLogger] log:[NSString stringWithFormat:@"[fs] %@ %@: %lu entries",
	                              label, path, (unsigned long)items.count]];
	NSUInteger count = items.count < limit ? items.count : limit;
	for (NSUInteger i = 0; i < count; i++) {
		TIDLogFileState([NSString stringWithFormat:@"%@[%lu]", label, (unsigned long)i],
		                [path stringByAppendingPathComponent:items[i]]);
	}
}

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

- (BOOL)failWithReason:(NSString *)reason
{
	[self log:reason];
	[[TIDRecovery shared] setError:reason];
	[[TIDLogger sharedLogger] userError:reason];
	return NO;
}

- (BOOL)performInstall
{
	TIDDevice *device = self.device;
	[[TIDLogger sharedLogger] user:@"Preparing installer"];
	if (!device.isSupported) {
		NSString *reason = [NSString stringWithFormat:@"iOS %@ is not supported (need 17.0 - 17.3.1)",
		                    device.systemVersion ?: @"unknown"];
		[self log:reason];
		[[TIDRecovery shared] setError:reason];
		[[TIDLogger sharedLogger] userError:reason];
		return NO;
	}

	[self log:[NSString stringWithFormat:@"Device: %@ on iOS %@", device.modelIdentifier, device.systemVersion]];
	NSDictionary *bundleInfo = [[NSBundle mainBundle] infoDictionary];
	[self log:[NSString stringWithFormat:@"[info] build=SAFE-PE-v11 version=%@ bundle=%@ executable=%@",
	           bundleInfo[@"CFBundleShortVersionString"] ?: @"?",
	           bundleInfo[@"CFBundleIdentifier"] ?: @"?",
	           bundleInfo[@"CFBundleExecutable"] ?: @"?"]];
	struct utsname uts;
	if (uname(&uts) == 0) {
		[self log:[NSString stringWithFormat:@"[info] uname sys=%s node=%s release=%s version=%s machine=%s",
		           uts.sysname, uts.nodename, uts.release, uts.version, uts.machine]];
	}
	[self log:[NSString stringWithFormat:@"[info] pid=%d uid=%d gid=%d", getpid(), getuid(), getgid()]];
	NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	[self log:[NSString stringWithFormat:@"[info] documents=%@", documents]];
	TIDLogFreeSpace(@"documents", documents);
	TIDLogFreeSpace(@"tmp", kTmpRoot);
	[self log:@"[log] compact progress on screen; full diagnostics in Diagnostics and TIDAutoFix.log"];
	[self log:@"TrollInstallerBlack | made by Tweakinject and by Malcev Demid with Reverse engeenering and OpenCode"];
	// Make sure the bridge has something even if the exploit reboots the phone.
	[[TIDLogger sharedLogger] flushSync];

	[[TIDLogger sharedLogger] user:@"Running DarkSword kernel exploit"];
	[self log:@"[phase] DarkSword start"];
	if (!TIDRunLaraDarkSword()) {
		[self log:@"[phase] DarkSword returned NO"];
		return NO;
	}
	[self log:@"[phase] DarkSword returned YES"];
	[[TIDLogger sharedLogger] user:@"Preparing PAC gadgets"];
	[self log:@"[phase] PAC start"];
	if (!TIDRunPacSetup()) {
		[self log:@"[phase] PAC returned NO"];
		return NO;
	}
	[self log:@"[phase] PAC returned YES"];
	[[TIDLogger sharedLogger] user:@"Escaping sandbox (SAFE-PE)"];
	[self log:@"[phase] SAFE-PE start"];
	if (!TIDRunSandboxBypass()) {
		// LaraBridge/PEBypass already wrote the precise reason to the user log.
		[self log:@"[phase] SAFE-PE returned NO"];
		return NO;
	}
	[self log:[NSString stringWithFormat:@"[phase] SAFE-PE returned YES, uid=%d gid=%d", getuid(), getgid()]];
	[[TIDLogger sharedLogger] flushSync];
	[self log:@"[stage] install-start"];
	[[TIDRecovery shared] setStage:@"install-start" detail:nil];

	NSString *bundledTar = [[NSBundle mainBundle] pathForResource:@"TrollStore" ofType:@"tar"];
	NSString *tarPath = [[documents stringByAppendingPathComponent:kTrollStoreTar] stringByResolvingSymlinksInPath];
	if (![[NSFileManager defaultManager] fileExistsAtPath:tarPath]) tarPath = bundledTar;
	if (!tarPath) {
		NSString *reason = @"TrollStore.tar not found in app bundle or Documents";
		[self log:reason];
		[[TIDRecovery shared] setError:reason];
		[[TIDLogger sharedLogger] userError:reason];
		return NO;
	}
	[self log:[NSString stringWithFormat:@"[install] tar=%@ bundled=%@", tarPath, bundledTar ?: @"<none>"]];
	TIDLogFileState(@"tar", tarPath);

	NSString *extractPath = [kTmpRoot stringByAppendingPathComponent:@"TrollStore"];
	[[NSFileManager defaultManager] createDirectoryAtPath:kTmpRoot withIntermediateDirectories:YES attributes:nil error:nil];
	TIDLogFreeSpace(@"tmp-before-extract", kTmpRoot);
	[self log:@"[stage] extract-trollstore"];
	[[TIDRecovery shared] setStage:@"extract-trollstore" detail:nil];
	[[TIDLogger sharedLogger] user:@"Extracting TrollStore"];
	[self log:[NSString stringWithFormat:@"[install] extracting %@ -> %@", tarPath, extractPath]];
	if (TIDUnarchive(tarPath, extractPath) != 0) {
		NSString *reason = [NSString stringWithFormat:@"cannot extract TrollStore.tar at %@", tarPath];
		[self log:reason];
		[[TIDRecovery shared] setError:reason];
		[[TIDLogger sharedLogger] userError:reason];
		return NO;
	}

	NSString *appPath = [extractPath stringByAppendingPathComponent:@"TrollStore.app"];
	NSString *rootHelper = [appPath stringByAppendingPathComponent:@"trollstorehelper"];
	NSString *persistenceHelper = [appPath stringByAppendingPathComponent:@"PersistenceHelper"];
	TIDLogDirectory(@"extracted", extractPath, 30);
	TIDLogFileState(@"TrollStore.app", appPath);
	TIDLogFileState(@"trollstorehelper", rootHelper);
	TIDLogFileState(@"PersistenceHelper", persistenceHelper);

	// The requested rename: the helper file used by the Tips app is called
	// "TrollStore Helper" instead of "trollstorehelper".
	NSString *renamedHelper = [kTmpRoot stringByAppendingPathComponent:kHelperName];
	NSString *sourceHelper = [[NSFileManager defaultManager] fileExistsAtPath:persistenceHelper] ? persistenceHelper : rootHelper;
	[[TIDLogger sharedLogger] user:@"Installing TrollStore Helper into Tips"];
	if (![self copyHelper:sourceHelper to:renamedHelper]) return NO;
	if (![self installHelperIntoTipsApp:renamedHelper]) return NO;
	[self log:@"[stage] tips-helper-installed"];
	[[TIDRecovery shared] setStage:@"tips-helper-installed" detail:nil];

	[self log:@"[stage] helper-exec-start"];
	[[TIDRecovery shared] setStage:@"helper-exec-start" detail:nil];
	TIDLogFileState(@"helper-before-exec", renamedHelper);
	[[TIDLogger sharedLogger] flushSync];
	[[TIDLogger sharedLogger] user:@"Installing TrollStore"];
	[self log:[NSString stringWithFormat:@"[run] %@ install-trollstore %@", renamedHelper, tarPath]];
	NSString *output = nil;
	int rc = run_binary(renamedHelper, @[@"install-trollstore", tarPath], &output);
	[self log:[NSString stringWithFormat:@"[run] helper exit=%d outputBytes=%lu", rc, (unsigned long)output.length]];
	if (output.length > 0) [self log:output];
	if (rc != 0) {
		NSString *reason = [NSString stringWithFormat:@"TrollStore Helper exited with code %d", rc];
		[self log:reason];
		[[TIDRecovery shared] setError:reason];
		[[TIDLogger sharedLogger] userError:reason];
		return NO;
	}
	TIDLogFreeSpace(@"tmp-after-install", kTmpRoot);

	[[TIDLogger sharedLogger] userSuccess:@"TrollStore installed. Tips is now TrollStore Helper."];
	[self log:@"Successfully installed TrollStore. Tips is now TrollStore Helper."];
	return YES;
}

- (BOOL)copyHelper:(NSString *)source to:(NSString *)destination
{
	NSFileManager *fm = [NSFileManager defaultManager];
	TIDLogFileState(@"helper-source", source);
	if (![fm fileExistsAtPath:source]) {
		return [self failWithReason:[NSString stringWithFormat:@"Helper executable missing: %@", source]];
	}
	[[NSFileManager defaultManager] removeItemAtPath:destination error:nil];
	NSError *error = nil;
	if (![fm copyItemAtPath:source toPath:destination error:&error]) {
		return [self failWithReason:[NSString stringWithFormat:@"Failed to copy helper: %@", error.localizedDescription]];
	}
	int chmodResult = chmod(destination.UTF8String, 0755);
	int chownResult = chown(destination.UTF8String, 0, 0);
	[self log:[NSString stringWithFormat:@"[fs] helper chmod=%d chown=%d", chmodResult, chownResult]];
	TIDLogFileState(@"helper-destination", destination);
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
		[self log:[NSString stringWithFormat:@"[tips] probing %@", candidate]];
		BOOL isDirectory = NO;
		if ([fm fileExistsAtPath:candidate isDirectory:&isDirectory]) {
			if ([candidate hasSuffix:@"Tips.app"]) {
				[self log:[NSString stringWithFormat:@"[tips] found %@", candidate]];
				return candidate;
			}
			NSArray<NSString *> *subpaths = [fm contentsOfDirectoryAtPath:candidate error:nil];
			for (NSString *sub in subpaths) {
				NSString *app = [candidate stringByAppendingPathComponent:[sub stringByAppendingPathComponent:@"Tips.app"]];
				if ([fm fileExistsAtPath:app]) {
					[self log:[NSString stringWithFormat:@"[tips] found %@", app]];
					return app;
				}
			}
		}
	}
	return nil;
}

- (BOOL)installHelperIntoTipsApp:(NSString *)helperPath
{
	NSString *tipsApp = [self findTipsApp];
	if (!tipsApp) {
		return [self failWithReason:@"Tips.app (Советы) was not found on this device"];
	}
	[self log:[NSString stringWithFormat:@"[tips] selected %@", tipsApp]];
	TIDLogFileState(@"tips-app", tipsApp);

	NSString *executable = [tipsApp stringByAppendingPathComponent:@"Tips"];
	NSString *backup = [tipsApp stringByAppendingPathComponent:@"Tips.original"];
	NSFileManager *fm = [NSFileManager defaultManager];
	TIDLogFileState(@"tips-executable-before", executable);
	TIDLogFileState(@"tips-backup-before", backup);

	if (![fm fileExistsAtPath:executable] && ![fm fileExistsAtPath:backup]) {
		return [self failWithReason:[NSString stringWithFormat:@"Tips executable not found at %@", executable]];
	}

	if ([fm fileExistsAtPath:executable] && ![fm fileExistsAtPath:backup]) {
		if (![fm moveItemAtPath:executable toPath:backup error:nil]) {
			return [self failWithReason:@"Failed to back up the original Tips executable"];
		}
		[self log:@"[tips] original executable moved to Tips.original"];
	}
	[fm removeItemAtPath:executable error:nil];
	if (![fm copyItemAtPath:helperPath toPath:executable error:nil]) {
		return [self failWithReason:[NSString stringWithFormat:@"Failed to install TrollStore Helper into %@", executable]];
	}
	int chmodResult = chmod(executable.UTF8String, 0755);
	int chownResult = chown(executable.UTF8String, 0, 0);
	[self log:[NSString stringWithFormat:@"[tips] chmod=%d chown=%d", chmodResult, chownResult]];
	TIDLogFileState(@"tips-executable-after", executable);

	NSString *infoPath = [tipsApp stringByAppendingPathComponent:@"Info.plist"];
	NSMutableDictionary *info = [NSMutableDictionary dictionaryWithContentsOfFile:infoPath];
	if (info) {
		[self log:[NSString stringWithFormat:@"[tips] Info.plist before: displayName=%@ executable=%@",
		           info[@"CFBundleDisplayName"] ?: @"<none>", info[@"CFBundleExecutable"] ?: @"<none>"]];
		info[@"CFBundleDisplayName"] = kHelperName;
		info[@"CFBundleExecutable"] = @"Tips";
		BOOL written = [info writeToFile:infoPath atomically:YES];
		[self log:[NSString stringWithFormat:@"[tips] Info.plist write=%d displayName=%@ executable=%@",
		           written, info[@"CFBundleDisplayName"] ?: @"<none>", info[@"CFBundleExecutable"] ?: @"<none>"]];
	} else {
		[self log:@"[tips] Info.plist could not be read"];
	}

	[self log:[NSString stringWithFormat:@"%@ now launches %@", tipsApp, kHelperName]];
	return YES;
}

@end
