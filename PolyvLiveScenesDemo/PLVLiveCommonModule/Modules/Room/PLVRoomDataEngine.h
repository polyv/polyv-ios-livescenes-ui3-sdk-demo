//
//  PLVRoomDataEngine.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/10/28.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "PLVRoomDataManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface PLVRoomDataEngine : NSObject

/// 单例 管理PLVRoomDataManager 支持feed 流多直播间
///
/// 返回直播间管理引擎
+ (PLVRoomDataEngine *)shareInstance;

/// 获取 PLVRoomDataManager 对象
///
/// @param channelId 频道ID
/// @return 直播间管理对象
- (PLVRoomDataManager *)roomManagerWithChannelId:(NSString *)channelId;

/// 添加 直播间管理对象
- (void)addRoomDataManager:(PLVRoomDataManager *)roomDataManager channelID:(NSString *)channelID;

/// 移除 直播间管理对象
- (void)removeRoomDataManager:(PLVRoomDataManager *)roomDataManager channelID:(NSString *)channelID;

@end

NS_ASSUME_NONNULL_END
