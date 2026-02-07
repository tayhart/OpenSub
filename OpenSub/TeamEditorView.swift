//
//  TeamEditorView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct TeamEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var team: Team
    let isNewTeam: Bool
    var onSave: (() -> Void)?
    var onDelete: (() -> Void)?

    @State private var showingAddPlayer = false
    @State private var showingAddRole = false
    @State private var editingRole: Role?
    @State private var showingDeleteConfirmation = false

    var body: some View {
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
                Text("Players (\(team.players.count))")
            }

            Section {
                ForEach(team.roles) { role in
                    RoleTagRow(role: role)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingRole = role
                        }
                }
                .onDelete(perform: deleteRoles)

                Button(action: { showingAddRole = true }) {
                    Label("Add Role", systemImage: "plus")
                }
            } header: {
                Text("Available Roles")
            }

            if !isNewTeam {
                Section {
                    Button(role: .destructive, action: { showingDeleteConfirmation = true }) {
                        HStack {
                            Spacer()
                            Text("Delete Team")
                            Spacer()
                        }
                    }
                }
            }
        }
        .alert("Delete Team?", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete?()
                modelContext.delete(team)
                dismiss()
            }
        } message: {
            Text("This will permanently delete \"\(team.name)\" and all its players. This action cannot be undone.")
        }
        .navigationTitle(isNewTeam ? "New Team" : "Edit Team")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isNewTeam)
        .toolbar {
            if isNewTeam {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        modelContext.delete(team)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave?()
                        dismiss()
                    }
                    .disabled(team.name.isEmpty)
                }
            }
        }
        .sheet(isPresented: $showingAddPlayer) {
            AddPlayerView(team: team)
        }
        .sheet(isPresented: $showingAddRole) {
            AddRoleView(team: team)
        }
        .sheet(item: $editingRole) { role in
            EditRoleView(role: role)
        }
        .onAppear {
            // Create default roles if team has none (for existing teams created before Role model)
            if team.roles.isEmpty {
                team.createDefaultRoles()
            }
        }
    }

    private func deleteRoles(at offsets: IndexSet) {
        for index in offsets {
            let role = team.roles[index]
            // Remove this role from all players
            for player in team.players {
                player.roles.removeAll { $0 == role.name }
            }
            modelContext.delete(role)
        }
    }

    private func deletePlayers(at offsets: IndexSet) {
        for index in offsets {
            let player = team.players[index]
            modelContext.delete(player)
        }
    }
}

// MARK: - Role Tag View
struct RoleTagView: View {
    let role: Role

    var body: some View {
        Text(role.name)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(role.color)
            .cornerRadius(12)
    }
}

// MARK: - Role Tag Row (for list display)
struct RoleTagRow: View {
    let role: Role

    var body: some View {
        HStack {
            RoleTagView(role: role)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Player Row
struct PlayerRow: View {
    let player: Player
    let team: Team

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(player.name)
                .font(.body)
            if !player.roles.isEmpty {
                HStack(spacing: 6) {
                    ForEach(player.roles, id: \.self) { roleName in
                        if let role = team.role(named: roleName) {
                            RoleTagView(role: role)
                        } else {
                            // Fallback for roles not found
                            Text(roleName)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.gray)
                                .cornerRadius(12)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Role View
struct AddRoleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let team: Team

    @State private var roleName = ""
    @State private var selectedColorHex = Role.defaultColors[0]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Role Name", text: $roleName)
                }

                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                        ForEach(Role.defaultColors, id: \.self) { colorHex in
                            Circle()
                                .fill(Color(hex: colorHex))
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color.primary, lineWidth: selectedColorHex == colorHex ? 3 : 0)
                                )
                                .onTapGesture {
                                    selectedColorHex = colorHex
                                }
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Color")
                }

                Section {
                    HStack {
                        Text("Preview")
                        Spacer()
                        if !roleName.isEmpty {
                            Text(roleName)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color(hex: selectedColorHex))
                                .cornerRadius(12)
                        }
                    }
                }
            }
            .navigationTitle("New Role")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addRole()
                        dismiss()
                    }
                    .disabled(roleName.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addRole() {
        guard !roleName.isEmpty else { return }
        // Check for duplicate names
        guard !team.roles.contains(where: { $0.name == roleName }) else { return }

        let role = Role(name: roleName, colorHex: selectedColorHex)
        role.team = team
        team.roles.append(role)
    }
}

// MARK: - Edit Role View
struct EditRoleView: View {
    @Environment(\.dismiss) private var dismiss

    @Bindable var role: Role

    @State private var selectedColorHex: String

    init(role: Role) {
        self.role = role
        _selectedColorHex = State(initialValue: role.colorHex)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Role Name", text: $role.name)
                }

                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                        ForEach(Role.defaultColors, id: \.self) { colorHex in
                            Circle()
                                .fill(Color(hex: colorHex))
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color.primary, lineWidth: selectedColorHex == colorHex ? 3 : 0)
                                )
                                .onTapGesture {
                                    selectedColorHex = colorHex
                                    role.colorHex = colorHex
                                }
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Color")
                }

                Section {
                    HStack {
                        Text("Preview")
                        Spacer()
                        RoleTagView(role: role)
                    }
                }
            }
            .navigationTitle("Edit Role")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview("New Team") {
    let container = try! ModelContainer(
        for: Team.self, Player.self, Role.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let team = Team(name: "")
    container.mainContext.insert(team)
    team.createDefaultRoles()

    return NavigationStack {
        TeamEditorView(team: team, isNewTeam: true)
    }
    .modelContainer(container)
}

#Preview("Edit Team") {
    let container = try! ModelContainer(
        for: Team.self, Player.self, Role.self,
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

    return NavigationStack {
        TeamEditorView(team: team, isNewTeam: false)
    }
    .modelContainer(container)
}
