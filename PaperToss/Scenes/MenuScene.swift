import SpriteKit

final class MenuScene: SKScene {

    private static let selectedTierKey = "PaperToss.selectedTier"

    private var selectedTier: DistanceTier {
        get {
            let raw = UserDefaults.standard.string(forKey: Self.selectedTierKey) ?? DistanceTier.medium.rawValue
            return DistanceTier(rawValue: raw) ?? .medium
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: Self.selectedTierKey)
        }
    }

    private var tierButtons: [DistanceTier: SKShapeNode] = [:]
    private var themeTiles: [Theme: SKShapeNode] = [:]
    private var themeBestLabels: [Theme: SKLabelNode] = [:]

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1.0)
        removeAllChildren()
        tierButtons.removeAll()
        themeTiles.removeAll()
        themeBestLabels.removeAll()

        buildTitle()
        buildTierRow()
        buildThemeGrid()
        buildFooter()
    }

    // MARK: - Title

    private func buildTitle() {
        let title = SKLabelNode(fontNamed: "Helvetica-Bold")
        title.text = "PAPER TOSS"
        title.fontSize = 42
        title.fontColor = .white
        title.verticalAlignmentMode = .center
        title.position = CGPoint(x: size.width / 2, y: size.height - 100)
        addChild(title)

        let subtitle = SKLabelNode(fontNamed: "Helvetica")
        subtitle.text = "flick. mind the wind. repeat."
        subtitle.fontSize = 13
        subtitle.fontColor = SKColor(white: 1, alpha: 0.6)
        subtitle.verticalAlignmentMode = .center
        subtitle.position = CGPoint(x: size.width / 2, y: size.height - 130)
        addChild(subtitle)
    }

    // MARK: - Tier row

    private func buildTierRow() {
        let y = size.height - 180
        let label = SKLabelNode(fontNamed: "Helvetica-Bold")
        label.text = "DISTANCE"
        label.fontSize = 11
        label.fontColor = SKColor(white: 1, alpha: 0.5)
        label.position = CGPoint(x: size.width / 2, y: y + 24)
        addChild(label)

        let tiers = DistanceTier.allCases
        let buttonWidth: CGFloat = 80
        let spacing: CGFloat = 10
        let totalWidth = buttonWidth * CGFloat(tiers.count) + spacing * CGFloat(tiers.count - 1)
        var x = (size.width - totalWidth) / 2 + buttonWidth / 2

        for tier in tiers {
            let bg = SKShapeNode(rectOf: CGSize(width: buttonWidth, height: 34), cornerRadius: 6)
            bg.strokeColor = SKColor(white: 1, alpha: 0.3)
            bg.lineWidth = 1
            bg.position = CGPoint(x: x, y: y)
            bg.name = "tier:\(tier.rawValue)"
            addChild(bg)

            let text = SKLabelNode(fontNamed: "Helvetica-Bold")
            text.text = tier.label
            text.fontSize = 14
            text.fontColor = .white
            text.verticalAlignmentMode = .center
            text.horizontalAlignmentMode = .center
            text.name = "tier:\(tier.rawValue)"
            bg.addChild(text)

            tierButtons[tier] = bg
            x += buttonWidth + spacing
        }
        updateTierHighlight()
    }

    private func updateTierHighlight() {
        for (tier, button) in tierButtons {
            if tier == selectedTier {
                button.fillColor = SKColor(white: 1, alpha: 0.18)
                button.strokeColor = .white
            } else {
                button.fillColor = .clear
                button.strokeColor = SKColor(white: 1, alpha: 0.3)
            }
        }
        for (theme, label) in themeBestLabels {
            label.text = "BEST \(ScoreKeeper.best(for: theme, tier: selectedTier))"
        }
    }

    // MARK: - Theme grid

    private func buildThemeGrid() {
        let gridTop = size.height - 240
        let gridBottom = size.height * 0.18
        let gridHeight = gridTop - gridBottom
        let columns: CGFloat = 2
        let rows: CGFloat = 4
        let horizontalPadding: CGFloat = 24
        let tileSpacing: CGFloat = 14

        let tileWidth = (size.width - horizontalPadding * 2 - tileSpacing * (columns - 1)) / columns
        let tileHeight = (gridHeight - tileSpacing * (rows - 1)) / rows

        for (i, theme) in Theme.allCases.enumerated() {
            let row = CGFloat(i / 2)
            let col = CGFloat(i % 2)
            let x = horizontalPadding + tileWidth / 2 + col * (tileWidth + tileSpacing)
            let y = gridTop - tileHeight / 2 - row * (tileHeight + tileSpacing)

            let tile = SKShapeNode(rectOf: CGSize(width: tileWidth, height: tileHeight),
                                   cornerRadius: 12)
            tile.position = CGPoint(x: x, y: y)
            tile.name = "theme:\(theme.rawValue)"
            let config = theme.config
            tile.fillColor = config.wallBottom.color
            tile.strokeColor = SKColor(white: 1, alpha: 0.2)
            tile.lineWidth = 1
            addChild(tile)

            // Mini swatch — a small rectangle at the top showing wall gradient end.
            let swatch = SKShapeNode(rectOf: CGSize(width: tileWidth - 28, height: 24),
                                     cornerRadius: 4)
            swatch.fillColor = config.wallTop.color
            swatch.strokeColor = .clear
            swatch.position = CGPoint(x: 0, y: tileHeight / 2 - 20)
            swatch.name = tile.name
            tile.addChild(swatch)

            let nameLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
            nameLabel.text = theme.displayName.uppercased()
            nameLabel.fontSize = 15
            nameLabel.fontColor = .white
            nameLabel.verticalAlignmentMode = .center
            nameLabel.horizontalAlignmentMode = .center
            nameLabel.position = CGPoint(x: 0, y: -6)
            nameLabel.name = tile.name
            tile.addChild(nameLabel)

            let best = SKLabelNode(fontNamed: "Helvetica")
            best.text = "BEST \(ScoreKeeper.best(for: theme, tier: selectedTier))"
            best.fontSize = 10
            best.fontColor = SKColor(white: 1, alpha: 0.75)
            best.verticalAlignmentMode = .center
            best.horizontalAlignmentMode = .center
            best.position = CGPoint(x: 0, y: -tileHeight / 2 + 14)
            best.name = tile.name
            tile.addChild(best)
            themeBestLabels[theme] = best

            themeTiles[theme] = tile
        }
    }

    // MARK: - Footer

    private func buildFooter() {
        let label = SKLabelNode(fontNamed: "Helvetica")
        label.text = "tap a room to play"
        label.fontSize = 11
        label.fontColor = SKColor(white: 1, alpha: 0.5)
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: size.width / 2, y: size.height * 0.09)
        addChild(label)
    }

    // MARK: - Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let node = atPoint(touch.location(in: self))
        let name = node.name ?? node.parent?.name ?? ""
        if let tierValue = name.strippingPrefix("tier:"),
           let tier = DistanceTier(rawValue: tierValue) {
            selectedTier = tier
            updateTierHighlight()
            return
        }
        if let themeValue = name.strippingPrefix("theme:"),
           let theme = Theme(rawValue: themeValue) {
            launch(theme: theme)
        }
    }

    private func launch(theme: Theme) {
        guard let view = view else { return }
        let game = GameScene(size: size, theme: theme, tier: selectedTier)
        game.scaleMode = .resizeFill
        view.presentScene(game, transition: .fade(withDuration: 0.3))
    }
}

private extension String {
    func strippingPrefix(_ prefix: String) -> String? {
        hasPrefix(prefix) ? String(dropFirst(prefix.count)) : nil
    }
}
