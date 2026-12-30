//
//  PLVLWSkinView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/2/7.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWSkinView.h"
#import "DocumentTool/PLVLWDocumentPageTool.h"

@implementation PLVLWSkinView

#pragma mark -- lifecycle

- (instancetype)initWithRoomData:(PLVRoomData *)roomData {
    self = [super initWithRoomData:roomData];
    if (self && self.skinViewType == PLVLWBaseSkinViewTypePlayback) {
        // 回放模式：隐藏直播专用刷新按钮，添加进度条相关控件
        self.refreshButton.hidden = YES;
        [self addSubview:self.currentTimeLabel];
        [self addSubview:self.durationLabel];
        [self addSubview:self.progressSlider];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

    CGFloat viewWidth = self.bounds.size.width;
    CGFloat viewHeight = self.bounds.size.height;

    if (self.skinViewType == PLVLWBaseSkinViewTypePlayback) {
        if (self.isVerticalVideo) {
            // 竖屏视频回放：只显示进度条 + 时间标签，隐藏所有操作按钮
            self.playButton.hidden = YES;
            self.danmuButton.hidden = YES;
            self.fullScreenButton.hidden = YES;

            // 进度条紧贴皮肤底部
            CGFloat sliderH = 20;
            CGFloat sliderY = viewHeight - 14 - sliderH;
            CGFloat timeLabelW = 44;
            CGFloat timeLabelH = 14;
            CGFloat timeLabelY = sliderY + (sliderH - timeLabelH) / 2.0;

            CGFloat shadowLayerH = sliderH + 14 + 10;
            self.bottomShadowLayer.frame = CGRectMake(0, viewHeight - shadowLayerH, viewWidth, shadowLayerH);

            self.currentTimeLabel.frame = CGRectMake(16, timeLabelY, timeLabelW, timeLabelH);
            self.durationLabel.frame = CGRectMake(viewWidth - 16 - timeLabelW, timeLabelY, timeLabelW, timeLabelH);
            self.durationLabel.textAlignment = NSTextAlignmentRight;

            CGFloat sliderX = CGRectGetMaxX(self.currentTimeLabel.frame) + 4;
            CGFloat sliderMaxX = CGRectGetMinX(self.durationLabel.frame) - 4;
            self.progressSlider.frame = CGRectMake(sliderX, sliderY, sliderMaxX - sliderX, sliderH);

            CGFloat documentToolHeight = 36.0;
            CGFloat documentToolPadding = 6.0;
            CGFloat documentToolWidth = self.documentPageTool.viewWidth;
            self.documentPageTool.frame = CGRectMake((viewWidth - documentToolWidth) / 2.0,
                                                     CGRectGetMinY(self.progressSlider.frame) - documentToolHeight - documentToolPadding,
                                                     documentToolWidth,
                                                     documentToolHeight);
        } else {
            // 宽屏视频回放：进度条 + 时间标签 + 控制按钮均显示
            self.playButton.hidden = NO;
            self.danmuButton.hidden = NO;
            self.fullScreenButton.hidden = NO;

            CGFloat shadowLayerH = 80;
            CGFloat shadowStartY = viewHeight - shadowLayerH;
            self.bottomShadowLayer.frame = CGRectMake(0, shadowStartY, viewWidth, shadowLayerH);

            // 控制按钮行 (距底部 14pt，按钮高 30)
            CGFloat btnY = viewHeight - 14 - 30;
            CGFloat btnSize = 30;

            self.playButton.frame = CGRectMake(16, btnY, btnSize, btnSize);
            self.fullScreenButton.frame = CGRectMake(viewWidth - 16 - btnSize, btnY, btnSize, btnSize);
            self.danmuButton.frame = CGRectMake(CGRectGetMinX(self.fullScreenButton.frame) - btnSize - 8, btnY, btnSize, btnSize);

            // 进度条行 (控制按钮行上方 6pt)
            CGFloat sliderH = 20;
            CGFloat sliderY = btnY - 6 - sliderH;
            CGFloat timeLabelW = 44;
            CGFloat timeLabelH = 14;
            CGFloat timeLabelY = sliderY + (sliderH - timeLabelH) / 2.0;

            self.currentTimeLabel.frame = CGRectMake(16, timeLabelY, timeLabelW, timeLabelH);
            self.durationLabel.frame = CGRectMake(viewWidth - 16 - timeLabelW, timeLabelY, timeLabelW, timeLabelH);
            self.durationLabel.textAlignment = NSTextAlignmentRight;

            CGFloat sliderX = CGRectGetMaxX(self.currentTimeLabel.frame) + 4;
            CGFloat sliderMaxX = CGRectGetMinX(self.durationLabel.frame) - 4;
            self.progressSlider.frame = CGRectMake(sliderX, sliderY, sliderMaxX - sliderX, sliderH);

            CGFloat documentToolHeight = 36.0;
            CGFloat documentToolPadding = 6.0;
            CGFloat documentToolWidth = self.documentPageTool.viewWidth;
            self.documentPageTool.frame = CGRectMake((viewWidth - documentToolWidth) / 2.0,
                                                     CGRectGetMinY(self.fullScreenButton.frame) - documentToolHeight - documentToolPadding,
                                                     documentToolWidth,
                                                     documentToolHeight);
        }
    } else {
        // 直播布局
        CGFloat shadowLayerH = 70;
        CGFloat start_x = 0;
        CGFloat start_y = viewHeight - shadowLayerH;
        self.bottomShadowLayer.frame = CGRectMake(start_x, start_y, viewWidth, shadowLayerH);

        start_x = 16;
        start_y += 20;
        self.playButton.frame = CGRectMake(start_x, start_y, 30, 30);

        start_x = CGRectGetMaxX(self.playButton.frame) + 16;
        self.refreshButton.frame = CGRectMake(start_x, start_y, 30, 30);

        start_x = viewWidth - 30 - 16;
        self.fullScreenButton.frame = CGRectMake(start_x, start_y, 30, 30);

        start_x = CGRectGetMinX(self.fullScreenButton.frame) - 30 - 16;
        self.danmuButton.frame = CGRectMake(start_x, start_y, 30, 30);

        CGFloat documentToolHeight = 36.0;
        CGFloat documentToolPadding = 6.0;
        CGFloat documentToolWidth = self.documentPageTool.viewWidth;
        self.documentPageTool.frame = CGRectMake((viewWidth - documentToolWidth) / 2.0,
                                                 CGRectGetMinY(self.fullScreenButton.frame) - documentToolHeight - documentToolPadding,
                                                 documentToolWidth,
                                                 documentToolHeight);
    }
}

@end
