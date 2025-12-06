//
//  EditingView.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import SwiftUI

struct EditingView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var sessionManager: SessionManager
    @State private var name = ""
    @State private var tags = ""

    var body: some View {
        VStack(spacing: 12) {
            Text("Create a new task")
                .font(.title3)
                .fontWeight(.semibold)
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Name")
                        .font(.headline)
                    TextField("", text: $name)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tags")
                        .font(.headline)
                    TextField("", text: $tags)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    Spacer()
                    Button("Save") {
                        save()
                    }
                    .disabled(name.isEmpty)
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.horizontal, 12)
        }
        .padding(16)
        .frame(width: Constants.popoverWidth, height: Constants.popoverHeight / 2)
    }
    
    private func save() {
        guard !name.isEmpty else { return }
        sessionManager.createItem(name: name, tags: tags)
        dismiss()
    }
}

#Preview {
    EditingView()
}
