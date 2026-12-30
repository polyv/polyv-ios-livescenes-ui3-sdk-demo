//
//  PLVLWMoreMenuSwtichView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWMoreMenuSwitchView.h"
#import "PLVMultiLanguageManager.h"
#import <PLVFoundationSDK/PLVColorUtil.h>

@interface PLVLWMoreMenuSwitchView ()

@property (nonatomic, copy) NSArray<NSString *> *items;
@property (nonatomic, strong) UILabel *titleLable;

@end

@implementation PLVLWMoreMenuSwitchView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {

        [self addSubview:self.titleLable];
    }
    return self;
}

-(UILabel *)titleLable{
    if (!_titleLable){
        _titleLable = [[UILabel alloc] initWithFrame:CGRectMake(15, 15, self.bounds.size.width- 30, 22)];
        _titleLable.textAlignment = NSTextAlignmentCenter;
        _titleLable.textColor = [UIColor blackColor];
        _titleLable.font = [UIFont systemFontOfSize:16];
    }

    return _titleLable;
}

#pragma mark - Public

- (void)reloadData {
    self.hidden = NO;

    if (self.delegate) {
        NSArray *items = [self.delegate dataSourceOfSwitchView:self];
        [self setupUIWithItems:items];
    }
}

#pragma mark - Private

- (void)setupUIWithItems:(NSArray<NSString *> *)items {
    for (int i = 0; i < self.items.count; i++) {
        UIView *item = [self viewWithTag:100 + i];
        [item removeFromSuperview];
    }

    CGFloat width = CGRectGetWidth(self.bounds) - 30;
    CGFloat start_x = 15;
    CGFloat start_y = 52;
    for (int i = 0; i < items.count; i++) {
        UIButton *itemBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        itemBtn.frame = CGRectMake(start_x, start_y, width, 56);
        start_y = start_y + 56 + 10;

        itemBtn.layer.cornerRadius = 13.0;
        itemBtn.layer.masksToBounds = YES;
        itemBtn.tag = 100 + i;
//        [itemBtn setTitle:PLVLocalizedString(items[i]) forState:UIControlStateNormal];
        [itemBtn setTitle:items[i] forState:UIControlStateNormal];
        itemBtn.titleLabel.font = [UIFont systemFontOfSize:14.0];
        [itemBtn addTarget:self action:@selector(itemButtonAction:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:itemBtn];

        [self setItemButton:itemBtn selected:i==self.selectedIndex];
    }
    self.items = items;
}

- (void)setItemButton:(UIButton *)button selected:(BOOL)selected {
    if (selected) {
        UIColor *selectColor = [PLVColorUtil colorFromHexString:@"#3F76FC"];
        button.backgroundColor = [PLVColorUtil colorFromHexString:@"#3F76FC" alpha:0.1];
        button.layer.borderWidth = 1.0;
        button.layer.borderColor = selectColor.CGColor;
        [button setTitleColor:selectColor forState:UIControlStateNormal];
    } else {
        button.backgroundColor = [UIColor whiteColor];
        [button setTitleColor:[PLVColorUtil colorFromHexString:@"0x000000" alpha:0.8] forState:UIControlStateNormal];
        button.layer.borderWidth = 0;
        button.layer.borderColor = UIColor.whiteColor.CGColor;
    }
}

#pragma mark - Action

- (void)itemButtonAction:(UIButton *)button {
    self.hidden = YES;

    NSUInteger selectedIndex = button.tag - 100;
    if (selectedIndex == self.selectedIndex) {
        return;
    }
    self.selectedIndex = selectedIndex;

    for (int i = 0; i < self.items.count; i++) {
        UIButton *itemBtn = [self viewWithTag:100+i];
        if ([itemBtn isKindOfClass:UIButton.class]) {
            [self setItemButton:itemBtn selected:button.tag==itemBtn.tag];
        }
    }
    if ([self.delegate respondsToSelector:@selector(moreMenuSwitchView:didSelectedIndex:selectedItem:)]) {
        [self.delegate moreMenuSwitchView:self  didSelectedIndex:self.selectedIndex selectedItem:self.items[self.selectedIndex]];
    }
}

- (void)setTitle:(NSString *)title{
    _title = title;
    self.titleLable.text = title;
}


@end
