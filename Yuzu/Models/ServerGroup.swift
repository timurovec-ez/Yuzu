import Foundation

public enum ServerGroupType: String, Codable, CaseIterable {
    case select = "select"
    case urlTest = "url-test"
    case fallback = "fallback"
    case loadBalance = "load-balance"
    
    public var displayName: String {
        switch self {
        case .select: return "Manual Select"
        case .urlTest: return "Auto (Fastest)"
        case .fallback: return "Fallback"
        case .loadBalance: return "Load Balance"
        }
    }
}

public struct ServerGroup: Identifiable, Codable, Hashable {
    public let id: UUID
    public var name: String
    public var type: ServerGroupType
    public var selectedNodeId: UUID?
    public var nodeIds: [UUID]
    
    public init(
        id: UUID = UUID(),
        name: String,
        type: ServerGroupType = .select,
        selectedNodeId: UUID? = nil,
        nodeIds: [UUID] = []
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.selectedNodeId = selectedNodeId
        self.nodeIds = nodeIds
    }
}

