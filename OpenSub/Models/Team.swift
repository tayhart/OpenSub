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
    @Relationship(deleteRule: .cascade, inverse: \Role.team)
    var roles: [Role]
    @Relationship(deleteRule: .cascade, inverse: \Player.team)
    var players: [Player]

    static let defaultRoleNames = ["O", "D"]

    init(name: String = "") {
        self.id = UUID()
        self.name = name
        self.roles = []
        self.players = []
    }

    func createDefaultRoles() {
        guard roles.isEmpty else { return }
        let defaultO = Role(name: "O", colorHex: Role.defaultColors[2]) // Blue
        let defaultD = Role(name: "D", colorHex: Role.defaultColors[0]) // Red
        defaultO.team = self
        defaultD.team = self
        roles = [defaultO, defaultD]
    }

    func role(named name: String) -> Role? {
        roles.first { $0.name == name }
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
