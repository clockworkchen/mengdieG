//
//  BigLivingPeopleListTableViewDataSource.m
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingPeopleListTableViewDataSource.h"

@implementation BigLivingPeopleListTableViewDataSource

- (Class)tableView:(UITableView *)tableView cellClassForObject:(SLBaseListModel *)model {
    if ([model isKindOfClass:[BigLivingPeopleListModel class]]) {
        return [BigLivingPeopleListTableViewCell class];
    }
    return nil;
}

@end
