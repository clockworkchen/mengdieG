//
//  YLEditPersonalController.m
//  beijing
//
//  Created by zhou last on 2018/6/19.
//  Copyright © 2018年 zhou last. All rights reserved.
//

#import "YLEditPersonalController.h"
#import "DefineConstants.h"
#import <Masonry.h>
#import "YLCoverView.h"
#import "YLNetworkInterface.h"
#import "YLUserDefault.h"
#import "NSString+Extension.h"
#import "YLUploadImageExtension.h"
#import "UIAlertCon+Extension.h"
#import "YLChoosePicture.h"
#import "YLEPPickerController.h"
#import "YLImageLabel.h"
#import <SVProgressHUD.h>
#import <UIImageView+WebCache.h>
#import "YLEditPhoneController.h"
#import <AVFoundation/AVFoundation.h>
#import "NSString+Extension.h"
#import "BaseViewController.h"
#import "EditInfoViewController.h"
#import "DiscoverImageModel.h"
#import "MJExtension.h"
#import "ToolManager.h"
#import <CoreLocation/CoreLocation.h>

typedef enum {
    YLCericationTypeHead = 0, //头像
    YLCericationTypeNick, //昵称
    YLCericationTypeVocation, //职业
    YLCericationTypePhone, //手机号
    YLCericationTypeWeixin, //微信号
    YLCericationTypeQQ, //QQ号
    YLCericationTypeHeight, //身高
    YLCericationTypeAge, //年龄
    YLCericationTypeWeight, //体重
//    YLCericationTypeConstellation, //星座
    YLCericationTypeMarriageM,//婚姻
    YLCericationTypeCity, //城市
    YLCericationTypeAutograph, //个性签名
    YLCericationTypeLables, //形象标签
} YLCericationType;


#define keyWindowView [UIApplication sharedApplication].keyWindow

@interface YLEditPersonalController ()<UITableViewDelegate,UITableViewDataSource,CLLocationManagerDelegate>
{
    NSArray *tittleArray; //标题
    NSArray *apiNameArray;  //名称
    NSMutableArray *valueArray; //名称对应的值
    
    NSMutableArray *imagelistArray; //保存形象数组
    NSMutableDictionary *editDic;  //修改个人资料的zi di a
    UIImage *headUploadImg;
    
    NSString *coverStr;
    
    CLLocationManager *locManager;//位置
}

@property (weak, nonatomic) IBOutlet UITableView *editPersonInfoTableView;

@property (weak, nonatomic) IBOutlet UIButton *admitButton;

@property (nonatomic, strong) NSMutableArray    *coverModelImageArray;

@end

@implementation YLEditPersonalController

- (void)viewWillAppear:(BOOL)animated
{
    [self.navigationController setNavigationBarHidden:NO];
    
//    [self getcoverList];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self editPersonalInfoCustomUI];
}

#pragma mark ---- customUI
- (void)editPersonalInfoCustomUI
{
    
    [_editPersonInfoTableView setTableFooterView:[UIView new]];
    editDic = [NSMutableDictionary dictionary];
    [_admitButton.layer setCornerRadius:25.];
    
    valueArray = [NSMutableArray array];
    tittleArray = @[@"头像",@"昵称",@"职业",@"手机号",@"微信号",@"QQ号",@"身高",@"年龄",@"体重",@"婚姻",@"城市",@"个性签名",@"形象标签"];
    apiNameArray = @[@"t_handImg",@"t_nickName",@"t_vocation",@"t_phone",@"t_weixin",@"t_qq",@"t_height",@"t_age",@"t_weight",@"t_marriage",@"t_city",@"t_autograph",@"lables"];
    
    [self getDataWithUser];
    [self getcoverList];
    
    coverStr = @"";
    

    [_editPersonInfoTableView reloadData];
    
    
}

#pragma mark - location
- (void)startLocation {
    if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusNotDetermined) {
        locManager = [[CLLocationManager alloc] init];
        locManager.delegate = self;
        locManager.desiredAccuracy= kCLLocationAccuracyBest;
        [locManager requestWhenInUseAuthorization];
    } else if ([CLLocationManager locationServicesEnabled] && ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusAuthorizedWhenInUse || [CLLocationManager authorizationStatus] == kCLAuthorizationStatusNotDetermined || [CLLocationManager authorizationStatus] == kCLAuthorizationStatusAuthorizedAlways)) {
        locManager = [[CLLocationManager alloc] init];
        locManager.delegate = self;
        locManager.desiredAccuracy= kCLLocationAccuracyBest;
    }else{
        [LXTAlertView alertViewDefaultWithTitle:@"温馨提示" message:@"定位服务未开启，请进入系统【设置】>【隐私】>【定位服务】中打开开关" sureHandle:^{
            [NSString openScheme:UIApplicationOpenSettingsURLString];
        }];
    }

    [locManager startUpdatingLocation];
}

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    [manager stopUpdatingLocation];
    
    CLLocation *currentLocation = [locations lastObject];
    CLGeocoder *geocoder=[[CLGeocoder alloc]init];
    [geocoder reverseGeocodeLocation:currentLocation completionHandler:^(NSArray *placemarks,NSError *error)
     {
        CLPlacemark *placemark = placemarks.lastObject;
        NSString *city = [NSString stringWithFormat:@"%@", placemark.locality];
        self->valueArray[YLCericationTypeCity] = city;
        [self->editDic setValue:city  forKey:@"t_city"];
        NSLog(@"_____city :%@", city);
     }];
    
}

#pragma mark - net
- (void)getDataWithUser {
    WEAKSELF
    self.coverModelImageArray = [NSMutableArray array];
    [YLNetworkInterface getPersonalData:[YLUserDefault userDefault].t_id personalData:^(PersonalDataHandle *handle) {
        weakSelf.handle = handle;
        
        //封面
        for (NSDictionary *dic  in handle.coverList) {
            DiscoverImageModel *model = [DiscoverImageModel mj_objectWithKeyValues:dic];
            [self.coverModelImageArray addObject:model];
        }
        [weakSelf getUserInfo];
        [self startLocation];
    }];

}

- (void)postDataWithDiscoverImage:(NSString *)imageUrl {
    NSInteger isFirst = 1;
    if (_coverModelImageArray.count == 0) {
        isFirst = 0;
    }
    [YLNetworkInterface uploadCoverImage:imageUrl isFirst:isFirst block:^(NSDictionary *dic) {
        [SVProgressHUD dismiss];
        
        DiscoverImageModel *coverModel = [DiscoverImageModel new];
        coverModel.t_id = [dic[@"m_object"] integerValue];
        coverModel.t_first = isFirst;
        coverModel.t_img_url = imageUrl;
        
        [self.coverModelImageArray addObject:coverModel];
        [self.editPersonInfoTableView reloadData];
        
        [SVProgressHUD showInfoWithStatus:@"上传成功"];
    }];
}

- (void)postDataWithMainDiscoverImage:(NSInteger)fileId {
    [YLNetworkInterface setMainCoverImage:fileId block:^(NSDictionary *dic) {
        for (DiscoverImageModel *model in self.coverModelImageArray) {
            if (model.t_id == fileId) {
                model.t_first = 0;
            } else {
                model.t_first = 1;
            }
        }
        [self.editPersonInfoTableView reloadData];
    }];
}



- (void)uploadImage:(UIImage *)image {
    [SVProgressHUD showWithStatus:@"努力加载中..."];
    [[YLUploadImageExtension shareInstance] uploadImage:image uplodImageblock:^(NSString *backImageUrl) {
        if (backImageUrl.length == 0) {
            return;
        }
        [self postDataWithDiscoverImage:backImageUrl];
    }];
}

- (void)getcoverList
{
    dispatch_queue_t queue = dispatch_queue_create("我的个人资料", DISPATCH_QUEUE_CONCURRENT);
    dispatch_async(queue, ^{
        self->imagelistArray = [NSMutableArray array];
        [YLNetworkInterface getImageLabelList:[YLUserDefault userDefault].t_id block:^(NSMutableArray *listArray) {
            self->imagelistArray = listArray;
            
            [self.editPersonInfoTableView reloadData];
        }];
    });
}

//获取用户的数据
- (void)getUserInfo
{
    //头像
    if (![NSString isNullOrEmpty:_handle.t_handImg] ) {
        [valueArray addObject:_handle.t_handImg];
        
        UIImageView *headImgView = [UIImageView new];
        [headImgView sd_setImageWithURL:[NSURL URLWithString:_handle.t_handImg] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
        }];
    }else{
        [valueArray addObject:@""];
    }
    
    headUploadImg = nil;
    
    //昵称
    if (![NSString isNullOrEmpty:_handle.t_nickName] ) {
        [valueArray addObject:_handle.t_nickName];
        [self->editDic setValue:_handle.t_nickName forKey:@"t_nickName"];
    }else{
        [valueArray addObject:@"请输入昵称(选填)"];
    }
    
    //职业
    if (![NSString isNullOrEmpty:_handle.t_vocation] ) {
        [valueArray addObject:_handle.t_vocation];
        [self->editDic setValue:_handle.t_vocation forKey:@"t_vocation"];
    }else{
        [valueArray addObject:@"网红"];
        [self->editDic setValue:@"网红" forKey:@"t_vocation"];
    }
    
    //手机号
    if (![NSString isNullOrEmpty:_handle.t_phone] ) {
        [valueArray addObject:_handle.t_phone];
    }else{
        [valueArray addObject:@"请输入手机号(选填)"];
    }
    
    //微信号
    if (![NSString isNullOrEmpty:_handle.t_weixin] ) {
        [valueArray addObject:_handle.t_weixin];
    }else{
        [valueArray addObject:@"请输入微信号(选填)"];
    }
    
    //QQ号
    if (![NSString isNullOrEmpty:_handle.t_qq] ) {
        [valueArray addObject:_handle.t_qq];
    }else{
        [valueArray addObject:@"请输入QQ号(选填)"];
    }
    
    //身高
    if (![NSString isNullOrEmpty:_handle.t_height] ) {
        [valueArray addObject:[NSString stringWithFormat:@"%@cm",_handle.t_height]];
        [self->editDic setValue:_handle.t_height forKey:@"t_height"];
    }else{
        [valueArray addObject:@"160cm"];
        [self->editDic setValue:@"160" forKey:@"t_height"];
    }
    
    //年龄
    if (![NSString isNullOrEmpty:_handle.t_age] ) {
        [valueArray addObject:[NSString stringWithFormat:@"%@岁",_handle.t_age]];
        [self->editDic setValue:_handle.t_age forKey:@"t_age"];
    }else{
        [valueArray addObject:@"20岁"];
        [self->editDic setValue:@"20" forKey:@"t_age"];
    }
    
    //体重
    if (![NSString isNullOrEmpty:_handle.t_weight] ) {
        [valueArray addObject:[NSString stringWithFormat:@"%@kg",_handle.t_weight]];
        [self->editDic setValue:_handle.t_weight forKey:@"t_weight"];
    }else{
        [valueArray addObject:@"40kg"];
        [self->editDic setValue:@"40" forKey:@"t_weight"];
    }
    
    //星座
//    if (![NSString isNullOrEmpty:_handle.t_constellation] ) {
//        [valueArray addObject:_handle.t_constellation];
//        [self->editDic setValue:_handle.t_constellation forKey:@"t_constellation"];
//    }else{
//        [valueArray addObject:@"白羊座"];
//        [self->editDic setValue:@"白羊座" forKey:@"t_constellation"];
//    }
    
    //婚姻
    if (![NSString isNullOrEmpty:_handle.t_marriage] ) {
        [valueArray addObject:_handle.t_marriage];
        [self->editDic setValue:_handle.t_marriage forKey:@"t_marriage"];
    }else{
        [valueArray addObject:@"保密"];
        [self->editDic setValue:@"保密" forKey:@"t_marriage"];
    }
    
    
    //城市
    if (![NSString isNullOrEmpty:_handle.t_city] ) {
        [valueArray addObject:_handle.t_city];
        [self->editDic setValue:_handle.t_city forKey:@"t_city"];
    }else{
        [valueArray addObject:@"北京东城"];
        [self->editDic setValue:@"北京东城" forKey:@"t_city"];
    }
    
    //个性签名
    if (![NSString isNullOrEmpty:_handle.t_autograph] ) {
        [valueArray addObject:_handle.t_autograph];
    }else{
        [valueArray addObject:@"请输入个性签名(选填)"];
    }
    
    //形象标签
    if (_handle.lable.count != 0) {
        NSString *name = @"";
        for (NSDictionary *dic in _handle.lable) {
            NSString *t_label_name = dic[@"t_label_name"];
            
            if (name.length == 0) {
                name = [name stringByAppendingString:t_label_name];
            }else{
                name = [name stringByAppendingString:[NSString stringWithFormat:@",%@",t_label_name]];
            }
        }
        [valueArray addObject:name];
    }else{
        [valueArray addObject:@"请输入形象标签(选填)"];
    }
    
    [self.editPersonInfoTableView reloadData];
}


#pragma mark ---- tableView
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView *headView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, 103)];
    headView.backgroundColor = IColor(238, 238, 238);
    
    UIView *whiteBgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, 100)];
    whiteBgView.backgroundColor = KWHITECOLOR;
    [headView addSubview:whiteBgView];
    
    [[YLCoverView shareInstance] addCoverView:whiteBgView selfVC:self block:^(UIImage *image) {

        [self uploadImage:image];

    } pictureArray:_coverModelImageArray action:@selector(editCoverButtonBeClicked:)];
    
    return headView;
}

- (void)editCoverButtonBeClicked:(UIButton *)sender
{
    [UIAlertCon_Extension setorDelCover:@"封面编辑" type:UIAlertControllerStyleActionSheet controller:self choosePicture:^(UIAlertAction *okSel) {
        //设为封面
        DiscoverImageModel *model = self.coverModelImageArray[sender.tag];
        if (model.t_first == 1) {
            [self postDataWithMainDiscoverImage:model.t_id];
        }else{
            [SVProgressHUD showInfoWithStatus:@"已经是主封面"];
        }
    } camera:^(UIAlertAction *okSel) {
        //删除封面
        DiscoverImageModel *model = self.coverModelImageArray[sender.tag];
        if (model.t_first == 1) {
            [YLNetworkInterface deleteCoverImage:model.t_id block:^(NSDictionary *dic) {
                [self.coverModelImageArray removeObject:model];
                [self.editPersonInfoTableView reloadData];
            }];
        }else{
            [SVProgressHUD showInfoWithStatus:@"主封面不能删除"];
        }
    }];
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if (IS_iPhone_4S || IS_iPhone_5) {
        return 88;
    }
    return 103;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return valueArray.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row == 0) {
        return 75;
    }else{
        return 55;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"editPersonalInfoCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"editPersonalInfoCell"];
    } else
    {
        //删除cell的所有子视图
        while ([cell.contentView.subviews lastObject] != nil)
        {
            [(UIView*)[cell.contentView.subviews lastObject] removeFromSuperview];
        }
    }
    
    cell.textLabel.text = tittleArray[indexPath.row];
    cell.textLabel.textColor = KDEFAULTBLACKCOLOR;
    
    UILabel *nameLabel = nil;
    
    if (indexPath.row == 0) {
        UIImageView *headImgView = [UIImageView new];
        
        if (headUploadImg != nil) {
            headImgView.image = headUploadImg;
        }else if(_handle.t_handImg.length != 0){
            [headImgView sd_setImageWithURL:[NSURL URLWithString:_handle.t_handImg] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
            }];
        }else{
            headImgView.image = [UIImage imageNamed:@"default"];
        }
        
        [headImgView.layer setCornerRadius:25.];
        [headImgView setClipsToBounds:YES];
        [cell.contentView addSubview:headImgView];
        
        [headImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(App_Frame_Width - 50 - 35);
            make.centerY.mas_equalTo(cell.contentView);
            make.width.height.mas_equalTo(50);
        }];
    }else{
        if (nameLabel == nil) {
            nameLabel            = [UILabel new];
            nameLabel.textColor    = IColor(189, 189, 189);
            nameLabel.textAlignment = NSTextAlignmentRight;
            [cell.contentView addSubview:nameLabel];
        }
        nameLabel.text        = valueArray[indexPath.row];
    }
    
    [nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(App_Frame_Width - 200 - 30);
        make.centerY.mas_equalTo(cell.contentView);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(21);
    }];
    
    UIImageView *nextImageView = [[UIImageView alloc] initWithFrame:CGRectMake(App_Frame_Width-25, 20, 8, 14)];
    nextImageView.image = IChatUImage(@"PersonCenter_next");
    [cell.contentView addSubview:nextImageView];
    
    if (indexPath.row == 0) {
        nextImageView.y = 31;
    }
    
    return cell;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.row == YLCericationTypeHead) {
        //头像
        [self editHeaderImg];
    }else if(indexPath.row == YLCericationTypeVocation){
        //职业
        [self chooseType:YLEditPersonalTypeProfession row:indexPath.row];
//    }else if (indexPath.row == YLCericationTypeConstellation){
//        //星座
//        [self chooseType:YLEditPersonalTypeXingZuo row:indexPath.row];
    }else if (indexPath.row == YLCericationTypeMarriageM){
        [self chooseType:YLEditPersonalTypeHunyin row:indexPath.row];
    }else if (indexPath.row == YLCericationTypeCity){
        //城市
        [self chooseType:YLEditPersonalTypeCity row:indexPath.row];
    }else if (indexPath.row == YLCericationTypeLables){
        //形象标签
        if (imagelistArray.count != 0){
            [[YLImageLabel shareInstance]imageLabelCustomUI:imagelistArray];
            
            [[YLImageLabel shareInstance] reloadImageLabel:^(NSString *tittle,NSString *idstr) {
                NSString *name = self->apiNameArray[indexPath.row];
                
                [self->editDic setValue:idstr forKey:name];
                self->valueArray[indexPath.row] = tittle;
                
                [self->_editPersonInfoTableView reloadData];
            }];
        }else{
            [SVProgressHUD showInfoWithStatus:@"暂未获取到形象标签列表！"];
        }
        
    }else if(indexPath.row == YLCericationTypeHeight){
        //身高
        [self chooseType:YLEditPersonalTypeHeight row:indexPath.row];
    }else if (indexPath.row == YLCericationTypeAge){
        // 年龄
        [self chooseType:YLEditPersonalTypeAge row:indexPath.row];
    }else if (indexPath.row == YLCericationTypeWeight){
        //体重
        [self chooseType:YLEditPersonalTypeWeight row:indexPath.row];
    }else if (indexPath.row == YLCericationTypePhone){
        YLEditPhoneController *editPhoneVC = [YLEditPhoneController new];
        editPhoneVC.title = @"手机号验证";
        [self.navigationController pushViewController:editPhoneVC animated:YES];
    }else{
        EditInfoViewController *editVC = [[EditInfoViewController alloc] init];
        NSString *name = apiNameArray[indexPath.row];
        NSString *content = @"";
        if (editDic[name]) {
            content = valueArray[indexPath.row];
        }
        editVC.strTitle = tittleArray[indexPath.row];
        editVC.strContent = content;
        editVC.editFinishBlock = ^(NSString * _Nonnull editText) {
            [self->editDic setValue:editText forKey:name];
            self->valueArray[indexPath.row] = editText;
            [self->_editPersonInfoTableView reloadData];
        };
        [self.navigationController pushViewController:editVC animated:YES];
    }
}

- (void)chooseType:(YLEditPersonalType)type row:(NSInteger)row
{
    [[YLEPPickerController shareInstance]customUI];
    
    [[YLEPPickerController shareInstance] reloadPickerViewData:type block:^(NSString *tittle) {
        self->valueArray[row] = tittle;
        NSString *name = self->apiNameArray[row];
        
        if (type == YLEditPersonalTypeHeight) {
            tittle = [tittle stringByReplacingOccurrencesOfString:@" cm" withString:@""];
            
        }else if (type == YLEditPersonalTypeWeight){
            tittle = [tittle stringByReplacingOccurrencesOfString:@" kg" withString:@""];
        }else if (type == YLEditPersonalTypeAge){
            tittle = [tittle stringByReplacingOccurrencesOfString:@" 岁" withString:@""];
        }
        
        [self->editDic setValue:tittle forKey:name];
        [self->_editPersonInfoTableView reloadData];
    }];
}

#pragma mark ----- 修改头像
- (void)editHeaderImg
{
    NSString *mediaType = AVMediaTypeVideo;//读取媒体类型
    AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:mediaType];//读取设备授权状态
    if(authStatus == AVAuthorizationStatusRestricted || authStatus == AVAuthorizationStatusDenied){
        [UIAlertCon_Extension seeWeixinOrPhone:@"此功能会在选择图片作为您的头像服务中访问您的相机权限" type:UIAlertControllerStyleAlert controller:self delSel:^(UIAlertAction *okSel) {
            NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
            if([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
                [[UIApplication sharedApplication] openURL:settingsURL];
            }
        } oktittle:@"去开启"];
    }else{
        [UIAlertCon_Extension alertViewChoosePictureOrCamera:@"选择图片作为您在该app的头像"
                                              type:UIAlertControllerStyleActionSheet
                                         controller:self
                                       choosePicture:^(UIAlertAction *okSel)
         {
             [[YLChoosePicture shareInstance] choosePicture:self type:YLPickImageTypeAlbum pickBlock:^(UIImage *pickImage) {
                 self->headUploadImg = pickImage;
                 [YLUserDefault saveHeadImage:pickImage];
                 
                 [self->_editPersonInfoTableView reloadData];
             }];
         } camera:^(UIAlertAction *okSel) {
             [[YLChoosePicture shareInstance] choosePicture:self type:YLPickImageTypeCamera pickBlock:^(UIImage *pickImage) {
                 self->headUploadImg = pickImage;
                 [YLUserDefault saveHeadImage:pickImage];
                 
                 [self->_editPersonInfoTableView reloadData];
             }];
         }];
    }
}

#pragma mark ---- 上传头像
- (void)uploadHeadImage:(UIImage *)headImage view:(UIView *)view
{
    [[YLUploadImageExtension shareInstance] uploadImage:self->headUploadImg uplodImageblock:^(NSString *backImageUrl) {
        if (backImageUrl.length == 0) {
            return;
        }
        [view removeFromSuperview];
        [self->editDic setValue:backImageUrl forKey:@"t_handImg"];
        
//        [SLDefaultsHelper saveSLDefaults:self->editDic[@"t_nickName"] key:@"user_nick_name"];
//        [SLDefaultsHelper saveSLDefaults:backImageUrl key:@"user_head_image"];
        
        //更新IM头像和昵称
//        [[TIMFriendshipManager sharedInstance] modifySelfProfile:@{TIMProfileTypeKey_Nick:self->editDic[@"t_nickName"],TIMProfileTypeKey_FaceUrl:backImageUrl} succ:nil fail:nil];
        
        [YLNetworkInterface updatePersonalData:self->editDic editblock:^(BOOL isSuccess) {
            
            if (isSuccess) {
                [self.navigationController popToRootViewControllerAnimated:YES];
            }
        }];
    }];
}


- (IBAction)admitButtonBeClicked:(id)sender {
    
    [editDic setValue:[NSNumber numberWithInt:[YLUserDefault userDefault].t_id] forKey:@"userId"];
    
    if ([YLUserDefault userDefault].t_role == 1) {
        if (_coverModelImageArray.count == 0) {
            [SVProgressHUD showInfoWithStatus:@"主播封面必传！"];
            return;
        }
    }
    
    
    if (headUploadImg != nil) {
        UIView *view = [UIView new];
        view.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height);
        view.backgroundColor = KBLACKCOLOR;
        view.alpha = .3;
        [keyWindowView addSubview:view];

        [SVProgressHUD showWithStatus:@"修改资料中..."];
        
        [self uploadHeadImage:headUploadImg view:view];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(20 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [view removeFromSuperview];
        });

    }else{
//        UIView *view = [UIView new];
//        view.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height);
//        view.backgroundColor = KBLACKCOLOR;
//        view.alpha = .3;
//        [keyWindowView addSubview:view];

        [SVProgressHUD showWithStatus:@"修改资料中..."];

        [YLNetworkInterface updatePersonalData:self->editDic editblock:^(BOOL isSuccess) {
            if (isSuccess) {
                //更新IM头像和昵称
                
                [SLDefaultsHelper saveSLDefaults:self->editDic[@"t_nickName"] key:@"user_nick_name"];
                
                [[TIMFriendshipManager sharedInstance] modifySelfProfile:@{TIMProfileTypeKey_Nick:self->editDic[@"t_nickName"]} succ:nil fail:nil];
                
                [self.navigationController popToRootViewControllerAnimated:YES];
            }
        }];
    }
}




@end
