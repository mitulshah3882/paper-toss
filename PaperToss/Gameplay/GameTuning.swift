import Foundation

enum GameTuning {
    // Physics world. Using SpriteKit default-ish scale.
    static let gravity: CGFloat = -9.8

    // Paper ball.
    static let ballRadius: CGFloat = 14.0
    static let ballMass: CGFloat = 0.1
    static let ballRestitution: CGFloat = 0.15
    static let ballLinearDamping: CGFloat = 0.35
    static let ballAngularDamping: CGFloat = 0.8

    // Flick gesture.
    static let minFlickDuration: TimeInterval = 0.05
    static let maxFlickDuration: TimeInterval = 0.5
    static let minFlickDistance: CGFloat = 40.0
    // Clamp swipe velocity (pt/s) into this range before scaling to impulse.
    static let minImpulseMagnitude: CGFloat = 400.0
    static let maxImpulseMagnitude: CGFloat = 1800.0
    // Swipe velocity (pt/s) × impulseScalar = impulse (N·s).
    static let impulseScalar: CGFloat = 0.03
    // Users under-shoot vertically on touchscreens; boost vertical component.
    static let upwardBias: CGFloat = 1.25

    // Wind field lateral acceleration = mph × direction × windScalar.
    static let windScalar: CGFloat = 1.8
    static let maxWindMph: Int = 10

    // Respawn delay after make/miss.
    static let respawnDelay: TimeInterval = 0.7

    // Visual sizes.
    static let trashCanTopWidth: CGFloat = 110
    static let trashCanBottomWidth: CGFloat = 86
    static let trashCanHeight: CGFloat = 110
    static let trashCanRimThickness: CGFloat = 6

    static let fanHousingRadius: CGFloat = 28
    static let fanBladeLength: CGFloat = 22
    static let fanBaseBladeSpinDuration: TimeInterval = 0.6
    static let fanMinBladeSpinDuration: TimeInterval = 0.08
}
