import SwiftUI

struct ContentView: View {
    @State private var documentURLs: [String] = []
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "mic.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .foregroundColor(.blue)

                Text("Voice Memo to Doc")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Share voice memos from the Voice Memos app to automatically transcribe and create Google Docs")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding()

                if !documentURLs.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Recent Documents:")
                            .font(.headline)

                        ForEach(documentURLs, id: \.self) { url in
                            Link(url, destination: URL(string: url)!)
                                .font(.caption)
                                .lineLimit(1)
                        }
                    }
                    .padding()
                }

                Spacer()

                VStack(alignment: .leading, spacing: 10) {
                    Text("How to use:")
                        .font(.headline)

                    Text("1. Open Voice Memos app")
                    Text("2. Select a voice memo")
                    Text("3. Tap the share button")
                    Text("4. Select 'Voice Memo to Doc'")
                    Text("5. Wait for transcription and doc creation")
                }
                .font(.caption)
                .padding()
            }
            .padding()
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
