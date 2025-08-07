import Foundation

enum GameError: Error {
    case networkError
    case invalidResponse
    case serverError
    case gameNotFound
    case invalidGuess
    case apiError(String)
    case jsonDecodingError
}

extension GameError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Network connection failed"
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError:
            return "Server error occurred"
        case .gameNotFound:
            return "Game not found"
        case .invalidGuess:
            return "Invalid guess format"
        case .apiError(let message):
            return message
        case .jsonDecodingError:
            return "Invalid response data from server"
        }
    }
}
