import Foundation

struct Config {
    static let openAIAPIKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
    static let openAIOrganization = ProcessInfo.processInfo.environment["OPENAI_ORGANIZATION"] ?? ""
    static let openAIProject = ProcessInfo.processInfo.environment["OPENAI_PROJECT"] ?? ""

    // Google OAuth credentials should be stored in app bundle as credentials.json
    static var googleCredentialsPath: String {
        Bundle.main.path(forResource: "credentials", ofType: "json") ?? ""
    }

    static var isConfigured: Bool {
        !openAIAPIKey.isEmpty
    }
}
