//
//  PLVLWBottomPopupBaseView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWBottomPopupBaseView : UIView

/// 关闭按钮（子类可自定义图标/布局/点击逻辑）
@property (nonatomic, strong, readonly) UIButton *closeButton;

@property (nonatomic, copy) void(^closeButtonActionBlock)(PLVLWBottomPopupBaseView *view);

@end

NS_ASSUME_NONNULL_END
