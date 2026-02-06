//
//  Team.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import Foundation
import SwiftData

@Model
final class Team {
    var id: UUID
    var name: String
    @Relationship(deleteRule: .cascade, inverse: \Player.team)
    var players: [Player]

    init(name: String = "") {
        self.id = UUID()
        self.name = name
        self.players = []
    }

    static func getOrCreate(context: ModelContext) -> Team {
        let descriptor = FetchDescriptor<Team>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let team = Team()
        context.insert(team)
        return team
    }
}
