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
    @State private var selectedRoles: Set<String> = []

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                }

                Section {
                    ForEach(team.roles) { role in
                        Button(action: { toggleRole(role.name) }) {
                            HStack {
                                RoleTagView(role: role)
                                Spacer()
                                if selectedRoles.contains(role.name) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.accentColor)
                                        .font(.title3)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundColor(.secondary)
                                        .font(.title3)
                                }
                            }
                        }
                    }
                } header: {
                    Text("Roles")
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

    private func toggleRole(_ roleName: String) {
        if selectedRoles.contains(roleName) {
            selectedRoles.remove(roleName)
        } else {
            selectedRoles.insert(roleName)
        }
    }

    private func addPlayer() {
        let roleNames = team.roles.map { $0.name }.filter { selectedRoles.contains($0) }
        let player = Player(name: name, roles: roleNames)
        player.team = team
        team.players.append(player)
    }
}

// MARK: - Player Detail View
struct PlayerDetailView: View {
    @Bindable var player: Player
    let team: Team

    @State private var selectedRoles: Set<String> = []

    var body: some View {
        Form {
            Section {
                TextField("Name", text: $player.name)
            }

            Section {
                ForEach(team.roles) { role in
                    Button(action: { toggleRole(role.name) }) {
                        HStack {
                            RoleTagView(role: role)
                            Spacer()
                            if selectedRoles.contains(role.name) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.accentColor)
                                    .font(.title3)
                            } else {
                                Image(systemName: "circle")
                                    .foregroundColor(.secondary)
                                    .font(.title3)
                            }
                        }
                    }
                }
            } header: {
                Text("Roles")
            }
        }
        .navigationTitle("Edit Player")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedRoles = Set(player.roles)
        }
        .onChange(of: selectedRoles) { _, newValue in
            player.roles = team.roles.map { $0.name }.filter { newValue.contains($0) }
        }
    }

    private func toggleRole(_ roleName: String) {
        if selectedRoles.contains(roleName) {
            selectedRoles.remove(roleName)
        } else {
            selectedRoles.insert(roleName)
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Team.self, Player.self, Settings.self, Role.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let team = Team(name: "My Team")
    container.mainContext.insert(team)
    team.createDefaultRoles()
    let player1 = Player(name: "Alice", roles: ["O"])
    let player2 = Player(name: "Bob", roles: ["D"])
    player1.team = team
    player2.team = team
    team.players = [player1, player2]

    return SettingsView(team: team)
        .modelContainer(container)
}
