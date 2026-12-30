//
//  PLVTabPageController.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/5/9.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVTabPageController : UIViewController

@property (nonatomic, strong, readonly) NSMutableArray *titles;
@property (nonatomic, strong, readonly) NSMutableArray *controllers;

- (void)setTitles:(NSArray<NSString *> *)titles controllers:(NSArray<UIViewController *> *)controllers;

- (void)scrollEnable:(BOOL)enable;

@end

NS_ASSUME_NONNULL_END
