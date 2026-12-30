//
//  PLVLWQuoteChatCell.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWQuoteChatCell.h"

// 工具
#import "PLVLWUtils.h"

// UI
#import "PLVPhotoBrowser.h"

// 模块
#import "PLVChatUser.h"
#import "PLVEmoticonManager.h"

// 依赖库
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import <PLVFoundationSDK/PLVFoundationSDK.h>

@interface PLVLWQuoteChatCell ()

@property (nonatomic, strong) UIView *line; /// 引用消息与回复消息分割线
@property (nonatomic, strong) UILabel *quoteContentLabel; /// 被引用的消息文本（如果为图片消息，label不可见）
@property (nonatomic, strong) UIImageView *quoteImageView; /// 被引用的消息图片（如果为文本消息，imageView不可见）
@property (nonatomic, strong) PLVPhotoBrowser *photoBrowser; /// 消息图片Browser

@end

@implementation PLVLWQuoteChatCell

#pragma mark - [ Life Cycle ]

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.line];
        [self.contentView addSubview:self.quoteContentLabel];
        [self.contentView addSubview:self.quoteImageView];
    }
    return self;
}

- (void)layoutSubviews {
    if (!self.model || self.cellWidth == 0) {
        return;
    }

    CGFloat originX = 8.0;
    CGFloat originY = 4.0;

    // 被引用消息文本最多显示2行，故最大高度为44
    CGFloat labelWidth = self.cellWidth - originX * 2;
    NSAttributedString *quoteContentLabelString = self.quoteContentLabel.attributedText;
    CGSize quoteContentLabelSize = [quoteContentLabelString boundingRectWithSize:CGSizeMake(labelWidth, 44) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size;
    self.quoteContentLabel.frame = CGRectMake(originX, originY, quoteContentLabelSize.width, quoteContentLabelSize.height);
    originY += ceil(quoteContentLabelSize.height) + 4;

    if (!self.quoteImageView.hidden) { //  被引用消息图片
        CGSize quoteImageViewSize = [PLVLWQuoteChatCell calculateImageViewSizeWithMessage:self.model.message];
        self.quoteImageView.frame = CGRectMake(originX, originY, quoteImageViewSize.width, quoteImageViewSize.height);
        originY += quoteImageViewSize.height + 4;
    }

    self.line.frame = CGRectMake(originX, originY, 0, 1);
    originY += 1 + 4;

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
    CGFloat textViewHeight = textViewSize.height;
    CGFloat textViewFrameWidth = textViewSize.width + firstLineIndent;
    self.textView.frame = CGRectMake(originX, originY, textViewFrameWidth, textViewHeight);

    self.avatarImageView.frame = CGRectMake(originX, originY + 7, 20, 20);

    originY += textViewHeight + 4;

    self.bubbleView.frame = CGRectMake(0, 0, 0, originY); // 最后再设置气泡宽度

    CGFloat contentWidth = [self actualMaxContentWidth];
    CGRect lineRect = self.line.frame;
    self.line.frame = CGRectMake(lineRect.origin.x, lineRect.origin.y, contentWidth, lineRect.size.height);

    CGRect bubbleRect = self.bubbleView.frame;
    self.bubbleView.frame = CGRectMake(bubbleRect.origin.x, bubbleRect.origin.y, contentWidth + originX * 2, bubbleRect.size.height);
}

#pragma mark - [ Public Methods ]

- (void)updateWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth {
    [super updateWithModel:model cellWidth:cellWidth];

    if (![PLVLWQuoteChatCell isModelValid:model] || cellWidth == 0) {
        self.cellWidth = 0;
        return;
    }

    self.cellWidth = cellWidth;
    self.model = model;

    // 设置 "昵称：文本（如果有的话）"
    NSMutableAttributedString *chatLabelString;
    if (model.attributeString) {
        chatLabelString = model.attributeString;
    } else {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWQuoteChatCell chatLabelAttributedStringWithModel:model]];
    }

    self.textView.attributedText = chatLabelString;

    // 配置头像
    [self configureAvatarWithUser:model.user];

    NSAttributedString *quoteLabelString = [PLVLWQuoteChatCell quoteContentAttributedStringWithMessage:self.model.message];
    self.quoteContentLabel.attributedText = quoteLabelString;

    NSURL *quoteImageURL = [PLVLWQuoteChatCell quoteImageURLWithMessage:self.model.message];
    self.quoteImageView.hidden = !quoteImageURL;
    if (quoteImageURL) {
        UIImage *placeholderImage = [PLVLWUtils imageForWatchResource:@"plv_chatroom_thumbnail_imag"];
        [PLVLWUtils setImageView:self.quoteImageView url:quoteImageURL placeholderImage:placeholderImage options:SDWebImageRetryFailed];
    }
}

+ (CGFloat)cellHeightWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth {
    if (![PLVLWQuoteChatCell isModelValid:model] || cellWidth == 0) {
        return 0;
    }

    CGFloat originX = 8.0;
    CGFloat bubbleHeight = 4.0;
    CGFloat labelWidth = cellWidth - originX * 2;
    CGFloat chatLabelHeight = 0;

    // 内容文本高度
    NSMutableAttributedString *chatLabelString;
    if (model.attributeString) {
        chatLabelString = model.attributeString;
    } else {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWQuoteChatCell chatLabelAttributedStringWithModel:model]];
    }

    if (chatLabelString) {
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
        CGSize textViewSize = [tempTextView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];
        chatLabelHeight = textViewSize.height;
        bubbleHeight += chatLabelHeight;
    }

    NSAttributedString *quoteLabelString = [PLVLWQuoteChatCell quoteContentAttributedStringWithMessage:model.message];
    CGSize quoteContentSize = [quoteLabelString boundingRectWithSize:CGSizeMake(labelWidth, 44) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size;
    CGFloat quoteContentHeight = ceil(quoteContentSize.height);

    CGFloat quoteImageHeight = 0;
    NSURL *quoteImageURL = [PLVLWQuoteChatCell quoteImageURLWithMessage:model.message];
    if (quoteImageURL) {
        CGSize quoteImageViewSize = [PLVLWQuoteChatCell calculateImageViewSizeWithMessage:model.message];
        quoteImageHeight = quoteImageViewSize.height;
    }

    return 4 + chatLabelHeight + 4 + 1 + 4 + quoteContentHeight + (quoteImageURL ? 4 + quoteImageHeight : 0) + 4 + 4; // 气泡底部外间距为4
}

+ (BOOL)isModelValid:(PLVChatModel *)model {
    if (!model || ![model isKindOfClass:[PLVChatModel class]]) {
        return NO;
    }

    PLVChatUser *user = model.user;
    id message = model.message;
    if (!user ||
        ![user isKindOfClass:[PLVChatUser class]] ||
        !message ||
        ![message isKindOfClass:[PLVQuoteMessage class]]) {
        return NO;
    }

    if (model.contentLength != PLVChatMsgContentLength_0To500) {
        return NO;
    }

    return YES;
}

#pragma mark - [ Private Methods ]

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

/// 消息内容多属性文本：头像+头衔+昵称：文本
+ (NSAttributedString *)chatLabelAttributedStringWithModel:(PLVChatModel *)model {
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.firstLineHeadIndent = 24.0; // 首行缩进24个点

    NSAttributedString *actorAttributedString = [PLVLWQuoteChatCell actorAttributedStringWithUser:model.user];
    NSAttributedString *nickNameAttributedString = [PLVLWQuoteChatCell nickNameAttributedStringWithUser:model.user];
    NSAttributedString *contentAttributedString = [PLVLWQuoteChatCell contentAttributedStringWithChatModel:model];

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

/// 获取特殊身份的头衔，无返回空
+ (NSAttributedString * _Nullable)actorAttributedStringWithUser:(PLVChatUser *)user {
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
    gradientLayer.colors = [PLVLWQuoteChatCell actorLabelBackgroundColors:user];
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
+ (NSAttributedString * _Nullable)nickNameAttributedStringWithUser:(PLVChatUser *)user {
    if (!user.userName || ![user.userName isKindOfClass:[NSString class]] || user.userName.length == 0) {
        return nil;
    }

    NSString *content = [NSString stringWithFormat:@"%@：",user.userName];
    NSDictionary *attributeDict = @{
                                    NSFontAttributeName: [UIFont fontWithName:@"PingFangSC-Regular" size:14.0],
                                    NSForegroundColorAttributeName:[PLVLWQuoteChatCell nickNameTextColorWithUser:user]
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
+ (NSAttributedString * _Nullable)contentAttributedStringWithChatModel:(PLVChatModel *)chatModel {
    id message = chatModel.message;
    if (!message ||
        ![message isKindOfClass:[PLVQuoteMessage class]]) {
        return nil;
    }

    PLVQuoteMessage *quoteMessage = (PLVQuoteMessage *)message;
    NSString *content = quoteMessage.content;
    if (!content || ![content isKindOfClass:[NSString class]] || content.length == 0) {
        return nil;
    }

    NSDictionary *attributeDict = @{
                                    NSFontAttributeName: [UIFont fontWithName:@"PingFangSC-Regular" size:14.0],
                                    NSForegroundColorAttributeName:[PLVColorUtil colorFromHexString:@"#FFFFFF"]
    };
    NSMutableAttributedString *emotionAttrStr = [[PLVEmoticonManager sharedManager] converEmoticonTextToEmotionFormatText:content attributes:attributeDict];
    return [emotionAttrStr copy];
}

/// 获取被引用的消息的多属性文本，格式为 “昵称：文本”
+ (NSAttributedString *)quoteContentAttributedStringWithMessage:(PLVQuoteMessage *)message {
    NSString *quoteUserName = message.quoteUserName ?: @"";
    NSString *content = [NSString stringWithFormat:@"%@：%@", quoteUserName, (message.quoteContent ?: @"")];
    NSDictionary *attributeDict = @{
                                    NSFontAttributeName: [UIFont fontWithName:@"PingFangSC-Regular" size:12.0],
                                    NSForegroundColorAttributeName:[PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.6]
    };
    NSAttributedString *string = [[NSAttributedString alloc] initWithString:content attributes:attributeDict];
    return string;
}

/// 获取被引用图片URL
+ (NSURL *)quoteImageURLWithMessage:(PLVQuoteMessage *)message {
    NSString *imageUrl = message.quoteImageUrl;
    if (!imageUrl || ![imageUrl isKindOfClass:[NSString class]] || imageUrl.length == 0) {
        return nil;
    }

    return [NSURL URLWithString:imageUrl];
}

/// 计算被引用消息图片尺寸
+ (CGSize)calculateImageViewSizeWithMessage:(PLVQuoteMessage *)message {
    CGSize quoteImageSize = message.quoteImageSize;
    CGFloat maxLength = 60.0;
    if (quoteImageSize.width == 0 || quoteImageSize.height == 0) {
        return CGSizeMake(maxLength, maxLength);
    }

    if (quoteImageSize.width < quoteImageSize.height) { // 竖图
        CGFloat height = maxLength;
        CGFloat width = maxLength * quoteImageSize.width / quoteImageSize.height;
        return CGSizeMake(width, height);
    } else if (quoteImageSize.width > quoteImageSize.height) { // 横图
        CGFloat width = maxLength;
        CGFloat height = maxLength * quoteImageSize.height / quoteImageSize.width;
        return CGSizeMake(width, height);
    } else {
        return CGSizeMake(maxLength, maxLength);
    }
}

/// 设置完数据模型之后，找到textView、quoteContentLabel、quoteImageView的最大宽度
- (CGFloat)actualMaxContentWidth {
    CGFloat chatLabelWidth = self.textView.frame.size.width;
    CGFloat quoteContentWidth = 0;
    if (!self.quoteContentLabel.hidden) {
        quoteContentWidth = self.quoteContentLabel.frame.size.width;
    }
    CGFloat quoteImageWidth = 0;
    if (!self.quoteImageView.hidden) {
        quoteImageWidth = self.quoteImageView.frame.size.width;
    }

    return MAX(chatLabelWidth, MAX(quoteContentWidth, quoteImageWidth));
}

#pragma mark Getter

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = [UIColor colorWithWhite:1 alpha:0.3];
    }
    return _line;
}

- (UILabel *)quoteContentLabel {
    if (!_quoteContentLabel) {
        _quoteContentLabel = [[UILabel alloc] init];
        _quoteContentLabel.numberOfLines = 2;
    }
    return _quoteContentLabel;
}

- (UIImageView *)quoteImageView {
    if (!_quoteImageView) {
        _quoteImageView = [[UIImageView alloc] init];
        _quoteImageView.userInteractionEnabled = YES;

        self.photoBrowser = [[PLVPhotoBrowser alloc] init];

        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(quoteImageViewTapAction)];
        [_quoteImageView addGestureRecognizer:tapGesture];
    }
    return _quoteImageView;
}

#pragma mark - [ Event ]

#pragma mark Action

- (void)quoteImageViewTapAction {
    [self.photoBrowser scaleImageViewToFullScreen:self.quoteImageView];
}


@end
