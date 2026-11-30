#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

// One animated progress row, styled after Dopamine's lyrics log.
@interface TIDAnimatedLogItemView : UIView
- (instancetype)initWithText:(NSString *)text kind:(NSString *)kind;
- (void)complete;
@property (nonatomic, copy, readonly) NSString *text;
@property (nonatomic, copy, readonly) NSString *kind;
@property (nonatomic, assign, readonly) BOOL completed;
@end

// Scrollable stack that fades/slides each new row into place.
@interface TIDAnimatedLogView : UIScrollView
- (void)showText:(NSString *)text kind:(NSString *)kind;
- (void)clearLogs;
- (void)setFinished:(BOOL)success;
@end

NS_ASSUME_NONNULL_END
