import Foundation

public struct VersionedArtifact<T: Codable & Sendable>: Codable, Sendable {
    public var current: T
    public var version: Int
    public var updatedAt: Date

    public init(_ value: T) {
        self.current = value
        self.version = 1
        self.updatedAt = Date()
    }

    public mutating func update(_ value: T) {
        self.current = value
        self.version += 1
        self.updatedAt = Date()
    }
}
