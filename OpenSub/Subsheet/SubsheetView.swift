//
//  SubsheetViewNew.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct SubsheetView: View {
    private struct Constants {
        static let cellHeight: CGFloat = 40
        static let cellWidth: CGFloat = 44
        static let topRowHeight: CGFloat = 100
        static let firstClumnWidth: CGFloat = 120
    }
    @Environment(\.modelContext) private var modelContext
    @Bindable var subsheet: Subsheet
    @State private var viewModel: GameViewModel?

    @State private var horizontalOffset: CGFloat = 0

    private var team: Team? {
        Settings.getOrCreate(context: modelContext).currentTeam
    }

    var players: [Player] {
        team?.players ?? []
    }

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: .zero) {
                Spacer()
                Text(team?.name ?? "")
                Spacer()
                Text("fdsafdas")
                Spacer()
            }
            .frame(
                maxWidth: Constants.firstClumnWidth,
                maxHeight: Constants.topRowHeight)

            ScoreRows(viewModel: viewModel, horizontalOffset: $horizontalOffset)
                .frame(maxHeight: Constants.topRowHeight)
        }
        .padding(.horizontal)
        Spacer()
        ScrollView(.vertical, showsIndicators: false) {
            HStack(alignment: .top, spacing: 0) {
                PlayerColumn(players: players)
                    .background {
                        Color.blue
                    }
                    .frame(width: Constants.firstClumnWidth)

                PointsView(
                    viewModel: viewModel,
                    horizontalOffset: $horizontalOffset
                )
            }
        }
        .padding(.horizontal)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if viewModel == nil {
                viewModel = GameViewModel(subsheet: subsheet)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
        }
    }

    struct ScoreRows: View {
        var viewModel: GameViewModel?
        @Binding var horizontalOffset: CGFloat
        let totalColumns = 30

        var body: some View {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(0..<totalColumns, id: \.self) { column in
                        let teamScore = viewModel?.cumulativeTeamScore(through: column) ?? 0
                        let opponentScore = viewModel?.cumulativeOpponentScore(through: column) ?? 0
                        let hasTeamScore = viewModel?.teamScoredAt(column: column) ?? false
                        let hasOpponentScore = viewModel?.opponentScoredAt(column: column) ?? false

                        ScoreCell(
                            teamScore: hasTeamScore ? "\(teamScore)" : "",
                            opponentScore: hasOpponentScore ? "\(opponentScore)" : "",
                            width: Constants.cellWidth,
                            height: Constants.topRowHeight,
                            onTapTeam: {
                                viewModel?.toggleTeamScore(at: column)
                            },
                            onTapOpponent: {
                                viewModel?.toggleOpponentScore(at: column)
                            }
                        )
                    }
                }
            }
            .onScrollGeometryChange(for: CGFloat.self) { geo in
                geo.contentOffset.x
            } action: { _, newValue in
                horizontalOffset = -newValue
            }
        }
    }

    struct PlayerColumn: View {
        let players: [Player]

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(players) { player in
                    PlayerCell(player: player)
                        .frame(width: Constants.firstClumnWidth, height: Constants.cellHeight)
                }
            }
        }
    }

    struct PointsView: View {
        var viewModel: GameViewModel?
        let totalColumns = 30
        @Binding var horizontalOffset: CGFloat

        private var players: [Player] {
            viewModel?.players ?? []
        }

        var body: some View {
            GeometryReader { geo in
                HStack(spacing: 0) {
                    ForEach(0..<totalColumns, id: \.self) { column in
                        VStack(spacing: 0) {
                            ForEach(Array(players.enumerated()), id: \.element.id) { row, player in
                                let dataColumn = column + 1
                                PointCell(
                                    value: viewModel?.subsheet.getValue(row: row, column: dataColumn) ?? "",
                                    onTap: {
                                        handleCellTap(row: row, column: dataColumn, player: player)
                                    }
                                )
                                .frame(
                                    width: Constants.cellWidth,
                                    height: Constants.cellHeight)
                            }
                        }
                    }
                }
                .offset(x: horizontalOffset)
            }
            .clipped()
        }

        private func handleCellTap(row: Int, column: Int, player: Player) {
            guard let viewModel else { return }
            let currentValue = viewModel.subsheet.getValue(row: row, column: column)

            if currentValue.isEmpty {
                // Cell is empty: set to points played + 1, then increment
                let pointsPlayed = viewModel.pointsPlayed(for: player)
                viewModel.subsheet.setValue("\(pointsPlayed + 1)", row: row, column: column)
                viewModel.incrementPointsPlayed(for: player)
            } else {
                // Cell has value: clear it and decrement
                viewModel.subsheet.setValue("", row: row, column: column)
                viewModel.decrementPointsPlayed(for: player)
            }
        }
    }
}

private struct PreviewContainer {
    static let shared: (container: ModelContainer, subsheet: Subsheet) = {
        let container = try! ModelContainer(
            for: Event.self, Subsheet.self, Team.self, Player.self, Settings.self, Role.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        // Create team with default roles
        let team = Team(name: "Element")
        container.mainContext.insert(team)
        team.createDefaultRoles()

        // Add 24 players
        let names = [
            "Alex", "Jordan", "Taylor", "Morgan", "Casey",
            "Riley", "Quinn", "Avery", "Parker", "Sage",
            "River", "Skyler", "Dakota", "Finley", "Rowan",
            "Cameron", "Hayden", "Emery", "Blake", "Drew",
            "Jamie", "Reese", "Charlie", "Kendall"
        ]

        for name in names {
            let player = Player(name: name, roles: [])
            player.team = team
            team.players.append(player)
        }

        // Create settings with current team
        let settings = Settings()
        settings.currentTeam = team
        container.mainContext.insert(settings)

        // Create event
        let event = Event(name: "Test Tournament")
        event.team = team
        container.mainContext.insert(event)

        // Create subsheet with player names populated
        let subsheet = Subsheet(title: "Game 1", tag: "2026", gameDate: Date(), team: team)
        subsheet.event = event
        event.games.append(subsheet)

        // Populate player names in first column
        for (index, player) in team.players.enumerated() {
            subsheet.setValue(player.name, row: index + 2, column: 0)
        }

        // Set opponent name
        subsheet.setValue("Rival Team", row: 1, column: 0)

        container.mainContext.insert(subsheet)

        return (container, subsheet)
    }()
}

#Preview {
    SubsheetView(subsheet: PreviewContainer.shared.subsheet)
        .modelContainer(PreviewContainer.shared.container)
}
