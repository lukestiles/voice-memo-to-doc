# Voice Memo to Doc

A tool to transcribe voice memos and create Google Docs automatically. Available as both a Python CLI and a native iOS app.

## iOS App (NEW!)

**Now you can transcribe voice memos directly from your iPhone!**

The iOS app provides a share extension that appears in the Voice Memos app, allowing you to:
1. Select a voice memo in the Voice Memos app
2. Tap the share button
3. Choose "Voice Memo to Doc"
4. Automatically transcribe and create a Google Doc

See the [iOS README](ios/README.md) for complete setup instructions.

## Python CLI (Original)

This is the original command-line tool for creating a Google Doc with one or more Voice Memos from the Apple iPhone app.

### Process
1. Record voice memos
2. Share them to a location on your laptop
3. Move the files to the /tmp project directory
4. Run this script with the file list and path to the directory like this:
 (.venv) /path/to/python /path/to/project/util.py -d /path/to/project/tmp  -f file1.m4a file2.m4a file3.m4a

It relies on the OpenAI API and the Google API. 

You'll need to create a .env file with the following entries:

    CREDENTIALS_JSON=path/to/google/credentials/json
    TOKEN_JSON=path/to/google/topen/json

    OPENAI_ORGANIZATION=from your Open AI account
    OPENAI_PROJECT=from your Open AI account
    OPENAI_API_KEY=from your Open AI account

Follow these steps to get credentials.json from your GCP account
1. Go to the Google Cloud Console.
2. Create/Select your project.
3. Navigate to "APIs & Services" -> "Credentials."
3. Click "+ Create Credentials" -> "OAuth client ID."
4. Choose "Desktop app" as the application type.
5. Give it a name (e.g., "Voice to Doc").
6. Click "Create."
7. Download the credentials.json file and place it in your project /config directory.

token.json will be created and saved on first run of the script.

For OpenAI, follow the Developer quickstart here https://platform.openai.com/docs/quickstart.

## Comparison: iOS App vs Python CLI

| Feature | iOS App | Python CLI |
|---------|---------|------------|
| Platform | iPhone/iPad | Mac/Linux/Windows |
| Convenience | Share directly from Voice Memos | Manual file transfer required |
| Setup Complexity | Xcode project setup | Simple pip install |
| Authentication | OAuth on device | OAuth on desktop |
| Processing | On-device (network APIs) | Local execution |
| Best For | Daily use, quick transcriptions | Batch processing, automation |

## Features (Both Versions)

- **Transcription**: Uses OpenAI Whisper API for accurate speech-to-text
- **Text Cleaning**: GPT-4 cleans transcriptions, adds punctuation and formatting
- **Google Docs**: Automatically creates and populates Google Docs
- **Multiple Files**: Process multiple voice memos at once
- **Error Handling**: Comprehensive error handling and logging

## Architecture

Both versions share the same core workflow:
1. Audio file input (M4A format from iPhone Voice Memos)
2. Whisper API transcription
3. GPT-4 text cleaning and formatting
4. Google Docs API document creation
5. Return document URL

## License

See LICENSE file for details.
