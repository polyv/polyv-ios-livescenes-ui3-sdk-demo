//
//  PLVLWLinkMicApplyingView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLinkMicApplyingView.h"
#import "PLVLWUtils.h"
#import <PLVFoundationSDK/PLVColorUtil.h>
#import <SDWebImage/UIImageView+WebCache.h>
#import "PLVMultiLanguageManager.h"

static const CGFloat kDialogWidth = 296.0;
static const CGFloat kDialogCornerRadius = 12.0;
static const CGFloat kDotSize = 3.0;
static const CGFloat kDotSpacing = 6.0;

@interface PLVLWLinkMicApplyingView ()

@property (nonatomic, strong) UIView *plv_maskView;
@property (nonatomic, strong) UIView *containerView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIImageView *localAvatarView;
@property (nonatomic, strong) UIImageView *teacherAvatarView;
@property (nonatomic, strong) UIView *dotsContainer;
@property (nonatomic, strong) NSArray<UIView *> *dotViews;
@property (nonatomic, strong) UIButton *cancelButton;
@property (nonatomic, strong) UILabel *teacherBadgeLabel;

@property (nonatomic, strong) NSTimer *dotTimer;
@property (nonatomic, assign) NSInteger dotPhase;

@end

@implementation PLVLWLinkMicApplyingView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];

        // 复用基类 closeButton，子类重设图标与点击逻辑（仅隐藏）
        [self.closeButton setImage:[PLVLWUtils imageForWatchResource:@"plv_floating_winow_close_btn"] forState:UIControlStateNormal];
        [self.closeButton removeTarget:nil action:NULL forControlEvents:UIControlEventTouchUpInside];
        [self.closeButton addTarget:self action:@selector(closeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        self.closeButtonActionBlock = nil;
    }
    return self;
}

- (void)dealloc {
    [self stopDotAnimation];
}

- (void)layoutSubviews {
    // 不调用基类 layoutSubviews，避免全屏 view 被基类圆角 mask 裁剪

    // 蒙层铺满
    self.plv_maskView.frame = self.bounds;

    CGFloat viewWidth = CGRectGetWidth(self.bounds);
    CGFloat viewHeight = CGRectGetHeight(self.bounds);

    // 安全区
    CGFloat bottomSafeArea = 0;
    if (@available(iOS 11.0, *)) {
        bottomSafeArea = self.safeAreaInsets.bottom;
    }

    // 布局常量
    CGFloat horizontalPadding = 20.0;
    CGFloat titleTop = 15.0;          // 标题距离 containerView 顶部 15
    CGFloat titleDescSpacing = 35.0;  // 标题到底下一级文案间距 35
    CGFloat descAvatarSpacing = 20.0; // 下一级文案到底部头像间距 20
    CGFloat avatarSize = 46.0;
    CGFloat avatarEdgeSpacing = 40.0; // 两个头像边缘之间的间距
    CGFloat avatarCenterSpacing = avatarSize + avatarEdgeSpacing; // 中心点之间的距离 = 头像宽度 + 边缘间距
    CGFloat avatarOffsetFromCenter = avatarCenterSpacing * 0.5;
    CGFloat badgeOffsetFromAvatarBottom = 10.0; // 主讲标签相对头像底部偏移
    CGFloat badgeHeight = 14.0;
    CGFloat badgeToCancelSpacing = 30.0;        // 主讲标签到底部按钮间距 30
    CGFloat avatarCancelSpacing = 0.0;          // 不再直接使用头像到按钮的间距，这里置 0
    CGFloat cancelHeight = 44.0;
    CGFloat cancelBottomMargin = 20.0;

    // 计算标题和描述文案尺寸
    CGFloat labelMaxWidth = viewWidth - horizontalPadding * 2.0;
    CGSize titleSize = [self.titleLabel sizeThatFits:CGSizeMake(labelMaxWidth, CGFLOAT_MAX)];
    CGSize descSize = [self.descLabel sizeThatFits:CGSizeMake(labelMaxWidth, CGFLOAT_MAX)];
    CGFloat titleHeight = 22.0; // 标题高度固定 22
    CGFloat titleWidth = MIN(labelMaxWidth, titleSize.width);
    CGFloat descHeight = 20.0;  // 下一级文案高度固定 20
    CGFloat descWidth = MIN(labelMaxWidth, descSize.width);

    // 计算容器高度（包含底部安全区）
    // 取消按钮与底部距离：最小20，如果安全距离大于20则用安全距离
    CGFloat actualBottomMargin = MAX(cancelBottomMargin, bottomSafeArea);
    CGFloat contentHeight =
    titleTop + titleHeight +
    titleDescSpacing + descHeight +
    descAvatarSpacing + avatarSize +
    badgeOffsetFromAvatarBottom + badgeHeight +
    badgeToCancelSpacing + cancelHeight +
    actualBottomMargin;

    CGFloat containerY = viewHeight - contentHeight;
    if (containerY < 0) { containerY = 0; } // 防御，避免超出
    self.containerView.frame = CGRectMake(0, containerY, viewWidth, contentHeight);

    // 标题
    CGFloat currentY = titleTop;
    self.titleLabel.frame = CGRectMake((viewWidth - titleWidth) * 0.5,
                                       currentY,
                                       titleWidth,
                                       titleHeight);

    // 右上角关闭按钮（24x24，距右侧 20）
    CGFloat closeButtonSize = 24.0;
    CGFloat closeRightMargin = 20.0;
    CGFloat closeX = viewWidth - closeRightMargin - closeButtonSize;
    CGFloat closeCenterY = CGRectGetMidY(self.titleLabel.frame);
    CGFloat closeY = closeCenterY - closeButtonSize * 0.5;
    self.closeButton.frame = CGRectMake(closeX, closeY, closeButtonSize, closeButtonSize);

    // 描述
    currentY += titleHeight + titleDescSpacing;
    self.descLabel.frame = CGRectMake((viewWidth - descWidth) * 0.5,
                                      currentY,
                                      descWidth,
                                      descHeight);

    // 头像
    currentY += descHeight + descAvatarSpacing;
    CGFloat centerX = viewWidth * 0.5;
    CGFloat avatarY = currentY;

    self.localAvatarView.frame = CGRectMake(centerX - avatarOffsetFromCenter - avatarSize * 0.5,
                                            avatarY,
                                            avatarSize,
                                            avatarSize);

    self.teacherAvatarView.frame = CGRectMake(centerX + avatarOffsetFromCenter - avatarSize * 0.5,
                                              avatarY,
                                              avatarSize,
                                              avatarSize);

    // 主讲标签
    CGFloat badgeWidth = 46.0;
    CGFloat badgeX = CGRectGetMidX(self.teacherAvatarView.frame) - badgeWidth * 0.5;
    // 与之前 AutoLayout 一致：bottom 在头像 bottom 下方 10pt
    CGFloat badgeY = CGRectGetMaxY(self.teacherAvatarView.frame) + badgeOffsetFromAvatarBottom - badgeHeight;
    self.teacherBadgeLabel.frame = CGRectMake(badgeX, badgeY, badgeWidth, badgeHeight);

    // 中间三个点的容器
    CGFloat dotsWidth = kDotSize * 3.0 + kDotSpacing * 2.0;
    CGFloat dotsHeight = kDotSize;
    CGFloat dotsY = avatarY + (avatarSize - dotsHeight) * 0.5;
    self.dotsContainer.frame = CGRectMake((viewWidth - dotsWidth) * 0.5,
                                          dotsY,
                                          dotsWidth,
                                          dotsHeight);

    // 取消申请按钮
    CGFloat cancelWidth = viewWidth - horizontalPadding * 2.0;
    CGFloat cancelX = horizontalPadding;
    CGFloat cancelY = CGRectGetMaxY(self.teacherBadgeLabel.frame) + badgeToCancelSpacing;
    self.cancelButton.frame = CGRectMake(cancelX, cancelY, cancelWidth, cancelHeight);

    // 刷新三个点
    [self layoutDots];
}

#pragma mark - Public Methods

- (void)updateLocalAvatar:(NSString * _Nullable)localAvatar teacherAvatar:(NSString * _Nullable)teacherAvatar {
    UIImage *placeholder = [PLVLWUtils imageForWatchResource:@"plvlw_anchor_default_avatar"];
    NSURL *localURL = [localAvatar length] ? [NSURL URLWithString:localAvatar] : nil;
    NSURL *teacherURL = [teacherAvatar length] ? [NSURL URLWithString:teacherAvatar] : nil;
    [self.localAvatarView sd_setImageWithURL:localURL placeholderImage:placeholder];
    [self.teacherAvatarView sd_setImageWithURL:teacherURL placeholderImage:placeholder];
}

- (void)showInView:(UIView *)parentView {
    if (!parentView) { return; }

    self.frame = parentView.bounds;
    self.alpha = 0;
    [parentView addSubview:self];
    [parentView bringSubviewToFront:self];

    [self startDotAnimation];

    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 1.0;
    }];
}

- (void)dismiss {
    [self stopDotAnimation];
    [UIView animateWithDuration:0.2 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

#pragma mark - Actions

- (void)cancelButtonTapped:(id)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(linkMicApplyingViewDidTapCancel:)]) {
        [self.delegate linkMicApplyingViewDidTapCancel:self];
    }
    [self dismiss];
}

- (void)closeButtonTapped:(id)sender {
    // 仅隐藏，不触发上层逻辑
    [self dismiss];
}

- (void)maskTapped:(UITapGestureRecognizer *)gesture {
    CGPoint point = [gesture locationInView:self];
    if (!CGRectContainsPoint(self.containerView.frame, point)) {
        [self closeButtonTapped:nil];
    }
}

- (void)dotTick {
    self.dotPhase = (self.dotPhase + 1) % 3;
    CGFloat alphas[] = {1.0, 0.6, 0.1};
    for (NSInteger i = 0; i < self.dotViews.count; i++) {
        UIView *dot = self.dotViews[i];
        NSInteger index = (i + self.dotPhase) % 3;
        dot.alpha = alphas[index];
    }
}

#pragma mark - Private

- (void)setupUI {
    self.backgroundColor = UIColor.clearColor;

    // 懒加载组件，仅触发创建并挂载
    [self addSubview:self.plv_maskView];
    [self addSubview:self.containerView];
    [self.containerView addSubview:self.titleLabel];
    [self.containerView addSubview:self.descLabel];
    [self.containerView addSubview:self.localAvatarView];
    [self.containerView addSubview:self.teacherAvatarView];
    [self.containerView addSubview:self.teacherBadgeLabel];
    [self.containerView addSubview:self.dotsContainer];
    [self.containerView addSubview:self.cancelButton];
    // 复用基类 closeButton 放到 container 内
    [self.containerView addSubview:self.closeButton];
}

- (void)refreshDotsImmediately {
    self.dotPhase = 0;
    [self layoutDots];
}

- (void)layoutDots {
    if (self.dotViews.count != 3) { return; }
    CGFloat dotSize = kDotSize;
    CGFloat spacing = kDotSpacing;
    CGFloat totalWidth = dotSize * 3 + spacing * 2;
    CGFloat startX = (CGRectGetWidth(self.dotsContainer.bounds) - totalWidth) * 0.5;
    CGFloat centerY = CGRectGetHeight(self.dotsContainer.bounds) * 0.5;
    NSArray<NSNumber *> *alphas = @[@1.0, @0.6, @0.1];

    for (NSInteger i = 0; i < self.dotViews.count; i++) {
        UIView *dot = self.dotViews[i];
        CGFloat x = startX + i * (dotSize + spacing);
        dot.frame = CGRectMake(x, centerY - dotSize * 0.5, dotSize, dotSize);
        NSInteger alphaIndex = (i + self.dotPhase) % 3;
        dot.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC" alpha:alphas[alphaIndex].floatValue];
        dot.layer.cornerRadius = dotSize * 0.5;
    }
}

- (void)startDotAnimation {
    [self stopDotAnimation];
    self.dotTimer = [NSTimer scheduledTimerWithTimeInterval:0.45 target:self selector:@selector(dotTick) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.dotTimer forMode:NSRunLoopCommonModes];
}

- (void)stopDotAnimation {
    if (self.dotTimer) {
        [self.dotTimer invalidate];
        self.dotTimer = nil;
    }
}

#pragma mark - Lazy Load

- (UIView *)plv_maskView {
    if (!_plv_maskView) {
        _plv_maskView = [[UIView alloc] init];
        _plv_maskView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(maskTapped:)];
        [_plv_maskView addGestureRecognizer:tap];
    }
    return _plv_maskView;
}

- (UIView *)containerView {
    if (!_containerView) {
        _containerView = [[UIView alloc] init];
        _containerView.backgroundColor = [UIColor whiteColor];
        _containerView.layer.cornerRadius = kDialogCornerRadius;
        _containerView.layer.masksToBounds = YES;
    }
    return _containerView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.text = PLVLocalizedString(@"申请连麦中");
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.font = [UIFont fontWithName:@"PingFangSC-Semibold" size:20];
        _titleLabel.textColor = [PLVColorUtil colorFromHexString:@"#202020"];
    }
    return _titleLabel;
}

- (UILabel *)descLabel {
    if (!_descLabel) {
        _descLabel = [[UILabel alloc] init];
        _descLabel.text = PLVLocalizedString(@"连麦申请成功，等待接通中...");
        _descLabel.textAlignment = NSTextAlignmentCenter;
        _descLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
        _descLabel.textColor = [PLVColorUtil colorFromHexString:@"#A0A1A7"];
        _descLabel.numberOfLines = 1;
    }
    return _descLabel;
}

- (UIImageView *)localAvatarView {
    if (!_localAvatarView) {
        _localAvatarView = [[UIImageView alloc] init];
        _localAvatarView.contentMode = UIViewContentModeScaleAspectFill;
        _localAvatarView.layer.cornerRadius = 23;
        _localAvatarView.layer.masksToBounds = YES;
        _localAvatarView.layer.borderWidth = 1;
        _localAvatarView.layer.borderColor = [PLVColorUtil colorFromHexString:@"#F0F1F5"].CGColor;
    }
    return _localAvatarView;
}

- (UIImageView *)teacherAvatarView {
    if (!_teacherAvatarView) {
        _teacherAvatarView = [[UIImageView alloc] init];
        _teacherAvatarView.contentMode = UIViewContentModeScaleAspectFill;
        _teacherAvatarView.layer.cornerRadius = 23;
        _teacherAvatarView.layer.masksToBounds = YES;
        _teacherAvatarView.layer.borderWidth = 1;
        _teacherAvatarView.layer.borderColor = [PLVColorUtil colorFromHexString:@"#F0F1F5"].CGColor;
    }
    return _teacherAvatarView;
}

- (UILabel *)teacherBadgeLabel {
    if (!_teacherBadgeLabel) {
        _teacherBadgeLabel = [[UILabel alloc] init];
        _teacherBadgeLabel.text = PLVLocalizedString(@"主讲");
        _teacherBadgeLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:12];
        _teacherBadgeLabel.textColor = [UIColor whiteColor];
        _teacherBadgeLabel.textAlignment = NSTextAlignmentCenter;
        _teacherBadgeLabel.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
        _teacherBadgeLabel.layer.cornerRadius = 7;
        _teacherBadgeLabel.layer.masksToBounds = YES;
    }
    return _teacherBadgeLabel;
}

- (UIView *)dotsContainer {
    if (!_dotsContainer) {
        _dotsContainer = [[UIView alloc] init];

        NSMutableArray *dots = [NSMutableArray arrayWithCapacity:3];
        for (NSInteger i = 0; i < 3; i++) {
            UIView *dot = [[UIView alloc] init];
            dot.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
            dot.layer.cornerRadius = kDotSize * 0.5;
            dot.layer.masksToBounds = YES;
            dot.translatesAutoresizingMaskIntoConstraints = YES; // 手动 frame
            [_dotsContainer addSubview:dot];
            [dots addObject:dot];
        }
        self.dotViews = [dots copy];

        [self refreshDotsImmediately];
    }
    return _dotsContainer;
}

- (UIButton *)cancelButton {
    if (!_cancelButton) {
        _cancelButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _cancelButton.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
        _cancelButton.layer.cornerRadius = 22;
        _cancelButton.layer.masksToBounds = YES;
        [_cancelButton setTitle:PLVLocalizedString(@"取消申请") forState:UIControlStateNormal];
        [_cancelButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _cancelButton.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:18];
        [_cancelButton addTarget:self action:@selector(cancelButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _cancelButton;
}

@end
