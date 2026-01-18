import Foundation
import AuthenticationServices

enum GoogleDocsError: Error {
    case notAuthenticated
    case invalidURL
    case invalidResponse
    case apiError(String)
    case authenticationFailed
}

class GoogleDocsService: NSObject {
    private var accessToken: String?
    private let clientID: String
    private let redirectURI = "com.googleusercontent.apps.YOUR_CLIENT_ID:/oauth2redirect"

    // Google API scopes needed
    private let scopes = [
        "https://www.googleapis.com/auth/documents",
        "https://www.googleapis.com/auth/drive.file"
    ]

    init(clientID: String) {
        self.clientID = clientID
        super.init()
        loadStoredToken()
    }

    // Load token from UserDefaults
    private func loadStoredToken() {
        if let storedToken = UserDefaults.standard.string(forKey: "GoogleAccessToken") {
            self.accessToken = storedToken
        }
    }

    // Save token to UserDefaults
    private func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "GoogleAccessToken")
        self.accessToken = token
    }

    // Check if authenticated
    var isAuthenticated: Bool {
        return accessToken != nil
    }

    // Authenticate with Google OAuth
    func authenticate(presentingViewController: UIViewController) async throws {
        let state = UUID().uuidString
        let codeVerifier = generateCodeVerifier()
        let codeChallenge = generateCodeChallenge(from: codeVerifier)

        let scopeString = scopes.joined(separator: "%20")
        let authURL = "https://accounts.google.com/o/oauth2/v2/auth?" +
            "client_id=\(clientID)&" +
            "redirect_uri=\(redirectURI)&" +
            "response_type=code&" +
            "scope=\(scopeString)&" +
            "state=\(state)&" +
            "code_challenge=\(codeChallenge)&" +
            "code_challenge_method=S256"

        guard let url = URL(string: authURL) else {
            throw GoogleDocsError.invalidURL
        }

        // Note: In a production app, you would use ASWebAuthenticationSession here
        // For now, we'll use a placeholder implementation
        throw GoogleDocsError.authenticationFailed
    }

    // Create a new Google Doc
    func createDocument(title: String) async throws -> String {
        guard let token = accessToken else {
            throw GoogleDocsError.notAuthenticated
        }

        guard let url = URL(string: "https://docs.googleapis.com/v1/documents") else {
            throw GoogleDocsError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: Any] = [
            "title": title
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GoogleDocsError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw GoogleDocsError.apiError("HTTP \(httpResponse.statusCode): \(errorMessage)")
        }

        struct DocumentResponse: Codable {
            let documentId: String
        }

        let docResponse = try JSONDecoder().decode(DocumentResponse.self, from: data)
        return docResponse.documentId
    }

    // Append text to a Google Doc
    func appendText(documentId: String, text: String) async throws {
        guard let token = accessToken else {
            throw GoogleDocsError.notAuthenticated
        }

        guard let url = URL(string: "https://docs.googleapis.com/v1/documents/\(documentId):batchUpdate") else {
            throw GoogleDocsError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: Any] = [
            "requests": [
                [
                    "insertText": [
                        "text": text,
                        "location": [
                            "index": 1
                        ]
                    ]
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GoogleDocsError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw GoogleDocsError.apiError("HTTP \(httpResponse.statusCode): \(errorMessage)")
        }
    }

    // Generate document URL
    func getDocumentURL(documentId: String) -> String {
        return "https://docs.google.com/document/d/\(documentId)/edit"
    }

    // Helper methods for PKCE
    private func generateCodeVerifier() -> String {
        var buffer = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, buffer.count, &buffer)
        return Data(buffer).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
            .trimmingCharacters(in: .whitespaces)
    }

    private func generateCodeChallenge(from verifier: String) -> String {
        guard let data = verifier.data(using: .utf8) else { return "" }
        var buffer = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &buffer)
        }
        return Data(buffer).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
            .trimmingCharacters(in: .whitespaces)
    }

    // For testing: manually set access token
    func setAccessToken(_ token: String) {
        saveToken(token)
    }
}

// Import CommonCrypto for SHA256
import CommonCrypto
