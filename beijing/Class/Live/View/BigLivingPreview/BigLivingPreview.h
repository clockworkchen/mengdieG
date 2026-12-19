//
//  BigLivingPreview.h
//  beijing
//
//  Created by yiliaogao on 2019/4/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseView.h"

typedef NS_OPTIONS(NSInteger, BigLivingPreviewBtnType) {
    BigLivingPreviewBtn_Close = 0,
    BigLivingPreviewBtn_ShareQQ,
    BigLivingPreviewBtn_ShareWX,
    BigLivingPreviewBtn_SharePYQ,
    BigLivingPreviewBtn_Share_Zone,
    BigLivingPreviewBtn_Meiyan,
    BigLivingPreviewBtn_Meiyantiezhi,
    BigLivingPreviewBtn_Change,
    BigLivingPreviewBtn_Start,
    BigLivingPreviewBtn_Kefu,
    BigLivingPreviewBtn_Help
};


NS_ASSUME_NONNULL_BEGIN

@protocol BigLivingPreviewDelegate <NSObject>

- (void)didSelectBigLivingPreviewWithBtn:(BigLivingPreviewBtnType)type;

@end

@interface BigLivingPreview : BaseView

@property (nonatomic, strong) UIImageView   *imageView;

@property (nonatomic, weak) id<BigLivingPreviewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
