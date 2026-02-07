//
//  OpenSubApp.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

@main
struct OpenSubApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Event.self,
            Subsheet.self,
            Settings.self,
            Team.self,
            Player.self,
            Role.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            #if DEBUG
            // During development, if schema changes cause issues, delete the old store
            let url = URL.applicationSupportDirectory.appending(path: "default.store")
            try? FileManager.default.removeItem(at: url)

            do {
                return try ModelContainer(for: schema, configurations: [modelConfiguration])
            } catch {
                fatalError("Could not create ModelContainer: \(error)")
            }
            #endif
        }
    }()

    init() {
        #if DEBUG
        createDebugDataIfNeeded()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }

    #if DEBUG
    private func createDebugDataIfNeeded() {
        let context = sharedModelContainer.mainContext

        // Check if any teams exist
        let descriptor = FetchDescriptor<Team>()
        let existingTeams = (try? context.fetch(descriptor)) ?? []

        guard existingTeams.isEmpty else { return }

        // Create test team
        let team = Team(name: "Element")
        context.insert(team)
        team.createDefaultRoles()

        // Random first names for players
        let names = [
            "Alex", "Jordan", "Taylor", "Morgan", "Casey",
            "Riley", "Quinn", "Avery", "Parker", "Sage",
            "River", "Skyler", "Dakota", "Finley", "Rowan",
            "Cameron", "Hayden", "Emery", "Blake", "Drew",
            "Jamie", "Reese", "Charlie", "Kendall"
        ]

        // Create 24 players with random names
        for (_, name) in names.prefix(24).enumerated() {
            let player = Player(name: name, roles: [])
            player.team = team
            team.players.append(player)
        }

        try? context.save()
    }
    #endif
}
