//
//  WebHookView.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var sessionManager: SessionManager
    @EnvironmentObject var autoStartService: AutoStartService
    @ObservedObject var settings = SettingsStore.shared
    @State private var url = ""
    @State private var retryAttempts = 3
    @State private var timeout = 30000
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Settings")
                .font(.title3)
                .fontWeight(.semibold)
            VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Launch at login")
                            Spacer()
                            Toggle("", isOn: $autoStartService.isAutoStartEnabled)
                                .toggleStyle(SwitchToggleStyle())
                                .labelsHidden()
                        }
                        Text("Automatically start the time tracker on login")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Webhook URL")
                            .font(.headline)
                        TextField("https://example.com/webhook", text: $url)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Webhook retry attempts")
                            .font(.headline)
                        TextField("3", value: $retryAttempts, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Webhook timeout (milliseconds)")
                            .font(.headline)
                        TextField("10000", value: $timeout, format: .number)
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
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.horizontal, 12)
        }
        .padding(16)
        .frame(width: Constants.popoverWidth)
        .onAppear {
            url = settings.webhookUrl
            retryAttempts = settings.webhookRetryAttempts
            timeout = settings.webhookTimeout
        }
    }

    private func save() {
        settings.webhookUrl = url
        settings.webhookRetryAttempts = retryAttempts
        settings.webhookTimeout = timeout
        
        dismiss()
    }
}

#Preview {
    SettingsView()
        .environmentObject(AutoStartService())
}

