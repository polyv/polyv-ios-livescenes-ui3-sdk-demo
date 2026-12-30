//
//  PLVLWEmojiSelectView.h
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/4.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

/// PLVLWEmojiSelectToolMode 模式 - 不同模式表情包含的内容不同，同时高度也有区别
typedef NS_ENUM(NSInteger, PLVLWEmojiSelectToolMode) {
    PLVLWEmojiSelectToolModeDefault,     // 默认模式：包含图片表情和大黄脸表情
    PLVLWEmojiSelectToolModeSimple,      // 简单模式：只有大黄脸表情
};

@class PLVEmoticon, PLVImageEmotion;

typedef void (^PLVCollectionViewDidSelectBlock)(NSInteger index);

@protocol PLVLWEmojiSelectViewDelegate <NSObject>

@required

- (void)selectEmoji:(PLVEmoticon *)emojiModel;

- (void)selectImageEmotions:(PLVImageEmotion *)emojiModel;

- (void)deleteEmoji;

- (void)sendEmoji;

@end

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWEmojiSelectView : UIView

@property (nonatomic, weak) id<PLVLWEmojiSelectViewDelegate> delegate;
///键盘的图片表情
@property (nonatomic, strong) NSArray *imageEmotions;
/// 表情工具栏模式，可动态设置
@property (nonatomic, assign) PLVLWEmojiSelectToolMode emojiMode;

/// 初始化方法
/// @param mode 初始模式，可通过 emojiMode 属性后续修改
- (instancetype)initWithMode:(PLVLWEmojiSelectToolMode)mode;

@end

@interface PLVLWDefaultEmojiSelectView : UIView

@property (nonatomic, strong) NSArray *faces;

@property (nonatomic, copy) PLVCollectionViewDidSelectBlock selectItemBlock;

@end

@interface PLVLWCustomEmojiSelectView : UIView

@property (nonatomic, strong) NSArray *imageEmotions;

@property (nonatomic, copy) PLVCollectionViewDidSelectBlock selectItemBlock;

@end

@interface PLVLWEmojiCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *imageView;

@end

@interface PLVLWCustomEmojiCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *imageView;

@property (nonatomic, strong) UILabel *titleLabel;

@property (nonatomic, strong) PLVImageEmotion *imageEmotion;

@end


NS_ASSUME_NONNULL_END
