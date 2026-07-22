//
//  iosjiebaWrapper.h
//  SwiftJiebaDemo
//
//  Created by Qiwihui on 1/15/19.
//  Copyright © 2019 Qiwihui. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface JiebaWrapper : NSObject
+ (JiebaWrapper *)sharedInstance;
- (void)objcJiebaCut:(NSString *)sentence toWords:(NSMutableArray *)words;
- (void)objcJiebaCut:(NSString *)sentence toKeywords:(NSMutableArray *)keywords;

@end
