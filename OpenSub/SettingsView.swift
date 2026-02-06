//
//  SettingsView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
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
                            PlayerDetailView(player: player)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(player.name)
                                    .font(.body)
                                if !player.roles.isEmpty {
                                    Text(player.roles.joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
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
            .navigationTitle("Settings")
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

// MARK: - Add Player View
struct AddPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let team: Team

    @State private var name = ""
    @State private var rolesText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                }

                Section {
                    TextField("Roles (comma separated)", text: $rolesText)
                } footer: {
                    Text("Enter roles separated by commas, e.g. \"Handler, Cutter\"")
                }
            }
            .navigationTitle("Add Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addPlayer()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addPlayer() {
        let roles = rolesText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        let player = Player(name: name, roles: roles)
        player.team = team
        team.players.append(player)
    }
}

// MARK: - Player Detail View
struct PlayerDetailView: View {
    @Bindable var player: Player

    @State private var rolesText: String = ""

    var body: some View {
        Form {
            Section {
                TextField("Name", text: $player.name)
            }

            Section {
                TextField("Roles (comma separated)", text: $rolesText)
                    .onAppear {
                        rolesText = player.roles.joined(separator: ", ")
                    }
                    .onChange(of: rolesText) { _, newValue in
                        player.roles = newValue
                            .split(separator: ",")
                            .map { $0.trimmingCharacters(in: .whitespaces) }
                            .filter { !$0.isEmpty }
                    }
            } footer: {
                Text("Enter roles separated by commas")
            }
        }
        .navigationTitle("Edit Player")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Team.self, Player.self, Settings.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let team = Team(name: "My Team")
    let player1 = Player(name: "Alice", roles: ["Handler"])
    let player2 = Player(name: "Bob", roles: ["Cutter", "Deep"])
    player1.team = team
    player2.team = team
    team.players = [player1, player2]
    container.mainContext.insert(team)

    return SettingsView(team: team)
        .modelContainer(container)
}
