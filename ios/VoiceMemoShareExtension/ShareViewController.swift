import UIKit
import Social
import MobileCoreServices
import UniformTypeIdentifiers

class ShareViewController: UIViewController {

    private var containerView: UIView!
    private var statusLabel: UILabel!
    private var progressView: UIProgressView!
    private var cancelButton: UIButton!

    private var openAIService: OpenAIService!
    private var googleDocsService: GoogleDocsService!

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupServices()
        processSharedContent()
    }

    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground

        // Container view
        containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .systemBackground
        containerView.layer.cornerRadius = 12
        view.addSubview(containerView)

        // Status label
        statusLabel = UILabel()
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.font = .systemFont(ofSize: 16, weight: .medium)
        statusLabel.text = "Preparing to transcribe..."
        containerView.addSubview(statusLabel)

        // Progress view
        progressView = UIProgressView(progressViewStyle: .default)
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progress = 0.0
        containerView.addSubview(progressView)

        // Cancel button
        cancelButton = UIButton(type: .system)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        containerView.addSubview(cancelButton)

        // Layout constraints
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            containerView.heightAnchor.constraint(equalToConstant: 200),

            statusLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 30),
            statusLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),

            progressView.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 30),
            progressView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
            progressView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -40),

            cancelButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -20),
            cancelButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor)
        ])
    }

    private func setupServices() {
        // Initialize OpenAI service
        let apiKey = Config.openAIAPIKey
        openAIService = OpenAIService(
            apiKey: apiKey,
            organization: Config.openAIOrganization.isEmpty ? nil : Config.openAIOrganization,
            project: Config.openAIProject.isEmpty ? nil : Config.openAIProject
        )

        // Initialize Google Docs service
        // Note: You need to replace with your actual Google Client ID
        googleDocsService = GoogleDocsService(clientID: "YOUR_GOOGLE_CLIENT_ID")
    }

    private func processSharedContent() {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let itemProvider = extensionItem.attachments?.first else {
            showError("No audio file found")
            return
        }

        // Check for audio file
        let audioType = UTType.audio.identifier
        if itemProvider.hasItemConformingToTypeIdentifier(audioType) {
            itemProvider.loadItem(forTypeIdentifier: audioType, options: nil) { [weak self] (item, error) in
                if let error = error {
                    self?.showError("Error loading audio: \(error.localizedDescription)")
                    return
                }

                self?.handleAudioFile(item)
            }
        } else {
            showError("Please share an audio file")
        }
    }

    private func handleAudioFile(_ item: NSSecureCoding?) {
        guard let url = item as? URL else {
            showError("Invalid audio file")
            return
        }

        Task {
            do {
                // Read audio data
                updateStatus("Reading audio file...")
                updateProgress(0.1)
                let audioData = try Data(contentsOf: url)
                let filename = url.lastPathComponent

                // Transcribe audio
                updateStatus("Transcribing audio...")
                updateProgress(0.3)
                let transcription = try await openAIService.transcribe(audioData: audioData, filename: filename)

                // Clean transcription
                updateStatus("Cleaning transcription...")
                updateProgress(0.6)
                let cleanedText = try await openAIService.cleanTranscription(transcription)

                // Create Google Doc
                updateStatus("Creating Google Doc...")
                updateProgress(0.8)

                // Check authentication
                if !googleDocsService.isAuthenticated {
                    await MainActor.run {
                        showError("Please authenticate with Google first by opening the main app")
                    }
                    return
                }

                let dateFormatter = DateFormatter()
                dateFormatter.dateStyle = .medium
                dateFormatter.timeStyle = .short
                let docTitle = "Voice Memo - \(dateFormatter.string(from: Date()))"

                let documentId = try await googleDocsService.createDocument(title: docTitle)
                try await googleDocsService.appendText(documentId: documentId, text: cleanedText)

                let documentURL = googleDocsService.getDocumentURL(documentId: documentId)

                // Success
                updateStatus("Document created successfully!")
                updateProgress(1.0)

                // Store document URL in shared container for main app
                saveRecentDocument(url: documentURL)

                // Wait a moment then close
                try await Task.sleep(nanoseconds: 1_500_000_000)
                await MainActor.run {
                    self.extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
                }

            } catch {
                showError("Error: \(error.localizedDescription)")
            }
        }
    }

    private func updateStatus(_ status: String) {
        Task { @MainActor in
            statusLabel.text = status
        }
    }

    private func updateProgress(_ progress: Float) {
        Task { @MainActor in
            UIView.animate(withDuration: 0.3) {
                self.progressView.progress = progress
            }
        }
    }

    private func showError(_ message: String) {
        Task { @MainActor in
            statusLabel.text = message
            statusLabel.textColor = .systemRed

            // Show OK button instead of Cancel
            cancelButton.setTitle("OK", for: .normal)
        }
    }

    private func saveRecentDocument(url: String) {
        var recentDocs = UserDefaults.standard.stringArray(forKey: "RecentDocuments") ?? []
        recentDocs.insert(url, at: 0)
        if recentDocs.count > 10 {
            recentDocs = Array(recentDocs.prefix(10))
        }
        UserDefaults.standard.set(recentDocs, forKey: "RecentDocuments")
    }

    @objc private func cancelTapped() {
        extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
    }
}
