//
//  CustomURLProtocol.h
//  OCTemplate
//
//  Created by 何猛 on 2018/3/7.
//  Copyright © 2018年 HeMeng. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface GLWebViewCacheModel : NSObject
@property (nonatomic, strong) NSURLResponse *response;
@property (nonatomic, strong) NSMutableData *data;

- (id)initWithDict:(NSDictionary *)dict;
@end



@interface CustomURLProtocol : NSURLProtocol

@end

