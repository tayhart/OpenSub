//
//  GameViewModel.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/13/26.
//

import Foundation
import SwiftUI

@Observable
final class GameViewModel {
    // MARK: - Properties

    let subsheet: Subsheet

    /// Tracks the number of points each player has played, keyed by player ID
    private(set) var pointsPlayedByPlayer: [UUID: Int] = [:]

    /// Team's score
    private(set) var teamScore: Int = 0

    /// Opponent's score
    private(set) var opponentScore: Int = 0

    // MARK: - Computed Properties

    var team: Team {
        subsheet.team
    }

    var players: [Player] {
        team.players
    }

    // MARK: - Initialization

    init(subsheet: Subsheet) {
        self.subsheet = subsheet
        initializePlayerTracking()
    }

    // MARK: - Setup

    private func initializePlayerTracking() {
        // Initialize all players with zero points played
        for player in players {
            pointsPlayedByPlayer[player.id] = 0
        }
    }

    // MARK: - Player Point Tracking

    /// Returns the number of points a player has played
    func pointsPlayed(for player: Player) -> Int {
        pointsPlayedByPlayer[player.id] ?? 0
    }

    /// Increments the points played count for a player
    func incrementPointsPlayed(for player: Player) {
        pointsPlayedByPlayer[player.id, default: 0] += 1
    }

    /// Decrements the points played count for a player
    func decrementPointsPlayed(for player: Player) {
        guard let current = pointsPlayedByPlayer[player.id], current > 0 else { return }
        pointsPlayedByPlayer[player.id] = current - 1
    }

    /// Sets the points played count for a player directly
    func setPointsPlayed(_ count: Int, for player: Player) {
        pointsPlayedByPlayer[player.id] = max(0, count)
    }

    // MARK: - Score Tracking

    /// Increments the team's score
    func incrementTeamScore() {
        teamScore += 1
    }

    /// Decrements the team's score
    func decrementTeamScore() {
        guard teamScore > 0 else { return }
        teamScore -= 1
    }

    /// Sets the team's score directly
    func setTeamScore(_ score: Int) {
        teamScore = max(0, score)
    }

    /// Increments the opponent's score
    func incrementOpponentScore() {
        opponentScore += 1
    }

    /// Decrements the opponent's score
    func decrementOpponentScore() {
        guard opponentScore > 0 else { return }
        opponentScore -= 1
    }

    /// Sets the opponent's score directly
    func setOpponentScore(_ score: Int) {
        opponentScore = max(0, score)
    }

    // MARK: - Computed Stats

    /// Total points played in the game
    var totalPointsPlayed: Int {
        teamScore + opponentScore
    }

    /// Score differential (positive = winning, negative = losing)
    var scoreDifferential: Int {
        teamScore - opponentScore
    }
}
