//
//  HEStructPointerVC.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/1/29.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

/*
 结构体在内存中的分配
 1、结构体每个成员相对于结构体首地址的偏移量都是这个成员大小的整数倍，如果有需要，编译器会在成员之间加上填充字节。
 2、结构体的总大小为结构体最宽成员大小的整数倍。
 3、结构体变量的首地址能够被其最宽基本类型成员的大小所整除。
 4、对于结构体成员属性中包含结构体变量的复合型结构体，在确定最宽基本类型成员时，应当包括复合类型成员的子成员。但在确定复合类型成员的偏移位置时则是将复合类型作为整体看待。
 5、总结：结构体的大小等于最后一个成员的偏移量加上其大小再加上末尾的填充字节数目，即：sizeof(struct) = offsetof( last item) + sizeof (last item) + sizeof( trailing padding)
 
 *** 如果手动设置了编译器的对齐字节数，不同的对齐，结果也不一样，每个成员分别按自己的对齐字节数和PPB（指定的对齐字节数）两个字节数最小的那个对齐，这样可以最小化长度
 
 c语言 结构体基本类型的字节数
 char: 1
 int: 4
 long: 8
 double: 8
 
 OC 结构体
 CGFloat: 8
 
 swift结构体的基本类型的字节数
 Bool: 1 Btye
 Int: 8 Byte
 Float: 4 Byte
 Double: 8 Byte
 String: 16 Byte

 链接：https://www.jianshu.com/p/86b60d00b2a9
 */

struct User {
    var ID: Int
    var age: Int
}

public struct Person {
      var age: Int
      var firstName: String
      var lastName: String
      var phoneNumber: PhoneNumber
}
public struct PhoneNumber {
    var number: String
    var type: String
}

//链接：https://www.jianshu.com/p/5af6dd658d91
class HEStructPointerVC: HEViewController {
    
    // 获取指针指向地址存储的值
    private func readPacketCallback(userData: UnsafeMutableRawPointer) {
        //let context = Unmanaged<FFMpegMediaFrameSourceContext>.fromOpaque(userData).takeUnretainedValue()
        //context is FFMpegMediaFrameSourceContext
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        //MARK: 创建一个指针
        /*
        与 Swift 中其他对象的自动内存管理不同，对于指针的管理，是需要我们手动进行内存的申请和释放的。一个 UnsafeMutablePointer 的内存有三种可能状态：

        内存没有被分配，这意味着这是一个 null 指针，或者是之前已经释放过
        内存进行了分配，但是值还没有被初始化
        内存进行了分配，并且值已经被初始化
        其中只有第三种状态下的指针是可以保证正常使用的。
        */
        //申请了一个 Int大小的内存，并返回指向这块内存的指针：
        let intPtr = UnsafeMutablePointer<Int>.allocate(capacity: 1)
        //对这个指针的内容进行初始化
        intPtr.initialize(to: 10)//inPtr.pointee = 10
        debugPrint("intPtr.pointer = \(intPtr.pointee)")
        //在完成初始化后，我们就可以通过 pointee来操作指针指向的内存值了
        intPtr.deinitialize(count: 1)//用来销毁指针指向的对象
        intPtr.deallocate()//用来释放之前申请的内存
        
        
        //MARK: 获取集合的指针
        var array = [1, 2, 3, 4, 5]
        let arrayPtr = UnsafeMutableBufferPointer<Int>.init(start: &array, count: array.count)
        if let basePtr = arrayPtr.baseAddress {// baseAddress 是第一个元素的指针，类型为 UnsafeMutablePointer<Int>
            print(basePtr.pointee)  // 1
            basePtr.pointee = 10
            print(basePtr.pointee) // 10
            
            //下一个元素
            let nextPtr = basePtr.successor()
            print(nextPtr.pointee) // 2
        }
        
        
        //MARK: 操作变量的指针
        //申明变量，并获取变量地址, 创建一个user变量 ID初始值问为1 age初始值为3，通过指针设置ID值为2 设置age值为3
        var user = User(ID: 1, age: 3)
        let userPointer = withUnsafeMutablePointer(to: &user) { $0 }
        //打印user指针的值
        print(userPointer.pointee, userPointer)
        //User(ID: 1, age: 3)

        //获取user ID的指针
        //unsafeBitCast 是非常危险的操作，它会将一个指针指向的内存强制按位转换为目标的类型。因为这种转换是在 Swift 的类型管理之外进行的，因此编译器无法确保得到的类型是否确实正确
        let userIDPointer = unsafeBitCast(userPointer, to: UnsafeMutablePointer<Int>.self)
        //设置ID的值为2
        userIDPointer.pointee = 2
        print(userPointer.pointee, userIDPointer)
        //User(ID: 2, age: 3)

        //获取user age的指针
        let agePointer = userIDPointer.advanced(by: 1)
        agePointer.pointee = 4
        print(userPointer.pointee, agePointer)
        //User(ID: 2, age: 4)
        debugPrint("size = \(malloc_size(userPointer))")
        
        
        //复杂的结构体指针
//        let phone = PhoneNumber(number: "186xxxxxxxx", type: "work")
//        var person = Person(age: 24, firstName: "Bing", lastName: "lin", phoneNumber: phone)
//        let rawPointer = withUnsafePointer(to: &person, { UnsafeRawPointer($0)})
//
//        let age = rawPointer.load(fromByteOffset: 0, as: Int.self)
//        let firstName = rawPointer.load(fromByteOffset: 8, as: String.self)
//        let lastName  = rawPointer.load(fromByteOffset: 32, as: String.self)
//        let phoneInfo = rawPointer.load(fromByteOffset: 56, as: PhoneNumber.self)
//
//        print("age: \(age) firstName: \(firstName) lastName: \(lastName) , phoneNumber: \(phoneInfo)")
        //age: 24 firstName: Bing lastName: lin , phoneNumber: PhoneNumber(number: "186xxxxxxxx", type: "work")
        
        
        //MARK: Swift类的方法交换
        let cla = ClassModel()
        cla.testFunc(param: true)
        
        debugPrint("enum size = \(MemoryLayout<HEPoint>.size)")
        debugPrint("enum stride = \(MemoryLayout<HEPoint>.stride)")
        debugPrint("enum alignment = \(MemoryLayout<HEPoint>.alignment)")
        
    }
}

struct HEPoint {
    let isFilled: Bool
    let y: Float
    let x: Double
}


struct ClassModel {
    dynamic func testFunc(param: Bool) {
        debugPrint("testFunc")
    }
}

extension ClassModel {
    @_dynamicReplacement(for: testFunc(param:))
    private func testFunc2(param: Bool) {
        debugPrint("testFunc2")
        testFunc(param: param)
    }
}

//@_dynamicReplacement(for: )针对系统类无效，自定义类可以
extension HEViewController {
//    @_dynamicReplacement(for: viewDidLoad)
//    func viewDidLoad2() {
//        debugPrint("viewDidLoad")
//        self.viewDidLoad2()
//    }
}

