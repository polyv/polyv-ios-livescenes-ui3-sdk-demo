//

//  PLVLWLandscapeLikeView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/11.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWLandscapeLikeView.h"
#import "PLVLWUtils.h"

@interface PLVLWLandscapeLikeView ()

@property (nonatomic, strong) UIImageView *heartImageView;
@property (nonatomic, strong) UILabel *countLabel;
@property (nonatomic, assign) NSInteger likeCount;

@end

@implementation PLVLWLandscapeLikeView

#pragma mark - Life Cycle

- (instancetype)init {
    self = [super init];
    if (self) {
        [self setupUI];
        [self setupGesture];
    }
    return self;
}

#pragma mark - UI

- (void)setupUI {
    // 设置背景样式
    self.backgroundColor = [UIColor clearColor];

    // 添加心形图标
    [self addSubview:self.heartImageView];

    // 添加数值标签
    [self addSubview:self.countLabel];

    // 设置默认数值
    [self updateLikeCount:0];
}

- (void)setupGesture {
    // 添加点击手势
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap)];
    [self addGestureRecognizer:tapGesture];
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat margin = 5.0;
    CGFloat iconSize = 36.0;

    // 数值标签布局
    self.countLabel.frame = CGRectMake(margin,
                                      -3,
                                      self.bounds.size.width - margin*2,
                                      10);
    // 心形图标布局
    self.heartImageView.frame = CGRectMake(0,
                                          0,
                                          iconSize,
                                          iconSize);

}

#pragma mark - Private Methods

- (void)handleTap {
    // 点击动画效果
    [self animateHeartIcon];

    // 更新点赞数
    [self updateLikeCount:self.likeCount + 1];

    // 发送点击事件
    if ([self.delegate respondsToSelector:@selector(likeViewDidClick:)]) {
        [self.delegate likeViewDidClick:self];
    }
}

- (void)animateHeartIcon {
    [UIView animateWithDuration:0.15 animations:^{
        self.heartImageView.transform = CGAffineTransformMakeScale(1.3, 1.3);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.15 animations:^{
            self.heartImageView.transform = CGAffineTransformIdentity;
        }];
    }];
}

- (void)updateLikeCount:(NSInteger)count {
    self.likeCount = count;

    // 格式化数值显示（万为单位）
    NSString *countText;
    if (count >= 10000) {
        float countInW = count / 10000.0;
        countText = [NSString stringWithFormat:@"%.1fw", countInW];
    } else {
        countText = [NSString stringWithFormat:@"%ld", (long)count];
    }

    self.countLabel.text = countText;
}

#pragma mark - Getters

- (UIImageView *)heartImageView {
    if (!_heartImageView) {
        _heartImageView = [[UIImageView alloc] init];
        _heartImageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_skin_like_heart_icon"];
        _heartImageView.contentMode = UIViewContentModeScaleAspectFit;
        _heartImageView.tintColor = [UIColor whiteColor];
    }
    return _heartImageView;
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.textColor = [UIColor whiteColor];
        _countLabel.font = [UIFont systemFontOfSize:10.0];
        _countLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _countLabel;
}

@end
