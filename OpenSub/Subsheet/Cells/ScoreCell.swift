//
//  ScoreCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI

struct ScoreCell: View {
    let teamScore: String
    let opponentScore: String
    let width: CGFloat
    let height: CGFloat
    let onTapTeam: () -> Void
    let onTapOpponent: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(teamScore)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .border(Color(.separator), width: 0.5)
                .onTapGesture(perform: onTapTeam)

            Text(opponentScore)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .border(Color(.separator), width: 0.5)
                .onTapGesture(perform: onTapOpponent)
        }
        .font(.system(size: 14, weight: .medium))
        .frame(minWidth: width, minHeight: height, maxHeight: height)
        .background(Color(.systemGray5))
        .border(Color(.separator), width: 0.5)
    }
}

#Preview {
    ScoreCell(
        teamScore: "12",
        opponentScore: "9",
        width: 44,
        height: 100,
        onTapTeam: {},
        onTapOpponent: {}
    )
}
