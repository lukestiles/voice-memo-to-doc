import Foundation

enum OpenAIError: Error {
    case invalidURL
    case invalidResponse
    case apiError(String)
    case noData
}

class OpenAIService {
    private let apiKey: String
    private let organization: String?
    private let project: String?

    init(apiKey: String, organization: String? = nil, project: String? = nil) {
        self.apiKey = apiKey
        self.organization = organization
        self.project = project
    }

    // Transcribe audio using Whisper API
    func transcribe(audioData: Data, filename: String) async throws -> String {
        guard let url = URL(string: "https://api.openai.com/v1/audio/transcriptions") else {
            throw OpenAIError.invalidURL
        }

        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        if let org = organization {
            request.setValue(org, forHTTPHeaderField: "OpenAI-Organization")
        }
        if let proj = project {
            request.setValue(proj, forHTTPHeaderField: "OpenAI-Project")
        }
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add audio file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
        body.append(audioData)
        body.append("\r\n".data(using: .utf8)!)

        // Add model parameter
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(using: .utf8)!)
        body.append("whisper-1\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenAIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw OpenAIError.apiError("HTTP \(httpResponse.statusCode): \(errorMessage)")
        }

        struct TranscriptionResponse: Codable {
            let text: String
        }

        let transcription = try JSONDecoder().decode(TranscriptionResponse.self, from: data)
        return transcription.text
    }

    // Clean transcription using GPT-4
    func cleanTranscription(_ text: String) async throws -> String {
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            throw OpenAIError.invalidURL
        }

        let systemPrompt = """
        You are a text editor. Your job is to clean up transcribed text by:
        1. Fixing any obvious misspellings or transcription errors
        2. Adding proper punctuation
        3. Breaking text into paragraphs where appropriate
        4. Preserving the original meaning and style

        Return only the cleaned text, no additional commentary.
        """

        let chunks = chunkText(text, maxChunkSize: 2000)
        var cleanedParts: [String] = []

        for chunk in chunks {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            if let org = organization {
                request.setValue(org, forHTTPHeaderField: "OpenAI-Organization")
            }
            if let proj = project {
                request.setValue(proj, forHTTPHeaderField: "OpenAI-Project")
            }
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let requestBody: [String: Any] = [
                "model": "gpt-4",
                "messages": [
                    ["role": "system", "content": systemPrompt],
                    ["role": "user", "content": chunk]
                ],
                "temperature": 0.3
            ]

            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw OpenAIError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw OpenAIError.apiError("HTTP \(httpResponse.statusCode): \(errorMessage)")
            }

            struct ChatResponse: Codable {
                struct Choice: Codable {
                    struct Message: Codable {
                        let content: String
                    }
                    let message: Message
                }
                let choices: [Choice]
            }

            let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)
            if let cleanedText = chatResponse.choices.first?.message.content {
                cleanedParts.append(cleanedText)
            }
        }

        return cleanedParts.joined(separator: "\n\n")
    }

    private func chunkText(_ text: String, maxChunkSize: Int) -> [String] {
        var chunks: [String] = []
        var currentChunk = ""

        let sentences = text.components(separatedBy: ". ")

        for sentence in sentences {
            if currentChunk.count + sentence.count + 2 > maxChunkSize {
                if !currentChunk.isEmpty {
                    chunks.append(currentChunk)
                    currentChunk = ""
                }
            }
            currentChunk += sentence + ". "
        }

        if !currentChunk.isEmpty {
            chunks.append(currentChunk)
        }

        return chunks.isEmpty ? [text] : chunks
    }
}
