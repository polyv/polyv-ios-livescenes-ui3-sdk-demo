//
//  PLVLWChatroomPlaybackViewModel.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "PLVChatroomPlaybackPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@protocol PLVLWChatroomPlaybackViewModelDelegate, PLVLWChatroomPlaybackDelegate;

/// 聊天重放viewModel
@interface PLVLWChatroomPlaybackViewModel : NSObject

#pragma mark 可配置属性

@property (nonatomic, weak) id<PLVLWChatroomPlaybackDelegate> delegate;

#pragma mark 只读属性

/// 频道号
@property (nonatomic, copy, readonly) NSString *channelId;
/// 当场回放场次id
@property (nonatomic, copy, readonly) NSString *sessionId;
/// 当场回放视频id
@property (nonatomic, copy, readonly) NSString *videoId;
/// 是否按视频播放进度同步回放聊天
@property (nonatomic, assign, readonly) BOOL isReplayMode;
/// 聊天重放common层presenter
@property (nonatomic, strong, readonly) PLVChatroomPlaybackPresenter *presenter;
/// 公聊消息数组
@property (nonatomic, strong, readonly) NSMutableArray <PLVChatModel *> *chatArray;

#pragma mark 方法

/// 初始化方法
/// @param channelId 频道号
/// @param sessionId 当场回放的场次id
/// @param isReplayMode 是否按视频播放进度同步回放聊天
- (instancetype)initWithChannelId:(NSString *)channelId sessionId:(NSString *)sessionId videoId:(NSString *)videoId isReplayMode:(BOOL)isReplayMode;

/// 获取/更新回放视频时长
- (void)updateDuration:(NSTimeInterval)duration;

/// 回放视频发生seek
- (void)playbakTimeChanged;

/// 下拉加载更多历史消息
- (void)loadMoreMessages;

/// 清理聊天消息数组以及弹幕数组，并触发回调'-clearMessageForPlaybackViewModel:'
- (void)clear;

/// 增加监听者
/// @param delegate 待增加的监听者
/// @param delegateQueue 执行回调的队列
- (void)addUIDelegate:(id<PLVLWChatroomPlaybackViewModelDelegate>)delegate delegateQueue:(dispatch_queue_t)delegateQueue;

/// 移除监听者
/// @param delegate 待移除的监听者
- (void)removeUIDelegate:(id<PLVLWChatroomPlaybackViewModelDelegate>)delegate;

/// 移除所有监听者
- (void)removeAllUIDelegates;

@end

/// 主页监听的单监听协议
@protocol PLVLWChatroomPlaybackDelegate <NSObject>

/// 每0.2秒触发一次，用来定时获取当前视频播放时间
- (NSTimeInterval)currentPlaybackTimeForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

/// 收到评论上墙消息的回调
/// @param model 消息模型
/// @param show 是否需要展示评论上墙视图
- (void)didReceiveSpeakTopMessageChatModel:(PLVChatModel *)model
                            showPinMsgView:(BOOL)show
                 chatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

@optional

/// 收到需要按回放时间展示的弹幕内容
- (void)didReceiveDanmuContent:(NSString *)content chatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

@end

@protocol PLVLWChatroomPlaybackViewModelDelegate <NSObject>

@optional

/// 调用clear方法触发
- (void)clearMessageForPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

/// 首次获取回放数据的分段信息后触发
/// @param success YES-已获取到回放数据分段信息 NO-获取数据失败或获取到的数据为空
- (void)loadMessageInfoSuccess:(BOOL)success playbackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

/// 随着回放时间进度的推移，出现新的聊天消息时触发
- (void)didReceiveNewMessagesForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

/// 回放视频被seek时触发，此时内存中的聊天数组会被清空
- (void)didMessagesRefreshedForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

/// 下拉加载更多消息时触发，或者在回放视频被seek，自动加载历史消息时触发
- (void)didLoadMoreHistoryMessagesForChatroomPlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)viewModel;

@end

NS_ASSUME_NONNULL_END
