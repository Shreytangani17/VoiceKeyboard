# Voice-to-Text Keyboard - iOS Technical Assessment

## Overview
A custom iOS keyboard extension that uses voice transcription via Groq's Whisper API. Press and hold to record, release to transcribe.

## Features
- Custom keyboard extension with single-button interface
- Press-and-hold continuous audio recording
- Post-recording transcription using Groq Whisper API
- Visual feedback for recording/processing states
- Support for light/dark mode
- Haptic feedback

## Requirements
- iOS 13.0+
- Xcode 14.0+
- Valid Groq API key

## Setup Instructions

### 1. Clone Repository
```bash
git clone <repository-url>
cd VoiceKeyboard
```

### 2. Configure API Key
1. Open `VoiceKeyboardExtension/Config.swift`
2. Replace `YOUR_GROQ_API_KEY` with your actual Groq API key
3. For production, consider using iOS Keychain

### 3. Build and Run
1. Open `VoiceKeyboard.xcodeproj` in Xcode
2. Select a target device (iPhone/iPad)
3. Build and run the main app target
4. Follow in-app instructions to enable keyboard

### 4. Enable Keyboard
1. Go to Settings > General > Keyboard > Keyboards
2. Tap "Add New Keyboard"
3. Select "VoiceKeyboard"
4. Enable "Allow Full Access" (required for network requests)

## Usage
1. Open any app with text input (Messages, Notes, etc.)
2. Tap and hold the globe icon to switch keyboards
3. Select "VoiceKeyboard"
4. Press and hold the microphone button to record
5. Release to transcribe and insert text

## Architecture

### Main App (`VoiceKeyboard/`)
- `AppDelegate.swift` - App lifecycle
- `ViewController.swift` - Setup instructions UI

### Keyboard Extension (`VoiceKeyboardExtension/`)
- `KeyboardViewController.swift` - Main keyboard logic
- `AudioRecorder.swift` - Audio recording management
- `WhisperAPIClient.swift` - Groq API integration
- `Config.swift` - Configuration constants

## Technical Decisions & Assumptions

### Audio Settings
- Format: Linear PCM
- Sample Rate: 16kHz (optimal for Whisper)
- Channels: Mono
- Bit Depth: 16-bit
- File Format: WAV (required by Whisper API)

### Recording Constraints
- Maximum Duration: 60 seconds (prevents memory issues)
- Minimum Duration: 0.5 seconds (avoids accidental taps)
- Memory Limit: ~30MB (iOS extension constraint)

### Network Configuration
- Timeout: 30 seconds
- Retry Logic: None (user can re-record)
- API Endpoint: `https://api.groq.com/openai/v1/audio/transcriptions`
- Model: `whisper-large-v3`

### UI/UX Decisions
- Keyboard Height: 280pt (standard custom keyboard)
- Button Size: 120x120pt (easy to press and hold)
- Haptic Feedback: Medium impact on start/stop
- Visual States: Idle (blue), Recording (red pulse), Processing (spinner)

### iOS Version Support
- Minimum: iOS 13.0
- Target: iOS 17.0
- Tested on: iPhone 14 Pro, iPad Pro 11"

### Permissions
- Microphone: Required, requested on first use
- Full Access: Required for network API calls

## Error Handling
- Microphone permission denied → Alert with Settings link
- Network failure → Error message, retry option
- API error → Display error description
- Memory warning → Stop recording, process what's captured
- Audio session interruption → Cancel recording gracefully

## Known Limitations
1. Requires "Allow Full Access" for API calls (iOS restriction)
2. No offline mode (requires network for transcription)
3. English language only (can be extended)
4. No real-time transcription (by design)

## Dependencies
- AVFoundation (audio recording)
- UIKit (UI components)
- Foundation (networking)

No third-party libraries used.

## Testing
- Tested on iOS 17.2 Simulator
- Tested on iPhone 14 Pro (physical device)
- Tested in: Messages, Notes, Safari, Mail

## Future Enhancements
- [ ] Waveform visualization during recording
- [ ] Offline mode with queued transcriptions
- [ ] Multi-language support
- [ ] Custom themes
- [ ] Unit tests
- [ ] Keyboard shortcuts bar

## Troubleshooting

### Keyboard Not Appearing
- Ensure "Allow Full Access" is enabled
- Restart the app after enabling keyboard
- Check Settings > General > Keyboard > Keyboards

### Transcription Fails
- Verify API key is correct
- Check internet connection
- Ensure "Allow Full Access" is enabled
- Check Groq API quota/limits

### No Audio Recording
- Grant microphone permission
- Check if another app is using microphone
- Restart device if audio session is stuck

## License
MIT License

## Author
iOS Internship Technical Assessment
