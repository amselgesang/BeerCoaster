import Foundation

public enum SyncSource: String, Codable, Sendable {
    case watch
    case iphone
}

public struct DrinkTypeDTO: Codable, Equatable, Sendable {
    public let id: UUID
    public let name: String
    public let abvPercent: Double
    public let volumeMl: Double
    public let isPreset: Bool
    public let sortOrder: Int
    public let updatedAt: Date
    public let deletedAt: Date?

    public init(
        id: UUID,
        name: String,
        abvPercent: Double,
        volumeMl: Double,
        isPreset: Bool,
        sortOrder: Int,
        updatedAt: Date,
        deletedAt: Date?
    ) {
        self.id = id
        self.name = name
        self.abvPercent = abvPercent
        self.volumeMl = volumeMl
        self.isPreset = isPreset
        self.sortOrder = sortOrder
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }
}

public struct UserProfileDTO: Codable, Equatable, Sendable {
    public let bodyWeightKg: Double
    public let sexRaw: String
    public let disclaimerAcceptedAt: Date?
    public let updatedAt: Date

    public init(
        bodyWeightKg: Double,
        sexRaw: String,
        disclaimerAcceptedAt: Date?,
        updatedAt: Date
    ) {
        self.bodyWeightKg = bodyWeightKg
        self.sexRaw = sexRaw
        self.disclaimerAcceptedAt = disclaimerAcceptedAt
        self.updatedAt = updatedAt
    }
}

public struct SessionDTO: Codable, Equatable, Sendable {
    public let id: UUID
    public let startedAt: Date
    public let endedAt: Date?
    public let updatedAt: Date

    public init(id: UUID, startedAt: Date, endedAt: Date?, updatedAt: Date) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.updatedAt = updatedAt
    }
}

public struct DrinkLogDTO: Codable, Equatable, Sendable {
    public let id: UUID
    public let loggedAt: Date
    public let alcoholGrams: Double
    public let drinkTypeId: UUID
    public let sessionId: UUID
    public let updatedAt: Date

    public init(
        id: UUID,
        loggedAt: Date,
        alcoholGrams: Double,
        drinkTypeId: UUID,
        sessionId: UUID,
        updatedAt: Date
    ) {
        self.id = id
        self.loggedAt = loggedAt
        self.alcoholGrams = alcoholGrams
        self.drinkTypeId = drinkTypeId
        self.sessionId = sessionId
        self.updatedAt = updatedAt
    }
}

public struct SyncSnapshot: Codable, Equatable, Sendable {
    public static let currentSchemaVersion = 1

    public let schemaVersion: Int
    public let sentAt: Date
    public let source: SyncSource
    public let drinkTypes: [DrinkTypeDTO]?
    public let userProfile: UserProfileDTO?
    public let sessions: [SessionDTO]?
    public let drinkLogs: [DrinkLogDTO]?
    public let deletedSessionIds: [UUID]?
    public let deletedDrinkLogIds: [UUID]?

    public init(
        schemaVersion: Int,
        sentAt: Date,
        source: SyncSource,
        drinkTypes: [DrinkTypeDTO]?,
        userProfile: UserProfileDTO?,
        sessions: [SessionDTO]?,
        drinkLogs: [DrinkLogDTO]?,
        deletedSessionIds: [UUID]?,
        deletedDrinkLogIds: [UUID]?
    ) {
        self.schemaVersion = schemaVersion
        self.sentAt = sentAt
        self.source = source
        self.drinkTypes = drinkTypes
        self.userProfile = userProfile
        self.sessions = sessions
        self.drinkLogs = drinkLogs
        self.deletedSessionIds = deletedSessionIds
        self.deletedDrinkLogIds = deletedDrinkLogIds
    }
}
