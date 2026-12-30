//
//  PLVLWHomeSkinContainer.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/6.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWHomeSkinContainer.h"
#import "PLVLWLandscapeSkinView.h"
#import "PLVLWSKinDanmuSettingView.h"
#import "PLVLWKeyboardToolView.h"
#import "PLVLWSkinAudioModeView.h"

#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVLWHomeSkinContainer () <PLVLWLandscapeSkinViewDelegate,
PLVLWSkinDanmuSettingViewDelegate,
PLVLWKeyboardToolViewDelegate,
PLVLWBaseSkinViewDelegate,
PLVLWSkinAudioModeViewDelegate>

/// 竖屏皮肤
@property (nonatomic, strong) PLVLWSkinView *portraitSkinView;

/// 横屏皮肤
@property (nonatomic, strong) PLVLWLandscapeSkinView *landscapeSkinView;

/// 音频模式视图
@property (nonatomic, strong) PLVLWSkinAudioModeView *audioModeView;

/// 弹幕设置视图
@property (nonatomic, strong) PLVLWSkinDanmuSettingView *danmuSettingView;

/// 键盘工具栏
@property (nonatomic, strong) PLVLWKeyboardToolView *keyboardToolView;

/// 礼物打赏动效展示容器
@property (nonatomic, strong) UIView *rewardDisplayContainerView;

#pragma mark - Data
@property (nonatomic, strong) PLVRoomData *roomData;
@property (nonatomic, assign) CGSize videoSize; // 视频原始尺寸
@property (nonatomic, assign) BOOL isPortrait; // 是否为竖屏布局模式
@property (nonatomic, assign) BOOL advertPlaying; // 片头广告播放状态

/// 弹幕速度缓存 key
@property (nonatomic, copy) NSString *danmuSpeedCacheKey;
/// 当前统一弹幕开关状态（横竖屏共用）
@property (nonatomic, assign) BOOL danmuOpen;
/// 回放视频总时长（用于进度条 seek 时间换算）
@property (nonatomic, assign) NSTimeInterval videoDuration;
@end

@implementation PLVLWHomeSkinContainer

#pragma mark LifeCycle

- (instancetype)initWithRoomData:(PLVRoomData *)roomData isPortrait:(BOOL)isPortrait {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.roomData = roomData;
        self.isPortrait = isPortrait;
        self.danmuSpeedCacheKey = @"PLVDanmuSpeed";
        [self setupUI];
    }
    return self;
}

- (void)dealloc {
    [self exitClean];
}

- (void)setupUI{
    self.backgroundColor = [UIColor clearColor];

    [self addSubview:self.portraitSkinView];
    [self addSubview:self.landscapeSkinView];
    [self addSubview:self.danmuSettingView]; // 添加弹幕设置视图
    [self addSubview:self.rewardDisplayContainerView];
}

- (void)layoutSubviews{
    [super layoutSubviews];

    bool isLandscape = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;

    // 判断是否是竖屏视频（9:16 比例）
    BOOL isVerticalVideo = [self isVerticalVideo];
    self.portraitSkinView.isVerticalVideo = isVerticalVideo;
    self.landscapeSkinView.isVerticalVideo = isVerticalVideo;
    BOOL mediaAdjustGestureEnabled = !self.isPortrait && [self isLandscapeVideo];
    self.portraitSkinView.mediaAdjustGestureEnabled = mediaAdjustGestureEnabled;
    self.landscapeSkinView.mediaAdjustGestureEnabled = mediaAdjustGestureEnabled;

    if (isLandscape){
        // 全屏布局
        self.portraitSkinView.hidden = YES;
        self.landscapeSkinView.hidden = NO;

        self.landscapeSkinView.frame = self.bounds;
        self.danmuSettingView.frame = self.bounds;
        self.rewardDisplayContainerView.frame = self.bounds;
    }
    else{
        // 竖屏时解锁横屏皮肤（竖屏不需要锁屏）
        [self.landscapeSkinView unlockScreenIfNeeded];

        // 竖屏或者横屏布局
        if (self.isPortrait){
            // 竖屏视频在直播模式下隐藏竖屏皮肤；回放模式下需保留皮肤以显示进度条
            BOOL isPlayback = (self.roomData.videoType == PLVChannelVideoType_Playback);
            self.portraitSkinView.hidden = isVerticalVideo && !isPlayback;
            self.landscapeSkinView.hidden = YES;
            self.portraitSkinView.frame = self.bounds;
        }
        else{
            self.portraitSkinView.hidden = NO;
            self.landscapeSkinView.hidden = YES;
            self.portraitSkinView.frame = self.bounds;
        }
        self.danmuSettingView.frame = self.bounds;
        self.rewardDisplayContainerView.frame = self.bounds;
    }

    // 适配音频模式视图（如果已添加到视图层次中）
    if (self.audioModeView.superview) {
        self.audioModeView.frame = self.bounds;
    }

    [self updateSkinVisibilityForAdvertState];
}

/// 判断是否是竖屏视频（高 > 宽）
/// 优先使用实际视频尺寸；未获取到实际尺寸时以 warmUpResolutionRatio（封面图比例）作为默认判断
- (BOOL)isVerticalVideo {
    if (self.videoSize.width > 0 && self.videoSize.height > 0) {
        CGFloat aspectRatio = self.videoSize.width / self.videoSize.height;
        CGFloat targetRatio = 9.0 / 16.0;
        CGFloat tolerance = 0.1;
        return (aspectRatio >= targetRatio - tolerance) && (aspectRatio <= targetRatio + tolerance);
    }
    // 实际视频尺寸未到达时，用封面图宽高比兜底：ratio < 1.0 → 竖屏视频
    NSNumber *warmUpRatio = self.roomData.menuInfo.warmUpResolutionRatio;
    if (warmUpRatio && [warmUpRatio floatValue] > 0) {
        return [warmUpRatio floatValue] < 1.0;
    }
    return NO;
}

- (BOOL)isLandscapeVideo {
    if (self.videoSize.width > 0 && self.videoSize.height > 0) {
        return self.videoSize.width > self.videoSize.height;
    }
    NSNumber *warmUpRatio = self.roomData.menuInfo.warmUpResolutionRatio;
    if (warmUpRatio && [warmUpRatio floatValue] > 0) {
        return [warmUpRatio floatValue] > 1.0;
    }
    return NO;
}

#pragma mark - [PUBLIC]
- (void)addAnchorInfoView:(UIView *)view{
    [self.landscapeSkinView addAnchorInfoView:view];
}

- (void)addTopToolView:(UIView *)view{
    [self.landscapeSkinView addTopToolView:view];
}

/// 显示音频模式UI（切换到音频模式）
///
/// @note 此方法仅负责UI显示，播放器切换需要外部调用 switchAudioMode:YES
- (void)showAudioModeUI{
    [self.audioModeView setCoverUrl:self.roomData.menuInfo.coverImage];

    // 添加音频模式视图到容器
    [self addSubview:self.audioModeView];
    self.audioModeView.frame = self.bounds;

    // 将音频模式视图置于底层，确保皮肤控件在上层
    [self sendSubviewToBack:self.audioModeView];

    // 启动封面图旋转动画
    [self.audioModeView startRotate];
}

/// 显示视频模式UI（切换回视频模式）
///
/// @note 此方法仅负责UI隐藏，播放器切换需要外部调用 switchAudioMode:NO
- (void)showVideoModeUI{
    // 停止封面图旋转动画
    [self.audioModeView stopRotate];

    // 从视图层次中移除音频模式视图
    [self.audioModeView removeFromSuperview];
}

- (void)exitClean {
    [self.portraitSkinView cleanMediaAdjustHUD];
    [self.landscapeSkinView cleanMediaAdjustHUD];
}

- (void)updateVideoSize:(CGSize)videoSize {
    self.videoSize = videoSize;
    // 触发重新布局以应用视频尺寸变化
    [self setNeedsLayout];
}

- (void)updateAdvertPlaying:(BOOL)advertPlaying {
    _advertPlaying = advertPlaying;
    [self updateSkinVisibilityForAdvertState];
}

- (void)updateSkinVisibilityForAdvertState {
    BOOL advertPlaying = self.advertPlaying;
    self.userInteractionEnabled = !advertPlaying;
    if (advertPlaying) {
        self.portraitSkinView.hidden = YES;
        self.landscapeSkinView.hidden = YES;
        self.danmuSettingView.hidden = YES;
        [self.keyboardToolView endEditing:YES];
    }
}

- (NSNumber *)cachedDanmuSpeed {
    NSNumber *speed = [[NSUserDefaults standardUserDefaults] objectForKey:self.danmuSpeedCacheKey];
    if (speed) {
        return speed;
    }
    CGFloat defaultSpeed = self.roomData.channelInfo.barrageSpeed > 0 ? self.roomData.channelInfo.barrageSpeed : 20.0;
    return @(defaultSpeed);
}

- (void)saveCachedDanmuSpeed:(NSNumber *)speed {
    if (!speed) {
        return;
    }
    [[NSUserDefaults standardUserDefaults] setObject:speed forKey:self.danmuSpeedCacheKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

/// 同步横竖屏弹幕开关状态，并上抛业务回调
- (void)syncDanmuState:(BOOL)isOpen sourceButton:(UIButton *)sourceButton {
    self.danmuOpen = isOpen;
    self.portraitSkinView.danmuButton.selected = isOpen;
    [self.landscapeSkinView updateDanmuState:isOpen];
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:danmuButtonClicked:isOpen:)]) {
        [self.delegate plvLWHomeSkinContainer:self danmuButtonClicked:sourceButton isOpen:isOpen];
    }
}

/// 同步横竖屏播放按钮状态，并上抛业务回调
- (void)syncPlayState:(BOOL)isPlaying sourceButton:(UIButton *)sourceButton {
    [self updatePlayState:isPlaying];
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:playButtonClicked:isPlaying:)]) {
        [self.delegate plvLWHomeSkinContainer:self playButtonClicked:sourceButton isPlaying:isPlaying];
    }
}

- (void)updatePlayState:(BOOL)isPlaying {
    self.portraitSkinView.playButton.selected = isPlaying;
    [self.landscapeSkinView updatePlayState:isPlaying];
}

#pragma mark - Getter

- (UIView *)rewardDisplayContainerView {
    if (!_rewardDisplayContainerView) {
        _rewardDisplayContainerView = [[UIView alloc] initWithFrame:CGRectZero];
        _rewardDisplayContainerView.backgroundColor = [UIColor clearColor];
        _rewardDisplayContainerView.userInteractionEnabled = NO;
        // 大礼物（SVGA）可能超过容器高度；不裁剪以保证完整显示
        _rewardDisplayContainerView.clipsToBounds = NO;
        // 标记：仅 LW 横屏礼物布局使用（供 common RewardDisplayTask 做场景隔离）
        _rewardDisplayContainerView.tag = 983041; // 0x0F0001
    }
    return _rewardDisplayContainerView;
}

#pragma mark - [Delegate]

#pragma mark  [PLVLWBaseSkinViewDelegate]
- (void)plvLWBaseSkinViewPlayButtonClicked:(PLVLWBaseSkinView *)skinView wannaPlay:(BOOL)wannaPlay {
    [self syncPlayState:wannaPlay sourceButton:skinView.playButton];
}

- (void)plvLWBaseSkinViewProgressViewPaned:(PLVLWBaseSkinView *)skinView scrubTime:(NSTimeInterval)scrubTime {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:seekToTime:)]) {
        [self.delegate plvLWHomeSkinContainer:self seekToTime:scrubTime];
    }
}

- (void)plvLWBaseSkinViewRefreshButtonClicked:(PLVLWBaseSkinView *)skinView {
    // 转发刷新按钮点击事件
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:refreshButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self refreshButtonClicked:nil];
    }
}

- (void)plvLWBaseSkinViewFullScreenOpenButtonClicked:(PLVLWBaseSkinView *)skinView {
//    if (self.fullScreenAction) {
//        self.fullScreenAction();
//    }
    // 强制横屏
    [PLVFdUtil changeDeviceOrientation:UIDeviceOrientationLandscapeLeft];
//    [[PLVLWUtils sharedUtils] setupDeviceOrientation:UIDeviceOrientationLandscapeLeft];
}

- (void)plvLWBaseSkinViewDanmuButtonClicked:(PLVLWBaseSkinView *)skinView wannaShowDanmu:(BOOL)wannaShowDanmu {
    [self syncDanmuState:wannaShowDanmu sourceButton:skinView.danmuButton];
}

- (BOOL)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView askHandlerForTouchPointOnSkinView:(CGPoint)point {
    if (self.advertPlaying) {
        // 广告播放期间，皮肤层不拦截空白区域触摸，允许事件透传到广告视图处理跳转
        return YES;
    }
    // 返回 NO 表示由皮肤视图自己处理触摸事件
    if ([PLVLWBaseSkinView checkView:self.audioModeView.switchButton canBeHandlerForTouchPoint:point onSkinView:skinView]){
        return YES;
    }
    return NO;
}

- (void)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView didChangedSkinShowStatus:(BOOL)skinShow {
    // 皮肤显示状态改变的回调
//    if (self.skinShowStatusChanged) {
//        self.skinShowStatusChanged(skinShow);
//    }
}

- (void)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView sliderDragEnd:(CGFloat)currentSliderProgress {
    NSTimeInterval seekTime = currentSliderProgress * self.videoDuration;
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:seekToTime:)]) {
        [self.delegate plvLWHomeSkinContainer:self seekToTime:seekTime];
    }
}

- (void)plvLWBaseSkinView:(PLVLWBaseSkinView *)skinView didChangePageWithType:(PLVChangePPTPageType)type {
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:didChangePageWithType:)]) {
        [self.delegate plvLWHomeSkinContainer:self didChangePageWithType:type];
    }
}

#pragma mark - PLVLWSkinAudioModeViewDelegate
/// 音频模式下点击"切回视频"按钮
- (void)plvLWSkinAudioModeView_switchVideoMode:(PLVLWSkinAudioModeView *)audioModeView{
    // 先隐藏音频模式UI
    [self showVideoModeUI];

    // 通知代理切换到视频模式
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:switchVideoMode:)]) {
        [self.delegate plvLWHomeSkinContainer:self switchVideoMode:YES];
    }
}

#pragma mark - PLVLWSkinDanmuSettingViewDelegate

- (void)plvLWSkinDanmuSettingView:(PLVLWSkinDanmuSettingView *)danmuSettingView danmuSpeedUpdate:(NSNumber *)speed {
    danmuSettingView.defaultDanmuSpeed = speed;
    [self saveCachedDanmuSpeed:speed];
}


#pragma mark - PLVLWLandscapeSkinViewDelegate

/// 点击返回按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapBackButton:(UIButton *)backButton {
    // 切换到竖屏模式
    [PLVFdUtil changeDeviceOrientation:UIDeviceOrientationPortrait];
}

/// 点击播放/暂停按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapPlayButton:(UIButton *)playButton isPlaying:(BOOL)isPlaying {
    [self syncPlayState:isPlaying sourceButton:playButton];
}

/// 点击弹幕开关按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapDanmuButton:(UIButton *)danmuButton isOpen:(BOOL)isOpen {
    [self syncDanmuState:isOpen sourceButton:danmuButton];
}

/// 点击表情按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapEmojiButton:(UIButton *)emojiButton {
    if (!self.danmuOpen) {
        return;
    }
    // 显示键盘工具栏
    [self.keyboardToolView addTextViewToParentView:self];
    [self.keyboardToolView popBoardWithNeedShowEmoji:YES];
}

/// 点击发送弹幕按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapSendDanmuButton:(PLVLWLandscapeChatGuide *)sendDanmu{
    if (!self.danmuOpen) {
        return;
    }
    // 显示键盘工具栏
    [self.keyboardToolView addTextViewToParentView:self];
    [self.keyboardToolView popBoardWithNeedShowEmoji:NO];
}

/// 点击更多按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapMoreButton:(UIButton *)moreButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:moreButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self moreButtonClicked:moreButton];
    }
}

/// 点击连麦按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapCallButton:(UIButton *)callButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:callButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self callButtonClicked:callButton];
    }
}

/// 点击打赏按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapRewardButton:(UIButton *)rewardButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:rewardButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self rewardButtonClicked:rewardButton];
    }
}

/// 点击点赞按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapLikeButton:(UIView *)likeButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:likeButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self likeButtonClicked:likeButton];
    }
}

/// 点击播放速率按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapPlayRateButton:(UIButton *)playRateButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:playRateButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self playRateButtonClicked:playRateButton];
    }
}

/// 点击清晰度按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapQualityButton:(UIButton *)qualityButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:qualityButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self qualityButtonClicked:qualityButton];
    }
}

/// 点击公告按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapBulletinButton:(UIButton *)bulletinButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:bulletinButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self bulletinButtonClicked:bulletinButton];
    }
}

/// 点击商城按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapShopButton:(UIButton *)shopButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:shopButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self shopButtonClicked:shopButton];
    }
}

/// 点击刷新按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapRefreshButton:(UIButton *)refreshButton {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:refreshButtonClicked:)]) {
        [self.delegate plvLWHomeSkinContainer:self refreshButtonClicked:refreshButton];
    }
}

/// 点击弹幕设置按钮
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView didTapDanmuSettingButton:(UIButton *)danmuButton {
    // 显示弹幕设置视图
    [self.danmuSettingView showDanmuSettingViewOnSuperview:self];
}

/// 锁屏状态改变：锁屏时收起键盘、隐藏弹幕设置等
- (void)plvLWLandscapeSkinView:(PLVLWLandscapeSkinView *)skinView screenLockedDidChange:(BOOL)screenLocked {
    if (screenLocked) {
        [self.keyboardToolView endEditing:YES];
        if (self.danmuSettingView.danmuSettingViewShow) {
            [self.danmuSettingView switchShowStatusWithAnimation];
        }
    }
}


#pragma mark - PLVLWKeyboardToolViewDelegate

/// 面板弹出弹入回调
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView popBoard:(BOOL)show {
    // 可以在这里处理面板弹出/弹入的UI更新
}

/// 发送消息文本
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView sendText:(NSString *)text replyModel:(PLVChatModel *)replyModel {
    if (!self.danmuOpen) {
        return;
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWHomeSkinContainer:sendDanmuMessage:)]) {
        [self.delegate plvLWHomeSkinContainer:self sendDanmuMessage:text];
    }
}

/// 输入框工具视图模式改变
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView keyboardToolModeChanged:(PLVLWKeyboardToolMode)mode {
    // 处理输入框模式改变
}

/// 发送图片表情消息
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView sendImageEmotionId:(NSString *)imageId imageUrl:(NSString *)imageUrl {
    // 处理发送图片表情消息
}

/// 唤起发送图片
- (void)keyboardToolViewWannaSendImage:(PLVLWKeyboardToolView *)toolView {
    id homeView = self.delegate;
    if (!homeView) {
        return;
    }

    SEL selPageMenuAreaView = NSSelectorFromString(@"pageMenuAreaView");
    if ([homeView respondsToSelector:selPageMenuAreaView]) {
        id pageMenuView = [homeView performSelector:selPageMenuAreaView];
        if (pageMenuView &&
            [pageMenuView respondsToSelector:@selector(PLVLWChatroomViewController_wannaSendImage)]) {
            SEL selWannaSendImage = @selector(PLVLWChatroomViewController_wannaSendImage);
            [pageMenuView performSelector:selWannaSendImage];
            return;
        }
    }

    if ([homeView respondsToSelector:@selector(chatroomView_wannaSendImage)]) {
        [homeView performSelector:@selector(chatroomView_wannaSendImage)];
    }
}

#pragma mark - Getter
- (PLVLWSkinView *)portraitSkinView{
    if (!_portraitSkinView){
        _portraitSkinView = [[PLVLWSkinView alloc] initWithRoomData:self.roomData];
        _portraitSkinView.baseDelegate = self;
    }
    return _portraitSkinView;
}

- (PLVLWLandscapeSkinView *)landscapeSkinView{
    if (!_landscapeSkinView){
        _landscapeSkinView = [[PLVLWLandscapeSkinView alloc] initWithRoomData:self.roomData];
        _landscapeSkinView.baseDelegate = self;
        _landscapeSkinView.delegate = self; // 设置代理
    }

    return _landscapeSkinView;
}

- (PLVLWSkinAudioModeView *)audioModeView{
    if (!_audioModeView){
        _audioModeView = [[PLVLWSkinAudioModeView alloc] init];
        _audioModeView.delegate = self;
    }
    return _audioModeView;
}

- (PLVLWSkinDanmuSettingView *)danmuSettingView{
    if (!_danmuSettingView){
        _danmuSettingView = [[PLVLWSkinDanmuSettingView alloc] init];
        _danmuSettingView.defaultDanmuSpeed = [self cachedDanmuSpeed];
        _danmuSettingView.delegate = self;
        _danmuSettingView.hidden = YES; // 初始状态隐藏
    }
    return _danmuSettingView;
}

- (PLVLWKeyboardToolView *)keyboardToolView {
    if (!_keyboardToolView) {
        _keyboardToolView = [[PLVLWKeyboardToolView alloc] init];
        _keyboardToolView.delegate = self;
        _keyboardToolView.enabledKeyboardTool = YES;
        [_keyboardToolView changePlaceholderText:@"聊一聊"];
    }
    return _keyboardToolView;
}

#pragma mark - Public (Playback Progress)

- (void)updatePlaybackProgress:(CGFloat)downloadProgress
                playedProgress:(CGFloat)playedProgress
                      duration:(NSTimeInterval)duration
                currentTimeStr:(NSString *)currentTimeStr
                   durationStr:(NSString *)durationStr {
    self.videoDuration = duration;
    [self.portraitSkinView updatePlaybackProgress:downloadProgress
                                   playedProgress:playedProgress
                                         duration:duration
                                   currentTimeStr:currentTimeStr
                                      durationStr:durationStr];
    [self.landscapeSkinView updatePlaybackProgress:downloadProgress
                                    playedProgress:playedProgress
                                          duration:duration
                                    currentTimeStr:currentTimeStr
                                       durationStr:durationStr];
}

- (void)setupDocumentPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber {
    [self.portraitSkinView setupDocumentPageNumber:pageNumber totalPage:totalPage maxNextNumber:maxNextNumber];
    [self.landscapeSkinView setupDocumentPageNumber:pageNumber totalPage:totalPage maxNextNumber:maxNextNumber];
}

- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain {
    [self.portraitSkinView setupMainSpeakerPPTOnMain:mainSpeakerPPTOnMain];
    [self.landscapeSkinView setupMainSpeakerPPTOnMain:mainSpeakerPPTOnMain];
}

@end
