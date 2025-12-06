//
//  MenuBarView.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject private var sessionManager: SessionManager
    @State private var showDeleteAlert = false
    @State private var itemToDelete: Item?
    @State private var showEditing = false
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 12) {
            if sessionManager.state != .idle {
                SessionView()
            } else {
                mainView
            }
        }
        .sheet(isPresented: $showEditing) {
            EditingView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .padding(16)
        .frame(width: Constants.popoverWidth)
    }

    private var mainView: some View {
        VStack(alignment: .leading, spacing: 8) {
            if sessionManager.items.isEmpty {
                Text("Your task list is empty")
                    .foregroundColor(.gray)
                    .italic()
                    .frame(maxWidth: .infinity)
            } else {
                ForEach(sessionManager.items) { item in
                    HStack {
                        Button(action: {
                            sessionManager.start(item: item)
                        }) {
                            Text(item.name)
                        }
                        .focusable(false)
                        
                        Spacer()
                        
                        Text(TimeFormatter.formattedElapsedTimeWithSeconds(item.totalElapsedTime))
                        
                        Button(action: {
                            itemToDelete = item
                            showDeleteAlert = true
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.plain)
                        .focusable(false)
                    }
                }
            }

            Divider()

            // Function buttons
            HStack{
                HStack(spacing: 8) {
                    Button(action: {
                        NSApplication.shared.terminate(nil)
                    }) {
                        Image(systemName: "power")
                    }
                    .buttonStyle(.plain)
                    .focusable(false)

                    Button(action: {
                        showSettings = true
                    }) {
                        Image(systemName: "gearshape")
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                }
                
                Spacer()
                
                Button("Create a new task") {
                    showEditing = true
                }
                .buttonStyle(.plain)
                .focusable(false)
            }
            .padding(.horizontal, 12)
        }
        .alert("Are you sure?", isPresented: $showDeleteAlert, presenting: itemToDelete) { item in
            Button("Delete", role: .destructive) {
                sessionManager.deleteItem(item: item)
            }
            Button("Cancel", role: .cancel) { }
        } message: { item in
            Text("Do you really want to delete \"\(item.name)\"?")
        }
    }
}
