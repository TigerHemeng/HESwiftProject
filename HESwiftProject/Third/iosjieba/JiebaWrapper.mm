//
//  iosjiebaWrapper.m
//  SwiftJiebaDemo
//
//  Created by Qiwihui on 1/15/19.
//  Copyright © 2019 Qiwihui. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "JiebaWrapper.h"
#include "Segmentor.h"
#include "Jieba.hpp"
#include "KeywordExtractor.hpp"

//https://github.com/yanyiwu/iosjieba

@implementation JiebaWrapper

+ (instancetype)sharedInstance {
    static JiebaWrapper *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[JiebaWrapper alloc] init];
        NSString *dictPath = [NSString stringWithFormat:@"%@/iosjieba.bundle/dict/jieba.dict.small.utf8",[NSBundle mainBundle].resourcePath];
        NSString *hmmPath = [NSString stringWithFormat:@"%@/iosjieba.bundle/dict/hmm_model.utf8",[NSBundle mainBundle].resourcePath];
        NSString *userDictPath = [NSString stringWithFormat:@"%@/iosjieba.bundle/dict/user.dict.utf8",[NSBundle mainBundle].resourcePath];
        NSString *idfPath = [NSString stringWithFormat:@"%@/iosjieba.bundle/dict/idf.utf8",[NSBundle mainBundle].resourcePath];
        NSString *stopPath = [NSString stringWithFormat:@"%@/iosjieba.bundle/dict/stop_words.utf8",[NSBundle mainBundle].resourcePath];
        [instance objcJiebaInit:dictPath forPath:hmmPath forDictPath:userDictPath idfPath:idfPath stopPath:stopPath];
    });
    return instance;
}

- (void) objcJiebaInit: (NSString *) dictPath forPath: (NSString *) hmmPath forDictPath: (NSString *) userDictPath idfPath:(NSString *)idfPath stopPath:(NSString *)stopPath {
    
    const char *cDictPath = [dictPath UTF8String];
    const char *cHmmPath = [hmmPath UTF8String];
    const char *cUserDictPath = [userDictPath UTF8String];
    const char *cIdfPath = [idfPath UTF8String];
    const char *cStopPath = [stopPath UTF8String];
    
    JiebaInit(cDictPath, cHmmPath, cUserDictPath, cIdfPath, cStopPath);
    
}

- (void) objcJiebaCut: (NSString *) sentence toWords: (NSMutableArray *) words {
    
    const char* cSentence = [sentence UTF8String];
    
    std::vector<std::string> wordsList;
    for (int i = 0; i < [words count];i++)
    {
        wordsList.push_back(wordsList[i]);
    }
    JiebaCut(cSentence, wordsList);
    
    [words removeAllObjects];
    std::for_each(wordsList.begin(), wordsList.end(), [&words](std::string str) {
        id nsstr = [NSString stringWithUTF8String:str.c_str()];
        [words addObject:nsstr];
    });
    
    
}

- (void)objcJiebaCut:(NSString *)sentence toKeywords:(NSMutableArray *)keywords {
    
    const char* cSentence = [sentence UTF8String];
    std::vector<cppjieba::KeywordExtractor::Word> words = JiebaCutKeywords(cSentence);
    std::for_each(words.begin(), words.end(), [&keywords](cppjieba::KeywordExtractor::Word word) {

        id wordString = [NSString stringWithUTF8String:word.word.c_str()];
        [keywords addObject:wordString];
    });
}

@end
