import SpriteKit

final class FanNode: SKNode {
    private let housing: SKShapeNode
    private let blades: SKNode

    init(accentColor: SKColor) {
        housing = SKShapeNode(circleOfRadius: GameTuning.fanHousingRadius)
        housing.fillColor = accentColor
        housing.strokeColor = SKColor(white: 0, alpha: 0.6)
        housing.lineWidth = 2

        blades = SKNode()
        for i in 0..<3 {
            let container = SKNode()
            container.zRotation = CGFloat(i) * (2 * .pi / 3)
            let blade = SKShapeNode(ellipseOf: CGSize(
                width: 8, height: GameTuning.fanBladeLength
            ))
            blade.fillColor = SKColor(white: 0.90, alpha: 0.95)
            blade.strokeColor = SKColor(white: 0.2, alpha: 0.6)
            blade.lineWidth = 0.5
            // Blade sits above the hub; container rotation spaces them.
            blade.position = CGPoint(x: 0, y: GameTuning.fanBladeLength / 2 - 1)
            container.addChild(blade)
            blades.addChild(container)
        }
        let hub = SKShapeNode(circleOfRadius: 4)
        hub.fillColor = SKColor(white: 0.2, alpha: 1)
        hub.strokeColor = SKColor(white: 0.1, alpha: 1)
        blades.addChild(hub)

        super.init()
        addChild(housing)
        addChild(blades)
        updateSpin(for: 0)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is unused") }

    func updateSpin(for windMph: Int) {
        blades.removeAllActions()
        let clamped = min(max(windMph, 0), GameTuning.maxWindMph)
        let t = CGFloat(clamped) / CGFloat(GameTuning.maxWindMph)
        let duration = GameTuning.fanBaseBladeSpinDuration
            - (GameTuning.fanBaseBladeSpinDuration - GameTuning.fanMinBladeSpinDuration) * t
        let rotate = SKAction.rotate(byAngle: 2 * .pi, duration: duration)
        blades.run(.repeatForever(rotate))
    }
}
