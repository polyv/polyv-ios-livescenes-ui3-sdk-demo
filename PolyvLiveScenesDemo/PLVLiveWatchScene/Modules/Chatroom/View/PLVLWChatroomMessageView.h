//
//  PLVLWChatroomMessageView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/23.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// 聊天室消息类型
typedef NS_ENUM(NSInteger, PLVLWChatroomMessageViewType) {
    PLVLWChatroomMessageViewTypeNormal,     // 正常聊天消息
    PLVLWChatroomMessageViewTypeAskQuestion,   // 提问聊天消息
};

@class PLVLWChatroomMessageView, PLVChatModel, PLVLWChatroomPlaybackViewModel;
@class PLVRoomData, PLVLWChatroomViewModel;

@protocol PLVLWChatroomMessageViewDelegate <NSObject>

@optional

/// 需要回复消息的回调
/// @param replyModel 引用回复消息，可为空
- (void)chatroomMessageView:(PLVLWChatroomMessageView *)messageView replyChatModel:(PLVChatModel * _Nullable)replyModel;

/// 聊天室消息视图类型改变的回调
/// @param messageView 聊天室消息视图
/// @param type 消息视图类型
- (void)chatroomMessageView:(PLVLWChatroomMessageView *)messageView messageViewTypeChanged:(PLVLWChatroomMessageViewType)type;

// 在点击超过500字符的长文本消息时会执行此回调
/// @param model 需要展示完整文本的长文本消息数据模型
- (void)chatroomMessageView:(PLVLWChatroomMessageView *)messageView alertLongContentMessage:(PLVChatModel *)model;

/// 点击打赏消息的回调
- (void)chatroomMessageViewDidTapReward:(PLVLWChatroomMessageView *)messageView;

@end

@interface PLVLWChatroomMessageView : UIView

@property (nonatomic, weak) id<PLVLWChatroomMessageViewDelegate> delegate;

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData chatRoomViewModel:(PLVLWChatroomViewModel *)viewModel;

/// 聊天室消息视图类型
@property (nonatomic, assign, readonly) PLVLWChatroomMessageViewType messageViewType;

/// 切换聊天室消息视图类型
- (void)switchMessageViewType:(PLVLWChatroomMessageViewType)type;

- (void)updatePlaybackViewModel:(PLVLWChatroomPlaybackViewModel *)playbackViewModel;

/// 滚动到底部并更新新消息提示状态
- (void)scrollsToBottom;

/// 当frame发生变化时调用，用于更新显示状态
- (void)frameDidChange;

/// 强制隐藏pageControlView
- (void)forceHidePageControlView;

/// 恢复pageControlView的显示状态（由messageView判断是否应该显示）
- (void)restorePageControlViewVisibility;

@end

NS_ASSUME_NONNULL_END
