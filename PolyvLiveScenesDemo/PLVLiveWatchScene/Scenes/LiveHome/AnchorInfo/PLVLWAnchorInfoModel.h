//
//  PLVLWAnchorInfoModel.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/24.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PLVLWAnchorInfoModel : NSObject

@property (nonatomic, copy) NSString *avatarUrl; // Anchor's avatar image URL
@property (nonatomic, copy) NSString *anchorName; // Anchor's display name
@property (nonatomic, assign) NSInteger viewCount; // Number of viewers

@end

NS_ASSUME_NONNULL_END
