//
//  PLVLWPlayerViewController.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWPlayerViewController.h"
#import "PLVRoomData.h"
#import "PLVLWPlayerBackgroundView.h"
#import "PLVLWAudioAnimateView.h"
#import "PLVLivePictureInPicturePlaceholderView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVProgressHUD.h>
#import "PLVWatermarkView.h"

@interface PLVLWPlayerViewController ()<
PLVPlayerPresenterDelegate
>

@property (nonatomic, strong) PLVPlayerPresenter * playerPresenter; // 播放器 功能模块

#pragma mark 视图
/// 直播带货视图层级:
/// (UIView) superview
/// ├── (UIView) self
/// │   ├── (UIImageView) backgroundView  背景图
/// │   ├── (PLVLWPlayerBackgroundView) playerBackgroundView 显示播放器（未开播时的）背景图
/// │   ├── (UIView) contentBackgroudView 内容背景视图 (负责承载 播放器画面)
/// │   │   └── (UIView) displayView  播放器区域
/// │   ├── (PLVWatermarkView) watermarkView  防录屏水印
/// │   ├── (PLVLWAudioAnimalView) audioAnimalView  // 显示音频模式背景图
/// │   ├── (UIButton) playButton  //播放器暂停、播放按钮
/// │   └── (PLVLivePictureInPicturePlaceholderView) pictureInPicturePlaceholderView
/// └── (PLVLiveMarqueeView) marqueeView // 跑马灯 (用于显示 '用户昵称'，规避非法录屏)

@property (nonatomic, strong) UIImageView *backgroundView; // 全尺寸背景图
@property (nonatomic, strong) PLVLWPlayerBackgroundView *playerBackgroundView; // 显示播放器（未开播时的）背景图
@property (nonatomic, strong) UIView *contentBackgroudView; // 内容背景视图 (负责承载 播放器画面)
@property (nonatomic, strong) PLVLWAudioAnimateView *audioAnimalView; // 显示音频模式背景图
@property (nonatomic, strong) UIView *displayView; // 播放器区域
@property (nonatomic, strong) PLVWatermarkView * watermarkView; // 防录屏水印
@property (nonatomic, strong) UIButton * playButton; // 播放器暂停、播放按钮
@property (nonatomic, strong) UIButton *fullScreenButton;          // 横屏按钮
@property (nonatomic, strong) PLVLivePictureInPicturePlaceholderView *pictureInPicturePlaceholderView;    // 画中画占位图
@property (nonatomic, strong) PLVLiveMarqueeView * marqueeView; // 跑马灯 (用于显示 '用户昵称'，规避非法录屏)
@property (nonatomic, strong) UILabel *memoryPlayTipLabel; // 记忆播放提示

#pragma mark 基本数据
@property (nonatomic, assign) CGRect displayRect; // 播放器区域rect
@property (nonatomic, assign) CGSize videoSize;   // 视频源尺寸
@property (nonatomic, assign) BOOL playing;       // 播放器播放状态
@property (nonatomic, assign) BOOL fullScreenEnable;
@property (nonatomic, assign) BOOL preventScreenCapturing; // 当前是否处于防录屏状态

@property (nonatomic, weak) PLVRoomData *roomData;

@end

@implementation PLVLWPlayerViewController

#pragma mark - Notify

- (void)notifyPlayingStateChanged:(BOOL)playing {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:playingStateDidChange:)]) {
        [self.delegate playerController:self playingStateDidChange:playing];
    }
}

#pragma mark - Setter

- (void)setUpdateCanAutoStartPictureInPicture:(BOOL)updateCanAutoStartPictureInPicture {
    if (_updateCanAutoStartPictureInPicture == updateCanAutoStartPictureInPicture) {
        return;
    }
    _updateCanAutoStartPictureInPicture = updateCanAutoStartPictureInPicture;
    self.playerPresenter.updateCanAutoStartPictureInPicture = updateCanAutoStartPictureInPicture;
}

- (void)setLinkMicAreaHeight:(CGFloat)linkMicAreaHeight {
    if (_linkMicAreaHeight == linkMicAreaHeight) {
        return;
    }
    _linkMicAreaHeight = linkMicAreaHeight;
    // 每次高度变化时触发布局刷新
    [self.view setNeedsLayout];
}

- (void)setInLinkMic:(BOOL)inLinkMic {
    if (_inLinkMic == inLinkMic) {
        return;
    }
    _inLinkMic = inLinkMic;
    [self.view setNeedsLayout];
}

#pragma mark - Life Cycle
- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    self = [super init];
    if (self) {
        self.roomData = roomData;
        /// 播放器
        self.playerPresenter = [[PLVPlayerPresenter alloc] initWithVideoType:self.roomData.videoType roomData:self.roomData];
        self.playerPresenter.delegate = self;
        self.fullScreenEnable = NO;

//        [self addTapGestureRecognizer];
    }
    return self;
}

- (void)dealloc {
    PLV_LOG_INFO(PLVConsoleLogModuleTypePlayer,@"%s",__FUNCTION__);
}

- (void)viewDidLoad {
    [super viewDidLoad];

    [self.view addSubview:self.backgroundView];
    [self.view addSubview:self.playerBackgroundView];
    [self.view addSubview:self.contentBackgroudView];
    [self contentBackgroundViewDisplaySubview:self.displayView];
    [self.view addSubview:self.audioAnimalView];
//    [self.view addSubview:self.playButton];
//    [self.view addSubview:self.fullScreenButton];
//    [self.view addSubview:self.pictureInPicturePlaceholderView];
    [self.view addSubview:self.memoryPlayTipLabel];

    [self.playerPresenter setupPlayerWithDisplayView:self.displayView];
//    if (!self.marqueeView.superview) {
//        [self.view insertSubview:self.marqueeView aboveSubview:self.view];
//    }
}

- (void)viewWillLayoutSubviews {
    // 设置全尺寸背景图位置、尺寸
    self.backgroundView.frame = self.view.bounds;

    // 设置播放器背景图位置、尺寸
    CGSize boundsSize = self.view.bounds.size;
    CGSize playerBgSize = CGSizeMake(boundsSize.width, boundsSize.width / 16 * 9);
    if (boundsSize.width > boundsSize.height) {
        self.playerBackgroundView.frame = CGRectMake(0, (boundsSize.height - playerBgSize.height) / 2.0, playerBgSize.width, playerBgSize.height);
    } else {
        CGFloat playerBackgroundViewOriginY = P_SafeAreaTopEdgeInsets() + 44 + 20 + 11 + self.linkMicAreaHeight;

        self.playerBackgroundView.frame = CGRectMake(0, playerBackgroundViewOriginY, playerBgSize.width, playerBgSize.height);
    }

    // 设置音频模式背景图位置、尺寸
    self.audioAnimalView.frame = self.playerBackgroundView.frame;

    // 设置播放器区域位置、尺寸
    self.displayRect = [self getDisplayViewRect];
    if (CGRectEqualToRect(self.displayRect, CGRectZero)) {
        self.contentBackgroudView.frame = self.playerBackgroundView.frame;
    } else {
        self.contentBackgroudView.frame = self.displayRect;
    }

    self.memoryPlayTipLabel.frame = CGRectMake(16, CGRectGetMaxY(self.contentBackgroudView.frame) - 28 - 30, CGRectGetWidth(self.memoryPlayTipLabel.frame), 28);

    __weak typeof(self) weakSelf = self;
    // 更新视频内容显示区域
    if (self.updateDisplayContentRect){
        self.updateDisplayContentRect(weakSelf.displayContentRect);
    }
}

- (CGRect)getDisplayViewRect {
    CGSize containerSize = self.view.bounds.size;
    if (self.videoSize.width == 0 || self.videoSize.height == 0 ||
        containerSize.width == 0 || containerSize.height == 0) {
        return CGRectZero;
    }
    BOOL fullscreen = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    if (fullscreen){
        return self.view.bounds;
    }
    else if (self.isPortrait){
        if (self.videoSize.width >= self.videoSize.height){
            // 竖屏半屏布局模式
            CGFloat width = containerSize.width;
            CGFloat height = containerSize.width *9/16;

            CGFloat originY = P_SafeAreaTopEdgeInsets() + 44 + 20 + 11 + self.linkMicAreaHeight;
            return CGRectMake(0, originY, width, height);
        }
        else{
            // 竖屏全屏布局模式
            if (self.inLinkMic) {
                CGFloat originY = P_SafeAreaTopEdgeInsets() + 44 + 20 + 11 + self.linkMicAreaHeight;
                CGFloat bottomY = containerSize.height - P_SafeAreaBottomEdgeInsets() - 36;
                CGFloat height = MAX(bottomY - originY, 0);
                return CGRectMake(0, originY, containerSize.width, height);
            }
            return self.view.bounds;
        }
    }
    else{
        // 根视图横屏布局
        // 16:9 展示播放器内容，与视频宽高无关
        CGFloat width = containerSize.width;
        CGFloat height = containerSize.width *9/16;

        CGFloat originY = P_SafeAreaTopEdgeInsets() + 44 + 20 + 11 + self.linkMicAreaHeight;
        return CGRectMake(0, originY, width, height);
    }
}

- (CGRect)displayContentRect{
    return self.contentBackgroudView.frame;
}

- (NSTimeInterval)currentPlaybackTime {
    return self.playerPresenter.currentPlaybackTime;
}

#pragma mark - [ Private Methods ]

- (void)contentBackgroundViewDisplaySubview:(UIView *)subview{
    UIView *container = self.contentBackgroudView;
    [self removeSubview:container];
    if (subview) {
        [container addSubview:subview];
        subview.frame = container.bounds;
        subview.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        // 强制立即完成内部布局，确保子视图（canvasView 等）在第一帧渲染前已到达正确尺寸，
        // 避免从零尺寸创建的视图（主讲 firstSite rtcContentView）在 autoresizing 扩展期间
        // 出现短暂的画面压缩。
        [subview layoutIfNeeded];
    }
}

- (void)removeSubview:(UIView *)superview{
    for (UIView * subview in superview.subviews) {
        [subview removeFromSuperview];
    }
}

#pragma mark Marquee
- (void)setupMarquee:(PLVChannelInfoModel *)channel customNick:(NSString *)customNick  {
    __weak typeof(self) weakSelf = self;
    [self handleMarquee:channel customNick:customNick completion:^(PLVLiveMarqueeModel *model, NSError *error) {
        if (model) {
            [weakSelf loadVideoMarqueeView:model];
        } else if (error) {
            if (error.code == -10000) {
                if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(customMarqueeDefaultWithError:)]) {
                    [weakSelf.delegate customMarqueeDefaultWithError:error];
                }
            } else {
                PLV_LOG_ERROR(PLVConsoleLogModuleTypePlayer,@"自定义跑马灯加载失败：%@",error);
            }
        } else {
            PLV_LOG_ERROR(PLVConsoleLogModuleTypePlayer,@"无跑马灯或跑马灯不显示");
        }
    }];
}

- (void)handleMarquee:(PLVChannelInfoModel *)channel customNick:(NSString *)customNick completion:(void (^)(PLVLiveMarqueeModel * model, NSError *error))completion {
    switch (channel.marqueeType) {
        case PLVChannelMarqueeType_Nick:
            if (customNick) {
                channel.marquee = customNick;
            } else {
                channel.marquee = PLVLocalizedString(@"自定义昵称");
            }
        case PLVChannelMarqueeType_Fixed: {
            float alpha = channel.marqueeOpacity.floatValue/100.0;
            PLVLiveMarqueeModel *model = [PLVLiveMarqueeModel createMarqueeModelWithContent:channel.marquee fontSize:channel.marqueeFontSize.unsignedIntegerValue speed:channel.marqueeSpeed fontColor:channel.marqueeFontColor alpha:alpha style:channel.marqueeSetting];
            completion(model, nil);
        } break;
        case PLVChannelMarqueeType_URL: {
            if (channel.marquee) {
                [PLVLiveVideoAPI loadCustomMarquee:[NSURL URLWithString:channel.marquee] withChannelId:channel.channelId.integerValue userId:channel.accountUserId code:@"" completion:^(BOOL valid, NSDictionary *marqueeDict) {
                    if (valid) {
                        completion([PLVLiveMarqueeModel createMarqueeModelWithMarqueeDict:marqueeDict], nil);
                    } else {
                        NSError *error = [NSError errorWithDomain:@"net.plv.ecommerceBaseMediaError" code:-10000 userInfo:@{NSLocalizedDescriptionKey:marqueeDict[@"msg"]}];
                        completion(nil, error);
                    }
                } failure:^(NSError *error) {
                    completion(nil, error);
                }];
            }
        } break;
        default:
            completion(nil, nil);
            break;
    }
}

- (void)loadVideoMarqueeView:(PLVLiveMarqueeModel *)model {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        // 设置跑马灯
        [weakSelf.marqueeView setPLVLiveMarqueeModel:model];
    });
}

- (PLVLWPlayerQuickLiveNetworkQuality)transformQuickLiveNetworkQuality:(PLVLivePlayerQuickLiveNetworkQuality)networkQuality {
    if (networkQuality == PLVLivePlayerQuickLiveNetworkQuality_Poor) {
        return PLVLWPlayerQuickLiveNetworkQuality_Poor;
    } else if (networkQuality == PLVLivePlayerQuickLiveNetworkQuality_Middle) {
        return PLVLWPlayerQuickLiveNetworkQuality_Middle;
    } else if (networkQuality == PLVLivePlayerQuickLiveNetworkQuality_Good) {
        return PLVLWPlayerQuickLiveNetworkQuality_Good;
    } else {
        return PLVLWPlayerQuickLiveNetworkQuality_NoConnection;
    }
}

#pragma mark  防录屏水印
- (void)setupWatermark {
    if (self.contentBackgroudView) {
        [self.view addSubview:self.watermarkView];
    }
}

#pragma mark 记忆播放提示
- (void)showMemoryPlayTipLabelWithTime:(NSTimeInterval)time {
    NSString *playTimeString = [PLVFdUtil secondsToString2:time];
    UIFont *font = [UIFont systemFontOfSize:12];
    NSDictionary *normalAttributes = @{NSFontAttributeName:font,
                                          NSForegroundColorAttributeName:PLV_UIColorFromRGB(@"#FFFFFF")};
    NSDictionary *timeAttributes = @{NSFontAttributeName:font,
                                          NSForegroundColorAttributeName:PLV_UIColorFromRGB(@"#5C9DFF")};
    NSString *textString = [NSString stringWithFormat:PLVLocalizedString(@"您上次观看至 %@ ，已为您自动续播"), playTimeString];
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:textString];
    [attributedString addAttributes:normalAttributes range:NSMakeRange(0, attributedString.length)];
    [attributedString addAttributes:timeAttributes range:[textString rangeOfString:playTimeString]];
    self.memoryPlayTipLabel.attributedText = attributedString;
    CGSize memoryTipSize = [self.memoryPlayTipLabel sizeThatFits:CGSizeMake(MAXFLOAT, 28)];
    CGRect tipLabelFrame = self.memoryPlayTipLabel.frame;
    self.memoryPlayTipLabel.frame = CGRectMake(tipLabelFrame.origin.x, tipLabelFrame.origin.y, memoryTipSize.width + 10, tipLabelFrame.size.height);
    [UIView animateWithDuration:0.5 animations:^{
        self.memoryPlayTipLabel.alpha = 1.0;
    } completion:^(BOOL finished) {
        __weak typeof(self) weakSelf = self;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            weakSelf.memoryPlayTipLabel.alpha = 0;
        });
    }];
}

#pragma mark Getter

- (UIImageView *)backgroundView {
    if (!_backgroundView) {
        _backgroundView = [[UIImageView alloc] init];
    }
    return _backgroundView;
}

- (PLVLWPlayerBackgroundView *)playerBackgroundView {
    if (!_playerBackgroundView) {
        _playerBackgroundView = [[PLVLWPlayerBackgroundView alloc] init];
        _playerBackgroundView.hidden = !(self.roomData.videoType == PLVChannelVideoType_Live);
    }
    return _playerBackgroundView;
}

- (UIView *)contentBackgroudView{
    if (!_contentBackgroudView) {
        _contentBackgroudView = [[UIView alloc]init];
        _contentBackgroudView.backgroundColor = [UIColor blackColor];
    }
    return _contentBackgroudView;
}

- (PLVLWAudioAnimateView *)audioAnimalView {
    if (!_audioAnimalView) {
        _audioAnimalView = [[PLVLWAudioAnimateView alloc] init];
        _audioAnimalView.hidden = YES;
    }
    return _audioAnimalView;
}

- (PLVLivePictureInPicturePlaceholderView *)pictureInPicturePlaceholderView {
    if (!_pictureInPicturePlaceholderView) {
        _pictureInPicturePlaceholderView = [[PLVLivePictureInPicturePlaceholderView alloc] init];
        _pictureInPicturePlaceholderView.hidden = YES;
    }
    return _pictureInPicturePlaceholderView;
}

- (UIView *)displayView {
    if (!_displayView) {
        _displayView = [[UIView alloc] init];
    }
    return _displayView;
}

- (UIButton *)playButton {
    if (! _playButton) {
        UIImage *imgPlay = [PLVLWUtils imageForWatchResource:@"plvlw_player_play_big_btn"];

        _playButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_playButton setImage:imgPlay forState:UIControlStateNormal];
        _playButton.userInteractionEnabled = NO;
        _playButton.hidden = YES;
    }
    return _playButton;
}

- (UIButton *)fullScreenButton {
    if (!_fullScreenButton) {
        _fullScreenButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_fullScreenButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_skin_fullscreen"] forState:UIControlStateNormal];
        [_fullScreenButton addTarget:self action:@selector(fullScreenButtonButtonAction:) forControlEvents:UIControlEventTouchUpInside];
        self.fullScreenButton.alpha = 0.0;
    }
    return _fullScreenButton;
}

- (BOOL)noDelayWatchMode {
    return _playerPresenter.noDelayWatchMode;
}

- (BOOL)advertPlaying {
    return _playerPresenter.advertPlaying;
}

- (UIView *)playerTipBannerView {
    return self.playerPresenter.tipBannerView;
}

- (BOOL)noDelayLiveWatching{
    return self.playerPresenter.noDelayLiveWatching;
}

- (NSUInteger)routesCount {
    return self.playerPresenter.lineNum;
}

- (NSArray<NSString *> *)codeRateItems {
    return self.playerPresenter.codeRateNamesOptions;
}


//- (PLVLiveMarqueeView *)marqueeView{
//    if (!_marqueeView) {
//        _marqueeView = [[PLVLiveMarqueeView alloc] init];
//        _marqueeView.backgroundColor = [UIColor clearColor];
//        _marqueeView.userInteractionEnabled = NO;
//    }
//    return _marqueeView;
//}
//
//- (PLVWatermarkView *)watermarkView {
//    if (!_watermarkView) {
//        PLVChannelInfoModel *channel = self.roomData.channelInfo;
//        if (channel.watermarkRestrict) {
//            NSString *content = channel.watermarkContent;
//            if (channel.watermarkType == PLVChannelWatermarkType_Nick) {
//                content = self.roomData.roomUser.viewerName;
//            }
//            PLVWatermarkModel *model = [PLVWatermarkModel watermarkModelWithContent:content fontSize:channel.watermarkFontSize opacity:channel.watermarkOpacity];
//            _watermarkView = [[PLVWatermarkView alloc] initWithWatermarkModel:model];
//        }
//    }
//    return _watermarkView;
//}

- (UILabel *)memoryPlayTipLabel {
    if (!_memoryPlayTipLabel) {
        _memoryPlayTipLabel = [[UILabel alloc] init];
        _memoryPlayTipLabel.layer.masksToBounds = YES;
        _memoryPlayTipLabel.layer.cornerRadius = 14;
        _memoryPlayTipLabel.alpha = 0;
        _memoryPlayTipLabel.backgroundColor = PLV_UIColorFromRGBA(@"#000000", 0.6);
        _memoryPlayTipLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _memoryPlayTipLabel;
}

- (BOOL)pausedWatchNoDelay {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerControllerGetPausedWatchNoDelay:)]) {
        return [self.delegate playerControllerGetPausedWatchNoDelay:self];
    }else{
        PLV_LOG_ERROR(PLVConsoleLogModuleTypePlayer,@"PLVLWPlayerViewController - delegate not implement method:[playerControllerGetPausedWatchNoDelay:]");
        return NO;
    }
}

- (void)addTapGestureRecognizer {
    // 单击、双击手势控制播放器和UI
    UITapGestureRecognizer *doubleGestureRecognizer = [[UITapGestureRecognizer alloc] init];
    doubleGestureRecognizer.numberOfTapsRequired = 2;
    doubleGestureRecognizer.numberOfTouchesRequired = 1;
    [doubleGestureRecognizer addTarget:self action:@selector(displayViewTapAction:)];
    [self.view addGestureRecognizer:doubleGestureRecognizer];

    UITapGestureRecognizer *singleGestureRecognizer = [[UITapGestureRecognizer alloc] init];
    singleGestureRecognizer.numberOfTapsRequired = 1;
    singleGestureRecognizer.numberOfTouchesRequired = 1;
    [singleGestureRecognizer addTarget:self action:@selector(displayViewTapAction:)];
    [self.view addGestureRecognizer:singleGestureRecognizer];

    [singleGestureRecognizer requireGestureRecognizerToFail:doubleGestureRecognizer];
}

- (NSTimeInterval)playbackMaxPosition {
    return self.playerPresenter.playbackMaxPosition;
}

- (NSString *)videoId {
    return self.playerPresenter.videoId ?: @"";
}

- (NSString *)fileId {
    return self.playerPresenter.fileId ?: @"";
}

#pragma mark - [ Action ]
- (void)displayViewTapAction:(UITapGestureRecognizer *)gestureRecognizer {
    PLVRoomData *roomData = self.roomData;
    if (roomData.videoType == PLVChannelVideoType_Live &&
        roomData.liveState != PLVChannelLiveStreamState_Live) { // 直播时未开播，不响应播放
        return;
    } else if (roomData.videoType == PLVChannelVideoType_Playback &&
               !roomData.menuInfo.showPlayButtonEnabled) { // 回放时不显示播放按钮，不响应手势
        return;
    }

    if (gestureRecognizer.numberOfTapsRequired == 1) {
        if (!self.playing) {
            [self play];
        }
    } else if (gestureRecognizer.numberOfTapsRequired == 2) {
        if (self.playing) {
            [self pause];
        } else {
            [self play];
        }
    }
}

- (void)fullScreenButtonButtonAction:(id)sender {
    if (self.delegate &&[self.delegate respondsToSelector:@selector(playerControllerWannaFullScreen:)]) {
        [self.delegate playerControllerWannaFullScreen:self];
    }
}

#pragma mark - Public

- (void)play {
    if (self.playerPresenter.noDelayLiveWatching && !self.playerPresenter.quickLiveWatching) {
        self.playing = YES;
        self.playButton.hidden = YES;
        [self notifyPlayingStateChanged:self.playing];
        if (self.delegate &&
            [self.delegate respondsToSelector:@selector(playerController:noDelayLiveWannaPlay:)]) {
            [self.delegate playerController:self noDelayLiveWannaPlay:self.playing];
        }
    } else if ([self.playerPresenter resumePlay]) {
        self.playButton.hidden = YES;
    }
}

- (void)pause {
    if (self.playerPresenter.noDelayLiveWatching && !self.playerPresenter.quickLiveWatching) {
        self.playing = NO;
        self.playButton.hidden = NO;
        [self notifyPlayingStateChanged:self.playing];
        if (self.delegate &&
            [self.delegate respondsToSelector:@selector(playerController:noDelayLiveWannaPlay:)]) {
            [self.delegate playerController:self noDelayLiveWannaPlay:self.playing];
        }
    } else if ([self.playerPresenter pausePlay]) {
        if (self.playerPresenter.tipBannerView.hidden) {
            self.playButton.hidden = NO;
        }
    }
}

- (void)mute{
    [self.playerPresenter mute];
}

- (void)cancelMute{
    [self.playerPresenter cancelMute];
}

- (void)displayContentView:(UIView *)contentView {
    if (contentView && [contentView isKindOfClass:UIView.class]) {
        [self contentBackgroundViewDisplaySubview:contentView];
    }else{
        PLV_LOG_ERROR(PLVConsoleLogModuleTypePlayer,@"PLVLWPlayerViewController - displayExternalView failed, view is illegal : %@",contentView);
    }
}

- (UIView *)currentContentViewForExchange {
    UIView *current = self.contentBackgroudView.subviews.firstObject;
    // 不再做 displayView 兜底，允许返回 nil，交由上层判断是否存在可交换内容，避免把默认背景 UIView 误当作“主屏画面”回填到窗口 cell
    return current;
}

- (void)cleanPlayer {
    [self.playerPresenter cleanPlayer];
}

- (BOOL)channelInLive {
    return self.playerPresenter.channelInLive;
}

#pragma mark 直播方法

- (void)reload {
    [self.playerPresenter resumePlay];
}

- (void)switchPlayLine:(NSUInteger)Line showHud:(BOOL)showHud {
    /* TODO 由Presenter处理
    PLVProgressHUD *hud = nil;
    if (showHud) {
        hud = [PLVProgressHUD showHUDAddedTo:[UIApplication sharedApplication].delegate.window animated:YES];
        [hud.label setText:PLVLocalizedString(@"加载直播...")];
    }
    */
    [self.playerPresenter switchLiveToLineIndex:Line];
}

- (void)switchPlayCodeRate:(NSString *)codeRate showHud:(BOOL)showHud {
    [self.playerPresenter switchLiveToCodeRate:codeRate];
}

- (void)switchAudioMode:(BOOL)audioMode {
    if (self.roomData.videoType != PLVChannelVideoType_Live) {
        return;
    }

    if (audioMode) {
        [self.audioAnimalView startAnimating];
        self.contentBackgroudView.hidden = YES;
    } else {
        [self.audioAnimalView stopAnimating];
        self.contentBackgroudView.hidden = NO;
    }
    [self.playerPresenter switchLiveToAudioMode:audioMode];
}

- (void)switchToNoDelayWatchMode:(BOOL)noDelayWatchMode {
    if (self.roomData.videoType != PLVChannelVideoType_Live) {
        return;
    }
    self.playButton.hidden = YES;
    if (self.playerPresenter.channelWatchNoDelay) {
        self.playing = ![self pausedWatchNoDelay]; // 无延迟切换后无[playerPresenter:noDelayLiveStartUpdate:noDelayLiveStartDidChanged:]回调，但是会自动播放
        [self contentBackgroundViewDisplaySubview:self.displayView];
        if (self.delegate &&
            [self.delegate respondsToSelector:@selector(playerController:noDelayWatchModeSwitched:)]) {
            [self.delegate playerController:self noDelayWatchModeSwitched:noDelayWatchMode];
        }
    }
    [self.playerPresenter switchToNoDelayWatchMode:noDelayWatchMode];
}

- (void)startPictureInPicture {
    if (self.playerPresenter.advertPlaying) {
        return;
    }
    [self.playerPresenter startPictureInPictureFromOriginView:self.contentBackgroudView];
}

- (void)stopPictureInPicture {
    [self.playerPresenter stopPictureInPicture];
}

- (void)fullScreenButtonShowInView:(BOOL)show {
    if (!self.fullScreenButtonShowOnIpad && [[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
        self.fullScreenButton.alpha = 0.0;
        return;
    }

    if (!((self.playerPresenter.currentVideoType == PLVChannelVideoType_Live && self.playerPresenter.currentStreamState == PLVChannelLiveStreamState_Live) || self.playerPresenter.currentVideoType == PLVChannelVideoType_Playback)) {
        self.fullScreenButton.alpha = 0.0;
        return;
    }
    self.fullScreenButton.alpha = show ? 1.0 : 0.0;
}

#pragma mark 回放方法

- (void)seek:(NSTimeInterval)time {
    [self.playerPresenter seekLivePlaybackToTime:time];
}

- (void)speedRate:(NSTimeInterval)speed {
    [self.playerPresenter switchLivePlaybackSpeedRate:speed];
}

- (void)changeVid:(NSString *)vid {
    if (self.playerPresenter && [PLVFdUtil checkStringUseable:vid]) {
        [self.playerPresenter changeVid:vid];
    }
}

#pragma mark - PLVPlayerPresenterDelegate Delegate
/// 播放器 '正在播放状态' 发生改变
- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter playerPlayingStateDidChanged:(BOOL)playing{
    self.playing = playing;
    [self notifyPlayingStateChanged:playing];
    if (playing) {
        [self.marqueeView start];
    }else {
        [self.marqueeView pause];
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter loadPlayerFailureWithMessage:(NSString *)errorMessage{

}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter videoSizeChange:(CGSize)videoSize{
    self.videoSize = videoSize;
    CGSize containerSize = self.view.bounds.size;
    if (self.videoSize.width == 0 || self.videoSize.height == 0 ||
        containerSize.width == 0 || containerSize.height == 0) {
        self.displayRect = CGRectZero;
        return;
    }

    self.displayRect = [self getDisplayViewRect];
    self.contentBackgroudView.frame = self.displayRect;
    self.fullScreenEnable = ((self.playerPresenter.currentVideoType == PLVChannelVideoType_Live && self.playerPresenter.currentStreamState == PLVChannelLiveStreamState_Live) || self.playerPresenter.currentVideoType == PLVChannelVideoType_Playback) && self.videoSize.width > self.videoSize.height;
    [self fullScreenButtonShowInView:self.fullScreenEnable];
    self.fullScreenButton.frame = CGRectMake(self.view.bounds.size.width - 36, CGRectGetMaxY(self.contentBackgroudView.frame) + 4, 32, 32);
    self.watermarkView.frame = self.contentBackgroudView.frame;
    self.pictureInPicturePlaceholderView.frame = self.displayRect;
    if (self.playerPresenter.currentPlaybackTime > 0.5) {
        [self showMemoryPlayTipLabelWithTime:self.playerPresenter.currentPlaybackTime];
        if (self.delegate && [self.delegate respondsToSelector:@selector(playerControllerShowMemoryPlayTip:)]) {
            [self.delegate playerControllerShowMemoryPlayTip:self];
        }
    }

    // 通知视频尺寸变化
    if (self.videoSizeChanged) {
        self.videoSizeChanged(videoSize);
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter streamStateUpdate:(PLVChannelLiveStreamState)newestStreamState streamStateDidChanged:(BOOL)streamStateDidChanged{
    PLVChannelInfoModel *channelInfo = self.roomData.channelInfo;
    if (newestStreamState == PLVChannelLiveStreamState_End &&
         channelInfo.warmUpType == PLVChannelWarmUpType_None) {
        self.contentBackgroudView.hidden = YES;
        self.displayRect = self.backgroundView.frame;
        self.contentBackgroudView.frame = self.displayRect;
        self.pictureInPicturePlaceholderView.frame = self.displayRect;
        [self.marqueeView stop];
    } else {
        self.contentBackgroudView.hidden = NO;
    }

    if (newestStreamState == PLVChannelLiveStreamState_Live) {
        [self.marqueeView start];
        [self setupWatermark];
        if (streamStateDidChanged && [self.delegate respondsToSelector:@selector(playerController:streamStateDidChangeToLive:)]) {
            [self.delegate playerController:self streamStateDidChangeToLive:YES];
        }
    } else {
        // 移除水印
        [self.watermarkView removeFromSuperview];
        self.fullScreenEnable = NO;
        [self fullScreenButtonShowInView:NO];
    }

    if ([self.delegate respondsToSelector:@selector(playerController:liveStreamStateDidChange:)]) {
        [self.delegate playerController:self liveStreamStateDidChange:newestStreamState];
    }
}

/// 直播 SEI 时间戳变化（转发给 delegate，用于三分屏 PPT 与播放器同步）
- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter seiDidChange:(long)timeStamp newTimeStamp:(long)newTimeStamp {
    if ([self.delegate respondsToSelector:@selector(playerController:seiDidChangeNewTimeStamp:)]) {
        [self.delegate playerController:self seiDidChangeNewTimeStamp:newTimeStamp];
    }
}

/// 直播播放器 '码率可选项、当前码率、线路可选数、当前线路' 发生改变
- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter codeRateOptions:(NSArray <NSString *> *)codeRateOptions currentCodeRate:(NSString *)currentCodeRate lineNum:(NSInteger)lineNum currentLineIndex:(NSInteger)currentLineIndex{
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:codeRateItems:codeRate:lines:line:noDelayWatchMode:)]) {
        [self.delegate playerController:self codeRateItems:codeRateOptions codeRate:currentCodeRate lines:lineNum line:currentLineIndex noDelayWatchMode:playerPresenter.noDelayWatchMode];
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter downloadProgress:(CGFloat)downloadProgress playedProgress:(CGFloat)playedProgress playedTimeString:(NSString *)playedTimeString durationTimeString:(NSString *)durationTimeString {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(updateDowloadProgress:playedProgress:duration:currentPlaybackTimeInterval:currentPlaybackTime:durationTime:)]) {
        [self.delegate updateDowloadProgress:downloadProgress
                              playedProgress:playedProgress
                                    duration:playerPresenter.duration
                 currentPlaybackTimeInterval:playerPresenter.currentPlaybackTime
                         currentPlaybackTime:playedTimeString
                                durationTime:durationTimeString];
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter quickLiveNetworkQuality:(PLVLivePlayerQuickLiveNetworkQuality)netWorkQuality {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:quickLiveNetworkQuality:)]) {
        [self.delegate playerController:self quickLiveNetworkQuality:[self transformQuickLiveNetworkQuality:netWorkQuality]];
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter publicStreamNetworkQuality:(PLVPublicStreamPlayerNetworkQuality)netWorkQuality {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:quickLiveNetworkQuality:)]) {
        [self.delegate playerController:self publicStreamNetworkQuality:(PLVLWPlayerPublicStreamNetworkQuality)netWorkQuality];
    }
}

/// 播放器 广告‘正在播放状态’ 发生改变
- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter advertViewPlayingStateDidChanged:(BOOL)playing {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:advertViewPlayingDidChange:)]) {
        [self.delegate playerController:self advertViewPlayingDidChange:playing];
    }
}

- (void)playerPresenterPlaybackInterrupted:(PLVPlayerPresenter *)playerPresenter {

}

/// 直播播放器 需获知外部 '当前是否已暂停无延迟观看'
- (BOOL)playerPresenterGetPausedWatchNoDelay:(PLVPlayerPresenter *)playerPresenter{
    BOOL pausedWatchNoDelay = self.pausedWatchNoDelay;
    PLV_LOG_ERROR(PLVConsoleLogModuleTypePlayer,@"pausedWatchNoDelay#:%d", pausedWatchNoDelay);
    return pausedWatchNoDelay;
}

/// [无延迟直播] 无延迟直播 '开始结束状态' 发生改变
- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter noDelayLiveStartUpdate:(BOOL)noDelayLiveStart noDelayLiveStartDidChanged:(BOOL)noDelayLiveStartDidChanged {
    self.playing = noDelayLiveStart;
    [self notifyPlayingStateChanged:noDelayLiveStart];
    if (noDelayLiveStart) {
        [self.playerPresenter cleanPlayer];
    } else {
        [self contentBackgroundViewDisplaySubview:self.displayView];
    }
    if (noDelayLiveStartDidChanged) {
        if ([self.delegate respondsToSelector:@selector(playerController:noDelayLiveStartUpdate:)]) {
            [self.delegate playerController:self noDelayLiveStartUpdate:noDelayLiveStart];
        }
    }
}

- (void)playerPresenterWannaSwitchLine:(PLVPlayerPresenter *)playerPresenter {
    if (self.delegate &&[self.delegate respondsToSelector:@selector(playerControllerWannaSwitchLine:)]) {
        [self.delegate playerControllerWannaSwitchLine:self];
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter preventScreenCapturing:(BOOL)start {
    if (self.delegate &&[self.delegate respondsToSelector:@selector(playerController:preventScreenCapturing:)]) {
        [self.delegate playerController:self preventScreenCapturing:start];
    }
}

/// 播放器 '频道信息' 发生改变
- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter channelInfoDidUpdated:(PLVChannelInfoModel *)channelInfo{
    /// 同步 频道信息
    self.roomData.channelInfo = channelInfo;

    /// 设置 跑马灯
    [self setupMarquee:self.roomData.channelInfo customNick:self.roomData.roomUser.viewerName];
    if (self.roomData.videoType == PLVChannelVideoType_Playback) {
        /// 设置防录屏水印
        [self setupWatermark];
    }
}

/// 播放器 '回放信息' 发生改变
- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter playbackVideoInfoDidUpdated:(PLVPlaybackVideoInfoModel *)videoInfo {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:playbackVideoInfoDidUpdated:)]) {
        [self.delegate playerController:self playbackVideoInfoDidUpdated:videoInfo];
    }
}

- (void)playerPresenterPictureInPictureWillStart:(PLVPlayerPresenter *)playerPresenter {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerControllerPictureInPictureWillStart:)]) {
        [self.delegate playerControllerPictureInPictureWillStart:self];
    }
}

- (void)playerPresenterPictureInPictureDidStart:(PLVPlayerPresenter *)playerPresenter {
    self.pictureInPicturePlaceholderView.hidden = NO;
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerControllerPictureInPictureDidStart:)]) {
        [self.delegate playerControllerPictureInPictureDidStart:self];
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter pictureInPictureFailedToStartWithError:(NSError *)error {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:pictureInPictureFailedToStartWithError:)]) {
        [self.delegate playerController:self pictureInPictureFailedToStartWithError:error];
    }
}

- (void)playerPresenterPictureInPictureWillStop:(PLVPlayerPresenter *)playerPresenter {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerControllerPictureInPictureWillStop:)]) {
        [self.delegate playerControllerPictureInPictureWillStop:self];
    }
}

- (void)playerPresenterPictureInPictureDidStop:(PLVPlayerPresenter *)playerPresenter {
    self.pictureInPicturePlaceholderView.hidden = YES;
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerControllerPictureInPictureDidStop:)]) {
        [self.delegate playerControllerPictureInPictureDidStop:self];
    }
}

- (void)playerPresenter:(PLVPlayerPresenter *)playerPresenter pictureInPicturePlayerPlayingStateDidChange:(BOOL)playing {
    if (self.delegate && [self.delegate respondsToSelector:@selector(playerController:pictureInPicturePlayingStateDidChange:)]) {
        [self.delegate playerController:self pictureInPicturePlayingStateDidChange:playing];
    }
}

@end
