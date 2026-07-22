//
//  HELiquidAnimationController.swift
//  HESwiftProject
//
//  Created by mac on 2026/7/21.
//  Copyright © 2026 hemeng. All rights reserved.
//

import UIKit

/// Mesh / 粒子 / 渐变 / Metal 方案对比页
class HELiquidAnimationController: HEViewController {

    private enum AuraMode: Int {
        case mesh = 0
        case emitter = 1
        case gradient = 2
        case metal = 3
    }

    private let segmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["Mesh", "粒子", "渐变", "Metal"])
        control.selectedSegmentIndex = 0
        if #available(iOS 13.0, *) {
            control.selectedSegmentTintColor = UIColor(white: 0.25, alpha: 1)
            control.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
            control.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        }
        return control
    }()

    private let auraContainer = UIView()
    /// 仅做顶部线性柔边
    private let fadeMaskLayer = CAGradientLayer()
    private weak var currentAuraView: UIView?

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        navigationController?.navigationBar.barStyle = .black
        navigationController?.navigationBar.tintColor = .white
        title = "Aura 对比"

        setupSegment()
        setupAuraContainer()
        applyMode(.mesh)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        fadeMaskLayer.frame = auraContainer.bounds
    }

    // MARK: - Setup

    private func setupSegment() {
        view.addSubview(segmentControl)
        segmentControl.addTarget(self, action: #selector(segmentChanged(_:)), for: .valueChanged)
        segmentControl.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.centerX.equalToSuperview()
            make.width.equalTo(320)
            make.height.equalTo(32)
        }
    }

    private func setupAuraContainer() {
        auraContainer.backgroundColor = .clear
        auraContainer.isUserInteractionEnabled = false
        auraContainer.clipsToBounds = true
        view.insertSubview(auraContainer, at: 0)

        fadeMaskLayer.colors = [
            UIColor.clear.cgColor,
            UIColor.black.cgColor,
            UIColor.black.cgColor
        ]
        fadeMaskLayer.locations = [0, 0.12, 1] as [NSNumber]
        fadeMaskLayer.startPoint = CGPoint(x: 0.5, y: 0)
        fadeMaskLayer.endPoint = CGPoint(x: 0.5, y: 1)
        auraContainer.layer.mask = fadeMaskLayer

        auraContainer.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalToSuperview().multipliedBy(0.6)
        }
    }

    // MARK: - Mode switch

    @objc private func segmentChanged(_ sender: UISegmentedControl) {
        let mode = AuraMode(rawValue: sender.selectedSegmentIndex) ?? .mesh
        applyMode(mode)
    }

    private func applyMode(_ mode: AuraMode) {
        destroyCurrentAura()
        // Metal 弧顶由 shader 半椭圆 mask 负责，关掉容器平直 fade，避免顶边变直线
        auraContainer.layer.mask = (mode == .metal) ? nil : fadeMaskLayer

        let auraView: UIView
        switch mode {
        case .mesh:
            let mesh = LiquidFlowBackgroundView()
            mesh.speed = 1.8
            mesh.flowAmplitude = 2.6
            mesh.blurRadius = 0
            auraView = mesh
        case .emitter:
            let emitter = LiquidEmitterAuraView()
            emitter.speed = 1.6
            auraView = emitter
        case .gradient:
            let gradient = LiquidGradientAuraView()
            gradient.speed = 1.4
            auraView = gradient
        case .metal:
            let metal = LiquidMetalAuraView()
            metal.speed = 1.75
            auraView = metal
        }

        auraContainer.addSubview(auraView)
        auraView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(-12)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().offset(28)
        }
        currentAuraView = auraView
    }

    private func destroyCurrentAura() {
        if let emitter = currentAuraView as? LiquidEmitterAuraView {
            emitter.tearDown()
        }
        if let gradient = currentAuraView as? LiquidGradientAuraView {
            gradient.tearDown()
        }
        if let metal = currentAuraView as? LiquidMetalAuraView {
            metal.tearDown()
        }
        currentAuraView?.removeFromSuperview()
        currentAuraView = nil
        auraContainer.subviews.forEach { $0.removeFromSuperview() }
    }

    deinit {
        destroyCurrentAura()
    }
}
