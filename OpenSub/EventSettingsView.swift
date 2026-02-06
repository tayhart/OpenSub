//
//  EventSettingsView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct EventSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Team.name) private var teams: [Team]

    @Bindable var event: Event

    @State private var showingManageTeam = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Event Name", text: $event.name)
                } header: {
                    Text("Event")
                }

                Section {
                    Picker("Team", selection: $event.team) {
                        Text("None").tag(nil as Team?)
                        ForEach(teams) { team in
                            Text(team.name.isEmpty ? "Unnamed Team" : team.name)
                                .tag(team as Team?)
                        }
                    }

                    if event.team != nil {
                        Button(action: { showingManageTeam = true }) {
                            HStack {
                                Text("Manage Players")
                                Spacer()
                                Text("\(event.team?.players.count ?? 0) players")
                                    .foregroundColor(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .foregroundColor(.primary)
                    }
                } header: {
                    Text("Team")
                }
            }
            .navigationTitle("Event Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingManageTeam) {
                if let team = event.team {
                    TeamDetailView(team: team)
                }
            }
        }
    }
}

// MARK: - Team Detail View (for managing players)
struct TeamDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var team: Team

    @State private var showingAddPlayer = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Team Name", text: $team.name)
                } header: {
                    Text("Team")
                }

                Section {
                    ForEach(team.players) { player in
                        NavigationLink {
                            PlayerDetailView(player: player, team: team)
                        } label: {
                            PlayerRow(player: player, team: team)
                        }
                    }
                    .onDelete(perform: deletePlayers)

                    Button(action: { showingAddPlayer = true }) {
                        Label("Add Player", systemImage: "plus")
                    }
                } header: {
                    Text("Players")
                }
            }
            .navigationTitle("Manage Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingAddPlayer) {
                AddPlayerView(team: team)
            }
        }
    }

    private func deletePlayers(at offsets: IndexSet) {
        for index in offsets {
            let player = team.players[index]
            modelContext.delete(player)
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Event.self, Team.self, Player.self, Subsheet.self, Role.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let event = Event(name: "Test Event")
    let team1 = Team(name: "Team A")
    let team2 = Team(name: "Team B")
    container.mainContext.insert(event)
    container.mainContext.insert(team1)
    container.mainContext.insert(team2)
    team1.createDefaultRoles()
    team2.createDefaultRoles()
    event.team = team1

    return EventSettingsView(event: event)
        .modelContainer(container)
}
