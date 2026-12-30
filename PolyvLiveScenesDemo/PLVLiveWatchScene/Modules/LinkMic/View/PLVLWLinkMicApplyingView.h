//
//  PLVLWLinkMicApplyingView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWBottomPopupBaseView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLinkMicApplyingView;

@protocol PLVLWLinkMicApplyingViewDelegate <NSObject>

/// 点击取消申请
- (void)linkMicApplyingViewDidTapCancel:(PLVLWLinkMicApplyingView *)dialogView;

/// 点击关闭按钮或背景
- (void)linkMicApplyingViewDidTapClose:(PLVLWLinkMicApplyingView *)dialogView;

@end

/// 连麦申请中的等待弹窗
@interface PLVLWLinkMicApplyingView : PLVLWBottomPopupBaseView

@property (nonatomic, weak) id<PLVLWLinkMicApplyingViewDelegate> delegate;

/// 更新头像
- (void)updateLocalAvatar:(NSString * _Nullable)localAvatar teacherAvatar:(NSString * _Nullable)teacherAvatar;

/// 显示弹窗
- (void)showInView:(UIView *)parentView;

/// 隐藏弹窗
- (void)dismiss;

@end

NS_ASSUME_NONNULL_END
