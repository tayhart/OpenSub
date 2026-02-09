//
//  LandingView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData
import UIKit

struct LandingView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var selectedEvent: Event?
    @State private var isMenuOpen = false
    @State private var showingCreateSheet = false
    @State private var showingSettings = false
    @State private var selectedSubsheet: Subsheet?
    @State private var editingSubsheet: Subsheet?
    @State private var editingTeam: Team?
    @State private var isCreatingTeam = false
    @State private var exportingSubsheet: Subsheet?
    @State private var exportFileURL: URL?

    private var settings: Settings {
        Settings.getOrCreate(context: modelContext)
    }

    private var hasTeamSelected: Bool {
        settings.currentTeam != nil
    }

    private var canCreateGame: Bool {
        hasTeamSelected && selectedEvent != nil
    }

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
                Group {
                    if hasTeamSelected {
                        if selectedEvent != nil {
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
                                        SubsheetCard(
                                            subsheet: game,
                                            onEdit: { editingSubsheet = game },
                                            onExport: { exportSubsheet(game) },
                                            onDelete: { deleteSubsheet(game) }
                                        )
                                        .onTapGesture {
                                            selectedSubsheet = game
                                        }
                                    }
                                }
                                .padding()
                            }
                        } else {
                            VStack {
                                Spacer()
                                Image(systemName: "folder.badge.plus")
                                    .font(.system(size: 60))
                                    .foregroundColor(.secondary)
                                Text("Create an event to get started")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                    .padding(.top)
                                Button(action: { withAnimation { isMenuOpen = true } }) {
                                    Text("Open Menu")
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 12)
                                        .background(Color.accentColor)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                                .padding(.top)
                                Spacer()
                            }
                        }
                    } else {
                        VStack {
                            Spacer()
                            Image(systemName: "person.3.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.secondary)
                            Text("Select a team to get started")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .padding(.top)
                            Button(action: { withAnimation { isMenuOpen = true } }) {
                                Text("Select Team")
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(Color.accentColor)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                            .padding(.top)
                            Spacer()
                        }
                    }
                }
                .navigationTitle(navigationTitle)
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
                    SubsheetViewNew(subsheet: subsheet)
                        .navigationTitle(subsheet.title)
                        .navigationBarTitleDisplayMode(.inline)
//                    SubsheetView(subsheet: subsheet)
//                        .navigationTitle(subsheet.title)
//                        .navigationBarTitleDisplayMode(.inline)
                }
                .navigationDestination(item: $editingTeam) { team in
                    TeamEditorView(team: team, isNewTeam: isCreatingTeam) {
                        settings.currentTeam = team
                        isCreatingTeam = false
                    } onDelete: {
                        if settings.currentTeam?.id == team.id {
                            settings.currentTeam = nil
                        }
                        isCreatingTeam = false
                    }
                }
                .sheet(isPresented: $showingCreateSheet) {
                    CreateSubsheetView { title, tag, opponentName, gameDate in
                        createSubsheet(
                            title: title,
                            tag: tag,
                            opponentName: opponentName,
                            gameDate: gameDate)
                    }
                }
                .sheet(item: $editingSubsheet) { subsheet in
                    EditSubsheetView(subsheet: subsheet)
                }
                .sheet(item: $exportFileURL) { url in
                    ShareSheet(activityItems: [url])
                }
                .sheet(isPresented: $showingSettings) {
                    if let event = selectedEvent {
                        EventSettingsView(event: event)
                    }
                }
                .overlay(alignment: .bottomTrailing) {
                    if selectedEvent != nil {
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
            SideMenuView(
                selectedEvent: $selectedEvent,
                isMenuOpen: $isMenuOpen,
                settings: settings,
                editingTeam: $editingTeam,
                isCreatingTeam: $isCreatingTeam
            )
            .frame(width: menuWidth)
            .offset(x: isMenuOpen ? 0 : -menuWidth)
            .shadow(color: isMenuOpen ? .black.opacity(0.2) : .clear, radius: 10)
        }
        .animation(.easeInOut(duration: 0.25), value: isMenuOpen)
    }

    private var navigationTitle: String {
        if let event = selectedEvent {
            return event.name
        } else if hasTeamSelected {
            return "No Event"
        } else {
            return "OpenSub"
        }
    }

    private func createSubsheet(
        title: String,
        tag: String,
        opponentName: String,
        gameDate: Date
    ) {
        guard let event = selectedEvent,
              let team = settings.currentTeam else { return }

        let subsheet = Subsheet(
            title: title,
            tag: tag,
            gameDate: gameDate,
            team: team)
        if !opponentName.isEmpty {
            subsheet.setValue(opponentName, row: 1, column: 0)
        }

        // Populate player names in the first column starting at row 2
        for (index, player) in team.players.enumerated() {
            let row = index + 2 // Start after the two header rows
            subsheet.setValue(player.name, row: row, column: 0)
        }

        subsheet.event = event
        event.games.append(subsheet)
        modelContext.insert(subsheet)
        selectedSubsheet = subsheet
    }

    private func deleteSubsheet(_ subsheet: Subsheet) {
        if selectedSubsheet?.id == subsheet.id {
            selectedSubsheet = nil
        }
        modelContext.delete(subsheet)
    }

    private func exportSubsheet(_ subsheet: Subsheet) {
        // Generate CSV content
        var csvContent = ""

        // Add metadata header
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short

        // Build CSV rows
        for row in 0..<24 {
            var rowValues: [String] = []
            for column in 0..<31 {
                let value = subsheet.getValue(row: row, column: column)
                // Escape quotes and wrap in quotes if contains comma
                let escapedValue = value.replacingOccurrences(of: "\"", with: "\"\"")
                if escapedValue.contains(",") || escapedValue.contains("\"") || escapedValue.contains("\n") {
                    rowValues.append("\"\(escapedValue)\"")
                } else {
                    rowValues.append(escapedValue)
                }
            }
            csvContent += rowValues.joined(separator: ",") + "\n"
        }

        // Write to temp file
        let fileName = "\(subsheet.title.replacingOccurrences(of: " ", with: "_"))_\(dateFormatter.string(from: subsheet.gameDate).replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-")).csv"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csvContent.write(to: tempURL, atomically: true, encoding: .utf8)
            exportFileURL = tempURL
        } catch {
            print("Failed to export: \(error)")
        }
    }
}

// MARK: - Subsheet Card
struct SubsheetCard: View {
    let subsheet: Subsheet
    var onEdit: () -> Void = {}
    var onExport: () -> Void = {}
    var onDelete: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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

            Spacer()
        }
        .padding(12)
        .frame(height: 120)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        .overlay(alignment: .bottomTrailing) {
            Menu {
                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                }
                Button(action: onExport) {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                    .frame(width: 32, height: 32)
            }
            .padding(8)
        }
    }
}

// MARK: - Create Subsheet View
struct CreateSubsheetView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var opponentName = ""
    @State private var tag: String
    @State private var gameDate = Date()

    let onCreate: (String, String, String, Date) -> Void

    init(onCreate: @escaping (String, String, String, Date) -> Void) {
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
                    DatePicker("Date & Time", selection: $gameDate)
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
                        onCreate(title, tag, opponentName, gameDate)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }
}

// MARK: - Edit Subsheet View
struct EditSubsheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var subsheet: Subsheet

    @State private var title: String
    @State private var opponentName: String
    @State private var tag: String
    @State private var gameDate: Date

    init(subsheet: Subsheet) {
        self.subsheet = subsheet
        _title = State(initialValue: subsheet.title)
        _opponentName = State(initialValue: subsheet.getValue(row: 1, column: 0))
        _tag = State(initialValue: subsheet.tag)
        _gameDate = State(initialValue: subsheet.gameDate)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                    TextField("Opponent Name", text: $opponentName)
                }

                Section {
                    DatePicker("Date & Time", selection: $gameDate)
                }

                Section {
                    TextField("Tag", text: $tag)
                }
            }
            .navigationTitle("Edit Game")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        subsheet.title = title
                        subsheet.tag = tag
                        subsheet.gameDate = gameDate
                        subsheet.setValue(opponentName, row: 1, column: 0)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - URL Identifiable
extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}

#Preview {
    LandingView()
        .modelContainer(for: [Event.self, Subsheet.self, Settings.self, Team.self, Player.self, Role.self], inMemory: true)
}
