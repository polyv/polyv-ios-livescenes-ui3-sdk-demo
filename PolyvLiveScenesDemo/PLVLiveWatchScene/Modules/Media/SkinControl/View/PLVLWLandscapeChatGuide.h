//
//  PLVLWLandscapeChatGuide.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/11.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWLandscapeChatGuide;

/// 横屏聊天输入框 代理
@protocol PLVLWLandscapeChatGuideDelegate <NSObject>

@optional
/// 输入区域整体被点击的回调
/// @param chatInput 输入框实例
- (void)plvLWLandscapeChatGuideDidTapInputView:(PLVLWLandscapeChatGuide *)chatInput;

/// 表情按钮被点击的回调
/// @param chatInput 输入框实例
- (void)plvLWLandscapeChatGuideDidTapEmojiButton:(PLVLWLandscapeChatGuide *)chatInput;

@end

@interface PLVLWLandscapeChatGuide : UIView

/// 代理对象
@property (nonatomic, weak) id<PLVLWLandscapeChatGuideDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
