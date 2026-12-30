//
//  PLVLWMultiMeetingViewCell.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/19.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PLVMultiMeetingManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWMultiMeetingViewCell : UITableViewCell

@property (nonatomic, weak) PLVMultiMeetingModel *model;
@property (nonatomic, assign) NSInteger index;

@end

NS_ASSUME_NONNULL_END
