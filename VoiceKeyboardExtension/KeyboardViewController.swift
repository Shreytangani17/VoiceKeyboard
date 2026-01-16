import UIKit
import AVFoundation

class KeyboardViewController: UIInputViewController {
    
    private let audioRecorder = AudioRecorder()
    private let apiClient = WhisperAPIClient()
    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)
    
    private var recordButton: UIButton!
    private var statusLabel: UILabel!
    private var activityIndicator: UIActivityIndicatorView!
    
    private enum State {
        case idle
        case recording
        case processing
    }
    
    private var currentState: State = .idle {
        didSet {
            updateUI()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        audioRecorder.delegate = self
        feedbackGenerator.prepare()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Record Button
        recordButton = UIButton(type: .custom)
        recordButton.translatesAutoresizingMaskIntoConstraints = false
        recordButton.layer.cornerRadius = Config.buttonSize / 2
        recordButton.backgroundColor = .systemBlue
        recordButton.setImage(UIImage(systemName: "mic.fill"), for: .normal)
        recordButton.tintColor = .white
        recordButton.imageView?.contentMode = .scaleAspectFit
        recordButton.imageEdgeInsets = UIEdgeInsets(top: 30, left: 30, bottom: 30, right: 30)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        longPress.minimumPressDuration = 0.1
        recordButton.addGestureRecognizer(longPress)
        
        view.addSubview(recordButton)
        
        // Status Label
        statusLabel = UILabel()
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textAlignment = .center
        statusLabel.font = .systemFont(ofSize: 14, weight: .medium)
        statusLabel.textColor = .secondaryLabel
        statusLabel.text = "Hold to record"
        view.addSubview(statusLabel)
        
        // Activity Indicator
        activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            recordButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            recordButton.widthAnchor.constraint(equalToConstant: Config.buttonSize),
            recordButton.heightAnchor.constraint(equalToConstant: Config.buttonSize),
            
            statusLabel.topAnchor.constraint(equalTo: recordButton.bottomAnchor, constant: 20),
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            
            activityIndicator.centerXAnchor.constraint(equalTo: recordButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: recordButton.centerYAnchor)
        ])
        
        // Set keyboard height
        let heightConstraint = NSLayoutConstraint(
            item: view!,
            attribute: .height,
            relatedBy: .equal,
            toItem: nil,
            attribute: .notAnAttribute,
            multiplier: 1.0,
            constant: Config.keyboardHeight
        )
        heightConstraint.priority = .required
        view.addConstraint(heightConstraint)
    }
    
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            startRecording()
        case .ended, .cancelled, .failed:
            stopRecording()
        default:
            break
        }
    }
    
    private func startRecording() {
        guard currentState == .idle else { return }
        
        audioRecorder.requestPermission { [weak self] granted in
            guard let self = self else { return }
            
            if granted {
                do {
                    try self.audioRecorder.startRecording()
                    self.currentState = .recording
                    self.feedbackGenerator.impactOccurred()
                } catch {
                    self.showError("Failed to start recording: \(error.localizedDescription)")
                }
            } else {
                self.showError("Microphone permission denied")
            }
        }
    }
    
    private func stopRecording() {
        guard currentState == .recording else { return }
        audioRecorder.stopRecording()
        feedbackGenerator.impactOccurred()
    }
    
    private func updateUI() {
        switch currentState {
        case .idle:
            recordButton.backgroundColor = .systemBlue
            recordButton.setImage(UIImage(systemName: "mic.fill"), for: .normal)
            statusLabel.text = "Hold to record"
            activityIndicator.stopAnimating()
            recordButton.isUserInteractionEnabled = true
            stopPulseAnimation()
            
        case .recording:
            recordButton.backgroundColor = .systemRed
            recordButton.setImage(UIImage(systemName: "mic.fill"), for: .normal)
            statusLabel.text = "Recording..."
            activityIndicator.stopAnimating()
            startPulseAnimation()
            
        case .processing:
            recordButton.backgroundColor = .systemGray
            recordButton.setImage(nil, for: .normal)
            statusLabel.text = "Transcribing..."
            activityIndicator.startAnimating()
            recordButton.isUserInteractionEnabled = false
            stopPulseAnimation()
        }
    }
    
    private func startPulseAnimation() {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.duration = 0.8
        pulse.fromValue = 1.0
        pulse.toValue = 1.1
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        recordButton.layer.add(pulse, forKey: "pulse")
    }
    
    private func stopPulseAnimation() {
        recordButton.layer.removeAnimation(forKey: "pulse")
    }
    
    private func transcribeAudio(fileURL: URL) {
        currentState = .processing
        
        apiClient.transcribe(audioFileURL: fileURL) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                switch result {
                case .success(let text):
                    self.insertText(text)
                    self.currentState = .idle
                case .failure(let error):
                    self.showError(error.localizedDescription)
                    self.currentState = .idle
                }
                
                // Cleanup audio file
                try? FileManager.default.removeItem(at: fileURL)
            }
        }
    }
    
    private func insertText(_ text: String) {
        guard let proxy = textDocumentProxy as UITextDocumentProxy? else { return }
        
        // Add space before if needed
        if let beforeText = proxy.documentContextBeforeInput, !beforeText.isEmpty,
           !beforeText.hasSuffix(" "), !beforeText.hasSuffix("\n") {
            proxy.insertText(" ")
        }
        
        proxy.insertText(text)
        feedbackGenerator.impactOccurred()
    }
    
    private func showError(_ message: String) {
        statusLabel.text = message
        statusLabel.textColor = .systemRed
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.statusLabel.textColor = .secondaryLabel
            self?.statusLabel.text = "Hold to record"
        }
    }
    
    override func textWillChange(_ textInput: UITextInput?) {
        // Called when text is about to change
    }
    
    override func textDidChange(_ textInput: UITextInput?) {
        // Called when text changed
    }
}

// MARK: - AudioRecorderDelegate
extension KeyboardViewController: AudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AudioRecorder, fileURL: URL) {
        transcribeAudio(fileURL: fileURL)
    }
    
    func audioRecorderDidFailWithError(_ recorder: AudioRecorder, error: Error) {
        DispatchQueue.main.async { [weak self] in
            self?.showError(error.localizedDescription)
            self?.currentState = .idle
        }
    }
}
