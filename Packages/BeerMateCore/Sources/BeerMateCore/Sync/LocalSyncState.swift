import Foundation

public struct LocalSyncState: Equatable {
    public var drinkTypes: [UUID: DrinkTypeDTO]
    public var sessions: [UUID: SessionDTO]
    public var drinkLogs: [UUID: DrinkLogDTO]
    public var userProfile: UserProfileDTO?

    public init(
        drinkTypes: [UUID: DrinkTypeDTO] = [:],
        sessions: [UUID: SessionDTO] = [:],
        drinkLogs: [UUID: DrinkLogDTO] = [:],
        userProfile: UserProfileDTO? = nil
    ) {
        self.drinkTypes = drinkTypes
        self.sessions = sessions
        self.drinkLogs = drinkLogs
        self.userProfile = userProfile
    }
}
