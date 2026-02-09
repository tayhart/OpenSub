//
//  OpponentCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI

struct OpponentCell: View {
    let opponentName: String
    // let onTap: () -> Void

    var body: some View {
        Text(opponentName.isEmpty ? "Opponent" : opponentName)
            .font(.system(size: 14, weight: .semibold))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGray4))
            .border(Color(.separator), width: 0.5)
            .contentShape(Rectangle())
            .onTapGesture {
                // todo: cell edit
            }
    }
}
