import Foundation


class MastermindGame {
    private let api = MastermindAPI()
    private var gameID: String?
    
    func start() async {
        printWelcomeMessage()
        
        do {
            gameID = try await api.createGame()
            print("✅ Game created successfully!")
            print("")
            await playGame()
        } catch {
            handleStartGameError(error)
        }
    }
    
    private func printWelcomeMessage() {
        print("🎯 Welcome to Mastermind!")
        print("═══════════════════════════════════")
        print("🎮 How to play:")
        print("   • Guess the 4-digit secret code")
        print("   • Each digit is between 1 and 6")
        print("   • Get feedback after each guess:")
        print("     B = Correct digit in correct position")
        print("     W = Correct digit in wrong position")
        print("   • Type 'exit' anytime to quit")
        print("═══════════════════════════════════")
        print("🔄 Starting new game...")
    }
    
    private func handleStartGameError(_ error: Error) {
        switch error {
        case GameError.networkError:
            print("❌ Error: Network connection failed")
            print("💡 Please check your internet connection and try again")
        case GameError.serverError:
            print("❌ Error: Server error occurred")
            print("💡 Please try again later")
        case GameError.jsonDecodingError:
            print("❌ Error: Invalid response from server")
            print("💡 Please try again later")
        case let GameError.apiError(message):
            print("❌ Error: \(message)")
        default:
            print("❌ Error: Could not start game")
            print("💡 Please try again")
        }
    }
    
    private func playGame() async {
        var attemptCount = 0
        
        while true {
            attemptCount += 1
            print("🎲 Attempt \(attemptCount)")
            print("💭 Enter your guess (4 digits, 1-6): ", terminator: "")
            
            guard let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines) else {
                print("⚠️  Please enter a valid input")
                continue
            }
            
            if input.lowercased() == "exit" {
                await handleExit()
            }
            
            if isValidGuess(input) {
                await processGuess(input)
            } else {
                print("❌ Invalid guess! Please enter exactly 4 digits between 1-6")
                print("   Example: 1234, 5566, 1626")
                attemptCount -= 1 // Don't count invalid attempts
            }
        }
    }
    
    private func handleExit() async -> Never {
        print("\n👋 Thanks for playing!")
        if let gameID = gameID {
            print("🧹 Cleaning up...")
            try? await api.deleteGame(gameID: gameID)
        }
        print("Goodbye!")
        exit(0)
    }
    
    private func processGuess(_ guess: String) async {
        guard let gameID = gameID else { return }
        
        do {
            let response = try await api.submitGuess(gameID: gameID, guess: guess)
            let result = String(repeating: "B", count: response.black) + String(repeating: "W", count: response.white)
            
            if response.black == 4 {
                await handleWin(guess)
            } else {
                print("📋 Result: \(result.isEmpty ? "None" : result)")
            }
        } catch {
            handleGuessError(error)
        }
    }
    
    private func handleWin(_ guess: String) async {
        print("📋 Result: BBBB")
        print("🎉 Congratulations! You won!")
        print("🏆 The secret code was \(guess)")
        print("🧹 Cleaning up...")
        try? await api.deleteGame(gameID: gameID!)
        
        await askForNewGame()
    }
    
    private func askForNewGame() async {
        print("\n🎮 Do you want to play again? (y/n): ", terminator: "")
        
        guard let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() else {
            print("Invalid input. Type 'exit' to quit.")
            await askForNewGame()
            return
        }
        
        if input == "y" || input == "yes" {
            print("\n" + String(repeating: "=", count: 50))
            await start()
        } else if input == "n" || input == "no" || input == "exit" {
            print("👋 Thanks for playing!")
            print("Goodbye!")
            exit(0)
        } else {
            print("Please enter 'y' for yes, 'n' for no, or 'exit' to quit.")
            await askForNewGame()
        }
    }
    
    private func handleGuessError(_ error: Error) {
        switch error {
        case GameError.invalidGuess:
            print("❌ Error: Invalid guess format")
        case GameError.gameNotFound:
            print("❌ Error: Game not found")
        case GameError.networkError:
            print("❌ Error: Network connection failed")
            print("💡 Please check your internet connection")
        case GameError.jsonDecodingError:
            print("❌ Error: Invalid response from server")
            print("💡 Please try again")
        case let GameError.apiError(message):
            print("❌ Error: \(message)")
        default:
            print("❌ Error: Could not process guess")
            print("💡 Please try again")
        }
    }
    
    private func isValidGuess(_ guess: String) -> Bool {
        guard guess.count == 4 else { return false }
        return guess.allSatisfy { char in
            guard let digit = Int(String(char)) else { return false }
            return digit >= 1 && digit <= 6
        }
    }
}
