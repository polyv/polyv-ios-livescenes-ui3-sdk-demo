//
//  PLVLWLongContentChatCell.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWLongContentChatCell.h"
#import "PLVChatUser.h"
#import "PLVEmoticonManager.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import <PLVFoundationSDK/PLVFoundationSDK.h>

static CGFloat kMaxFoldedContentHeight = 108.0;
static CGFloat kButtonoHeight = 32.0;

@interface PLVLWLongContentChatCell ()

#pragma mark UI
@property (nonatomic, strong) UIView *contentSepLine; /// 文本和按钮之间的分隔线
@property (nonatomic, strong) UIView *buttonSepLine; /// 两个按钮中间的分隔线
@property (nonatomic, strong) UIButton *copButton;
@property (nonatomic, strong) UIButton *foldButton;

@end

@implementation PLVLWLongContentChatCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.allowCopy = NO;
        self.allowReply = YES;

        [self.contentView addSubview:self.contentSepLine];
        [self.contentView addSubview:self.buttonSepLine];
        [self.contentView addSubview:self.copButton];
        [self.contentView addSubview:self.foldButton];
    }
    return self;
}

- (void)layoutSubviews {
    if (!self.model || self.cellWidth == 0) {
        return;
    }


    CGFloat labelOriginX = 8.0;
    CGFloat labelMaxWidth = self.cellWidth - labelOriginX * 2;

    CGFloat firstLineIndent = 0.0;
    if (self.textView.attributedText && self.textView.attributedText.length > 0) {
        NSRange effectiveRange;
        NSParagraphStyle *paragraphStyle = [self.textView.attributedText attribute:NSParagraphStyleAttributeName atIndex:0 effectiveRange:&effectiveRange];
        if ([paragraphStyle isKindOfClass:[NSMutableParagraphStyle class]]) {
            NSMutableParagraphStyle *mutableStyle = (NSMutableParagraphStyle *)paragraphStyle;
            firstLineIndent = mutableStyle.firstLineHeadIndent;
        }
    }

    CGFloat availableWidth = labelMaxWidth - firstLineIndent;
    CGSize textViewSize = [self.textView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];
    CGFloat textViewFrameWidth = textViewSize.width + firstLineIndent;
    CGFloat chatLabelHeight = MIN(textViewSize.height, kMaxFoldedContentHeight) + 8;
    self.textView.frame = CGRectMake(labelOriginX, 4, textViewFrameWidth, chatLabelHeight);

    self.avatarImageView.frame = CGRectMake(8, 11, 20, 20);

    CGFloat bubbleWidth = CGRectGetWidth(self.textView.frame) + labelOriginX * 2;
    self.bubbleView.frame = CGRectMake(0, 0, bubbleWidth, CGRectGetHeight(self.textView.frame) + 4 * 2 + kButtonoHeight);

    // 横的分割线跟气泡左右间隔11pt
    self.contentSepLine.frame = CGRectMake(CGRectGetMinX(self.bubbleView.frame) + 11, CGRectGetMaxY(self.textView.frame) + 3, CGRectGetWidth(self.bubbleView.frame) - 11 * 2, 1);
    self.buttonSepLine.frame = CGRectMake(CGRectGetMinX(self.bubbleView.frame) + CGRectGetWidth(self.bubbleView.frame) / 2.0 - 0.5, CGRectGetMaxY(self.contentSepLine.frame) + 10.5, 1, 15);

    CGSize buttonSize = CGSizeMake(CGRectGetWidth(self.bubbleView.frame)/ 2.0, kButtonoHeight);
    self.copButton.frame = CGRectMake(CGRectGetMinX(self.bubbleView.frame), CGRectGetMaxY(self.bubbleView.frame) - buttonSize.height, buttonSize.width, buttonSize.height);
    self.foldButton.frame = CGRectMake(CGRectGetMaxX(self.copButton.frame), CGRectGetMinY(self.copButton.frame), buttonSize.width, buttonSize.height);
}

#pragma mark - [ Public Method ]

- (void)updateWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth {
    if (![PLVLWLongContentChatCell isModelValid:model] || cellWidth == 0) {
        self.cellWidth = 0;
        return;
    }

    self.cellWidth = cellWidth;
    self.model = model;

    NSMutableAttributedString *chatLabelString;
    if (model.attributeString) {
        chatLabelString = model.attributeString;
    } else {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWLongContentChatCell chatLabelAttributedStringWithWithModel:model]];
    }

    self.textView.attributedText = chatLabelString;

    // 配置头像
    [self configureAvatarWithUser:model.user];
}

+ (CGFloat)cellHeightWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth {
    if (![PLVLWLongContentChatCell isModelValid:model] || cellWidth == 0) {
        return 0;
    }

    // 内容文本高度
    NSMutableAttributedString *chatLabelString;
    if (model.attributeString) {
        chatLabelString = model.attributeString;
    } else {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWLongContentChatCell chatLabelAttributedStringWithWithModel:model]];
    }

    CGFloat labelOriginX = 8.0;
    CGFloat labelMaxWidth = cellWidth - labelOriginX * 2;
    CGFloat firstLineIndent = 0.0;
    if (chatLabelString && chatLabelString.length > 0) {
        NSRange effectiveRange;
        NSParagraphStyle *paragraphStyle = [chatLabelString attribute:NSParagraphStyleAttributeName atIndex:0 effectiveRange:&effectiveRange];
        if ([paragraphStyle isKindOfClass:[NSMutableParagraphStyle class]]) {
            NSMutableParagraphStyle *mutableStyle = (NSMutableParagraphStyle *)paragraphStyle;
            firstLineIndent = mutableStyle.firstLineHeadIndent;
        }
    }
    CGFloat availableWidth = labelMaxWidth - firstLineIndent;
    PLVChatTextView *tempTextView = [[PLVChatTextView alloc] init];
    tempTextView.attributedText = chatLabelString;
    CGSize labelStringSize = [tempTextView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];
    CGFloat chatLabelHeight = MIN(labelStringSize.height, kMaxFoldedContentHeight) + 8;

    CGFloat bubbleHeight = 4 + chatLabelHeight + 4 + kButtonoHeight;
    return bubbleHeight + 4;
}

+ (BOOL)isModelValid:(PLVChatModel *)model {
    if (!model || ![model isKindOfClass:[PLVChatModel class]]) {
        return NO;
    }

    id message = model.message;
    if (message &&
        ([message isKindOfClass:[PLVSpeakMessage class]] || [message isKindOfClass:[PLVQuoteMessage class]])) {
        return model.contentLength > PLVChatMsgContentLength_0To500;
    } else {
        return NO;
    }
}

#pragma mark - [ Private Method ]

- (void)configureAvatarWithUser:(PLVChatUser *)user {
    if (!user || ![user isKindOfClass:[PLVChatUser class]]) {
        self.avatarImageView.hidden = YES;
        return;
    }

    self.avatarImageView.hidden = NO;

    // 如果有网络头像URL，异步加载
    if ([PLVFdUtil checkStringUseable:user.avatarUrl]) {
        [PLVLWUtils setImageView:self.avatarImageView
                             url:[NSURL URLWithString:user.avatarUrl]
                placeholderImage:self.avatarImageView.image];
    }
}

+ (NSAttributedString *)chatLabelAttributedStringWithWithModel:(PLVChatModel *)model {
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.firstLineHeadIndent = 24.0; // 首行缩进24个点

    NSAttributedString *actorAttributedString = [PLVLWLongContentChatCell actorAttributedStringWithUser:model.user];
    NSAttributedString *nickNameAttributedString = [PLVLWLongContentChatCell nickNameAttributedStringWithUser:model.user];
    NSAttributedString *contentAttributedString = [PLVLWLongContentChatCell contentAttributedStringWithContent:model.content];

    NSMutableAttributedString *mutableAttributedString = [[NSMutableAttributedString alloc] init];
    if (actorAttributedString) {
        [mutableAttributedString appendAttributedString:actorAttributedString];
    }
    if (nickNameAttributedString) {
        [mutableAttributedString appendAttributedString:nickNameAttributedString];
    }
    if (contentAttributedString) {
        [mutableAttributedString appendAttributedString:contentAttributedString];
    }

    // 为整个富文本添加段落样式
    [mutableAttributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, mutableAttributedString.length)];

    return [mutableAttributedString copy];
}

/// 获取头衔
+ (NSAttributedString *)actorAttributedStringWithUser:(PLVChatUser *)user {
    if (![PLVFdUtil checkStringUseable:user.actor]) {
        return nil;
    }

    CGFloat scale = [UIScreen mainScreen].scale;
    CGFloat actorFontSize = 10.0;

    // 设置昵称label
    UIView *actorView = [[UIView alloc] init];
    actorView.backgroundColor = [UIColor clearColor];
    UILabel *actorLabel = [[UILabel alloc] init];
    actorLabel.text = user.actor;
    actorLabel.font = [UIFont systemFontOfSize:actorFontSize * scale];
    actorLabel.backgroundColor = [UIColor clearColor];
    actorLabel.textColor = [UIColor whiteColor];
    actorLabel.textAlignment = NSTextAlignmentCenter;

    CGRect actorContentRect = [user.actor boundingRectWithSize:CGSizeMake(MAXFLOAT, 12) options:NSStringDrawingUsesLineFragmentOrigin|NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:actorFontSize]} context:nil];
    CGSize actorLabelSize = CGSizeMake(actorContentRect.size.width + 12.0, 12);
    actorView.frame = CGRectMake(0, 0, actorLabelSize.width * scale, actorLabelSize.height * scale);
    actorView.layer.cornerRadius = 6.0 * scale;
    actorView.layer.masksToBounds = YES;
    actorLabel.frame = actorView.bounds;
    [actorView addSubview:actorLabel];

    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.frame = actorView.bounds;
    gradientLayer.colors = [PLVLWLongContentChatCell actorLabelBackgroundColors:user];
    gradientLayer.startPoint = CGPointMake(0, 0.5);
    gradientLayer.endPoint = CGPointMake(1, 0.5);
    [actorView.layer insertSublayer:gradientLayer atIndex:0];

    // 将昵称label再转换为NSAttributedString对象
    UIImage *actorImage = [PLVImageUtil imageFromUIView:actorView];
    NSTextAttachment *labelAttach = [[NSTextAttachment alloc] init];
    labelAttach.bounds = CGRectMake(0, -1.5, actorLabelSize.width, actorLabelSize.height);
    labelAttach.image = actorImage;
    NSAttributedString *actorAttributedString = [NSAttributedString attributedStringWithAttachment:labelAttach];

    NSMutableAttributedString *mutableString = [[NSMutableAttributedString alloc] init];
    [mutableString appendAttributedString:actorAttributedString];

    NSAttributedString *emptyAttributedString = [[NSAttributedString alloc] initWithString:@" "
                                                                                attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:actorFontSize]}];
    [mutableString appendAttributedString:emptyAttributedString];

    return [mutableString copy];
}

/// 获取头衔label文本背景色
+ (NSArray *)actorLabelBackgroundColors:(PLVChatUser *)user {
    NSArray *array = @[(id)[PLVColorUtil colorFromHexString:@"#F36E72"].CGColor, (id)[PLVColorUtil colorFromHexString:@"#F64F9F"].CGColor];
    if (user.userType == PLVRoomUserTypeGuest) {
        array = @[(id)[PLVColorUtil colorFromHexString:@"#FF8D73"].CGColor, (id)[PLVColorUtil colorFromHexString:@"#FFB438"].CGColor];
    } else if (user.userType == PLVRoomUserTypeTeacher) {
        array = @[(id)[PLVColorUtil colorFromHexString:@"#57B7FF"].CGColor, (id)[PLVColorUtil colorFromHexString:@"#2987FF"].CGColor];
    } else if (user.userType == PLVRoomUserTypeAssistant) {
        array = @[(id)[PLVColorUtil colorFromHexString:@"#1CCBAF"].CGColor, (id)[PLVColorUtil colorFromHexString:@"#0CBF8F"].CGColor];
    } else if (user.userType == PLVRoomUserTypeManager) {
        array = @[(id)[PLVColorUtil colorFromHexString:@"#818CF0"].CGColor, (id)[PLVColorUtil colorFromHexString:@"#716AF7"].CGColor];
    }
    return array;
}

/// 获取昵称
+ (NSAttributedString *)nickNameAttributedStringWithUser:(PLVChatUser *)user {
    if (!user.userName || ![user.userName isKindOfClass:[NSString class]] || user.userName.length == 0) {
        return nil;
    }

    NSString *content = [NSString stringWithFormat:@"%@：",user.userName];
    NSDictionary *attributeDict = @{
                                    NSFontAttributeName: [UIFont fontWithName:@"PingFangSC-Regular" size:14.0],
                                    NSForegroundColorAttributeName:[PLVLWLongContentChatCell nickNameTextColorWithUser:user]
    };
    NSAttributedString *string = [[NSAttributedString alloc] initWithString:content attributes:attributeDict];
    return string;
}

+ (UIColor *)nickNameTextColorWithUser:(PLVChatUser *)user {
    UIColor *backgroundColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.6];
    if (user.userType == PLVRoomUserTypeGuest) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#FFB438"];
    } else if (user.userType == PLVRoomUserTypeTeacher) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#57B7FF"];
    } else if (user.userType == PLVRoomUserTypeAssistant) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#0CBF8F"];
    } else if (user.userType == PLVRoomUserTypeManager) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#9395FF"];
    }
    return backgroundColor;
}

/// 获取聊天文本
+ (NSAttributedString *)contentAttributedStringWithContent:(NSString *)content {
    NSDictionary *attributeDict = @{
                                    NSFontAttributeName: [UIFont fontWithName:@"PingFangSC-Regular" size:14.0],
                                    NSForegroundColorAttributeName:[UIColor whiteColor]
    };
    NSMutableAttributedString *emotionAttrStr = [[PLVEmoticonManager sharedManager] converEmoticonTextToEmotionFormatText:content attributes:attributeDict];
    return [emotionAttrStr copy];
}

/// 获取头衔label文本背景色
+ (UIColor *)actorLabelBackground:(PLVChatUser *)user {
    UIColor *backgroundColor = [UIColor clearColor];
    if (user.userType == PLVRoomUserTypeGuest) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#EB6165"];
    } else if (user.userType == PLVRoomUserTypeTeacher) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#289343"];
    } else if (user.userType == PLVRoomUserTypeAssistant) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#598FE5"];
    } else if (user.userType == PLVRoomUserTypeManager) {
        backgroundColor = [PLVColorUtil colorFromHexString:@"#33BBC5"];
    }
    return backgroundColor;
}

#pragma mark Getter

- (UIView *)contentSepLine {
    if (!_contentSepLine) {
        _contentSepLine = [[UIView alloc] init];
        _contentSepLine.backgroundColor = [PLVColorUtil colorFromHexString:@"#D8D8D8" alpha:0.3];
    }
    return _contentSepLine;
}

- (UIView *)buttonSepLine {
    if (!_buttonSepLine) {
        _buttonSepLine = [[UIView alloc] init];
        _buttonSepLine.backgroundColor = [PLVColorUtil colorFromHexString:@"#D8D8D8" alpha:0.3];
    }
    return _buttonSepLine;
}

- (UIButton *)copButton {
    if (!_copButton) {
        _copButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_copButton setTitle:PLVLocalizedString(@"复制") forState:UIControlStateNormal];
        _copButton.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:14.0];
        [_copButton setTitleColor:[PLVColorUtil colorFromHexString:@"#FFFEFC" alpha:0.8] forState:UIControlStateNormal];
        [_copButton setTitleColor:[PLVColorUtil colorFromHexString:@"#FFFEFC"] forState:UIControlStateHighlighted];
        [_copButton addTarget:self action:@selector(copButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _copButton;
}

- (UIButton *)foldButton {
    if (!_foldButton) {
        _foldButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [_foldButton setTitle:PLVLocalizedString(@"更多") forState:UIControlStateNormal];
        _foldButton.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:14.0];
        [_foldButton setTitleColor:[PLVColorUtil colorFromHexString:@"#FFFEFC" alpha:0.8] forState:UIControlStateNormal];
        [_foldButton setTitleColor:[PLVColorUtil colorFromHexString:@"#FFFEFC"] forState:UIControlStateHighlighted];
        [_foldButton addTarget:self action:@selector(foldButtonAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _foldButton;
}

#pragma mark - [ Event ]

#pragma mark Action

- (void)copButtonAction {
    if (self.copButtonHandler) {
        self.copButtonHandler();
    }
}

- (void)foldButtonAction {
    if (self.foldButtonHandler) {
        self.foldButtonHandler();
    }
}

@end
