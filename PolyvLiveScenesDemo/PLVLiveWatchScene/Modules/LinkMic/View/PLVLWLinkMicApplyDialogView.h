//
//  PLVLWLinkMicApplyDialogView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBottomPopupBaseView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLinkMicApplyDialogView;

@protocol PLVLWLinkMicApplyDialogViewDelegate <NSObject>

/// 点击申请连麦按钮
- (void)linkMicApplyDialogViewDidTapApply:(PLVLWLinkMicApplyDialogView *)dialogView;

/// 点击取消按钮
- (void)linkMicApplyDialogViewDidTapCancel:(PLVLWLinkMicApplyDialogView *)dialogView;

@end

/// 连麦申请对话框视图
@interface PLVLWLinkMicApplyDialogView : PLVLWBottomPopupBaseView

@property (nonatomic, weak) id<PLVLWLinkMicApplyDialogViewDelegate> delegate;

/// 显示对话框
/// @param parentView 父视图
- (void)showInView:(UIView *)parentView;

/// 隐藏对话框
- (void)dismiss;

@end

NS_ASSUME_NONNULL_END
