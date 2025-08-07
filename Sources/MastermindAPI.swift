import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

class MastermindAPI {
    private let baseURL = "https://mastermind.darkube.app"
    
    func createGame() async throws -> String {
        guard let url = URL(string: "\(baseURL)/game") else {
            throw GameError.networkError
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw GameError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 200:
                do {
                    let gameResponse = try JSONDecoder().decode(CreateGameResponse.self, from: data)
                    return gameResponse.game_id
                } catch {
                    throw GameError.jsonDecodingError
                }
            case 500:
                let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
                throw GameError.apiError(errorResponse?.error ?? "Server error")
            default:
                throw GameError.serverError
            }
        } catch let error as GameError {
            throw error
        } catch {
            throw GameError.networkError
        }
    }
    
    func submitGuess(gameID: String, guess: String) async throws -> GuessResponse {
        guard let url = URL(string: "\(baseURL)/guess") else {
            throw GameError.networkError
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let guessRequest = GuessRequest(game_id: gameID, guess: guess)
        request.httpBody = try JSONEncoder().encode(guessRequest)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw GameError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 200:
                do {
                    return try JSONDecoder().decode(GuessResponse.self, from: data)
                } catch {
                    throw GameError.jsonDecodingError
                }
            case 400:
                let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
                throw GameError.apiError(errorResponse?.error ?? "Invalid guess")
            case 404:
                let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
                throw GameError.apiError(errorResponse?.error ?? "Game not found")
            case 500:
                let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
                throw GameError.apiError(errorResponse?.error ?? "Server error")
            default:
                throw GameError.serverError
            }
        } catch let error as GameError {
            throw error
        } catch {
            throw GameError.networkError
        }
    }
    
    func deleteGame(gameID: String) async throws {
        guard let url = URL(string: "\(baseURL)/game/\(gameID)") else {
            throw GameError.networkError
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw GameError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 204:
                // Success - no content
                return
            case 404:
                throw GameError.gameNotFound
            case 500:
                let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
                throw GameError.apiError(errorResponse?.error ?? "Server error")
            default:
                throw GameError.serverError
            }
        } catch let error as GameError {
            throw error
        } catch {
            throw GameError.networkError
        }
    }
}
