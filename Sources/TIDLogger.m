#import "TIDLogger.h"
#import <UIKit/UIDevice.h>
#import <mach/mach_time.h>

static NSString *const TIDLoggerDidUpdateNotification = @"TIDLoggerDidUpdateNotification";
NSString * const TIDLoggerDidAppendUserLineNotification = @"TIDLoggerDidAppendUserLineNotification";
NSString * const TIDLoggerUserLineKey = @"TIDLoggerUserLine";
NSString * const TIDLoggerUserLineKindKey = @"TIDLoggerUserLineKind";
NSString * const TIDLoggerDidClearNotification = @"TIDLoggerDidClearNotification";

static uint64_t sLogClockStart = 0;
static double sLogClockSecondsPerTick = 1.0 / 1000000000.0;

static void TIDInitLogClock(void)
{
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		sLogClockStart = mach_absolute_time();
		mach_timebase_info_data_t info;
		if (mach_timebase_info(&info) == KERN_SUCCESS && info.denom != 0) {
			sLogClockSecondsPerTick = (double)info.numer / (double)info.denom / 1000000000.0;
		}
	});
}

double TIDLogElapsedSeconds(void)
{
	TIDInitLogClock();
	return (double)(mach_absolute_time() - sLogClockStart) * sLogClockSecondsPerTick;
}

NSString *TIDLogElapsedString(void)
{
	return [NSString stringWithFormat:@"T+%.3f", TIDLogElapsedSeconds()];
}

@implementation TIDLogger {
	NSMutableString *_buffer;   // full technical log (file, bridge, Diagnostics)
	NSMutableString *_userBuffer; // short progress shown on screen
}

+ (instancetype)sharedLogger
{
	static TIDLogger *shared = nil;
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
		_buffer = [NSMutableString string];
		_userBuffer = [NSMutableString string];
	}
	return self;
}

- (void)log:(NSString *)message
{
	if (message.length == 0) return;
	NSString *line = [NSString stringWithFormat:@"[%@] %@\n", TIDLogElapsedString(), message];
	@synchronized (self) {
		[_buffer appendString:line];
	}
	dispatch_async(dispatch_get_main_queue(), ^{
		[[NSNotificationCenter defaultCenter] postNotificationName:TIDLoggerDidUpdateNotification object:self];
	});
	printf("%s", line.UTF8String);
}

- (void)appendUserLine:(NSString *)line kind:(NSString *)kind detail:(NSString *)detail
{
	@synchronized (self) {
		[_userBuffer appendFormat:@"%@\n", line];
	}
	[self log:detail];

	// The animated Dopamine-style log view consumes one line at a time.
	// Technical log consumers keep using TIDLoggerDidUpdateNotification.
	dispatch_async(dispatch_get_main_queue(), ^{
		[[NSNotificationCenter defaultCenter]
			postNotificationName:TIDLoggerDidAppendUserLineNotification
			object:self
			userInfo:@{TIDLoggerUserLineKey: line,
			           TIDLoggerUserLineKindKey: kind ?: @"progress"}];
	});
}

- (void)user:(NSString *)message
{
	if (message.length == 0) return;
	[self appendUserLine:[NSString stringWithFormat:@"[*] %@", message]
				    kind:@"progress"
				  detail:[NSString stringWithFormat:@"[user] %@", message]];
}

- (void)userSuccess:(NSString *)message
{
	if (message.length == 0) return;
	[self appendUserLine:[NSString stringWithFormat:@"[+] %@", message]
				    kind:@"success"
				  detail:[NSString stringWithFormat:@"[user-success] %@", message]];
}

- (void)userError:(NSString *)message
{
	if (message.length == 0) return;
	[self appendUserLine:[NSString stringWithFormat:@"[!] %@", message]
				    kind:@"error"
				  detail:[NSString stringWithFormat:@"[user-error] %@", message]];
}

- (NSString *)userText
{
	@synchronized (self) {
		return [_userBuffer copy];
	}
}

- (void)clear
{
	@synchronized (self) {
		[_buffer setString:@""];
		[_userBuffer setString:@""];
	}
	dispatch_async(dispatch_get_main_queue(), ^{
		[[NSNotificationCenter defaultCenter] postNotificationName:TIDLoggerDidUpdateNotification object:self];
		[[NSNotificationCenter defaultCenter] postNotificationName:TIDLoggerDidClearNotification object:self];
	});
}

- (NSString *)text
{
	@synchronized (self) {
		return [_buffer copy];
	}
}

- (void)writeTextToDisk:(NSString *)text
{
	NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	NSString *path = [documents stringByAppendingPathComponent:@"TIDAutoFix.log"];
	[text writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
	printf("[autofix] log written to %s\n", path.UTF8String);
}

- (NSData *)payloadForText:(NSString *)text
{
	NSMutableDictionary *payload = [NSMutableDictionary dictionary];
	payload[@"source"] = @"TrollInstallerBlack";
	payload[@"device"] = [UIDevice currentDevice].model ?: @"iOS";
	payload[@"systemVersion"] = [UIDevice currentDevice].systemVersion ?: @"unknown";
	payload[@"log"] = text;
	return [NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];
}

- (NSArray<NSString *> *)endpoints
{
	return @[
		@"http://172.20.10.4:8787/log",   // USB tether
		@"http://192.168.100.15:8787/log" // Wi-Fi
	];
}

- (NSMutableURLRequest *)requestForEndpoint:(NSString *)endpoint body:(NSData *)body
{
	NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:endpoint]
	                                                        cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
	                                                    timeoutInterval:3.0];
	[request setHTTPMethod:@"POST"];
	[request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
	[request setHTTPBody:body];
	return request;
}

- (void)flush
{
	NSString *text = [self text];
	if (text.length == 0) return;
	[self writeTextToDisk:text];
	NSData *body = [self payloadForText:text];
	if (!body) return;

	for (NSString *endpoint in [self endpoints]) {
		[[[NSURLSession sharedSession] dataTaskWithRequest:[self requestForEndpoint:endpoint body:body]
		                                 completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
			if (error) {
				printf("[autofix] upload to %s failed: %s\n", endpoint.UTF8String, error.localizedDescription.UTF8String);
			} else {
				printf("[autofix] upload to %s ok\n", endpoint.UTF8String);
			}
		}] resume];
	}
}

- (void)flushSync
{
	NSString *text = [self text];
	if (text.length == 0) return;
	[self writeTextToDisk:text];
	NSData *body = [self payloadForText:text];
	if (!body) return;

	for (NSString *endpoint in [self endpoints]) {
		dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
		NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:[self requestForEndpoint:endpoint body:body]
		                                                             completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
			if (error) {
				printf("[autofix] sync upload to %s failed: %s\n", endpoint.UTF8String, error.localizedDescription.UTF8String);
			} else {
				printf("[autofix] sync upload to %s ok\n", endpoint.UTF8String);
			}
			dispatch_semaphore_signal(semaphore);
		}];
		[task resume];
		dispatch_time_t deadline = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC));
		if (dispatch_semaphore_wait(semaphore, deadline) != 0) {
			printf("[autofix] sync upload to %s timed out\n", endpoint.UTF8String);
			[task cancel];
		}
	}
}

@end
