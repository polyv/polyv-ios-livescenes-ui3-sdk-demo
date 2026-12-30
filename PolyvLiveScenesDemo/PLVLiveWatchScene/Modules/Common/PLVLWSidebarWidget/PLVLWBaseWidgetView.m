//
//  PLVLWBaseWidgetView.m
//  PolyvLiveScenesDemo
//
//  Created by Dhan on 2025/2/20.
//  Copyright © 2025 PLV. All rights reserved.
//

#import "PLVLWBaseWidgetView.h"
#import "PLVLWUtils.h"
#import <PLVLiveScenesSDK/PLVLiveScenesSDK.h>

@interface PLVLWBaseWidgetView ()

/// UI
@property (nonatomic, strong) UILabel *badgeLabel;

/// 数据
@property (nonatomic, copy) NSString *imageUrl;
@property (nonatomic, strong) UIImage *defaultImage;
@property (nonatomic, copy) NSString *text;
@property (nonatomic, assign) NSInteger badge;
@property (nonatomic, assign) BOOL showBadge;

@end

@implementation PLVLWBaseWidgetView

#pragma mark - Life Cycle

- (instancetype)initWithImage:(UIImage *)image text:(NSString *)text {
    return [self initWithImageUrl:nil defaultImage:image text:text badge:0];
}

- (instancetype)initWithImage:(UIImage *)image text:(nonnull NSString *)text badge:(NSInteger)badge {
    return [self initWithImageUrl:nil defaultImage:image text:text badge:badge];
}

- (instancetype)initWithImageUrl:(NSString *)imageUrl defaultImage:(UIImage *)defaultImage text:(NSString *)text {
    return [self initWithImageUrl:imageUrl defaultImage:defaultImage text:text badge:0];
}

- (instancetype)initWithImageUrl:(NSString *)imageUrl defaultImage:(UIImage *)defaultImage text:(NSString *)text badge:(NSInteger)badge {
    if (self = [super init]) {
        self.imageUrl = imageUrl;
        self.defaultImage = defaultImage;
        self.text = text;
        self.badge = badge;

        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews {
    self.imageView.frame = self.bounds;
    self.textLabel.frame = CGRectMake(2, self.bounds.size.height - 13, self.bounds.size.width - 4, 10);
    self.badgeLabel.frame = CGRectMake(self.bounds.size.width - 11, 1, 10, 10);
}

#pragma mark - Private Method

- (void)setupUI {
    if ([PLVFdUtil checkStringUseable:self.imageUrl]) {
        [PLVLWUtils setImageView:self.imageView url:[NSURL URLWithString:self.imageUrl] placeholderImage:self.defaultImage];
    }
    self.textLabel.text = self.text;
    [self addSubview:self.imageView];
    [self addSubview:self.textLabel];
    [self addSubview:self.badgeLabel];
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [self addGestureRecognizer:tapGesture];
}

#pragma mark - Getter & Setter

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.image = self.defaultImage;
    }
    return _imageView;
}

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.text = @"";
        _textLabel.textAlignment = NSTextAlignmentCenter;
        _textLabel.textColor = [PLVColorUtil colorFromHexString:@"#FF5252"];
        _textLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:8];
        _textLabel.adjustsFontSizeToFitWidth = YES;
        _textLabel.minimumScaleFactor = 0.6;
        _textLabel.numberOfLines = 1;
        _textLabel.backgroundColor = [PLVColorUtil colorFromHexString:@"#FFFFFF"];
        _textLabel.lineBreakMode = NSLineBreakByClipping;
        _textLabel.layer.cornerRadius = 5;
        _textLabel.layer.masksToBounds = YES;
    }
    return _textLabel;
}

- (UILabel *)badgeLabel {
    if (!_badgeLabel) {
        _badgeLabel = [[UILabel alloc] init];
        _badgeLabel.backgroundColor = [PLVColorUtil colorFromHexString:@"#FF5252"];
        _badgeLabel.text = self.badge > 0 ? [NSString stringWithFormat:@"%ld", self.badge] : @"";
        _badgeLabel.textAlignment = NSTextAlignmentCenter;
        _badgeLabel.textColor = [PLVColorUtil colorFromHexString:@"#FFFFFF"];
        _badgeLabel.hidden = YES;
    }
    return _badgeLabel;
}

- (void)setImageUrl:(NSString *)imageUrl {
    if ([PLVFdUtil checkStringUseable:imageUrl] && [imageUrl hasPrefix:@"//"]) {
        imageUrl = [@"https:" stringByAppendingString:imageUrl];
    }
    _imageUrl = imageUrl;
}

- (BOOL)showBadge {
    return self.badge > 1;
}

#pragma mark - Action

- (void)handleTap:(UITapGestureRecognizer *)gesture {
    if (self.tapAction) {
        self.tapAction();
    }
}


@end
