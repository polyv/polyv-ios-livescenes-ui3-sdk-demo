//
//  PLVLWLandscapeBottomToolBar.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLandscapeBottomToolBar.h"
#import "PLVMultiLanguageManager.h"
#import "PLVLWLandscapeChatGuide.h"
#import "PLVLWUtils.h"
#import "PLVLinkMicPresenter.h"


/// UI Constants
static const CGFloat kPLVLWButtonSpacing = 8.0;
static const CGFloat kPLVLWButtonWidth = 36.0;
static const CGFloat kPLVLWButtonEdgeMargin = 16.0;
static const CGFloat kPLVLWBadgeLabelHeight = 16.0;
static const CGFloat kPLVLWShoppingBadgeFontSize = 10.0;

@interface PLVLWLandscapeBottomToolBar () <PLVLWLandscapeChatGuideDelegate,
PLVLWLandscapeLikeViewDelegate>

@property (nonatomic, strong) UIView *leftContainerView;
@property (nonatomic, strong) UIView *rightContainerView;

#pragma mark UI Elements
/// 暂停/播放 按钮
@property (nonatomic, strong) UIButton *playButton;
/// 刷新 按钮
@property (nonatomic, strong) UIButton *refreshButton;
/// 弹幕开关 按钮
@property (nonatomic, strong) UIButton *danmuButton;
/// 弹幕设置 按钮 (示意，图片中图标不清晰，暂用占位图)
@property (nonatomic, strong) UIButton *danmuSettingButton;
/// 发送弹幕 按钮
@property (nonatomic, strong) PLVLWLandscapeChatGuide *sendDanmuButton;

/// 更多 按钮
@property (nonatomic, strong) UIButton *moreButton;
/// 连麦 按钮
@property (nonatomic, strong) UIButton *linkmicButton;
/// 礼物 按钮
@property (nonatomic, strong) UIButton *rewardButton;
/// 点赞 按钮
@property (nonatomic, strong) PLVLWLandscapeLikeView *likeButtonView;
/// 商品 按钮 (带角标)
@property (nonatomic, strong) UIButton *shoppingButton;

@end

@implementation PLVLWLandscapeBottomToolBar

#pragma mark - [Life Cycle]

- (instancetype)initWithFrame:(CGRect)frame{
    if (self = [super initWithFrame:frame]){
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    // 获取视图的宽高
    CGFloat viewWidth = CGRectGetWidth(self.bounds);
    CGFloat viewHeight = CGRectGetHeight(self.bounds);

    // 计算底部安全区域填充
    CGFloat bottomPadding = 0;
    if (@available(iOS 11.0, *)) {
        bottomPadding = self.safeAreaInsets.bottom;
    }

    // 计算内容高度和按钮的Y坐标位置
    CGFloat contentHeight = viewHeight - bottomPadding;
    CGFloat buttonY = (contentHeight - kPLVLWButtonWidth) / 2.0;

    // --- 左侧容器布局 ---
    // 计算左侧容器宽度（包含所有按钮和间距）
    CGFloat leftContainerWidth = kPLVLWButtonWidth * 6 + kPLVLWButtonSpacing * 5;
    self.leftContainerView.frame = CGRectMake(kPLVLWButtonEdgeMargin, 0, leftContainerWidth, contentHeight);

    // 布局左侧容器中的按钮
    CGFloat leftCurrentX = 0;

    // 播放按钮布局
    self.playButton.frame = CGRectMake(leftCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
    leftCurrentX += kPLVLWButtonWidth + kPLVLWButtonSpacing;

    // 刷新按钮
    self.refreshButton.frame = CGRectMake(leftCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
    leftCurrentX += kPLVLWButtonWidth + kPLVLWButtonSpacing;

    // 弹幕开关按钮布局
    self.danmuButton.frame = CGRectMake(leftCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
    leftCurrentX += kPLVLWButtonWidth + kPLVLWButtonSpacing;

    // 弹幕设置按钮布局
    self.danmuSettingButton.frame = CGRectMake(leftCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
    leftCurrentX += kPLVLWButtonWidth + kPLVLWButtonSpacing;

    // 发送弹幕按钮布局
    self.sendDanmuButton.frame = CGRectMake(leftCurrentX, buttonY, 130, 36);

    // --- 右侧容器布局 ---
    // 连麦、礼物、点赞、商品 共 4 个按钮（横屏更多按钮在顶部已实现）
    CGFloat rightContainerWidth = kPLVLWButtonWidth * 4 + (kPLVLWButtonSpacing * 3);
    self.rightContainerView.frame = CGRectMake(viewWidth - rightContainerWidth - kPLVLWButtonEdgeMargin,
                                              0,
                                              rightContainerWidth,
                                              contentHeight);

    CGFloat rightCurrentX = 0;
    self.linkmicButton.frame = CGRectMake(rightCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
    rightCurrentX += kPLVLWButtonWidth + kPLVLWButtonSpacing;
    self.rewardButton.frame = CGRectMake(rightCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
    rightCurrentX += kPLVLWButtonWidth + kPLVLWButtonSpacing;
    self.likeButtonView.frame = CGRectMake(rightCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
    rightCurrentX += kPLVLWButtonWidth + kPLVLWButtonSpacing;
    self.shoppingButton.frame = CGRectMake(rightCurrentX, buttonY, kPLVLWButtonWidth, kPLVLWButtonWidth);
}

/// 初始化UI
- (void)setupUI{
    self.backgroundColor = [UIColor clearColor]; // 或者半透明黑色

    [self addSubview:self.leftContainerView];
    [self addSubview:self.rightContainerView];

    [self.leftContainerView addSubview:self.playButton];
    [self.leftContainerView addSubview:self.refreshButton];
    [self.leftContainerView addSubview:self.danmuButton];
    [self.leftContainerView addSubview:self.danmuSettingButton];
    [self.leftContainerView addSubview:self.sendDanmuButton];

    [self.rightContainerView addSubview:self.linkmicButton];
    [self.rightContainerView addSubview:self.rewardButton];
    [self.rightContainerView addSubview:self.likeButtonView];
    [self.rightContainerView addSubview:self.shoppingButton];

    [self updateDanmuButtonState:self.danmuButton.selected];
}

#pragma mark - [Public Method]

- (void)updatePlayButtonState:(BOOL)playing {
    self.playButton.selected = playing;
}

- (void)updateDanmuButtonState:(BOOL)showDanmu {
    [self.danmuButton setSelected:showDanmu];
    self.danmuSettingButton.enabled = showDanmu;
    self.danmuSettingButton.alpha = showDanmu ? 1.0 : 0.45;
    self.sendDanmuButton.userInteractionEnabled = showDanmu;
    self.sendDanmuButton.alpha = showDanmu ? 1.0 : 0.45;
}

- (void)updateLikeCount:(NSInteger )likeCount {
    [self.likeButtonView updateLikeCount:likeCount];
}

- (void)setEnableLinkMic:(BOOL)enableLinkMic {
    if (_enableLinkMic == enableLinkMic) return;
    _enableLinkMic = enableLinkMic;
    self.linkmicButton.hidden = !enableLinkMic;
    [self setNeedsLayout];
}

- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus {
    BOOL shouldShow = (linkMicStatus != PLVLinkMicStatus_NotOpen && linkMicStatus != PLVLinkMicStatus_Unknown);
    if (shouldShow && !self.enableLinkMic) {
        self.enableLinkMic = YES;
    } else if (!shouldShow && self.enableLinkMic) {
        self.enableLinkMic = NO;
    }
    if (linkMicStatus == PLVLinkMicStatus_NotOpen || linkMicStatus == PLVLinkMicStatus_Open) {
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateNormal];
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateSelected];
        self.linkmicButton.selected = NO;
    } else if (linkMicStatus == PLVLinkMicStatus_Waiting || linkMicStatus == PLVLinkMicStatus_Inviting || linkMicStatus == PLVLinkMicStatus_ResponseWaiting || linkMicStatus == PLVLinkMicStatus_Joining) {
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_applying_btn"] forState:UIControlStateNormal];
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_applying_btn"] forState:UIControlStateSelected];
        self.linkmicButton.selected = NO;
    } else if (linkMicStatus == PLVLinkMicStatus_Joined) {
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_inmic_btn"] forState:UIControlStateNormal];
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_inmic_btn"] forState:UIControlStateSelected];
        self.linkmicButton.selected = YES;
    } else {
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateNormal];
        [self.linkmicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateSelected];
        self.linkmicButton.selected = NO;
    }
}

#pragma mark - [Private Method]
- (UIButton *)createButtonWithImageName:(NSString *)imageName action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setImage:[PLVLWUtils imageForWatchResource:imageName] forState:UIControlStateNormal];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (UILabel *)createBadgeLabelWithFontSize:(CGFloat)fontSize backgroundColor:(UIColor *)bgColor {
    UILabel *label = [[UILabel alloc] init];
    label.backgroundColor = bgColor;
    label.textColor = [UIColor whiteColor];
    label.font = [UIFont systemFontOfSize:fontSize weight:UIFontWeightMedium];
    label.textAlignment = NSTextAlignmentCenter;
    label.clipsToBounds = YES;
    label.hidden = YES; // 初始隐藏
    return label;
}

#pragma mark Getter & Setter

- (UIView *)leftContainerView {
    if (!_leftContainerView) {
        _leftContainerView = [[UIView alloc] init];
    }
    return _leftContainerView;
}

- (UIView *)rightContainerView {
    if (!_rightContainerView) {
        _rightContainerView = [[UIView alloc] init];
    }
    return _rightContainerView;
}

- (UIButton *)playButton {
    if (!_playButton) {
        // 资源命名与实际图标语义不一致，这里按业务语义显式对调
        _playButton = [self createButtonWithImageName:@"plvlw_skin_pause_icon" action:@selector(playButtonAction:)];
        [_playButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_play_icon"] forState:UIControlStateSelected];
    }
    return _playButton;
}

- (UIButton *)refreshButton {
    if (!_refreshButton) {
        _refreshButton = [self createButtonWithImageName:@"plvlw_media_skin_refresh" action:@selector(refreshButtonAction:)];
    }
    return _refreshButton;
}

- (UIButton *)danmuButton {
    if (!_danmuButton) {
        // 假设开/关状态使用不同图片，初始显示"开"状态图标
        _danmuButton = [self createButtonWithImageName:@"plvlw_skin_danmu_off_icon" action:@selector(danmuButtonAction:)];
        // 选中状态
        [_danmuButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_skin_danmu_on_icon"] forState:UIControlStateSelected];
    }
    return _danmuButton;
}

- (UIButton *)danmuSettingButton {
    if (!_danmuSettingButton) {
        _danmuSettingButton = [self createButtonWithImageName:@"plvlw_skin_danmu_setting_icon" action:@selector(danmuSettingButtonAction:)]; // 替换为实际资源名称
    }
    return _danmuSettingButton;
}

- (PLVLWLandscapeChatGuide *)sendDanmuButton{
    if (!_sendDanmuButton){
        _sendDanmuButton = [[PLVLWLandscapeChatGuide alloc] init];
        _sendDanmuButton.delegate = self; // 设置代理
    }
    return _sendDanmuButton;
}

- (UIButton *)moreButton {
    if (!_moreButton) {
        _moreButton = [self createButtonWithImageName:@"plvlw_skin_more_icon" action:@selector(moreButtonAction:)]; // 替换为实际资源名称
    }
    return _moreButton;
}

- (UIButton *)linkmicButton {
    if (!_linkmicButton) {
        _linkmicButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_linkmicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateNormal];
        [_linkmicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateSelected];
        [_linkmicButton addTarget:self action:@selector(linkmicButtonAction:) forControlEvents:UIControlEventTouchUpInside];
        _linkmicButton.hidden = YES;
    }
    return _linkmicButton;
}

- (UIButton *)rewardButton {
    if (!_rewardButton) {
        _rewardButton = [self createButtonWithImageName:@"plvlw_skin_gift_icon" action:@selector(rewardButtonAction:)]; // 替换为实际资源名称
    }
    return _rewardButton;
}

- (PLVLWLandscapeLikeView *)likeButtonView {
    if (!_likeButtonView) {
        _likeButtonView = [[PLVLWLandscapeLikeView alloc] init];
        _likeButtonView.delegate = self;
    }
    return _likeButtonView;
}

- (UIButton *)shoppingButton {
    if (!_shoppingButton) {
        _shoppingButton = [self createButtonWithImageName:@"plvlw_skin_icon_shop" action:@selector(shoppingButtonAction:)]; // 替换为实际资源名称
    }
    return _shoppingButton;
}

#pragma mark - [Event]
#pragma mark Action

- (void)playButtonAction:(UIButton *)sender {
    // 状态反转
    sender.selected = !sender.selected;
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapPlayButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapPlayButton:sender];
    }
}

- (void)danmuButtonAction:(UIButton *)sender {
    // 状态反转
    sender.selected = !sender.selected;
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapDanmuButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapDanmuButton:sender];
    }
}

- (void)danmuSettingButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapDanmuSettingButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapDanmuSettingButton:sender];
    }
}

- (void)emojiButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapEmojiButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapEmojiButton:sender];
    }
}

- (void)moreButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapMoreButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapMoreButton:sender];
    }
}

- (void)linkmicButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapLinkMicButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapLinkMicButton:sender];
    }
}

- (void)rewardButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapRewardButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapRewardButton:sender];
    }
}

- (void)shoppingButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapShoppingButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapShoppingButton:sender];
    }
}

// 刷新按钮的事件方法
- (void)refreshButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapRefreshButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapRefreshButton:sender];
    }
}

#pragma mark - [Delegate]
#pragma mark PLVLWLandscapeChatGuideDelegate

/// 点击了输入区域
- (void)plvLWLandscapeChatGuideDidTapInputView:(PLVLWLandscapeChatGuide *)chatInput {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapSendDanmu:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapSendDanmu:chatInput];
    }
}

/// 点击了输入区域的表情按钮
- (void)plvLWLandscapeChatGuideDidTapEmojiButton:(PLVLWLandscapeChatGuide *)chatInput {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapEmojiButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapEmojiButton:nil];
    }
}

#pragma mark PLVLWLandscapeLikeViewDelegate

- (void)likeViewDidClick:(PLVLWLandscapeLikeView *)likeView {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeBottomToolBar:didTapLikeButton:)]) {
        [self.delegate plvLWLandscapeBottomToolBar:self didTapLikeButton:likeView];
    }
}

@end
