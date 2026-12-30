//
//  PLVLWChatCell.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWChatBaseCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWChatCell : PLVLWChatBaseCell

@property (nonatomic, copy) void (^redpackTapHandler)(PLVChatModel *model);
@property (nonatomic, copy) void (^rewardTapHandler)(PLVChatModel *model);

- (void)updateWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth viewerId:(NSString *)viewerId;
+ (CGFloat)cellHeightWithModel:(PLVChatModel *)model cellWidth:(CGFloat)cellWidth viewerId:(NSString *)viewerId;
+ (NSAttributedString *)chatLabelAttributedStringWithModel:(PLVChatModel *)model viewerId:(NSString *)viewerId;

@end

NS_ASSUME_NONNULL_END
