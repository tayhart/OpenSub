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

    private var team: Team {
        Settings.getOrCreate(context: modelContext).team!
    }

    let totalColumns = 31
    let totalRows = 24
    let frozenColumns = 1
    let frozenRows = 2

    let cellWidth: CGFloat = 100
    let cellHeight: CGFloat = 40
    let frozenColumnWidth: CGFloat = 120

    @State private var scrollOffset: CGPoint = .zero
    @State private var editingCell: CellPosition?
    @State private var editingText: String = ""
    @State private var showingSettings = false

    struct CellPosition: Equatable {
        let row: Int
        let column: Int
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Top section: frozen rows
                HStack(spacing: 0) {
                    // Top-left corner (completely frozen)
                    frozenCorner

                    // Top header row (scrolls horizontally only)
                    ScrollView(.horizontal, showsIndicators: false) {
                        topHeaderRows
                            .offset(x: -scrollOffset.x)
                    }
                    .disabled(true)
                }
                .frame(height: cellHeight * CGFloat(frozenRows))

                // Bottom section: main content area
                HStack(spacing: 0) {
                    // Left frozen column (scrolls vertically only)
                    ScrollView(.vertical, showsIndicators: false) {
                        leftFrozenColumn
                            .offset(y: -scrollOffset.y)
                    }
                    .disabled(true)
                    .frame(width: frozenColumnWidth)

                    // Main scrollable content
                    ScrollViewReader { proxy in
                        ScrollView([.horizontal, .vertical], showsIndicators: true) {
                            mainContent
                                .background(
                                    GeometryReader { geo in
                                        Color.clear
                                            .preference(
                                                key: ScrollOffsetPreferenceKey.self,
                                                value: CGPoint(
                                                    x: -geo.frame(in: .named("scroll")).origin.x,
                                                    y: -geo.frame(in: .named("scroll")).origin.y
                                                )
                                            )
                                    }
                                )
                        }
                        .coordinateSpace(name: "scroll")
                        .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                            scrollOffset = value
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

    // MARK: - Frozen Corner (top-left)
    private var frozenCorner: some View {
        VStack(spacing: 0) {
            ForEach(0..<frozenRows, id: \.self) { row in
                cellView(row: row, column: 0, isHeader: true, isFrozenColumn: true)
            }
        }
        .frame(width: frozenColumnWidth)
    }

    // MARK: - Top Header Rows (frozen rows, scrollable columns)
    private var topHeaderRows: some View {
        VStack(spacing: 0) {
            ForEach(0..<frozenRows, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(frozenColumns..<totalColumns, id: \.self) { column in
                        cellView(row: row, column: column, isHeader: true, isFrozenColumn: false)
                    }
                }
            }
        }
    }

    // MARK: - Left Frozen Column (frozen column, scrollable rows)
    private var leftFrozenColumn: some View {
        VStack(spacing: 0) {
            ForEach(frozenRows..<totalRows, id: \.self) { row in
                cellView(row: row, column: 0, isHeader: false, isFrozenColumn: true)
            }
        }
    }

    // MARK: - Main Content (scrollable both directions)
    private var mainContent: some View {
        VStack(spacing: 0) {
            ForEach(frozenRows..<totalRows, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(frozenColumns..<totalColumns, id: \.self) { column in
                        cellView(row: row, column: column, isHeader: false, isFrozenColumn: false)
                    }
                }
            }
        }
    }

    // MARK: - Cell View
    @ViewBuilder
    private func cellView(row: Int, column: Int, isHeader: Bool, isFrozenColumn: Bool) -> some View {
        let backgroundColor: Color = {
            if isHeader && isFrozenColumn {
                return Color(.systemGray4)
            } else if isHeader {
                return Color(.systemGray5)
            } else if isFrozenColumn {
                return Color(.systemGray6)
            } else {
                return Color(.systemBackground)
            }
        }()

        // Cell (1, 0) is the opponent team name - editable
        // Data cells (row >= 2, column >= 1) are editable
        let isOpponentCell = row == 1 && column == 0
        let isDataCell = row >= frozenRows && column >= frozenColumns
        let isEditable = isOpponentCell || isDataCell
        let cellContent = cellLabel(row: row, column: column)

        Text(cellContent)
            .font(.system(size: 14))
            .frame(width: isFrozenColumn ? frozenColumnWidth : cellWidth, height: cellHeight)
            .background(backgroundColor)
            .border(Color(.separator), width: 0.5)
            .contentShape(Rectangle())
            .onTapGesture {
                if isEditable {
                    editingCell = CellPosition(row: row, column: column)
                }
            }
    }

    private func cellLabel(row: Int, column: Int) -> String {
        if row == 0 && column == 0 {
            // Top-left cell shows team name
            let teamName = team.name
            return teamName.isEmpty ? "Team" : teamName
        } else if row == 1 && column == 0 {
            // Second row first column - opponent team name (editable)
            let stored = subsheet.getValue(row: row, column: column)
            return stored.isEmpty ? "Opponent" : stored
        } else if row == 0 {
            // Column headers (A, B, C, ...)
            return columnName(column)
        } else if row == 1 {
            // Second header row
            let stored = subsheet.getValue(row: row, column: column)
            return stored.isEmpty ? "Header \(columnName(column))" : stored
        } else {
            // Data cells
            let stored = subsheet.getValue(row: row, column: column)
            return stored.isEmpty ? "" : stored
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
}

// MARK: - Cell Position Identifiable
extension SubsheetView.CellPosition: Identifiable {
    var id: String { "\(row),\(column)" }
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

// MARK: - Scroll Offset Preference Key
struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGPoint = .zero

    static func reduce(value: inout CGPoint, nextValue: () -> CGPoint) {
        value = nextValue()
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Subsheet.self, Settings.self, Team.self, Player.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let subsheet = Subsheet(title: "Preview Sheet")
    let team = Team(name: "My Team")
    let settings = Settings()
    settings.team = team
    container.mainContext.insert(subsheet)
    container.mainContext.insert(team)
    container.mainContext.insert(settings)

    return SubsheetView(subsheet: subsheet)
        .modelContainer(container)
}
