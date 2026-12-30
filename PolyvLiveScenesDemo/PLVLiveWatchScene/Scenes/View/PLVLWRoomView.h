//
//  PLVLWRoomView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, PLVLWRoomViewShowMode) {
    PLVLWRoomViewShowModePortrait = 1,     // 竖屏模版
    PLVLWRoomViewShowModeLandscape = 2 ,   // 横屏模版
};

@interface PLVLWRoomView : UIView

/// 初始化
- (instancetype)initWithChannelId:(NSString *)channelId liveRoom:(UIViewController *)liveRoomVC showMode:(PLVLWRoomViewShowMode )showMode;

/// 退出并清理资源（用于多会场跳转）
- (void)exitClean;

/// 退出当前直播间
- (void)exitCurrentLiveRoom;

/// 三分屏场景下，信令/PPT 翻页时调用（与 LC changePPTWithAutoId:pageNumber: 一致）
- (void)changePPTWithAutoId:(NSUInteger)autoId pageNumber:(NSInteger)pageNumber;

@end

NS_ASSUME_NONNULL_END
