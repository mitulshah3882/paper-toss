import SpriteKit

struct WindState {
    let mph: Int          // 0...maxWindMph, unsigned magnitude
    let direction: Int    // -1 (left), 0 (none), +1 (right)

    var signedMagnitude: CGFloat { CGFloat(mph * direction) }
    var directionLabel: String {
        if mph == 0 { return "CALM" }
        return direction < 0 ? "LEFT" : "RIGHT"
    }
}

final class WindController {
    private(set) var current: WindState = WindState(mph: 0, direction: 0)

    func roll() {
        let mph = Int.random(in: 0...GameTuning.maxWindMph)
        let direction: Int
        if mph == 0 {
            direction = 0
        } else {
            direction = Bool.random() ? -1 : 1
        }
        current = WindState(mph: mph, direction: direction)
    }

    func fieldVector() -> CGVector {
        CGVector(dx: current.signedMagnitude * GameTuning.windScalar, dy: 0)
    }
}
