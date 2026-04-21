import Foundation

struct Menu: Identifiable, Hashable {
    let id: UUID
    var name: String
    var description: String
    var imageName: String
    var items: [MenuItem]

    init(id: UUID = UUID(), name: String, description: String, imageName: String, items: [MenuItem] = []) {
        self.id = id
        self.name = name
        self.description = description
        self.imageName = imageName
        self.items = items
    }
}

extension Menu {
    static let samples: [Menu] = [
        Menu(
            name: "Breakfast",
            description: "Morning favorites",
            imageName: "sunrise.fill",
            items: MenuItem.samples(for: "Breakfast")
        ),
        Menu(
            name: "Lunch",
            description: "Midday meals",
            imageName: "sun.max.fill",
            items: MenuItem.samples(for: "Lunch")
        ),
        Menu(
            name: "Dinner",
            description: "Evening selections",
            imageName: "moon.stars.fill",
            items: MenuItem.samples(for: "Dinner")
        ),
    ]
}
