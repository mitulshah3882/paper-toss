import CoreGraphics

enum DistanceTier: String, CaseIterable {
    case short, medium, long

    var label: String {
        switch self {
        case .short:  return "SHORT"
        case .medium: return "MEDIUM"
        case .long:   return "LONG"
        }
    }

    /// Fraction of scene height (from bottom) where the trash can sits.
    var trashCanYFraction: CGFloat {
        switch self {
        case .short:  return 0.55
        case .medium: return 0.68
        case .long:   return 0.80
        }
    }
}
