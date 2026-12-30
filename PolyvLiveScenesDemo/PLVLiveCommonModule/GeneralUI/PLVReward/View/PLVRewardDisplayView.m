#import "PLVUserBadgeRenderer.h"
//
//  PLVRewardDisplayView.m
//  PolyvLiveScenesDemo
//
//  Created by Lincal on 2019/12/5.
//  Copyright © 2019 polyv. All rights reserved.
//

#import "PLVRewardDisplayView.h"
#import "PLVMultiLanguageManager.h"
#import <SDWebImage/UIImageView+WebCache.h>
#import <SDWebImage/SDWebImageDownloader.h>
#if __has_include(<SDWebImage/SDAnimatedImageView.h>)
    #import <SDWebImage/SDAnimatedImageView.h>
    #define SDWebImageSDK5
#endif

static NSString * const kRewardUserDefaultAvatar = @"https://livestatic.videocc.net/v_434/assets/wimages/missing_face.png";
//  默认头像

static UIFont * PLVLWRewardLWCountFont24(void) {
    UIFont *font = [UIFont fontWithName:@"PingFangSC-Regular" size:24];
    return font ?: [UIFont systemFontOfSize:24 weight:UIFontWeightRegular];
}

static UIColor * PLVLWRewardLWCountTextColor(void) {
    return [UIColor colorWithRed:1 green:1 blue:1 alpha:1]; // #FFFFFF
}

@interface PLVRewardDisplayView ()

@property (nonatomic, strong) UIView * bgView;
@property (nonatomic, strong) UIView * gradientBgView;
@property (nonatomic, strong) CAGradientLayer * gradientBgLayer;
@property (nonatomic, strong) UILabel * nameLabel;
@property (nonatomic, strong) UILabel * prizeNameLabel;
#ifdef SDWebImageSDK5
@property (nonatomic, strong) SDAnimatedImageView * prizeImageView;

#else
@property (nonatomic, strong) UIImageView * prizeImageView;

#endif
@property (nonatomic, strong) UIImageView * avatarImageView;

@property (nonatomic, strong) UIView * animationBgView;
@property (nonatomic, strong) UILabel * xSymbolLabel;
@property (nonatomic, strong) UILabel * numLabel;

@property (nonatomic, strong) PLVRewardGoodsModel * model;
@property (nonatomic, copy) NSArray *defaultBadgeGradientColors;

@end

@implementation PLVRewardDisplayView

- (void)layoutSubviews{
    [super layoutSubviews];
    self.gradientBgLayer.frame = self.gradientBgView.bounds;
}

#pragma mark - [ Init ]

- (instancetype)init {
    if ((self = [super init])) {
        [self initUI];
    }
    return self;
}


- (void)initUI{
    self.clipsToBounds = YES;

    [self addSubview:self.bgView];
    [self.bgView addSubview:self.gradientBgView];
    [self.gradientBgView.layer addSublayer:self.gradientBgLayer];
    [self.bgView addSubview:self.nameLabel];
    [self.bgView addSubview:self.avatarImageView];
    [self.bgView addSubview:self.prizeNameLabel];

    [self.bgView addSubview:self.prizeImageView];
    [self.bgView addSubview:self.animationBgView];
    [self.animationBgView addSubview:self.xSymbolLabel];
    [self.animationBgView addSubview:self.numLabel];

    /// layout
    self.bgView.frame = CGRectMake(0, 0, PLVDisplayViewWidth, PLVLWDisplayViewHeight);

    self.gradientBgView.frame = CGRectMake(0, 0, 146, PLVLWDisplayViewHeight);

    self.avatarImageView.frame = CGRectMake(4, 4, 28, 28);

    self.nameLabel.frame = CGRectMake(CGRectGetMaxX(self.avatarImageView.frame) + 8, 2, 58, 17);

    self.prizeNameLabel.frame = CGRectMake(CGRectGetMinX(self.nameLabel.frame), CGRectGetMaxY(self.nameLabel.frame), 58, 14);

    self.prizeImageView.frame = CGRectMake(106, 0, 36, 36);

    self.animationBgView.frame = CGRectMake(CGRectGetMaxX(self.prizeImageView.frame) + 8, 0, 96, PLVLWDisplayViewHeight);

    self.xSymbolLabel.frame = CGRectMake(0, PLVLWDisplayViewHeight - 28, 26, 28);

    self.numLabel.frame = CGRectMake(CGRectGetMaxX(self.xSymbolLabel.frame) + 2, PLVLWDisplayViewHeight - 28, 68, 28);
}


#pragma mark - [ Private Methods ]

- (NSArray *)getRandomGradientColor {
    NSArray *colors = @[
        @[(__bridge id)[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5].CGColor, (__bridge id)[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1].CGColor],
        @[(__bridge id)[UIColor colorWithRed:91/255.0 green:70/255.0 blue:255/255.0 alpha:0.6].CGColor, (__bridge id)[UIColor colorWithRed:91/255.0 green:70/255.0 blue:255/255.0 alpha:0.1].CGColor],
        @[(__bridge id)[UIColor colorWithRed:87/255.0 green:173/255.0 blue:255/255.0 alpha:0.7].CGColor, (__bridge id)[UIColor colorWithRed:87/255.0 green:173/255.0 blue:255/255.0 alpha:0.1].CGColor],
        @[(__bridge id)[UIColor colorWithRed:45/255.0 green:208/255.0 blue:192/255.0 alpha:0.6].CGColor, (__bridge id)[UIColor colorWithRed:45/255.0 green:208/255.0 blue:192/255.0 alpha:0.1].CGColor],
        @[(__bridge id)[UIColor colorWithRed:40/255.0 green:222/255.0 blue:122/255.0 alpha:0.6].CGColor, (__bridge id)[UIColor colorWithRed:40/255.0 green:222/255.0 blue:122/255.0 alpha:0.1].CGColor],
        @[(__bridge id)[UIColor colorWithRed:255/255.0 green:193/255.0 blue:69/255.0 alpha:0.7].CGColor, (__bridge id)[UIColor colorWithRed:255/255.0 green:193/255.0 blue:69/255.0 alpha:0.1].CGColor],
        @[(__bridge id)[UIColor colorWithRed:255/255.0 green:103/255.0 blue:194/255.0 alpha:0.6].CGColor, (__bridge id)[UIColor colorWithRed:255/255.0 green:103/255.0 blue:194/255.0 alpha:0.1].CGColor],
        @[(__bridge id)[UIColor colorWithRed:255/255.0 green:70/255.0 blue:70/255.0 alpha:0.6].CGColor, (__bridge id)[UIColor colorWithRed:255/255.0 green:70/255.0 blue:70/255.0 alpha:0.1].CGColor],
    ];

    // 随机选择一种颜色
    NSInteger randomIndex = arc4random_uniform((uint32_t)colors.count);
    return colors[randomIndex];
}


#pragma mark Getter
- (UIView *)bgView{
    if (!_bgView) {
        _bgView = [[UIView alloc]init];
    }
    return _bgView;
}

- (UIView *)gradientBgView{
    if (!_gradientBgView) {
        _gradientBgView = [[UIView alloc]init];
        _gradientBgView.layer.masksToBounds = YES;
        _gradientBgView.layer.cornerRadius = 18;
    }
    return _gradientBgView;
}

- (CAGradientLayer *)gradientBgLayer{
    if (!_gradientBgLayer) {
        _gradientBgLayer = [CAGradientLayer layer];
        _gradientBgLayer.startPoint = CGPointMake(0.5, 0.5);
        _gradientBgLayer.endPoint = CGPointMake(1.0, 0.5);
        _gradientBgLayer.colors = [self getRandomGradientColor];
        _gradientBgLayer.locations = @[@(0), @(1.0f)];
    }
    return _gradientBgLayer;
}

- (UILabel *)nameLabel{
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc]init];
        _nameLabel.textAlignment = NSTextAlignmentLeft;
        _nameLabel.textColor = [UIColor colorWithRed:252/255.0 green:242/255.0 blue:166/255.0 alpha:1.0];
        _nameLabel.font = [UIFont fontWithName:@"PingFangSC-Medium" size:14];
        _nameLabel.text = PLVLocalizedString(@"观众名");
    }
    return _nameLabel;
}

- (UILabel *)prizeNameLabel{
    if (!_prizeNameLabel) {
        _prizeNameLabel = [[UILabel alloc]init];
        _prizeNameLabel.textAlignment = NSTextAlignmentLeft;
        _prizeNameLabel.textColor = [UIColor whiteColor];
        _prizeNameLabel.font = [UIFont fontWithName:@"PingFang SC" size:10];
        _prizeNameLabel.text = PLVLocalizedString(@"赠送    礼物");
    }
    return _prizeNameLabel;
}

#ifdef SDWebImageSDK5
- (SDAnimatedImageView *)prizeImageView{
    if (!_prizeImageView) {
        _prizeImageView = [[SDAnimatedImageView alloc]init];

    }
    return _prizeImageView;
}
#else
- (UIImageView *)prizeImageView{
    if (!_prizeImageView) {
        _prizeImageView = [[UIImageView alloc]init];

    }
    return _prizeImageView;
}
#endif

- (UIView *)animationBgView{
    if (!_animationBgView) {
        _animationBgView = [[UIView alloc]init];
    }
    return _animationBgView;
}

- (UILabel *)xSymbolLabel{
    if (!_xSymbolLabel) {
        _xSymbolLabel = [[UILabel alloc] init];
        _xSymbolLabel.text = @"x";
        _xSymbolLabel.textAlignment = NSTextAlignmentCenter;
        _xSymbolLabel.textColor = PLVLWRewardLWCountTextColor();
        _xSymbolLabel.font = PLVLWRewardLWCountFont24();
    }
    return _xSymbolLabel;
}

- (UILabel *)numLabel{
    if (!_numLabel) {
        _numLabel = [[UILabel alloc] init];
        _numLabel.text = @"1";
        _numLabel.textAlignment = NSTextAlignmentLeft;
        _numLabel.textColor = PLVLWRewardLWCountTextColor();
        _numLabel.font = PLVLWRewardLWCountFont24();
    }
    return _numLabel;
}

- (UIImageView *)avatarImageView {
    if (!_avatarImageView) {
        _avatarImageView = [[UIImageView alloc]init];
        _avatarImageView.layer.cornerRadius = 14;
        _avatarImageView.layer.masksToBounds = YES;
    }
    return _avatarImageView;
}

#pragma mark - [ Public Methods ]
+ (instancetype)displayViewWithModel:(PLVRewardGoodsModel *)model
                            goodsNum:(NSInteger)goodsNum
                          personName:(NSString *)personName
                        personAvatar:(NSString * _Nullable)personAvatar {
    if ([model isKindOfClass:PLVRewardGoodsModel.class]) {
        PLVRewardDisplayView * view = [[PLVRewardDisplayView alloc] init];
        [view.prizeImageView sd_setImageWithURL:[NSURL URLWithString:model.goodImgFullURL]];
        view.prizeNameLabel.text = [NSString stringWithFormat:PLVLocalizedString(@"赠送%@"),model.goodName];

        if (![personAvatar isKindOfClass:NSString.class] || personAvatar.length == 0 ) {
            personAvatar = kRewardUserDefaultAvatar;
        }

        if ([personAvatar hasPrefix:@"//"]) {
            personAvatar = [@"https:" stringByAppendingString:personAvatar];
        }
        [view.avatarImageView sd_setImageWithURL:[NSURL URLWithString:personAvatar]];

        view.nameLabel.text = personName;
        view.numLabel.text = [NSString stringWithFormat:@"%ld", (long)goodsNum];

        if (goodsNum > 1) {
            view.animationBgView.hidden = NO;
        }else{
            view.animationBgView.hidden = YES;
        }

        view.model = model;
        return view;
    }else{
        return nil;
    }
}

- (void)updateUserLevels:(NSArray<PLVUserLevel *> *)userLevels personName:(NSString *)personName {
    NSArray *snapshot = [PLVUserLevel levelsWithValue:userLevels];
    NSMutableAttributedString *text = [[PLVUserBadgeRenderer levels:snapshot dark:YES maximumWidth:58 * 0.55] mutableCopy];
    [text appendAttributedString:[[NSAttributedString alloc] initWithString:personName ?: @"" attributes:@{NSFontAttributeName:self.nameLabel.font, NSForegroundColorAttributeName:UIColor.whiteColor}]];
    self.nameLabel.attributedText = text;
    NSArray<UIColor *> *colors = [PLVUserBadgeRenderer effectColorsForLevels:snapshot];
    if (!self.defaultBadgeGradientColors) { self.defaultBadgeGradientColors = self.gradientBgLayer.colors; }
    if (colors) {
        self.gradientBgLayer.colors = @[(__bridge id)colors[0].CGColor, (__bridge id)colors[1].CGColor];
        self.gradientBgLayer.locations = @[@0.28, @1];
    } else {
        self.gradientBgLayer.colors = self.defaultBadgeGradientColors;
        self.gradientBgLayer.locations = @[@0, @1];
    }
    __weak typeof(self) weakSelf = self;
    [PLVUserBadgeRenderer observeChangesForView:self refresh:^{ [weakSelf updateUserLevels:snapshot personName:personName]; }];
}

- (void)showNumAnimation{
    if ([self.numLabel.text integerValue] > 1) {
        [self showZoomAnimationWithLayer:self.animationBgView.layer];
    }

    __weak typeof(self) weakSelf = self;
    CGFloat holdBeforeFade = 2.8f;
    float delayTime = 0.12f + 0.15f + 0.15f + holdBeforeFade;
    [UIView animateWithDuration:0.1 delay:delayTime options:UIViewAnimationOptionCurveEaseInOut animations:^{
        weakSelf.bgView.alpha = 0.2;
    } completion:^(BOOL finished) {
        [weakSelf removeFromSuperview];
        if (weakSelf.willRemoveBlock) { weakSelf.willRemoveBlock(); }
    }];
}

- (void)showZoomAnimationWithLayer:(CALayer *)layer{
    float toTime = 0.12;
    CABasicAnimation * animation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    animation.fromValue = [NSNumber numberWithFloat:1.0];
    animation.toValue = [NSNumber numberWithFloat:1.5];
    animation.duration = toTime;
    animation.autoreverses = NO;
    animation.repeatCount = 0;
    animation.removedOnCompletion = NO;
    animation.fillMode = kCAFillModeForwards;
    [layer addAnimation:animation forKey:@"zoom"];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(toTime + 0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        CABasicAnimation * animationBack = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
        animationBack.fromValue = [NSNumber numberWithFloat:1.5];
        animationBack.toValue = [NSNumber numberWithFloat:1.0];
        animationBack.duration = 0.15;
        animationBack.autoreverses = NO;
        animationBack.repeatCount = 0;
        animationBack.removedOnCompletion = NO;
        animationBack.fillMode = kCAFillModeForwards;
        [layer addAnimation:animationBack forKey:@"zoom"];
    });
}

@end
