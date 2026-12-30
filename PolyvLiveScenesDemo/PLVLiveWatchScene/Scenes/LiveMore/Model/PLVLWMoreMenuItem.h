//
//  PLVLWMoreMenuItem.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/5/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWMoreMenuItem : NSObject

@property (nonatomic, copy) NSString *title;

@property (nonatomic, copy) NSString *selectedTitle;

@property (nonatomic, strong) NSString *iconImageName;

@property (nonatomic, copy) NSString *iconURLString;

@property (nonatomic, strong) NSString *selectedIconImageName;

@property (nonatomic, getter=isSelected) BOOL selected;

@end

NS_ASSUME_NONNULL_END
