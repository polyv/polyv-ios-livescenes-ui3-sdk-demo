//
//  PLVLWSkinDanmuSettingView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/28.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN


@protocol PLVLWSkinDanmuSettingViewDelegate;

/// 弹幕设置视图
@interface PLVLWSkinDanmuSettingView : UIView

@property (nonatomic, weak) id <PLVLWSkinDanmuSettingViewDelegate> delegate;

@property (nonatomic, assign, readonly) BOOL danmuSettingViewShow;

@property (nonatomic, copy) NSNumber *defaultDanmuSpeed;

///显示窗口
- (void)showDanmuSettingViewOnSuperview:(UIView *)superview;

- (void)switchShowStatusWithAnimation;

@end

@protocol PLVLWSkinDanmuSettingViewDelegate <NSObject>

- (void)plvLWSkinDanmuSettingView:(PLVLWSkinDanmuSettingView *)danmuSettingView danmuSpeedUpdate:(NSNumber *)speed;

@end

NS_ASSUME_NONNULL_END
