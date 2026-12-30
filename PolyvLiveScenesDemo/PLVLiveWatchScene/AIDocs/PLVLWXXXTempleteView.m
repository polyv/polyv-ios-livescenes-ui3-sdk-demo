//
//  PLVLWXXXTempleteView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2025/4/23.
//  Copyright © 2025 PLV. All rights reserved.
//
//  DES: 自定义UIView AI 生成模版


#import "PLVLWXXXTempleteView.h"

@interface PLVLWXXXTempleteView ()

@property (nonatomic, strong) UIView *contentView;

@end

@implementation PLVLWXXXTempleteView

#pragma mark - [Life Cycle]

- (instancetype)initWithFrame:(CGRect)frame{
    if (self = [super initWithFrame:frame]){
        [self setupModule];
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

    [self updateUI];
}

/// 初始化UI
- (void)setupUI{

}

/// 更新UI布局
- (void)updateUI{

}

/// 初始化业务模块
- (void)setupModule{

}

#pragma mark - [Override]

#pragma mark - [Public Method]

#pragma mark - [Private Method]

#pragma mark Getter & Setter

- (UIView *)contentView{
    if (!_contentView){
        _contentView = [[UIView alloc] init];
    }
    return _contentView;
}

#pragma mark - [Event]
#pragma mark Action

#pragma mark - [Delegate]


@end
