//
//  PLVLWTopToolViewCell.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/24.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWTopToolViewCell.h"
#import "PLVLWTopToolModel.h"
#import "PLVLWUtils.h"
#import <PLVFoundationSDK/PLVColorUtil.h>


@interface PLVLWTopToolViewCell ()

@property (nonatomic, strong) UIView *backMaskView;
@property (nonatomic, strong) UIImageView *icon;
@property (nonatomic, strong) UILabel *titleLabel;

@end

@implementation PLVLWTopToolViewCell

#pragma mark - Lifecycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    self.backMaskView.frame = self.bounds;

    CGFloat iconSize = 12.0;
    CGFloat cellHeight = CGRectGetHeight(self.bounds);
    self.icon.frame = CGRectMake(8, (cellHeight - iconSize) / 2.0, iconSize, iconSize);

    CGFloat titleX = CGRectGetMaxX(self.icon.frame) + 4;
    CGFloat titleHeight = 18.0;
    self.titleLabel.frame = CGRectMake(titleX, (cellHeight - titleHeight) / 2.0, CGRectGetWidth(self.bounds) - titleX - 8, titleHeight);
}

#pragma mark - Setup

- (void)setupUI {
    self.backMaskView = [[UIView alloc] init];
    self.backMaskView.backgroundColor = PLV_UIColorFromRGBA(@"#000000", 0.2);
    self.backMaskView.layer.cornerRadius = 10; // height is 20
    [self.contentView addSubview:self.backMaskView];

    self.icon = [[UIImageView alloc] init];
    self.icon.contentMode = UIViewContentModeScaleAspectFit;
    [self.contentView addSubview:self.icon];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12] ?: [UIFont systemFontOfSize:12.0 weight:UIFontWeightRegular];
    self.titleLabel.numberOfLines = 1;
    self.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [self.contentView addSubview:self.titleLabel];
}

- (void)configureWithModel:(PLVLWTopToolModel *)model {
    if (!model) {
        return;
    }

    // Configure image view
    if (model.iconUrl.length > 0) {
        self.icon.image = [PLVLWUtils imageForWatchResource:model.iconUrl];
    }

    // Configure title label
    self.titleLabel.text = model.title;
}

@end
