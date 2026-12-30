//
//  PLVLWMediaAdjustView.h
//  PolyvLiveScenesDemo
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWMediaAdjustView : UIView

- (instancetype)initWithTitle:(NSString *)title;
- (void)updateTitle:(NSString *)title;
- (void)updateValue:(CGFloat)value;

@end

NS_ASSUME_NONNULL_END
