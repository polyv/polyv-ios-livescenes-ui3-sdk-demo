//
//  PLVLWLandscapeSkinView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/6.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWBaseSkinView.h"
#import "PLVLWLandscapeTopToolView.h"
#import "PLVLWLandscapeBottomToolBar.h"
#import "PLVLWLandscapeChatGuide.h"
#import "PLVLinkMicPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLandscapeSkinView;

@protocol PLVLWLandscapeSkinViewDelegate <NSObject>

/// 点击返回按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapBackButton:(UIButton *)backButton;

/// 点击播放/暂停按钮
/// @param isPlaying 当前是否正在播放
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapPlayButton:(UIButton *)playButton isPlaying:(BOOL)isPlaying;

/// 点击弹幕开关按钮
/// @param isOpen 当前弹幕是否开启
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapDanmuButton:(UIButton *)danmuButton isOpen:(BOOL)isOpen;

/// 点击弹幕表情按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapEmojiButton:(nullable UIButton *)emojiButton;

/// 点击发送弹幕按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapSendDanmuButton:(PLVLWLandscapeChatGuide *)sendDanmu;

/// 点击更多按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapMoreButton:(UIButton *)moreButton;

/// 点击连麦按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapCallButton:(UIButton *)callButton;

/// 点击打赏按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapRewardButton:(UIButton *)rewardButton;

/// 点击点赞按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapLikeButton:(UIView *)likeButton;

/// 点击播放速率按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapPlayRateButton:(UIButton *)playRateButton;

/// 点击清晰度按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapQualityButton:(UIButton *)qualityButton;

/// 点击公告按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapBulletinButton:(UIButton *)bulletinButton;

/// 点击商城按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapShopButton:(UIButton *)shopButton;

/// 点击弹幕设置按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapDanmuSettingButton:(UIButton *)danmuButton;

/// 点击刷新按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapRefreshButton:(UIButton *)refreshButton;

/// 锁屏状态改变
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView screenLockedDidChange:(BOOL)screenLocked;

@end

@interface PLVLWLandscapeSkinView : PLVLWBaseSkinView

@property (nonatomic, weak) id<PLVLWLandscapeSkinViewDelegate> delegate;

/// 顶部工具栏
@property (nonatomic, strong) PLVLWLandscapeTopToolView *topToolView;
/// 底部工具栏
@property (nonatomic, strong) PLVLWLandscapeBottomToolBar *bottomToolBar;

/// 添加主播信息控件 横竖屏公用组件
- (void)addAnchorInfoView:(UIView *)view;

/// 添加顶部工具控件 横竖屏公用组件
- (void)addTopToolView:(UIView *)view;

// 更新播放状态
- (void)updatePlayState:(BOOL)isPlaying;
// 更新弹幕开关状态
- (void)updateDanmuState:(BOOL)isOpen;
/// 更新连麦按钮状态（与竖屏底部工具栏一致）
- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus;
/// 更新顶部播放倍速文案
- (void)updatePlayRate:(CGFloat)rate;
/// 更新顶部清晰度文案
- (void)updateQuality:(NSString *)quality;
/// 更新点赞数
- (void)updateLikeCount:(NSInteger)count;

/// 设置底部工具栏显隐（无菜单项时隐藏）
- (void)setBottomToolBarVisible:(BOOL)visible;

/// 当前是否处于锁屏状态
@property (nonatomic, assign, readonly) BOOL screenLocked;

/// 若处于锁屏状态则解锁（如竖屏切换时调用）
- (void)unlockScreenIfNeeded;

@end

NS_ASSUME_NONNULL_END
