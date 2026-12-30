//
//  PLVLWLockScreenView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/19.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLockScreenView.h"
#import "PLVLWUtils.h"

static const CGFloat kPLVLWLockScreenButtonSize = 36.0;
static const CGFloat kPLVLWLockScreenButtonMargin = 16.0;
static const NSTimeInterval kPLVLWLockScreenAutoHideDelay = 2.5;

@interface PLVLWLockScreenView () <UIGestureRecognizerDelegate>

@property (nonatomic, strong) UIButton *unlockButton;
@property (nonatomic, strong) UITapGestureRecognizer *tapGR;

@end

@implementation PLVLWLockScreenView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat centerY = CGRectGetMidY(self.bounds);
    CGFloat leftMargin = kPLVLWLockScreenButtonMargin;
    if (@available(iOS 11.0, *)) {
        leftMargin += self.safeAreaInsets.left;
    }
    CGFloat leftX = leftMargin + kPLVLWLockScreenButtonSize / 2;
    self.unlockButton.center = CGPointMake(leftX, centerY);
    self.unlockButton.bounds = CGRectMake(0, 0, kPLVLWLockScreenButtonSize, kPLVLWLockScreenButtonSize);
}

#pragma mark - Setup

- (void)setupUI {
    [self addSubview:self.unlockButton];
    [self addGestureRecognizer:self.tapGR];
}

#pragma mark - Getters

- (UIButton *)unlockButton {
    if (!_unlockButton) {
        _unlockButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_unlockButton setImage:[self unlockIconImage] forState:UIControlStateNormal];
        [_unlockButton addTarget:self action:@selector(unlockButtonAction:) forControlEvents:UIControlEventTouchUpInside];
        _unlockButton.accessibilityLabel = @"解锁";
    }
    return _unlockButton;
}

- (UITapGestureRecognizer *)tapGR {
    if (!_tapGR) {
        _tapGR = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapGestureAction:)];
        _tapGR.delegate = self;
    }
    return _tapGR;
}

- (UIImage *)unlockIconImage {
    UIImage *img = [PLVLWUtils imageForWatchResource:@"plvlw_skin_lock_icon"];
    if (img) return img;
    return [PLVLWUtils imageForWatchResource:@"plvlw_skin_lock_icon"];
}

#pragma mark - Actions

- (void)unlockButtonAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(plvLWLockScreenViewDidTapUnlockButton:)]) {
        [self.delegate plvLWLockScreenViewDidTapUnlockButton:self];
    }
}

- (void)tapGestureAction:(UITapGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateEnded) return;

    [self switchShowStatusWithAnimation:!self.lockScreenViewShow];
}

#pragma mark - Public

- (void)switchShowStatusWithAnimation:(BOOL)show {
    [self setShow:show animated:YES];
}

- (void)setShow:(BOOL)show animated:(BOOL)animated {
    _lockScreenViewShow = show;
    CGFloat alpha = show ? 1.0 : 0.0;

    if (animated) {
        [UIView animateWithDuration:0.3 animations:^{
            self.alpha = alpha;
        } completion:^(BOOL finished) {
            if (finished && show) {
                [self scheduleAutoHide];
            } else {
                [self cancelAutoHide];
            }
        }];
    } else {
        self.alpha = alpha;
        if (show) {
            [self scheduleAutoHide];
        } else {
            [self cancelAutoHide];
        }
    }
}

- (void)scheduleAutoHide {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(autoHide) object:nil];
    [self performSelector:@selector(autoHide) withObject:nil afterDelay:kPLVLWLockScreenAutoHideDelay];
}

- (void)cancelAutoHide {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(autoHide) object:nil];
}

- (void)autoHide {
    [self setShow:NO animated:YES];
}

#pragma mark - UIGestureRecognizerDelegate

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    if ([touch.view isDescendantOfView:self.unlockButton]) {
        return NO;
    }
    return YES;
}

@end
