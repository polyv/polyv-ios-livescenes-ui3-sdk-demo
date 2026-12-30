//
//  PLVLWHomePageMenuView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "PLVLWChatViewController.h"
#import "PLVLWDescViewController.h"

NS_ASSUME_NONNULL_BEGIN

@class playbackViewModel, PLVChatModel;
@class PLVRoomDataManager, PLVLWChatroomViewModel;

typedef NS_ENUM(NSInteger, PLVLWHomePageMenuType) {
    PLVLWHomePageMenuTypeUnknown = -1,  // 未知
    PLVLWHomePageMenuTypeDesc = 0,      // 直播介绍
    PLVLWHomePageMenuTypeChat,          // 互动聊天
    PLVLWHomePageMenuTypeQuiz,          // 咨询提问
    PLVLWHomePageMenuTypeTuwen,         // 图文直播
    PLVLWHomePageMenuTypeText,          // 自定义图文直播
    PLVLWHomePageMenuTypeQA,            // 问答功能
    PLVLWHomePageMenuTypeIframe,        // 推广外链
    PLVLWHomePageMenuTypeBuy,           // 边看边买
    PLVLWHomePageMenuTypeMembers        // 成员列表
};

/// 将后端返回的menu字符串转化为枚举值PLVLWLivePageMenuType
PLVLWHomePageMenuType PLVLWHomePageMenuTypeWithMenuTypeString(NSString *menuString);

@protocol PLVLWHomePageMenuViewDelegate;
@class PLVChatUser;

@interface PLVLWHomePageMenuView : UIView

@property (nonatomic, weak) id <PLVLWHomePageMenuViewDelegate> delegate;

/// 互动聊天页，退出直播时需要clearResource，切换全屏时需要提取聊天室的点赞Button
@property (nonatomic, strong) PLVLWChatViewController *chatVctrl;

/// 是否包含边买边看商品库菜单
@property (nonatomic, assign, readonly) BOOL showCommodityMenu;

/// 初始化方法
/// @param liveRoom 直播间控制器，传递给互动聊天室用于弹出拍照、相册控制器
- (instancetype)initWithLiveRoom:(UIViewController *)liveRoom roomDataManager:(PLVRoomDataManager *)roomDataManager chatRoomManager:(PLVLWChatroomViewModel *)chatRoomViewModel isPortraitMode:(BOOL)isPortraitMode ;

/// 直播状态改变时调用
- (void)updateLiveStatus:(PLVLWLiveStatus)liveStatus;

/// 直播用户信息发生改变时调用
- (void)updateLiveUserInfo;

/// 直播用户登录后更新问答时调用
- (void)updateQAUserInfo;

/// 通过菜单视图，更新聊天回放viewModel到聊天室视图
//- (void)updatePlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)playbackViewModel;

/// 开启卡片推送
/// @param start 是否开启推送 （YES 开启推送，NO关闭推送）
/// @param dict 卡片推送参数
/// @param callback 开始卡片推送的回调，是否显示挂件（YES 显示，NO不显示）
- (void)startCardPush:(BOOL)start cardPushInfo:(NSDictionary *)dict callback:(void (^)(BOOL show))callback;

- (void)updateOnlineList:(NSArray <PLVChatUser *>*)list total:(NSInteger)total;

- (void)displayProductPageToExternalView:(UIView *)externalView;

- (void)rollbackProductPageContentView;

- (void)leaveLiveRoom;

/// 更新章节菜单Tab
- (void)updateSectionMenuTab;

/// 发送商品点击事件
- (void)sendProductClickedEvent:(PLVCommodityModel *)model;

/// 更新播放器显示区域rect
/// @param displayContentRect 播放器显示区域rect
- (void)updateDisplayContentRect:(CGRect)displayContentRect;

/// 更新聊天回放视频时长
- (void)updatePlaybackDuration:(NSTimeInterval)duration;

/// 通知聊天回放播放进度发生跳转
- (void)playbackTimeChanged;

/// 通知聊天回放视频信息更新
- (void)playbackVideoInfoDidUpdated;

@end

@protocol PLVLWHomePageMenuViewDelegate <NSObject>

/// 打开礼物打赏面板
- (void)PLVLWHomePageMenuView_openReward:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 加载打赏信息时触发
/// @param rewardEnable 是否支持打赏
/// @param payWay 打赏方式，CASH为现金打赏，POINT为积分打赏
/// @param modelArray 打赏数据模型数组
/// @param pointUnit 打赏单位
- (void)PLVLWHomePageMenuView_loadRewardEnable:(BOOL)rewardEnable payWay:(NSString * _Nullable)payWay rewardModelArray:(NSArray *_Nullable)modelArray pointUnit:(NSString * _Nullable)pointUnit;

/// 打开商品库面板
- (void)PLVLWHomePageMenuView_openShoppingCart:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 点击商品的回调
- (void)PLVLWHomePageMenuView_didClickCommodityDetail:(PLVCommodityModel *)commodity;

/// 点击商品讲解的回调
- (void)PLVLWHomePageMenuView_didClickCommodityExplained:(PLVCommodityModel *)commodity;

/// 获取当前播放进度
/// @param pageMenuAreaView 菜单视图
- (NSTimeInterval)plvLWHomePageMenuViewGetPlayerCurrentTime:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 跳转到指定时间
/// @param pageMenuAreaView 菜单视图
/// @param time 跳转指定时间
- (void)plvLWHomePageMenuView:(PLVLWHomePageMenuView *)pageMenuAreaView seekTime:(NSTimeInterval)time;

/// 点击商品库中的商品的回调
/// @param pageMenuAreaView 菜单视图
/// @param commodity 商品详情模型
//- (void)plvLCLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView clickProductCommodityModel:(PLVCommodityModel *)commodity;

/// 点击职位详情的回调
/// @param pageMenuAreaView 菜单视图
/// @param data 商品详情数据
- (void)plvLCLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView didShowJobDetail:(NSDictionary *)data;

/// 关闭商品库视图的回调
/// @param pageMenuAreaView 菜单视图
- (void)plvLCLivePageMenuAreaViewCloseProductView:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 在点击卡片领取按钮或者观看领奖倒计时结束后会执行此回调，需要互动视图打开领取入口
/// @param pageMenuAreaView 菜单视图
/// @param dict 打开视图需要的参数
- (void)PLVLWLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView needOpenInteract:(NSDictionary *)dict;

/// 在点击超过500字符的长文本消息时会执行此回调
/// @param pageMenuAreaView 菜单视图
/// @param model 需要展示完整文本的长文本消息数据模型
- (void)plvLCLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView alertLongContentMessage:(PLVChatModel *)model;

/// 点击互动模块控件的回调
/// @param pageMenuAreaView 菜单视图
/// @param event 互动模块事件
- (void)PLVLWHomePageMenuView:(PLVLWHomePageMenuView *)pageMenuAreaView emitInteractEvent:(NSString *)event;

/// 抽奖挂件显示状态改变的的回调
/// @param pageMenuAreaView 菜单视图
/// @param show 当前的显示状态
- (void)plvLCLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView lotteryWidgetShowStatusChanged:(BOOL)show;

/// 在线列表规则显示的回调
/// @param pageMenuAreaView 菜单视图
- (void)plvLWLivePageMenuAreaViewWannaShowOnlineListRule:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 在线列表更新的回调
- (void)plvLWLivePageMenuAreaViewNeedUpdateOnlineList:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 多会场跳转回调
- (void)plvLWLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView didJumpToOtherChannel:(NSString *)channelId isPlayback:(BOOL)isPlayback;

/// 点击福利抽奖挂件的回调
/// @param pageMenuAreaView 菜单视图
- (void)PLVLWHomePageMenuViewWannaShowWelfareLottery:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 福利抽奖挂件显示状态改变的的回调
/// @param pageMenuAreaView 菜单视图
/// @param show 当前的显示状态
- (void)plvLCLivePageMenuAreaView:(PLVLWHomePageMenuView *)pageMenuAreaView welfareLotteryWidgetShowStatusChanged:(BOOL)show;

/// 打开更多面板
- (void)PLVLWHomePageMenuView_openMore:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 打开回放弹出视图
- (void)PLVLWHomePageMenuView_openPlayback:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 点击公告内容区域（非关闭按钮）的回调
/// @param pageMenuAreaView 菜单视图
- (void)PLVLWHomePageMenuView_didTapBulletin:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 收到评论上墙信息
- (void)PLVLWHomePageMenuView_receiveSpeakTopMessageChatModel:(PLVChatModel *)model showPinMsgView:(BOOL)show;

/// 收到需要按回放时间展示的弹幕内容
- (void)PLVLWHomePageMenuView_receivePlaybackDanmu:(NSString *)content;

/// 即将展示互动浮层或挂件
- (void)PLVLWHomePageMenuView_willShowInteractView:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 申请连麦（点击申请连麦按钮时调用）
/// @param pageMenuAreaView 菜单视图
- (void)PLVLWHomePageMenuView_requestJoinLinkMic:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 取消连麦申请
/// @param pageMenuAreaView 菜单视图
- (void)PLVLWHomePageMenuView_cancelRequestJoinLinkMic:(PLVLWHomePageMenuView *)pageMenuAreaView;

/// 已连麦时点击连麦按钮，请求显示底部连麦控制视图
/// @param pageMenuAreaView 菜单视图
- (void)PLVLWHomePageMenuView_requestShowLinkMicControlView:(PLVLWHomePageMenuView *)pageMenuAreaView;

@end
NS_ASSUME_NONNULL_END
