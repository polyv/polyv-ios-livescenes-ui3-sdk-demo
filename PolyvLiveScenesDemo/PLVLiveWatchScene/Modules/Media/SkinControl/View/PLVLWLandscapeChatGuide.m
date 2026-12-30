//
//  PLVLWLandscapeChatGuide.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/11.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLandscapeChatGuide.h"
#import "PLVLWUtils.h"

@interface PLVLWLandscapeChatGuide () <UIGestureRecognizerDelegate>

@property (nonatomic, strong) UIButton *emojiButton;
@property (nonatomic, strong) UITextField *inputTextField;

@end

@implementation PLVLWLandscapeChatGuide

#pragma mark - Life Cycle

- (instancetype)init {
    self = [super init];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat viewHeight = CGRectGetHeight(self.bounds);
    CGFloat horizontalPadding = 12.0;
    CGFloat internalSpacing = 8.0;
    CGFloat buttonSize = 24.0;

    // 表情按钮布局 (右侧)
    CGFloat emojiButtonX = self.bounds.size.width - horizontalPadding - buttonSize;
    self.emojiButton.frame = CGRectMake(emojiButtonX, (viewHeight - buttonSize) / 2, buttonSize, buttonSize);

    // 输入文本框布局 (左侧)
    CGFloat textFieldWidth = emojiButtonX - horizontalPadding - internalSpacing;
    self.inputTextField.frame = CGRectMake(horizontalPadding, 0, textFieldWidth, viewHeight);
    self.layer.cornerRadius = viewHeight * 0.5;
}

#pragma mark - UI

- (void)setupUI {
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.2];
    self.clipsToBounds = YES;

    // 添加输入文本框
    [self addSubview:self.inputTextField];

    // 添加表情按钮
    [self addSubview:self.emojiButton];

    // 为整个视图添加点击手势识别器
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleInputViewTap:)];
    tapGesture.delegate = self;
    tapGesture.cancelsTouchesInView = NO;
    [self addGestureRecognizer:tapGesture];

    // 为表情按钮添加 Target-Action
    [self.emojiButton addTarget:self action:@selector(handleEmojiButtonTap:) forControlEvents:UIControlEventTouchUpInside];
}

#pragma mark - Actions

- (void)handleInputViewTap:(UITapGestureRecognizer *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeChatGuideDidTapInputView:)]) {
        [self.delegate plvLWLandscapeChatGuideDidTapInputView:self];
    }
}

- (void)handleEmojiButtonTap:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(plvLWLandscapeChatGuideDidTapEmojiButton:)]) {
        [self.delegate plvLWLandscapeChatGuideDidTapEmojiButton:self];
    }
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    UIView *touchView = touch.view;
    if (!touchView) {
        return YES;
    }
    if (touchView == self.emojiButton || [touchView isDescendantOfView:self.emojiButton]) {
        return NO;
    }
    return YES;
}

#pragma mark - Getter

- (UIButton *)emojiButton {
    if (!_emojiButton) {
        _emojiButton = [UIButton buttonWithType:UIButtonTypeCustom];
        UIImage *emojiImage = [[PLVLWUtils imageForWatchResource:@"plvlw_skin_danmu_send_icon"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        [_emojiButton setImage:emojiImage forState:UIControlStateNormal];
        _emojiButton.tintColor = [UIColor whiteColor]; // 将图标着色为白色
        _emojiButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
    }

    return _emojiButton;
}

- (UITextField *)inputTextField {
    if (!_inputTextField) {
        _inputTextField = [[UITextField alloc] init];
        _inputTextField.placeholder = @"聊一聊";
        _inputTextField.textColor = [UIColor whiteColor];
        _inputTextField.font = [UIFont systemFontOfSize:14.0];
        _inputTextField.userInteractionEnabled = NO; // 保持交互禁用
        _inputTextField.textAlignment = NSTextAlignmentLeft;
        _inputTextField.contentVerticalAlignment = UIControlContentVerticalAlignmentCenter; // 垂直居中占位符

        // 设置占位符颜色 (可选，系统默认可能也可以，但显式设置更安全)
        NSDictionary *attributes = @{NSForegroundColorAttributeName: [UIColor colorWithWhite:1.0 alpha:0.7]}; // 占位符使用较浅的灰色/白色
        _inputTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:_inputTextField.placeholder attributes:attributes];
    }
    return _inputTextField;
}


@end
