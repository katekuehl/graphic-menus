import Foundation

protocol ImageSearchService {
    func imageURL(for query: String) async throws -> URL?
}

// MARK: - Google Custom Search

struct GoogleImageSearchService: ImageSearchService {
    private let apiKey: String
    private let searchEngineID: String

    init(apiKey: String = Config.googleAPIKey, searchEngineID: String = Config.googleSearchEngineID) {
        self.apiKey = apiKey
        self.searchEngineID = searchEngineID
    }

    func imageURL(for query: String) async throws -> URL? {
        var components = URLComponents(string: "https://www.googleapis.com/customsearch/v1")!
        components.queryItems = [
            .init(name: "key", value: apiKey),
            .init(name: "cx", value: searchEngineID),
            .init(name: "q", value: "\(query) food dish recipe"),
            .init(name: "searchType", value: "image"),
            .init(name: "num", value: "1"),
            .init(name: "safe", value: "active"),
            .init(name: "imgType", value: "photo"),
        ]
        guard let url = components.url else { return nil }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }

        let result = try JSONDecoder().decode(GoogleSearchResponse.self, from: data)
        return result.items?.first.flatMap { URL(string: $0.link) }
    }

    private struct GoogleSearchResponse: Decodable {
        struct Item: Decodable { let link: String }
        let items: [Item]?
    }
}
