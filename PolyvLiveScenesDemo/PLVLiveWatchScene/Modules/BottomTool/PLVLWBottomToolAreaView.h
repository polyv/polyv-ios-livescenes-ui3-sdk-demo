//
//  PLVLWBottomToolAreaView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLinkMicPresenter.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, PLVLWKeyboardToolMode) {
    PLVLWKeyboardToolModeNormal, // 正常聊天输入框
    PLVLWKeyboardToolModeAskQuestion, // 提问聊天输入框
};

@class PLVLWBottomToolAreaView;

@protocol PLVLWBottomToolAreaViewDelegate <NSObject>

- (void)bottomToolAreaViewDidTapChatButton:(PLVLWBottomToolAreaView *)bottomToolAreaView needShowEmoji:(BOOL)needShowEmoji;
- (void)bottomToolAreaView:(PLVLWBottomToolAreaView *)bottomToolAreaView didChangeKeyboardType:(PLVLWKeyboardToolMode)keyboardType;
- (void)bottomToolAreaViewDidTapMoreButton:(PLVLWBottomToolAreaView *)bottomToolAreaView;
- (void)bottomToolAreaViewDidTapLinkMicButton:(PLVLWBottomToolAreaView *)bottomToolAreaView;
- (void)bottomToolAreaViewDidTapRewardButton:(PLVLWBottomToolAreaView *)bottomToolAreaView;
- (void)bottomToolAreaViewDidTapLikeButton:(PLVLWBottomToolAreaView *)bottomToolAreaView;
- (void)bottomToolAreaViewDidTapShoppingCartButton:(PLVLWBottomToolAreaView *)bottomToolAreaView;
- (void)bottomToolAreaViewDidTapPlaybackButton:(PLVLWBottomToolAreaView *)bottomToolAreaView;

@end

@interface PLVLWBottomToolAreaView : UIView

@property (nonatomic, weak) id<PLVLWBottomToolAreaViewDelegate> delegate;

@property (nonatomic, assign) NSUInteger likeCount;

@property (nonatomic, strong, readonly) UILabel *likeCountLabel; // 点赞数量视图

/// 是否开启提问功能【默认不开启】
@property (nonatomic, assign) BOOL enableAskQuestion;
/// 是否开启连麦功能
@property (nonatomic, assign) BOOL enableLinkMic;
/// 是否开启打赏功能
@property (nonatomic, assign) BOOL enableReward;
/// 是否开启点赞功能
@property (nonatomic, assign) BOOL enableLike;
/// 是否开启商品库功能
@property (nonatomic, assign) BOOL enableShoppingCart;
/// 是否开启回放列表功能
@property (nonatomic, assign) BOOL enablePlayback;

/// 更新连麦按钮状态
/// @param linkMicStatus 连麦状态 (PLVLinkMicStatus_NotOpen:默认, PLVLinkMicStatus_Waiting:申请中, PLVLinkMicStatus_Joined:连麦中)
- (void)updateLinkMicButtonStatus:(PLVLinkMicStatus)linkMicStatus;

@property (nonatomic, assign, readonly) PLVLWKeyboardToolMode keyboardToolMode;

- (void)updateKeyboardToolMode:(PLVLWKeyboardToolMode)keyboardToolMode;

- (void)changeCloseRoomStatus:(BOOL)closeRoom;



@end

NS_ASSUME_NONNULL_END
