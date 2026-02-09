//
//  Subsheet.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import Foundation
import SwiftData

@Model
final class Subsheet {
    var id: UUID
    var title: String
    var tag: String
    var createdAt: Date
    var gameDate: Date
    var cellData: [String: String]
    var team: Team

    // Game settings
    var startedOnOffense: Bool
    var timeoutsTaken: Int
    var opponentTimeoutsTaken: Int
    var startedOnLeftSide: Bool

    // Event relationship
    var event: Event?

    init(
        title: String,
        tag: String = "",
        gameDate: Date = Date(),
        team: Team
    ) {
        self.id = UUID()
        self.title = title
        self.tag = tag.isEmpty ? String(Calendar.current.component(.year, from: Date())) : tag
        self.createdAt = Date()
        self.gameDate = gameDate
        self.cellData = [:]
        self.startedOnOffense = true
        self.timeoutsTaken = 0
        self.opponentTimeoutsTaken = 0
        self.startedOnLeftSide = true
        self.team = team
    }

    // MARK: - Cell Access Helpers

    func cellKey(row: Int, column: Int) -> String {
        "\(row),\(column)"
    }

    func getValue(row: Int, column: Int) -> String {
        cellData[cellKey(row: row, column: column)] ?? ""
    }

    func setValue(_ value: String, row: Int, column: Int) {
        let key = cellKey(row: row, column: column)
        if value.isEmpty {
            cellData.removeValue(forKey: key)
        } else {
            cellData[key] = value
        }
    }
}
