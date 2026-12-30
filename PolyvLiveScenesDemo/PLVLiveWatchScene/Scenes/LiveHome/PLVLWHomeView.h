//
//  PLVLWHomeView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import "PLVPopoverView.h"
#import "PLVPinMessagePopupView.h"
#import "PLVLWHomeSkinContainer.h"
#import "PLVLinkMicPresenter.h"
#import "PLVLWDescTopView.h"


NS_ASSUME_NONNULL_BEGIN

@class PLVRoomDataManager,PLVLWChatroomViewModel,PLVLWHomeView;

@protocol PLVLWHomeViewDelegate <NSObject>

/// 点击 更多 工具栏按钮回调
- (void)plvLWHomeView_openMore:(PLVLWHomeView *)homeView;

/// 点击横屏顶部播放倍速按钮回调
- (void)plvLWHomeView_openPlayRate:(PLVLWHomeView *)homeView;

/// 点击横屏顶部清晰度按钮回调
- (void)plvLWHomeView_openQuality:(PLVLWHomeView *)homeView qualityTitle:(NSString *)qualityTitle;

/// 切换视频模式回调
- (void)plvLWHomeView:(PLVLWHomeView *)homeView switchVideoMode:(BOOL)isVideoMode;

/// 播放按钮点击回调
- (void)plvLWHomeView:(PLVLWHomeView *)homeView playButtonClicked:(BOOL)isPlaying;

/// 切换弹幕显示状态
- (void)plvLWHomeView:(PLVLWHomeView *)homeView switchDanmuStatus:(BOOL)showDanmu;

/// 刷新按钮点击回调
- (void)plvLWHomeView:(PLVLWHomeView *)homeView refreshButtonClicked:(nullable UIButton *)refreshButton;

@optional

/// 点击 PPT 翻页
- (void)plvLWHomeView:(PLVLWHomeView *)homeView didChangePageWithType:(PLVChangePPTPageType)type;

/// 获取播放器当前播放时间
- (NSTimeInterval)plvLWHomeView_getPlayerCurrentTime:(PLVLWHomeView *)homeView;

/// 播放器跳转到指定时间
- (void)plvLWHomeView:(PLVLWHomeView *)homeView seekToTime:(NSTimeInterval)time;

/// 点击公告
- (void)plvLWHomeView_didTapBulletin:(PLVLWHomeView *)homeView;

/// 讲师推送即将展示（用于处理与其他弹层的互斥优先级）
- (void)plvLWHomeView_willShowInteractView:(PLVLWHomeView *)homeView;

/// 获取当前竖屏下连麦区域的高度（用于 HomeView 内部布局）
- (CGFloat)plvLWHomeView_getLinkMicAreaHeight:(PLVLWHomeView *)homeView;

/// 申请连麦（点击申请连麦按钮时调用）
- (void)plvLWHomeView_requestJoinLinkMic:(PLVLWHomeView *)homeView;

/// 取消连麦申请
- (void)plvLWHomeView_cancelRequestJoinLinkMic:(PLVLWHomeView *)homeView;

/// 已连麦时点击连麦按钮，请求显示底部连麦控制视图
- (void)plvLWHomeView_requestShowLinkMicControlView:(PLVLWHomeView *)homeView;

/// 播放设置开关变更：是否允许自动开启小窗
- (void)plvLWHomeView:(PLVLWHomeView *)homeView updateCanAutoStartPictureInPicture:(BOOL)canAutoStart;

/// 设置直播播放器静音（进入商品讲解页等场景）
- (void)plvLWHomeView:(PLVLWHomeView *)homeView setPlayerMuted:(BOOL)muted;

/// 收到需要按回放时间展示的弹幕内容
- (void)plvLWHomeView:(PLVLWHomeView *)homeView receivePlaybackDanmu:(NSString *)content;

/// 结束画中画
- (void)plvLWHomeViewStopPictureInPicture:(PLVLWHomeView *)homeView;

@end

@interface PLVLWHomeView : UIView

/// 代理
@property (nonatomic, weak) id<PLVLWHomeViewDelegate> delegate;

/// 是否在iPad上显示横屏返回按钮
///
/// @note NO-在iPad上横屏时不显示横屏返回按钮，YES-显示
///       当项目未适配分屏时，建议设置为YES
@property (nonatomic,assign) BOOL backButtonShowOnIpad;

/// 切换在线人数/观看热度显示逻辑-直播
///
/// @note NO-默认直播场景显示观看热度
///       YES-直播场景显示在线人数
@property (nonatomic,assign) BOOL playTimesLabelUseNewStrategy_live;

/// 切换在线人数/观看热度显示逻辑-回放
///
/// @note NO-默认回放场景显示观看热度
///       YES-回放场景显示在线人数
@property (nonatomic,assign) BOOL playTimesLabelUseNewStrategy_playback;

/// 浮动弹出视图 用于展示公告，打赏等互动信息
@property (nonatomic, strong, readonly) PLVPopoverView *popoverView;                       // 浮动区域

/// 皮肤容器
@property (nonatomic, strong, readonly) PLVLWHomeSkinContainer *skinContainer;

/// 评论上墙视图
@property (nonatomic, strong, readonly) PLVPinMessagePopupView *pinMsgPopupView;

/// 初始化
- (instancetype)initWithLiveRoom:(UIViewController *)liveRoom
                 roomDataManager:(nonnull PLVRoomDataManager *)roomDataManager
                 chatRoomManager:(nonnull PLVLWChatroomViewModel *)chatRoomViewModel
                isPortraitMode:(BOOL)isPortraitMode;

/// 还原 skinContainer 子控件
- (void)resetskinContainerView;

/// 退出并清理资源（用于多会场跳转）
- (void)exitClean;

/// 更新用户信息（频道信息改变、登录成功时调用）
- (void)updateUserInfo;

/// 同步直播状态
- (void)updatePageMenuLiveStatus:(PLVLWLiveStatus)liveStatus;

/// 更新播放器显示区域rect
/// @param displayContentRect 播放器显示区域rect
- (void)updateDisplayContentRect:(CGRect)displayContentRect;

/// 更新连麦按钮状态
/// @param linkMicStatus 连麦状态
- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus;

/// 更新视频尺寸
/// @param videoSize 视频原始尺寸
- (void)updateVideoSize:(CGSize)videoSize;

/// 更新片头广告播放状态
- (void)updateAdvertPlaying:(BOOL)advertPlaying;

/// 同步播放器播放状态到横竖屏皮肤
- (void)updatePlayerPlayingState:(BOOL)isPlaying;

/// 打开小窗播放设置面板
- (void)openPipSetting;

/// 更新回放进度（仅回放频道有效）
- (void)updatePlaybackProgress:(CGFloat)downloadProgress
                playedProgress:(CGFloat)playedProgress
                      duration:(NSTimeInterval)duration
                currentTimeStr:(NSString *)currentTimeStr
                   durationStr:(NSString *)durationStr;

/// 通知聊天回放视频信息更新
- (void)updatePlaybackVideoInfo;

/// 通知聊天回放播放进度发生跳转
- (void)playbackTimeChanged;

/// 更新评论上墙视图
- (void)showPinMessagePopupView:(BOOL)show message:(PLVSpeakTopMessage * _Nullable)message;

/// 更新 PPT 页码状态
- (void)setupDocumentPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber;

/// 设置 PPT 是否在主屏
- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain;

@end


NS_ASSUME_NONNULL_END
