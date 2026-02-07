//
//  Event.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import Foundation
import SwiftData

@Model
final class Event {
    var id: UUID
    var name: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Subsheet.event)
    var games: [Subsheet]
    var team: Team?

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.games = []
    }

    static func getOrCreateDefault(context: ModelContext) -> Event {
        let descriptor = FetchDescriptor<Event>(
            predicate: #Predicate { $0.name == "Test" }
        )
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let event = Event(name: "Test")
        context.insert(event)
        return event
    }
}
