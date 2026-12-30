//
//  PLVLWChatroomView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/23.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>
#import "PLVLinkMicPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVChatModel;
@class PLVRoomDataManager, PLVLWChatroomViewModel;
@class PLVLinkMicPresenter;

@protocol PLVLWChatroomViewDelegate <NSObject>

/// 聊天重放功能开启时定时触发，获取当前回放视频播放节点
- (NSTimeInterval)chatroomView_currentPlaybackTime;

/// 聊天室登录达到并发限制时触发
- (void)chatroomView_didLoginRestrict;

/// 在点击超过500字符的长文本消息时会执行此回调
/// @param model 需要展示完整文本的长文本消息数据模型
- (void)chatroomView_alertLongContentMessage:(PLVChatModel *)model;

/// 点击领取红包时触发
/// @param state 红包消息状态
/// @param model 对应消息数据模型
- (void)chatroomView_checkRedpackStateResult:(PLVRedpackState)state chatModel:(PLVChatModel *)model;

/// 显示倒计时红包挂件
/// @param type 红包类型
/// @param delayTime 倒计时时间，单位秒
- (void)chatroomView_showDelayRedpackWithType:(PLVRedpackMessageType)type delayTime:(NSInteger)delayTime;

/// 隐藏倒计时红包挂件
- (void)chatroomView_hideDelayRedpack;

/// 收到评论上墙信息的回调
/// @param model 消息模型
/// @param show 是否需要显示评论上墙视图
- (void)chatroomView_receiveSpeakTopMessageChatModel:(PLVChatModel *)model showPinMsgView:(BOOL)show;

/// 收到需要按回放时间展示的弹幕内容
- (void)chatroomView_receivePlaybackDanmu:(NSString *)content;

/// 打开礼物打赏面板
- (void)chatroomView_openReward;

/// 加载打赏信息时触发
/// @param rewardEnable 是否支持打赏
/// @param payWay 打赏方式，CASH为现金打赏，POINT为积分打赏
/// @param modelArray 打赏数据模型数组
/// @param pointUnit 打赏单位
- (void)chatroomView_loadRewardEnable:(BOOL)rewardEnable payWay:(NSString * _Nullable)payWay rewardModelArray:(NSArray *_Nullable)modelArray pointUnit:(NSString * _Nullable)pointUnit;

/// 打开商品库面板
- (void)chatroomView_openShoppingCart;

/// 点击商品的回调
- (void)chatroomView_didClickCommodityDetail:(PLVCommodityModel *)commodity;

/// 在点击卡片领取按钮或者观看领奖倒计时结束后会执行此回调，需要互动视图打开领取入口
/// @param dict 打开视图需要的参数
- (void)chatroomView_needOpenInteract:(NSDictionary *)dict;

/// 点击互动模块控件的回调
/// @param event 互动模块事件
- (void)chatroomView_emitInteractEvent:(NSString *)event;

/// 点击福利抽奖控件的回调
- (void)chatroomView_wannaShowWelfareLottery;

/// 点击更多按钮的回调
- (void)chatroomView_openMore;

/// 点击发送图片的回调
- (void)chatroomView_wannaSendImage;

/// 打开回放的回调
- (void)chatroomView_openPlayback;

/// 点击公告内容区域（非关闭按钮）的回调，需要调用openLastBulletin
/// @param content 公告内容
- (void)chatroomView_didTapBulletinContentWithContent:(NSString *)content;

/// 申请连麦（点击申请连麦按钮时调用）
- (void)chatroomView_requestJoinLinkMic;

/// 取消连麦申请
- (void)chatroomView_cancelRequestJoinLinkMic;

/// 已连麦时点击连麦按钮，请求显示底部连麦控制视图
- (void)chatroomView_requestShowLinkMicControlView;

/// 点击商品讲解
- (void)chatroomView_didClickCommodityExplained:(PLVCommodityModel *)commodity;

/// 即将展示互动浮层或挂件
- (void)chatroomView_willShowInteractView;

@end

/// 聊天室视图
@interface PLVLWChatroomView : UIView

@property (nonatomic, weak) id<PLVLWChatroomViewDelegate> delegate;

/// 初始化
- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel;
- (instancetype)initWithRoomDataManager:(PLVRoomDataManager *)roomDataManager
                      chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel
                         isPortraitMode:(BOOL)isPortraitMode;

/// 用于聊天重放时，更新聊天回放viewModel的视频时长
- (void)updateDuration:(NSTimeInterval)duration;

/// 用于聊天重放时，回放视频被seek时通知聊天回放viewModel
- (void)playbackTimeChanged;

/// 用于聊天重放时，回放视频信息更新时通知聊天回放viewModel
- (void)playbackVideoInfoDidUpdated;

/// 发送商品点击事件
- (void)sendProductClickedEvent:(PLVCommodityModel *)model;

/// 离开直播间
- (void)leaveLiveRoom;

/// 更新抽奖插件信息
/// @param dataArray 抽奖插件数据
- (void)updateLotteryWidgetViewInfo:(NSArray *)dataArray;

/// 更新福利抽奖插件信息
/// @param dict 福利抽奖插件数据
- (void)updateWelfareLotteryWidgetInfo:(NSDictionary *)dict;

/// 显示公告
/// @param content 公告内容
- (void)showBulletinWithContent:(NSString *)content;

/// 更新播放器显示区域rect
/// @param displayContentRect 播放器显示区域rect
- (void)updateDisplayContentRect:(CGRect)displayContentRect;

/// 更新连麦按钮状态
/// @param linkMicStatus 连麦状态
- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus;

/// 申请连麦（点击连麦按钮时调用）
- (void)requestJoinLinkMic;

/// 横屏底部连麦按钮点击（与竖屏底部栏连麦按钮逻辑一致：已连麦显示控制/申请中显示等待/否则显示申请弹窗）
- (void)handleLinkMicButtonTappedFromLandscape;

/// 设置底部工具栏显隐（无菜单项时隐藏）
- (void)setBottomToolBarVisible:(BOOL)visible;

@end

NS_ASSUME_NONNULL_END
