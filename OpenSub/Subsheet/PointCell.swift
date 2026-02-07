//
//  PointCell.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI

// MARK: - Point Cell
struct PointCell: View {
    let value: String
    let onTap: () -> Void

    private var isFilled: Bool {
        !value.isEmpty
    }

    var body: some View {
        Text(value)
            .font(.system(size: 14, weight: .medium))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .border(Color(.separator), width: isFilled ? 2 : 0.5)
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
    }
}
