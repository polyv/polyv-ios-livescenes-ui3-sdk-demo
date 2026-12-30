//
//  PLVLWRedPacketWidgetView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWRedPacketWidgetView.h"
#import "PLVLWUtils.h"
#import "PLVMultiLanguageManager.h"

@interface PLVLWRedPacketWidgetView ()

/// 数据
@property (nonatomic, assign) PLVRedpackMessageType redpackType; // 红包类型

@end

@implementation PLVLWRedPacketWidgetView


#pragma mark - [ Life Cycle ]

- (instancetype)init {
    self = [super initWithImage:[PLVLWUtils imageForWatchResource:@"plvlw_widget_btn_red_packet"] text:PLVLocalizedString(@"红包")];
    if (self) {
        self.redpackType = PLVRedpackMessageTypeUnknown;

        typeof(self) __weak weakSelf = self;
        self.tapAction = ^{
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(PLVLWRedPacketWidgetViewDidTap:)]) {
                [weakSelf.delegate PLVLWRedPacketWidgetViewDidTap:weakSelf];
            }
        };
    }
    return self;
}

#pragma mark - [ Public Method ]
- (void)showWithRedpackMessageType:(PLVRedpackMessageType)redpackMessageType delayTime:(NSInteger)delayTime {
    self.redpackType = redpackMessageType;

    UIImage *image = [self redpackImageWithRedpackType:redpackMessageType];
    self.imageView.image = image;
    self.textLabel.text =  [self countDownStringWithDelayTime:delayTime];
}

#pragma mark - [ Private Method ]

- (UIImage *)redpackImageWithRedpackType:(PLVRedpackMessageType)type {
    UIImage *image = nil;
    switch (type) {
        case PLVRedpackMessageTypeUnknown:
            image = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_widget_btn_red_packet")];
            break;
        case PLVRedpackMessageTypeAliPassword:
            image = [PLVLWUtils imageForWatchResource:PLVLocalizedString(@"plvlw_widget_btn_password_red_packet")];
            break;
    }
    return image;
}

- (NSString *)countDownStringWithDelayTime:(NSInteger)delayTime {
    if (delayTime <= 0 && self.redpackType == PLVRedpackMessageTypeAliPassword) {
        return PLVLocalizedString(@"口令红包");
    } else if (delayTime <= 0 && self.redpackType == PLVRedpackMessageTypeUnknown) {
        return PLVLocalizedString(@"红包");
    } else if (delayTime < 60) {
        NSString *string = [NSString stringWithFormat:@"00:%02zd", delayTime];
        return string;
    } else if (delayTime < 3600) {
        NSInteger min = delayTime / 60;
        NSInteger sec = delayTime % 60;
        NSString *string = [NSString stringWithFormat:@"%02zd:%02zd", min, sec];
        return string;
    } else {
        return @"59:59";
    }
}

@end
