//
//  SubsheetView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct SubsheetView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var subsheet: Subsheet

    private var team: Team? {
        Settings.getOrCreate(context: modelContext).currentTeam
    }

    let totalColumns = 31
    let totalRows = 24
    let cellWidth: CGFloat = 44
    let cellHeight: CGFloat = 40
    let firstColumnWidth: CGFloat = 120

    @State private var editingCell: CellPosition?
    @State private var showingSettings = false

    struct CellPosition: Equatable {
        let row: Int
        let column: Int
    }

    enum CellType {
        case team       // (0, 0) - Your team name
        case opponent   // (1, 0) - Opponent team name
        case player     // Column 0, rows 2+ - Player names
        case score      // Rows 0-1, columns 1+ - Score tracking
        case point      // Rows 2+, columns 1+ - Point data
    }

    private func cellType(row: Int, column: Int) -> CellType {
        if row == 0 && column == 0 {
            return .team
        } else if row == 1 && column == 0 {
            return .opponent
        } else if column == 0 {
            return .player
        } else if row < 2 {
            return .score
        } else {
            return .point
        }
    }

    var body: some View {
        ScrollView([.horizontal, .vertical], showsIndicators: true) {
            VStack(spacing: 0) {
                ForEach(0..<totalRows, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<totalColumns, id: \.self) { column in
                            cellView(row: row, column: column)
                        }
                    }
                }
            }
        }
        .background(Color(.systemBackground))
        .sheet(item: $editingCell) { cell in
            let isOpponentCell = cell.row == 1 && cell.column == 0
            let label = isOpponentCell ? "Opponent Team" : "\(columnName(cell.column))\(cell.row + 1)"

            CellEditorView(
                value: subsheet.getValue(row: cell.row, column: cell.column),
                cellLabel: label
            ) { newValue in
                subsheet.setValue(newValue, row: cell.row, column: cell.column)
            }
        }
        .sheet(isPresented: $showingSettings) {
            SubsheetSettingsView(subsheet: subsheet)
        }
        .overlay(alignment: .bottomTrailing) {
            Button(action: { showingSettings = true }) {
                Image(systemName: "list.clipboard.fill")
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

    // MARK: - Cell View
    @ViewBuilder
    private func cellView(row: Int, column: Int) -> some View {
        let type = cellType(row: row, column: column)

        switch type {
        case .team:
            TeamCell(teamName: team?.name ?? "")
                .frame(width: firstColumnWidth, height: cellHeight)
        case .opponent:
            OpponentCell(
                opponentName: subsheet.getValue(row: row, column: column),
                onTap: { editingCell = CellPosition(row: row, column: column) }
            )
            .frame(width: firstColumnWidth, height: cellHeight)
        case .player:
            PlayerCell(
                playerName: subsheet.getValue(row: row, column: column),
                pointsPlayed: countPointsPlayed(row: row)
            )
            .frame(width: firstColumnWidth, height: cellHeight)
        case .score:
            ScoreCell(
                value: subsheet.getValue(row: row, column: column),
                onTap: { toggleScoreCell(row: row, column: column) }
            )
            .frame(width: cellWidth, height: cellHeight)
        case .point:
            PointCell(
                value: subsheet.getValue(row: row, column: column),
                onTap: { togglePointCell(row: row, column: column) }
            )
            .frame(width: cellWidth, height: cellHeight)
        }
    }

    private func columnName(_ index: Int) -> String {
        // Convert column index to letter (A, B, C, ... Z, AA, AB, ...)
        var name = ""
        var idx = index
        repeat {
            name = String(UnicodeScalar(65 + idx % 26)!) + name
            idx = idx / 26 - 1
        } while idx >= 0
        return name
    }

    private func countPointsPlayed(row: Int) -> Int {
        // Count non-empty point cells in this row (columns 1+)
        var count = 0
        for column in 1..<totalColumns {
            if !subsheet.getValue(row: row, column: column).isEmpty {
                count += 1
            }
        }
        return count
    }

    private func togglePointCell(row: Int, column: Int) {
        let currentValue = subsheet.getValue(row: row, column: column)
        if currentValue.isEmpty {
            // Check if we've reached the limit of 7 per column
            if countFilledInColumn(column: column) < 7 {
                // Find the closest filled point cell to the left
                var leftNumber = 0
                for col in stride(from: column - 1, through: 1, by: -1) {
                    let leftValue = subsheet.getValue(row: row, column: col)
                    if !leftValue.isEmpty {
                        leftNumber = Int(leftValue) ?? 0
                        break
                    }
                }
                subsheet.setValue("\(leftNumber + 1)", row: row, column: column)
            }
        } else {
            // Clear the cell
            subsheet.setValue("", row: row, column: column)
        }
    }

    private func countFilledInColumn(column: Int) -> Int {
        // Count filled point cells in this column (rows 2+)
        var count = 0
        for row in 2..<totalRows {
            if !subsheet.getValue(row: row, column: column).isEmpty {
                count += 1
            }
        }
        return count
    }

    private func toggleScoreCell(row: Int, column: Int) {
        let currentValue = subsheet.getValue(row: row, column: column)
        let otherRow = row == 0 ? 1 : 0

        if currentValue.isEmpty {
            let leftColumn = column - 1
            if leftColumn < 1 {
                // First score column - tapped row gets 1, other row gets 0
                subsheet.setValue("1", row: row, column: column)
                subsheet.setValue("0", row: otherRow, column: column)
            } else {
                // Check if left cell has a value
                let leftValue = subsheet.getValue(row: row, column: leftColumn)
                if !leftValue.isEmpty {
                    // Tapped row: left value + 1
                    let leftNumber = Int(leftValue) ?? 0
                    subsheet.setValue("\(leftNumber + 1)", row: row, column: column)

                    // Other row: carry forward its own left value
                    let otherLeftValue = subsheet.getValue(row: otherRow, column: leftColumn)
                    subsheet.setValue(otherLeftValue, row: otherRow, column: column)
                }
            }
        } else {
            // Clear both cells if already filled
            subsheet.setValue("", row: row, column: column)
            subsheet.setValue("", row: otherRow, column: column)
        }
    }
}

// MARK: - Cell Position Identifiable
extension SubsheetView.CellPosition: Identifiable {
    var id: String { "\(row),\(column)" }
}

// MARK: - Team Cell
struct TeamCell: View {
    let teamName: String

    var body: some View {
        Text(teamName.isEmpty ? "Team" : teamName)
            .font(.system(size: 14, weight: .semibold))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGray4))
            .border(Color(.separator), width: 0.5)
    }
}

// MARK: - Opponent Cell
struct OpponentCell: View {
    let opponentName: String
    let onTap: () -> Void

    var body: some View {
        Text(opponentName.isEmpty ? "Opponent" : opponentName)
            .font(.system(size: 14, weight: .semibold))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGray4))
            .border(Color(.separator), width: 0.5)
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
    }
}

// MARK: - Player Cell
struct PlayerCell: View {
    let playerName: String
    let pointsPlayed: Int

    var body: some View {
        HStack(spacing: 8) {
            Spacer()
            Text("\(pointsPlayed)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.black)
                .frame(width: 24, height: 24)
                .background(Color.white)
                .clipShape(Circle())
            Text(playerName)
                .font(.system(size: 14))
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        .background(Color(.systemGray6))
        .border(Color(.separator), width: 0.5)
    }
}

// MARK: - Score Cell
struct ScoreCell: View {
    let value: String
    let onTap: () -> Void

    var body: some View {
        Text(value)
            .font(.system(size: 14, weight: .medium))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGray5))
            .border(Color(.separator), width: 0.5)
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
    }
}

// MARK: - Point Cell
struct PointCell: View {
    let value: String
    let onTap: () -> Void

    private var isFilled: Bool {
        !value.isEmpty
    }

    var body: some View {
        Text(value)
            .font(.system(size: 14, weight: .medium))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .border(Color(.separator), width: isFilled ? 2 : 0.5)
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
    }
}

// MARK: - Cell Editor View
struct CellEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let cellLabel: String
    let onSave: (String) -> Void

    @State private var text: String

    init(value: String, cellLabel: String, onSave: @escaping (String) -> Void) {
        self.cellLabel = cellLabel
        self.onSave = onSave
        _text = State(initialValue: value)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Value", text: $text)
                } header: {
                    Text("Cell \(cellLabel)")
                }
            }
            .navigationTitle("Edit Cell")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text)
                        dismiss()
                    }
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
    let team = Team(name: "My Team")
    container.mainContext.insert(team)
    team.createDefaultRoles()
    let settings = Settings()
    settings.currentTeam = team
    let event = Event(name: "Test Event")
    event.team = team
    let subsheet = Subsheet(title: "Preview Sheet")
    subsheet.event = event
    event.games.append(subsheet)
    container.mainContext.insert(settings)
    container.mainContext.insert(event)
    container.mainContext.insert(subsheet)

    return SubsheetView(subsheet: subsheet)
        .modelContainer(container)
}
