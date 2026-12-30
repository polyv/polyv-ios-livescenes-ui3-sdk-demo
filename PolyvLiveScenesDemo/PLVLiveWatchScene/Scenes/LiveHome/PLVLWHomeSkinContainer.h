//
//  PLVLWHomeSkinContainer.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/6.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import "PLVRoomData.h"
#import "PLVLWLandscapeSkinView.h"
#import "PLVLWKeyboardToolView.h"
#import "PLVLWSkinView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWHomeSkinContainer;

@protocol PLVLWHomeSkinContainerDelegate <NSObject>

#pragma mark - 播放控制相关代理方法

/// 点击播放/暂停按钮
/// @param container 横屏容器视图
/// @param isPlaying 当前是否正在播放
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container playButtonClicked:(UIButton *)playButton isPlaying:(BOOL)isPlaying;

/// 点击播放速率按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container playRateButtonClicked:(UIButton *)playRateButton;

/// 点击清晰度按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container qualityButtonClicked:(UIButton *)qualityButton;

/// 点击刷新按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container refreshButtonClicked:(nullable UIButton *)refreshButton;

/// 回放进度条拖拽 seek
/// @param container 皮肤容器
/// @param time seek 目标时间（秒）
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container seekToTime:(NSTimeInterval)time;

/// 点击 PPT 翻页
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container didChangePageWithType:(PLVChangePPTPageType)type;

/// 视频模式切换
/// @param container 横屏容器视图
/// @param isVideoMode 当前是否为视频模式
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container switchVideoMode:(BOOL)isVideoMode;

#pragma mark - 弹幕控制相关代理方法

/// 点击弹幕开关按钮
/// @param container 横屏容器视图
/// @param danmuButton 弹幕开关按钮
/// @param isOpen 当前弹幕是否开启
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container danmuButtonClicked:(UIButton *)danmuButton isOpen:(BOOL)isOpen;

/// 点击弹幕设置按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container danmuSettingButtonClicked:(UIButton *)danmuSettingButton;

#pragma mark - 互动功能相关代理方法

/// 点击表情按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container emojiButtonClicked:(UIButton *)emojiButton;

/// 点击连麦按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container callButtonClicked:(UIButton *)callButton;

/// 点击打赏按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container rewardButtonClicked:(UIButton *)rewardButton;

/// 点击点赞按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container likeButtonClicked:(UIView *)likeButton;

/// 发送弹幕消息
/// @param container 横屏容器视图
/// @param message 弹幕消息内容
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container sendDanmuMessage:(NSString *)message;

#pragma mark - 其他功能相关代理方法

/// 点击更多按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container moreButtonClicked:(UIButton *)moreButton;

/// 点击公告按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container bulletinButtonClicked:(UIButton *)bulletinButton;

/// 点击商城按钮
/// @param container 横屏容器视图
- (void)plvLWHomeSkinContainer:(PLVLWHomeSkinContainer *)container shopButtonClicked:(UIButton *)shopButton;

@end

@interface PLVLWHomeSkinContainer : UIView

@property (nonatomic, weak) id<PLVLWHomeSkinContainerDelegate> delegate;

@property (nonatomic, strong, readonly) PLVLWSkinView *portraitSkinView;

@property (nonatomic, strong, readonly) PLVLWLandscapeSkinView *landscapeSkinView;

/// 是否为竖屏布局模式
@property (nonatomic, assign, readonly) BOOL isPortrait;

/// 初始化
/// @param roomData 房间数据
/// @param isPortrait 是否为竖屏布局模式（YES-竖屏，NO-横屏）
- (instancetype)initWithRoomData:(PLVRoomData *)roomData isPortrait:(BOOL)isPortrait;

/// 礼物打赏动效展示容器（用于控制横屏时展示区域的顶部偏移）
@property (nonatomic, strong, readonly) UIView *rewardDisplayContainerView;

/// 添加主播信息控件 横竖屏公用组件
- (void)addAnchorInfoView:(UIView *)view;

/// 添加顶部工具控件 横竖屏公用组件
- (void)addTopToolView:(UIView *)view;

/// 显示音频模式UI
- (void)showAudioModeUI;

/// 显示视频模式UI
- (void)showVideoModeUI;

/// 更新视频尺寸（用于判断是否需要隐藏皮肤）
/// @param videoSize 视频原始尺寸
- (void)updateVideoSize:(CGSize)videoSize;

/// 更新片头广告播放状态（用于触摸事件透传）
- (void)updateAdvertPlaying:(BOOL)advertPlaying;

/// 同步播放状态（横竖屏皮肤共用）
/// @param isPlaying YES-正在播放 NO-暂停
- (void)updatePlayState:(BOOL)isPlaying;

/// 更新回放进度（仅回放频道有效，直播频道调用无效）
- (void)updatePlaybackProgress:(CGFloat)downloadProgress
                playedProgress:(CGFloat)playedProgress
                      duration:(NSTimeInterval)duration
                currentTimeStr:(NSString *)currentTimeStr
                   durationStr:(NSString *)durationStr;

/// 更新 PPT 页码状态
- (void)setupDocumentPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber;

/// 设置 PPT 是否在主屏
- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain;

/// 清理皮肤层退出前需要移除的临时 UI
- (void)exitClean;

@end

NS_ASSUME_NONNULL_END
