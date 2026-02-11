//
//  PointCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI

// MARK: - Point Cell
struct PointCell: View {
    let row: Int
    let column: Int
    let onTap: () -> Void

    var body: some View {
        Text("\(row + column)")
            .font(.system(size: 14, weight: .medium))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .border(Color(.separator), width: 0.5)
            .onTapGesture {
                onTap()
            }
    }
}
