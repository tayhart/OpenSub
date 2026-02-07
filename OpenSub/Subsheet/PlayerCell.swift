//
//  PlayerCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//
import SwiftUI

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
