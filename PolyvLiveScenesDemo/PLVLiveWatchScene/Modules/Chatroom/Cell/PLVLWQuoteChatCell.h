//
//  PLVLWQuoteChatCell.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWChatBaseCell.h"

NS_ASSUME_NONNULL_BEGIN

/*
聊天室消息，回复消息 cell
 */

@interface PLVLWQuoteChatCell : PLVLWChatBaseCell


+ (NSAttributedString * _Nullable)chatLabelAttributedStringWithModel:(PLVChatModel *)chatModel;

@end

NS_ASSUME_NONNULL_END
