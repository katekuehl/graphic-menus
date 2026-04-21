import SwiftUI

@MainActor
final class MenuScanViewModel: ObservableObject {
    enum Phase: Equatable {
        case idle
        case readingMenu         // OCR in progress
        case findingImages       // image search in progress (dishes list already populated)
        case done
        case error(String)

        static func == (lhs: Phase, rhs: Phase) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.readingMenu, .readingMenu),
                 (.findingImages, .findingImages), (.done, .done): return true
            case (.error(let a), .error(let b)): return a == b
            default: return false
            }
        }
    }

    @Published var phase: Phase = .idle
    @Published var dishes: [Dish] = []

    private let ocr = MenuOCRService()
    private let parser = DishParserService()
    private let imageSearch: ImageSearchService

    init(imageSearch: ImageSearchService = GoogleImageSearchService()) {
        self.imageSearch = imageSearch
    }

    func scan(image: UIImage) async {
        phase = .readingMenu
        dishes = []

        do {
            let text = try await ocr.recognizeText(in: image)
            let names = parser.extractDishes(from: text)

            guard !names.isEmpty else {
                phase = .error("No menu items found. Try a clearer photo.")
                return
            }

            dishes = names.map { Dish(name: $0) }
            phase = .findingImages

            // Fetch images concurrently, updating each dish as its result arrives
            await withTaskGroup(of: (Int, URL?).self) { group in
                for (index, dish) in dishes.enumerated() {
                    group.addTask { [imageSearch] in
                        let url = try? await imageSearch.imageURL(for: dish.name)
                        return (index, url)
                    }
                }
                for await (index, url) in group {
                    dishes[index].imageURL = url
                }
            }

            phase = .done
        } catch {
            phase = .error(error.localizedDescription)
        }
    }

    func reset() {
        phase = .idle
        dishes = []
    }
}
