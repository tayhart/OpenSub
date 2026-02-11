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
        Text(player.name)
            .font(.system(size: 14))
            .padding()
    }
}
