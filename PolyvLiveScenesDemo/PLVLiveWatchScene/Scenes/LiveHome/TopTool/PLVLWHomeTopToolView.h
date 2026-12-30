//
//  PLVLWHomeTopToolView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWTopToolModel.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWHomeTopToolView;

@protocol PLVLWHomeTopToolViewDelegate <NSObject>

- (void)topToolAreaView:(PLVLWHomeTopToolView *)toolAreaView didSelectItem:(PLVLWTopToolModel *)model;

@end

@interface PLVLWHomeTopToolView : UIView
@property (nonatomic, weak) id<PLVLWHomeTopToolViewDelegate> delegate;

/// 数据源
- (void)addTopToolModels:(NSArray<PLVLWTopToolModel *> *)topToolModels;

@end

NS_ASSUME_NONNULL_END
