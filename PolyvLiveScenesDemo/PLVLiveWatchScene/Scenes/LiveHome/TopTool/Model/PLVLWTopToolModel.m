//
//  PLVLWTopToolModel.m
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/24.
//  Copyright © 2024 PLV. All rights reserved.
//

#import "PLVLWTopToolModel.h"

@implementation PLVLWTopToolModel

+ (NSArray <PLVLWTopToolModel *> *)defaultToolModels {
    NSMutableArray *models = [NSMutableArray array];

//    PLVLWTopToolModel *introModel = [[PLVLWTopToolModel alloc] init];
//    introModel.toolType = PLVLWTopToolTypeIntro;
//    introModel.title = @"介绍";
//    introModel.iconUrl = @"plvlw_home_liveintra_icon";
//    [models addObject:introModel];

    return [models copy];
}

@end
