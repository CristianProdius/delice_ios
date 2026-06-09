import Foundation

public enum APIError: Error, Equatable, Sendable {
    case invalidURL
    case transport(String)
    case http(status: Int, body: String?)
    case decoding(String)
    case unauthorized
    case cancelled
}

extension APIError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidURL:                  return "Invalid URL"
        case .transport(let msg):          return "Network error: \(msg)"
        case .http(let s, _):              return "Server error (\(s))"
        case .decoding(let msg):           return "Decoding error: \(msg)"
        case .unauthorized:                return "Session expired"
        case .cancelled:                   return "Request cancelled"
        }
    }
}
