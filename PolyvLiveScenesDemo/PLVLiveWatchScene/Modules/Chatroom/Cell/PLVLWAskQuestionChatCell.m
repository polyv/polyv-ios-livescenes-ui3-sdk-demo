//
//  PLVLWAskQuestionChatCell.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWAskQuestionChatCell.h"
#import "PLVLiveToast.h"
// 模块
#import "PLVChatUser.h"
#import "PLVEmoticonManager.h"
#import "PLVMultiLanguageManager.h"
#import "PLVLWUtils.h"

@implementation PLVLWAskQuestionChatCell

#pragma mark - [ Life Cycle ]

- (void)layoutSubviews {
    if (!self.model || self.cellWidth == 0) {
        return;
    }

    CGFloat originX = 8.0;
    CGFloat originY = 4.0;
    CGFloat bubbleWidth = 0;

    CGFloat labelWidth = self.cellWidth - originX * 2;

    CGFloat firstLineIndent = 0.0;
    if (self.textView.attributedText && self.textView.attributedText.length > 0) {
        NSRange effectiveRange;
        NSParagraphStyle *paragraphStyle = [self.textView.attributedText attribute:NSParagraphStyleAttributeName atIndex:0 effectiveRange:&effectiveRange];
        if ([paragraphStyle isKindOfClass:[NSMutableParagraphStyle class]]) {
            NSMutableParagraphStyle *mutableStyle = (NSMutableParagraphStyle *)paragraphStyle;
            firstLineIndent = mutableStyle.firstLineHeadIndent;
        }
    }

    CGFloat availableWidth = labelWidth - firstLineIndent;
    CGSize textViewSize = [self.textView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];
    CGFloat textViewFrameWidth = textViewSize.width + firstLineIndent;
    self.textView.frame = CGRectMake(originX, originY, textViewFrameWidth, textViewSize.height);

    self.avatarImageView.frame = CGRectMake(originX, 11, 20, 20);

    originY += textViewSize.height + 4;
    BOOL systemAQTip = (self.model.user.userType == PLVRoomUserTypeTeacher &&
                        ![PLVFdUtil checkStringUseable:self.model.user.userId]);
    if (systemAQTip) {
        bubbleWidth = self.cellWidth;
    } else {
        bubbleWidth = MIN(textViewFrameWidth + originX * 2, self.cellWidth);
    }

    self.bubbleView.frame = CGRectMake(0, 0, bubbleWidth, originY);
}

#pragma mark - [ Override ]
- (void)customCopy:(id)sender {
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    id message = self.model.message;
    if ([message isKindOfClass:[NSString class]]) {
        pasteboard.string = (NSString *)message;
    }
    [PLVLiveToast showToastWithMessage:PLVLocalizedString(@"复制成功") inView:[PLVFdUtil getCurrentViewController].view afterDelay:3.0];
}

#pragma mark - [ Public Methods ]
- (void)updateWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth {
    [super updateWithModel:model cellWidth:cellWidth];

    if (![PLVLWAskQuestionChatCell isModelValid:model] || cellWidth == 0) {
        self.cellWidth = 0;
        self.textView.attributedText = [[NSAttributedString alloc] initWithString:@""];
        return;
    }

    self.allowCopy = YES;
    self.cellWidth = cellWidth;
    self.model = model;

    // 设置 "昵称：文本（如果有的话）"
    NSMutableAttributedString *chatLabelString;
    if (model.attributeString) {
        chatLabelString = model.attributeString;
    } else {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWAskQuestionChatCell chatLabelAttributedStringWithModel:model]];
    }

    self.textView.attributedText = chatLabelString;

    // 配置头像
    [self configureAvatarWithUser:model.user];
}

+ (CGFloat)cellHeightWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth {
    if (![PLVLWAskQuestionChatCell isModelValid:model] || cellWidth == 0) {
        return 0;
    }

    CGFloat originX = 8.0;
    CGFloat bubbleHeight = 4.0;

    // 内容文本高度
    NSMutableAttributedString *chatLabelString;
    if (model.attributeString) {
        chatLabelString = model.attributeString;
    } else {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWAskQuestionChatCell chatLabelAttributedStringWithModel:model]];
    }

    if (chatLabelString) {
        CGFloat labelWidth = cellWidth - originX * 2;
        CGFloat firstLineIndent = 0.0;
        if (chatLabelString && chatLabelString.length > 0) {
            NSRange effectiveRange;
            NSParagraphStyle *paragraphStyle = [chatLabelString attribute:NSParagraphStyleAttributeName atIndex:0 effectiveRange:&effectiveRange];
            if ([paragraphStyle isKindOfClass:[NSMutableParagraphStyle class]]) {
                NSMutableParagraphStyle *mutableStyle = (NSMutableParagraphStyle *)paragraphStyle;
                firstLineIndent = mutableStyle.firstLineHeadIndent;
            }
        }
        CGFloat availableWidth = labelWidth - firstLineIndent;
        PLVChatTextView *tempTextView = [[PLVChatTextView alloc] init];
        tempTextView.attributedText = chatLabelString;
        CGSize labelStringSize = [tempTextView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];
        bubbleHeight += ceil(labelStringSize.height);
    }

    return bubbleHeight + 4;
}

+ (BOOL)isModelValid:(PLVChatModel *)model {
    if (!model || ![model isKindOfClass:[PLVChatModel class]]) {
        return NO;
    }

    id message = model.message;
    if (message && [message isKindOfClass:[NSString class]]) {
        return YES;
    } else {
        return NO;
    }
}

#pragma mark - [ Private Methods ]

- (void)configureAvatarWithUser:(PLVChatUser *)user {
    if (!user || ![user isKindOfClass:[PLVChatUser class]]) {
        self.avatarImageView.hidden = YES;
        return;
    }

    // 系统提问频道提示仅显示文案，不显示头像
    if (user.userType == PLVRoomUserTypeTeacher &&
        ![PLVFdUtil checkStringUseable:user.userId]) {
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

+ (NSAttributedString *)chatLabelAttributedStringWithModel:(PLVChatModel *)model {
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.firstLineHeadIndent = 24.0; // 首行缩进24个点

    BOOL systemAQTip = (model.user.userType == PLVRoomUserTypeTeacher &&
                        ![PLVFdUtil checkStringUseable:model.user.userId]);
    NSAttributedString *actorAttributedString = systemAQTip ? nil : [PLVLWAskQuestionChatCell actorAttributedStringWithUser:model.user];
    NSAttributedString *nickNameAttributedString = systemAQTip ? nil : [PLVLWAskQuestionChatCell nickNameAttributedStringWithUser:model.user];
    NSAttributedString *contentAttributedString = [PLVLWAskQuestionChatCell contentAttributedStringWithChatModel:model];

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

    // 系统提问频道提示仅显示文案，不做首行缩进
    if (!systemAQTip) {
        [mutableAttributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, mutableAttributedString.length)];
    }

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
    gradientLayer.colors = [PLVLWAskQuestionChatCell actorLabelBackgroundColors:user];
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
                                    NSForegroundColorAttributeName:[PLVLWAskQuestionChatCell nickNameTextColorWithUser:user]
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
+ (NSAttributedString *)contentAttributedStringWithChatModel:(PLVChatModel *)chatModel {
    id message = chatModel.message;
    NSString *content = @"";
    if ([message isKindOfClass:[PLVSpeakMessage class]]) {
        PLVSpeakMessage *speakMessage = (PLVSpeakMessage *)message;
        content = speakMessage.content;
    } else {
        content = (NSString *)message;
    }

    if (!content || ![content isKindOfClass:[NSString class]] || content.length == 0) {
        return nil;
    }

    UIColor *contentColor = [PLVColorUtil colorFromHexString:@"#FFFFFF"];
    if (chatModel.user.userType == PLVRoomUserTypeTeacher && ![PLVFdUtil checkStringUseable:chatModel.user.userId]) {
        // 讲师 问候语
        contentColor = [PLVColorUtil colorFromHexString:@"#FFD16B"];
    }

    NSDictionary *attributeDict = @{
                                    NSFontAttributeName: [UIFont fontWithName:@"PingFangSC-Regular" size:14.0],
                                    NSForegroundColorAttributeName:contentColor
    };
    NSMutableAttributedString *emotionAttrStr = [[PLVEmoticonManager sharedManager] converEmoticonTextToEmotionFormatText:content attributes:attributeDict];
    return [emotionAttrStr copy];
}

// 将UIView转换为UIImage对象
+ (UIImage *)imageFromUIView:(UIView *)view {
    UIImage *image = [PLVImageUtil imageFromUIView:view];
    return image;
}


@end
