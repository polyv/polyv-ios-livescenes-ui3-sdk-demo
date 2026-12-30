//
//  PLVLWTuwenViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@protocol PLVLWTuwenDelegate <NSObject>

- (void)clickTuwenImage:(BOOL)showImage;

@end

@interface PLVLWTuwenViewController : UIViewController

@property (nonatomic, weak) id<PLVLWTuwenDelegate> delegate;

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

/// 直播状态改变时调用
- (void)updateLiveStatusIsLive:(BOOL)isLive;

/// 更新用户信息
/// 在用户的信息改变后进行通知
- (void)updateUserInfo;

@end

NS_ASSUME_NONNULL_END
