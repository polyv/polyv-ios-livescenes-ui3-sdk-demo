//
//  PLVLWMultiMeetingViewCell.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWMultiMeetingViewCell.h"

#import <PLVFoundationSDK/PLVFoundationSDK.h>
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"

@interface PLVLWMultiMeetingViewCell ()

@property (nonatomic, strong) UIView *containerView;
@property (nonatomic, strong) UIImageView *coverImageView;
@property (nonatomic, strong) UILabel *indexBadgeLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *centerSelectedLabel;
@property (nonatomic, strong) UILabel *multiMeetingNameLabel;
@property (nonatomic, strong) UILabel *detailLabel;

@end

@implementation PLVLWMultiMeetingViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;

        [self.contentView addSubview:self.containerView];
        [self.containerView addSubview:self.coverImageView];
        [self.coverImageView addSubview:self.indexBadgeLabel];
        [self.coverImageView addSubview:self.statusLabel];
        [self.coverImageView addSubview:self.centerSelectedLabel];
        [self.containerView addSubview:self.multiMeetingNameLabel];
        [self.containerView addSubview:self.detailLabel];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat cellWidth = CGRectGetWidth(self.bounds);

    CGFloat horizontalMargin = 16;
    CGFloat cardHeight = 58;
    CGFloat bottomSpacing = 16; // 留给下一行的间距
    CGFloat coverWidth = 104;
    CGFloat coverHeight = 58;
    CGFloat coverToTextSpacing = 6;

    self.containerView.frame = CGRectMake(horizontalMargin, 0, cellWidth - horizontalMargin * 2, cardHeight);
    self.coverImageView.frame = CGRectMake(0, 0, coverWidth, coverHeight);

    CGFloat titleTop = 4;
    CGFloat titleHeight = 20;
    CGFloat detailTopSpacing = 12;
    CGFloat detailHeight = 18;
    CGFloat textLeft = CGRectGetMaxX(self.coverImageView.frame) + coverToTextSpacing;
    CGFloat textWidth = CGRectGetWidth(self.containerView.bounds) - textLeft;

    self.multiMeetingNameLabel.frame = CGRectMake(textLeft, titleTop, textWidth, titleHeight);
    self.detailLabel.frame = CGRectMake(textLeft, CGRectGetMaxY(self.multiMeetingNameLabel.frame) + detailTopSpacing, textWidth, detailHeight);

    // 序号角标（左上）
    CGFloat badgeHeight = 14;
    CGSize badgeSize = [self.indexBadgeLabel sizeThatFits:CGSizeMake(CGFLOAT_MAX, badgeHeight)];
    CGFloat badgeWidth = MAX(18, badgeSize.width + 8);
    self.indexBadgeLabel.frame = CGRectMake(0, 0, badgeWidth, badgeHeight);
    UIBezierPath *badgePath = [UIBezierPath bezierPathWithRoundedRect:self.indexBadgeLabel.bounds
                                                    byRoundingCorners:UIRectCornerBottomRight
                                                          cornerRadii:CGSizeMake(4, 4)];
    CAShapeLayer *badgeMask = [CAShapeLayer layer];
    badgeMask.path = badgePath.CGPath;
    self.indexBadgeLabel.layer.mask = badgeMask;

    // 右下角播放状态
    CGFloat statusHeight = 16;
    CGSize statusSize = [self.statusLabel sizeThatFits:CGSizeMake(CGFLOAT_MAX, statusHeight)];
    CGFloat statusWidth = MAX(24, statusSize.width + 10);
    self.statusLabel.frame = CGRectMake(CGRectGetWidth(self.coverImageView.bounds) - statusWidth, CGRectGetHeight(self.coverImageView.bounds) - statusHeight, statusWidth, statusHeight);
    UIBezierPath *statusPath = [UIBezierPath bezierPathWithRoundedRect:self.statusLabel.bounds
                                                     byRoundingCorners:UIRectCornerTopLeft
                                                           cornerRadii:CGSizeMake(6, 6)];
    CAShapeLayer *statusMask = [CAShapeLayer layer];
    statusMask.path = statusPath.CGPath;
    self.statusLabel.layer.mask = statusMask;

    // 选中中间提示
    CGFloat centerHeight = 16;
    CGSize centerSize = [self.centerSelectedLabel sizeThatFits:CGSizeMake(CGFLOAT_MAX, centerHeight)];
    CGFloat centerWidth = MIN(CGRectGetWidth(self.coverImageView.bounds) - 16, MAX(44, centerSize.width + 12));
    self.centerSelectedLabel.frame = CGRectMake((CGRectGetWidth(self.coverImageView.bounds) - centerWidth) / 2.0,
                                                (CGRectGetHeight(self.coverImageView.bounds) - centerHeight) / 2.0,
                                                centerWidth,
                                                centerHeight);
    self.centerSelectedLabel.layer.cornerRadius = 2;

    (void)bottomSpacing;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    self.coverImageView.layer.borderColor = selected ? PLV_UIColorFromRGB(@"#3F76FC").CGColor : [UIColor clearColor].CGColor;
    self.coverImageView.layer.borderWidth = selected ? 2.0 : 0.0;
    self.centerSelectedLabel.hidden = !selected;

    self.multiMeetingNameLabel.textColor = selected ? PLV_UIColorFromRGB(@"#3F76FC") : PLV_UIColorFromRGBA(@"000000", 0.8);
    self.detailLabel.textColor = selected ? PLV_UIColorFromRGB(@"#3F76FC") : PLV_UIColorFromRGBA(@"000000", 0.4);
}

#pragma mark public Method

- (void)setModel:(PLVMultiMeetingModel *)model {
    _model = model;
    self.multiMeetingNameLabel.text = model.multiMeetingName;
    [PLVLWUtils setImageView:self.coverImageView url:[NSURL URLWithString:model.splashImgUrl]];

    self.statusLabel.text = PLVLocalizedString(model.liveStatusDesc ?: @"");
    self.statusLabel.backgroundColor = [self statusBackgroundColorWithLiveStatusType:model.liveStatusType];

    NSString *dateString = [self dateStringForStartTime:model.startTime];
    NSString *pvString = [self watchCountStringWithPV:[model.pv integerValue]];
    if (dateString.length > 0) {
        self.detailLabel.text = [NSString stringWithFormat:@"%@%@%@", dateString,
                                 PLVLocalizedString(@"开播 | "),
                                 pvString.length > 0 ? pvString : @"- -"];
    } else {
        self.detailLabel.text = pvString.length > 0 ? pvString : @"- -";
    }

    if (model.liveStatusType == PLVMultiMeetingLiveStatus_Live || model.liveStatusType == PLVMultiMeetingLiveStatus_Playback) {
        self.centerSelectedLabel.text = PLVLocalizedString(@"播放中");
    } else {
        self.centerSelectedLabel.text = PLVLocalizedString(@"直播未开始");
    }

    [self updateIndexBadgeText];
    [self setNeedsLayout];
}

#pragma mark Private Method

- (UIColor *)statusBackgroundColorWithLiveStatusType:(PLVMultiMeetingLiveStatus)type {
    if (type == PLVMultiMeetingLiveStatus_Live) {
        return PLV_UIColorFromRGB(@"#FF5252");
    } else if (type == PLVMultiMeetingLiveStatus_UnStart ||
               type == PLVMultiMeetingLiveStatus_Waiting ||
               type == PLVMultiMeetingLiveStatus_Playback) {
        return PLV_UIColorFromRGB(@"#3F76FC");
    }
    return PLV_UIColorFromRGBA(@"#000000", 0.4);
}

- (NSString *)dateStringForStartTime:(NSTimeInterval)timeInterval {
    if (timeInterval <= 0) {
        return @"";
    }

    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy.MM.dd"];
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval / 1000];
    return [dateFormatter stringFromDate:date];
}

- (NSString *)watchCountStringWithPV:(NSInteger)pv {
    NSString *pvString = [NSString stringWithFormat:@"%ld", (long)pv];
    if ([PLVMultiLanguageManager sharedManager].currentLanguage == PLVMultiLanguageModeZH && pv >= 10000) {
        pvString = [NSString stringWithFormat:@"%0.1f%@", pv / 10000.0, PLVLocalizedString(@"万")];
    } else if ([PLVMultiLanguageManager sharedManager].currentLanguage == PLVMultiLanguageModeEN && pv >= 1000) {
        pvString = [NSString stringWithFormat:@"%0.1fk", pv / 1000.0];
    }
    if ([PLVMultiLanguageManager sharedManager].currentLanguage == PLVMultiLanguageModeZH) {
        return [NSString stringWithFormat:@"%@%@", pvString, PLVLocalizedString(@"次观看")];
    }
    return [NSString stringWithFormat:@"%@%@", pvString, PLVLocalizedString(@" views")];
}

- (void)updateIndexBadgeText {
    NSInteger displayIndex = self.index;
    if (displayIndex <= 0) {
        displayIndex = 1;
    }
    self.indexBadgeLabel.text = [NSString stringWithFormat:@"%ld", (long)displayIndex];
}

#pragma mark Getter && Setter

- (UIView *)containerView {
    if (!_containerView) {
        _containerView = [[UIView alloc] initWithFrame:CGRectZero];
        _containerView.backgroundColor = [UIColor clearColor];
    }
    return _containerView;
}

- (UIImageView *)coverImageView {
    if (!_coverImageView) {
        _coverImageView = [[UIImageView alloc] initWithImage:[PLVLWUtils imageForWatchResource:@"plvlw_media_video_placeholder"]];
        [PLVLWUtils setImageView:_coverImageView url:[NSURL URLWithString:kPLVMultiMeetingSplashImgURLString]];
        _coverImageView.backgroundColor = [UIColor clearColor];
        _coverImageView.clipsToBounds = YES;
        _coverImageView.layer.cornerRadius = 4;
    }
    return _coverImageView;
}

- (UILabel *)indexBadgeLabel {
    if (!_indexBadgeLabel) {
        _indexBadgeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _indexBadgeLabel.textAlignment = NSTextAlignmentCenter;
        _indexBadgeLabel.textColor = PLV_UIColorFromRGB(@"#FFFFFF");
        _indexBadgeLabel.backgroundColor = PLV_UIColorFromRGBA(@"#000000", 0.6);
        _indexBadgeLabel.font = [UIFont fontWithName:@"D-DIN-PRO-Regular" size:10] ?: [UIFont systemFontOfSize:10 weight:UIFontWeightRegular];
    }
    return _indexBadgeLabel;
}

- (UILabel *)statusLabel {
    if (!_statusLabel) {
        _statusLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _statusLabel.textAlignment = NSTextAlignmentCenter;
        _statusLabel.textColor = PLV_UIColorFromRGB(@"#FFFFFF");
        _statusLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:10] ?: [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
        _statusLabel.layer.masksToBounds = YES;
    }
    return _statusLabel;
}

- (UILabel *)centerSelectedLabel {
    if (!_centerSelectedLabel) {
        _centerSelectedLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _centerSelectedLabel.textAlignment = NSTextAlignmentCenter;
        _centerSelectedLabel.textColor = PLV_UIColorFromRGB(@"#FFFFFF");
        _centerSelectedLabel.backgroundColor = PLV_UIColorFromRGBA(@"#000000", 0.8);
        _centerSelectedLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:10] ?: [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
        _centerSelectedLabel.layer.masksToBounds = YES;
        _centerSelectedLabel.hidden = YES;
    }
    return _centerSelectedLabel;
}

- (UILabel *)multiMeetingNameLabel{
    if (!_multiMeetingNameLabel) {
        _multiMeetingNameLabel = [[UILabel alloc] init];
        _multiMeetingNameLabel.text = PLVLocalizedString(@"主会场");
        _multiMeetingNameLabel.textAlignment = NSTextAlignmentLeft;
        _multiMeetingNameLabel.textColor = PLV_UIColorFromRGBA(@"000000", 0.8);
        _multiMeetingNameLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:14] ?: [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        _multiMeetingNameLabel.numberOfLines = 1;
        _multiMeetingNameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _multiMeetingNameLabel;
}

- (UILabel *)detailLabel{
    if (!_detailLabel) {
        _detailLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _detailLabel.textAlignment = NSTextAlignmentLeft;
        _detailLabel.textColor = PLV_UIColorFromRGBA(@"000000", 0.4);
        _detailLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12] ?: [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
        _detailLabel.numberOfLines = 1;
        _detailLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _detailLabel;
}


@end
