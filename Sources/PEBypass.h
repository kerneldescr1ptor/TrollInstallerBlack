#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Patches our ucred with the deterministic Dopamine iOS 17 sequence and
// unsandboxes the process. No launchd lookup, ucred swap or SMR guessing.
BOOL TIDAcquireRootAndUnsandbox(void);

NS_ASSUME_NONNULL_END
