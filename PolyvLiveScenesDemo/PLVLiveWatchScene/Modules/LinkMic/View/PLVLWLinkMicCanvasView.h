//
//  PLVLWLinkMicCanvasView.h
//  PLVLiveScenesDemo
//
//  Created by polyv on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

/// 观看场景下 PLVLinkMicOnlineUser 的 rtcview 的容器
///
/// @note 负责承载 PLVLinkMicOnlineUser 的 rtcview；并负责观看场景的UI业务；
///       PLVLWLinkMicCanvasView 应仅负责承载，可通过调用 [addRTCView:] 添加 rtcview；
@interface PLVLWLinkMicCanvasView : UIView

#pragma mark - [ 属性 ]
/// 背景视图 (负责展示 占位图)
@property (nonatomic, strong, readonly) UIImageView * placeholderImageView;

@property (nonatomic, strong, readonly) UIImageView *logoImageView;

#pragma mark - [ 方法 ]
/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

/// 添加 rtcview
- (void)addRTCView:(UIView *)rtcView;

/// 移除 rtcview
- (void)removeRTCView;

/// rtcview 隐藏/显示
///
/// @param rtcViewShow rtcview 隐藏或显示 (YES:显示 NO:隐藏)
- (void)rtcViewShow:(BOOL)rtcViewShow;

/// 播放器LOGO 隐藏/显示
///
/// @param logoViewShow 播放器LOGO 隐藏或显示 (YES:显示 NO:隐藏)
- (void)logoViewShow:(BOOL)logoViewShow;

/// 更新 '网络状态视图' 状态
///
/// @param status 网络状态值 (对应不同的网络状态图标)
- (void)updateNetworkQualityImageViewWithStatus:(PLVBLinkMicNetworkQuality)status;

/// 设置讲师连麦视图的封面图
///
/// @param urlString 封面图的url
- (void)setSplashImageWithURLString:(NSString *)urlString;

/// pauseWatchNoDelayImageView 隐藏/显示
///
/// @param show pauseWatchNoDelayImageView 隐藏或显示 (YES:显示 NO:隐藏)
- (void)pauseWatchNoDelayImageViewShow:(BOOL)show;

/// 画中画占位视图的隐藏/显示
/// @param show 隐藏或显示 (YES:显示 NO:隐藏)
- (void)pictureInPicturePlaceholderShow:(BOOL)show;

@end

NS_ASSUME_NONNULL_END
