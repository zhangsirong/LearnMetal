import Foundation

struct Lesson: Decodable, Identifiable, Hashable {
    let id: Int
    let title, group, topic, note, tutorial: String
    let url: URL
    var number: String { String(format: "%02d", id) }
    var game: Bool { (58...70).contains(id) }
    var cameraEnabled: Bool { id == 17 || (23...27).contains(id) }
    var animated: Bool {
        switch id {
        case 6, 12, 14...16, 18...22, 24, 27, 30, 32, 33, 36...38, 40, 42, 44...50, 53, 58...70,
            73...82:
            return true
        default: return false
        }
    }

    static func load() throws -> [Lesson] {
        let all = try JSONDecoder().decode(
            [Lesson].self, from: Data(contentsOf: resource("Catalog.json")))
        guard all.map(\.id) == Array(1...82), Set(all.map(\.group)).count == 16 else {
            throw LabError("课程目录不完整")
        }
        return all
    }
}
