import Foundation

struct PhysicsCategory: OptionSet {
    let rawValue: UInt32

    static let ball       = PhysicsCategory(rawValue: 1 << 0)
    static let canRim     = PhysicsCategory(rawValue: 1 << 1)
    static let canOpening = PhysicsCategory(rawValue: 1 << 2)
    static let floor      = PhysicsCategory(rawValue: 1 << 3)
    static let missZone   = PhysicsCategory(rawValue: 1 << 4)
}
