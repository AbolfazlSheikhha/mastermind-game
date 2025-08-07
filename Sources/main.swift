import Foundation


Task {
    let game = MastermindGame()
    await game.start()
}

RunLoop.main.run()
