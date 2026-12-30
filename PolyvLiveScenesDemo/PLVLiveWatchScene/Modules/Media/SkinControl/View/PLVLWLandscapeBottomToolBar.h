//
//  PLVLWLandscapeBottomToolBar.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWLandscapeLikeView.h"
#import "PLVLWLandscapeChatGuide.h"
#import "PLVLinkMicPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLandscapeBottomToolBar;

/// 横屏观看页 底部工具栏 代理事件
@protocol PLVLWLandscapeBottomToolBarDelegate <NSObject>

/// 点击 暂停/播放 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapPlayButton:(UIButton *)playButton;

/// 点击 刷新 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapRefreshButton:(UIButton *)refreshButton;

/// 点击 弹幕开关 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapDanmuButton:(UIButton *)danmuButton;

/// 点击 弹幕设置 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapDanmuSettingButton:(UIButton *)danmuSettingButton;

/// 点击 发送弹幕 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapSendDanmu:(PLVLWLandscapeChatGuide *)sendDanmu;

/// 点击 表情 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapEmojiButton:(nullable UIButton *)emojiButton;

/// 点击 更多 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapMoreButton:(UIButton *)moreButton;

/// 点击 连麦 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapLinkMicButton:(UIButton *)linkmicButton;

/// 点击 打赏 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapRewardButton:(UIButton *)rewardButton;

/// 点击 点赞 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapLikeButton:(PLVLWLandscapeLikeView *)likeButton;

/// 点击 商品 按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapShoppingButton:(UIButton *)shoppingButton;

@end

@interface PLVLWLandscapeBottomToolBar : UIView

@property (nonatomic, weak) id<PLVLWLandscapeBottomToolBarDelegate> delegate;


#pragma mark Methods
/// 更新播放按钮状态
/// @param playing YES: 正在播放 NO:暂停
- (void)updatePlayButtonState:(BOOL)playing;

/// 更新弹幕开关状态
/// @param showDanmu YES: 显示弹幕 NO: 关闭弹幕
- (void)updateDanmuButtonState:(BOOL)showDanmu;

/// 更新点赞数
/// @param likeCount 点赞数量
- (void)updateLikeCount:(NSInteger )likeCount;

/// 更新购物车商品数量
/// @param count 商品数量字符串
- (void)updateShoppingCartCount:(NSString *)count;

/// 是否显示连麦按钮（讲师未开启连麦时隐藏）
@property (nonatomic, assign) BOOL enableLinkMic;

/// 更新连麦按钮状态与图标
/// @param linkMicStatus 连麦状态 (PLVLinkMicStatus_NotOpen/Open/Waiting/Joined 等)
- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus;

@end

NS_ASSUME_NONNULL_END
