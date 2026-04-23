import UIKit
import SpriteKit

final class GameViewController: UIViewController {
    private var skView: SKView { view as! SKView }

    override func loadView() {
        let skView = SKView(frame: UIScreen.main.bounds)
        skView.ignoresSiblingOrder = true
        view = skView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let scene = MenuScene(size: skView.bounds.size)
        scene.scaleMode = .resizeFill
        skView.presentScene(scene)
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
}
