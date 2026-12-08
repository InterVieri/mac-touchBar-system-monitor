import Foundation

struct HelpCommand: Identifiable {
    let id = UUID()
    let name: String
    let category: CommandCategory
    let description: String
    let usage: String
    let example: String?
    let tags: [String]

    init(
        name: String,
        category: CommandCategory,
        description: String,
        usage: String,
        example: String? = nil,
        tags: [String] = []
    ) {
        self.name = name
        self.category = category
        self.description = description
        self.usage = usage
        self.example = example
        self.tags = tags
    }
}
