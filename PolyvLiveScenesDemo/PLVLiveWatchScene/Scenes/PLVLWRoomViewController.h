//
//  PLVLWRoomViewController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/13.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWRoomViewController : UIViewController

/// 横屏或竖屏 布局模版 YES：竖屏布局
/// 具体规则：以手机端传递的布局类型为准
/// 对于横屏布局：如果没有横屏展示的菜单项，则转为竖屏布局
@property (nonatomic, assign) BOOL isPortraitLayout;

/// 初始化
///
- (instancetype)initWithChannelId:(NSString *)channelId;

/// 退出并清理当前直播控制器（用于多会场跳转）
- (void)exitCleanCurrentLiveController;

@end

NS_ASSUME_NONNULL_END
