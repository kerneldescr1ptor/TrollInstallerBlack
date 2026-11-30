#import "TIDAppDelegate.h"
#import "TIDRootViewController.h"
#import "TIDTheme.h"

@implementation TIDAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
	self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
	TIDRootViewController *root = [[TIDRootViewController alloc] init];
	UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:root];
	[nav setNavigationBarHidden:YES];
	self.window.rootViewController = nav;
	[self.window makeKeyAndVisible];
	[TIDTheme applyInterfaceStyle];
	return YES;
}

@end
