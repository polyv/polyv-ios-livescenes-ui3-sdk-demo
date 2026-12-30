//
//  PLVRoomDataEngine.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/10/28.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVRoomDataEngine.h"
#import <PLVFoundationSDK/PLVFdUtil.h>
#import "PLVRoomDataManager.h"

@interface PLVRoomDataEngine()

@property (nonatomic, strong) NSMutableDictionary<NSString *, PLVRoomDataManager *> *roomDataManagerDicts;

@end

@implementation PLVRoomDataEngine

static PLVRoomDataEngine *instance = nil;

+ (PLVRoomDataEngine *)shareInstance{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });

    return instance;
}

- (instancetype)init{
    if (self = [super init]){

    }

    return self;
}

- (NSMutableDictionary<NSString *,PLVRoomDataManager *> *)roomDataManagerDicts{
    if (!_roomDataManagerDicts){
        _roomDataManagerDicts = [[NSMutableDictionary alloc] init];
    }
    return _roomDataManagerDicts;
}

#pragma mark public
- (PLVRoomDataManager *)roomManagerWithChannelId:(NSString *)channelId{
    if ([PLVFdUtil checkStringUseable:channelId]){
        return [self.roomDataManagerDicts objectForKey:channelId];
    }
    return nil;
}

- (void)addRoomDataManager:(PLVRoomDataManager *)roomDataManager channelID:(NSString *)channelID{
    if ([PLVFdUtil checkStringUseable:channelID]){
        [self.roomDataManagerDicts setObject:roomDataManager forKey:channelID];
    }
}

- (void)removeRoomDataManager:(PLVRoomDataManager *)roomDataManager channelID:(NSString *)channelID{
    if ([PLVFdUtil checkStringUseable:channelID]){
        [self.roomDataManagerDicts setObject:roomDataManager forKey:channelID];
    }
}



@end
