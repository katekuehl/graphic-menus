import Foundation

enum Config {
    // Add GOOGLE_API_KEY and GOOGLE_SEARCH_ENGINE_ID to your target's Info.plist,
    // or replace these with your keys directly (don't commit secrets to git).
    static let googleAPIKey: String = {
        Bundle.main.object(forInfoDictionaryKey: "GOOGLE_API_KEY") as? String ?? ""
    }()

    static let googleSearchEngineID: String = {
        Bundle.main.object(forInfoDictionaryKey: "GOOGLE_SEARCH_ENGINE_ID") as? String ?? ""
    }()
}
