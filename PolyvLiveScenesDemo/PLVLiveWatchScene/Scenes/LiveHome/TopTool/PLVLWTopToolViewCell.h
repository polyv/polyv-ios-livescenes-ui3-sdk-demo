//
//  PLVLWTopToolViewCell.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/24.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

@class PLVLWTopToolModel;

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWTopToolViewCell : UICollectionViewCell

/// Configure cell with model
/// @param model Top tool model instance
- (void)configureWithModel:(PLVLWTopToolModel *)model;

@end

NS_ASSUME_NONNULL_END
