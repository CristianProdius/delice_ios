import Foundation

public enum APIError: Error, Equatable, Sendable {
    case invalidURL
    case transport(String)
    case http(status: Int, body: String?)
    case decoding(String)
    case unauthorized
    case forbidden(code: String?, message: String?)
    case server(code: String?, message: String?, status: Int)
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
        case .forbidden(_, let msg):       return msg ?? "Not allowed"
        case .server(_, let msg, let s):   return msg ?? "Server error (\(s))"
        case .cancelled:                   return "Request cancelled"
        }
    }
}

/// Standard backend error envelope: `{ "error": "code", "message": "human readable" }`.
public struct APIErrorBody: Decodable, Sendable {
    public let error: String?
    public let message: String?

    public init(error: String?, message: String?) {
        self.error = error
        self.message = message
    }
}
