//
//  PLVLWLinkMicWindowsView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLinkMicOnlineUser.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@protocol PLVLWLinkMicWindowsViewDelegate;

/// 连麦窗口列表视图
@interface PLVLWLinkMicWindowsView : UIView

#pragma mark - [ 属性 ]
/// delegate
@property (nonatomic, weak) id <PLVLWLinkMicWindowsViewDelegate> delegate;

#pragma mark - [ 方法 ]
/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

/// 刷新 连麦窗口列表
///
/// @note 将触发 [plvLWLinkMicWindowsViewGetCurrentUserModelArray:] 此代理方法；
///       外部需实现此代理方法，以让 连麦窗口列表视图 正确获得当前连麦用户数据
///
/// @param reloadCompleteBlock 列表刷新完成Block
- (void)reloadLinkMicUserWindowsWithCompleteBlock:(nullable void (^)(void))reloadCompleteBlock;

- (void)linkMicWindowMainSpeaker:(NSString *)linkMicUserId toMainScreen:(BOOL)mainSpeakerToMainScreen;

/// 恢复连麦区域展示的外部视图
- (void)restoreExternalView;

/// 将连麦区域中的额外外部视图（如 PPT）与主画面交换
- (void)exchangeExtraExternalView;

@end

@protocol PLVLWLinkMicWindowsViewDelegate <NSObject>

@optional
/// 连麦窗口列表视图 需获知 '当前频道连麦场景类型'
///
/// @return PLVChannelLinkMicSceneType 当前的频道连麦场景类型
- (PLVChannelLinkMicSceneType)plvLWLinkMicWindowsViewGetCurrentLinkMicSceneType:(PLVLWLinkMicWindowsView *)windowsView;

/// 连麦窗口列表视图 需要获取当前用户数组
///
/// @param windowsView 连麦窗口列表视图
- (NSArray *)plvLWLinkMicWindowsViewGetCurrentUserModelArray:(PLVLWLinkMicWindowsView *)windowsView;

/// 当前“第一画面”在在线用户数组中的下标，用于 Alone 场景下 firstSite 的判定与同步
- (NSInteger)plvLWLinkMicWindowsViewGetFirstSiteIndex:(PLVLWLinkMicWindowsView *)windowsView;

/// 当前应显示在主屏的连麦用户（主讲）。三分屏时 dataArray 为 orderedWindowUsers 不包含主讲，主屏用户必须由此接口获取，避免主讲画面丢失、本地重复。
- (PLVLinkMicOnlineUser * _Nullable)plvLWLinkMicWindowsViewGetMainUserForDisplay:(PLVLWLinkMicWindowsView *)windowsView;

/// 连麦窗口列表视图 需要查询某个条件用户的下标值 (dataArray 中的下标)
///
/// @param windowsView 连麦窗口列表视图
/// @param filtrateBlockBlock 筛选条件Block
- (NSInteger)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView findUserModelIndexWithFiltrateBlock:(BOOL(^)(PLVLinkMicOnlineUser * enumerateUser))filtrateBlockBlock;

/// 连麦窗口列表视图 需要根据下标值获取对应用户
///
/// @param windowsView 连麦窗口列表视图
/// @param targetIndex 目标下标值
- (PLVLinkMicOnlineUser *)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView getUserModelFromOnlineUserArrayWithIndex:(NSInteger)targetIndex;

/// 连麦窗口列表视图 需外部展示 '第一画面连麦窗口'
///
/// @param windowsView 连麦窗口列表视图
/// @param canvasView 第一画面连麦窗口视图 (需外部进行添加展示，包含昵称、其它控件等)
- (void)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView showFirstSiteCanvasViewOnExternal:(UIView *)canvasView;

/// 连麦窗口被点击事件 (表示用户希望视图位置交换)
///
/// @param windowsView 连麦窗口列表视图
/// @param linkMicUser 被点击窗口 对应的连麦用户模型
/// @param canvasView 被点击窗口 对应的连麦视图
/// @return UIView 外部对象返回的视图，将显示在被点击窗口的位置
- (UIView *)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView wantExchangeWithExternalViewForLinkMicUser:(PLVLinkMicOnlineUser *)linkMicUser canvasView:(UIView *)canvasView;

/// 连麦窗口需要回退外部视图
///
/// @param windowsView 连麦窗口列表视图
/// @param externalView 正在显示在列表中的外部视图
- (void)plvLWLinkMicWindowsView:(PLVLWLinkMicWindowsView *)windowsView rollbackExternalView:(UIView *)externalView;

/// 三分屏场景下，获取需插入到第一个 cell 的外部视图（例如 PPT）
///
/// @param windowsView 连麦窗口列表视图
/// @return UIView 需插入到第一个 cell 的外部视图，若为空则不增加额外 cell
- (UIView * _Nullable)plvLWLinkMicWindowsViewGetExtraExternalView:(PLVLWLinkMicWindowsView *)windowsView;

/// 是否应在 reload 时主动将第一画面（主讲）置于主屏
///
/// @param windowsView 连麦窗口列表视图
/// @return YES 则调用 showFirstSiteCanvasViewOnExternal；NO 则跳过（用于主屏已是 PPT 等需保持主屏不变）
- (BOOL)plvLWLinkMicWindowsViewShouldShowFirstSiteOnMain:(PLVLWLinkMicWindowsView *)windowsView;

@end

NS_ASSUME_NONNULL_END
