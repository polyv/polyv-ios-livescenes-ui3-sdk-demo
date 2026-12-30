//
//  PLVLWPageViewCell.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWPageViewCell : UICollectionViewCell

@property (nonatomic, assign) BOOL clicked;

@property (strong, nonatomic) UILabel *titleLabel;

@property (strong, nonatomic) UIView *indicatorView;
@end

NS_ASSUME_NONNULL_END
