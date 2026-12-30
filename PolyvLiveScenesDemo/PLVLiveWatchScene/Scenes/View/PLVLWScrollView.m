//
//  PLVLWScrollView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/7.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWScrollView.h"
#import "PLVLWTopToolPopupView.h"

@implementation PLVLWScrollView

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event{

    for (UIView *overlayView in self.overlayPassthroughViews) {
        if (!overlayView ||
            overlayView.hidden ||
            overlayView.alpha <= 0.01 ||
            !overlayView.userInteractionEnabled ||
            !overlayView.superview) {
            continue;
        }
        CGPoint pointInOverlay = [self convertPoint:point toView:overlayView];
        UIView *overlayHitView = [overlayView hitTest:pointInOverlay withEvent:event];
        if (overlayHitView) {
            return nil;
        }
    }

    UIView *hitView = [super hitTest:point withEvent:event];

    // 参考电商场景：广告播放中命中播放器皮肤区域时，优先将触摸转发给播放器显示层子视图（广告视图）
    if (self.advertPlaying &&
        self.playerDisplayView.alpha > 0 &&
        ![hitView isKindOfClass:[PLVLWTopToolPopupView class]] &&
        CGRectContainsPoint(self.skipSkinRect, point)) {
        for (NSInteger i = self.playerDisplayView.subviews.count - 1; i >= 0; i--) {
            UIView *subview = self.playerDisplayView.subviews[i];
            CGPoint pointInSubview = [self convertPoint:point toView:subview];
            UIView *playerHitView = [subview hitTest:pointInSubview withEvent:event];
            if (playerHitView) {
                return playerHitView;
            }
        }
    }

    if (![hitView isKindOfClass:[PLVLWTopToolPopupView class]] &&
         CGRectContainsPoint(self.skipSkinRect, point)){
        return nil;
    }

    return hitView;
}

@end
