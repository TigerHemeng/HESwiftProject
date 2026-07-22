//
//  HELocationManager.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/4/13.
//  Copyright © 2021 hemeng. All rights reserved.
//

import Foundation
import CoreLocation

class HELocationManager: NSObject, CLLocationManagerDelegate {
    static let shared: HELocationManager = {
        let instance = HELocationManager.init()
        return instance
    }()
    
    private lazy var locationManager: CLLocationManager = {
        let manager = CLLocationManager.init()
        //定位的精度,精确度越高, 越耗电, 定位时间越长
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        // 每隔多米定位一次
        //manager.distanceFilter = 100
        manager.delegate = self
        //允许后台获取用户位置，需要配合勾选后台模式 location updates
        //manager.allowsBackgroundLocationUpdates = true
        
        return manager
    }()
    
    ///获取两个经纬坐标点之间的距离
    func distance(with location1: (latitude: Double, longitude: Double), and location2: (latitude: Double, longitude: Double)) -> Double {
        let location1 = CLLocation.init(latitude: location1.latitude, longitude: location1.longitude)
        let location2 = CLLocation.init(latitude: location2.latitude, longitude: location2.longitude)
        let distance = location1.distance(from: location2)
        debugPrint("distance = \(distance)")
        return distance
    }
    
    ///定位当前位置
    func startUpdatingLocation() {
        guard CLLocationManager.locationServicesEnabled() else {
            return
        }
//        let status: CLAuthorizationStatus
//        if #available(iOS 14.0, *) {
//            status = locationManager.authorizationStatus
//        } else {
//            status = CLLocationManager.authorizationStatus()
//        }
        
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    /// 开始监听设备朝向
    func startUpdatingHeading() {
        // 每隔多少度更新一次
        locationManager.headingFilter = 2
        locationManager.startUpdatingHeading()
    }
    
    /// 开启区域监听
    func startMonitoringForRegion() {
        let center = CLLocationCoordinate2D.init(latitude: 21.13, longitude: 123.456)
        let region = CLCircularRegion.init(center: center, radius: 1000, identifier: "walden")
        //locationManager.startMonitoring(for: region)
        locationManager.requestState(for: region)
    }
    
    
    //MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let currentLocation = locations.last else {
            return
        }
        let geoCoder = CLGeocoder.init()
        geoCoder.reverseGeocodeLocation(currentLocation) { (placemarks, error) in
            guard error == nil else { return }
            guard let placemark = placemarks?.first else { return }
            var currentCity = placemark.locality
            if currentCity == nil {
                currentCity = placemark.administrativeArea
            }
            debugPrint("currentTime = \(CFAbsoluteTimeGetCurrent())")
            debugPrint("addressDictionary = \(placemark.addressDictionary!)")
            debugPrint("name = \(placemark.name), thoroughfare = \(placemark.thoroughfare), subThoroughfare = \(placemark.subThoroughfare), locality = \(placemark.locality), subLocality = \(placemark.subLocality), administrativeArea = \(placemark.administrativeArea), subAdministrativeArea = \(placemark.subAdministrativeArea), postalCode = \(placemark.postalCode), isoCountryCode = \(placemark.isoCountryCode), country = \(placemark.country), inlandWater = \(placemark.inlandWater), ocean = \(placemark.ocean), areasOfInterest = \(placemark.areasOfInterest)")
            //self.locationManager.stopUpdatingLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        
    }
    
    /**
     *  获取到手机朝向时调用
     *  @param manager    位置管理者
     *  @param newHeading 朝向对象
     */
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        /**
         *  CLHeading
         *  magneticHeading : 磁北角度
         *  trueHeading : 真北角度
         */
        let angle = newHeading.magneticHeading
        // 把角度转弧度
        let angleR = CGFloat(angle / 180.0 * Double.pi)
        // 旋转图片
        UIView.animate(withDuration: 0.25) {
            //更新指南针view
            let view = UIView.init()
            view.transform = CGAffineTransform.init(rotationAngle: -angleR)
        }
    }
    
    //进入监听的区域
    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        debugPrint("进入监听的区域 -- \(region.identifier)")
    }
    
    //离开监听的区域
    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        debugPrint("离开监听的区域 -- \(region.identifier)")
    }
    
    func locationManager(_ manager: CLLocationManager, didDetermineState state: CLRegionState, for region: CLRegion) {
        debugPrint("\(region.identifier)区域状态 state = \(state.rawValue)")
    }
}
