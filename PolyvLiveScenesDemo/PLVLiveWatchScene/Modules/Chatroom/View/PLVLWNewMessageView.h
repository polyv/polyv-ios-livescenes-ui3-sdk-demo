//
//  PLVLWNewMessageView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/25.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWNewMessageView : UIView

/// 点击手势的回调
@property (nonatomic, copy) void(^tapActionHandler)(void);

/// 更新消息数量
/// @param count 消息数量
- (void)updateMessageCount:(NSUInteger)count;

/// 显示横幅
- (void)show;

/// 隐藏横幅
- (void)hidden;

@end

NS_ASSUME_NONNULL_END
