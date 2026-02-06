//
//  SideMenuView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct SideMenuView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Event.createdAt) private var allEvents: [Event]
    @Query(sort: \Team.name) private var teams: [Team]

    @Binding var selectedEvent: Event?
    @Binding var isMenuOpen: Bool
    @Bindable var settings: Settings
    @Binding var editingTeam: Team?
    @Binding var isCreatingTeam: Bool

    @State private var showingAddEvent = false
    @State private var showingTeamPicker = false

    private var events: [Event] {
        guard let currentTeam = settings.currentTeam else { return [] }
        return allEvents.filter { $0.team?.id == currentTeam.id }
    }

    private var hasTeamSelected: Bool {
        settings.currentTeam != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Events")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button(action: { showingAddEvent = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(hasTeamSelected ? .accentColor : .gray)
                }
                .disabled(!hasTeamSelected)
            }
            .padding()
            .background(Color(.systemGray6))

            // Event list or placeholder
            if hasTeamSelected {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach(events) { event in
                            EventRow(
                                event: event,
                                isSelected: selectedEvent?.id == event.id
                            )
                            .onTapGesture {
                                selectedEvent = event
                                withAnimation {
                                    isMenuOpen = false
                                }
                            }
                            .contextMenu {
                                Button(role: .destructive) {
                                    deleteEvent(event)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }

                        if events.isEmpty {
                            Text("No events yet")
                                .foregroundColor(.secondary)
                                .padding()
                        }
                    }
                    .padding(.vertical, 8)
                }
            } else {
                VStack {
                    Spacer()
                    Text("Select a team to get started")
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                }
            }

            Spacer()

            // Team selector at bottom
            Divider()

            VStack(spacing: 12) {
                if let team = settings.currentTeam {
                    HStack {
                        Image(systemName: "person.3.fill")
                            .foregroundColor(.accentColor)
                        VStack(alignment: .leading) {
                            Text(team.name.isEmpty ? "Unnamed Team" : team.name)
                                .fontWeight(.semibold)
                            Text("\(team.players.count) players")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button(action: { editTeam(team) }) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.title2)
                                .foregroundColor(.accentColor)
                        }
                    }
                    .padding(.horizontal)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showingTeamPicker = true
                    }
                } else {
                    Button(action: { showingTeamPicker = true }) {
                        HStack {
                            Image(systemName: "person.3.fill")
                                .foregroundColor(.accentColor)
                            Text("Select Team")
                                .fontWeight(.semibold)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                    .foregroundColor(.primary)
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
            .background(Color(.systemGray6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .sheet(isPresented: $showingAddEvent) {
            AddEventView { name in
                createEvent(name: name)
            }
        }
        .sheet(isPresented: $showingTeamPicker) {
            TeamPickerView(
                settings: settings,
                onCreateTeam: { createNewTeam() },
                onEditTeam: { team in editTeam(team) }
            )
        }
        .onAppear {
            selectFirstEventIfNeeded()
        }
        .onChange(of: settings.currentTeam) { _, _ in
            selectFirstEventIfNeeded()
        }
    }

    private func selectFirstEventIfNeeded() {
        if selectedEvent == nil || selectedEvent?.team?.id != settings.currentTeam?.id {
            selectedEvent = events.first
        }
    }

    private func createEvent(name: String) {
        guard let team = settings.currentTeam else { return }
        let event = Event(name: name)
        event.team = team
        modelContext.insert(event)
        selectedEvent = event
    }

    private func deleteEvent(_ event: Event) {
        if selectedEvent?.id == event.id {
            selectedEvent = events.first { $0.id != event.id }
        }
        modelContext.delete(event)
    }

    private func createNewTeam() {
        let team = Team(name: "")
        modelContext.insert(team)
        team.createDefaultRoles()
        isCreatingTeam = true
        editingTeam = team
        withAnimation {
            isMenuOpen = false
        }
    }

    private func editTeam(_ team: Team) {
        isCreatingTeam = false
        editingTeam = team
        withAnimation {
            isMenuOpen = false
        }
    }
}

// MARK: - Event Row
struct EventRow: View {
    let event: Event
    let isSelected: Bool

    var body: some View {
        HStack {
            Image(systemName: "folder.fill")
                .foregroundColor(isSelected ? .accentColor : .secondary)
            Text(event.name)
                .fontWeight(isSelected ? .semibold : .regular)
            Spacer()
            Text("\(event.games.count)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.systemGray5))
                .cornerRadius(8)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(8)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
    }
}

// MARK: - Team Picker View
struct TeamPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Team.name) private var teams: [Team]

    @Bindable var settings: Settings
    var onCreateTeam: () -> Void
    var onEditTeam: (Team) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(teams) { team in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(team.name.isEmpty ? "Unnamed Team" : team.name)
                                .foregroundColor(team.name.isEmpty ? .secondary : .primary)
                            Text("\(team.players.count) players")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        if settings.currentTeam?.id == team.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.accentColor)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        settings.currentTeam = team
                        dismiss()
                    }
                    .swipeActions(edge: .trailing) {
                        Button {
                            dismiss()
                            onEditTeam(team)
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
                }

                Button(action: {
                    dismiss()
                    onCreateTeam()
                }) {
                    Label("Create New Team", systemImage: "plus")
                }
            }
            .navigationTitle("Select Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Add Event View
struct AddEventView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""

    let onCreate: (String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Event Name", text: $name)
                }
            }
            .navigationTitle("New Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onCreate(name)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Event.self, Subsheet.self, Team.self, Player.self, Settings.self, Role.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let settings = Settings()
    container.mainContext.insert(settings)

    return SideMenuView(
        selectedEvent: .constant(nil),
        isMenuOpen: .constant(true),
        settings: settings,
        editingTeam: .constant(nil),
        isCreatingTeam: .constant(false)
    )
    .modelContainer(container)
}
