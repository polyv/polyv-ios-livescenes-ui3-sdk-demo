//
//  PLVLWRepliedMessageView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/26.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVChatModel;

@interface PLVLWRepliedMessageView : UIView

/// 被引用的消息模型
@property (nonatomic, assign, readonly) PLVChatModel *chatModel;
/// 根据 chatModel 得到的视图高度
@property (nonatomic, assign, readonly) CGFloat viewHeight;

/// 关闭按钮的触发回调
@property (nonatomic, copy) void(^closeButtonHandler)(void);

/// 自定义初始化方法
/// @param chatModel 被回复的消息模型
- (instancetype)initWithChatModel:(PLVChatModel *)chatModel;

@end

NS_ASSUME_NONNULL_END
