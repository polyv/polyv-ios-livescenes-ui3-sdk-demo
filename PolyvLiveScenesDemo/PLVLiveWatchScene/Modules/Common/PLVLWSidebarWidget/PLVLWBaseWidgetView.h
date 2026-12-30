//
//  PLVLWBaseWidgetView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^PLVLWBaseWidgetTapAction)(void); // 定义点击事件的 block 类型

@interface PLVLWBaseWidgetView : UIView

@property (nonatomic, copy) PLVLWBaseWidgetTapAction tapAction; // 点击事件的 block
@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UILabel *textLabel;

- (instancetype)initWithImageUrl:(NSString * _Nullable)imageUrl defaultImage:(UIImage *)defaultImage text:(NSString *)text;
- (instancetype)initWithImage:(UIImage *)image text:(NSString *)text;
- (instancetype)initWithImageUrl:(NSString * _Nullable)imageUrl defaultImage:(UIImage *)defaultImage text:(NSString *)text badge:(NSInteger)badge;
- (instancetype)initWithImage:(UIImage *)image text:(NSString *)text badge:(NSInteger)badge;

@end

NS_ASSUME_NONNULL_END
