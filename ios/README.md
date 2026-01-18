# Voice Memo to Doc - iOS App

An iOS app with a share extension that transcribes voice memos and creates Google Docs automatically.

## Features

- Share extension available in Voice Memos app
- Automatic transcription using OpenAI Whisper API
- Text cleaning and formatting using GPT-4
- Automatic Google Doc creation with transcribed content
- Native iOS implementation in Swift

## Architecture

### Main App
- Simple SwiftUI interface showing recent documents
- Handles Google OAuth authentication
- Displays usage instructions

### Share Extension
- Receives audio files from Voice Memos app
- Processes audio through transcription pipeline
- Creates and populates Google Docs
- Shows progress feedback to user

### Shared Services
- **OpenAIService**: Handles Whisper transcription and GPT-4 text cleaning
- **GoogleDocsService**: Manages Google Docs API operations and OAuth
- **Config**: Manages API keys and credentials

## Setup Instructions

### Prerequisites

1. **Xcode 14.0+** installed on macOS
2. **iOS 15.0+** target device or simulator
3. **OpenAI API Key** with access to Whisper and GPT-4
4. **Google Cloud Project** with Docs and Drive APIs enabled

### Step 1: Create Xcode Project

Since Xcode project files are complex binary/XML structures, you need to create the project manually:

1. Open Xcode
2. Create a new **App** project:
   - Product Name: `VoiceMemoToDoc`
   - Team: Your development team
   - Organization Identifier: `com.yourcompany` (or your identifier)
   - Interface: SwiftUI
   - Language: Swift
   - Deployment Target: iOS 15.0+

3. Add a **Share Extension** target:
   - File → New → Target
   - Select **Share Extension**
   - Product Name: `VoiceMemoShareExtension`
   - Activate the scheme when prompted

### Step 2: Add Source Files

1. **Delete** the default `ContentView.swift` and share extension files created by Xcode

2. **Add files to VoiceMemoToDoc target**:
   - `AppDelegate.swift`
   - `SceneDelegate.swift`
   - `ContentView.swift`

3. **Add files to VoiceMemoShareExtension target**:
   - `ShareViewController.swift`
   - `MainInterface.storyboard` (replace the default one)

4. **Add shared files to BOTH targets**:
   - `Config.swift`
   - `OpenAIService.swift`
   - `GoogleDocsService.swift`

### Step 3: Configure Info.plist Files

The Info.plist files are already created in this repository:
- `ios/VoiceMemoToDoc/Info.plist`
- `ios/VoiceMemoShareExtension/Info.plist`

Replace the default Info.plist files in your Xcode project with these.

### Step 4: Set Up API Credentials

#### OpenAI API

1. Get your API key from https://platform.openai.com/api-keys
2. Add to your Xcode scheme environment variables:
   - `OPENAI_API_KEY`: Your API key
   - `OPENAI_ORGANIZATION`: Your org ID (optional)
   - `OPENAI_PROJECT`: Your project ID (optional)

To add environment variables in Xcode:
1. Product → Scheme → Edit Scheme
2. Select **Run** → **Arguments**
3. Add environment variables

#### Google Cloud Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable APIs:
   - Google Docs API
   - Google Drive API
4. Create OAuth 2.0 credentials:
   - APIs & Services → Credentials
   - Create Credentials → OAuth client ID
   - Application type: iOS
   - Bundle ID: Your app's bundle identifier
5. Download the credentials JSON file
6. Add `credentials.json` to your Xcode project (VoiceMemoToDoc target)

#### Update Google Client ID

In `GoogleDocsService.swift`, replace `YOUR_GOOGLE_CLIENT_ID` with your actual client ID from the credentials.

### Step 5: Configure URL Scheme

1. In Xcode, select the **VoiceMemoToDoc** target
2. Go to **Info** tab
3. Add URL Types:
   - Identifier: `com.googleusercontent.apps`
   - URL Schemes: `com.googleusercontent.apps.YOUR_CLIENT_ID`

Replace `YOUR_CLIENT_ID` with the client ID from your Google credentials (the part before `.apps.googleusercontent.com`).

### Step 6: App Groups (Optional but Recommended)

To share data between the main app and share extension:

1. Enable App Groups capability for both targets:
   - Select target → Signing & Capabilities
   - Click + Capability
   - Add **App Groups**
   - Create group: `group.com.yourcompany.voicememotodoc`

2. Update code to use shared UserDefaults:
```swift
let sharedDefaults = UserDefaults(suiteName: "group.com.yourcompany.voicememotodoc")
```

### Step 7: Build and Run

1. Select your target device or simulator
2. Build the project (Cmd+B)
3. Run the app (Cmd+R)

## Usage

### First Time Setup

1. Open the **Voice Memo to Doc** app
2. Authenticate with Google (future implementation)
3. Grant necessary permissions

### Sharing Voice Memos

1. Open **Voice Memos** app on your iPhone
2. Select a voice memo
3. Tap the **Share** button
4. Select **Voice Memo to Doc**
5. Wait for processing (transcription + doc creation)
6. Document is created and opened in Google Docs

## File Structure

```
ios/
├── VoiceMemoToDoc/              # Main app
│   ├── AppDelegate.swift        # App lifecycle
│   ├── SceneDelegate.swift      # Scene lifecycle
│   ├── ContentView.swift        # Main UI
│   └── Info.plist              # App configuration
├── VoiceMemoShareExtension/     # Share extension
│   ├── ShareViewController.swift # Share handling
│   ├── MainInterface.storyboard # Extension UI
│   └── Info.plist              # Extension configuration
└── Shared/                      # Shared code
    ├── Config.swift            # Configuration
    ├── OpenAIService.swift     # OpenAI API integration
    └── GoogleDocsService.swift # Google Docs API integration
```

## How It Works

1. **User shares voice memo** from Voice Memos app
2. **Share extension receives** the audio file URL
3. **Audio is read** into memory as Data
4. **Whisper API transcribes** the audio to text
5. **GPT-4 cleans** the transcription (fixes errors, adds punctuation)
6. **New Google Doc is created** with timestamp title
7. **Cleaned text is appended** to the document
8. **Document URL is saved** for viewing in main app
9. **Extension completes** and returns to Voice Memos

## Troubleshooting

### "No audio file found"
- Make sure you're sharing from Voice Memos app
- Check that the file is an audio file (M4A format)

### "Please authenticate with Google first"
- Open the main app first
- Complete Google OAuth flow (future implementation)

### "Error transcribing"
- Check your OpenAI API key is valid
- Ensure you have API credits
- Verify environment variables are set

### "Error creating document"
- Check Google OAuth token is valid
- Verify Google Docs and Drive APIs are enabled
- Check your Google Cloud project quotas

## API Costs

- **Whisper API**: ~$0.006 per minute of audio
- **GPT-4 API**: Varies by token count (~$0.03-0.06 per 1K tokens)
- **Google Docs API**: Free (within quota limits)

## Security Notes

- API keys should NEVER be committed to version control
- Use environment variables or secure keychain storage
- Google OAuth tokens are stored in UserDefaults (consider upgrading to Keychain)
- Consider implementing rate limiting for API calls

## Future Enhancements

- [ ] Complete Google OAuth authentication flow
- [ ] Add support for multiple audio files at once
- [ ] Implement background processing for large files
- [ ] Add document editing capabilities
- [ ] Support for other audio sources (recordings, podcasts, etc.)
- [ ] Offline mode with queue processing
- [ ] Custom formatting options
- [ ] Speaker identification (diarization)

## License

See LICENSE file in repository root.
