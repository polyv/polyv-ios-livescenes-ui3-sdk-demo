//
//  PLVLWMoreMenuView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWMoreMenuView.h"
#import "PLVLWUtils.h"
#import <SDWebImage/UIButton+WebCache.h>
#import <PLVFoundationSDK/PLVColorUtil.h>


/// 实现 PLVLWMoreMenuView

static NSString *kMoreViewCellIdentifier = @"PLVLWMoreMenuCell";
static CGFloat kItemWidth = 80.0;
static CGFloat kItemHeight = 80.0;
static CGFloat kItemSpacing = 10.0;

@interface PLVLWMoreMenuCell : UICollectionViewCell

@property (nonatomic, strong) UIButton *iconButton;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) PLVLWMoreMenuItem *menuItem;

@end

@implementation PLVLWMoreMenuCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {

    // Icon Button
    self.iconButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.iconButton.userInteractionEnabled = NO;
    [self.contentView addSubview:self.iconButton];

    // Title Label
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.font = [UIFont systemFontOfSize:12];
    self.titleLabel.textColor = [PLVColorUtil colorFromHexString:@"#000000" alpha:0.6];
    [self.contentView addSubview:self.titleLabel];
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat iconSize = 32.0;
    self.iconButton.frame = CGRectMake((self.contentView.bounds.size.width - iconSize) / 2,
                                      12,
                                      iconSize,
                                      iconSize);

    self.titleLabel.frame = CGRectMake(0,
                                      CGRectGetMaxY(self.iconButton.frame) + 8,
                                      self.contentView.bounds.size.width,
                                      20);
}

- (void)setMenuItem:(PLVLWMoreMenuItem *)menuItem {
    _menuItem = menuItem;

    self.titleLabel.text = menuItem.title;

    if (menuItem.iconURLString) {
        [self.iconButton sd_setImageWithURL:[NSURL URLWithString:menuItem.iconURLString] forState:UIControlStateNormal];
    } else if (menuItem.iconImageName) {
        UIImage *image = [PLVLWUtils imageForWatchResource:menuItem.iconImageName];
        [self.iconButton setImage:image forState:UIControlStateNormal];
    }

    if (menuItem.selectedIconImageName) {
        UIImage *selectedImage = [PLVLWUtils imageForWatchResource:menuItem.selectedIconImageName];
        [self.iconButton setImage:selectedImage forState:UIControlStateSelected];
    }

    self.iconButton.selected = menuItem.isSelected;
}

@end

@interface PLVLWMoreMenuView () <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSArray<PLVLWMoreMenuItem *> *menuItems;

@end

@implementation PLVLWMoreMenuView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {

        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor whiteColor];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumInteritemSpacing = kItemSpacing;
    layout.minimumLineSpacing = kItemSpacing;

    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor clearColor];
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    [self.collectionView registerClass:[PLVLWMoreMenuCell class] forCellWithReuseIdentifier:kMoreViewCellIdentifier];
    [self addSubview:self.collectionView];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.collectionView.frame = self.bounds;
}

#pragma mark - Public

- (void)reloadData {
    if ([self.delegate respondsToSelector:@selector(dataSourceOfMoreMenuView:)]) {
        self.menuItems = [self.delegate dataSourceOfMoreMenuView:self];
        [self.collectionView reloadData];
    }
}

- (void)removeMoreViewItems {
    self.menuItems = nil;
    [self.collectionView reloadData];
}

#pragma mark - UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.menuItems.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    PLVLWMoreMenuCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:kMoreViewCellIdentifier forIndexPath:indexPath];
    cell.menuItem = self.menuItems[indexPath.item];
    return cell;
}

#pragma mark - UICollectionViewDelegateFlowLayout

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    return CGSizeMake(kItemWidth, kItemHeight);
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    CGFloat horizontalInset = (collectionView.bounds.size.width - (kItemWidth * 4 + kItemSpacing * 3)) / 2;
    return UIEdgeInsetsMake(20, horizontalInset, 20, horizontalInset);
}

#pragma mark - UICollectionViewDelegate

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    PLVLWMoreMenuItem *selectedItem = self.menuItems[indexPath.item];
    selectedItem.selected = !selectedItem.selected;
    if ([self.delegate respondsToSelector:@selector(moreMenuView:didSelectItem:)]) {
        [self.delegate moreMenuView:self didSelectItem:selectedItem];
    }

    [collectionView reloadItemsAtIndexPaths:@[indexPath]];
}

@end
