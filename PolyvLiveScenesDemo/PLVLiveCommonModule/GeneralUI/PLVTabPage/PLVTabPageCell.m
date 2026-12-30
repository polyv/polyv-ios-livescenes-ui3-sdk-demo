//
//  PLVTabPageCell.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/5/9.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVTabPageCell.h"
#import <PLVFoundationSDK/PLVColorUtil.h>

#define kSelectedColor [PLVColorUtil colorFromHexString:@"#000000" alpha:0.8]
#define kNormalColor [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6]

@implementation PLVTabPageCell

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];

        self.titleLabel.frame = self.bounds;
        [self addSubview:self.titleLabel];

        CGSize indicatorSize = CGSizeMake(32.0, 2.0);
        self.indicatorView.frame = CGRectMake((self.bounds.size.width - indicatorSize.width) / 2.0, self.bounds.size.height - indicatorSize.height, indicatorSize.width, indicatorSize.height);
        [self addSubview:self.indicatorView];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    self.titleLabel.frame = self.bounds;
    self.indicatorView.center = CGPointMake(self.bounds.size.width/2, self.indicatorView.center.y);
}

#pragma mark - Getter & Setter

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.textColor = kNormalColor;
        _titleLabel.font = [UIFont boldSystemFontOfSize:16];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.numberOfLines = 1;
    }
    return _titleLabel;
}

- (UIView *)indicatorView {
    if (!_indicatorView) {
        _indicatorView = [[UIView alloc] init];
        _indicatorView.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
        _indicatorView.layer.cornerRadius = 1;
        _indicatorView.layer.masksToBounds = YES;
        _indicatorView.hidden = YES;
    }
    return _indicatorView;
}

- (void)setClicked:(BOOL)clicked {
    _clicked = clicked;

    _indicatorView.hidden = !clicked;
    _titleLabel.textColor = clicked ? kSelectedColor : kNormalColor;
}
@end
