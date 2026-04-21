import Foundation
import Combine

@MainActor
final class MenuViewModel: ObservableObject {
    @Published var menus: [Menu] = []
    @Published var selectedMenu: Menu?
    @Published var isLoading = false
    @Published var errorMessage: String?

    init() {
        load()
    }

    func load() {
        isLoading = true
        // Replace with real data source
        menus = Menu.samples
        isLoading = false
    }

    func select(_ menu: Menu) {
        selectedMenu = menu
    }
}
