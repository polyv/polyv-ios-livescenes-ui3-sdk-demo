//
//  PLVLWSkinDanmuSettingCell.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/28.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol PLVLWSkinDanmuSettingCellDelegate;

/// 弹幕设置视图TableviewCell
@interface PLVLWSkinDanmuSettingCell : UITableViewCell

@property (nonatomic, weak) id <PLVLWSkinDanmuSettingCellDelegate> delegate;

/// 设置标题和对应的节点数据
- (void)setDanmuSpeedCellWithTitle:(NSString *)title
                   scaleValueArray:(NSArray<NSNumber *> *)scaleValueArray
                   scaleTitleArray:(NSArray<NSString *> *)scaleTitleArray
                 defaultScaleIndex:(NSNumber *)defaultScaleIndex;

@end

@protocol PLVLWSkinDanmuSettingCellDelegate <NSObject>

- (void)plvLWSkinDanmuSettingCell:(PLVLWSkinDanmuSettingCell *)cell updateSelectedScaleValue:(NSNumber *)scalevalue;

@end

NS_ASSUME_NONNULL_END
