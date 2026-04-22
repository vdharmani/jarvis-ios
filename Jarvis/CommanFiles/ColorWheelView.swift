//
//  ColorWheelView.swift
//  Jarvis
//
//  Created by dharmani on 17/11/1947 Saka.
//

import UIKit

final class ColorWheelView: UIView {

    private let saturation: CGFloat = 1.0
    private let brightness: CGFloat = 1.0

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let radius = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)

        for angle in stride(from: 0, to: 360, by: 1) {
            let startAngle = CGFloat(angle) * .pi / 180
            let endAngle = CGFloat(angle + 1) * .pi / 180

            let color = UIColor(
                hue: CGFloat(angle) / 360,
                saturation: saturation,
                brightness: brightness,
                alpha: 1.0
            )

            context.setFillColor(color.cgColor)
            context.move(to: center)
            context.addArc(
                center: center,
                radius: radius,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: false
            )
            context.closePath()
            context.fillPath()
        }
    }
    
    var onColorChange: ((UIColor) -> Void)?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.handleTouch(touches)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.handleTouch(touches)
    }

    private func handleTouch(_ touches: Set<UITouch>) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let dx = location.x - center.x
        let dy = location.y - center.y

        let distance = sqrt(dx * dx + dy * dy)
        let radius = min(bounds.width, bounds.height) / 2

        // Ignore touches outside the wheel
        guard distance <= radius else { return }

        // Angle (Hue)
        var angle = atan2(dy, dx)
        if angle < 0 { angle += 2 * .pi }

        let hue = angle / (2 * .pi)

        // Saturation based on distance
        let saturation = min(distance / radius, 1.0)

        let color = UIColor(
            hue: hue,
            saturation: saturation,
            brightness: 1.0,
            alpha: 1.0
        )

        onColorChange?(color)
    }
}


struct ColorParser {
    static func parse(from text: String) -> (h: Float, s: Float, b: Float)? {
        let input = text.lowercased()
        if input.contains("black") || input.contains("off") {
            HomeKitManager.shared.setPower(false)
            return nil
        }

        var brightness: Float = 100
        var saturation: Float = 100

        if input.contains("dark") {
            brightness = 30
        } else if input.contains("dim") {
            brightness = 20
        } else if input.contains("light") {
            brightness = 90
        }
        
        if input.contains("soft") || input.contains("pastel") {
            saturation = 40
        } else if input.contains("deep") || input.contains("rich") {
            saturation = 100
        }

        let hue: Float? = detectHue(from: input)
        guard let finalHue = hue else {
//            return (0, 0, brightness)
            return (0, 0, 0)
        }
        
        return (finalHue, saturation, brightness)
    }
    
    static func detectHue(from text: String) -> Float? {
        // RED FAMILY
        if text.contains("red") || text.contains("maroon") || text.contains("burgundy") || text.contains("crimson") || text.contains("ruby") {
            return 0
        }
        
        // ORANGE / GOLD FAMILY
        if text.contains("orange") || text.contains("amber") || text.contains("peach") || text.contains("coral") || text.contains("apricot") {
            return 30
        }
        
        // YELLOW FAMILY
        if text.contains("yellow") || text.contains("gold") || text.contains("golden") || text.contains("mustard") {
            return 60
        }
        
        // GREEN FAMILY
        if text.contains("green") || text.contains("parrot") || text.contains("lime") || text.contains("olive") || text.contains("mint") {
            return 120
        }
        
        // CYAN FAMILY
        if text.contains("cyan") || text.contains("teal") || text.contains("aqua") || text.contains("skyblue") || text.contains("turquoise") {
            return 180
        }
        
        // BLUE FAMILY
        if text.contains("blue") || text.contains("navy") || text.contains("royal") || text.contains("sky") || text.contains("azure") {
            return 220
        }
        
        // PURPLE FAMILY
        if text.contains("purple") || text.contains("violet") || text.contains("lavender") || text.contains("indigo") {
            return 270
        }
        
        // PINK FAMILY
        if text.contains("pink") || text.contains("rose") || text.contains("fuchsia") || text.contains("magenta") {
            return 300
        }
        
        // WHITE / GRAY
        if text.contains("white") || text.contains("gray") || text.contains("grey") || text.contains("silver") || text.contains("change") {
            return 0
        }

        // BROWN
        if text.contains("brown") || text.contains("chocolate") || text.contains("coffee") {
            return 20
        }
        
        return nil
    }
}



extension UIColor {
    func toHSB() -> (hue: Float, saturation: Float, brightness: Float)? {
        var h: CGFloat = 0
        var s: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0

        guard self.getHue(&h, saturation: &s, brightness: &b, alpha: &a) else {
            return nil
        }

        return (
            hue: Float(h * 360),        // HomeKit expects 0–360
            saturation: Float(s * 100),// 0–100
            brightness: Float(b * 100) // 0–100
        )
    }
}
