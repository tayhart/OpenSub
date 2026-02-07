//
//  Player.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import Foundation
import SwiftData

@Model
final class Player {
    var id: UUID
    var name: String
    var roles: [String]
    var team: Team?

    init(name: String, roles: [String] = []) {
        self.id = UUID()
        self.name = name
        self.roles = roles
    }
}
