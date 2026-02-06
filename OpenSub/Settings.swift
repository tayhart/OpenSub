//
//  Settings.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import Foundation
import SwiftData

@Model
final class Settings {
    var team: Team?

    init() {
    }

    static func getOrCreate(context: ModelContext) -> Settings {
        let descriptor = FetchDescriptor<Settings>()
        if let existing = try? context.fetch(descriptor).first {
            // Ensure team exists
            if existing.team == nil {
                existing.team = Team.getOrCreate(context: context)
            }
            return existing
        }
        let settings = Settings()
        settings.team = Team.getOrCreate(context: context)
        context.insert(settings)
        return settings
    }
}
