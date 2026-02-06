//
//  ContentView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        LandingView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Subsheet.self, inMemory: true)
}
