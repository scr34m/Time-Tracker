//
//  Settings.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import SwiftUI
import Combine

class SettingsStore: ObservableObject {
    static let shared = SettingsStore()
    
    @Published var webhookUrl: String {
        didSet {
            UserDefaults.standard.set(webhookUrl, forKey: "webhookUrl")
        }
    }
    
    @Published var webhookRetryAttempts: Int {
        didSet {
            UserDefaults.standard.set(webhookRetryAttempts, forKey: "webhookRetryAttempts")
        }
    }
    
    @Published var webhookTimeout: Int {
        didSet {
            UserDefaults.standard.set(webhookTimeout, forKey: "webhookTimeout")
        }
    }
    
    private init() {
        let savedUrl = UserDefaults.standard.string(forKey: "webhookUrl") ?? ""
        let savedRetry = UserDefaults.standard.integer(forKey: "webhookRetryAttempts")
        let savedTimeout = UserDefaults.standard.integer(forKey: "webhookTimeout")
        
        self.webhookUrl = savedUrl
        self.webhookRetryAttempts = savedRetry == 0 ? 3 : savedRetry
        self.webhookTimeout = savedTimeout == 0 ? 10000 : savedTimeout
    }
}
