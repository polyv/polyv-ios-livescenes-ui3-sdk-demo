//
//  PLVLWMediaAdjustView.m
//  PolyvLiveScenesDemo
//

#import "PLVLWMediaAdjustView.h"

@implementation PLVLWMediaAdjustView {
    UILabel *_titleLabel;
    UIView *_levelBackgroundView;
    NSMutableArray<UIView *> *_levelViews;
}

- (instancetype)initWithTitle:(NSString *)title {
    self = [super initWithFrame:CGRectMake(0, 0, 155.0, 155.0)];
    if (self) {
        self.layer.cornerRadius = 10.0;
        self.layer.masksToBounds = YES;
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.65];
        self.alpha = 0.0;

        _titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 10, CGRectGetWidth(self.bounds), 24)];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.textColor = [UIColor whiteColor];
        _titleLabel.font = [UIFont boldSystemFontOfSize:16];
        _titleLabel.text = title;
        [self addSubview:_titleLabel];

        _levelBackgroundView = [[UIView alloc] initWithFrame:CGRectMake(13, 132, CGRectGetWidth(self.bounds) - 26, 8)];
        _levelBackgroundView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];
        _levelBackgroundView.layer.cornerRadius = 4.0;
        _levelBackgroundView.layer.masksToBounds = YES;
        [self addSubview:_levelBackgroundView];

        _levelViews = [NSMutableArray arrayWithCapacity:16];
        CGFloat tipW = (CGRectGetWidth(_levelBackgroundView.bounds) - 17) / 16.0;
        for (NSInteger i = 0; i < 16; i++) {
            UIView *tipView = [[UIView alloc] initWithFrame:CGRectMake(i * (tipW + 1) + 1, 1.5, tipW, 5)];
            tipView.backgroundColor = [UIColor whiteColor];
            [_levelBackgroundView addSubview:tipView];
            [_levelViews addObject:tipView];
        }
    }
    return self;
}

- (void)updateTitle:(NSString *)title {
    _titleLabel.text = title;
}

- (void)updateValue:(CGFloat)value {
    CGFloat safeValue = MIN(MAX(value, 0.0), 1.0);
    NSInteger level = (NSInteger)round(safeValue * 15.0);
    for (NSInteger i = 0; i < _levelViews.count; i++) {
        _levelViews[i].hidden = (i > level);
    }
}

@end
