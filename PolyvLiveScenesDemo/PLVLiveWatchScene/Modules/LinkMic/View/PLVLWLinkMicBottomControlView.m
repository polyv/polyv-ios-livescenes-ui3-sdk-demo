//
//  PLVLWLinkMicBottomControlView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/29.
//  Copyright © 2025 PLV. All rights reserved.
//
//  底部连麦控制图标（plvlw_ 前缀，LW Watch bundle）
//  ┌─────────────────────────────────────┬──────────────────┐
//  │ 图标名称                             │ 用途             │
//  ├─────────────────────────────────────┼──────────────────┤
//  │ plvlw_linkmic_phone                 │ 挂断连麦         │
//  │ plvlw_linkmic_camera_open           │ 当前开 → 文案「关闭摄像头」 │
//  │ plvlw_linkmic_camera_close          │ 当前关 → 文案「开启摄像头」 │
//  │ plvlw_linkmic_camera_switch         │ 摄像头翻转       │
//  │ plvlw_linkmic_camera_switch_close   │ 摄像头翻转选中   │
//  │ plvlw_linkmic_mic_open              │ 当前开 → 文案「关闭麦克风」  │
//  │ plvlw_linkmic_mic_close             │ 当前关 → 文案「开启麦克风」  │
//  │ plvlw_linkmic_control_hide          │ 收起/隐藏（未用） │
//  └─────────────────────────────────────┴──────────────────┘
//

#import "PLVLWLinkMicBottomControlView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>
#import <PLVFoundationSDK/PLVColorUtil.h>
#import <PLVLiveScenesSDK/PLVLivePictureInPictureManager.h>

static const int kLinkMicBtnTouchInterval = 300;
static const CGFloat kAnimationDuration = 0.25;

static const CGFloat kLinkMicItemWidth = 80.0;
static const CGFloat kLinkMicItemHeight = 80.0;
static const CGFloat kLinkMicItemSpacing = 10.0;
static const CGFloat kLinkMicIconSize = 32.0;
static const CGFloat kLinkMicItemTopPadding = 20.0;
static const CGFloat kLinkMicIconTop = 12.0;
static const CGFloat kLinkMicIconTitleGap = 8.0;
static const CGFloat kLinkMicTitleHeight = 20.0;

#define PLVColor_OnOffButton_Green PLV_UIColorFromRGB(@"49d59b")
#define PLVColor_OnOffButton_Red PLV_UIColorFromRGB(@"fd5d5f")
#define PLVColor_OnOffButton_Gray PLV_UIColorFromRGB(@"565662")
#define PLVColor_LinkMicItemTitle [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6]

@interface PLVLWLinkMicBottomControlItemButton : UIButton
@end
@implementation PLVLWLinkMicBottomControlItemButton
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat titleTop = kLinkMicIconTop + kLinkMicIconSize + kLinkMicIconTitleGap;
    CGRect titleFrame = CGRectMake(0, titleTop, CGRectGetWidth(self.bounds), kLinkMicTitleHeight);
    if (!CGRectEqualToRect(self.titleLabel.frame, titleFrame)) {
        self.titleLabel.frame = titleFrame;
    }
}
@end

@interface PLVLWLinkMicBottomControlView ()

#pragma mark 状态
@property (nonatomic, assign) BOOL showRequestIndex;
@property (nonatomic, assign) NSTimeInterval linkMicBtnLastTimeInterval;
@property (nonatomic, assign) BOOL switchCameraButtonFront;
@property (nonatomic, assign) BOOL cameraButtonEnable;

#pragma mark UI
@property (nonatomic, strong) UIView *customMaskView;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UIButton *onOffButton;
@property (nonatomic, strong) UILabel *textLabel;
@property (nonatomic, strong) UILabel *detailLabel;
@property (nonatomic, strong) UIButton *cameraButton;
@property (nonatomic, strong) UIButton *switchCameraButton;
@property (nonatomic, strong) UIButton *micButton;
@property (nonatomic, strong) UIButton *hideButton;

@end

@implementation PLVLWLinkMicBottomControlView

#pragma mark - [ Life Period ]

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupData];
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    self.customMaskView.frame = self.bounds;

    CGFloat screenWidth = CGRectGetWidth(self.bounds);
    CGFloat screenHeight = CGRectGetHeight(self.bounds);

    CGFloat bottomSafeArea = 0;
    if (@available(iOS 11.0, *)) {
        bottomSafeArea = self.safeAreaInsets.bottom;
    }

    CGFloat contentHeight = [self calculateContentHeight] + bottomSafeArea;
    CGFloat contentY = screenHeight - contentHeight;
    self.contentView.frame = CGRectMake(0, contentY, screenWidth, contentHeight);
    [self setupCornerRadius];
    [self layoutContentViews];
}

#pragma mark - [ Public Methods ]

- (void)showInView:(UIView *)parentView {
    if (!parentView) { return; }

    self.frame = parentView.bounds;
    self.alpha = 0;
    [parentView addSubview:self];
    [parentView bringSubviewToFront:self];

    [UIView animateWithDuration:kAnimationDuration animations:^{
        self.alpha = 1.0;
    }];
}

- (void)dismiss {
    [UIView animateWithDuration:kAnimationDuration animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

- (void)updateStatus:(PLVLWLinkMicBottomControlStatus)status {
    _status = status;

    self.showRequestIndex = NO;
    self.detailLabel.alpha = 0;
    self.textLabel.font = [UIFont systemFontOfSize:16];

    if (status == PLVLWLinkMicBottomControlStatus_Default) {
        [self textLabelContentChange:PLVLocalizedString(@"申请连麦")];
        [self onOffButtonIconChange:NO];
        [self onOffButtonColorChange:PLVColor_OnOffButton_Green];
        [self mediaControlButtonsShow:NO];
        [self resetButtons];
        [self dismiss];
    } else if (status == PLVLWLinkMicBottomControlStatus_Open) {
        NSString *textLabelString = self.controlType == PLVLWLinkMicBottomControlType_Audio ?
            PLVLocalizedString(@"申请音频连麦") : PLVLocalizedString(@"申请视频连麦");
        [self textLabelContentChange:textLabelString];
        [self onOffButtonIconChange:NO];
        [self onOffButtonColorChange:PLVColor_OnOffButton_Green];
        [self mediaControlButtonsShow:NO];
        [self resetButtons];
        [self showInView:self.superview];
    } else if (status == PLVLWLinkMicBottomControlStatus_Waiting) {
        [self textLabelContentChange:PLVLocalizedString(@"请求中...")];
        [self onOffButtonRotate:YES];
        [self onOffButtonColorChange:PLVColor_OnOffButton_Red];
        [self showInView:self.superview];
    } else if (status == PLVLWLinkMicBottomControlStatus_Joined) {
        [self textLabelShow:NO];
        [self mediaControlButtonsShow:YES];
        [self showInView:self.superview];
    }

    [self setNeedsLayout];
}

- (void)updateControlType:(PLVLWLinkMicBottomControlType)type {
    _controlType = type;
    [self setNeedsLayout];
}

- (void)updateLinkMicRequestIndex:(NSInteger)index {
    if (self.status != PLVLWLinkMicBottomControlStatus_Waiting) {
        return;
    }

    if (index >= 0) {
        self.detailLabel.alpha = 1;
        self.textLabel.font = [UIFont systemFontOfSize:14];

        NSString *numberString = index >= 50 ? @"50+" : [NSString stringWithFormat:@"%zd", index+1];
        NSString *text = [NSString stringWithFormat:PLVLocalizedString(@"排队%@"), numberString];
        self.detailLabel.text = text;

        self.showRequestIndex = YES;
    } else {
        self.detailLabel.alpha = 0;
        self.textLabel.font = [UIFont systemFontOfSize:16];

        self.showRequestIndex = NO;
    }
    [self setNeedsLayout];
}

- (void)updateCameraButtonState:(BOOL)open {
    self.cameraButton.selected = !open;
    self.switchCameraButton.selected = !open;
    self.switchCameraButton.alpha = open ? 1.0 : 0.5;
}

- (void)updateMicButtonState:(BOOL)open {
    self.micButton.selected = !open;
}

- (void)updateSwitchCameraButtonState:(BOOL)front {
    self.switchCameraButtonFront = front;
}

#pragma mark - [ Private Methods ]

- (void)setupData {
    self.status = PLVLWLinkMicBottomControlStatus_Default;
    self.controlType = PLVLWLinkMicBottomControlType_Video;
    self.linkMicBtnLastTimeInterval = 0.0;
    self.cameraButtonEnable = YES;
    self.switchCameraButtonFront = YES;
}

- (UIImage *)getImageWithName:(NSString *)imageName {
    UIImage *image = [PLVLWUtils imageForWatchResource:imageName];
    return image;
}

- (void)setupUI {
    self.backgroundColor = UIColor.clearColor;

    [self addSubview:self.customMaskView];
    [self addSubview:self.contentView];

    [self.contentView addSubview:self.onOffButton];
    [self.contentView addSubview:self.textLabel];
    [self.contentView addSubview:self.detailLabel];
    [self.contentView addSubview:self.cameraButton];
    [self.contentView addSubview:self.switchCameraButton];
    [self.contentView addSubview:self.micButton];
    [self.contentView addSubview:self.hideButton];

    [self resetButtons];
}

- (void)resetButtons {
    _cameraButton.selected = YES;
    _switchCameraButton.selected = YES;
    _switchCameraButtonFront = YES;
    _micButton.selected = NO;
    _cameraButtonEnable = YES;
}

- (CGFloat)calculateContentHeight {
    CGFloat baseHeight = 60.0;
    CGFloat buttonAreaHeight = 0;
    if (self.status == PLVLWLinkMicBottomControlStatus_Joined) {
        buttonAreaHeight = kLinkMicItemTopPadding + kLinkMicIconTop + kLinkMicIconSize + kLinkMicIconTitleGap + kLinkMicTitleHeight;
    } else {
        buttonAreaHeight = self.showRequestIndex ? 50.0 : 40.0;
    }

    return baseHeight + buttonAreaHeight;
}

- (void)setupCornerRadius {
    if (CGRectGetWidth(self.contentView.bounds) > 0 && CGRectGetHeight(self.contentView.bounds) > 0) {
        UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:self.contentView.bounds
                                                       byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight
                                                             cornerRadii:CGSizeMake(16, 16)];
        CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
        maskLayer.frame = self.contentView.bounds;
        maskLayer.path = maskPath.CGPath;
        self.contentView.layer.mask = maskLayer;
    }
}

- (void)applyJoinedItemStyleToButton:(UIButton *)button {
    button.backgroundColor = [UIColor clearColor];
    button.contentVerticalAlignment = UIControlContentVerticalAlignmentTop;
    button.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    button.titleLabel.font = [UIFont systemFontOfSize:12];
    button.titleLabel.textAlignment = NSTextAlignmentCenter;
    [button setTitleColor:PLVColor_LinkMicItemTitle forState:UIControlStateNormal];
    [button setTitleColor:PLVColor_LinkMicItemTitle forState:UIControlStateSelected];
    CGFloat imgBottomInset = kLinkMicTitleHeight + kLinkMicIconTitleGap;
    CGFloat titleTopInset = kLinkMicIconTop + kLinkMicIconSize + kLinkMicIconTitleGap;
    CGFloat imgHorzInset = (kLinkMicItemWidth - kLinkMicIconSize) * 0.5;
    button.imageEdgeInsets = UIEdgeInsetsMake(kLinkMicIconTop, imgHorzInset, imgBottomInset, imgHorzInset);
    button.titleEdgeInsets = UIEdgeInsetsMake(titleTopInset, 0, 0, 0);
    button.tintColor = [UIColor blackColor];
    UIImage *imgNormal = [button imageForState:UIControlStateNormal];
    UIImage *imgSelected = [button imageForState:UIControlStateSelected];
    if (imgNormal) [button setImage:[imgNormal imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    if (imgSelected) [button setImage:[imgSelected imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateSelected];
    if (button == self.cameraButton) {
        [button setTitle:(button.selected ? PLVLocalizedString(@"开启摄像头") : PLVLocalizedString(@"关闭摄像头")) forState:UIControlStateNormal];
        [button setTitle:(button.selected ? PLVLocalizedString(@"开启摄像头") : PLVLocalizedString(@"关闭摄像头")) forState:UIControlStateSelected];
    } else if (button == self.micButton) {
        [button setTitle:(button.selected ? PLVLocalizedString(@"开启麦克风") : PLVLocalizedString(@"关闭麦克风")) forState:UIControlStateNormal];
        [button setTitle:(button.selected ? PLVLocalizedString(@"开启麦克风") : PLVLocalizedString(@"关闭麦克风")) forState:UIControlStateSelected];
    } else if (button == self.switchCameraButton) {
        [button setTitle:PLVLocalizedString(@"摄像头翻转") forState:UIControlStateNormal];
        [button setTitle:PLVLocalizedString(@"摄像头翻转") forState:UIControlStateSelected];
    } else if (button == self.onOffButton) {
        [button setTitle:PLVLocalizedString(@"挂断连麦") forState:UIControlStateNormal];
        [button setTitle:PLVLocalizedString(@"挂断连麦") forState:UIControlStateSelected];
    }
}

- (void)layoutContentViews {
    CGFloat contentWidth = CGRectGetWidth(self.contentView.bounds);
    CGFloat contentHeight = CGRectGetHeight(self.contentView.bounds);
    CGFloat bottomSafeArea = 0;
    if (@available(iOS 11.0, *)) {
        bottomSafeArea = self.safeAreaInsets.bottom;
    }
    CGFloat actualContentHeight = contentHeight - bottomSafeArea;
    CGFloat padding = 16.0;
    CGFloat buttonSize = 44.0;
    CGFloat buttonSpacing = 12.0;

    if (self.status == PLVLWLinkMicBottomControlStatus_Joined) {
        CGFloat totalItemsWidth = kLinkMicItemWidth * 4 + kLinkMicItemSpacing * 3;
        CGFloat startX = (contentWidth - totalItemsWidth) * 0.5;
        CGFloat itemY = (actualContentHeight - kLinkMicItemHeight) * 0.5;
        if (itemY < kLinkMicItemTopPadding) { itemY = kLinkMicItemTopPadding; }

        NSArray<UIButton *> *buttons = nil;
        if (self.controlType == PLVLWLinkMicBottomControlType_Video) {
            buttons = @[ self.cameraButton, self.micButton, self.switchCameraButton, self.onOffButton ];
        } else {
            buttons = @[ self.micButton, self.onOffButton ];
            self.cameraButton.hidden = YES;
            self.switchCameraButton.hidden = YES;
        }

        if (self.controlType == PLVLWLinkMicBottomControlType_Video) {
            NSArray<UIButton *> *videoButtons = @[ self.cameraButton, self.micButton, self.switchCameraButton, self.onOffButton ];
            for (NSUInteger idx = 0; idx < videoButtons.count; idx++) {
                UIButton *btn = videoButtons[idx];
                CGFloat x = startX + idx * (kLinkMicItemWidth + kLinkMicItemSpacing);
                btn.frame = CGRectMake(x, itemY, kLinkMicItemWidth, kLinkMicItemHeight);
                btn.hidden = NO;
                [self applyJoinedItemStyleToButton:btn];
            }
        } else {
            self.cameraButton.hidden = YES;
            self.switchCameraButton.hidden = YES;
            CGFloat twoWidth = kLinkMicItemWidth * 2 + kLinkMicItemSpacing;
            startX = (contentWidth - twoWidth) * 0.5;
            self.micButton.frame = CGRectMake(startX, itemY, kLinkMicItemWidth, kLinkMicItemHeight);
            self.onOffButton.frame = CGRectMake(startX + kLinkMicItemWidth + kLinkMicItemSpacing, itemY, kLinkMicItemWidth, kLinkMicItemHeight);
            [self applyJoinedItemStyleToButton:self.micButton];
            [self applyJoinedItemStyleToButton:self.onOffButton];
        }

        self.hideButton.hidden = YES;
        self.textLabel.hidden = YES;
        self.detailLabel.hidden = YES;
    } else {
        CGFloat centerX = contentWidth / 2.0;
        CGFloat centerY = actualContentHeight / 2.0;
        self.onOffButton.frame = CGRectMake(centerX - buttonSize / 2.0, centerY - buttonSize / 2.0, buttonSize, buttonSize);
        CGFloat textLabelWidth = contentWidth - padding * 2 - buttonSize - buttonSpacing;
        CGFloat textLabelHeight = self.showRequestIndex ? 20 : 22;
        CGFloat textLabelX = padding;
        CGFloat textLabelY = self.showRequestIndex ? (centerY - textLabelHeight - 2) : (centerY - textLabelHeight / 2.0);

        self.textLabel.frame = CGRectMake(textLabelX, textLabelY, textLabelWidth, textLabelHeight);
        self.detailLabel.frame = CGRectMake(textLabelX, textLabelY + textLabelHeight, textLabelWidth, 17);
        self.cameraButton.hidden = YES;
        self.switchCameraButton.hidden = YES;
        self.micButton.hidden = YES;
        self.hideButton.hidden = YES;

        self.textLabel.hidden = NO;
        self.detailLabel.hidden = !self.showRequestIndex;
    }
}

#pragma mark - Animation

- (void)onOffButtonIconChange:(BOOL)showSettingIcon {
}

- (void)onOffButtonColorChange:(UIColor *)color {
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:kAnimationDuration animations:^{
        [weakSelf.onOffButton setBackgroundColor:color];
    }];
}

- (void)onOffButtonRotate:(BOOL)rotate {
    if (rotate) {
        CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
        animation.duration = kAnimationDuration;
        animation.fromValue = @(0.0);
        animation.toValue = @(0.71 * M_PI);
        animation.removedOnCompletion = NO;
        animation.fillMode = kCAFillModeForwards;
        [self.onOffButton.layer addAnimation:animation forKey:@"plv-rotate-layer"];
    } else {
        CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
        animation.duration = kAnimationDuration;
        animation.fromValue = @(0.71 * M_PI);
        animation.toValue = @(0.0);
        animation.removedOnCompletion = NO;
        animation.fillMode = kCAFillModeForwards;
        [self.onOffButton.layer addAnimation:animation forKey:@"plv-rotate-layer"];
    }
}

- (void)textLabelContentChange:(NSString *)text {
    self.textLabel.text = text;
    __weak typeof(self) weakSelf = self;
    NSTimeInterval totalTime = kAnimationDuration;
    [UIView animateWithDuration:(totalTime / 2.0) animations:^{
        weakSelf.textLabel.alpha = 0;
    } completion:^(BOOL finished) {
        if (weakSelf.status != PLVLWLinkMicBottomControlStatus_Joined) {
            [UIView animateWithDuration:(totalTime / 2.0) animations:^{
                weakSelf.textLabel.alpha = 1;
            }];
        }
    }];
}

- (void)textLabelShow:(BOOL)show {
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:kAnimationDuration animations:^{
        weakSelf.textLabel.alpha = show ? 1.0 : 0.0;
    }];
}

- (void)mediaControlButtonsShow:(BOOL)show {
    CGFloat alpha = show ? 1.0 : 0.0;
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:kAnimationDuration animations:^{
        weakSelf.cameraButton.alpha = weakSelf.cameraButtonEnable ? alpha : 0.5;
        weakSelf.switchCameraButton.alpha = show ? (weakSelf.switchCameraButton.selected ? 0.5 : 1.0) : 0.0;
        weakSelf.micButton.alpha = alpha;
        weakSelf.onOffButton.alpha = alpha;
        weakSelf.hideButton.alpha = 0.0;
        weakSelf.cameraButton.hidden = !show || (weakSelf.controlType == PLVLWLinkMicBottomControlType_Audio);
        weakSelf.switchCameraButton.hidden = !show || (weakSelf.controlType == PLVLWLinkMicBottomControlType_Audio);
        weakSelf.micButton.hidden = !show;
        weakSelf.onOffButton.hidden = !show;
        weakSelf.hideButton.hidden = YES;
    }];
}

#pragma mark - Actions

- (void)maskTapped:(UITapGestureRecognizer *)gesture {
    CGPoint point = [gesture locationInView:self];
    if (!CGRectContainsPoint(self.contentView.frame, point)) {
        [self dismiss];
    }
}

- (void)onOffButtonAction:(UIButton *)button {
    if ([PLVLivePictureInPictureManager sharedInstance].pictureInPictureActive) {
        return;
    }
    NSTimeInterval curTimeInterval = [PLVFdUtil curTimeInterval];
    if (curTimeInterval - self.linkMicBtnLastTimeInterval > kLinkMicBtnTouchInterval) {
        if ([self.delegate respondsToSelector:@selector(bottomControlView:didTapOnOffWithStatus:)]) {
            [self.delegate bottomControlView:self didTapOnOffWithStatus:self.status];
        }
        if (self.status == PLVLWLinkMicBottomControlStatus_Joined) {
            [self dismiss];
        }
    }
    self.linkMicBtnLastTimeInterval = curTimeInterval;
}

- (void)cameraButtonAction:(UIButton *)button {
    button.enabled = NO;
    BOOL wannaOpen = self.cameraButton.selected && self.cameraButtonEnable;
    if ([self.delegate respondsToSelector:@selector(bottomControlView:didTapCameraOpen:completion:)]) {
        __weak typeof(self) weakSelf = self;
        [self.delegate bottomControlView:self didTapCameraOpen:wannaOpen completion:^(BOOL openResult) {
            dispatch_async(dispatch_get_main_queue(), ^{
                button.enabled = YES;
                if (openResult) {
                    button.selected = !wannaOpen;
                    weakSelf.switchCameraButton.selected = !wannaOpen;
                    weakSelf.switchCameraButton.alpha = wannaOpen ? 1.0 : 0.5;
                }
            });
        }];
    } else {
        button.enabled = YES;
    }
    [self setNeedsLayout];
}

- (void)switchCameraButtonAction:(UIButton *)button {
    if (_switchCameraButton.selected) { return; }
    _switchCameraButtonFront = !_switchCameraButtonFront;
    if ([self.delegate respondsToSelector:@selector(bottomControlView:didTapSwitchCamera:)]) {
        [self.delegate bottomControlView:self didTapSwitchCamera:_switchCameraButtonFront];
    }
}

- (void)micButtonAction:(UIButton *)button {
    button.selected = !button.selected;
    if ([self.delegate respondsToSelector:@selector(bottomControlView:didTapMicOpen:)]) {
        [self.delegate bottomControlView:self didTapMicOpen:!button.selected];
    }
    [self setNeedsLayout];
}

- (void)hideButtonAction:(UIButton *)button {
    [self dismiss];
}

#pragma mark - Getters

- (UIView *)customMaskView {
    if (!_customMaskView) {
        _customMaskView = [[UIView alloc] init];
        _customMaskView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(maskTapped:)];
        [_customMaskView addGestureRecognizer:tap];
    }
    return _customMaskView;
}

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.backgroundColor = [UIColor whiteColor];
    }
    return _contentView;
}

- (UIButton *)onOffButton {
    if (!_onOffButton) {
        _onOffButton = [PLVLWLinkMicBottomControlItemButton buttonWithType:UIButtonTypeCustom];
        _onOffButton.layer.cornerRadius = 22.0;
        _onOffButton.adjustsImageWhenHighlighted = NO;
        [_onOffButton setBackgroundColor:PLVColor_OnOffButton_Green];
        UIImage *phoneImage = [self getImageWithName:@"plvlw_linkmic_phone"];
        if (!phoneImage) {
            phoneImage = [UIImage systemImageNamed:@"phone.fill"];
        }
        [_onOffButton setImage:phoneImage forState:UIControlStateNormal];
        [_onOffButton addTarget:self action:@selector(onOffButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _onOffButton;
}

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.text = PLVLocalizedString(@"申请连麦");
        _textLabel.textAlignment = NSTextAlignmentLeft;
        _textLabel.textColor = [UIColor blackColor];
        _textLabel.font = [UIFont systemFontOfSize:16];
    }
    return _textLabel;
}

- (UILabel *)detailLabel {
    if (!_detailLabel) {
        _detailLabel = [[UILabel alloc] init];
        _detailLabel.textAlignment = NSTextAlignmentLeft;
        _detailLabel.textColor = [UIColor colorWithWhite:0.6 alpha:1.0];
        _detailLabel.font = [UIFont systemFontOfSize:12];
    }
    return _detailLabel;
}

- (UIButton *)cameraButton {
    if (!_cameraButton) {
        _cameraButton = [PLVLWLinkMicBottomControlItemButton buttonWithType:UIButtonTypeCustom];
        _cameraButton.alpha = 0;
        UIImage *openImage = [self getImageWithName:@"plvlw_linkmic_camera_open"];
        UIImage *closeImage = [self getImageWithName:@"plvlw_linkmic_camera_close"];
        if (!openImage) openImage = [UIImage systemImageNamed:@"video.fill"];
        if (!closeImage) closeImage = [UIImage systemImageNamed:@"video.slash.fill"];
        [_cameraButton setImage:openImage forState:UIControlStateNormal];
        [_cameraButton setImage:closeImage forState:UIControlStateSelected];
        [_cameraButton addTarget:self action:@selector(cameraButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _cameraButton;
}

- (UIButton *)switchCameraButton {
    if (!_switchCameraButton) {
        _switchCameraButton = [PLVLWLinkMicBottomControlItemButton buttonWithType:UIButtonTypeCustom];
        UIImage *normalImage = [self getImageWithName:@"plvlw_linkmic_camera_switch"];
        UIImage *selectedImage = [self getImageWithName:@"plvlw_linkmic_camera_switch"];
        [_switchCameraButton setImage:normalImage forState:UIControlStateNormal];
        [_switchCameraButton setImage:selectedImage forState:UIControlStateSelected];
        [_switchCameraButton addTarget:self action:@selector(switchCameraButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _switchCameraButton;
}

- (UIButton *)micButton {
    if (!_micButton) {
        _micButton = [PLVLWLinkMicBottomControlItemButton buttonWithType:UIButtonTypeCustom];
        _micButton.alpha = 0;
        UIImage *openImage = [self getImageWithName:@"plvlw_linkmic_mic_open"];
        UIImage *closeImage = [self getImageWithName:@"plvlw_linkmic_mic_close"];
        if (!openImage) openImage = [UIImage systemImageNamed:@"mic.fill"];
        if (!closeImage) closeImage = [UIImage systemImageNamed:@"mic.slash.fill"];
        [_micButton setImage:openImage forState:UIControlStateNormal];
        [_micButton setImage:closeImage forState:UIControlStateSelected];
        [_micButton addTarget:self action:@selector(micButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _micButton;
}

- (UIButton *)hideButton {
    if (!_hideButton) {
        _hideButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _hideButton.alpha = 0;
        UIImage *hideImage = [self getImageWithName:@"plvlw_linkmic_control_hide"];
        if (!hideImage) hideImage = [UIImage systemImageNamed:@"chevron.down"];
        [_hideButton setImage:hideImage forState:UIControlStateNormal];
        [_hideButton addTarget:self action:@selector(hideButtonAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _hideButton;
}

@end
