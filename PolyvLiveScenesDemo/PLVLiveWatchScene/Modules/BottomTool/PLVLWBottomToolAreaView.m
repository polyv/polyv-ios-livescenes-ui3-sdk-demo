//
//  PLVLWBottomToolAreaView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBottomToolAreaView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>

@interface PLVLWBottomToolAreaView ()

#pragma mark UI

@property (nonatomic, strong) UIView *chatButtonBackgroundView; // 聊天按钮背景视图
@property (nonatomic, strong) UIButton *askQuestionButton; // 提问按钮
@property (nonatomic, strong) UILabel *textLabel; // 文本
@property (nonatomic, strong) UIView *separatorView; // 分割线
@property (nonatomic, strong) UIButton *emojiButton; // 表情按钮

@property (nonatomic, strong) UIButton *moreButton; // 更多按钮
@property (nonatomic, strong) UIButton *linkMicButton; // 连麦按钮
@property (nonatomic, strong) UIButton *rewardButton; // 打赏按钮
@property (nonatomic, strong) UIButton *likeButton; // 点赞按钮
@property (nonatomic, strong) UIButton *shoppingCartButton; // 购物车按钮
@property (nonatomic, strong) UIButton *playbackButton; // 回放列表按钮
// TODO: 新消息提醒
@property (nonatomic, strong) UILabel *likeCountLabel; // 点赞数量视图

#pragma mark 数据

@property (nonatomic, assign) BOOL closeRoom;
@property (nonatomic, strong) NSMutableArray <UIButton *> *toolButtonsArray;
@property (nonatomic, assign) PLVLWKeyboardToolMode keyboardToolMode;

@end

@implementation PLVLWBottomToolAreaView

#pragma mark - [ Life Cycle ]

- (instancetype)init {
    self = [super init];
    if (self) {
        self.keyboardToolMode = PLVLWKeyboardToolModeNormal;
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self updateUI];
}

#pragma mark - [ Public Method ]

- (void)setEnableAskQuestion:(BOOL)enableAskQuestion {
    _enableAskQuestion = enableAskQuestion;
    self.askQuestionButton.hidden = !enableAskQuestion;
}

- (void)updateKeyboardToolMode:(PLVLWKeyboardToolMode)keyboardToolMode {
    if (self.enableAskQuestion) {
        self.keyboardToolMode = keyboardToolMode;
    }
    self.askQuestionButton.selected = !self.askQuestionButton.isSelected;
    [self updatePlaceholderLabelText];
}

- (void)changeCloseRoomStatus:(BOOL)closeRoom {
    self.closeRoom = closeRoom;
    [self updatePlaceholderLabelText];
}


#pragma mark - [ Private Method ]

- (void)setupUI {
    [self addSubview:self.chatButtonBackgroundView];
    [self.chatButtonBackgroundView addSubview:self.askQuestionButton];
    [self.chatButtonBackgroundView addSubview:self.separatorView];
    [self.chatButtonBackgroundView addSubview:self.textLabel];
    [self.chatButtonBackgroundView addSubview:self.emojiButton];

    NSMutableArray *toolButtonsArray = [NSMutableArray arrayWithArray:@[self.moreButton, self.linkMicButton, self.rewardButton, self.shoppingCartButton, self.likeButton, self.playbackButton]];
    [self addSubview:self.moreButton];
    [self addSubview:self.linkMicButton];
    [self addSubview:self.likeCountLabel];
    [self addSubview:self.rewardButton];
    [self addSubview:self.likeButton];
    [self addSubview:self.shoppingCartButton];
    [self addSubview:self.playbackButton];
    self.toolButtonsArray = toolButtonsArray;
}

- (void)updateUI {
    CGFloat padding = 8.0;
    CGFloat buttonSideLength = 36.0;
    CGFloat buttonPadding = 8.0;
    NSUInteger buttonCount = self.toolButtonsArray.count;
    for (UIButton *button in self.toolButtonsArray) {
        if (button.hidden) {
            buttonCount--;
        }
    }

    CGFloat totalButtonWidth = buttonCount * buttonSideLength + buttonCount * buttonPadding; // 每个图标36px，左右各8px

    CGFloat chatButtonWidth = MAX(120, self.bounds.size.width - totalButtonWidth);
    if (chatButtonWidth == 120) {
        buttonPadding = (self.bounds.size.width - 120) / buttonCount;
    }

    self.chatButtonBackgroundView.frame = CGRectMake(0, 0, chatButtonWidth, self.bounds.size.height);
    self.askQuestionButton.frame = CGRectMake(12, padding, 20, 20);
    self.separatorView.frame = CGRectMake(CGRectGetMaxX(self.askQuestionButton.frame) + 8, 11, 1, 14);
    self.emojiButton.frame = CGRectMake(CGRectGetWidth(self.chatButtonBackgroundView.frame) - 20 - 12, padding, 20, 20);
    self.textLabel.frame = (!self.enableAskQuestion || (self.enableAskQuestion && self.closeRoom)) ? CGRectMake(12, padding, CGRectGetMinX(self.emojiButton.frame) - 24, 20) : CGRectMake(CGRectGetMaxX(self.separatorView.frame) + padding, padding, CGRectGetMinX(self.emojiButton.frame) - CGRectGetMaxX(self.separatorView.frame) - padding * 2, 20);
    [self updatePlaceholderLabelText];

    CGFloat buttonOriginX = CGRectGetMaxX(self.chatButtonBackgroundView.frame) + buttonPadding;
    for (UIButton *button in self.toolButtonsArray) {
        if (!button.hidden) {
            button.frame = CGRectMake(buttonOriginX, 0, buttonSideLength, buttonSideLength);
            buttonOriginX += buttonPadding + buttonSideLength;
        }
    }

    self.likeCountLabel.frame = CGRectMake(CGRectGetMidX(self.likeButton.frame) - 13, CGRectGetMinY(self.likeButton.frame) - 3, 26, 10);
}

- (void)updatePlaceholderLabelText {
    if (self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion) {
        self.textLabel.text =  CGRectGetWidth(self.bounds) < 150 ? PLVLocalizedString(@"提问") : PLVLocalizedString(@"发起提问");
    } else if (self.closeRoom) {
        self.textLabel.text = PLVLocalizedString(@"关闭聊天室");
    } else {
        self.textLabel.text = PLVLocalizedString(@"聊一聊");
    }
}

#pragma mark - [ Getter & Setter ]

- (UIView *)chatButtonBackgroundView {
    if (!_chatButtonBackgroundView) {
        _chatButtonBackgroundView = [[UIView alloc] init];
        _chatButtonBackgroundView.backgroundColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.2];
        _chatButtonBackgroundView.layer.cornerRadius = 18.0;
        _chatButtonBackgroundView.layer.masksToBounds = YES;
        _chatButtonBackgroundView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(backgroundViewTapped:)];
        [_chatButtonBackgroundView addGestureRecognizer:tapGesture];
    }
    return _chatButtonBackgroundView;
}

- (UIButton *)askQuestionButton {
    if (!_askQuestionButton) {
        _askQuestionButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_askQuestionButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_askquestion_default_btn")] forState:UIControlStateNormal];
        [_askQuestionButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_askquestion_selected_btn")] forState:UIControlStateSelected];
        [_askQuestionButton addTarget:self action:@selector(askQuestionButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        _askQuestionButton.hidden = YES;
    }
    return _askQuestionButton;
}

- (UIView *)separatorView {
    if (!_separatorView) {
        _separatorView = [[UIView alloc] init];
        _separatorView.backgroundColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.2];
    }
    return _separatorView;
}

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.text = PLVLocalizedString(@"聊一聊");
        _textLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:14];
        _textLabel.textColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.6];
    }
    return _textLabel;
}

- (UIButton *)emojiButton {
    if (!_emojiButton) {
        _emojiButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_emojiButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_emoji_default_btn")] forState:UIControlStateNormal];
        [_emojiButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_emoji_default_btn")] forState:UIControlStateSelected];
        [_emojiButton addTarget:self action:@selector(emojiButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _emojiButton;
}

- (UIButton *)moreButton {
    if (!_moreButton) {
        _moreButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_moreButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_more_default_btn")] forState:UIControlStateNormal];
        [_moreButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_more_default_btn")] forState:UIControlStateSelected];
        [_moreButton addTarget:self action:@selector(moreButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _moreButton;
}

- (UIButton *)linkMicButton {
    if (!_linkMicButton) {
        _linkMicButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_linkMicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateNormal];
        [_linkMicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateSelected];
        [_linkMicButton addTarget:self action:@selector(linkMicButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        _linkMicButton.hidden = YES;
    }
    return _linkMicButton;
}

- (UIButton *)rewardButton {
    if (!_rewardButton) {
        _rewardButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_rewardButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_reward_default_btn")] forState:UIControlStateNormal];
        [_rewardButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_reward_default_btn")] forState:UIControlStateSelected];
        [_rewardButton addTarget:self action:@selector(rewardButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        _rewardButton.hidden = YES;
    }
    return _rewardButton;
}

- (UILabel *)likeCountLabel {
    if (!_likeCountLabel) {
        _likeCountLabel = [[UILabel alloc] init];
        _likeCountLabel.textAlignment = NSTextAlignmentCenter;
        _likeCountLabel.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC" alpha:1];
        _likeCountLabel.textColor = [PLVColorUtil colorFromHexString:@"#FFFFFF"];
        _likeCountLabel.text = @"0";
        _likeCountLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:8];
        _likeCountLabel.layer.cornerRadius = 5;
        _likeCountLabel.layer.masksToBounds = YES;
        _likeCountLabel.hidden = YES;
    }
    return _likeCountLabel;
}

- (UIButton *)likeButton {
    if (!_likeButton) {
        _likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_likeButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_like_default_btn")] forState:UIControlStateNormal];
        [_likeButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_like_default_btn")] forState:UIControlStateSelected];
        [_likeButton addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        _likeButton.hidden = YES;
    }
    return _likeButton;
}

- (UIButton *)shoppingCartButton {
    if (!_shoppingCartButton) {
        _shoppingCartButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_shoppingCartButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_shoppingcart_default_btn")] forState:UIControlStateNormal];
        [_shoppingCartButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_shoppingcart_default_btn")] forState:UIControlStateSelected];
        [_shoppingCartButton addTarget:self action:@selector(shoppingCartButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        _shoppingCartButton.hidden = YES;
    }
    return _shoppingCartButton;
}

- (UIButton *)playbackButton {
    if (!_playbackButton) {
        _playbackButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_playbackButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_playback_default_btn"] forState:UIControlStateNormal];
        [_playbackButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_playback_default_btn"] forState:UIControlStateSelected];
        [_playbackButton addTarget:self action:@selector(playbackButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        _playbackButton.hidden = YES;
    }
    return _playbackButton;
}

- (void)setLikeCount:(NSUInteger)likeCount {
    _likeCount = likeCount;
    NSString *string = nil;
    if (likeCount < 0) {
        string = @"";
    } else if ( likeCount > 999) {
        string = [NSString stringWithFormat:@"%.1fk", likeCount/1000.0];
    } else {
        string = [NSString stringWithFormat:@"%zd", likeCount];
    }
    self.likeCountLabel.text = string;
}

- (void)setEnableLinkMic:(BOOL)enableLinkMic {
    _enableLinkMic = enableLinkMic;
    self.linkMicButton.hidden = !enableLinkMic;
    [self updateUI];
}

- (void)setEnableReward:(BOOL)enableReward {
    _enableReward = enableReward;
    self.rewardButton.hidden = !enableReward;
    [self updateUI];
}

- (void)setEnableLike:(BOOL)enableLike {
    _enableLike = enableLike;
    self.likeButton.hidden = !enableLike;
    self.likeCountLabel.hidden = !enableLike;
    [self updateUI];
}

- (void)setEnableShoppingCart:(BOOL)enableShoppingCart {
    _enableShoppingCart = enableShoppingCart;
    self.shoppingCartButton.hidden = !enableShoppingCart;
    [self updateUI];
}

- (void)setEnablePlayback:(BOOL)enablePlayback {
    _enablePlayback = enablePlayback;
    self.playbackButton.hidden = !enablePlayback;
    [self updateUI];
}

#pragma mark - [ Event ]

- (void)backgroundViewTapped:(UITapGestureRecognizer *)gestureRecognizer {
    if (self.closeRoom && self.keyboardToolMode != PLVLWKeyboardToolModeAskQuestion) {
        return;
    }

    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapChatButton:needShowEmoji:)]) {
        [self.delegate bottomToolAreaViewDidTapChatButton:self needShowEmoji:NO];
    }
}

- (void)askQuestionButtonTapped:(UIButton *)sender {
    self.askQuestionButton.selected = !self.askQuestionButton.isSelected;
    self.keyboardToolMode = (self.askQuestionButton.selected ? PLVLWKeyboardToolModeAskQuestion : PLVLWKeyboardToolModeNormal);
    [self updatePlaceholderLabelText];
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaView:didChangeKeyboardType:)]) {
        [self.delegate bottomToolAreaView:self didChangeKeyboardType:self.keyboardToolMode];
    }
}

- (void)emojiButtonTapped:(UIButton *)sender {
    if (self.closeRoom && self.keyboardToolMode != PLVLWKeyboardToolModeAskQuestion) {
        return;
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapChatButton:needShowEmoji:)]) {
        [self.delegate bottomToolAreaViewDidTapChatButton:self needShowEmoji:YES];
    }
}

- (void)moreButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapMoreButton:)]) {
        [self.delegate bottomToolAreaViewDidTapMoreButton:self];
    }
}

- (void)linkMicButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapLinkMicButton:)]) {
        [self.delegate bottomToolAreaViewDidTapLinkMicButton:self];
    }
}

- (void)rewardButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapRewardButton:)]) {
        [self.delegate bottomToolAreaViewDidTapRewardButton:self];
    }
}

- (void)likeButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapLikeButton:)]) {
        [self.delegate bottomToolAreaViewDidTapLikeButton:self];
    }

    // 旋转动画
    CABasicAnimation *rotationAnimation = [CABasicAnimation animationWithKeyPath:@"transform.rotation"];
    // 旋转多少角度
    rotationAnimation.toValue = @(-0.2 * M_PI);

    //放大动画
    CABasicAnimation *scaleAnimation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    // 放大倍率
    scaleAnimation.toValue = @(1.5);

    // 动画组
    CAAnimationGroup *groupAnimation = [CAAnimationGroup animation];
    groupAnimation.duration = 0.1;
    scaleAnimation.repeatCount = 0;
    groupAnimation.autoreverses = YES;
    groupAnimation.animations = @[rotationAnimation, scaleAnimation];
    [self.likeButton.layer addAnimation:groupAnimation forKey:@"rotation-scale-animation"];
}

- (void)shoppingCartButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapShoppingCartButton:)]) {
        [self.delegate bottomToolAreaViewDidTapShoppingCartButton:self];
    }
}

- (void)playbackButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(bottomToolAreaViewDidTapPlaybackButton:)]) {
        [self.delegate bottomToolAreaViewDidTapPlaybackButton:self];
    }
}

- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus {
    // 根据连麦状态决定是否显示连麦按钮
    // PLVLinkMicStatus_NotOpen = 16: 讲师未开启连麦，隐藏按钮
    // PLVLinkMicStatus_Open = 2: 讲师已开启连麦，显示按钮
    // 其他状态（Waiting/Inviting/Joining/Joined等）：显示按钮
    BOOL shouldShowLinkMicButton = (linkMicStatus != PLVLinkMicStatus_NotOpen && linkMicStatus != PLVLinkMicStatus_Unknown);

    if (shouldShowLinkMicButton && !self.enableLinkMic) {
        self.enableLinkMic = YES;
    } else if (!shouldShowLinkMicButton && self.enableLinkMic) {
        self.enableLinkMic = NO;
    }

    // 根据连麦状态更新按钮显示
    if (linkMicStatus == PLVLinkMicStatus_NotOpen || linkMicStatus == PLVLinkMicStatus_Open) {
        // 默认状态：显示默认图标
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateNormal];
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateSelected];
        self.linkMicButton.selected = NO;
    } else if (linkMicStatus == PLVLinkMicStatus_Waiting || linkMicStatus == PLVLinkMicStatus_Inviting || linkMicStatus == PLVLinkMicStatus_ResponseWaiting || linkMicStatus == PLVLinkMicStatus_Joining) {
        // 申请中状态：可以显示不同的图标或添加动画效果
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_applying_btn"] forState:UIControlStateNormal];
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_applying_btn"] forState:UIControlStateSelected];
        self.linkMicButton.selected = NO;
        // TODO: 可以添加申请中的动画效果
    } else if (linkMicStatus == PLVLinkMicStatus_Joined) {
        // 连麦中状态：显示连麦中的图标
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_inmic_btn"] forState:UIControlStateNormal];
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:@"plvlw_chatroom_linkmic_inmic_btn"] forState:UIControlStateSelected];
        self.linkMicButton.selected = YES;
    } else {
        // 其他状态：恢复默认
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateNormal];
        [self.linkMicButton setImage:[PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_linkmic_default_btn")] forState:UIControlStateSelected];
        self.linkMicButton.selected = NO;
    }
}

@end
