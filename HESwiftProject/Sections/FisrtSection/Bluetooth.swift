//
//  Bluetooth.swift
//  HESwiftProject
//
//  Created by HeMeng on 2026/5/27.
//  Copyright © 2026 hemeng. All rights reserved.
//

import Foundation
import CoreBluetooth

class BluetoothController: HEViewController {
    var centralManager: CBCentralManager?
    var peripheral: CBPeripheral?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.centralManager = CBCentralManager(delegate: self, queue: nil, options: nil)
        self.centralManager?.scanForPeripherals(withServices: nil, options: nil)
        
    }
    
}

extension BluetoothController: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        
    }
    
    // 发现外围设备
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        
        let localName = advertisementData["kCBAdvDataLocalName"] ?? ""
        let data = advertisementData["kCBAdvDataManufacturerData"] as? Data
        debugPrint("localName = \(localName), \(data?.count ?? 0)")
        self.peripheral = peripheral
        self.centralManager?.connect(peripheral, options: nil)
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        debugPrint("Peripheral connected")
        peripheral.delegate = self;
        peripheral.discoverServices(nil)
    }
}

extension BluetoothController: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: (any Error)?) {
        guard let services = peripheral.services else {
            return
        }
        for service in services {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: (any Error)?) {
        guard let characteristics = service.characteristics else {
            return
        }
        for characteristic in characteristics {
            // 单次读取值
            peripheral.readValue(for: characteristic)
            // 订阅值
            peripheral.setNotifyValue(true, for: characteristic)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: (any Error)?) {
        
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: (any Error)?) {
        
    }
}
