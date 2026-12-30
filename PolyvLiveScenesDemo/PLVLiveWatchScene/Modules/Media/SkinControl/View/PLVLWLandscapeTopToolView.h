//
//  PLVLWLandscapeTopToolView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWLandscapeWidgetView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLandscapeTopToolView;

@protocol PLVLWLandscapeTopToolViewDelegate <NSObject>

@optional
/// 点击了播放倍速按钮
/// @param topToolView 顶部工具视图
- (void)plvLWLandscapeTopToolView:(PLVLWLandscapeTopToolView *)topToolView didTapPlayRateButton:(UIButton *)playRateButton;

/// 点击了清晰度按钮
/// @param topToolView 顶部工具视图
- (void)plvLWLandscapeTopToolView:(PLVLWLandscapeTopToolView *)topToolView didTapQualityButton:(UIButton *)qualityButton;

/// 点击了更多按钮
/// @param topToolView 顶部工具视图
- (void)plvLWLandscapeTopToolView:(PLVLWLandscapeTopToolView *)topToolView didTapMoreButton:(UIButton *)moreButton;

@end

@interface PLVLWLandscapeTopToolView : UIView

@property (nonatomic, weak) id<PLVLWLandscapeTopToolViewDelegate> delegate;

/// 互动组件
@property (nonatomic, strong) PLVLWLandscapeWidgetView *interactWidgetView;

/// 添加主播信息控件 横竖屏公用组件
- (void)addAnchorInfoView:(UIView *)view;

/// 添加顶部工具控件 横竖屏公用组件
- (void)addTopToolView:(UIView *)view;

/// 更新顶部倍速按钮标题
- (void)updatePlayRateTitle:(NSString *)title;

/// 更新顶部清晰度按钮标题
- (void)updateQualityTitle:(NSString *)title;

/// 控制顶部倍速按钮显隐（直播场景隐藏）
- (void)setPlayRateButtonHidden:(BOOL)hidden;

@end

NS_ASSUME_NONNULL_END
