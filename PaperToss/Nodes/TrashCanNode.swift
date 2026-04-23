import SpriteKit

final class TrashCanNode: SKNode {
    let topWidth: CGFloat
    let bottomWidth: CGFloat
    let canHeight: CGFloat

    init(bodyColor: SKColor,
         accentColor: SKColor,
         topWidth: CGFloat = GameTuning.trashCanTopWidth,
         bottomWidth: CGFloat = GameTuning.trashCanBottomWidth,
         canHeight: CGFloat = GameTuning.trashCanHeight) {
        self.topWidth = topWidth
        self.bottomWidth = bottomWidth
        self.canHeight = canHeight
        super.init()
        buildVisuals(bodyColor: bodyColor, accentColor: accentColor)
        buildPhysicsBodies()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is unused") }

    /// World-space center of the opening at the top of the can.
    func openingCenterInScene() -> CGPoint {
        guard let scene = scene else { return position }
        return scene.convert(CGPoint(x: 0, y: canHeight / 2), from: self)
    }

    private func buildVisuals(bodyColor: SKColor, accentColor: SKColor) {
        let halfHeight = canHeight / 2

        let bodyPath = CGMutablePath()
        bodyPath.move(to: CGPoint(x: -topWidth / 2,    y:  halfHeight))
        bodyPath.addLine(to: CGPoint(x:  topWidth / 2, y:  halfHeight))
        bodyPath.addLine(to: CGPoint(x:  bottomWidth / 2, y: -halfHeight))
        bodyPath.addLine(to: CGPoint(x: -bottomWidth / 2, y: -halfHeight))
        bodyPath.closeSubpath()

        let body = SKShapeNode(path: bodyPath)
        body.fillColor = bodyColor
        body.strokeColor = accentColor
        body.lineWidth = 1.5
        body.zPosition = 1
        addChild(body)

        // Vertical highlight line for a subtle 3D feel.
        let highlight = SKShapeNode()
        let hPath = CGMutablePath()
        hPath.move(to: CGPoint(x: -topWidth / 2 + 10, y: halfHeight - 4))
        hPath.addLine(to: CGPoint(x: -bottomWidth / 2 + 10, y: -halfHeight + 4))
        highlight.path = hPath
        highlight.strokeColor = SKColor(white: 1.0, alpha: 0.15)
        highlight.lineWidth = 2
        highlight.zPosition = 1.2
        addChild(highlight)

        // Rim ellipse (outer)
        let rimRect = CGRect(x: -topWidth / 2, y: halfHeight - 6, width: topWidth, height: 12)
        let rim = SKShapeNode(ellipseIn: rimRect)
        rim.fillColor = accentColor
        rim.strokeColor = accentColor
        rim.zPosition = 2
        addChild(rim)

        // Inner opening (darker)
        let innerRect = rimRect.insetBy(dx: 6, dy: 3)
        let inner = SKShapeNode(ellipseIn: innerRect)
        inner.fillColor = SKColor(white: 0.05, alpha: 1.0)
        inner.strokeColor = SKColor(white: 0.05, alpha: 1.0)
        inner.zPosition = 2.1
        addChild(inner)
    }

    private func buildPhysicsBodies() {
        let halfHeight = canHeight / 2
        let rimY = halfHeight - 3

        // Left rim — thin vertical slab at the left lip.
        let leftRim = SKNode()
        leftRim.position = CGPoint(x: -topWidth / 2 + 2, y: rimY)
        leftRim.physicsBody = SKPhysicsBody(
            rectangleOf: CGSize(width: 4, height: GameTuning.trashCanRimThickness)
        )
        leftRim.physicsBody?.isDynamic = false
        leftRim.physicsBody?.categoryBitMask = PhysicsCategory.canRim.rawValue
        leftRim.physicsBody?.collisionBitMask = PhysicsCategory.ball.rawValue
        leftRim.physicsBody?.contactTestBitMask = 0
        leftRim.physicsBody?.restitution = 0.25
        leftRim.physicsBody?.friction = 0.6
        addChild(leftRim)

        // Right rim.
        let rightRim = SKNode()
        rightRim.position = CGPoint(x: topWidth / 2 - 2, y: rimY)
        rightRim.physicsBody = SKPhysicsBody(
            rectangleOf: CGSize(width: 4, height: GameTuning.trashCanRimThickness)
        )
        rightRim.physicsBody?.isDynamic = false
        rightRim.physicsBody?.categoryBitMask = PhysicsCategory.canRim.rawValue
        rightRim.physicsBody?.collisionBitMask = PhysicsCategory.ball.rawValue
        rightRim.physicsBody?.contactTestBitMask = 0
        rightRim.physicsBody?.restitution = 0.25
        rightRim.physicsBody?.friction = 0.6
        addChild(rightRim)

        // Opening sensor: thin horizontal body a few pixels below the rim
        // so a ball moving downward through the opening triggers contact.
        let opening = SKNode()
        opening.position = CGPoint(x: 0, y: halfHeight - 10)
        let openingBody = SKPhysicsBody(
            rectangleOf: CGSize(width: topWidth - 24, height: 2)
        )
        openingBody.isDynamic = false
        openingBody.categoryBitMask = PhysicsCategory.canOpening.rawValue
        openingBody.collisionBitMask = 0
        openingBody.contactTestBitMask = PhysicsCategory.ball.rawValue
        opening.physicsBody = openingBody
        addChild(opening)

        // Inner floor — catches the ball visually after a make.
        let innerFloor = SKNode()
        innerFloor.position = CGPoint(x: 0, y: -halfHeight + 6)
        let innerBody = SKPhysicsBody(
            rectangleOf: CGSize(width: bottomWidth - 8, height: 4)
        )
        innerBody.isDynamic = false
        innerBody.categoryBitMask = PhysicsCategory.canRim.rawValue
        innerBody.collisionBitMask = PhysicsCategory.ball.rawValue
        innerBody.contactTestBitMask = 0
        innerBody.restitution = 0.05
        innerFloor.physicsBody = innerBody
        addChild(innerFloor)
    }
}
