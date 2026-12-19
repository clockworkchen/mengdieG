//
//  NewDetailTDSPTableViewCell.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "NewDetailTDSPTableViewCell.h"
#import "ToolManager.h"
#import "BaseView.h"

@implementation NewDetailTDSPTableViewCell
{
    UILabel *nodataL;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

#pragma mark - init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = UIColor.whiteColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.clipsToBounds = YES;
        [self setSubViews];
    }
    return self;
}

#pragma mark - UI
- (void)setSubViews {
    UIView *point = [[UIView alloc] initWithFrame:CGRectMake(15, 17, 6, 6)];
    point.backgroundColor = UIColor.blackColor;
    point.layer.masksToBounds = YES;
    point.layer.cornerRadius = 3;
    [self.contentView addSubview:point];
    
    UILabel *titleL = [UIManager initWithLabel:CGRectMake(32, 10, 150, 20) text:@"TA的视频" font:16 textColor:XZRGB(0x333333)];
    titleL.textAlignment = NSTextAlignmentLeft;
    [self.contentView addSubview:titleL];
    
    for (int i = 0; i < 2; i ++) {
        UIImageView *imageV = [[UIImageView alloc] initWithFrame:CGRectMake(15+(130+27)*i, 45, 130, 130)];
        imageV.image = [UIImage imageNamed:@"loading"];
        imageV.layer.masksToBounds = YES;
        imageV.layer.cornerRadius = 8;
        imageV.tag = 400+i;
        imageV.hidden = YES;
        imageV.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:imageV];
        
        UIVisualEffectView *vfv = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleLight]];
        vfv.frame = CGRectMake(0, 0, 130, 130);
        vfv.tag = 450+i;
        vfv.hidden = YES;
        vfv.alpha = 0.9;
        [imageV addSubview:vfv];
        
        UIImageView *lock = [[UIImageView alloc] initWithFrame:CGRectMake(130-25, 8, 17, 26)];
        lock.image = [UIImage imageNamed:@"newdetail_img_lock"];
        lock.tag = 450+i;
        [vfv.contentView addSubview:lock];
        
        UIImageView *playLogo = [[UIImageView alloc] initWithFrame:CGRectMake(45, 45, 40, 40)];
        playLogo.image = [UIImage imageNamed:@"AnthorDetail_dynamic_video"];
        [imageV addSubview:playLogo];
    }
    
    UIImageView *rightV = [[UIImageView alloc] initWithFrame:CGRectMake(App_Frame_Width-25, 104, 8, 14)];
    rightV.image = [UIImage imageNamed:@"accessory"];
    [self.contentView addSubview:rightV];
    
    nodataL = [UIManager initWithLabel:CGRectMake(32, 100, 150, 22) text:@"暂无视频" font:14 textColor:XZRGB(0x999999)];
    nodataL.textAlignment = NSTextAlignmentLeft;
    [self.contentView addSubview:nodataL];
}

- (void)setVideoArray:(NSArray *)videoArray {
    if (_videoArray.count > 0) {
        nodataL.hidden = YES;
    } else {
        nodataL.hidden = NO;
    }
    if (videoArray.count == 0) {
        return;
    }
    
    _videoArray = videoArray;
    
    [self setDefault];
    NSInteger num = videoArray.count;

    if (num > 2) {
        num = 2;
    }
    for (int i = 0; i < num; i ++) {
        UIImageView *imageV = [self.contentView viewWithTag:400+i];
        imageV.hidden = NO;
        videoPictureHandle *handle = videoArray[i];
        [imageV sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@", handle.t_video_img]] placeholderImage:[UIImage imageNamed:@"loading"]];
        
        UIImageView *lock = [imageV viewWithTag:450+i];
        lock.hidden = YES;
        if (handle.t_is_private == 1) {
            lock.hidden = NO;
        }
    }
}

- (void)setDefault {
    nodataL.hidden = YES;
    for (int i = 0; i < 2; i ++) {
        UIImageView *imageV = [self.contentView viewWithTag:300+i];
        imageV.hidden = YES;
    }
}

@end
