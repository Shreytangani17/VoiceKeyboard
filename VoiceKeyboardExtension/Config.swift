import Foundation

struct Config {
    // MARK: - API Configuration
    static let groqAPIKey = "YOUR_GROQ_API_KEY" // Replace with your actual API key
    static let whisperAPIEndpoint = "https://api.groq.com/openai/v1/audio/transcriptions"
    static let whisperModel = "whisper-large-v3"
    
    // MARK: - Audio Settings
    static let sampleRate: Double = 16000.0 // 16kHz optimal for Whisper
    static let numberOfChannels: Int = 1 // Mono
    static let bitDepth: Int = 16
    
    // MARK: - Recording Constraints
    static let maxRecordingDuration: TimeInterval = 60.0 // 60 seconds max
    static let minRecordingDuration: TimeInterval = 0.5 // 0.5 seconds min
    
    // MARK: - Network Configuration
    static let requestTimeout: TimeInterval = 30.0
    
    // MARK: - UI Configuration
    static let keyboardHeight: CGFloat = 280.0
    static let buttonSize: CGFloat = 120.0
}
