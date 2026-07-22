//
//  HEParseHTMLViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/5/28.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit
import Alamofire
import WebKit

class HEParseHTMLViewController: HEViewController {

    private var webView: WKWebView!
    override func viewDidLoad() {
        super.viewDidLoad()

//        let htmlString = try? String.init(contentsOf: URL.init(string: "https://c.y.qq.com/base/fcgi-bin/u?__=D9zreXX")!, encoding: .utf8)
//        debugPrint("htmlString = \(htmlString!)")
        
        //parseWeb()
        
        //let data = try? Data.init(contentsOf: URL.init(string: "https://music.163.com/#/song?id=1807449213&uct=kk0YoLU28TiRcSVOk5ux9w%3D%3D&app_version=8.2.16")!)
        //parseNeteaseMusicFromHTML()
        getQQMusicUrl()
        
        //重定向参考：https://www.jianshu.com/p/613ea8f758a8
        let connection = NSURLConnection.init(request: URLRequest.init(url: URL.init(string: "https://c.y.qq.com/base/fcgi-bin/u?__=Htr2eXA")!), delegate: self)
        connection?.start()
        
//        if let data = try? Data.init(contentsOf: URL.init(string: "https://www.kugou.com/song/#hash=0E43F7A36C2D7D466394802837018CE9&album_id=1595289")!) {
//            parseKugouMusicFromHTML(data)
//        }
        
        
        debugPrint("提取出的链接 = \(getWebsitesWithString(url: "肖战《余年》(《庆余年》电视剧片尾曲) https://c.y.qq.com/base/fcgi-bin/u?__=caAtzrM @QQ音乐"))")
    }
    
    ///用正则表达式从文案中提取有效链接
    func getWebsitesWithString(url: String) -> [String] {
        //NSString *regulaStr = @"\\bhttps?://[a-zA-Z0-9\\-.]+(?::(\\d+))?(?:(?:/[a-zA-Z0-9\\-._?,'+\\&%$=~*!():@\\\\]*)+)?";
        let regulaStr = "((http[s]{0,1}|ftp)://[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)|(www.[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)"
        let regex = try? NSRegularExpression.init(pattern: regulaStr, options: .caseInsensitive)
        
        let arrayOfAllMatches = regex?.matches(in: url, options: .reportProgress, range: NSRange.init(location: 0, length: url.count))
        var result = [String]()
        for match in arrayOfAllMatches! {
            let substringForMatch = (url as NSString).substring(with: match.range)
            result.append(substringForMatch)
            debugPrint("substringForMatch = \(substringForMatch)")
        }
        return result
    }
    
    private func parseWeb() {
        let data = try? Data.init(contentsOf: URL.init(string: "https://mp.weixin.qq.com/s/R9qEW0wL5Yjs9Xjm7rS99g")!)
        let doc = TFHpple.init(htmlData: data)
        var title: String?
        if let elements = doc?.search(withXPathQuery: "//meta[@property='og:title']") as? [TFHppleElement], let element = elements.first {
            title = element.attributes["content"] as? String
        } else if let element = doc?.search(withXPathQuery: "//title")?.first as? TFHppleElement {
            title = element.text()
            debugPrint("raw = \(element.raw ?? ""), tagName = \(element.tagName ?? ""), attributes = \(element.attributes), value = \(element.object(forKey: "property")), content = \(element.content), text = \(element.text())")
        }
        debugPrint("title = \(title ?? "默认标题")")
        var linkUrl: String?
        if let elements = doc?.search(withXPathQuery: "//meta[@property='og:url']") as? [TFHppleElement], let element = elements.first {
            linkUrl = element.attributes["content"] as? String
        }
        debugPrint("linkUrl = \(linkUrl ?? "")")
        var image: String?
        if let elements = doc?.search(withXPathQuery: "//meta[@property='og:image']") as? [TFHppleElement], let element = elements.first {
            image = element.attributes["content"] as? String
        }
        debugPrint("image = \(image ?? "")")
        var description: String?
        if let elements = doc?.search(withXPathQuery: "//meta[@property='og:description']") as? [TFHppleElement], let element = elements.first {
            description = element.attributes["content"] as? String
        }
        debugPrint("description = \(description ?? "")")
        var site_name: String?
        if let elements = doc?.search(withXPathQuery: "//meta[@property='og:site_name']") as? [TFHppleElement], let element = elements.first {
            site_name = element.attributes["content"] as? String
        }
        debugPrint("site_name = \(site_name ?? "")")
    }
    
    private func parseNeteaseMusicFromHTMLData(_ htmlData: Data) {
        let doc = TFHpple.init(htmlData: htmlData)
        
        if let elements = doc?.search(withXPathQuery: "//iframe") as? [TFHppleElement] {
//            guard let metas = element.children as? [TFHppleElement] else {
//                return
//            }
//            for meta in metas {
//                debugPrint("raw = \(element.raw), tagName = \(element.tagName), attributes = \(element.attributes), value = \(element.object(forKey: "property")), content = \(element.content), text = \(element.text())")
//            }
            for element in elements {
                debugPrint("tagName = \(element.tagName ?? ""), attributes = \(element.attributes), value = \(element.object(forKey: "property") ?? ""), content = \(element.content), text = \(element.text() ?? "")")
                debugPrint("ele.count = \(element.raw ?? "")")
            }
            guard let element = elements.first else {
                return
            }
            let iframeDoc = TFHpple.init(htmlData: element.raw.data(using: .utf8))
            var typeElement: TFHppleElement?
            if let elements = iframeDoc?.search(withXPathQuery: "//meta[@property='og:type']") as? [TFHppleElement] {
                for element in elements {
                    if element.attributes["content"] as? String == "music.song" {
                        typeElement = element
                        break
                    }
                }
            }
            if let element = typeElement {
                debugPrint("是一首音乐")
                if let subElements = element.parent.children(withTagName: "meta") as? [TFHppleElement] {
                    for element in subElements {
                        debugPrint("raw = \(element.raw), tagName = \(element.tagName), attributes = \(element.attributes), value = \(element.object(forKey: "property")), content = \(element.content), text = \(element.text())")
                    }
                }
            }
        }
        
    }
    
    private func parseQQMusicFromHTML(_ htmlData: Data) {
        let doc = TFHpple.init(htmlData: htmlData)
        
        var songName: String?
        var singer: String?
        var imageUrl: String?
        var albumMid: String?
        if let modData = doc?.peekAtSearch(withXPathQuery: "//div[@class='mod_data']") {
            if var image = modData.firstChild(withClassName: "data__cover")?.firstChild(withTagName: "img")?.attributes?["src"] as? String {
                if !image.hasPrefix("http") {
                    image.insert(contentsOf: "https:", at: image.startIndex)
                }
                imageUrl = image
            }
            
            if let data = modData.firstChild(withClassName: "data__cont") {
                songName = data.firstChild(withClassName: "data__name")?.firstChild.text()
                singer = data.firstChild(withClassName: "data__singer")?.firstChild(withTagName: "a")?.text()
                if let dataInfo = data.firstChild(withClassName: "data__info")?.children as? [TFHppleElement] {
                    for element in dataInfo {
                        if element.text() == "专辑：", let classN = element.attributes["class"] as? String, classN == "data_info__item_song" {
                            if let a = element.firstChild(withTagName: "a") {
                                let href = a.attributes["href"] as? String
                                albumMid = href?.components(separatedBy: "/").last
                                break
                            }
                        }
                    }
                }
            }
            debugPrint("songName = \(songName ?? ""), singer = \(singer ?? ""), imageUrl = \(imageUrl ?? ""), albumMid = \(albumMid ?? "")")
        } else {
            debugPrint("分享的不是歌曲")
        }
        
    }
    
    private func getQQMusicUrl() {
        let param: [String: Any] = [
            "guid": "7850810176",
            "songmid": ["001e7VNQ43nv4W"],//001e7VNQ43nv4W  //000bFWrY2VrdVp
            "songtype": [0],
            "uin": "0",
            "loginflag": 0,
            "platform": "23",
            "h5to": "speed"
        ]
        let req_0: [String: Any] = [
            "module": "vkey.GetVkeyServer",
            "method": "CgiGetVkey",
            "param": param
        ]
        let comm: [String: Any] = [
            "g_tk": 5381,
            "uin": 0,
            "format": "json",
            "platform": "h5"
        ]
        let params = ["req_0": req_0, "comm": comm]
        let headers = [HTTPHeader.init(name: "content-type", value: "application/x-www-form-urlencoded"),
                       HTTPHeader.init(name: "accept", value: "*/*"), HTTPHeader.init(name: "accept-encoding", value: "br;q=1.0,gzip;q=0.9,deflate;q=0.8"), HTTPHeader.init(name: "cookie", value: "pgv_pvid=9105923353"), HTTPHeader.init(name: "accept-language", value: "zh-Hans-CN;q=1.0,en-CN;q=0.9,zh-Hant-CN;q=0.8,th-CN;q=0.7"), HTTPHeader.init(name: "content-length", value: "253"), HTTPHeader.init(name: "user-agent", value: "jike/7.17.0(com.ruguoapp.jike;build:1901;iOS 14.4.2)")]
        
        var request = URLRequest.init(url: URL.init(string: "https://u.y.qq.com/cgi-bin/musicu.fcg")!)
        request.httpMethod = "POST"
        let bodyData = try? JSONSerialization.data(withJSONObject: params, options: JSONSerialization.WritingOptions.prettyPrinted)
        request.httpBody = bodyData
        //request.headers = HTTPHeaders.init(headers)
        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            if let err = error {
                debugPrint("get music fail, error = \(err)")
                return
            }
            if let data = data {
                let object = try? JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers)
                debugPrint("get music data = \(object as! [String: Any])")
            }
        }
        task.resume()
    }
    
    func getQQMusicUrl2() {
        let params = [
            "comm" : [
              "ifa" : "",
              "OpenUDID" : "C6DCEF695A5E4AC2933CB1A80E606F33",
              "mnc" : "",
              "psrf_qqopenid" : "2858EFE354C658B88B5F37BB1BDDE906",
              "traceid" : "12_3781870021_225380326",
              "psrf_qqaccess_token" : "506F5F5637869619B7252DB81D357ED8",
              "fPersonality" : "0",
              "chunk" : "0",
              "osver" : "14.6",
              "v4ip" : "122.224.243.155",
              "chid" : "001",
              "nettype" : "2",
              "webp" : "0",
              "mcc" : "460",
              "ct" : "1",
              "v" : "90",
              "sid" : "202106091556213781870021",
              "teenMode" : "0",
              "patch" : "106",
              "uid" : "3781870021",
              "ifv" : "4F87A7CB-C16F-4BB9-87BF-D25E9F03CEBE",
              "jailbreak" : "0",
              "cv" : "101300",
              "psrf_access_token_expiresAt" : "1623311786",
              "gray" : "0",
              "tmeLoginType" : "2",
              "tmeAppID" : "qqmusic",
              "qq" : "915350274",
              "authst" : "Q_H_L_2e2T0360eukAqIJJhKVLHzXOJbB8Tp0fGVgl4WYvxFbe-5D81XBpUMOS85qqyo6",
              "gzip" : "1"
            ],
            "QMShareTitleCgi144" : [
              "module" : "music.share.ShareInfoServer",
              "method" : "GetShareInfo",
              "param" : [
                "author" : "æä¿æ°",
                "subType" : "1",
                "payType" : 0,
                "mid" : "002NmjQb4DhZr6",
                "subtitle" : "",
                "title" : "æ¹æ",
                "iType" : 1
              ]
            ]
          ]
        let headers = [HTTPHeader.init(name: "Sign", value: "VEtDQkZIT1RaV0FRw0D06Jn1pVcUfBUTlp/smYWSZ4g="),
                       HTTPHeader.init(name: "Mask", value: "+vNSM3GnifSycTv59OGpbPxEoPfE3r8PcKhTN5WaOcOsV7AYsKGJ0cLrbve+Lj7nlqQmt6qvi2LcEkXle4HtGfXPrRHIPBPyQKR8GLRraCY="), HTTPHeader.init(name: "x-sign-data-type", value: "json")]
        //https://u6.y.qq.com/cgi-bin/musics.fcg
        var request = URLRequest.init(url: URL.init(string: "https://u6.y.qq.com/cgi-bin/musics.fcg")!)
        request.httpMethod = "POST"
        let bodyData = try? JSONSerialization.data(withJSONObject: params, options: JSONSerialization.WritingOptions.prettyPrinted)
        request.httpBody = bodyData
        request.headers = HTTPHeaders.init(headers)
        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            if let err = error {
                debugPrint("get music fail2, error = \(err)")
                return
            }
            if let data = data {
                let newData = String.init(data: data, encoding: .utf8)
                debugPrint("newData = \(newData)")
                let object = try? JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers)
                debugPrint("get music data2 = \(object)")
            }
        }
        task.resume()
        
        AF.request("https://u6.y.qq.com/cgi-bin/musics.fcg", method: .post, parameters: params, headers: HTTPHeaders.init(headers), requestModifier: { (urlRequest) in
            
        }).responseJSON { (response) in
            switch response.result {
            case .success:
                if let dic = response.value as? Dictionary<String, Any> {
                    debugPrint("AFRequest dic = \(dic)")
                } else {
                    debugPrint("AFRequest value = \(response.value)")
                }
            case let .failure(error):
                debugPrint("AFRequest error = \(error)")
            }
        }
    }
    
    
    private func parseKugouMusicFromHTML(_ htmlData: Data) {
        let doc = TFHpple.init(htmlData: htmlData)
        
        var songName: String?
        var singer: String?
        var imageUrl: String?
        var albumMid: String?
        var albumName: String?
        if let songData = doc?.peekAtSearch(withXPathQuery: "//div[@class='songContent fl']") {
            songName = songData.firstChild(withClassName: "songName clearfix")?.firstChild(withClassName: "audioName")?.text()
            
            if let data = songData.firstChild(withClassName: "songDetail clearfix") {
                singer = data.firstChild(withClassName: "singerName fl")?.firstChild(withTagName: "a")?.text()
                albumName = data.firstChild(withClassName: "albumName fl")?.firstChild(withTagName: "a")?.text()
                if let albumLinkUrl = data.firstChild(withClassName: "albumName fl")?.firstChild(withTagName: "a")?.attributes["href"] as? String {
                    //href="https://www.kugou.com/album/1595289.html"
                    albumMid = URL.init(string: albumLinkUrl)?.path.components(separatedBy: "/").last
                }
            }
            debugPrint("songName = \(songName ?? ""), singer = \(singer ?? ""), imageUrl = \(imageUrl ?? ""), albumMid = \(albumMid ?? ""), albumName = \(albumName ?? "")")
            //酷狗请求播放地址的接口：https://wwwapi.kugou.com/yy/index.php?r=play/getdata&hash=0E43F7A36C2D7D466394802837018CE9&album_id=1595289
        } else {
            debugPrint("分享的不是歌曲")
        }
    }
}


extension HEParseHTMLViewController: NSURLConnectionDataDelegate {
    func connection(_ connection: NSURLConnection, willSend request: URLRequest, redirectResponse response: URLResponse?) -> URLRequest? {
        if let redirectResponse = response {
            //statusCode: 301-永久重定向  302-临时重定向
            debugPrint("statusCode = \((redirectResponse as! HTTPURLResponse).statusCode), 重定向前的地址：\(redirectResponse.url)，重定向后的地址：\(request.url)")
            var songmid: String?
            if let queryArr = request.url?.query?.components(separatedBy: "&") {
                for query in queryArr {
                    let arr = query.components(separatedBy: "=")
                    if let key = arr.first, key == "songmid", let value = arr.last {
                        songmid = value
                    }
                }
            }
            debugPrint("songmid = \(songmid ?? "")")
            if let songmid = songmid {
                let urlStr =  "https://y.qq.com/n/ryqq/songDetail/" + songmid + "?songtype=0&ADTAG=h5_playsong"
                let data = try? Data.init(contentsOf: URL.init(string: urlStr)!)
                parseQQMusicFromHTML(data!)
                
                let url =  "https://u.y.qq.com/cgi-bin/musicu.fcg?format=json&data=%7B%22req_0%22%3A%7B%22module%22%3A%22vkey.GetVkeyServer%22%2C%22method%22%3A%22CgiGetVkey%22%2C%22param%22%3A%7B%22guid%22%3A%22358840384%22%2C%22songmid%22%3A%5B%22" + songmid + "%22%5D%2C%22songtype%22%3A%5B0%5D%2C%22uin%22%3A%221443481947%22%2C%22loginflag%22%3A1%2C%22platform%22%3A%2220%22%7D%7D%2C%22comm%22%3A%7B%22uin%22%3A%2218585073516%22%2C%22format%22%3A%22json%22%2C%22ct%22%3A24%2C%22cv%22%3A0%7D%7D"
                debugPrint("请求播放url的 接口：\(url)")
            }
        }
        return request
    }
}
