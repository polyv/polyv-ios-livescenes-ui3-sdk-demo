//
//  PLVLinkMicOnlineUser+LW.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/1/22.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLinkMicOnlineUser+LW.h"
#import <objc/runtime.h>

@implementation PLVLinkMicOnlineUser (LW)

- (PLVLWLinkMicCanvasView *)canvasView {
    return objc_getAssociatedObject(self, _cmd);
}

- (void)setCanvasView:(PLVLWLinkMicCanvasView *)canvasView{
    objc_setAssociatedObject(self, @selector(canvasView), canvasView, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end
