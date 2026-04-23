import SpriteKit
import UIKit

final class BackgroundNode: SKNode {
    private let theme: Theme
    private let sceneSize: CGSize

    init(theme: Theme, sceneSize: CGSize) {
        self.theme = theme
        self.sceneSize = sceneSize
        super.init()
        buildWallAndFloor()
        buildProp()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is unused") }

    private func buildWallAndFloor() {
        let config = theme.config
        let floorHeight = sceneSize.height * 0.22

        // Wall gradient rendered once into a UIImage.
        let wallSize = CGSize(width: sceneSize.width, height: sceneSize.height - floorHeight)
        let wall = SKSpriteNode(texture: Self.gradientTexture(
            size: wallSize,
            top: config.wallTop.cgColor,
            bottom: config.wallBottom.cgColor
        ))
        wall.anchorPoint = CGPoint(x: 0.5, y: 0)
        wall.position = CGPoint(x: sceneSize.width / 2, y: floorHeight)
        wall.zPosition = -100
        addChild(wall)

        let floor = SKSpriteNode(color: config.floor.color,
                                 size: CGSize(width: sceneSize.width, height: floorHeight))
        floor.anchorPoint = CGPoint(x: 0.5, y: 0)
        floor.position = CGPoint(x: sceneSize.width / 2, y: 0)
        floor.zPosition = -99
        addChild(floor)

        // Subtle horizon line where wall meets floor.
        let horizon = SKShapeNode(rectOf: CGSize(width: sceneSize.width, height: 1))
        horizon.fillColor = config.accent.color.withAlphaComponent(0.6)
        horizon.strokeColor = .clear
        horizon.position = CGPoint(x: sceneSize.width / 2, y: floorHeight)
        horizon.zPosition = -98
        addChild(horizon)
    }

    private func buildProp() {
        let config = theme.config
        let floorHeight = sceneSize.height * 0.22
        let wallTop = sceneSize.height
        let wallBottom = floorHeight

        switch config.prop {
        case .cubicleSeam:
            addSeam(at: sceneSize.width * 0.18, color: config.accent.color.withAlphaComponent(0.5))
            addSeam(at: sceneSize.width * 0.82, color: config.accent.color.withAlphaComponent(0.5))

        case .tileGrid:
            let rows = 6
            let spacing = (wallTop - wallBottom) / CGFloat(rows)
            for i in 1..<rows {
                let y = wallBottom + spacing * CGFloat(i)
                let line = lineNode(from: CGPoint(x: 0, y: y),
                                    to: CGPoint(x: sceneSize.width, y: y),
                                    color: config.accent.color.withAlphaComponent(0.35))
                addChild(line)
            }
            let cols = 4
            let colSpacing = sceneSize.width / CGFloat(cols)
            for i in 1..<cols {
                let x = colSpacing * CGFloat(i)
                let line = lineNode(from: CGPoint(x: x, y: wallBottom),
                                    to: CGPoint(x: x, y: wallTop),
                                    color: config.accent.color.withAlphaComponent(0.35))
                addChild(line)
            }

        case .pipes:
            let pipeHeight: CGFloat = 12
            for yFrac in [0.78, 0.88] as [CGFloat] {
                let y = wallBottom + (wallTop - wallBottom) * yFrac
                let pipe = SKSpriteNode(color: config.accent.color,
                                        size: CGSize(width: sceneSize.width, height: pipeHeight))
                pipe.position = CGPoint(x: sceneSize.width / 2, y: y)
                pipe.zPosition = -90
                addChild(pipe)
            }

        case .gateWindows:
            let windowHeight: CGFloat = sceneSize.height * 0.28
            let y = wallBottom + (wallTop - wallBottom) * 0.62
            for i in 0..<3 {
                let xFrac = 0.2 + 0.3 * CGFloat(i)
                let x = sceneSize.width * xFrac
                let window = SKSpriteNode(texture: Self.gradientTexture(
                    size: CGSize(width: sceneSize.width * 0.22, height: windowHeight),
                    top: config.wallTop.mix(with: .init(r: 1, g: 1, b: 1), t: 0.6).cgColor,
                    bottom: config.wallBottom.cgColor
                ))
                window.position = CGPoint(x: x, y: y)
                window.zPosition = -95
                addChild(window)
            }

        case .barShelves:
            for yFrac in [0.55, 0.72, 0.89] as [CGFloat] {
                let y = wallBottom + (wallTop - wallBottom) * yFrac
                let shelf = SKSpriteNode(color: config.accent.color,
                                         size: CGSize(width: sceneSize.width, height: 3))
                shelf.position = CGPoint(x: sceneSize.width / 2, y: y)
                shelf.zPosition = -90
                addChild(shelf)
            }

        case .brickWall:
            let brickWidth: CGFloat = 40
            let brickHeight: CGFloat = 18
            var y = wallBottom
            var rowIdx = 0
            while y < wallTop {
                let xOffset: CGFloat = rowIdx.isMultiple(of: 2) ? 0 : brickWidth / 2
                var x: CGFloat = -brickWidth + xOffset
                while x < sceneSize.width {
                    let brick = SKShapeNode(rectOf: CGSize(width: brickWidth - 3,
                                                           height: brickHeight - 3))
                    brick.fillColor = config.accent.color.withAlphaComponent(0.65)
                    brick.strokeColor = .clear
                    brick.position = CGPoint(x: x + brickWidth / 2, y: y + brickHeight / 2)
                    brick.zPosition = -92
                    addChild(brick)
                    x += brickWidth
                }
                y += brickHeight
                rowIdx += 1
            }

        case .shelves:
            for yFrac in [0.40, 0.60, 0.80] as [CGFloat] {
                let y = wallBottom + (wallTop - wallBottom) * yFrac
                let shelf = SKSpriteNode(color: config.accent.color,
                                         size: CGSize(width: sceneSize.width, height: 6))
                shelf.position = CGPoint(x: sceneSize.width / 2, y: y)
                shelf.zPosition = -90
                addChild(shelf)
                for col in 0..<5 {
                    let box = SKSpriteNode(
                        color: config.accent.color.withAlphaComponent(0.5),
                        size: CGSize(width: 40, height: 30)
                    )
                    box.position = CGPoint(
                        x: sceneSize.width * (0.15 + 0.175 * CGFloat(col)),
                        y: y + 18
                    )
                    box.zPosition = -89
                    addChild(box)
                }
            }

        case .roofVent:
            let ventWidth = sceneSize.width * 0.35
            let vent = SKShapeNode(rectOf: CGSize(width: ventWidth, height: 60))
            vent.fillColor = config.accent.color
            vent.strokeColor = .clear
            vent.position = CGPoint(x: sceneSize.width * 0.28,
                                    y: wallBottom + (wallTop - wallBottom) * 0.30)
            vent.zPosition = -90
            addChild(vent)
        }
    }

    private func addSeam(at x: CGFloat, color: SKColor) {
        let floorHeight = sceneSize.height * 0.22
        let seam = lineNode(
            from: CGPoint(x: x, y: floorHeight),
            to: CGPoint(x: x, y: sceneSize.height),
            color: color
        )
        addChild(seam)
    }

    private func lineNode(from a: CGPoint, to b: CGPoint, color: SKColor) -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: a)
        path.addLine(to: b)
        let node = SKShapeNode(path: path)
        node.strokeColor = color
        node.lineWidth = 1.5
        node.zPosition = -90
        return node
    }

    private static func gradientTexture(size: CGSize, top: CGColor, bottom: CGColor) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(
                colorsSpace: colorSpace,
                colors: [top, bottom] as CFArray,
                locations: [0, 1]
            )!
            cg.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: size.height),
                options: []
            )
        }
        return SKTexture(image: image)
    }
}
