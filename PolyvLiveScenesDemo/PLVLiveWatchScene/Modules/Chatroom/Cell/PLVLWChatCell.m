//
//  PLVLWChatCell.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWChatCell.h"

// 工具
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"

// UI
#import "PLVPhotoBrowser.h"

// 模块
#import "PLVChatUser.h"
#import "PLVEmoticonManager.h"

// 依赖库
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import <PLVFoundationSDK/PLVFoundationSDK.h>
#import <SDWebImage/SDWebImageDownloader.h>

static NSString *kRedpackMessageTapKey = @"redpackTap";

@interface PLVLWChatCell ()

/// UI
@property (nonatomic, strong) UIImageView *chatImageView;
@property (nonatomic, strong) PLVPhotoBrowser *photoBrowser;
@property (nonatomic, strong) UIImageView *fileImageView;
@property (nonatomic, strong) UIView *tapGestureView;
@property (nonatomic, strong) UIImageView *rewardImageView;
@property (nonatomic, strong) UIView *redpackCardView;
@property (nonatomic, strong) CAGradientLayer *redpackGradientLayer;
@property (nonatomic, strong) UIImageView *redpackIconImageView;
@property (nonatomic, strong) UILabel *redpackBlessingLabel;
@property (nonatomic, strong) UILabel *redpackTypeLabel;
@property (nonatomic, strong) UIButton *redpackActionButton;
@property (nonatomic, strong) UIView *redpackSoldOutView;
@property (nonatomic, strong) CAShapeLayer *redpackSoldOutOuterCircleLayer;
@property (nonatomic, strong) CAShapeLayer *redpackSoldOutInnerCircleLayer;
@property (nonatomic, strong) CAShapeLayer *redpackSoldOutDotsLayer;
@property (nonatomic, strong) UIImageView *redpackStateImageView;
@property (nonatomic, strong) UILabel *redpackSoldOutLabel;

/// 数据
@property (nonatomic, assign) NSRange tapRange;

@end

@implementation PLVLWChatCell

static const BOOL kPLVLWChatCellShowRewardArrow = NO;

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.chatImageView];
        [self.contentView addSubview:self.fileImageView];
        [self.contentView addSubview:self.rewardImageView];
        [self.contentView addSubview:self.redpackCardView];
        [self.contentView addSubview:self.tapGestureView];

        UITapGestureRecognizer *labTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(chatLabelTapAction:)];
        self.textView.userInteractionEnabled = YES;
        [self.textView addGestureRecognizer:labTapGesture];
    }
    return self;
}

- (void)layoutSubviews {
    if (!self.model || self.cellWidth == 0) {
        return;
    }

    CGFloat originX = 8.0;
    CGFloat originY = 4.0;
    CGFloat bubbleWidth = 0;

    if ([self.model.message isKindOfClass:[PLVFileMessage class]]) { // 文件消息布局
        CGFloat fileImageWidth = 32;
        CGFloat fileImageHeight = 38;
        CGFloat labelWidth = self.cellWidth - fileImageWidth - originX * 3;
        CGSize textViewSize = [self.textView sizeThatFits:CGSizeMake(labelWidth, MAXFLOAT)];
        CGFloat fileImageOriginX = originX * 2 + textViewSize.width;
        CGFloat textViewHeight = textViewSize.height;
        if (textViewSize.height < fileImageHeight) {
            self.textView.frame = CGRectMake(originX, (fileImageHeight - textViewHeight) / 2 + originY * 2, textViewSize.width, textViewHeight);
            self.fileImageView.frame = CGRectMake(fileImageOriginX, originY * 2, fileImageWidth, fileImageHeight);
        } else {
            self.textView.frame = CGRectMake(originX, originY, textViewSize.width, textViewHeight);
            self.fileImageView.frame = CGRectMake(fileImageOriginX,  (textViewHeight - fileImageHeight) / 2 + originY , fileImageWidth, fileImageHeight);
        }

        originY += MAX(textViewSize.height, fileImageHeight) + 12;
        bubbleWidth = MIN(textViewSize.width + fileImageWidth + originX * 3, self.cellWidth);

        self.tapGestureView.frame = CGRectMake(0, 0, bubbleWidth, originY);
    } else if ([self.model.message isKindOfClass:[PLVImageMessage class]]) { // 图片消息布局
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
        CGFloat textViewHeight = textViewSize.height;
        CGFloat textViewFrameWidth = textViewSize.width + firstLineIndent;
        self.textView.frame = CGRectMake(originX, originY, textViewFrameWidth, textViewHeight);
        PLVImageMessage *imageMessage = (PLVImageMessage *)self.model.message;
        CGSize imageViewSize = [PLVLWChatCell calculateImageViewSizeWithImageSize:imageMessage.imageSize];
        originY += textViewHeight + 4;
        self.chatImageView.frame = CGRectMake(originX, originY, imageViewSize.width, imageViewSize.height);
        originY += imageViewSize.height + 4;
        bubbleWidth = MAX(MIN(self.cellWidth, textViewFrameWidth + originX * 2), imageViewSize.width + originX * 2);
    } else if ([self.model.message isKindOfClass:[PLVImageEmotionMessage class]]) { // 图片表情消息布局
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
        CGFloat textViewHeight = textViewSize.height;
        CGFloat textViewFrameWidth = textViewSize.width + firstLineIndent;
        self.textView.frame = CGRectMake(originX, originY, textViewFrameWidth, textViewHeight);
        PLVImageEmotionMessage *imageMessage = (PLVImageEmotionMessage *)self.model.message;
        CGSize imageViewSize = [PLVLWChatCell calculateImageViewSizeWithImageSize:imageMessage.imageSize];
        originY += textViewHeight + 4;
        self.chatImageView.frame = CGRectMake(originX, originY, imageViewSize.width, imageViewSize.height);
        originY += imageViewSize.height + 4;
        bubbleWidth = MAX(MIN(self.cellWidth, textViewFrameWidth + originX * 2), imageViewSize.width + originX * 2);
    } else if ([self.model.message isKindOfClass:[PLVRedpackMessage class]]) { // 红包消息布局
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

        originY += textViewSize.height + 4;
        CGFloat cardWidth = 204.0;
        CGFloat cardHeight = 50.0;
        self.redpackCardView.frame = CGRectMake(originX, originY, cardWidth, cardHeight);
        self.redpackGradientLayer.frame = self.redpackCardView.bounds;

        self.redpackIconImageView.frame = CGRectMake(4.0, 7.0, 36.0, 36.0);
        CGFloat labelOriginX = CGRectGetMaxX(self.redpackIconImageView.frame) + 4.0;
        self.redpackBlessingLabel.frame = CGRectMake(labelOriginX, 7.0, 106.0, 17.0);
        self.redpackTypeLabel.frame = CGRectMake(labelOriginX, CGRectGetMaxY(self.redpackBlessingLabel.frame) + 2.0, 106.0, 17.0);

        CGFloat rightAreaOriginX = cardWidth - 52.0;
        self.redpackSoldOutView.frame = CGRectMake(rightAreaOriginX, 0, 52.0, cardHeight);
        [self updateRedpackSoldOutViewStyle];

        CGSize actionTitleSize = [self.redpackActionButton.titleLabel sizeThatFits:CGSizeMake(CGFLOAT_MAX, 17.0)];
        CGFloat actionWidth = MIN(52.0, MAX(34.0, ceil(actionTitleSize.width) + 12.0));
        CGFloat actionHeight = 17.0;
        self.redpackActionButton.frame = CGRectMake(rightAreaOriginX + (52.0 - actionWidth) * 0.5,
                                                    (cardHeight - actionHeight) * 0.5,
                                                    actionWidth,
                                                    actionHeight);

        originY += cardHeight + 4;
        bubbleWidth = MAX(MIN(textViewFrameWidth + originX * 2, self.cellWidth), cardWidth + originX * 2);
        self.tapGestureView.frame = CGRectMake(0, 0, bubbleWidth, originY);
    } else if ([self.model.message isKindOfClass:[PLVRewardMessage class]]) { // 打赏消息布局
        CGFloat rewardImageWidth = kPLVLWChatCellShowRewardArrow ? 12 : 0;
        CGFloat rewardImageSpacing = kPLVLWChatCellShowRewardArrow ? 4 : 0;
        CGFloat labelWidth = self.cellWidth - rewardImageWidth - rewardImageSpacing - originX * 2;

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
        self.rewardImageView.hidden = !kPLVLWChatCellShowRewardArrow;
        if (kPLVLWChatCellShowRewardArrow) {
            self.rewardImageView.frame = CGRectMake(CGRectGetMaxX(self.textView.frame) + rewardImageSpacing, originY, rewardImageWidth, textViewSize.height);
        } else {
            self.rewardImageView.frame = CGRectZero;
        }

        originY += textViewSize.height + 4;
        bubbleWidth = MIN(textViewFrameWidth + rewardImageWidth + rewardImageSpacing + originX * 2, self.cellWidth);
        self.tapGestureView.frame = CGRectMake(0, 0, bubbleWidth, originY);
    } else { // 其他消息布局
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

        // 修复：sizeThatFits 需要考虑首行缩进
        // 第一行的实际可用宽度 = labelWidth - firstLineIndent
        // 因为首行缩进会占用空间，所以可用宽度要减去缩进值
        CGFloat availableWidth = labelWidth - firstLineIndent;
        CGSize textViewSize = [self.textView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];

        CGFloat textViewFrameWidth = textViewSize.width + firstLineIndent;
        self.textView.frame = CGRectMake(originX, originY, textViewFrameWidth, textViewSize.height);

        originY += textViewSize.height + 4;
        bubbleWidth = MIN(textViewFrameWidth + originX * 2, self.cellWidth);
    }

    self.avatarImageView.frame = CGRectMake(originX, 11, 20, 20);
    self.bubbleView.frame = CGRectMake(0, 0, bubbleWidth, originY);
}

#pragma mark - [ Public Methods ]

- (void)updateWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth viewerId:(nonnull NSString *)viewerId {
    [super updateWithModel:model cellWidth:cellWidth];

    if (![PLVLWChatCell isModelValid:model] || cellWidth == 0) {
        self.cellWidth = 0;
        self.chatImageView.hidden = YES;
        self.textView.text = @"";
        self.tapGestureView.hidden = YES;
        self.fileImageView.hidden = YES;
        self.redpackCardView.hidden = YES;
        return;
    }

    self.cellWidth = cellWidth;
    self.model = model;

    // 设置聊天图片，如果是图片消息的话
    NSURL *imageURL = [PLVLWChatCell chatImageURLWithMessage:model.message];
    self.chatImageView.hidden = !imageURL;
    if (imageURL) {
        UIImage *placeholderImage = [PLVLWUtils imageForWatchResource:@"plv_chatroom_thumbnail_imag"];
        [PLVLWUtils setImageView:self.chatImageView url:imageURL placeholderImage:placeholderImage options:SDWebImageRetryFailed];
    }

    UIImage *fileImage = [PLVLWChatCell fileImageWithMessage:model.message];
    self.fileImageView.hidden = !fileImage;
    if (fileImage) {
        [self.fileImageView setImage:fileImage];
    }

    NSMutableAttributedString *chatLabelString;
    if (model.attributeString) {
        chatLabelString = model.attributeString;
    } else {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWChatCell chatLabelAttributedStringWithModel:model viewerId:viewerId]];
        chatLabelString = model.attributeString;
    }

    BOOL isRewardMessage = model.message && [model.message isKindOfClass:[PLVRewardMessage class]];
    BOOL isRedpackMessage = model.message && [model.message isKindOfClass:[PLVRedpackMessage class]];
    self.textView.attributedText = isRewardMessage ? [self realRewardContentAttributedStringWithChatModel:model viewerId:viewerId] : chatLabelString;
    if (isRedpackMessage) {
        [self updateRedpackCardWithChatModel:model];
    }

    [self configureAvatarWithUser:model.user];
    self.avatarImageView.frame = CGRectMake(8, 11, 20, 20);
    self.rewardImageView.hidden = !isRewardMessage || !kPLVLWChatCellShowRewardArrow;
    self.redpackCardView.hidden = !isRedpackMessage;
    self.tapGestureView.hidden = !fileImage && !isRewardMessage;
}

+ (CGFloat)cellHeightWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth viewerId:(nonnull NSString *)viewerId{
    if (![PLVLWChatCell isModelValid:model] || cellWidth == 0) {
        return 0;
    }

    CGFloat originX = 8.0;
    CGFloat bubbleHeight = 4.0;

    // 内容文本高度
    NSMutableAttributedString *textViewString;
    if (!model.attributeString) {
        model.attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[PLVLWChatCell chatLabelAttributedStringWithModel:model viewerId:viewerId]];
    }
    textViewString = model.attributeString;

    CGSize textViewSize = CGSizeZero;
    if (textViewString) {
        PLVChatTextView *tempTextView = [[PLVChatTextView alloc] init];
        tempTextView.attributedText = textViewString;
        BOOL isFileMessage = model.message && [model.message isKindOfClass:[PLVFileMessage class]];
        BOOL isRedpackMessage = model.message && [model.message isKindOfClass:[PLVRedpackMessage class]];
        BOOL isRewardMessage = model.message && [model.message isKindOfClass:[PLVRewardMessage class]];
        if (isFileMessage) {
            CGFloat fileImageWidth = 32;
            CGFloat fileImageHeight = 38;
            CGFloat labelWidth = cellWidth - fileImageWidth - originX * 3;
            textViewSize = [tempTextView sizeThatFits:CGSizeMake(labelWidth, MAXFLOAT)];
            bubbleHeight += MAX(textViewSize.height, fileImageHeight) + 12;
        } else if (isRedpackMessage) {
            CGFloat labelWidth = cellWidth - originX * 2;
            textViewSize = [tempTextView sizeThatFits:CGSizeMake(labelWidth, MAXFLOAT)];
            bubbleHeight += textViewSize.height + 4;
            bubbleHeight += 50.0 + 16.0;
        } else if (isRewardMessage) {
            CGFloat rewardImageWidth = kPLVLWChatCellShowRewardArrow ? 12 : 0;
            CGFloat rewardImageSpacing = kPLVLWChatCellShowRewardArrow ? 4 : 0;
            CGFloat labelWidth = cellWidth - rewardImageWidth - rewardImageSpacing - originX * 2;
            CGFloat firstLineIndent = 0.0;
            if (textViewString && textViewString.length > 0) {
                NSRange effectiveRange;
                NSParagraphStyle *paragraphStyle = [textViewString attribute:NSParagraphStyleAttributeName atIndex:0 effectiveRange:&effectiveRange];
                if ([paragraphStyle isKindOfClass:[NSMutableParagraphStyle class]]) {
                    NSMutableParagraphStyle *mutableStyle = (NSMutableParagraphStyle *)paragraphStyle;
                    firstLineIndent = mutableStyle.firstLineHeadIndent;
                }
            }
            CGFloat availableWidth = labelWidth - firstLineIndent;
            textViewSize = [tempTextView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];
            bubbleHeight += textViewSize.height + 4;
        } else {
            CGFloat labelWidth = cellWidth - originX * 2;
            CGFloat firstLineIndent = 0.0;
            if (textViewString && textViewString.length > 0) {
                NSRange effectiveRange;
                NSParagraphStyle *paragraphStyle = [textViewString attribute:NSParagraphStyleAttributeName atIndex:0 effectiveRange:&effectiveRange];
                if ([paragraphStyle isKindOfClass:[NSMutableParagraphStyle class]]) {
                    NSMutableParagraphStyle *mutableStyle = (NSMutableParagraphStyle *)paragraphStyle;
                    firstLineIndent = mutableStyle.firstLineHeadIndent;
                }
            }
            CGFloat availableWidth = labelWidth - firstLineIndent;
            textViewSize = [tempTextView sizeThatFits:CGSizeMake(availableWidth, MAXFLOAT)];
            bubbleHeight += textViewSize.height + 4;
        }
    }

    // 聊天图片高度
    CGSize imageViewSize = CGSizeZero;
    if ([model.message isKindOfClass:[PLVImageMessage class]]) {
        PLVImageMessage *imageMessage = (PLVImageMessage *)model.message;
        imageViewSize = [PLVLWChatCell calculateImageViewSizeWithImageSize:imageMessage.imageSize];
        bubbleHeight += imageViewSize.height + 16;
    }

    if ([model.message isKindOfClass:[PLVImageEmotionMessage class]]) {
        imageViewSize = [PLVLWChatCell calculateImageViewSizeWithImageSize:CGSizeMake(60.0, 60.0)];
        bubbleHeight += imageViewSize.height + 16;
    }

    return bubbleHeight + 4;
}

+ (BOOL)isModelValid:(PLVChatModel *)model {
    if (!model || ![model isKindOfClass:[PLVChatModel class]]) {
        return NO;
    }

    PLVChatUser *user = model.user;
    id message = model.message;
    if (!user || ![user isKindOfClass:[PLVChatUser class]] || !message ||
        (![message isKindOfClass:[PLVSpeakMessage class]] &&
         ![message isKindOfClass:[PLVImageMessage class]] &&
         ![message isKindOfClass:[PLVImageEmotionMessage class]] &&
         ![message isKindOfClass:[PLVCustomMessage class]] &&
         ![message isKindOfClass:[PLVFileMessage class]] &&
         ![message isKindOfClass:[PLVRedpackMessage class]] &&
         ![message isKindOfClass:[PLVRewardMessage class]])) {
        return NO;
    }

    if (message &&
        [message isKindOfClass:[PLVSpeakMessage class]] &&
        model.contentLength != PLVChatMsgContentLength_0To500) {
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

+ (NSAttributedString *)chatLabelAttributedStringWithModel:(PLVChatModel *)model viewerId:(NSString *)viewerId{
    if ([model.message isKindOfClass:[PLVCustomMessage class]]) { // 自定义消息
        NSAttributedString *contentAttributedString = [PLVLWChatCell customMessageContentAttributedStringWithChatModel:model viewerId:viewerId];
        return [contentAttributedString copy];
    } else if ([model.message isKindOfClass:[PLVRedpackMessage class]]) { // 红包消息
        NSAttributedString *contentAttributedString = [PLVLWChatCell redpackHeaderAttributedStringWithChatModel:model];
        return [contentAttributedString copy];
    } else if ([model.message isKindOfClass:[PLVRewardMessage class]]) { // 打赏消息
        NSAttributedString *contentAttributedString = [PLVLWChatCell rewardContentAttributedStringWithChatModel:model viewerId:viewerId];
        return [contentAttributedString copy];
    } else {
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.firstLineHeadIndent = 24.0;

        NSAttributedString *actorAttributedString = [PLVLWChatCell actorAttributedStringWithUser:model.user];
        NSAttributedString *nickNameAttributedString = [PLVLWChatCell nickNameAttributedStringWithUser:model.user];
        NSAttributedString *contentAttributedString = [PLVLWChatCell contentAttributedStringWithChatModel:model];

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

        [mutableAttributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, mutableAttributedString.length)];
        return [mutableAttributedString copy];
    }
}

/// 红包消息头部（仅显示头衔和昵称）
+ (NSAttributedString *)redpackHeaderAttributedStringWithChatModel:(PLVChatModel *)chatModel {
    if (!chatModel || ![chatModel isKindOfClass:[PLVChatModel class]]) {
        return nil;
    }
    NSMutableAttributedString *mutableAttributedString = [[NSMutableAttributedString alloc] init];
    NSAttributedString *actorAttributedString = [PLVLWChatCell actorAttributedStringWithUser:chatModel.user];
    NSAttributedString *nickNameAttributedString = [PLVLWChatCell nickNameAttributedStringWithUser:chatModel.user];
    if (actorAttributedString) {
        [mutableAttributedString appendAttributedString:actorAttributedString];
    }
    if (nickNameAttributedString) {
        [mutableAttributedString appendAttributedString:nickNameAttributedString];
    }

    // 红包 header 需要给头像留出左侧空隙，避免头衔/昵称被头像遮挡
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.firstLineHeadIndent = 24.0;
    if (mutableAttributedString.length > 0) {
        [mutableAttributedString addAttribute:NSParagraphStyleAttributeName
                                        value:paragraphStyle
                                        range:NSMakeRange(0, mutableAttributedString.length)];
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
    gradientLayer.colors = [PLVLWChatCell actorLabelBackgroundColors:user];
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
                                    NSForegroundColorAttributeName:[PLVLWChatCell nickNameTextColorWithUser:user]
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
    if (![message isKindOfClass:[PLVSpeakMessage class]] &&
        ![message isKindOfClass:[PLVFileMessage class]]) {
        return nil;
    }

    NSString *content = @"";
    if ([message isKindOfClass:[PLVSpeakMessage class]]) {
        PLVSpeakMessage *speakMessage = (PLVSpeakMessage *)message;
        content = speakMessage.content;
    } else if ([message isKindOfClass:[PLVFileMessage class]]) {
        PLVFileMessage *fileMessage = (PLVFileMessage *)message;
        content = fileMessage.name;
    }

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

/// 自定义消息文本
+ (NSAttributedString *)customMessageContentAttributedStringWithChatModel:(PLVChatModel *)chatModel viewerId:(NSString *)viewerId{
    id message = chatModel.message;
    if (![message isKindOfClass:[PLVCustomMessage class]]) {
        return nil;
    }

    PLVCustomMessage *customMessage = (PLVCustomMessage *)message;
    UIFont *font = [UIFont fontWithName:@"PingFangSC-Regular" size:14.0];
    NSDictionary *contentAttDict = @{NSFontAttributeName: font,
                                     NSForegroundColorAttributeName:[UIColor whiteColor]};
    NSDictionary *dataDic = customMessage.data;

    // 礼物内容(昵称 + 礼物名称)
    NSString *tip = customMessage.tip;
    tip = [PLVFdUtil checkStringUseable:tip] ? tip : @"";
    PLVChatUser *user = chatModel.user;
    if ([user.userId isEqualToString:viewerId]) { // 自己的赠送记录
        NSString *giftName = PLV_SafeStringForDictKey(dataDic, @"giftName");
        giftName = [PLVFdUtil checkStringUseable:giftName] ? giftName : @"";
        tip = [NSString stringWithFormat:PLVLocalizedString(@"%@(我) 赠送了 %@"), user.userName, giftName];
    }
    NSMutableAttributedString *conentString = [[NSMutableAttributedString alloc] initWithString:tip attributes:contentAttDict];

    // 礼物图片
    NSString *giftType = PLV_SafeStringForDictKey(dataDic, @"giftType");
    giftType = [PLVFdUtil checkStringUseable:giftType] ? giftType : @"";
    NSString *giftImageStr = [NSString stringWithFormat:@"plv_gift_icon_%@",giftType];
    NSTextAttachment *attachment = [[NSTextAttachment alloc] init];
    attachment.image = [PLVLWUtils imageForWatchResource:giftImageStr];
    attachment.bounds = CGRectMake(0, font.descender, font.lineHeight, font.lineHeight);
    NSAttributedString *emoticonAttrStr = [NSAttributedString attributedStringWithAttachment:attachment];

    // 礼物内容 + 图片
    [conentString appendAttributedString:emoticonAttrStr];

    return [[[PLVEmoticonManager sharedManager] converEmoticonTextToEmotionFormatText:conentString font:font] copy];
}

/// 获取红包消息文本
+ (NSAttributedString *)redpackContentAttributedStringWithChatModel:(PLVChatModel *)chatModel {
    id message = chatModel.message;
    if (![message isKindOfClass:[PLVRedpackMessage class]]) {
        return nil;
    }

    PLVRedpackMessage *redpackMessage = (PLVRedpackMessage *)message;

    // 红包icon
    UIImage *image = [PLVLWUtils imageForWatchResource:@"plvlw_chatroom_redpack_icon"];
    NSTextAttachment *attachment = [[NSTextAttachment alloc] init];
    attachment.image = image;
    attachment.bounds = CGRectMake(0, -2, 20, 20);

    // 白色文本
    NSString *redpackTypeString = @"";
    if (redpackMessage.type == PLVRedpackMessageTypeAliPassword) {
        redpackTypeString = PLVLocalizedString(@"支付宝口令");
    }
    NSString *contentString = [NSString stringWithFormat:PLVLocalizedString(@" %@ 发了一个%@红包，"), chatModel.user.userName, redpackTypeString];
    NSDictionary *attributeDict = @{NSFontAttributeName:[UIFont fontWithName:@"PingFangSC-Regular" size:14],
                                    NSForegroundColorAttributeName:[UIColor whiteColor],
                                    NSBaselineOffsetAttributeName:@(4.0)};
    NSAttributedString *string = [[NSAttributedString alloc] initWithString:contentString attributes:attributeDict];

    // 红色文本
    NSDictionary *redAttributeDict = @{NSFontAttributeName:[UIFont fontWithName:@"PingFangSC-Regular" size:14],
                                       kRedpackMessageTapKey:@(1),
                                       NSForegroundColorAttributeName:[PLVColorUtil colorFromHexString:@"#FF5959"],
                                       NSBaselineOffsetAttributeName:@(4.0)};
    NSAttributedString *redString = [[NSAttributedString alloc] initWithString:PLVLocalizedString(@"点击领取") attributes:redAttributeDict];

    NSMutableAttributedString *muString = [[NSMutableAttributedString alloc] init];
    [muString appendAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
    [muString appendAttributedString:string];
    [muString appendAttributedString:redString];
    return [muString copy];
}

/// 获取打赏消息文本
+ (NSAttributedString *)rewardContentAttributedStringWithChatModel:(PLVChatModel *)chatModel viewerId:(NSString *)viewerId {
    id message = chatModel.message;
    if (![message isKindOfClass:[PLVRewardMessage class]]) {
        return nil;
    }

    PLVRewardMessage *rewardMessage = (PLVRewardMessage *)message;
    PLVChatUser *user = chatModel.user;

    UIFont *font = [UIFont fontWithName:@"PingFangSC-Regular" size:14.0];
    UIColor *textColor = [UIColor whiteColor];
    NSDictionary *textAttDict = @{NSFontAttributeName:font,
                                     NSForegroundColorAttributeName:textColor};

    // 用户名处理
    NSString *userName = user.userName ?: @"";
    if (user.userId && viewerId && [user.userId isEqualToString:viewerId]) {
        userName = [NSString stringWithFormat:@"%@(我)", userName];
    }

    // 用户名文本
    NSString *nickNameText = [NSString stringWithFormat:@"%@ 赠送", userName];
    NSAttributedString *nickNameString = [[NSAttributedString alloc] initWithString:nickNameText attributes:textAttDict];

    // 礼物数量
    NSString *rewardNum = @"";
    if (rewardMessage.goodNum && rewardMessage.goodNum.intValue > 1) {
        rewardNum = [NSString stringWithFormat:@"x%@", rewardMessage.goodNum];
    }
    NSAttributedString *numString = [[NSAttributedString alloc] initWithString:rewardNum attributes:textAttDict];

    // 礼物图片附件
    NSTextAttachment *attachment = [[NSTextAttachment alloc] init];
    attachment.bounds = CGRectMake(0, -8, 24, 24);
    NSAttributedString *imageAttributeString = [NSAttributedString attributedStringWithAttachment:attachment];
    attachment.image = rewardMessage.image;

    // 组合所有文本
    NSMutableAttributedString *contentString = [[NSMutableAttributedString alloc] init];
    [contentString appendAttributedString:nickNameString];
    [contentString appendAttributedString:imageAttributeString];
    [contentString appendAttributedString:numString];

    // 添加首行缩进，为头像留出空间（24px = 20px头像 + 4px间距）
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.firstLineHeadIndent = 24.0;
    [contentString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, contentString.length)];

    return [contentString copy];
}

/// 计算图片消息图片显示宽高
+ (CGSize)calculateImageViewSizeWithImageSize:(CGSize)size {
    CGFloat maxLength = 120.0;
    if (size.width < size.height) { // 竖图
        CGFloat height = maxLength;
        CGFloat width = maxLength * size.width / size.height;
        return CGSizeMake(width, height);
    } else if (size.width > size.height) { // 横图
        CGFloat width = maxLength;
        CGFloat height = maxLength * size.height / size.width;
        return CGSizeMake(width, height);
    } else {
        return CGSizeMake(maxLength, maxLength);
    }
}

/// 获取聊天图片URL
+ (NSURL *)chatImageURLWithMessage:(id)message {
    if ([message isKindOfClass:[PLVImageMessage class]]) {
        PLVImageMessage *imageMessage = (PLVImageMessage *)message;
        NSString *imageUrl = imageMessage.imageUrl;
        if (!imageUrl || ![imageUrl isKindOfClass:[NSString class]] || imageUrl.length == 0) {
            return nil;
        }

        return [NSURL URLWithString:imageUrl];
    }
    if ([message isKindOfClass:[PLVImageEmotionMessage class]]) {
        PLVImageEmotionMessage *imageMessage = (PLVImageEmotionMessage *)message;
        NSString *imageUrl = imageMessage.imageUrl;
        if (!imageUrl || ![imageUrl isKindOfClass:[NSString class]] || imageUrl.length == 0) {
            return nil;
        }

        return [NSURL URLWithString:imageUrl];
    }
    return nil;
}

/// 获取文件类型图标
+ (UIImage *)fileImageWithMessage:(id)message {
    if ([message isKindOfClass:[PLVFileMessage class]]) {
        PLVFileMessage *fileMessage = (PLVFileMessage *)message;
        NSString *fileUrl = fileMessage.url;

        if (![PLVFdUtil checkStringUseable:fileUrl]) {
            return nil;
        }

        NSString *fileType = [[[fileUrl pathExtension] lowercaseString] substringToIndex:3];
        NSString *fileImageString = [NSString stringWithFormat:@"plvlw_chatroom_file_%@_icon",fileType];

        return [PLVLWUtils imageForWatchResource:fileImageString];
    }
    return nil;
}

// 将UIView转换为UIImage对象
+ (UIImage *)imageFromUIView:(UIView *)view {
    UIImage *image = [PLVImageUtil imageFromUIView:view];
    return image;
}

/// 获取打赏消息文本
- (NSAttributedString *)realRewardContentAttributedStringWithChatModel:(PLVChatModel *)chatModel viewerId:(NSString *)viewerId {
    id message = chatModel.message;
    if (![message isKindOfClass:[PLVRewardMessage class]]) {
        return nil;
    }

    PLVRewardMessage *rewardMessage = (PLVRewardMessage *)message;
    PLVChatUser *user = chatModel.user;

    UIFont *font = [UIFont fontWithName:@"PingFangSC-Regular" size:14.0];
    UIColor *textColor = [UIColor whiteColor];
    NSDictionary *textAttDict = @{NSFontAttributeName:font,
                                     NSForegroundColorAttributeName:textColor};

    // 用户名处理
    NSString *userName = user.userName ?: @"";
    if (user.userId && viewerId && [user.userId isEqualToString:viewerId]) {
        userName = [NSString stringWithFormat:@"%@(我)", userName];
    }

    // 用户名文本
    NSString *nickNameText = [NSString stringWithFormat:@"%@ 赠送", userName];
    NSAttributedString *nickNameString = [[NSAttributedString alloc] initWithString:nickNameText attributes:textAttDict];

    // 礼物数量
    NSString *rewardNum = @"";
    if (rewardMessage.goodNum && rewardMessage.goodNum.intValue > 1) {
        rewardNum = [NSString stringWithFormat:@"x%@", rewardMessage.goodNum];
    }
    NSAttributedString *numString = [[NSAttributedString alloc] initWithString:rewardNum attributes:textAttDict];

    // 礼物图片附件
    NSTextAttachment *attachment = [[NSTextAttachment alloc] init];
    attachment.bounds = CGRectMake(0, -8, 24, 24);
    NSAttributedString *imageAttributeString = [NSAttributedString attributedStringWithAttachment:attachment];
    // 设置图片
    if (!rewardMessage.image) {
        // 如果有网络图片URL，异步下载
        if ([PLVFdUtil checkStringUseable:rewardMessage.gimg]) {
            NSURL *imageURL = [NSURL URLWithString:rewardMessage.gimg];
            if (imageURL) {
                [[SDWebImageDownloader sharedDownloader] downloadImageWithURL:imageURL options:SDWebImageDownloaderUseNSURLCache progress:nil completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
                    if (image && finished) {
                        rewardMessage.image = image;
                        attachment.image = image;
                        __weak typeof(self) weakSelf = self;
                        dispatch_async(dispatch_get_main_queue(), ^{
                            __strong typeof(weakSelf) strongSelf = weakSelf;
                            if (!strongSelf) {
                                return;
                            }
                            if (strongSelf.model.message != rewardMessage) {
                                return;
                            }
                            strongSelf.textView.attributedText = [strongSelf realRewardContentAttributedStringWithChatModel:strongSelf.model viewerId:viewerId];
                            [strongSelf setNeedsLayout];
                        });
                    }
                }];
            }
        }
    } else {
        attachment.image = rewardMessage.image;
    }


    // 组合所有文本
    NSMutableAttributedString *contentString = [[NSMutableAttributedString alloc] init];
    [contentString appendAttributedString:nickNameString];
    [contentString appendAttributedString:imageAttributeString];
    [contentString appendAttributedString:numString];

    // 添加首行缩进，为头像留出空间（24px = 20px头像 + 4px间距）
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.firstLineHeadIndent = 24.0;
    [contentString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, contentString.length)];

    return [contentString copy];
}

#pragma mark Getter

- (UIImageView *)chatImageView {
    if (!_chatImageView) {
        _chatImageView = [[UIImageView alloc] init];
        _chatImageView.layer.masksToBounds = YES;
        _chatImageView.layer.cornerRadius = 4.0;
        _chatImageView.userInteractionEnabled = YES;
        _chatImageView.contentMode = UIViewContentModeScaleAspectFill;
        _chatImageView.hidden = YES;

        self.photoBrowser = [[PLVPhotoBrowser alloc] init];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(chatImageViewTapAction)];
        [_chatImageView addGestureRecognizer:tapGesture];
    }
    return _chatImageView;
}

- (UIImageView *)fileImageView {
    if (!_fileImageView) {
        _fileImageView = [[UIImageView alloc] init];
        _fileImageView.layer.masksToBounds = YES;
        _fileImageView.userInteractionEnabled = NO;
        _fileImageView.hidden = YES;
        _fileImageView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _fileImageView;
}

- (UIView *)tapGestureView {
    if (!_tapGestureView) {
        _tapGestureView = [[UIView alloc] init];
        _tapGestureView.backgroundColor = [UIColor clearColor];
        _tapGestureView.userInteractionEnabled = YES;
        _tapGestureView.hidden = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapGestureViewAction)];
        [_tapGestureView addGestureRecognizer:tap];
    }
    return _tapGestureView;
}

- (UIImageView *)rewardImageView {
    if (!_rewardImageView) {
        _rewardImageView = [[UIImageView alloc] init];
        _rewardImageView.layer.masksToBounds = YES;
        _rewardImageView.userInteractionEnabled = NO;
        _rewardImageView.hidden = YES;
        _rewardImageView.contentMode = UIViewContentModeScaleAspectFit;
        _rewardImageView.image = [PLVLWUtils imageForWatchResource:@"plvlw_right_arrow_btn"];
    }
    return _rewardImageView;
}

- (UIView *)redpackCardView {
    if (!_redpackCardView) {
        _redpackCardView = [[UIView alloc] init];
        _redpackCardView.layer.cornerRadius = 8.0;
        _redpackCardView.layer.masksToBounds = YES;
        _redpackCardView.hidden = YES;
        _redpackCardView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(redpackCardTapAction)];
        [_redpackCardView addGestureRecognizer:tapGesture];
        [_redpackCardView.layer insertSublayer:self.redpackGradientLayer atIndex:0];
        [_redpackCardView addSubview:self.redpackIconImageView];
        [_redpackCardView addSubview:self.redpackBlessingLabel];
        [_redpackCardView addSubview:self.redpackTypeLabel];
        [_redpackCardView addSubview:self.redpackActionButton];
        [_redpackCardView addSubview:self.redpackSoldOutView];
    }
    return _redpackCardView;
}

- (CAGradientLayer *)redpackGradientLayer {
    if (!_redpackGradientLayer) {
        _redpackGradientLayer = [CAGradientLayer layer];
        _redpackGradientLayer.colors = @[
            (id)[PLVColorUtil colorFromHexString:@"#FFAA5F"].CGColor,
            (id)[PLVColorUtil colorFromHexString:@"#FF5B59"].CGColor
        ];
        _redpackGradientLayer.startPoint = CGPointMake(0, 0.5);
        _redpackGradientLayer.endPoint = CGPointMake(1, 0.5);
    }
    return _redpackGradientLayer;
}

- (UIImageView *)redpackIconImageView {
    if (!_redpackIconImageView) {
        _redpackIconImageView = [[UIImageView alloc] init];
        _redpackIconImageView.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _redpackIconImageView;
}

- (UILabel *)redpackBlessingLabel {
    if (!_redpackBlessingLabel) {
        _redpackBlessingLabel = [[UILabel alloc] init];
        _redpackBlessingLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _redpackBlessingLabel.textColor = [PLVColorUtil colorFromHexString:@"#FFFFFF"];
        _redpackBlessingLabel.numberOfLines = 1;
        _redpackBlessingLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _redpackBlessingLabel;
}

- (UILabel *)redpackTypeLabel {
    if (!_redpackTypeLabel) {
        _redpackTypeLabel = [[UILabel alloc] init];
        _redpackTypeLabel.font = [UIFont fontWithName:@"PingFangSC-Regular" size:12];
        _redpackTypeLabel.textColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.6];
        _redpackTypeLabel.numberOfLines = 1;
        _redpackTypeLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _redpackTypeLabel;
}

- (UIButton *)redpackActionButton {
    if (!_redpackActionButton) {
        _redpackActionButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _redpackActionButton.layer.cornerRadius = 8.5;
        _redpackActionButton.layer.masksToBounds = YES;
        _redpackActionButton.titleLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:12];
        [_redpackActionButton addTarget:self action:@selector(redpackActionButtonTapAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _redpackActionButton;
}

- (UIView *)redpackSoldOutView {
    if (!_redpackSoldOutView) {
        _redpackSoldOutView = [[UIView alloc] init];
        _redpackSoldOutView.backgroundColor = [UIColor clearColor];
        _redpackSoldOutView.hidden = YES;
        [_redpackSoldOutView.layer addSublayer:self.redpackSoldOutOuterCircleLayer];
        [_redpackSoldOutView.layer addSublayer:self.redpackSoldOutInnerCircleLayer];
        [_redpackSoldOutView.layer addSublayer:self.redpackSoldOutDotsLayer];
        [_redpackSoldOutView addSubview:self.redpackStateImageView];
        [_redpackSoldOutView addSubview:self.redpackSoldOutLabel];
    }
    return _redpackSoldOutView;
}

- (CAShapeLayer *)redpackSoldOutOuterCircleLayer {
    if (!_redpackSoldOutOuterCircleLayer) {
        _redpackSoldOutOuterCircleLayer = [CAShapeLayer layer];
        _redpackSoldOutOuterCircleLayer.fillColor = [UIColor clearColor].CGColor;
        _redpackSoldOutOuterCircleLayer.strokeColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.95].CGColor;
        _redpackSoldOutOuterCircleLayer.lineWidth = 1.4;
        _redpackSoldOutOuterCircleLayer.lineCap = kCALineCapRound;
    }
    return _redpackSoldOutOuterCircleLayer;
}

- (CAShapeLayer *)redpackSoldOutInnerCircleLayer {
    if (!_redpackSoldOutInnerCircleLayer) {
        _redpackSoldOutInnerCircleLayer = [CAShapeLayer layer];
        _redpackSoldOutInnerCircleLayer.fillColor = [UIColor clearColor].CGColor;
        _redpackSoldOutInnerCircleLayer.strokeColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.95].CGColor;
        _redpackSoldOutInnerCircleLayer.lineWidth = 1.4;
        _redpackSoldOutInnerCircleLayer.lineCap = kCALineCapRound;
        _redpackSoldOutInnerCircleLayer.strokeEnd = 0.86;
    }
    return _redpackSoldOutInnerCircleLayer;
}

- (CAShapeLayer *)redpackSoldOutDotsLayer {
    if (!_redpackSoldOutDotsLayer) {
        _redpackSoldOutDotsLayer = [CAShapeLayer layer];
        _redpackSoldOutDotsLayer.fillColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.95].CGColor;
        _redpackSoldOutDotsLayer.strokeColor = [UIColor clearColor].CGColor;
    }
    return _redpackSoldOutDotsLayer;
}

- (UILabel *)redpackSoldOutLabel {
    if (!_redpackSoldOutLabel) {
        _redpackSoldOutLabel = [[UILabel alloc] init];
        _redpackSoldOutLabel.text = PLVLocalizedString(@"已抢光");
        _redpackSoldOutLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:15];
        _redpackSoldOutLabel.textColor = [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.95];
        _redpackSoldOutLabel.textAlignment = NSTextAlignmentCenter;
        _redpackSoldOutLabel.transform = CGAffineTransformMakeRotation(-24.0 / 180.0 * M_PI);
    }
    return _redpackSoldOutLabel;
}

- (UIImageView *)redpackStateImageView {
    if (!_redpackStateImageView) {
        _redpackStateImageView = [[UIImageView alloc] init];
        _redpackStateImageView.contentMode = UIViewContentModeScaleAspectFit;
        _redpackStateImageView.hidden = YES;
        _redpackStateImageView.userInteractionEnabled = NO;
    }
    return _redpackStateImageView;
}

#pragma mark - [ Event ]

#pragma mark Action

- (void)chatImageViewTapAction {
    [self.photoBrowser scaleImageViewToFullScreen:self.chatImageView];
}

- (void)tapGestureViewAction {
    if (!self.model) {
        return;
    }
    if ([self.model.message isKindOfClass:[PLVFileMessage class]]) {
        PLVFileMessage *fileMessage = (PLVFileMessage *)self.model.message;
        NSString *url = fileMessage.url;
        if ([PLVFdUtil checkStringUseable:url]) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url]];
        }
    } else if ([self.model.message isKindOfClass:[PLVRewardMessage class]]) {
        if (self.rewardTapHandler) {
            self.rewardTapHandler(self.model);
        }
    } else if ([self.model.message isKindOfClass:[PLVRedpackMessage class]]) {
        if (self.redpackTapHandler) {
            self.redpackTapHandler(self.model);
        }
    }
}

- (void)chatLabelTapAction:(UITapGestureRecognizer *)gesture {
    if (![self.model.message isKindOfClass:[PLVRedpackMessage class]]) {
        return;
    }

    if (gesture.state == UIGestureRecognizerStateRecognized && self.redpackTapHandler) {
        self.redpackTapHandler(self.model);
    }
}

- (void)updateRedpackCardWithChatModel:(PLVChatModel *)chatModel {
    id message = chatModel.message;
    if (![message isKindOfClass:[PLVRedpackMessage class]]) {
        return;
    }
    PLVRedpackMessage *redpackMessage = (PLVRedpackMessage *)message;
    self.redpackBlessingLabel.text = [PLVFdUtil checkStringUseable:redpackMessage.content] ? redpackMessage.content : PLVLocalizedString(@"恭喜发财，大吉大利");
    self.redpackTypeLabel.text = [PLVLWChatCell redpackTypeDisplayTextWithRedpackMessage:redpackMessage];
    self.redpackIconImageView.image = [PLVLWChatCell redpackIconImageWithRedpackMessage:redpackMessage];

    NSString *stateText = [PLVLWChatCell redpackStateButtonTextWithRedpackMessage:redpackMessage];
    [self.redpackActionButton setTitle:stateText forState:UIControlStateNormal];
    BOOL canReceive = redpackMessage.state == PLVRedpackStateSuccess || redpackMessage.state == PLVRedpackStateUnknow;
    BOOL showGraphicalState = [PLVLWChatCell redpackStateShouldShowGraphicalMark:redpackMessage.state];
    // 仅基于 canReceive 控制样式，但所有状态都允许点击打开互动页（H5 内会展示对应提示）
    self.redpackActionButton.enabled = YES;
    self.redpackActionButton.hidden = showGraphicalState;
    self.redpackSoldOutView.hidden = !showGraphicalState;
    self.redpackSoldOutLabel.text = stateText;
    [self updateRedpackSoldOutViewStyleWithState:redpackMessage.state];
    self.redpackActionButton.backgroundColor = canReceive ? [UIColor whiteColor] : [UIColor clearColor];
    self.redpackActionButton.layer.borderWidth = canReceive ? 0.0 : 1.0;
    self.redpackActionButton.layer.borderColor = canReceive ? [UIColor clearColor].CGColor : [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.75].CGColor;
    UIColor *textColor = canReceive ? [PLVColorUtil colorFromHexString:@"#FF5252"] : [PLVColorUtil colorFromHexString:@"#FFFFFF" alpha:0.9];
    [self.redpackActionButton setTitleColor:textColor forState:UIControlStateNormal];

    // 已领取使用 60% 透明度；失效、抢光保持 100%
    self.redpackCardView.alpha = (redpackMessage.state == PLVRedpackStateReceive) ? 0.6 : 1.0;
}

+ (NSString *)redpackTypeDisplayTextWithRedpackMessage:(PLVRedpackMessage *)redpackMessage {
    if (redpackMessage.type == PLVRedpackMessageTypeAliPassword) {
        return PLVLocalizedString(@"支付宝红包");
    }
    if ([PLVFdUtil checkStringUseable:redpackMessage.content] &&
        [redpackMessage.content containsString:PLVLocalizedString(@"雨")]) {
        return PLVLocalizedString(@"红包雨");
    }
    return PLVLocalizedString(@"普通红包");
}

+ (UIImage *)redpackIconImageWithRedpackMessage:(PLVRedpackMessage *)redpackMessage {
    UIImage *image = nil;
    if (redpackMessage.type != PLVRedpackMessageTypeAliPassword &&
        [PLVFdUtil checkStringUseable:redpackMessage.content] &&
        [redpackMessage.content containsString:PLVLocalizedString(@"雨")]) {
        image = [PLVLWUtils imageForWatchResource:@"plvlw_chatroom_redpack_rain_icon"];
    }
    if (!image) {
        image = [PLVLWUtils imageForWatchResource:@"plvlw_chatroom_redpack_icon"];
    }
    return image;
}

+ (NSString *)redpackStateButtonTextWithRedpackMessage:(PLVRedpackMessage *)redpackMessage {
    switch (redpackMessage.state) {
        case PLVRedpackStateReceive:
            return PLVLocalizedString(@"已领取");
        case PLVRedpackStateExpired:
            return PLVLocalizedString(@"已失效");
        case PLVRedpackStateNoneRedpack:
            return PLVLocalizedString(@"已抢光");
        case PLVRedpackStateSuccess:
        case PLVRedpackStateUnknow:
        default:
            return PLVLocalizedString(@"领取");
    }
}

+ (BOOL)redpackStateShouldShowGraphicalMark:(PLVRedpackState)state {
    return state == PLVRedpackStateNoneRedpack ||
           state == PLVRedpackStateReceive ||
           state == PLVRedpackStateExpired;
}

- (void)redpackActionButtonTapAction {
    if (![self.model.message isKindOfClass:[PLVRedpackMessage class]]) {
        return;
    }
    PLVRedpackMessage *redpackMessage = (PLVRedpackMessage *)self.model.message;
    BOOL canReceive = redpackMessage.state == PLVRedpackStateSuccess || redpackMessage.state == PLVRedpackStateUnknow;

    // 仅在可领取态做“先改 UI 再等业务回填”的乐观刷新；其它状态仅用于打开互动页
    if (canReceive) {
        // 先在 UI 上立即反馈已领取态，再交由业务侧后续状态同步覆盖
        redpackMessage.state = PLVRedpackStateReceive;
        [self updateRedpackCardWithChatModel:self.model];
    }

    if (self.redpackTapHandler) {
        self.redpackTapHandler(self.model);
    }
}

- (void)redpackCardTapAction {
    [self redpackActionButtonTapAction];
}

- (void)updateRedpackSoldOutViewStyle {
    PLVRedpackState state = PLVRedpackStateNoneRedpack;
    if ([self.model.message isKindOfClass:[PLVRedpackMessage class]]) {
        PLVRedpackMessage *redpackMessage = (PLVRedpackMessage *)self.model.message;
        state = redpackMessage.state;
    }
    [self updateRedpackSoldOutViewStyleWithState:state];
}

- (void)updateRedpackSoldOutViewStyleWithState:(PLVRedpackState)state {
    CGRect bounds = self.redpackSoldOutView.bounds;
    if (CGRectIsEmpty(bounds)) {
        return;
    }

    // 用图片替换当前圆环绘制
    self.redpackSoldOutOuterCircleLayer.hidden = YES;
    self.redpackSoldOutInnerCircleLayer.hidden = YES;
    self.redpackSoldOutDotsLayer.hidden = YES;
    self.redpackSoldOutLabel.hidden = YES;

    NSString *imageName = nil;
    switch (state) {
        case PLVRedpackStateReceive:
            imageName = @"plvlw_redpack_received";
            break;
        case PLVRedpackStateExpired:
            imageName = @"plvlw_redpack_expired";
            break;
        case PLVRedpackStateNoneRedpack:
            imageName = @"plvlw_redpack_none_redpack";
            break;
        default:
            imageName = nil;
            break;
    }

    UIImage *img = imageName ? [PLVLWUtils imageForWatchResource:imageName] : nil;
    self.redpackStateImageView.image = img;
    self.redpackStateImageView.frame = bounds;
    self.redpackStateImageView.hidden = (img == nil);
}

@end
