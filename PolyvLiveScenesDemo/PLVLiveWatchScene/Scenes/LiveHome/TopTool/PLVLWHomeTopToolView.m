//
//  PLVLWHomeTopToolView.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/18.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWHomeTopToolView.h"
#import "PLVLWTopToolViewCell.h"
#import "PLVLWTopToolModel.h"

@interface PLVLWHomeTopToolView () <UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) UICollectionViewFlowLayout *flowLayout;

@property (nonatomic, strong) NSMutableArray *dataArray;

@end

@implementation PLVLWHomeTopToolView


#pragma mark - LifeCycle

- (instancetype)init {
    self = [super init];
    if (self) {
        [self setupModule];
        [self setupUI];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

    self.collectionView.frame = self.bounds;
}

- (void)setupModule{
    self.dataArray = [[NSMutableArray alloc] initWithArray:[PLVLWTopToolModel defaultToolModels]];
}

- (void)setupUI {
    self.flowLayout = [[UICollectionViewFlowLayout alloc] init];
    self.flowLayout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    self.flowLayout.minimumInteritemSpacing = 7;
    self.flowLayout.minimumLineSpacing = 7;
    self.flowLayout.itemSize = CGSizeMake(80, 20);

    self.collectionView = [[UICollectionView alloc] initWithFrame:self.bounds collectionViewLayout:self.flowLayout];
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    self.collectionView.backgroundColor = [UIColor clearColor];
    self.collectionView.showsHorizontalScrollIndicator = NO;
    [self addSubview:self.collectionView];

    [self.collectionView registerClass:[PLVLWTopToolViewCell class] forCellWithReuseIdentifier:@"Cell"];
}

#pragma mark - UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataArray.count; // Update with your actual data count
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    PLVLWTopToolViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"Cell" forIndexPath:indexPath];
    [cell configureWithModel:[self.dataArray objectAtIndex:indexPath.row]];
    return cell;
}

#pragma mark - UICollectionViewDelegateFlowLayout

- (CGSize)collectionView:(UICollectionView *)collectionView
                  layout:(UICollectionViewLayout *)collectionViewLayout
  sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    (void)collectionView;
    (void)collectionViewLayout;

    if (indexPath.row >= self.dataArray.count) {
        return CGSizeMake(80, 20);
    }

    PLVLWTopToolModel *model = (PLVLWTopToolModel *)self.dataArray[indexPath.row];
    NSString *title = model.title ?: @"";
    UIFont *font = [UIFont fontWithName:@"PingFangSC-Regular" size:12] ?: [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    CGFloat titleWidth = ceil([title sizeWithAttributes:@{ NSFontAttributeName: font }].width);

    // 8(left) + 12(icon) + 4(space) + title + 8(right)
    CGFloat width = 8 + 12 + 4 + titleWidth + 8;
    return CGSizeMake(width, 20);
}

#pragma mark - UICollectionViewDelegate

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.delegate respondsToSelector:@selector(topToolAreaView:didSelectItem:)]) {
        PLVLWTopToolModel *model = [self.dataArray objectAtIndex:indexPath.row];
        [self.delegate topToolAreaView:self didSelectItem:model];
    }
}

#pragma mark - Public
- (void)addTopToolModels:(NSArray<PLVLWTopToolModel *> *)topToolModels {
    [self.dataArray addObjectsFromArray:topToolModels];
    [self.collectionView reloadData];
}

@end
