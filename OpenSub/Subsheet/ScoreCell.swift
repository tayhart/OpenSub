//
//  ScoreCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI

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
