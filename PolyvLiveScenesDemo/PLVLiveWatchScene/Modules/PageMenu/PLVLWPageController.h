//
//  PLVLWPageController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVRoomData;

@interface PLVLWPageController : UIViewController

@property (nonatomic, strong, readonly) NSMutableArray *titles;
@property (nonatomic, strong, readonly) NSMutableArray *controllers;

/// 初始化
- (instancetype)initWithRoomData:(PLVRoomData *)roomData;

- (void)setTitles:(NSArray<NSString *> *)titles controllers:(NSArray<UIViewController *> *)controllers;

- (void)scrollEnable:(BOOL)enable;

@end

NS_ASSUME_NONNULL_END
