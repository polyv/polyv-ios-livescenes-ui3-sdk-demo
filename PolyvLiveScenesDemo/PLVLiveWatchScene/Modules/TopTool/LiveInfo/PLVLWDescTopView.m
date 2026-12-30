//
//  PLVLWDescTopView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWDescTopView.h"

#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveVideoChannelMenuInfo.h>
#import <PLVFoundationSDK/PLVFdUtil.h>
#import <PLVFoundationSDK/PLVColorUtil.h>

#define kLightGrayColor PLV_UIColorFromRGB(@"#ADADC0")

@interface PLVLWDescTopView ()

@property (nonatomic, strong) UIImageView *avatarImageView; // 直播封面
@property (nonatomic, strong) UILabel *titleLabel; // 直播标题
@property (nonatomic, strong) UILabel *startTimeLable; // 直播开始时间
@property (nonatomic, strong) UILabel *statusLabel; // 直播状态
@property (nonatomic, strong) UIImageView *statusIconView; // 直播状态图标
@property (nonatomic, strong) UIView *line; // 分割线
@property (nonatomic, strong) UIImageView *publisherImageView; // 主播头像
@property (nonatomic, strong) UILabel *publisherLabel; // 主播昵称
@property (nonatomic, strong) UILabel *viewCountLable; // 直播观看次数

@end

@implementation PLVLWDescTopView

#pragma mark - Life Cycle

- (instancetype)init {
    self = [super init];
    if (self) {
        self.isPortraitMode = YES;
        self.backgroundColor = PLV_UIColorFromRGBA(@"#FFFFFF", 0.04);
        self.layer.cornerRadius = 8.0;

        [self addSubview:self.avatarImageView];
        [self addSubview:self.titleLabel];
        [self addSubview:self.startTimeLable];
        [self addSubview:self.statusLabel];
        [self.statusLabel addSubview:self.statusIconView];
        [self addSubview:self.line];
        [self addSubview:self.publisherImageView];
        [self addSubview:self.publisherLabel];
        [self addSubview:self.viewCountLable];

        [self updateTextColorsForCurrentTemplate];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    [self updateTextColorsForCurrentTemplate];

    CGFloat start_x = 16;
    CGFloat start_y = 16;

    // 直播封面
    self.avatarImageView.frame = CGRectMake(start_x, start_y, 44, 44);

    CGFloat title_H = 20;
    CGFloat title_W = self.bounds.size.width - CGRectGetMaxX(self.avatarImageView.frame) - 16*2;
    if (self.channelInfo.name && [self.channelInfo.name isKindOfClass:[NSString class]] && self.channelInfo.name.length > 0) {
        NSString *name = self.channelInfo.name;
        CGRect textRect = [name boundingRectWithSize:CGSizeMake(title_W, 1000)
                                              options:NSStringDrawingUsesLineFragmentOrigin
                                          attributes:@{NSFontAttributeName:[UIFont boldSystemFontOfSize:16]} context:nil];

        title_H = textRect.size.height;
    }
    start_x = CGRectGetMaxX(self.avatarImageView.frame) + 16;
    self.titleLabel.frame = CGRectMake(start_x, start_y , title_W, title_H);

    // 直播状态
    start_y = CGRectGetMaxY(self.titleLabel.frame) + 12;
    // 计算文字宽度
    CGSize statusSize;
    if (self.statusLabel.attributedText) {
        statusSize = [self.statusLabel.attributedText boundingRectWithSize:CGSizeMake(MAXFLOAT, 16)
                                                                   options:NSStringDrawingUsesLineFragmentOrigin
                                                                   context:nil].size;
    } else {
        statusSize = [self.statusLabel.text boundingRectWithSize:CGSizeMake(MAXFLOAT, 16)
                                                         options:NSStringDrawingUsesLineFragmentOrigin
                                                      attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:10]}
                                                         context:nil].size;
    }
    CGFloat statusWidth = statusSize.width + 12; // 左右各6pt内边距
    // 如果有图标，增加图标宽度和间距
    if (!self.statusIconView.hidden) {
        statusWidth += 12 + 4; // 图标宽度(12) + 图标与文字间距(4)
    }
    self.statusLabel.frame = CGRectMake(start_x, start_y, statusWidth, 16);

    // 状态图标位置（如果显示）
    if (!self.statusIconView.hidden) {
        self.statusIconView.frame = CGRectMake(6, 2, 12, 12);
    }

    // 直播时间
    start_x = CGRectGetMaxX(self.statusLabel.frame) + 8;
    self.startTimeLable.frame = CGRectMake(start_x, start_y, 150, 16);

    // 分割线
    start_x = 16;
    start_y = CGRectGetMaxY(self.statusLabel.frame) + 16;
    self.line.frame = CGRectMake(start_x, start_y, self.bounds.size.width -2*16, 1);

    // 主播icon 昵称
    start_y = CGRectGetMaxY(self.line.frame) + 16;
    self.publisherImageView.frame = CGRectMake(start_x, start_y, 16, 16);
    start_x = CGRectGetMaxX(self.publisherImageView.frame) + 8;
    self.publisherLabel.frame = CGRectMake(start_x, start_y, 100, 16);

    // 观看次数
    start_x = self.bounds.size.width - 80 - 16;
    self.viewCountLable.frame = CGRectMake(start_x, start_y, 80, 16);
}

#pragma mark - Getter & Setter

- (UIImageView *)avatarImageView {
    if (!_avatarImageView) {
        _avatarImageView = [[UIImageView alloc] init];
        _avatarImageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_menu_defaultUser"];
        _avatarImageView.layer.cornerRadius = 8.0;
        _avatarImageView.clipsToBounds = YES;
    }
    return _avatarImageView;
}

- (UIImageView *)publisherImageView {
    if (!_publisherImageView) {
        _publisherImageView = [[UIImageView alloc] init];
        _publisherImageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_menu_publisher"];
    }
    return _publisherImageView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = [UIFont boldSystemFontOfSize:16];
        _titleLabel.textColor = PLV_UIColorFromRGBA(@"#FFFFFF", 0.8);
        _titleLabel.numberOfLines = 0;
    }
    return _titleLabel;
}

- (UILabel *)startTimeLable {
    if (!_startTimeLable) {
        _startTimeLable = [[UILabel alloc] init];
        _startTimeLable.font = [UIFont systemFontOfSize:12];
        _startTimeLable.textColor = kLightGrayColor;
    }
    return _startTimeLable;
}

- (UILabel *)statusLabel {
    if (!_statusLabel) {
        _statusLabel = [[UILabel alloc] init];
        UIFont *font = [UIFont fontWithName:@"PingFangSC-Regular" size:10];
        _statusLabel.font = font ?: [UIFont systemFontOfSize:10];
        _statusLabel.textColor = [UIColor whiteColor];
        _statusLabel.textAlignment = NSTextAlignmentLeft;
        _statusLabel.layer.cornerRadius = 2.0;
        _statusLabel.clipsToBounds = YES;
    }
    return _statusLabel;
}

- (UIImageView *)statusIconView {
    if (!_statusIconView) {
        _statusIconView = [[UIImageView alloc] init];
        _statusIconView.contentMode = UIViewContentModeScaleAspectFit;
        _statusIconView.hidden = YES;
    }
    return _statusIconView;
}

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = PLV_UIColorFromRGBA(@"#FFFFFF", 0.1);
    }
    return _line;
}

- (UILabel *)publisherLabel {
    if (!_publisherLabel) {
        _publisherLabel = [[UILabel alloc] init];
        _publisherLabel.font = [UIFont systemFontOfSize:12];
        _publisherLabel.textColor = kLightGrayColor;
    }
    return _publisherLabel;
}

- (UILabel *)viewCountLable{
    if (!_viewCountLable){
        _viewCountLable = [[UILabel alloc] init];
        _viewCountLable.font = [UIFont systemFontOfSize:12];
        _viewCountLable.textColor = kLightGrayColor;
        _viewCountLable.textAlignment = NSTextAlignmentRight;
    }
    return _viewCountLable;
}

- (void)setChannelInfo:(PLVLiveVideoChannelMenuInfo *)channelInfo {
    if (channelInfo == nil) {
        return;
    }

    _channelInfo = channelInfo;

    if (channelInfo.coverImage && [channelInfo.coverImage isKindOfClass:[NSString class]] && channelInfo.coverImage.length > 0) {
        [PLVFdUtil setImageWithURL:[NSURL URLWithString:channelInfo.coverImage] inImageView:self.avatarImageView completed:nil];
    }

    if (channelInfo.name && [channelInfo.name isKindOfClass:[NSString class]] && channelInfo.name.length > 0) {
        NSString *name = channelInfo.name;

        self.titleLabel.text = name;
    }

    if (channelInfo.startTime && [channelInfo.startTime isKindOfClass:[NSString class]] && channelInfo.startTime.length > 0) {
        // 时间格式已由后端返回为 "2023.09.06 14:00" 格式，直接使用
        self.startTimeLable.text = channelInfo.startTime;
    } else {
        self.startTimeLable.text = @"--";
    }

    self.status = [self liveStatusWithString:channelInfo.watchStatus];

    if (channelInfo.publisher && [channelInfo.publisher isKindOfClass:[NSString class]] && channelInfo.publisher.length > 0) {
        self.publisherLabel.text = PLVLocalizedString(channelInfo.publisher);
    }

    // 设置观看次数
    if (channelInfo.pageView && [channelInfo.pageView isKindOfClass:[NSNumber class]]) {
        NSInteger pageViewValue = channelInfo.pageView.integerValue;
        if (pageViewValue > 0) {
            NSString *viewCountText;
            if (pageViewValue >= 10000) {
                viewCountText = [NSString stringWithFormat:@"%.1fw%@", pageViewValue / 10000.0, PLVLocalizedString(@"观看")];
            } else {
                viewCountText = [NSString stringWithFormat:@"%ld%@", (long)pageViewValue, PLVLocalizedString(@"观看")];
            }
            self.viewCountLable.text = viewCountText;
        } else {
            self.viewCountLable.text = @"";
        }
    } else {
        self.viewCountLable.text = @"";
    }

    // 重新布局
    [self updateTextColorsForCurrentTemplate];
    [self layoutIfNeeded];

}

- (void)setStatus:(PLVLWLiveStatus)status {
    _status = status;

    UIColor *statusBgColor = PLV_UIColorFromRGBA(@"#000000", 0.06);
    UIColor *statusTextColor = PLV_UIColorFromRGBA(@"#000000", 0.6);
    BOOL showIcon = NO;
    NSString *statusText = @"";
    NSString *iconName = nil;

    if (status == PLVLWLiveStatusPlayback) {
        statusText = PLVLocalizedString(@"回放中");
        statusBgColor = PLV_UIColorFromRGBA(@"#3F76FC", 0.1);
        statusTextColor = PLV_UIColorFromRGB(@"#3F76FC");
        showIcon = YES;
        iconName = @"plvlw_live_status_playback_play_btn";
    } else if (status == PLVLWLiveStatusLiving) {
        statusText = PLVLocalizedString(@"直播中");
        statusBgColor = PLV_UIColorFromRGBA(@"#FF5252", 0.1);
        statusTextColor = PLV_UIColorFromRGB(@"#FF5252");
        showIcon = YES;
        iconName = @"plvlw_live_status_living_play_btn";
    } else if (status == PLVLWLiveStatusWaiting) {
        statusText = PLVLocalizedString(@"等待中");
        statusBgColor = PLV_UIColorFromRGBA(@"#23AA4F", 0.1);
        statusTextColor = PLV_UIColorFromRGB(@"#23AA4F");
        showIcon = NO;
    } else if (status == PLVLWLiveStatusUnStart) {
        statusText = PLVLocalizedString(@"未开始");
        statusBgColor = PLV_UIColorFromRGBA(@"#23AA4F", 0.1);
        statusTextColor = PLV_UIColorFromRGB(@"#23AA4F");
        showIcon = NO;
    } else if (status == PLVLWLiveStatusEnd) {
        statusText = PLVLocalizedString(@"已结束");
        statusBgColor = PLV_UIColorFromRGBA(@"#000000", 0.06);
        statusTextColor = PLV_UIColorFromRGBA(@"#000000", 0.6);
        showIcon = NO;
    } else if (status == PLVLWLiveStatusStop) {
        statusText = PLVLocalizedString(@"直播暂停");
        statusBgColor = PLV_UIColorFromRGBA(@"#FF5252", 0.1);
        statusTextColor = PLV_UIColorFromRGB(@"#FF5252");
        showIcon = NO;
    } else if (status == PLVLWLiveStatusCached) {
        statusText = PLVLocalizedString(@"已缓存");
        statusBgColor = PLV_UIColorFromRGBA(@"#3F76FC", 0.1);

        statusTextColor = PLV_UIColorFromRGB(@"#3F76FC");
        showIcon = NO;
    } else {
        statusText = PLVLocalizedString(@"暂无直播");

        statusBgColor = PLV_UIColorFromRGBA(@"#000000", 0.06);
        statusTextColor = PLV_UIColorFromRGBA(@"#000000", 0.6);
        showIcon = NO;
    }

    // 获取字体
    UIFont *font = [UIFont fontWithName:@"PingFangSC-Regular" size:10];
    if (!font) {
        font = [UIFont systemFontOfSize:10];
    }

    // 设置文字缩进（如果有图标）
    if (showIcon) {
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.firstLineHeadIndent = 22; // 6 (左边距) + 12 (图标宽度) + 4 (图标与文字间距)
        paragraphStyle.alignment = NSTextAlignmentLeft;

        NSAttributedString *attributedText = [[NSAttributedString alloc] initWithString:statusText attributes:@{
            NSFontAttributeName: font,
            NSForegroundColorAttributeName: statusTextColor,
            NSParagraphStyleAttributeName: paragraphStyle
        }];
        self.statusLabel.attributedText = attributedText;
    } else {
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.firstLineHeadIndent = 6; // 左边距
        paragraphStyle.alignment = NSTextAlignmentLeft;

        NSAttributedString *attributedText = [[NSAttributedString alloc] initWithString:statusText attributes:@{
            NSFontAttributeName: font,
            NSForegroundColorAttributeName: statusTextColor,
            NSParagraphStyleAttributeName: paragraphStyle
        }];
        self.statusLabel.attributedText = attributedText;
    }

    self.statusLabel.backgroundColor = statusBgColor;
    self.statusIconView.hidden = !showIcon;

    if (showIcon && iconName) {
        self.statusIconView.image = [PLVLWUtils imageForWatchResource:iconName];
    }

    [self setNeedsLayout];
}

#pragma mark - Private Method

- (BOOL)isLandscapeTemplate {
    return !self.isPortraitMode;
}

- (void)updateTextColorsForCurrentTemplate {
    if ([self isLandscapeTemplate]) {
        self.titleLabel.textColor = PLV_UIColorFromRGBA(@"#FFFFFF", 0.8);
        self.startTimeLable.textColor = kLightGrayColor;
        self.publisherLabel.textColor = kLightGrayColor;
        self.viewCountLable.textColor = kLightGrayColor;
        self.backgroundColor = PLV_UIColorFromRGBA(@"#FFFFFF", 0.04);
        self.line.backgroundColor = PLV_UIColorFromRGBA(@"#FFFFFF", 0.1);
        return;
    }

    self.titleLabel.textColor = PLV_UIColorFromRGBA(@"#000000", 0.8);
    self.startTimeLable.textColor = PLV_UIColorFromRGBA(@"#000000", 0.48);
    UIColor *secondaryColor = PLV_UIColorFromRGBA(@"#000000", 0.64);
    self.publisherLabel.textColor = secondaryColor;
    self.viewCountLable.textColor = secondaryColor;
    self.backgroundColor = PLV_UIColorFromRGBA(@"#000000", 0.04);
    self.line.backgroundColor = PLV_UIColorFromRGBA(@"#000000", 0.1);
}

- (PLVLWLiveStatus)liveStatusWithString:(NSString *)statusString {
    if (![PLVFdUtil checkStringUseable:statusString]) {
        return PLVLWLiveStatusNone;
    }

    if ([statusString isEqualToString:@"live"]) {
        return PLVLWLiveStatusLiving;
    } else if ([statusString isEqualToString:@"waiting"]) {
        return PLVLWLiveStatusWaiting;
    } else if ([statusString isEqualToString:@"unStart"]) {
        return PLVLWLiveStatusUnStart;
    } else if ([statusString isEqualToString:@"end"]) {
        return PLVLWLiveStatusEnd;
    } else if ([statusString isEqualToString:@"playback"]) {
        if ([self startTimeIsPast]) {
            return PLVLWLiveStatusPlayback;
        } else {
            return PLVLWLiveStatusWaiting;
        }
    } else if ([statusString isEqualToString:@"stop"]) {
        return PLVLWLiveStatusStop;
    }
    return PLVLWLiveStatusNone;
}

- (BOOL)startTimeIsPast {
    if (![PLVFdUtil checkStringUseable:self.channelInfo.startTime]) {
        return NO;
    }

    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    // 尝试多种日期格式
    NSArray *dateFormats = @[@"yyyy.MM.dd HH:mm:ss", @"yyyy.MM.dd HH:mm", @"yyyy-MM-dd HH:mm:ss", @"yyyy-MM-dd HH:mm"];
    NSDate *startTime = nil;

    for (NSString *format in dateFormats) {
        [formatter setDateFormat:format];
        startTime = [formatter dateFromString:self.channelInfo.startTime];
        if (startTime) {
            break;
        }
    }

    if (!startTime) {
        return NO;
    }

    NSTimeInterval startTimeStamp = [startTime timeIntervalSince1970];
    NSTimeInterval nowTimeStamp = [[NSDate date] timeIntervalSince1970];

    return startTimeStamp < nowTimeStamp;
}

#pragma mark - Public
+ (CGFloat)getViewHeight:(CGFloat)width channelInfo:(PLVLiveVideoChannelMenuInfo *)channelInfo {
    if (!channelInfo) {
        return 0;
    }

    CGFloat totalHeight = 0;
    CGFloat start_y = 16; // 初始上边距

    // 计算标题高度
    CGFloat title_W = width - (44 + 16*3); // 总宽度减去头像宽度(44)和边距(16*3)
    CGFloat title_H = 20; // 默认高度

    if (channelInfo.name && [channelInfo.name isKindOfClass:[NSString class]] && channelInfo.name.length > 0) {
        CGRect textRect = [channelInfo.name boundingRectWithSize:CGSizeMake(title_W, 1000)
                                                       options:NSStringDrawingUsesLineFragmentOrigin
                                                    attributes:@{NSFontAttributeName:[UIFont boldSystemFontOfSize:16]}
                                                       context:nil];
        title_H = textRect.size.height;
    }
    totalHeight = start_y + title_H;

    start_y = totalHeight + 12;

    totalHeight = start_y + 16;

    start_y = totalHeight + 16;

    totalHeight = start_y + 1;

    // 分割线到主播信息的间距(16) + 主播信息高度(16) + 底部边距(16)
    totalHeight += 16 + 16 + 16;

    return totalHeight;
}

@end
