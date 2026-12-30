//
//  PLVLWLinkMicApplyDialogView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLinkMicApplyDialogView.h"
#import <PLVFoundationSDK/PLVColorUtil.h>
#import "PLVMultiLanguageManager.h"

@interface PLVLWLinkMicApplyDialogView ()

@property (nonatomic, strong) UIView *contentView; // 内容容器视图
@property (nonatomic, strong) UIButton *applyButton; // 申请连麦按钮
@property (nonatomic, strong) UIButton *cancelButton; // 取消按钮
@property (nonatomic, strong) UIView *separatorView; // 分割线视图（间隔8的部分）

@end

@implementation PLVLWLinkMicApplyDialogView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        // 浮层背景为 #000000 8%（alpha 0.08）
        self.backgroundColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.08];
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat screenWidth = CGRectGetWidth(self.bounds);
    // 获取安全区域底部高度
    CGFloat bottomSafeArea = 0;
    if (@available(iOS 11.0, *)) {
        bottomSafeArea = self.safeAreaInsets.bottom;
    }
    CGFloat contentHeight = 50 + 8 + 50 + bottomSafeArea; // 申请连麦高度50 + 间隔8 + 取消高度50 + 底部安全距离

    CGFloat contentY = CGRectGetHeight(self.bounds) - contentHeight;

    // 内容容器视图：圆角 16 16 0 0（上圆角16，下圆角0）
    self.contentView.frame = CGRectMake(0, contentY, screenWidth, contentHeight);

    // 申请连麦按钮：高度50
    self.applyButton.frame = CGRectMake(0, 0, screenWidth, 50);

    // 分割线视图：间隔8的部分，使用浮层背景色
    self.separatorView.frame = CGRectMake(0, 50, screenWidth, 8);

    // 取消按钮：高度50
    self.cancelButton.frame = CGRectMake(0, 50 + 8, screenWidth, 50);

    // 设置圆角
    [self setupCornerRadius];
}

#pragma mark - Setup UI

- (void)setupUI {
    // 添加内容容器视图
    [self addSubview:self.contentView];

    // 添加申请连麦按钮
    [self.contentView addSubview:self.applyButton];

    // 添加分割线视图（间隔8的部分）
    [self.contentView addSubview:self.separatorView];

    // 添加取消按钮
    [self.contentView addSubview:self.cancelButton];
}

- (void)setupCornerRadius {
    // 设置圆角：上圆角16，下圆角0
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

#pragma mark - Public Methods

- (void)showInView:(UIView *)parentView {
    if (!parentView) {
        return;
    }

    self.frame = parentView.bounds;
    self.hidden = NO;
    self.alpha = 0;

    [parentView addSubview:self];
    [parentView bringSubviewToFront:self];

    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 1.0;
    }];
}

- (void)dismiss {
    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

#pragma mark - Actions

- (void)applyButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(linkMicApplyDialogViewDidTapApply:)]) {
        [self.delegate linkMicApplyDialogViewDidTapApply:self];
    }
    [self dismiss];
}

- (void)cancelButtonTapped:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(linkMicApplyDialogViewDidTapCancel:)]) {
        [self.delegate linkMicApplyDialogViewDidTapCancel:self];
    }
    [self dismiss];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [touches anyObject];
    CGPoint point = [touch locationInView:self];

    // 如果点击在内容视图外部，则关闭对话框
    if (!CGRectContainsPoint(self.contentView.frame, point)) {
        [self dismiss];
    }
}

#pragma mark - Getters

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.backgroundColor = [UIColor whiteColor];
        _contentView.clipsToBounds = YES;
    }
    return _contentView;
}

- (UIButton *)applyButton {
    if (!_applyButton) {
        _applyButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_applyButton setTitle:PLVLocalizedString(@"申请连麦") forState:UIControlStateNormal];
        [_applyButton setTitleColor:[PLVColorUtil colorFromHexString:@"#333333"] forState:UIControlStateNormal];
        _applyButton.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
        _applyButton.backgroundColor = [UIColor whiteColor];
        [_applyButton addTarget:self action:@selector(applyButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _applyButton;
}

- (UIView *)separatorView {
    if (!_separatorView) {
        _separatorView = [[UIView alloc] init];
        // 浮层背景为 #000000 8%（alpha 0.08）
        _separatorView.backgroundColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.08];
    }
    return _separatorView;
}

- (UIButton *)cancelButton {
    if (!_cancelButton) {
        _cancelButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_cancelButton setTitle:PLVLocalizedString(@"取消") forState:UIControlStateNormal];
        [_cancelButton setTitleColor:[PLVColorUtil colorFromHexString:@"#333333"] forState:UIControlStateNormal];
        _cancelButton.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
        _cancelButton.backgroundColor = [UIColor whiteColor];
        [_cancelButton addTarget:self action:@selector(cancelButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _cancelButton;
}

@end
