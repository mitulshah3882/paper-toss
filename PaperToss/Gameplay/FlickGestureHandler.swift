import SpriteKit
import UIKit

protocol FlickGestureHandlerDelegate: AnyObject {
    func flickHandler(_ handler: FlickGestureHandler, didCompleteWith impulse: CGVector)
    var canAcceptFlick: Bool { get }
}

final class FlickGestureHandler: NSObject, UIGestureRecognizerDelegate {
    weak var delegate: FlickGestureHandlerDelegate?
    private weak var view: SKView?
    private var startTime: TimeInterval = 0
    private var startPoint: CGPoint = .zero

    func attach(to view: SKView) {
        self.view = view
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.delegate = self
        pan.maximumNumberOfTouches = 1
        view.addGestureRecognizer(pan)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let view = view else { return }
        switch gesture.state {
        case .began:
            startTime = CACurrentMediaTime()
            startPoint = gesture.location(in: view)
        case .ended:
            guard let delegate = delegate, delegate.canAcceptFlick else { return }
            let endPoint = gesture.location(in: view)
            let duration = CACurrentMediaTime() - startTime
            let dx = endPoint.x - startPoint.x
            // UIKit y grows downward; upward swipe = negative dy.
            let dyScreen = endPoint.y - startPoint.y
            let magnitude = hypot(dx, dyScreen)

            guard duration >= GameTuning.minFlickDuration,
                  duration <= GameTuning.maxFlickDuration,
                  magnitude >= GameTuning.minFlickDistance,
                  dyScreen < 0 else { return }

            // Convert to scene-space velocity (upward positive).
            let rawVx = dx / CGFloat(duration)
            let rawVy = (-dyScreen) / CGFloat(duration) * GameTuning.upwardBias
            let rawMagnitude = hypot(rawVx, rawVy)
            if rawMagnitude < 1 { return }
            let clamped = min(max(rawMagnitude, GameTuning.minImpulseMagnitude),
                              GameTuning.maxImpulseMagnitude)
            let scale = (clamped / rawMagnitude) * GameTuning.impulseScalar
            let impulse = CGVector(dx: rawVx * scale, dy: rawVy * scale)
            delegate.flickHandler(self, didCompleteWith: impulse)
        default:
            break
        }
    }
}
