# Claude Code Prompt - Voice Memo to Doc iOS App

## Context

I have an iOS share extension implementation for transcribing voice memos from the iPhone Voice Memos app and creating Google Docs. The Swift code is complete and committed to the repository on branch `claude/ios-voice-memo-share-target-T4nyi`.

## Current State

The following Swift files have been created in the `ios/` directory:

**Main App:**
- `VoiceMemoToDoc/AppDelegate.swift` - App lifecycle
- `VoiceMemoToDoc/SceneDelegate.swift` - Scene management
- `VoiceMemoToDoc/ContentView.swift` - SwiftUI main view
- `VoiceMemoToDoc/Info.plist` - App configuration

**Share Extension:**
- `VoiceMemoShareExtension/ShareViewController.swift` - Share handling logic
- `VoiceMemoShareExtension/MainInterface.storyboard` - Extension UI
- `VoiceMemoShareExtension/Info.plist` - Extension configuration

**Shared Services:**
- `Shared/OpenAIService.swift` - Whisper transcription + GPT-4 text cleaning
- `Shared/GoogleDocsService.swift` - Google Docs API integration
- `Shared/Config.swift` - Configuration management

## What Needs to Be Done

I need help with one or more of the following:

### Option 1: Create the Xcode Project
I need to create the actual Xcode project file (.xcodeproj) that references all these Swift files. The detailed instructions are in `ios/README.md`, but I'd like assistance with:
- Creating the Xcode project structure
- Setting up targets correctly (main app + share extension)
- Configuring build settings
- Adding required capabilities (App Groups, URL schemes)
- Linking the Swift files to the correct targets

### Option 2: Fix Build Issues
If I've already created the Xcode project but have build errors, help me:
- Resolve any Swift compilation errors
- Fix import statements or missing frameworks
- Debug API integration issues
- Test the share extension functionality

### Option 3: Enhance the Implementation
I want to improve the current implementation:
- Complete the Google OAuth authentication flow
- Add better error handling
- Implement background processing for large files
- Add support for multiple audio files at once
- Improve the UI/UX of the share extension

### Option 4: Test and Debug
Help me test the complete workflow:
- Verify the share extension appears in Voice Memos
- Test the transcription pipeline
- Debug any API integration issues
- Verify Google Docs are created correctly

## Important Notes

- All code uses Swift and SwiftUI (iOS 15.0+)
- OpenAI API key needs to be configured as environment variable
- Google Cloud OAuth credentials need to be set up
- The share extension needs to be code-signed to run on device
- Review `ios/README.md` for complete setup instructions

## My Question/Request

[Replace this with your specific question or what you need help with]

---

**Repository:** lukestiles/voice-memo-to-doc
**Branch:** claude/ios-voice-memo-share-target-T4nyi
**Working Directory:** /path/to/voice-memo-to-doc (update with your actual path)
