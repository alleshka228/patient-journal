import Foundation

struct Patient: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    /// Даты посещений в виде ключей "yyyy-MM-dd".
    var visits: [String]

    init(id: UUID = UUID(), name: String, visits: [String] = []) {
        self.id = id
        self.name = name
        self.visits = visits
    }
}
