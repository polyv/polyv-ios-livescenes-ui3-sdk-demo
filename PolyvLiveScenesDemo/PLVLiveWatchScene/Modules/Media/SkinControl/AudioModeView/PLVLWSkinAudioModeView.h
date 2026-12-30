//
//  PLVLWSkinAudioModeView.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/5/11.
//  Copyright © 2025 PLV. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class PLVLWSkinAudioModeView;

@protocol PLVLWSkinAudioModeViewDelegate <NSObject>

- (void)plvLWSkinAudioModeView_switchVideoMode:(PLVLWSkinAudioModeView *)audioModeView;

@end

@interface PLVLWSkinAudioModeView : UIView

@property (nonatomic, weak) id<PLVLWSkinAudioModeViewDelegate> delegate;
@property (nonatomic, strong, readonly) UIButton *switchButton;

- (void)setCoverUrl:(nullable NSString *)url;
- (void)startRotate;
- (void)stopRotate;

@end

NS_ASSUME_NONNULL_END
