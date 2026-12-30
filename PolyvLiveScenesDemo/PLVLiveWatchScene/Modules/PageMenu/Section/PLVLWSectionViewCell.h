//
//  PLVLWSectionViewCell.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVLivePlaybackSectionModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWSectionViewCell : UITableViewCell

/// 回放数据模型
@property (nonatomic, weak) PLVLivePlaybackSectionModel *section;

@end

NS_ASSUME_NONNULL_END
