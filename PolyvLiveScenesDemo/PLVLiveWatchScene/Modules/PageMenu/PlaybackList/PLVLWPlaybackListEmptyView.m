//
//  PLVLWPlaybackListEmptyView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWPlaybackListEmptyView.h"

#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVFoundationSDK.h>

@interface PLVLWPlaybackListEmptyView ()

@property(nonatomic ,strong) UILabel *titleLabel;

@end

@implementation PLVLWPlaybackListEmptyView

#pragma mark - Life Cycle

- (instancetype) initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.titleLabel];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    self.titleLabel.frame = CGRectMake(0, 36, CGRectGetWidth(self.bounds), 12);
}

#pragma mark Getter
- (UILabel *)titleLabel{
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.text = PLVLocalizedString(@"内容加载失败，请下拉刷新重试");
        _titleLabel.textColor = PLV_UIColorFromRGB(@"#ADADC0");
        _titleLabel.font = [UIFont fontWithName:@"PingFang SC" size:12];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}


@end
