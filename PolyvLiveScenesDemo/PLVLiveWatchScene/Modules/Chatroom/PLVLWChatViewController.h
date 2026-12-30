//
//  PLVLWChatViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import "PLVLinkMicPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomDataManager, PLVLWChatroomViewModel, PLVLWChatViewController, PLVChatModel;

@protocol PLVLWChatViewControllerDelegate <NSObject>

// TODO: 补齐交互

/// 打开礼物打赏面板
- (void)PLVLWChatroomViewController_openReward;

/// 加载打赏信息时触发
/// @param rewardEnable 是否支持打赏
/// @param payWay 打赏方式，CASH为现金打赏，POINT为积分打赏
/// @param modelArray 打赏数据模型数组
/// @param pointUnit 打赏单位
- (void)PLVLWChatroomViewController_loadRewardEnable:(BOOL)rewardEnable payWay:(NSString * _Nullable)payWay rewardModelArray:(NSArray *_Nullable)modelArray pointUnit:(NSString * _Nullable)pointUnit;

/// 打开商品库
- (void)PLVLWChatroomViewController_openShoppingCart;

/// 点击商品的回调
- (void)PLVLWChatroomViewController_didClickCommodityDetail:(PLVCommodityModel *)commodity;

- (void)PLVLWChatroomViewController:(PLVLWChatViewController *)chatVC needOpenInteract:(NSDictionary *)dict;

/// 点击互动模块控件的回调
/// @param event 互动模块事件
- (void)PLVLWChatroomViewController:(PLVLWChatViewController *)chatVC emitInteractEvent:(NSString *)event;

/// 点击福利抽奖挂件的回调
- (void)PLVLWChatroomViewControllerWannaShowWelfareLottery:(PLVLWChatViewController *)chatVC;

/// 打开更多
- (void)PLVLWChatroomViewController_openMore;

/// 点击发送图片的回调
- (void)PLVLWChatroomViewController_wannaSendImage;

/// 打开回放的回调
- (void)PLVLWChatroomViewController_openPlayback;

/// 点击公告内容区域（非关闭按钮）的回调
- (void)PLVLWChatroomViewController_didTapBulletin:(PLVLWChatViewController *)chatVC;

/// 申请连麦（点击申请连麦按钮时调用）
- (void)PLVLWChatroomViewController_requestJoinLinkMic:(PLVLWChatViewController *)chatVC;

/// 取消连麦申请
- (void)PLVLWChatroomViewController_cancelRequestJoinLinkMic:(PLVLWChatViewController *)chatVC;

/// 已连麦时点击连麦按钮，请求显示底部连麦控制视图
- (void)PLVLWChatroomViewController_requestShowLinkMicControlView:(PLVLWChatViewController *)chatVC;

/// 点击商品讲解
- (void)PLVLWChatroomViewController_didClickCommodityExplained:(PLVCommodityModel *)commodity;

/// 获取当前回放视频播放节点
- (NSTimeInterval)PLVLWChatroomViewController_currentPlaybackTime;

/// 收到评论上墙信息
- (void)PLVLWChatroomViewController_receiveSpeakTopMessageChatModel:(PLVChatModel *)model showPinMsgView:(BOOL)show;

/// 收到需要按回放时间展示的弹幕内容
- (void)PLVLWChatroomViewController_receivePlaybackDanmu:(NSString *)content;

/// 即将展示互动浮层或挂件
- (void)PLVLWChatroomViewController_willShowInteractView;

@end

@interface PLVLWChatViewController : UIViewController

@property (nonatomic, weak) id<PLVLWChatViewControllerDelegate> delegate;

/// 初始化方法
- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel;

/// 初始化方法（带布局模式）
/// @param isPortraitMode YES - 竖屏皮肤；NO - 横屏皮肤（不依赖系统方向）
- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager
                        chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel
                           isPortraitMode:(BOOL)isPortraitMode;

/// 发送商品点击事件
- (void)sendProductClickedEvent:(PLVCommodityModel *)model;

/// 更新抽奖插件信息
/// @param dataArray 抽奖插件数据
- (void)updateLotteryWidgetViewInfo:(NSArray *)dataArray;

/// 更新福利抽奖插件信息
/// @param dict 福利抽奖插件数据
- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict;

/// 离开直播间
- (void)leaveLiveRoom;

/// 显示公告
/// @param content 公告内容
- (void)showBulletinWithContent:(NSString *)content;

/// 更新播放器显示区域rect
/// @param displayContentRect 播放器显示区域rect
- (void)updateDisplayContentRect:(CGRect)displayContentRect;

/// 更新连麦按钮状态
/// @param linkMicStatus 连麦状态
- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus;

/// 横屏底部连麦按钮点击（转发给 ChatroomView，与竖屏连麦按钮逻辑一致）
- (void)handleLinkMicButtonTappedFromLandscape;

/// 设置聊天室底部工具栏显隐（无菜单项时隐藏）
- (void)setBottomToolBarVisible:(BOOL)visible;

/// 更新聊天回放视频时长
- (void)updatePlaybackDuration:(NSTimeInterval)duration;

/// 通知聊天回放播放进度发生跳转
- (void)playbackTimeChanged;

/// 通知聊天回放视频信息更新
- (void)playbackVideoInfoDidUpdated;

@end

NS_ASSUME_NONNULL_END
