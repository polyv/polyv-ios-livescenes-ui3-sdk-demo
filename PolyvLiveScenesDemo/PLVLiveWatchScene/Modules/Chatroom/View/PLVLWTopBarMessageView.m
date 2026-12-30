//
//  PLVLWTopBarMessageView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2024/12/24.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWTopBarMessageView.h"

@interface PLVLWTopBarMessageView ()

@property (nonatomic, strong) UILabel *messageLabel;

@end

@implementation PLVLWTopBarMessageView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.messageLabel = [[UILabel alloc] init];
        self.messageLabel.textColor = UIColor.whiteColor;
        self.messageLabel.textAlignment = NSTextAlignmentLeft;
        self.messageLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:12];
        self.messageLabel.numberOfLines = 1;
        self.messageLabel.layer.cornerRadius = 5;
        [self addSubview:self.messageLabel];
    }
    return self;
}

-(void)layoutSubviews {
    [super layoutSubviews];
    self.messageLabel.frame = CGRectMake(15, 0, CGRectGetWidth(self.bounds)-15, CGRectGetHeight(self.bounds));
}

@end
