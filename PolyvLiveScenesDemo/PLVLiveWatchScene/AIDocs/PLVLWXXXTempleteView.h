//
//  PLVLWXXXTempleteView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/23.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWXXXTempleteView;

@protocol PLVLWXXXTempleteViewDelegate <NSObject>


@end

@interface PLVLWXXXTempleteView : UIView

@property (nonatomic, strong) id<PLVLWXXXTempleteViewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
