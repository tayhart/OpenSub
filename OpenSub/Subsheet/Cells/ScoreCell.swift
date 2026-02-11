//
//  ScoreCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI

struct ScoreCell: View {
    @State var teamScore: Int
    @State var opponentScore: Int
    let width: CGFloat
    let height: CGFloat
    let onTap: () -> Void

    var body: some View {
        VStack {
            Spacer()
            Text("\(teamScore)")
            Spacer()
            Text("\(opponentScore)")
            Spacer()
        }
        .font(.system(size: 14, weight: .medium))
        .frame(minWidth: width, minHeight: height, maxHeight: height)
        .background(Color(.systemGray5))
        .border(Color(.separator), width: 0.5)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

#Preview {
    ScoreCell(
        teamScore: 12, opponentScore: 9, width: 44, height: 44, onTap: {})
}
