import Foundation

struct Recipe: Identifiable {
    let id: String
    var title: String
    var cuisine: String
    var prepMinutes: Int
    var difficulty: String
    var ingredients: [String]
    var steps: [String]
    var isFavorite: Bool
    var createdAt: TimeInterval

    // ✅ обычный init для UI
    init(
        id: String = UUID().uuidString,
        title: String,
        cuisine: String,
        prepMinutes: Int,
        difficulty: String,
        ingredients: [String],
        steps: [String],
        isFavorite: Bool = false,
        createdAt: TimeInterval = Date().timeIntervalSince1970
    ) {
        self.id = id
        self.title = title
        self.cuisine = cuisine
        self.prepMinutes = prepMinutes
        self.difficulty = difficulty
        self.ingredients = ingredients
        self.steps = steps
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }

    func toDictionary() -> [String: Any] {
        [
            "title": title,
            "cuisine": cuisine,
            "prepMinutes": prepMinutes,
            "difficulty": difficulty,
            "ingredients": ingredients,
            "steps": steps,
            "isFavorite": isFavorite,
            "createdAt": createdAt
        ]
    }

    init?(id: String, dict: [String: Any]) {
        guard
            let title = dict["title"] as? String,
            let cuisine = dict["cuisine"] as? String,
            let difficulty = dict["difficulty"] as? String
        else { return nil }

        // Numbers from Firebase are often NSNumber/Double
        let prepMinutes: Int? =
            (dict["prepMinutes"] as? Int)
            ?? (dict["prepMinutes"] as? NSNumber)?.intValue
            ?? (dict["prepMinutes"] as? Double).map { Int($0) }

        let createdAt: TimeInterval? =
            (dict["createdAt"] as? TimeInterval)
            ?? (dict["createdAt"] as? NSNumber)?.doubleValue
            ?? (dict["createdAt"] as? Int).map { TimeInterval($0) }

        let ingredients: [String]? =
            (dict["ingredients"] as? [String])
            ?? (dict["ingredients"] as? [Any])?.compactMap { $0 as? String }

        let steps: [String]? =
            (dict["steps"] as? [String])
            ?? (dict["steps"] as? [Any])?.compactMap { $0 as? String }

        let isFavorite: Bool =
            (dict["isFavorite"] as? Bool)
            ?? (dict["isFavorite"] as? NSNumber)?.boolValue
            ?? false

        guard
            let prepMinutes,
            let createdAt,
            let ingredients,
            let steps
        else { return nil }

        self.id = id
        self.title = title
        self.cuisine = cuisine
        self.prepMinutes = prepMinutes
        self.difficulty = difficulty
        self.ingredients = ingredients
        self.steps = steps
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }
}
