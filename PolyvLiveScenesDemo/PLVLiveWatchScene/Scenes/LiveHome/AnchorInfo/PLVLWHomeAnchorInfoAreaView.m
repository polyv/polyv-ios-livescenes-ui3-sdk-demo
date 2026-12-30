//
//  PLVLWHomeAnchorInfoAreaView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWHomeAnchorInfoAreaView.h"
#import "PLVLWUtils.h"
#import <SDWebImage/UIImageView+WebCache.h>
#import <PLVFoundationSDK/PLVFoundationSDK.h>

@interface PLVLWHomeAnchorInfoAreaView ()

@property (nonatomic, strong) UIImageView *anchorAvatar; // 主播头像
@property (nonatomic, strong) UILabel *anchorName;       // 主播昵称
@property (nonatomic, strong) UILabel *liveViewCount;    // 观看人数
@property (nonatomic, strong) UIView *backgroundView;    // 背景视图

@end

@implementation PLVLWHomeAnchorInfoAreaView

#pragma mark - Lifecycle

- (instancetype)init {
    self = [super init];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    [self addSubview:self.backgroundView];
    [self addSubview:self.anchorAvatar];
    [self addSubview:self.anchorName];
    [self addSubview:self.liveViewCount];
}

#pragma mark - Layout

- (void)layoutSubviews {
    [super layoutSubviews];

    [self updateBackgroundViewFrame];

    [self layoutSubviewsWithinBackgroundView];
}

#pragma mark - Layout Calculation

- (void)updateBackgroundViewFrame {
    // 固定常量
    CGFloat leftMargin = 4.0;
    CGFloat avatarSize = 28.0;
    CGFloat spacing = 4.0;      // 头像与文本间距
    CGFloat rightMargin = 8.0;
    CGFloat bgHeight = 36.0;

    CGFloat maxTextWidth = [self calculateMaxTextWidth];

    CGFloat bgWidth = leftMargin + avatarSize + spacing + maxTextWidth + rightMargin;

    self.backgroundView.frame = CGRectMake(0, 0, bgWidth, bgHeight);

    CGRect selfFrame = self.frame;
    if (selfFrame.size.width != bgWidth || selfFrame.size.height != bgHeight) {
        self.frame = CGRectMake(selfFrame.origin.x, selfFrame.origin.y, bgWidth, bgHeight);
    }
}

- (CGFloat)calculateMaxTextWidth {
    CGFloat nameWidth = 0.0;
    CGFloat countWidth = 0.0;

    if (self.anchorName.text.length > 0) {
        NSDictionary *nameAttr = @{NSFontAttributeName: self.anchorName.font};
        CGSize nameSize = [self.anchorName.text boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 17)
                                                              options:NSStringDrawingUsesLineFragmentOrigin
                                                           attributes:nameAttr
                                                              context:nil].size;
        nameWidth = ceil(nameSize.width);
    }

    if (self.liveViewCount.text.length > 0) {
        NSDictionary *countAttr = @{NSFontAttributeName: self.liveViewCount.font};
        CGSize countSize = [self.liveViewCount.text boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 11)
                                                                  options:NSStringDrawingUsesLineFragmentOrigin
                                                               attributes:countAttr
                                                                  context:nil].size;
        countWidth = ceil(countSize.width);
    }

    return MAX(nameWidth, countWidth);
}

- (void)layoutSubviewsWithinBackgroundView {
    CGFloat leftMargin = 4.0;
    CGFloat avatarSize = 28.0;
    CGFloat spacing = 4.0;
    CGFloat bgHeight = CGRectGetHeight(self.backgroundView.frame);
    CGFloat maxTextWidth = [self calculateMaxTextWidth];

    CGFloat avatarY = (bgHeight - avatarSize) / 2.0;
    self.anchorAvatar.frame = CGRectMake(leftMargin, avatarY, avatarSize, avatarSize);

    CGFloat textX = leftMargin + avatarSize + spacing;

    CGFloat nameY = avatarY;
    CGFloat nameHeight = 17.0;
    self.anchorName.frame = CGRectMake(textX, nameY, maxTextWidth, nameHeight);

    CGFloat countY = CGRectGetMaxY(self.anchorName.frame);
    CGFloat countHeight = 11.0;
    self.liveViewCount.frame = CGRectMake(textX, countY, maxTextWidth, countHeight);
}

#pragma mark - Lazy Load

- (UIView *)backgroundView {
    if (!_backgroundView) {
        _backgroundView = [[UIView alloc] init];
        _backgroundView.backgroundColor = PLV_UIColorFromRGBA(@"#000000", 0.2);
        _backgroundView.layer.cornerRadius = 18.0;
        _backgroundView.layer.masksToBounds = YES;
    }
    return _backgroundView;
}

- (UIImageView *)anchorAvatar {
    if (!_anchorAvatar) {
        _anchorAvatar = [[UIImageView alloc] init];
        _anchorAvatar.layer.cornerRadius = 14.0;
        _anchorAvatar.layer.masksToBounds = YES;
        _anchorAvatar.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _anchorAvatar;
}

- (UILabel *)anchorName {
    if (!_anchorName) {
        _anchorName = [[UILabel alloc] init];
        _anchorName.font = [UIFont systemFontOfSize:12];
        _anchorName.textColor = [UIColor whiteColor];
    }
    return _anchorName;
}

- (UILabel *)liveViewCount {
    if (!_liveViewCount) {
        _liveViewCount = [[UILabel alloc] init];
        _liveViewCount.font = [UIFont systemFontOfSize:10];
        _liveViewCount.textColor = [UIColor whiteColor];
        _liveViewCount.alpha = 0.6;
    }
    return _liveViewCount;
}

#pragma mark - Public

- (void)freshUIWithData:(PLVLWAnchorInfoModel *)dataModel {
    if (dataModel.avatarUrl) {
        [self.anchorAvatar sd_setImageWithURL:[NSURL URLWithString:dataModel.avatarUrl]
                              placeholderImage:[PLVLWUtils imageForWatchResource:@"plvlw_anchor_default_avatar"]];
    }

    self.anchorName.text = dataModel.anchorName ?: @"";
    self.liveViewCount.text = [NSString stringWithFormat:@"%ld观看", (long)dataModel.viewCount];

    [self invalidateIntrinsicContentSize];
    [self setNeedsLayout];
}



@end
