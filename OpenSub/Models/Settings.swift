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
    var currentTeam: Team?

    init() {
    }

    static func getOrCreate(context: ModelContext) -> Settings {
        let descriptor = FetchDescriptor<Settings>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let settings = Settings()
        context.insert(settings)
        return settings
    }
}
