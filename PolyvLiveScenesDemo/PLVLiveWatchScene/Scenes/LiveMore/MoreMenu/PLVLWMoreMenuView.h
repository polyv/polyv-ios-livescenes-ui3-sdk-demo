//
//  PLVLWMoreMenuView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWBottomPopupBaseView.h"
#import "PLVLWMoreMenuItem.h"

NS_ASSUME_NONNULL_BEGIN



@class PLVLWMoreMenuView;

@protocol PLVLWMoreMenuViewDelegate <NSObject>

@required

- (NSArray<PLVLWMoreMenuItem *> *)dataSourceOfMoreMenuView:(PLVLWMoreMenuView *)moreMenuView;

- (void)moreMenuView:(PLVLWMoreMenuView *)moreMenuView didSelectItem:(PLVLWMoreMenuItem *)item;

@end

@interface PLVLWMoreMenuView : PLVLWBottomPopupBaseView

@property (nonatomic, weak) id<PLVLWMoreMenuViewDelegate> delegate;

// 移除原来的子视图
- (void)removeMoreViewItems;

- (void)reloadData;

@end

NS_ASSUME_NONNULL_END
