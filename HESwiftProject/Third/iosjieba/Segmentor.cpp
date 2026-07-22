//
//  Segmentor.cpp
//  iosjieba
//
//  Created by yanyiwu on 14/12/24.
//  Copyright (c) 2014年 yanyiwu. All rights reserved.
//

#include "Segmentor.h"
#include <iostream>

using namespace cppjieba;

cppjieba::MixSegment * globalSegmentor;
cppjieba::Jieba *jieba;

void JiebaInit(const string& dictPath, const string& hmmPath, const string& userDictPath, const string& idfPath, const string& stopPath)
{
    if(globalSegmentor == NULL) {
        
        globalSegmentor = new MixSegment(dictPath, hmmPath, userDictPath);
        
    }
    cout << __FILE__ << __LINE__ << endl;
    
    if (jieba == NULL) {
        jieba = new Jieba(dictPath,
                  hmmPath,
                  userDictPath,
                  idfPath,
                  stopPath);
    }
//    cppjieba::Jieba jieba(dictPath,
//                          hmmPath,
//                          userDictPath,
//            idfPath,
//            stopPath);
}

void JiebaCut(const string& sentence, vector<string>& words)
{
    assert(globalSegmentor);
    globalSegmentor->Cut(sentence, words);
    cout << __FILE__ << __LINE__ << endl;
    cout << words << endl;
}

vector<cppjieba::KeywordExtractor::Word> JiebaCutKeywords(const string& sentence)
{
    //查看分词的词性
//    vector<pair<string, string> > tagres;
//    jieba->Tag(sentence, tagres);
//    cout << sentence << endl;
//    cout << tagres << endl;
    
    cout << "[demo] Keyword Extraction" << endl;
    const size_t topk = 5;
    vector<cppjieba::KeywordExtractor::Word> keywordres;
    jieba->extractor.Extract(sentence, keywordres, topk);
    cout << sentence << endl;
    cout << keywordres << endl;
    
    return keywordres;
}
