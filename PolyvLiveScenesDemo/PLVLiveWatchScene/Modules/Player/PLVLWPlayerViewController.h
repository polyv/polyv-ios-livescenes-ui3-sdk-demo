//
//  PLVLWPlayerViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVPlayerPresenter.h"
#import "PLVLiveMarqueeView.h"

/// 网络质量（快直播独有）
typedef NS_ENUM(NSInteger, PLVLWPlayerQuickLiveNetworkQuality) {
    PLVLWPlayerQuickLiveNetworkQuality_NoConnection = 0,   // 无网络
    PLVLWPlayerQuickLiveNetworkQuality_Good = 1,           // 良好
    PLVLWPlayerQuickLiveNetworkQuality_Middle = 2,         // 一般
    PLVLWPlayerQuickLiveNetworkQuality_Poor = 3            // 较差
};

/// 网络质量（公共流独有）
typedef NS_ENUM(NSInteger, PLVLWPlayerPublicStreamNetworkQuality) {
    PLVLWPlayerPublicStreamNetworkQuality_NoConnection = 0,   // 无网络
    PLVLWPlayerPublicStreamNetworkQuality_Good = 1,           // 良好
    PLVLWPlayerPublicStreamNetworkQuality_Middle = 2,         // 一般
    PLVLWPlayerPublicStreamNetworkQuality_Poor = 3            // 较差
};

@class PLVLWPlayerViewController;
@class PLVRoomData;

NS_ASSUME_NONNULL_BEGIN

@protocol PLVLWPlayerViewControllerProtocol <NSObject>

@optional

#pragma mark 直播的回调

/// 直播流状态变为「直播中」时回调（与 LC PLVPlayerPresenterDelegate streamStateUpdate 一致，用于三分屏 floatView 等开播后刷新 UI）
- (void)playerController:(PLVLWPlayerViewController *)playerController streamStateDidChangeToLive:(BOOL)didChangeToLive;

/// 直播流状态更新
- (void)playerController:(PLVLWPlayerViewController *)playerController liveStreamStateDidChange:(PLVChannelLiveStreamState)liveStreamState;

/// 直播 SEI 时间戳变化（三分屏直播时驱动 PPT 与播放器同步，与 LC playerPresenter:seiDidChange:newTimeStamp: 一致）
- (void)playerController:(PLVLWPlayerViewController *)playerController seiDidChangeNewTimeStamp:(long)newTimeStamp;

/// 刷新皮肤的多码率和多线路的按钮
- (void)playerController:(PLVLWPlayerViewController *)playerController
           codeRateItems:(NSArray <NSString *>*)codeRateItems
                codeRate:(NSString *)codeRate
                   lines:(NSUInteger)lines
                    line:(NSInteger)line
        noDelayWatchMode:(BOOL)noDelayWatchMode;

/// 快直播观看下的网络质量回调
- (void)playerController:(PLVLWPlayerViewController *)playerController
 quickLiveNetworkQuality:(PLVLWPlayerQuickLiveNetworkQuality)netWorkQuality;

/// 公共流观看下的网络质量回调
- (void)playerController:(PLVLWPlayerViewController *)playerController
 publicStreamNetworkQuality:(PLVLWPlayerPublicStreamNetworkQuality)netWorkQuality;

/// 广告播放状态变更
- (void)playerController:(PLVLWPlayerViewController *)playerController advertViewPlayingDidChange:(BOOL)playing;

/// 播放状态变更
- (void)playerController:(PLVLWPlayerViewController *)playerController playingStateDidChange:(BOOL)playing;

- (void)playerControllerWannaSwitchLine:(PLVLWPlayerViewController *)playerController;

- (void)playerControllerWannaFullScreen:(PLVLWPlayerViewController *)playerController;

#pragma mark 回放的回调

/// 更新回放进度
- (void)updateDowloadProgress:(CGFloat)dowloadProgress
               playedProgress:(CGFloat)playedProgress
                     duration:(NSTimeInterval)duration
  currentPlaybackTimeInterval:(NSTimeInterval)currentPlaybackTimeInterval
          currentPlaybackTime:(NSString *)currentPlaybackTime
                 durationTime:(NSString *)durationTime;

/// 播放器 '回放视频信息' 发生改变
- (void)playerController:(PLVLWPlayerViewController *)playerController playbackVideoInfoDidUpdated:(PLVPlaybackVideoInfoModel *)videoInfo;

/// 播放器续播回调
- (void)playerControllerShowMemoryPlayTip:(PLVLWPlayerViewController *)playerController;

#pragma mark  无延迟播放的回调

/// [无延迟直播] 无延迟直播 '开始结束状态' 发生改变
- (void)playerController:(PLVLWPlayerViewController *)playerController
  noDelayLiveStartUpdate:(BOOL)noDelayLiveStart;

/// [无延迟直播] 无延迟观看模式 发生改变
///
/// @note 仅 无延迟直播 频道会触发，快直播不会触发该回调；
- (void)playerController:(PLVLWPlayerViewController *)playerController noDelayWatchModeSwitched:(BOOL)noDelayWatchMode;

/// [无延迟直播] 无延迟直播 '播放或暂停'
- (void)playerController:(PLVLWPlayerViewController *)playerController noDelayLiveWannaPlay:(BOOL)wannaPlay;

/// 播放器视图需要得知当前'是否暂停无延迟观看'
- (BOOL)playerControllerGetPausedWatchNoDelay:(PLVLWPlayerViewController *)playerController;

#pragma mark 跑马灯的回调

/// 跑马灯校验失败回调
- (void)customMarqueeDefaultWithError:(NSError *)error;

#pragma mark 画中画的回调
/// 画中画即将开始
/// @param playerController 播放器管理器
- (void)playerControllerPictureInPictureWillStart:(PLVLWPlayerViewController *)playerController;

/// 画中画已经开始
/// @param playerController 播放器管理器
- (void)playerControllerPictureInPictureDidStart:(PLVLWPlayerViewController *)playerController;

/// 画中画开启失败
/// @param playerController 播放器管理器
/// @param error 失败错误原因
- (void)playerController:(PLVLWPlayerViewController *)playerController pictureInPictureFailedToStartWithError:(NSError *)error;

/// 画中画即将停止
/// @param playerController 播放器管理器
- (void)playerControllerPictureInPictureWillStop:(PLVLWPlayerViewController *)playerController;

/// 画中画已经停止
/// @param playerController 播放器管理器
- (void)playerControllerPictureInPictureDidStop:(PLVLWPlayerViewController *)playerController;

/// 画中画播放器播放状态改变
/// @param playerController 播放器管理器
/// @param playing  是否播放器中 YES 播放，NO 暂停
- (void)playerController:(PLVLWPlayerViewController *)playerController pictureInPicturePlayingStateDidChange:(BOOL)playing;

#pragma mark 防录屏的回调

- (void)playerController:(PLVLWPlayerViewController *)playerController preventScreenCapturing:(BOOL)start;

@end

@interface PLVLWPlayerViewController : UIViewController

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

@property (nonatomic, weak) id<PLVLWPlayerViewControllerProtocol> delegate;

/// 布局管理
@property (nonatomic, assign) BOOL isPortrait;

/// 连麦区域高度（用于调整播放器视图位置）
@property (nonatomic, assign) CGFloat linkMicAreaHeight;

/// 当前是否处于连麦中（用于竖屏视频连麦态调整播放器区域）
@property (nonatomic, assign) BOOL inLinkMic;

/// 是否允许自动开启画中画（用于“退出直播间/退后台自动启用小窗”开关生效）
@property (nonatomic, assign) BOOL updateCanAutoStartPictureInPicture;

// 播放器区域 解决事件传递响应链的问题
@property (nonatomic, strong, readonly) UIView *displayView;
@property (nonatomic, assign, readonly) CGRect displayContentRect; // 播放器区域rect
@property (nonatomic, copy) void(^updateDisplayContentRect)(CGRect rect);
/// 视频尺寸变化回调
@property (nonatomic, copy) void(^videoSizeChanged)(CGSize videoSize);

/// 当前播放时间
@property (nonatomic, readonly) NSTimeInterval currentPlaybackTime;

/// 跑马灯视图
@property (nonatomic, strong, readonly) PLVLiveMarqueeView *marqueeView;

/// 播放器播放状态
@property (nonatomic, assign, readonly) BOOL playing;

/// 播放器播放状态
@property (nonatomic, assign, readonly) BOOL fullScreenEnable;

/// 广告播放状态
@property (nonatomic, readonly) BOOL advertPlaying;

/// 播放器提示横幅，用于上层容器处理触摸透传
@property (nonatomic, strong, readonly) UIView *playerTipBannerView;

/// 是否为无延迟模式
@property (nonatomic, readonly) BOOL noDelayWatchMode;

/// 播放器当前是否正在播放无延迟直播
@property (nonatomic, assign, readonly) BOOL noDelayLiveWatching;

/// 该频道是否 '直播中'
@property (nonatomic, assign, readonly) BOOL channelInLive;

/// 是否在iPad上显示全屏按钮
///
/// @note NO-在iPad上竖屏时不显示全屏按钮，YES-显示
///       当项目未适配分屏时，建议设置为YES
@property (nonatomic,assign) BOOL fullScreenButtonShowOnIpad;

/// 当前直播回放的 最大播放时间点 (单位:秒；仅非直播场景下有值)
@property (nonatomic, readonly) NSTimeInterval playbackMaxPosition;

/// 当前回放视频 ID（用于 PPT 等模块加载）
@property (nonatomic, copy, readonly) NSString *videoId;
/// 当前回放文件 ID（用于 PPT 等模块加载）
@property (nonatomic, copy, readonly) NSString *fileId;

/// 线路数量
@property (nonatomic, assign, readonly) NSUInteger routesCount;

/// 清晰度数组
@property (nonatomic, strong, readonly) NSArray <NSString *>*codeRateItems;

/// 播放直播/回放
- (void)play;

/// 暂停直播/回放
- (void)pause;

/// 静音 播放器
- (void)mute;

/// 取消静音 播放器
- (void)cancelMute;

/// 清理播放器
- (void)cleanPlayer;

#pragma mark 直播的API

/// 播放/刷新/重新加载直播
- (void)reload;

/// 切换线路
- (void)switchPlayLine:(NSUInteger)Line showHud:(BOOL)showHud;

/// 切换码率
- (void)switchPlayCodeRate:(NSString *)codeRate showHud:(BOOL)showHud;

/// 切换音频模式
- (void)switchAudioMode:(BOOL)audioMode;

/// 切换到无延迟观看模式
/// noDelayWatchMode : YES  无延迟观看 noDelayWatchMode : NO 普通延迟观看
- (void)switchToNoDelayWatchMode:(BOOL)noDelayWatchMode;

/// 开启画中画功能
- (void)startPictureInPicture;

/// 关闭画中画功能
- (void)stopPictureInPicture;

#pragma mark 回放的API

/// seek进度
- (void)seek:(NSTimeInterval)time;

/// 切换速率
- (void)speedRate:(NSTimeInterval)speed;

/// 切换视频
/// @param vid 新的视频ID
- (void)changeVid:(NSString *)vid;

#pragma mark 视图

/// 在[无延迟播放场景] 下 播放器区域中展示的一个内容视图
- (void)displayContentView:(UIView *)contentView;

/// 获取当前主画面展示的内容视图（用于连麦主副画面交换时，将主画面内容交给小窗显示）
- (UIView *)currentContentViewForExchange;

/// 在[直播场景]下 控制播放器区域全屏按钮显示/隐藏
- (void)fullScreenButtonShowInView:(BOOL)show;

@end

NS_ASSUME_NONNULL_END
