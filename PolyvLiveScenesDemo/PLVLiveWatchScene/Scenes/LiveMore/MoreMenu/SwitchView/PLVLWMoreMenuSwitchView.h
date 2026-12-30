//
//  PLVLWMoreMenuSwitchView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVLWBottomPopupBaseView.h"

NS_ASSUME_NONNULL_BEGIN

@class PLVLWMoreMenuSwitchView;

@protocol PLVLWMoreMenuSwitchViewDelegate <NSObject>

- (NSArray<NSString *> *)dataSourceOfSwitchView:(PLVLWMoreMenuSwitchView *)switchView;

@optional

- (void)moreMenuSwitchView:(PLVLWMoreMenuSwitchView *)switchView
        didSelectedIndex:(NSUInteger)selectedIndex
            selectedItem:(NSString *)selectedItem;

@end

/// 切换视图
@interface PLVLWMoreMenuSwitchView : PLVLWBottomPopupBaseView

@property (nonatomic, weak) id<PLVLWMoreMenuSwitchViewDelegate> delegate;

@property (nonatomic, strong) NSString *title;

@property (nonatomic, assign) NSUInteger selectedIndex;

- (void)reloadData;

@end

NS_ASSUME_NONNULL_END
