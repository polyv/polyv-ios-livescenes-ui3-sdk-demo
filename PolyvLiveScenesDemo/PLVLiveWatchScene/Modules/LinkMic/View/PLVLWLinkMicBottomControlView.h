//
//  PLVLWLinkMicBottomControlView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/29.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLinkMicBottomControlView;

/// 连麦控制状态
typedef NS_ENUM(NSUInteger, PLVLWLinkMicBottomControlStatus) {
    PLVLWLinkMicBottomControlStatus_Default = 0, // 默认状态，控制视图隐藏
    PLVLWLinkMicBottomControlStatus_Open    = 2, // 显示 '申请连麦'
    PLVLWLinkMicBottomControlStatus_Waiting = 4, // 显示 '请求中...'
    PLVLWLinkMicBottomControlStatus_Joined  = 6, // 已连麦，显示相关的控制按钮
};

/// 连麦类型
typedef NS_ENUM(NSUInteger, PLVLWLinkMicBottomControlType) {
    PLVLWLinkMicBottomControlType_Video = 0, // 视频连麦
    PLVLWLinkMicBottomControlType_Audio = 1, // 音频连麦
};

/// 底部连麦控制视图代理协议
@protocol PLVLWLinkMicBottomControlViewDelegate <NSObject>

@optional
/// 连麦开关按钮被点击
/// @param controlView 控制视图
/// @param status 当前状态
- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView
 didTapOnOffWithStatus:(PLVLWLinkMicBottomControlStatus)status;

/// 摄像头按钮被点击
/// @param controlView 控制视图
/// @param wannaOpen 希望开启摄像头
/// @param completion 完成回调
- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView
         didTapCameraOpen:(BOOL)wannaOpen
               completion:(void(^)(BOOL success))completion;

/// 切换前后摄像头按钮被点击
/// @param controlView 控制视图
/// @param front 是否前置
- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView
       didTapSwitchCamera:(BOOL)front;

/// 麦克风按钮被点击
/// @param controlView 控制视图
/// @param open 是否开启麦克风
- (void)bottomControlView:(PLVLWLinkMicBottomControlView *)controlView
          didTapMicOpen:(BOOL)open;

@end

/// 底部连麦控制视图（类似 ApplyView 的底部弹出风格）
/// 参考 PLVLWLinkMicPortraitControlBar 的功能实现
@interface PLVLWLinkMicBottomControlView : UIView

@property (nonatomic, weak) id<PLVLWLinkMicBottomControlViewDelegate> delegate;

/// 当前状态
@property (nonatomic, assign) PLVLWLinkMicBottomControlStatus status;

/// 连麦类型（视频/音频）
@property (nonatomic, assign) PLVLWLinkMicBottomControlType controlType;

/// 显示控制视图
/// @param parentView 父视图
- (void)showInView:(UIView *)parentView;

/// 隐藏控制视图
- (void)dismiss;

/// 更新连麦状态
/// @param status 新状态
- (void)updateStatus:(PLVLWLinkMicBottomControlStatus)status;

/// 更新连麦类型
/// @param type 连麦类型
- (void)updateControlType:(PLVLWLinkMicBottomControlType)type;

/// 更新连麦排队序号
/// @param index 排队序号（-1 表示不显示）
- (void)updateLinkMicRequestIndex:(NSInteger)index;

/// 更新摄像头按钮状态（仅UI，不触发回调）
/// @param open 是否开启
- (void)updateCameraButtonState:(BOOL)open;

/// 更新麦克风按钮状态（仅UI，不触发回调）
/// @param open 是否开启
- (void)updateMicButtonState:(BOOL)open;

/// 更新切换摄像头按钮状态（仅UI，不触发回调）
/// @param front 是否前置
- (void)updateSwitchCameraButtonState:(BOOL)front;

@end

NS_ASSUME_NONNULL_END
