//
//  PLVLWBullentinTopView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/5/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBulletinTopView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"

@interface PLVLWBulletinTopView ()
@property (nonatomic, strong) UILabel *badgeLabel;
@property (nonatomic, strong) UILabel *firstLineLabel;
@property (nonatomic, strong) UILabel *secondLineLabel;
@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, copy) NSString *content;
@property (nonatomic, assign) BOOL isSingleLineMode; // 是否是首行模式
@end

@implementation PLVLWBulletinTopView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithRed:63.0/255.0 green:118.0/255.0 blue:252.0/255.0 alpha:0.3];
        self.layer.cornerRadius = 6;
        self.clipsToBounds = YES;

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
        [self addGestureRecognizer:tap];
        self.hidden = YES;

        [self addSubview:self.badgeLabel];
        [self addSubview:self.firstLineLabel];
        [self addSubview:self.secondLineLabel];
        [self addSubview:self.closeButton];
    }
    return self;
}

#pragma mark - Getter

- (UILabel *)badgeLabel {
    if (!_badgeLabel) {
        _badgeLabel = [[UILabel alloc] init];
        _badgeLabel.textColor = [UIColor colorWithWhite:0.3 alpha:1.0];
        _badgeLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
        _badgeLabel.backgroundColor = [UIColor whiteColor];
        _badgeLabel.textAlignment = NSTextAlignmentCenter;
        _badgeLabel.layer.cornerRadius = 8;
        _badgeLabel.clipsToBounds = YES;

        [self updateBadgeLabelAttributedText];
    }
    return _badgeLabel;
}

- (void)updateBadgeLabelAttributedText {
    UIImage *volumeImage = [PLVLWUtils imageForWatchResource:@"plvlw_bulletin_volume_icon"];

    UIFont *font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
    UIColor *textColor = [UIColor colorWithWhite:0.3 alpha:1.0];
    NSDictionary *textAttributes = @{
        NSFontAttributeName: font,
        NSForegroundColorAttributeName: textColor
    };

    NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] init];

    if (volumeImage) {
        NSTextAttachment *attachment = [[NSTextAttachment alloc] init];
        CGFloat iconSize = 12;
        attachment.image = volumeImage;
        attachment.bounds = CGRectMake(0, -2, iconSize, iconSize);
        NSAttributedString *iconString = [NSAttributedString attributedStringWithAttachment:attachment];
        [attributedText appendAttributedString:iconString];

        NSAttributedString *spaceString = [[NSAttributedString alloc] initWithString:@"" attributes:textAttributes];
        [attributedText appendAttributedString:spaceString];
    }

    NSString *badgeText = PLVLocalizedString(@"公告");
    NSAttributedString *textString = [[NSAttributedString alloc] initWithString:badgeText attributes:textAttributes];
    [attributedText appendAttributedString:textString];

    self.badgeLabel.attributedText = attributedText;
}

- (UILabel *)firstLineLabel {
    if (!_firstLineLabel) {
        _firstLineLabel = [[UILabel alloc] init];
        _firstLineLabel.textColor = [UIColor whiteColor];
        _firstLineLabel.font = [UIFont systemFontOfSize:14];
        _firstLineLabel.numberOfLines = 1;
        _firstLineLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _firstLineLabel.textAlignment = NSTextAlignmentJustified;
    }
    return _firstLineLabel;
}

- (UILabel *)secondLineLabel {
    if (!_secondLineLabel) {
        _secondLineLabel = [[UILabel alloc] init];
        _secondLineLabel.textColor = [UIColor whiteColor];
        _secondLineLabel.font = [UIFont systemFontOfSize:14];
        _secondLineLabel.numberOfLines = 1;
        _secondLineLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _secondLineLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _secondLineLabel;
}

- (UIButton *)closeButton {
    if (!_closeButton) {
        _closeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        UIImage *image = [PLVLWUtils imageForWatchResource:@"plvlw_bulletin_close_btn"];
        [_closeButton setImage:image forState:UIControlStateNormal];
        [_closeButton addTarget:self action:@selector(closeButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeButton;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat leftMargin = 8;
    CGFloat rightMargin = 8;
    CGFloat topMargin = 3;
    CGFloat bottomMargin = 3;
    CGFloat horizontalSpacing = 4;

    CGFloat closeButtonSize = 20;
    CGFloat closeButtonMargin = 8;

    UIFont *font = self.firstLineLabel.font ?: [UIFont systemFontOfSize:14];
    CGFloat lineHeight = 20;

    CGSize badgeTextSize = [self.badgeLabel.attributedText boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 16)
                                                                          options:NSStringDrawingUsesLineFragmentOrigin
                                                                          context:nil].size;
    CGFloat badgeHorizontalPadding = 8;
    CGFloat badgeHeight = 16;
    CGFloat badgeWidth = badgeTextSize.width + badgeHorizontalPadding * 2;

    CGFloat badgeX = leftMargin;
    CGFloat closeButtonX = self.bounds.size.width - rightMargin - closeButtonSize;
    CGFloat firstLineStartX = badgeX + badgeWidth + horizontalSpacing;
    CGFloat secondLineMaxX = closeButtonX - closeButtonMargin;
    CGFloat z = secondLineMaxX - firstLineStartX;

    if (self.isSingleLineMode) {
        CGFloat centerY = self.bounds.size.height / 2.0;

        CGFloat badgeY = centerY - badgeHeight / 2.0;
        self.badgeLabel.frame = CGRectMake(badgeX, badgeY, badgeWidth, badgeHeight);

        CGFloat closeButtonY = centerY - closeButtonSize / 2.0;
        self.closeButton.frame = CGRectMake(closeButtonX, closeButtonY, closeButtonSize, closeButtonSize);

        CGFloat firstLineY = centerY - lineHeight / 2.0;
        self.firstLineLabel.frame = CGRectMake(firstLineStartX, firstLineY, z, lineHeight);

        self.secondLineLabel.hidden = YES;
    } else {
        CGFloat badgeY = topMargin + (lineHeight - badgeHeight) / 2;
        self.badgeLabel.frame = CGRectMake(badgeX, badgeY, badgeWidth, badgeHeight);

        CGFloat closeButtonY = topMargin + lineHeight + (lineHeight - closeButtonSize) / 2;
        self.closeButton.frame = CGRectMake(closeButtonX, closeButtonY, closeButtonSize, closeButtonSize);

        CGFloat firstLineWidth = self.bounds.size.width - rightMargin - firstLineStartX;
        self.firstLineLabel.frame = CGRectMake(firstLineStartX, topMargin, firstLineWidth, lineHeight);

        CGFloat secondLineStartX = leftMargin;
        CGFloat secondLineEndX = closeButtonX - closeButtonMargin;
        CGFloat secondLineWidth = secondLineEndX - secondLineStartX;
        self.secondLineLabel.frame = CGRectMake(secondLineStartX, topMargin + lineHeight, secondLineWidth, lineHeight);

        self.secondLineLabel.hidden = NO;
    }
}

- (void)showBulletinWithContent:(NSString *)content {
    self.content = content;
    NSString *plainText = [self simpleStripHTMLTags:content];
    self.hidden = NO;

    [self updateTextLinesWithContent:plainText];
    [self adjustViewHeight];
}

- (void)updateTextLinesWithContent:(NSString *)text {
    if (!text || text.length == 0) {
        self.firstLineLabel.text = @"";
        self.secondLineLabel.text = @"";
        self.isSingleLineMode = YES;
        return;
    }

    CGFloat leftMargin = 8;
    CGFloat rightMargin = 8;
    CGFloat horizontalSpacing = 4;
    CGFloat closeButtonSize = 20;
    CGFloat closeButtonMargin = 8;

    CGSize badgeTextSize = [self.badgeLabel.attributedText boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 16)
                                                                          options:NSStringDrawingUsesLineFragmentOrigin
                                                                          context:nil].size;
    CGFloat badgeHorizontalPadding = 8;
    CGFloat badgeWidth = badgeTextSize.width + badgeHorizontalPadding * 2;

    CGFloat closeButtonX = self.bounds.size.width - rightMargin - closeButtonSize;

    CGFloat badgeX = leftMargin;
    CGFloat firstLineStartX = badgeX + badgeWidth + horizontalSpacing;
    CGFloat secondLineMaxX = closeButtonX - closeButtonMargin;
    CGFloat z = secondLineMaxX - firstLineStartX;

    UIFont *font = self.firstLineLabel.font ?: [UIFont systemFontOfSize:14];
    NSDictionary *textAttrs = @{NSFontAttributeName: font};
    CGFloat lineHeight = 20;
    CGFloat firstLineWidth = self.bounds.size.width - rightMargin - firstLineStartX;
    CGFloat secondLineStartX = leftMargin;
    CGFloat secondLineWidth = closeButtonX - closeButtonMargin - secondLineStartX;
    if (firstLineWidth <= 0 || secondLineWidth <= 0) {
        self.isSingleLineMode = YES;
        self.firstLineLabel.text = text;
        self.secondLineLabel.text = @"";
        return;
    }

    // 文本包含显式换行时，按“最多两行”规则展示；超过两行在第二行追加省略号。
    if ([text containsString:@"\n"]) {
        NSArray<NSString *> *rawLines = [text componentsSeparatedByString:@"\n"];
        NSMutableArray<NSString *> *nonEmptyLines = [NSMutableArray array];
        for (NSString *line in rawLines) {
            NSString *trimLine = [line stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (trimLine.length > 0) {
                [nonEmptyLines addObject:trimLine];
            }
        }
        if (nonEmptyLines.count > 0) {
            self.isSingleLineMode = NO;
            NSString *firstSource = nonEmptyLines.firstObject ?: @"";
            NSString *secondSource = nonEmptyLines.count > 1 ? nonEmptyLines[1] : @"";

            NSInteger firstIndex = [self findBreakPointForText:firstSource maxWidth:firstLineWidth font:font];
            self.firstLineLabel.text = [firstSource substringToIndex:firstIndex];

            BOOL hasMoreLines = (nonEmptyLines.count > 2);
            NSString *secondText = secondSource ?: @"";
            if (hasMoreLines) {
                NSString *ellipsis = @"...";
                CGSize ellipsisSize = [ellipsis boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, lineHeight)
                                                             options:NSStringDrawingUsesLineFragmentOrigin
                                                          attributes:textAttrs
                                                             context:nil].size;
                CGFloat secondLineAvailableWidth = MAX(0, secondLineWidth - ellipsisSize.width);
                NSInteger secondIndex = [self findBreakPointForText:secondText maxWidth:secondLineAvailableWidth font:font];
                NSString *secondLine = [secondText substringToIndex:secondIndex];
                self.secondLineLabel.text = [secondLine stringByAppendingString:ellipsis];
            } else {
                NSInteger secondIndex = [self findBreakPointForText:secondText maxWidth:secondLineWidth font:font];
                self.secondLineLabel.text = [secondText substringToIndex:secondIndex];
            }
            return;
        }
    }

    CGSize fullTextSize = [text boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, lineHeight)
                                             options:NSStringDrawingUsesLineFragmentOrigin
                                          attributes:textAttrs
                                             context:nil].size;
    if (fullTextSize.width <= z) {
        self.isSingleLineMode = YES;
        self.firstLineLabel.text = text;
        self.secondLineLabel.text = @"";
        return;
    }

    self.isSingleLineMode = NO;

    NSInteger firstLineEndIndex = [self findBreakPointForText:text maxWidth:firstLineWidth font:font];

    NSString *firstLine = [text substringToIndex:firstLineEndIndex];
    NSString *remainingText = [text substringFromIndex:firstLineEndIndex];

    NSString *ellipsis = @"...";
    CGSize ellipsisSize = [ellipsis boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, lineHeight)
                                                 options:NSStringDrawingUsesLineFragmentOrigin
                                              attributes:textAttrs
                                                 context:nil].size;

    CGFloat secondLineAvailableWidth = secondLineWidth - ellipsisSize.width;
    NSInteger secondLineEndIndex = [self findBreakPointForText:remainingText maxWidth:secondLineAvailableWidth font:font];

    self.firstLineLabel.text = firstLine;

    if (secondLineEndIndex >= remainingText.length) {
        self.secondLineLabel.text = remainingText;
    } else {
        NSString *secondLine = [remainingText substringToIndex:secondLineEndIndex];
        self.secondLineLabel.text = [secondLine stringByAppendingString:ellipsis];
    }
}

- (CGFloat)calculateHeightForWidth:(CGFloat)width {
    if (!self.content || self.content.length == 0) {
        return 26;
    }

    [self badgeLabel];

    CGFloat leftMargin = 8;
    CGFloat rightMargin = 8;
    CGFloat horizontalSpacing = 4;
    CGFloat closeButtonSize = 20;
    CGFloat closeButtonMargin = 8;

    CGSize badgeTextSize = [self.badgeLabel.attributedText boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, 16)
                                                                          options:NSStringDrawingUsesLineFragmentOrigin
                                                                          context:nil].size;
    CGFloat badgeHorizontalPadding = 8;
    CGFloat badgeWidth = badgeTextSize.width + badgeHorizontalPadding * 2;

    CGFloat closeButtonX = width - rightMargin - closeButtonSize;
    CGFloat badgeX = leftMargin;
    CGFloat firstLineStartX = badgeX + badgeWidth + horizontalSpacing;
    CGFloat secondLineMaxX = closeButtonX - closeButtonMargin;
    CGFloat z = secondLineMaxX - firstLineStartX;

    UIFont *font = self.firstLineLabel.font ?: [UIFont systemFontOfSize:14];
    NSDictionary *textAttrs = @{NSFontAttributeName: font};

    NSString *plainText = [self simpleStripHTMLTags:self.content];
    CGFloat lineHeight = 20;

    // 显式换行（来自后端的 xxx\n xxx\n）需要强制至少两行，否则容器高度会被算成 26，导致第二行/关闭按钮被裁切。
    NSArray<NSString *> *rawLines = [plainText componentsSeparatedByString:@"\n"];
    NSInteger nonEmptyLinesCount = 0;
    for (NSString *line in rawLines) {
        NSString *trimLine = [line stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (trimLine.length > 0) {
            nonEmptyLinesCount++;
        }
    }

    BOOL isSingleLineMode = YES;
    if (nonEmptyLinesCount >= 2) {
        isSingleLineMode = NO;
    } else {
        CGSize fullTextSize = [plainText boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, lineHeight)
                                                       options:NSStringDrawingUsesLineFragmentOrigin
                                                    attributes:textAttrs
                                                       context:nil].size;
        isSingleLineMode = (fullTextSize.width <= z);
    }

    CGFloat topMargin = 3;
    CGFloat bottomMargin = 3;

    CGFloat viewHeight;
    if (isSingleLineMode) {
        viewHeight = topMargin + lineHeight + bottomMargin;
    } else {
        viewHeight = topMargin + lineHeight * 2 + bottomMargin;
    }
    viewHeight = MAX(viewHeight, 26);

    return viewHeight;
}

- (void)adjustViewHeight {
    CGFloat topMargin = 3;
    CGFloat bottomMargin = 3;
    UIFont *font = self.firstLineLabel.font ?: [UIFont systemFontOfSize:14];
    CGFloat lineHeight = 20;

    CGFloat viewHeight;
    if (self.isSingleLineMode) {
        viewHeight = topMargin + lineHeight + bottomMargin;
    } else {
        viewHeight = topMargin + lineHeight * 2 + bottomMargin;
    }
    viewHeight = MAX(viewHeight, 26);

    CGRect frame = self.frame;
    frame.size.height = viewHeight;
    self.frame = frame;

    [self setNeedsLayout];
    [self layoutIfNeeded];

    if (self.superview) {
        [self.superview setNeedsLayout];
    }
}

- (NSInteger)findBreakPointForText:(NSString *)text maxWidth:(CGFloat)maxWidth font:(UIFont *)font {
    if (!text || text.length == 0) {
        return 0;
    }
    if (maxWidth <= 0) {
        return 0;
    }

    NSDictionary *textAttrs = @{NSFontAttributeName: font};
    CGFloat lineHeight = 20;

    NSInteger left = 0;
    NSInteger right = text.length;
    NSInteger result = 0;

    while (left <= right) {
        NSInteger mid = (left + right) / 2;
        NSString *substring = [text substringToIndex:mid];

        CGSize size = [substring boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, lineHeight)
                                             options:NSStringDrawingUsesLineFragmentOrigin
                                          attributes:textAttrs
                                             context:nil].size;

        if (size.width <= maxWidth) {
            result = mid;
            left = mid + 1;
        } else {
            right = mid - 1;
        }
    }
    if (result <= 0 && text.length > 0 && maxWidth > 0) {
        return 1;
    }
    return result;
}

- (NSString *)simpleStripHTMLTags:(NSString *)htmlString {
    if (![htmlString isKindOfClass:[NSString class]] || htmlString.length == 0) {
        return @"";
    }

    NSString *result = htmlString;

    result = [result stringByReplacingOccurrencesOfString:@"\\n" withString:@"\n"];

    result = [result stringByReplacingOccurrencesOfString:@"</p>\n<p>" withString:@"\n"];
    result = [result stringByReplacingOccurrencesOfString:@"</p><p>" withString:@"\n"];

    result = [result stringByReplacingOccurrencesOfString:@"<p>" withString:@""];
    result = [result stringByReplacingOccurrencesOfString:@"</p>" withString:@""];

    NSError *error;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<[^>]+>" options:0 error:&error];
    if (!error) {
        result = [regex stringByReplacingMatchesInString:result
                                                 options:0
                                                   range:NSMakeRange(0, result.length)
                                            withTemplate:@""];
    }

    result = [result stringByReplacingOccurrencesOfString:@"&nbsp;" withString:@" "];
    result = [result stringByReplacingOccurrencesOfString:@"&lt;" withString:@"<"];
    result = [result stringByReplacingOccurrencesOfString:@"&gt;" withString:@">"];
    result = [result stringByReplacingOccurrencesOfString:@"&amp;" withString:@"&"];

    NSRegularExpression *newlineRegex = [NSRegularExpression regularExpressionWithPattern:@"\n+" options:0 error:nil];
    if (newlineRegex) {
        result = [newlineRegex stringByReplacingMatchesInString:result
                                                        options:0
                                                          range:NSMakeRange(0, result.length)
                                                   withTemplate:@"\n"];
    }

    result = [result stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];

    return result;
}

- (void)closeButtonTapped {
    self.hidden = YES;
    if (self.didTapCloseButtonBlock) {
        self.didTapCloseButtonBlock();
    }

    if (self.superview) {
        [self.superview setNeedsLayout];
        [self.superview layoutIfNeeded];
    }
}

- (void)handleTap:(UITapGestureRecognizer *)gesture {
    CGPoint location = [gesture locationInView:self];
    if (CGRectContainsPoint(self.closeButton.frame, location)) {

        return;
    }

    self.hidden = YES;
    if (self.didTapBulletinContentBlock && self.content) {
        self.didTapBulletinContentBlock(self.content);
    }
    if (self.superview) {
        [self.superview setNeedsLayout];
        [self.superview layoutIfNeeded];
    }
}

@end
