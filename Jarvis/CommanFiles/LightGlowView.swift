//
//  LightGlowView.swift
//  Jarvis
//
//  Created by dharmani on 17/11/1947 Saka.
//

import UIKit

final class LightGlowView: UIView {

    private let gradientLayer = CAGradientLayer()
    private let blurLayer = CALayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear

        gradientLayer.type = .radial
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint   = CGPoint(x: 0.5, y: 1.0)

        gradientLayer.locations = [0.0, 0.4, 1.0]
        layer.addSublayer(gradientLayer)

        // Soft blur
        layer.shadowRadius = 60
        layer.shadowOpacity = 0.9
        layer.shadowOffset = .zero
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        layer.shadowPath = UIBezierPath(ovalIn: bounds).cgPath
    }

    func updateColor(_ color: UIColor) {
        let bright = color.withAlphaComponent(0.7)
        let mid    = color.withAlphaComponent(0.35)
        let clear  = color.withAlphaComponent(0.0)

        gradientLayer.colors = [
            bright.cgColor,
            mid.cgColor,
            clear.cgColor
        ]

        layer.shadowColor = color.cgColor
    }
}
