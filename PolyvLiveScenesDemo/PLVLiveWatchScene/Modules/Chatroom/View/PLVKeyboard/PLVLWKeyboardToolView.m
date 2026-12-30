//
//  PLVLWKeyboardToolView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/26.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWKeyboardToolView.h"
#import "PLVLWKeyboardTextView.h"
#import "PLVLWRepliedMessageView.h"
#import "PLVLWEmojiSelectView.h"
#import "PLVEmoticonManager.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>

@interface PLVLWKeyboardToolView ()<
PLVLWEmojiSelectViewDelegate,
UICollectionViewDelegate,
UICollectionViewDataSource,
UITextViewDelegate
>

#pragma mark 数据
/// keyboard 高度
@property (nonatomic, assign) CGFloat keyboardHeight;
@property (nonatomic, assign) CGRect normalFrame;
@property (nonatomic, assign) PLVLWKeyboardToolMode keyboardToolMode;
@property (nonatomic, copy) NSString *placeholderText;
@property (nonatomic, assign) CGFloat activatedKeyboardToolRectY;
/// 引用回复消息
@property (nonatomic, strong) PLVChatModel * _Nullable replyModel;
/// 当前聊天室键盘是否开启 只对公聊有效 私聊不受影响【默认启用YES】
@property (nonatomic, assign, readonly) BOOL enabledChatKeyboardTool;
/// 当前聊天室键盘状态
@property (nonatomic, assign) PLVLWKeyboardToolState toolState;
/// 使用局部变量代替属性会在 iOS 9.3.1 上产生内存问题
@property (nonatomic, strong) UIView *tempInputView;
/// emojiBoard 高度
@property (nonatomic, assign) CGFloat emojiboardHeight;
/// 当前是否正在切换 toolState，否则切换emoji键盘会触发keyboardHidden通知导致输入栏下移
@property (nonatomic, assign) BOOL changingToolState;

@property (nonatomic, strong) NSArray *commonFaces;

@property (nonatomic, strong) NSMutableArray *lastTapedEmojis;

@property (nonatomic, assign) CGRect messageViewOriginFrame;
@property (nonatomic, assign) CGRect messageViewWindowOriginFrame;
@property (nonatomic, assign) BOOL isAnimating;
@property (nonatomic, assign) BOOL removingFromWindow;
@property (nonatomic, assign) BOOL waitingKeyboardWillHide;
@property (nonatomic, assign) BOOL keyboardActivated;
@property (nonatomic, assign) CGFloat systemKeyboardHeight;
@property (nonatomic, assign) CGFloat lastAnimatedKeyboardHeight; // 上次动画时使用的键盘高度

// 横屏布局支持
@property (nonatomic, assign) BOOL isLandscape;

#pragma mark UI
/// 用于填充键盘圆角透明区域，防止漏出底部内容（iOS 26 横屏更明显）
@property (nonatomic, strong) UIView *keyboardFillView;
@property (nonatomic, assign) BOOL keyboardFillViewPreparedForShow;
/// 文本输入框
@property (nonatomic, strong) UIView *chatButtonBackgroundView; // 聊天按钮背景视图
@property (nonatomic, strong) UIView *separatorView; // 分割线
@property (nonatomic, strong) PLVLWKeyboardTextView *textView;
/// 弹出键盘时，添加在 keyWindow 上，用来响应手势缩起键盘
@property (nonatomic, strong) UIView *gestureView;
@property (nonatomic, strong) UIButton *askQuestionButton;
@property (nonatomic, strong) UIButton *sendButton;
/// emoji按钮
@property (nonatomic, strong) UIButton *emojiButton;
/// 发送图片按钮
@property (nonatomic, strong) UIButton *imageButton;
/// emoji 选择面板
@property (nonatomic, strong) PLVLWEmojiSelectView *emojiboard;
/// 常用表情
@property (nonatomic, strong) UICollectionView *commonEmojisView;

@property (nonatomic, strong) UIView *normalSuperView;
/// 显示被引用回复消息UI
@property (nonatomic, strong) PLVLWRepliedMessageView * _Nullable replyModelView;

@end

@implementation PLVLWKeyboardToolView

#pragma mark - [ Life Cycle ]
- (instancetype)init {
    self = [super init];
    if (self) {
        _enabledKeyboardTool = YES;
        _enableSendImage = YES;
        _activatedKeyboardToolRectY = 0.0;
        self.commonFaces = @[];
        NSArray *faces = [PLVEmoticonManager sharedManager].models;
        if ([PLVFdUtil checkArrayUseable:faces]) {
            NSUInteger num = MIN(7, faces.count);
            self.commonFaces = [faces subarrayWithRange:NSMakeRange(0, num)];
        }
        self.lastTapedEmojis = [NSMutableArray arrayWithArray:self.commonFaces];
        [self setupUI];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(interfaceOrientationDidChange:) name:UIApplicationDidChangeStatusBarOrientationNotification object:nil];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    // 检测当前是否为横屏
    self.isLandscape = [self isCurrentOrientationLandscape];

    if (self.isLandscape) {
        [self layoutForLandscape];
    } else {
        [self layoutForPortrait];
    }
}

// 处理竖屏布局（保持原有布局）
- (void)layoutForPortrait {
    UIEdgeInsets areaInsets = [PLVLWUtils sharedUtils].areaInsets;
    self.gestureView.frame = [UIScreen mainScreen].bounds;

    self.chatButtonBackgroundView.frame = CGRectMake(areaInsets.left + 16, 12, CGRectGetWidth(self.bounds) - areaInsets.left - areaInsets.right - 32, 36);

    CGFloat buttonWidth = self.askQuestionButton.hidden ? 0 : 20;
    self.askQuestionButton.frame = CGRectMake(CGRectGetMinX(self.chatButtonBackgroundView.frame) + 12, 20, buttonWidth, buttonWidth);
    CGFloat separatorWidth = self.askQuestionButton.hidden ? 0 : 1;
    self.separatorView.frame = CGRectMake(CGRectGetMaxX(self.askQuestionButton.frame) + 8, 23, separatorWidth, 14);
    CGRect textViewFrame = self.chatButtonBackgroundView.frame;
    if (!self.askQuestionButton.hidden) {
        textViewFrame.origin.x = CGRectGetMaxX(self.separatorView.frame);
        textViewFrame.size.width = CGRectGetMaxX(self.chatButtonBackgroundView.frame) - CGRectGetMaxX(self.separatorView.frame);
    }
    [self.textView setupWithFrame:textViewFrame];
    CGFloat sendButtonWidth = [self.sendButton.titleLabel.text sizeWithAttributes:@{NSFontAttributeName: self.sendButton.titleLabel.font}].width + 32;
    self.sendButton.frame = CGRectMake(CGRectGetWidth(self.bounds) - sendButtonWidth - 16 - areaInsets.right, CGRectGetMaxY(self.textView.frame) + 12 , sendButtonWidth, 28);
    self.emojiButton.frame = CGRectMake(CGRectGetMinX(self.askQuestionButton.frame), CGRectGetMaxY(self.textView.frame) + 12, 20, 20);
    self.imageButton.frame = CGRectMake(CGRectGetMaxX(self.emojiButton.frame) + 20, CGRectGetMinY(self.emojiButton.frame), 20, 20);
    CGFloat height = MIN(PLVScreenWidth, PLVScreenHeight) / 7;
    self.commonEmojisView.frame = CGRectMake(0, CGRectGetMaxY(self.sendButton.frame) + 4, PLVScreenWidth, height);
}

// 处理横屏布局
- (void)layoutForLandscape {
    UIEdgeInsets areaInsets = UIEdgeInsetsMake(0, 44, 0, 44);
    self.gestureView.frame = [UIScreen mainScreen].bounds;

    // 设置第一行高度
    NSInteger landscapeFirstRowHeight = 36;
    CGFloat contentWidth = CGRectGetWidth(self.bounds) - areaInsets.left - areaInsets.right;
    CGFloat padding = 16;

    // 第一行布局 (Emoji按钮 + 输入框 + 发送按钮)
    CGFloat emojiButtonSize = 28;
    CGFloat sendButtonWidth = [self.sendButton.titleLabel.text sizeWithAttributes:@{NSFontAttributeName: self.sendButton.titleLabel.font}].width + 32;
    CGFloat sendButtonHeight = 28;

    // Emoji按钮
    self.emojiButton.frame = CGRectMake(areaInsets.left + padding,
                                      (landscapeFirstRowHeight - emojiButtonSize) / 2,
                                      emojiButtonSize,
                                      emojiButtonSize);

    self.imageButton.hidden = !self.enableSendImage;
    if (!self.imageButton.hidden) {
        self.imageButton.frame = CGRectMake(CGRectGetMaxX(self.emojiButton.frame) + 12,
                                            (landscapeFirstRowHeight - 20) / 2,
                                            20,
                                            20);
    } else {
        self.imageButton.frame = CGRectZero;
    }

    // 发送按钮
    self.sendButton.frame = CGRectMake(CGRectGetWidth(self.bounds) - sendButtonWidth - padding - areaInsets.right,
                                     (landscapeFirstRowHeight - sendButtonHeight) / 2,
                                     sendButtonWidth,
                                     sendButtonHeight);

    // 输入框
    CGFloat leftButtonMaxX = self.imageButton.hidden ? CGRectGetMaxX(self.emojiButton.frame) : CGRectGetMaxX(self.imageButton.frame);
    CGFloat textViewX = leftButtonMaxX + padding;
    CGFloat textViewWidth = CGRectGetMinX(self.sendButton.frame) - textViewX - padding;
    CGRect textViewFrame = CGRectMake(textViewX,
                                   7,
                                   textViewWidth,
                                   36);

    // 设置输入框背景
    self.chatButtonBackgroundView.frame = textViewFrame;
    [self.textView setupWithFrame:textViewFrame];

    // 隐藏横屏模式下不需要的按钮
    self.askQuestionButton.hidden = YES;
    self.separatorView.hidden = YES;

    // 显示通用表情视图
    CGFloat height = MIN(PLVScreenWidth, PLVScreenHeight) / 7;
    self.commonEmojisView.frame = CGRectMake(areaInsets.left, CGRectGetMaxY(self.sendButton.frame) + 4, contentWidth, height);
}

// 判断当前是否为横屏
- (BOOL)isCurrentOrientationLandscape {
    UIInterfaceOrientation orientation = [UIApplication sharedApplication].statusBarOrientation;
    return UIInterfaceOrientationIsLandscape(orientation);
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - [ Public Method ]

- (void)switchKeyboardToolMode:(PLVLWKeyboardToolMode)keyboardToolMode {
    _keyboardToolMode = keyboardToolMode;

    self.askQuestionButton.selected = (self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion);
    self.imageButton.hidden = self.isLandscape ? !self.enableSendImage : (!self.enableSendImage || self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion);
    self.emojiboard.emojiMode = self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion ? PLVLWEmojiSelectToolModeSimple : PLVLWEmojiSelectToolModeDefault;
    [self updatePlaceholderLabelText];
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)setEnableAskQuestion:(BOOL)enableAskQuestion {
    _enableAskQuestion = enableAskQuestion;
    self.askQuestionButton.hidden = !enableAskQuestion;
}

- (void)addTextViewToParentView:(UIView *)parentView {
    self.normalSuperView = parentView;
    [self.normalSuperView addSubview:self];
}

/// 更新布局
- (void)updateTextViewFrame:(CGRect)rect {
    self.normalFrame = rect;
    [self layoutSubviews];
}

/// 回复某条消息
- (void)replyChatModel:(PLVChatModel *)model {
    [self updateReplyModel:model];

    self.toolState = PLVLWKeyboardToolStateKeyboard;
    [self textAreaViewTapAction:nil];
}

- (void)changePlaceholderText:(NSString *)text {
    self.placeholderText = text;
    [self updatePlaceholderLabelText];
}

- (void)setEnabledKeyboardTool:(BOOL)enabledKeyboardTool {
    _enabledKeyboardTool = enabledKeyboardTool;

    if (!self.enabledChatKeyboardTool) {
        [self tapAction:nil];
    }
    [self updatePlaceholderLabelText];
}

- (void)popBoardWithNeedShowEmoji:(BOOL)needShowEmoji {
    if (needShowEmoji) {
        self.toolState = PLVLWKeyboardToolStateEmojiboard;
    } else {
        [self textAreaViewTapAction:nil];
    }
}

#pragma mark - [ Private Method ]
- (void)setupUI {
    self.keyboardToolMode = PLVLWKeyboardToolModeNormal;
    self.placeholderText = PLVLocalizedString(@"聊一聊");
    self.backgroundColor = [PLVColorUtil colorFromHexString:@"#F7F8FA"];

    self.keyboardFillView = [[UIView alloc] initWithFrame:CGRectZero];
    self.keyboardFillView.backgroundColor = self.backgroundColor;
    self.keyboardFillView.userInteractionEnabled = NO;
    self.keyboardFillView.hidden = YES;
    self.hidden = YES;
    BOOL isLandscape = [UIScreen mainScreen].bounds.size.width > [UIScreen mainScreen].bounds.size.height;
    CGFloat adjustH = isLandscape ? 0: 92;
    self.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, adjustH + MIN(PLVScreenWidth, PLVScreenHeight) / 7);

    [self addSubview:self.chatButtonBackgroundView];
    [self addSubview:self.askQuestionButton];
    [self addSubview:self.separatorView];
    [self addSubview:self.textView];
    [self addSubview:self.sendButton];
    [self addSubview:self.emojiButton];
    [self addSubview:self.imageButton];
    [self addSubview:self.commonEmojisView];
    self.emojiboardHeight = 364.0;
    self.emojiboard.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, self.emojiboardHeight);
}

#pragma mark - Keyboard Fill

- (CGFloat)plvlw_keyboardOverlapHeightFromKeyboardEndFrame:(CGRect)endFrame window:(UIWindow *)window {
    if (!window) {
        return MAX(0, endFrame.size.height);
    }

    CGRect windowBounds = window.bounds;
    CGRect intersection = CGRectIntersection(windowBounds, endFrame);
    if (CGRectIsNull(intersection) || CGRectIsEmpty(intersection)) {
        CGFloat height = CGRectGetMaxY(windowBounds) - CGRectGetMinY(endFrame);
        return MAX(0, height);
    }
    return MAX(0, intersection.size.height);
}

- (void)plvlw_addKeyboardFillViewToWindow:(UIWindow *)window {
    if (!self.keyboardFillView.superview) {
        [window addSubview:self.keyboardFillView];
    } else if (self.keyboardFillView.superview != window) {
        [self.keyboardFillView removeFromSuperview];
        [window addSubview:self.keyboardFillView];
    }
}

- (void)plvlw_updateKeyboardFillViewWithHeight:(CGFloat)height window:(UIWindow *)window {
    if (!window) {
        return;
    }
    if (height <= 0) {
        self.keyboardFillViewPreparedForShow = NO;
        self.keyboardFillView.frame = CGRectMake(0,
                                                CGRectGetHeight(window.bounds),
                                                CGRectGetWidth(window.bounds),
                                                0);
        self.keyboardFillView.hidden = YES;
        return;
    }

    [self plvlw_addKeyboardFillViewToWindow:window];
    self.keyboardFillView.hidden = NO;
    self.keyboardFillView.backgroundColor = self.backgroundColor;
    self.keyboardFillView.frame = CGRectMake(0,
                                            CGRectGetHeight(window.bounds) - height,
                                            CGRectGetWidth(window.bounds),
                                            height);
}

/// 在键盘弹起动画前，把填充视图先放到屏幕外底部（不可见），随后随键盘一起滑入，避免瞬间铺底造成白色一闪
- (void)plvlw_prepareKeyboardFillViewBeforeShowWithHeight:(CGFloat)height window:(UIWindow *)window {
    if (!window || height <= 0) {
        return;
    }

    [self plvlw_addKeyboardFillViewToWindow:window];
    self.keyboardFillView.hidden = NO;
    self.keyboardFillView.backgroundColor = self.backgroundColor;

    if (!self.keyboardFillViewPreparedForShow) {
        self.keyboardFillViewPreparedForShow = YES;
        [UIView performWithoutAnimation:^{
            [self.keyboardFillView.layer removeAllAnimations];
            self.keyboardFillView.frame = CGRectMake(0,
                                                    CGRectGetHeight(window.bounds),
                                                    CGRectGetWidth(window.bounds),
                                                    height);
        }];
    }
}

- (NSTimeInterval)plvlw_keyboardAnimationDurationFromNotification:(NSNotification *)notification {
    NSNumber *durationNumber = notification.userInfo[UIKeyboardAnimationDurationUserInfoKey];
    NSTimeInterval duration = durationNumber ? durationNumber.doubleValue : 0.25;
    return duration > 0 ? duration : 0.25;
}

- (UIViewAnimationOptions)plvlw_keyboardAnimationOptionsFromNotification:(NSNotification *)notification {
    NSNumber *curveNumber = notification.userInfo[UIKeyboardAnimationCurveUserInfoKey];
    UIViewAnimationOptions curveOptions = UIViewAnimationOptionCurveEaseInOut;
    if (curveNumber) {
        curveOptions = (UIViewAnimationOptions)(curveNumber.integerValue << 16);
    }
    return curveOptions | UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction;
}

- (CGFloat)plvlw_toolViewHeightForActiveLayout {
    if (self.isLandscape) {
        return 36 + MIN(PLVScreenWidth, PLVScreenHeight) / 7;
    }
    CGFloat height = CGRectGetHeight(self.bounds);
    return height > 0 ? height : 92 + MIN(PLVScreenWidth, PLVScreenHeight) / 7;
}

- (CGFloat)plvlw_boardHeightForCurrentState {
    if (self.toolState == PLVLWKeyboardToolStateEmojiboard) {
        return self.isLandscape ? 206.0 : self.emojiboardHeight;
    }
    if (self.toolState == PLVLWKeyboardToolStateKeyboard) {
        return self.keyboardHeight;
    }
    return 0;
}

- (void)plvlw_prepareInactivePanelLayout {
    CGFloat toolViewHeight = [self plvlw_toolViewHeightForActiveLayout];
    [UIView performWithoutAnimation:^{
        [self.layer removeAllAnimations];
        [self.emojiboard.layer removeAllAnimations];
        self.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, toolViewHeight);
        self.emojiboard.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, self.emojiboardHeight);
        [self setNeedsLayout];
        [self layoutIfNeeded];
    }];
}

- (void)plvlw_updateActivePanelLayoutWithBoardHeight:(CGFloat)boardHeight {
    CGFloat boardWidth = CGRectGetWidth(self.bounds) > 0 ? CGRectGetWidth(self.bounds) : PLVScreenWidth;
    if (self.toolState == PLVLWKeyboardToolStateEmojiboard) {
        self.emojiboard.frame = CGRectMake(0, PLVScreenHeight - boardHeight, boardWidth, boardHeight);
    } else {
        self.emojiboard.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, self.emojiboardHeight);
    }

    CGFloat toolViewHeight = [self plvlw_toolViewHeightForActiveLayout];
    CGFloat effectiveBoardHeight = boardHeight;
    if (effectiveBoardHeight == 0) { // 模拟器使用外接键盘时，self.keyboardHeight 为 0
        effectiveBoardHeight = toolViewHeight;
    }

    self.frame = CGRectMake(0, PLVScreenHeight - toolViewHeight - effectiveBoardHeight, PLVScreenWidth, toolViewHeight);

    if (self.replyModelView) {
        CGFloat replyModelViewHeight = self.replyModelView.viewHeight;
        self.replyModelView.frame = CGRectMake(0, CGRectGetMinY(self.frame) - replyModelViewHeight, boardWidth, replyModelViewHeight);
    }

    if (self.messageView) {
        CGFloat messageViewHeight = PLVScreenHeight * 0.16;
        CGFloat messageViewWidth = self.messageViewOriginFrame.size.width > 0 ? self.messageViewOriginFrame.size.width : CGRectGetWidth(self.messageView.bounds);
        CGFloat messageViewBottom = self.replyModelView ? CGRectGetMinY(self.replyModelView.frame) : CGRectGetMinY(self.frame);
        self.messageView.frame = CGRectMake(0, messageViewBottom - messageViewHeight, messageViewWidth, messageViewHeight);

        if ([self.messageView respondsToSelector:@selector(frameDidChange)]) {
            [self.messageView performSelector:@selector(frameDidChange)];
        }
    }
}

/// 触发发送消息回调，隐藏面板
- (void)sendTextAndClearTextView {
    if (self.textView.attributedText.length > 0) {
        NSString *text = [self.textView plvTextForRange:NSMakeRange(0, self.textView.attributedText.length)];
        if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardToolView:sendText:replyModel:)]) {
            [self.delegate keyboardToolView:self sendText:text replyModel:self.replyModel];
        }
    }
    [self.textView clearText];
    [self tapAction:nil];
    [self textViewDidChange:self.textView];
}

- (void)updateReplyModel:(PLVChatModel *)model {
    self.replyModel = model;

    if (self.replyModel) {
        self.replyModelView = [[PLVLWRepliedMessageView alloc] initWithChatModel:model];
        self.replyModelView.frame = CGRectMake(0, CGRectGetMinY(self.frame), CGRectGetWidth(self.frame), self.replyModelView.viewHeight);
        __weak typeof(self) weakSelf = self;
        [self.replyModelView setCloseButtonHandler:^{
            [weakSelf updateReplyModel:nil];
        }];
    } else {
        [self.replyModelView removeFromSuperview];
        self.replyModelView = nil;
    }
}

- (void)checkSendBtnEnable:(BOOL)enable {
    self.sendButton.enabled = enable; // 发送按钮
    self.textView.enablesReturnKeyAutomatically = enable; //输入 textView 发送按钮
}

- (void)animateAddToWindow {
    [self animateAddToWindowWithDuration:0.25
                                 options:UIViewAnimationOptionCurveEaseInOut | UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction];
}

- (void)animateAddToWindowWithDuration:(NSTimeInterval)duration options:(UIViewAnimationOptions)options {
    // 如果键盘高度为0但系统键盘高度有值，使用系统键盘高度（可能是方向切换后的情况）
    if (self.keyboardHeight == 0 && self.systemKeyboardHeight > 0 && self.toolState == PLVLWKeyboardToolStateKeyboard) {
        self.keyboardHeight = self.systemKeyboardHeight;
    }

    self.isAnimating = YES;
    self.lastAnimatedKeyboardHeight = self.keyboardHeight; // 保存本次动画使用的键盘高度
    self.activatedKeyboardToolRectY = PLVScreenHeight - [self plvlw_toolViewHeightForActiveLayout] - self.keyboardHeight;
    [self addViewInWindow];

    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:duration delay:0 options:options animations:^{
        [weakSelf plvlw_updateActivePanelLayoutWithBoardHeight:[weakSelf plvlw_boardHeightForCurrentState]];
    } completion:^(BOOL finished) {
        weakSelf.isAnimating = NO;
        // 动画完成后，更新上次使用的键盘高度
        weakSelf.lastAnimatedKeyboardHeight = weakSelf.keyboardHeight;
    }];
}

- (void)addViewInWindow {
    self.hidden = NO;
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    if (self.superview == window) {
        return;
    }

    // 将各个视图添加到主窗口
    UIView *messageSuperview = self.messageView.superview;
    self.messageViewOriginFrame = self.messageView.frame;
    self.messageViewWindowOriginFrame = messageSuperview ? [messageSuperview convertRect:self.messageView.frame toView:window] : self.messageView.frame;
    [self.messageView removeFromSuperview];
    [window addSubview:self.messageView];
    self.messageView.frame = self.messageViewWindowOriginFrame;
    if (self.toolState == PLVLWKeyboardToolStateKeyboard && self.keyboardHeight > 0) {
        [self plvlw_updateKeyboardFillViewWithHeight:self.keyboardHeight window:window];
    }
    [window addSubview:self.gestureView];
    if (self.replyModelView) {
        [window addSubview:self.replyModelView];
    }
    [window addSubview:self];
    [window addSubview:self.emojiboard];
    // 移到 window 后再建立收起态布局，确保 frame 在 window 坐标系下初始化，避免首次唤起键盘时输入栏从左上角放大
    [self plvlw_prepareInactivePanelLayout];
    if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardToolView:popBoard:)]) {
        [self.delegate keyboardToolView:self popBoard:YES];
    }
}

- (void)animateRemoveFromWindow {
    [self animateRemoveFromWindowWithDuration:0.25
                                      options:UIViewAnimationOptionCurveEaseInOut | UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction];
}

- (void)animateRemoveFromWindowWithDuration:(NSTimeInterval)duration options:(UIViewAnimationOptions)options {
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    if (self.superview != window) {
        return;
    }

    self.removingFromWindow = YES;
    self.isAnimating = YES;

    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:duration delay:0 options:options animations:^{
        CGRect selfRect = weakSelf.frame;
        weakSelf.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, selfRect.size.height);
        weakSelf.emojiboard.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, weakSelf.emojiboardHeight);
        if (!CGRectIsEmpty(weakSelf.messageViewWindowOriginFrame)) {
            weakSelf.messageView.frame = weakSelf.messageViewWindowOriginFrame;
        }
    } completion:^(BOOL finished) {
        weakSelf.isAnimating = NO;
        weakSelf.removingFromWindow = NO;
        [weakSelf addViewInOriginView];
        weakSelf.commonFaces = [weakSelf.lastTapedEmojis copy];
        [weakSelf.commonEmojisView reloadData];
    }];
}


- (void)addViewInOriginView {
    if (self.superview == self.normalSuperView) {
        return;
    }

    // 将各个视图从主窗口移除
    [self removeFromSuperview];
    [self.messageView removeFromSuperview];
    [self.gestureView removeFromSuperview];
    [self.emojiboard removeFromSuperview];
    [self.keyboardFillView removeFromSuperview];
    self.hidden = YES;
    [self.normalSuperView addSubview:self];
//    [self.normalSuperView insertSubview:self.messageView];
    [self.normalSuperView insertSubview:self.messageView atIndex:0];
    if (!CGRectIsEmpty(self.messageViewOriginFrame)) {
        self.messageView.frame = self.messageViewOriginFrame;
        if ([self.messageView respondsToSelector:@selector(frameDidChange)]) {
            [self.messageView performSelector:@selector(frameDidChange)];
        }
    }
    // 设置视图 frame 值
    CGRect selfRect = self.frame;
    self.frame = CGRectMake(0, PLVScreenHeight, PLVScreenWidth, selfRect.size.height);
    self.messageViewOriginFrame = CGRectZero;
    self.messageViewWindowOriginFrame = CGRectZero;

    if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardToolView:popBoard:)]) {
        [self.delegate keyboardToolView:self popBoard:NO];
    }
}

- (void)updatePlaceholderLabelText {
    if ((self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion)) {
        [self.textView changePlaceholderText:PLVLocalizedString(@"发起提问")];
    } else if ([PLVFdUtil checkStringUseable:self.placeholderText]) {
        [self.textView changePlaceholderText:self.placeholderText];
    } else {
        [self.textView changePlaceholderText:PLVLocalizedString(@"聊一聊")];
    }
}

#pragma mark - Getterr & Setter
- (UIView *)chatButtonBackgroundView {
    if (!_chatButtonBackgroundView) {
        _chatButtonBackgroundView = [[UIView alloc] init];
        _chatButtonBackgroundView.backgroundColor = [PLVColorUtil colorFromHexString:@"#FFFFFF"];
        _chatButtonBackgroundView.layer.cornerRadius = 14.0;
        _chatButtonBackgroundView.layer.masksToBounds = YES;
        _chatButtonBackgroundView.userInteractionEnabled = NO;
    }
    return _chatButtonBackgroundView;
}

- (UIView *)separatorView {
    if (!_separatorView) {
        _separatorView = [[UIView alloc] init];
        _separatorView.backgroundColor = [PLVColorUtil colorFromHexString:@"#333333" alpha:0.2];
    }
    return _separatorView;
}

- (UIButton *)askQuestionButton {
    if (!_askQuestionButton) {
        _askQuestionButton = [UIButton buttonWithType:UIButtonTypeCustom];
        UIImage *defaultImage = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_keyboard_askquestion_default_btn")];
        UIImage *selectedImage = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_keyboard_askquestion_selected_btn")];
        [_askQuestionButton setImage:defaultImage forState:UIControlStateNormal];
        [_askQuestionButton setImage:selectedImage forState:UIControlStateSelected];
        [_askQuestionButton addTarget:self action:@selector(askQuestionButton:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _askQuestionButton;
}

- (UIButton *)sendButton {
    if (!_sendButton) {
        _sendButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _sendButton.titleLabel.font = [UIFont systemFontOfSize:14];
        [_sendButton setTitle:PLVLocalizedString(@"发送") forState:UIControlStateNormal];
        [_sendButton setTitleColor:[PLVColorUtil colorFromHexString:@"#FFFFFF"] forState:UIControlStateNormal];
        [_sendButton setTitleColor:[PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.4] forState:UIControlStateDisabled];
        [_sendButton setBackgroundImage:[PLVColorUtil createImageWithColor:[PLVColorUtil colorFromHexString:@"#3F76FC"]] forState:UIControlStateNormal];
        [_sendButton setBackgroundImage:[PLVColorUtil createImageWithColor:[PLVColorUtil colorFromHexString:@"#3F76FC" alpha:0.4]] forState:UIControlStateDisabled];
        _sendButton.layer.cornerRadius = 14;
        _sendButton.layer.masksToBounds = YES;
        [_sendButton addTarget:self action:@selector(sendButtonButton:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sendButton;
}

- (UIButton *)emojiButton {
    if (!_emojiButton) {
        _emojiButton = [UIButton buttonWithType:UIButtonTypeCustom];
        UIImage *defaultImage = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_keyboard_emoji_default_btn")];
        UIImage *selectImage = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_keyboard_emoji_select_btn")];
        [_emojiButton setImage:defaultImage forState:UIControlStateNormal];
        [_emojiButton setImage:selectImage forState:UIControlStateSelected];
        [_emojiButton addTarget:self action:@selector(emojiButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _emojiButton;
}

- (UIButton *)imageButton {
    if (!_imageButton) {
        _imageButton = [UIButton buttonWithType:UIButtonTypeCustom];
        UIImage *defaultImage = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_chatroom_send_image_btn")];
        [_imageButton setImage:defaultImage forState:UIControlStateNormal];
        [_imageButton setImage:defaultImage forState:UIControlStateSelected];
        [_imageButton addTarget:self action:@selector(imageButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _imageButton;
}

- (PLVLWKeyboardTextView *)textView {
    if (!_textView) {
        _textView = [[PLVLWKeyboardTextView alloc] init];
        _textView.delegate = self;
        _textView.backgroundColor = [UIColor clearColor];
    }
    return _textView;
}

- (UIView *)gestureView {
    if (!_gestureView) {
        _gestureView = [[UIView alloc] init];
        // TODO: 这里要设定一个透明值背景蒙层方便响应手势
        _gestureView.frame = [UIScreen mainScreen].bounds;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)];
        [_gestureView addGestureRecognizer:tap];
    }
    return _gestureView;
}

- (PLVLWEmojiSelectView *)emojiboard {
    if (!_emojiboard) {
        _emojiboard = [[PLVLWEmojiSelectView alloc] initWithMode:PLVLWEmojiSelectToolModeDefault];
        _emojiboard.delegate = self;
    }
    return _emojiboard;
}

- (UICollectionView *)commonEmojisView {
    if (!_commonEmojisView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        layout.minimumLineSpacing = 0;
        layout.minimumInteritemSpacing = 0;
        UICollectionView *collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        collectionView.showsVerticalScrollIndicator = NO;
        collectionView.delegate = self;
        collectionView.dataSource = self;
        collectionView.backgroundColor = [UIColor clearColor];
        [collectionView registerClass:[PLVLWEmojiCollectionViewCell class] forCellWithReuseIdentifier:@"PLVLWDefaultEmojiCellId"];
        _commonEmojisView = collectionView;
    }
    return _commonEmojisView;
}

- (BOOL)enabledChatKeyboardTool {
    return (_enabledKeyboardTool || self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion);
}

- (void)setToolState:(PLVLWKeyboardToolState)toolState {
    if (toolState == _toolState) {
        return;
    }

    if (self.changingToolState) {
        return;
    }
    self.changingToolState = YES;

    PLVLWKeyboardToolState originState = _toolState;
    BOOL waitKeyboardWillHide = (toolState == PLVLWKeyboardToolStateNormal &&
                                 originState == PLVLWKeyboardToolStateKeyboard &&
                                 self.textView.isFirstResponder &&
                                 self.keyboardHeight > 0);
    self.waitingKeyboardWillHide = waitKeyboardWillHide;

    self.emojiButton.selected = (toolState == PLVLWKeyboardToolStateEmojiboard);

    if (originState == PLVLWKeyboardToolStateEmojiboard) { // 从emoji键盘切换到其他模式时
       self.textView.inputView = nil;
       [self.textView reloadInputViews];
       [self.textView becomeFirstResponder];
       if (toolState != PLVLWKeyboardToolStateKeyboard) {
           [self.textView resignFirstResponder];
       }
    }

    if (toolState == PLVLWKeyboardToolStateEmojiboard) { // 从其他模式切换到emoji键盘时
        // 在 iOS 9.3.1 上使用局部变量代替 tempInputView 在打开表情键盘退出时会出现内存问题
        self.tempInputView = [[UIView alloc] initWithFrame:CGRectZero];
        self.textView.inputView = self.tempInputView;
        [self.textView reloadInputViews];
        [self.textView becomeFirstResponder];
        [self.textView resignFirstResponder];
    }

    if (toolState != PLVLWKeyboardToolStateEmojiboard &&
        toolState != PLVLWKeyboardToolStateKeyboard) {
        self.textView.inputView = nil;
        [self.textView reloadInputViews];
        if (self.textView.isFirstResponder) {
            [self.textView resignFirstResponder];
        }
    }

    if (toolState != PLVLWKeyboardToolStateEmojiboard && toolState != PLVLWKeyboardToolStateKeyboard) {
        [self updateReplyModel:nil];
    }

    _toolState = toolState;

    if (_toolState == PLVLWKeyboardToolStateNormal) {
        self.keyboardActivated = NO;
        if (!waitKeyboardWillHide && !self.removingFromWindow) {
            [self animateRemoveFromWindow];
        }
    } else if (_toolState == PLVLWKeyboardToolStateKeyboard) {
        if (originState != PLVLWKeyboardToolStateKeyboard) {
            // 从emoji面板切换到键盘时，使用保存的真实键盘高度
            if (originState == PLVLWKeyboardToolStateEmojiboard && self.systemKeyboardHeight > 0) {
                self.keyboardHeight = self.systemKeyboardHeight;
            }
            if (self.keyboardHeight > 0 || originState == PLVLWKeyboardToolStateEmojiboard) {
                [self animateAddToWindow];
            }
            // 首次唤起键盘时 keyboardHeight 尚为 0，不在此处提前 addViewInWindow，
            // 改为对齐直播带货场景：等 keyboardWillShow 拿到真实键盘高度后统一 add + 滑动，保证随键盘顺滑上移
        }
    } else if (_toolState == PLVLWKeyboardToolStateEmojiboard) {
        self.keyboardHeight = self.emojiboardHeight;
        [self animateAddToWindow];
    }
    self.changingToolState = NO;
}

- (void)setImageEmotions:(NSArray *)imageEmotions {
    self.emojiboard.imageEmotions = imageEmotions;
}

- (void)setEnableSendImage:(BOOL)enableSendImage {
    _enableSendImage = enableSendImage;
    self.imageButton.hidden = self.isLandscape ? !enableSendImage : (!enableSendImage || self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion);
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

#pragma mark - [ Event ]

#pragma mark - Action
- (void)askQuestionButton:(UIButton *)sender {
    sender.selected = !sender.isSelected;
    self.keyboardToolMode = (sender.selected ? PLVLWKeyboardToolModeAskQuestion : PLVLWKeyboardToolModeNormal);
    self.imageButton.hidden = self.isLandscape ? !self.enableSendImage : (!self.enableSendImage || self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion);
    self.emojiboard.emojiMode = self.keyboardToolMode == PLVLWKeyboardToolModeAskQuestion ? PLVLWEmojiSelectToolModeSimple : PLVLWEmojiSelectToolModeDefault;
    [self updatePlaceholderLabelText];
    if (!self.enabledChatKeyboardTool) {
        [self tapAction:nil];
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardToolView:keyboardToolModeChanged:)]) {
        [self.delegate keyboardToolView:self keyboardToolModeChanged:self.keyboardToolMode];
    }
    // 触发布局更新，横屏需要重新计算 imageButton frame
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)sendButtonButton:(UIButton *)sender {
    [self sendTextAndClearTextView];
}

- (void)emojiButtonAction:(UIButton *)button {
    self.emojiButton.selected = !self.emojiButton.selected;
    self.toolState = self.emojiButton.selected ? PLVLWKeyboardToolStateEmojiboard : PLVLWKeyboardToolStateKeyboard;
}

- (void)imageButtonAction:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardToolViewWannaSendImage:)]) {
        [self.delegate keyboardToolViewWannaSendImage:self];
    }
    self.toolState = PLVLWKeyboardToolStateNormal;
}

- (void)tapAction:(UIGestureRecognizer *)gestureRecognizer {
    self.toolState = PLVLWKeyboardToolStateNormal;
}

- (void)textAreaViewTapAction:(UIGestureRecognizer *)gestureRecognizer {
    if (!self.textView.isFirstResponder) {
        [self.textView becomeFirstResponder];
    }
}

#pragma mark - NSNotification

- (void)keyboardWillShow:(NSNotification *)notification {
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    CGRect endFrame = [notification.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat newKeyboardHeight = [self plvlw_keyboardOverlapHeightFromKeyboardEndFrame:endFrame window:window];

    if (newKeyboardHeight > 0) {
        self.systemKeyboardHeight = newKeyboardHeight;
    }
    self.keyboardHeight = newKeyboardHeight;

    NSTimeInterval duration = [self plvlw_keyboardAnimationDurationFromNotification:notification];
    UIViewAnimationOptions options = [self plvlw_keyboardAnimationOptionsFromNotification:notification];

    // 填充视图先置于屏幕外，再随键盘一起滑入，避免瞬间铺底造成白色一闪
    [self plvlw_prepareKeyboardFillViewBeforeShowWithHeight:newKeyboardHeight window:window];
    [UIView animateWithDuration:duration delay:0 options:options animations:^{
        [self plvlw_updateKeyboardFillViewWithHeight:newKeyboardHeight window:window];
    } completion:nil];

    if (self.textView.isFirstResponder && self.toolState == PLVLWKeyboardToolStateKeyboard) {
        [self animateAddToWindowWithDuration:duration options:options];
    }
}

- (void)keyboardWillHide:(NSNotification *)notification {
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    self.keyboardHeight = 0;
    if ((!self.changingToolState || self.waitingKeyboardWillHide) &&
        !self.removingFromWindow &&
        self.superview == window &&
        (self.toolState == PLVLWKeyboardToolStateKeyboard || self.toolState == PLVLWKeyboardToolStateNormal)) {
        self.keyboardActivated = NO;
        [self animateRemoveFromWindowWithDuration:[self plvlw_keyboardAnimationDurationFromNotification:notification]
                                          options:[self plvlw_keyboardAnimationOptionsFromNotification:notification]];
    }
    self.waitingKeyboardWillHide = NO;
    [UIView animateWithDuration:[self plvlw_keyboardAnimationDurationFromNotification:notification]
                          delay:0
                        options:[self plvlw_keyboardAnimationOptionsFromNotification:notification]
                     animations:^{
        self.keyboardFillView.frame = CGRectMake(0,
                                                CGRectGetHeight(window.bounds),
                                                CGRectGetWidth(window.bounds),
                                                0);
    } completion:^(BOOL finished) {
        [self plvlw_updateKeyboardFillViewWithHeight:0 window:window];
    }];
}

- (void)interfaceOrientationDidChange:(NSNotification *)notification {
    UIDevice *device = [UIDevice currentDevice] ;
    if (device.orientation == UIDeviceOrientationLandscapeLeft && self.toolState == PLVLWKeyboardToolStateKeyboard) {
        self.toolState = PLVLWKeyboardToolStateNormal;
    }
}

#pragma mark - UITextView Delegate

- (BOOL)textViewShouldBeginEditing:(UITextView *)textView {
    // 提前设置keyboardActivated为YES，防止layoutSubviews中的冲突
    self.keyboardActivated = YES;
    self.toolState = PLVLWKeyboardToolStateKeyboard;
    [self.textView startEdit];
    [self checkSendBtnEnable:self.textView.attributedText.length > 0];
    return YES;
}

- (void)textViewDidEndEditing:(UITextView *)textView {
    if (self.textView.attributedText.length == 0) {
        [self.textView endEdit];
    }
    [self tapAction:nil];
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if(range.length + range.location > textView.text.length) { // Prevent crashing undo bug
        return NO;
    }

    if ([text isEqualToString:@"\n"]) {// 点击【发送】按钮
        [self sendTextAndClearTextView];
        return NO;
    }

    // 当前文本框字符长度（中英文、表情键盘上表情为一个字符，系统emoji为两个字符）
    NSUInteger newLength = [textView.text length] + [text length] - range.length;
    return (newLength <= PLVLWKeyboardMaxTextLength);// 字数超限
}

- (void)textViewDidChange:(UITextView *)textView {
    [self checkSendBtnEnable:self.textView.attributedText.length > 0];
    [self.textView attributedTextDidChange];
}

#pragma mark - CollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.commonFaces.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    PLVLWEmojiCollectionViewCell *cell  = [collectionView dequeueReusableCellWithReuseIdentifier:@"PLVLWDefaultEmojiCellId" forIndexPath:indexPath];
    PLVEmoticon *emojiModel = [self.commonFaces objectAtIndex:indexPath.row];
    //不用异步加载第一次进入界面滑动会卡顿
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        UIImage *emojiImage = [[PLVEmoticonManager sharedManager] imageForEmoticonName:emojiModel.imageName];
        dispatch_async(dispatch_get_main_queue(), ^{
            cell.imageView.image = emojiImage;
        });
    });
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    [self selectEmoji:[self.commonFaces objectAtIndex:indexPath.row]];
}
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat height = MIN(PLVScreenWidth, PLVScreenHeight) / 7;
    return CGSizeMake(height, height);
}

#pragma mark - PLVLWEmojiSelectViewDelegate

- (void)selectEmoji:(PLVEmoticon *)emojiModel {
    if ([self.textView.text length] >= PLVLWKeyboardMaxTextLength) { // 字数超限
        return;
    }
    if (self.textView.isInPlaceholder) {
        [self.textView startEdit];
    }
    NSRange cursorRange = self.textView.selectedRange;
    NSAttributedString *emojiAttrStr = [self.textView convertTextWithEmoji:emojiModel.text];
    [self.textView replaceCharactersInRange:cursorRange withAttributedString:emojiAttrStr];
    self.textView.selectedRange = NSMakeRange(cursorRange.location + emojiAttrStr.length, 0);
    [self textViewDidChange:self.textView];
    if (self.textView.selectedRange.location == self.textView.text.length) {
        CGFloat offsetY = MAX(self.textView.contentSize.height - self.textView.bounds.size.height, 0);
        [self.textView setContentOffset:CGPointMake(0.0, offsetY) animated:YES];
    }

    // 检查表情是否已在常用表情中
    if ([self.lastTapedEmojis containsObject:emojiModel]) {
        [self.lastTapedEmojis removeObject:emojiModel];
    }
    [self.lastTapedEmojis insertObject:emojiModel atIndex:0];
    if (self.lastTapedEmojis.count > 7) {
        [self.lastTapedEmojis removeLastObject];
    }
}

- (void)selectImageEmotions:(PLVImageEmotion *)emojiModel {
    if (!emojiModel.imageId ||
        ![emojiModel.imageId isKindOfClass:[NSString class]]) {
        return;
    }
    if (self.delegate && [self.delegate respondsToSelector:@selector(keyboardToolView:sendImageEmotionId:imageUrl:)]) {
        [self.delegate keyboardToolView:self
                     sendImageEmotionId:emojiModel.imageId
                               imageUrl:emojiModel.url];
    }
    //隐藏面板
    [self tapAction:nil];
}

- (void)deleteEmoji {
    NSRange cursorRange = self.textView.selectedRange;
    if (self.textView.attributedText.length > 0 && cursorRange.location > 0) {
        [self.textView replaceCharactersInRange:NSMakeRange(cursorRange.location - 1, 1) withAttributedString:self.textView.emptyContent];
         self.textView.selectedRange = NSMakeRange(cursorRange.location - 1, 0);
        [self textViewDidChange:self.textView];
    }
}

- (void)sendEmoji {
    [self sendTextAndClearTextView];
}

@end
