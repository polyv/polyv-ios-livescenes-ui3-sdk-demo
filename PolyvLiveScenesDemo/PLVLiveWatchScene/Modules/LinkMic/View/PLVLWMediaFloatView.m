//
//  PLVLWMediaFloatView.m
//  PolyvLiveScenesDemo
//

#import "PLVLWMediaFloatView.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>

@interface PLVLWMediaFloatView ()

@property (nonatomic, strong) UIView *contentContainerView;
@property (nonatomic, assign, getter=isEnlarged) BOOL enlarged;
@property (nonatomic, assign) CGFloat smallSideLength;
@property (nonatomic, assign) CGFloat largeSideLength;
@property (nonatomic, assign) CGPoint lastPanLocation;

@property (nonatomic, strong) CAGradientLayer *shadowLayer;
@property (nonatomic, strong) UILabel *nicknameLabel;
@property (nonatomic, strong) UIImageView *micIndicatorView;
@property (nonatomic, strong) UIImage *micOpenImage;
@property (nonatomic, strong) UIImage *micClosedImage;

@end

@implementation PLVLWMediaFloatView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self commonInit];
    }
    return self;
}

- (instancetype)init {
    if (self = [super initWithFrame:CGRectZero]) {
        [self commonInit];
    }
    return self;
}

- (void)commonInit {
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.8];
    self.layer.cornerRadius = 8.0;
    self.clipsToBounds = YES;

    // 默认尺寸（正方形），具体值由外部 frame 控制，这里仅用于放大逻辑计算
    BOOL isPad = ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad);
    self.smallSideLength = isPad ? 96.0 : 72.0;
    self.largeSideLength = self.smallSideLength * 1.6;

    _contentContainerView = [[UIView alloc] initWithFrame:self.bounds];
    _contentContainerView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:_contentContainerView];

    [self.layer addSublayer:self.shadowLayer];
    [self addSubview:self.nicknameLabel];
    [self addSubview:self.micIndicatorView];

    self.enlarged = NO;

    // 手势：单击与主画面交换、拖动移动
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [self addGestureRecognizer:tap];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [self addGestureRecognizer:pan];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = CGRectGetWidth(self.bounds);
    CGFloat h = CGRectGetHeight(self.bounds);
    self.contentContainerView.frame = self.bounds;

    CGFloat shadowH = 24.0;
    self.shadowLayer.frame = CGRectMake(0, h - shadowH, w, shadowH);

    CGFloat micSize = 16.0;
    CGFloat bottomInset = 4.0;
    CGFloat nicknameH = 16.0;
    self.micIndicatorView.frame = CGRectMake(4.0, h - bottomInset - micSize, micSize, micSize);
    CGFloat nameX = CGRectGetMaxX(self.micIndicatorView.frame);
    self.nicknameLabel.frame = CGRectMake(nameX, h - bottomInset - nicknameH, w - nameX - 4.0, nicknameH);
}

#pragma mark - Public

- (void)displayContentView:(UIView *)contentView {
    if (!contentView || ![contentView isKindOfClass:[UIView class]]) {
        return;
    }
    for (UIView *sub in [self.contentContainerView.subviews copy]) {
        [sub removeFromSuperview];
    }
    contentView.frame = self.contentContainerView.bounds;
    contentView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.contentContainerView addSubview:contentView];
}

- (void)displayExternalView:(UIView *)externalView {
    [self displayContentView:externalView];
}

- (void)setNicknameLabalWithText:(NSString *)nicknameText {
    if ([PLVFdUtil checkStringUseable:nicknameText]) {
        self.nicknameLabel.text = nicknameText;
    } else {
        self.nicknameLabel.text = @"";
    }
}

- (void)setMicStateImagesOpen:(UIImage *)openImage closed:(UIImage *)closedImage {
    _micOpenImage = openImage;
    _micClosedImage = closedImage;
    self.micIndicatorView.hidden = (openImage == nil && closedImage == nil);
}

- (void)setMicOpen:(BOOL)open {
    if (open && _micOpenImage) {
        self.micIndicatorView.image = _micOpenImage;
        self.micIndicatorView.hidden = NO;
    } else if (!open && _micClosedImage) {
        self.micIndicatorView.image = _micClosedImage;
        self.micIndicatorView.hidden = NO;
    } else {
        self.micIndicatorView.hidden = (_micOpenImage == nil && _micClosedImage == nil);
    }
}

- (void)setFloatViewVisible:(BOOL)visible animated:(BOOL)animated {
    if (!animated) {
        self.alpha = visible ? 1.0 : 0.0;
        self.hidden = !visible;
        return;
    }
    if (visible) {
        self.hidden = NO;
    }
    [UIView animateWithDuration:0.25
                     animations:^{
        self.alpha = visible ? 1.0 : 0.0;
    } completion:^(BOOL finished) {
        self.hidden = !visible;
    }];
}

- (void)triggerViewExchangeEvent {
    UIView *externalView = self.contentContainerView.subviews.firstObject;
    if (!externalView) {
        return;
    }
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWMediaFloatView:wantExchangeWithExternalView:)]) {
        UIView *viewFromMain = [self.delegate plvLWMediaFloatView:self
                                   wantExchangeWithExternalView:externalView];
        if (viewFromMain) {
            [self displayExternalView:viewFromMain];
        }
    }
}

- (void)toggleEnlarged {
    self.enlarged = !self.enlarged;
    CGFloat targetSide = self.enlarged ? self.largeSideLength : self.smallSideLength;
    if (CGRectIsEmpty(self.bounds)) return;

    // 以当前中心为锚点调整大小
    CGPoint center = self.center;
    CGRect newFrame = CGRectMake(center.x - targetSide / 2.0,
                                 center.y - targetSide / 2.0,
                                 targetSide,
                                 targetSide);
    newFrame = [self clampFrame:newFrame withinBounds:self.draggableBounds];

    [UIView animateWithDuration:0.2
                     animations:^{
        self.frame = newFrame;
    }];
}

#pragma mark - Gesture

- (void)handleTap:(UITapGestureRecognizer *)tap {
    if (tap.state != UIGestureRecognizerStateEnded) {
        return;
    }
    UIView *externalView = self.contentContainerView.subviews.firstObject;
    if (!externalView) {
        return;
    }
    if (self.delegate &&
        [self.delegate respondsToSelector:@selector(plvLWMediaFloatView:wantExchangeWithExternalView:)]) {
        UIView *viewFromMain = [self.delegate plvLWMediaFloatView:self
                                   wantExchangeWithExternalView:externalView];
        if (viewFromMain) {
            [self displayExternalView:viewFromMain];
        }
    }
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    if (pan.state == UIGestureRecognizerStateBegan) {
        self.lastPanLocation = self.center;
    }
    CGPoint translation = [pan translationInView:self.superview];

    if (pan.state == UIGestureRecognizerStateChanged ||
        pan.state == UIGestureRecognizerStateEnded) {
        CGPoint newCenter = CGPointMake(self.lastPanLocation.x + translation.x,
                                        self.lastPanLocation.y + translation.y);
        CGRect frame = self.frame;
        frame.origin.x = newCenter.x - CGRectGetWidth(frame) / 2.0;
        frame.origin.y = newCenter.y - CGRectGetHeight(frame) / 2.0;

        frame = [self clampFrame:frame withinBounds:self.draggableBounds];
        self.frame = frame;
    }
}

#pragma mark - Getters

- (UIView *)currentDisplayedContentView {
    return self.contentContainerView.subviews.firstObject;
}

- (CAGradientLayer *)shadowLayer {
    if (!_shadowLayer) {
        _shadowLayer = [CAGradientLayer layer];
        _shadowLayer.startPoint = CGPointMake(0.5, 0);
        _shadowLayer.endPoint = CGPointMake(0.5, 1);
        _shadowLayer.colors = @[
            (__bridge id)[UIColor colorWithRed:0 green:0 blue:0 alpha:0.0].CGColor,
            (__bridge id)[UIColor colorWithRed:0 green:0 blue:0 alpha:0.7].CGColor
        ];
        _shadowLayer.locations = @[@0, @1.0];
    }
    return _shadowLayer;
}

- (UILabel *)nicknameLabel {
    if (!_nicknameLabel) {
        _nicknameLabel = [[UILabel alloc] init];
        _nicknameLabel.text = @"";
        _nicknameLabel.textColor = [UIColor whiteColor];
        _nicknameLabel.font = [UIFont fontWithName:@"PingFang SC" size:12];
    }
    return _nicknameLabel;
}

- (UIImageView *)micIndicatorView {
    if (!_micIndicatorView) {
        _micIndicatorView = [[UIImageView alloc] init];
        _micIndicatorView.contentMode = UIViewContentModeScaleAspectFit;
        _micIndicatorView.hidden = YES;
    }
    return _micIndicatorView;
}

#pragma mark - Public

- (void)constrainFrameToDraggableBounds {
    if (CGRectIsEmpty(self.draggableBounds)) {
        return;
    }
    CGRect f = [self clampFrame:self.frame withinBounds:self.draggableBounds];
    if (!CGRectEqualToRect(f, self.frame)) {
        self.frame = f;
    }
}

#pragma mark - Helpers

- (CGRect)clampFrame:(CGRect)frame withinBounds:(CGRect)bounds {
    if (CGRectIsEmpty(bounds)) {
        return frame;
    }

    if (CGRectGetWidth(frame) > CGRectGetWidth(bounds) ||
        CGRectGetHeight(frame) > CGRectGetHeight(bounds)) {
        // 太大则直接贴边
        frame.size.width = MIN(CGRectGetWidth(frame), CGRectGetWidth(bounds));
        frame.size.height = MIN(CGRectGetHeight(frame), CGRectGetHeight(bounds));
    }

    if (CGRectGetMinX(frame) < CGRectGetMinX(bounds)) {
        frame.origin.x = CGRectGetMinX(bounds);
    }
    if (CGRectGetMaxX(frame) > CGRectGetMaxX(bounds)) {
        frame.origin.x = CGRectGetMaxX(bounds) - CGRectGetWidth(frame);
    }
    if (CGRectGetMinY(frame) < CGRectGetMinY(bounds)) {
        frame.origin.y = CGRectGetMinY(bounds);
    }
    if (CGRectGetMaxY(frame) > CGRectGetMaxY(bounds)) {
        frame.origin.y = CGRectGetMaxY(bounds) - CGRectGetHeight(frame);
    }

    return frame;
}

@end
