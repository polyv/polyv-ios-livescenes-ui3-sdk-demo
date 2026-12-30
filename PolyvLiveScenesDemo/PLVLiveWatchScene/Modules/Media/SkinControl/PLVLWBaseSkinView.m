//
//  PLVLWBaseSkinView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/6.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBaseSkinView.h"
#import "DocumentTool/PLVLWDocumentPageTool.h"
#import "PLVLWMediaAdjustView.h"
#import "PLVLWUtils.h"
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>

typedef NS_ENUM(NSUInteger, PLVLWPanAdjustType) {
    PLVLWPanAdjustTypeBrightness = 0,
    PLVLWPanAdjustTypeVolume = 1
};

@interface PLVLWBaseSkinView ()<UIGestureRecognizerDelegate, PLVProgressSliderDelegate, PLVLWDocumentPageToolDelegate>

@property (nonatomic, strong) PLVRoomData *roomData;
@property (nonatomic, strong) MPVolumeView *systemVolumeView;
@property (nonatomic, assign) CGFloat panBeginValue;
@property (nonatomic, assign) PLVLWPanAdjustType panAdjustType;
@property (nonatomic, strong) PLVLWMediaAdjustView *mediaAdjustView;
@property (nonatomic, assign) NSTimeInterval videoDuration;

@end

@implementation PLVLWBaseSkinView

#pragma mark -- setter

- (void)setIsVerticalVideo:(BOOL)isVerticalVideo {
    if (_isVerticalVideo != isVerticalVideo) {
        _isVerticalVideo = isVerticalVideo;
        [self setNeedsLayout];
    }
}

#pragma mark -- life cycle

- (instancetype)initWithRoomData:(PLVRoomData *)roomData{
    if (self = [super init]){
        self.roomData = roomData;
        _skinViewType = (roomData.videoType == PLVChannelVideoType_Playback)
                            ? PLVLWBaseSkinViewTypePlayback
                            : PLVLWBaseSkinViewTypeLive;
        [self setupUI];
    }
    return self;
}

- (void)dealloc {
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [self cleanMediaAdjustHUD];
}

- (void)layoutSubviews{
    [super layoutSubviews];

    NSLog(@"子类实现具体布局");
}

/// 重写 pointInside  用于事件透传
- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event{
    for (UIView * subview in self.subviews) {
        if (subview.hidden != YES && subview.alpha > 0 && subview.userInteractionEnabled && CGRectContainsPoint(subview.frame, point)) {
            return YES;
        }
    }

    BOOL otherViewHandler = NO;
    if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinView:askHandlerForTouchPointOnSkinView:)]) {
        otherViewHandler = [self.baseDelegate plvLWBaseSkinView:self askHandlerForTouchPointOnSkinView:point];
    }
    return !otherViewHandler;
}

#pragma mark -- init
- (void)setupUI{

    // 手势
    [self addGestureRecognizer:self.tapGR];
    [self addGestureRecognizer:self.doubleTapGR];
    [self addGestureRecognizer:self.panGR];

    // 添加底部工具栏
    [self.layer addSublayer:self.bottomShadowLayer];
    [self addSubview:self.playButton];
    [self addSubview:self.danmuButton];
    [self addSubview:self.fullScreenButton];

    [self addSubview:self.refreshButton];
    PLVLWDocumentPageTool *documentPageTool = self.documentPageTool;
    if (documentPageTool) {
        [self addSubview:documentPageTool];
    }
    // [self addSubview:self.currentTimeLabel];
    // [self addSubview:self.durationLabel];
    // [self addSubview:self.progressSlider];

    // 用于调节系统音量（必须在视图层级中）
    [self addSubview:self.systemVolumeView];
}

#pragma mark - Getter

- (CAGradientLayer *)bottomShadowLayer {
    if (!_bottomShadowLayer) {
        _bottomShadowLayer = [CAGradientLayer layer];
        _bottomShadowLayer.colors = @[(__bridge id)[UIColor colorWithWhite:0 alpha:0].CGColor,
                                    (__bridge id)[UIColor colorWithWhite:0 alpha:0.6].CGColor];
        _bottomShadowLayer.startPoint = CGPointMake(0.5, 0);
        _bottomShadowLayer.endPoint = CGPointMake(0.5, 1);
    }
    return _bottomShadowLayer;
}

- (UIButton *)playButton {
    if (!_playButton) {
        _playButton = [UIButton buttonWithType:UIButtonTypeCustom];
        // 资源命名与实际图标语义不一致，这里按业务语义显式对调
        [_playButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_pause_icon"] forState:UIControlStateNormal];
        [_playButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_play_icon"] forState:UIControlStateSelected];
        [_playButton addTarget:self action:@selector(playButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _playButton;
}

- (UIButton *)danmuButton {
    if (!_danmuButton) {
        _danmuButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_danmuButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_danmu_off_icon"] forState:UIControlStateNormal];
        [_danmuButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_danmu_on_icon"] forState:UIControlStateSelected];
        [_danmuButton addTarget:self action:@selector(danmuButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _danmuButton;
}

- (UIButton *)fullScreenButton {
    if (!_fullScreenButton) {
        _fullScreenButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_fullScreenButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_icon_fullscreen"] forState:UIControlStateNormal];
        [_fullScreenButton addTarget:self action:@selector(fullScreenButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _fullScreenButton;
}

- (UIButton *)refreshButton {
    if (!_refreshButton) {
        _refreshButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_refreshButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_skin_refresh"] forState:UIControlStateNormal];
        [_refreshButton addTarget:self action:@selector(refreshButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _refreshButton;
}

- (UILabel *)currentTimeLabel {
    if (!_currentTimeLabel) {
        _currentTimeLabel = [[UILabel alloc] init];
        _currentTimeLabel.textColor = [UIColor whiteColor];
        _currentTimeLabel.font = [UIFont systemFontOfSize:12];
        _currentTimeLabel.text = @"00:00";
    }
    return _currentTimeLabel;
}

- (UILabel *)durationLabel {
    if (!_durationLabel) {
        _durationLabel = [[UILabel alloc] init];
        _durationLabel.textColor = [UIColor whiteColor];
        _durationLabel.font = [UIFont systemFontOfSize:12];
        _durationLabel.text = @"00:00";
    }
    return _durationLabel;
}

- (PLVProgressSlider *)progressSlider {
    if (!_progressSlider) {
        _progressSlider = [[PLVProgressSlider alloc] init];
        _progressSlider.delegate = self;
        _progressSlider.slider.minimumTrackTintColor = PLV_UIColorFromRGB(@"6DA7FF");
        [_progressSlider.slider setThumbImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_skin_slider_thumbimage"] forState:UIControlStateNormal];
    }
    return _progressSlider;
}

- (PLVLWDocumentPageTool *)documentPageTool {
    if (!_documentPageTool &&
        self.roomData.channelType == PLVChannelTypePPT &&
        self.roomData.menuInfo.viewerPptTurningEnabled) {
        _documentPageTool = [[PLVLWDocumentPageTool alloc] init];
        _documentPageTool.delegate = self;
    }
    return _documentPageTool;
}

#pragma mark - Button Action

- (void)playButtonAction:(UIButton *)sender{
    if ([sender isSelected]) {
        [sender setSelected:NO];
        if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinViewPlayButtonClicked:wannaPlay:)]) {
            [self.baseDelegate plvLWBaseSkinViewPlayButtonClicked:self wannaPlay:NO];
        }
    } else {
        [sender setSelected:YES];
        if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinViewPlayButtonClicked:wannaPlay:)]) {
            [self.baseDelegate plvLWBaseSkinViewPlayButtonClicked:self wannaPlay:YES];
        }
    }
}

- (void)danmuButtonAction:(UIButton *)sender {
    sender.selected = !sender.selected;
    if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinViewDanmuButtonClicked:wannaShowDanmu:)]) {
        BOOL wannaShowDanmu = sender.selected;
        [self.baseDelegate plvLWBaseSkinViewDanmuButtonClicked:self wannaShowDanmu:wannaShowDanmu];
    }
}

- (void)fullScreenButtonAction:(UIButton *)sender{
    if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinViewFullScreenOpenButtonClicked:)]) {
        [self.baseDelegate plvLWBaseSkinViewFullScreenOpenButtonClicked:self];
    }
}

- (void)refreshButtonAction:(UIButton *)sender{
    if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinViewRefreshButtonClicked:)]) {
        [self.baseDelegate plvLWBaseSkinViewRefreshButtonClicked:self];
    }
}

#pragma mark - Gesture Getter

- (UITapGestureRecognizer *)tapGR {
    if (!_tapGR) {
        _tapGR = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapGestureAction:)];
        _tapGR.delegate = self;
        [_tapGR requireGestureRecognizerToFail:self.doubleTapGR];
    }
    return _tapGR;
}

- (UIPanGestureRecognizer *)panGR {
    if (!_panGR) {
        _panGR = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panGestureAction:)];
        _panGR.delegate = self;
    }
    return _panGR;
}

- (UITapGestureRecognizer *)doubleTapGR {
    if (!_doubleTapGR) {
        _doubleTapGR = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(doubleTapGestureAction:)];
        _doubleTapGR.numberOfTapsRequired = 2;
        _doubleTapGR.delegate = self;
    }
    return _doubleTapGR;
}

#pragma mark - Gesture Action
- (void)tapGestureAction:(UITapGestureRecognizer *)tapGR {
    [self controlsSwitchShowStatusWithAnimation:!self.skinShow];
}

- (void)doubleTapGestureAction:(UITapGestureRecognizer *)doubleTapGR{
    BOOL wannaPlay = !self.playButton.selected;
    self.playButton.selected = wannaPlay;
    if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinViewPlayButtonClicked:wannaPlay:)]) {
        [self.baseDelegate plvLWBaseSkinViewPlayButtonClicked:self wannaPlay:wannaPlay];
    }
    if (!self.skinShow) {
        [self controlsSwitchShowStatusWithAnimation:!self.skinShow];
    }
}

- (void)panGestureAction:(UIPanGestureRecognizer *)panGR {
    if (![self shouldHandleMediaAdjustGesture]) {
        [self cleanMediaAdjustHUD];
        return;
    }

    CGFloat viewHeight = CGRectGetHeight(self.bounds);
    if (viewHeight <= 0) {
        return;
    }

    CGPoint location = [panGR locationInView:self];
    CGPoint translation = [panGR translationInView:self];
    // 上滑增大，下滑减小
    CGFloat delta = -translation.y / viewHeight;

    if (panGR.state == UIGestureRecognizerStateBegan) {
        BOOL adjustBrightness = (location.x <= CGRectGetWidth(self.bounds) * 0.5);
        self.panAdjustType = adjustBrightness ? PLVLWPanAdjustTypeBrightness : PLVLWPanAdjustTypeVolume;
        UISlider *volumeSlider = [self fetchSystemVolumeSlider];
        self.panBeginValue = adjustBrightness ? UIScreen.mainScreen.brightness : (volumeSlider ? volumeSlider.value : [AVAudioSession sharedInstance].outputVolume);
        if (adjustBrightness) {
            [self showAdjustViewWithTitle:@"亮度" value:self.panBeginValue];
        } else {
            [self hideAdjustViews];
        }
    } else if (panGR.state == UIGestureRecognizerStateChanged) {
        CGFloat value = MIN(MAX(self.panBeginValue + delta, 0.0), 1.0);
        if (self.panAdjustType == PLVLWPanAdjustTypeBrightness) {
            UIScreen.mainScreen.brightness = value;
            [self showAdjustViewWithTitle:@"亮度" value:value];
        } else {
            UISlider *volumeSlider = [self fetchSystemVolumeSlider];
            [volumeSlider setValue:value animated:NO];
            [volumeSlider sendActionsForControlEvents:UIControlEventValueChanged];
        }
    } else if (panGR.state == UIGestureRecognizerStateEnded ||
               panGR.state == UIGestureRecognizerStateCancelled ||
               panGR.state == UIGestureRecognizerStateFailed) {
        [self scheduleHideAdjustViews];
    }
}

#pragma mark Animation
- (void)controlsSwitchShowStatusWithAnimation:(BOOL)showStatus{
    if (self.skinShow == showStatus) {
        PLV_LOG_ERROR(PLVConsoleLogModuleTypePlayer,@"PLVLWBaseSkinView[%@] - controlsSwitchShowAnimationWithShow failed , state is same",NSStringFromClass(self.class));
        return;
    }

    self.skinShow = showStatus;
    CGFloat alpha = self.skinShow ? 1.0 : 0.0;
    __weak typeof(self) weakSelf = self;
    void (^animationBlock)(void) = ^{
        if (!weakSelf) {
            return;
        }
        weakSelf.topShadowLayer.opacity = alpha;
        weakSelf.bottomShadowLayer.opacity = alpha;
        for (UIView * subview in weakSelf.subviews) {
//            if ([subview isKindOfClass:PLVLWMediaCountdownTimeView.class] || [subview isKindOfClass:PLVLWMediaProgressView.class]) {
//                continue;
//            }
            subview.alpha = alpha;
        }
    };
    [UIView animateWithDuration:0.3 animations:animationBlock completion:^(BOOL finished) {
        if (finished) {
            [self autoHideSkinView];
        }
    }];
}

- (void)autoHideSkinView {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(controlsSwitchHideStatus) object:nil];
    [self performSelector:@selector(controlsSwitchHideStatus) withObject:nil afterDelay:2.5];
}

- (void)controlsSwitchHideStatus {
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    if (!self.hidden && self.skinShow) {
        [self controlsSwitchShowStatusWithAnimation:NO];
    }
}

#pragma mark Setter
- (void)setSkinShow:(BOOL)skinShow{
    BOOL didChanged = (_skinShow != skinShow);
    _skinShow = skinShow;
    if (didChanged) {
        if ([self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinView:didChangedSkinShowStatus:)]) {
            [self.baseDelegate plvLWBaseSkinView:self didChangedSkinShowStatus:_skinShow];
        }
    }
}
#pragma mark - UIGestureRecognizerDelegate

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    CGPoint point = [touch locationInView:self];
    UIView *touchView = [self hitTest:point withEvent:nil];

    if ([self shouldIgnoreSkinGestureForTouchView:touchView]) {
        return NO;
    }
    return YES;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    if (gestureRecognizer == self.panGR) {
        if (![self shouldHandleMediaAdjustGesture]) {
            return NO;
        }
        CGPoint velocity = [self.panGR velocityInView:self];
        return ABS(velocity.y) > ABS(velocity.x);
    }
    return YES;
}

#pragma mark - 工具方法
+ (BOOL)checkView:(UIView *)otherView canBeHandlerForTouchPoint:(CGPoint)point onSkinView:(nonnull PLVLWBaseSkinView *)skinView{
    BOOL otherViewCanBeHandler = NO;
    if (otherView.hidden != YES && otherView.alpha > 0 && otherView.userInteractionEnabled) {
        CGPoint convertPoint = [skinView convertPoint:point toView:otherView.superview];
        otherViewCanBeHandler = CGRectContainsPoint(otherView.frame, convertPoint);
    }
    return otherViewCanBeHandler;
}

- (BOOL)shouldIgnoreSkinGestureForTouchView:(UIView *)touchView {
    UIView *view = touchView;
    while (view && view != self) {
        if ([view isKindOfClass:[UIControl class]] ||
            [view isKindOfClass:[UISlider class]] ||
            view.gestureRecognizers.count > 0) {
            return YES;
        }
        view = view.superview;
    }
    return NO;
}

- (MPVolumeView *)systemVolumeView {
    if (!_systemVolumeView) {
        _systemVolumeView = [[MPVolumeView alloc] initWithFrame:CGRectMake(-100, -100, 1, 1)];
        _systemVolumeView.showsRouteButton = NO;
        _systemVolumeView.alpha = 0.01;
        _systemVolumeView.userInteractionEnabled = NO;
    }
    return _systemVolumeView;
}

- (UISlider *)fetchSystemVolumeSlider {
    [self.systemVolumeView setNeedsLayout];
    [self.systemVolumeView layoutIfNeeded];
    for (UIView *subview in self.systemVolumeView.subviews) {
        if ([subview isKindOfClass:[UISlider class]]) {
            return (UISlider *)subview;
        }
    }
    return nil;
}

- (BOOL)shouldHandleMediaAdjustGesture {
    return self.mediaAdjustGestureEnabled;
}

- (PLVLWMediaAdjustView *)mediaAdjustView {
    if (!_mediaAdjustView) {
        _mediaAdjustView = [[PLVLWMediaAdjustView alloc] initWithTitle:@"亮度"];
        _mediaAdjustView.userInteractionEnabled = NO;
    }
    return _mediaAdjustView;
}

- (void)showAdjustViewWithTitle:(NSString *)title value:(CGFloat)value {
    UIView *targetView = self.superview;
    if (!targetView || CGRectIsEmpty(targetView.bounds)) {
        return;
    }
    if (self.mediaAdjustView.superview != targetView) {
        [targetView addSubview:self.mediaAdjustView];
    }
    [self.mediaAdjustView updateTitle:title];
    self.mediaAdjustView.center = CGPointMake(CGRectGetMidX(targetView.bounds), CGRectGetMidY(targetView.bounds));
    [self.mediaAdjustView updateValue:value];
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(hideAdjustViews) object:nil];
    [UIView animateWithDuration:0.2 animations:^{
        self.mediaAdjustView.alpha = 1.0;
    }];
    [self scheduleHideAdjustViews];
}

- (void)scheduleHideAdjustViews {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(hideAdjustViews) object:nil];
    [self performSelector:@selector(hideAdjustViews) withObject:nil afterDelay:1.2];
}

- (void)hideAdjustViews {
    PLVLWMediaAdjustView *adjustView = _mediaAdjustView;
    if (!adjustView) {
        return;
    }
    [UIView animateWithDuration:0.25 animations:^{
        adjustView.alpha = 0.0;
    } completion:^(BOOL finished) {
        [adjustView removeFromSuperview];
    }];
}

- (void)cleanMediaAdjustHUD {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(hideAdjustViews) object:nil];
    [_mediaAdjustView.layer removeAllAnimations];
    _mediaAdjustView.alpha = 0.0;
    [_mediaAdjustView removeFromSuperview];
}

#pragma mark - Public (Playback Progress)

- (void)updatePlaybackProgress:(CGFloat)downloadProgress
                playedProgress:(CGFloat)playedProgress
                      duration:(NSTimeInterval)duration
                currentTimeStr:(NSString *)currentTimeStr
                   durationStr:(NSString *)durationStr {
    if (self.skinViewType != PLVLWBaseSkinViewTypePlayback) {
        return;
    }
    self.videoDuration = duration;
    self.currentTimeLabel.text = currentTimeStr ?: @"00:00";
    self.durationLabel.text = durationStr ?: @"00:00";
    [self.progressSlider setProgressWithCachedProgress:downloadProgress playedProgress:playedProgress];
}

- (void)setupDocumentPageNumber:(NSUInteger)pageNumber totalPage:(NSUInteger)totalPage maxNextNumber:(NSUInteger)maxNextNumber {
    [self.documentPageTool setupPageNumber:pageNumber totalPage:totalPage maxNextNumber:maxNextNumber];
}

- (void)setupMainSpeakerPPTOnMain:(BOOL)mainSpeakerPPTOnMain {
    [self.documentPageTool setupMainSpeakerPPTOnMain:mainSpeakerPPTOnMain];
}

#pragma mark - PLVProgressSliderDelegate

- (void)plvProgressSlider:(PLVProgressSlider *)progressSlider sliderDragingProgressChange:(CGFloat)currentSliderProgress {
    NSTimeInterval scrubTime = currentSliderProgress * self.videoDuration;
    if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinViewProgressViewPaned:scrubTime:)]) {
        [self.baseDelegate plvLWBaseSkinViewProgressViewPaned:self scrubTime:scrubTime];
    }
}

- (void)plvProgressSlider:(PLVProgressSlider *)progressSlider sliderDragEnd:(CGFloat)currentSliderProgress {
    if (self.baseDelegate && [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinView:sliderDragEnd:)]) {
        [self.baseDelegate plvLWBaseSkinView:self sliderDragEnd:currentSliderProgress];
    }
}

#pragma mark - PLVLWDocumentPageToolDelegate

- (void)documentPageTool:(PLVLWDocumentPageTool *)documentPageTool didChangePageWithType:(PLVChangePPTPageType)type {
    if (self.baseDelegate &&
        [self.baseDelegate respondsToSelector:@selector(plvLWBaseSkinView:didChangePageWithType:)]) {
        [self.baseDelegate plvLWBaseSkinView:self didChangePageWithType:type];
    }
}

@end
