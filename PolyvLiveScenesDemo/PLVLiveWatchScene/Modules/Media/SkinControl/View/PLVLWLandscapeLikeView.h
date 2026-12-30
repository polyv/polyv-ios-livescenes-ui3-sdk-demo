//
//  PLVLWLandscapeLikeView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/3/11.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

@class PLVLWLandscapeLikeView;

@protocol PLVLWLandscapeLikeViewDelegate <NSObject>

- (void)likeViewDidClick:(PLVLWLandscapeLikeView *)likeView;

@end

@interface PLVLWLandscapeLikeView : UIView

@property (nonatomic, weak) id<PLVLWLandscapeLikeViewDelegate> delegate;

// 更新点赞数
- (void)updateLikeCount:(NSInteger)count;

@end
