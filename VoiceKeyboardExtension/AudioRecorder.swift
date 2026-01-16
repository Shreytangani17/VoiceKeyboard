import AVFoundation

protocol AudioRecorderDelegate: AnyObject {
    func audioRecorderDidFinishRecording(_ recorder: AudioRecorder, fileURL: URL)
    func audioRecorderDidFailWithError(_ recorder: AudioRecorder, error: Error)
}

class AudioRecorder: NSObject {
    weak var delegate: AudioRecorderDelegate?
    private var audioRecorder: AVAudioRecorder?
    private var recordingStartTime: Date?
    
    private var audioFileURL: URL {
        let tempDir = FileManager.default.temporaryDirectory
        return tempDir.appendingPathComponent("recording_\(UUID().uuidString).wav")
    }
    
    func requestPermission(completion: @escaping (Bool) -> Void) {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    func startRecording() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try audioSession.setActive(true)
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: Config.sampleRate,
            AVNumberOfChannelsKey: Config.numberOfChannels,
            AVLinearPCMBitDepthKey: Config.bitDepth,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsFloatKey: false,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        let fileURL = audioFileURL
        audioRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
        audioRecorder?.delegate = self
        audioRecorder?.record(forDuration: Config.maxRecordingDuration)
        recordingStartTime = Date()
    }
    
    func stopRecording() {
        guard let recorder = audioRecorder, recorder.isRecording else { return }
        
        let duration = Date().timeIntervalSince(recordingStartTime ?? Date())
        recorder.stop()
        
        if duration < Config.minRecordingDuration {
            delegate?.audioRecorderDidFailWithError(self, error: RecordingError.tooShort)
            cleanupAudioFile()
        }
    }
    
    func cancelRecording() {
        audioRecorder?.stop()
        cleanupAudioFile()
    }
    
    private func cleanupAudioFile() {
        if let url = audioRecorder?.url {
            try? FileManager.default.removeItem(at: url)
        }
        audioRecorder = nil
    }
    
    enum RecordingError: LocalizedError {
        case tooShort
        
        var errorDescription: String? {
            switch self {
            case .tooShort:
                return "Recording too short. Hold longer."
            }
        }
    }
}

extension AudioRecorder: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if flag, let url = audioRecorder?.url {
            delegate?.audioRecorderDidFinishRecording(self, fileURL: url)
        } else {
            delegate?.audioRecorderDidFailWithError(self, error: RecordingError.tooShort)
        }
    }
    
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            delegate?.audioRecorderDidFailWithError(self, error: error)
        }
    }
}
