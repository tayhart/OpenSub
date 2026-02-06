//
//  LandingView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct LandingView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var selectedEvent: Event?
    @State private var isMenuOpen = false
    @State private var showingCreateSheet = false
    @State private var showingSettings = false
    @State private var selectedSubsheet: Subsheet?

    private let menuWidth: CGFloat = 280

    private let columns = [
        GridItem(.adaptive(minimum: 160, maximum: 200), spacing: 16)
    ]

    private var games: [Subsheet] {
        guard let event = selectedEvent else { return [] }
        return event.games.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        ZStack(alignment: .leading) {
            // Main content
            NavigationStack {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        // Create new button
                        Button(action: { showingCreateSheet = true }) {
                            VStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.accentColor)
                                Text("New Game")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                            }
                            .frame(height: 140)
                            .frame(maxWidth: .infinity)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8]))
                                    .foregroundColor(.accentColor.opacity(0.5))
                            )
                        }
                        .buttonStyle(.plain)

                        // Existing games
                        ForEach(games) { game in
                            SubsheetCard(subsheet: game)
                                .onTapGesture {
                                    selectedSubsheet = game
                                }
                        }
                    }
                    .padding()
                }
                .navigationTitle(selectedEvent?.name ?? "OpenSub")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: { withAnimation { isMenuOpen.toggle() } }) {
                            Image(systemName: "line.3.horizontal")
                                .font(.title2)
                        }
                    }
                }
                .navigationDestination(item: $selectedSubsheet) { subsheet in
                    SubsheetView(subsheet: subsheet)
                        .navigationTitle(subsheet.title)
                        .navigationBarTitleDisplayMode(.inline)
                }
                .sheet(isPresented: $showingCreateSheet) {
                    CreateSubsheetView { title, tag, opponentName in
                        createSubsheet(title: title, tag: tag, opponentName: opponentName)
                    }
                }
                .sheet(isPresented: $showingSettings) {
                    let settings = Settings.getOrCreate(context: modelContext)
                    SettingsView(team: settings.team!)
                }
                .overlay(alignment: .bottomTrailing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color.accentColor)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    }
                    .padding(24)
                }
            }
            .offset(x: isMenuOpen ? menuWidth : 0)

            // Dimming overlay
            if isMenuOpen {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .offset(x: menuWidth)
                    .onTapGesture {
                        withAnimation {
                            isMenuOpen = false
                        }
                    }
            }

            // Side menu
            SideMenuView(selectedEvent: $selectedEvent, isMenuOpen: $isMenuOpen)
                .frame(width: menuWidth)
                .offset(x: isMenuOpen ? 0 : -menuWidth)
                .shadow(color: isMenuOpen ? .black.opacity(0.2) : .clear, radius: 10)
        }
        .animation(.easeInOut(duration: 0.25), value: isMenuOpen)
        .onAppear {
            migrateOrphanedGames()
        }
    }

    private func createSubsheet(title: String, tag: String, opponentName: String) {
        guard let event = selectedEvent else { return }

        let subsheet = Subsheet(title: title, tag: tag)
        if !opponentName.isEmpty {
            subsheet.setValue(opponentName, row: 1, column: 0)
        }
        subsheet.event = event
        event.games.append(subsheet)
        modelContext.insert(subsheet)
        selectedSubsheet = subsheet
    }

    private func migrateOrphanedGames() {
        // Migrate any existing games without an event to the default "Test" event
        let descriptor = FetchDescriptor<Subsheet>(
            predicate: #Predicate { $0.event == nil }
        )
        guard let orphanedGames = try? modelContext.fetch(descriptor),
              !orphanedGames.isEmpty else { return }

        let defaultEvent = Event.getOrCreateDefault(context: modelContext)
        for game in orphanedGames {
            game.event = defaultEvent
            defaultEvent.games.append(game)
        }

        if selectedEvent == nil {
            selectedEvent = defaultEvent
        }
    }
}

// MARK: - Subsheet Card
struct SubsheetCard: View {
    let subsheet: Subsheet

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Mini spreadsheet preview
            SpreadsheetPreview()
                .frame(height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            Text(subsheet.title)
                .font(.headline)
                .lineLimit(1)

            Text(subsheet.tag)
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.systemGray5))
                .cornerRadius(4)
        }
        .padding(12)
        .frame(height: 160)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Spreadsheet Preview (mini visual)
struct SpreadsheetPreview: View {
    var body: some View {
        VStack(spacing: 1) {
            ForEach(0..<4, id: \.self) { row in
                HStack(spacing: 1) {
                    ForEach(0..<5, id: \.self) { col in
                        Rectangle()
                            .fill(row == 0 || col == 0 ? Color(.systemGray4) : Color(.systemGray6))
                    }
                }
            }
        }
        .background(Color(.separator))
    }
}

// MARK: - Create Subsheet View
struct CreateSubsheetView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var opponentName = ""
    @State private var tag: String

    let onCreate: (String, String, String) -> Void

    init(onCreate: @escaping (String, String, String) -> Void) {
        self.onCreate = onCreate
        // Default tag to current year
        _tag = State(initialValue: String(Calendar.current.component(.year, from: Date())))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                    TextField("Opponent Name", text: $opponentName)
                }

                Section {
                    TextField("Tag", text: $tag)
                } footer: {
                    Text("Use tags to organize your games. Default is the current year.")
                }
            }
            .navigationTitle("New Game")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onCreate(title, tag, opponentName)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    LandingView()
        .modelContainer(for: [Event.self, Subsheet.self, Settings.self, Team.self, Player.self], inMemory: true)
}
