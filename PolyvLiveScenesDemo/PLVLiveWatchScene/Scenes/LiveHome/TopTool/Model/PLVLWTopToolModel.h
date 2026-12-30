//
//  PLVLWTooToolModel.h
//  PolyvLiveScenesDemo
//
//  Created by polyv on 2024/12/24.
//  Copyright © 2024 PLV. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, PLVLWTopToolType) {
    PLVLWTopToolTypeInvite,       // Invite type
    PLVLWTopToolTypeAttent,       // Attent type
    PLVLWTopToolTypeMultiMeeting, // Multi-meeting type
    PLVLWTopToolTypeIntro         // Intro type
};

@interface PLVLWTopToolModel : NSObject

@property (nonatomic, assign) PLVLWTopToolType toolType; // Tool type
@property (nonatomic, copy) NSString *iconUrl;           // Icon URL string
@property (nonatomic, copy) NSString *title;             // Title string

+ (NSArray <PLVLWTopToolModel *> *)defaultToolModels;

@end


NS_ASSUME_NONNULL_END
