//
//  Segmentor.h
//  iosjieba
//
//  Created by yanyiwu on 14/12/24.
//  Copyright (c) 2014年 yanyiwu. All rights reserved.
//

#ifndef __iosjieba__Segmentor__
#define __iosjieba__Segmentor__

#include <stdio.h>

#include "cppjieba/MixSegment.hpp"
#include <string>
#include <vector>
#include "Jieba.hpp"
#include "KeywordExtractor.hpp"

extern cppjieba::MixSegment * globalSegmentor;

void JiebaInit(const std::string& dictPath, const std::string& hmmPath, const std::string& userDictPath, const std::string& idfPath, const std::string& stopPath);

void JiebaCut(const std::string& sentence, std::vector<std::string>& words);
std::vector<cppjieba::KeywordExtractor::Word> JiebaCutKeywords(const std::string& sentence);

#endif /* defined(__iosjieba__Segmentor__) */
