//
//  PLVLWPlaybackListViewCell.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <PLVLiveScenesSDK/PLVPlaybackListModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWPlaybackListViewCell : UITableViewCell

/// 回放数据模型
@property (nonatomic, weak) PLVPlaybackVideoModel *playbackVideo;

@end

NS_ASSUME_NONNULL_END
