# Architecture Diagram

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         iOS Device                               │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │                    VoiceKeyboard App                        │ │
│  │                                                              │ │
│  │  ┌──────────────────────────────────────────────────────┐  │ │
│  │  │           ViewController                              │  │ │
│  │  │  - Setup instructions UI                              │  │ │
│  │  │  - "Open Settings" button                             │  │ │
│  │  └──────────────────────────────────────────────────────┘  │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │              VoiceKeyboardExtension                         │ │
│  │                                                              │ │
│  │  ┌──────────────────────────────────────────────────────┐  │ │
│  │  │        KeyboardViewController                         │  │ │
│  │  │  ┌────────────────────────────────────────────────┐  │  │ │
│  │  │  │  UI Layer                                       │  │  │ │
│  │  │  │  - Record button (120x120pt)                    │  │  │ │
│  │  │  │  - Status label                                 │  │  │ │
│  │  │  │  - Activity indicator                           │  │  │ │
│  │  │  │  - Gesture recognizer                           │  │  │ │
│  │  │  └────────────────────────────────────────────────┘  │  │ │
│  │  │                      ↓                                 │  │ │
│  │  │  ┌────────────────────────────────────────────────┐  │  │ │
│  │  │  │  State Management                               │  │  │ │
│  │  │  │  - idle → recording → processing → idle        │  │  │ │
│  │  │  └────────────────────────────────────────────────┘  │  │ │
│  │  │                      ↓                                 │  │ │
│  │  │  ┌────────────────────────────────────────────────┐  │  │ │
│  │  │  │  Orchestration                                  │  │  │ │
│  │  │  │  - startRecording()                             │  │  │ │
│  │  │  │  - stopRecording()                              │  │  │ │
│  │  │  │  - transcribeAudio()                            │  │  │ │
│  │  │  │  - insertText()                                 │  │  │ │
│  │  │  └────────────────────────────────────────────────┘  │  │ │
│  │  └──────────────────────────────────────────────────────┘  │ │
│  │                      ↓           ↓                           │ │
│  │         ┌────────────┴───────────┴────────────┐             │ │
│  │         ↓                                      ↓             │ │
│  │  ┌─────────────────┐                  ┌──────────────────┐  │ │
│  │  │  AudioRecorder  │                  │ WhisperAPIClient │  │ │
│  │  │                 │                  │                  │  │ │
│  │  │ - AVAudioSession│                  │ - URLSession     │  │ │
│  │  │ - AVAudioRecorder                  │ - Multipart form │  │ │
│  │  │ - Permissions   │                  │ - Error handling │  │ │
│  │  │ - File mgmt     │                  │ - JSON parsing   │  │ │
│  │  └─────────────────┘                  └──────────────────┘  │ │
│  │         ↓                                      ↓             │ │
│  │         ↓                                      ↓             │ │
│  │  ┌─────────────────────────────────────────────────────┐   │ │
│  │  │                    Config                            │   │ │
│  │  │  - API key                                           │   │ │
│  │  │  - Audio settings                                    │   │ │
│  │  │  - Constraints                                       │   │ │
│  │  └─────────────────────────────────────────────────────┘   │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │                  iOS System Services                        │ │
│  │                                                              │ │
│  │  - UITextDocumentProxy (text insertion)                     │ │
│  │  - AVAudioSession (audio management)                        │ │
│  │  - UIImpactFeedbackGenerator (haptics)                      │ │
│  │  - FileManager (temp storage)                               │ │
│  └────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                              ↓
                              ↓ HTTPS
                              ↓
                    ┌─────────────────┐
                    │   Groq Cloud    │
                    │                 │
                    │  Whisper API    │
                    │  (Large-v3)     │
                    └─────────────────┘
```

## Data Flow Diagram

```
User Interaction Flow:
═══════════════════════

1. PRESS BUTTON
   │
   ├─→ UILongPressGestureRecognizer (.began)
   │   │
   │   ├─→ KeyboardViewController.startRecording()
   │   │   │
   │   │   ├─→ AudioRecorder.requestPermission()
   │   │   │   │
   │   │   │   └─→ [Granted] → AudioRecorder.startRecording()
   │   │   │       │
   │   │   │       ├─→ Configure AVAudioSession
   │   │   │       ├─→ Create AVAudioRecorder (16kHz, mono, WAV)
   │   │   │       ├─→ Start recording to temp file
   │   │   │       └─→ Update UI (red button, pulse animation)
   │   │   │
   │   │   └─→ UIImpactFeedbackGenerator.impactOccurred()
   │
   │
2. HOLD BUTTON
   │
   ├─→ Recording continues...
   │   │
   │   ├─→ Audio data written to temp file
   │   ├─→ Pulse animation continues
   │   └─→ Status: "Recording..."
   │
   │
3. RELEASE BUTTON
   │
   ├─→ UILongPressGestureRecognizer (.ended)
   │   │
   │   ├─→ KeyboardViewController.stopRecording()
   │   │   │
   │   │   ├─→ AudioRecorder.stopRecording()
   │   │   │   │
   │   │   │   ├─→ AVAudioRecorder.stop()
   │   │   │   ├─→ Validate duration (>0.5s)
   │   │   │   └─→ Return file URL via delegate
   │   │   │
   │   │   ├─→ UIImpactFeedbackGenerator.impactOccurred()
   │   │   └─→ Update UI (gray button, spinner)
   │   │
   │   └─→ KeyboardViewController.transcribeAudio(fileURL)
   │       │
   │       ├─→ WhisperAPIClient.transcribe(audioFileURL)
   │       │   │
   │       │   ├─→ Create multipart form data
   │       │   │   ├─→ Add model: "whisper-large-v3"
   │       │   │   ├─→ Add file: audio.wav
   │       │   │   └─→ Add language: "en"
   │       │   │
   │       │   ├─→ Create URLRequest
   │       │   │   ├─→ URL: api.groq.com/openai/v1/audio/transcriptions
   │       │   │   ├─→ Method: POST
   │       │   │   ├─→ Header: Authorization: Bearer <API_KEY>
   │       │   │   └─→ Header: Content-Type: multipart/form-data
   │       │   │
   │       │   ├─→ URLSession.dataTask()
   │       │   │   │
   │       │   │   └─→ [Network Request] ──→ Groq Cloud
   │       │   │                                  │
   │       │   │                                  ├─→ Whisper Model
   │       │   │                                  ├─→ Transcribe audio
   │       │   │                                  └─→ Return JSON
   │       │   │                                        {"text": "..."}
   │       │   │                                              │
   │       │   │   ┌──────────────────────────────────────────┘
   │       │   │   │
   │       │   │   └─→ [Response Received]
   │       │   │       │
   │       │   │       ├─→ Parse JSON
   │       │   │       ├─→ Extract "text" field
   │       │   │       └─→ Return Result<String, Error>
   │       │   │
   │       │   └─→ Completion handler
   │       │
   │       ├─→ [Success] → KeyboardViewController.insertText(text)
   │       │   │
   │       │   ├─→ Get UITextDocumentProxy
   │       │   ├─→ Check context before cursor
   │       │   ├─→ Add space if needed
   │       │   ├─→ proxy.insertText(text)
   │       │   ├─→ UIImpactFeedbackGenerator.impactOccurred()
   │       │   └─→ Update UI (blue button, "Hold to record")
   │       │
   │       ├─→ [Error] → KeyboardViewController.showError(message)
   │       │   │
   │       │   ├─→ Display error message
   │       │   └─→ Return to idle state after 3s
   │       │
   │       └─→ Delete temp audio file
   │
   └─→ Ready for next recording
```

## Component Interaction Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    Component Interactions                        │
└─────────────────────────────────────────────────────────────────┘

KeyboardViewController
    │
    ├─→ owns → AudioRecorder
    │           │
    │           ├─→ uses → AVAudioSession
    │           ├─→ uses → AVAudioRecorder
    │           └─→ delegates to → AudioRecorderDelegate
    │                                    │
    │                                    └─→ implemented by → KeyboardViewController
    │
    ├─→ owns → WhisperAPIClient
    │           │
    │           ├─→ uses → URLSession
    │           └─→ returns → Result<String, Error>
    │
    ├─→ owns → UIImpactFeedbackGenerator
    │
    ├─→ uses → UITextDocumentProxy (from iOS)
    │
    └─→ reads → Config (static)
```

## State Machine Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        State Machine                             │
└─────────────────────────────────────────────────────────────────┘

                    ┌──────────┐
                    │   IDLE   │
                    │          │
                    │  Blue    │
                    │  "Hold"  │
                    └────┬─────┘
                         │
                         │ Press button
                         │ (UILongPressGestureRecognizer.began)
                         ↓
                    ┌──────────┐
                    │RECORDING │
                    │          │
                    │  Red     │
                    │  Pulse   │
                    │"Recording│
                    └────┬─────┘
                         │
                         │ Release button
                         │ (UILongPressGestureRecognizer.ended)
                         ↓
                    ┌──────────┐
                    │PROCESSING│
                    │          │
                    │  Gray    │
                    │  Spinner │
                    │"Transcrib│
                    └────┬─────┘
                         │
                         │ API response
                         │ (success or error)
                         ↓
                    ┌──────────┐
                    │   IDLE   │
                    │          │
                    │  Blue    │
                    │  "Hold"  │
                    └──────────┘

State Transitions:
- idle → recording: User presses button
- recording → processing: User releases button
- processing → idle: API responds (success or error)
- recording → idle: Error during recording
```

## Memory Management

```
┌─────────────────────────────────────────────────────────────────┐
│                      Memory Management                           │
└─────────────────────────────────────────────────────────────────┘

iOS Extension Memory Limit: ~30MB
                │
                ├─→ App Code: ~5MB
                │
                ├─→ UI Components: ~3MB
                │
                ├─→ Audio Recording Buffer: ~2MB
                │
                ├─→ Audio File (60s max): ~960KB
                │
                ├─→ Network Buffer: ~1MB
                │
                └─→ Available: ~18MB

Memory Optimization Strategies:
1. Use 16kHz sample rate (not 48kHz) → 66% reduction
2. Use mono (not stereo) → 50% reduction
3. Limit recording to 60s → Predictable max size
4. Delete audio file immediately after upload
5. No audio buffering in memory
6. Cancel recording on memory warning

Result: Peak usage ~25MB (well under 30MB limit)
```

## Error Handling Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                      Error Handling                              │
└─────────────────────────────────────────────────────────────────┘

Microphone Permission
    │
    ├─→ [Granted] → Continue
    │
    └─→ [Denied] → Show alert
                   "Microphone permission denied"
                   → Provide Settings link

Recording Duration
    │
    ├─→ [>0.5s] → Continue
    │
    └─→ [<0.5s] → Show error
                   "Recording too short. Hold longer."
                   → Return to idle

Network Request
    │
    ├─→ [Success] → Parse response
    │
    ├─→ [Timeout] → Show error
    │                "Request timed out"
    │                → Return to idle
    │
    └─→ [Failure] → Show error
                    "Network error: <description>"
                    → Return to idle

API Response
    │
    ├─→ [200 OK] → Parse JSON
    │               │
    │               ├─→ [Valid] → Insert text
    │               │
    │               └─→ [Invalid] → Show error
    │                               "Invalid response"
    │
    └─→ [Error] → Show error
                  "API error (<code>): <message>"
                  → Return to idle

Audio Session
    │
    ├─→ [Active] → Continue
    │
    └─→ [Interrupted] → Cancel recording
                        "Recording interrupted"
                        → Return to idle
```

## File Structure

```
VoiceKeyboard/
│
├── VoiceKeyboard/                    # Main App Target
│   ├── AppDelegate.swift             # App lifecycle
│   ├── ViewController.swift          # Setup UI
│   ├── Info.plist                    # App config
│   ├── Assets.xcassets/              # Images, colors
│   │   ├── AppIcon.appiconset/
│   │   └── AccentColor.colorset/
│   └── Base.lproj/
│       └── LaunchScreen.storyboard   # Launch screen
│
├── VoiceKeyboardExtension/           # Keyboard Extension Target
│   ├── KeyboardViewController.swift  # Main keyboard (270 lines)
│   │   ├── UI setup
│   │   ├── Gesture handling
│   │   ├── State management
│   │   ├── Recording orchestration
│   │   ├── API integration
│   │   └── Text insertion
│   │
│   ├── AudioRecorder.swift           # Audio management (90 lines)
│   │   ├── AVAudioSession setup
│   │   ├── AVAudioRecorder config
│   │   ├── Permission handling
│   │   ├── Recording control
│   │   └── Delegate callbacks
│   │
│   ├── WhisperAPIClient.swift        # API client (100 lines)
│   │   ├── URLSession setup
│   │   ├── Multipart form data
│   │   ├── Request creation
│   │   ├── Response parsing
│   │   └── Error handling
│   │
│   ├── Config.swift                  # Configuration (30 lines)
│   │   ├── API settings
│   │   ├── Audio settings
│   │   ├── Recording constraints
│   │   └── UI constants
│   │
│   └── Info.plist                    # Extension config
│       ├── NSExtension settings
│       ├── RequestsOpenAccess: true
│       └── NSMicrophoneUsageDescription
│
├── VoiceKeyboard.xcodeproj/          # Xcode Project
│   └── project.pbxproj               # Project configuration
│
└── Documentation/                    # All documentation
    ├── README.md                     # Main docs (300+ lines)
    ├── QUICKSTART.md                 # Quick setup
    ├── TECHNICAL_BLOG.md             # Technical deep dive (600+ lines)
    ├── PROJECT_SUMMARY.md            # Assumptions (500+ lines)
    ├── DEMO_SCRIPT.md                # Video guide
    ├── SUBMISSION_CHECKLIST.md       # Submission checklist
    ├── PROJECT_COMPLETE.md           # Completion summary
    ├── ARCHITECTURE.md               # This file
    ├── .gitignore                    # Git ignore rules
    └── LICENSE                       # MIT License
```

## Technology Stack

```
┌─────────────────────────────────────────────────────────────────┐
│                      Technology Stack                            │
└─────────────────────────────────────────────────────────────────┘

Language:
    Swift 5.0

Frameworks:
    UIKit              → UI components
    AVFoundation       → Audio recording
    Foundation         → Networking, file management
    CoreAnimation      → Pulse animation

iOS APIs:
    UIInputViewController      → Keyboard base class
    UITextDocumentProxy        → Text insertion
    AVAudioSession             → Audio session management
    AVAudioRecorder            → Audio recording
    URLSession                 → Network requests
    UILongPressGestureRecognizer → Press-and-hold
    UIImpactFeedbackGenerator  → Haptic feedback
    FileManager                → Temp file management

External Services:
    Groq Whisper API   → Speech-to-text transcription
    Model: whisper-large-v3

Build System:
    Xcode 14.0+
    iOS SDK 13.0+

No Third-Party Libraries:
    ✓ Pure Apple frameworks
    ✓ No CocoaPods
    ✓ No Swift Package Manager dependencies
    ✓ No Carthage
```

---

This architecture provides:
- ✅ Clean separation of concerns
- ✅ Testable components
- ✅ Extensible design
- ✅ Memory efficient
- ✅ Error resilient
- ✅ Production ready
