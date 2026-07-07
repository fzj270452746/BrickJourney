//
//  ContentView.swift
//  BrickJourney
//
//  Created by Zhao on 2026/7/1.
//

import SwiftUI

/// Routes the SwiftUI shell between game screens while keeping shared state alive.
struct ContentView: View {
    @EnvironmentObject private var gameState: GameState

    /// Builds the current screen from the app's navigation state.
    var body: some View {
        ZStack {
            switch gameState.screen {
            case .mainMenu:
                MainMenuView()
            case .modeSelect:
                ModeSelectView()
            case .playing:
                GameView()
            case .paused:
                GameView()
                PauseView()
            case .gameOver:
                GameOverView()
            case .levelComplete:
                LevelCompleteView()
            case .settings:
                SettingsView()
            case .howToPlay:
                HowToPlayView()
            case .highScores:
                HighScoreView()
            }
        }
    }
}
