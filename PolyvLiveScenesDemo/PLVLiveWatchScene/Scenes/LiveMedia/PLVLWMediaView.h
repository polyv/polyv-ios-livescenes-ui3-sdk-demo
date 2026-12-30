//
//  PLVLWMediaView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVRoomData.h"
#import "PLVLWPlayerViewController.h"


NS_ASSUME_NONNULL_BEGIN

@class PLVLWChatroomViewModel;

@interface PLVLWMediaView : UIView

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData chatViewModel:(PLVLWChatroomViewModel *)chatViewModel isPortrait:(BOOL)portrait;

/// 播放器对象
@property (nonatomic, strong, readonly) PLVLWPlayerViewController *player;

/// 播放器皮肤区域
@property (nonatomic, assign, readonly) CGRect skinRect;
@property (nonatomic, copy) void (^updateSkinRect)(CGRect rect);
/// 更新播放器显示区域rect
@property (nonatomic, copy) void (^updateDisplayContentRect)(CGRect rect);
/// 视频尺寸变化回调
@property (nonatomic, copy) void (^videoSizeChanged)(CGSize videoSize);

/// 显示或隐藏弹幕
- (void)showDanmu:(BOOL)show;

/// 插入一条滚动弹幕
- (void)insertDanmu:(NSString *)danmu;

/// 切换视频
/// @param vid 新的视频ID
- (void)changeVid:(NSString *)vid;

@end

NS_ASSUME_NONNULL_END
