//
//  PLVLWQAViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@interface PLVLWQAViewController : UIViewController

/// 问答模块初始化方法
/// @param theme 皮肤，可选值：white、black，默认white
- (instancetype)initWithRoomData:(PLVRoomData *)roomData theme:(NSString *)theme;

/// 更新用户信息
/// 在用户的信息改变后进行通知
- (void)updateUserInfo;

@end

NS_ASSUME_NONNULL_END
