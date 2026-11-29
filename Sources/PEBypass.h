#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Dopamine-derived launchd lookup and privilege escalation.
// Returns a kernel pointer to launchd's proc, or 0 when all fallbacks fail.
uint64_t TIDFindLaunchdProc(void);

// Patches our ucred in the Dopamine style and unsandboxes the process.
BOOL TIDAcquireRootAndUnsandbox(void);

NS_ASSUME_NONNULL_END
