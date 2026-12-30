//
//  PLVLWLandscapeSkinView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/6.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLandscapeSkinView.h"
#import "DocumentTool/PLVLWDocumentPageTool.h"
#import "PLVLWLockScreenView.h"
#import "PLVLWLandscapeChatGuide.h"
#import "PLVLWLandscapeLikeView.h"
#import "PLVLWLandscapeBottomToolBar.h"
#import "PLVLWLandscapeTopToolView.h"
#import "PLVLWUtils.h"

static const CGFloat kPLVLWLockButtonSize = 36.0;
static const CGFloat kPLVLWLockButtonMargin = 16.0;

@interface PLVLWLandscapeSkinView () <
PLVLWLandscapeLikeViewDelegate,
PLVLWLandscapeBottomToolBarDelegate,
PLVLWLandscapeTopToolViewDelegate,
PLVLWLockScreenViewDelegate
>

@property (nonatomic, strong) UIButton *backButton;
@property (nonatomic, strong) UIButton *lockScreenButton;
@property (nonatomic, strong) PLVLWLockScreenView *lockScreenView;

@property (nonatomic, assign) BOOL isPlaying;
@property (nonatomic, assign) BOOL isDanmuOpen;
@property (nonatomic, assign, readwrite) BOOL screenLocked;
@property (nonatomic, assign) BOOL bottomToolBarVisible;

@end

@implementation PLVLWLandscapeSkinView

#pragma mark - [Life Cycle]

- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    self = [super initWithRoomData:roomData];
    if (self) {
        self.bottomToolBarVisible = YES;
        [self setupLandscapeUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat buttonSize = 36.0;
    CGFloat start_x = 20.0;
    BOOL isPlayback = self.roomData.videoType == PLVChannelVideoType_Playback;

    // 返回按钮布局
    self.backButton.frame = CGRectMake(start_x, 20, buttonSize, buttonSize);

    // 顶部工具栏布局
    CGFloat topToolViewHeight = 90;
    self.topToolView.frame = CGRectMake(0, 0, self.bounds.size.width, topToolViewHeight);

    // 底部工具栏布局
    CGFloat toolBarHeight = 90;
    self.bottomToolBar.frame = CGRectMake(0,
                                         self.bounds.size.height - toolBarHeight,
                                         self.bounds.size.width,
                                         toolBarHeight);

    CGFloat documentToolAnchorY = CGRectGetMinY(self.bottomToolBar.frame);
    if (isPlayback) {
        CGFloat progressHeight = 20.0;
        CGFloat progressBottomPadding = 8.0;
        CGFloat progressVerticalOffset = 14.0;
        CGFloat progressY = CGRectGetMinY(self.bottomToolBar.frame) - progressBottomPadding - progressHeight + progressVerticalOffset;
        CGFloat timeLabelWidth = 44.0;
        CGFloat timeLabelHeight = 14.0;
        CGFloat timeLabelY = progressY + (progressHeight - timeLabelHeight) / 2.0;
        CGFloat horizontalMargin = 16.0;
        CGFloat currentTimeX = horizontalMargin;
        CGFloat durationX = CGRectGetWidth(self.bounds) - horizontalMargin - timeLabelWidth;

        self.currentTimeLabel.frame = CGRectMake(currentTimeX, timeLabelY, timeLabelWidth, timeLabelHeight);
        self.durationLabel.frame = CGRectMake(durationX, timeLabelY, timeLabelWidth, timeLabelHeight);
        self.durationLabel.textAlignment = NSTextAlignmentRight;

        CGFloat sliderX = CGRectGetMaxX(self.currentTimeLabel.frame) + 8.0;
        CGFloat sliderMaxX = CGRectGetMinX(self.durationLabel.frame) - 8.0;
        self.progressSlider.frame = CGRectMake(sliderX, progressY, MAX(sliderMaxX - sliderX, 0), progressHeight);

        documentToolAnchorY = CGRectGetMinY(self.progressSlider.frame);
    }

    CGFloat documentToolHeight = 36.0;
    CGFloat documentToolPadding = 8.0;
    CGFloat documentToolWidth = self.documentPageTool.viewWidth;
    self.documentPageTool.frame = CGRectMake((CGRectGetWidth(self.bounds) - documentToolWidth) / 2.0,
                                             documentToolAnchorY - documentToolHeight - documentToolPadding,
                                             documentToolWidth,
                                             documentToolHeight);

    // 锁屏按钮布局（左侧竖直居中，考虑刘海屏安全区）
    CGFloat centerY = CGRectGetMidY(self.bounds);
    CGFloat leftMargin = kPLVLWLockButtonMargin;
    if (@available(iOS 11.0, *)) {
        leftMargin += self.safeAreaInsets.left;
    }
    CGFloat lockBtnX = leftMargin + kPLVLWLockButtonSize / 2;
    self.lockScreenButton.center = CGPointMake(lockBtnX, centerY);
    self.lockScreenButton.bounds = CGRectMake(0, 0, kPLVLWLockButtonSize, kPLVLWLockButtonSize);

    // 锁屏视图铺满
    self.lockScreenView.frame = self.bounds;
}

- (void)setupLandscapeUI {

    // 添加顶部工具栏
    [self addSubview:self.topToolView];
    [self.topToolView setPlayRateButtonHidden:(self.roomData.videoType == PLVChannelVideoType_Live)];

    // 添加所有子视图
    [self addSubview:self.backButton];

    // 添加底部工具栏
    [self addSubview:self.bottomToolBar];

    if (self.roomData.videoType == PLVChannelVideoType_Playback) {
        [self addSubview:self.currentTimeLabel];
        [self addSubview:self.durationLabel];
        [self addSubview:self.progressSlider];
    }

    // 锁屏按钮
    [self addSubview:self.lockScreenButton];

    // 锁屏视图（初始隐藏，锁屏时显示）
    [self addSubview:self.lockScreenView];
    self.lockScreenView.hidden = YES;
    self.lockScreenView.alpha = 0;
}

#pragma mark - [ PUBLIC METHOD ]
- (void)addAnchorInfoView:(UIView *)view{
    [self.topToolView addAnchorInfoView:view];
}

- (void)addTopToolView:(UIView *)view{
    [self.topToolView addTopToolView:view];
}

#pragma mark - PLVLWLandscapeLikeViewDelegate

- (void)likeViewDidClick:(PLVLWLandscapeLikeView *)likeView {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapLikeButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapLikeButton:nil];
    }
}

#pragma mark - PLVLWLandscapeBottomToolBarDelegate

/// 点击播放/暂停按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapPlayButton:(UIButton *)playButton {
    BOOL isPlaying = playButton.selected;
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapPlayButton:isPlaying:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapPlayButton:playButton isPlaying:isPlaying];
    }
}

/// 点击弹幕开关按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapDanmuButton:(UIButton *)danmuButton {
    BOOL isOpen = danmuButton.selected;
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapDanmuButton:isOpen:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapDanmuButton:danmuButton isOpen:isOpen];
    }
}

/// 点击弹幕设置按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapDanmuSettingButton:(UIButton *)danmuSettingButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapDanmuSettingButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapDanmuSettingButton:danmuSettingButton];
    }
}

/// 点击发送弹幕按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapSendDanmu:(PLVLWLandscapeChatGuide *)sendDanmu{
    if (!self.isDanmuOpen) {
        return;
    }
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapSendDanmuButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapSendDanmuButton:sendDanmu];
    }
}

/// 点击发送弹幕表情按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapEmojiButton:(UIButton *)emojiButton {
    if (!self.isDanmuOpen) {
        return;
    }
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapEmojiButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapEmojiButton:emojiButton];
    }
}

/// 点击更多按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapMoreButton:(UIButton *)moreButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapMoreButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapMoreButton:moreButton];
    }
}

/// 点击连麦按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapLinkMicButton:(UIButton *)linkmicButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapCallButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapCallButton:linkmicButton];
    }
}

/// 点击打赏按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapRewardButton:(UIButton *)rewardButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapRewardButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapRewardButton:rewardButton];
    }
}

/// 点击点赞按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapLikeButton:(PLVLWLandscapeLikeView *)likeButton {
    // 1. 本地播放点赞动画
    [self showLikeAnimationAtView:likeButton];

    // 2. 业务逻辑回调
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapLikeButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapLikeButton:likeButton];
    }
}

/// 点击商城按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapShoppingButton:(UIButton *)shoppingButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapShopButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapShopButton:shoppingButton];
    }
}

/// 点击刷新按钮
- (void)plvLWLandscapeBottomToolBar:(PLVLWLandscapeBottomToolBar *)toolBar didTapRefreshButton:(UIButton *)refreshButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapRefreshButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapRefreshButton:refreshButton];
    }
}

#pragma mark - PLVLWLandscapeTopToolViewDelegate

- (void)plvLWLandscapeTopToolView:(PLVLWLandscapeTopToolView *)topToolView didTapPlayRateButton:(UIButton *)playRateButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapPlayRateButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapPlayRateButton:playRateButton];
    }
}

- (void)plvLWLandscapeTopToolView:(PLVLWLandscapeTopToolView *)topToolView didTapQualityButton:(UIButton *)qualityButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapQualityButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapQualityButton:qualityButton];
    }
}

- (void)plvLWLandscapeTopToolView:(PLVLWLandscapeTopToolView *)topToolView didTapMoreButton:(UIButton *)moreButton {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapMoreButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapMoreButton:moreButton];
    }
}

#pragma mark - Getters

- (UIButton *)backButton {
    if (!_backButton) {
        _backButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_backButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_icon_back_image"] forState:UIControlStateNormal];
        [_backButton addTarget:self action:@selector(backButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _backButton;
}

- (PLVLWLandscapeTopToolView *)topToolView {
    if (!_topToolView) {
        _topToolView = [[PLVLWLandscapeTopToolView alloc] init];
        _topToolView.delegate = self;
    }
    return _topToolView;
}

- (PLVLWLandscapeBottomToolBar *)bottomToolBar {
    if (!_bottomToolBar) {
        _bottomToolBar = [[PLVLWLandscapeBottomToolBar alloc] init];
        _bottomToolBar.delegate = self;
    }
    return _bottomToolBar;
}

- (UIButton *)lockScreenButton {
    if (!_lockScreenButton) {
        _lockScreenButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_lockScreenButton setImage:[self unlockIconImage] forState:UIControlStateNormal];
        [_lockScreenButton setImage:[self lockIconImage] forState:UIControlStateSelected];
        _lockScreenButton.selected = self.screenLocked;
        [_lockScreenButton addTarget:self action:@selector(lockScreenButtonAction:) forControlEvents:UIControlEventTouchUpInside];
        _lockScreenButton.accessibilityLabel = @"锁屏";
    }
    return _lockScreenButton;
}

- (PLVLWLockScreenView *)lockScreenView {
    if (!_lockScreenView) {
        _lockScreenView = [[PLVLWLockScreenView alloc] initWithFrame:CGRectZero];
        _lockScreenView.delegate = self;
    }
    return _lockScreenView;
}

- (UIImage *)lockIconImage {
    UIImage *img = [PLVLWUtils imageForWatchResource:@"plvlw_skin_lock_icon"];
    if (img) return img;
    return [PLVLWUtils imageForWatchResource:@"plvlw_skin_lock_icon"];
}

- (UIImage *)unlockIconImage {
    UIImage *img = [PLVLWUtils imageForWatchResource:@"plvlw_skin_unlock_icon"];
    if (img) return img;
    return [PLVLWUtils imageForWatchResource:@"plvlw_skin_unlock_icon"];
}

#pragma mark - Lock Screen

- (void)lockScreenButtonAction:(UIButton *)sender {
    [self enterLockScreen];
}

- (void)enterLockScreen {
    if (self.screenLocked) return;

    _screenLocked = YES;
    self.lockScreenButton.selected = YES;
    [self updateSkinComponentsVisibility];

    self.lockScreenView.hidden = NO;
    self.lockScreenView.userInteractionEnabled = YES;
    [self.lockScreenView setShow:YES animated:NO];

    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:screenLockedDidChange:)]) {
        [self.delegate plvLWLandscapeSkinView:self screenLockedDidChange:YES];
    }
}

- (void)exitLockScreen {
    if (!self.screenLocked) return;

    _screenLocked = NO;
    self.lockScreenButton.selected = NO;
    self.lockScreenView.hidden = YES;
    self.lockScreenView.userInteractionEnabled = NO;
    [self.lockScreenView cancelAutoHide];

    [self updateSkinComponentsVisibility];

    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:screenLockedDidChange:)]) {
        [self.delegate plvLWLandscapeSkinView:self screenLockedDidChange:NO];
    }
}

- (void)updateSkinComponentsVisibility {
    BOOL show = !self.screenLocked;
    CGFloat alpha = show ? 1.0 : 0.0;

    self.backButton.hidden = !show;
    self.backButton.alpha = alpha;
    self.lockScreenButton.hidden = !show;
    self.lockScreenButton.alpha = alpha;
    self.topToolView.hidden = !show;
    self.topToolView.alpha = alpha;
    self.bottomToolBar.hidden = !(show && self.bottomToolBarVisible);
    self.bottomToolBar.alpha = self.bottomToolBar.hidden ? 0.0 : alpha;

    self.topShadowLayer.opacity = alpha;
    self.bottomShadowLayer.opacity = alpha;
    self.playButton.hidden = !show;
    self.playButton.alpha = alpha;
    self.danmuButton.hidden = !show;
    self.danmuButton.alpha = alpha;
    self.fullScreenButton.hidden = !show;
    self.fullScreenButton.alpha = alpha;
    self.refreshButton.hidden = !show;
    self.refreshButton.alpha = alpha;
    self.currentTimeLabel.hidden = !(show && self.roomData.videoType == PLVChannelVideoType_Playback);
    self.currentTimeLabel.alpha = self.currentTimeLabel.hidden ? 0.0 : alpha;
    self.durationLabel.hidden = !(show && self.roomData.videoType == PLVChannelVideoType_Playback);
    self.durationLabel.alpha = self.durationLabel.hidden ? 0.0 : alpha;
    self.progressSlider.hidden = !(show && self.roomData.videoType == PLVChannelVideoType_Playback);
    self.progressSlider.alpha = self.progressSlider.hidden ? 0.0 : alpha;
    self.documentPageTool.alpha = alpha;
}

- (void)setBottomToolBarVisible:(BOOL)visible {
    if (_bottomToolBarVisible == visible) {
        return;
    }
    _bottomToolBarVisible = visible;
    [self updateSkinComponentsVisibility];
}

- (void)unlockScreenIfNeeded {
    if (self.screenLocked) {
        [self exitLockScreen];
    }
}

#pragma mark - PLVLWLockScreenViewDelegate

- (void)plvLWLockScreenViewDidTapUnlockButton:(PLVLWLockScreenView *)lockScreenView {
    [self exitLockScreen];
}

#pragma mark - Action

- (void)backButtonAction {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapBackButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapBackButton:self.backButton];
    }
}

- (void)moreButtonAction {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapMoreButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapMoreButton:nil];
    }
}

- (void)playRateButtonAction {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapPlayRateButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapPlayRateButton:nil];
    }
}

- (void)qualityButtonAction {
    if ([self.delegate respondsToSelector:@selector(plvLWLandscapeSkinView:didTapQualityButton:)]) {
        [self.delegate plvLWLandscapeSkinView:self didTapQualityButton:nil];
    }
}

#pragma mark - Public Method

- (void)updatePlayState:(BOOL)isPlaying {
    self.isPlaying = isPlaying;
    self.playButton.selected = isPlaying;

    // 同步底部工具栏播放按钮状态
    [self.bottomToolBar updatePlayButtonState:isPlaying];
}

- (void)updateDanmuState:(BOOL)isOpen {
    self.isDanmuOpen = isOpen;

    // 同步底部工具栏弹幕按钮状态
    [self.bottomToolBar updateDanmuButtonState:isOpen];
}

- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus {
    [self.bottomToolBar updateLinkMicButtonStatus:linkMicStatus];
}

- (void)updatePlayRate:(CGFloat)rate {
    NSString *numberString = [NSString stringWithFormat:@"%.2f", rate];
    while ([numberString containsString:@"."] && ([numberString hasSuffix:@"0"] || [numberString hasSuffix:@"."])) {
        numberString = [numberString substringToIndex:numberString.length - 1];
    }
    NSString *rateString = [NSString stringWithFormat:@"%@x", numberString];
    [self.topToolView updatePlayRateTitle:rateString];
}

- (void)updateQuality:(NSString *)quality {
    [self.topToolView updateQualityTitle:quality];
}

- (void)showBulletinRedDot:(BOOL)show {

}

// 设置弹幕设置按钮是否可见
- (void)setDanmuSetButtonHidden:(BOOL)hidden {
}

// 设置弹幕设置按钮是否可用
- (void)setDanmuSetButtonEnabled:(BOOL)enabled {
}

// 更新点赞数
- (void)updateLikeCount:(NSInteger)count {
    [self.bottomToolBar updateLikeCount:count];
}

#pragma mark - 点赞动画

/// 在指定视图位置显示点赞动画 (Adapted from PLVLWChatroomView's likeAnimation)
- (void)showLikeAnimationAtView:(UIView *)likeButton {
    CGRect originRect;
    if (likeButton) {
        // 将点赞按钮的bounds转换到皮肤视图的坐标系中
        originRect = [likeButton.superview convertRect:likeButton.bounds toView:self];
    } else {
        // 如果点赞按钮为空，使用默认位置（皮肤视图右下角）
        CGFloat defaultX = self.bounds.size.width - 50; // 可根据需要调整
        CGFloat defaultY = self.bounds.size.height - 50; // 可根据需要调整
        originRect = CGRectMake(defaultX, defaultY, 36, 36); // 默认大小
    }

    // 随机选择点赞动画图片
    NSArray *imageNames = @[@"plvlw_chatroom_reward_pen",@"plvlw_chatroom_reward_rainbow",@"plvlw_chatroom_reward_wing",
          @"plvlw_chatroom_reward_like",@"plvlw_chatroom_reward_luck_money",@"plvlw_chatroom_reward_bell",
          @"plvlw_chatroom_reward_flower",@"plvlw_chatroom_reward_balloon",@"plvlw_chatroom_reward_star",@"plvlw_chatroom_reward_book"];
    NSString *imageName = imageNames[arc4random() % imageNames.count];

    // 获取点赞动画图片
    UIImage *image = [PLVLWUtils imageForWatchResource:imageName];
    if (!image) { // 如果找不到指定图片，使用默认点赞图标
        image = [PLVLWUtils imageForWatchResource:@"plvlw_like_icon"];
    }

    // 创建并设置动画图片视图
    UIImageView *imageView = [[UIImageView alloc] initWithImage:image];
    // 调整初始位置，使其在originRect中居中
    imageView.frame = CGRectMake(originRect.origin.x + (CGRectGetWidth(originRect) - 20) / 2, // 水平居中
                                 originRect.origin.y + (CGRectGetHeight(originRect) - 20) / 2, // 垂直居中
                                 20, 20); // 固定大小

    // 确保动画显示在皮肤视图其他元素之上
    [self addSubview:imageView];

    // 放大动画
    CABasicAnimation *imageScaleAnimation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    imageScaleAnimation.toValue = @(1.5);
    imageScaleAnimation.duration = 0.3;
    imageScaleAnimation.removedOnCompletion = NO;
    imageScaleAnimation.fillMode = kCAFillModeForwards;
    [imageView.layer addAnimation:imageScaleAnimation forKey:@"scale-animation"];

    // 曲线动画
    CAKeyframeAnimation *curveAnimation = [CAKeyframeAnimation animationWithKeyPath:@"position"];
    curveAnimation.duration = 1.5;

    // 计算动画终点位置
    CGFloat finishX = imageView.center.x + (arc4random() % 130) - 65; // 按钮周围随机X偏移
    CGFloat finishY = imageView.center.y - 150 - (arc4random() % 50); // 向上移动

    // 创建贝塞尔曲线路径，使动画更平滑
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:imageView.center];
    // 添加控制点使曲线向上向外
    CGPoint controlPoint1 = CGPointMake(imageView.center.x + ((finishX - imageView.center.x) * 0.25) + (arc4random_uniform(2) == 0 ? -30 : 30), // X控制点带随机性
                                       imageView.center.y + ((finishY - imageView.center.y) * 0.75) - 50); // Y控制点，偏向向上
    [path addQuadCurveToPoint:CGPointMake(finishX, finishY) controlPoint:controlPoint1];
    curveAnimation.path = path.CGPath;

    [imageView.layer addAnimation:curveAnimation forKey:@"curve-animation"];

    // 淡出并移除
    [UIView animateWithDuration:0.3 delay:1.2 options:UIViewAnimationOptionCurveLinear animations:^{
        imageView.alpha = 0.0;
    } completion:^(BOOL finished) {
        [imageView removeFromSuperview];
    }];
}

@end
