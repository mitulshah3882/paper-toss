import SpriteKit

final class PaperBallNode: SKNode {
    private let radius: CGFloat
    private let body: SKShapeNode
    private let crinkles: SKShapeNode

    init(radius: CGFloat = GameTuning.ballRadius) {
        self.radius = radius

        self.body = SKShapeNode(circleOfRadius: radius)
        body.fillColor = SKColor(white: 0.98, alpha: 1.0)
        body.strokeColor = SKColor(white: 0.70, alpha: 1.0)
        body.lineWidth = 1.0

        let path = CGMutablePath()
        path.move(to: CGPoint(x: -radius * 0.6, y: radius * 0.3))
        path.addLine(to: CGPoint(x: radius * 0.3, y: radius * 0.1))
        path.move(to: CGPoint(x: -radius * 0.4, y: -radius * 0.2))
        path.addLine(to: CGPoint(x: radius * 0.5, y: -radius * 0.4))
        path.move(to: CGPoint(x: radius * 0.1, y: radius * 0.5))
        path.addLine(to: CGPoint(x: radius * 0.5, y: -radius * 0.1))
        self.crinkles = SKShapeNode(path: path)
        crinkles.strokeColor = SKColor(white: 0.75, alpha: 0.7)
        crinkles.lineWidth = 0.8

        super.init()
        addChild(body)
        addChild(crinkles)
        configurePhysics()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is unused") }

    func resetPhysics() {
        configurePhysics()
    }

    func freeze() {
        physicsBody?.isDynamic = false
        physicsBody?.velocity = .zero
        physicsBody?.angularVelocity = 0
    }

    private func configurePhysics() {
        let pb = SKPhysicsBody(circleOfRadius: radius)
        pb.mass = GameTuning.ballMass
        pb.restitution = GameTuning.ballRestitution
        pb.linearDamping = GameTuning.ballLinearDamping
        pb.angularDamping = GameTuning.ballAngularDamping
        pb.allowsRotation = true
        pb.categoryBitMask = PhysicsCategory.ball.rawValue
        pb.collisionBitMask = (PhysicsCategory.canRim.rawValue
                               | PhysicsCategory.floor.rawValue)
        pb.contactTestBitMask = (PhysicsCategory.canOpening.rawValue
                                 | PhysicsCategory.floor.rawValue
                                 | PhysicsCategory.missZone.rawValue)
        pb.usesPreciseCollisionDetection = true
        pb.affectedByGravity = true
        pb.isDynamic = true
        physicsBody = pb
    }
}
