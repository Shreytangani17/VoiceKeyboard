import Foundation

class WhisperAPIClient {
    
    func transcribe(audioFileURL: URL, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: Config.whisperAPIEndpoint) else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = Config.requestTimeout
        request.setValue("Bearer \(Config.groqAPIKey)", forHTTPHeaderField: "Authorization")
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        guard let httpBody = createMultipartBody(audioFileURL: audioFileURL, boundary: boundary) else {
            completion(.failure(APIError.invalidAudioFile))
            return
        }
        
        request.httpBody = httpBody
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                completion(.failure(APIError.serverError(statusCode: httpResponse.statusCode, message: errorMessage)))
                return
            }
            
            do {
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                if let text = json?["text"] as? String {
                    completion(.success(text))
                } else {
                    completion(.failure(APIError.invalidResponse))
                }
            } catch {
                completion(.failure(error))
            }
        }
        
        task.resume()
    }
    
    private func createMultipartBody(audioFileURL: URL, boundary: String) -> Data? {
        var body = Data()
        
        // Add model parameter
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n")
        body.append("\(Config.whisperModel)\r\n")
        
        // Add file parameter
        guard let audioData = try? Data(contentsOf: audioFileURL) else {
            return nil
        }
        
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.wav\"\r\n")
        body.append("Content-Type: audio/wav\r\n\r\n")
        body.append(audioData)
        body.append("\r\n")
        
        // Add language parameter (optional, defaults to auto-detect)
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"language\"\r\n\r\n")
        body.append("en\r\n")
        
        body.append("--\(boundary)--\r\n")
        
        return body
    }
    
    enum APIError: LocalizedError {
        case invalidURL
        case invalidAudioFile
        case noData
        case invalidResponse
        case serverError(statusCode: Int, message: String)
        
        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "Invalid API URL"
            case .invalidAudioFile:
                return "Could not read audio file"
            case .noData:
                return "No data received from server"
            case .invalidResponse:
                return "Invalid response format"
            case .serverError(let statusCode, let message):
                return "Server error (\(statusCode)): \(message)"
            }
        }
    }
}

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
