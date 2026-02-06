//
//  SideMenuView.swift
//  OpenSub
//
//  Created by Taylor Hartman on 2/6/26.
//

import SwiftUI
import SwiftData

struct SideMenuView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Event.createdAt) private var events: [Event]

    @Binding var selectedEvent: Event?
    @Binding var isMenuOpen: Bool

    @State private var showingAddEvent = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Events")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button(action: { showingAddEvent = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
            }
            .padding()
            .background(Color(.systemGray6))

            // Event list
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(events) { event in
                        EventRow(
                            event: event,
                            isSelected: selectedEvent?.id == event.id
                        )
                        .onTapGesture {
                            selectedEvent = event
                            withAnimation {
                                isMenuOpen = false
                            }
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                deleteEvent(event)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding(.vertical, 8)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .sheet(isPresented: $showingAddEvent) {
            AddEventView { name in
                createEvent(name: name)
            }
        }
        .onAppear {
            ensureDefaultEvent()
        }
    }

    private func ensureDefaultEvent() {
        if events.isEmpty {
            let defaultEvent = Event(name: "Test")
            modelContext.insert(defaultEvent)
            selectedEvent = defaultEvent
        } else if selectedEvent == nil {
            selectedEvent = events.first
        }
    }

    private func createEvent(name: String) {
        let event = Event(name: name)
        modelContext.insert(event)
        selectedEvent = event
    }

    private func deleteEvent(_ event: Event) {
        if selectedEvent?.id == event.id {
            selectedEvent = events.first { $0.id != event.id }
        }
        modelContext.delete(event)
    }
}

// MARK: - Event Row
struct EventRow: View {
    let event: Event
    let isSelected: Bool

    var body: some View {
        HStack {
            Image(systemName: "folder.fill")
                .foregroundColor(isSelected ? .accentColor : .secondary)
            Text(event.name)
                .fontWeight(isSelected ? .semibold : .regular)
            Spacer()
            Text("\(event.games.count)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.systemGray5))
                .cornerRadius(8)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(8)
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
    }
}

// MARK: - Add Event View
struct AddEventView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""

    let onCreate: (String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Event Name", text: $name)
                }
            }
            .navigationTitle("New Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onCreate(name)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    SideMenuView(
        selectedEvent: .constant(nil),
        isMenuOpen: .constant(true)
    )
    .modelContainer(for: [Event.self, Subsheet.self], inMemory: true)
}
