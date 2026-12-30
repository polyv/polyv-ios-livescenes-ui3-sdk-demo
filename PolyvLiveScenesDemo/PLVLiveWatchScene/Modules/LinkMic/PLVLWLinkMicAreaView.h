//
//  PLVLWLinkMicAreaView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import "PLVLinkMicPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@protocol PLVLWLinkMicAreaViewDelegate;

/// 连麦区域视图
///
/// @note 连麦相关的UI、逻辑都在此类中实现；
///       负责管理 [UI]连麦窗口列表视图、[Presenter]连麦管理器
@interface PLVLWLinkMicAreaView : UIView

#pragma mark - [ 属性 ]
#pragma mark 可配置项
/// delegate
@property (nonatomic, weak) id <PLVLWLinkMicAreaViewDelegate> delegate;

#pragma mark 状态
/// 当前 是否在RTC房间中 (YES:在RTC房间中 NO:不在RTC房间中)
@property (nonatomic, assign, readonly) BOOL inRTCRoom;

/// 当前 频道连麦场景类型
@property (nonatomic, assign, readonly) PLVChannelLinkMicSceneType linkMicSceneType;

/// 当前 是否连麦中 (YES:正在连麦中 NO:不在连麦中)
@property (nonatomic, assign, readonly) BOOL inLinkMic;

/// 当前 是否显示连麦区域视图
///
/// @note 代表的是 "用户的主观意愿 是否希望连麦区域视图显示"；
///       当 [inRTCRoom] 发生改变时，此值会自动与 [inRTCRoom] 同步值；其他情况下，以用户意愿为主；
@property (nonatomic, assign, readonly) BOOL areaViewShow;

#pragma mark 数据
/// 当前 RTC房间在线用户数
@property (nonatomic, assign, readonly) NSInteger currentRTCRoomUserCount;

/// 三分屏场景下，需插入到 windowView 第一个 cell 的外部视图（例如 PPT）
@property (nonatomic, strong, nullable) UIView *extraExternalView;

#pragma mark 画面数据（LW 专用）
/// 当前主画面对应的连麦用户（优先使用本地主讲，否则使用真实主讲），仅在连麦场景下有效
- (nullable PLVLinkMicOnlineUser *)currentMainUser;

/// 当前窗口区域应展示的连麦用户顺序（不包含 currentMainUser）
- (NSArray<PLVLinkMicOnlineUser *> *)orderedWindowUsers;

/// 根据当前主画面用户和在线用户数组，返回 firstSite 用户在 onlineUserArray 中的下标（找不到时返回 0）
- (NSInteger)firstSiteIndexInOnlineUsers;

#pragma mark - [ 方法 ]
/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

/// 连麦区域视图 切换至 "显示/隐藏" 状态
///
/// @note 此方法仅控制透明度，不关心布局；代表的是 "用户的主观意愿 是否希望连麦区域视图显示"；
///       此方法将改变 [areaViewShow] 值；
///       [inRTCRoom] 为 NO 时，此方法调用无效；
- (void)showAreaView:(BOOL)showStatus;

/// 退出连麦(仅发送'退出连麦消息')
///
/// @note 此方法用于将当前 等待连麦 、正在加入连麦 或 连麦中的用户退出连麦
///       仅发送退出连麦的soket消息，不关心是否真正退出RTC房间
///       适用场景：当前确认 PLVLWLinkMicAreaView 或 内部的PLVLinkMicPresenter 将很快销毁，仅希望发送 '退出连麦' 的请求消息，来更新本地用户在服务器中的状态
- (void)leaveLinkMicOnlyEmit;

/// 恢复连麦区域展示的外部视图（离开 RTC 房间或列表刷新时，将主副画面交换状态回滚）
- (void)restoreExternalView;

/// 刷新连麦窗口列表（横竖屏切换后调用，以便根据当前方向重新计算可见 cell，如横屏 1v1 显示本地用户）
- (void)reloadLinkMicWindows;

/// 将连麦区域中的额外外部视图（如三分屏 PPT）与主画面交换
- (void)exchangeExtraExternalView;

/// 获取连麦管理器（用于外部访问连麦状态）
@property (nonatomic, strong, readonly) PLVLinkMicPresenter *presenter;

@end

/// 连麦区域视图Delegate
@protocol PLVLWLinkMicAreaViewDelegate <NSObject>

/// '是否在RTC房间中' 状态值发生改变
///
/// @param linkMicAreaView 连麦区域视图
/// @param inRTCRoom 当前 是否在RTC房间中
- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView inRTCRoomChanged:(BOOL)inRTCRoom;

/// 'RTC房间在线用户数' 发生改变
///
/// @param linkMicAreaView 连麦区域视图
/// @param currentRTCRoomUserCount 当前 RTC房间在线用户数
- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView currentRTCRoomUserCountChanged:(NSInteger)currentRTCRoomUserCount;

/// '是否正在连麦' 状态值改变
///
/// @param linkMicAreaView 连麦区域视图
/// @param inLinkMic 当前是否正在连麦 (YES:正在连麦中 NO:不在连麦中)
- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView inLinkMicChanged:(BOOL)inLinkMic;

/// '连麦状态' 状态值改变
/// @param linkMicAreaView 连麦区域视图
/// @param currentLinkMicStatus 当前连麦状态
- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView currentLinkMicStatus:(PLVLinkMicStatus)currentLinkMicStatus;

/// 需获知 '当前频道是否直播中'
///
/// @note 此回调不保证在主线程触发
///
/// @param linkMicAreaView 连麦区域视图
- (BOOL)plvLWLinkMicAreaViewGetChannelInLive:(PLVLWLinkMicAreaView *)linkMicAreaView;

/// 连麦第一画面需在外部主画面展示
/// @param linkMicAreaView 连麦区域视图
/// @param canvasView 第一画面连麦视图（由外部添加到主画面）
- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView showFirstSiteCanvasViewOnExternal:(UIView *)canvasView;

/// 连麦小窗被点击，希望与主画面交换（主画面当前内容交给小窗显示，小窗 RTC 交给主画面）
/// @param linkMicAreaView 连麦区域视图
/// @param canvasView 被点击小窗对应的 RTC 画布视图
/// @return 当前主画面上的内容视图，将显示到被点击小窗位置
- (UIView *)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView wantExchangeWithExternalViewForCanvasView:(UIView *)canvasView;

/// 连麦小窗需回退外部视图（将之前交换到小窗的视图还原回主画面）
/// @param linkMicAreaView 连麦区域视图
/// @param externalView 正在显示在小窗中的外部视图
- (void)plvLWLinkMicAreaView:(PLVLWLinkMicAreaView *)linkMicAreaView rollbackExternalView:(UIView *)externalView;

@optional
/// 是否应在 reload 时主动将第一画面置于主屏（横竖屏切换时若主屏已是 PPT，应返回 NO 以保持主屏不变）
/// @param linkMicAreaView 连麦区域视图
/// @return YES 则 reload 时调用 showFirstSiteCanvasViewOnExternal；NO 则跳过（未实现时默认 YES）
- (BOOL)plvLWLinkMicAreaViewShouldShowFirstSiteOnMain:(PLVLWLinkMicAreaView *)linkMicAreaView;

@end

NS_ASSUME_NONNULL_END
