//
//  CombineController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2026/6/1.
//  Copyright © 2026 hemeng. All rights reserved.
//

import Foundation
import UIKit
import Combine

class CombineController: HEViewController {
    
    var cancellable: Cancellable?
    var requestTask: Cancellable?
    
    let viewModel = CombineViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.testConcurrency()
        
        // 使用Just发布者发出单个值
        let publisher = Just(42)
        let _ = publisher.sink(receiveCompletion: { HELog("Received completion: \($0)") }, receiveValue: { HELog("Received value: \($0)") })
        
        // 使用Future发布者在将来的某个时间发出单个值
        let future = Future<String, Error> { promise in
            DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
                promise(.success("Hello, world!"))
            }
        }
        /*
        publisher.handleEvents(receiveSubscription: ((any Subscription) -> Void)? = nil, receiveOutput: ((Self.Output) -> Void)? = nil, receiveCompletion: ((Subscribers.Completion<Self.Failure>) -> Void)? = nil, receiveCancel: (() -> Void)? = nil, receiveRequest: ((Subscribers.Demand) -> Void)? = nil) -> Publishers.HandleEvents<Self>
        Task {
            let _ = try? await future.value
            for await value in future.values {
                
            }
        }
         */
        
        
        // 使用CurrentValueSubject发布者发出值并保留最近发布的值的缓冲区
        let subject = CurrentValueSubject<String, Never>("3")
        let cancellable0 = subject.sink { value in
            HELog("Value = \(value)")
        }
        subject.send("2")
        subject.send("1")
        cancellable0.cancel()
        
        
        
        let _ = URLSession.shared.dataTaskPublisher(for: URL(string: "https://example.com")!)
            .compactMap { (data: Data, response: URLResponse) in
                String(data: data, encoding: .utf8)
            }
            .receive(on: RunLoop.main)
            .sink { completion in
                //
            } receiveValue: { value in
                HELog(value)
            }

        // 从数组生成一个 Publisher
        let _ = [1,2,3,4].publisher
            .sink { completion in
                // 处理事件流结束
            } receiveValue: { value in
                // 打印会每个值，会依次打印出 1, 2, 3, 4, 5
                print(value)
            }
        
        
        // 处理接口请求的场景使用
        self.testCombinePublisher()
        
        // 通过ViewModel给UI绑定数据
        let testView = CombineTestView(frame: CGRect(x: 100, y: 100, width: 100, height: 100))
        self.view.addSubview(testView)
        
        let addCountButton = UIButton(type: .custom)
        addCountButton.frame = CGRect(x: 100, y: 300, width: 100, height: 100)
        addCountButton.backgroundColor = UIColor.lightGray
        addCountButton.setTitle("AddCount", for: .normal)
        addCountButton.addTarget(self, action: #selector(addCount), for: .touchUpInside)
        self.view.addSubview(addCountButton)
        
        self.viewModel.configUI(view: testView)
        
    }
    
    private var count = 0
    @objc private func addCount() {
        self.count+=1
        self.viewModel.updateCount(self.count)
    }
}

extension CombineController {
    // 每个请求封装成publisher，实现GCD中线程组的需求场景，但combine代码结构更紧凑，阅读维护更简单
    private func testCombinePublisher() {
        
        HELog("start get user info")
        self.requestTask = getUserNamePublisher().combineLatest(getUserAgePublisher(), getUserGenderPublisher()).sink(receiveCompletion: { completion in
            if case .failure(let error) = completion {
                HELog("error = \(error)")
            }
        }, receiveValue: { (name, age, gender) in
            HELog("UserInfo name:\(name), age:\(age), gender:\(gender)")
            HELog("current thread = \(Thread.current.isMainThread)")
        })
    }
    
    private func getUserNamePublisher() -> AnyPublisher<String, Never> {
        let future = Future<String, Never> { promise in
            DispatchQueue.global().asyncAfter(deadline: .now()+1) {
                promise(.success("Sam"))
            }
        }
        return future.eraseToAnyPublisher()
    }
    
    private func getUserAgePublisher() -> AnyPublisher<Int, Never> {
        return Future<Int, Never> { promise in
            DispatchQueue.global().asyncAfter(deadline: .now()+2) {
                promise(.success(18))
            }
        }.eraseToAnyPublisher()
    }
    
    private func getUserGenderPublisher() -> AnyPublisher<String, Never> {
        return Future<String, Never> { promise in
            DispatchQueue.global().asyncAfter(deadline: .now()+3) {
                promise(.success("male"))
            }
        }.eraseToAnyPublisher()
    }
}

class CombineViewModel {
    // 使用PassthroughSubject发布者根据用户事件或其他触发器发出值
    private let countSubject = PassthroughSubject<Int, Never>()
    
    private var cancellables = Set<AnyCancellable>()
    private var cancellable: AnyCancellable?
    
    var countPublisher: AnyPublisher<Int, Never> {
        self.countSubject.eraseToAnyPublisher()
    }
    
    func updateCount(_ count: Int) {
        self.countSubject.send(count)
    }
    
    func configUI(view: CombineTestView) {
        //self.countSubject.compactMap({"\($0)"+"_123"}).assign(to: \.text, on: view.textLabel).store(in: &cancellables)
        self.cancellable = self.countSubject.compactMap({"\($0)"+"_123"}).assign(to: \.text, on: view.textLabel)
    }
    
    deinit {
        // cancellable消耗时会在deinit里自动调用cancel方法
        //self.cancellable?.cancel()
    }
}

class CombineTestView: UIView {
    let textLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.addSubview(self.textLabel)
        
        self.backgroundColor = UIColor.red
        self.textLabel.textColor = UIColor.blue
        
        self.textLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


// MARK: - Concurrency
extension CombineController {
    private func testConcurrency() {
        Task { /*@MainActor in*/
            let hh = await foo1()
            HELog("hh = \(hh)")
            
            let result = await withTaskGroup { taskGroup in
                taskGroup.addTask { [weak self] in
                    await self?.foo1()
                }
                
                taskGroup.addTask { [weak self] in
                    await self?.foo2()
                }
                var totalSum = 0
                for await num in taskGroup {
                    totalSum += (num ?? 0)
                }
                return totalSum
            }
            HELog("totalSum = \(result)")
            
            let account = BankAccount(accountNumber: 413, balance: 1000)
            let accountNumber = account.accountNumber
            HELog("accountNumber = \(accountNumber)")
            HELog("balance = \(await account.balance)")
            await account.deposit(amount: 100)
            HELog("balance = \(await account.balance)")
        }
    }
    
    private func foo1() async -> Int {
        return await withTaskCancellationHandler {
            return await withCheckedContinuation { continuation in
                DispatchQueue.global().asyncAfter(deadline: .now()+1) {
                    continuation.resume(returning: 1)
                }
            }
        } onCancel: {
            //
        }
    }
    
    private func foo2() async -> Int {
        return await withTaskCancellationHandler {
            return await withCheckedContinuation { continuation in
                DispatchQueue.global().asyncAfter(deadline: .now()+2) {
                    continuation.resume(returning: 2)
                }
            }
        } onCancel: {
            //
        }
    }
}

//actor 在形式上与 class 很像，不仅如此，actor 也能像它们一样定义扩展，声明泛型，实现协议。Actor 实际上也是引用类型
actor BankAccount {
    let accountNumber: Int
    var balance: Double
    
    init(accountNumber: Int, balance: Double) {
        self.accountNumber = accountNumber
        self.balance = balance
    }
}
extension BankAccount {
    func deposit(amount: Double) async {
        assert(amount >= 0)
        self.balance = self.balance + amount
    }
}


