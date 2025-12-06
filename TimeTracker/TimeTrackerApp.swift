//
//  TimeTrackerApp.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import SwiftUI

@main
struct TimeTrackerApp: App {
    @StateObject private var statusBarManager = StatusBarManager()
    @StateObject private var autoStartService = AutoStartService()
    @StateObject private var sessionManager = SessionManager()

    var body: some Scene {
        WindowGroup {
            EmptyView()
                .frame(width: 0, height: 0)
                .onAppear {
                    // Initialize the status bar manager when the app starts
                    statusBarManager.setSessionManager(sessionManager)
                    statusBarManager.setAutoStartService(autoStartService)

                    // Hide the main window immediately
                    DispatchQueue.main.async {
                        NSApp.setActivationPolicy(.accessory)
                    }
                }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 0, height: 0)
        
        Settings {
            SettingsView()
                .environmentObject(sessionManager)
                .environmentObject(autoStartService)
        }
    }
}
