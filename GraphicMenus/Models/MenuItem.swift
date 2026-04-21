import Foundation

struct MenuItem: Identifiable, Hashable {
    let id: UUID
    var name: String
    var description: String
    var price: Decimal
    var imageName: String
    var category: String
    var isAvailable: Bool

    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        price: Decimal,
        imageName: String,
        category: String,
        isAvailable: Bool = true
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.imageName = imageName
        self.category = category
        self.isAvailable = isAvailable
    }

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: price as NSDecimalNumber) ?? "$0.00"
    }
}

extension MenuItem {
    static func samples(for category: String) -> [MenuItem] {
        switch category {
        case "Breakfast":
            return [
                MenuItem(name: "Avocado Toast", description: "Sourdough with smashed avocado and poached egg", price: 14.00, imageName: "leaf.fill", category: category),
                MenuItem(name: "Granola Bowl", description: "House granola with Greek yogurt and berries", price: 11.00, imageName: "bowl.fill", category: category),
            ]
        case "Lunch":
            return [
                MenuItem(name: "Grain Bowl", description: "Farro, roasted vegetables, tahini dressing", price: 16.00, imageName: "circle.grid.cross.fill", category: category),
                MenuItem(name: "Club Sandwich", description: "Turkey, bacon, lettuce, tomato on sourdough", price: 15.00, imageName: "rectangle.fill", category: category),
            ]
        case "Dinner":
            return [
                MenuItem(name: "Roasted Salmon", description: "With seasonal vegetables and lemon butter", price: 28.00, imageName: "fish.fill", category: category),
                MenuItem(name: "Ribeye Steak", description: "12oz dry-aged with roasted potatoes", price: 46.00, imageName: "flame.fill", category: category),
            ]
        default:
            return []
        }
    }
}
