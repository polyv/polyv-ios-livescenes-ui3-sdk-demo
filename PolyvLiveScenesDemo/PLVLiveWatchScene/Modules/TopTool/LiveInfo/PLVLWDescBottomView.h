//
//  PLVLWDescBottomView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// WebView 内容高度变化时的回调，用于外层 ScrollView 更新 contentSize
typedef void(^PLVLWDescBottomViewContentHeightBlock)(CGFloat contentHeight);

@interface PLVLWDescBottomView : UIView

@property (nonatomic, copy) NSString *content;

/// WebView 内容加载完成并计算出高度后的回调
@property (nonatomic, copy, nullable) PLVLWDescBottomViewContentHeightBlock contentHeightDidChangeBlock;

@end

NS_ASSUME_NONNULL_END
