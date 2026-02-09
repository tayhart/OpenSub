//
//  SubsheetSettingsView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct SubsheetSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var subsheet: Subsheet

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Starting Possession", selection: $subsheet.startedOnOffense) {
                        Text("Offense").tag(true)
                        Text("Defense").tag(false)
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Starting Possession")
                }

                Section {
                    HStack {
                        Text("Field Side")
                        Spacer()
                        Button(action: { subsheet.startedOnLeftSide = true }) {
                            Image(systemName: "arrow.left.square.fill")
                                .font(.title)
                                .foregroundColor(subsheet.startedOnLeftSide ? .accentColor : .gray)
                        }
                        .buttonStyle(.plain)

                        Button(action: { subsheet.startedOnLeftSide = false }) {
                            Image(systemName: "arrow.right.square.fill")
                                .font(.title)
                                .foregroundColor(!subsheet.startedOnLeftSide ? .accentColor : .gray)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Starting Field Side")
                }

                Section {
                    Stepper(value: $subsheet.timeoutsTaken, in: 0...10) {
                        HStack {
                            Text("Our Timeouts")
                            Spacer()
                            Text("\(subsheet.timeoutsTaken)")
                                .foregroundColor(.secondary)
                        }
                    }

                    Stepper(value: $subsheet.opponentTimeoutsTaken, in: 0...10) {
                        HStack {
                            Text("Opponent Timeouts")
                            Spacer()
                            Text("\(subsheet.opponentTimeoutsTaken)")
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Timeouts Taken")
                }
            }
            .navigationTitle("Game Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

//#Preview {
//    let container = try! ModelContainer(
//        for: Subsheet.self,
//        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
//    )
//    let subsheet = Subsheet(title: "Preview Game", team: )
//    container.mainContext.insert(subsheet)
//
//    return SubsheetSettingsView(subsheet: subsheet)
//        .modelContainer(container)
//}
