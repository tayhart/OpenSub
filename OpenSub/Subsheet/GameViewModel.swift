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

    // MARK: - Score Tracking (per column)

    private func teamScoreKey(column: Int) -> String {
        "teamScore,\(column)"
    }

    private func opponentScoreKey(column: Int) -> String {
        "opponentScore,\(column)"
    }

    /// Returns whether the team scored at this column
    func teamScoredAt(column: Int) -> Bool {
        subsheet.cellData[teamScoreKey(column: column)] != nil
    }

    /// Returns whether the opponent scored at this column
    func opponentScoredAt(column: Int) -> Bool {
        subsheet.cellData[opponentScoreKey(column: column)] != nil
    }

    /// Calculates cumulative team score through the given column
    func cumulativeTeamScore(through column: Int) -> Int {
        var score = 0
        for col in 0...column {
            if teamScoredAt(column: col) {
                score += 1
            }
        }
        return score
    }

    /// Calculates cumulative opponent score through the given column
    func cumulativeOpponentScore(through column: Int) -> Int {
        var score = 0
        for col in 0...column {
            if opponentScoredAt(column: col) {
                score += 1
            }
        }
        return score
    }

    /// Toggles team score at column. Returns true if score was added, false if cleared.
    @discardableResult
    func toggleTeamScore(at column: Int) -> Bool {
        let key = teamScoreKey(column: column)
        if subsheet.cellData[key] != nil {
            subsheet.cellData.removeValue(forKey: key)
            return false
        } else {
            subsheet.cellData[key] = "1"
            return true
        }
    }

    /// Toggles opponent score at column. Returns true if score was added, false if cleared.
    @discardableResult
    func toggleOpponentScore(at column: Int) -> Bool {
        let key = opponentScoreKey(column: column)
        if subsheet.cellData[key] != nil {
            subsheet.cellData.removeValue(forKey: key)
            return false
        } else {
            subsheet.cellData[key] = "1"
            return true
        }
    }

    // MARK: - Computed Stats

    /// Current team score (total points scored)
    var teamScore: Int {
        subsheet.cellData.keys.filter { $0.hasPrefix("teamScore,") }.count
    }

    /// Current opponent score (total points scored)
    var opponentScore: Int {
        subsheet.cellData.keys.filter { $0.hasPrefix("opponentScore,") }.count
    }

    /// Total points played in the game
    var totalPointsPlayed: Int {
        teamScore + opponentScore
    }

    /// Score differential (positive = winning, negative = losing)
    var scoreDifferential: Int {
        teamScore - opponentScore
    }
}
