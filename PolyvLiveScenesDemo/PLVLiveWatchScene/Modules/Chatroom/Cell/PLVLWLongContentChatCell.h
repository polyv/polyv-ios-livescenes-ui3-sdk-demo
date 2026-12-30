//
//  PLVLWLongContentChatCell.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWChatBaseCell.h"

NS_ASSUME_NONNULL_BEGIN

/*
 聊天室消息，长文本消息 cell
 */

@interface PLVLWLongContentChatCell : PLVLWChatBaseCell

@property (nonatomic, copy) void (^copButtonHandler)(void);
@property (nonatomic, copy) void (^foldButtonHandler)(void);

+ (NSAttributedString *)chatLabelAttributedStringWithWithModel:(PLVChatModel *)model;

@end

NS_ASSUME_NONNULL_END
