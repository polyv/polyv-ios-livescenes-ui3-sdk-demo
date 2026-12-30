//
//  PLVLWKeyboardToolView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/26.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWBottomToolAreaView.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, PLVLWKeyboardToolState) {
    PLVLWKeyboardToolStateNormal,       // 未弹出任何面板
    PLVLWKeyboardToolStateKeyboard,   // 弹出【系统键盘面板】
    PLVLWKeyboardToolStateEmojiboard, // 弹出【emoji 选择面板】
};

@class PLVLWKeyboardToolView, PLVChatModel;

@protocol  PLVLWKeyboardToolViewDelegate <NSObject>

/// 面板弹出弹入回调
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView popBoard:(BOOL)show;

/// 发送消息文本
/// @param text 消息文本
/// @param replyModel 引用回复消息，可为空
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView sendText:(NSString *)text replyModel:(PLVChatModel * _Nullable)replyModel;

/// 输入框工具视图模式改变
/// @param mode 当前输入框工具视图模式
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView keyboardToolModeChanged:(PLVLWKeyboardToolMode)mode;

/// 发送图片表情消息
- (void)keyboardToolView:(PLVLWKeyboardToolView *)toolView
      sendImageEmotionId:(NSString *)imageId
                imageUrl:(NSString *)imageUrl;

/// 唤起发送图片
- (void)keyboardToolViewWannaSendImage:(PLVLWKeyboardToolView *)toolView;

@end

@interface PLVLWKeyboardToolView : UIView

@property (nonatomic, weak) id<PLVLWKeyboardToolViewDelegate> delegate;

/// 是否启用聊天室键盘 只对公聊有效
@property (nonatomic, assign) BOOL enabledKeyboardTool;
/// 是否开启提问功能【默认不开启】
@property (nonatomic, assign) BOOL enableAskQuestion;
/// 是否开启发送图片功能
@property (nonatomic, assign) BOOL enableSendImage;

/// 当前键盘的状态
@property (nonatomic, assign, readonly) PLVLWKeyboardToolMode keyboardToolMode;
/// 激活键盘的Y坐标
@property (nonatomic, assign, readonly) CGFloat activatedKeyboardToolRectY;
/// 键盘是否处于激活状态
@property (nonatomic, assign, readonly) BOOL keyboardActivated;

///键盘的图片表情
@property (nonatomic, strong) NSArray *imageEmotions;

@property (nonatomic, weak) UIView *messageView;


/// 切换键盘对应的类型
- (void)switchKeyboardToolMode:(PLVLWKeyboardToolMode)keyboardToolMode;

/// 加载视图，调用该方代替 'addSubview:'
- (void)addTextViewToParentView:(UIView *)parentView;
/// 更新布局
- (void)updateTextViewFrame:(CGRect)rect;

/// 回复某条消息
- (void)replyChatModel:(PLVChatModel *)model;

- (void)changePlaceholderText:(NSString *)text;

- (void)popBoardWithNeedShowEmoji:(BOOL)needShowEmoji;

@end

NS_ASSUME_NONNULL_END
