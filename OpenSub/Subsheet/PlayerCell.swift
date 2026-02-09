//
//  PlayerCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//
import SwiftUI

struct PlayerCell: View {
    let player: Player

    var body: some View {
        HStack(spacing: 8) {
            Spacer()
            Text("")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.black)
                .frame(width: 24, height: 24)
                .background(Color.white)
                .clipShape(Circle())
            Text(player.name)
                .font(.system(size: 14))
        }
        .padding()
        .border(Color(.separator), width: 0.5)
    }
}
