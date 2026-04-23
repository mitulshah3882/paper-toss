import SpriteKit
import UIKit

enum Theme: String, CaseIterable {
    case office, bathroom, basement, airport, pub, street, storage, rooftop

    var displayName: String {
        switch self {
        case .office:   return "Office"
        case .bathroom: return "Bathroom"
        case .basement: return "Basement"
        case .airport:  return "Airport"
        case .pub:      return "Pub"
        case .street:   return "Street"
        case .storage:  return "Storage"
        case .rooftop:  return "Rooftop"
        }
    }

    var config: ThemeConfig {
        switch self {
        case .office:
            return ThemeConfig(
                wallTop: .init(r: 0.92, g: 0.86, b: 0.72),
                wallBottom: .init(r: 0.75, g: 0.67, b: 0.52),
                floor: .init(r: 0.42, g: 0.38, b: 0.34),
                accent: .init(r: 0.28, g: 0.24, b: 0.20),
                canBody: .init(r: 0.30, g: 0.30, b: 0.33),
                prop: .cubicleSeam
            )
        case .bathroom:
            return ThemeConfig(
                wallTop: .init(r: 0.88, g: 0.94, b: 0.96),
                wallBottom: .init(r: 0.68, g: 0.82, b: 0.88),
                floor: .init(r: 0.80, g: 0.86, b: 0.84),
                accent: .init(r: 0.40, g: 0.55, b: 0.60),
                canBody: .init(r: 0.92, g: 0.92, b: 0.94),
                prop: .tileGrid
            )
        case .basement:
            return ThemeConfig(
                wallTop: .init(r: 0.32, g: 0.30, b: 0.30),
                wallBottom: .init(r: 0.18, g: 0.16, b: 0.16),
                floor: .init(r: 0.22, g: 0.20, b: 0.18),
                accent: .init(r: 0.55, g: 0.38, b: 0.22),
                canBody: .init(r: 0.20, g: 0.20, b: 0.22),
                prop: .pipes
            )
        case .airport:
            return ThemeConfig(
                wallTop: .init(r: 0.70, g: 0.82, b: 0.92),
                wallBottom: .init(r: 0.45, g: 0.58, b: 0.72),
                floor: .init(r: 0.78, g: 0.80, b: 0.82),
                accent: .init(r: 0.30, g: 0.40, b: 0.55),
                canBody: .init(r: 0.40, g: 0.42, b: 0.46),
                prop: .gateWindows
            )
        case .pub:
            return ThemeConfig(
                wallTop: .init(r: 0.30, g: 0.18, b: 0.10),
                wallBottom: .init(r: 0.18, g: 0.10, b: 0.06),
                floor: .init(r: 0.24, g: 0.14, b: 0.08),
                accent: .init(r: 0.72, g: 0.50, b: 0.22),
                canBody: .init(r: 0.20, g: 0.12, b: 0.08),
                prop: .barShelves
            )
        case .street:
            return ThemeConfig(
                wallTop: .init(r: 0.55, g: 0.70, b: 0.85),
                wallBottom: .init(r: 0.80, g: 0.85, b: 0.92),
                floor: .init(r: 0.26, g: 0.26, b: 0.28),
                accent: .init(r: 0.62, g: 0.32, b: 0.22),
                canBody: .init(r: 0.25, g: 0.28, b: 0.22),
                prop: .brickWall
            )
        case .storage:
            return ThemeConfig(
                wallTop: .init(r: 0.78, g: 0.74, b: 0.65),
                wallBottom: .init(r: 0.58, g: 0.52, b: 0.42),
                floor: .init(r: 0.45, g: 0.40, b: 0.34),
                accent: .init(r: 0.40, g: 0.28, b: 0.18),
                canBody: .init(r: 0.30, g: 0.28, b: 0.26),
                prop: .shelves
            )
        case .rooftop:
            return ThemeConfig(
                wallTop: .init(r: 0.48, g: 0.68, b: 0.88),
                wallBottom: .init(r: 0.75, g: 0.85, b: 0.92),
                floor: .init(r: 0.58, g: 0.58, b: 0.56),
                accent: .init(r: 0.35, g: 0.38, b: 0.42),
                canBody: .init(r: 0.32, g: 0.34, b: 0.36),
                prop: .roofVent
            )
        }
    }
}

struct ThemeConfig {
    let wallTop: RGB
    let wallBottom: RGB
    let floor: RGB
    let accent: RGB
    let canBody: RGB
    let prop: ThemeProp
}

enum ThemeProp {
    case cubicleSeam
    case tileGrid
    case pipes
    case gateWindows
    case barShelves
    case brickWall
    case shelves
    case roofVent
}

struct RGB {
    let r: CGFloat
    let g: CGFloat
    let b: CGFloat

    var color: SKColor {
        SKColor(red: r, green: g, blue: b, alpha: 1.0)
    }

    var cgColor: CGColor {
        CGColor(red: r, green: g, blue: b, alpha: 1.0)
    }

    func mix(with other: RGB, t: CGFloat) -> RGB {
        let u = max(0, min(1, t))
        return RGB(
            r: r + (other.r - r) * u,
            g: g + (other.g - g) * u,
            b: b + (other.b - b) * u
        )
    }
}
