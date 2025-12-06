//
//  SessionView.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import SwiftUI

struct SessionView: View {
    @EnvironmentObject private var sessionManager: SessionManager

    var body: some View {
        VStack() {
            if let item = sessionManager.activeItem {
                Text(item.name)
            }
            HStack {
                Image(systemName: sessionManager.state == .running ? "play.fill" : "pause.fill")
                    .font(.system(size: 24))
                Text(sessionManager.timerService.statusBarTitle)
                    .font(.system(size: 24, weight: .medium, design: .monospaced))
            }
            .padding(.vertical, 8)
            HStack(spacing: 16) {
                if sessionManager.state == .running {
                    Button(action: sessionManager.pause) {
                        Label("Pause", systemImage: "pause.fill")
                    }
                    .buttonStyle(.bordered)
                    .focusable(false)
                    
                    Button(action: sessionManager.end) {
                        Label("Stop", systemImage: "stop.fill")
                    }
                    .buttonStyle(.bordered)
                    .focusable(false)
                    .tint(.red)
                } else if sessionManager.state == .paused {
                    Button(action: sessionManager.resume) {
                        Label("Resume", systemImage: "play.fill")
                    }
                    .buttonStyle(.bordered)
                    .focusable(false)
                    
                    Button(action: sessionManager.end) {
                        Label("Stop", systemImage: "stop.fill")
                    }
                    .buttonStyle(.bordered)
                    .focusable(false)
                    .tint(.red)
                }
            }
            .padding(.vertical, 8)
        }
    }
}
