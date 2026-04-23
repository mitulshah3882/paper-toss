import SpriteKit

final class GameScene: SKScene, SKPhysicsContactDelegate, FlickGestureHandlerDelegate {

    // MARK: - State

    enum State {
        case ready
        case airborne
        case resolving
    }

    let theme: Theme
    let tier: DistanceTier

    private var state: State = .ready
    private var hasScoredThisThrow = false

    // MARK: - Nodes

    private var background: BackgroundNode!
    private var trashCan: TrashCanNode!
    private var fan: FanNode!
    private var ball: PaperBallNode!
    private var windIndicator: WindIndicatorNode!
    private var streakLabel: SKLabelNode!
    private var bestLabel: SKLabelNode!
    private var pauseButton: SKLabelNode!

    // MARK: - Controllers

    private let wind = WindController()
    private let score: ScoreKeeper
    private let flick = FlickGestureHandler()

    // MARK: - Init

    init(size: CGSize, theme: Theme, tier: DistanceTier) {
        self.theme = theme
        self.tier = tier
        self.score = ScoreKeeper(theme: theme, tier: tier)
        super.init(size: size)
        self.scaleMode = .resizeFill
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is unused") }

    // MARK: - Scene lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = .black
        physicsWorld.gravity = CGVector(dx: 0, dy: GameTuning.gravity)
        physicsWorld.contactDelegate = self

        buildScene()
        flick.delegate = self
        flick.attach(to: view)
        wind.roll()
        windIndicator.update(with: wind.current)
        fan.updateSpin(for: wind.current.mph)
    }

    override func willMove(from view: SKView) {
        view.gestureRecognizers?.forEach { view.removeGestureRecognizer($0) }
    }

    // MARK: - Scene construction

    private func buildScene() {
        background = BackgroundNode(theme: theme, sceneSize: size)
        addChild(background)

        // Trash can placement.
        let canY = size.height * tier.trashCanYFraction
        let canX = size.width * 0.55
        let config = theme.config
        trashCan = TrashCanNode(bodyColor: config.canBody.color,
                                accentColor: config.accent.color)
        trashCan.position = CGPoint(x: canX, y: canY)
        trashCan.zPosition = 5
        addChild(trashCan)

        // Fan — right side, slightly above the floor.
        fan = FanNode(accentColor: config.accent.color)
        fan.position = CGPoint(
            x: size.width - GameTuning.fanHousingRadius - 12,
            y: size.height * 0.28
        )
        fan.zPosition = 6
        addChild(fan)

        // Floor — single horizontal edge at the bottom. Collides with ball
        // (so it can rest there) but doesn't report contact (miss zone does).
        let floorPath = CGMutablePath()
        floorPath.move(to: CGPoint(x: -50, y: 2))
        floorPath.addLine(to: CGPoint(x: size.width + 50, y: 2))
        let floorBody = SKPhysicsBody(edgeChainFrom: floorPath)
        floorBody.categoryBitMask = PhysicsCategory.floor.rawValue
        floorBody.collisionBitMask = PhysicsCategory.ball.rawValue
        floorBody.contactTestBitMask = 0
        floorBody.friction = 0.5
        floorBody.restitution = 0.05
        self.physicsBody = floorBody

        // Miss zone — horizontal strip at the bottom of the screen.
        // Any ball descending into it while airborne = miss.
        let missZone = SKNode()
        let missBody = SKPhysicsBody(rectangleOf: CGSize(
            width: size.width * 2, height: size.height * 0.16
        ))
        missBody.isDynamic = false
        missBody.categoryBitMask = PhysicsCategory.missZone.rawValue
        missBody.collisionBitMask = 0
        missBody.contactTestBitMask = PhysicsCategory.ball.rawValue
        missZone.physicsBody = missBody
        missZone.position = CGPoint(x: size.width / 2, y: size.height * 0.08)
        addChild(missZone)

        // Paper ball. Wind force is applied in update() while airborne.
        ball = PaperBallNode()
        placeBallAtStart()
        addChild(ball)

        // HUD.
        windIndicator = WindIndicatorNode()
        windIndicator.position = CGPoint(x: size.width / 2, y: size.height - 56)
        windIndicator.zPosition = 100
        addChild(windIndicator)

        streakLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        streakLabel.fontSize = 22
        streakLabel.fontColor = .white
        streakLabel.verticalAlignmentMode = .center
        streakLabel.horizontalAlignmentMode = .left
        streakLabel.position = CGPoint(x: 18, y: size.height - 56)
        streakLabel.zPosition = 100
        streakLabel.text = "STREAK 0"
        addChild(streakLabel)

        bestLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        bestLabel.fontSize = 12
        bestLabel.fontColor = SKColor(white: 1, alpha: 0.75)
        bestLabel.verticalAlignmentMode = .center
        bestLabel.horizontalAlignmentMode = .left
        bestLabel.position = CGPoint(x: 18, y: size.height - 78)
        bestLabel.zPosition = 100
        bestLabel.text = "BEST \(score.best)"
        addChild(bestLabel)

        pauseButton = SKLabelNode(fontNamed: "Helvetica-Bold")
        pauseButton.text = "MENU"
        pauseButton.fontSize = 14
        pauseButton.fontColor = SKColor(white: 1, alpha: 0.9)
        pauseButton.verticalAlignmentMode = .center
        pauseButton.horizontalAlignmentMode = .right
        pauseButton.position = CGPoint(x: size.width - 18, y: size.height - 78)
        pauseButton.zPosition = 100
        pauseButton.name = "menu-button"
        addChild(pauseButton)
    }

    private func placeBallAtStart() {
        ball.position = CGPoint(x: size.width / 2, y: size.height * 0.20)
        ball.zRotation = 0
        ball.resetPhysics()
        ball.physicsBody?.velocity = .zero
        ball.physicsBody?.angularVelocity = 0
        ball.physicsBody?.affectedByGravity = false
        ball.zPosition = 10
    }

    // MARK: - Flick

    var canAcceptFlick: Bool { state == .ready }

    func flickHandler(_ handler: FlickGestureHandler, didCompleteWith impulse: CGVector) {
        guard state == .ready else { return }
        state = .airborne
        hasScoredThisThrow = false
        ball.physicsBody?.affectedByGravity = true
        ball.physicsBody?.applyImpulse(impulse)
        // Give it a bit of spin for character.
        let spinDirection: CGFloat = impulse.dx >= 0 ? -1 : 1
        ball.physicsBody?.applyAngularImpulse(0.006 * spinDirection)
        SoundManager.shared.playCrumple()
    }

    override func update(_ currentTime: TimeInterval) {
        guard state == .airborne else { return }
        let windForce = wind.fieldVector()
        if windForce.dx != 0 {
            ball.physicsBody?.applyForce(CGVector(dx: windForce.dx, dy: 0))
        }
    }

    // MARK: - Contact

    func didBegin(_ contact: SKPhysicsContact) {
        guard state == .airborne else { return }
        let otherBody: SKPhysicsBody
        let ballBody: SKPhysicsBody
        if contact.bodyA.categoryBitMask == PhysicsCategory.ball.rawValue {
            ballBody = contact.bodyA
            otherBody = contact.bodyB
        } else if contact.bodyB.categoryBitMask == PhysicsCategory.ball.rawValue {
            ballBody = contact.bodyB
            otherBody = contact.bodyA
        } else {
            return
        }

        switch otherBody.categoryBitMask {
        case PhysicsCategory.canOpening.rawValue:
            // Count as a make only if the ball is moving downward
            // (prevents counting grazing arcs along the top of the can).
            if ballBody.velocity.dy < -20 && !hasScoredThisThrow {
                hasScoredThisThrow = true
                resolveMake()
            }

        case PhysicsCategory.missZone.rawValue, PhysicsCategory.floor.rawValue:
            if !hasScoredThisThrow {
                resolveMiss()
            }

        default:
            break
        }
    }

    // MARK: - Resolution

    private func resolveMake() {
        guard state == .airborne else { return }
        state = .resolving
        score.recordMake()
        streakLabel.text = "STREAK \(score.streak)"
        bestLabel.text = "BEST \(score.best)"
        SoundManager.shared.playMake()
        Haptics.make()

        run(.sequence([
            .wait(forDuration: GameTuning.respawnDelay),
            .run { [weak self] in self?.respawn() }
        ]))
    }

    private func resolveMiss() {
        guard state == .airborne else { return }
        state = .resolving
        score.recordMiss()
        streakLabel.text = "STREAK \(score.streak)"
        SoundManager.shared.playMiss()
        Haptics.miss()

        run(.sequence([
            .wait(forDuration: GameTuning.respawnDelay),
            .run { [weak self] in self?.respawn() }
        ]))
    }

    private func respawn() {
        wind.roll()
        windIndicator.update(with: wind.current)
        fan.updateSpin(for: wind.current.mph)
        placeBallAtStart()
        state = .ready
    }

    // MARK: - Touches (for pause/menu button only; flicks go through gesture recognizer)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let node = atPoint(touch.location(in: self))
        if node.name == "menu-button" || node.parent?.name == "menu-button" {
            returnToMenu()
        }
    }

    private func returnToMenu() {
        guard let view = view else { return }
        let menu = MenuScene(size: size)
        menu.scaleMode = .resizeFill
        view.presentScene(menu, transition: .fade(withDuration: 0.3))
    }
}
