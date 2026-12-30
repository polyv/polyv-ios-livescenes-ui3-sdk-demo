//
//  PLVLWEmojiPopupView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/4.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVImageEmotion;

@interface PLVLWEmojiPopupView : UIView

//弹出视图的位置对象 必传
@property (nonatomic, strong) UIView *relyView;
//表情数据模型
@property (nonatomic, strong) PLVImageEmotion *imageEmotion;

///显示弹窗
- (void)showPopupView;

///主动清除弹窗
- (void)dismissView;

@end

NS_ASSUME_NONNULL_END
