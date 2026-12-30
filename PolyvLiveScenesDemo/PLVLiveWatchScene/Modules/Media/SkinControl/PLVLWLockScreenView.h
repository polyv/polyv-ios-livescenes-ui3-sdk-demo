//
//  PLVLWLockScreenView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/19.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLockScreenView;

@protocol PLVLWLockScreenViewDelegate <NSObject>

/// 点击解锁按钮，请求解锁
- (void)plvLWLockScreenViewDidTapUnlockButton:(PLVLWLockScreenView *)lockScreenView;

@end

/// 锁屏状态下展示的视图，仅包含解锁按钮；支持点击区域切换显隐
@interface PLVLWLockScreenView : UIView

@property (nonatomic, weak) id<PLVLWLockScreenViewDelegate> delegate;

/// 锁屏界面是否处于显示状态
@property (nonatomic, assign) BOOL lockScreenViewShow;

/// 切换锁屏界面显隐（带动画）
- (void)switchShowStatusWithAnimation:(BOOL)show;

/// 设置显示状态（供外部进入/退出锁屏时调用）
- (void)setShow:(BOOL)show animated:(BOOL)animated;

/// 取消自动隐藏
- (void)cancelAutoHide;

@end

NS_ASSUME_NONNULL_END
