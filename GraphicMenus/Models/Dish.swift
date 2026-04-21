import Foundation

struct Dish: Identifiable {
    let id = UUID()
    var name: String
    var imageURL: URL?
}
