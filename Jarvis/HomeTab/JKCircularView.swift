import UIKit
@IBDesignable
public class JKCircleView: UIView {
    @IBInspectable public var lineWidth: CGFloat = 2.0
    @IBInspectable public var animationDuration: CGFloat = 2.0
    @IBInspectable public var trackColor: UIColor = .blue
    @IBInspectable public var circleColor: UIColor = .green
    public var isToRemoveLayerAfterCompletion = false
    public var circleLayer = CAShapeLayer()
    private var maskLayer = CAShapeLayer()
    override public init(frame: CGRect) {
        super.init(frame: frame)
        self.createLayer()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        if self.circleLayer.superlayer == nil {
            self.createLayer()
        }
    }
    
    public func createLayer() {
        self.layer.sublayers?.removeAll()
        
        let centerPoint = CGPoint(x: self.bounds.midX, y: self.bounds.midY)
        let radius = (min(self.bounds.width, self.bounds.height) - self.lineWidth) / 2
        let startAngle = -CGFloat.pi / 2
        let endAngle = startAngle + CGFloat.pi * 2
        
        let circularPath = UIBezierPath(arcCenter: centerPoint,
                                        radius: radius,
                                        startAngle: startAngle,
                                        endAngle: endAngle,
                                        clockwise: true)
        
        // 1. Track Layer
        let trackLayer = CAShapeLayer()
        trackLayer.path = circularPath.cgPath
        trackLayer.strokeColor = self.trackColor.cgColor
        trackLayer.lineWidth = self.lineWidth
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)
        
        // 2. Progress Circle Layer
        self.circleLayer = CAShapeLayer()
        self.circleLayer.path = circularPath.cgPath
        self.circleLayer.strokeColor = self.circleColor.cgColor
        self.circleLayer.lineWidth = self.lineWidth
        self.circleLayer.fillColor = UIColor.clear.cgColor
        self.circleLayer.lineCap = .round
        
        // FIX: Disable implicit animation so it starts at 0 immediately
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        self.circleLayer.strokeEnd = 0
        CATransaction.commit()
        
        layer.addSublayer(self.circleLayer)
    }
    
    public func animateCircle(to newValue: CGFloat) {
        
        let currentProgress = circleLayer.presentation()?.strokeEnd ?? circleLayer.strokeEnd
        
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.duration = CFTimeInterval(animationDuration)
        animation.fromValue = currentProgress
        animation.toValue = newValue
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        circleLayer.strokeEnd = newValue
        circleLayer.add(animation, forKey: "animateCircle")
    }
}
// MARK:- CABasicAnimation delegate
extension JKCircleView: CAAnimationDelegate {
    public func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        if isToRemoveLayerAfterCompletion {
            circleLayer.removeFromSuperlayer()//comment if you dont wan't to remove.
        }
    }
    public func animationDidStart(_ anim: CAAnimation) {
        // print("animationDidStart")
    }
}

// Mark :- For half circle

class HalfCircleProgressView: UIView {
    
    public var progress: CGFloat = 0.0 {
        didSet {
            progress = max(0.0, min(1.0, progress))
            foregroundLayer.strokeEnd = progress
        }
    }
    
    public func setProgress(_ v: CGFloat, animated: Bool) {
        
        CATransaction.begin()
        if !animated {
            CATransaction.setDisableActions(true)
        }
        self.progress = v
        CATransaction.commit()
        
    }
    
    private let backgroundLayer = CAShapeLayer()
    private let foregroundLayer = CAShapeLayer()
    private let ticksLayer = CAShapeLayer()
    
    private let lineWidth: CGFloat = 15
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    private func commonInit() {
        
        [backgroundLayer, foregroundLayer, ticksLayer].forEach { lay in
            lay.fillColor = UIColor.clear.cgColor
            layer.addSublayer(lay)
        }
        
        backgroundLayer.strokeColor = #colorLiteral(red: 0.2099429071, green: 0.2099429071, blue: 0.2099429071, alpha: 1)
        foregroundLayer.strokeColor = #colorLiteral(red: 0.8794377446, green: 0.1030953899, blue: 0.1445605457, alpha: 1)
        
        backgroundLayer.lineWidth = lineWidth
        foregroundLayer.lineWidth = lineWidth
        ticksLayer.lineWidth = 2.0
        backgroundLayer.lineCap = .round
        foregroundLayer.lineCap = .round
        
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let center: CGPoint = CGPoint(x: bounds.midX, y: bounds.maxY)
        let w: CGFloat = bounds.width - lineWidth
        let h: CGFloat = bounds.height - lineWidth * 0.5
        let radius: CGFloat = min(w * 0.5, h)
        let startAngle: CGFloat = .pi
        let endAngle: CGFloat = 0.0
        
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        
        backgroundLayer.path = path.cgPath
        foregroundLayer.path = path.cgPath
        
        let tickInnerRadius: CGFloat = radius - lineWidth * 0.5
        let tickOuterRadius: CGFloat = radius + lineWidth * 0.5
        
        let tickInnerPath = UIBezierPath()
        let tickOuterPath = UIBezierPath()
        let tickPath = UIBezierPath()
        let angleInc: CGFloat = .pi / 9.0
        var angle: CGFloat = .pi * 1.5 - angleInc * 4.0
        for _ in 1...7 {
            tickOuterPath.addArc(withCenter: center, radius: tickOuterRadius, startAngle: angle, endAngle: angle + angleInc, clockwise: true)
            tickInnerPath.addArc(withCenter: center, radius: tickInnerRadius, startAngle: angle, endAngle: angle + angleInc, clockwise: true)
            tickPath.move(to: tickOuterPath.currentPoint)
            tickPath.addLine(to: tickInnerPath.currentPoint)
            angle += angleInc
        }
        
        ticksLayer.path = tickPath.cgPath
        
        foregroundLayer.strokeEnd = progress
        
    }
    
}
