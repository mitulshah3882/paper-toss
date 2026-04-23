import SpriteKit

final class WindIndicatorNode: SKNode {
    private let valueLabel: SKLabelNode
    private let directionLabel: SKLabelNode
    private let arrow: SKShapeNode
    private let pill: SKShapeNode

    override init() {
        pill = SKShapeNode(rectOf: CGSize(width: 180, height: 40), cornerRadius: 20)
        pill.fillColor = SKColor(white: 0, alpha: 0.35)
        pill.strokeColor = SKColor(white: 1, alpha: 0.2)
        pill.lineWidth = 1

        valueLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        valueLabel.fontSize = 18
        valueLabel.fontColor = .white
        valueLabel.verticalAlignmentMode = .center
        valueLabel.horizontalAlignmentMode = .right
        valueLabel.position = CGPoint(x: -10, y: 0)

        directionLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        directionLabel.fontSize = 14
        directionLabel.fontColor = .white
        directionLabel.verticalAlignmentMode = .center
        directionLabel.horizontalAlignmentMode = .left
        directionLabel.position = CGPoint(x: 14, y: 0)

        let arrowPath = CGMutablePath()
        arrowPath.move(to: CGPoint(x: -10, y: 0))
        arrowPath.addLine(to: CGPoint(x: 10, y: 0))
        arrowPath.move(to: CGPoint(x: 10, y: 0))
        arrowPath.addLine(to: CGPoint(x: 4, y: 6))
        arrowPath.move(to: CGPoint(x: 10, y: 0))
        arrowPath.addLine(to: CGPoint(x: 4, y: -6))
        arrow = SKShapeNode(path: arrowPath)
        arrow.strokeColor = .white
        arrow.lineWidth = 2
        arrow.position = CGPoint(x: 0, y: 0)

        super.init()
        addChild(pill)
        addChild(valueLabel)
        addChild(arrow)
        addChild(directionLabel)
        update(with: WindState(mph: 0, direction: 0))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is unused") }

    func update(with wind: WindState) {
        valueLabel.text = "\(wind.mph) mph"
        directionLabel.text = wind.directionLabel

        if wind.mph == 0 {
            arrow.alpha = 0
        } else {
            arrow.alpha = 1
            arrow.xScale = CGFloat(wind.direction) // flips horizontally
        }
    }
}
